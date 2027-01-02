import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show AppLifecycleState;

import 'package:crypto/crypto.dart' as crypto;
import 'package:pointycastle/export.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_blue_plus_platform_interface/flutter_blue_plus_platform_interface.dart';
import 'package:latlong2/latlong.dart';

import '../models/app_settings.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/companion_radio_stats.dart';
import '../models/contact.dart';
import '../models/last_connection.dart';
import '../models/message.dart';
import '../models/offband_gps_status.dart';
import '../models/path_selection.dart';
import '../models/translation_support.dart';
import '../helpers/ble_drop_reason.dart';
import '../helpers/channel_restore_plan.dart';
import '../helpers/channel_send_timestamp.dart';
import '../helpers/pending_reactions.dart';
import '../services/corescope_service.dart';
import '../helpers/pocketmesh_reaction.dart';
import '../helpers/reaction_helper.dart';
import '../helpers/time_anomaly.dart';
import '../helpers/cyr2lat.dart';
import '../helpers/smaz.dart';
import '../helpers/cayenne_lpp.dart';
import '../helpers/path_helper.dart';
import '../services/app_debug_log_service.dart';
import '../services/ble_debug_log_service.dart';
import '../services/storage_service.dart';
import '../services/linux_ble_error_classifier.dart';
import '../services/linux_ble_pairing_service_stub.dart'
    if (dart.library.io) '../services/linux_ble_pairing_service.dart';
import '../services/message_retry_service.dart';
import '../services/path_history_service.dart';
import '../services/mesh_topology_service.dart';
import '../services/app_settings_service.dart';
import '../services/block_service.dart';
import '../services/background_service.dart';
import '../services/timeout_prediction_service.dart';
import '../services/translation_service.dart';
import '../services/notification_service.dart';
import '../services/queue_sync_file_log_stub.dart'
    if (dart.library.io) '../services/queue_sync_file_log_io.dart';
import 'meshcore_connector_usb.dart';
import 'meshcore_connector_tcp.dart';
import 'reconnect_policy.dart';
import '../storage/channel_message_store.dart';
import '../storage/channel_order_store.dart';
import '../storage/channel_settings_store.dart';
import '../storage/channel_store.dart';
import '../storage/client_id_store.dart';
import '../storage/contact_discovery_store.dart';
import '../storage/contact_settings_store.dart';
import '../storage/closed_thread_store.dart';
import '../storage/contact_store.dart';
import '../storage/last_connection_store.dart';
import '../storage/prefs_manager.dart';
import '../storage/tcp_history_store.dart';
import '../storage/usb_port_name_store.dart';
import '../storage/message_store.dart';
import '../storage/non_radio_device_store.dart';
import '../storage/radio_data_wipe.dart';
import '../storage/intro_request_announced_store.dart';
import '../storage/unread_store.dart';
import '../utils/app_logger.dart';
import '../utils/battery_utils.dart';
import '../utils/platform_info.dart';
import 'meshcore_uuids.dart';
import 'cli_command_codec.dart';
import 'device_population.dart';
import 'meshcore_protocol.dart';
import '../helpers/region_key.dart';
import '../helpers/stale_contacts.dart' as stale;
import '../storage/channel_region_scope_store.dart';
import 'offband_capability_advert.dart';
import 'offband_channel_notify.dart';
import 'offband_conference.dart';
import 'offband_dm_intro.dart';
import 'offband_device_ui.dart';
import 'offband_indicators.dart';
import 'offband_screen_settings.dart';
import 'offband_tones.dart';
import 'caplog_reassembler.dart';

class DirectRepeater {
  static const int maxAgeMinutes = 30; // Max age for direct repeater info
  final int pubkeyFirstByte;
  // Last-hop prefix at the hop width the received packet itself used (1/2/3
  // bytes), so 2-/3-byte meshes display + match the full repeater prefix, not
  // just 1 byte (#151). The longest width heard for this repeater wins (#1270).
  Uint8List pubkeyPrefix;
  double snr;
  DateTime lastUpdated;

  DirectRepeater({
    required this.pubkeyFirstByte,
    required this.pubkeyPrefix,
    required this.snr,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  /// Last-hop prefix as lowercase hex (2 chars per byte). (#151)
  String get prefixHex =>
      pubkeyPrefix.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// True if [pathBytes] begins with this repeater's full configured-width
  /// prefix, the width-aware replacement for a 1-byte first-hop match. (#156)
  bool matchesPathStart(List<int> pathBytes) {
    if (pathBytes.length < pubkeyPrefix.length) return false;
    for (var i = 0; i < pubkeyPrefix.length; i++) {
      if (pathBytes[i] != pubkeyPrefix[i]) return false;
    }
    return true;
  }

  void update(double newSNR) {
    snr = newSNR;
    lastUpdated = DateTime.now();
  }

  int get ranking {
    if (isStale()) {
      return -1; // Stale repeaters sort last; every live ranking below is >= 0.
    }
    // SNR-first: each dB of SNR is worth 1000 rank points; recency only breaks
    // ties between repeaters within ~1 dB of each other (a 0-999 bonus). SX126x
    // SNR is an int8 x 0.25 dB value spanning -32.0 .. +31.75 dB, so the +32
    // offset keeps every live ranking >= 0 (above the -1 stale sentinel) while
    // preserving SNR order.
    final ageMs =
        DateTime.now().millisecondsSinceEpoch -
        lastUpdated.millisecondsSinceEpoch;
    final maxAgeMs = maxAgeMinutes * 60 * 1000;
    final recencyFraction = ((maxAgeMs - ageMs) / maxAgeMs).clamp(0.0, 1.0);
    final recencyTieBreak = (recencyFraction * 999).round();
    return ((snr + 32) * 1000).round() + recencyTieBreak;
  }

  bool isStale() {
    return DateTime.now().difference(lastUpdated) >
        const Duration(minutes: maxAgeMinutes);
  }

  /// Records a directly-heard hop [prefix] at [snr] into [list], the SNR-ranked
  /// set of nearest direct repeaters, capped at [cap]. Updates an existing
  /// entry's SNR + timestamp, or adds a new one, evicting the weakest by SNR
  /// only when the newcomer is stronger. Returns true when the change is worth a
  /// notify: a new entry, an eviction, or an SNR move of at least [snrDelta] dB;
  /// sub-threshold jitter refreshes the value silently and returns false. Fed
  /// from every routed RX packet (not just adverts), so it tracks live traffic
  /// rather than the ~12h advert cadence. (#150)
  ///
  /// Packets name the same repeater at different widths (1, 2 or 3 bytes,
  /// whatever each sender uses), so a prefix that starts another entry's
  /// prefix, or is started by it, is that same repeater: it updates the entry
  /// and the longer prefix is kept. (#1270)
  ///
  /// With [unheard], a prefix must arrive in two packets before it is listed
  /// or widens an entry: the first sighting is parked there. A damaged
  /// reception yields a one-off ID; a real repeater repeats. (#1392)
  static bool recordHop(
    List<DirectRepeater> list,
    Uint8List prefix,
    double snr, {
    List<Uint8List>? unheard,
    int cap = 5,
    double snrDelta = 1.0,
  }) {
    if (prefix.isEmpty) return false;
    for (final r in list) {
      if (_sameRepeater(r.pubkeyPrefix, prefix)) {
        final widened =
            prefix.length > r.pubkeyPrefix.length &&
            _heardTwice(unheard, prefix);
        if (widened) r.pubkeyPrefix = Uint8List.fromList(prefix);
        final moved = (r.snr - snr).abs() >= snrDelta;
        r.update(snr);
        return moved || widened;
      }
    }
    if (!_heardTwice(unheard, prefix)) return false;
    if (list.length >= cap) {
      var weakest = list.first;
      for (final r in list) {
        if (r.snr < weakest.snr) weakest = r;
      }
      if (snr <= weakest.snr) return false; // too weak to displace anyone
      list.remove(weakest);
    }
    list.add(
      DirectRepeater(
        pubkeyFirstByte: prefix.last,
        pubkeyPrefix: Uint8List.fromList(prefix),
        snr: snr,
      ),
    );
    return true;
  }

  static const int _unheardCap = 16;

  /// True when [prefix] was already parked in [unheard] (it is taken out);
  /// otherwise parks it and returns false. A null [unheard] accepts at once.
  static bool _heardTwice(List<Uint8List>? unheard, Uint8List prefix) {
    if (unheard == null) return true;
    final i = unheard.indexWhere((p) => listEquals(p, prefix));
    if (i >= 0) {
      unheard.removeAt(i);
      return true;
    }
    unheard.add(Uint8List.fromList(prefix));
    if (unheard.length > _unheardCap) unheard.removeAt(0);
    return false;
  }

  static bool _sameRepeater(List<int> a, List<int> b) {
    final n = a.length < b.length ? a.length : b.length;
    for (var i = 0; i < n; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

enum MeshCoreConnectionState {
  disconnected,
  scanning,
  connecting,
  connected,
  disconnecting,
}

enum MeshCoreTransportType { bluetooth, usb, tcp }

/// Outcome of a node-identity read or write. (#578)
///
/// [unsupported] is deliberately distinct from [rejected]: the firmware can be
/// built without identity transfer at all (`ENABLE_PRIVATE_KEY_EXPORT` /
/// `ENABLE_PRIVATE_KEY_IMPORT`), and a UI must say "this radio cannot do it"
/// rather than "that failed, try again".
enum IdentityTransfer {
  /// The device returned its identity, or accepted the one we sent.
  ok,

  /// The firmware was compiled without the feature.
  unsupported,

  /// The device understood the request and refused it, e.g. an invalid key.
  rejected,

  /// Not connected, or no reply before the timeout.
  noReply,
}

/// How a channel write (`CMD_SET_CHANNEL`) ended, as the radio reported it.
/// (#1026)
enum ChannelWrite {
  /// The radio answered OK.
  ok,

  /// The radio refused because a different channel holds the slot
  /// (`ERR_CODE_BAD_STATE`, OffbandMesh/meshcore-firmware#1864). That channel
  /// is still there, intact.
  occupied,

  /// The radio refused for another reason, e.g. a slot index it does not have.
  rejected,

  /// Not connected, or no reply before the timeout. The write may or may not
  /// have landed.
  noReply,

  /// An edit to a new key cleared the old channel, but the new one was not
  /// confirmed, so the slot is now empty. (#1026)
  clearedNotAdded,

  /// The radio took the new key, but the old key's message history, which
  /// the user chose to keep, could not be moved to it. (#1128)
  historyNotMoved,
}

/// What a channel key change does with the old key's message history. The
/// user is asked; history is never kept hidden (#1128).
enum KeyChangeHistory { keep, delete }

/// Result of [MeshCoreConnector.exportPrivateKey]. [identity] is
/// non-null only when [outcome] is [IdentityTransfer.ok]. (#578)
class IdentityExportResult {
  const IdentityExportResult(this.outcome, [this.identity]);

  final IdentityTransfer outcome;

  /// The 64-byte node identity. Secret material: never log it, never persist
  /// it outside a user-initiated export file.
  final Uint8List? identity;
}

class RepeaterBatterySnapshot {
  final int millivolts;
  final DateTime updatedAt;
  final String source;

  const RepeaterBatterySnapshot({
    required this.millivolts,
    required this.updatedAt,
    required this.source,
  });
}

class MeshCoreRadioStateSnapshot {
  final int freqHz;
  final int bwHz;
  final int sf;
  final int cr;
  final int txPowerDbm;

  const MeshCoreRadioStateSnapshot({
    required this.freqHz,
    required this.bwHz,
    required this.sf,
    required this.cr,
    required this.txPowerDbm,
  });
}

/// A full contact sync that delivered fewer contacts than the radio declared.
/// [declared] is null when the radio sent no total (older firmware).
class ContactSyncShortfall {
  final int? declared;
  final int received;
  final int keptLocally;

  /// Saved contacts the radio answered "not found" for (#764).
  final int confirmedGone;

  const ContactSyncShortfall({
    required this.declared,
    required this.received,
    required this.keptLocally,
    this.confirmedGone = 0,
  });
}

/// What the radio said when asked for one contact by key. (#762)
enum ContactKeyCheckResult { onRadio, notFound, unresolved }

/// How a contact add ended. A contact is kept only on [added]. [full] means
/// the add was not sent: on a full radio the firmware would overwrite a
/// contact to make room, so the user chooses what goes first. (#1028)
enum ContactAddOutcome { added, refused, noReply, notConnected, full }

/// How removing a contact from the radio ended. The app drops the contact
/// only on [removed]. (#1182)
enum ContactRemoveOutcome { removed, refused, noReply, notConnected }

class ContactRemoveResult {
  const ContactRemoveResult(this.outcome, {this.errCode});
  final ContactRemoveOutcome outcome;
  final int? errCode;
  bool get removed => outcome == ContactRemoveOutcome.removed;
}

/// How a prune ended: [removed] contacts went, then [failed] (if any) was
/// not removed, for the reason in [failure], and the run stopped. (#1182)
class ContactPruneResult {
  const ContactPruneResult(this.removed, {this.failed, this.failure});
  final int removed;
  final Contact? failed;
  final ContactRemoveResult? failure;
}

class ContactAddResult {
  const ContactAddResult(this.outcome, {this.errCode, this.name});
  final ContactAddOutcome outcome;

  /// The radio's error code when [outcome] is [ContactAddOutcome.refused].
  final int? errCode;

  /// The contact's name, when the add got as far as knowing it.
  final String? name;

  bool get added => outcome == ContactAddOutcome.added;
  bool get radioFull => errCode == errCodeTableFull;
}

/// Something the radio did to its contact table that the user has to know
/// about. Shown on the contacts screen until dismissed. (#1028)
class ContactTableNotice {
  const ContactTableNotice.full() : removedName = null;
  const ContactTableNotice.removed(String name) : removedName = name;

  /// The contact the radio removed to make room, or null when the radio is
  /// simply full.
  final String? removedName;
}

/// Why a factory reset was not sent. (#1054)
enum FactoryResetRefusal { notConnected }

/// Why a radio's message history was not deleted. (#1163)
enum HistoryWipeRefusal { notConnected, failed }

/// Where a factory reset stands, for the app-wide banner. (#1054)
enum FactoryResetStatus {
  /// Sent. Over BLE the radio's pairing is gone too, so the OS one must go.
  sentBle,
  sent,

  /// Sent, but deleting the radio's app data failed.
  deleteFailed,
}

class _PendingKeyCheck {
  final String keyHex;
  final DateTime startedAt;
  final Completer<ContactKeyCheckResult> done = Completer();
  Timer? timer;

  _PendingKeyCheck({required this.keyHex, required this.startedAt});
}

class MeshCoreConnector extends ChangeNotifier {
  // Message windowing to limit memory usage
  static const int _messageWindowSize = 200;

  MeshCoreConnectionState _state = MeshCoreConnectionState.disconnected;
  BluetoothDevice? _device;
  BluetoothCharacteristic? _rxCharacteristic;
  BluetoothCharacteristic? _txCharacteristic;
  String? _deviceDisplayName;
  String? _deviceId;
  BluetoothDevice? _lastDevice;
  String? _lastDeviceId;
  String? _lastDeviceDisplayName;
  bool _manualDisconnect = false;
  // The endpoint of the connection in progress, kept for the saved record
  // written once the radio answers (#1421).
  String? _tcpHost;
  int? _tcpPort;
  String? _usbPortName;
  LastConnection? _lastConnection;
  bool _lastConnectionLoaded = false;

  // Set when a manual BLE disconnect was never confirmed by the platform, so
  // the OS may still hold the radio and it stops advertising (#689/#697).
  // Cleared on the next connect, the next disconnect attempt, or UI dismiss.
  bool _bleReleaseUnconfirmed = false;
  bool get bleReleaseUnconfirmed => _bleReleaseUnconfirmed;
  void clearBleReleaseWarning() {
    if (!_bleReleaseUnconfirmed) return;
    _bleReleaseUnconfirmed = false;
    notifyListeners();
  }

  final MeshCoreUsbManager _usbManager = MeshCoreUsbManager();
  final LinuxBlePairingService _linuxBlePairingService =
      LinuxBlePairingService();
  StreamSubscription<Uint8List>? _usbFrameSubscription;
  final MeshCoreTcpConnector _tcpConnector = MeshCoreTcpConnector();
  MeshCoreTransportType _activeTransport = MeshCoreTransportType.bluetooth;

  final List<ScanResult> _scanResults = [];
  final List<ScanResult> _systemScanResults = [];

  // #570/#806: remoteIds surfaced via the systemDevices merge (OS-connected,
  // no live advertisement, so rssi is a sentinel not a signal). The scanner UI
  // (#809) groups and badges these instead of showing a signal bar.
  final Set<String> _systemConnectedIds = {};

  // #808: remoteIds a user-initiated attach proved are not MeshCore radios
  // (NUS discovery failed). Suppressed from the systemDevices merge. Loaded
  // from and persisted by the negative-memory store.
  final Set<String> _suppressedSystemDeviceIds = {};

  /// Whether [remoteId] in the scan list came from the systemDevices merge
  /// (OS-connected, not advertising). Such entries have no real rssi and must
  /// be shown as connected rather than with a signal bar (#570/#809).
  bool isSystemConnected(String remoteId) =>
      _systemConnectedIds.contains(remoteId);

  /// Whether a scan entry looks like a radio by its advertised/cached name.
  /// Used by the UI to split verified radios from other OS-connected devices
  /// (#809); the systemDevices merge itself keeps both (preserves #49).
  bool looksLikeRadioName(String name) =>
      MeshCoreUuids.matchesDeviceNamePrefix(name);
  final List<Contact> _contacts = [];
  bool _contactsFullLogged = false;
  final List<Contact> _discoveredContacts = [];
  final List<Channel> _channels = [];
  final Map<String, List<Message>> _conversations = {};

  /// The newest message of each conversation on disk, by contact key, read
  /// once on connect so a conversation list does not depend on which chats
  /// have been opened (#1414). Full history stays lazy.
  final Map<String, Message> _conversationPreviews = {};
  final Map<int, List<ChannelMessage>> _channelMessages = {};

  /// The channel PSK each slot's in-memory window was loaded under (null: the
  /// slot had not resolved, so the slot-index key was read). A confirmed sync
  /// reloads any slot whose channel differs from this, which the comparison
  /// against the saved list alone cannot see (#1163).
  final Map<int, String?> _windowPskHex = {};

  /// Last send timestamp (seconds) used per channel, to keep every channel
  /// send's `(ts, channel_idx)` key unique for 0xC6 correlation (#524).
  final Map<int, int> _lastChannelSendTsSecs = {};
  final List<String> _pendingChannelSentQueue = [];
  final List<_PendingCommandAck> _pendingGenericAckQueue = [];
  static const String _reactionSendQueuePrefix = '__reaction_send__';
  int _reactionSendQueueSequence = 0;
  final Set<String> _loadedConversationKeys = {};
  final Map<int, Set<String>> _processedChannelReactions =
      {}; // channelIndex -> Set of "targetHash_emoji_reactingSender"
  final Map<String, Set<String>> _processedContactReactions =
      {}; // contactPubKeyHex -> Set of "targetHash_emoji"
  final PendingReactions _pendingReactions = PendingReactions();

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  StreamSubscription<List<int>>? _notifySubscription;
  StreamSubscription<int>? _mtuSubscription;
  Timer? _notifyListenersTimer;
  Timer? _selfInfoRetryTimer;
  int _appStartRetryAttempt = 0;
  Timer? _reconnectTimer;
  Timer? _batteryPollTimer;
  Timer? _gpsLocationPollTimer;
  static const _gpsLocationPollInterval = Duration(minutes: 1);
  Timer? _radioStatsPollTimer;
  int _radioStatsPollRefCount = 0;
  final ValueNotifier<CompanionRadioStats?> radioStatsNotifier =
      ValueNotifier<CompanionRadioStats?>(null);
  final ReconnectPolicy _reconnectPolicy = ReconnectPolicy();

  /// True while the BLE connect in flight was started by the automatic retry,
  /// not by the user. A user connect may abandon it; it may not abandon a
  /// user's. (#997)
  bool _autoReconnectInFlight = false;

  /// True once the retry budget ran out, until the user connects again. (#997)
  bool _autoReconnectGaveUp = false;

  /// Bumped whenever a BLE connect starts or is abandoned. An attempt that
  /// finds it changed has been superseded and must stop touching shared state.
  int _connectGeneration = 0;
  bool _notifyListenersDirty = false;
  static const Duration _notifyListenersDebounce = Duration(milliseconds: 50);

  final StreamController<Uint8List> _receivedFramesController =
      StreamController<Uint8List>.broadcast();

  Uint8List? _selfPublicKey;
  String? _selfName;
  int? _currentTxPower;
  int? _maxTxPower;
  int? _currentFreqHz;
  int? _currentBwHz;
  int? _currentSf;
  int? _currentCr;
  bool? _clientRepeat;
  MeshCoreRadioStateSnapshot? _rememberedNonRepeatRadioState;
  int? _firmwareVerCode;
  // BLOCK_LIST (0xC2/0x03) streamed-dump accumulation (B3).
  List<String>? _blockDumpKeys;
  int? _blockDumpExpected;
  Timer? _blockListRetryTimer;
  bool _blockOffloadStoreFull = false;
  bool _blockDumpInFlight = false;
  final Set<String> _blockKeysTouchedDuringDump = {};
  // Caplog serial-capture download (0xC4) streamed reassembly (#430).
  Completer<CaplogDownload>? _caplogCompleter;
  CaplogReassembler? _caplogReassembler;
  bool _caplogAwaitingStart = false;
  Completer<CaplogAck>? _caplogAckCompleter;
  Completer<CaplogDeviceStatus>? _caplogStatusCompleter;
  // Node identity transfer (#578). Only one of each may be in flight.
  Completer<IdentityExportResult>? _identityExportCompleter;
  Completer<IdentityTransfer>? _identityImportCompleter;

  /// Outstanding 0xC6 packet-hash queries, keyed "ts_chan" so a reply matches
  /// its request without relying on ordering (#524).
  final Map<String, Completer<OffbandPktHash?>> _pendingPktHashCompleters = {};
  final CoreScopeService _coreScopeService = CoreScopeService();
  int _caplogChunks = 0; // CHUNK frames in the active download (diagnostic)
  String? _firmwareVersion;
  String? _deviceModel;
  int? _offbandCaps;

  /// Listeners for RESP_CODE_CLI_REPLY (29) frames (#882). The connector only
  /// routes; correlation and timeouts live in LocalCliService.
  final List<void Function(CliReply)> _cliReplyListeners = [];

  /// Registers [listener] for CLI replies; returns the detach callback.
  void Function() addCliReplyListenerForLocalCli(
    void Function(CliReply) listener,
  ) {
    _cliReplyListeners.add(listener);
    return () => _cliReplyListeners.remove(listener);
  }

  Classification? _classification;
  int? _offbandCaps2;
  bool? _femLnaEnabled;

  /// The `0xC5` `0x1C` capability advert for THIS radio (#1095).
  ///
  /// Tags accumulate across `TAG_CONTINUE` rounds, so this is the merged view
  /// and not just the last frame. Null until a reply arrives.
  OffbandCapabilityAdvert? _capabilityAdvert;
  CapabilityAdvertState _advertState = CapabilityAdvertState.unknown;

  /// A zero-payload `0x1C` request is in flight.
  ///
  /// Needed because `[0xC5][0x7F][0x05]` names no sub-code. The refusal is
  /// claimed as "this radio predates the advert" only while this is set and no
  /// device-UI WRITE is outstanding, so an error belonging to a write is never
  /// stolen from it.
  bool _advertRequestOutstanding = false;
  int _advertContinuationRound = 0;
  final Map<int, Uint8List> _advertTags = {};

  /// Introduction settings as this radio last reported them (#1388). Cleared on
  /// disconnect: the radio resets the signal flag on every new connection, so a
  /// value carried across one would claim an opt-in that no longer exists.
  DmIntroSettings? _dmIntroSettings;

  /// Whether the opt-in write has been sent on THIS connection. One per
  /// connection, because the radio's flag resets with the connection.
  bool _dmIntroOptInSent = false;

  /// The Queen City Con switch as this radio last reported it (#1466). Null
  /// until it answers; never "off" by default.
  bool? _conferenceOn;

  /// The value the outstanding SET asked for, so a reply whose re-read value
  /// differs is shown as the radio keeping it, not as success.
  bool? _conferenceRequested;

  /// What the last SET on this screen visit reported. Cleared when the screen
  /// re-reads the switch, so an old result never sits under a fresh read.
  ConferenceSetOutcome? _conferenceLastSet;

  /// Senders waiting on THIS radio for the user to accept them, keyed by
  /// public key hex. Driven entirely by `0x23` INTRO_INBOUND (#1401).
  final Map<String, IntroInboundReport> _introRequests = {};

  /// Keys shown as requests that this sweep has not yet confirmed.
  ///
  /// The sweep is the radio's complete list, so anything it does not mention
  /// has ended while we were away: an expiry, a decline from another client,
  /// or a reboot that lost the queue. Those are dropped at the end marker.
  final Set<String> _introRequestsUnconfirmed = {};

  /// Request keys the user has already been alerted about, loaded per radio.
  /// Survives a reconnect so a sweep's re-offer does not alert twice (#1410).
  final Set<String> _introRequestsAnnounced = {};
  final IntroRequestAnnouncedStore _introRequestAnnouncedStore =
      IntroRequestAnnouncedStore();

  /// Threads the user closed off the DMs list, by contact key (#1425).
  ///
  /// Closing hides the thread, it does not delete it: the history stays on
  /// disk and the chat still opens from Contacts. A new message in the thread
  /// clears the flag, in [_addMessage].
  final Set<String> _closedThreads = {};
  final ClosedThreadStore _closedThreadStore = ClosedThreadStore();

  /// Every closed-thread write, in order, starting with the connect-time read.
  ///
  /// Two things made a plain `save` lose data. A close while the read was
  /// still in flight wrote a set the read had not merged into yet, dropping
  /// every thread already closed on disk. And two closes in a row raced, so
  /// whichever write finished last won even if it carried the older set.
  /// Chaining fixes both: each write waits for the one before it, and the set
  /// is serialized when the write runs, not when it was asked for (#1425).
  Future<void> _closedThreadWrites = Future<void>.value();

  /// Whether the connect-time read landed. Until it has, memory is not the
  /// truth: writing would persist a set missing everything on disk.
  bool _closedThreadsLoaded = false;

  Future<void> _readClosedThreads() async {
    _closedThreadsLoaded = false;
    _closedThreads.clear();
    try {
      _closedThreads.addAll(await _closedThreadStore.load());
      _closedThreadsLoaded = true;
    } catch (e) {
      // Left unloaded on purpose: a write now would persist an empty set over
      // whatever is on disk.
      appLogger.warn('Could not read the closed threads: $e');
    }
  }

  Future<void> _persistClosedThreads() {
    // The radio this write belongs to, captured now. The chained callback runs
    // later, and `save` reads the store's key when it runs, so a write queued
    // on one radio would otherwise land under the next radio's key and wipe
    // its list (#853).
    final radioKeyHex = selfPublicKeyHex;
    _closedThreadWrites = _closedThreadWrites
        .then((_) async {
          if (!_closedThreadsLoaded) {
            appLogger.warn(
              'Closed threads were never read; not writing over them.',
            );
            return;
          }
          if (radioKeyHex != selfPublicKeyHex) return;
          await _closedThreadStore.save(Set<String>.from(_closedThreads));
        })
        .catchError((Object e) {
          appLogger.warn('Could not save the closed threads: $e');
        });
    return _closedThreadWrites;
  }

  /// Keys announced but not yet put in front of the user inside the app.
  ///
  /// Deliberately in arrival order and deliberately not a Set: the banner is
  /// about what just happened, and showing two senders in the order they
  /// asked is the only thing the order has to carry.
  final List<String> _introRequestsToBanner = [];

  /// Senders waiting on this radio for the user to accept them.
  ///
  /// Empty on a radio that does not advertise introductions, and empty until
  /// the radio's sweep arrives after the opt-in. **The names in here are not
  /// verified identities**: a signature proves the key owns the name, not that
  /// the name is true, so whatever renders them shows key context beside them
  /// (#645, #751).
  List<IntroInboundReport> get introRequests =>
      List.unmodifiable(_introRequests.values);

  /// True of the radio's own placeholder for a sender its pending list has
  /// forgotten: `intro-` and six hex digits. The one name we know is the
  /// radio's invention rather than anything a sender signed.
  ///
  /// Deliberately NOT matched against Keymind's `Unknown XXYYZZ`, which is a
  /// name a sender can really sign and so is a claim like any other.
  static final RegExp _introFallbackName = RegExp(r'^intro-[0-9A-Fa-f]{6}$');

  @visibleForTesting
  static bool isIntroFallbackNameForTest(String name) =>
      _introFallbackName.hasMatch(name);

  /// `0xC5 0x23`: a sender is waiting on this radio, or the sweep has ended.
  void _handleIntroInbound(IntroInbound inbound) {
    if (!supportsDmIntro) {
      _appDebugLogService?.warn(
        'Inbound-introduction report ignored: this radio does not advertise '
        'DM introductions',
        tag: 'DeviceUI',
      );
      return;
    }

    switch (inbound) {
      case IntroInboundSweepStart():
        // The sweep that follows is the complete list of who is still held, so
        // what is on screen is unconfirmed until this sweep names it. Marked
        // here rather than at the `0x1F` echo (#1473): the marker belongs to
        // the sweep, so it cannot be set by a settings reply that arrives for
        // another reason, and cannot be missed when one does not.
        _introRequestsUnconfirmed
          ..clear()
          ..addAll(_introRequests.keys);
        _appDebugLogService?.info(
          'intro sweep starting: ${_introRequestsUnconfirmed.length} shown '
          'request(s) awaiting confirmation',
          tag: 'DeviceUI',
        );

      case IntroInboundSweepEnd():
        final dropped = _introRequestsUnconfirmed.length;
        for (final key in _introRequestsUnconfirmed) {
          _introRequests.remove(key);
          _forgetAnnouncedRequest(key);
        }
        _introRequestsUnconfirmed.clear();
        _appDebugLogService?.info(
          'intro sweep complete: ${_introRequests.length} waiting'
          '${dropped == 0 ? '' : ', $dropped no longer held'}',
          tag: 'DeviceUI',
        );
        notifyListeners();

      case IntroInboundSender(:final report):
        final key = pubKeyToHex(report.publicKey);
        _introRequestsUnconfirmed.remove(key);

        if (report.isClear) {
          final had = _introRequests.remove(key) != null;
          // No longer held, so a later request from this sender is a new
          // event and deserves its own alert.
          _forgetAnnouncedRequest(key);
          _appDebugLogService?.info(
            'intro request cleared for ${key.substring(0, 12)}…'
            '${had ? '' : ' (was not shown)'}',
            tag: 'DeviceUI',
          );
          if (had) notifyListeners();
          return;
        }

        // Keep a real name over the radio's fallback: once the radio's pending
        // list forgets a sender it can only offer `intro-XXYYZZ`, and
        // replacing a signed name with that loses the only thing the user had
        // to go on (plan section 3c).
        final existing = _introRequests[key];
        final useExistingName =
            existing != null &&
            _introFallbackName.hasMatch(report.name) &&
            !_introFallbackName.hasMatch(existing.name);

        _introRequests[key] = useExistingName
            ? IntroInboundReport(
                publicKey: report.publicKey,
                held: report.held,
                name: existing.name,
              )
            : report;
        _appDebugLogService?.info(
          'intro request: $report${useExistingName ? ' (kept known name)' : ''}',
          tag: 'DeviceUI',
        );
        _announceIntroRequest(key, _introRequests[key]!);
        notifyListeners();
    }
  }

  /// Tell the user once that a stranger is waiting on them.
  ///
  /// Without this the request only existed on the DMs screen, so it was found
  /// by happening to look (#1410). The radio re-offers every sender it still
  /// holds after a full sync, so the announced keys are persisted per radio:
  /// the alert is a once-per-sender event, while the row on the screen is what
  /// persists.
  void _announceIntroRequest(String keyHex, IntroInboundReport report) {
    if (_introRequestsAnnounced.contains(keyHex)) return;
    _introRequestsAnnounced.add(keyHex);
    _introRequestsToBanner.add(keyHex);
    introRequestAlertProbeForTest?.call(keyHex, report.name);
    unawaited(
      _introRequestAnnouncedStore.save(_introRequestsAnnounced).catchError((
        Object e,
      ) {
        // A failed write means one repeat alert after a reconnect, which
        // is better than dropping the alert that is the point of this.
        _appDebugLogService?.warn(
          'Could not record the announced request: $e',
          tag: 'DeviceUI',
        );
      }),
    );

    final settings = _appSettingsService?.settings;
    if (settings == null) return;
    if (!settings.notificationsEnabled || !settings.notifyOnNewMessage) return;

    unawaited(
      _notificationService
          .showMessageNotification(
            contactName: report.name,
            message: 'wants to message you',
            contactId: keyHex,
            badgeCount: dmsBadgeCount,
          )
          .catchError((Object e) {
            _appDebugLogService?.error(
              'Failed to notify a waiting message request: $e',
              tag: 'DeviceUI',
            );
          }),
    );
  }

  /// Drop a key from the announced set, so the same sender asking again later
  /// is alerted again rather than arriving silently.
  void _forgetAnnouncedRequest(String keyHex) {
    if (!_introRequestsAnnounced.remove(keyHex)) return;
    unawaited(
      _introRequestAnnouncedStore.save(_introRequestsAnnounced).catchError((
        Object e,
      ) {
        _appDebugLogService?.warn(
          'Could not forget the announced request: $e',
          tag: 'DeviceUI',
        );
      }),
    );
  }

  @visibleForTesting
  Set<String> get announcedRequestsForTest => _introRequestsAnnounced;

  /// True while a request is waiting to be shown inside the app.
  bool get hasIntroRequestBanner => _introRequestsToBanner.isNotEmpty;

  /// The requests to put in front of the user now, emptying the queue.
  ///
  /// Taking them is what marks them shown, so a banner is shown once even
  /// though the row on the DMs screen stays until it is answered. Anything no
  /// longer held is dropped rather than announced: a sender who was declined
  /// or whose request expired while the app was in the background must not
  /// surface as news on the way back.
  List<IntroInboundReport> takeIntroRequestBanners() {
    final taken = <IntroInboundReport>[];
    for (final key in _introRequestsToBanner) {
      final report = _introRequests[key];
      if (report != null) taken.add(report);
    }
    _introRequestsToBanner.clear();
    return taken;
  }

  /// Puts back banners that could not be shown, so they are shown later.
  ///
  /// Taking is what marks a request announced in the app, and the show can
  /// still fail after the take: there may be no Overlay to put it in. Without
  /// this that request is never announced again, because the once-per-sender
  /// guard has already counted it.
  void requeueIntroRequestBanners(List<IntroInboundReport> reports) {
    if (reports.isEmpty) return;
    _introRequestsToBanner.insertAll(
      0,
      reports.map((r) => pubKeyToHex(r.publicKey)),
    );
  }

  /// What the DMs tab's dot counts: unread direct messages plus the requests
  /// waiting on a decision.
  ///
  /// The unread total alone is blind to requests, because a held introduction
  /// is neither a contact nor a message and so appears in no unread map
  /// (#1410).
  int get dmsBadgeCount =>
      getTotalContactsUnreadCount() + _introRequests.length;

  ButtonMatrix? _buttonMatrix;
  String? _lastDeviceUiSuppression;
  DeviceNotifyScope? _deviceNotifyScope;
  AlertOutput? _alertOutput;
  String? _deviceUiError;
  DeviceUiSurface? _deviceUiErrorSurface;
  DeviceUiSurface? _pendingDeviceUiWrite;
  GpsModeState? _gpsModeState;
  final Map<int, ChannelTune> _channelTunes = {};

  /// Slot index to the radio's own notify mode for that channel (#544).
  /// Written only from a device reply, and cleared per radio like every other
  /// device-UI surface. Slot-derived state: #1061's identity diff must reset
  /// it when a slot's PSK changes, or it describes the wrong channel.
  // #1060/#544: keyed by channel PSK hex, NOT by slot index. The wire is
  // slot-addressed, but a slot is not an identity: when a channel moves slots
  // (wipe + re-import, manual reorder) a slot-keyed mode follows the SLOT and
  // lands on whatever channel now sits there. That is how a channel set to
  // None started chirping again. The slot is resolved at the wire edge only,
  // and everything the client holds or shows is keyed by PSK, matching the
  // app's own `channelNotifyModesByRadio` (#848) and PSK-keyed history (#194).
  final Map<String, RadioChannelNotify> _channelNotifyModes = {};
  final Map<ToneEvent, EventToneState> _eventTones = {};
  final Map<int, TuneSlotInfo> _tuneSlots = {};
  ScreenSettingsState? _screenSettings;
  bool? _ledEnabled;
  DisplayMode? _displayMode;
  int? _displayRotation;
  bool _tuneSlotTransferActive = false;
  final List<_DeviceUiWaiter> _deviceUiWaiters = [];
  int _pathHashByteWidth = 1;
  CompanionRadioStats? _latestRadioStats;
  Stopwatch? _airtimeBumpStopwatch;
  int _prevTotalAirSecs = 0;
  int? _batteryMillivolts;
  double? _selfLatitude;
  double? _selfLongitude;
  final List<DirectRepeater> _directRepeaters = List.empty(growable: true);
  final List<Uint8List> _unheardRepeaterPrefixes = [];
  bool _isLoadingContacts = false;
  bool _hasLoadedContacts = false;
  bool _isLoadingChannels = false;
  bool _hasLoadedChannels = false;
  TimeoutPredictionService? _timeoutPredictionService;
  TranslationService? _translationService;
  // Intentionally global (not per-contact): tracks overall network activity.
  // Frequent RX from any source indicates a busy network with more collisions.
  DateTime _lastRxTime = DateTime.now();
  DateTime _lastRadioRxTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastContactMsgRxTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastChannelMsgRxTime = DateTime.fromMillisecondsSinceEpoch(0);
  static const int _radioQuietMs = 3000;
  static const int _radioQuietMaxWaitMs = 3000;

  /// When companion radio stats are unavailable, keep the legacy fixed backoff.
  static const int _contactMsgBackoffFallbackMs = 5000;
  static const int _contactMsgBackoffMinMs = 500;
  static const int _contactMsgBackoffMaxMs = 15000;
  int _pollingInterval = 30;
  bool _batteryRequested = false;
  bool _awaitingSelfInfo = false;
  bool _hasReceivedDeviceInfo = false;

  /// This connection's device info has said how many channel slots the radio
  /// has, on every transport ([_hasReceivedDeviceInfo] is set only where the
  /// initial sync is gated on it). (#1128)
  bool _slotCountKnown = false;
  // Initial sync is serialized for predictable progress. Firmware exposes one
  // FIFO queued-message stream, so direct/room frames are buffered until after
  // contacts are known.
  bool _pendingInitialChannelSync = false;
  bool _pendingInitialContactsSync = false;
  bool _pendingInitialQueuedMessageSync = false;
  bool _bleInitialSyncStarted = false;
  bool _webInitialHandshakeRequestSent = false;
  int _autoAddMaxHops = 0;
  int _manualAddContactsRaw = 0;
  bool _autoAddUsers = false;
  bool _autoAddRepeaters = false;
  bool _autoAddRoomServers = false;
  bool _autoAddSensors = false;
  bool _overwriteOldest = false;
  bool _manualAddContacts = false;
  int _telemetryModeBase = 0;
  int _telemetryModeLoc = 0;
  int _telemetryModeEnv = 0;
  int _advertLocPolicy = 0;
  int _multiAcks = 0;

  static const int _defaultMaxContacts = 350;
  static const int _defaultMaxChannels = 40;
  int _maxContacts = _defaultMaxContacts;
  int _maxChannels = _defaultMaxChannels;

  /// The radio's configured BLE pairing pin from device info (#1100).
  /// 0 = the firmware build default (on display builds that means a random
  /// per-session pin shown on the device). Null until a device-info frame
  /// long enough to carry it arrives.
  int? _deviceBlePin;
  int? get deviceBlePin => _deviceBlePin;
  int? _contactSyncTotal;
  int _contactSyncReceived = 0;
  bool _contactSyncUsesSinceFilter = false;
  // A full sync never clears the local list. It records which contacts the
  // radio delivered, and only a complete sync (received == declared) may drop
  // the ones it did not. A short sync once replaced the owner's 350 saved
  // contacts with the 106 the radio sent (#660, #668).
  bool _contactSyncIsFull = false;
  int? _contactSyncDeclaredTotal;
  final Set<String> _contactSyncDeliveredKeys = {};
  bool _contactSyncDecisionPending = false;
  // Forced resync (#703): after a short full sync the app waits for the link to
  // settle, syncs again (at most [contactSyncMaxFullStreams] full syncs per
  // connection, owner decision), then asks the radio by key for each saved
  // contact still missing. Only a contact the radio answers "not found" for is
  // ever removed by it. All of this is per connection: a disconnect or radio
  // switch bumps [_recoveryRun] and drops it.
  static const int contactSyncMaxFullStreams = 3;
  static const Duration defaultContactRecoverySettle = Duration(seconds: 10);
  static const Duration defaultContactKeyCheckGap = Duration(milliseconds: 250);
  @visibleForTesting
  Duration contactRecoverySettle = defaultContactRecoverySettle;
  @visibleForTesting
  Duration contactKeyCheckGap = defaultContactKeyCheckGap;
  int _contactFullStreams = 0;
  int _recoveryRun = 0;
  String? _recoveryRadioKey;
  final Set<String> _recoveryDelivered = {};
  final Set<String> _recoveryGone = {};
  int? _recoveryDeclared;
  DateTime? _recoveryWaitingSince;
  bool _recoveryCheckingKeys = false;
  static const Duration contactRecoveryMaxWait = Duration(minutes: 2);
  Timer? _recoverySettleTimer;
  DateTime _lastRadioFrameAt = DateTime.fromMillisecondsSinceEpoch(0);
  ContactSyncShortfall? _contactSyncShortfall;
  // One contact request at a time: the firmware refuses a second
  // CMD_GET_CONTACTS mid-stream with ERR_CODE_BAD_STATE. A request made while
  // one runs is queued and sent after END. A request with no contact frames
  // for [contactRequestStaleAfter] is treated as lost so a missing END cannot
  // block every later refresh (#672, owner decision on the 30 s value).
  static const Duration contactRequestStaleAfter = Duration(seconds: 30);
  bool _contactRequestInFlight = false;
  bool _contactStreamStarted = false;
  DateTime _contactRequestLastActivity = DateTime.fromMillisecondsSinceEpoch(0);
  ({int? since, bool preserveExisting})? _queuedContactRequest;
  Timer? _contactRequestWatchdog;
  // One CMD_GET_CONTACT_BY_KEY check at a time. Its NOT_FOUND reply carries no
  // key, so the check only trusts one that nothing else could own: see
  // [_notFoundIsForKeyCheck]. (#762)
  _PendingKeyCheck? _pendingKeyCheck;
  DateTime? _untrackedByKeyAt;

  @visibleForTesting
  Duration contactKeyCheckTimeout = const Duration(seconds: 5);

  @visibleForTesting
  Duration contactAddReplyTimeout = const Duration(seconds: 5);

  @visibleForTesting
  set maxContactsForTest(int value) => _maxContacts = value;

  ContactTableNotice? _contactTableNotice;
  ContactTableNotice? get contactTableNotice => _contactTableNotice;

  /// True once the radio has shown its contact table is full on this
  /// connection, until a confirmed removal frees a slot. While true a new
  /// contact is not sent to the radio. (#1028)
  bool _radioContactsFull = false;
  bool get radioContactsFull => _radioContactsFull;

  /// Keys added on this connection. Never offered for pruning: a contact
  /// just added by key has no heard time yet and would read as stale. (#1182)
  final Set<String> _addedThisConnection = {};

  void dismissContactTableNotice() {
    if (_contactTableNotice == null) return;
    _contactTableNotice = null;
    notifyListeners();
  }

  @visibleForTesting
  DateTime Function() contactSyncClock = DateTime.now;
  bool _isSyncingQueuedMessages = false;
  bool _deferQueuedContactMessagesUntilContacts = false;
  bool _isProcessingDeferredQueuedContactMessages = false;
  bool _queuedMessageSyncInFlight = false;
  final List<Uint8List> _deferredQueuedContactMessageFrames = [];
  bool _pendingQueueSync = false;
  Timer? _queueSyncTimeout;
  int _queueSyncRetries = 0;
  static const int _maxQueueSyncRetries = 3;
  static const int _queueSyncTimeoutMs = 5000; // 5 second timeout
  // Serializes path operations (setContactPath/clearContactPath) to prevent
  // interleaved async calls from leaving in-memory state inconsistent with device.
  Future<void> _pathOpLock = Future.value();
  Map<String, String>? _currentCustomVars;

  /// Maps repeater pubkey-prefix hex (12 hex chars = first 6 bytes) → the
  /// repeater's RTC clock at the moment of the most recent successful login.
  /// Reported by firmware in the login-success push frame at byte offset 8.
  final Map<String, DateTime> _repeaterLoginClocks = {};

  // Channel syncing state (sequential pattern)
  bool _isSyncingChannels = false;

  /// Completes when the running channel sync ends: true if every slot was
  /// read, false if it failed. Null when no sync is running (#1163).
  Completer<bool>? _channelSyncDone;
  bool _channelSyncInFlight = false;
  Timer? _channelSyncTimeout;
  Timer? _channelsChangedDebounce;
  Timer? _advertReconcileDebounce;
  int _channelSyncRetries = 0;
  int _nextChannelIndexToRequest = 0;
  int _totalChannelsToRequest = 0;
  List<Channel> _previousChannelsCache = [];
  static const int _maxChannelSyncRetries = 3;

  // #1062: fail-closed channel sync. A slot the device never answered for is
  // UNKNOWN: tracked here, surfaced to the UI, and never backfilled from a
  // previous list (that backfill is how a stale slot map misrouted
  // notifications and conversations, #1060).
  final Set<int> _unconfirmedChannelSlots = {};

  /// Device slots this connection's sync could not confirm. Non-empty means
  /// the channel list has holes the UI must surface (#1062).
  Set<int> get unconfirmedChannelSlots =>
      Set.unmodifiable(_unconfirmedChannelSlots);

  // #1060: slots the device answered for with an ERASED record (all-0xFF).
  // The device answering is not the same as the device having a channel: a
  // reflash or a wipe leaves readable garbage, not silence. These are refused
  // rather than adopted, and their presence blocks the cached-list overwrite
  // below, because a cached list the user can still see is better data than
  // erased flash.
  final Set<int> _erasedChannelSlots = {};

  /// Device slots that answered with an erased record on the latest sync.
  /// Non-empty means the radio lost channel storage and the client is holding
  /// its own cached list instead (#1060).
  Set<int> get erasedChannelSlots => Set.unmodifiable(_erasedChannelSlots);

  /// True when the radio reported erased slots and the client therefore kept a
  /// cached channel list the radio no longer has. The UI offers a restore.
  bool get canRestoreChannelsToRadio =>
      _erasedChannelSlots.isNotEmpty &&
      _cachedChannels.any((c) => !c.isUnusable);

  // #1062: ingress barrier. Live channel traffic is held while this
  // connection's channel list is not yet synced, then flushed, so a message
  // is never filed against a guessed slot map. Held MESSAGE frames are keyed
  // by the radio that delivered them (#1063 review): they survive reconnects
  // because the radio already popped them, but a switch to a DIFFERENT radio
  // must not flush them into its conversations. A parked radio's frames flush
  // when that radio next completes a sync; '' holds frames from before the
  // connection identified itself and is adopted by the next flush.
  bool _channelListSynced = false;
  final Map<String, List<Uint8List>> _heldChannelMsgFramesByRadio = {};
  List<Uint8List> get _heldChannelMsgFrames =>
      _heldChannelMsgFramesByRadio.putIfAbsent(selfPublicKeyHex, () => []);
  final List<Uint8List> _heldRawChannelFrames = [];
  static const int _maxHeldChannelFrames = 64;

  /// Human-readable per-slot identity changes found by the latest completed
  /// sync (old name -> new name). Surfaced once by the channels screen (#1062).
  final List<String> _slotIdentityChanges = [];
  List<String> get slotIdentityChanges =>
      List.unmodifiable(_slotIdentityChanges);

  /// User dismissed the slot-identity-change notice (#1062).
  void acknowledgeSlotIdentityChanges() {
    _slotIdentityChanges.clear();
    notifyListeners();
  }

  static const int _channelSyncTimeoutMs = 2000; // 2 second timeout per channel
  static const Duration _batteryPollInterval = Duration(seconds: 120);

  // Services
  MessageRetryService? _retryService;
  PathHistoryService? _pathHistoryService;
  MeshTopologyService? _topologyService;
  AppSettingsService? _appSettingsService;
  BlockService? _blockService;
  BackgroundService? _backgroundService;
  final NotificationService _notificationService = NotificationService();
  BleDebugLogService? _bleDebugLogService;
  AppDebugLogService? _appDebugLogService;
  final ChannelMessageStore _channelMessageStore = ChannelMessageStore();
  final MessageStore _messageStore = MessageStore();
  final ChannelOrderStore _channelOrderStore = ChannelOrderStore();
  final ChannelSettingsStore _channelSettingsStore = ChannelSettingsStore();
  final ChannelRegionScopeStore _channelRegionScopeStore =
      ChannelRegionScopeStore();
  final ContactSettingsStore _contactSettingsStore = ContactSettingsStore();

  /// Custom names by pubkey hex, the in-memory mirror of what
  /// `contact_settings_store` holds. (#750)
  ///
  /// Needed because `contact_store` deliberately does not persist the custom
  /// name: that record is rebuilt from radio contact-sync data, so a save
  /// after a sync would wipe it. The cost of keeping it out of there is that
  /// the live `Contact` objects have to be reattached to it, which is what
  /// [_withCustomName] does at every path that rebuilds one.
  final Map<String, String> _customNames = {};

  final ContactStore _contactStore = ContactStore();
  final ContactDiscoveryStore _discoveryContactStore = ContactDiscoveryStore();
  final ChannelStore _channelStore = ChannelStore();
  final UnreadStore _unreadStore = UnreadStore();

  /// Injected from `main()`, because `StorageService` is shared with
  /// `PathHistoryService` and `TimeoutPredictionService` and so cannot be
  /// owned here like the stores above.
  ///
  /// Needed since #854 and #856: path history and delivery observations are
  /// per-radio now, so this service needs the device key on connect like
  /// every other per-radio store.
  StorageService? storageService;
  List<Channel> _cachedChannels = [];
  final Map<int, bool> _channelCyr2LatEnabled = {};
  final Map<int, String?> _channelCyr2LatProfileId = {};
  bool _lastSentWasCliCommand =
      false; // Track if last sent message was a CLI command
  final Map<String, bool> _contactCyr2LatEnabled = {};
  final Map<String, String?> _contactCyr2LatProfileId = {};
  final Set<String> _knownContactKeys = {};
  final Map<String, int> _contactUnreadCount = {};
  final Map<String, RepeaterBatterySnapshot> _repeaterBatterySnapshots = {};
  bool _unreadStateLoaded = false;
  int _cachedContactsUnreadTotal = 0;
  int _cachedChannelsUnreadTotal = 0;
  final Map<String, _RepeaterAckContext> _pendingRepeaterAcks = {};
  String? _activeContactKey;
  int? _activeChannelIndex;
  List<int> _channelOrder = [];

  int _storageUsedKb = -1;
  int _storageTotalKb = -1;

  // Getters
  MeshCoreConnectionState get state => _state;
  BluetoothDevice? get device => _device;

  /// Largest frame (in bytes) the active transport can write in a single
  /// operation. BLE caps one characteristic write at ATT_MTU - 3 (ATT opcode +
  /// handle); a device that negotiates a smaller MTU than [maxFrameSize] assumes
  /// would otherwise reject a max-length message and wedge the send path (#395).
  /// USB/TCP have no such per-write cap, so they take the full [maxFrameSize].
  int get effectiveMaxFrameSize => resolveFrameBudget(
    transport: _activeTransport,
    isWeb: PlatformInfo.isWeb,
    mtuNow: _device?.mtuNow ?? 0,
  );

  /// Writes the composer's actual byte budget to the app log.
  ///
  /// #592 was about this number, and until #793 it was the one thing the log
  /// never recorded. We had Windows BLE logs back to August proving MTU 247,
  /// and hundreds of Android sessions, and not one of them could evidence
  /// whether the composer was usable: the log showed what was sent, never the
  /// limit the field applied. A log reading `channel=0` beside a user saying
  /// the keyboard is dead is a diagnosis; without it that is a guess.
  ///
  /// Derived from the same functions the composers call, never reimplemented,
  /// so the log cannot drift away from the behaviour it is describing.
  ///
  /// Logs the name's LENGTH, never the name. The length is the whole of what
  /// the budget depends on (the channel budget subtracts a `"<name>: "`
  /// prefix), and these logs get attached to public issues. A radio name is
  /// usually an amateur callsign, which is publicly resolvable to a real name
  /// and address, so it has no business in a file we ask users to upload
  /// (CLAUDE-BASE, redaction discipline).
  ///
  /// Called whenever an INPUT to the budget changes: the MTU, and the self
  /// name. Both matter and they arrive at different times, the name only in
  /// SELF_INFO well after the first MTU event, so logging on the MTU alone
  /// would report a budget computed from a null name. That is not a harmless
  /// gap: `_senderNameBytes(null)` returns the 31-byte maximum, so the early
  /// line would understate the real channel budget.
  ///
  /// Not per keystroke or per send: diagnostics must not become the outage
  /// (SAFELANE 11 rule 10).
  void _logComposerBudget(String reason) {
    final frame = effectiveMaxFrameSize;
    final name = selfName;
    final dm = maxContactMessageBytes(maxFrameBytes: frame);
    final channel = maxChannelMessageBytes(name, maxFrameBytes: frame);
    _appDebugLogService?.info(
      'composer budget ($reason): frame=$frame dm=$dm channel=$channel '
      'transport=${_activeTransport.name} '
      'nameLen=${name?.length ?? -1}'
      '${isComposerBudgetUsable(channel) ? '' : '  <-- CHANNEL COMPOSER UNUSABLE'}',
      tag: 'BLE Connect',
    );
  }

  /// The frame-budget decision, as a pure function of its three inputs.
  ///
  /// Extracted from [effectiveMaxFrameSize] so every branch is reachable from a
  /// VM test. In particular the web branch is not otherwise testable at all:
  /// `kIsWeb` is a compile-time constant, so a VM test can never enter it, and
  /// CI runs the suite on the VM only. This getter decides the composer's byte
  /// budget on every platform and had collapsed it to zero on three of them
  /// (#592, #686, #717, #718), so it is pinned by test rather than by comment.
  ///
  /// [mtuNow] is 0 when no device is attached.
  @visibleForTesting
  static int resolveFrameBudget({
    required MeshCoreTransportType transport,
    required bool isWeb,
    required int mtuNow,
  }) {
    if (transport != MeshCoreTransportType.bluetooth) {
      return maxFrameSize;
    }
    // Web Bluetooth exposes no ATT MTU to page script: there is no API for it,
    // so mtuNow can only ever be the 23-byte default and the floor below would
    // cap every composer at 0-4 bytes forever (#718, the #592 symptom).
    //
    // The floor exists because a raw single characteristic write larger than
    // the PDU is rejected and wedges the send path (#395). That failure mode is
    // not reachable here: the browser owns fragmentation, and the Web Bluetooth
    // spec caps one write at 512 bytes, rejecting anything larger with
    // InvalidModificationError. maxFrameSize (172) is well inside that, so the
    // write cannot be oversized no matter what the link negotiated.
    if (isWeb) {
      return maxFrameSize;
    }
    // ATT_MTU 23 is the BLE minimum; a single write then carries 23 - 3 = 20
    // bytes. An unknown MTU must fall back to that floor, never [maxFrameSize],
    // defaulting an unknown link to the largest size would authorize an
    // oversized write (#395 review).
    const minWritable = 20;
    if (mtuNow <= 0) return minWritable;
    final writable = mtuNow - 3;
    if (writable >= maxFrameSize) return maxFrameSize;
    return writable < minWritable ? minWritable : writable;
  }

  String? get deviceId => _deviceId;
  String get deviceIdLabel => _deviceId ?? 'Unknown';

  MeshCoreTransportType get activeTransport => _activeTransport;
  String? get activeUsbPort => _usbManager.activePortKey;
  String? get activeUsbPortDisplayLabel => _usbManager.activePortDisplayLabel;
  bool get isUsbTransportConnected =>
      _state == MeshCoreConnectionState.connected &&
      _activeTransport == MeshCoreTransportType.usb;
  bool get isAutoReconnectScheduled =>
      _shouldAutoReconnect && (_reconnectTimer?.isActive ?? false);

  /// An automatic retry is scheduled or in flight. (#997)
  bool get isAutoReconnecting =>
      _autoReconnectInFlight || isAutoReconnectScheduled;
  int get autoReconnectAttempt => _reconnectPolicy.attempts;
  int get autoReconnectMaxAttempts => _reconnectPolicy.maxAttempts;
  bool get autoReconnectGaveUp => _autoReconnectGaveUp;

  /// The radio the automatic retry is aimed at, for the status bar.
  String? get autoReconnectTargetName => _lastDeviceDisplayName;
  String? get activeTcpEndpoint => _tcpConnector.activeEndpoint;
  bool get isTcpTransportConnected =>
      _state == MeshCoreConnectionState.connected &&
      _activeTransport == MeshCoreTransportType.tcp;

  String get deviceDisplayName {
    if (_selfName != null && _selfName!.isNotEmpty) {
      return _selfName!;
    }
    final platformName = _device?.platformName;
    if (platformName != null && platformName.isNotEmpty) {
      return platformName;
    }
    if (_deviceDisplayName != null && _deviceDisplayName!.isNotEmpty) {
      return _deviceDisplayName!;
    }
    return 'Unknown Device';
  }

  List<ScanResult> get scanResults => List.unmodifiable(_scanResults);
  List<Contact> get contacts {
    final selfKey = _selfPublicKey;
    if (selfKey == null) {
      return List.unmodifiable(_contacts);
    }
    return List.unmodifiable(
      _contacts.where((contact) => !listEquals(contact.publicKey, selfKey)),
    );
  }

  List<Contact> get allContacts => List.unmodifiable([
    ..._contacts,
    ..._discoveredContacts.where(
      (c) => !c.isActive && c.publicKeyHex != selfPublicKeyHex,
    ),
  ]);

  List<Contact> get allContactsUnfiltered =>
      List.unmodifiable([..._contacts, ..._discoveredContacts]);

  List<Contact> get discoveredContacts {
    return List.unmodifiable(_discoveredContacts);
  }

  List<Channel> get channels => List.unmodifiable(_channels);
  bool get isConnected => _state == MeshCoreConnectionState.connected;
  bool get isLoadingContacts => _isLoadingContacts;
  bool get hasLoadedContacts => _hasLoadedContacts;
  bool get isLoadingChannels => _isLoadingChannels;
  bool get hasLoadedChannels => _hasLoadedChannels;
  Stream<Uint8List> get receivedFrames => _receivedFramesController.stream;
  Uint8List? get selfPublicKey => _selfPublicKey;
  MeshTopologyService? get topology => _topologyService;
  String get selfPublicKeyHex => pubKeyToHex(_selfPublicKey ?? Uint8List(0));
  String? get selfName => _selfName;
  double? get selfLatitude => _selfLatitude;
  double? get selfLongitude => _selfLongitude;

  /// The radio's own position for maps, or null when it has none. A radio
  /// with no location reports 0,0, which is unknown, not a place (#1386).
  LatLng? get selfPosition {
    final lat = selfLatitude;
    final lon = selfLongitude;
    if (lat == null || lon == null || !hasValidLocation(lat, lon)) return null;
    return LatLng(lat, lon);
  }

  List<DirectRepeater> get directRepeaters => _directRepeaters;
  int? get currentTxPower => _currentTxPower;
  int? get maxTxPower => _maxTxPower;

  int get pathHashByteWidth => _pathHashByteWidth;

  /// Compact path rendering for logs: hop count, applied width, the bytes we
  /// actually hold versus the bytes that hop count implies, and the hex.
  ///
  /// Captures previously logged only a length, which made it impossible to tell
  /// a single 2-byte hop from two 1-byte hops. That is the exact question
  /// #240/#279 turn on.
  ///
  /// [pathLenField] is the firmware path-len field's low 6 bits, which is a HOP
  /// COUNT, not a byte length: firmware `src/Packet.h:79-84` defines
  /// `getPathByteLen() == getPathHashCount() * getPathHashSize()`. Logging the
  /// held byte count next to the implied one makes the #309 decode truncation
  /// self-evident in any capture, without the device present.
  ///
  /// One line, existing log sites only, no new per-frame logging. (#298)
  /// [pathHashWidth] must be the width the path was CAPTURED at (each Contact
  /// carries its own), not the connected device's current global width. Using
  /// the global one falsely flags a complete 1-byte-width path as TRUNCATED
  /// when the client is connected to a 2-byte device. (#309, Gemini review)
  String _pathDiag(List<int> pathBytes, int pathLenField, int pathHashWidth) {
    if (pathLenField < 0) return 'flood';
    final w = pathHashWidth < 1 ? 1 : pathHashWidth;
    final expectedBytes = pathLenField * w;
    final hex = pathBytes.isEmpty
        ? 'none'
        : PathHelper.formatPathHex(pathBytes, w);
    final short = pathBytes.length < expectedBytes ? ' TRUNCATED' : '';
    return 'hops=$pathLenField w=$w '
        'bytes=${pathBytes.length}/$expectedBytes$short [$hex]';
  }

  CompanionRadioStats? get latestRadioStats => _latestRadioStats;

  /// One of the two surviving ver-code reads (#1066). A stock feature, and a
  /// stock radio advertises no capability byte, so there is no bit to gate on.
  /// The `?? 0` is what keeps a malformed frame from lighting this up. See the
  /// POPULATION INVARIANT note in meshcore_protocol.dart before touching it.
  bool get supportsCompanionRadioStats => (_firmwareVerCode ?? 0) >= 8;

  bool get radioStatsAirActivityPulse {
    final sw = _airtimeBumpStopwatch;
    if (sw == null || !sw.isRunning) return false;
    return sw.elapsed < const Duration(seconds: 2);
  }

  int? get currentFreqHz => _currentFreqHz;
  int? get currentBwHz => _currentBwHz;
  int? get currentSf => _currentSf;
  int? get currentCr => _currentCr;
  MeshCoreRadioStateSnapshot? get rememberedNonRepeatRadioState =>
      _rememberedNonRepeatRadioState;
  bool? get autoAddUsers => _autoAddUsers;
  bool? get autoAddRepeaters => _autoAddRepeaters;
  bool? get autoAddRoomServers => _autoAddRoomServers;
  bool? get autoAddSensors => _autoAddSensors;
  bool? get autoAddOverwriteOldest => _overwriteOldest;

  /// `autoadd_max_hops`; 0 means no limit. Stays 0 on firmware old enough to
  /// answer [respCodeAutoAddConfig] with only two bytes. (#578)
  int get autoAddMaxHops => _autoAddMaxHops;
  int get telemetryModeBase => _telemetryModeBase;
  int get telemetryModeLoc => _telemetryModeLoc;
  int get telemetryModeEnv => _telemetryModeEnv;
  int get advertLocationPolicy => _advertLocPolicy;

  /// The device's `manual_add_contacts` pref exactly as reported, for callers
  /// that must reproduce it rather than interpret it (stock config export,
  /// #573). [_manualAddContacts] is a derived, inverted view of bit 0 and is
  /// not what belongs in an export file.
  int get manualAddContactsRaw => _manualAddContactsRaw;
  int get multiAcks => _multiAcks;
  bool? get clientRepeat => _clientRepeat;

  /// Returns the repeater's RTC clock at the time of the most recent
  /// successful login, looked up by the contact's full public key.
  /// Returns null if no login response has been observed for this repeater
  /// since connection.
  DateTime? repeaterClockAtLogin(Uint8List publicKey) {
    if (publicKey.length < 6) return null;
    final prefix = pubKeyToHex(publicKey.sublist(0, 6));
    return _repeaterLoginClocks[prefix];
  }

  void rememberNonRepeatRadioState(MeshCoreRadioStateSnapshot snapshot) {
    _rememberedNonRepeatRadioState = snapshot;
  }

  int? get firmwareVerCode => _firmwareVerCode;

  /// Readable firmware version / model from the device-info reply (#134); null
  /// until a device-info frame arrives, or on older firmware that omits the
  /// strings. (Build date is parsed too but only surfaced in the connect log.)
  String? get firmwareVersion => _firmwareVersion;
  String? get deviceModel => _deviceModel;

  /// `offband_caps` capability bitfield from the device-info reply (v14+);
  /// null on older firmware that sends a shorter frame.
  int? get offbandCaps => _offbandCaps;

  /// Population verdict from the last device-info reply (#875/#876); null
  /// before one arrives. Capability decisions route through this, never
  /// through bare ver-code or frame-offset reads.
  Classification? get classification => _classification;

  /// Second `offband_caps` bitfield (frame offset 84, firmware #508). Null when
  /// the frame is too short, which means "no byte-2 capabilities" and is never
  /// an error: every radio predating #508 reports null here. (#480)
  int? get offbandCaps2 => _offbandCaps2;

  /// This radio's capability advert, merged across continuation rounds (#1095).
  /// Null until a `0x1C` reply arrives; see [capabilityAdvertState] to tell
  /// "has not answered" apart from "does not have the mechanism".
  OffbandCapabilityAdvert? get capabilityAdvert => _capabilityAdvert;

  /// How far the advert handshake has got with this radio.
  CapabilityAdvertState get capabilityAdvertState => _advertState;

  /// Whether this radio stores a per-channel notify mode for its own buzzer
  /// (#544, #1097). Says nothing about the app's per-channel notify setting,
  /// which is independent and needs no radio.
  ///
  /// PRECEDENCE, not OR. Channel notify has two merged claims: caps2 `0x80`
  /// and `TAG_CHAN_NOTIFY`. The contract does not state which wins, and both
  /// single-source readings break on a real radio:
  ///
  /// - bit only: when the bit is retired under contract §4 ("their bits become
  ///   tags and the bits are retired in the same change"), a radio advertising
  ///   the tag with `0x80` clear would silently lose the control.
  /// - tag only: firmware `4e5a6c85` has channel notify and caps2 `0x80` but
  ///   predates `0x1C` entirely, so the already-flashed T1000-E would lose it.
  ///
  /// So an advert, once it arrives, is authoritative and the bit is ignored;
  /// with no advert the bit answers, which is exactly the behaviour that
  /// shipped before `0x1C` existed. Raised with FuchsiaCreek before coding
  /// (Agent Mail 1449); one expression to invert if the ruling differs.
  ///
  /// While a request is still in flight the bit answers, so nothing regresses
  /// in the window before the reply. A radio that sets the bit and omits the
  /// tag is self-inconsistent and will flip the control off when the advert
  /// lands, which is the correct reading of a firmware fault.
  bool get supportsChannelNotify {
    final advert = _capabilityAdvert;
    if (advert != null) return advert.has(offbandInfoTagChanNotify);
    return firmwareSupportsChannelNotify(_offbandCaps2);
  }

  /// Whether this radio's display can rotate (#1098, firmware #1990).
  ///
  /// Tag-gated ONLY, with no caps-bit fallback, and that is not an oversight:
  /// rotation's sub-codes `0x1A`/`0x1B` were claimed in the same merge as the
  /// advert itself, so no firmware exists that can rotate but cannot advertise.
  /// It is deliberately NOT gated on caps2 `0x04` INDICATORS, which means
  /// indicators and is a different capability.
  bool get supportsDisplayRotation =>
      _capabilityAdvert?.has(offbandInfoTagDisplayRotation) ?? false;

  /// Outstanding-ACK capacity this radio reports (#1099, firmware #994/#1001).
  ///
  /// Carried in the advert by the contract §3 exception: one byte, fixed for
  /// the build, no sub-code of its own. Null means the radio did not say, which
  /// is not zero and is not an error.
  int? get ackCapacity =>
      _capabilityAdvert?.byteValue(offbandInfoTagAckCapacity);

  /// Whether this radio exposes a configurable button-action matrix (#474).
  bool get supportsButtonMatrix => firmwareSupportsButtonMatrix(_offbandCaps2);

  /// Whether this radio exposes a settable device notification scope (#475).
  bool get supportsNotifyScope => firmwareSupportsNotifyScope(_offbandCaps2);

  /// Whether this radio answers the `0xC5` GPS-mode sub-codes (#969). Says
  /// nothing about Power save, which [GpsModeState.powerSaveAvailable] answers.
  bool get supportsGpsMode => firmwareSupportsGpsMode(_offbandCaps2);

  /// Last GPS state the radio reported, or null if not read yet.
  GpsModeState? get gpsModeState => _gpsModeState;

  /// Whether this radio answers the `0xC5` tune sub-codes: custom slots,
  /// channel tune, event tones and preview (caps byte 2 `0x10`).
  bool get supportsTunes => firmwareSupportsTunes(_offbandCaps2);

  /// Whether this radio answers the screen-settings sub-codes (#987).
  bool get supportsScreenSettings =>
      firmwareSupportsScreenSettings(_offbandCaps2);

  /// Whether this radio's display mode can be set (#1132, firmware #2069).
  /// See [resolveIndicatorSupport] for the precedence between the advert tags
  /// and caps2 `0x04`.
  bool get supportsDisplayControl => resolveIndicatorSupport(
    offbandCaps2: _offbandCaps2,
    advert: _capabilityAdvert,
  ).display;

  /// Whether this radio's status LED can be set (#1132, firmware #2069).
  bool get supportsLedControl => resolveIndicatorSupport(
    offbandCaps2: _offbandCaps2,
    advert: _capabilityAdvert,
  ).led;

  /// Whether this radio has a settable display or LED, so the Indicators page
  /// has anything to show (#523, #1132).
  bool get supportsIndicators => supportsDisplayControl || supportsLedControl;

  /// Whether this radio runs CLI lines from its own client (frames 66/29):
  /// stock 1.18+, or Offband advertising `0x06` (#1155).
  bool get supportsLocalCli => resolveCliSupport(
    classification: _classification,
    advert: _capabilityAdvert,
  ).local;

  /// Whether this radio sends remote CLI (TXT type 3) and honors the contact
  /// remote-CLI grant: stock 1.18+, or Offband advertising `0x07` (#1155).
  bool get supportsRemoteCli => resolveCliSupport(
    classification: _classification,
    advert: _capabilityAdvert,
  ).remote;

  /// Whether this radio sends and accepts single-key DM introductions, and can
  /// report a held one over `0xC5` `0x20`/`0x21` (#1267, firmware #2327).
  ///
  /// Tag-gated only, with no caps-bit fallback: caps byte 2 is full, and the
  /// tag was reserved in the same firmware change as the sub-codes
  /// (OffbandMesh/meshcore-firmware#2432), so no radio exists that can
  /// introduce but cannot advertise. The owner's capability split means a
  /// radio without this tag keeps today's behaviour exactly, which is what
  /// makes a stock client provably unaffected.
  bool get supportsDmIntro =>
      _capabilityAdvert?.has(offbandInfoTagDmIntro) ?? false;

  /// This radio's introduction settings, or null until it has answered `0x1E`.
  ///
  /// Null is "not read yet", never "off": [supportsDmIntro] answers capability
  /// and conflating the two would hide a supported radio behind an unanswered
  /// read.
  DmIntroSettings? get dmIntroSettings => _dmIntroSettings;

  /// Whether this radio has the Queen City Con switch (#1466): advert tag
  /// `0x0A`, GUI boards only. An absent tag means no switch, not "off".
  bool get supportsConference =>
      _capabilityAdvert?.has(offbandInfoTagConference) ?? false;

  /// The switch as the radio last reported it, or null before it has answered.
  bool? get conferenceOn => _conferenceOn;

  /// The last SET's result for the screen to word, or null.
  ConferenceSetOutcome? get conferenceLastSet => _conferenceLastSet;

  /// The radio has both a buzzer and a vibration motor, so it has the alert
  /// output setting (#1479). The advert tag is the only gate: a board with one
  /// output never advertises it, so the choice is never offered there.
  bool get supportsAlertOutput =>
      _capabilityAdvert?.has(offbandInfoTagAlertOutput) ?? false;

  /// The alert output the radio last reported, or null until it has answered.
  /// The Cycle alert output button changes it on the device, so it is re-read
  /// whenever the advert settles and whenever its screen opens.
  AlertOutput? get alertOutput => _alertOutput;

  /// The LED and display state the radio last reported, from device-info or a
  /// reply. Null when it has not said.
  bool? get ledEnabled => _ledEnabled;
  DisplayMode? get displayMode => _displayMode;

  /// Degrees, or null until the radio answers the rotation GET (`0x1A`).
  ///
  /// Null is "not read yet", NOT "cannot rotate". Capability is
  /// [supportsDisplayRotation], which reads the advert tag; conflating the two
  /// is what the old `supportsIndicators && _displayRotation != null` did, and
  /// it made an unanswered read indistinguishable from an unsupported board.
  int? get displayRotation => _displayRotation;

  /// The tune the radio reported for [channel], or null if not read yet.
  ChannelTune? channelTuneFor(int channel) => _channelTunes[channel];

  /// The radio's notify mode for [channel], or null until the radio has
  /// reported it. Null is "not yet known", distinct from
  /// [RadioChannelNotify.unset], which is the radio saying no choice is set.
  ///
  /// Looked up by the channel's PSK identity, so a mode read for one channel
  /// can never be shown against another that later occupies its slot (#1060).
  RadioChannelNotify? channelNotifyFor(Channel channel) =>
      _channelNotifyModes[channel.pskHex];

  /// The tune the radio reported for [event], or null if not read yet.
  EventToneState? eventTone(ToneEvent event) => _eventTones[event];

  /// `SLOT_GET` replies read so far, by slot index.
  Map<int, TuneSlotInfo> get tuneSlots => Map.unmodifiable(_tuneSlots);

  /// The radio's screen and battery settings, or null if not read yet.
  ScreenSettingsState? get screenSettings => _screenSettings;

  /// True while a slot is being read or saved. One at a time: firmware takes
  /// one push per slot, and a second would displace the first.
  bool get tuneSlotTransferActive => _tuneSlotTransferActive;

  /// Which surface [deviceUiError] belongs to, so a screen shows only its own.
  /// Null when the error could not be attributed to an outstanding write.
  DeviceUiSurface? get deviceUiErrorSurface => _deviceUiErrorSurface;

  /// Whether this radio answers the 0xC6 packet-hash query (#524/#611).
  bool get supportsPktHash => firmwareSupportsPktHash(_offbandCaps2);

  /// Whether to fetch CoreScope observer counts for outgoing channel messages:
  /// firmware supports the hash query AND the owner enabled the feature.
  bool get _coreScopeQueryActive =>
      supportsPktHash &&
      (_appSettingsService?.settings.coreScopeObserverCountEnabled ?? false);

  /// Whether the radio can actually be QUERIED, as opposed to merely reporting
  /// that it has the feature. False until firmware lands the get/set command,
  /// so no frame is emitted that nothing will answer. The distinction is real
  /// and user-visible: a T1000-E advertises the buzzer capability today but
  /// cannot yet be read or written by the app.
  bool get supportsDeviceUiCommand =>
      deviceUiCommandLanded && (supportsNotifyScope || supportsButtonMatrix);

  /// Last button matrix read from the radio, or null if not read yet.
  ButtonMatrix? get buttonMatrix => _buttonMatrix;

  /// Last device notification scope read from the radio. The user can change
  /// this out of band by triple-pressing the device, so it is re-read on every
  /// device-info refresh rather than cached across a connection. (#475)
  DeviceNotifyScope? get deviceNotifyScope => _deviceNotifyScope;

  /// The radio's own reason for refusing the last write, or null. Held until
  /// the next request so the UI can show it persistently rather than as a
  /// flash: an error the user cannot finish reading is not surfaced (§6).
  String? get deviceUiError => _deviceUiError;

  void clearDeviceUiError() {
    if (_deviceUiError == null) return;
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    notifyListeners();
  }

  /// Ask the radio for its button matrix. No-op unless the capability bit is
  /// set, so an unsupported radio never sees `0xC5`.
  /// True when a `0xC5` request for [what] may be sent, logging the reason when
  /// it may not.
  ///
  /// A suppressed request is the case that cost a whole diagnosis on
  /// 2026-08-02: the scope appeared not to refresh, and nothing in either the
  /// app log or a firmware serial capture could distinguish "the client never
  /// asked" from "the client asked and got an unchanged value". Silence is
  /// ambiguous, so the suppression says which gate closed and why. (#501)
  bool _deviceUiGateOpen(String what, {required bool advertised}) {
    if (!deviceUiCommandLanded) {
      _logDeviceUiSuppression(what, '0xC5 command support is compiled off');
      return false;
    }
    if (!advertised) {
      _logDeviceUiSuppression(
        what,
        'radio does not advertise it '
        '(caps2=${_offbandCaps2 == null ? 'absent' : '0x${_offbandCaps2!.toRadixString(16).padLeft(2, '0')}'})',
      );
      return false;
    }
    // A gate that opens clears the memo, so the next genuine suppression is
    // reported rather than swallowed as a repeat.
    _lastDeviceUiSuppression = null;
    return true;
  }

  /// Log a suppressed request ONCE per distinct reason.
  ///
  /// Device-info arrives on every connect, so a flapping radio would otherwise
  /// emit the same suppression line on every reconnect. Diagnostics must not
  /// become the outage (SAFELANE §11 rule 10), and a repeated identical line
  /// carries no information the first one did not.
  void _logDeviceUiSuppression(String what, String reason) {
    final memo = '$what|$reason';
    if (_lastDeviceUiSuppression == memo) return;
    _lastDeviceUiSuppression = memo;
    _appDebugLogService?.info('$what suppressed: $reason', tag: 'DeviceUI');
  }

  Future<void> requestButtonMatrix() async {
    if (!_deviceUiGateOpen('matrix GET', advertised: supportsButtonMatrix)) {
      return;
    }
    _appDebugLogService?.info('matrix GET -> [0xC5][0x03]', tag: 'DeviceUI');
    await sendFrame(buildButtonMatrixGetFrame());
  }

  /// Assign [action] to [sequence]. The radio echoes the pair on success or
  /// replies with a reason; the local matrix is updated only from that reply,
  /// never optimistically, so the UI can never show an assignment the device
  /// rejected.
  Future<void> setButtonAction(
    ButtonSequence sequence,
    ButtonAction action,
  ) async {
    if (!_deviceUiGateOpen('matrix SET', advertised: supportsButtonMatrix)) {
      return;
    }
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = DeviceUiSurface.buttonMatrix;
    _appDebugLogService?.info(
      'matrix SET -> ${sequence.label} = ${action.label} '
      '[0xC5][0x04][0x${sequence.code.toRadixString(16).padLeft(2, '0')}]'
      '[0x${action.code.toRadixString(16).padLeft(2, '0')}]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildButtonMatrixSetFrame(sequence, action));
  }

  /// Ask the radio for its current notification scope.
  Future<void> requestNotifyScope() async {
    if (!_deviceUiGateOpen('scope GET', advertised: supportsNotifyScope)) {
      return;
    }
    _appDebugLogService?.info('scope GET -> [0xC5][0x01]', tag: 'DeviceUI');
    await sendFrame(buildNotifyScopeGetFrame());
  }

  /// Set the device notification scope. As with the matrix, local state follows
  /// the device's reply rather than the request.
  Future<void> setNotifyScope(DeviceNotifyScope scope) async {
    if (!_deviceUiGateOpen('scope SET', advertised: supportsNotifyScope)) {
      return;
    }
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = DeviceUiSurface.notifyScope;
    _appDebugLogService?.info(
      'scope SET -> ${scope.label} '
      '[0xC5][0x02][0x${scope.code.toRadixString(16).padLeft(2, '0')}]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildNotifyScopeSetFrame(scope));
  }

  /// Ask the radio how it delivers an alert (#1479).
  Future<void> requestAlertOutput() async {
    if (!_deviceUiGateOpen('alert GET', advertised: supportsAlertOutput)) {
      return;
    }
    _appDebugLogService?.info('alert GET -> [0xC5][0x26]', tag: 'DeviceUI');
    await sendFrame(buildAlertOutputGetFrame());
  }

  /// Set how the radio delivers an alert. Local state follows the radio's
  /// re-read reply, never the request.
  Future<void> setAlertOutput(AlertOutput output) async {
    if (!_deviceUiGateOpen('alert SET', advertised: supportsAlertOutput)) {
      return;
    }
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = DeviceUiSurface.alertOutput;
    _appDebugLogService?.info(
      'alert SET -> ${output.label} '
      '[0xC5][0x27][0x${output.code.toRadixString(16).padLeft(2, '0')}]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildAlertOutputSetFrame(output));
  }

  /// Ask the radio which tune [channel] plays (#971).
  Future<void> requestChannelTune(int channel) async {
    if (!_deviceUiGateOpen('chtune GET', advertised: supportsTunes)) {
      return;
    }
    _appDebugLogService?.info(
      'chtune GET -> [0xC5][0x0B][$channel]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildChannelTuneGetFrame(channel));
  }

  /// Set which tune [channel] plays. Local state follows the device's re-read
  /// reply, never the request, so a refused choice is never shown as saved.
  Future<void> setChannelTune(int channel, ChannelTune tune) async {
    if (!_deviceUiGateOpen('chtune SET', advertised: supportsTunes)) {
      return;
    }
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = DeviceUiSurface.channelTune;
    _appDebugLogService?.info(
      'chtune SET -> ch=$channel stored=${tune.stored} '
      '(${tune.inherits
          ? 'inherit'
          : tune.isSilent
          ? 'silent'
          : 'tune ${tune.tuneId}'}) '
      '[0xC5][0x0C]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildChannelTuneSetFrame(channel, tune));
  }

  /// Ask this radio for its capability advert (#1095).
  ///
  /// One request per connect, sent from [_reconcileDeviceUi] once device-info
  /// has landed, which is well past MTU negotiation. The client asks and the
  /// device never pushes: `_att_mtu` is 23 until `onMTUChange` fires, so a
  /// pushed advert would be truncated to a 20-byte payload as the NORMAL case.
  ///
  /// Not gated on [deviceUiCommandLanded]-style capability checks, because
  /// this request is how capabilities become known.
  Future<void> requestCapabilityAdvert() async {
    if (!deviceUiCommandLanded) return;
    if (!isConnected) return;
    _advertRequestOutstanding = true;
    _appDebugLogService?.info(
      'advert GET -> [0xC5][0x1C] (zero payload)',
      tag: 'DeviceUI',
    );
    await sendFrame(buildCapabilityAdvertRequestFrame());
  }

  /// Continue a paged advert from [cursor].
  Future<void> _requestCapabilityAdvertFrom(int cursor) async {
    if (!isConnected) return;
    _advertRequestOutstanding = true;
    _appDebugLogService?.info(
      'advert GET -> [0xC5][0x1C][0x${cursor.toRadixString(16).padLeft(2, '0')}] '
      '(continuation $_advertContinuationRound)',
      tag: 'DeviceUI',
    );
    await sendFrame(buildCapabilityAdvertResumeFrame(cursor));
  }

  void _handleCapabilityAdvertReply(OffbandCapabilityAdvert advert) {
    _advertRequestOutstanding = false;
    if (advert.malformed) {
      // Firmware must not split a record across frames, so this is a firmware
      // fault. The records before the bad one are kept: a hidden feature is
      // safe, discarding a whole good reply over one trailing byte is not.
      _appDebugLogService?.warn(
        'advert reply malformed, keeping the records before it: $advert',
        tag: 'DeviceUI',
      );
    }
    for (final entry in advert.tags.entries) {
      _advertTags.putIfAbsent(entry.key, () => entry.value);
    }

    final cursor = advert.continueCursor;
    if (cursor != null) {
      _advertContinuationRound++;
      if (_advertContinuationRound > offbandInfoMaxContinuations) {
        // Bounded on purpose: an unbounded request loop driven by device data
        // is a worse failure than a truncated capability list.
        _appDebugLogService?.warn(
          'advert continuation exceeded $offbandInfoMaxContinuations rounds, '
          'settling on ${_advertTags.length} tag(s)',
          tag: 'DeviceUI',
        );
      } else if (_advertTags.containsKey(cursor)) {
        // A cursor pointing at a tag already in hand would loop forever.
        _appDebugLogService?.warn(
          'advert continuation cursor 0x${cursor.toRadixString(16).padLeft(2, '0')} '
          'does not advance, settling on ${_advertTags.length} tag(s)',
          tag: 'DeviceUI',
        );
      } else {
        unawaited(_requestCapabilityAdvertFrom(cursor));
        return;
      }
    }

    _settleCapabilityAdvert(
      OffbandCapabilityAdvert(tags: Map<int, Uint8List>.from(_advertTags)),
    );
  }

  /// The advert is now known, either as tags or as "this radio predates it".
  ///
  /// Capability-gated surfaces are invisible when a gate is shut, which looks
  /// exactly like a bug, so the resolved gates are logged alongside the raw
  /// tags (the same reasoning as the caps logging in [_handleDeviceInfo]).
  void _settleCapabilityAdvert(OffbandCapabilityAdvert? advert) {
    _capabilityAdvert = advert;
    _advertState = advert == null
        ? CapabilityAdvertState.unsupported
        : CapabilityAdvertState.advertised;
    _appDebugLogService?.info(
      'advert settled: '
      '${advert ?? 'UNSUPPORTED, falling back to device-info offsets'}'
      ' chanNotify=$supportsChannelNotify'
      ' rotation=$supportsDisplayRotation'
      ' display=$supportsDisplayControl'
      ' led=$supportsLedControl'
      ' cliLocal=$supportsLocalCli'
      ' cliRemote=$supportsRemoteCli'
      ' alertOutput=$supportsAlertOutput'
      ' ackCapacity=${ackCapacity ?? 'absent'}',
      tag: 'DeviceUI',
    );
    // A tag-gated feature could not be asked for before now.
    _reconcileAdvertisedDeviceUi();
    notifyListeners();
  }

  /// Requests that could only be gated once the advert settled.
  ///
  /// Channel notify is re-driven here because its gate can change when the
  /// advert lands, and its read is additionally held behind the confirmed
  /// channel list; [_readChannelNotifyModes] enforces that barrier itself, so
  /// calling it before the list is synced is a no-op rather than a guess.
  void _reconcileAdvertisedDeviceUi() {
    unawaited(_readChannelNotifyModes());
    // Rotation's gate is TAG_DISPLAY_ROTATION, so this is the first point at
    // which it can be asked for at all (#1098).
    if (supportsDisplayRotation) unawaited(requestDisplayRotation());
    // TAG_DM_INTRO, likewise. The GET is the first half of the per-connection
    // opt-in: its reply carries the radio's own mode, which the SET has to
    // write back unchanged, and the radio sends no held-introduction report
    // until that SET lands (#1388).
    if (supportsDmIntro) unawaited(requestDmIntroSettings());
    // TAG_CONFERENCE, likewise. The card reads on open too, but it can open
    // before the advert lands, or stay open across a reconnect (#1466).
    if (supportsConference) unawaited(requestConferenceState());
    // TAG_ALERT_OUTPUT, likewise (#1479).
    if (supportsAlertOutput) unawaited(requestAlertOutput());
  }

  /// Ask the radio which notify mode [channel] has for its own buzzer (#544).
  ///
  /// Nothing here touches the app's per-channel notify setting: that drives
  /// the phone, this drives the radio, and they are independent.
  Future<void> requestChannelNotify(int channel) async {
    if (!_deviceUiGateOpen('chnotify GET', advertised: supportsChannelNotify)) {
      return;
    }
    _appDebugLogService?.info(
      'chnotify GET -> [0xC5][0x18][$channel]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildChannelNotifyGetFrame(channel));
  }

  /// Set the radio's notify mode for [channel]. Local state follows the
  /// device's re-read reply, never the request, so a refused choice is never
  /// shown as saved.
  /// The slot [channel] currently occupies on the radio, by PSK identity, or
  /// null when the synced list does not hold it. The caller's own
  /// [Channel.index] is deliberately not trusted: it may have been captured
  /// before a re-sync moved the channel, and writing to a stale slot is how a
  /// setting lands on the wrong channel (#1060).
  int? _liveSlotFor(Channel channel) {
    if (!_channelListSynced) return null;
    for (final c in _channels) {
      if (c.pskHex == channel.pskHex && !c.isUnusable) return c.index;
    }
    return null;
  }

  Future<void> setChannelNotify(
    Channel channel,
    RadioChannelNotify mode,
  ) async {
    if (!_deviceUiGateOpen('chnotify SET', advertised: supportsChannelNotify)) {
      return;
    }
    final slot = _liveSlotFor(channel);
    if (slot == null) {
      // Fail closed and visibly, per #1021's rule: refuse the write and say
      // why, rather than addressing a slot whose occupant is unconfirmed.
      _deviceUiError =
          'This channel is not confirmed on the radio right now, so its '
          'sound setting was not written. Refresh the channel list and try '
          'again.';
      _deviceUiErrorSurface = DeviceUiSurface.channelNotify;
      _pendingDeviceUiWrite = null;
      _appDebugLogService?.error(
        'chnotify SET refused: "${channel.name}" (psk ${channel.pskHex}) '
        'does not resolve to a confirmed slot; no frame sent',
        tag: 'DeviceUI',
      );
      notifyListeners();
      return;
    }
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = DeviceUiSurface.channelNotify;
    _appDebugLogService?.info(
      'chnotify SET -> ch=$slot "${channel.name}" mode=${mode.name} '
      'stored=${mode.stored} [0xC5][0x19]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildChannelNotifySetFrame(slot, mode));
  }

  /// Ask the radio how GPS is running (#969).
  Future<void> requestGpsMode() async {
    if (!_deviceUiGateOpen('gps GET', advertised: supportsGpsMode)) return;
    _appDebugLogService?.info('gps GET -> [0xC5][0x0D]', tag: 'DeviceUI');
    await sendFrame(buildGpsModeGetFrame());
  }

  /// Set how GPS runs, and optionally the Power-save interval.
  ///
  /// The interval always travels with the mode on the wire, so when
  /// [intervalSeconds] is omitted the radio's current interval is resent. That
  /// needs a state read first: sending an interval the client does not know
  /// would silently reset the user's, so without one this refuses, visibly.
  /// As with the other surfaces, local state follows the device's reply only.
  Future<void> setGpsMode(GpsMode mode, {int? intervalSeconds}) async {
    if (!_deviceUiGateOpen('gps SET', advertised: supportsGpsMode)) return;
    final interval = intervalSeconds ?? _gpsModeState?.intervalSeconds;
    if (interval == null || interval < 0 || interval > 0xFFFFFFFF) {
      _deviceUiErrorSurface = DeviceUiSurface.gpsMode;
      _deviceUiError = interval == null
          ? 'GPS settings have not been read from the radio yet. Try again.'
          : 'That interval is out of range';
      _appDebugLogService?.warn(
        'gps SET suppressed: ${interval == null ? 'state not read, interval unknown' : 'interval $interval out of range'}',
        tag: 'DeviceUI',
      );
      notifyListeners();
      return;
    }
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = DeviceUiSurface.gpsMode;
    _appDebugLogService?.info(
      'gps SET -> mode=${mode.name} interval=${interval}s '
      '[0xC5][0x0E][0x${mode.code.toRadixString(16).padLeft(2, '0')}]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildGpsModeSetFrame(mode, interval));
  }

  /// Send [frame] and wait for the reply [matches] accepts, or for a refusal
  /// attributed to [surface]. Null on timeout.
  ///
  /// The multi-frame flows (slot read, slot save) and preview need the answer
  /// before their next step; the single-frame settings do not, and keep the
  /// fire-and-forget shape the rest of this command uses.
  Future<OffbandUiReply?> _sendDeviceUiAndAwait(
    Uint8List frame,
    DeviceUiSurface surface,
    bool Function(OffbandUiReply reply) matches, {
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final waiter = _DeviceUiWaiter(surface, matches);
    _deviceUiWaiters.add(waiter);
    _pendingDeviceUiWrite = surface;
    try {
      await sendFrame(frame);
      return await waiter.completer.future.timeout(
        timeout,
        onTimeout: () => null,
      );
    } finally {
      _deviceUiWaiters.remove(waiter);
      // Answered or not, this request is no longer outstanding, so a later
      // refusal must not be pinned on it.
      if (_pendingDeviceUiWrite == surface) _pendingDeviceUiWrite = null;
    }
  }

  /// Hand [reply] to the first waiter that wants it. A refusal carries no
  /// sub-code, so it goes to the waiter on the surface it was attributed to.
  void _offerDeviceUiReply(OffbandUiReply reply, {DeviceUiSurface? errorOn}) {
    for (final w in _deviceUiWaiters) {
      final wanted = reply.isError
          ? errorOn != null && w.surface == errorOn
          : w.matches(reply);
      if (wanted && !w.completer.isCompleted) {
        w.completer.complete(reply);
        return;
      }
    }
  }

  void _setDeviceUiError(DeviceUiSurface surface, String message) {
    _deviceUiErrorSurface = surface;
    _deviceUiError = message;
    _appDebugLogService?.warn('${surface.name}: $message', tag: 'DeviceUI');
    notifyListeners();
  }

  /// Read all six event tones (#986).
  Future<void> requestEventTones() async {
    if (!_deviceUiGateOpen('evtone GET', advertised: supportsTunes)) return;
    for (final event in ToneEvent.values) {
      await sendFrame(buildEventToneGetFrame(event));
    }
  }

  /// Set the tune [event] plays. The id must be one the picker offers; the
  /// radio refuses the rest, and the row changes only on its re-read reply.
  Future<void> setEventTone(ToneEvent event, int tuneId) async {
    if (!_deviceUiGateOpen('evtone SET', advertised: supportsTunes)) return;
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = DeviceUiSurface.eventTone;
    _appDebugLogService?.info(
      'evtone SET -> ${event.label} = $tuneId [0xC5][0x10]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildEventToneSetFrame(event, tuneId));
  }

  /// Audition [tuneId] on the radio. Null when the radio did not answer, or
  /// refused the id (the refusal is then shown like any other).
  Future<TunePlayResult?> playTune(int tuneId) async {
    if (!_deviceUiGateOpen('play', advertised: supportsTunes)) return null;
    // A refusal names no sub-code, so a preview sent mid-transfer could take
    // the transfer's refusal, or hand it one.
    if (_tuneSlotTransferActive) return null;
    _appDebugLogService?.info('play -> $tuneId [0xC5][0x11]', tag: 'DeviceUI');
    final reply = await _sendDeviceUiAndAwait(
      buildTunePlayFrame(tuneId),
      DeviceUiSurface.tunePlay,
      (r) => r.tunePlay?.tuneId == tuneId,
    );
    final result = reply?.tunePlay?.result;
    _appDebugLogService?.info(
      'play reply: ${result?.name ?? (reply == null ? 'no answer' : 'refused')}',
      tag: 'DeviceUI',
    );
    return result;
  }

  /// Read every slot's name and length (#970).
  Future<void> requestTuneSlots() async {
    if (!_deviceUiGateOpen('slot GET', advertised: supportsTunes)) return;
    for (var slot = 0; slot < tuneSlotCount; slot++) {
      await sendFrame(buildSlotGetFrame(slot));
    }
  }

  /// A slot's whole stored tune, read in chunks, or null if the read failed.
  /// [onProgress] reports bytes read so far.
  Future<String?> readTuneSlot(
    int slot, {
    void Function(int bytesRead)? onProgress,
  }) async {
    if (!_deviceUiGateOpen('slot READ', advertised: supportsTunes)) {
      return null;
    }
    if (_tuneSlotTransferActive) return null;
    _tuneSlotTransferActive = true;
    notifyListeners();
    try {
      final out = <int>[];
      while (true) {
        final offset = out.length;
        final reply = await _sendDeviceUiAndAwait(
          buildSlotReadFrame(slot, offset),
          DeviceUiSurface.tuneSlot,
          (r) => r.slotChunk?.slot == slot && r.slotChunk?.offset == offset,
        );
        final chunk = reply?.slotChunk;
        if (chunk == null) {
          if (reply == null) {
            _setDeviceUiError(
              DeviceUiSurface.tuneSlot,
              'The radio did not answer while reading this tune.',
            );
          }
          return null;
        }
        out.addAll(chunk.bytes);
        onProgress?.call(out.length);
        if (!chunk.more) break;
        // A chunk that says more but carries nothing would loop forever.
        if (chunk.bytes.isEmpty || out.length > maxSlotRtttl) {
          _setDeviceUiError(
            DeviceUiSurface.tuneSlot,
            'The radio sent this tune in a shape the app cannot read.',
          );
          return null;
        }
      }
      _appDebugLogService?.info(
        'slot READ: slot=$slot ${out.length} bytes',
        tag: 'DeviceUI',
      );
      return latin1.decode(out);
    } finally {
      _tuneSlotTransferActive = false;
      notifyListeners();
    }
  }

  /// Save [rtttl] to [slot] in chunks sized to the transport, then re-read the
  /// slot. An empty [rtttl] clears it. True only when the radio committed it.
  ///
  /// The radio replaces a slot only on the final chunk, so a push that fails
  /// partway leaves the old tune intact. A displaced push (`ERR_SLOT_OFFSET`)
  /// restarts from 0 once; a second refusal stops and is shown.
  Future<bool> saveTuneSlot(
    int slot,
    String rtttl, {
    void Function(int bytesSent, int total)? onProgress,
  }) async {
    if (!_deviceUiGateOpen('slot SET', advertised: supportsTunes)) {
      return false;
    }
    if (_tuneSlotTransferActive) return false;
    final bytes = latin1.encode(rtttl);
    if (bytes.length > maxSlotRtttl) {
      _setDeviceUiError(
        DeviceUiSurface.tuneSlot,
        'A tune can be at most $maxSlotRtttl characters.',
      );
      return false;
    }
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _tuneSlotTransferActive = true;
    notifyListeners();
    try {
      final chunkSize = math.max(1, effectiveMaxFrameSize - 5);
      for (var attempt = 0; attempt < 2; attempt++) {
        final outcome = await _pushTuneSlot(slot, bytes, chunkSize, onProgress);
        if (outcome == _SlotPush.committed) {
          _deviceUiError = null;
          _deviceUiErrorSurface = null;
          await _sendDeviceUiAndAwait(
            buildSlotGetFrame(slot),
            DeviceUiSurface.tuneSlot,
            (r) => r.tuneSlot?.slot == slot,
          );
          _appDebugLogService?.info(
            'slot SET committed: slot=$slot ${bytes.length} bytes',
            tag: 'DeviceUI',
          );
          return true;
        }
        if (outcome != _SlotPush.displaced) return false;
      }
      return false;
    } finally {
      _tuneSlotTransferActive = false;
      notifyListeners();
    }
  }

  Future<_SlotPush> _pushTuneSlot(
    int slot,
    List<int> bytes,
    int chunkSize,
    void Function(int bytesSent, int total)? onProgress,
  ) async {
    var offset = 0;
    do {
      final end = math.min(offset + chunkSize, bytes.length);
      final more = end < bytes.length;
      final reply = await _sendDeviceUiAndAwait(
        buildSlotSetFrame(slot, offset, more, bytes.sublist(offset, end)),
        DeviceUiSurface.tuneSlot,
        (r) => r.slotAccepted?.slot == slot,
      );
      if (reply == null) {
        _setDeviceUiError(
          DeviceUiSurface.tuneSlot,
          'The radio did not answer while saving this tune. Nothing was '
          'changed.',
        );
        return _SlotPush.failed;
      }
      if (reply.isError) {
        return reply.errorCode == ButtonConfigError.slotOffset.code
            ? _SlotPush.displaced
            : _SlotPush.failed;
      }
      // Mid-push the radio counts what it holds; anything but the end of this
      // chunk means another push took over.
      if (more && reply.slotAccepted!.accepted != end) {
        return _SlotPush.displaced;
      }
      // A commit answers 0. Anything else is not a commit, whatever it is.
      if (!more && reply.slotAccepted!.accepted != 0) {
        _setDeviceUiError(
          DeviceUiSurface.tuneSlot,
          'The radio did not confirm saving this tune. Nothing was changed.',
        );
        return _SlotPush.failed;
      }
      offset = end;
      onProgress?.call(offset, bytes.length);
    } while (offset < bytes.length);
    return _SlotPush.committed;
  }

  /// Read the badge's screen and battery settings (#987).
  Future<void> requestScreenSettings() async {
    if (!_deviceUiGateOpen('screen GET', advertised: supportsScreenSettings)) {
      return;
    }
    await sendFrame(buildScreenSettingsGetFrame());
  }

  Future<void> _sendScreenSet(String what, Uint8List frame) async {
    if (!_deviceUiGateOpen(what, advertised: supportsScreenSettings)) return;
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = DeviceUiSurface.screenSettings;
    _appDebugLogService?.info('$what -> $frame', tag: 'DeviceUI');
    await sendFrame(frame);
  }

  Future<void> setTextSize(BadgeTextTarget target, BadgeTextSize size) =>
      _sendScreenSet('text SET', buildTextSizeSetFrame(target, size));

  /// [seconds] must be one of [screenOffSteps]; the radio refuses the rest.
  Future<void> setScreenOff(int seconds) =>
      _sendScreenSet('scroff SET', buildScreenOffSetFrame(seconds));

  Future<void> setTimeZone(int index) =>
      _sendScreenSet('tz SET', buildTimeZoneSetFrame(index));

  /// Pin the radio's own current reading as 100%, or hand the full point back
  /// to auto-learn. The radio refuses a reading that is not a full cell.
  Future<void> setBatteryFull({required bool pin}) =>
      _sendScreenSet('batt SET', buildBatteryFullSetFrame(pin: pin));

  Future<void> _sendIndicatorSet(
    String what,
    DeviceUiSurface surface,
    Uint8List frame, {
    required bool advertised,
  }) async {
    if (!_deviceUiGateOpen(what, advertised: advertised)) return;
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = surface;
    _appDebugLogService?.info('$what -> $frame', tag: 'DeviceUI');
    await sendFrame(frame);
  }

  Future<void> setDisplayMode(DisplayMode mode) => _sendIndicatorSet(
    'display SET',
    DeviceUiSurface.display,
    buildDisplaySetFrame(mode),
    advertised: supportsDisplayControl,
  );

  /// Refused locally until the radio has answered the rotation GET, so
  /// firmware that cannot rotate is never sent a SET.
  Future<void> setDisplayRotation(int degrees) async {
    if (!supportsDisplayRotation) {
      _setDeviceUiError(
        DeviceUiSurface.rotation,
        'This radio has not reported a rotation it can change',
      );
      return;
    }
    await _sendIndicatorSet(
      'rotation SET',
      DeviceUiSurface.rotation,
      buildRotationSetFrame(degrees),
      advertised: supportsIndicators,
    );
  }

  /// Read this radio's current rotation.
  ///
  /// This is a plain GET, not a capability probe. Rotation support comes from
  /// `TAG_DISPLAY_ROTATION` in the `0x1C` advert, so the old probe (send
  /// `0x18`, treat a refusal as "cannot rotate") is gone: contract §3 forbids
  /// "discovering support by trying each feature's sub-code and watching for
  /// errors", and the probe also had to borrow `_pendingDeviceUiWrite` for a
  /// read, which meant a genuine write refusal could be eaten by it.
  Future<void> requestDisplayRotation() async {
    if (!_deviceUiGateOpen(
      'rotation GET',
      advertised: supportsDisplayRotation,
    )) {
      return;
    }
    await sendFrame(buildRotationGetFrame());
  }

  Future<void> setLedEnabled(bool on) => _sendIndicatorSet(
    'led SET',
    DeviceUiSurface.led,
    buildLedSetFrame(on: on),
    advertised: supportsLedControl,
  );

  /// Re-read whatever headless-UI state this radio supports. Called after every
  /// device-info reply so a scope changed by triple-press on the device is
  /// never displayed stale, and so frame-arrival order does not matter. (#475)
  /// Drop everything read from the PREVIOUS radio.
  ///
  /// These values are per-device. Capability bits refresh from every
  /// device-info frame, but the values behind them do not, so without this a
  /// reconnect can show one radio's notification scope as another's.
  void _clearDeviceUiState() {
    _buttonMatrix = null;
    _lastDeviceUiSuppression = null;
    _deviceNotifyScope = null;
    _alertOutput = null;
    _channelNotifyModes.clear();
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
    _pendingDeviceUiWrite = null;
    _gpsModeState = null;
    _channelTunes.clear();
    _eventTones.clear();
    _tuneSlots.clear();
    _screenSettings = null;
    _capabilityAdvert = null;
    _advertState = CapabilityAdvertState.unknown;
    _advertRequestOutstanding = false;
    _advertContinuationRound = 0;
    _advertTags.clear();
    _dmIntroSettings = null;
    _dmIntroOptInSent = false;
    _conferenceOn = null;
    _conferenceRequested = null;
    _conferenceLastSet = null;
  }

  void _reconcileDeviceUi() {
    // The advert goes FIRST and is gated on nothing: it is the mechanism by
    // which capabilities are discovered, so gating it on a capability would be
    // circular. Everything tag-gated is (re)driven from the reply.
    unawaited(requestCapabilityAdvert());
    if (supportsButtonMatrix) requestButtonMatrix();
    if (supportsNotifyScope) requestNotifyScope();
    if (supportsGpsMode) requestGpsMode();
    // Node Settings names the battery full point in its Battery row.
    if (supportsScreenSettings) requestScreenSettings();
    // Rotation is NOT driven from here: its gate is an advert tag, which is
    // not known yet at this point. It is driven from the advert reply instead.
  }

  /// The message a `0x20`/`0x21` report names, or null when the gate is shut or
  /// nothing in flight matches. Logs which of those it was.
  ///
  /// The gate is [supportsDmIntro], the feature's own advert tag. A radio
  /// without it cannot produce these frames, and one arriving anyway is
  /// ignored rather than parking a message in a state only the Offband path
  /// can resolve.
  String? _introReportTarget(int ackHash, String what) {
    final ackHex = ackHash.toRadixString(16).padLeft(8, '0');
    if (!supportsDmIntro) {
      _appDebugLogService?.warn(
        '$what ignored for ack $ackHex: this radio does not advertise '
        'DM introductions',
        tag: 'DeviceUI',
      );
      return null;
    }
    final retryService = _retryService;
    if (retryService == null) {
      _appDebugLogService?.warn(
        '$what ignored for ack $ackHex: no retry service attached',
        tag: 'DeviceUI',
      );
      return null;
    }
    final messageId = retryService.pendingMessageIdForAckHash(ackHash);
    if (messageId == null) {
      _appDebugLogService?.warn(
        '$what for ack $ackHex matches no outstanding message; ignored',
        tag: 'DeviceUI',
      );
      return null;
    }
    return messageId;
  }

  /// `0xC5 0x20`: the radio sent this DM as an introduction and is holding it
  /// until the recipient accepts the sender as a contact.
  ///
  /// Moves the message into [MessageStatus.awaitingAcceptance], which stops the
  /// retry machinery for it and frees its queue slot. Returns true when a
  /// message was moved.
  ///
  /// Correlated by the ack hash the radio quotes, which is the same expected
  /// ACK `RESP_CODE_SENT` carried for that send, so it is exact rather than a
  /// per-contact guess. (#1384)
  bool handleIntroHeld(int ackHash) {
    final messageId = _introReportTarget(ackHash, 'Held-introduction report');
    if (messageId == null) return false;

    final held = _retryService!.markAwaitingAcceptance(messageId);
    if (held) {
      _appDebugLogService?.info(
        'DM with ack ${ackHash.toRadixString(16).padLeft(8, '0')} is held for '
        'introduction, awaiting acceptance',
        tag: 'DeviceUI',
      );
    }
    return held;
  }

  /// `0xC5 0x21`: the recipient's radio gave up on a held introduction.
  ///
  /// Resolves the message to [MessageStatus.notAccepted], carrying the radio's
  /// reason when it is one this build knows. An unknown reason byte still
  /// resolves the message -- the hold is over either way -- and is logged
  /// exactly, because dropping the frame would leave the message claiming to be
  /// waiting until the client's own 24-hour bound expired. (#1389)
  bool handleIntroRevoked(IntroRevokedReport report) {
    final messageId = _introReportTarget(
      report.ackHash,
      'Revoked-introduction report',
    );
    if (messageId == null) return false;

    _retryService!.resolveNotAccepted(messageId, reason: report.reason);
    _appDebugLogService?.info('Introduction revoked: $report', tag: 'DeviceUI');
    return true;
  }

  /// Read this radio's introduction settings (`0xC5 0x1E`). (#1388)
  Future<void> requestDmIntroSettings() async {
    if (!_deviceUiGateOpen('dmintro GET', advertised: supportsDmIntro)) return;
    _appDebugLogService?.info('dmintro GET -> [0xC5][0x1E]', tag: 'DeviceUI');
    await sendFrame(buildDmIntroGetFrame());
  }

  /// Ask this radio to send us `0x20`/`0x21` for the rest of this connection.
  ///
  /// The radio clears its signal flag on every new connection, so a stock
  /// client is never sent frames it cannot read. That makes the opt-in part of
  /// the per-connection handshake rather than a setting, and it is why this is
  /// driven from the advert and re-sent after every reconnect.
  ///
  /// **Writes back the radio's own [DmIntroSettings.mode] unchanged.** There is
  /// one SET for the pair, and `mode` is a recipient-side setting the user may
  /// have set on the device itself; a client that sent a mode of its own
  /// choosing here would silently overwrite it. So this does nothing until the
  /// GET has answered. (#1388)
  Future<void> enableDmIntroSignals() async {
    if (!_deviceUiGateOpen('dmintro SET', advertised: supportsDmIntro)) return;
    final current = _dmIntroSettings;
    if (current == null) {
      _appDebugLogService?.warn(
        'dmintro SET suppressed: the radio has not reported its mode yet, and '
        'this write must not invent one',
        tag: 'DeviceUI',
      );
      return;
    }
    // Exactly once per connection. Without this the echo would re-enter here
    // whenever a radio answered with the flag still clear, and the two would
    // trade frames forever -- diagnostics becoming the outage (SAFELANE §11
    // rule 10). One attempt, then the log says it did not take.
    if (_dmIntroOptInSent) return;
    if (current.signalEnabled) return;
    _dmIntroOptInSent = true;
    _pendingDeviceUiWrite = DeviceUiSurface.dmIntro;
    _appDebugLogService?.info(
      'dmintro SET -> [0xC5][0x1F][mode=${current.mode.stored}][signal=1]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildDmIntroSetFrame(mode: current.mode, signal: true));
  }

  /// Set the recipient-side introduction behaviour, preserving the signal flag
  /// this connection has already negotiated. (#1388)
  ///
  /// Refuses until the GET has answered, for the mirror of the reason
  /// [enableDmIntroSignals] does: one SET carries both values, so writing a
  /// mode before the flag is known would send `signal = 0` and silently turn
  /// off the held-introduction reports for the connection.
  Future<void> setDmIntroMode(DmIntroMode mode) async {
    if (!_deviceUiGateOpen('dmintro SET', advertised: supportsDmIntro)) return;
    final current = _dmIntroSettings;
    if (current == null) {
      _appDebugLogService?.warn(
        'dmintro SET suppressed: the radio has not reported its signal flag '
        'yet, and this write must not clear it',
        tag: 'DeviceUI',
      );
      return;
    }
    final signal = current.signalEnabled;
    _pendingDeviceUiWrite = DeviceUiSurface.dmIntro;
    _appDebugLogService?.info(
      'dmintro SET -> [0xC5][0x1F][mode=${mode.stored}]'
      '[signal=${signal ? 1 : 0}]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildDmIntroSetFrame(mode: mode, signal: signal));
  }

  /// Decline a pending introduction from [publicKey] (`0xC5 0x22`). (#1388)
  Future<void> declineIntroduction(Uint8List publicKey) async {
    if (!_deviceUiGateOpen('intro DECLINE', advertised: supportsDmIntro)) {
      return;
    }
    _pendingDeviceUiWrite = DeviceUiSurface.dmIntro;
    _appDebugLogService?.info(
      'intro DECLINE -> [0xC5][0x22][${pubKeyToHex(publicKey).substring(0, 12)}…]',
      tag: 'DeviceUI',
    );
    await sendFrame(buildIntroDeclineFrame(publicKey));
  }

  void _handleDmIntroSettingsReply(
    DmIntroSettings settings, {
    required bool isWrite,
  }) {
    if (isWrite && _pendingDeviceUiWrite == DeviceUiSurface.dmIntro) {
      _pendingDeviceUiWrite = null;
    }
    _dmIntroSettings = settings;
    _appDebugLogService?.info('dmintro reply: $settings', tag: 'DeviceUI');

    // The sweep that follows a signal=1 echo marks its own start, with an
    // all-zero key and held 0xFF. Nothing is marked unconfirmed here (#1473).

    notifyListeners();

    if (settings.signalEnabled) return;
    if (_dmIntroOptInSent) {
      // The opt-in went out and the radio still reports the flag clear. Never
      // silent (§6): the held-introduction path is inert for this connection
      // and this line is the only thing that says why.
      _appDebugLogService?.warn(
        'dmintro: opt-in was sent but the radio still reports signal off, so '
        'no held-introduction report will arrive on this connection',
        tag: 'DeviceUI',
      );
      return;
    }
    // The GET is what unblocks the opt-in, because the write has to carry the
    // radio's own mode back.
    unawaited(enableDmIntroSignals());
  }

  /// Read the Queen City Con switch (`0xC5 0x24`, #1466). Called when the
  /// Experimental screen opens; clears the previous result line with it.
  ///
  /// Marked outstanding like a write: a `0x7F` refusal names no sub-code, and
  /// without the mark a refused read would be logged but shown nowhere.
  Future<void> requestConferenceState() async {
    if (!_deviceUiGateOpen('conf GET', advertised: supportsConference)) return;
    _conferenceLastSet = null;
    _conferenceRequested = null;
    _clearDeviceUiErrorFor(DeviceUiSurface.conference);
    _pendingDeviceUiWrite = DeviceUiSurface.conference;
    _appDebugLogService?.info('conf GET -> [0xC5][0x24]', tag: 'DeviceUI');
    await sendFrame(buildConferenceGetFrame());
  }

  /// Turn the switch on or off (`0xC5 0x25`). On joins the conference
  /// channels the radio lacks; off removes nothing.
  Future<void> setConference(bool on) async {
    if (!_deviceUiGateOpen('conf SET', advertised: supportsConference)) return;
    _conferenceLastSet = null;
    _conferenceRequested = on;
    _clearDeviceUiErrorFor(DeviceUiSurface.conference);
    _pendingDeviceUiWrite = DeviceUiSurface.conference;
    _appDebugLogService?.info(
      'conf SET -> [0xC5][0x25][${on ? 1 : 0}]',
      tag: 'DeviceUI',
    );
    notifyListeners();
    await sendFrame(buildConferenceSetFrame(on: on));
  }

  void _clearDeviceUiErrorFor(DeviceUiSurface surface) {
    if (_deviceUiErrorSurface != surface) return;
    _deviceUiError = null;
    _deviceUiErrorSurface = null;
  }

  void _handleConferenceReply(ConferenceReply reply) {
    final counts = reply.counts;
    // A GET answered while a SET is still out is the older value, and the SET
    // still owns any refusal that follows.
    if (counts == null && _conferenceRequested != null) {
      _appDebugLogService?.info(
        'conf GET reply on=${reply.on} ignored: a SET is outstanding',
        tag: 'DeviceUI',
      );
      return;
    }
    if (_pendingDeviceUiWrite == DeviceUiSurface.conference) {
      _pendingDeviceUiWrite = null;
    }
    _conferenceOn = reply.on;
    if (counts == null) {
      _appDebugLogService?.info('conf reply: on=${reply.on}', tag: 'DeviceUI');
      notifyListeners();
      return;
    }

    // The radio's re-read value is the truth; the request is only kept to tell
    // "turned off as asked" from "the write did not take".
    final requested = _conferenceRequested ?? reply.on;
    _conferenceRequested = null;
    final outcome = ConferenceSetOutcome(requested: requested, reply: reply);
    _conferenceLastSet = outcome;
    _appDebugLogService?.info(
      'conf SET reply: asked=${requested ? 1 : 0} on=${reply.on} $counts',
      tag: 'DeviceUI',
    );
    if (outcome.keptOff) {
      _setDeviceUiError(
        DeviceUiSurface.conference,
        'The radio kept Queen City Con off',
      );
    } else {
      notifyListeners();
    }
    // The radio's channel table changed, so the list is stale until re-read.
    if (counts.joined > 0) unawaited(getChannels(force: true));
  }

  /// Single entry point for `0xC5`: both surfaces and the shared error sub-code
  /// ride one command byte, so the matrix parser is tried first (it owns 0x7F)
  /// and the scope parser handles what is left.
  void _handleDeviceUiReply(Uint8List frame) {
    // Parse ONCE and hand the result down. Parsing here to route and again in
    // the handler lets the two copies drift, so a later edit to one could drop
    // a valid frame.
    final matrix = parseButtonMatrixReply(frame);
    if (matrix != null) {
      _handleButtonMatrixReply(matrix);
      return;
    }
    final scope = parseNotifyScopeReply(frame);
    if (scope != null) {
      _handleNotifyScopeReply(scope);
      return;
    }
    final alert = parseAlertOutputReply(frame);
    if (alert != null) {
      _handleAlertOutputReply(alert);
      return;
    }
    final advert = parseCapabilityAdvertReply(frame);
    if (advert != null) {
      _handleCapabilityAdvertReply(advert);
      return;
    }
    final gps = parseGpsModeReply(frame);
    if (gps != null) {
      _handleGpsModeReply(gps);
      return;
    }
    final tune = parseChannelTuneReply(frame);
    if (tune != null) {
      _handleChannelTuneReply(tune);
      return;
    }
    final chNotify = parseChannelNotifyReply(frame);
    if (chNotify != null) {
      _handleChannelNotifyReply(
        chNotify,
        isWrite: frame[1] == offbandUiChannelNotifySet,
      );
      return;
    }
    final tunes = parseTuneReply(frame);
    if (tunes != null) {
      _handleTuneReply(tunes);
      return;
    }
    final screen = parseScreenSettingsReply(frame);
    if (screen != null) {
      _handleScreenSettingsReply(screen);
      return;
    }
    final indicator = parseIndicatorReply(frame);
    if (indicator != null) {
      _handleIndicatorReply(indicator);
      return;
    }
    final dmIntro = parseDmIntroSettingsReply(frame);
    if (dmIntro != null) {
      _handleDmIntroSettingsReply(
        dmIntro,
        isWrite: frame[1] == offbandUiDmIntroSet,
      );
      return;
    }
    final held = parseIntroHeldReply(frame);
    if (held != null) {
      handleIntroHeld(held);
      return;
    }
    final revoked = parseIntroRevokedReply(frame);
    if (revoked != null) {
      handleIntroRevoked(revoked);
      return;
    }
    final inbound = parseIntroInbound(frame);
    if (inbound != null) {
      _handleIntroInbound(inbound);
      return;
    }
    if (frame.length > 1 && frame[1] == offbandUiIntroInbound) {
      // Refused rather than resolved to the nearer marker, so say so: the one
      // way this fix fails quietly is a marker byte this build cannot read,
      // and an unreadable marker leaves the shown requests exactly as they are
      // rather than dropping them (#1473).
      _appDebugLogService?.warn(
        'intro sweep frame not understood, requests left as they are: '
        '${frame.take(2).map((b) => '0x${b.toRadixString(16)}').join(' ')} '
        'len=${frame.length}'
        '${frame.length > 34 ? ' held=0x${frame[34].toRadixString(16)}' : ''}',
        tag: 'DeviceUI',
      );
      return;
    }
    final conference = parseConferenceReply(frame);
    if (conference != null) {
      _handleConferenceReply(conference);
      return;
    }
    final declined = parseIntroDeclineReply(frame);
    if (declined != null) {
      if (_pendingDeviceUiWrite == DeviceUiSurface.dmIntro) {
        _pendingDeviceUiWrite = null;
      }
      _appDebugLogService?.info(
        'intro DECLINE echoed for ${pubKeyToHex(declined).substring(0, 12)}…',
        tag: 'DeviceUI',
      );
      return;
    }
    _appDebugLogService?.warn(
      '0xC5 reply not understood (sub=0x'
      '${frame.length > 1 ? frame[1].toRadixString(16).padLeft(2, '0') : '??'}, '
      'len=${frame.length})',
      tag: 'DeviceUI',
    );
  }

  /// A `0x7F` refusal. The frame names no sub-code, so it is attributed to the
  /// write outstanding when it arrived; a refusal with none is still shown and
  /// logged, just not claimed by any one screen.
  void _handleDeviceUiError(OffbandUiReply reply) {
    // A refusal of our zero-payload 0x1C request means this radio predates the
    // advert, which is the NORMAL case for everything shipped so far and not a
    // failure to show anyone. The frame names no sub-code, so it is claimed
    // here only while an advert request is outstanding AND no write is: a write
    // owns its own refusal, and stealing one would hide a real error.
    if (_advertRequestOutstanding &&
        _pendingDeviceUiWrite == null &&
        reply.errorCode == offbandUiErrReasonMalformed) {
      _advertRequestOutstanding = false;
      _settleCapabilityAdvert(null);
      return;
    }
    final surface = _pendingDeviceUiWrite;
    _pendingDeviceUiWrite = null;
    _deviceUiErrorSurface = surface;
    final code = reply.errorCode;
    _deviceUiError = code == null
        ? reply.errorMessage
        : switch (surface) {
            DeviceUiSurface.gpsMode => describeGpsError(code),
            DeviceUiSurface.conference => describeConferenceError(code),
            DeviceUiSurface.alertOutput => describeAlertOutputError(code),
            _ => reply.errorMessage,
          };
    if (surface == DeviceUiSurface.conference) _conferenceRequested = null;
    final what = switch (surface) {
      DeviceUiSurface.buttonMatrix => 'Button config',
      DeviceUiSurface.notifyScope => 'Notification scope',
      DeviceUiSurface.gpsMode => 'GPS mode',
      DeviceUiSurface.channelTune => 'Channel tune',
      DeviceUiSurface.eventTone => 'Event tone',
      DeviceUiSurface.tunePlay => 'Tune preview',
      DeviceUiSurface.tuneSlot => 'Tune slot',
      DeviceUiSurface.screenSettings => 'Screen settings',
      DeviceUiSurface.channelNotify => 'Radio channel notifications',
      DeviceUiSurface.display => 'Display',
      DeviceUiSurface.led => 'LED',
      DeviceUiSurface.rotation => 'Rotation',
      DeviceUiSurface.dmIntro => 'DM introductions',
      DeviceUiSurface.conference => 'Queen City Con',
      DeviceUiSurface.alertOutput => 'Alert output',
      null => 'Device UI request',
    };
    _appDebugLogService?.warn(
      '$what refused: $_deviceUiError'
      '${reply.errorDetail == null ? '' : ' (detail ${reply.errorDetail})'}',
      tag: 'DeviceUI',
    );
    _offerDeviceUiReply(reply, errorOn: surface);
    notifyListeners();
  }

  void _handleTuneReply(OffbandUiReply reply) {
    if (reply.isError) {
      _setDeviceUiError(DeviceUiSurface.eventTone, reply.errorMessage!);
      return;
    }
    if (_pendingDeviceUiWrite == DeviceUiSurface.eventTone &&
        reply.sub == offbandUiEventToneSet) {
      _pendingDeviceUiWrite = null;
    }
    final ev = reply.eventTone;
    if (ev != null) {
      _eventTones[ev.event] = ev.state;
      _appDebugLogService?.info(
        'evtone reply: ${ev.event.label} stored=${ev.state.stored} '
        'effective=${ev.state.effective}',
        tag: 'DeviceUI',
      );
    }
    final slot = reply.tuneSlot;
    if (slot != null && slot.slot >= 0 && slot.slot < tuneSlotCount) {
      _tuneSlots[slot.slot] = slot.info;
    }
    _offerDeviceUiReply(reply);
    notifyListeners();
  }

  void _handleScreenSettingsReply(OffbandUiReply reply) {
    if (_pendingDeviceUiWrite == DeviceUiSurface.screenSettings &&
        reply.sub != offbandUiScreenGet) {
      _pendingDeviceUiWrite = null;
    }
    final s = reply.screen!;
    _screenSettings = s;
    _appDebugLogService?.info(
      'screen reply: nav=${s.navText?.name} msg=${s.messageText?.name} '
      'scroff=${s.screenOffStored}/${s.screenOffSeconds}s tz=${s.timeZone} '
      'batt=${s.batteryFullStored}/${s.batteryFullMv}mV '
      'pinned=${s.batteryPinned}',
      tag: 'DeviceUI',
    );
    notifyListeners();
  }

  /// The radio reported its own notify mode for one channel (#544).
  ///
  /// This writes the RADIO's state only. It deliberately does not read or
  /// write the app's per-channel notify setting: the two are independent, and
  /// a test asserts that a reply here leaves the app store untouched.
  void _handleChannelNotifyReply(
    RadioChannelNotifyReply reply, {
    required bool isWrite,
  }) {
    if (isWrite && _pendingDeviceUiWrite == DeviceUiSurface.channelNotify) {
      _pendingDeviceUiWrite = null;
    }
    // #1060: the wire gives a slot; the client stores an identity. Resolve the
    // slot against the synced list and drop the reply if it cannot be
    // resolved, rather than filing a mode under a slot number that may mean a
    // different channel by the time anything reads it.
    final channel = _findChannelByIndex(reply.channel);
    if (channel == null || channel.isUnusable) {
      _appDebugLogService?.warn(
        'chnotify reply for slot ${reply.channel} '
        '(mode=${reply.mode.name}) does not resolve to a known channel; '
        'dropped rather than stored against a slot number',
        tag: 'DeviceUI',
      );
      // A pending write was still cleared above, so the UI must be released
      // from "saving" even though nothing was stored.
      notifyListeners();
      return;
    }
    _channelNotifyModes[channel.pskHex] = reply.mode;
    _appDebugLogService?.info(
      'chnotify reply: ch=${reply.channel} "${channel.name}" '
      'mode=${reply.mode.name} (${isWrite ? 'write confirmed' : 'read'})',
      tag: 'DeviceUI',
    );
    notifyListeners();
  }

  void _handleIndicatorReply(IndicatorReply reply) {
    final surface = reply.surface;
    if (reply.isWrite && _pendingDeviceUiWrite == surface) {
      _pendingDeviceUiWrite = null;
    }
    if (reply.errorMessage != null) {
      _setDeviceUiError(surface, reply.errorMessage!);
      return;
    }
    if (reply.displayMode != null) _displayMode = reply.displayMode;
    if (reply.rotation != null) _displayRotation = reply.rotation;
    if (reply.ledOn != null) _ledEnabled = reply.ledOn;
    _appDebugLogService?.info(
      'indicator reply: display=${_displayMode?.name} '
      'rotation=$_displayRotation led=$_ledEnabled',
      tag: 'DeviceUI',
    );
    notifyListeners();
  }

  void _handleChannelTuneReply(OffbandUiReply reply) {
    final t = reply.channelTune;
    if (t == null) {
      // Not reachable today: parseChannelTuneReply always carries a value.
      _appDebugLogService?.warn('chtune reply with no value', tag: 'DeviceUI');
      return;
    }
    final isWrite = reply.sub == offbandUiChannelTuneSet;
    if (isWrite && _pendingDeviceUiWrite == DeviceUiSurface.channelTune) {
      _pendingDeviceUiWrite = null;
    }
    _channelTunes[t.channel] = t.tune;
    _appDebugLogService?.info(
      'chtune reply: ch=${t.channel} stored=${t.tune.stored} '
      '(${isWrite ? 'write confirmed' : 'read'})',
      tag: 'DeviceUI',
    );
    notifyListeners();
  }

  void _handleGpsModeReply(OffbandUiReply reply) {
    if (reply.isError) {
      _deviceUiErrorSurface = DeviceUiSurface.gpsMode;
      _deviceUiError = reply.errorMessage;
      _appDebugLogService?.warn(
        'GPS mode reply rejected: ${reply.errorMessage}',
        tag: 'DeviceUI',
      );
      notifyListeners();
      return;
    }
    final g = reply.gps;
    if (g == null) {
      // Not reachable today: parseGpsModeReply returns an error reply whenever
      // it cannot build a state. Checked rather than asserted across files.
      _appDebugLogService?.warn('gps reply with no state', tag: 'DeviceUI');
      return;
    }
    final isWrite = reply.sub == offbandUiGpsSet;
    if (isWrite && _pendingDeviceUiWrite == DeviceUiSurface.gpsMode) {
      _pendingDeviceUiWrite = null;
    }
    _gpsModeState = g;
    _appDebugLogService?.info(
      'gps reply: mode=${g.mode.name} '
      'stored=0x${g.storedMode.toRadixString(16).padLeft(2, '0')} '
      'ps_ok=${g.powerSaveAvailable ? 1 : 0} '
      'activity=${g.activity?.name ?? 'unknown'} '
      'interval=${g.intervalSeconds}s wait=${g.waitSeconds}s '
      '(${isWrite ? 'write confirmed' : 'read'})',
      tag: 'DeviceUI',
    );
    // The radio's gps_enabled is what this reply resolved, and the legacy
    // `gps` custom var mirrors it. Keep the mirror honest so the 0xC1 poll
    // follows a mode change made here, but never invent the var on a radio
    // that did not report one.
    final vars = _currentCustomVars;
    if (vars != null && vars.containsKey('gps')) {
      final enabled = g.mode == GpsMode.off ? '0' : '1';
      if (vars['gps'] != enabled) {
        vars['gps'] = enabled;
        _reconcileGpsPolling();
      }
    }
    notifyListeners();
  }

  void _handleButtonMatrixReply(OffbandUiReply reply) {
    if (reply.isError) {
      _handleDeviceUiError(reply);
      return;
    }
    if (_pendingDeviceUiWrite == DeviceUiSurface.buttonMatrix &&
        reply.sub == offbandUiMatrixSet) {
      _pendingDeviceUiWrite = null;
    }
    if (reply.matrix != null) {
      final m = reply.matrix!;
      _appDebugLogService?.info(
        'matrix GET reply: mask=0x${m.supportedActions.toRadixString(16).padLeft(2, '0')} '
        'rows=${m.assignments.length} '
        '[${m.assignments.entries.map((e) => '${e.key.label}=${e.value.label}').join(', ')}]',
        tag: 'DeviceUI',
      );
      _buttonMatrix = m;
    } else if (reply.setSequence != null && reply.setAction != null) {
      _appDebugLogService?.info(
        'matrix SET confirmed: ${reply.setSequence!.label} = '
        '${reply.setAction!.label}',
        tag: 'DeviceUI',
      );
      final held = _buttonMatrix;
      if (held == null) {
        // A device-confirmed write with nothing to fold it into. Never drop it
        // silently: re-read so the client matches what the device just did.
        requestButtonMatrix();
      } else {
        _buttonMatrix = held.withAssignment(
          reply.setSequence!,
          reply.setAction!,
        );
      }
    }
    notifyListeners();
  }

  void _handleNotifyScopeReply(OffbandUiReply reply) {
    if (_pendingDeviceUiWrite == DeviceUiSurface.notifyScope &&
        reply.sub == offbandUiScopeSet) {
      _pendingDeviceUiWrite = null;
    }
    if (reply.isError) {
      _deviceUiErrorSurface = DeviceUiSurface.notifyScope;
      _deviceUiError = reply.errorMessage;
      _appDebugLogService?.warn(
        'Notification scope refused: ${reply.errorMessage}',
        tag: 'DeviceUI',
      );
    } else {
      final scope = reply.scope;
      if (scope == null) {
        // Not reachable today: parseNotifyScopeReply returns an error reply
        // when the scope code is unknown, so a non-error reply always carries
        // one. That invariant lives in another file, so it is checked here
        // rather than asserted with a bang across the boundary.
        _appDebugLogService?.warn(
          'scope reply with no scope (sub=0x'
          '${reply.sub.toRadixString(16).padLeft(2, '0')})',
          tag: 'DeviceUI',
        );
      } else {
        _appDebugLogService?.info(
          'scope reply: ${scope.label} '
          '(sub=0x${reply.sub.toRadixString(16).padLeft(2, '0')}, '
          '${reply.sub == offbandUiScopeSet ? 'write confirmed' : 'read'})',
          tag: 'DeviceUI',
        );
        _deviceNotifyScope = scope;
      }
    }
    notifyListeners();
  }

  void _handleAlertOutputReply(OffbandUiReply reply) {
    if (_pendingDeviceUiWrite == DeviceUiSurface.alertOutput &&
        reply.sub == offbandUiAlertOutputSet) {
      _pendingDeviceUiWrite = null;
    }
    final output = reply.alertOutput;
    if (reply.isError || output == null) {
      _deviceUiErrorSurface = DeviceUiSurface.alertOutput;
      _deviceUiError = reply.errorMessage ?? 'The radio sent no alert output';
      _appDebugLogService?.warn(
        'Alert output refused: $_deviceUiError',
        tag: 'DeviceUI',
      );
    } else {
      _appDebugLogService?.info(
        'alert reply: ${output.label} '
        '(sub=0x${reply.sub.toRadixString(16).padLeft(2, '0')}, '
        '${reply.sub == offbandUiAlertOutputSet ? 'write confirmed' : 'read'})',
        tag: 'DeviceUI',
      );
      _alertOutput = output;
    }
    notifyListeners();
  }

  /// Whether the connected firmware speaks the `0xC1` GPS extension, i.e. it
  /// advertised the Offband-fork `offband_caps` byte. Stock MeshCore omits it,
  /// so 0xC1 is suppressed there rather than pinged blindly. (#144)
  bool get supportsOffbandGps => firmwareSupportsOffbandGps(_offbandCaps);

  /// Whether the connected radio persists a block list + drops blocked DMs
  /// (Offband firmware, capability-gated). Absent → app-local block only.
  bool get supportsOffbandBlock => firmwareSupportsOffbandBlock(_offbandCaps);

  /// True when the radio's block store hit `MAX_BLOCKED_KEYS` (32) and rejected
  /// an ADD (ok=0). Local block still applies; those keys just aren't portable.
  bool get blockOffloadStoreFull => _blockOffloadStoreFull;

  /// Whether this specific radio can control its external FEM LNA (#304).
  ///
  /// Gated on the capability BIT alone, firmware derives it from a runtime FEM
  /// probe, so it is a per-unit answer: two Heltec V4s can legitimately disagree
  /// depending on the fitted chip, and `rak3401` reports false by design (its
  /// SKY66122 gates LNA and PA off one line, so a toggle would kill TX).
  /// Never shortcut this to a model or version check.
  bool get supportsOffbandFemLna => firmwareSupportsOffbandFemLna(_offbandCaps);

  bool get supportsOffbandCaplog => firmwareSupportsOffbandCaplog(_offbandCaps);

  /// Current FEM LNA state as last reported by the radio, or null if unknown
  /// (pre-v16 firmware). Always reflects hardware truth, never a local guess.
  bool? get femLnaEnabled => _femLnaEnabled;

  /// Ask the radio to enable or bypass its FEM LNA. No-op unless the capability
  /// bit is set, so a non-capable radio never sees `0xC3` traffic. State is
  /// updated from the reply, not optimistically.
  Future<void> setFemLna(bool enabled) async {
    if (!isConnected || !supportsOffbandFemLna) return;
    await sendFrame(buildOffbandFemLnaSetFrame(enabled));
  }

  /// Fallback read; device-info (offset 83) is the primary source on connect.
  Future<void> requestFemLnaState() async {
    if (!isConnected || !supportsOffbandFemLna) return;
    await sendFrame(buildOffbandFemLnaGetFrame());
  }

  /// `[0xC3][sub][value]`, the value is the post-apply hardware state, so it is
  /// adopted verbatim rather than assuming a SET took effect (#304).
  void _handleOffbandFemLnaReply(Uint8List frame) {
    final reply = parseOffbandFemLnaReply(frame);
    if (reply == null) return;
    if (_femLnaEnabled == reply.enabled) return;
    _femLnaEnabled = reply.enabled;
    appLogger.info(
      'FEM LNA now ${reply.enabled ? 'enabled' : 'bypassed'}',
      tag: 'Connector',
    );
    notifyListeners();
  }

  Map<String, String>? get currentCustomVars => _currentCustomVars;
  int? get batteryMillivolts => _batteryMillivolts;
  int? get storageUsedKb => _storageUsedKb;
  int? get storageTotalKb => _storageTotalKb;
  int get maxContacts => _maxContacts;
  int get maxChannels => _maxChannels;
  Set<String> get knownContactKeys => Set.unmodifiable(_knownContactKeys);

  /// O(1) membership test for a contact by public key hex.
  ///
  /// Use this from a widget `build`, never [knownContactKeys], which copies the
  /// whole set on every call, nor a scan of [contacts]. A received contact card
  /// asks this question once per rendered chip on every connector
  /// notification. (#610)
  bool isKnownContact(String publicKeyHex) =>
      _knownContactKeys.contains(publicKeyHex);
  double? get contactSyncProgress {
    final total = _contactSyncTotal;
    if (!_isLoadingContacts || total == null || total <= 0) return null;
    return (_contactSyncReceived / total).clamp(0.0, 1.0).toDouble();
  }

  bool get isSyncingQueuedMessages =>
      _isSyncingQueuedMessages || _isProcessingDeferredQueuedContactMessages;
  bool get isShowingQueuedMessageSyncProgress =>
      _deferQueuedContactMessagesUntilContacts && isSyncingQueuedMessages;
  bool get isSyncingChannels => _isSyncingChannels;
  int get channelSyncProgress =>
      _isSyncingChannels && _totalChannelsToRequest > 0
      ? ((_nextChannelIndexToRequest / _totalChannelsToRequest) * 100).round()
      : 0;
  int? get batteryPercent => _batteryMillivolts == null
      ? null
      : estimateBatteryPercentFromMillivolts(
          _batteryMillivolts!,
          _batteryChemistryForDevice(),
        );
  RepeaterBatterySnapshot? getRepeaterBatterySnapshot(String contactKeyHex) =>
      _repeaterBatterySnapshots[contactKeyHex];
  int? getRepeaterBatteryMillivolts(String contactKeyHex) =>
      _repeaterBatterySnapshots[contactKeyHex]?.millivolts;

  void updateRepeaterBatterySnapshot(
    String contactKeyHex,
    int millivolts, {
    String source = 'unknown',
  }) {
    if (contactKeyHex.isEmpty || millivolts <= 0) return;
    final previous = _repeaterBatterySnapshots[contactKeyHex];
    final snapshot = RepeaterBatterySnapshot(
      millivolts: millivolts,
      updatedAt: DateTime.now(),
      source: source,
    );
    _repeaterBatterySnapshots[contactKeyHex] = snapshot;
    if (previous?.millivolts != millivolts) {
      notifyListeners();
    }
  }

  String _batteryChemistryForDevice() {
    final deviceId = _device?.remoteId.toString();
    if (deviceId == null || _appSettingsService == null) return 'nmc';
    return _appSettingsService!.batteryChemistryForDevice(deviceId);
  }

  List<Message> getMessages(Contact contact) {
    return _conversations[contact.publicKeyHex] ?? [];
  }

  /// The last message of a conversation, loaded or not.
  ///
  /// A conversation list cannot be built from [getMessages]: that holds only
  /// the conversations loaded this session, and a conversation loads when its
  /// chat is opened or when the radio's sync happens to deliver its contact.
  /// A reconnect restores contacts from the cache and, being since-filtered,
  /// delivers no frame for a contact that has not changed, so the DMs list
  /// was empty while Contacts was full, until the user remembered who they
  /// had been talking to and opened each chat (#1414).
  ///
  /// Prefers what is in memory, which includes a message that arrived moments
  /// ago, and falls back to the summary read from disk on connect.
  Message? lastMessageFor(Contact contact) {
    final loaded = _conversations[contact.publicKeyHex];
    if (loaded != null && loaded.isNotEmpty) return loaded.last;
    return _conversationPreviews[contact.publicKeyHex];
  }

  /// Whether [contactKeyHex]'s thread is closed off the DMs list (#1425).
  bool isThreadClosed(String contactKeyHex) =>
      _closedThreads.contains(contactKeyHex);

  /// Closes a thread off the DMs list, keeping every message.
  ///
  /// Also marks it read. An unread count on a thread that is no longer in the
  /// list would keep the DMs badge pointing at something the user cannot
  /// reach from there.
  Future<void> closeThread(String contactKeyHex) async {
    if (!_closedThreads.add(contactKeyHex)) return;
    markContactRead(contactKeyHex);
    notifyListeners();
    await _persistClosedThreads();
  }

  /// Puts a closed thread back in the list.
  ///
  /// [onRadioKeyHex] pins the call to the radio it was made on: an undo lives
  /// in a snackbar that outlives the screen, so it can be tapped after a
  /// disconnect or a switch, and reopening a thread on a radio the user never
  /// closed it on is a write to the wrong radio's list.
  Future<void> reopenThread(
    String contactKeyHex, {
    String? onRadioKeyHex,
  }) async {
    if (onRadioKeyHex != null && onRadioKeyHex != selfPublicKeyHex) return;
    if (!_closedThreads.remove(contactKeyHex)) return;
    notifyListeners();
    await _persistClosedThreads();
  }

  Future<void> deleteMessage(Message message) async {
    final contactKeyHex = message.senderKeyHex;
    final messages = _conversations[contactKeyHex];
    if (messages == null) return;
    final removed = messages.remove(message);
    if (!removed) return;
    // Explicit delete: saveMessages now merges and never removes (#343).
    await _messageStore.removeMessage(contactKeyHex, message);
    // The summary the DMs list falls back to has to follow the deletion, or
    // deleting the only message leaves the thread listed under it (#1414).
    if (messages.isEmpty) {
      _conversationPreviews.remove(contactKeyHex);
    } else {
      _conversationPreviews[contactKeyHex] = messages.last;
    }
    notifyListeners();
  }

  /// Aggregate cost of the per-contact conversation load, which runs once per
  /// contact during a pull. It is fired unawaited from the contact handler, so
  /// it escapes the frame-handler timing and has to be measured here.
  int _convLoadCount = 0;
  int _convLoadStoreMs = 0;
  int _convLoadMergeMs = 0;

  /// Resolve a held introduction the 24-hour bound should already have ended.
  ///
  /// The bound is a `Timer` in [MessageRetryService], so it dies with the
  /// process. Without this, closing the app while a DM was awaiting acceptance
  /// left that message claiming "waiting for them to accept" **forever** --
  /// the permanent lie the bound exists to prevent, and a direct breach of
  /// #1267's acceptance criterion that the state cannot be permanent.
  ///
  /// Resolved at READ time, against the message's own timestamp, so it needs
  /// no write on the load path and is idempotent. A message younger than the
  /// bound is left alone and resolves on a later open, or by its live timer if
  /// the app is still the one that sent it. The reason stays null: a timeout
  /// knows nothing about why, and only the radio can say. (#1389)
  ///
  /// It also covers the radio-switch case, which the live timer cannot:
  /// `_updateMessage` only writes a status it can find in `_conversations`,
  /// and those are wiped per radio (#1163), so a bound firing while another
  /// radio is connected correctly writes nothing anywhere. This is what
  /// resolves that message when its own radio comes back.
  /// [now] lets the caller share one clock read with the timer arming in
  /// [_applyIntroHoldSweep]. They used to read the clock separately, so a
  /// pause between the two reads could land either side of the bound: the
  /// mapping saw "still held", the arming saw "already expired" and skipped,
  /// and the message then claimed to be waiting until some later load
  /// (meshcore-client#1400 CI flake, run 48751595296).
  List<Message> _resolveStaleIntroHolds(
    List<Message> messages, {
    DateTime? now,
  }) {
    final cutoff = (now ?? DateTime.now()).subtract(
      MessageRetryService.awaitingAcceptanceBound,
    );
    var changed = 0;
    final resolved = messages.map((m) {
      if (m.status != MessageStatus.awaitingAcceptance) return m;
      final at = m.sentAt ?? m.timestamp;
      if (at.isAfter(cutoff)) return m;
      changed++;
      return m.copyWith(status: MessageStatus.notAccepted);
    }).toList();
    if (changed > 0) {
      _appDebugLogService?.info(
        '$changed held introduction(s) passed the '
        '${MessageRetryService.awaitingAcceptanceBound.inHours}h bound while '
        'nothing was tracking them, resolved to not accepted',
        tag: 'AckHash',
      );
    }
    return resolved;
  }

  /// [_resolveStaleIntroHolds], which is pure and time-dependent, so it is
  /// tested as a mapping rather than by faking a conversation load.
  @visibleForTesting
  List<Message> resolveStaleIntroHoldsForTest(List<Message> messages) =>
      _resolveStaleIntroHolds(messages);

  /// [_applyIntroHoldSweep]: the mapping plus the write and the timer.
  @visibleForTesting
  List<Message> applyIntroHoldSweepForTest(
    String contactKeyHex,
    List<Message> messages,
  ) => _applyIntroHoldSweep(contactKeyHex, messages);

  @visibleForTesting
  void seedConversationForTest(String contactKeyHex, List<Message> messages) =>
      _conversations[contactKeyHex] = List<Message>.from(messages);

  @visibleForTesting
  List<Message> conversationForTest(String contactKeyHex) =>
      List<Message>.unmodifiable(_conversations[contactKeyHex] ?? const []);

  /// How many held messages this connector is still timing. Zero is the
  /// assertion that matters after dispose.
  @visibleForTesting
  int get introHoldTimerCountForTest => _introHoldTimers.length;

  /// One timer per held message still inside the bound, so the crossing is
  /// handled in THIS session rather than at the next conversation load.
  final Map<String, Timer> _introHoldTimers = {};

  /// [_resolveStaleIntroHolds] plus the two things the pure mapping cannot do:
  /// write the resolution down, and handle a message that crosses the bound
  /// later in this session.
  ///
  /// Both gaps were real. The mapping alone left the STORE saying
  /// `awaitingAcceptance` forever, so the honest status existed only in memory
  /// and only because the sweep happened to run again; and
  /// `_loadedConversationKeys` makes that sweep run **once per contact per
  /// session**, so a message loaded at hour 23 of its hold, with no live retry
  /// timer because the process that sent it is gone, was never resolved at all
  /// while the session lasted. The owner's sessions run for days. (#1389)
  List<Message> _applyIntroHoldSweep(
    String contactKeyHex,
    List<Message> messages,
  ) {
    // One clock read for both the mapping and the timer sizing below, so the
    // two cannot disagree about whether the bound has passed.
    final now = DateTime.now();
    final resolved = _resolveStaleIntroHolds(messages, now: now);

    var changed = false;
    for (var i = 0; i < messages.length; i++) {
      if (messages[i].status != resolved[i].status) changed = true;
    }
    if (changed) {
      // Disk has to agree with what the user is about to be shown. Without
      // this the correct status depended on a later sweep, or on an unrelated
      // save happening to carry it along.
      _messageStore.saveMessages(contactKeyHex, resolved);
    }

    for (final message in resolved) {
      if (message.status != MessageStatus.awaitingAcceptance) continue;
      if (_introHoldTimers.containsKey(message.messageId)) continue;
      final at = message.sentAt ?? message.timestamp;
      // Same [now] the mapping used, so this cannot be negative: a message
      // past the bound was already resolved above and skipped by the status
      // check. Clamped anyway rather than skipped, because a skip is the one
      // outcome that leaves a message held with nothing to resolve it.
      final deadline = at.add(MessageRetryService.awaitingAcceptanceBound);
      final remaining = deadline.difference(now);
      final delay = remaining.isNegative ? Duration.zero : remaining;
      _introHoldTimers[message.messageId] = Timer(
        delay,
        () => _onIntroHoldDeadline(contactKeyHex, message.messageId, deadline),
      );
    }
    return resolved;
  }

  /// One held message's bound has elapsed, so resolve what the sweep left.
  ///
  /// [deadline] is the moment this timer was armed for, and it decides the
  /// question rather than a fresh clock read. The timer fires BECAUSE that
  /// moment arrived; asking `DateTime.now()` again put the decision on a
  /// boundary two different clocks have to agree about to the millisecond,
  /// since a timer measures elapsed time and `DateTime.now()` is a coarse wall
  /// clock. A timer that fired a tick early by that clock was told it was
  /// still inside the bound, and it had already dropped itself from the map:
  /// the message then claimed to be waiting for acceptance for the rest of the
  /// session, because the sweep that would re-arm it runs once per contact per
  /// session. That is the permanent lie the bound exists to prevent (#1416).
  ///
  /// A timer that fires late keeps the real clock, so a message older than
  /// this one resolves with it instead of waiting for its own timer.
  void _onIntroHoldDeadline(
    String contactKeyHex,
    String messageId,
    DateTime deadline,
  ) {
    _introHoldTimers.remove(messageId);
    final current = _conversations[contactKeyHex];
    if (current == null) return;
    final now = DateTime.now();
    final swept = _resolveStaleIntroHolds(
      current,
      now: now.isAfter(deadline) ? now : deadline,
    );
    _conversations[contactKeyHex] = swept;
    _messageStore.saveMessages(contactKeyHex, swept);
    notifyListeners();
  }

  @visibleForTesting
  void introHoldDeadlineForTest(
    String contactKeyHex,
    String messageId,
    DateTime deadline,
  ) => _onIntroHoldDeadline(contactKeyHex, messageId, deadline);

  /// Reads a contact's stored history, unless this session already has.
  ///
  /// The chat screen awaits this when it opens, and what it needs back is
  /// "the history is in memory now": it computes the unread divider and the
  /// jump-to-oldest-unread target from the conversation immediately after.
  /// History is otherwise read only when that contact's sync frame arrives,
  /// so a chat opened before the sync reached that contact showed an empty
  /// conversation while the messages sat on disk (#1431, the chat-side half
  /// of #1414).
  Future<void> ensureConversationLoaded(String contactKeyHex) =>
      _loadMessagesForContact(contactKeyHex);

  /// Reads of a contact's history that have started and not yet finished.
  ///
  /// The open-time read and the sync-time read race for the same contact by
  /// design. Without this a second caller got a future that was already
  /// complete while the first was still reading, so awaiting it meant
  /// nothing and the caller went on with an empty conversation (#1431).
  final Map<String, Future<void>> _conversationLoads = {};

  Future<void> _loadMessagesForContact(String contactKeyHex) {
    final inFlight = _conversationLoads[contactKeyHex];
    if (inFlight != null) return inFlight;
    if (_loadedConversationKeys.contains(contactKeyHex)) {
      return Future<void>.value();
    }
    _loadedConversationKeys.add(contactKeyHex);
    final load = _readConversation(contactKeyHex)
        .catchError((Object e) {
          // A read that failed must not leave the contact marked as loaded:
          // that is the whole session with an empty conversation and no way
          // to try again (#1431).
          _loadedConversationKeys.remove(contactKeyHex);
          appLogger.warn('Could not read the conversation: $e');
        })
        .whenComplete(() {
          // Braces, not an arrow: Map.remove returns the stored value, which
          // here is this very future, and whenComplete waits for whatever its
          // callback returns. An arrow made the load wait on itself.
          _conversationLoads.remove(contactKeyHex);
        });
    _conversationLoads[contactKeyHex] = load;
    return load;
  }

  Future<void> _readConversation(String contactKeyHex) async {
    // A chat outlives a disconnect, so this read can land after another
    // radio has connected and cleared the conversations (#1431, #853).
    final radioKeyHex = selfPublicKeyHex;

    final storeWatch = Stopwatch()..start();
    final allMessages = _applyIntroHoldSweep(
      contactKeyHex,
      await _messageStore.loadMessages(contactKeyHex),
    );
    storeWatch.stop();
    if (radioKeyHex != selfPublicKeyHex) return;
    final mergeWatch = Stopwatch()..start();
    _convLoadCount++;
    _convLoadStoreMs += storeWatch.elapsedMilliseconds;
    if (_convLoadCount % 25 == 0) {
      appLogger.info(
        'conversation loads: $_convLoadCount contacts, '
        'store=${_convLoadStoreMs}ms(WALL, spans await - includes event-loop '
        'queueing, NOT pure work) merge=${_convLoadMergeMs}ms(sync work)',
        tag: 'Perf',
      );
    }
    if (allMessages.isNotEmpty) {
      // Keep only the most recent N messages in memory to bound memory usage
      final windowedMessages = allMessages.length > _messageWindowSize
          ? allMessages.sublist(allMessages.length - _messageWindowSize)
          : allMessages;

      final currentMessages =
          _conversations[contactKeyHex] ?? const <Message>[];
      final mergedMessages = <Message>[...windowedMessages];
      final persistedKeyCounts = <String, int>{};
      for (final message in windowedMessages) {
        final key = _messageMergeKey(message);
        persistedKeyCounts[key] = (persistedKeyCounts[key] ?? 0) + 1;
      }
      final currentKeyCounts = <String, int>{};

      for (final message in currentMessages) {
        final key = _messageMergeKey(message);
        final currentCount = (currentKeyCounts[key] ?? 0) + 1;
        currentKeyCounts[key] = currentCount;
        final persistedCount = persistedKeyCounts[key] ?? 0;

        // Preserve distinct duplicates without IDs (for example same text
        // received multiple times in the same second) by only skipping the
        // overlapping occurrences that already exist in persisted storage.
        if (currentCount > persistedCount) {
          mergedMessages.add(message);
        }
      }

      // Re-sort after merging persisted and in-memory messages so the
      // conversation window remains stable after optimistic inserts.
      mergedMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      final windowedMergedMessages = mergedMessages.length > _messageWindowSize
          ? mergedMessages.sublist(mergedMessages.length - _messageWindowSize)
          : mergedMessages;

      _conversations[contactKeyHex] = windowedMergedMessages;
      notifyListeners();
    }
    mergeWatch.stop();
    _convLoadMergeMs += mergeWatch.elapsedMilliseconds;
  }

  String _messageMergeKey(Message message) {
    final messageId = message.messageId;
    if (messageId.isNotEmpty) {
      return 'id:$messageId';
    }
    return 'fallback:${message.senderKeyHex}:${message.isOutgoing}:${message.isCli}:${message.timestamp.millisecondsSinceEpoch}:${message.text}';
  }

  /// Load older messages for a contact (pagination)
  Future<List<Message>> loadOlderMessages(
    String contactKeyHex, {
    int count = 50,
  }) async {
    final allMessages = _applyIntroHoldSweep(
      contactKeyHex,
      await _messageStore.loadMessages(contactKeyHex),
    );
    final currentMessages = _conversations[contactKeyHex] ?? [];

    if (allMessages.length <= currentMessages.length) {
      return []; // No more messages to load
    }

    final currentOffset = allMessages.length - currentMessages.length;
    final fetchCount = count.clamp(0, currentOffset);
    final startIndex = currentOffset - fetchCount;

    final olderMessages = allMessages.sublist(startIndex, currentOffset);

    // Prepend to current conversation
    _conversations[contactKeyHex] = [...olderMessages, ...currentMessages];
    notifyListeners();

    return olderMessages;
  }

  List<ChannelMessage> getChannelMessages(Channel channel) {
    return _channelMessages[channel.index] ?? [];
  }

  /// Public keys (hex) of known contacts / discovered nodes whose current
  /// display name matches [name] (case-insensitive). Resolves an anonymous
  /// channel sender (name-only, no pubkey) back to identities for block
  /// matching. Multiple keys => several devices/people share the name.
  /// Resolve a claimed name to the identities behind it, known contacts first.
  ///
  /// Channel messages carry no key (#468), so a claimed name is all a channel
  /// sender gives us. A name several nodes share resolves to every one of them:
  /// callers surface the ambiguity, they never pick a winner.
  List<Contact> resolveContactsByName(String name) {
    final target = name.trim().toLowerCase();
    if (target.isEmpty) return const [];
    final byKey = <String, Contact>{};
    for (final c in [...contacts, ...discoveredContacts]) {
      if (c.name.trim().toLowerCase() != target) continue;
      byKey.putIfAbsent(c.publicKeyHex, () => c);
    }
    return byKey.values.toList();
  }

  List<String> resolveContactKeysByName(String name) =>
      resolveContactsByName(name).map((c) => c.publicKeyHex).toList();

  Future<void> deleteChannelMessage(ChannelMessage message) async {
    final channelIndex = message.channelIndex;
    if (channelIndex == null) return;
    final messages = _channelMessages[channelIndex];
    if (messages == null) return;
    final removed = messages.remove(message);
    if (!removed) return;
    // Explicit delete path: saveChannelMessages now MERGES and never removes
    // (#343), so deletion must go through removeChannelMessage or the message
    // would be resurrected on the next save.
    await _channelMessageStore.removeChannelMessage(channelIndex, message);
    notifyListeners();
  }

  int getUnreadCountForContact(Contact contact) {
    if (contact.type == advTypeRepeater) return 0;
    return getUnreadCountForContactKey(contact.publicKeyHex);
  }

  int getUnreadCountForContactKey(String contactKeyHex) {
    if (!_unreadStateLoaded) return 0;
    if (!_shouldTrackUnreadForContactKey(contactKeyHex)) return 0;
    return _contactUnreadCount[contactKeyHex] ?? 0;
  }

  int getUnreadCountForChannel(Channel channel) {
    return getUnreadCountForChannelIndex(channel.index);
  }

  int getUnreadCountForChannelIndex(int channelIndex) {
    if (!_unreadStateLoaded) return 0;
    return _findChannelByIndex(channelIndex)?.unreadCount ?? 0;
  }

  int getTotalUnreadCount() {
    if (!_unreadStateLoaded) return 0;
    return getTotalContactsUnreadCount() + getTotalChannelsUnreadCount();
  }

  int getTotalContactsUnreadCount() {
    if (!_unreadStateLoaded) return 0;
    return _cachedContactsUnreadTotal;
  }

  int getTotalChannelsUnreadCount() {
    if (!_unreadStateLoaded) return 0;
    return _cachedChannelsUnreadTotal;
  }

  /// Recalculates both cached unread totals from scratch.
  /// Called when unread state is first loaded.
  void _recalculateCachedUnreadTotals() {
    _recalculateCachedContactsUnreadTotal();
    _recalculateCachedChannelsUnreadTotal();
  }

  void _recalculateCachedContactsUnreadTotal() {
    int total = 0;
    _contactUnreadCount.forEach((contactKeyHex, count) {
      if (_shouldTrackUnreadForContactKey(contactKeyHex)) {
        total += count;
      }
    });
    _cachedContactsUnreadTotal = total;
  }

  void _recalculateCachedChannelsUnreadTotal() {
    final allChannels = _channels.isNotEmpty ? _channels : _cachedChannels;
    _cachedChannelsUnreadTotal = allChannels.fold(
      0,
      (total, ch) => total + ch.unreadCount,
    );
  }

  bool isChannelCyr2LatEnabled(int channelIndex) {
    _ensureChannelCyr2LatSettingLoaded(channelIndex);
    return _channelCyr2LatEnabled[channelIndex] ?? false;
  }

  bool isContactCyr2LatEnabled(String contactKeyHex) {
    _ensureContactCyr2LatSettingLoaded(contactKeyHex);
    return _contactCyr2LatEnabled[contactKeyHex] ?? false;
  }

  void ensureContactCyr2LatSettingLoaded(String contactKeyHex) {
    _ensureContactCyr2LatSettingLoaded(contactKeyHex);
  }

  Future<void> loadUnreadState() async {
    _contactUnreadCount
      ..clear()
      ..addAll(await _unreadStore.loadContactUnreadCount());
    _unreadStateLoaded = true;
    _recalculateCachedUnreadTotals();
    notifyListeners();
  }

  Future<void> loadCachedChannels() async {
    // #1060: a build from before `isErased` existed could persist an erased
    // (all-0xFF) record over the good list, so storage itself may hold records
    // that are not channel identities. Drop them at the boundary rather than
    // at each use: [_cachedChannels] is a fallback identity source for
    // [_findChannelByIndex] and is re-saved by the unread paths, so one that
    // slips in here comes back as the channel for live traffic and outlives
    // every radio. They carry nothing recoverable (name is U+FFFD, PSK is
    // all-ones), so dropping them loses no information.
    final loaded = await _channelStore.loadChannels();
    final usable = loaded.where((c) => !c.isUnusable).toList();
    if (usable.length != loaded.length) {
      _appDebugLogService?.warn(
        'Dropped ${loaded.length - usable.length} unusable channel record(s) '
        'from storage on load; a pre-#1060 build had persisted erased slots',
        tag: 'ChannelSync',
      );
    }
    _cachedChannels = usable;
    _recalculateCachedChannelsUnreadTotal();
  }

  void setActiveContact(String? contactKeyHex) {
    if (contactKeyHex != null &&
        !_shouldTrackUnreadForContactKey(contactKeyHex)) {
      _activeContactKey = null;
      return;
    }
    _activeContactKey = contactKeyHex;
    if (contactKeyHex != null) {
      markContactRead(contactKeyHex);
    }
  }

  void setActiveChannel(int? channelIndex) {
    _activeChannelIndex = channelIndex;
    if (channelIndex != null) {
      markChannelRead(channelIndex);
    }
  }

  void markContactRead(String contactKeyHex) {
    if (!_shouldTrackUnreadForContactKey(contactKeyHex)) return;
    final previousCount = _contactUnreadCount[contactKeyHex] ?? 0;
    if (previousCount > 0) {
      _contactUnreadCount[contactKeyHex] = 0;
      _cachedContactsUnreadTotal = (_cachedContactsUnreadTotal - previousCount)
          .clamp(0, _cachedContactsUnreadTotal);
      _appDebugLogService?.info(
        'Contact $contactKeyHex marked as read (was $previousCount unread)',
        tag: 'Unread',
      );
      _unreadStore.saveContactUnreadCount(
        Map<String, int>.from(_contactUnreadCount),
      );
      _notificationService.clearContactNotification(
        contactKeyHex,
        getTotalUnreadCount(),
      );
      notifyListeners();
    }
  }

  void setContactUnreadCount(String contactKeyHex, int count) {
    _contactUnreadCount[contactKeyHex] = count;
    _unreadStore.saveContactUnreadCount(
      Map<String, int>.from(_contactUnreadCount),
    );
    notifyListeners();
  }

  void setChannelUnreadCount(int channelIndex, int count) {
    // Don't persist channel state after disconnect, the store scope still
    // points at the last radio, so a stale write can mis-scope (#23).
    if (!isConnected) return;
    final channel = _findChannelByIndex(channelIndex);
    if (channel != null) {
      channel.unreadCount = count;
      unawaited(
        _channelStore
            .saveChannels(_channels.isNotEmpty ? _channels : _cachedChannels)
            .catchError((Object e) {
              _appDebugLogService?.error(
                'Failed to persist channel unread count: $e',
                tag: 'ChannelStore',
              );
            }),
      );
      notifyListeners();
    }
  }

  void markChannelRead(int channelIndex) {
    // Don't persist channel state after disconnect, the store scope still
    // points at the last radio, so a stale write can mis-scope (#23).
    if (!isConnected) return;
    final channel = _findChannelByIndex(channelIndex);
    if (channel != null && channel.unreadCount > 0) {
      final previousCount = channel.unreadCount;
      channel.unreadCount = 0;
      _cachedChannelsUnreadTotal = (_cachedChannelsUnreadTotal - previousCount)
          .clamp(0, _cachedChannelsUnreadTotal);
      _appDebugLogService?.info(
        'Channel ${channel.name.isNotEmpty ? channel.name : channelIndex} marked as read (was $previousCount unread)',
        tag: 'Unread',
      );
      unawaited(
        _channelStore
            .saveChannels(_channels.isNotEmpty ? _channels : _cachedChannels)
            .catchError((Object e) {
              _appDebugLogService?.error(
                'Failed to persist channels (markChannelRead): $e',
                tag: 'ChannelStore',
              );
            }),
      );
      _notificationService.clearChannelNotification(
        channelIndex,
        getTotalUnreadCount(),
      );
      notifyListeners();
    }
  }

  Future<void> setChannelCyr2LatEnabled(int channelIndex, bool enabled) async {
    _channelCyr2LatEnabled[channelIndex] = enabled;
    await _channelSettingsStore.saveCyr2LatEnabled(channelIndex, enabled);
    notifyListeners();
  }

  /// Reattaches the stored custom name to [contact], if the user set one.
  ///
  /// Call this anywhere a `Contact` is built from the radio or from
  /// `contact_store`, because neither source carries the custom name. Paths
  /// that use `copyWith` on an EXISTING contact do not need it: `copyWith`
  /// preserves `customName` unless `clearCustomName` is passed. (#750)
  /// Loads the stored custom names for [keys] into [_customNames] in one pass.
  ///
  /// Batched rather than per-contact for the reason documented on
  /// `_ensureContactCyr2LatSettingLoaded`: a notify per contact rebuilds the
  /// tree twice per contact, and each rebuild walks the contact list.
  Future<void> _loadCustomNames(Iterable<String> keys) async {
    final loaded = await Future.wait([
      for (final key in keys)
        _contactSettingsStore
            .loadCustomName(key)
            .then((name) => MapEntry(key, name)),
    ]);
    for (final entry in loaded) {
      final name = entry.value;
      if (name != null && name.trim().isNotEmpty) {
        _customNames[entry.key] = name;
      }
    }
  }

  Contact _withCustomName(Contact contact) {
    final custom = _customNames[contact.publicKeyHex];
    if (custom == null) return contact;
    return contact.copyWith(customName: custom);
  }

  /// The user's label for a contact, or null. Read by the contacts UI.
  String? customNameFor(String contactKeyHex) => _customNames[contactKeyHex];

  /// Sets or clears the user's label for a contact.
  ///
  /// Null, empty and whitespace-only all clear it, matching `Contact.name` and
  /// the store, so a user who deletes the field's text cannot end up with a
  /// blank name and no way back. (T34b, T34c)
  Future<void> setContactCustomName(String contactKeyHex, String? name) async {
    final cleaned = (name == null || name.trim().isEmpty) ? null : name;
    if (cleaned == null) {
      _customNames.remove(contactKeyHex);
    } else {
      _customNames[contactKeyHex] = cleaned;
    }
    await _contactSettingsStore.saveCustomName(contactKeyHex, cleaned);

    final index = _contacts.indexWhere((c) => c.publicKeyHex == contactKeyHex);
    if (index >= 0) {
      _contacts[index] = cleaned == null
          ? _contacts[index].copyWith(clearCustomName: true)
          : _contacts[index].copyWith(customName: cleaned);
    }
    notifyListeners();
  }

  Future<void> setContactCyr2LatEnabled(
    String contactKeyHex,
    bool enabled,
  ) async {
    _contactCyr2LatEnabled[contactKeyHex] = enabled;
    await _contactSettingsStore.saveCyr2LatEnabled(contactKeyHex, enabled);
    notifyListeners();
  }

  Future<void> _loadChannelOrder() async {
    _channelOrder = await _channelOrderStore.loadChannelOrder();
    _applyChannelOrder();
    notifyListeners();
  }

  /// Load persisted channel messages for a specific channel
  Future<void> _loadChannelMessages(int channelIndex) async {
    final lookup = _findChannelByIndexWithSource(channelIndex);
    final allMessages = await _channelMessageStore.loadChannelMessages(
      channelIndex,
    );
    if (allMessages.isNotEmpty) {
      _windowPskHex[channelIndex] = lookup.channel?.pskHex;
      _appDebugLogService?.info(
        'History load: radio '
        '${AppSettingsService.radioScopePrefix(selfPublicKeyHex)} slot '
        '$channelIndex "${lookup.channel?.name ?? ''}" psk '
        '${AppSettingsService.pskFingerprint(lookup.channel?.pskHex)} '
        '(${lookup.source}): ${allMessages.length} stored message(s)',
        tag: 'Storage',
      );
      // Keep only the most recent N messages in memory to bound memory usage,
      // or as many as are already showing, so a reload mid-session (a radio
      // settings save, #1480) keeps history the user scrolled up to.
      final current = _channelMessages[channelIndex];
      final depth = math.max(_messageWindowSize, current?.length ?? 0);
      final windowedMessages = List<ChannelMessage>.from(
        allMessages.length > depth
            ? allMessages.sublist(allMessages.length - depth)
            : allMessages,
      );

      // A message can land in memory while this load is reading the store
      // (the slot-identity reload racing a flushed held frame, #1063 review).
      // Keep it visible instead of clobbering the list with the pre-arrival
      // history. Only one the store doesn't hold yet is carried over: one it
      // holds is already in the window in its place, and appending it would
      // put old history below the newest messages (#1480).
      if (current != null) {
        for (final m in current) {
          if (_findChannelRepeatIndex(allMessages, m) < 0) {
            windowedMessages.add(m);
          }
        }
      }

      _channelMessages[channelIndex] = windowedMessages;
      notifyListeners();
    }
  }

  /// Load older channel messages (pagination)
  Future<List<ChannelMessage>> loadOlderChannelMessages(
    int channelIndex, {
    int count = 50,
  }) async {
    final allMessages = await _channelMessageStore.loadChannelMessages(
      channelIndex,
    );
    final currentMessages = _channelMessages[channelIndex] ?? [];

    if (allMessages.length <= currentMessages.length) {
      return []; // No more messages to load
    }

    final currentOffset = allMessages.length - currentMessages.length;
    final fetchCount = count.clamp(0, currentOffset);
    final startIndex = currentOffset - fetchCount;

    final olderMessages = allMessages.sublist(startIndex, currentOffset);

    // Prepend to current conversation
    _channelMessages[channelIndex] = [...olderMessages, ...currentMessages];
    notifyListeners();

    return olderMessages;
  }

  /// Load all persisted channel messages on startup
  Future<void> loadAllChannelMessages({int? maxChannels}) async {
    final channelCount = maxChannels ?? _maxChannels;
    // Load messages for all known channels (0-7 by default)
    for (int i = 0; i < channelCount; i++) {
      await _loadChannelMessages(i);
    }
  }

  void initialize({
    required MessageRetryService retryService,
    required PathHistoryService pathHistoryService,
    MeshTopologyService? topologyService,
    AppSettingsService? appSettingsService,
    TranslationService? translationService,
    BleDebugLogService? bleDebugLogService,
    AppDebugLogService? appDebugLogService,
    BackgroundService? backgroundService,
    TimeoutPredictionService? timeoutPredictionService,
    BlockService? blockService,
  }) {
    _retryService = retryService;
    _pathHistoryService = pathHistoryService;
    _topologyService = topologyService;
    _appSettingsService = appSettingsService;
    _translationService = translationService;
    _bleDebugLogService = bleDebugLogService;
    _appDebugLogService = appDebugLogService;
    _backgroundService = backgroundService;
    _timeoutPredictionService = timeoutPredictionService;
    _blockService = blockService;
    blockService?.firmwareSync = _pushBlockChange;
    _usbManager.setDebugLogService(_appDebugLogService);
    _tcpConnector.setDebugLogService(_appDebugLogService);

    // Initialize notification service
    _notificationService.initialize();
    _loadChannelOrder();

    // Initialize retry service callbacks
    _retryService?.initialize(
      RetryServiceConfig(
        sendMessage: _sendMessageDirect,
        addMessage: _addMessage,
        updateMessage: _updateMessage,
        clearContactPath: clearContactPath,
        setContactPath: setContactPath,
        calculateTimeout: (pathLength, messageBytes, {String? contactKey}) =>
            calculateTimeout(
              pathLength: pathLength,
              messageBytes: messageBytes,
              contactKey: contactKey,
            ),
        getSelfPublicKey: () => _selfPublicKey,
        prepareContactOutboundText: prepareContactOutboundText,
        appSettingsService: appSettingsService,
        debugLogService: _appDebugLogService,
        recordPathResult: _recordPathResult,
        selectRetryPath:
            (contactKey, attemptIndex, maxRetries, recentSelections) =>
                _selectAutoPathForAttempt(
                  contactKey,
                  attemptIndex: attemptIndex,
                  maxRetries: maxRetries,
                  recentSelections: recentSelections,
                ),
        onDeliveryObserved: (contactKey, pathLength, messageBytes, tripTimeMs) {
          final secSinceRx = DateTime.now().difference(_lastRxTime).inSeconds;
          _timeoutPredictionService?.recordObservation(
            contactKey: contactKey,
            pathLength: pathLength,
            messageBytes: messageBytes,
            tripTimeMs: tripTimeMs,
            secondsSinceLastRx: secSinceRx,
          );
        },
      ),
    );
    final maxRetries = _appSettingsService?.settings.maxMessageRetries ?? 3;
    _retryService?.setMaxRetries(maxRetries);
  }

  Future<void> loadContactCache() async {
    final cached = await _contactStore.loadContacts();
    _knownContactKeys
      ..clear()
      ..addAll(cached.map((c) => c.publicKeyHex));
    // Replace the contact list from cache here, BEFORE the awaits below, not
    // after. A live contact sync can deliver contacts while those awaits are
    // pending (an in-process radio answers inside them), and clearing after the
    // await would wipe what the sync just added, silently losing contacts on a
    // fast connect. Caught by the fake-radio connect scenario. (#755)
    // Cleared first: custom names are per radio, so a switch must not carry the
    // previous radio's labels onto contacts both radios hold. (#750, T37)
    _customNames.clear();
    _contacts
      ..clear()
      ..addAll(cached.map(_withCustomName));
    await _loadCustomNames(cached.map((c) => c.publicKeyHex));
    // Re-apply custom names over whatever is in the list now: the cached
    // contacts (loaded without names above) plus any a concurrent sync added
    // during the await. Without this a restart silently loses every rename the
    // user made, because contact_store does not hold them on purpose. (#750, T35)
    for (var i = 0; i < _contacts.length; i++) {
      _contacts[i] = _withCustomName(_contacts[i]);
    }
    // Load every contact's settings without notifying per contact, then
    // notify once. Per-contact notification rebuilt the whole tree 2x per
    // contact (600 rebuilds for 300 contacts), and each rebuild walks the
    // contact list, which is what stalled the UI for ~44s on connect.
    await Future.wait([
      for (final contact in cached) ...[
        _ensureContactCyr2LatSettingLoaded(contact.publicKeyHex, notify: false),
      ],
    ]);
    await _loadConversationPreviews();
    notifyListeners();
  }

  /// Reads which conversations exist, and their last message, in one query.
  ///
  /// Deliberately here rather than on the contact-sync path: the sync is
  /// since-filtered, so it cannot be what a conversation list depends on
  /// (#1414). Cheap enough to be unconditional, because it is one row per
  /// conversation rather than one per message.
  Future<void> _loadConversationPreviews() async {
    try {
      final latest = await _messageStore.loadLatestPerContact();
      _conversationPreviews
        ..clear()
        ..addAll(latest);
    } catch (e) {
      // A list that falls back to the loaded conversations is worse than this
      // one, and better than no list at all.
      appLogger.warn('Could not read the conversation list: $e');
      return;
    }
    // Conversations still on a pre-#920 blob, which the query cannot see.
    // Not awaited, and deliberately after the query: each one is read in full,
    // so holding up the connect for histories almost no install still has
    // would be paying everyone's connect for a few installs' catch-up.
    unawaited(_catchUpLegacyConversationPreviews());
  }

  Future<void> _catchUpLegacyConversationPreviews() async {
    final Map<String, Message> legacy;
    try {
      legacy = await _messageStore.loadLatestFromLegacyBlobs(
        _conversationPreviews.keys.toSet(),
      );
    } catch (e) {
      appLogger.warn('Could not read the older conversations: $e');
      return;
    }
    if (legacy.isEmpty) return;
    // Only fills gaps: anything that arrived or was read while this ran is
    // newer than a blob that predates the row migration.
    for (final entry in legacy.entries) {
      _conversationPreviews.putIfAbsent(entry.key, () => entry.value);
    }
    notifyListeners();
  }

  Future<void> _loadDiscoveredContactCache() async {
    final cached = await _discoveryContactStore.loadContacts();
    _discoveredContacts
      ..clear()
      ..addAll(cached);
  }

  Future<void> loadChannelSettings({int? maxChannels}) async {
    _channelCyr2LatEnabled.clear();
    final channelCount = maxChannels ?? _maxChannels;
    for (int i = 0; i < channelCount; i++) {
      _channelCyr2LatEnabled[i] = await _channelSettingsStore
          .loadCyr2LatEnabled(i);
    }
  }

  /// After an incoming DM or channel message, wait before TX so we do not
  /// collide with mesh propagation. With companion stats, scale wait by RF
  /// conditions (up to [_contactMsgBackoffMaxMs]); otherwise use
  /// [_contactMsgBackoffFallbackMs].
  int _contactMessageBackoffTargetMs() {
    if (!supportsCompanionRadioStats || _latestRadioStats == null) {
      return _contactMsgBackoffFallbackMs;
    }
    final stats = _latestRadioStats!;
    final nf = stats.noiseFloorDbm.toDouble();
    // Quieter (more negative) → lower score; noisier → higher.
    const noiseQuietDbm = -118.0;
    const noiseNoisyDbm = -88.0;
    final noiseT = ((nf - noiseQuietDbm) / (noiseNoisyDbm - noiseQuietDbm))
        .clamp(0.0, 1.0);

    final snr = stats.lastSnrDb;
    const snrGood = 12.0;
    const snrBad = -2.0;
    final snrT = (1.0 - ((snr - snrBad) / (snrGood - snrBad))).clamp(0.0, 1.0);

    final airBusy = _recentAirtimeBusyFraction();
    final severity = (math.max(noiseT, snrT) * 0.82 + airBusy * 0.18).clamp(
      0.0,
      1.0,
    );

    return (_contactMsgBackoffMinMs +
            severity * (_contactMsgBackoffMaxMs - _contactMsgBackoffMinMs))
        .round();
  }

  /// 1.0 shortly after TX/RX airtime counters increase, decaying to 0 over ~8s.
  double _recentAirtimeBusyFraction() {
    final sw = _airtimeBumpStopwatch;
    if (sw == null || !sw.isRunning) return 0;
    final ms = sw.elapsedMilliseconds;
    const windowMs = 8000;
    if (ms >= windowMs) return 0;
    return 1.0 - (ms / windowMs);
  }

  /// Start of the post-inbound cool-down: the later of BLE message RX time and
  /// companion airtime bump ([_airtimeBumpStopwatch], same as the activity dot).
  DateTime _postTxBackoffAnchor(DateTime lastInboundRxTime) {
    if (!supportsCompanionRadioStats) return lastInboundRxTime;
    final sw = _airtimeBumpStopwatch;
    if (sw == null || !sw.isRunning) return lastInboundRxTime;
    final bumpAt = DateTime.now().subtract(sw.elapsed);
    return bumpAt.isAfter(lastInboundRxTime) ? bumpAt : lastInboundRxTime;
  }

  Future<void> _waitForRadioQuiet({required DateTime lastInboundRxTime}) async {
    // Wait for backoff after inbound traffic / RF airtime (avoid collision with
    // mesh propagation). Elapsed time uses the dot's airtime bump when newer.
    final backoffTargetMs = _contactMessageBackoffTargetMs();
    final anchor = _postTxBackoffAnchor(lastInboundRxTime);
    final msSinceAnchor = DateTime.now().difference(anchor).inMilliseconds;
    if (msSinceAnchor < backoffTargetMs) {
      final waitMs = backoffTargetMs - msSinceAnchor;
      debugPrint(
        'Post-inbound backoff: waiting ${waitMs}ms '
        '(target=${backoffTargetMs}ms, anchorAge=${msSinceAnchor}ms)',
      );
      await Future<void>.delayed(Duration(milliseconds: waitMs));
    }

    // Then wait for radio silence (no RF activity for 3s)
    final msSinceRx = DateTime.now()
        .difference(_lastRadioRxTime)
        .inMilliseconds;
    if (msSinceRx >= _radioQuietMs) return;

    final deadline = DateTime.now().add(
      const Duration(milliseconds: _radioQuietMaxWaitMs),
    );
    while (DateTime.now().isBefore(deadline)) {
      final quiet = DateTime.now().difference(_lastRadioRxTime).inMilliseconds;
      if (quiet >= _radioQuietMs) {
        debugPrint('Radio quiet for ${quiet}ms, proceeding with send');
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    debugPrint(
      'Radio quiet wait exceeded ${_radioQuietMaxWaitMs}ms, sending anyway',
    );
  }

  Future<void> _sendMessageDirect(
    Contact contact,
    String text,
    int attempt,
    int timestampSeconds,
  ) async {
    if (!isConnected || text.isEmpty) return;
    // Automatic retries route here without passing sendMessage, stop them
    // too once the contact is blocked (#252).
    if (_blockService?.isBlocked(contact.publicKeyHex) ?? false) {
      appLogger.info(
        'Dropped outgoing DM retry to blocked contact',
        tag: 'Connector',
      );
      return;
    }
    try {
      await _waitForRadioQuiet(lastInboundRxTime: _lastContactMsgRxTime);
      final outboundText = prepareContactOutboundText(contact, text);
      await sendFrame(
        buildSendTextMsgFrame(
          contact.publicKey,
          outboundText,
          attempt: attempt,
          timestampSeconds: timestampSeconds,
        ),
      );
    } catch (e) {
      appLogger.error('Failed to send message: $e', tag: 'Connector');
      // Propagate so MessageRetryService marks the message failed and drains the
      // per-contact queue. Swallowing here left the message "active" forever and
      // silently blocked every later DM to the contact until reconnect (#395).
      rethrow;
    }
  }

  void _updateMessage(Message message) {
    final contactKey = pubKeyToHex(message.senderKey);
    final messages = _conversations[contactKey];
    if (messages != null) {
      final index = messages.indexWhere(
        (m) => m.messageId == message.messageId,
      );
      if (index != -1) {
        messages[index] = message;
        _messageStore.saveMessages(contactKey, messages);
        notifyListeners();
      }
    }

    // If this is a reaction message, update the target message's reaction status
    final reactionInfo = ReactionHelper.parseReaction(message.text);
    // Terminal statuses only. `notAccepted` joins them because a reaction sent
    // to a contact that never accepted the introduction is finished, and its
    // chip should stop showing as in flight. `awaitingAcceptance` is
    // deliberately absent: that one is still outstanding. (#1383)
    if (reactionInfo != null &&
        (message.status == MessageStatus.delivered ||
            message.status == MessageStatus.failed ||
            message.status == MessageStatus.notAccepted)) {
      final contactKey2 = pubKeyToHex(message.senderKey);
      _setReactionStatus(contactKey2, reactionInfo, message.status);
      _messageStore.saveMessages(
        contactKey2,
        _conversations[contactKey2] ?? [],
      );
      notifyListeners();
    }
  }

  Future<TranslationResult?> translateContactMessage(
    String contactKeyHex,
    Message message, {
    bool manualTranslation = false,
  }) async {
    try {
      if (message.translatedText?.trim().isNotEmpty == true ||
          (!manualTranslation &&
              message.translationStatus != MessageTranslationStatus.none)) {
        return null;
      }
      final service = _translationService;
      if (service == null ||
          !(manualTranslation
              ? service.canTranslateIncoming(
                  text: message.text,
                  isCli: message.isCli,
                  isOutgoing: message.isOutgoing,
                )
              : service.shouldAutoTranslateIncoming(
                  text: message.text,
                  isCli: message.isCli,
                  isOutgoing: message.isOutgoing,
                ))) {
        return null;
      }
      final targetLanguageCode = service.resolvedIncomingLanguageCode(
        _appSettingsService?.settings.languageOverride,
      );
      final result = await service.translateIncomingText(
        text: message.text,
        targetLanguageCode: targetLanguageCode,
      );
      if (result == null) {
        return null;
      }
      final translated = result.status == MessageTranslationStatus.completed
          ? result.translatedText
          : null;
      _updateStoredContactMessage(
        contactKeyHex,
        message.messageId,
        (current) => current.copyWith(
          translatedText: translated,
          translatedLanguageCode: result.detectedLanguageCode,
          translationStatus: result.status,
          translationModelId: result.modelId,
        ),
      );
      return result;
    } catch (error) {
      appLogger.warn('Translation failed for contact message: $error');
      return null;
    }
  }

  Future<TranslationResult?> translateChannelMessage(
    int channelIndex,
    ChannelMessage message, {
    bool manualTranslation = false,
  }) async {
    try {
      if (message.translatedText?.trim().isNotEmpty == true ||
          (!manualTranslation &&
              message.translationStatus != MessageTranslationStatus.none)) {
        return null;
      }
      final service = _translationService;
      if (service == null ||
          !(manualTranslation
              ? service.canTranslateIncoming(
                  text: message.text,
                  isCli: false,
                  isOutgoing: message.isOutgoing,
                )
              : service.shouldAutoTranslateIncoming(
                  text: message.text,
                  isCli: false,
                  isOutgoing: message.isOutgoing,
                ))) {
        return null;
      }
      final targetLanguageCode = service.resolvedIncomingLanguageCode(
        _appSettingsService?.settings.languageOverride,
      );
      final result = await service.translateIncomingText(
        text: message.text,
        targetLanguageCode: targetLanguageCode,
      );
      if (result == null) {
        return null;
      }
      var translated = result.status == MessageTranslationStatus.completed
          ? result.translatedText
          : null;
      // Strip replyInfo prefix from translated text to match stored message.text
      if (translated != null) {
        final regex = RegExp(r'^@\[[^\]]+\]\s+', dotAll: true);
        translated = translated.replaceFirst(regex, '');
      }
      _updateStoredChannelMessage(
        channelIndex,
        message.messageId,
        (current) => current.copyWith(
          translatedText: translated,
          translatedLanguageCode: result.detectedLanguageCode,
          translationStatus: result.status,
          translationModelId: result.modelId,
        ),
      );
      return result;
    } catch (error) {
      appLogger.warn('Translation failed for channel message: $error');
      return null;
    }
  }

  void _updateStoredContactMessage(
    String contactKeyHex,
    String messageId,
    Message Function(Message current) update,
  ) {
    final messages = _conversations[contactKeyHex];
    if (messages == null) {
      return;
    }
    final index = messages.indexWhere((entry) => entry.messageId == messageId);
    if (index < 0) {
      return;
    }
    messages[index] = update(messages[index]);
    _messageStore.saveMessages(contactKeyHex, messages);
    notifyListeners();
  }

  void _updateStoredChannelMessage(
    int channelIndex,
    String messageId,
    ChannelMessage Function(ChannelMessage current) update,
  ) {
    final messages = _channelMessages[channelIndex];
    if (messages == null) {
      return;
    }
    final index = messages.indexWhere((entry) => entry.messageId == messageId);
    if (index < 0) {
      return;
    }
    messages[index] = update(messages[index]);
    _channelMessageStore.saveChannelMessages(channelIndex, [messages[index]]);
    notifyListeners();
  }

  /// Saves only the messages in [messages] that are not in [before]: the ones a
  /// mutation added or replaced. Every edit to a channel message replaces it
  /// with a `copyWith` copy, so object identity tells changed from unchanged.
  ///
  /// Saving the whole window instead wrote every message in memory into the
  /// channel's stored history, so one wrong view, such as another radio's
  /// messages left on this slot, became permanent on the next save (#1163).
  Future<void> _saveChannelChanges(
    int channelIndex,
    List<ChannelMessage> messages,
    List<ChannelMessage> before,
  ) async {
    final unchanged = Set<ChannelMessage>.identity()..addAll(before);
    final changed = [
      for (final m in messages)
        if (!unchanged.contains(m)) m,
    ];
    if (changed.isEmpty) return;
    await _channelMessageStore.saveChannelMessages(channelIndex, changed);
  }

  void _recordPathResult(
    String contactPubKeyHex,
    PathSelection selection,
    bool success,
    int? tripTimeMs,
  ) {
    if (_pathHistoryService == null) return;
    final settings = _appSettingsService?.settings;
    _pathHistoryService!.recordPathResult(
      contactPubKeyHex,
      selection,
      success: success,
      tripTimeMs: tripTimeMs,
      successIncrement: settings?.routeWeightSuccessIncrement ?? 0.2,
      failureDecrement: settings?.routeWeightFailureDecrement ?? 0.2,
      maxWeight: settings?.maxRouteWeight ?? 5.0,
    );

    // Flood path attribution: when a flood delivery succeeds, credit the
    // contact's current device path so the route the ACK traveled back
    // through gets a weight boost in the path history.
    if (selection.useFlood && success) {
      final contact = _contacts.cast<Contact?>().firstWhere(
        (c) => c?.publicKeyHex == contactPubKeyHex,
        orElse: () => null,
      );
      if (contact != null &&
          contact.pathLength >= 0 &&
          contact.path.isNotEmpty) {
        _pathHistoryService!.recordFloodPathAttribution(
          contactPubKeyHex: contactPubKeyHex,
          pathBytes: contact.path,
          hopCount: contact.pathLength,
          tripTimeMs: tripTimeMs,
          successIncrement: settings?.routeWeightSuccessIncrement ?? 0.2,
          maxWeight: settings?.maxRouteWeight ?? 5.0,
        );
      }

      // Request a fresh contact from the device so the next flood
      // attribution uses the most up-to-date path.
      if (contact != null) {
        unawaited(getContactByKey(contact.publicKey));
      }
    }
  }

  PathSelection? _selectAutoPathForAttempt(
    String contactPubKeyHex, {
    required int attemptIndex,
    required int maxRetries,
    List<PathSelection> recentSelections = const [],
  }) {
    final hasKnownPaths =
        _pathHistoryService?.getRecentPaths(contactPubKeyHex).isNotEmpty ??
        false;
    if (!hasKnownPaths) {
      return null;
    }

    final selection = _pathHistoryService?.selectPathForAttempt(
      contactPubKeyHex,
      attemptIndex: attemptIndex,
      maxRetries: maxRetries,
      recentSelections: recentSelections,
    );
    if (selection != null) {
      _pathHistoryService?.recordPathAttempt(contactPubKeyHex, selection);
    }
    return selection;
  }

  Future<void> startScan({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (_state == MeshCoreConnectionState.scanning) return;

    _scanResults.clear();
    _systemScanResults.clear();
    // #808: refresh the learned not-a-radio set so the systemDevices merge
    // suppresses them this scan.
    _suppressedSystemDeviceIds
      ..clear()
      ..addAll(NonRadioDeviceStore.load());
    _setState(MeshCoreConnectionState.scanning);

    // Ensure any previous scan is fully stopped. Guard with isScanningNow to
    // avoid triggering stale native callbacks when no scan is active.
    if (FlutterBluePlus.isScanningNow) {
      try {
        await FlutterBluePlus.stopScan();
      } catch (e) {
        _appDebugLogService?.warn(
          'stopScan error in startScan (ignored): $e',
          tag: 'BLE Scan',
        );
      }
    }
    await _scanSubscription?.cancel();

    // On iOS/macOS, wait for Bluetooth to be powered on before scanning
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      // Wait for adapter state to be powered on
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        // Wait for the adapter to turn on, with timeout
        await FlutterBluePlus.adapterState
            .firstWhere((state) => state == BluetoothAdapterState.on)
            .timeout(
              const Duration(seconds: 5),
              onTimeout: () {
                _setState(MeshCoreConnectionState.disconnected);
                throw Exception('Bluetooth adapter not available');
              },
            );
      }

      // Add a small delay to allow BLE stack to fully initialize
      await Future.delayed(const Duration(milliseconds: 300));
    }

    // Surface radios already connected to the OS, by us or by another app such
    // as MeshCore, so we can attach to them. A connected BLE radio stops
    // advertising, so a scan alone never finds it; systemDevices does. Supported
    // on every native platform (Android/iOS/macOS/Linux), not web.
    if (!PlatformInfo.isWeb) {
      await _loadSystemDevicesForScan();
    }

    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      // #570: the Windows plugin's scan ignores the withServices filter, so
      // it forwards every advertiser. Android/iOS filter at the OS level from
      // the same withServices argument (never narrow those by name, or a radio
      // with a custom name advertising the service would be hidden), and web
      // gates through the browser chooser. So the name filter applies to
      // Windows only.
      final filtered = PlatformInfo.isWindows
          ? results.where(_looksLikeRadio)
          : results;
      _scanResults
        ..clear()
        ..addAll(filtered);
      _mergeSystemScanResults();
      notifyListeners();
    });

    try {
      await FlutterBluePlus.startScan(
        withServices: [Guid(MeshCoreUuids.service)],
        webOptionalServices: [Guid(MeshCoreUuids.service)],
        timeout: timeout,
        androidScanMode: AndroidScanMode.lowLatency,
      );
    } catch (error) {
      _appDebugLogService?.warn('Scan/picker failure: $error', tag: 'BLE Scan');
      _setState(MeshCoreConnectionState.disconnected);
      rethrow;
    }

    await Future.delayed(timeout);
    await stopScan();
  }

  // #570: a scan result is a radio if its advertised or cached name matches a
  // known radio prefix, or if it is the device this app currently holds. The
  // live scan has no service filter on Windows (the watcher forwards every
  // advertiser), so this is where non-radio devices are kept out of the list.
  // The connectable advertisement of a MeshCore-type radio carries its name,
  // which is the same signal the device tile already displays.
  bool _looksLikeRadio(ScanResult result) {
    if (result.device.remoteId.str == _deviceId) return true;
    final adv = result.advertisementData.advName;
    final name = adv.isNotEmpty ? adv : result.device.platformName;
    return MeshCoreUuids.matchesDeviceNamePrefix(name);
  }

  Future<void> _loadSystemDevicesForScan() async {
    try {
      final systemDevices = await FlutterBluePlus.systemDevices([
        Guid(MeshCoreUuids.service),
      ]);
      // This door is the #49 coexistence feature: surface a radio another app
      // connected (so it stopped advertising) that this app may never have
      // handshaked. So we must NOT drop entries by name (#570 / #806 option A):
      // a legitimate never-handshaked or renamed radio has no prefix to match.
      // Instead keep every entry, tag which ids came from here (no real rssi,
      // OS-connected) so the UI (#809) can group and badge them honestly, and
      // let the negative-memory store (#808) suppress ones a user-initiated
      // attach has already proven are not radios.
      //
      // The withServices argument is honored only on iOS (FBP's own doc);
      // Android and the vendored Windows plugin ignore it and return every
      // GATT-connected device. systemDevices carries no service info on any
      // native platform, so we do NOT fabricate a serviceUuids: [NUS] stamp
      // (that lied to the user and defeated downstream service filtering) and
      // we do NOT present rssi as a real value.
      final visible = systemDevices
          .where((d) => !_suppressedSystemDeviceIds.contains(d.remoteId.str))
          .toList();
      _systemConnectedIds
        ..clear()
        ..addAll(visible.map((d) => d.remoteId.str));
      _appDebugLogService?.info(
        'systemDevices: ${visible.length} OS-connected device(s) '
        '(${systemDevices.length - visible.length} suppressed) (#570)',
        tag: 'BLE Scan',
      );
      _systemScanResults
        ..clear()
        ..addAll(
          visible.map(
            (device) => ScanResult(
              device: device,
              advertisementData: AdvertisementData(
                advName: device.platformName,
                txPowerLevel: null,
                appearance: null,
                connectable: true,
                manufacturerData: const <int, List<int>>{},
                serviceData: const <Guid, List<int>>{},
                // No fabricated service list (#570): these are not advertising.
                serviceUuids: const <Guid>[],
              ),
              // rssi 0 is a sentinel meaning "OS-connected, no advertisement";
              // the tile must render it as a connected badge, never a signal
              // bar (#809). isSystemConnected() distinguishes it.
              rssi: 0,
              timeStamp: DateTime.now(),
            ),
          ),
        );
      _mergeSystemScanResults();
      notifyListeners();
    } catch (error) {
      _appDebugLogService?.warn(
        'Failed loading system BLE devices: $error',
        tag: 'BLE Scan',
      );
    }
  }

  void _mergeSystemScanResults() {
    if (_systemScanResults.isEmpty) {
      return;
    }
    final existingIds = _scanResults
        .map((result) => result.device.remoteId.str)
        .toSet();
    for (final result in _systemScanResults) {
      if (existingIds.contains(result.device.remoteId.str)) {
        continue;
      }
      _scanResults.add(result);
    }
  }

  Future<void> stopScan() async {
    // Only call FlutterBluePlus.stopScan() when a scan is actually running.
    // Calling it when idle triggers a native BLE completion callback even
    // though no scan was started. After a hot restart Dart has already freed
    // those callback handles, so the callback crashes with
    // "Callback invoked after it has been deleted".
    if (FlutterBluePlus.isScanningNow) {
      try {
        await FlutterBluePlus.stopScan();
      } catch (e) {
        _appDebugLogService?.warn(
          'stopScan error (ignored): $e',
          tag: 'BLE Scan',
        );
      }
    }
    await _scanSubscription?.cancel();
    _scanSubscription = null;

    if (_state == MeshCoreConnectionState.scanning) {
      _setState(MeshCoreConnectionState.disconnected);
    }
  }

  Future<List<String>> listUsbPorts() => _usbManager.listPorts();

  void setUsbRequestPortLabel(String label) {
    _usbManager.setRequestPortLabel(label);
  }

  void setUsbFallbackDeviceName(String label) {
    _usbManager.setFallbackDeviceName(label);
  }

  Future<void> connectUsb({
    required String portName,
    int baudRate = 115200,
  }) async {
    if (_autoReconnectInFlight) {
      await _abandonAutoReconnect('USB connect to $portName started');
    }
    await _awaitDisconnectInFlight('USB connect to $portName');
    if (_state == MeshCoreConnectionState.connecting ||
        _state == MeshCoreConnectionState.connected) {
      _appDebugLogService?.warn(
        'connectUsb ignored: already $_state',
        tag: 'USB',
      );
      return;
    }

    _appDebugLogService?.info(
      'connectUsb: port=$portName baud=$baudRate',
      tag: 'USB',
    );

    await stopScan();
    _cancelReconnectTimer();
    _manualDisconnect = false;
    _resetConnectionHandshakeState();
    _activeTransport = MeshCoreTransportType.usb;
    _usbPortName = portName;
    _setState(MeshCoreConnectionState.connecting);

    try {
      await _usbFrameSubscription?.cancel();
      _usbFrameSubscription = null;
      _appDebugLogService?.info('connectUsb: opening serial port…', tag: 'USB');
      await _usbManager.connect(portName: portName, baudRate: baudRate);
      _appDebugLogService?.info(
        'connectUsb: serial port opened, label=${_usbManager.activePortDisplayLabel}',
        tag: 'USB',
      );
      notifyListeners();
      if (PlatformInfo.isWeb) {
        await stopScan();
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
      _usbFrameSubscription = _usbManager.frameStream.listen(
        _handleFrame,
        onError: (error, stackTrace) {
          _appDebugLogService?.error('USB transport error: $error', tag: 'USB');
          unawaited(disconnect(manual: false));
        },
        onDone: () {
          _appDebugLogService?.warn('USB frame stream ended', tag: 'USB');
          unawaited(disconnect(manual: false));
        },
      );

      _setState(MeshCoreConnectionState.connected);
      _pendingInitialChannelSync = true;
      _pendingInitialQueuedMessageSync = true;
      _pendingInitialContactsSync = true;
      _appDebugLogService?.info(
        'connectUsb: requesting device info…',
        tag: 'USB',
      );
      await _requestDeviceInfo();
      _startBatteryPolling();
      if (_radioStatsPollRefCount > 0) _startRadioStatsPolling();
      var gotSelfInfo = await _waitForSelfInfo(
        timeout: const Duration(seconds: 3),
      );
      if (!gotSelfInfo) {
        _appDebugLogService?.warn(
          'connectUsb: SELF_INFO timeout, retrying…',
          tag: 'USB',
        );
        await refreshDeviceInfo();
        gotSelfInfo = await _waitForSelfInfo(
          timeout: const Duration(seconds: 3),
        );
      }
      if (!gotSelfInfo) {
        throw StateError('Timed out waiting for SELF_INFO during connect');
      }

      _appDebugLogService?.info('connectUsb: syncing time…', tag: 'USB');
      await syncTime();
      _appDebugLogService?.info('connectUsb: complete', tag: 'USB');
    } catch (error) {
      _appDebugLogService?.error('USB connection error: $error', tag: 'USB');
      await disconnect(manual: false);
      rethrow;
    }
  }

  Future<void> connectTcp({required String host, required int port}) async {
    if (_autoReconnectInFlight) {
      await _abandonAutoReconnect('TCP connect to $host:$port started');
    }
    await _awaitDisconnectInFlight('TCP connect to $host:$port');
    if (_state == MeshCoreConnectionState.connecting ||
        _state == MeshCoreConnectionState.connected) {
      _appDebugLogService?.warn(
        'connectTcp ignored: already $_state',
        tag: 'TCP',
      );
      return;
    }

    _appDebugLogService?.info('connectTcp: endpoint=$host:$port', tag: 'TCP');

    await stopScan();
    _cancelReconnectTimer();
    _manualDisconnect = false;
    _resetConnectionHandshakeState();
    _activeTransport = MeshCoreTransportType.tcp;
    _tcpHost = host;
    _tcpPort = port;
    _setState(MeshCoreConnectionState.connecting);

    try {
      Future<void> handleTcpConnectAbort({required String message}) async {
        _appDebugLogService?.warn(message, tag: 'TCP');
        final shouldResetState = shouldResetStateAfterTcpConnectAbort(
          state: _state,
          activeTransport: _activeTransport,
        );
        if (shouldResetState) {
          await disconnect(manual: false);
          return;
        }
        if (_tcpConnector.isConnected) {
          await _tcpConnector.disconnect();
        }
      }

      await _tcpConnector.cancelFrameSubscription();
      await _tcpConnector.connect(host: host, port: port);
      final isTcpConnectCancelled =
          _activeTransport != MeshCoreTransportType.tcp ||
          _state != MeshCoreConnectionState.connecting ||
          !_tcpConnector.isConnected;
      if (isTcpConnectCancelled) {
        await handleTcpConnectAbort(
          message:
              'connectTcp aborted before handshake: state=$_state transport=$_activeTransport connected=${_tcpConnector.isConnected}',
        );
        return;
      }
      notifyListeners();

      await Future<void>.delayed(const Duration(milliseconds: 200));
      final isTcpConnectCancelledAfterDelay =
          _activeTransport != MeshCoreTransportType.tcp ||
          _state != MeshCoreConnectionState.connecting ||
          !_tcpConnector.isConnected;
      if (isTcpConnectCancelledAfterDelay) {
        await handleTcpConnectAbort(
          message:
              'connectTcp aborted after connect delay: state=$_state transport=$_activeTransport connected=${_tcpConnector.isConnected}',
        );
        return;
      }
      _tcpConnector.listenFrames(
        onFrame: _handleFrame,
        onError: (error, stackTrace) {
          _appDebugLogService?.error('TCP transport error: $error', tag: 'TCP');
          unawaited(disconnect(manual: false));
        },
        onDone: () {
          _appDebugLogService?.warn('TCP frame stream ended', tag: 'TCP');
          unawaited(disconnect(manual: false));
        },
      );

      await _runConnectedHandshake();
    } catch (error) {
      _appDebugLogService?.error('TCP connection error: $error', tag: 'TCP');
      final tcpConnectCancelledBeforeHandshake =
          shouldIgnoreLateTcpConnectError(
            manualDisconnect: _manualDisconnect,
            state: _state,
            activeTransport: _activeTransport,
            tcpManagerConnected: _tcpConnector.isConnected,
          );
      if (tcpConnectCancelledBeforeHandshake) {
        _appDebugLogService?.info(
          'Ignoring late TCP connect error after cancellation/switch: state=$_state transport=$_activeTransport',
          tag: 'TCP',
        );
        return;
      }
      await disconnect(manual: false);
      rethrow;
    }
  }

  /// What TCP runs once frames flow: connected, device info, SELF_INFO (one
  /// retry), then the clock. Shared with [connectInProcessForTest] so tests
  /// drive the same sequence. (#768)
  Future<void> _runConnectedHandshake() async {
    _setState(MeshCoreConnectionState.connected);
    _pendingInitialChannelSync = true;
    _pendingInitialQueuedMessageSync = true;
    _pendingInitialContactsSync = true;
    await _requestDeviceInfo();
    _startBatteryPolling();
    if (_radioStatsPollRefCount > 0) _startRadioStatsPolling();

    var gotSelfInfo = await _waitForSelfInfo(
      timeout: const Duration(seconds: 3),
    );
    if (!gotSelfInfo) {
      await refreshDeviceInfo();
      gotSelfInfo = await _waitForSelfInfo(timeout: const Duration(seconds: 3));
    }
    if (!gotSelfInfo) {
      throw StateError('Timed out waiting for SELF_INFO during TCP connect');
    }

    await syncTime();
  }

  /// Runs the TCP handshake with frames going to [sendFrameOverrideForTest]
  /// and replies arriving through [handleFrameForTest]: the fake radio's
  /// in-process path (#768). No socket is opened.
  @visibleForTesting
  Future<void> connectInProcessForTest() async {
    _manualDisconnect = false;
    _resetConnectionHandshakeState();
    _activeTransport = MeshCoreTransportType.tcp;
    await _runConnectedHandshake();
  }

  @visibleForTesting
  static bool shouldIgnoreLateTcpConnectError({
    required bool manualDisconnect,
    required MeshCoreConnectionState state,
    required MeshCoreTransportType activeTransport,
    required bool tcpManagerConnected,
  }) {
    return manualDisconnect &&
        (state == MeshCoreConnectionState.disconnected ||
            state == MeshCoreConnectionState.disconnecting) &&
        (activeTransport != MeshCoreTransportType.tcp || !tcpManagerConnected);
  }

  /// Sets the self public key so tests can drive the incoming-message path,
  /// which bails when no self identity is known.
  @visibleForTesting
  void setSelfPublicKeyForTest(Uint8List key) => _selfPublicKey = key;

  /// Wires the channel message store the way the SELF_INFO handshake does
  /// (device scoping + PSK resolver), so integration tests (#1064) exercise
  /// the real PSK-keyed persistence path. Call after [setSelfPublicKeyForTest].
  @visibleForTesting
  void wireMessageStoreForTest() {
    _channelMessageStore.setPublicKeyHex = selfPublicKeyHex;
    _messageStore.setPublicKeyHex = selfPublicKeyHex;
    // Scoped AND loaded here, the same two steps in the same order as the
    // handshake, so a test exercises the real persistence rather than an
    // unscoped store that silently skips every write, and so "a reconnect
    // stays quiet" is testable at all (#1410).
    _introRequestAnnouncedStore.setPublicKeyHex = selfPublicKeyHex;
    _introRequestsAnnounced.clear();
    unawaited(
      _introRequestAnnouncedStore.load().then(_introRequestsAnnounced.addAll),
    );
    _closedThreadStore.setPublicKeyHex = selfPublicKeyHex;
    _closedThreadWrites = _readClosedThreads();
    _channelMessageStore.channelPskResolver = (index) =>
        _findChannelByIndex(index)?.pskHex;
  }

  @visibleForTesting
  static bool shouldResetStateAfterTcpConnectAbort({
    required MeshCoreConnectionState state,
    required MeshCoreTransportType activeTransport,
  }) {
    return state == MeshCoreConnectionState.connecting &&
        activeTransport == MeshCoreTransportType.tcp;
  }

  Future<void> connect(
    BluetoothDevice device, {
    String? displayName,
    Future<String?> Function()? linuxPairingPinProvider,
  }) => _connectBle(
    device,
    displayName: displayName,
    linuxPairingPinProvider: linuxPairingPinProvider,
    auto: false,
  );

  Future<void> _connectBle(
    BluetoothDevice device, {
    String? displayName,
    Future<String?> Function()? linuxPairingPinProvider,
    // #808: a user tapping a device to attach (auto false) is the only signal
    // trusted to learn "not a radio". Auto-reconnect never permanently hides
    // the user's own radio over a transient NUS miss.
    required bool auto,
  }) async {
    final attemptLabel = displayName ?? device.remoteId.toString();
    if (!auto && _autoReconnectInFlight) {
      await _abandonAutoReconnect('Connect to $attemptLabel started');
    }
    await _awaitDisconnectInFlight('Connect to $attemptLabel');
    if (_state == MeshCoreConnectionState.connecting ||
        _state == MeshCoreConnectionState.connected) {
      _appDebugLogService?.warn(
        'connect ignored: already $_state',
        tag: 'BLE Connect',
      );
      return;
    }

    final generation = _beginConnectAttempt(auto: auto);
    _activeTransport = MeshCoreTransportType.bluetooth;

    await stopScan();
    if (generation != _connectGeneration) return;
    _setState(MeshCoreConnectionState.connecting);
    _device = device;
    _deviceId = device.remoteId.toString();
    if (displayName != null && displayName.trim().isNotEmpty) {
      _deviceDisplayName = displayName.trim();
    } else if (device.platformName.isNotEmpty) {
      _deviceDisplayName = device.platformName;
    }
    _lastDevice = device;
    _lastDeviceId = _deviceId;
    _lastDeviceDisplayName = _deviceDisplayName;
    _manualDisconnect = false;
    _bleReleaseUnconfirmed = false;
    _bleInitialSyncStarted = false;
    if (PlatformInfo.isWeb) {
      _resetConnectionHandshakeState();
    } else {
      _dropPreviousRadioState();
    }
    unawaited(_backgroundService?.start());
    notifyListeners();

    try {
      final connectLabel = _deviceDisplayName ?? _deviceId;
      _appDebugLogService?.info(
        'Starting connect to $connectLabel',
        tag: 'BLE Connect',
      );
      await _connectionSubscription?.cancel();
      _connectionSubscription = null;
      await _notifySubscription?.cancel();
      _notifySubscription = null;
      await _mtuSubscription?.cancel();
      _mtuSubscription = null;
      _throwIfSuperseded(generation);
      _connectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected && isConnected) {
          final sinceLastRx = DateTime.now().difference(_lastRxTime);
          final lifecycle = appLifecycleState;
          // flutter_blue_plus records the reason in its own listener on the
          // same event; reading after this event is delivered avoids
          // depending on which listener runs first (#1186).
          scheduleMicrotask(() {
            _appDebugLogService?.warn(
              describeBleDrop(
                reason: device.disconnectReason,
                platform: _blePlatformName,
                platformReportsReason:
                    PlatformInfo.isIOS ||
                    PlatformInfo.isMacOS ||
                    PlatformInfo.isAndroid,
                sinceLastRx: sinceLastRx,
                lifecycle: lifecycle,
              ),
              tag: 'Connection',
            );
          });
          _handleDisconnection();
        }
      });

      if (PlatformInfo.isLinux) {
        final remoteId = device.remoteId.str;
        _appDebugLogService?.info(
          'Linux pre-connect BlueZ disconnect for $remoteId',
          tag: 'BLE Connect',
        );
        await _linuxBlePairingService.disconnectDevice(
          remoteId,
          onLog: (message) {
            _appDebugLogService?.info(message, tag: 'BLE Pair');
          },
        );
      }

      final connectTimeout = PlatformInfo.isLinux
          ? const Duration(seconds: 6)
          : const Duration(seconds: 15);
      _appDebugLogService?.info(
        'device.connect timeout set to ${connectTimeout.inSeconds}s',
        tag: 'BLE Connect',
      );
      if (PlatformInfo.isLinux) {
        Future<void> attemptConnect() {
          return device
              .connect(
                timeout: connectTimeout,
                mtu: null,
                license: License.free,
              )
              .timeout(
                connectTimeout + const Duration(seconds: 2),
                onTimeout: () {
                  throw TimeoutException(
                    'Linux connect hard-timeout after ${connectTimeout.inSeconds + 2}s',
                  );
                },
              );
        }

        try {
          await attemptConnect();
        } catch (error) {
          _appDebugLogService?.error(
            'device.connect() failure: $error',
            tag: 'BLE Connect',
          );
          final remoteId = device.remoteId.str;
          _appDebugLogService?.warn(
            'Linux immediate retry: forcing BlueZ disconnect before second connect attempt',
            tag: 'BLE Connect',
          );
          await _linuxBlePairingService.disconnectDevice(
            remoteId,
            onLog: (message) {
              _appDebugLogService?.info(message, tag: 'BLE Pair');
            },
          );
          await Future<void>.delayed(const Duration(milliseconds: 700));
          try {
            await attemptConnect();
            _appDebugLogService?.info(
              'Linux immediate retry connect succeeded',
              tag: 'BLE Connect',
            );
          } catch (retryError, retryStackTrace) {
            Object finalConnectError = retryError;
            StackTrace finalConnectStackTrace = retryStackTrace;
            final retryErrorText = retryError.toString().toLowerCase();
            final isAbortByLocal = retryErrorText.contains(
              'le-connection-abort-by-local',
            );
            var recoveredOnThirdAttempt = false;
            if (isAbortByLocal) {
              _appDebugLogService?.warn(
                'Linux immediate retry aborted by local stack; waiting and retrying once more',
                tag: 'BLE Connect',
              );
              await Future<void>.delayed(const Duration(milliseconds: 1200));
              try {
                await attemptConnect();
                _appDebugLogService?.info(
                  'Linux third-attempt connect succeeded after local abort',
                  tag: 'BLE Connect',
                );
                recoveredOnThirdAttempt = true;
              } catch (thirdError, thirdStackTrace) {
                finalConnectError = thirdError;
                finalConnectStackTrace = thirdStackTrace;
                _appDebugLogService?.error(
                  'device.connect() third-attempt failure: $thirdError',
                  tag: 'BLE Connect',
                );
              }
            }
            if (!recoveredOnThirdAttempt) {
              final recoveredByPairing = await _recoverLinuxConnectFailure(
                device,
                attemptConnect: attemptConnect,
                onRequestPin: linuxPairingPinProvider,
              );
              if (recoveredByPairing) {
                _appDebugLogService?.info(
                  'Linux connect succeeded after pairing/trust recovery',
                  tag: 'BLE Connect',
                );
              } else {
                _appDebugLogService?.error(
                  'device.connect() retry failure: $finalConnectError',
                  tag: 'BLE Connect',
                );
                Error.throwWithStackTrace(
                  _wrapLinuxConnectStageError(finalConnectError),
                  finalConnectStackTrace,
                );
              }
            }
          }
        }
      } else {
        var attempt = 0;
        while (true) {
          attempt++;
          try {
            await device.connect(
              timeout: connectTimeout,
              mtu: null,
              license: License.free,
            );
            break;
          } catch (error) {
            // Android GATT status 133 (ANDROID_SPECIFIC_ERROR) is the
            // notorious, frequently transient connect failure. Standard
            // mitigation (#522/#698): clean close, short delay, one bounded
            // retry before surfacing anything to the user.
            final isTransient133 =
                error is FlutterBluePlusException && error.code == 133;
            _appDebugLogService?.error(
              'device.connect() failure (attempt $attempt): $error',
              tag: 'BLE Connect',
            );
            if (!isTransient133 || attempt >= 2) rethrow;
            try {
              await device.disconnect(queue: false, timeout: 5);
            } catch (cleanupError) {
              _appDebugLogService?.warn(
                'cleanup disconnect before 133 retry failed: $cleanupError',
                tag: 'BLE Connect',
              );
            }
            await Future<void>.delayed(const Duration(milliseconds: 800));
            _appDebugLogService?.info(
              'retrying connect after GATT 133',
              tag: 'BLE Connect',
            );
          }
        }
      }

      if (PlatformInfo.isLinux) {
        await _ensureLinuxBleBond(
          device,
          onRequestPin: linuxPairingPinProvider,
        );
      }

      // Requesting an MTU is Android-only: flutter_blue_plus throws
      // "android-only" on every other platform before the platform code runs
      // (#683). Elsewhere the platform reports the negotiated value on its own
      // and we pick it up from the mtu stream below.
      if (PlatformInfo.isAndroid) {
        try {
          final mtu = await device.requestMtu(185);
          _appDebugLogService?.info('MTU set to: $mtu', tag: 'BLE Connect');
        } catch (e) {
          _appDebugLogService?.warn(
            'MTU request failed: $e, using default',
            tag: 'BLE Connect',
          );
        }
      }

      // The MTU can arrive or change after connect. effectiveMaxFrameSize is
      // read on every composer rebuild, so notifying here is what lets the
      // message byte budget recover from the 20-byte floor once the real value
      // is known (#592).
      await _mtuSubscription?.cancel();
      _throwIfSuperseded(generation);
      _mtuSubscription = device.mtu.listen((mtu) {
        _appDebugLogService?.info('MTU now: $mtu', tag: 'BLE Connect');
        _logComposerBudget('mtu');
        notifyListeners();
      });

      late final List<BluetoothService> services;
      try {
        services = await device.discoverServices();
      } catch (error) {
        _appDebugLogService?.error(
          'service discovery failure: $error',
          tag: 'BLE Connect',
        );
        if (PlatformInfo.isWeb &&
            error.toString().contains('GATT Server is disconnected')) {
          // Chrome Web Bluetooth intermittently disconnects between connect()
          // and service discovery; retry once to recover that transient state.
          _appDebugLogService?.warn(
            'retrying service discovery after transient web disconnect',
            tag: 'BLE Connect',
          );
          await Future<void>.delayed(const Duration(milliseconds: 300));
          await device.connect(
            timeout: const Duration(seconds: 15),
            mtu: null,
            license: License.free,
          );
          services = await device.discoverServices();
        } else {
          rethrow;
        }
      }

      _throwIfSuperseded(generation);
      BluetoothService? uartService;
      for (var service in services) {
        if (service.uuid.toString().toLowerCase() == MeshCoreUuids.service) {
          uartService = service;
          break;
        }
      }

      if (uartService == null) {
        // #808: the user chose this device and it has no MeshCore UART
        // service, so it is not a radio. Remember it so the systemDevices
        // merge stops surfacing it. Only on a user-initiated attach.
        if (!auto) {
          final id = device.remoteId.str;
          _suppressedSystemDeviceIds
            ..clear()
            ..addAll(NonRadioDeviceStore.add(id));
          _appDebugLogService?.info(
            'Remembered $id as not-a-radio (NUS discovery failed on attach) '
            '(#808)',
            tag: 'BLE Connect',
          );
        }
        throw Exception("MeshCore UART service not found");
      }

      for (var characteristic in uartService.characteristics) {
        String uuid = characteristic.uuid.toString().toLowerCase();
        if (uuid == MeshCoreUuids.rxCharacteristic) {
          _rxCharacteristic = characteristic;
        } else if (uuid == MeshCoreUuids.txCharacteristic) {
          _txCharacteristic = characteristic;
        }
      }

      if (_rxCharacteristic == null || _txCharacteristic == null) {
        throw Exception("MeshCore characteristics not found");
      }

      if (PlatformInfo.isWeb) {
        _appDebugLogService?.info(
          'Starting setNotifyValue(true)',
          tag: 'BLE Connect',
        );
        _appDebugLogService?.info(
          'Web: Calling setNotifyValue(true) without awaiting',
          tag: 'BLE Connect',
        );
        unawaited(() async {
          try {
            await _txCharacteristic!.setNotifyValue(true);
          } catch (error) {
            _appDebugLogService?.warn(
              'notify failure (web, ignored): $error',
              tag: 'BLE Connect',
            );
            _appDebugLogService?.warn(
              'Web setNotifyValue error (ignoring): $error',
              tag: 'BLE Connect',
            );
          }
        }());
        _appDebugLogService?.info(
          'setNotifyValue(true) configuration completed',
          tag: 'BLE Connect',
        );
      } else {
        bool notifySet = false;
        for (int attempt = 0; attempt < 3 && !notifySet; attempt++) {
          try {
            if (attempt > 0) {
              await Future.delayed(Duration(milliseconds: 500 * attempt));
            }
            await _txCharacteristic!.setNotifyValue(true);
            notifySet = true;
          } catch (e) {
            _appDebugLogService?.warn('notify failure: $e', tag: 'BLE Connect');
            _appDebugLogService?.warn(
              'setNotifyValue attempt ${attempt + 1}/3 failed: $e',
              tag: 'BLE Connect',
            );
            if (attempt == 2) rethrow;
          }
        }
      }
      _throwIfSuperseded(generation);
      _notifySubscription = _txCharacteristic!.onValueReceived.listen(
        _handleFrame,
        onError: (error, stackTrace) {
          _appDebugLogService?.error('BLE transport error: $error', tag: 'BLE');
          unawaited(disconnect(manual: false));
        },
      );

      _autoReconnectInFlight = false;
      _cancelReconnectTimer();
      _setState(MeshCoreConnectionState.connected);
      if (_shouldGateInitialChannelSync) {
        _hasReceivedDeviceInfo = false;
        _pendingInitialChannelSync = true;
      }
      await _startBleInitialSync();
    } catch (e) {
      if (e is _ConnectSuperseded || generation != _connectGeneration) {
        // Stop, or a newer connect, took over. Whoever did that already tore
        // this attempt down; touching state now would clobber theirs. (#997)
        // attemptLabel, not _deviceDisplayName: by now a newer connect may
        // have overwritten that with its own radio's name.
        _appDebugLogService?.info(
          'Connect to $attemptLabel abandoned: superseded',
          tag: 'BLE Connect',
        );
        return;
      }
      _appDebugLogService?.error('Connection error: $e', tag: 'BLE Connect');
      final errorText = e.toString();
      final lowerErrorText = errorText.toLowerCase();
      final isLinuxPairingFailure =
          PlatformInfo.isLinux && isLinuxBlePairingFailureText(errorText);
      final isLikelyPairingTimeout = isLikelyLinuxBlePairingTimeoutText(
        errorText,
      );
      final isConnectFailure = isLinuxBleConnectFailureText(errorText);
      final isConnectTimeoutFailure =
          isConnectFailure && lowerErrorText.contains('timed out');
      final isLinuxConnectFailure = PlatformInfo.isLinux && isConnectFailure;
      // Linux pairing failures should not enter auto-reconnect loops; user
      // needs to retry manually so they can re-enter PIN / resolve pairing.
      if (isLinuxPairingFailure) {
        _appDebugLogService?.warn(
          isLikelyPairingTimeout
              ? 'Linux pairing timed out: stopping reconnect until user retries manually'
              : 'Linux pairing failure: stopping reconnect until user retries manually',
          tag: 'BLE Connect',
        );
        await disconnect(manual: true);
      } else if (isLinuxConnectFailure) {
        _appDebugLogService?.warn(
          isConnectTimeoutFailure
              ? 'Linux connect timeout: issuing BlueZ disconnect before reconnect'
              : 'Linux connect failure: issuing BlueZ disconnect before reconnect',
          tag: 'BLE Connect',
        );
        final remoteId = _device?.remoteId.str;
        if (remoteId != null) {
          await _linuxBlePairingService.disconnectDevice(
            remoteId,
            onLog: (message) {
              _appDebugLogService?.info(message, tag: 'BLE Pair');
            },
          );
        }
        await disconnect(manual: false, skipBleDeviceDisconnect: true);
      } else {
        await disconnect(manual: false);
      }
      rethrow;
    }
  }

  Future<bool> _recoverLinuxConnectFailure(
    BluetoothDevice device, {
    required Future<void> Function() attemptConnect,
    Future<String?> Function()? onRequestPin,
  }) async {
    if (!PlatformInfo.isLinux ||
        !await _linuxBlePairingService.isBluetoothctlAvailable()) {
      return false;
    }
    final remoteId = device.remoteId.str;
    final pluginBondState = await _getLinuxPluginBondState(device);
    final trustedByBluez = await _linuxBlePairingService.isPairedAndTrusted(
      remoteId,
    );
    final needsBondRecovery =
        (pluginBondState != null &&
            pluginBondState != BmBondStateEnum.bonded) ||
        !trustedByBluez;
    if (!needsBondRecovery) {
      return false;
    }
    _appDebugLogService?.warn(
      pluginBondState == BmBondStateEnum.bonded
          ? 'Linux connect failed with an untrusted bond; attempting trust/pair recovery'
          : 'Linux connect failed before bond completed; attempting pairing fallback',
      tag: 'BLE Connect',
    );
    await _ensureLinuxBleBond(device, onRequestPin: onRequestPin);
    _appDebugLogService?.info(
      'Resetting BlueZ connection after Linux pairing/trust recovery',
      tag: 'BLE Connect',
    );
    await _linuxBlePairingService.disconnectDevice(
      remoteId,
      onLog: (message) {
        _appDebugLogService?.info(message, tag: 'BLE Pair');
      },
    );
    await Future<void>.delayed(const Duration(milliseconds: 700));
    try {
      await attemptConnect();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_wrapLinuxConnectStageError(error), stackTrace);
    }
    return true;
  }

  Object _wrapLinuxConnectStageError(Object error) {
    final errorText = error.toString();
    if (errorText.toLowerCase().contains(linuxConnectStageFailureMarker)) {
      return error;
    }
    return StateError('Linux connect stage failure: $error');
  }

  Future<BmBondStateEnum?> _getLinuxPluginBondState(
    BluetoothDevice device,
  ) async {
    try {
      final response = await FlutterBluePlusPlatform.instance.getBondState(
        BmBondStateRequest(remoteId: device.remoteId),
      );
      return response.bondState;
    } catch (error) {
      _appDebugLogService?.warn(
        'Linux getBondState unavailable for ${device.remoteId.str}: $error',
        tag: 'BLE Connect',
      );
      return null;
    }
  }

  Future<void> _ensureLinuxBleBond(
    BluetoothDevice device, {
    Future<String?> Function()? onRequestPin,
  }) async {
    final remoteId = device.remoteId.str;
    final bluetoothctlAvailable = await _linuxBlePairingService
        .isBluetoothctlAvailable();
    final beforeBondState = await _getLinuxPluginBondState(device);
    if (!bluetoothctlAvailable) {
      if (beforeBondState == BmBondStateEnum.bonded) {
        _appDebugLogService?.warn(
          'bluetoothctl unavailable; continuing with plugin bonded state',
          tag: 'BLE Connect',
        );
      } else if (beforeBondState == null) {
        _appDebugLogService?.warn(
          'bluetoothctl unavailable and plugin bond state is unknown; skipping Linux pairing fallback',
          tag: 'BLE Connect',
        );
      } else {
        _appDebugLogService?.warn(
          'bluetoothctl unavailable and device is not bonded; skipping Linux pairing fallback',
          tag: 'BLE Connect',
        );
      }
      return;
    }

    final trustedByBluez = await _linuxBlePairingService.isPairedAndTrusted(
      remoteId,
    );
    if (trustedByBluez) {
      _appDebugLogService?.info(
        'Linux BLE device already paired/trusted, skipping pairing flow',
        tag: 'BLE Connect',
      );
      return;
    }

    if (beforeBondState == BmBondStateEnum.bonded && !trustedByBluez) {
      _appDebugLogService?.warn(
        'Linux BLE device is bonded but not trusted in BlueZ; repairing trust',
        tag: 'BLE Connect',
      );
      final trustRepaired = await _linuxBlePairingService.trustDevice(
        remoteId,
        onLog: (message) {
          _appDebugLogService?.info(message, tag: 'BLE Pair');
        },
      );
      if (trustRepaired) {
        _appDebugLogService?.info(
          'Linux BLE trust repair succeeded without re-pairing',
          tag: 'BLE Connect',
        );
        return;
      }
      _appDebugLogService?.warn(
        'Linux BLE trust repair did not stick; retrying pairing flow',
        tag: 'BLE Connect',
      );
    }

    _appDebugLogService?.info(
      beforeBondState == BmBondStateEnum.bonded
          ? 'Linux BLE device still untrusted after repair; requesting pair'
          : beforeBondState == null
          ? 'Linux BLE device bond state unknown; requesting pair'
          : 'Linux BLE device not bonded, requesting pair',
      tag: 'BLE Connect',
    );
    final paired = await _linuxBlePairingService.pairAndTrust(
      remoteId: remoteId,
      onLog: (message) {
        _appDebugLogService?.info(message, tag: 'BLE Pair');
      },
      onRequestPin: onRequestPin,
    );
    if (!paired) {
      throw StateError('Linux pairing fallback failed');
    }

    final afterBondState = await _getLinuxPluginBondState(device);
    if (afterBondState != null && afterBondState != BmBondStateEnum.bonded) {
      throw StateError('Linux BLE pairing did not complete');
    } else if (afterBondState == null) {
      _appDebugLogService?.warn(
        'Linux plugin bond state unavailable after pairing; relying on BlueZ trust verification',
        tag: 'BLE Connect',
      );
    }
    final trustedAfter = await _linuxBlePairingService.isPairedAndTrusted(
      remoteId,
    );
    if (!trustedAfter) {
      throw StateError('Linux BLE trust repair did not complete');
    }
  }

  Future<bool> _waitForSelfInfo({required Duration timeout}) async {
    if (_selfPublicKey != null) return true;
    if (!isConnected) return false;

    final completer = Completer<bool>();
    late final VoidCallback listener;
    listener = () {
      if (_selfPublicKey != null) {
        if (!completer.isCompleted) {
          completer.complete(true);
        }
      } else if (!isConnected) {
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      }
    };
    addListener(listener);

    final timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.complete(false);
      }
    });

    final result = await completer.future;
    timer.cancel();
    removeListener(listener);
    return result;
  }

  Future<void> _startBleInitialSync() async {
    if (_bleInitialSyncStarted ||
        !isConnected ||
        _activeTransport != MeshCoreTransportType.bluetooth) {
      return;
    }
    _bleInitialSyncStarted = true;
    _pendingInitialChannelSync = true;
    _pendingInitialContactsSync = true;
    _pendingInitialQueuedMessageSync = true;

    await _requestDeviceInfo();
    _startBatteryPolling();
    if (_radioStatsPollRefCount > 0) _startRadioStatsPolling();

    final gotSelfInfo = await _waitForSelfInfo(
      timeout: const Duration(seconds: 3),
    );
    if (!gotSelfInfo) {
      await refreshDeviceInfo();
      await _waitForSelfInfo(timeout: const Duration(seconds: 3));
    }

    await syncTime();
    _maybeStartInitialChannelSync();
  }

  /// (Re)load the connected radio's per-radio block list and keep BlockService's
  /// notion of "me" in sync. Called when the device key is learned (device-info)
  /// and on disconnect/reset (null). loadForDevice sets the store scope + self
  /// key synchronously, so an unawaited call is safe against a concurrent block
  /// LIST dump; it also runs the #250 self-heal. Per-radio scoping is what stops
  /// a block on one radio leaking to another and re-infecting a cleared radio
  /// (#471).
  void _applySelfKeyToBlockService() {
    final service = _blockService;
    if (service == null) return;
    final key = _selfPublicKey;
    unawaited(service.loadForDevice(key == null ? null : pubKeyToHex(key)));
  }

  /// Drops the identity that scopes every per-radio store, so a read before
  /// the next radio's SELF_INFO returns nothing instead of the last radio's
  /// data (#158).
  ///
  /// Every store below treats an empty key as "no radio": loads nothing,
  /// writes nothing. That is deliberate and is the #754 precedent, so this is
  /// a fail-closed reset rather than a cache invalidation.
  ///
  /// `_selfPublicKey` goes too, because `channels_screen` builds its own store
  /// from `selfPublicKeyHex` rather than sharing these instances, so clearing
  /// only the stores here would leave that path reading a stale prefix.
  @visibleForTesting
  void clearStorageScopeKeysForTest() => _clearStorageScopeKeys();

  void _clearStorageScopeKeys() {
    _selfPublicKey = null;
    _channelMessageStore.setPublicKeyHex = '';
    _messageStore.setPublicKeyHex = '';
    _channelOrderStore.setPublicKeyHex = '';
    _channelSettingsStore.setPublicKeyHex = '';
    _channelRegionScopeStore.setPublicKeyHex = '';
    _contactSettingsStore.setPublicKeyHex = '';
    _contactStore.setPublicKeyHex = '';
    _channelStore.setPublicKeyHex = '';
    _unreadStore.setPublicKeyHex = '';
    _introRequestAnnouncedStore.setPublicKeyHex = '';
    _introRequestsAnnounced.clear();
    _closedThreadStore.setPublicKeyHex = '';
    _closedThreads.clear();
    _closedThreadsLoaded = false;
    _discoveryContactStore.setPublicKeyHex = '';
    storageService?.setPublicKeyHex = '';
    // Device-scoped: the next radio's device info supplies its own pin (#1100).
    _deviceBlePin = null;
    // Kept history a key change could not land belongs to this radio (#1128).
    _sparedFromPurge.clear();
    _applySelfKeyToBlockService();
  }

  void _resetConnectionHandshakeState() {
    _selfPublicKey = null;
    _applySelfKeyToBlockService();
    _selfName = null;
    _selfLatitude = null;
    _selfLongitude = null;
    _awaitingSelfInfo = false;
    _webInitialHandshakeRequestSent = false;
    _selfInfoRetryTimer?.cancel();
    _selfInfoRetryTimer = null;
    _hasReceivedDeviceInfo = false;
    _slotCountKnown = false;
    _dropPreviousRadioState();
    _resetSyncProgressState();
    _bleInitialSyncStarted = false;
    _pathHashByteWidth = 1;
  }

  /// Drops everything in memory that belongs to the last radio, before a new
  /// connection loads its own. Every connect calls this, on every transport.
  ///
  /// These caches are keyed by slot index or contact key, never by radio. Kept
  /// across a switch, the previous radio's slot-N messages sat in the next
  /// radio's slot-N window, and its next message on that slot saved the whole
  /// window into its own channel there (#1163; #472 put the clear only in
  /// [_resetConnectionHandshakeState], which the Bluetooth connect ran on the
  /// web alone). The channel lists go too: they answer which channel a slot
  /// holds, and the previous radio's answer is wrong for this one. All of it
  /// reloads from this radio's own store at SELF_INFO.
  void _dropPreviousRadioState() {
    _channelMessages.clear();
    _windowPskHex.clear();
    _conversations.clear();
    _loadedConversationKeys.clear();
    _conversationPreviews.clear();
    _channels.clear();
    _previousChannelsCache.clear();
    _cachedChannels = [];
    _recalculateCachedChannelsUnreadTotal();
  }

  @visibleForTesting
  void resetConnectionHandshakeStateForTest() =>
      _resetConnectionHandshakeState();

  /// What a fresh device-info does to the previous radio's device-UI values.
  @visibleForTesting
  void clearDeviceUiStateForTest() => _clearDeviceUiState();

  /// Scopes the contact stores to [radioKeyHex] and hydrates the cache, which
  /// normally happens as part of the connect handshake. (#750)
  @visibleForTesting
  Future<void> loadContactCacheForTest(String radioKeyHex) async {
    _contactStore.setPublicKeyHex = radioKeyHex;
    _contactSettingsStore.setPublicKeyHex = radioKeyHex;
    await loadContactCache();
  }

  /// Scopes the contact settings store without a connect handshake. (#750)
  @visibleForTesting
  void setContactSettingsKeyForTest(String radioKeyHex) =>
      _contactSettingsStore.setPublicKeyHex = radioKeyHex;

  /// Scopes the channel store without a connect handshake, so the persisted
  /// load path can be exercised directly. (#1060)
  @visibleForTesting
  void setChannelStoreKeyForTest(String radioKeyHex) =>
      _channelStore.setPublicKeyHex = radioKeyHex;

  /// Feeds a device frame through the normal dispatch, so parse paths can be
  /// exercised without a radio. (#578)
  @visibleForTesting
  void handleFrameForTest(List<int> frame) => _handleFrameInner(frame);

  /// When set, [sendFrame] hands frames here instead of a transport.
  @visibleForTesting
  void Function(Uint8List data)? sendFrameOverrideForTest;

  /// Observes [_maybeNotifyChannelMessage]'s decision: the slot, the display
  /// label, and the PSK + mode the notification was evaluated against (null
  /// psk/mode = suppressed because the slot was unconfirmed). Lets tests
  /// assert notify routing (#1064) without reaching the NotificationService
  /// singleton.
  @visibleForTesting
  void Function(
    int channelIndex,
    String channelName,
    String? pskHex,
    ChannelNotifyMode? mode,
  )?
  channelNotifyProbeForTest;

  /// Fires once per request alert actually raised, with the sender's key and
  /// the name shown. A test can count alerts without reaching the real
  /// NotificationService, which a set of announced keys cannot do: adding a
  /// key twice is invisible in a Set, while alerting twice is the bug (#1410).
  @visibleForTesting
  void Function(String keyHex, String name)? introRequestAlertProbeForTest;

  @visibleForTesting
  void setConnectedForTest() => _state = MeshCoreConnectionState.connected;

  // #1062 test hooks: drive the sync timeout path without real timers, seed
  // the offline cache, and observe the fail-closed slot lookup.
  @visibleForTesting
  void handleChannelSyncTimeoutForTest(int channelIndex) =>
      _handleChannelSyncTimeout(channelIndex);

  @visibleForTesting
  void seedCachedChannelsForTest(List<Channel> channels) {
    _cachedChannels = List<Channel>.from(channels);
  }

  /// The last fully-confirmed channel list this client persisted. Survives a
  /// sync that found erased slots, which is what makes a restore possible
  /// (#1060).
  List<Channel> get cachedChannels => List.unmodifiable(_cachedChannels);

  @visibleForTesting
  Channel? findChannelByIndexForTest(int index) => _findChannelByIndex(index);

  @visibleForTesting
  void setAppDebugLogServiceForTest(AppDebugLogService service) =>
      _appDebugLogService = service;

  @visibleForTesting
  void setAppSettingsServiceForTest(AppSettingsService service) =>
      _appSettingsService = service;

  /// The state a BLE link leaves behind: a radio to go back to. (#997)
  @visibleForTesting
  void primeAutoReconnectForTest(String deviceId) {
    _lastDeviceId = deviceId;
    _lastDeviceDisplayName = deviceId;
    _activeTransport = MeshCoreTransportType.bluetooth;
    _manualDisconnect = false;
  }

  /// A connect over [transport] that has opened its link and is waiting for
  /// the radio's identity, as the real connect paths leave it. (#1421)
  @visibleForTesting
  void beginHandshakeForTest(
    MeshCoreTransportType transport, {
    String? bleDeviceId,
    String? tcpHost,
    int? tcpPort,
    String? usbPortName,
  }) {
    _activeTransport = transport;
    _deviceId = bleDeviceId;
    _tcpHost = tcpHost;
    _tcpPort = tcpPort;
    _usbPortName = usbPortName;
    _state = MeshCoreConnectionState.connected;
    _awaitingSelfInfo = true;
  }

  /// Starts an automatic attempt through the real bookkeeping, without BLE.
  @visibleForTesting
  void beginAutoReconnectAttemptForTest() {
    _beginConnectAttempt(auto: true);
    _setState(MeshCoreConnectionState.connecting);
  }

  @visibleForTesting
  Map<int, List<ChannelMessage>> get channelMessagesForTest => _channelMessages;

  @visibleForTesting
  List<Contact> get contactsForTest => _contacts;

  @visibleForTesting
  List<Contact> get discoveredContactsForTest => _discoveredContacts;

  @visibleForTesting
  Map<String, List<Message>> get conversationsForTest => _conversations;

  @visibleForTesting
  Set<String> get loadedConversationKeysForTest => _loadedConversationKeys;

  void _resetSyncProgressState() {
    _pendingInitialChannelSync = false;
    _pendingInitialContactsSync = false;
    _pendingInitialQueuedMessageSync = false;
    _contactSyncTotal = null;
    _contactSyncReceived = 0;
    _contactSyncUsesSinceFilter = false;
    _contactSyncIsFull = false;
    _contactSyncDeclaredTotal = null;
    _contactSyncDeliveredKeys.clear();
    _contactFullStreams = 0;
    _recoveryRun++;
    _recoveryRadioKey = null;
    _recoveryDelivered.clear();
    _recoveryGone.clear();
    _recoveryDeclared = null;
    _recoveryWaitingSince = null;
    _recoveryCheckingKeys = false;
    _recoverySettleTimer?.cancel();
    _recoverySettleTimer = null;
    _contactSyncDecisionPending = false;
    _contactRequestWatchdog?.cancel();
    _contactRequestWatchdog = null;
    _contactRequestInFlight = false;
    _contactStreamStarted = false;
    _queuedContactRequest = null;
    final keyCheck = _pendingKeyCheck;
    if (keyCheck != null) {
      _finishKeyCheck(keyCheck, ContactKeyCheckResult.unresolved);
    }
    _untrackedByKeyAt = null;
    _isLoadingContacts = false;
    _hasLoadedContacts = false;
    _isLoadingChannels = false;
    _hasLoadedChannels = false;
    _isSyncingQueuedMessages = false;
    _deferQueuedContactMessagesUntilContacts = false;
    _isProcessingDeferredQueuedContactMessages = false;
    _queuedMessageSyncInFlight = false;
    _deferredQueuedContactMessageFrames.clear();
    _pendingQueueSync = false;
    _queueSyncTimeout?.cancel();
    _queueSyncTimeout = null;
    _queueSyncRetries = 0;
    _isSyncingChannels = false;
    // A write waiting on its re-read must hear now that the re-read will not
    // finish, not after its 30 s guard. Every disconnect passes here (#1163).
    final syncDone = _channelSyncDone;
    _channelSyncDone = null;
    if (syncDone != null && !syncDone.isCompleted) syncDone.complete(false);
    _channelSyncInFlight = false;
    _channelSyncTimeout?.cancel();
    _channelSyncTimeout = null;
    _channelSyncRetries = 0;
    _nextChannelIndexToRequest = 0;
    _totalChannelsToRequest = 0;
    _previousChannelsCache.clear();
    // #1062: a new connection starts with an unconfirmed list. Held MESSAGE
    // frames are kept: the radio already popped them from its queue, so they
    // exist nowhere else, and the holding radio's next confirmed sync files
    // them (per-radio, so a radio switch cannot leak them, #1063 review).
    // Raw sniff frames are lossy observations; a dead connection's are stale.
    _channelListSynced = false;
    _unconfirmedChannelSlots.clear();
    _erasedChannelSlots.clear();
    _slotIdentityChanges.clear();
    _heldRawChannelFrames.clear();
  }

  bool get _shouldAutoReconnect =>
      !_manualDisconnect &&
      _lastDeviceId != null &&
      _activeTransport == MeshCoreTransportType.bluetooth;

  bool get _shouldGateInitialChannelSync =>
      _activeTransport == MeshCoreTransportType.usb ||
      _activeTransport == MeshCoreTransportType.tcp ||
      (_activeTransport == MeshCoreTransportType.bluetooth &&
          PlatformInfo.isWeb);

  /// Cancels a scheduled retry and starts a fresh retry budget. Only for a
  /// user action or a successful connect, never for an automatic attempt:
  /// that reset is what kept the delay at 1 s for hours (#995).
  void _cancelReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectPolicy.reset();
    _autoReconnectGaveUp = false;
  }

  /// Bookkeeping at the start of every BLE connect. Returns the attempt's
  /// generation, which it checks after each await. (#997)
  int _beginConnectAttempt({required bool auto}) {
    _autoReconnectInFlight = auto;
    if (auto) {
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
    } else {
      _cancelReconnectTimer();
    }
    return ++_connectGeneration;
  }

  /// Called after each await in a BLE connect that precedes a write to shared
  /// connection state, so an abandoned attempt stops before it writes.
  void _throwIfSuperseded(int generation) {
    if (generation != _connectGeneration) throw const _ConnectSuperseded();
  }

  /// The app's lifecycle state, set from main.dart, so a BLE drop's log line
  /// can say whether the app was in the background (#1186).
  AppLifecycleState? appLifecycleState;

  String get _blePlatformName {
    if (PlatformInfo.isWeb) return 'web';
    if (PlatformInfo.isIOS) return 'iOS';
    if (PlatformInfo.isMacOS) return 'macOS';
    if (PlatformInfo.isAndroid) return 'Android';
    if (PlatformInfo.isWindows) return 'Windows';
    if (PlatformInfo.isLinux) return 'Linux';
    return 'this platform';
  }

  void _scheduleReconnect() {
    if (!_shouldAutoReconnect) return;
    if (_reconnectTimer?.isActive == true) return;

    final target = _lastDeviceDisplayName ?? _lastDeviceId;
    final delay = _reconnectPolicy.nextDelay(DateTime.now());
    if (delay == null) {
      _autoReconnectGaveUp = true;
      _appDebugLogService?.warn(
        'Auto-reconnect stopped: $target not reached after '
        '${_reconnectPolicy.attempts} attempt(s)',
        tag: 'Connection',
      );
      notifyListeners();
      return;
    }
    _appDebugLogService?.info(
      'Auto-reconnect attempt ${_reconnectPolicy.attempts} of '
      '${_reconnectPolicy.maxAttempts} to $target in ${delay.inSeconds}s',
      tag: 'Connection',
    );
    _reconnectTimer = Timer(delay, () async {
      if (!_shouldAutoReconnect) return;
      if (_state == MeshCoreConnectionState.connecting ||
          _state == MeshCoreConnectionState.connected) {
        return;
      }

      final device =
          _lastDevice ??
          (_lastDeviceId == null
              ? null
              : BluetoothDevice.fromId(_lastDeviceId!));
      if (device == null) return;

      try {
        await _connectBle(
          device,
          displayName: _lastDeviceDisplayName,
          auto: true,
        );
      } catch (_) {
        // A failed attempt has already scheduled the next one, through
        // disconnect(manual: false), or spent the budget.
      }
    });
    notifyListeners();
  }

  /// Ends an automatic retry, in flight or scheduled, so the user can act.
  /// The attempt in flight sees its generation change and stops. (#997)
  Future<void> _abandonAutoReconnect(String reason) async {
    _appDebugLogService?.info(
      '$reason: abandoning automatic reconnect',
      tag: 'Connection',
    );
    _connectGeneration++;
    final wasInFlight = _autoReconnectInFlight;
    _autoReconnectInFlight = false;
    if (wasInFlight) {
      await disconnect(manual: true);
    } else {
      _manualDisconnect = true;
      _cancelReconnectTimer();
      notifyListeners();
    }
  }

  /// The radio to offer on launch, saved across restarts (#1421).
  LastConnection? get lastConnection {
    // Read before storage is ready: answer "none" without latching it, so the
    // saved radio still shows once storage is up.
    if (!PrefsManager.isInitialized) return null;
    if (!_lastConnectionLoaded) {
      _lastConnection = LastConnectionStore.load();
      _lastConnectionLoaded = true;
    }
    return _lastConnection;
  }

  /// Saves and clears run in order, so a Forget right after a connect can't
  /// be undone by the connect's save landing late.
  Future<void> _lastConnectionWrites = Future<void>.value();

  Future<void> _queueLastConnectionWrite(Future<void> Function() write) {
    return _lastConnectionWrites = _lastConnectionWrites.then((_) async {
      try {
        await write();
      } catch (e) {
        _appDebugLogService?.error(
          'Last connection could not be stored: $e',
          tag: 'Connector',
        );
      }
    });
  }

  Future<void> forgetLastConnection() {
    _lastConnection = null;
    _lastConnectionLoaded = true;
    notifyListeners();
    return _queueLastConnectionWrite(LastConnectionStore.clear);
  }

  bool? _autoReconnectLastRadio;
  bool _launchReconnectTaken = false;

  /// The user asked to reconnect to the saved radio when the app opens. Off
  /// unless they turned it on.
  bool get autoReconnectLastRadio {
    if (!PrefsManager.isInitialized) return false;
    return _autoReconnectLastRadio ??= LastConnectionStore.loadAutoReconnect();
  }

  Future<void> setAutoReconnectLastRadio(bool value) {
    _autoReconnectLastRadio = value;
    notifyListeners();
    return _queueLastConnectionWrite(
      () => LastConnectionStore.saveAutoReconnect(value),
    );
  }

  /// True once per app run, when the user turned on reconnecting at launch,
  /// a radio is saved and nothing is connected yet. One attempt only: a
  /// failure leaves the user on the connect screen to choose.
  bool takeLaunchReconnect() {
    if (_launchReconnectTaken) return false;
    _launchReconnectTaken = true;
    return autoReconnectLastRadio &&
        lastConnection != null &&
        state == MeshCoreConnectionState.disconnected;
  }

  /// Called once the radio has answered with its identity, so a link that
  /// opened but never reached a radio leaves the previous record in place.
  void _rememberLastConnection() {
    final prefix = _radioPrefix;
    if (prefix == null) return;
    final record = LastConnection(
      transport: _activeTransport,
      deviceId: switch (_activeTransport) {
        MeshCoreTransportType.bluetooth => _deviceId,
        MeshCoreTransportType.usb => _usbPortName,
        MeshCoreTransportType.tcp => null,
      },
      tcpHost: _activeTransport == MeshCoreTransportType.tcp ? _tcpHost : null,
      tcpPort: _activeTransport == MeshCoreTransportType.tcp ? _tcpPort : null,
      radioName: (_selfName?.trim().isNotEmpty ?? false)
          ? _selfName!.trim()
          : prefix,
      radioPrefix: prefix,
      connectedAt: DateTime.now(),
    );
    if (!record.isReachable) {
      _appDebugLogService?.warn(
        'Last connection not saved: no endpoint for $_activeTransport',
        tag: 'Connector',
      );
      return;
    }
    _lastConnection = record;
    _lastConnectionLoaded = true;
    unawaited(
      _queueLastConnectionWrite(() => LastConnectionStore.save(record)),
    );
    // The web names ports by the label the user granted, not a port name.
    if (record.transport == MeshCoreTransportType.usb && !PlatformInfo.isWeb) {
      unawaited(
        _queueLastConnectionWrite(
          () => UsbPortNameStore.rememberRadio(
            record.deviceId!,
            record.radioName,
          ),
        ),
      );
    }
    if (record.transport == MeshCoreTransportType.tcp) {
      unawaited(
        _queueLastConnectionWrite(
          () => TcpHistoryStore.add(
            TcpHistoryEntry(
              host: record.tcpHost!,
              port: record.tcpPort!,
              radioName: record.radioName,
              connectedAt: record.connectedAt,
            ),
          ),
        ),
      );
    }
  }

  /// The status bar's Stop button: end an automatic retry now. (#997)
  Future<void> stopAutoReconnect() async {
    if (!isAutoReconnecting && !_autoReconnectGaveUp) return;
    await _abandonAutoReconnect('Stop pressed');
  }

  /// The status bar's Retry button after the retry gave up: a user connect to
  /// the same radio, with a fresh budget. (#997)
  Future<void> retryLastDevice() async {
    final device =
        _lastDevice ??
        (_lastDeviceId == null ? null : BluetoothDevice.fromId(_lastDeviceId!));
    if (device == null) return;
    await connect(device, displayName: _lastDeviceDisplayName);
  }

  /// The disconnect in progress, if any. A connect waits for it, and a second
  /// disconnect joins it, because its tail clears the device, name and state
  /// and would wipe a connection started on top of it. (#997)
  Future<void>? _disconnectInFlight;

  Future<void> disconnect({
    bool manual = true,
    bool skipBleDeviceDisconnect = false,
  }) {
    final inFlight = _disconnectInFlight;
    if (inFlight != null) {
      if (manual) {
        // The running disconnect may be an automatic one that is about to
        // schedule a retry; a manual caller means no retry.
        _manualDisconnect = true;
        _cancelReconnectTimer();
      }
      return inFlight;
    }
    final running = _disconnect(
      manual: manual,
      skipBleDeviceDisconnect: skipBleDeviceDisconnect,
    );
    _disconnectInFlight = running;
    return running.whenComplete(() {
      if (identical(_disconnectInFlight, running)) _disconnectInFlight = null;
    });
  }

  Future<void> _awaitDisconnectInFlight(String what) async {
    final inFlight = _disconnectInFlight;
    if (inFlight == null) return;
    _appDebugLogService?.info(
      '$what waiting for the previous disconnect to finish',
      tag: 'Connection',
    );
    await inFlight;
  }

  Future<void> _disconnect({
    required bool manual,
    required bool skipBleDeviceDisconnect,
  }) async {
    if (_state == MeshCoreConnectionState.disconnecting) return;
    _autoReconnectInFlight = false;
    final transportAtDisconnect = _activeTransport;
    final transportLabel = switch (transportAtDisconnect) {
      MeshCoreTransportType.bluetooth => 'BLE',
      MeshCoreTransportType.usb => 'USB',
      MeshCoreTransportType.tcp => 'TCP',
    };

    _appDebugLogService?.info(
      'Starting disconnect transport=$transportLabel manual=$manual',
      tag: 'Connection',
    );

    if (manual) {
      _manualDisconnect = true;
      _cancelReconnectTimer();
      unawaited(_backgroundService?.stop());
    } else {
      _manualDisconnect = false;
    }
    _setState(MeshCoreConnectionState.disconnecting);
    _stopBatteryPolling();
    _stopRadioStatsPolling();

    await _usbFrameSubscription?.cancel();
    _usbFrameSubscription = null;
    await _usbManager.disconnect();
    await _tcpConnector.disconnect();

    await _notifySubscription?.cancel();
    _notifySubscription = null;

    await _mtuSubscription?.cancel();
    _mtuSubscription = null;

    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _selfInfoRetryTimer?.cancel();
    _selfInfoRetryTimer = null;
    _queueSyncTimeout?.cancel();
    _queueSyncTimeout = null;
    _queueSyncRetries = 0;
    _channelSyncTimeout?.cancel();
    _channelSyncTimeout = null;
    _channelSyncRetries = 0;
    await _translationService?.releaseModel();

    if (!skipBleDeviceDisconnect) {
      _bleReleaseUnconfirmed = false;
      var released = _device == null;
      for (var attempt = 1; attempt <= 2 && !released; attempt++) {
        try {
          // Skip queued BLE operations so disconnect doesn't get stuck behind
          // them. Cap the platform-confirm wait well below FBP's 35 s default;
          // the vendored Android plugin force-closes and confirms within ~5 s
          // when the OS never reports the disconnect (#696).
          await _device?.disconnect(queue: false, timeout: 10);
          released = true;
        } catch (e) {
          _appDebugLogService?.warn(
            'Disconnect attempt $attempt failed: $e',
            tag: 'BLE Connect',
          );
          if (attempt == 1) {
            await Future<void>.delayed(const Duration(milliseconds: 500));
          }
        }
      }
      if (!released &&
          transportAtDisconnect == MeshCoreTransportType.bluetooth) {
        // Both attempts failed: the OS never confirmed the release, so this
        // device may still hold the radio and keep it from advertising
        // (#689). Surfaced as a persistent warning, never swallowed.
        _bleReleaseUnconfirmed = true;
      }
    } else {
      _appDebugLogService?.info(
        'Skipping plugin BLE disconnect and continuing cleanup',
        tag: 'BLE Connect',
      );
    }

    _device = null;
    _rxCharacteristic = null;
    _txCharacteristic = null;
    _deviceDisplayName = null;
    _deviceId = null;
    _contacts.clear();
    _contactsFullLogged = false;
    _customNames.clear(); // per radio: none may outlive the link (#750, T37b)
    _discoveredContacts.clear();
    _conversations.clear();
    _loadedConversationKeys.clear();
    _conversationPreviews.clear();
    _selfPublicKey = null;
    _applySelfKeyToBlockService();
    _selfName = null;
    _selfLatitude = null;
    _selfLongitude = null;
    _clientRepeat = null;
    _rememberedNonRepeatRadioState = null;
    _firmwareVerCode = null;
    _classification = null;
    // Capability bytes die with the connection, like the ver code above: a
    // disconnect must not leave the previous radio's capabilities showing
    // until the next device-info lands (Gemini review, task #876).
    _offbandCaps = null;
    _offbandCaps2 = null;
    _femLnaEnabled = null;
    // The advert dies with the connection for the same reason, so the next
    // radio is never gated on this one's tags (#1095).
    _capabilityAdvert = null;
    _advertState = CapabilityAdvertState.unknown;
    _advertRequestOutstanding = false;
    _advertContinuationRound = 0;
    _advertTags.clear();
    // The radio clears its own signal flag on every new connection, so holding
    // ours across one would claim an opt-in the radio no longer has (#1388).
    _dmIntroSettings = null;
    _dmIntroOptInSent = false;
    // The switch belongs to the radio that reported it (#1466).
    _conferenceOn = null;
    _conferenceRequested = null;
    _conferenceLastSet = null;
    // One radio's alert output must never show as the next one's (#1479).
    _alertOutput = null;
    // The requests belong to the radio that reported them, and the next
    // connection's sweep is the fresh truth. This is also what covers a sweep
    // whose end marker never arrived because the link dropped: the unconfirmed
    // state goes with it rather than stranding rows nothing can resolve
    // (#1401).
    _introRequests.clear();
    _introRequestsUnconfirmed.clear();
    // Bounds the queue only. What the previous radio held is already kept off
    // screen by the lookup in takeIntroRequestBanners, which drops a key the
    // request map no longer has, and the line above just emptied it.
    _introRequestsToBanner.clear();
    _ledEnabled = null;
    _displayMode = null;
    _displayRotation = null;
    _blockListRetryTimer?.cancel();
    // Per-connection debounce timers must die with the connection so a timer
    // scheduled against this radio can't fire against the next one (#838 review).
    _advertReconcileDebounce?.cancel();
    // The suppression is per connection: the next radio has its own contact
    // list and its own answer about any given key (#1399).
    _reconcileAskedKeys.clear();
    _channelsChangedDebounce?.cancel();
    _blockDumpInFlight = false;
    _blockKeysTouchedDuringDump.clear();
    _firmwareVersion = null;
    _deviceModel = null;
    _latestOffbandGpsStatus = null;
    _batteryMillivolts = null;
    _repeaterBatterySnapshots.clear();
    _batteryRequested = false;
    _awaitingSelfInfo = false;
    _hasReceivedDeviceInfo = false;
    _slotCountKnown = false;
    _maxContacts = _defaultMaxContacts;
    _maxChannels = _defaultMaxChannels;
    _resetSyncProgressState();
    _pendingChannelSentQueue.clear();
    _pendingGenericAckQueue.clear();
    _reactionSendQueueSequence = 0;

    _activeTransport = MeshCoreTransportType.bluetooth;

    _setState(MeshCoreConnectionState.disconnected);
    _appDebugLogService?.info(
      'Disconnect complete transport=$transportLabel manual=$manual',
      tag: 'Connection',
    );
    if (!manual && transportAtDisconnect == MeshCoreTransportType.bluetooth) {
      _scheduleReconnect();
    }
  }

  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (!isConnected) {
      throw Exception("Not connected to a MeshCore device");
    }
    // Registered before the write: a Bluetooth write can return after the
    // radio's reply has been handled, and a reply that finds nothing waiting
    // is lost while the late entry takes the next command's reply. (#1028)
    final pending = _trackPendingGenericAck(
      data,
      channelSendQueueId: channelSendQueueId,
      expectsGenericAck: expectsGenericAck,
    );
    try {
      await _writeFrame(data);
    } catch (_) {
      if (pending != null) _pendingGenericAckQueue.remove(pending);
      rethrow;
    }
  }

  Future<void> _writeFrame(Uint8List data) async {
    final override = sendFrameOverrideForTest;
    if (override != null) {
      override(data);
      return;
    }
    _bleDebugLogService?.logFrame(data, outgoing: true);

    if (_activeTransport == MeshCoreTransportType.usb) {
      await _usbManager.write(data);
      // Brief pause so the device firmware can process each frame before the
      // next arrives. Without this, rapid-fire frames over USB can cause the
      // device to miss responses (especially on reconnect).
      await Future<void>.delayed(const Duration(milliseconds: 10));
    } else if (_activeTransport == MeshCoreTransportType.tcp) {
      await _tcpConnector.write(data);
    } else {
      if (_rxCharacteristic == null) {
        throw Exception("MeshCore RX characteristic not available");
      }
      // Prefer write without response when supported; fall back to write with response.
      final properties = _rxCharacteristic!.properties;
      final canWriteWithoutResponse = properties.writeWithoutResponse;
      final canWriteWithResponse = properties.write;
      if (!canWriteWithoutResponse && !canWriteWithResponse) {
        throw Exception("MeshCore RX characteristic does not support write");
      }
      await _rxCharacteristic!.write(
        data.toList(),
        withoutResponse: canWriteWithoutResponse,
      );
    }
  }

  Future<void> requestBatteryStatus({bool force = false}) async {
    if (!isConnected) return;
    if (_batteryRequested && !force) return;
    _batteryRequested = true;
    await sendFrame(buildGetBattAndStorageFrame());
  }

  void _startBatteryPolling() {
    _batteryPollTimer?.cancel();
    _batteryPollTimer = Timer.periodic(_batteryPollInterval, (timer) {
      if (!isConnected) {
        timer.cancel();
        return;
      }
      unawaited(requestBatteryStatus(force: true));
    });
  }

  void _stopBatteryPolling() {
    _batteryPollTimer?.cancel();
    _batteryPollTimer = null;
  }

  /// Poll the radio's own GPS position every [_gpsLocationPollInterval] without
  /// resetting the session (the old `CMD_APP_START` poll re-inited the device
  /// and broke contact/channel sync on gps=1 radios, #110/#140). Mechanism is
  /// firmware-aware: the Offband `0xC1` query where supported (#135, richer
  /// state), else standard MeshCore self-telemetry (`CMD_SEND_TELEMETRY_REQ`
  /// len==4 → `PUSH_CODE_TELEMETRY_RESPONSE`, decoded in [_handleSelfTelemetry])
  /// as the stock-firmware fallback (#123). No-op if already running. Triggered
  /// when the radio reports `gps=1`.
  void _startGpsLocationPolling() {
    if (_gpsLocationPollTimer != null) return;
    _gpsLocationPollTimer = Timer.periodic(_gpsLocationPollInterval, (timer) {
      if (!isConnected) {
        timer.cancel();
        _gpsLocationPollTimer = null;
        return;
      }
      if (supportsOffbandGps) {
        unawaited(requestOffbandGps());
      } else {
        // Stock firmware (no 0xC1): non-destructive self-telemetry read. (#123)
        unawaited(
          sendFrame(buildSendTelemetryReq(null)).catchError((Object e) {
            _appDebugLogService?.warn(
              'GPS self-telemetry poll send failed: $e',
              tag: 'GPS',
            );
          }),
        );
      }
    });
  }

  void _stopGpsLocationPolling() {
    _gpsLocationPollTimer?.cancel();
    _gpsLocationPollTimer = null;
  }

  /// Start or stop the GPS poll based on state: run whenever the radio reports
  /// `gps=1`, the poll itself picks 0xC1 vs self-telemetry by firmware, so
  /// stock-fw radios get the non-destructive self-telemetry refresh too (#123).
  /// Called from every input that can change `gps` or `offband_caps` (custom-var
  /// frames, the enable toggle, the device-info reply that delivers
  /// `offband_caps`) so frame-arrival order doesn't matter. (#144)
  void _reconcileGpsPolling() {
    if (_currentCustomVars?['gps'] == '1') {
      _startGpsLocationPolling();
    } else {
      _stopGpsLocationPolling();
    }
  }

  /// Decode a self-telemetry reply
  /// (`[0x8B][reserved][self-pubkey 6][CayenneLPP]`) and update the radio's own
  /// position from its GPS, the non-destructive replacement for the APP_START
  /// GPS poll (#110). Contact telemetry (a different pubkey) is ignored here;
  /// the telemetry screen handles those.
  void _handleSelfTelemetry(List<int> frame) {
    final selfKey = _selfPublicKey;
    if (selfKey == null || selfKey.length < 6) return;
    if (frame.length < 8) return; // code + reserved + 6-byte pubkey prefix
    if (!listEquals(frame.sublist(2, 8), selfKey.sublist(0, 6))) {
      return; // not the self node, a contact telemetry reply
    }
    // Guard the parse: a malformed CayenneLPP payload from an external radio
    // must not throw out of the RX dispatch and stall the receive loop. (#123)
    try {
      final gps = CayenneLpp.extractGps(
        CayenneLpp.parseByChannel(Uint8List.fromList(frame.sublist(8))),
      );
      if (gps == null || !hasValidLocation(gps.latitude, gps.longitude)) {
        _appDebugLogService?.info(
          'Self-telemetry reply received, no valid GPS in payload',
          tag: 'GPS',
        );
        return;
      }
      _appDebugLogService?.info(
        'Self GPS via telemetry: ${gps.latitude}, ${gps.longitude}',
        tag: 'GPS',
      );
      _selfLatitude = gps.latitude;
      _selfLongitude = gps.longitude;
      notifyListeners();
    } catch (e) {
      _appDebugLogService?.warn(
        'Self-telemetry CayenneLPP parse failed: $e',
        tag: 'GPS',
      );
    }
  }

  void setPollingInterval(int i) {
    _pollingInterval = i.clamp(1, 60);
    if (isConnected) {
      _startRadioStatsPolling();
    }
  }

  void _startRadioStatsPolling() {
    _radioStatsPollTimer?.cancel();
    _radioStatsPollTimer = Timer.periodic(Duration(seconds: _pollingInterval), (
      _,
    ) {
      if (!isConnected) {
        _stopRadioStatsPolling();
        return;
      }
      unawaited(requestRadioStats());
    });
  }

  void _stopRadioStatsPolling() {
    _radioStatsPollTimer?.cancel();
    _radioStatsPollTimer = null;
  }

  void acquireRadioStatsPolling() {
    _radioStatsPollRefCount++;
    if (_radioStatsPollRefCount == 1 && isConnected) {
      _startRadioStatsPolling();
    }
  }

  void releaseRadioStatsPolling() {
    _radioStatsPollRefCount = (_radioStatsPollRefCount - 1).clamp(0, 999);
    if (_radioStatsPollRefCount == 0) {
      _stopRadioStatsPolling();
    }
  }

  Future<void> requestRadioStats() async {
    if (!isConnected) return;
    if (!supportsCompanionRadioStats) return;
    try {
      await sendFrame(buildGetStatsFrame(statsTypeRadio));
    } catch (e) {
      _appDebugLogService?.error(
        'Failed to request radio stats: $e',
        tag: 'RadioStats',
      );
    }
  }

  Future<void> setPathHashMode(int mode) async {
    if (!isConnected) return;
    await sendFrame(buildSetPathHashModeFrame(mode.clamp(0, 2)));
  }

  Future<void> refreshDeviceInfo() async {
    if (!isConnected) return;
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        _webInitialHandshakeRequestSent &&
        _selfPublicKey == null) {
      return;
    }
    _awaitingSelfInfo = true;
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        _selfPublicKey == null) {
      _webInitialHandshakeRequestSent = true;
    }
    await sendFrame(buildDeviceQueryFrame());
    await sendFrame(buildAppStartFrame(clientId: ClientIdStore.load()));
    await requestBatteryStatus(force: true);
    await sendFrame(buildGetCustomVarsFrame());
    await sendFrame(buildGetAutoAddFlagsFrame());

    _scheduleSelfInfoRetry();
  }

  Future<void> _requestDeviceInfo() async {
    if (!isConnected || _awaitingSelfInfo) return;
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        _webInitialHandshakeRequestSent &&
        _selfPublicKey == null) {
      return;
    }
    _awaitingSelfInfo = true;
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth &&
        _selfPublicKey == null) {
      _webInitialHandshakeRequestSent = true;
    }
    await sendFrame(buildDeviceQueryFrame());
    await sendFrame(buildAppStartFrame(clientId: ClientIdStore.load()));
    await sendFrame(buildGetCustomVarsFrame());
    await requestBatteryStatus();
    await sendFrame(buildGetAutoAddFlagsFrame());
    _scheduleSelfInfoRetry();
  }

  /// Backoff for the BLE/USB APP_START handshake retry: 3.5s, 7s, 14s, 28s,
  /// 56s, then a steady ~60s keep-alive. Replaces the old unbounded 3.5s hammer
  /// that churned a slow connect and starved the contact sync (#88).
  static Duration nextAppStartRetryDelay(int attempt) {
    final ms = (3500 * (1 << attempt.clamp(0, 5))).clamp(3500, 60000);
    return Duration(milliseconds: ms);
  }

  /// Whether to send an APP_START retry this tick: only while still connected
  /// and awaiting SELF_INFO, and never while an initial sync is in flight (the
  /// Web-path guard, so the retry doesn't contend with the contact/channel
  /// sync). The timer keeps rescheduling, so the skip is per-tick, not
  /// permanent, once a sync settles, the next tick sends. (#88)
  static bool shouldSendAppStartRetry({
    required bool connected,
    required bool awaitingSelfInfo,
    required bool syncing,
  }) => connected && awaitingSelfInfo && !syncing;

  void _scheduleSelfInfoRetry() {
    _selfInfoRetryTimer?.cancel();
    if (PlatformInfo.isWeb &&
        _activeTransport == MeshCoreTransportType.bluetooth) {
      var attempts = 0;
      const maxAttempts = 3;
      _selfInfoRetryTimer = Timer.periodic(const Duration(seconds: 10), (
        timer,
      ) {
        if (!isConnected || !_awaitingSelfInfo) {
          timer.cancel();
          return;
        }
        if (_isLoadingContacts || _isSyncingChannels || _channelSyncInFlight) {
          return;
        }
        attempts += 1;
        unawaited(
          sendFrame(buildAppStartFrame(clientId: ClientIdStore.load())),
        );
        if (attempts >= maxAttempts) {
          timer.cancel();
        }
      });
      return;
    }
    // BLE/USB: bounded backoff -> slow keep-alive (was an unbounded 3.5s
    // hammer). A slow handshake no longer churns the connect or contends with
    // the initial sync, but the retry never hard-stops, a slow/recovering
    // device still gets prompted (#88).
    _appStartRetryAttempt = 0;
    _armAppStartRetry();
  }

  void _armAppStartRetry() {
    _selfInfoRetryTimer?.cancel();
    if (!isConnected || !_awaitingSelfInfo) return;
    _selfInfoRetryTimer = Timer(
      nextAppStartRetryDelay(_appStartRetryAttempt),
      _onAppStartRetryTick,
    );
  }

  void _onAppStartRetryTick() {
    if (!isConnected || !_awaitingSelfInfo) return;
    final syncing =
        _isLoadingContacts || _isSyncingChannels || _channelSyncInFlight;
    if (shouldSendAppStartRetry(
      connected: isConnected,
      awaitingSelfInfo: _awaitingSelfInfo,
      syncing: syncing,
    )) {
      unawaited(sendFrame(buildAppStartFrame(clientId: ClientIdStore.load())));
      if (_appStartRetryAttempt < 5) _appStartRetryAttempt++;
    }
    _armAppStartRetry();
  }

  Contact getFromDiscovered(Contact contact) {
    final tmp = _discoveredContacts.firstWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
      orElse: () => contact,
    );
    // Only the raw advert, which the radio's contact record does not carry.
    // The location stays the radio's: a copy the app stored is never newer
    // than what the radio sends (#1166).
    return contact.copyWith(rawPacket: tmp.rawPacket);
  }

  Future<void> getContacts({int? since, bool preserveExisting = false}) async {
    if (!isConnected) return;

    if (_contactRequestInFlight) {
      final idle = contactSyncClock().difference(_contactRequestLastActivity);
      if (idle < contactRequestStaleAfter) {
        _queueContactRequest(since: since, preserveExisting: preserveExisting);
        return;
      }
      _appDebugLogService?.warn(
        'Contact request had no reply for ${idle.inSeconds}s; treating it as '
        'lost and sending a new one',
        tag: 'ContactSync',
      );
    }
    _contactRequestInFlight = true;
    _contactStreamStarted = false;
    _contactRequestLastActivity = contactSyncClock();
    _armContactRequestWatchdog();

    _isLoadingContacts = true;
    _contactSyncTotal = null;
    _contactSyncReceived = 0;
    _contactSyncUsesSinceFilter = since != null;
    if (since == null) _recoverySettleTimer?.cancel();
    _beginContactSync(full: since == null);
    if (!preserveExisting) {
      _hasLoadedContacts = false;
    }
    notifyListeners();

    try {
      await sendFrame(buildGetContactsFrame(since: since));
    } catch (e) {
      _endContactRequest();
      _appDebugLogService?.error(
        'Contact request could not be sent: $e',
        tag: 'ContactSync',
      );
      notifyListeners();
      rethrow;
    }
  }

  /// Keeps at most one request waiting. A full request wins over an
  /// incremental one, since it covers it.
  void _queueContactRequest({int? since, required bool preserveExisting}) {
    final queued = _queuedContactRequest;
    final full = since == null || (queued != null && queued.since == null);
    _queuedContactRequest = (
      since: full ? null : since,
      preserveExisting: preserveExisting && (queued?.preserveExisting ?? true),
    );
    _appDebugLogService?.info(
      'Contact request queued behind the one in flight '
      '(${full ? 'full' : 'incremental'})',
      tag: 'ContactSync',
    );
  }

  void _endContactRequest() {
    _contactRequestWatchdog?.cancel();
    _contactRequestWatchdog = null;
    _contactRequestInFlight = false;
    _contactStreamStarted = false;
    _isLoadingContacts = false;
    _contactSyncIsFull = false;
  }

  void _armContactRequestWatchdog() {
    _contactRequestWatchdog?.cancel();
    final idle = contactSyncClock().difference(_contactRequestLastActivity);
    final wait = contactRequestStaleAfter - idle;
    _contactRequestWatchdog = Timer(
      wait.isNegative ? Duration.zero : wait,
      checkStaleContactRequest,
    );
  }

  /// Ends a request whose stream went silent for [contactRequestStaleAfter]
  /// without END, so it cannot hold the queue or the loading state until some
  /// later refresh happens to run. Nothing is pruned: an unfinished stream is
  /// never a complete sync.
  @visibleForTesting
  void checkStaleContactRequest() {
    if (!_contactRequestInFlight) return;
    final idle = contactSyncClock().difference(_contactRequestLastActivity);
    if (idle < contactRequestStaleAfter) {
      _armContactRequestWatchdog();
      return;
    }
    _appDebugLogService?.warn(
      'Contact request had no reply for ${idle.inSeconds}s; ending it, saved '
      'contacts kept',
      tag: 'ContactSync',
    );
    _endContactRequest();
    _hasLoadedContacts = true;
    notifyListeners();
    _runQueuedContactRequest();
  }

  void _runQueuedContactRequest() {
    final queued = _queuedContactRequest;
    if (queued == null || _contactRequestInFlight) return;
    _queuedContactRequest = null;
    unawaited(
      getContacts(
        since: queued.since,
        preserveExisting: queued.preserveExisting,
      ).catchError((Object e) {
        _appDebugLogService?.error(
          'Queued contact request failed to send: $e',
          tag: 'ContactSync',
        );
      }),
    );
  }

  Future<void> refreshContacts() async {
    await getContacts(preserveExisting: true);
  }

  Future<void> refreshContactsSinceLastmod() async {
    await getContacts(since: _latestContactLastmod(), preserveExisting: true);
  }

  /// True when the connected radio's own auto-add policy covers this contact
  /// type, i.e. the radio would have stored a new advert of this type (subject
  /// to its hop/capacity limits, which only the radio enforces). Mirrors the
  /// radio's type policy so a reconcile is nudged only when the radio might
  /// actually hold something new. (#838)
  bool _isAutoAddEligible(int type) =>
      (_autoAddUsers && type == advTypeChat) ||
      (_autoAddRepeaters && type == advTypeRepeater) ||
      (_autoAddRoomServers && type == advTypeRoom) ||
      (_autoAddSensors && type == advTypeSensor);

  /// Coalesce a burst of new adverts into a single incremental contact sync so
  /// a node the radio actually added surfaces without a manual sync, while a
  /// node it rejected simply never comes back in the stream. (#838)
  static const Duration _advertReconcileWindow = Duration(milliseconds: 800);

  /// Keys a reconcile has already been asked for on this connection and that a
  /// completed sync did not deliver. Cleared on disconnect, and per key the
  /// moment the key arrives as a real contact.
  ///
  /// Without this the nudge had no termination condition, and a held DM
  /// introduction span the app and the radio against each other about once a
  /// second, indefinitely (#1399, measured over seven hours on the owner's
  /// radios). The radio re-offers a held sender as a synthetic advert after
  /// every contacts sync; the nudge below answered every re-offer with another
  /// sync; a held introduction is never in the contact list, so nothing ever
  /// broke the cycle. Free space in the contact table is not an exit: the
  /// owner freed nine slots and it continued at 341 of 350.
  final Set<String> _reconcileAskedKeys = {};

  /// Nudge a contact sync because an advert arrived for a node the radio has
  /// not saved, and the radio's own policy would have added it (#838).
  ///
  /// [contactKeyHex] is the node that prompted this. Once a completed sync has
  /// declined to deliver that key, the same key never nudges again on this
  /// connection; a different key still does.
  void _scheduleContactReconcile(String contactKeyHex) {
    if (!isConnected || _isLoadingContacts) return;
    if (_reconcileAskedKeys.contains(contactKeyHex)) {
      _appDebugLogService?.info(
        'Contact reconcile already asked and not delivered for '
        '${contactKeyHex.substring(0, 12)}…; not asking again',
        tag: 'ContactSync',
      );
      return;
    }
    _reconcileAskedKeys.add(contactKeyHex);
    _advertReconcileDebounce?.cancel();
    _advertReconcileDebounce = Timer(_advertReconcileWindow, () {
      if (!isConnected || _isLoadingContacts) return;
      unawaited(refreshContactsSinceLastmod());
    });
  }

  /// The latest short full sync, kept until dismissed or a complete sync.
  ContactSyncShortfall? get contactSyncShortfall => _contactSyncShortfall;

  /// True after the automatic retry was also short: the owner chooses between
  /// keeping the local list and accepting the radio's.
  bool get contactSyncDecisionPending => _contactSyncDecisionPending;

  /// Contacts the app holds that the last full sync did not deliver, i.e. what
  /// "use the radio's list" would remove.
  int get contactSyncUndeliveredCount => _contacts
      .where((c) => !_recoveryDelivered.contains(c.publicKeyHex))
      .length;

  /// Saved contacts the radio answered "not found" for during recovery.
  int get contactSyncConfirmedGoneCount => _recoveryGone.length;

  /// A full sync is complete only when the radio declared a total and at
  /// least that many contacts arrived. No declared total (older firmware) is
  /// unverifiable, so it is never treated as complete.
  @visibleForTesting
  static bool isContactSyncComplete({
    required int? declared,
    required int received,
  }) => declared != null && received >= declared;

  void _beginContactSync({required bool full}) {
    _contactSyncIsFull = full;
    _contactSyncDeclaredTotal = null;
    _contactSyncDeliveredKeys.clear();
    if (full) _contactSyncDecisionPending = false;
  }

  void _finishFullContactSync() {
    final declared = _contactSyncDeclaredTotal;
    final received = _contactSyncReceived;
    _contactFullStreams++;
    if (_recoveryRadioKey != selfPublicKeyHex) {
      _recoveryRadioKey = selfPublicKeyHex;
      _recoveryDelivered.clear();
      _recoveryGone.clear();
    }
    _recoveryDelivered.addAll(_contactSyncDeliveredKeys);
    if (declared != null) _recoveryDeclared = declared;
    if (isContactSyncComplete(declared: declared, received: received)) {
      final dropped = _contacts
          .where((c) => !_contactSyncDeliveredKeys.contains(c.publicKeyHex))
          .toList();
      _contacts.removeWhere(
        (c) => !_contactSyncDeliveredKeys.contains(c.publicKeyHex),
      );
      _logContactRemovals('complete sync did not include it', dropped);
      final removed = dropped.length;
      if (removed > 0) {
        _appDebugLogService?.info(
          'Contact sync complete ($received of $declared): removed $removed '
          'contact(s) the radio no longer holds',
          tag: 'ContactSync',
        );
      }
      _contactSyncShortfall = null;
      _contactSyncDecisionPending = false;
      _recoveryDelivered.clear();
      _recoveryGone.clear();
      // A complete sync ends any recovery still running, so a leftover by-key
      // loop cannot report a shortfall against the cleared union. (Gemini)
      _recoveryRun++;
      _recoveryCheckingKeys = false;
      _recoverySettleTimer?.cancel();
      return;
    }

    final syncCount = _contactFullStreams <= contactSyncMaxFullStreams
        ? 'full sync $_contactFullStreams of $contactSyncMaxFullStreams'
        : 'full sync $_contactFullStreams, past the $contactSyncMaxFullStreams '
              'automatic syncs; checking by key';
    _appDebugLogService?.warn(
      'Contact sync short: radio declared ${declared ?? 'no total'}, sent '
      '$received ($syncCount). Nothing removed.',
      tag: 'ContactSync',
    );
    // A user refresh during the by-key checks only adds what it delivered;
    // the checks finish the run.
    if (_recoveryCheckingKeys) return;

    final unionComplete =
        declared != null && _recoveryDelivered.length >= declared;
    if (!unionComplete && _contactFullStreams < contactSyncMaxFullStreams) {
      _scheduleRecoveryStream(_recoveryRun);
      return;
    }
    unawaited(_checkMissingContactsByKey(_recoveryRun));
  }

  void _scheduleRecoveryStream(int run) {
    _recoverySettleTimer?.cancel();
    _recoveryWaitingSince = contactSyncClock();
    _recoverySettleTimer = Timer(
      contactRecoverySettle,
      () => _runRecoveryStreamWhenSettled(run),
    );
  }

  /// Waits until the radio has been quiet for [contactRecoverySettle] and no
  /// other startup sync is running, so recovery never hammers the link.
  void _runRecoveryStreamWhenSettled(int run) {
    if (run != _recoveryRun || !isConnected) return;
    final busy =
        _contactRequestInFlight ||
        _isSyncingChannels ||
        _channelSyncInFlight ||
        isSyncingQueuedMessages;
    final quietFor = contactSyncClock().difference(_lastRadioFrameAt);
    if (busy || quietFor < contactRecoverySettle) {
      final waited = contactSyncClock().difference(
        _recoveryWaitingSince ?? contactSyncClock(),
      );
      if (waited >= contactRecoveryMaxWait) {
        // Never let a busy link hide a short sync: stop waiting and let the
        // owner decide, without sending anything more. (Gemini review)
        _appDebugLogService?.warn(
          'Contact recovery gave up waiting for a quiet link after '
          '${waited.inSeconds}s',
          tag: 'ContactSync',
        );
        unawaited(_checkMissingContactsByKey(run, checkKeys: false));
        return;
      }
      final wait = busy
          ? contactRecoverySettle
          : contactRecoverySettle - quietFor;
      _recoverySettleTimer = Timer(
        wait < const Duration(seconds: 1) ? const Duration(seconds: 1) : wait,
        () => _runRecoveryStreamWhenSettled(run),
      );
      return;
    }
    _appDebugLogService?.info(
      'Contact recovery: full sync ${_contactFullStreams + 1} of '
      '$contactSyncMaxFullStreams',
      tag: 'ContactSync',
    );
    unawaited(
      getContacts().catchError((Object e) {
        _appDebugLogService?.error(
          'Contact recovery sync failed to send: $e',
          tag: 'ContactSync',
        );
      }),
    );
  }

  /// After the last full sync: asks the radio, one key at a time and spaced
  /// apart, about each saved contact no sync delivered. Removes only the ones
  /// it answers "not found" for, and only when every declared contact has
  /// been accounted for; otherwise the owner decides.
  Future<void> _checkMissingContactsByKey(
    int run, {
    bool checkKeys = true,
  }) async {
    final missing = !checkKeys
        ? const <Uint8List>[]
        : _contacts
              .where((c) => !_recoveryDelivered.contains(c.publicKeyHex))
              .map((c) => c.publicKey)
              .toList();
    _recoveryCheckingKeys = true;
    for (final key in missing) {
      await Future<void>.delayed(contactKeyCheckGap);
      if (run != _recoveryRun || !isConnected) return;
      final result = await checkContactOnRadio(key);
      if (run != _recoveryRun) return;
      final hex = pubKeyToHex(key);
      if (result == ContactKeyCheckResult.onRadio) {
        _recoveryDelivered.add(hex);
      } else if (result == ContactKeyCheckResult.notFound) {
        _recoveryGone.add(hex);
      }
    }
    _recoveryCheckingKeys = false;

    // The latest total: a refresh during the checks may have changed it.
    final declared = _recoveryDeclared;
    final accounted = _recoveryDelivered.length;
    if (declared != null && accounted >= declared) {
      final gone = Set<String>.of(_recoveryGone);
      final dropped = _contacts
          .where((c) => gone.contains(c.publicKeyHex))
          .toList();
      _contacts.removeWhere((c) => gone.contains(c.publicKeyHex));
      _logContactRemovals('radio answered not found', dropped);
      _appDebugLogService?.info(
        'Contact recovery complete ($accounted of $declared): removed '
        '${gone.length} contact(s) the radio no longer holds',
        tag: 'ContactSync',
      );
      _contactSyncShortfall = null;
      _contactSyncDecisionPending = false;
      notifyListeners();
      await _persistContacts();
      return;
    }

    final kept = contactSyncUndeliveredCount;
    _contactSyncShortfall = ContactSyncShortfall(
      declared: declared,
      received: accounted,
      keptLocally: kept,
      confirmedGone: _recoveryGone.length,
    );
    _contactSyncDecisionPending = true;
    final message =
        'Contact sync incomplete after $_contactFullStreams full sync(s): '
        'radio declared ${declared ?? 'no total'}, app has $accounted. Kept '
        '$kept saved contact(s) it did not send (${_recoveryGone.length} '
        'confirmed gone); nothing removed.';
    debugPrint(message);
    _appDebugLogService?.error(message, tag: 'ContactSync');
    notifyListeners();
  }

  /// The owner chose to keep the local list after a short sync.
  void resolveContactSyncKeepLocal() {
    _contactSyncDecisionPending = false;
    _appDebugLogService?.info(
      'Owner kept the local contact list after a short sync',
      tag: 'ContactSync',
    );
    notifyListeners();
  }

  /// The owner chose the radio's list after a short sync: drop what no sync on
  /// this connection delivered (confirmed gone, or never sent by the radio).
  Future<void> resolveContactSyncUseRadio() async {
    final dropped = _contacts
        .where((c) => !_recoveryDelivered.contains(c.publicKeyHex))
        .toList();
    final removed = dropped.length;
    _contacts.removeWhere((c) => !_recoveryDelivered.contains(c.publicKeyHex));
    _logContactRemovals('owner chose the radio list', dropped);
    _contactSyncDecisionPending = false;
    _contactSyncShortfall = null;
    _appDebugLogService?.warn(
      'Owner accepted the radio\'s contact list: removed $removed contact(s)',
      tag: 'ContactSync',
    );
    notifyListeners();
    await _persistContacts();
  }

  /// One line per contact the app drops or asks the radio to delete, so a
  /// contact that disappears can be traced to what took it (#1170).
  void _logContactRemovals(String path, Iterable<Contact> removed) {
    for (final c in removed) {
      _appDebugLogService?.warn(
        'Contact removed ($path): ${_describeContact(c.publicKeyHex, c)}',
        tag: 'ContactSync',
      );
    }
  }

  String _describeContact(String keyHex, Contact? contact) =>
      '"${contact?.name ?? 'unknown'}" key ${keyHex.substring(0, 8)}'
      '${contact?.isFavorite == true ? ', favorite' : ''}, radio $_radioForLog';

  String get _radioForLog {
    final prefix = AppSettingsService.radioScopePrefix(selfPublicKeyHex);
    return prefix.isEmpty ? 'unknown' : prefix;
  }

  void dismissContactSyncShortfall() {
    if (_contactSyncDecisionPending) return;
    _contactSyncShortfall = null;
    notifyListeners();
  }

  Future<void> getContactByKey(Uint8List pubKey) async {
    if (!isConnected) return;
    _untrackedByKeyAt = contactSyncClock();
    await sendFrame(buildGetContactByKeyFrame(pubKey));
  }

  /// Asks the radio whether it still holds [pubKey]. Only one check runs at a
  /// time; a second call while one is pending returns
  /// [ContactKeyCheckResult.unresolved] without sending. A timeout, a send
  /// failure, a disconnect, or a NOT_FOUND that something else may own are all
  /// unresolved, never [ContactKeyCheckResult.notFound]. (#762)
  Future<ContactKeyCheckResult> checkContactOnRadio(Uint8List pubKey) async {
    if (!isConnected || _pendingKeyCheck != null) {
      return ContactKeyCheckResult.unresolved;
    }
    final check = _PendingKeyCheck(
      keyHex: pubKeyToHex(pubKey),
      startedAt: contactSyncClock(),
    );
    _pendingKeyCheck = check;
    check.timer = Timer(
      contactKeyCheckTimeout,
      () => _finishKeyCheck(check, ContactKeyCheckResult.unresolved),
    );
    try {
      await sendFrame(buildGetContactByKeyFrame(pubKey));
    } catch (e) {
      _appDebugLogService?.warn(
        'Contact check could not be sent: $e',
        tag: 'ContactSync',
      );
      _finishKeyCheck(check, ContactKeyCheckResult.unresolved);
    }
    return check.done.future;
  }

  void _finishKeyCheck(_PendingKeyCheck check, ContactKeyCheckResult result) {
    check.timer?.cancel();
    if (identical(_pendingKeyCheck, check)) _pendingKeyCheck = null;
    if (!check.done.isCompleted) check.done.complete(result);
  }

  void _resolveKeyCheckOnContact(Uint8List frame) {
    final check = _pendingKeyCheck;
    if (check == null || frame.length < 1 + pubKeySize) return;
    if (pubKeyToHex(frame.sublist(1, 1 + pubKeySize)) == check.keyHex) {
      _finishKeyCheck(check, ContactKeyCheckResult.onRadio);
    }
  }

  /// A NOT_FOUND belongs to the pending check only when no other request that
  /// can draw an ERR is in flight, and no untracked by-key request was sent
  /// since the check started.
  bool _notFoundIsForKeyCheck(int errCode, _PendingKeyCheck check) {
    final untracked = _untrackedByKeyAt;
    return errCode == errCodeNotFound &&
        !_contactRequestInFlight &&
        !_isSyncingChannels &&
        !_channelSyncInFlight &&
        _pendingGenericAckQueue.isEmpty &&
        (untracked == null || untracked.isBefore(check.startedAt));
  }

  Future<void> sendMessage(
    Contact contact,
    String text, {
    String? originalText,
    String? translatedLanguageCode,
    String? translationModelId,
  }) async {
    if (!isConnected || text.isEmpty) return;
    // Outgoing DMs (incl. reactions and retries) to a blocked contact are
    // dropped, mirrors the incoming DM-drop so a block is symmetric (#252).
    if (_blockService?.isBlocked(contact.publicKeyHex) ?? false) {
      appLogger.info(
        'Dropped outgoing DM to blocked contact',
        tag: 'Connector',
      );
      return;
    }

    // Check if this is a reaction - apply locally with pending status and route through retry service
    final reactionInfo = ReactionHelper.parseReaction(text);
    if (reactionInfo != null) {
      _conversations.putIfAbsent(contact.publicKeyHex, () => []);
      final messages = _conversations[contact.publicKeyHex]!;

      // Apply reaction locally with pending status
      _processOutgoingContactReaction(messages, reactionInfo, contact);
      _setReactionStatus(
        contact.publicKeyHex,
        reactionInfo,
        MessageStatus.pending,
      );
      _messageStore.saveMessages(contact.publicKeyHex, messages);
      notifyListeners();

      // Route through retry service (same as normal messages)
      // Don't use auto-rotation for reactions, just send directly
      if (_retryService != null) {
        await _retryService!.sendMessageWithRetry(contact: contact, text: text);
      } else {
        final outboundText = prepareContactOutboundText(contact, text);
        await sendFrame(buildSendTextMsgFrame(contact.publicKey, outboundText));
      }
      return;
    }

    if (_retryService != null) {
      await _retryService!.sendMessageWithRetry(
        contact: contact,
        text: text,
        originalText: originalText,
        translatedLanguageCode: translatedLanguageCode,
        translationModelId: translationModelId,
      );
    } else {
      // Fallback to old behavior if retry service not initialized
      final resolved = resolvePathSelection(contact);
      final message = Message.outgoing(
        contact.publicKey,
        text,
        pathLength: resolved.useFlood ? -1 : resolved.hopCount,
        pathBytes: Uint8List.fromList(resolved.pathBytes),
        originalText: originalText,
        translatedLanguageCode: translatedLanguageCode,
        translationModelId: translationModelId,
      );
      _addMessage(contact.publicKeyHex, message);
      notifyListeners();
      final outboundText = prepareContactOutboundText(contact, text);
      await sendFrame(buildSendTextMsgFrame(contact.publicKey, outboundText));
    }
  }

  /// Pushes a path to the device. [hopCount] is a HOP count and [hashWidth] the
  /// bytes per hop hash; both are needed because the wire path_len byte packs
  /// them together, and sending a bare count mislabels the width. (#309)
  Future<void> setContactPath(
    Contact contact,
    Uint8List customPath,
    int hopCount, {
    int hashWidth = 1,
  }) async {
    // Serialize path operations to prevent interleaved async calls from
    // leaving in-memory state inconsistent with the device.
    final prev = _pathOpLock;
    final completer = Completer<void>();
    _pathOpLock = completer.future;
    await prev;
    try {
      if (!isConnected) return;

      await sendFrame(
        buildUpdateContactPathFrame(
          contact.publicKey,
          customPath,
          hopCount,
          hashWidth: hashWidth,
          type: contact.type,
          flags: contact.flags,
          // receivedName, never `.name`. The radio's contact table is the
          // shared record of what this node calls itself; the user's label is
          // ours alone and there is nowhere on the device to put it. (#750, T11)
          name: contact.receivedName,
        ),
      );
      // USB writes return instantly (no BLE flow control), so give the firmware
      // time to persist the path change before subsequent commands.
      if (_activeTransport == MeshCoreTransportType.usb) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      final idx = _contacts.indexWhere(
        (c) => c.publicKeyHex == contact.publicKeyHex,
      );
      if (idx != -1) {
        // pathLength is a HOP count. This wrote customPath.length (a BYTE
        // count), which silently redefined the field's unit after any path
        // set and doubled it at 2-byte width. (#309)
        _contacts[idx] = _contacts[idx].copyWith(
          pathLength: hopCount,
          pathHashWidth: hashWidth,
          path: customPath,
        );
        notifyListeners();
      }
    } finally {
      completer.complete();
    }
  }

  Future<void> setContactFlags(
    Contact contact, {
    bool? isFavorite,
    bool? teleBase,
    bool? teleLoc,
    bool? teleEnv,
    bool? remoteCli,
  }) async {
    if (!isConnected) return;
    final latestContact =
        await _fetchContactSnapshotFromDevice(contact.publicKey) ?? contact;
    int updatedFlags = isFavorite != null
        ? (isFavorite
              ? (latestContact.flags | contactFlagFavorite)
              : (latestContact.flags & ~contactFlagFavorite))
        : latestContact.flags;
    updatedFlags = teleBase != null
        ? (teleBase
              ? (updatedFlags | contactFlagTeleBase)
              : (updatedFlags & ~contactFlagTeleBase))
        : updatedFlags;
    updatedFlags = teleLoc != null
        ? (teleLoc
              ? (updatedFlags | contactFlagTeleLoc)
              : (updatedFlags & ~contactFlagTeleLoc))
        : updatedFlags;
    updatedFlags = teleEnv != null
        ? (teleEnv
              ? (updatedFlags | contactFlagTeleEnv)
              : (updatedFlags & ~contactFlagTeleEnv))
        : updatedFlags;
    updatedFlags = remoteCli != null
        ? (remoteCli
              ? (updatedFlags | contactFlagRemoteCliAllowed)
              : (updatedFlags & ~contactFlagRemoteCliAllowed))
        : updatedFlags;

    await sendFrame(
      buildUpdateContactPathFrame(
        latestContact.publicKey,
        latestContact.path,
        latestContact.pathLength,
        hashWidth: latestContact.pathHashWidth,
        type: latestContact.type,
        flags: updatedFlags,
        name: latestContact.receivedName, // never `.name` (#750, T11)
      ),
    );

    final index = _contacts.indexWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );
    if (index >= 0) {
      _contacts[index] = _contacts[index].copyWith(
        type: latestContact.type,
        // Received, not `.name`: copying the getter would move one contact's
        // custom name onto another's received field. (#750)
        receivedName: latestContact.receivedName,
        pathLength: latestContact.pathLength,
        path: latestContact.path,
        flags: updatedFlags,
      );
      notifyListeners();
      unawaited(_persistContacts());
    }
  }

  Future<Contact?> _fetchContactSnapshotFromDevice(
    Uint8List pubKey, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (!isConnected) return null;
    final expectedKeyHex = pubKeyToHex(pubKey);
    final completer = Completer<Contact?>();

    void finish(Contact? result) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }

    final subscription = receivedFrames.listen((frame) {
      if (frame.isEmpty || frame[0] != respCodeContact) return;
      final parsed = Contact.fromFrame(frame);
      if (parsed == null || parsed.publicKeyHex != expectedKeyHex) return;
      finish(parsed);
    });

    final timer = Timer(timeout, () => finish(null));
    try {
      await getContactByKey(pubKey);
      return await completer.future;
    } finally {
      timer.cancel();
      await subscription.cancel();
    }
  }

  /// Set path override for a contact (persists across contact refreshes)
  /// pathLen: -1 = force flood, null = auto (use device path), >= 0 = specific path
  Future<void> setPathOverride(
    Contact contact, {
    int? pathLen,
    Uint8List? pathBytes,
  }) async {
    // A forced zero-hop path is Auto. It was the "Direct" mode, and picking a
    // zero-hop route out of path management is the same thing by another door:
    // it pins nothing the radio would not already do, while suppressing the
    // flood fallback and going quiet when the contact moves out of range
    // (#1223 R2). Normalising here closes every entry point at once.
    if (pathLen == 0 && (pathBytes == null || pathBytes.isEmpty)) {
      pathLen = null;
      pathBytes = null;
    }

    appLogger.info(
      'setPathOverride called for ${contact.name}: pathLen=$pathLen, bytesLen=${pathBytes?.length ?? 0}',
      tag: 'Connector',
    );

    // Find contact in list
    final index = _contacts.indexWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );
    if (index == -1) {
      appLogger.warn(
        'setPathOverride: Contact not found in list: ${contact.name}',
        tag: 'Connector',
      );
      return;
    }

    appLogger.info(
      'Found contact at index $index. Current override: ${_contacts[index].pathOverride}',
      tag: 'Connector',
    );

    // Update contact with new path override
    _contacts[index] = _contacts[index].copyWith(
      pathOverride: pathLen,
      pathOverrideBytes: pathBytes,
      clearPathOverride: pathLen == null, // Clear if pathLen is null
    );

    appLogger.info(
      'Updated contact. New override: ${_contacts[index].pathOverride}, bytesLen: ${_contacts[index].pathOverrideBytes?.length}',
      tag: 'Connector',
    );

    // Save to storage
    await _contactStore.saveContacts(_contacts);
    appLogger.info('Saved contacts to storage', tag: 'Connector');

    // Update any in-flight retries so they use the new path override
    _retryService?.updatePendingContact(_contacts[index]);

    // If setting a specific path (not flood, not auto), also sync with device.
    // pathLen from the override dialog is a BYTE count; convert to a true hop
    // count at the contact's width so the wire path_len packs correctly (#279).
    if (pathLen != null && pathLen >= 0 && pathBytes != null) {
      final w = contact.pathHashWidth < 1 ? 1 : contact.pathHashWidth;
      final hops = w > 0 ? pathBytes.length ~/ w : pathBytes.length;
      appLogger.info('Sending path to device...', tag: 'Connector');
      await setContactPath(contact, pathBytes, hops, hashWidth: w);
      appLogger.info('Path sent to device', tag: 'Connector');
    }

    debugPrint(
      'Set path override for ${contact.name}: pathLen=$pathLen, bytes=${pathBytes?.length ?? 0}',
    );
    notifyListeners();
  }

  /// Used by the repeater, room and telemetry command surfaces, not by DMs.
  ///
  /// Path-history rotation is deliberately NOT applied here. It was reachable
  /// only through `autoRouteRotationEnabled`, which defaulted off and is now
  /// gone (#1223 R1): dropping the gate without dropping the branch would have
  /// silently switched these command sends over to rotated paths, which is a
  /// behaviour change on a surface nobody reviewed. These sends resolve from
  /// the contact alone, exactly as they did with the flag off.
  Future<PathSelection> preparePathForContactSend(Contact contact) async {
    final resolved = resolvePathSelection(contact);

    if (resolved.useFlood) {
      await clearContactPath(contact);
    } else {
      await setContactPath(
        contact,
        Uint8List.fromList(resolved.pathBytes),
        resolved.hopCount,
        hashWidth: resolved.hashWidth,
      );
    }

    return resolved;
  }

  void trackRepeaterAck({
    required Contact contact,
    required PathSelection selection,
    required String text,
    required int timestampSeconds,
    int attempt = 0,
  }) {
    final selfKey = _selfPublicKey;
    if (selfKey == null) return;
    // Use transformed text to match device's ACK hash computation
    final outboundText = prepareContactOutboundText(contact, text);
    final ackHash = MessageRetryService.computeExpectedAckHash(
      timestampSeconds,
      attempt,
      outboundText,
      selfKey,
    );
    final ackHashHex = ackHashToHex(ackHash);
    final messageBytes = utf8.encode(outboundText).length;
    _pendingRepeaterAcks[ackHashHex]?.timeout?.cancel();
    _pendingRepeaterAcks[ackHashHex] = _RepeaterAckContext(
      contactKeyHex: contact.publicKeyHex,
      selection: selection,
      pathLength: selection.useFlood ? -1 : selection.hopCount,
      messageBytes: messageBytes,
    );
  }

  void recordRepeaterPathResult(
    Contact contact,
    PathSelection selection,
    bool success,
    int? tripTimeMs,
  ) {
    _recordPathResult(contact.publicKeyHex, selection, success, tripTimeMs);
  }

  Future<bool> verifyContactPathOnDevice(
    Contact contact,
    Uint8List expectedPath, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (!isConnected) return false;

    final expectedLength = expectedPath.length;
    final completer = Completer<bool>();

    void finish(bool result) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }

    final subscription = receivedFrames.listen((frame) {
      if (frame.isEmpty || frame[0] != respCodeContact) return;
      final updated = Contact.fromFrame(frame);
      if (updated == null) return;
      if (updated.publicKeyHex != contact.publicKeyHex) return;
      final matchesLength = updated.pathLength == expectedLength;
      final matchesBytes = _pathsEqual(updated.path, expectedPath);
      if (matchesLength && matchesBytes) {
        finish(true);
      }
    });

    final timer = Timer(timeout, () => finish(false));
    try {
      await getContactByKey(contact.publicKey);
      return await completer.future;
    } finally {
      await subscription.cancel();
      timer.cancel();
    }
  }

  /// A strictly-increasing per-channel send timestamp (seconds), so no two
  /// channel sends share a `(ts, channel_idx)` key. Required for 0xC6 hash
  /// correlation (#524); harmless otherwise.
  int _nextChannelSendTimestampSecs(int channelIndex) {
    final nowSecs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final ts = monotonicChannelSendTs(
      nowSecs,
      _lastChannelSendTsSecs[channelIndex],
    );
    _lastChannelSendTsSecs[channelIndex] = ts;
    return ts;
  }

  /// Whether an outgoing write for [channelIndex] is allowed (#1063 review).
  /// False while this connection has not confirmed the slot: the PSK resolver
  /// would return null and the persisted copy would fall back to the legacy
  /// slot-index key, orphaning it (adoption only runs on an empty PSK key).
  /// Callers must refuse the write and tell the user why, not grey a button.
  bool canSendOnChannel(int channelIndex) =>
      _channelListSynced && !_unconfirmedChannelSlots.contains(channelIndex);

  Future<void> sendChannelMessage(
    Channel channel,
    String text, {
    String? originalText,
    String? translatedLanguageCode,
    String? translationModelId,
  }) async {
    if (!isConnected || text.isEmpty) return;
    if (!canSendOnChannel(channel.index)) {
      // Fail closed at the write, loudly: the message would persist under an
      // unknown identity. The UI surfaces this via [canSendOnChannel].
      _appDebugLogService?.error(
        'Refused to send on channel slot ${channel.index}: the slot is not '
        'confirmed by this connection (#1063). Retry the channel sync.',
        tag: 'ChannelSync',
      );
      return;
    }

    // Check if this is a reaction - if so, process it immediately instead of adding as a message
    final reactionInfo = ReactionHelper.parseReaction(text);
    if (reactionInfo != null) {
      // Check if we've already processed this reaction
      _processedChannelReactions.putIfAbsent(channel.index, () => {});
      final reactionIdentifier =
          '${reactionInfo.targetHash}_${reactionInfo.emoji}';

      if (_processedChannelReactions[channel.index]!.contains(
        reactionIdentifier,
      )) {
        // Already processed, don't process again
        return;
      }

      // Get the in-memory messages list (same as _addChannelMessage uses)
      if (!_channelMessages.containsKey(channel.index)) {
        _channelMessages[channel.index] = [];
        _windowPskHex[channel.index] = channel.pskHex;
      }
      final messages = _channelMessages[channel.index]!;

      // Process reaction locally to update the UI immediately. This is our own
      // outgoing reaction, so the reactor is us.
      final before = List<ChannelMessage>.of(messages);
      _processReaction(messages, reactionInfo, _selfName ?? 'Me');
      await _saveChannelChanges(channel.index, messages, before);

      // Mark this reaction as processed
      _processedChannelReactions[channel.index]!.add(reactionIdentifier);

      notifyListeners();

      // Send the reaction to the device (don't add as a visible message)
      final reactionQueueId = _nextReactionSendQueueId();
      _pendingChannelSentQueue.add(reactionQueueId);
      await _waitForRadioQuiet(lastInboundRxTime: _lastChannelMsgRxTime);
      try {
        await _sendChannelFrameScoped(
          channel.index,
          buildSendChannelTextMsgFrame(
            channel.index,
            text,
            timestamp: _nextChannelSendTimestampSecs(channel.index),
          ),
          channelSendQueueId: reactionQueueId,
          expectsGenericAck: true,
        );
      } catch (e) {
        // A failed write must not leave a stale id at the head of the FIFO
        // queue, or the next channel message's OK would be credited to it and
        // the real message would never clear (#395).
        _pendingChannelSentQueue.remove(reactionQueueId);
        appLogger.error(
          'Failed to send channel reaction: $e',
          tag: 'Connector',
        );
      }
      return;
    }

    // One monotonic timestamp shared by the outgoing message and the frame, so
    // the (ts, channel) key is unique and the client can correlate it to the
    // firmware packet hash via 0xC6 (#524).
    final sendTsSecs = _nextChannelSendTimestampSecs(channel.index);
    final message = ChannelMessage.outgoing(
      text,
      _selfName ?? 'Me',
      channel.index,
      timestampSecs: sendTsSecs,
      originalText: originalText,
      translatedLanguageCode: translatedLanguageCode,
      translationModelId: translationModelId,
    );
    _addChannelMessage(channel.index, message);
    _pendingChannelSentQueue.add(message.messageId);
    notifyListeners();

    final outboundText = prepareChannelOutboundText(channel.index, text);
    await _waitForRadioQuiet(lastInboundRxTime: _lastChannelMsgRxTime);
    try {
      await _sendChannelFrameScoped(
        channel.index,
        buildSendChannelTextMsgFrame(
          channel.index,
          outboundText,
          timestamp: sendTsSecs,
        ),
        channelSendQueueId: message.messageId,
        expectsGenericAck: true,
      );
      // Owner-only CoreScope observer count (#524): background, gated, and
      // best-effort. Never blocks or fails the send.
      if (_coreScopeQueryActive) {
        unawaited(
          _fetchAndStoreCoreScopeCount(
            channel.index,
            sendTsSecs,
            message.messageId,
          ),
        );
      }
    } catch (e) {
      // Clear the stuck queue id and surface the failure in the chat bubble
      // instead of leaving the message pending and blocking the queue (#395).
      _pendingChannelSentQueue.remove(message.messageId);
      _markChannelMessageFailed(channel.index, message.messageId);
      appLogger.error('Failed to send channel message: $e', tag: 'Connector');
    }
  }

  /// Send a channel frame, applying the channel's region scope on the wire if
  /// one is configured (Feature #812, Epic #815). Fail-closed: a scoped channel
  /// on firmware that cannot scope is blocked, never sent unscoped; the scope is
  /// set before the send and cleared to the node default after.
  Future<void> _sendChannelFrameScoped(
    int channelIndex,
    Uint8List frame, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    final regionName = await _channelRegionScopeStore.scopeFor(channelIndex);
    if (regionName == null) {
      await sendFrame(
        frame,
        channelSendQueueId: channelSendQueueId,
        expectsGenericAck: expectsGenericAck,
      );
      return;
    }
    if (!supportsRegionScope) {
      throw StateError(
        'channel $channelIndex is region-scoped to "$regionName" but the '
        'firmware does not support region scoping',
      );
    }
    final key = transportKeyForName(regionName);
    if (key == null) {
      throw StateError(
        'cannot derive a transport key for region "$regionName"',
      );
    }
    try {
      // Inside the try so a lost ack on the set (the firmware may already have
      // applied the scope) still runs the clear below, rather than leaking the
      // scope onto the next unscoped send.
      await setChannelSendScope(key);
      await sendFrame(
        frame,
        channelSendQueueId: channelSendQueueId,
        expectsGenericAck: expectsGenericAck,
      );
    } finally {
      try {
        await clearSendScope();
      } catch (e) {
        appLogger.warn(
          'failed to clear region send-scope after a channel send: $e',
          tag: 'Region',
        );
      }
    }
  }

  @visibleForTesting
  ChannelRegionScopeStore get channelRegionScopeStoreForTest =>
      _channelRegionScopeStore;

  @visibleForTesting
  Future<void> sendChannelFrameScopedForTest(
    int channelIndex,
    Uint8List frame,
  ) => _sendChannelFrameScoped(channelIndex, frame);

  /// The region name scoping [channelIndex], or null when unscoped (#815).
  Future<String?> channelRegionScope(int channelIndex) =>
      _channelRegionScopeStore.scopeFor(channelIndex);

  /// Set (or, with null, clear) the region scope for [channelIndex] (#815).
  Future<void> setChannelRegionScope(
    int channelIndex,
    String? regionName,
  ) async {
    if (regionName == null) {
      await _channelRegionScopeStore.clearScope(channelIndex);
    } else {
      await _channelRegionScopeStore.setScope(channelIndex, regionName);
    }
    notifyListeners();
  }

  Future<void> removeContact(
    Contact contact, {
    String reason = 'user delete',
  }) async {
    if (!isConnected) return;

    _logContactRemovals(reason, [contact]);
    _handleDiscovery(
      contact,
      contact.rawPacket ?? Uint8List(0),
      noNotify: true,
    );

    await sendFrame(buildRemoveContactFrame(contact.publicKey));
    _contacts.removeWhere((c) => c.publicKeyHex == contact.publicKeyHex);
    _knownContactKeys.remove(contact.publicKeyHex);
    unawaited(_persistContacts());
    _conversations.remove(contact.publicKeyHex);
    _loadedConversationKeys.remove(contact.publicKeyHex);
    _conversationPreviews.remove(contact.publicKeyHex);
    // No contact, no thread to keep closed (#1425).
    unawaited(reopenThread(contact.publicKeyHex));
    final removedCount = _contactUnreadCount[contact.publicKeyHex] ?? 0;
    _cachedContactsUnreadTotal = (_cachedContactsUnreadTotal - removedCount)
        .clamp(0, _cachedContactsUnreadTotal);
    _contactUnreadCount.remove(contact.publicKeyHex);
    _unreadStore.saveContactUnreadCount(
      Map<String, int>.from(_contactUnreadCount),
    );
    _messageStore.clearMessages(contact.publicKeyHex);
    notifyListeners();
  }

  /// The radio removed a contact to make room for a new one
  /// (`PUSH_CODE_CONTACT_DELETED`). The radio is the truth, so the app drops
  /// it too and says which one. Its messages are kept: the user did not delete
  /// anything, and re-adding the contact brings them back. (#1028)
  void _handleContactDeletedByRadio(Uint8List frame) {
    if (frame.length < 1 + pubKeySize) return;
    // It had to make room, so it is full again once the new contact lands.
    _radioContactsFull = true;
    final keyHex = pubKeyToHex(frame.sublist(1, 1 + pubKeySize));
    final index = _contacts.indexWhere((c) => c.publicKeyHex == keyHex);
    if (index < 0) {
      _appDebugLogService?.info(
        'Radio overwrote contact ${_describeContact(keyHex, null)} to make '
        'room; this app did not hold it',
        tag: 'ContactSync',
      );
      return;
    }
    final contact = _contacts.removeAt(index);
    _knownContactKeys.remove(keyHex);
    _handleDiscovery(
      contact,
      contact.rawPacket ?? Uint8List(0),
      noNotify: true,
    );
    unawaited(_persistContacts());
    _appDebugLogService?.warn(
      'Radio overwrote contact ${_describeContact(keyHex, contact)} to make '
      'room; removed here too, messages kept',
      tag: 'ContactSync',
    );
    _contactTableNotice = ContactTableNotice.removed(contact.name);
    notifyListeners();
  }

  /// Removes [contact] from the radio and waits for its answer. The app drops
  /// the contact only on OK, and keeps its DMs: a prune or a make-room choice
  /// is not a request to delete conversations. (#1182)
  Future<ContactRemoveResult> removeContactFromRadio(Contact contact) async {
    if (!isConnected) {
      return const ContactRemoveResult(ContactRemoveOutcome.notConnected);
    }
    final reply = await _sendAwaitingReply(
      buildRemoveContactFrame(contact.publicKey),
      'removal of contact ${contact.name}',
      'ContactRemove',
    );
    if (!reply.answered) {
      return const ContactRemoveResult(ContactRemoveOutcome.noReply);
    }
    final errCode = reply.errCode;
    if (errCode != null) {
      _appDebugLogService?.warn(
        'Radio refused removing contact ${contact.name} (error $errCode); kept',
        tag: 'ContactRemove',
      );
      return ContactRemoveResult(
        ContactRemoveOutcome.refused,
        errCode: errCode,
      );
    }
    _contacts.removeWhere((c) => c.publicKeyHex == contact.publicKeyHex);
    _knownContactKeys.remove(contact.publicKeyHex);
    _handleDiscovery(
      contact,
      contact.rawPacket ?? Uint8List(0),
      noNotify: true,
    );
    unawaited(_persistContacts());
    _radioContactsFull = false;
    _appDebugLogService?.info(
      'Radio removed contact ${contact.name} on request; messages kept',
      tag: 'ContactRemove',
    );
    notifyListeners();
    return const ContactRemoveResult(ContactRemoveOutcome.removed);
  }

  /// Removes [contacts] one at a time, each only after the radio's OK, and
  /// stops at the first that fails. (#1182)
  Future<ContactPruneResult> pruneContacts(List<Contact> contacts) async {
    var removed = 0;
    for (final contact in contacts) {
      final result = await removeContactFromRadio(contact);
      if (!result.removed) {
        return ContactPruneResult(removed, failed: contact, failure: result);
      }
      removed++;
    }
    return ContactPruneResult(removed);
  }

  /// Contacts that can be pruned: non-favorites not heard within
  /// [olderThan], oldest first, never one added on this connection. (#1182)
  List<Contact> staleContacts(Duration olderThan) => stale.staleContacts(
    _contacts,
    now: DateTime.now(),
    olderThan: olderThan,
    exclude: _addedThisConnection,
  );

  /// The contact to suggest removing when the radio is full. (#1028)
  Contact? contactToMakeRoom() =>
      stale.leastRecentlyHeard(_contacts, exclude: _addedThisConnection);

  Future<void> updateKnownDiscovered() async {
    if (!isConnected) return;
    for (int i = 0; i < _discoveredContacts.length; i++) {
      _discoveredContacts[i] = _discoveredContacts[i].copyWith(
        isActive: _knownContactKeys.contains(
          _discoveredContacts[i].publicKeyHex,
        ),
      );
    }
    unawaited(_persistDiscoveredContacts());
    notifyListeners();
  }

  Future<void> removeDiscoveredContact(Contact contact) async {
    if (!isConnected) return;
    _discoveredContacts.removeWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );
    unawaited(_persistDiscoveredContacts());
    notifyListeners();
  }

  /// Adds a contact from an identity alone: a public key, a name and a type,
  /// with no advert behind it. (#627)
  ///
  /// This is the path behind manual key entry, a scanned QR, and a pasted
  /// `meshcore://contact/add` card. It uses the stock `CMD_ADD_UPDATE_CONTACT`
  /// (command 9), whose handler creates the contact outright when the key is
  /// unknown, so it needs no capability gate and works on stock firmware, not
  /// just Offband builds.
  ///
  /// The contact is kept only once the radio answers OK. An ERR (for example a
  /// full contact table) or no answer keeps nothing. (#1028)
  Future<ContactAddResult> addContactByKey(Contact stub) async {
    if (!isConnected) {
      return const ContactAddResult(ContactAddOutcome.notConnected);
    }

    final result = await _sendContactAdd(
      stub,
      buildUpdateContactPathFrame(
        stub.publicKey,
        // No path is known, so send an empty one and let the flood sentinel
        // below carry the meaning. The builder pads this to the full width.
        Uint8List(0),
        // Negative maps to the firmware's OUT_PATH_UNKNOWN (0xFF): flood until
        // the mesh teaches us a route back.
        -1,
        type: stub.type,
        flags: 0,
        // A card or QR stub carries the shared name as its received name, so
        // this is unchanged in practice. Reading `.name` would still be wrong:
        // a user could rename before the add completes. (#750, T13)
        name: stub.receivedName,
        // The whole point of this path. Anything else here would trip the
        // firmware advert replay guard and leave the contact permanently deaf
        // to its own adverts. See buildUpdateContactPathFrame. (#620)
        lastAdvert: DateTime.fromMillisecondsSinceEpoch(0),
      ),
    );
    if (!result.added) return result;

    // Mirror the device write into local state, keeping lastSeen at the epoch
    // so the contact continues to read as unverified until a real advert
    // arrives and upgrades it. (#630)
    _handleContactAdvert(stub);
    notifyListeners();
    return result;
  }

  /// Sends one command and waits for the radio's OK or ERR on the
  /// order-matched generic-ack queue, like [_writeChannelSlot]. Returns
  /// `answered: false` when the frame could not go out or no reply came.
  Future<({bool answered, int? errCode})> _sendAwaitingReply(
    Uint8List frame,
    String what,
    String tag,
  ) async {
    final reply = Completer<int?>();
    final pending = _PendingCommandAck(commandCode: frame[0], reply: reply);
    // Queued before the frame goes out, so a fast reply cannot arrive first.
    _pendingGenericAckQueue.add(pending);
    try {
      await sendFrame(frame);
    } catch (e) {
      _pendingGenericAckQueue.remove(pending);
      _appDebugLogService?.error('$what was not sent: $e', tag: tag);
      return (answered: false, errCode: null);
    }
    try {
      final errCode = await reply.future.timeout(contactAddReplyTimeout);
      return (answered: true, errCode: errCode);
    } on TimeoutException {
      // Dropped so a late or lost reply cannot be matched to the next command.
      _pendingGenericAckQueue.remove(pending);
      _appDebugLogService?.warn('Radio did not answer: $what', tag: tag);
      return (answered: false, errCode: null);
    }
  }

  /// Sends one `CMD_ADD_UPDATE_CONTACT` and waits for the radio's answer.
  /// A new contact is not sent while the radio is full: the firmware would
  /// overwrite one to make room, so the user chooses what goes first. An
  /// update to a contact the radio already holds needs no slot. (#1028)
  Future<ContactAddResult> _sendContactAdd(
    Contact contact,
    Uint8List frame,
  ) async {
    final name = contact.name;
    final keyHex = contact.publicKeyHex;
    final held = _contacts.any((c) => c.publicKeyHex == keyHex);
    if (_radioContactsFull && !held) {
      _appDebugLogService?.warn(
        'Contact add for $name not sent: the radio is full and would '
        'overwrite a contact; asking the user first',
        tag: 'ContactAdd',
      );
      return ContactAddResult(ContactAddOutcome.full, name: name);
    }
    final reply = await _sendAwaitingReply(
      frame,
      'contact add for $name',
      'ContactAdd',
    );
    if (!reply.answered) {
      return ContactAddResult(ContactAddOutcome.noReply, name: name);
    }
    final errCode = reply.errCode;
    if (errCode == null) {
      _appDebugLogService?.info(
        'Radio accepted contact $name',
        tag: 'ContactAdd',
      );
      _addedThisConnection.add(keyHex);
      return ContactAddResult(ContactAddOutcome.added, name: name);
    }
    _appDebugLogService?.warn(
      'Radio refused contact $name (error $errCode); not added',
      tag: 'ContactAdd',
    );
    if (errCode == errCodeTableFull) {
      _radioContactsFull = true;
      _contactTableNotice = const ContactTableNotice.full();
      notifyListeners();
    }
    return ContactAddResult(
      ContactAddOutcome.refused,
      errCode: errCode,
      name: name,
    );
  }

  /// Adds a contact heard on the mesh. Kept only once the radio answers OK,
  /// like [addContactByKey]. (#1028)
  Future<ContactAddResult> importDiscoveredContact(Contact contact) async {
    if (!isConnected) {
      return const ContactAddResult(ContactAddOutcome.notConnected);
    }

    final result = await _sendContactAdd(
      contact,
      buildUpdateContactPathFrame(
        contact.publicKey,
        contact.path,
        contact.pathLength,
        hashWidth: contact.pathHashWidth,
        type: contact.type,
        flags: contact.flags,
        name: contact.receivedName, // never `.name` (#750, T11)
        lat: contact.latitude,
        lon: contact.longitude,
        lastModified: contact.lastSeen,
      ),
    );
    if (!result.added) return result;

    // Update the discovered contact to mark it as active (imported)
    final discoveredIndex = _discoveredContacts.indexWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );
    if (discoveredIndex >= 0) {
      _discoveredContacts[discoveredIndex] =
          _discoveredContacts[discoveredIndex].copyWith(isActive: true);
    }

    _handleContactAdvert(
      Contact(
        publicKey: contact.publicKey,
        receivedName: contact.receivedName,
        type: contact.type,
        pathLength: contact.pathLength,
        path: contact.path,
        latitude: contact.latitude,
        longitude: contact.longitude,
        lastSeen: DateTime.now(),
        flags: contact.flags,
      ),
    );
    notifyListeners();
    return result;
  }

  Future<void> clearContactPath(Contact contact) async {
    // Serialize path operations to prevent interleaved async calls.
    final prev = _pathOpLock;
    final completer = Completer<void>();
    _pathOpLock = completer.future;
    await prev;
    try {
      if (!isConnected) return;

      await sendFrame(buildResetPathFrame(contact.publicKey));
      if (_activeTransport == MeshCoreTransportType.usb) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      final existingIndex = _contacts.indexWhere(
        (c) => c.publicKeyHex == contact.publicKeyHex,
      );
      if (existingIndex >= 0) {
        final existing = _contacts[existingIndex];
        // Preserve pathOverride and pathOverrideBytes, only reset device path
        _contacts[existingIndex] = existing.copyWith(
          pathLength: -1,
          path: Uint8List(0),
        );
        notifyListeners();
        unawaited(_persistContacts());
      }
    } finally {
      completer.complete();
    }
  }

  void updateContactInMemory(
    String publicKeyHex, {
    Uint8List? pathBytes,
    int? pathLength,
  }) {
    final existingIndex = _contacts.indexWhere(
      (c) => c.publicKeyHex == publicKeyHex,
    );
    if (existingIndex >= 0) {
      final existing = _contacts[existingIndex];
      _contacts[existingIndex] = existing.copyWith(
        pathLength: pathLength,
        path: pathBytes,
      );
      notifyListeners();
      unawaited(_persistContacts());
    }
  }

  Future<void> syncTime() async {
    if (!isConnected) return;

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await sendFrame(buildSetDeviceTimeFrame(now));
  }

  // Mirror queue-sync events to an always-on file sink (survives the app being
  // closed during a drain), the in-app App Debug Log (when enabled), and the
  // console, so a missed/stuck drain stays diagnosable. See #51.
  void _logQueueSync(String msg) {
    debugPrint('[QueueSync] $msg');
    _appDebugLogService?.info(msg, tag: 'QueueSync');
    unawaited(appendQueueSyncLine(msg));
  }

  Future<void> syncQueuedMessages({bool force = false}) async {
    if (!isConnected) return;
    if (!force && _isSyncingQueuedMessages) return;
    _logQueueSync('drain requested (force: $force)');
    if (_isProcessingDeferredQueuedContactMessages) {
      _logQueueSync('deferred: still processing deferred contact messages');
      _pendingQueueSync = true;
      return;
    }
    if (_awaitingSelfInfo || _isLoadingContacts) {
      _logQueueSync(
        'deferred: awaitingSelfInfo=$_awaitingSelfInfo loadingContacts=$_isLoadingContacts',
      );
      _pendingQueueSync = true;
      return;
    }
    if (_isSyncingChannels || _channelSyncInFlight) {
      _logQueueSync(
        'deferred: syncingChannels=$_isSyncingChannels inFlight=$_channelSyncInFlight',
      );
      _pendingQueueSync = true;
      return;
    }
    _logQueueSync('starting drain');
    _isSyncingQueuedMessages = true;
    notifyListeners();
    await _requestNextQueuedMessage();
  }

  Future<void> _requestNextQueuedMessage() async {
    if (!isConnected) {
      _isSyncingQueuedMessages = false;
      _queuedMessageSyncInFlight = false;
      _queueSyncRetries = 0;
      return;
    }
    if (_queuedMessageSyncInFlight) return;
    _queuedMessageSyncInFlight = true;

    // Cancel any existing timeout
    _queueSyncTimeout?.cancel();

    // Set up timeout for this request
    _queueSyncTimeout = Timer(Duration(milliseconds: _queueSyncTimeoutMs), () {
      _handleQueueSyncTimeout();
    });

    _logQueueSync(
      'asking radio for next message (retry $_queueSyncRetries/$_maxQueueSyncRetries)',
    );

    try {
      await sendFrame(buildSyncNextMessageFrame());
    } catch (e) {
      _logQueueSync('error sending sync request: $e');
      _queuedMessageSyncInFlight = false;
      _isSyncingQueuedMessages = false;
      _queueSyncTimeout?.cancel();
      _queueSyncRetries = 0;
      notifyListeners();
      _continueAfterQueuedMessageSync();
    }
  }

  void _handleQueueSyncTimeout() {
    _logQueueSync(
      'timeout waiting for message (retry $_queueSyncRetries/$_maxQueueSyncRetries)',
    );

    if (_queueSyncRetries < _maxQueueSyncRetries) {
      // Retry
      _queueSyncRetries++;
      _queuedMessageSyncInFlight = false;
      _requestNextQueuedMessage();
    } else {
      // Max retries reached, give up
      _logQueueSync('gave up after max retries -- queue NOT fully drained');
      _queuedMessageSyncInFlight = false;
      _isSyncingQueuedMessages = false;
      _queueSyncRetries = 0;
      notifyListeners();
      _continueAfterQueuedMessageSync();
    }
  }

  Future<void> sendCliCommand(String command) async {
    if (!isConnected) return;

    // CLI commands are sent as UTF-8 text with a special prefix
    final commandBytes = utf8.encode(command);
    final bytes = Uint8List.fromList([0x01, ...commandBytes, 0x00]);
    _lastSentWasCliCommand = true;
    await sendFrame(bytes);
  }

  Future<void> setNodeName(String name) async {
    if (!isConnected) return;
    await sendFrame(buildSetAdvertNameFrame(name));
  }

  Future<void> setNodeLocation({
    required double lat,
    required double lon,
  }) async {
    if (!isConnected) return;
    await sendFrame(buildSetAdvertLatLonFrame(lat, lon));
  }

  Future<void> setCustomVar(String value) async {
    if (!isConnected) return;
    await sendFrame(buildSetCustomVarFrame(value));
    final sep = value.indexOf(':');
    if (sep > 0) {
      final key = value.substring(0, sep);
      final val = value.substring(sep + 1);
      (_currentCustomVars ??= <String, String>{})[key] = val;
      notifyListeners();
    }
    if (value == 'gps:1' || value == 'gps:0') {
      _reconcileGpsPolling();
    }
  }

  Future<void> sendSelfAdvert({bool flood = true}) async {
    if (!isConnected) return;
    await sendFrame(buildSendSelfAdvertFrame(flood: flood));
  }

  Future<void> rebootDevice() async {
    if (!isConnected) return;
    await sendFrame(buildRebootFrame());
  }

  FactoryResetStatus? _factoryResetStatus;
  FactoryResetStatus? get factoryResetStatus => _factoryResetStatus;

  void dismissFactoryResetStatus() {
    _factoryResetStatus = null;
    notifyListeners();
  }

  String? get _radioPrefix {
    final hex = selfPublicKeyHex;
    return hex.length >= 10 ? hex.substring(0, 10) : null;
  }

  /// Wipes the connected radio (#1054). Null when sent, else why not.
  ///
  /// With [deleteAppData], the radio's app data is deleted once the link is
  /// closed, so nothing from this session writes it back.
  Future<FactoryResetRefusal?> factoryResetDevice({
    required bool deleteAppData,
  }) async {
    final prefix = _radioPrefix;
    if (!isConnected || prefix == null) {
      return FactoryResetRefusal.notConnected;
    }

    final overBle = _activeTransport == MeshCoreTransportType.bluetooth;
    _appDebugLogService?.info(
      'Factory reset sent radio=$prefix deleteAppData=$deleteAppData',
      tag: 'Connection',
    );
    await sendFrame(buildFactoryResetFrame());
    _factoryResetStatus = overBle
        ? FactoryResetStatus.sentBle
        : FactoryResetStatus.sent;
    notifyListeners();
    // Give the frame time to leave before the transport closes.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await disconnect();

    if (deleteAppData) {
      try {
        final removed = await wipeRadioData(prefix);
        await _appSettingsService?.forgetRadio(prefix);
        if (lastConnection?.radioPrefix == prefix) {
          await forgetLastConnection();
        }
        _appDebugLogService?.info(
          'Factory reset removed $removed stored items for $prefix',
          tag: 'Connection',
        );
      } catch (e) {
        _appDebugLogService?.error(
          'Factory reset: deleting app data for $prefix failed: $e',
          tag: 'Connection',
        );
        _factoryResetStatus = FactoryResetStatus.deleteFailed;
        notifyListeners();
      }
    }
    return null;
  }

  Future<void> setPrivacyMode(bool enabled) async {
    await sendCliCommand('set privacy ${enabled ? 'on' : 'off'}');
  }

  /// Sets the radio's BLE pairing pin over CMD_SET_DEVICE_PIN (#1100).
  /// [pin] is 0 (return to the firmware build default) or a 6-digit value;
  /// the range mirrors firmware's own validation, which answers ERR outside
  /// it. The OS bond becomes stale after a change: the UI tells the user a
  /// forget/re-pair may be needed.
  Future<void> setDevicePin(int pin) async {
    if (!isConnected) return;
    if (pin != 0 && (pin < 100000 || pin > 999999)) {
      throw ArgumentError.value(pin, 'pin', 'must be 0 or a 6-digit pin');
    }
    await sendFrame(buildSetDevicePinFrame(pin));
    _deviceBlePin = pin;
    notifyListeners();
  }

  Future<void> setTelemetryModeBase(
    int base,
    int location,
    int env,
    int advert,
    int multiAcks,
  ) async {
    if (!isConnected) return;
    _telemetryModeBase = base.clamp(teleModeDeny, teleModeAllowAll).toInt();
    _telemetryModeLoc = location.clamp(teleModeDeny, teleModeAllowAll).toInt();
    _telemetryModeEnv = env.clamp(teleModeDeny, teleModeAllowAll).toInt();
    _advertLocPolicy = advert.clamp(0, 1).toInt();
    _multiAcks = multiAcks.clamp(0, 2).toInt();
    await sendFrame(
      buildSetOtherParamsFrame(
        (_telemetryModeEnv << 4) |
            (_telemetryModeLoc << 2) |
            _telemetryModeBase,
        _advertLocPolicy,
        _multiAcks,
      ),
    );
    notifyListeners();
  }

  Future<void> getChannels({int? maxChannels, bool force = false}) async {
    // A sync started while a channel write waits for its reply would share the
    // reply queue with it. Replies are matched by order, so the sync's
    // empty-slot ERR could be taken as the write's answer. Deferred until the
    // writes finish, then run once (#1026). The writers' own re-reads call
    // [_syncChannels] directly.
    if (_channelWritesInFlight > 0) {
      _channelSyncDeferredByWrite = true;
      return;
    }
    return _syncChannels(maxChannels: maxChannels, force: force);
  }

  Future<void> _syncChannels({int? maxChannels, bool force = false}) async {
    if (!isConnected) return;
    if (_isSyncingChannels) {
      debugPrint('[ChannelSync] Already syncing channels, ignoring request');
      return;
    }

    // Skip fetching if already loaded and not forced
    if (_hasLoadedChannels && !force) {
      debugPrint(
        '[ChannelSync] Channels already loaded, skipping fetch (use force=true to reload)',
      );
      return;
    }

    _isLoadingChannels = true;
    _isSyncingChannels = true;
    _channelSyncDone = Completer<bool>();
    _hasLoadedChannels = false;
    // Re-engage the ingress barrier for the duration of the sync: filing
    // against a list that is mid-replacement is the same hazard as filing
    // against a stale one (#1062).
    _channelListSynced = false;
    _unconfirmedChannelSlots.clear();
    _erasedChannelSlots.clear();
    _previousChannelsCache = List<Channel>.from(_channels);
    _channels.clear();
    _nextChannelIndexToRequest = 0;
    _totalChannelsToRequest = maxChannels ?? _maxChannels;
    _channelSyncRetries = 0;
    notifyListeners();

    debugPrint(
      '[ChannelSync] Starting sync for $_totalChannelsToRequest channels',
    );

    // Start sequential sync
    await _requestNextChannel();
  }

  Future<void> _requestNextChannel() async {
    if (!isConnected) {
      _cleanupChannelSync(completed: false);
      return;
    }

    // Queued continuations from retries can land after the sync already
    // finished; without this guard they re-enter _completeChannelSync against
    // the reset counters (#1062).
    if (!_isSyncingChannels) return;

    if (_channelSyncInFlight) return;

    // Check if we've requested all channels
    if (_nextChannelIndexToRequest >= _totalChannelsToRequest) {
      _completeChannelSync();
      return;
    }

    _channelSyncInFlight = true;
    final channelIndex = _nextChannelIndexToRequest;

    // Cancel any existing timeout
    _channelSyncTimeout?.cancel();

    // Set up timeout for this channel request
    _channelSyncTimeout = Timer(
      Duration(milliseconds: _channelSyncTimeoutMs),
      () => _handleChannelSyncTimeout(channelIndex),
    );

    debugPrint(
      '[ChannelSync] Requesting channel $channelIndex/$_totalChannelsToRequest (retry: $_channelSyncRetries/$_maxChannelSyncRetries)',
    );

    try {
      await sendFrame(buildGetChannelFrame(channelIndex));
    } catch (e) {
      debugPrint('[ChannelSync] Error sending channel request: $e');
      _channelSyncInFlight = false;
      _cleanupChannelSync(completed: false);
    }
  }

  void _handleChannelSyncTimeout(int channelIndex) {
    debugPrint(
      '[ChannelSync] Timeout waiting for channel $channelIndex (retry: $_channelSyncRetries/$_maxChannelSyncRetries)',
    );

    if (_channelSyncRetries < _maxChannelSyncRetries) {
      // Retry the same channel
      _channelSyncRetries++;
      _channelSyncInFlight = false;
      unawaited(_requestNextChannel());
    } else {
      // Max retries reached: the slot's contents are UNKNOWN. It used to be
      // restored from the previous list here, which silently pinned a
      // pre-reconfiguration channel at this index and misrouted notifications
      // and conversations (#1060). Fail closed instead: leave the slot empty,
      // record it, surface it (#1062).
      _unconfirmedChannelSlots.add(channelIndex);
      _appDebugLogService?.error(
        'Channel sync: device never answered for slot $channelIndex; '
        'slot left unknown, not restored from cache',
        tag: 'ChannelSync',
      );

      // Move to next channel
      _nextChannelIndexToRequest++;
      _channelSyncRetries = 0;
      _channelSyncInFlight = false;
      notifyListeners();
      unawaited(_requestNextChannel());
    }
  }

  void _completeChannelSync() {
    _channelSyncTimeout?.cancel();

    debugPrint(
      '[ChannelSync] Sync complete: received ${_channels.length}/$_totalChannelsToRequest channels'
      '${_unconfirmedChannelSlots.isEmpty ? '' : ', unconfirmed slots: $_unconfirmedChannelSlots'}',
    );
    // A sync before device info, or one asked for fewer slots, has not seen
    // every channel, so it cannot say what the radio does not hold (#1128).
    final askedSlots = _totalChannelsToRequest;
    final sawEverySlot = _slotCountKnown && askedSlots >= _maxChannels;

    _cleanupChannelSync(completed: true);

    // #1062: per-slot identity diff against the last persisted truth. A slot
    // whose PSK changed got a different channel; say so once instead of
    // letting per-slot state ride across identities.
    _slotIdentityChanges.clear();
    for (final fresh in _channels) {
      final prior = _cachedChannels.cast<Channel?>().firstWhere(
        (c) => c?.index == fresh.index,
        orElse: () => null,
      );
      if (prior != null &&
          !prior.isEmpty &&
          !fresh.isEmpty &&
          prior.pskHex != fresh.pskHex) {
        _slotIdentityChanges.add(
          'slot ${fresh.index}: ${prior.name} -> ${fresh.name}',
        );
        _appDebugLogService?.warn(
          'Channel slot ${fresh.index} changed identity on the radio: '
          '"${prior.name}" -> "${fresh.name}"',
          tag: 'ChannelSync',
        );
        // #1063: the in-memory conversation is the one per-slot message store
        // left (persisted history is PSK-keyed, #194). Drop the old occupant's
        // messages so they cannot render under the new channel, then reload
        // this slot from the store; the resolver now sees the fresh list, so
        // the load reads the NEW identity's own history.
        _channelMessages.remove(fresh.index);
        _windowPskHex.remove(fresh.index);
        unawaited(_loadChannelMessages(fresh.index));
      }
    }

    // #1163: the diff above compares the radio with the SAVED list, so it
    // cannot see a window that was loaded under some other list. Compare each
    // window with the key it was actually loaded under instead, and reload
    // any that does not match the channel the radio just confirmed.
    for (final fresh in _channels) {
      if (!_channelMessages.containsKey(fresh.index) ||
          !_windowPskHex.containsKey(fresh.index)) {
        continue;
      }
      final loadedAs = _windowPskHex[fresh.index];
      final confirmed = fresh.isEmpty ? null : fresh.pskHex;
      if (loadedAs == confirmed) continue;
      _appDebugLogService?.warn(
        'Slot ${fresh.index} history was loaded under psk '
        '${AppSettingsService.pskFingerprint(loadedAs)} but the radio holds '
        '"${fresh.name}" psk ${AppSettingsService.pskFingerprint(confirmed)}; '
        'reloading it from that channel\'s own history',
        tag: 'ChannelSync',
      );
      _channelMessages.remove(fresh.index);
      _windowPskHex.remove(fresh.index);
      if (confirmed != null) unawaited(_loadChannelMessages(fresh.index));
    }

    if (_erasedChannelSlots.isNotEmpty) {
      // #1060: the radio answered, but for erased slots. "Device is truth"
      // assumes the device HAS the truth; erased flash is the device having
      // lost it. Writing this over the cache would turn one-sided loss on the
      // radio into total loss, so the cached list stands and the UI offers to
      // push it back.
      _appDebugLogService?.error(
        'Channel sync found ERASED slots $_erasedChannelSlots. The radio has '
        'lost those channels. Cached list NOT overwritten (${_cachedChannels.where((c) => !c.isUnusable).length} '
        'channel(s) retained); use Restore to write them back to the radio.',
        tag: 'ChannelSync',
      );
      _logHistoryCheckSkipped('the radio has erased slots (Restore case)');
    } else if (_unconfirmedChannelSlots.isEmpty) {
      // Full confirmation: the fresh list is the truth, replace the cache.
      _cachedChannels = List<Channel>.from(_channels);
      unawaited(
        _channelStore.saveChannels(_channels).catchError((Object e) {
          _appDebugLogService?.error(
            'Failed to persist channels (channel sync): $e',
            tag: 'ChannelStore',
          );
        }),
      );
      // Only here: an erased slot means the radio lost channels that Restore
      // can put back with their history, and a hole means the list is not
      // known. Neither is a list to judge history against (#1128).
      if (sawEverySlot) {
        unawaited(_purgeHistoryNotOnRadio());
      } else {
        _logHistoryCheckSkipped(
          _slotCountKnown
              ? 'this sync read $askedSlots of the radio\'s $_maxChannels slots'
              : 'device info has not said how many slots the radio has',
        );
      }
    } else {
      // Holes: keep the last fully-confirmed persisted list for offline use
      // rather than overwriting it with a partial one. The holes are surfaced
      // via [unconfirmedChannelSlots] and lookups for those slots fail closed.
      _appDebugLogService?.error(
        'Channel sync finished with unconfirmed slots '
        '$_unconfirmedChannelSlots; cached list NOT overwritten. '
        'Retry the sync to confirm them.',
        tag: 'ChannelSync',
      );
      _logHistoryCheckSkipped(
        'slots $_unconfirmedChannelSlots are unconfirmed',
      );
    }
    _recalculateCachedChannelsUnreadTotal();

    // Apply ordering and notify UI
    _applyChannelOrder();

    // #1062: open the ingress barrier and file what arrived mid-sync.
    _channelListSynced = true;
    _flushHeldChannelFrames();
    // #544 B3: slot indices are only meaningful past this barrier, so the
    // radio's per-channel notify modes are read here and nowhere earlier.
    unawaited(_readChannelNotifyModes());
    notifyListeners();

    // #839: one-time migration of the pre-per-radio notify state into THIS
    // radio (the first synced after upgrade). The service guards itself with a
    // persisted flag, so this is a no-op on every later sync and later radio.
    _migrateLegacyChannelNotifyForThisRadio();
  }

  void _migrateLegacyChannelNotifyForThisRadio() {
    final service = _appSettingsService;
    if (service == null || service.settings.channelNotifyMigrated) return;
    final prefix = selfPublicKeyHex;
    if (prefix.isEmpty || _channels.isEmpty) return;
    final pskByIndex = <int, String>{};
    final pskByName = <String, String>{};
    for (final channel in _channels) {
      final psk = channel.pskHex;
      if (psk.isEmpty) continue;
      pskByIndex[channel.index] = psk;
      pskByName[channel.name] = psk;
    }
    unawaited(
      service.migrateLegacyChannelNotify(
        devicePrefix: prefix,
        pskByChannelIndex: pskByIndex,
        pskByChannelName: pskByName,
      ),
    );
  }

  /// Read the radio's own notify mode for every channel slot it reported
  /// (#544 B3). One GET per slot, on the shipped one-entry-per-frame pattern.
  ///
  /// Gated on [_channelListSynced], #1062's confirmed-list barrier, for the
  /// same reason the ingress hold exists: a slot index is only meaningful once
  /// the device has answered for the list, and addressing one before that is
  /// the guessed-slot error. A channel the radio never reported is not in
  /// [_channels] and is therefore never addressed.
  Future<void> _readChannelNotifyModes() async {
    if (!supportsChannelNotify) return;
    if (!_channelListSynced) return;
    for (final channel in List<Channel>.from(_channels)) {
      if (!isConnected) return;
      await requestChannelNotify(channel.index);
    }
  }

  /// Replays channel traffic held while the list was unconfirmed (#1062).
  /// Runs after [_channelListSynced] flips true, so the handlers file against
  /// the fresh list; a frame whose slot is still unconfirmed re-holds.
  void _flushHeldChannelFrames() {
    // Frames held before this connection learned its radio key belong to this
    // connection (nothing flows before the handshake); adopt them first.
    if (selfPublicKeyHex.isNotEmpty) {
      final unattributed = _heldChannelMsgFramesByRadio.remove('');
      if (unattributed != null) {
        _heldChannelMsgFrames.insertAll(0, unattributed);
      }
    }
    if (_heldChannelMsgFrames.isEmpty && _heldRawChannelFrames.isEmpty) return;
    final msgFrames = List<Uint8List>.from(_heldChannelMsgFrames);
    final rawFrames = List<Uint8List>.from(_heldRawChannelFrames);
    _heldChannelMsgFrames.clear();
    _heldRawChannelFrames.clear();
    _appDebugLogService?.info(
      'Channel list synced; filing ${msgFrames.length} held message frame(s) '
      'and ${rawFrames.length} held raw frame(s)',
      tag: 'ChannelSync',
    );
    for (final f in msgFrames) {
      _handleIncomingChannelMessage(f);
    }
    for (final f in rawFrames) {
      _handleLogRxData(f);
    }
  }

  /// Holds a frame behind the ingress barrier. Message frames are pull-based
  /// replies the radio has already popped from its queue, so they are NEVER
  /// dropped (the hold only lives for the seconds a sync takes). Raw sniff
  /// frames are lossy by nature and stay bounded: overflow drops the oldest
  /// and says so loudly (#1062).
  void _holdChannelFrame(
    List<Uint8List> queue,
    Uint8List frame,
    String kind, {
    required bool bounded,
  }) {
    if (bounded && queue.length >= _maxHeldChannelFrames) {
      queue.removeAt(0);
      _appDebugLogService?.error(
        'Held-$kind queue overflow while the channel list is unconfirmed; '
        'dropped the oldest held frame',
        tag: 'ChannelSync',
      );
    }
    queue.add(Uint8List.fromList(frame));
  }

  void _cleanupChannelSync({required bool completed}) {
    _isSyncingChannels = false;
    final done = _channelSyncDone;
    _channelSyncDone = null;
    if (done != null && !done.isCompleted) done.complete(completed);
    _channelSyncInFlight = false;
    _isLoadingChannels = false;
    _channelSyncTimeout?.cancel();
    _channelSyncRetries = 0;
    _nextChannelIndexToRequest = 0;
    _totalChannelsToRequest = 0;

    if (completed) {
      _hasLoadedChannels = true;
      _previousChannelsCache.clear();
    } else if (_channels.isEmpty && _previousChannelsCache.isNotEmpty) {
      // A failed initial sync should not leave the UI empty/spinning forever.
      // Restore the pre-sync list so cached channels remain usable.
      _channels.addAll(_previousChannelsCache);
      _applyChannelOrder();
      _recalculateCachedChannelsUnreadTotal();
    }

    if (isConnected) {
      _startPostChannelInitialQueuedMessageSync();
    }

    // Keep cache on failure/disconnection for future attempts
    if (!completed) {
      // #1062: a failed sync on a live connection leaves the ingress barrier
      // closed with nothing scheduled to open it; retry rather than letting
      // held messages starve. (A dead connection re-syncs on reconnect.)
      if (isConnected) {
        _channelsChangedDebounce?.cancel();
        _channelsChangedDebounce = Timer(
          const Duration(seconds: 3),
          () => unawaited(getChannels(force: true)),
        );
      }
      notifyListeners();
    }
  }

  void _startPostChannelInitialQueuedMessageSync() {
    if (_pendingInitialQueuedMessageSync || _pendingQueueSync) {
      _logQueueSync('post-channel-sync: firing initial queue drain');
      _deferQueuedContactMessagesUntilContacts = _pendingInitialContactsSync;
      _pendingInitialQueuedMessageSync = false;
      _pendingQueueSync = false;
      unawaited(syncQueuedMessages(force: true));
    }
  }

  /// How long a channel write waits for the radio's OK or ERR. (#1026)
  @visibleForTesting
  Duration channelWriteReplyTimeout = const Duration(seconds: 5);

  int _channelWritesInFlight = 0;
  bool _channelSyncDeferredByWrite = false;
  final Set<String> _sparedFromPurge = {};

  /// True while the channel list cannot be trusted to show which slots are
  /// free: a sync is re-reading it, or a write has not been answered yet. A
  /// slot chosen against it could already be taken. (#1021, #1026)
  bool get isChannelTableBusy =>
      _isSyncingChannels || _channelWritesInFlight > 0;

  void _beginChannelWrite() => _channelWritesInFlight++;

  /// Asks for a re-read once every channel write has its answer. A writer
  /// never starts one itself: another write may still be waiting on the same
  /// reply queue. Nested and batched writes therefore re-read once, at the end.
  void _syncAfterChannelWrites() => _channelSyncDeferredByWrite = true;

  /// Ends one write; the last one to end runs the sync requested by a writer,
  /// or by [getChannels] while writes were waiting for their replies.
  void _endChannelWrite() {
    _channelWritesInFlight--;
    if (_channelWritesInFlight == 0 && _channelSyncDeferredByWrite) {
      _channelSyncDeferredByWrite = false;
      unawaited(_syncChannels(force: true));
    }
  }

  /// Runs several channel writes as one, so no sync or other add can start
  /// between two of them. Each write inside passes `refresh: false`, and the
  /// caller re-reads the list once afterwards. (#1026)
  Future<T> batchChannelWrites<T>(Future<T> Function() writes) async {
    _beginChannelWrite();
    try {
      return await writes();
    } finally {
      _endChannelWrite();
    }
  }

  /// Cached channels the radio no longer has: what a restore would put back.
  List<Channel> get channelsMissingFromRadio {
    final liveKeys = _channels.map((c) => c.pskHex).toSet();
    final seen = <String>{};
    return [
      for (final c in _cachedChannels)
        if (!c.isUnusable && !liveKeys.contains(c.pskHex) && seen.add(c.pskHex))
          c,
    ];
  }

  /// Writes the client's cached channels back onto a radio that lost them
  /// (#1060), placed by identity (see [planChannelRestore]) so it works on
  /// firmware that refuses occupied slots (#1865) and keeps slot 0 for Public
  /// (#1896).
  ///
  /// Each write waits for the radio's OK or ERR, so the result says what the
  /// radio confirmed, not what was sent. Nothing here clears history: the
  /// identities being restored are the ones that own it.
  ///
  /// Returns null when the link is down or nothing is missing.
  Future<ChannelRestoreResult?> restoreChannelsToRadio() async {
    if (!isConnected) return null;
    final plan = planChannelRestore(
      cached: _cachedChannels,
      live: _channels,
      erasedSlots: _erasedChannelSlots,
      maxChannels: _maxChannels,
    );
    if (plan.steps.isEmpty && plan.noRoom.isEmpty) return null;

    _appDebugLogService?.info(
      'Restoring ${plan.steps.length} cached channel(s) to the radio: '
      '${plan.steps.map((s) => 'slot ${s.slot} "${s.channel.name}"${s.clearFirst ? ' (clear first)' : ''}').join(', ')}'
      '${plan.noRoom.isEmpty ? '' : '; no room for ${plan.noRoom.map((c) => '"${c.name}"').join(', ')}'}',
      tag: 'ChannelSync',
    );

    // Counted as a write in flight for its whole length, so an add made while
    // it runs is refused instead of choosing a slot this is about to fill
    // (#1021, #1026). Each write is answered before the next goes out, which
    // also paces the radio.
    _beginChannelWrite();
    try {
      var confirmed = 0;
      final notRestored = <Channel>[...plan.noRoom];
      for (final step in plan.steps) {
        if (step.clearFirst) {
          final cleared = await _writeChannelSlot(step.slot, '', Uint8List(16));
          if (cleared != ChannelWrite.ok) {
            notRestored.add(step.channel);
            continue;
          }
        }
        final written = await _writeChannelSlot(
          step.slot,
          step.channel.name,
          step.channel.psk,
        );
        if (written == ChannelWrite.ok) {
          confirmed++;
        } else {
          notRestored.add(step.channel);
        }
      }
      _syncAfterChannelWrites();
      return ChannelRestoreResult(
        confirmed: confirmed,
        total: plan.steps.length + plan.noRoom.length,
        notRestored: notRestored,
      );
    } finally {
      _endChannelWrite();
    }
  }

  /// Writes [name] and [psk] into slot [index] and reports what the radio said.
  ///
  /// [refresh] re-reads the channel list afterwards. A caller writing several
  /// channels passes false and refreshes once at the end, because a write sent
  /// during a sync cannot tell its reply from the sync's.
  Future<ChannelWrite> setChannel(
    int index,
    String name,
    Uint8List psk, {
    bool refresh = true,
  }) async {
    if (!isConnected) return ChannelWrite.noReply;
    final occupantPsk = _findChannelByIndex(index)?.psk;
    final result = await _setChannel(
      index,
      name,
      psk,
      occupantPsk: occupantPsk,
      refresh: refresh,
    );
    if (result != ChannelWrite.noReply || !refresh) return result;
    final landed = await _rereadConfirms(
      index,
      'write',
      (slot) => slot != null && slot.name == name && listEquals(slot.psk, psk),
    );
    if (!landed) return result;
    if (occupantPsk == null || !listEquals(occupantPsk, psk)) {
      await _retireSlotOccupant(index);
    }
    return ChannelWrite.ok;
  }

  /// After a write the radio did not answer: waits for the re-read the write
  /// asked for, and says whether slot [index] now holds what was written.
  ///
  /// A lost reply does not mean a lost write. Saying "the radio did not
  /// confirm" when the channel is in fact there sends the user to fix
  /// something that is not broken, so the error is shown only when the re-read
  /// still disagrees, or could not finish (#1163).
  Future<bool> _rereadConfirms(
    int index,
    String what,
    bool Function(Channel? slot) holdsTheChange,
  ) async {
    final done = _channelSyncDone;
    if (done == null) return false;
    final complete = await done.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () => false,
    );
    if (!complete || _unconfirmedChannelSlots.contains(index)) {
      _appDebugLogService?.warn(
        'Channel $what to slot $index got no reply, and the re-read could not '
        'confirm the slot either',
        tag: 'ChannelWrite',
      );
      return false;
    }
    final slot = _channels.cast<Channel?>().firstWhere(
      (c) => c?.index == index,
      orElse: () => null,
    );
    final landed = holdsTheChange(slot);
    if (landed) {
      _appDebugLogService?.info(
        'Channel $what to slot $index got no reply, but the re-read shows it '
        'landed; reporting it as done',
        tag: 'ChannelWrite',
      );
    } else {
      _appDebugLogService?.warn(
        'Channel $what to slot $index got no reply, and the re-read shows it '
        'did not land (slot holds "${slot?.name ?? ''}")',
        tag: 'ChannelWrite',
      );
    }
    return landed;
  }

  /// Writes an edit of [channel]. A rename keeps the key and is a plain write.
  /// A new key is clear-then-add: firmware with
  /// OffbandMesh/meshcore-firmware#1864 refuses a different channel over an
  /// occupied slot, and that is what a new key in place is.
  ///
  /// A new key needs [history], the user's answer to what happens to the old
  /// key's messages (#1128). It is applied as soon as the radio confirms the
  /// clear, never waiting on the add, so the old key's history is never left
  /// hidden: Keep moves it and the notify mode to the new key, Delete removes
  /// it as Delete Channel would.
  ///
  /// If the clear lands and the add does not, the slot is left empty and this
  /// returns [ChannelWrite.clearedNotAdded], so the user is told the channel is
  /// gone rather than that the change may not have happened.
  Future<ChannelWrite> editChannel(
    Channel channel,
    String name,
    Uint8List psk, {
    KeyChangeHistory? history,
  }) async {
    if (!isConnected) return ChannelWrite.noReply;
    final keyChanges = !listEquals(channel.psk, psk);
    if (keyChanges && history == null) {
      throw ArgumentError(
        'A key change needs the keep-or-delete history answer (#1128)',
      );
    }
    if (!keyChanges) {
      return _setChannel(
        channel.index,
        name,
        psk,
        occupantPsk: channel.psk,
        refresh: true,
      );
    }
    _beginChannelWrite();
    try {
      final cleared = await _writeChannelSlot(channel.index, '', Uint8List(16));
      if (cleared != ChannelWrite.ok) {
        _syncAfterChannelWrites();
        return cleared;
      }
      final newPskHex = Channel(
        index: channel.index,
        name: name,
        psk: psk,
      ).pskHex;
      final moved = await _applyKeyChangeHistory(channel, newPskHex, history!);
      // The user said keep. What could not be moved stays under the old key,
      // and the sync after this write must not delete it as hidden.
      if (!moved) _sparedFromPurge.add(channel.pskHex);
      await _retireSlotOccupant(channel.index);
      final added = await _setChannel(
        channel.index,
        name,
        psk,
        occupantPsk: null,
        refresh: true,
      );
      if (added != ChannelWrite.ok) {
        // The kept history now waits under a key the radio does not hold, for
        // the user to add the channel again; the sync after this write must
        // not delete it as hidden (#1128).
        if (history == KeyChangeHistory.keep) _sparedFromPurge.add(newPskHex);
        return ChannelWrite.clearedNotAdded;
      }
      return moved ? ChannelWrite.ok : ChannelWrite.historyNotMoved;
    } finally {
      _endChannelWrite();
    }
  }

  Future<ChannelWrite> deleteChannel(int index, {bool refresh = true}) async {
    if (!isConnected) return ChannelWrite.noReply;
    final victimPskHex = _findChannelByIndex(index)?.pskHex;
    final result = await _deleteChannel(index, refresh: refresh);
    if (result != ChannelWrite.noReply || !refresh) return result;
    final landed = await _rereadConfirms(
      index,
      'delete',
      (slot) => slot == null || slot.isEmpty,
    );
    if (!landed) return result;
    // The slot is empty now, so it no longer resolves to the deleted channel:
    // clear that channel's history by its own key.
    if (victimPskHex != null) {
      await _channelMessageStore.clearChannelMessagesForPsk(
        victimPskHex,
        index,
      );
    }
    _channelMessages.remove(index);
    _windowPskHex.remove(index);
    return ChannelWrite.ok;
  }

  Future<ChannelWrite> _deleteChannel(
    int index, {
    required bool refresh,
  }) async {
    _beginChannelWrite();
    try {
      // A slot is deleted by writing an empty name and a zero PSK. Its history
      // goes outright (the true-delete path, #1063), once the radio has said
      // OK: a refused delete leaves the channel, and it keeps its history.
      final result = await _writeChannelSlot(index, '', Uint8List(16));
      if (result == ChannelWrite.ok) {
        await _channelMessageStore.clearChannelMessages(index);
        _channelMessages.remove(index);
        _windowPskHex.remove(index);
      }
      if (refresh) _syncAfterChannelWrites();
      return result;
    } finally {
      _endChannelWrite();
    }
  }

  Future<ChannelWrite> _setChannel(
    int index,
    String name,
    Uint8List psk, {
    required Uint8List? occupantPsk,
    required bool refresh,
  }) async {
    _beginChannelWrite();
    try {
      // A rename (same PSK) keeps everything; a different PSK retires the
      // slot's previous occupant (see [_retireSlotOccupant]).
      final sameChannel = occupantPsk != null && listEquals(occupantPsk, psk);

      final result = await _writeChannelSlot(index, name, psk);

      // Only after the radio says OK. A refused write leaves the slot's
      // channel in place, and its slot-keyed state has to stay with it. (#1026)
      if (result == ChannelWrite.ok && !sameChannel) {
        await _retireSlotOccupant(index);
      }

      // Re-read on every outcome: after a refusal the list we chose the slot
      // from was wrong, and after no reply nobody knows what the slot holds.
      if (refresh) _syncAfterChannelWrites();
      return result;
    } finally {
      _endChannelWrite();
    }
  }

  /// Sends one `CMD_SET_CHANNEL` and waits for the radio's OK or ERR, using
  /// the generic-ack queue the channel-message sends already use.
  ///
  /// That queue matches replies to commands by order, which holds because the
  /// firmware answers commands one at a time in the order they arrive.
  Future<ChannelWrite> _writeChannelSlot(
    int index,
    String name,
    Uint8List psk,
  ) async {
    if (!isConnected) return ChannelWrite.noReply;
    final reply = Completer<int?>();
    final pending = _PendingCommandAck(
      commandCode: cmdSetChannel,
      reply: reply,
    );
    // Queued before the frame goes out, so a fast reply cannot arrive first.
    _pendingGenericAckQueue.add(pending);
    try {
      await sendFrame(buildSetChannelFrame(index, name, psk));
    } catch (e) {
      _pendingGenericAckQueue.remove(pending);
      _appDebugLogService?.error(
        'Channel write to slot $index was not sent: $e',
        tag: 'ChannelWrite',
      );
      return ChannelWrite.noReply;
    }
    final int? errCode;
    try {
      errCode = await reply.future.timeout(channelWriteReplyTimeout);
    } on TimeoutException {
      // Dropped so a late or lost reply cannot be matched to the next command.
      _pendingGenericAckQueue.remove(pending);
      _appDebugLogService?.warn(
        'Radio did not answer the channel write to slot $index',
        tag: 'ChannelWrite',
      );
      return ChannelWrite.noReply;
    }
    if (errCode == null) return ChannelWrite.ok;
    _appDebugLogService?.warn(
      'Radio refused the channel write to slot $index (error $errCode)',
      tag: 'ChannelWrite',
    );
    return errCode == errCodeBadState
        ? ChannelWrite.occupied
        : ChannelWrite.rejected;
  }

  /// Drops the slot-keyed remnants of a slot's previous occupant once the slot
  /// has been given to a different channel.
  ///
  /// Persisted channel history is keyed by the channel's PSK identity (#194),
  /// so reassigning this slot to a different channel cannot surface the old
  /// occupant's messages THERE. Two slot-keyed remnants still can:
  ///  - legacy slot-index keys (pre-#194) would be adopted onto the new
  ///    occupant by the store's one-time migration; purge them (#193/#1063).
  ///  - the in-memory conversation map is slot-keyed; drop this slot's entry.
  /// The old occupant's PSK-keyed history is settled by the full sync every
  /// write ends with, not here: firmware that moves a channel out of the way
  /// (#1896) still holds it, so it keeps its history, and a channel the radio
  /// no longer holds has its history deleted by that sync (#1128).
  Future<void> _retireSlotOccupant(int index) async {
    await _channelMessageStore.clearLegacySlotHistory(index);
    _channelMessages.remove(index);
    _windowPskHex.remove(index);
  }

  /// Applies the user's keep-or-delete answer for a key change once the radio
  /// has confirmed the clear (#1128). Returns false when Keep could not move
  /// the history; the store has logged why and left it under the old key.
  Future<bool> _applyKeyChangeHistory(
    Channel channel,
    String newPskHex,
    KeyChangeHistory history,
  ) async {
    _appDebugLogService?.info(
      'Key change on slot ${channel.index} "${channel.name}": user chose to '
      '${history.name} its message history',
      tag: 'ChannelWrite',
    );
    if (history == KeyChangeHistory.delete) {
      await _channelMessageStore.deleteChannelHistory(channel.pskHex);
      return true;
    }
    final moved = await _channelMessageStore.moveChannelHistory(
      channel.pskHex,
      newPskHex,
    );
    await _appSettingsService?.moveChannelNotifyMode(
      devicePrefix: selfPublicKeyHex,
      fromPskHex: channel.pskHex,
      toPskHex: newPskHex,
    );
    return moved != null;
  }

  /// Every sync says what became of the hidden-history check, so a log never
  /// leaves "ran and found nothing" indistinguishable from "did not run".
  void _logHistoryCheckSkipped(String why) => _appDebugLogService?.info(
    'Hidden channel history check skipped for radio '
    '${_channelMessageStore.publicKeyHex}: $why. Nothing deleted (#1128)',
    tag: 'Storage',
  );

  /// Deletes this radio's channel history that no channel on it shows, after
  /// a sync the radio fully confirmed with nothing erased (#1128). Not while a
  /// write is waiting on the radio: the list could be mid-change.
  ///
  /// [_sparedFromPurge] holds keys whose kept history a key change could not
  /// put on the radio: the add was not confirmed, or the move failed. It lasts
  /// for this connection, and a key leaves it once the radio holds it again,
  /// so a later delete of that channel is judged normally.
  Future<void> _purgeHistoryNotOnRadio() async {
    if (_channelWritesInFlight > 0) {
      _logHistoryCheckSkipped('a channel write is waiting on the radio');
      return;
    }
    final onRadio = _channels.where((c) => !c.isUnusable).toList();
    _sparedFromPurge.removeAll(onRadio.map((c) => c.pskHex));
    try {
      await _channelMessageStore.purgeHistoryNotOnRadio(
        radioPskHex: {...onRadio.map((c) => c.pskHex), ..._sparedFromPurge},
        occupiedSlots: onRadio.map((c) => c.index).toSet(),
      );
    } catch (e) {
      _appDebugLogService?.error(
        'Could not delete history no channel on the radio shows: $e',
        tag: 'Storage',
      );
    }
  }

  // --- Offband GPS query (CMD_OFFBAND_GPS / RESP_CODE_OFFBAND_GPS = 0xC1) (#135)
  OffbandGpsStatus? _latestOffbandGpsStatus;
  Completer<OffbandGpsStatus?>? _offbandGpsCompleter;

  /// Latest GPS state from the most recent [requestOffbandGps], or null until
  /// one completes (cleared on disconnect).
  OffbandGpsStatus? get offbandGpsStatus => _latestOffbandGpsStatus;

  /// Sends the 1-byte `0xC1` request and resolves with the parsed reply, or null
  /// on timeout / disconnect. Companion-available (no observer gate). (#135)
  Future<OffbandGpsStatus?> requestOffbandGps({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (!isConnected) return null;
    // Never emit the fork-only 0xC1 to firmware that can't answer it. (#144)
    if (!supportsOffbandGps) return null;
    final existing = _offbandGpsCompleter;
    if (existing != null && !existing.isCompleted) {
      // A query is already in flight, share it rather than orphaning it.
      return existing.future.timeout(timeout, onTimeout: () => null);
    }
    final completer = Completer<OffbandGpsStatus?>();
    _offbandGpsCompleter = completer;
    await sendFrame(buildOffbandGpsRequestFrame());
    try {
      return await completer.future.timeout(timeout);
    } on TimeoutException {
      return null;
    } finally {
      if (identical(_offbandGpsCompleter, completer)) {
        _offbandGpsCompleter = null;
      }
    }
  }

  /// Reads the node's 64-byte identity.
  ///
  /// Firmware can be built without this (`ENABLE_PRIVATE_KEY_EXPORT`), in which
  /// case the device answers [respCodeDisabled] and the result is
  /// [IdentityTransfer.unsupported] rather than a failure. Callers must handle
  /// that case: it means this radio can never do it, so retrying is pointless
  /// and an export must proceed without the identity section. (#578)
  Future<IdentityExportResult> exportPrivateKey({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (!isConnected) {
      return const IdentityExportResult(IdentityTransfer.noReply);
    }
    final existing = _identityExportCompleter;
    if (existing != null && !existing.isCompleted) {
      return existing.future.timeout(
        timeout,
        onTimeout: () => const IdentityExportResult(IdentityTransfer.noReply),
      );
    }
    final completer = Completer<IdentityExportResult>();
    _identityExportCompleter = completer;
    await sendFrame(buildExportPrivateKeyFrame());
    try {
      return await completer.future.timeout(timeout);
    } on TimeoutException {
      return const IdentityExportResult(IdentityTransfer.noReply);
    } finally {
      if (identical(_identityExportCompleter, completer)) {
        _identityExportCompleter = null;
      }
    }
  }

  /// Overwrites the node's identity with [identity], which must be
  /// [privateKeySize] bytes.
  ///
  /// **This is destructive.** The node's existing identity is replaced, every
  /// contact's view of this node becomes stale, and there is no undo short of
  /// importing the previous key back. Callers must confirm with the user first.
  /// Availability is firmware-dependent exactly as in [exportPrivateKey]. (#578)
  Future<IdentityTransfer> importPrivateKey(
    Uint8List identity, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (identity.length != privateKeySize) {
      throw ArgumentError.value(
        identity.length,
        'identity',
        'a node identity is exactly $privateKeySize bytes',
      );
    }
    if (!isConnected) return IdentityTransfer.noReply;
    final completer = Completer<IdentityTransfer>();
    _identityImportCompleter = completer;
    await sendFrame(buildImportPrivateKeyFrame(identity));
    try {
      return await completer.future.timeout(timeout);
    } on TimeoutException {
      return IdentityTransfer.noReply;
    } finally {
      if (identical(_identityImportCompleter, completer)) {
        _identityImportCompleter = null;
      }
    }
  }

  void _handlePrivateKey(Uint8List frame) {
    final completer = _identityExportCompleter;
    _identityExportCompleter = null;
    if (completer == null || completer.isCompleted) return;
    if (frame.length < 1 + privateKeySize) {
      // A short frame is not a usable identity; report it as a refusal rather
      // than handing a caller a truncated key it might write to a file.
      appLogger.error(
        'RESP_CODE_PRIVATE_KEY frame too short: ${frame.length} bytes',
        tag: 'Connector',
      );
      completer.complete(const IdentityExportResult(IdentityTransfer.rejected));
      return;
    }
    // Never log the key itself.
    completer.complete(
      IdentityExportResult(
        IdentityTransfer.ok,
        Uint8List.sublistView(frame, 1, 1 + privateKeySize),
      ),
    );
  }

  /// RESP_CODE_DISABLED is generic: it means "that feature is not in this
  /// build". Only an identity request is currently able to provoke it from us,
  /// so it resolves whichever identity transfer is in flight and is otherwise
  /// logged rather than silently dropped. (#578)
  void _handleDisabledFrame() {
    final export = _identityExportCompleter;
    _identityExportCompleter = null;
    if (export != null && !export.isCompleted) {
      export.complete(const IdentityExportResult(IdentityTransfer.unsupported));
      return;
    }
    final import = _identityImportCompleter;
    _identityImportCompleter = null;
    if (import != null && !import.isCompleted) {
      import.complete(IdentityTransfer.unsupported);
      return;
    }
    appLogger.warn(
      'Device reported a disabled feature with no request in flight',
      tag: 'Connector',
    );
  }

  /// Lets an in-flight identity import claim a generic OK or ERR frame.
  /// Returns true when it did, so the shared handlers can stop. (#578)
  bool _completeIdentityImport(IdentityTransfer outcome) {
    final completer = _identityImportCompleter;
    if (completer == null || completer.isCompleted) return false;
    _identityImportCompleter = null;
    completer.complete(outcome);
    return true;
  }

  void _handleOffbandGps(Uint8List frame) {
    if (frame.length < 2) return;
    final text = utf8.decode(frame.sublist(1), allowMalformed: true);
    final status = OffbandGpsStatus.parse(text);
    // Claim the in-flight request's completer up front so a late reply can't
    // complete a newer request's future (stale-data race). (#135)
    final completer = _offbandGpsCompleter;
    _offbandGpsCompleter = null;
    _latestOffbandGpsStatus = status;
    // A live fix is the device's real position, keep self-lat/lon (and the
    // map) fresh from it, replacing what the old APP_START GPS poll did. (#140)
    if (status.hasLiveFix) {
      _selfLatitude = status.latitude;
      _selfLongitude = status.longitude;
    }
    _appDebugLogService?.info('Offband GPS: $text', tag: 'GPS');
    if (completer != null && !completer.isCompleted) {
      completer.complete(status);
    }
    notifyListeners();
  }

  /// Route an incoming `0xC2` frame. Only the BLOCK_LIST streamed dump is parsed
  /// here (B3); ADD/REMOVE/CLEAR replies are handled by the sync layer (B4).
  /// LIST dump: START `[0xC2 0x03 0xFF count]` → KEY `[0xC2 0x03 index key:32]`
  /// → END `[0xC2 0x03 0xFE]`. Normal END and `APP_START` early-END share `0xFE`;
  /// truncation is detected by `count` vs key-frames received.
  void _handleOffbandBlockFrame(Uint8List frame) {
    if (frame.length < 2) return;
    if (frame[1] != offbandBlockList) {
      // ADD/REMOVE/CLEAR reply: [0xC2][sub][ok].
      final reply = parseOffbandBlockReply(frame);
      if (reply != null) _handleOffbandBlockReply(reply);
      return;
    }
    if (frame.length < 3) return;
    final marker = frame[2];
    if (marker == 0xFF) {
      _blockDumpKeys = <String>[];
      _blockDumpExpected = frame.length >= 4 ? frame[3] : 0;
    } else if (marker == 0xFE) {
      final keys = _blockDumpKeys ?? <String>[];
      final expected = _blockDumpExpected;
      final truncated = expected != null && keys.length < expected;
      _blockDumpKeys = null;
      _blockDumpExpected = null;
      _onFirmwareBlockListReceived(keys, truncated: truncated);
    } else if (frame.length >= 35 && _blockDumpKeys != null) {
      // KEY frame: marker is the slot index (< MAX_BLOCKED_KEYS, never 0xFE/0xFF).
      _blockDumpKeys!.add(pubKeyToHex(frame.sublist(3, 35)));
    }
  }

  /// Download the device's serial-capture buffer over the companion protocol
  /// (0xC4). Sends the request and reassembles the START/CHUNK*/END stream into
  /// the raw captured bytes.
  ///
  /// Returns a [CaplogDownload] carrying the reassembled bytes. A short transfer
  /// is NOT an error: the result's [CaplogDownload.truncated] is set and the
  /// partial [CaplogDownload.bytes] are kept so the caller can still save/share
  /// them (#580). Throws [StateError] if a download is already in flight,
  /// [CaplogBusyException] if the device rejects because another stream is
  /// already in flight, or [TimeoutException] if it never finishes. (#430)
  Future<CaplogDownload> downloadCaplog({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (_caplogCompleter != null) {
      throw StateError('A caplog download is already in progress');
    }
    final completer = Completer<CaplogDownload>();
    _caplogCompleter = completer;
    _caplogReassembler = CaplogReassembler();
    _caplogAwaitingStart = true;
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.completeError(
          TimeoutException('caplog download timed out', timeout),
        );
      }
    });
    try {
      await sendFrame(buildOffbandCaplogRequestFrame());
      return await completer.future;
    } finally {
      timer.cancel();
      _caplogCompleter = null;
      _caplogReassembler = null;
      _caplogAwaitingStart = false;
    }
  }

  /// Route an incoming 0xC4 caplog frame into the in-flight download, if any.
  /// START/CHUNK/END are reassembled by [CaplogReassembler]; frames arriving
  /// with no download in flight are ignored. (#430)
  void _handleOffbandCaplogFrame(Uint8List frame) {
    // Control replies (ACK / STATUS) go to their own pending completers,
    // independent of any download in flight. (#430)
    if (frame.length >= 2) {
      if (frame[1] == caplogRespAck) {
        final ack = parseCaplogAck(frame);
        final c = _caplogAckCompleter;
        if (ack != null && c != null && !c.isCompleted) c.complete(ack);
        return;
      }
      if (frame[1] == caplogRespStatus) {
        final status = parseCaplogStatus(frame);
        final c = _caplogStatusCompleter;
        if (status != null && c != null && !c.isCompleted) c.complete(status);
        return;
      }
    }
    // Download stream (START/CHUNK/END).
    final completer = _caplogCompleter;
    final reassembler = _caplogReassembler;
    if (completer == null || reassembler == null || completer.isCompleted) {
      return;
    }
    final event = reassembler.accept(frame);
    switch (event.status) {
      case CaplogStatus.started:
        _caplogAwaitingStart = false;
        _caplogChunks = 0;
        break;
      case CaplogStatus.chunk:
        _caplogChunks++;
        break;
      case CaplogStatus.completed:
        _appDebugLogService?.info(
          'Caplog download complete: ${event.bytes!.length} bytes in '
          '$_caplogChunks chunks',
          tag: 'Caplog',
        );
        completer.complete(
          CaplogDownload(
            bytes: event.bytes!,
            received: event.bytes!.length,
            expected: event.bytes!.length,
            chunks: _caplogChunks,
          ),
        );
        break;
      case CaplogStatus.truncated:
        _appDebugLogService?.warn(
          'Caplog download truncated: ${event.bytes!.length} of '
          '${event.expected} bytes in $_caplogChunks chunks',
          tag: 'Caplog',
        );
        // Not an error: hand back the partial bytes so the caller can still
        // save/share them (#580).
        completer.complete(
          CaplogDownload(
            bytes: event.bytes!,
            received: event.bytes!.length,
            expected: event.expected!,
            chunks: _caplogChunks,
          ),
        );
        break;
      case CaplogStatus.ignored:
        break;
    }
  }

  /// Enable or disable serial capture on the device (0xC4 control). Returns the
  /// device's `ok` result. (#430)
  Future<bool> setDeviceCaplogEnabled(
    bool enabled, {
    Duration timeout = const Duration(seconds: 5),
  }) => _caplogControl(
    enabled
        ? buildOffbandCaplogEnableFrame()
        : buildOffbandCaplogDisableFrame(),
    timeout,
  );

  /// Erase the device's serial-capture buffer (0xC4 control). Returns `ok`.
  /// (#430)
  Future<bool> eraseDeviceCaplog({
    Duration timeout = const Duration(seconds: 5),
  }) => _caplogControl(buildOffbandCaplogEraseFrame(), timeout);

  Future<bool> _caplogControl(Uint8List frame, Duration timeout) async {
    if (_caplogAckCompleter != null) {
      throw StateError('A caplog control op is already in progress');
    }
    final completer = Completer<CaplogAck>();
    _caplogAckCompleter = completer;
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.completeError(
          TimeoutException('caplog control timed out', timeout),
        );
      }
    });
    try {
      await sendFrame(frame);
      final ack = await completer.future;
      return ack.ok;
    } finally {
      timer.cancel();
      _caplogAckCompleter = null;
    }
  }

  /// Query the device's capture status: enabled / level / used / capacity
  /// (0xC4 control). (#430)
  Future<CaplogDeviceStatus> getDeviceCaplogStatus({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (_caplogStatusCompleter != null) {
      throw StateError('A caplog status query is already in progress');
    }
    final completer = Completer<CaplogDeviceStatus>();
    _caplogStatusCompleter = completer;
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.completeError(
          TimeoutException('caplog status timed out', timeout),
        );
      }
    });
    try {
      await sendFrame(buildOffbandCaplogStatusFrame());
      return await completer.future;
    } finally {
      timer.cancel();
      _caplogStatusCompleter = null;
    }
  }

  // --- Region flood-scoping + regions discovery (Feature #812, Epic #813).
  // Frames and parsers live in meshcore_protocol.dart; this is the connector
  // wiring, modeled on the 0xC6 pkt-hash request/reply correlation above.

  Completer<DefaultFloodScope?>? _defaultFloodScopeCompleter;

  /// True iff the connected firmware supports region flood-scoping + discovery.
  bool get supportsRegionScope => firmwareSupportsRegionScope(_firmwareVerCode);

  @visibleForTesting
  void setFirmwareVerCodeForTest(int? value) => _firmwareVerCode = value;
  void setOffbandCapsForTest(int? value) => _offbandCaps = value;

  @visibleForTesting
  Message? parseContactMessageForTest(Uint8List frame) =>
      _parseContactMessage(frame);

  void _guardRegionScope() {
    if (!supportsRegionScope) {
      throw StateError('firmware does not support region scoping');
    }
  }

  /// Discover the flood regions a reachable repeater advertises. Sends an anon
  /// regions request to [repeaterPubKey] (32 bytes).
  ///
  /// Correlation: the firmware generates the anon-request tag and returns it in
  /// the `RESP_CODE_SENT` ack; the repeater echoes that same tag in its `0x8C`
  /// reply. So we learn the tag from the ack that follows our send, then match
  /// the `0x8C` by it (the client cannot pick the tag, #836). Returns null on
  /// timeout. Throws [StateError] when the firmware does not support region
  /// scoping (fail-closed; callers gate the UI on [supportsRegionScope]).
  Future<RegionsReply?> discoverRegions({
    required Uint8List repeaterPubKey,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    _guardRegionScope();
    // One auto-retry: a single anon-request round-trip can drop over LoRa and a
    // retry usually gets through; a genuinely unreachable repeater still ends in
    // a timeout after both attempts (#836, D1 Option A).
    for (var attempt = 0; attempt < 2; attempt++) {
      final reply = await _discoverRegionsOnce(repeaterPubKey, timeout);
      if (reply != null) return reply;
    }
    return null;
  }

  Future<RegionsReply?> _discoverRegionsOnce(
    Uint8List repeaterPubKey,
    Duration timeout,
  ) async {
    // Reply travels back along the repeater's own stored path (firmware routes
    // it as-is), so a multi-hop repeater can answer. Empty => zero-hop.
    final (replyPathLenByte, replyPath) = _regionReplyPathFor(repeaterPubKey);
    final completer = Completer<RegionsReply?>();
    int? tag; // firmware tag, learned from the RESP_CODE_SENT after we send
    void finish(RegionsReply? reply) {
      if (!completer.isCompleted) completer.complete(reply);
    }

    Timer timer = Timer(timeout, () => finish(null));
    final sub = receivedFrames.listen((frame) {
      if (frame.isEmpty) return;
      if (tag == null && frame[0] == respCodeSent && frame.length >= 10) {
        tag = readUint32LE(frame, 2);
        // Re-arm to the firmware's own round-trip estimate (scales with hops),
        // rather than a fixed guess, when it is larger than the floor.
        final estMs = readUint32LE(frame, 6);
        if (estMs > timeout.inMilliseconds) {
          timer.cancel();
          timer = Timer(
            Duration(milliseconds: estMs + 3000),
            () => finish(null),
          );
        }
        return;
      }
      if (tag != null && frame[0] == pushCodeBinaryResponse) {
        final reply = parseRegionsReply(frame);
        if (reply != null && reply.tag == tag) finish(reply);
      }
    });
    try {
      await sendFrame(
        buildAnonRegionsRequestFrame(
          repeaterPubKey,
          replyPathLenByte: replyPathLenByte,
          replyPath: replyPath,
        ),
      );
      return await completer.future;
    } catch (e) {
      appLogger.warn('regions discovery failed: $e', tag: 'Region');
      return null;
    } finally {
      timer.cancel();
      await sub.cancel();
    }
  }

  /// The regions reply path for [repeaterPubKey], as (packed path-len byte,
  /// hop-hash bytes), taken from the repeater contact's stored path. Returns
  /// (0, empty) when the repeater is unknown or has no path, which the firmware
  /// treats as a zero-hop reply (only an adjacent repeater can answer). The list
  /// is never filtered on this: stored paths go stale as the companion moves, so
  /// a repeater that looks far (or pathless) may still answer, and one that looks
  /// near may not.
  (int, Uint8List) _regionReplyPathFor(Uint8List repeaterPubKey) {
    final hex = pubKeyToHex(repeaterPubKey);
    for (final c in _contacts) {
      if (pubKeyToHex(c.publicKey) == hex) {
        if (c.pathLength >= 0 && c.path.isNotEmpty) {
          return (encodePathLen(c.pathLength, c.pathHashWidth), c.path);
        }
        return (0, Uint8List(0));
      }
    }
    return (0, Uint8List(0));
  }

  /// Override the companion's flood send-scope with [key] (16 bytes) for
  /// subsequent sends. (CMD 54 sub-0)
  Future<void> setChannelSendScope(Uint8List key) async {
    _guardRegionScope();
    await sendFrame(buildSetFloodScopeKeyFrame(key));
  }

  /// Clear the send-scope override, reverting to the node default. (CMD 54 sub-0)
  Future<void> clearSendScope() async {
    _guardRegionScope();
    await sendFrame(buildClearFloodScopeFrame());
  }

  /// Force subsequent sends unscoped. (CMD 54 sub-1)
  Future<void> setSendUnscoped() async {
    _guardRegionScope();
    await sendFrame(buildFloodScopeUnscopedFrame());
  }

  /// Set the node default flood scope to ([name],[key]). (CMD 63)
  Future<void> setDefaultFloodScope(String name, Uint8List key) async {
    _guardRegionScope();
    await sendFrame(buildSetDefaultFloodScopeFrame(name, key));
  }

  /// Clear the node default flood scope. (CMD 63, bare)
  Future<void> clearDefaultFloodScope() async {
    _guardRegionScope();
    await sendFrame(buildClearDefaultFloodScopeFrame());
  }

  /// Query the node default flood scope. Returns null on timeout, or a
  /// [DefaultFloodScope] whose name is empty when the node has none. (CMD 64)
  Future<DefaultFloodScope?> getDefaultFloodScope({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    _guardRegionScope();
    // RESP 28 carries no correlation tag, so only one query can be outstanding.
    // Coalesce a concurrent caller onto the in-flight request (the default scope
    // is a single global value, so they want the same answer); otherwise the
    // second call would orphan the first's completer to a spurious timeout.
    final inFlight = _defaultFloodScopeCompleter;
    if (inFlight != null) return inFlight.future;
    final completer = Completer<DefaultFloodScope?>();
    _defaultFloodScopeCompleter = completer;
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) completer.complete(null);
    });
    try {
      await sendFrame(buildGetDefaultFloodScopeFrame());
      return await completer.future;
    } catch (e) {
      appLogger.warn('get default flood scope failed: $e', tag: 'Region');
      return null;
    } finally {
      timer.cancel();
      if (identical(_defaultFloodScopeCompleter, completer)) {
        _defaultFloodScopeCompleter = null;
      }
    }
  }

  /// Routes a RESP_CODE_DEFAULT_FLOOD_SCOPE (28) reply to a waiting query.
  void _handleDefaultFloodScopeReply(Uint8List frame) {
    final parsed = parseDefaultFloodScopeReply(frame);
    if (parsed == null) return;
    final completer = _defaultFloodScopeCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete(parsed);
    }
  }

  /// Ask firmware for the on-air packet hash of a channel message we sent,
  /// keyed by (ts, chan) (0xC6, #524). Returns null on timeout / error frame.
  Future<OffbandPktHash?> _queryPacketHash(
    int ts,
    int chan, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final key = '${ts}_$chan';
    final completer = Completer<OffbandPktHash?>();
    _pendingPktHashCompleters[key] = completer;
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) completer.complete(null);
    });
    try {
      await sendFrame(buildOffbandPktHashGetFrame(ts, chan));
      return await completer.future;
    } catch (e) {
      appLogger.warn('0xC6 query failed for $key: $e', tag: 'CoreScope');
      return null;
    } finally {
      timer.cancel();
      _pendingPktHashCompleters.remove(key);
    }
  }

  /// Routes a 0xC6 reply to its waiting query. Success replies echo the key;
  /// error/malformed frames are logged and left for the query to time out (the
  /// error frame carries no key, so it cannot be correlated).
  void _handleOffbandPktHashFrame(Uint8List frame) {
    final parsed = parseOffbandPktHashReply(frame);
    if (parsed == null) {
      appLogger.warn('0xC6 error or malformed reply', tag: 'CoreScope');
      return;
    }
    final key = '${parsed.timestamp}_${parsed.channelIdx}';
    final completer = _pendingPktHashCompleters[key];
    appLogger.info(
      '0xC6 reply hash=${parsed.hashHex} key=$key matched=${completer != null}',
      tag: 'CoreScope',
    );
    if (completer != null && !completer.isCompleted) {
      completer.complete(parsed);
    }
  }

  /// After sending a channel message, fetch its firmware hash then CoreScope's
  /// observer count and stamp both on the message. Best-effort and gated; any
  /// failure leaves the message showing radio-only.
  /// Poll intervals (seconds) after a send: quick at first, then settle. The
  /// list also caps the total window (sum ~5 min). Observer counts accrue over
  /// time (the packet must propagate and be reported), so a single instant
  /// query misses it. The loop also stops early once the count stabilises, no
  /// increase across [_coreScopeStableChecks] consecutive polls. There is no
  /// true "final" count (it only ever grows), so this is a pragmatic stop, the
  /// tappable badge covers re-checking later.
  static const List<int> _coreScopePollSecs = [10, 20, 30, 60, 60, 60, 90, 90];
  static const int _coreScopeStableChecks = 3;

  Future<void> _fetchAndStoreCoreScopeCount(
    int channelIndex,
    int ts,
    String messageId,
  ) async {
    try {
      appLogger.info(
        'start ts=$ts chan=$channelIndex msg=$messageId',
        tag: 'CoreScope',
      );
      final pkt = await _queryPacketHash(ts, channelIndex);
      if (pkt == null) {
        appLogger.info('no hash (0xC6 null/timeout)', tag: 'CoreScope');
        return;
      }
      _updateChannelMessageById(
        channelIndex,
        messageId,
        (m) => m.copyWith(onAirHash: pkt.hashHex),
      );
      var best = 0;
      var flat = 0;
      for (final secs in _coreScopePollSecs) {
        await Future<void>.delayed(Duration(seconds: secs));
        if (!isConnected) return;
        final counts = (await _coreScopeService.fetchCounts(
          pkt.hashHex,
        )).counts;
        if (counts == null) continue;
        if (counts.observers > best) {
          best = counts.observers;
          flat = 0;
          _updateChannelMessageById(
            channelIndex,
            messageId,
            (m) => m.copyWith(
              coreScopeObserverCount: counts.observers,
              coreScopeObservationCount: counts.observations,
            ),
          );
          appLogger.info(
            'observers=${counts.observers} observations=${counts.observations}',
            tag: 'CoreScope',
          );
          notifyListeners();
        } else if (++flat >= _coreScopeStableChecks) {
          return; // stabilised
        }
      }
    } catch (e) {
      appLogger.warn(
        'CoreScope observer-count fetch failed: $e',
        tag: 'CoreScope',
      );
    }
  }

  /// Tap-to-refresh: re-query CoreScope for a message's stored on-air hash and
  /// bump the counts if they grew (they only ever climb). Returns the full
  /// result so the UI can distinguish found / notFound / unreachable (#571).
  Future<CoreScopeResult> refreshCoreScopeCounts(
    int channelIndex,
    String messageId,
    String hashHex,
  ) async {
    final result = await _coreScopeService.fetchCounts(hashHex);
    final counts = result.counts;
    if (counts != null) {
      _updateChannelMessageById(channelIndex, messageId, (m) {
        final current = m.coreScopeObserverCount ?? 0;
        return counts.observers >= current
            ? m.copyWith(
                coreScopeObserverCount: counts.observers,
                coreScopeObservationCount: counts.observations,
              )
            : m;
      });
      notifyListeners();
    }
    return result;
  }

  void _updateChannelMessageById(
    int channelIndex,
    String messageId,
    ChannelMessage Function(ChannelMessage) transform,
  ) {
    final messages = _channelMessages[channelIndex];
    if (messages == null) return;
    final i = messages.indexWhere((m) => m.messageId == messageId);
    if (i >= 0) {
      messages[i] = transform(messages[i]);
    } else {
      appLogger.warn(
        'message $messageId not found on chan $channelIndex; count dropped',
        tag: 'CoreScope',
      );
    }
  }

  /// Called when a BLOCK_LIST dump ends. A truncated dump (early-END) is
  /// re-requested once the link settles; never derive removals from a partial
  /// pull. The union reconcile against the local list is wired in B4.
  void _onFirmwareBlockListReceived(
    List<String> nodeKeys, {
    required bool truncated,
  }) {
    _appDebugLogService?.info(
      'Firmware block list: ${nodeKeys.length} keys (truncated=$truncated)',
      tag: 'Block',
    );
    if (truncated) {
      _blockListRetryTimer?.cancel();
      _blockListRetryTimer = Timer(const Duration(seconds: 2), () {
        if (isConnected && supportsOffbandBlock) {
          unawaited(sendFrame(buildOffbandBlockListFrame()));
        }
      });
      return;
    }
    // Complete dump, UNION. Exclude any key the user block/unblocked WHILE the
    // dump was in flight: _pushBlockChange already sent the right ADD/REMOVE and
    // the local state is authoritative, so the stale dump must NOT override it
    // (prevents re-importing an unblock, data loss, and redundant re-pushes).
    final blockService = _blockService;
    if (blockService == null) {
      _blockDumpInFlight = false;
      _blockKeysTouchedDuringDump.clear();
      return;
    }
    final touched = Set<String>.from(_blockKeysTouchedDuringDump);
    _blockDumpInFlight = false;
    _blockKeysTouchedDuringDump.clear();
    final nodeSet = nodeKeys.map((k) => k.toLowerCase()).toSet();
    final local = blockService.blockedKeys;
    final toImport = nodeSet.difference(local).difference(touched);
    final toPush = local.difference(nodeSet).difference(touched);
    unawaited(blockService.importKeys(toImport));
    // #471 Option A: a radio that reports an EMPTY block list is treated as
    // blank. Do NOT auto-offload the client's blocks onto it, which made
    // fresh/erased radios come up pre-blocked. The client stays the source of
    // truth; blocks reach a radio only by an explicit user action. A radio that
    // already holds blocks still unions normally.
    if (nodeSet.isEmpty) {
      if (toPush.isNotEmpty) {
        _appDebugLogService?.info(
          'Radio reports no blocks; not offloading ${toPush.length} '
          'client block(s) onto a blank radio (#471)',
          tag: 'Block',
        );
      }
      return;
    }
    for (final key in toPush) {
      _pushBlockChange(key, true);
    }
  }

  /// On (re)connect to a block-capable radio, pull its block list; the union
  /// reconcile runs when the dump completes.
  void _reconcileFirmwareBlock() {
    if (!supportsOffbandBlock) return;
    if (_blockOffloadStoreFull) {
      _blockOffloadStoreFull = false;
      notifyListeners();
    }
    _blockDumpInFlight = true;
    _blockKeysTouchedDuringDump.clear();
    unawaited(sendFrame(buildOffbandBlockListFrame()));
  }

  /// Handle an ADD/REMOVE/CLEAR reply. ADD ok=0 = node store full
  /// (`MAX_BLOCKED_KEYS`); local stays authoritative, surface it for the UI.
  void _handleOffbandBlockReply(OffbandBlockReply reply) {
    _appDebugLogService?.info(
      'Offband block reply: sub=${reply.sub} ok=${reply.ok}',
      tag: 'Block',
    );
    if (reply.sub == offbandBlockAdd &&
        reply.ok == 0 &&
        !_blockOffloadStoreFull) {
      _blockOffloadStoreFull = true;
      notifyListeners();
    }
  }

  /// Push one local block change to the firmware store (Offband, capability
  /// gated). Wired as `BlockService.firmwareSync`.
  void _pushBlockChange(String keyHex, bool blocked) {
    if (!supportsOffbandBlock) return;
    if (_blockDumpInFlight) {
      _blockKeysTouchedDuringDump.add(keyHex.toLowerCase());
    }
    final key = _pubKeyHexToBytes(keyHex);
    if (key == null) return;
    unawaited(
      sendFrame(
        blocked
            ? buildOffbandBlockAddFrame(key)
            : buildOffbandBlockRemoveFrame(key),
      ),
    );
  }

  /// Parse a 64-char pubkey hex to 32 bytes; null on malformed input (e.g. a
  /// corrupt persisted entry) so a bad key never crashes the fire-and-forget
  /// push via an unhandled `FormatException`.
  Uint8List? _pubKeyHexToBytes(String hex) {
    if (hex.length != pubKeySize * 2) return null;
    try {
      final out = Uint8List(pubKeySize);
      for (var i = 0; i < pubKeySize; i++) {
        out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
      }
      return out;
    } on FormatException {
      return null;
    }
  }

  /// Any frame handler that occupies the UI isolate long enough to drop
  /// frames is a bug: it stalls rendering, so progress bars freeze and input
  /// stops responding while sync appears to do nothing and then finish at
  /// once. Logged rather than assumed, so the offending code is named.
  static const Duration _slowHandlerThreshold = Duration(milliseconds: 100);

  /// Cumulative synchronous time per frame code. A single handler under the
  /// slow threshold can still dominate if it runs hundreds of times, which a
  /// per-call threshold cannot see.
  final Map<int, int> _frameCodeMicros = {};
  final Map<int, int> _frameCodeCount = {};
  int _frameTotalMicros = 0;

  void _handleFrame(List<int> data) {
    final handlerWatch = Stopwatch()..start();
    _handleFrameInner(data);
    handlerWatch.stop();
    if (data.isEmpty) return;

    final code = data[0];
    final micros = handlerWatch.elapsedMicroseconds;
    _frameCodeMicros[code] = (_frameCodeMicros[code] ?? 0) + micros;
    _frameCodeCount[code] = (_frameCodeCount[code] ?? 0) + 1;
    _frameTotalMicros += micros;

    if (handlerWatch.elapsed > _slowHandlerThreshold) {
      appLogger.info(
        'slow frame handler: code=$code blocked UI for '
        '${handlerWatch.elapsedMilliseconds}ms',
        tag: 'Perf',
      );
    }

    // Periodic cumulative report: names the code that owns the most isolate
    // time even when no single call is slow.
    if (_frameTotalMicros > 2000000) {
      final ranked = _frameCodeMicros.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final top = ranked
          .take(4)
          .map(
            (e) =>
                'code=${e.key} ${(e.value / 1000).round()}ms'
                '/${_frameCodeCount[e.key]}calls',
          )
          .join('  ');
      appLogger.info(
        'frame handler cumulative (${(_frameTotalMicros / 1000).round()}ms '
        'total sync): $top',
        tag: 'Perf',
      );
      _frameTotalMicros = 0;
      _frameCodeMicros.clear();
      _frameCodeCount.clear();
    }
  }

  void _handleFrameInner(List<int> data) {
    if (data.isEmpty) return;
    _lastRxTime = DateTime.now();
    _lastRadioFrameAt = contactSyncClock();

    final frame = Uint8List.fromList(data);
    _receivedFramesController.add(frame);
    _bleDebugLogService?.logFrame(frame, outgoing: false);

    final code = frame[0];
    // debugPrint('RX frame: code=$code len=${frame.length}');

    switch (code) {
      case respCodeOk:
        // An identity import is confirmed by a generic OK, so it claims the
        // frame before the shared handler runs. (#578)
        if (_completeIdentityImport(IdentityTransfer.ok)) break;
        _handleOk();
        break;
      case respCodePrivateKey:
        _handlePrivateKey(frame);
        break;
      case respCodeDisabled:
        _handleDisabledFrame();
        break;
      case respCodeDeviceInfo:
        _handleDeviceInfo(frame);
        break;
      case respCodeOffbandGps:
        _handleOffbandGps(frame);
        break;
      case cmdOffbandBlock:
        _handleOffbandBlockFrame(frame);
        break;
      case cmdOffbandFemLna:
        _handleOffbandFemLnaReply(frame);
        break;
      case respCodeOffbandCaplog:
        _handleOffbandCaplogFrame(frame);
        break;
      case cmdOffbandPktHash:
        _handleOffbandPktHashFrame(frame);
        break;
      case respCodeDefaultFloodScope:
        _handleDefaultFloodScopeReply(frame);
        break;
      case respCodeOffbandDeviceUi:
        _handleDeviceUiReply(frame);
        break;
      case respCodeSelfInfo:
        debugPrint('Got SELF_INFO');
        _handleSelfInfo(frame);
        break;
      case respCodeContactsStart:
        debugPrint('Got CONTACTS_START');
        _contactStreamStarted = true;
        _contactRequestLastActivity = contactSyncClock();
        _isLoadingContacts = true;
        _contactSyncReceived = 0;
        _contactSyncDeliveredKeys.clear();
        _contactSyncDeclaredTotal = null;
        // Firmware v3+ includes total contacts after CONTACTS_START.
        // Incremental sync reports total contacts, not filtered result count.
        if (frame.length >= 5 && !_contactSyncUsesSinceFilter) {
          final reader = BufferReader(frame);
          reader.skipBytes(1);
          _contactSyncTotal = reader.readUInt32LE();
          _contactSyncDeclaredTotal = _contactSyncTotal;
        } else if (!_contactSyncUsesSinceFilter) {
          // Older firmwares may omit the count; use the nRF node capacity as
          // a conservative progress fallback instead of hiding the progress.
          _contactSyncTotal = _defaultMaxContacts;
        } else {
          _contactSyncTotal = null;
        }
        notifyListeners();
        break;
      case pushCodeAdvert:
        // Known contact was seen again - just a pub key, no action needed
        break;
      case pushCodeContactDeleted:
        _handleContactDeletedByRadio(frame);
        break;
      case pushCodeContactsFull:
        // The radio sends this for every node it cannot add, so a busy mesh
        // would flood the log: once per connection is enough. (Gemini)
        if (!_contactsFullLogged) {
          _contactsFullLogged = true;
          _appDebugLogService?.warn(
            'Radio contact table is full: a new contact was not saved (radio '
            '$_radioForLog). Repeats on this connection are not logged',
            tag: 'ContactSync',
          );
        }
        _radioContactsFull = true;
        if (_contactTableNotice == null) {
          _contactTableNotice = const ContactTableNotice.full();
          notifyListeners();
        }
        break;
      case pushCodeNewAdvert:
        debugPrint('Got New CONTACT');
        // It's the same format as respCodeContact, so we can reuse the handler
        _handleContact(frame, isContact: false);
        break;
      case respCodeContact:
        debugPrint('Got CONTACT');
        _handleContact(frame);
        _resolveKeyCheckOnContact(frame);
        break;
      case respCodeEndOfContacts:
        debugPrint('Got END_OF_CONTACTS');
        final wasFullSync = _contactSyncIsFull && _isLoadingContacts;
        _endContactRequest();
        _hasLoadedContacts = true;
        _contactSyncUsesSinceFilter = false;
        if (wasFullSync) _finishFullContactSync();
        if (wasFullSync) {
          _radioContactsFull = _contacts.length >= _maxContacts;
          if (_radioContactsFull) {
            _appDebugLogService?.warn(
              'Radio contact list is full '
              '(${_contacts.length} of $_maxContacts)',
              tag: 'ContactSync',
            );
            _contactTableNotice ??= const ContactTableNotice.full();
          }
        }
        _runQueuedContactRequest();
        unawaited(updateKnownDiscovered());
        notifyListeners();
        unawaited(_persistContacts());
        if (PlatformInfo.isWeb &&
            _activeTransport == MeshCoreTransportType.bluetooth &&
            _isSyncingChannels &&
            !_channelSyncInFlight) {
          unawaited(_requestNextChannel());
        }
        if (_deferQueuedContactMessagesUntilContacts) {
          unawaited(_processDeferredQueuedContactMessages());
        } else if (_pendingQueueSync) {
          _logQueueSync('post-channel-frame: firing parked queue drain');
          _pendingQueueSync = false;
          unawaited(syncQueuedMessages(force: true));
        }
        break;
      case respCodeContactMsgRecv:
      case respCodeContactMsgRecvV3:
        if (_shouldDeferQueuedContactMessage(frame)) {
          _deferredQueuedContactMessageFrames.add(Uint8List.fromList(frame));
          _handleQueuedMessageReceived();
        } else {
          unawaited(_handleIncomingMessage(frame));
        }
        break;
      case respCodeChannelMsgRecv:
      case respCodeChannelMsgRecvV3:
        _handleIncomingChannelMessage(frame);
        break;
      case respCodeSent:
        _handleMessageSent(frame);
        break;
      case respCodeNoMoreMessages:
        _handleNoMoreMessages();
        break;
      case pushCodeMsgWaiting:
        unawaited(syncQueuedMessages(force: true));
        break;
      case pushCodeSendConfirmed:
        _handleSendConfirmed(frame);
        break;
      case pushCodePathUpdated:
        _handlePathUpdated(frame);
        break;
      case pushCodeLoginSuccess:
        _handleLoginSuccess(frame);
        break;
      case pushCodeLoginFail:
      case pushCodeStatusResponse:
        break;
      case pushCodeLogRxData:
        _lastRadioRxTime = DateTime.now();
        _handleRxData(frame);
        _handleLogRxData(frame);
        break;
      case pushCodeTelemetryResponse:
        _handleSelfTelemetry(frame);
        break;
      case pushCodeChannelsChanged:
        // Device's channel table changed (add/update/delete). Re-poll instead
        // of only refreshing on reconnect (#429 part A). Debounce so a burst
        // (e.g. a bulk edit on the device) coalesces into one re-sync rather
        // than repeatedly clearing and repopulating the channel list.
        _channelsChangedDebounce?.cancel();
        _channelsChangedDebounce = Timer(
          const Duration(milliseconds: 400),
          () => unawaited(getChannels(force: true)),
        );
        break;
      case respCodeCliReply:
        final reply = parseCliReply(frame);
        if (reply != null) {
          for (final l in List.of(_cliReplyListeners)) {
            l(reply);
          }
        }
        break;
      case respCodeChannelInfo:
        _handleChannelInfo(frame);
        break;
      case respCodeAutoAddConfig:
        _handleAutoAddConfig(frame);
        _checkManualAddContacts();
        break;
      case respCodeBattAndStorage:
        _handleBatteryAndStorage(frame);
        break;
      case respCodeStats:
        _handleStatsFrame(frame);
        break;
      case respCodeCustomVars:
        _handleCustomVars(frame);
        break;
      // RESP_CODE_ERR is a defined firmware response (code 1), not an unknown frame.
      case respCodeErr:
        _handleErrorFrame(frame);
        break;
      default:
        debugPrint('Unknown frame code: $code');
    }
  }

  /// Whether a RESP_CODE_ERR should skip the in-flight channel slot. The
  /// firmware answers ERR for an empty/invalid channel index; without this the
  /// sync waits out its 2s timeout + 3 retries on every empty slot, so a device
  /// with few populated channels out of a large capacity takes minutes to sync.
  /// A pending generic-ack command (a SET / channel-text send) is order-
  /// correlated to the ERR first, so only advance when none is waiting. (#82)
  static bool shouldAdvanceChannelSyncOnError({
    required bool isSyncingChannels,
    required bool channelSyncInFlight,
    required bool hasPendingGenericAck,
  }) => isSyncingChannels && channelSyncInFlight && !hasPendingGenericAck;

  void _handleErrorFrame(Uint8List frame) {
    // An identity import is refused with a generic ERR (illegal argument for a
    // malformed key), so it claims the frame first. (#578)
    if (_completeIdentityImport(IdentityTransfer.rejected)) return;
    final caplogWasAwaitingStart = _caplogAwaitingStart;
    // A caplog download awaiting its START frame: the firmware answers the
    // generic RESP_CODE_ERR when another stream (block-list / contacts /
    // observer config) is already in flight. Fail the download fast with a
    // typed error instead of waiting out the timeout. Falling through to the
    // normal handling below is harmless, it no-ops unless a channel sync is
    // active. (#430)
    if (_caplogAwaitingStart) {
      _caplogAwaitingStart = false;
      final download = _caplogCompleter;
      if (download != null && !download.isCompleted) {
        download.completeError(const CaplogBusyException());
      }
    }
    // Control ops (enable / disable / erase / status) are likewise rejected with
    // RESP_CODE_ERR while a stream is in flight; fail their pending completers
    // fast rather than hanging until the 5s timeout. A status poll swallows the
    // error and retries, so this is safe even for an unrelated ERR. (#430)
    final ack = _caplogAckCompleter;
    if (ack != null && !ack.isCompleted) {
      ack.completeError(const CaplogBusyException());
    }
    final status = _caplogStatusCompleter;
    if (status != null && !status.isCompleted) {
      status.completeError(const CaplogBusyException());
    }
    final errCode = frame.length > 1 ? frame[1] : -1;
    _appDebugLogService?.warn(
      'Firmware responded with error code: $errCode',
      tag: 'Protocol',
    );

    final keyCheck = _pendingKeyCheck;
    if (keyCheck != null &&
        !caplogWasAwaitingStart &&
        _notFoundIsForKeyCheck(errCode, keyCheck)) {
      _finishKeyCheck(keyCheck, ContactKeyCheckResult.notFound);
      return;
    }

    // An in-flight channel GET that draws an ERR means that slot is empty,
    // advance to the next index the instant the ERR lands instead of waiting
    // out the timeout + retry budget (mirrors the CHANNEL_INFO success path
    // minus adding a channel). This is the whole sync-slowness fix (#82).
    if (shouldAdvanceChannelSyncOnError(
      isSyncingChannels: _isSyncingChannels,
      channelSyncInFlight: _channelSyncInFlight,
      hasPendingGenericAck: _pendingGenericAckQueue.isNotEmpty,
    )) {
      _channelSyncTimeout?.cancel();
      _channelSyncInFlight = false;
      _channelSyncRetries = 0;
      _nextChannelIndexToRequest++;
      unawaited(_requestNextChannel());
      return;
    }

    // A contact request the radio refused before streaming (e.g. BAD_STATE
    // while another stream runs). Only claimed when nothing else could own
    // the ERR. The saved list is untouched; the request just ends. (#672)
    if (_contactRequestInFlight &&
        !_contactStreamStarted &&
        !caplogWasAwaitingStart &&
        _pendingGenericAckQueue.isEmpty) {
      _endContactRequest();
      _hasLoadedContacts = true;
      _appDebugLogService?.error(
        'Radio refused the contact request (error $errCode); saved contacts '
        'kept',
        tag: 'ContactSync',
      );
      notifyListeners();
      _runQueuedContactRequest();
      return;
    }

    if (_pendingGenericAckQueue.isEmpty) {
      // A DM the radio refused (for example NOT_FOUND for a contact it does
      // not hold) answers with this ERR instead of RESP_CODE_SENT. Fail it now
      // with the reason rather than after the 8 s timer. Only claimed when no
      // stream that also draws ERRs is running. (#1028)
      if (!_contactRequestInFlight &&
          !_isSyncingChannels &&
          !_channelSyncInFlight &&
          !caplogWasAwaitingStart) {
        _retryService?.failAwaitingSendOnRadioError(errCode);
      }
      return;
    }

    final failedAck = _pendingGenericAckQueue.removeAt(0);
    failedAck.answer(errCode);
    if (failedAck.commandCode != cmdSendChannelTxtMsg ||
        failedAck.channelSendQueueId == null) {
      return;
    }
    _pendingChannelSentQueue.remove(failedAck.channelSendQueueId);
  }

  void _handlePathUpdated(Uint8List frame) {
    // Frame format: [0]=code, [1-32]=pub_key
    if (frame.length >= 33 && _pathHistoryService != null) {
      final pubKey = Uint8List.fromList(frame.sublist(1, 33));
      final contact = _contacts.cast<Contact?>().firstWhere(
        (c) => c != null && listEquals(c.publicKey, pubKey),
        orElse: () => null,
      );

      if (contact != null) {
        _pathHistoryService!.handlePathUpdated(contact);
        // Refresh just this specific contact instead of all contacts.
        getContactByKey(pubKey);
      }
    }
  }

  void _handleSelfInfo(Uint8List frame) {
    // SELF_INFO format:
    // [0] = RESP_CODE_SELF_INFO
    // [1] = ADV_TYPE
    // [2] = tx_power_dbm
    // [3] = MAX_LORA_TX_POWER
    // [4-35] = pub_key (32 bytes)
    // [36-39] = lat (int32 LE)
    // [40-43] = lon (int32 LE)
    // [44] = multi_acks
    // [45] = advert_loc_policy
    // [46] = telemetry modes
    // [47] = manual_add_contacts
    // [48-51] = freq (uint32 LE, in Hz)
    // [52-55] = bw (uint32 LE, in Hz)
    // [56] = sf
    // [57] = cr
    // [58+] = node_name
    final wasAwaitingSelfInfo = _awaitingSelfInfo;
    final reader = BufferReader(frame);
    try {
      reader.skipBytes(2);
      _currentTxPower = reader.readInt8();
      _maxTxPower = reader.readInt8();
      _selfPublicKey = reader.readBytes(pubKeySize);
      _applySelfKeyToBlockService();
      _selfLatitude = reader.readInt32LE() / 1000000.0;
      _selfLongitude = reader.readInt32LE() / 1000000.0;
      _multiAcks = reader.readByte();
      _advertLocPolicy = reader.readByte();
      final telemetryFlag = reader.readByte();
      _telemetryModeBase = telemetryFlag & 0x03;
      _telemetryModeEnv = telemetryFlag >> 2 & 0x03;
      _telemetryModeLoc = telemetryFlag >> 4 & 0x03;

      _manualAddContactsRaw = reader.readByte();
      // Firmware treats bit 0 as "manual add", so auto-add is on when it is
      // clear (`isAutoAddEnabled()` in MyMesh.cpp). This flag therefore means
      // "device is in auto-add mode", despite its name, and drives the one-shot
      // default-applying pass in _checkManualAddContacts.
      _manualAddContacts = _manualAddContactsRaw & 0x01 == 0x00;

      _currentFreqHz = reader.readUInt32LE();
      _currentBwHz = reader.readUInt32LE();
      _currentSf = reader.readByte();
      _currentCr = reader.readByte();

      _selfName = reader.readCString();
    } catch (e) {
      _appDebugLogService?.error(
        'Error parsing SELF_INFO frame: $e',
        tag: 'Connector',
      );
    }
    // The name is the other input to the channel composer's byte budget, and
    // it only lands here, well after the first MTU event. Re-log so the entry
    // reflects the real name length rather than the null-name worst case
    // (#793).
    _logComposerBudget('self-info');

    final selfName = _selfName?.trim();
    if (_activeTransport == MeshCoreTransportType.usb &&
        selfName != null &&
        selfName.isNotEmpty) {
      _usbManager.updateConnectedLabel(selfName);
    }

    // GPS poll responses arrive as RESP_CODE_SELF_INFO but are not the real
    // handshake, only update location and notify, skip store reloads and
    // contact sync which would clear and re-fetch contacts every minute.
    if (!wasAwaitingSelfInfo) {
      notifyListeners();
      return;
    }

    _appDebugLogService?.info(
      'App ${appLogger.appVersion} connected to radio '
      '${AppSettingsService.radioScopePrefix(selfPublicKeyHex)} '
      '"${_selfName ?? ''}"',
      tag: 'Connector',
    );
    _rememberLastConnection();

    //set all the stores' public key so they can load the correct data
    _channelMessageStore.setPublicKeyHex = selfPublicKeyHex;
    // Key channel history by the channel's PSK identity (not its reusable slot
    // index) so reusing a slot can't surface a previous occupant's messages. (#194)
    _channelMessageStore.channelPskResolver = (index) =>
        _findChannelByIndex(index)?.pskHex;
    _messageStore.setPublicKeyHex = selfPublicKeyHex;
    _channelOrderStore.setPublicKeyHex = selfPublicKeyHex;
    _channelSettingsStore.setPublicKeyHex = selfPublicKeyHex;
    // Key Cyr2Lat by the channel's PSK identity so a sync reshuffle can't carry
    // the setting to the wrong channel. (#1257)
    _channelSettingsStore.channelPskResolver = (index) =>
        _findChannelByIndex(index)?.pskHex;
    _channelRegionScopeStore.setPublicKeyHex = selfPublicKeyHex;
    // Key region scope by the channel's PSK identity (not its reusable slot
    // index) so a sync reshuffle can't move a scope to the wrong channel. (#1256)
    _channelRegionScopeStore.channelPskResolver = (index) =>
        _findChannelByIndex(index)?.pskHex;
    _contactSettingsStore.setPublicKeyHex = selfPublicKeyHex;
    _contactStore.setPublicKeyHex = selfPublicKeyHex;
    _channelStore.setPublicKeyHex = selfPublicKeyHex;
    _unreadStore.setPublicKeyHex = selfPublicKeyHex;
    _introRequestAnnouncedStore.setPublicKeyHex = selfPublicKeyHex;
    // Dropped the instant the key changes, not when the read comes back: a
    // manual disconnect leaves the previous radio's keys in memory, and
    // inheriting them would silence a genuine request on this radio (#853).
    _introRequestsAnnounced.clear();
    // Then merged with what this radio already announced, so a sender is not
    // announced twice (#1410). Merged rather than assigned: a sweep that
    // arrives while this read is in flight keeps its announcement instead of
    // being wiped and re-alerted on the next reconnect.
    unawaited(
      _introRequestAnnouncedStore.load().then(_introRequestsAnnounced.addAll),
    );
    // Closed threads are this radio's too: the same contact can be closed on
    // one radio and listed on another (#1425). Cleared before the read for the
    // reason above, then merged so a close made while it is in flight stands.
    _closedThreadStore.setPublicKeyHex = selfPublicKeyHex;
    _closedThreadWrites = _readClosedThreads();
    // Discovered contacts are what THIS radio heard; scope them per radio so
    // they don't bleed across radios on one host (#754). The startup load that
    // follows clears and reloads the in-memory list from this radio's key.
    _discoveryContactStore.setPublicKeyHex = selfPublicKeyHex;
    // Path history and delivery observations, same reasoning (#854, #856): a
    // route or an ACK timing is what THIS radio measured. Unset, both load
    // nothing and never write, so a read before this point cannot serve
    // another radio's data.
    storageService?.setPublicKeyHex = selfPublicKeyHex;

    // Now that we have self info, we can load all the persisted data for this
    // node. Each step is timed: this sequence has stalled the UI isolate for
    // ~40s on a large store, and the timings say which step is responsible.
    unawaited(_timedStartupLoad());

    _awaitingSelfInfo = false;
    _selfInfoRetryTimer?.cancel();
    _selfInfoRetryTimer = null;
    notifyListeners();

    // Start the serialized initial sync pipeline after SELF_INFO.
    _maybeStartInitialChannelSync();
  }

  Future<void> _timedStartupLoad() async {
    Future<void> step(String name, Future<void> Function() body) async {
      final sw = Stopwatch()..start();
      await body();
      sw.stop();
      appLogger.info(
        'startup-load $name took ${sw.elapsedMilliseconds}ms',
        tag: 'Perf',
      );
    }

    await step('channelOrder', () async => _loadChannelOrder());
    await step('contactCache', loadContactCache);
    await step('channelSettings', () => loadChannelSettings());
    await step('cachedChannels', loadCachedChannels);
    await step('channelMessages', () => loadAllChannelMessages());
    await step('unreadState', loadUnreadState);
    await step('discoveredContacts', _loadDiscoveredContactCache);

    // One-time cleanup of the pre-#854/#856 untagged keys, after the loads so
    // it never delays first paint. Both are no-ops once done, so this is safe
    // to run on every connect, and both chunk or are small enough not to
    // block: the path-history purge measured 12.7 s of total work on the
    // owner's 2,092 keys and yields every 20 removals (plan decision 1).
    await step('purgeLegacyStorage', () async {
      final removed = await storageService?.purgeLegacyPathHistory() ?? 0;
      final hadObs =
          await storageService?.purgeLegacyDeliveryObservations() ?? false;
      if (removed > 0 || hadObs) {
        appLogger.info(
          'Legacy storage purge: $removed path-history keys, '
          '${hadObs ? "the" : "no"} global observation list (#854, #856)',
          tag: 'Storage',
        );
      }
    });
  }

  /// Extract the additive `offband_caps` byte from a device-info reply.
  ///
  /// Offset verified against firmware MyMesh.cpp: the reply tail is three
  /// consecutive `out_frame[i++]` writes, client_repeat (byte 80, v9+),
  /// path_hash_mode (byte 81, v10+), offband_caps (byte 82, v14+). Bytes 80/81
  /// are shipping/working (path-hash feature), so byte 82 is the adjacent next
  /// byte by construction. Pre-v14 firmware sends a shorter frame -> null.
  /// Bounds-checked: a truncated or hostile short frame never indexes OOB.
  static int? parseOffbandCaps(Uint8List frame) =>
      frame.length >= 83 ? frame[82] : null;

  /// FEM LNA state byte, appended immediately after the caps byte in device-info
  /// v16+ (firmware #298). Appended **unconditionally**, including on
  /// non-capable boards, where it reads 0, so the byte's presence indicates
  /// firmware version, not capability. The capability BIT is what decides
  /// whether to render the control. Null on v15 and older (shorter frame).
  static bool? parseFemLnaState(Uint8List frame) =>
      frame.length >= 84 ? frame[83] != femLnaBypass : null;

  /// Second `offband_caps` byte, at frame offset **84** (firmware #508).
  ///
  /// Deliberately NOT adjacent to byte 1 at offset 82: offset 83 is already the
  /// FEM LNA state byte, and every field here is read at a FIXED ABSOLUTE
  /// offset, so inserting byte 2 next to byte 1 would shift the FEM state and
  /// make shipped clients misread a bitmask as the LNA toggle. Firmware appends
  /// byte 2 at the end of the frame for exactly that reason
  /// (`OffbandConfigProtocol.h`, firmware PR #515).
  ///
  /// Null on any firmware predating #508, which sends a shorter frame. Null
  /// means "no byte-2 capabilities", never an error. Bounds-checked like its
  /// siblings, so a truncated or hostile short frame never indexes OOB.
  static int? parseOffbandCaps2(Uint8List frame) =>
      frame.length >= 85 ? frame[84] : null;

  // There is NO caps byte 3, and there will not be one. A third capability
  // byte would have to be appended to upstream's device-info frame, which
  // contract §2 forbids permanently: three features each computed offset 87 as
  // "the next free byte" and each was right in isolation. Capabilities past
  // caps2 `0x80` are TAGS in the `0xC5` `0x1C` advert, which cannot run out.
  // (#1096; the removed reader was `parseOffbandCaps3` at offset 87.)

  /// The configured BLE pairing pin, bytes 4..7 LE of device info's 8-byte
  /// header, written unconditionally by the companion firmware right after
  /// max contacts/channels (MyMesh.cpp, CMD_DEVICE_QUERY). Null only on a
  /// frame too short to carry it. (#1100)
  static int? parseDevicePin(Uint8List frame) => frame.length >= 8
      ? frame[4] | (frame[5] << 8) | (frame[6] << 16) | (frame[7] << 24)
      : null;

  /// LED (byte 85) and display mode (byte 86), appended unconditionally on
  /// v21+ (firmware #542). Each is null when the frame stops short of it. Like
  /// the FEM byte, presence says nothing about capability:
  /// [supportsDisplayControl] and [supportsLedControl] do.
  ///
  /// Bytes 82 to 86 keep working and are explicitly untouched by the advert
  /// contract (§7). Nothing here reads 87, and nothing may: rotation is read
  /// over `0x1A`/`0x1B` and advertised by `TAG_DISPLAY_ROTATION`.
  static ({bool? ledOn, DisplayMode? mode}) parseIndicatorBytes(
    Uint8List frame,
  ) => (
    ledOn: frame.length >= 86 ? frame[85] != 0 : null,
    mode: frame.length >= 87 ? DisplayMode.fromCode(frame[86]) : null,
  );

  void _handleDeviceInfo(Uint8List frame) {
    if (frame.length < 4) return;
    if (_shouldGateInitialChannelSync) {
      _hasReceivedDeviceInfo = true;
    }
    _slotCountKnown = true;
    _firmwareVerCode = frame[1];

    // Readable build date / model / firmware version, NUL-terminated strings
    // after the 8-byte header, before the binary config block. (#134)
    final infoStrings = parseDeviceInfoStrings(frame);
    final info = deviceInfoFields(infoStrings);
    _firmwareVersion = info.version;
    _deviceModel = info.model;
    _appDebugLogService?.info(
      'Device info: ${infoStrings.isEmpty ? '(no strings)' : infoStrings.join(' · ')}'
      ' (frameLen=${frame.length})',
      tag: 'Device',
    );

    // Parse client_repeat from firmware v9+ (byte 80)
    if (frame.length >= 81) {
      _clientRepeat = frame[80] != 0;
    }
    // Path hash mode v10+ (byte 81): width = mode + 1 byte(s) per hop
    final priorPathHashByteWidth = _pathHashByteWidth;
    if (frame.length >= 82) {
      final mode = (frame[81] & 0xFF).clamp(0, 2);
      _pathHashByteWidth = mode + 1;
    } else {
      _pathHashByteWidth = 1;
    }
    // A short frame silently downgrades a known-good width to 1 (#240). Log the
    // frame length and the before/after width so any capture shows whether that
    // happened, without needing the device. (#298)
    final widthChanged = _pathHashByteWidth != priorPathHashByteWidth;
    final widthNote =
        'Path hash width: $priorPathHashByteWidth -> $_pathHashByteWidth '
        '(device-info frame len=${frame.length}'
        '${frame.length < 82 ? ', SHORT: no byte 81, forced to 1' : ''})';
    if (widthChanged) {
      _appDebugLogService?.warn(widthNote, tag: 'Device');
    } else {
      _appDebugLogService?.info(widthNote, tag: 'Device');
    }
    // Population first (#875/#876): stock 1.18 moved FIRMWARE_VER_CODE into
    // the fork's spent range, so the caps bytes are only read once the
    // classifier corroborates the fork layout. On a conflict every Offband
    // field stays null -the same signals the fork absence always sent.
    _classification = classifyDevicePopulation(
      deviceInfo: frame,
      firmwareVersion: info.version,
    );
    if (_classification!.conflict) {
      _appDebugLogService?.warn(
        'Population conflict, Offband surfaces disabled: '
        '${_classification!.evidence}',
        tag: 'Device',
      );
    }
    if (_classification!.allowsOffbandFrames) {
      // Offband config capability v14+ (byte 82). Extracted + bounds-checked
      // in a testable helper; offset verified against firmware (see
      // parseOffbandCaps).
      _offbandCaps = parseOffbandCaps(frame);
      // FEM LNA state rides one byte past the caps byte on v16+ (#304).
      // Primary read on connect, a 0xC3 GET is only the fallback.
      _femLnaEnabled = parseFemLnaState(frame);
      // Second caps byte rides at offset 84, past the FEM state byte (#480).
      _offbandCaps2 = parseOffbandCaps2(frame);
      // LED (85) and display mode (86) ride past caps2 (#523). Bytes 82 to 86
      // keep working; offset 87 is where three features collided and is read
      // by nothing. Capabilities beyond caps2 live in the 0x1C advert (#1096).
      final indicators = parseIndicatorBytes(frame);
      _ledEnabled = indicators.ledOn;
      _displayMode = indicators.mode;
    } else {
      _offbandCaps = null;
      _femLnaEnabled = null;
      _offbandCaps2 = null;
      _ledEnabled = null;
      _displayMode = null;
      _displayRotation = null;
    }
    // Capability-gated features are invisible when a bit is clear, which looks
    // identical to a bug. Log the raw inputs so "the toggle didn't appear" can
    // be told apart from "this radio says it can't". (#304)
    _appDebugLogService?.info(
      'Offband caps=0x${(_offbandCaps ?? 0).toRadixString(16).padLeft(2, '0')} '
      'caps2=${_offbandCaps2 == null ? 'absent' : '0x${_offbandCaps2!.toRadixString(16).padLeft(2, '0')}'} '
      'verCode=${_firmwareVerCode ?? 0} frameLen=${frame.length} '
      'femLnaByte=${_femLnaEnabled == null ? 'absent' : (_femLnaEnabled! ? '1' : '0')} '
      'femCapable=$supportsOffbandFemLna blockCapable=$supportsOffbandBlock',
      tag: 'Device',
    );
    // Byte-2 caps just landed. Drop the PREVIOUS radio's device-UI values,
    // then pull this one's, so a scope changed by triple-pressing the device is
    // re-read and one radio's configuration is never shown as another's.
    // (#474/#475)
    _clearDeviceUiState();
    _reconcileDeviceUi();
    // Caps just landed; (re)evaluate GPS polling in case a `gps=1` custom-var
    // frame arrived before this device-info reply set support. (#144)
    _reconcileGpsPolling();
    // Caps landed, if the radio speaks block, pull its list and union-reconcile.
    _reconcileFirmwareBlock();

    // BLE pairing pin, bytes 4..7 of the header (#1100).
    _deviceBlePin = parseDevicePin(frame) ?? _deviceBlePin;

    // Firmware reports MAX_CONTACTS / 2 for v3+ device info.
    final reportedContacts = frame[2];
    final reportedChannels = frame[3];
    final nextMaxContacts = reportedContacts > 0
        ? reportedContacts * 2
        : _maxContacts;
    final nextMaxChannels = reportedChannels > 0
        ? reportedChannels
        : _maxChannels;
    final previousMaxChannels = _maxChannels;
    if (nextMaxContacts != _maxContacts || nextMaxChannels != _maxChannels) {
      _maxContacts = nextMaxContacts;
      _maxChannels = nextMaxChannels;
      if (nextMaxChannels > previousMaxChannels) {
        unawaited(loadChannelSettings(maxChannels: nextMaxChannels));
        unawaited(loadAllChannelMessages(maxChannels: nextMaxChannels));
        if (isConnected &&
            _selfPublicKey != null &&
            !_pendingInitialChannelSync) {
          unawaited(getChannels(maxChannels: nextMaxChannels));
        }
      }
    }
    notifyListeners();
    if (_shouldGateInitialChannelSync) {
      _maybeStartInitialChannelSync();
    }
  }

  void _maybeStartInitialChannelSync() {
    if (!_pendingInitialChannelSync || !isConnected) {
      return;
    }
    if (_selfPublicKey == null ||
        (_shouldGateInitialChannelSync && !_hasReceivedDeviceInfo)) {
      return;
    }

    _pendingInitialChannelSync = false;
    unawaited(getChannels(maxChannels: _maxChannels, force: true));
  }

  void _handleNoMoreMessages() {
    _logQueueSync('radio: no more messages, drain complete');
    _queueSyncTimeout?.cancel();
    _isSyncingQueuedMessages = false;
    _queuedMessageSyncInFlight = false;
    _queueSyncRetries = 0; // Reset retry counter on successful completion
    notifyListeners();
    _continueAfterQueuedMessageSync();
  }

  bool _shouldDeferQueuedContactMessage(Uint8List frame) {
    if (!_deferQueuedContactMessagesUntilContacts ||
        !_isSyncingQueuedMessages) {
      return false;
    }
    if (frame.isEmpty) return false;
    return frame[0] == respCodeContactMsgRecv ||
        frame[0] == respCodeContactMsgRecvV3;
  }

  void _continueAfterQueuedMessageSync() {
    if (!_deferQueuedContactMessagesUntilContacts) return;
    if (_pendingInitialContactsSync && isConnected) {
      _pendingInitialContactsSync = false;
      unawaited(getContacts());
      return;
    }
    unawaited(_processDeferredQueuedContactMessages());
  }

  Future<void> _processDeferredQueuedContactMessages() async {
    if (!_deferQueuedContactMessagesUntilContacts ||
        _isProcessingDeferredQueuedContactMessages) {
      return;
    }
    if (_deferredQueuedContactMessageFrames.isEmpty) {
      _deferQueuedContactMessagesUntilContacts = false;
      notifyListeners();
      if (_pendingQueueSync && isConnected) {
        _logQueueSync('post-deferred-contacts: firing parked queue drain');
        _pendingQueueSync = false;
        unawaited(syncQueuedMessages(force: true));
      }
      return;
    }

    _isProcessingDeferredQueuedContactMessages = true;
    notifyListeners();
    try {
      // Replay direct/room queued messages only after contacts are loaded, so
      // sender prefixes can be resolved against the current contact list.
      while (_deferredQueuedContactMessageFrames.isNotEmpty) {
        final frame = _deferredQueuedContactMessageFrames.removeAt(0);
        await _handleIncomingMessage(frame);
      }
    } finally {
      _deferQueuedContactMessagesUntilContacts = false;
      _isProcessingDeferredQueuedContactMessages = false;
      notifyListeners();
    }

    if (_pendingQueueSync && isConnected) {
      _pendingQueueSync = false;
      unawaited(syncQueuedMessages(force: true));
    }
  }

  void _handleQueuedMessageReceived() {
    if (!_isSyncingQueuedMessages) return;
    _logQueueSync('message received, asking for next');
    _queueSyncTimeout?.cancel(); // Cancel timeout - message arrived
    _queuedMessageSyncInFlight = false;
    _queueSyncRetries = 0; // Reset retry counter on successful message
    notifyListeners();
    unawaited(_requestNextQueuedMessage());
  }

  void _handleStatsFrame(Uint8List frame) {
    final stats = CompanionRadioStats.tryParse(frame);
    if (stats == null) return;
    final total = stats.txAirSecs + stats.rxAirSecs;
    if (total > _prevTotalAirSecs) {
      (_airtimeBumpStopwatch ??= Stopwatch()).reset();
      _airtimeBumpStopwatch!.start();
    }
    _prevTotalAirSecs = total;
    _latestRadioStats = stats;
    radioStatsNotifier.value = stats;
  }

  void _handleBatteryAndStorage(Uint8List frame) {
    // Frame format from C++:
    // [0] = RESP_CODE_BATT_AND_STORAGE
    // [1-2] = battery_mv (uint16 LE)
    // [3-6] = storage_used_kb (uint32 LE)
    // [7-10] = storage_total_kb (uint32 LE)
    try {
      final reader = BufferReader(frame);
      reader.skipBytes(1);
      _batteryMillivolts = reader.readUInt16LE();
      _storageUsedKb = reader.readUInt32LE();
      _storageTotalKb = reader.readUInt32LE();
      final volts = (_batteryMillivolts! / 1000.0).toStringAsFixed(2);
      _appDebugLogService?.info(
        'Pulled battery: $volts V ($_batteryMillivolts mV)',
        tag: 'Battery',
      );
      notifyListeners();
    } catch (e) {
      _appDebugLogService?.error(
        'Error parsing battery and storage frame: $e',
        tag: 'Connector',
      );
    }
  }

  void _checkManualAddContacts() async {
    // If manual add contacts is enabled, set auto add config and other params.
    // and disable it after
    if (_manualAddContacts) {
      await sendFrame(
        buildSetAutoAddConfigFrame(
          autoAddChat: true,
          autoAddRepeater: true,
          autoAddRoomServer: true,
          autoAddSensor: true,
          overwriteOldest: _overwriteOldest,
        ),
      );
      await sendFrame(
        buildSetOtherParamsFrame(
          (_telemetryModeEnv << 4) |
              (_telemetryModeLoc << 2) |
              (_telemetryModeBase),
          _advertLocPolicy,
          _multiAcks,
        ),
      );
      _manualAddContacts = false;
    }
  }

  /// Estimate single-packet airtime in ms from radio settings, or a fallback.
  int _estimateAirtimeMs(int messageBytes) {
    if (_currentFreqHz != null &&
        _currentBwHz != null &&
        _currentSf != null &&
        _currentCr != null) {
      final cr = _currentCr! <= 4 ? _currentCr! : _currentCr! - 4;
      return calculateLoRaAirtime(
        payloadBytes: messageBytes,
        spreadingFactor: _currentSf!,
        bandwidthHz: _currentBwHz!,
        codingRate: cr,
        lowDataRateOptimize: _currentSf! >= 11,
      );
    }
    return 50; // fallback: ~SF7/BW125 for 100 bytes
  }

  /// Physics-based worst-case timeout (ceiling).
  int _physicsMaxTimeout(int pathLength, int airtime) {
    if (pathLength < 0) {
      // Match firmware: SEND_TIMEOUT_BASE_MILLIS + (FLOOD_SEND_TIMEOUT_FACTOR * airtime)
      return 500 + (16 * airtime);
    } else {
      return 500 + ((airtime * 6 + 250) * (pathLength + 1));
    }
  }

  int _physicsMinTimeout(int pathLength, int airtime) {
    if (pathLength < 0) {
      // Same as max for flood, firmware uses a single formula
      return 500 + (16 * airtime);
    } else {
      return airtime * (pathLength + 1);
    }
  }

  /// Calculate timeout for a message based on radio settings and path length.
  /// Returns timeout in milliseconds, considering number of hops.
  ///
  /// This is the airtime formula and nothing more. The measured floor on a DM's
  /// ACK window lives in [MessageRetryService.minAckWindowMs] rather than here,
  /// because this method also feeds [calculateCliTimeout], and a floor applied
  /// here added 11.5 s to every repeater CLI command: a surface with its own
  /// issue, its own budget arithmetic and its own tests (#530/#533). (#316)
  int calculateTimeout({
    required int pathLength,
    int messageBytes = 100,
    String? contactKey,
  }) {
    final airtime = _estimateAirtimeMs(messageBytes);
    final physicsMin = _physicsMinTimeout(pathLength, airtime);
    final physicsMax = _physicsMaxTimeout(pathLength, airtime);

    // Try ML-based prediction
    final secSinceRx = DateTime.now().difference(_lastRxTime).inSeconds;
    final mlTimeout = _timeoutPredictionService?.predictTimeout(
      contactKey: contactKey,
      pathLength: pathLength,
      messageBytes: messageBytes,
      secondsSinceLastRx: secSinceRx,
    );
    if (mlTimeout != null) {
      // Flood is a single firmware value, not a range: _physicsMinTimeout and
      // _physicsMaxTimeout both return `500 + (16 * airtime)` for
      // pathLength < 0, mirroring the firmware's calcFloodTimeoutMillisFor.
      // A clamp between two equal bounds cannot preserve a prediction, so the
      // model has never influenced a flood timeout in either direction.
      //
      // Previously written as an early return guarded by `mlTimeout <
      // physicsMin`, above the comment "Flood: trust ML, only enforce firmware
      // formula as floor". That described behaviour the code did not have, and
      // read as though the model were consulted here. Stating the constraint
      // is honest; the branch was not. Behaviour is unchanged (#533).
      //
      // Whether flood *should* trust a prediction is unanswered and is not
      // decided here. Every round trip measured to date was 0-hop direct, so
      // there is no flood data to decide it from.
      if (pathLength < 0) return physicsMax;
      return mlTimeout.clamp(physicsMin, physicsMax);
    }

    // No ML data, use firmware formula
    return physicsMax;
  }

  /// Worst case the app allows *itself* to take fetching one message once the
  /// radio already holds it: every `CMD_SYNC_NEXT_MESSAGE` attempt plus its
  /// retries. Replies are pull-based, so this sits inside every CLI round trip.
  ///
  /// Derived from the retrieval constants rather than restated, so a command
  /// timeout built on it cannot drift below the layer it depends on (#530).
  int get messageRetrievalBudgetMs =>
      _queueSyncTimeoutMs * (_maxQueueSyncRetries + 1);

  /// Timeout for a repeater CLI command.
  ///
  /// [calculateTimeout] models **one-way delivery**: it mirrors the firmware's
  /// `calcDirectTimeoutMillisFor`, whose job is to estimate when an outbound
  /// packet should have been acknowledged. A CLI command is not that. It is a
  /// request, an execution, and a reply, and the budget has to name all of it:
  ///
  /// 1. the outbound leg, which is what [calculateTimeout] is actually for;
  /// 2. [cliReplyDelayMs], the fixed hold the repeater applies before it even
  ///    queues the reply;
  /// 3. the reply's own transmission, a second packet the ACK formula never
  ///    modelled;
  /// 4. [messageRetrievalBudgetMs], because the reply is not pushed to us. The
  ///    radio raises `MSG_WAITING` and we must ask for it.
  ///
  /// The tail is transmit scheduling, not command execution, and neither end
  /// exposes it. Measured round trips to one repeater ranged from 1.65 s to
  /// 20.33 s, and the *same* verb returned in both 2.31 s and 20.33 s. On the
  /// 20.33 s case the repeater stamped its reply about 5 s in and the packet
  /// did not reach us for another ~15 s, so the time went into queueing on
  /// both radios, not into running the command: `wifi on N` only sets a
  /// deadline and returns immediately (firmware `CommonCLI.cpp` "wifi on").
  /// Nothing here is a per-verb constant that could be tabulated, so the
  /// retrieval term is what absorbs it.
  ///
  /// The reply leg uses physics only. The predictor is trained on direct-message
  /// ACK latency, not on command round trips, so asking it about a reply leg
  /// would be extrapolation (#534, #535).
  int calculateCliTimeout({
    required int pathLength,
    int messageBytes = maxFrameSize,
    String? contactKey,
  }) {
    final outboundMs = calculateTimeout(
      pathLength: pathLength,
      messageBytes: messageBytes,
      contactKey: contactKey,
    );
    final replyLegMs = _physicsMaxTimeout(
      pathLength,
      _estimateAirtimeMs(messageBytes),
    );
    return outboundMs + cliReplyDelayMs + replyLegMs + messageRetrievalBudgetMs;
  }

  /// Coalesces notifications during a bulk contact pull.
  ///
  /// Outside a pull this notifies immediately, preserving live-update
  /// behaviour for adverts arriving one at a time.
  DateTime? _lastContactPullNotify;
  static const Duration _contactPullNotifyInterval = Duration(
    milliseconds: 250,
  );

  void _notifyContactPullThrottled() {
    if (!_isLoadingContacts) {
      notifyListeners();
      return;
    }
    final now = DateTime.now();
    final last = _lastContactPullNotify;
    if (last == null || now.difference(last) >= _contactPullNotifyInterval) {
      _lastContactPullNotify = now;
      notifyListeners();
    }
  }

  void _handleContact(Uint8List frame, {bool isContact = true}) {
    final contactTmp = Contact.fromFrame(frame);
    if (contactTmp != null) {
      if (isContact && _isLoadingContacts) {
        _contactSyncReceived++;
      }
      // Adverts heard mid-sync count as delivered too: the radio holds them,
      // so a complete sync must not drop them just because they arrived as a
      // push rather than in the contact stream.
      if (_isLoadingContacts) {
        _contactSyncDeliveredKeys.add(contactTmp.publicKeyHex);
        _contactRequestLastActivity = contactSyncClock();
      }
      // Any frame for a key proves the radio holds it now, so recovery must
      // not remove it even if an earlier check said "not found".
      if (_recoveryRadioKey != null) {
        _recoveryGone.remove(contactTmp.publicKeyHex);
        _recoveryDelivered.add(contactTmp.publicKeyHex);
      }
      if (listEquals(contactTmp.publicKey, _selfPublicKey)) {
        appLogger.info(
          'Ignoring contact with self public key: ${contactTmp.name}',
          tag: 'Connector',
        );
        notifyListeners();
        removeContact(contactTmp, reason: "contact has this radio's own key");
        return;
      }
      final contact = getFromDiscovered(contactTmp);
      _handleDiscovery(contact, frame, noNotify: true, addActive: true);

      if (contact.type == advTypeRepeater) {
        final removedCount = _contactUnreadCount[contact.publicKeyHex] ?? 0;
        _cachedContactsUnreadTotal = (_cachedContactsUnreadTotal - removedCount)
            .clamp(0, _cachedContactsUnreadTotal);
        _contactUnreadCount.remove(contact.publicKeyHex);
        _unreadStore.saveContactUnreadCount(
          Map<String, int>.from(_contactUnreadCount),
        );
      }
      // Check if this is a new contact
      final isNewContact = !_knownContactKeys.contains(contact.publicKeyHex);
      final existingIndex = _contacts.indexWhere(
        (c) => c.publicKeyHex == contact.publicKeyHex,
      );

      if (existingIndex >= 0) {
        final existing = _contacts[existingIndex];
        final mergedLastMessageAt =
            existing.lastMessageAt.isAfter(contact.lastMessageAt)
            ? existing.lastMessageAt
            : contact.lastMessageAt;

        appLogger.info(
          'Refreshing contact ${contact.name}: devicePath=${_pathDiag(contact.path, contact.pathLength, contact.pathHashWidth)}, existingOverride=${existing.pathOverride}',
          tag: 'Connector',
        );

        // Preserve user-selected path settings. The location is the radio's,
        // including "none": the radio record is the truth, not a position the
        // app kept from before (#1166).
        // `contact` is built from the device frame, which carries no custom
        // name, so copyWith from it drops the user's label. Reattach it. (#750)
        _contacts[existingIndex] = _withCustomName(
          contact.copyWith(
            lastMessageAt: mergedLastMessageAt,
            pathOverride: existing.pathOverride, // Preserve user's path choice
            pathOverrideBytes: existing.pathOverrideBytes,
          ),
        );

        appLogger.info(
          'After merge: pathOverride=${_contacts[existingIndex].pathOverride}, devicePath=${_pathDiag(_contacts[existingIndex].path, _contacts[existingIndex].pathLength, _contacts[existingIndex].pathHashWidth)}',
          tag: 'Connector',
        );
      } else if (isContact) {
        // The contact sync stream is radio truth; it is the only thing that
        // populates the persisted list.
        _contacts.add(_withCustomName(contact));
        appLogger.info(
          'Added new contact ${contact.name}: pathLen=${_pathDiag(contact.path, contact.pathLength, contact.pathHashWidth)}',
          tag: 'Connector',
        );
      } else {
        // #838: a live advert (NEW_ADVERT push) is NOT proof the radio stored
        // the node. The firmware fires it even for adverts it rejects (beyond
        // the auto-add hop limit, or when the contact table is full), and the
        // client applies neither limit, so promoting them here drifted a
        // long-lived session hundreds of contacts above radio truth. Keep it in
        // discovery (added above) and, when the radio's own policy would have
        // added it, nudge a reconcile so a genuinely-new contact still surfaces
        // without a manual sync.
        appLogger.info(
          "Discovered contact ${contact.name} (type ${contact.typeLabelRaw}) left in discovery; not a synced contact",
          tag: 'Connector',
        );
        if (_isAutoAddEligible(contact.type)) {
          _scheduleContactReconcile(contact.publicKeyHex);
        }
        notifyListeners();
        return;
      }
      _knownContactKeys.add(contact.publicKeyHex);
      // The radio delivered this key as a real contact, so the question the
      // nudge was asking has been answered. A later advert for it is an
      // ordinary refresh and may nudge again (#1399).
      _reconcileAskedKeys.remove(contact.publicKeyHex);
      _loadMessagesForContact(contact.publicKeyHex);

      // Add path to history if we have a valid path
      if (_pathHistoryService != null && contact.pathLength >= 0) {
        _pathHistoryService!.handlePathUpdated(contact);
      }

      // During a bulk pull this fired once per contact, and each notification
      // is a synchronous full-tree rebuild that itself walks the contact list.
      // Measured at ~19ms per contact, which never tripped a per-call slow
      // threshold but dominated total isolate time. The channel handler
      // already guards its notify with _isLoadingChannels; this is the same
      // guard, throttled rather than suppressed so the sync progress bar still
      // advances while the pull runs.
      _notifyContactPullThrottled();

      // Show notification for new contact (advertisement)
      if (isNewContact && _appSettingsService != null) {
        final settings = _appSettingsService!.settings;
        if (settings.notificationsEnabled &&
            settings.notifyOnNewAdvert &&
            !(_blockService?.isBlocked(contact.publicKeyHex) ?? false)) {
          _notificationService.showAdvertNotification(
            contactName: contact.name,
            contactType: contact.typeLabelRaw,
            contactId: contact.publicKeyHex,
          );
        }
      }

      if (!_isLoadingContacts) {
        unawaited(_persistContacts());
      }
    }
  }

  void _handleContactAdvert(Contact contact) {
    if (listEquals(contact.publicKey, _selfPublicKey)) {
      return;
    }

    // Learned name<->key from this advert: promote a matching name-only block.
    final blockService = _blockService;
    if (blockService != null) {
      unawaited(blockService.maybePromote(contact.name, contact.publicKeyHex));
    }

    if (contact.type == advTypeRepeater) {
      final removedCount = _contactUnreadCount[contact.publicKeyHex] ?? 0;
      _cachedContactsUnreadTotal = (_cachedContactsUnreadTotal - removedCount)
          .clamp(0, _cachedContactsUnreadTotal);
      _contactUnreadCount.remove(contact.publicKeyHex);
      _unreadStore.saveContactUnreadCount(
        Map<String, int>.from(_contactUnreadCount),
      );
    }
    // Check if this is a new contact
    final isNewContact = !_knownContactKeys.contains(contact.publicKeyHex);
    final existingIndex = _contacts.indexWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );

    if (existingIndex >= 0) {
      final existing = _contacts[existingIndex];
      final mergedLastMessageAt =
          existing.lastMessageAt.isAfter(contact.lastMessageAt)
          ? existing.lastMessageAt
          : contact.lastMessageAt;

      appLogger.info(
        'Refreshing contact ${contact.name}: devicePath=${contact.pathLength}, existingOverride=${existing.pathOverride}',
        tag: 'Connector',
      );

      // CRITICAL: Preserve user's path override when contact is refreshed from device
      // Built from the device frame, so reattach the user's label. (#750)
      _contacts[existingIndex] = _withCustomName(
        contact.copyWith(
          lastMessageAt: mergedLastMessageAt,
          pathOverride: existing.pathOverride, // Preserve user's path choice
          pathOverrideBytes: existing.pathOverrideBytes,
        ),
      );

      appLogger.info(
        'After merge: pathOverride=${_contacts[existingIndex].pathOverride}, devicePath=${_pathDiag(_contacts[existingIndex].path, _contacts[existingIndex].pathLength, _contacts[existingIndex].pathHashWidth)}',
        tag: 'Connector',
      );
    } else {
      _contacts.add(_withCustomName(contact));
      appLogger.info(
        'Added new contact ${contact.name}: pathLen=${contact.pathLength}',
        tag: 'Connector',
      );
    }
    _knownContactKeys.add(contact.publicKeyHex);
    _loadMessagesForContact(contact.publicKeyHex);

    // Add path to history if we have a valid path
    if (_pathHistoryService != null && contact.pathLength >= 0) {
      _pathHistoryService!.handlePathUpdated(contact);
    }

    notifyListeners();

    // Show notification for new contact (advertisement)
    if (isNewContact && _appSettingsService != null) {
      final settings = _appSettingsService!.settings;
      if (settings.notificationsEnabled &&
          settings.notifyOnNewAdvert &&
          !(_blockService?.isBlocked(contact.publicKeyHex) ?? false)) {
        _notificationService.showAdvertNotification(
          contactName: contact.name,
          contactType: contact.typeLabelRaw,
          contactId: contact.publicKeyHex,
        );
      }
    }

    if (!_isLoadingContacts) {
      unawaited(_persistContacts());
    }
  }

  Future<void> _persistContacts() async {
    try {
      await _contactStore.saveContacts(_contacts);
    } catch (e) {
      _appDebugLogService?.error(
        'Failed to persist contacts: $e',
        tag: 'ContactStore',
      );
    }
  }

  Future<void> _persistDiscoveredContacts() async {
    try {
      await _discoveryContactStore.saveContacts(_discoveredContacts);
    } catch (e) {
      _appDebugLogService?.error(
        'Failed to persist discovered contacts: $e',
        tag: 'ContactStore',
      );
    }
  }

  int _latestContactLastmod() {
    if (_contacts.isEmpty) return 0;
    var latest = 0;
    for (final contact in _contacts) {
      // prefer lastmod per spec, fallback to lastseen
      final source = contact.lastModified ?? contact.lastSeen;
      final seconds = source.millisecondsSinceEpoch ~/ 1000;
      if (seconds > latest) {
        latest = seconds;
      }
    }
    return latest;
  }

  bool _setContactLastMessageAt(int index, DateTime timestamp) {
    final contact = _contacts[index];
    if (contact.type != advTypeChat) return false;
    if (!timestamp.isAfter(contact.lastMessageAt)) return false;
    _contacts[index] = contact.copyWith(lastMessageAt: timestamp);
    return true;
  }

  void _updateContactLastMessageAt(
    String contactKeyHex,
    DateTime timestamp, {
    bool notify = false,
  }) {
    final index = _contacts.indexWhere((c) => c.publicKeyHex == contactKeyHex);
    if (index < 0) return;
    if (!_setContactLastMessageAt(index, timestamp)) return;
    unawaited(_persistContacts());
    if (notify) {
      notifyListeners();
    }
  }

  void _updateContactLastMessageAtByName(
    String senderName,
    DateTime timestamp, {
    Uint8List? pathBytes,
    bool notify = false,
  }) {
    final normalized = senderName.trim().toLowerCase();
    final hasName = normalized.isNotEmpty && normalized != 'unknown';
    var updated = false;
    var matchedByName = false;

    if (hasName) {
      for (var i = 0; i < _contacts.length; i++) {
        final contact = _contacts[i];
        if (contact.type != advTypeChat) continue;
        if (contact.name.trim().toLowerCase() == normalized) {
          matchedByName = true;
          updated = _setContactLastMessageAt(i, timestamp) || updated;
        }
      }
    }

    if (!matchedByName && pathBytes != null && pathBytes.isNotEmpty) {
      final matches = <int>[];
      for (var i = 0; i < _contacts.length; i++) {
        final contact = _contacts[i];
        if (contact.type != advTypeChat) continue;
        if (_pathMatchesContact(pathBytes, contact.publicKey)) {
          matches.add(i);
        }
      }
      if (matches.length == 1) {
        updated = _setContactLastMessageAt(matches.first, timestamp) || updated;
      }
    }

    if (updated) {
      unawaited(_persistContacts());
      if (notify) {
        notifyListeners();
      }
    }
  }

  bool _pathMatchesContact(Uint8List pathBytes, Uint8List publicKey) {
    final w = _pathHashByteWidth;
    if (pathBytes.isEmpty || publicKey.length < w) return false;
    for (int i = 0; i + w <= pathBytes.length; i += w) {
      final prefix = pathBytes.sublist(i, i + w);
      if (_matchesPrefix(publicKey, prefix)) {
        return true;
      }
    }
    return false;
  }

  /// Ingest RX log (#285): one line per received message recording local
  /// arrival vs the sender-claimed timestamp, so time anomalies (#280) are
  /// provable from the app debug log / rotating log files after the fact.
  void _logMessageRx({
    required String kind,
    required String sender,
    required DateTime claimed,
    required DateTime arrival,
    required int textBytes,
    Uint8List? pathBytes,
    String? channel,
  }) {
    final path = (pathBytes == null || pathBytes.isEmpty)
        ? 'none'
        : pathBytes
              .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
              .join(',');
    final line =
        '$kind RX${channel != null ? ' ch=$channel' : ''} sender=$sender '
        'len=$textBytes arrival=${arrival.toIso8601String()} '
        'claimed=${claimed.toIso8601String()} '
        'delta=${formatRxTimeDelta(arrival, claimed)} path=$path';
    // Direct service call (not appLogger): the file trail must not depend on
    // the in-app debug-log toggle, the service always writes to disk and the
    // toggle only gates the in-app ring buffer.
    if (isRxTimeAnomaly(arrival, claimed)) {
      _appDebugLogService?.warn('$line ** TIME ANOMALY **', tag: 'Ingest');
    } else {
      _appDebugLogService?.info(line, tag: 'Ingest', noNotify: true);
    }
  }

  /// How far apart two copies of the same words still count as one message.
  ///
  /// A sender whose ACKs do not make it back retries, and the attempts do not
  /// all carry the same timestamp, so the old check (identical to the
  /// millisecond) matched none of them: a thread at nine hops collected seven
  /// copies of one sentence (#1465).
  ///
  /// Two minutes, not ten. The reported case spanned 14:22 to 14:23, and our
  /// own retry train is five attempts against ACK windows the measurements in
  /// [MessageRetryService] put near twelve seconds, so a minute or so is the
  /// shape of the thing being caught. Every second beyond that is time in
  /// which a real "ok", sent twice in one exchange, would vanish with no
  /// badge, no notification and no trace.
  static const Duration _inboundDuplicateWindow = Duration(minutes: 2);

  /// How many messages back to look for that copy.
  ///
  /// A bound, not a window: the conversation is not reliably ordered by
  /// sender timestamp (a queued sync hands over older messages after newer
  /// ones, and radio clocks drift), so stopping at the first entry outside
  /// the window would walk off a late arrival sitting at the tail and miss
  /// the copy behind it. This also keeps a long thread from being rescanned
  /// end to end when a sender's clock is wrong by years.
  static const int _inboundDuplicateScanDepth = 50;

  /// Whether this inbound message is another copy of one already here.
  ///
  /// There is no message id on the wire, so the sender, the text and nearness
  /// in time are all there is to go on.
  bool _isDuplicateInbound(Message message) {
    final existing = _conversations[message.senderKeyHex];
    if (existing == null || existing.isEmpty) return false;
    final floor = math.max(0, existing.length - _inboundDuplicateScanDepth);
    for (var i = existing.length - 1; i >= floor; i--) {
      final recent = existing[i];
      // Stop at our own last message. Retries arrive in a run with nothing
      // of ours between them, while someone answering "no" to two different
      // questions has our questions in between: that is the line between a
      // copy and a word used twice, and it is sharper than any window.
      if (recent.isOutgoing) break;
      if (recent.text != message.text) continue;
      // A room server relays other people's posts under its own key, with the
      // real author in this field. Two members saying "agreed" through one
      // server are two messages, not one.
      if (!listEquals(
        recent.fourByteRoomContactKey,
        message.fourByteRoomContactKey,
      )) {
        continue;
      }
      final gap = message.timestamp.difference(recent.timestamp).abs();
      if (gap <= _inboundDuplicateWindow) return true;
    }
    return false;
  }

  Future<void> _handleIncomingMessage(Uint8List frame) async {
    if (_selfPublicKey == null) return;

    // If we're syncing the queued messages, advance the queue immediately
    // before any potentially long async work (like translation/notifications).
    if (_isSyncingQueuedMessages) {
      _handleQueuedMessageReceived();
    }

    var message = _parseContactMessage(frame);

    // If message parsing failed due to unknown contact, refresh contacts and retry
    if (message == null && !_isLoadingContacts) {
      final senderPrefix = _extractSenderPrefix(frame);
      if (senderPrefix != null) {
        final hasContact = _contacts.any(
          (c) => _matchesPrefix(c.publicKey, senderPrefix),
        );
        if (!hasContact) {
          debugPrint(
            'Received message from unknown contact, refreshing contacts...',
          );
          await refreshContactsSinceLastmod();
          // Retry parsing after refresh
          message = _parseContactMessage(frame);
          if (message != null) {
            debugPrint('Successfully parsed message after contact refresh');
          }
        }
      }
    }

    if (message != null) {
      if (!message.isOutgoing) {
        _lastContactMsgRxTime = DateTime.now();
        _logMessageRx(
          kind: 'DM',
          sender: message.senderKeyHex.substring(0, 12),
          claimed: message.timestamp,
          arrival: message.rxTime ?? _lastContactMsgRxTime,
          textBytes: utf8.encode(message.text).length,
          pathBytes: message.pathBytes,
        );
      }
      // Ignore messages from self (device hearing its own broadcast)
      // BUT allow repeated messages (pathLength indicates it went through repeater)
      if (_selfPublicKey != null &&
          message.senderKeyHex == pubKeyToHex(_selfPublicKey!) &&
          (message.pathLength == null || message.pathLength == 0)) {
        debugPrint('Ignoring direct message from self');
        return;
      }

      // Blocked sender: drop the DM entirely, no thread entry, no unread, no
      // notification, no lastMessage bump. Adverts still flow for name self-heal.
      if (!message.isOutgoing &&
          (_blockService?.isBlocked(message.senderKeyHex) ?? false)) {
        _handleQueuedMessageReceived();
        return;
      }

      // CLI traffic stays in the CLI console only. A CLI reply (type-1) or an
      // inbound CLI command (type-3) is correlated by the console through the
      // receivedFrames listener; it must never enter the chat thread, bump the
      // contact's last-message, or raise unread. CLI and chat are separate
      // surfaces - drop CLI out of the message pipeline here (#999).
      if (message.isCli || message.isCliCommand) {
        _handleQueuedMessageReceived();
        return;
      }

      // Decided before anything else is touched: a copy that still bumped the
      // contact's last-message time pushed the thread back to the top of the
      // DMs list, which is half of what the duplicates looked like (#1465).
      if (!message.isOutgoing && _isDuplicateInbound(message)) {
        return;
      }

      final contact = _contacts.cast<Contact?>().firstWhere(
        (c) => c?.publicKeyHex == message!.senderKeyHex,
        orElse: () => null,
      );
      if (contact != null) {
        message = message.copyWith(
          pathLength: contact.pathLength < 0 ? -1 : contact.pathLength,
          pathBytes: contact.pathLength < 0 ? Uint8List(0) : contact.path,
        );
      }
      if (contact != null) {
        _updateContactLastMessageAt(contact.publicKeyHex, message.timestamp);
      }
      if (contact != null) {
        // Learned name<->key from this DM: promote a matching name-only block.
        final blockService = _blockService;
        if (blockService != null) {
          unawaited(
            blockService.maybePromote(contact.name, contact.publicKeyHex),
          );
        }
      }
      _addMessage(message.senderKeyHex, message);
      _maybeIncrementContactUnread(message);
      notifyListeners();

      // Show notification for new incoming message (run async with translation)
      if (!message.isOutgoing &&
          !message.isCli &&
          _appSettingsService != null) {
        final settings = _appSettingsService!.settings;
        if (settings.notificationsEnabled && settings.notifyOnNewMessage) {
          final msg = message; // capture for closure
          final c = contact; // capture contact reference
          unawaited(
            () async {
              final translationResult = await translateContactMessage(
                msg.senderKeyHex,
                msg,
              );
              if (c?.type == advTypeChat) {
                final resolvedText =
                    (translationResult != null &&
                        translationResult.status ==
                            MessageTranslationStatus.completed &&
                        translationResult.translatedText.trim().isNotEmpty)
                    ? translationResult.translatedText.trim()
                    : msg.text.trim();
                await _notificationService.showMessageNotification(
                  contactName: c?.name ?? 'Unknown',
                  message: resolvedText,
                  contactId: msg.senderKeyHex,
                  badgeCount: getTotalUnreadCount(),
                );
              } else if (c?.type == advTypeRoom) {
                final resolvedText =
                    (translationResult != null &&
                        translationResult.status ==
                            MessageTranslationStatus.completed &&
                        translationResult.translatedText.trim().isNotEmpty)
                    ? translationResult.translatedText.trim()
                    : msg.text.trim();
                await _notificationService.showMessageNotification(
                  contactName: c?.name ?? 'Unknown Room',
                  message: resolvedText,
                  contactId: msg.senderKeyHex,
                  badgeCount: getTotalUnreadCount(),
                );
              }
            }().catchError((Object e) {
              _appDebugLogService?.error(
                'Failed to translate/notify incoming message: $e',
                tag: 'Notification',
              );
            }),
          );
        }
      }
      _handleQueuedMessageReceived();
    } else if (_isSyncingQueuedMessages) {
      _handleQueuedMessageReceived();
    }
  }

  Message? _parseContactMessage(Uint8List frame) {
    if (frame.isEmpty) {
      appLogger.warn('Received empty frame, ignoring');
      return null;
    }
    final reader = BufferReader(frame);

    try {
      final code = reader.readByte();
      if (code != respCodeContactMsgRecv && code != respCodeContactMsgRecvV3) {
        appLogger.warn(
          'Unexpected message code: $code, expected contact message receive codes',
        );
        return null;
      }

      // Companion radio layout:
      // [code][snr][res1][res2][prefix x6][path_len][txt_type][timestamp x4][extra?][text...]
      // snr: (int8)(snr_dB * 4), so dB = byte / 4.0 (MyMesh.cpp:512).
      // res1 bit0 = device-composed outgoing flag (#429).
      // res2 = RX RSSI as clamped int8 dBm, or 0 when unset (older firmware or
      // no-RX text). Gate on != 0 (MyMesh.cpp:550-551, #465). RSSI is always
      // negative for a real RX, so 0 unambiguously means "no data".
      double? snr;
      bool isOutgoing = false;
      int? rssi;
      if (code == respCodeContactMsgRecvV3) {
        snr = reader.readInt8() / 4.0;
        // reserved1 bit0 = outgoing flag: set for a message composed on the
        // device itself, so it renders as sent-by-me (#429 part B).
        isOutgoing = (reader.readByte() & 0x01) != 0;
        final rssiByte = reader.readInt8(); // reserved2 = RX RSSI (#439/#465)
        rssi = rssiByte != 0 ? rssiByte : null;
      }

      final senderPrefix = reader.readBytes(6);
      // path_len is the flood hop count, or 0xFF when the frame arrived
      // direct/point-to-point (MyMesh.cpp:545). Preserve that distinction for
      // the Path screen before the 0xFF->0 normalization below. (#438)
      final rawPathLen = reader.readByte();
      final isFloodRoute = rawPathLen != 0xFF;
      final pathLength = rawPathLen;
      final txtType = reader.readByte();
      final timestampRaw = reader.readUInt32LE();
      final timestamp = DateTime.fromMillisecondsSinceEpoch(
        timestampRaw * 1000,
      );

      final flags = txtType;
      final shiftedType = flags >> 2;
      final rawType = flags;
      final isSigned = shiftedType == txtTypeSigned || rawType == txtTypeSigned;
      final Uint8List? roomAuthorPrefix;
      if (isSigned) {
        // Room-server pushed posts use signed/plain contact messages where this
        // 4-byte "signature" field is actually the original author's pubkey
        // prefix. Keep it as metadata; the text starts after these bytes.
        roomAuthorPrefix = reader.readBytes(4);
      } else {
        roomAuthorPrefix = null;
      }

      final msgText = reader.readCString();

      final isPlain =
          shiftedType == txtTypePlain || rawType == txtTypePlain || isSigned;
      final isCli = shiftedType == txtTypeCliData || rawType == txtTypeCliData;
      // An inbound remote-CLI COMMAND (type 3): a contact asking to run a
      // command on our radio. It reaches the app as a message (the firmware
      // queues it when the sender lacks the 0x10 grant), so render it rather
      // than dropping it (#890).
      final isCliCommand =
          shiftedType == txtTypeCliCommand || rawType == txtTypeCliCommand;
      if (!isPlain && !isCli && !isCliCommand) {
        appLogger.warn(
          'Unknown message type received: txtType=$txtType, shifted=$shiftedType, raw=$rawType',
        );
        return null;
      }

      if (msgText.isEmpty) {
        appLogger.warn('Received message with empty text, ignoring');
        return null;
      }
      final decodedText = (isCli || isCliCommand)
          ? msgText
          : (Smaz.tryDecodePrefixed(msgText) ?? msgText);

      final contact = _contacts.cast<Contact?>().firstWhere(
        (c) => c != null && _matchesPrefix(c.publicKey, senderPrefix),
        orElse: () => null,
      );
      if (contact == null) {
        appLogger.warn(
          'Received message from unknown contact with prefix: ${senderPrefix.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join('')}',
        );
        return null;
      }

      return Message(
        senderKey: contact.publicKey,
        text: decodedText,
        timestamp: timestamp,
        isOutgoing: isOutgoing,
        isCli: isCli,
        isCliCommand: isCliCommand,
        status: isOutgoing ? MessageStatus.sent : MessageStatus.delivered,
        pathLength: pathLength == 0xFF ? 0 : pathLength,
        pathBytes: Uint8List(0),
        fourByteRoomContactKey: roomAuthorPrefix,
        // A device-composed outgoing message has no real RX frame, so its SNR /
        // path-type / rxTime are meaningless, null them like rxTime (#429/#438).
        rxTime: isOutgoing ? null : DateTime.now(),
        snr: isOutgoing ? null : snr,
        rssi: isOutgoing ? null : rssi,
        isFloodRoute: isOutgoing ? null : isFloodRoute,
      );
    } catch (e) {
      appLogger.warn('Error parsing contact direct message: $e');
      return null;
    }
  }

  bool _matchesPrefix(Uint8List fullKey, Uint8List prefix) {
    if (fullKey.length < prefix.length) return false;
    for (int i = 0; i < prefix.length; i++) {
      if (fullKey[i] != prefix[i]) return false;
    }
    return true;
  }

  Uint8List? _extractSenderPrefix(Uint8List frame) {
    if (frame.isEmpty) return null;
    final code = frame[0];
    if (code != respCodeContactMsgRecv && code != respCodeContactMsgRecvV3) {
      return null;
    }

    final prefixOffset = code == respCodeContactMsgRecvV3 ? 4 : 1;
    const prefixLen = 6;

    if (frame.length < prefixOffset + prefixLen) return null;

    return frame.sublist(prefixOffset, prefixOffset + prefixLen);
  }

  /// [notify] is false for bulk loads, which notify once at the end instead.
  /// Notifying per contact rebuilds the whole tree once per contact, and each
  /// rebuild itself walks the contact list, so a large address book turns this
  /// into O(contacts^2) work on the UI isolate.
  Future<void> _ensureContactCyr2LatSettingLoaded(
    String contactKeyHex, {
    bool notify = true,
  }) async {
    if (_contactCyr2LatEnabled.containsKey(contactKeyHex)) return;
    final enabled = await _contactSettingsStore.loadCyr2LatEnabled(
      contactKeyHex,
    );
    if (_contactCyr2LatEnabled[contactKeyHex] == enabled) return;
    _contactCyr2LatEnabled[contactKeyHex] = enabled;
    if (notify) notifyListeners();
  }

  void _ensureContactCyr2LatProfileLoaded(String contactKeyHex) {
    if (_contactCyr2LatProfileId.containsKey(contactKeyHex)) return;
    _contactSettingsStore.loadCyr2LatProfileId(contactKeyHex).then((profileId) {
      if (_contactCyr2LatProfileId[contactKeyHex] == profileId) return;
      _contactCyr2LatProfileId[contactKeyHex] = profileId;
      notifyListeners();
    });
  }

  void _ensureChannelCyr2LatSettingLoaded(int channelIndex) {
    if (_channelCyr2LatEnabled.containsKey(channelIndex)) return;
    _channelSettingsStore.loadCyr2LatEnabled(channelIndex).then((enabled) {
      if (_channelCyr2LatEnabled[channelIndex] == enabled) return;
      _channelCyr2LatEnabled[channelIndex] = enabled;
      notifyListeners();
    });
  }

  void _ensureChannelCyr2LatProfileLoaded(int channelIndex) {
    if (_channelCyr2LatProfileId.containsKey(channelIndex)) return;
    _channelSettingsStore.loadCyr2LatProfileId(channelIndex).then((profileId) {
      if (_channelCyr2LatProfileId[channelIndex] == profileId) return;
      _channelCyr2LatProfileId[channelIndex] = profileId;
      notifyListeners();
    });
  }

  String? getChannelCyr2LatProfileId(int channelIndex) {
    _ensureChannelCyr2LatProfileLoaded(channelIndex);
    return _channelCyr2LatProfileId[channelIndex];
  }

  Future<void> setChannelCyr2LatProfileId(
    int channelIndex,
    String? profileId,
  ) async {
    if (_channelCyr2LatProfileId[channelIndex] == profileId) return;
    _channelCyr2LatProfileId[channelIndex] = profileId;
    await _channelSettingsStore.saveCyr2LatProfileId(channelIndex, profileId);
    notifyListeners();
  }

  String? getContactCyr2LatProfileId(String contactKeyHex) {
    _ensureContactCyr2LatProfileLoaded(contactKeyHex);
    return _contactCyr2LatProfileId[contactKeyHex];
  }

  Future<void> setContactCyr2LatProfileId(
    String contactKeyHex,
    String? profileId,
  ) async {
    if (_contactCyr2LatProfileId[contactKeyHex] == profileId) return;
    _contactCyr2LatProfileId[contactKeyHex] = profileId;
    await _contactSettingsStore.saveCyr2LatProfileId(contactKeyHex, profileId);
    notifyListeners();
  }

  /// Prepares contact outbound text by applying SMAZ encoding if enabled.
  /// This should be used to transform text before computing ACK hashes.
  String prepareContactOutboundText(Contact contact, String text) {
    final trimmed = text.trim();
    final isStructuredPayload =
        trimmed.startsWith('g:') ||
        trimmed.startsWith('m:') ||
        trimmed.startsWith('V1|');
    if (!isStructuredPayload) {
      if (isContactCyr2LatEnabled(contact.publicKeyHex)) {
        final profileId = getContactCyr2LatProfileId(contact.publicKeyHex);
        final profile = profileId != null && _appSettingsService != null
            ? _appSettingsService!.getCyr2LatProfileById(profileId)
            : null;
        if (profile != null) {
          Cyr2Lat.setCharMap(profile.charMap);
        } else {
          // Use global profile
          final globalProfile = _appSettingsService
              ?.getSelectedCyr2LatProfile();
          if (globalProfile != null) {
            Cyr2Lat.setCharMap(globalProfile.charMap);
          }
        }
        return Cyr2Lat.encode(text);
      }
    }
    return text;
  }

  String prepareChannelOutboundText(int channelIndex, String text) {
    final trimmed = text.trim();
    final isStructuredPayload =
        trimmed.startsWith('g:') || trimmed.startsWith('m:');
    if (!isStructuredPayload) {
      if (isChannelCyr2LatEnabled(channelIndex)) {
        final profileId = getChannelCyr2LatProfileId(channelIndex);
        final profile = profileId != null && _appSettingsService != null
            ? _appSettingsService!.getCyr2LatProfileById(profileId)
            : null;
        if (profile != null) {
          Cyr2Lat.setCharMap(profile.charMap);
        } else {
          // Use global profile
          final globalProfile = _appSettingsService
              ?.getSelectedCyr2LatProfile();
          if (globalProfile != null) {
            Cyr2Lat.setCharMap(globalProfile.charMap);
          }
        }
        return Cyr2Lat.encode(text);
      }
    }
    return text;
  }

  String _channelDisplayName(int channelIndex) {
    for (final channel in _channels) {
      if (channel.index != channelIndex) continue;
      return channel.name.isEmpty ? 'Channel $channelIndex' : channel.name;
    }
    return 'Channel $channelIndex';
  }

  /// Case-fold ASCII `A-Z` only, leaving every other code unit byte-exact.
  ///
  /// Deliberately NOT `String.toLowerCase()`, which applies full Unicode case
  /// mapping. Firmware #510 implements the same match rule with a byte-wise
  /// fold that does not do Unicode mapping, so a node name carrying any
  /// non-ASCII character would get one self-mention verdict on the client and
  /// the opposite on the device for the SAME message: a silent wrong answer,
  /// not a visible failure. Owner decision 2026-07-31 (#475): both sides fold
  /// ASCII only, so non-ASCII names compare case-sensitively. (#486)
  /// Public so that anything deciding "is this the same name?" uses the SAME
  /// equivalence as [mentionsName]. Deduplicating with `String.toLowerCase()`
  /// instead silently drops candidates: `'É'` and `'é'` collapse under
  /// `toLowerCase()` but stay distinct under this fold, so one of two real
  /// contacts would disappear from the mention list while remaining matchable.
  static String foldAscii(String s) => _foldAscii(s);

  static String _foldAscii(String s) {
    final units = s.codeUnits;
    final folded = List<int>.filled(units.length, 0);
    for (var i = 0; i < units.length; i++) {
      final unit = units[i];
      folded[i] = (unit >= 0x41 && unit <= 0x5A) ? unit + 0x20 : unit;
    }
    return String.fromCharCodes(folded);
  }

  /// True when [text] carries a canonical mention of [selfName]: the `@[Name]`
  /// form the composer inserts and the chat renders as a chip (#235).
  ///
  /// ⚠ CROSS-REPO CONTRACT (client #475, firmware #510). The firmware
  /// implements this exact rule against `NodePrefs::node_name` so that both
  /// sides agree on what "Self" means for the device notification scope.
  /// Changing it in any way (accepting a bare `@name`, restoring Unicode
  /// folding, anchoring the match at a word boundary) is a BREAKING cross-repo
  /// change that ships only in an aligned client + firmware build pair, never
  /// unilaterally.
  ///
  /// ⚠ THE NAME IS COMPARED VERBATIM. Owner ruling 2026-08-01 (#497): the
  /// `@[name]` token carries the advert name BYTE-FOR-BYTE, unnormalised. No
  /// trimming, no Unicode normalisation. Leading and trailing whitespace are
  /// part of a name's identity, and every other hop is already verbatim, so a
  /// `.trim()` here makes this node stop recognising mentions of itself. That
  /// is what stopped mentions beeping. Do not reintroduce it.
  ///
  /// The properties firmware must match, none obvious from the rule name: an
  /// empty name matches nothing (it does not fall through to matching
  /// everything); the match is a plain substring `contains`, neither anchored
  /// nor word-boundary aware; folding is ASCII-only per [_foldAscii] and is the
  /// ONLY normalisation applied to either side.
  ///
  /// Bare `@Name` is deliberately NOT matched: it false-positives on ordinary
  /// text and cannot be delimited for names containing spaces.
  static bool mentionsName(String text, String? selfName) {
    final name = selfName;
    // Emptiness is probed on a trimmed copy; the COMPARISON uses the raw name.
    if (name == null || name.trim().isEmpty) return false;
    return _foldAscii(text).contains('@[${_foldAscii(name)}]');
  }

  bool _mentionsSelf(String text) => mentionsName(text, _selfName);

  void _maybeNotifyChannelMessage(
    ChannelMessage message, {
    String? channelName,
    TranslationResult? translationResult,
  }) {
    if (message.isOutgoing) return;
    final channelIndex = message.channelIndex;
    if (_appSettingsService == null || channelIndex == null) {
      _appDebugLogService?.error(
        'CHAN NOTIFY not evaluated: '
        '${_appSettingsService == null ? 'settings service missing' : 'message has no channel slot'}',
        tag: 'Notification',
      );
      return;
    }
    final label = channelName ?? _channelDisplayName(channelIndex);

    final settings = _appSettingsService!.settings;
    if (!settings.notificationsEnabled || !settings.notifyOnNewChannelMessage) {
      _appDebugLogService?.info(
        'CHAN NOTIFY slot $channelIndex "$label": suppressed, app setting '
        'off (notifications=${settings.notificationsEnabled}, '
        'channel messages=${settings.notifyOnNewChannelMessage})',
        tag: 'Notification',
      );
      return;
    }

    // Reuse translation result only if completed and non-empty; else use original text
    final resolvedText =
        (translationResult != null &&
            translationResult.status == MessageTranslationStatus.completed &&
            translationResult.translatedText.trim().isNotEmpty)
        ? translationResult.translatedText.trim()
        : message.text.trim();

    // Per-channel notification level, keyed by the channel's PSK identity so
    // the setting survives a rename and does not follow a reused slot (#259).
    // Evaluated against resolvedText so a translated mention still matches.
    // #1062: an unknown slot means an unknown PSK means an unknowable mode;
    // fail closed (no notification) rather than defaulting to noisy.
    final slotLookup = _findChannelByIndexWithSource(channelIndex);
    final slotChannel = slotLookup.channel;
    if (slotChannel == null &&
        _unconfirmedChannelSlots.contains(channelIndex)) {
      _appDebugLogService?.warn(
        'Suppressing notification for channel slot $channelIndex: slot is '
        'unconfirmed, its notify mode cannot be resolved',
        tag: 'ChannelSync',
      );
      channelNotifyProbeForTest?.call(channelIndex, label, null, null);
      return;
    }
    final resolved = _appSettingsService!.resolveChannelNotifyMode(
      devicePrefix: selfPublicKeyHex,
      pskHex: slotChannel?.pskHex,
    );
    final mode = resolved.mode;
    channelNotifyProbeForTest?.call(
      channelIndex,
      label,
      slotChannel?.pskHex,
      mode,
    );
    final String? suppressed = switch (mode) {
      ChannelNotifyMode.off => 'mode off',
      ChannelNotifyMode.mentionsOnly when !_mentionsSelf(resolvedText) =>
        'mentions only, no mention',
      _ => null,
    };
    _appDebugLogService?.info(
      'CHAN NOTIFY slot $channelIndex "$label": radio '
      '${AppSettingsService.radioScopePrefix(selfPublicKeyHex)}, slot holds '
      '"${slotChannel?.name ?? ''}" psk '
      '${AppSettingsService.pskFingerprint(slotChannel?.pskHex)} '
      '(${slotLookup.source}), mode ${mode.name} (${resolved.source}) -> '
      '${suppressed == null ? 'posting' : 'suppressed, $suppressed'}',
      tag: 'Notification',
    );
    if (suppressed != null) return;

    unawaited(
      () async {
        await _notificationService.showChannelMessageNotification(
          channelName: label,
          senderName: message.senderName,
          message: resolvedText,
          channelIndex: message.channelIndex,
          badgeCount: getTotalUnreadCount(),
        );
      }().catchError((Object e) {
        _appDebugLogService?.error(
          'Failed to notify channel message: $e',
          tag: 'Notification',
        );
      }),
    );
  }

  void _handleIncomingChannelMessage(Uint8List frame) async {
    // If we're syncing the queued messages, advance the queue immediately
    // before any potentially long async work (like translation/notifications).
    if (_isSyncingQueuedMessages) {
      _handleQueuedMessageReceived();
    }
    // #1062 ingress barrier: never file a message against a channel list that
    // this connection has not confirmed; hold it and flush post-sync.
    if (isConnected && !_channelListSynced) {
      _holdChannelFrame(
        _heldChannelMsgFrames,
        frame,
        'message',
        bounded: false,
      );
      return;
    }
    final parsed = ChannelMessage.fromFrame(frame);
    if (parsed != null && parsed.channelIndex != null) {
      // #1062 fail-closed, slot-level: the list is synced but THIS slot never
      // confirmed. Filing by index would attach the message to an unknown
      // identity and persist it under the legacy index key, so re-hold until
      // a sync confirms the slot (found by the #1064 integration tests).
      if (isConnected &&
          _unconfirmedChannelSlots.contains(parsed.channelIndex)) {
        _holdChannelFrame(
          _heldChannelMsgFrames,
          frame,
          'message',
          bounded: false,
        );
        return;
      }
      // Device-composed (outgoing) messages legitimately carry our own name and
      // no path; don't let the self-echo guard drop them (#429 part B).
      if (!parsed.isOutgoing &&
          _shouldDropSelfChannelMessage(parsed.senderName, parsed.pathBytes)) {
        return;
      }
      _lastChannelMsgRxTime = DateTime.now();
      _logMessageRx(
        kind: 'CHAN',
        channel: '${parsed.channelIndex}',
        sender: parsed.senderName,
        claimed: parsed.timestamp,
        arrival: parsed.rxTime ?? _lastChannelMsgRxTime,
        textBytes: utf8.encode(parsed.text).length,
        pathBytes: parsed.pathBytes,
      );
      final contentHash = _computeContentHash(
        parsed.channelIndex!,
        parsed.timestamp.millisecondsSinceEpoch ~/ 1000,
        '${parsed.senderName}: ${parsed.text}',
      );
      final message = parsed.copyWith(packetHash: contentHash);
      _updateContactLastMessageAtByName(
        message.senderName,
        message.timestamp,
        pathBytes: message.pathBytes,
      );
      final isNew = _addChannelMessage(message.channelIndex!, message);
      _maybeIncrementChannelUnread(message, isNew: isNew);
      notifyListeners();
      if (isNew && !message.isOutgoing) {
        final msg = message; // capture for closure
        unawaited(
          () async {
            final translationResult = await translateChannelMessage(
              msg.channelIndex!,
              msg,
            );
            _maybeNotifyChannelMessage(
              msg,
              translationResult: translationResult,
            );
          }().catchError((Object e) {
            _appDebugLogService?.error(
              'Failed to translate/notify channel message: $e',
              tag: 'Notification',
            );
          }),
        );
      }
      _handleQueuedMessageReceived();
    } else if (_isSyncingQueuedMessages) {
      _handleQueuedMessageReceived();
    }
  }

  void _handleLogRxData(Uint8List frame) async {
    if (frame.length < 4) return;
    try {
      final reader = BufferReader(frame);
      reader.skipBytes(3); // Skip header

      final raw = reader.readRemainingBytes();
      final packet = _parseRawPacket(raw);
      if (packet == null || packet.payloadType != _payloadTypeGroupText) return;

      final payload = BufferReader(packet.payload);
      final channelHash = payload.readByte();
      final encrypted = Uint8List.fromList(payload.readRemainingBytes());

      // #1062 ingress barrier: a raw frame is filed by matching its channel
      // hash against the CLIENT's list and reusing that object's index, so a
      // stale or mid-sync list files it into the wrong conversation. Hold
      // until this connection's list is confirmed; never match the offline
      // cache (its indexes may describe a layout the radio no longer has).
      if (!_channelListSynced) {
        _holdChannelFrame(_heldRawChannelFrames, frame, 'raw', bounded: true);
        return;
      }
      for (final channel in _channels) {
        if (channel.isEmpty) continue;
        final hash = _computeChannelHash(channel.psk);
        if (hash != channelHash) continue;
        try {
          final decryptedBytes = _decryptPayload(channel.psk, encrypted);
          if (decryptedBytes == null || decryptedBytes.length < 6) return;
          final decrypted = BufferReader(decryptedBytes);

          final timestampRaw = decrypted.readUInt32LE();
          final txtType = decrypted.readByte();
          if ((txtType >> 2) != 0) {
            return;
          }

          final text = decrypted.readCString();
          final parsed = _splitSenderText(text);
          final decodedText =
              Smaz.tryDecodePrefixed(parsed.text) ?? parsed.text;
          if (_shouldDropSelfChannelMessage(
            parsed.senderName,
            packet.pathBytes,
          )) {
            return;
          }

          final pktHash = _computePacketHash(
            packet.payloadType,
            packet.payload,
          );

          final message = ChannelMessage(
            senderKey: null,
            senderName: parsed.senderName,
            text: decodedText,
            timestamp: DateTime.fromMillisecondsSinceEpoch(timestampRaw * 1000),
            isOutgoing: false,
            status: ChannelMessageStatus.sent,
            // The raw packed byte (hop count low 6 bits, hash width high 2),
            // same encoding fromFrame stores. Storing the stripped hop count
            // here lost the width, so a 3-byte-hash path later decoded as
            // width 1 and the byte length leaked in as the hop count (#985).
            pathLength: packet.isFlood ? packet.pathLenRaw : 0,
            pathBytes: packet.pathBytes,
            channelIndex: channel.index,
            rxTime: DateTime.now(),
            packetHash: pktHash,
          );

          _updateContactLastMessageAtByName(
            parsed.senderName,
            message.timestamp,
            pathBytes: message.pathBytes,
          );
          final isNew = _addChannelMessage(channel.index, message);
          _maybeIncrementChannelUnread(message, isNew: isNew);
          notifyListeners();
          if (isNew) {
            // Run translation + notification asynchronously to avoid blocking
            unawaited(
              () async {
                final translationResult = await translateChannelMessage(
                  channel.index,
                  message,
                );
                final label = channel.name.isEmpty
                    ? 'Channel ${channel.index}'
                    : channel.name;
                _maybeNotifyChannelMessage(
                  message,
                  channelName: label,
                  translationResult: translationResult,
                );
              }().catchError((Object e) {
                _appDebugLogService?.error(
                  'Failed to translate/notify channel message (log): $e',
                  tag: 'Notification',
                );
              }),
            );
          }
          return;
        } catch (e) {
          appLogger.warn('Decryption failed for channel ${channel.index}: $e');
        }
      }
    } catch (e) {
      appLogger.warn('Error handling log RX data frame: $e');
    }
  }

  void _handleMessageSent(Uint8List frame) {
    // Frame format from C++:
    // [0] = RESP_CODE_SENT
    // [1] = is_flood (1 or 0)
    // [2-5] = expected_ack_hash (uint32)
    // [6-9] = estimated_timeout_ms (uint32)

    try {
      final reader = BufferReader(frame);
      reader.skipBytes(2); //Skip code and is_flood
      final ackHash = reader.readUInt32LE();
      final timeoutMs = reader.readUInt32LE();

      // Check if this is a CLI command ACK - if so, ignore it
      if (_lastSentWasCliCommand) {
        final ackHashHex = ackHashToHex(ackHash);
        debugPrint('Ignoring CLI command ACK (sent): $ackHashHex');
        _lastSentWasCliCommand = false;
        return;
      }

      if (_handleRepeaterCommandSent(ackHash, timeoutMs)) {
        return;
      }

      final retryService = _retryService;
      // Channel sends draw this same frame. While one is awaiting its own
      // RESP_CODE_SENT the frame is ambiguous, so the retry service must not
      // adopt an unpredicted hash into a direct message (#581).
      if (retryService != null &&
          retryService.updateMessageFromSent(
            ackHash,
            timeoutMs,
            allowUnpredictedAdoption: _pendingChannelSentQueue.isEmpty,
          )) {
        return;
      }

      if (_markNextPendingChannelMessageSent()) {
        return;
      }
    } catch (e) {
      appLogger.warn('Error handling message sent frame: $e');
      // Fallback to old behavior
      for (var messages in _conversations.values) {
        for (int i = messages.length - 1; i >= 0; i--) {
          if (messages[i].isOutgoing &&
              messages[i].status == MessageStatus.pending) {
            messages[i] = messages[i].copyWith(status: MessageStatus.sent);
            notifyListeners();
            return;
          }
        }
      }
    }
  }

  bool _markNextPendingChannelMessageSent() {
    while (_pendingChannelSentQueue.isNotEmpty) {
      final queuedMessageId = _pendingChannelSentQueue.removeAt(0);
      if (_isReactionSendQueueId(queuedMessageId)) {
        return true;
      }
      if (_markPendingChannelMessageSentById(queuedMessageId)) {
        return true;
      }
    }
    return false;
  }

  bool _markPendingChannelMessageSentById(String messageId) {
    for (final entry in _channelMessages.entries) {
      final channelMessages = entry.value;
      for (int i = channelMessages.length - 1; i >= 0; i--) {
        final message = channelMessages[i];
        if (message.messageId != messageId) {
          continue;
        }
        if (!message.isOutgoing ||
            message.status != ChannelMessageStatus.pending) {
          return false;
        }
        channelMessages[i] = message.copyWith(
          status: ChannelMessageStatus.sent,
        );
        _pendingChannelSentQueue.remove(messageId);
        unawaited(
          _channelMessageStore.saveChannelMessages(entry.key, [
            channelMessages[i],
          ]),
        );
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void _markChannelMessageFailed(int channelIndex, String messageId) {
    final channelMessages = _channelMessages[channelIndex];
    if (channelMessages == null) return;
    for (int i = channelMessages.length - 1; i >= 0; i--) {
      final message = channelMessages[i];
      if (message.messageId != messageId) {
        continue;
      }
      if (!message.isOutgoing ||
          message.status != ChannelMessageStatus.pending) {
        return;
      }
      channelMessages[i] = message.copyWith(
        status: ChannelMessageStatus.failed,
      );
      unawaited(
        _channelMessageStore.saveChannelMessages(channelIndex, [
          channelMessages[i],
        ]),
      );
      notifyListeners();
      return;
    }
  }

  void _handleOk() {
    if (_pendingGenericAckQueue.isEmpty) {
      return;
    }

    final pendingAck = _pendingGenericAckQueue.removeAt(0);
    pendingAck.answer(null);
    if (pendingAck.commandCode != cmdSendChannelTxtMsg ||
        pendingAck.channelSendQueueId == null) {
      return;
    }

    final queueId = pendingAck.channelSendQueueId!;
    _pendingChannelSentQueue.remove(queueId);
    if (_isReactionSendQueueId(queueId)) {
      return;
    }
    _markPendingChannelMessageSentById(queueId);
  }

  void _handleSendConfirmed(Uint8List frame) {
    // Frame format from C++:
    // [0] = PUSH_CODE_SEND_CONFIRMED
    // [1-4] = ack_hash (uint32)
    // [5-8] = trip_time_ms (uint32)

    try {
      final reader = BufferReader(frame);
      reader.skipBytes(1); // Skip code
      final ackHash = reader.readUInt32LE();
      final tripTimeMs = reader.readUInt32LE();

      // CLI command ACKs are already filtered in _handleMessageSent, so this should only see real messages

      if (_handleRepeaterCommandAck(ackHash, tripTimeMs)) {
        return;
      }

      // Handle ACK in retry service
      if (_retryService != null) {
        _retryService!.handleAckReceived(ackHash, tripTimeMs);
      }
    } catch (e) {
      appLogger.warn('Error handling send confirmed frame: $e');
      // Fallback to old behavior
      for (var messages in _conversations.values) {
        for (int i = messages.length - 1; i >= 0; i--) {
          if (messages[i].isOutgoing &&
              messages[i].status == MessageStatus.sent) {
            messages[i] = messages[i].copyWith(status: MessageStatus.delivered);
            notifyListeners();
            return;
          }
        }
      }
    }
  }

  bool _handleRepeaterCommandSent(int ackHash, int timeoutMs) {
    final ackHashHex = ackHashToHex(ackHash);
    final entry = _pendingRepeaterAcks[ackHashHex];
    if (entry == null) return false;

    entry.timeout?.cancel();
    final effectiveTimeoutMs = timeoutMs > 0
        ? timeoutMs
        : calculateTimeout(
            pathLength: entry.pathLength,
            messageBytes: entry.messageBytes,
          );
    entry.timeout = Timer(Duration(milliseconds: effectiveTimeoutMs), () {
      _recordPathResult(entry.contactKeyHex, entry.selection, false, null);
      _pendingRepeaterAcks.remove(ackHashHex);
    });
    return true;
  }

  bool _handleRepeaterCommandAck(int ackHash, int tripTimeMs) {
    final ackHashHex = ackHashToHex(ackHash);
    final entry = _pendingRepeaterAcks.remove(ackHashHex);
    if (entry == null) return false;
    entry.timeout?.cancel();
    _recordPathResult(entry.contactKeyHex, entry.selection, true, tripTimeMs);
    return true;
  }

  void _handleChannelInfo(Uint8List frame) {
    final channel = Channel.fromFrame(frame);
    if (channel == null) return;

    debugPrint(
      '[ChannelSync] Received channel ${channel.index}: ${channel.isEmpty ? "empty" : channel.name}',
    );

    // #1060: an erased record is the radio having LOST this slot, not the
    // radio reporting a channel. Adopting it would render replacement
    // characters as a channel name, and persisting it would destroy the
    // client's own good copy. Refuse it here, loudly, and let the sync
    // completion keep the cached list.
    if (channel.isErased) {
      if (_erasedChannelSlots.add(channel.index)) {
        _appDebugLogService?.error(
          'Channel slot ${channel.index} came back ERASED (all-0xFF name/PSK). '
          'The radio has lost this channel. Refusing to adopt it, and the '
          'cached channel list will NOT be overwritten.',
          tag: 'ChannelSync',
        );
      }
    }

    // Preserve unread count from the cached channel, but only when the slot
    // still holds the SAME channel. An unread count following the slot across
    // an identity change is another channel's count (#1062).
    final cachedChannel = _cachedChannels.cast<Channel?>().firstWhere(
      (c) => c?.index == channel.index,
      orElse: () => null,
    );
    if (cachedChannel != null && cachedChannel.pskHex == channel.pskHex) {
      channel.unreadCount = cachedChannel.unreadCount;
    }

    // If we're syncing and this is the channel we're waiting for
    if (_isSyncingChannels && _channelSyncInFlight) {
      if (channel.index == _nextChannelIndexToRequest) {
        // Expected channel arrived
        _channelSyncTimeout?.cancel();
        _channelSyncInFlight = false;
        _channelSyncRetries = 0; // Reset retry counter on success

        // Only add slots that carry a usable channel. An erased slot is
        // skipped exactly like an empty one (#1060).
        if (!channel.isUnusable) {
          _channels.add(channel);
        }

        // Move to next channel
        _nextChannelIndexToRequest++;
        notifyListeners();
        unawaited(_requestNextChannel());
        return;
      } else {
        // Received a channel but not the one we're waiting for
        // This can happen if device sends unsolicited updates
        debugPrint(
          '[ChannelSync] Received unexpected channel ${channel.index}, expected $_nextChannelIndexToRequest',
        );
        // Add it anyway but don't advance sync
        if (!channel.isUnusable &&
            !_channels.any((c) => c.index == channel.index)) {
          _channels.add(channel);
        }
        return;
      }
    }

    // Not syncing, or received unsolicited update - handle normally
    if (!channel.isUnusable) {
      // Update or add channel
      final existingIndex = _channels.indexWhere(
        (c) => c.index == channel.index,
      );
      if (existingIndex >= 0) {
        // Preserve unread count from existing channel
        channel.unreadCount = _channels[existingIndex].unreadCount;
        _channels[existingIndex] = channel;
      } else {
        _channels.add(channel);
      }
    }

    // Only notify if not in loading state
    if (!_isLoadingChannels) {
      _applyChannelOrder();
      notifyListeners();
    }
  }

  void _applyChannelOrder() {
    if (_channelOrder.isEmpty) {
      _channels.sort((a, b) => a.index.compareTo(b.index));
      return;
    }

    final orderIndex = <int, int>{};
    for (int i = 0; i < _channelOrder.length; i++) {
      orderIndex[_channelOrder[i]] = i;
    }

    _channels.sort((a, b) {
      final aPos = orderIndex[a.index];
      final bPos = orderIndex[b.index];
      if (aPos != null && bPos != null) return aPos.compareTo(bPos);
      if (aPos != null) return -1;
      if (bPos != null) return 1;
      return a.index.compareTo(b.index);
    });
  }

  Future<void> setChannelOrder(List<int> order) async {
    // Don't persist channel state after disconnect, the store scope still
    // points at the last radio, so a stale write can mis-scope (#23).
    if (!isConnected) return;
    _channelOrder = List<int>.from(order);
    _applyChannelOrder();
    notifyListeners();
    await _channelOrderStore.saveChannelOrder(_channelOrder);
  }

  bool _shouldTrackUnreadForContactKey(String contactKeyHex) {
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == contactKeyHex,
      orElse: () => null,
    );
    if (contact == null) return true;
    return contact.type != advTypeRepeater;
  }

  Channel? _findChannelByIndex(int index) =>
      _findChannelByIndexWithSource(index).channel;

  /// [_findChannelByIndex] plus which list answered, for the log.
  ({Channel? channel, String source}) _findChannelByIndexWithSource(int index) {
    // #1062: an unconfirmed slot's contents are unknown. Returning the cached
    // occupant here is how a stale identity (wrong PSK, wrong name) attached
    // itself to live traffic; fail closed instead.
    if (_unconfirmedChannelSlots.contains(index)) {
      return (channel: null, source: 'slot unconfirmed');
    }
    final live = _channels.cast<Channel?>().firstWhere(
      (c) => c?.index == index,
      orElse: () => null,
    );
    if (live != null) return (channel: live, source: 'live list');
    final cached = _cachedChannels.cast<Channel?>().firstWhere(
      (c) => c?.index == index,
      orElse: () => null,
    );
    if (cached != null) return (channel: cached, source: 'cached list');
    return (channel: null, source: 'no channel in slot');
  }

  void _maybeIncrementChannelUnread(
    ChannelMessage message, {
    required bool isNew,
  }) {
    if (!isNew || message.isOutgoing) {
      _appDebugLogService?.info(
        'Skip unread increment: isNew=$isNew, isOutgoing=${message.isOutgoing}',
        tag: 'Unread',
      );
      return;
    }
    final channelIndex = message.channelIndex;
    if (channelIndex == null) {
      _appDebugLogService?.info(
        'Skip unread increment: channelIndex is null',
        tag: 'Unread',
      );
      return;
    }
    // Don't increment if user is viewing this channel
    if (_activeChannelIndex == channelIndex) {
      _appDebugLogService?.info(
        'Skip unread increment: channel $channelIndex is active',
        tag: 'Unread',
      );
      return;
    }

    final channel = _findChannelByIndex(channelIndex);
    if (channel != null) {
      channel.unreadCount++;
      _cachedChannelsUnreadTotal++;
      _appDebugLogService?.info(
        'Channel ${channel.name.isNotEmpty ? channel.name : channelIndex} unread count incremented to ${channel.unreadCount}',
        tag: 'Unread',
      );
      unawaited(
        _channelStore.saveChannels(
          _channels.isNotEmpty ? _channels : _cachedChannels,
        ),
      );
    } else {
      _appDebugLogService?.info(
        'Channel $channelIndex not found in _channels (${_channels.length}) or _cachedChannels (${_cachedChannels.length})',
        tag: 'Unread',
      );
    }
  }

  void _maybeIncrementContactUnread(Message message) {
    if (message.isOutgoing || message.isCli) {
      _appDebugLogService?.info(
        'Skip contact unread increment: isOutgoing=${message.isOutgoing}, isCli=${message.isCli}',
        tag: 'Unread',
      );
      return;
    }
    final contactKey = message.senderKeyHex;
    if (!_shouldTrackUnreadForContactKey(contactKey)) {
      _appDebugLogService?.info(
        'Skip contact unread increment: should not track for $contactKey',
        tag: 'Unread',
      );
      return;
    }
    // Don't increment if user is viewing this contact
    if (_activeContactKey == contactKey) {
      _appDebugLogService?.info(
        'Skip contact unread increment: contact $contactKey is active',
        tag: 'Unread',
      );
      return;
    }

    final currentCount = _contactUnreadCount[contactKey] ?? 0;
    _contactUnreadCount[contactKey] = currentCount + 1;
    _cachedContactsUnreadTotal++;
    _appDebugLogService?.info(
      'Contact $contactKey unread count incremented to ${currentCount + 1}',
      tag: 'Unread',
    );
    _unreadStore.saveContactUnreadCount(
      Map<String, int>.from(_contactUnreadCount),
    );
  }

  void _addMessage(String pubKeyHex, Message message) {
    // A thread in use belongs back in the list, so any new message reopens a
    // closed one, sent or received. Loading history does not come through
    // here, which is what lets a closed thread stay closed while its chat is
    // read from Contacts (#1425).
    if (!message.isCli && _closedThreads.remove(pubKeyHex)) {
      unawaited(_persistClosedThreads());
    }
    _conversations.putIfAbsent(pubKeyHex, () => []);
    final messages = _conversations[pubKeyHex]!;

    // Parse reaction info. Our own format first, then the PocketMesh /
    // MeshCore One format (#380). A room server behaves like a channel (many
    // senders) while 1:1 does not, and the two forms are mutually exclusive by
    // shape, so try both rather than guessing which one applies.
    final reactionInfo =
        Message.parseReaction(message.text) ??
        _parsePocketMeshReaction(message.text, isDm: true) ??
        _parsePocketMeshReaction(message.text, isDm: false);
    if (reactionInfo != null) {
      // Check if we've already processed this exact reaction. A room server is
      // many-party over the 1:1 transport, so the reacting author belongs in
      // the key or two members sending the same emoji collapse into one; in a
      // true 1:1 the author prefix is empty and the key is unchanged.
      _processedContactReactions.putIfAbsent(pubKeyHex, () => {});
      // The reactor's display name: in a room the frame's own author field
      // identifies them; in a true 1:1 it is simply the contact. Falls back to
      // the hex author prefix, then the pubkey, so it is never empty (#383).
      final reactionContact = _contacts.cast<Contact?>().firstWhere(
        (c) => c?.publicKeyHex == pubKeyHex,
        orElse: () => null,
      );
      final isRoomReaction = reactionContact?.type == advTypeRoom;
      final reactingAuthorHex = message.fourByteRoomContactKey
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      // In a room, reactionContact is the room server, NOT the reactor, so its
      // name must never be the fallback: it would attribute every unknown-author
      // reaction to the room and then dedup distinct authors into one, dropping
      // reactions (#383). Fall back to the per-author hex, which is unique per
      // reactor. In a true 1:1 the author hex is empty and the contact IS the
      // reactor, so its name is correct.
      final fallbackName = (isRoomReaction && reactingAuthorHex.isNotEmpty)
          ? reactingAuthorHex
          : (reactionContact?.name ?? pubKeyHex);
      final reactorName =
          _resolveContactSenderName(message, reactionContact, isRoomReaction) ??
          fallbackName;
      final reactionIdentifier =
          '${reactionInfo.targetHash}_${reactionInfo.emoji}_$reactingAuthorHex';

      final isDuplicate = _processedContactReactions[pubKeyHex]!.contains(
        reactionIdentifier,
      );

      if (!isDuplicate) {
        // New reaction - process it
        final matched = _processContactReaction(
          messages,
          reactionInfo,
          pubKeyHex,
          reactorName,
        );
        if (!matched) {
          // Early arrival, not junk. Hold it for the target (#382).
          _pendingReactions.add(
            _contactScopeKey(pubKeyHex),
            reactionInfo,
            reactorName,
            DateTime.now(),
          );
        }
        _messageStore.saveMessages(pubKeyHex, messages);

        // Mark as processed
        _processedContactReactions[pubKeyHex]!.add(reactionIdentifier);

        notifyListeners();
      }
      return; // Don't add reaction as a visible message
    }

    messages.add(message);
    // A message just landed, so a reaction that arrived before it may now have
    // its target (#382).
    _pendingReactions.retry(
      _contactScopeKey(pubKeyHex),
      (info, reactingSender) =>
          _processContactReaction(messages, info, pubKeyHex, reactingSender),
      DateTime.now(),
    );
    _messageStore.saveMessages(pubKeyHex, messages);
    notifyListeners();
  }

  String _contactScopeKey(String pubKeyHex) => 'contact:$pubKeyHex';

  bool _processContactReaction(
    List<Message> messages,
    ReactionInfo reactionInfo,
    String contactPubKeyHex,
    String reactingSender,
  ) {
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == contactPubKeyHex,
      orElse: () => null,
    );
    final isRoomServer = contact?.type == advTypeRoom;

    return ReactionHelper.applyReaction<Message>(
      messages: messages,
      reactionInfo: reactionInfo,
      reactingSender: reactingSender,
      // Incoming reactions in 1:1: match against outgoing messages only
      shouldSkip: (msg) => isRoomServer != true && !msg.isOutgoing,
      getTimestampSecs: (msg) => msg.timestamp.millisecondsSinceEpoch ~/ 1000,
      getSenderName: (msg) =>
          _resolveContactSenderName(msg, contact, isRoomServer == true),
      getMessageText: (msg) => msg.text,
      getReactions: (msg) => msg.reactions,
      getReactionSenders: (msg) => msg.reactionSenders,
      updateMessage: (i, reactions, senders) {
        messages[i] = messages[i].copyWith(
          reactions: reactions,
          reactionSenders: senders,
        );
      },
    );
  }

  void _processOutgoingContactReaction(
    List<Message> messages,
    ReactionInfo reactionInfo,
    Contact contact,
  ) {
    final isRoomServer = contact.type == advTypeRoom;

    ReactionHelper.applyReaction<Message>(
      messages: messages,
      reactionInfo: reactionInfo,
      // Our own outgoing reaction, so the reactor is us.
      reactingSender: _selfName ?? 'Me',
      // Outgoing reactions in 1:1: match against incoming messages
      shouldSkip: (msg) => !isRoomServer && msg.isOutgoing,
      getTimestampSecs: (msg) => msg.timestamp.millisecondsSinceEpoch ~/ 1000,
      getSenderName: (msg) =>
          _resolveContactSenderName(msg, contact, isRoomServer),
      getMessageText: (msg) => msg.text,
      getReactions: (msg) => msg.reactions,
      getReactionSenders: (msg) => msg.reactionSenders,
      updateMessage: (i, reactions, senders) {
        messages[i] = messages[i].copyWith(
          reactions: reactions,
          reactionSenders: senders,
        );
      },
    );
  }

  void _setReactionStatus(
    String pubKeyHex,
    ReactionInfo reactionInfo,
    MessageStatus status,
  ) {
    final messages = _conversations[pubKeyHex];
    if (messages == null) return;
    final contact = _contacts.cast<Contact?>().firstWhere(
      (c) => c?.publicKeyHex == pubKeyHex,
      orElse: () => null,
    );
    final isRoomServer = contact?.type == advTypeRoom;
    for (int i = messages.length - 1; i >= 0; i--) {
      final msg = messages[i];
      final timestampSecs = msg.timestamp.millisecondsSinceEpoch ~/ 1000;
      final msgHash = ReactionHelper.computeReactionHash(
        timestampSecs,
        _resolveContactSenderName(msg, contact, isRoomServer == true),
        msg.text,
      );
      if (msgHash == reactionInfo.targetHash) {
        final statuses = Map<String, MessageStatus>.from(msg.reactionStatuses);
        statuses[reactionInfo.emoji] = status;
        messages[i] = msg.copyWith(reactionStatuses: statuses);
        break;
      }
    }
  }

  String? _resolveContactSenderName(
    Message msg,
    Contact? contact,
    bool isRoomServer,
  ) {
    if (!isRoomServer) return null;
    if (!msg.isOutgoing) {
      final senderContact = _contacts.cast<Contact?>().firstWhere(
        (c) =>
            c != null &&
            _matchesPrefix(c.publicKey, msg.fourByteRoomContactKey),
        orElse: () => null,
      );
      return senderContact?.name;
    }
    return selfName;
  }

  _RawPacket? _parseRawPacket(Uint8List raw) {
    try {
      final reader = BufferReader(raw);
      final header = reader.readByte();
      final routeType = header & _phRouteMask;
      final hasTransport =
          routeType == _routeTransportFlood ||
          routeType == _routeTransportDirect;
      if (hasTransport) {
        // Skip reserved bytes in transport header made up of two u16 fields
        reader.skipBytes(4);
      }
      final pathLenRaw = reader.readByte();
      final pathByteLen = _decodePathByteLen(pathLenRaw);
      final pathBytes = reader.readBytes(pathByteLen);
      final payload = reader.readBytes(reader.remaining);

      return _RawPacket(
        header: header,
        routeType: routeType,
        payloadType: (header >> _phTypeShift) & _phTypeMask,
        payloadVer: (header >> _phVerShift) & _phVerMask,
        pathLenRaw: pathLenRaw,
        pathBytes: pathBytes,
        payload: payload,
      );
    } catch (e) {
      appLogger.warn('Error parsing raw packet: $e');
      return null;
    }
  }

  int _computeChannelHash(Uint8List psk) {
    final digest = crypto.sha256.convert(psk).bytes;
    return digest[0];
  }

  /// Firmware-compatible packet hash: SHA256(payloadType + payload) -> first 8 bytes as hex.
  String _computePacketHash(int payloadType, Uint8List payload) {
    final input = Uint8List(1 + payload.length);
    input[0] = payloadType;
    input.setRange(1, input.length, payload);
    final digest = crypto.sha256.convert(input).bytes;
    return digest
        .sublist(0, 8)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  /// Content-based dedup hash for sync queue messages (no raw payload available).
  /// Prefixed with 'c:' to avoid collisions with packet hashes.
  String _computeContentHash(
    int channelIdx,
    int timestampSecs,
    String fullText,
  ) {
    final textBytes = utf8.encode(fullText);
    final input = Uint8List(5 + textBytes.length);
    input[0] = channelIdx;
    input[1] = timestampSecs & 0xFF;
    input[2] = (timestampSecs >> 8) & 0xFF;
    input[3] = (timestampSecs >> 16) & 0xFF;
    input[4] = (timestampSecs >> 24) & 0xFF;
    input.setRange(5, 5 + textBytes.length, textBytes);
    final digest = crypto.sha256.convert(input).bytes;
    return 'c:${digest.sublist(0, 8).map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
  }

  Uint8List? _decryptPayload(Uint8List psk, Uint8List encrypted) {
    if (encrypted.length <= _cipherMacSize) return null;
    final mac = encrypted.sublist(0, _cipherMacSize);
    final cipherText = encrypted.sublist(_cipherMacSize);

    final key32 = Uint8List(32);
    final copyLen = psk.length < 32 ? psk.length : 32;
    key32.setRange(0, copyLen, psk);

    final hmac = crypto.Hmac(crypto.sha256, key32).convert(cipherText).bytes;
    if (hmac[0] != mac[0] || hmac[1] != mac[1]) {
      return null;
    }

    if (cipherText.isEmpty || cipherText.length % 16 != 0) return null;
    final key16 = Uint8List(16);
    final keyLen = psk.length < 16 ? psk.length : 16;
    key16.setRange(0, keyLen, psk);

    final cipher = ECBBlockCipher(AESEngine());
    cipher.init(false, KeyParameter(key16));
    final out = Uint8List(cipherText.length);
    for (var i = 0; i < cipherText.length; i += 16) {
      cipher.processBlock(cipherText, i, out, i);
    }
    return out;
  }

  _ParsedText _splitSenderText(String text) {
    final colonIndex = text.indexOf(':');
    if (colonIndex > 0 && colonIndex < text.length - 1 && colonIndex < 50) {
      final potentialSender = text.substring(0, colonIndex);
      if (RegExp(r'[:\[\]]').hasMatch(potentialSender)) {
        return _ParsedText(senderName: 'Unknown', text: text);
      }
      final offset =
          (colonIndex + 1 < text.length && text[colonIndex + 1] == ' ')
          ? colonIndex + 2
          : colonIndex + 1;
      return _ParsedText(
        senderName: potentialSender,
        text: text.substring(offset),
      );
    }
    return _ParsedText(senderName: 'Unknown', text: text);
  }

  bool _addChannelMessage(int channelIndex, ChannelMessage message) {
    final lookup = _findChannelByIndexWithSource(channelIndex);
    if (!_channelMessages.containsKey(channelIndex)) {
      _channelMessages[channelIndex] = [];
      _windowPskHex[channelIndex] = lookup.channel?.pskHex;
    }
    final messages = _channelMessages[channelIndex]!;

    // Parse reaction info. Our own format first, then the PocketMesh /
    // MeshCore One format other clients send (#380).
    final reactionInfo =
        ChannelMessage.parseReaction(message.text) ??
        _parsePocketMeshReaction(message.text, isDm: false);
    if (reactionInfo != null) {
      // Check if we've already processed this exact reaction
      _processedChannelReactions.putIfAbsent(channelIndex, () => {});
      // The reacting sender belongs in the key: without it, two people sending
      // the same emoji to the same message collapse into one and the count
      // never leaves 1.
      final reactionIdentifier =
          '${reactionInfo.targetHash}_${reactionInfo.emoji}_${message.senderName}';

      final isDuplicate = _processedChannelReactions[channelIndex]!.contains(
        reactionIdentifier,
      );

      if (!isDuplicate) {
        // New reaction - process it. The reactor is the frame's sender.
        final before = List<ChannelMessage>.of(messages);
        final matched = _processReaction(
          messages,
          reactionInfo,
          message.senderName,
        );
        if (!matched) {
          // Early arrival, not junk. Hold it for the target (#382).
          _pendingReactions.add(
            _channelScopeKey(channelIndex),
            reactionInfo,
            message.senderName,
            DateTime.now(),
          );
        }
        unawaited(_saveChannelChanges(channelIndex, messages, before));

        // Mark as processed
        _processedChannelReactions[channelIndex]!.add(reactionIdentifier);
      }
      return false; // Don't add reaction as a visible message
    }

    // @mentions render inline in the message text; we no longer synthesize an
    // auto reply-block (it guessed the target by most-recent sender, which
    // mis-attributed and ate screen space). See #37.
    final ChannelMessage processedMessage = message;
    final before = List<ChannelMessage>.of(messages);

    final existingIndex = _findChannelRepeatIndex(messages, processedMessage);
    var isNew = true;
    if (existingIndex >= 0) {
      isNew = false;
      final existing = messages[existingIndex];
      final mergedPathBytes = _selectPreferredPathBytes(
        existing.pathBytes,
        processedMessage.pathBytes,
      );
      final mergedPathVariants = _mergePathVariants(
        existing.pathVariants,
        processedMessage.pathVariants,
      );
      final mergedPathLength = mergePathLenRaw(
        existing.pathLength,
        processedMessage.pathLength,
      );
      final newRepeatCount = existing.repeatCount + 1;
      final promotedFromPending =
          newRepeatCount == 1 &&
          existing.status == ChannelMessageStatus.pending;
      messages[existingIndex] = existing.copyWith(
        repeatCount: newRepeatCount,
        pathLength: mergedPathLength,
        pathBytes: mergedPathBytes,
        pathVariants: mergedPathVariants,
        packetHash: existing.packetHash ?? processedMessage.packetHash,
        // Mark as sent when first repeat is heard
        status: promotedFromPending
            ? ChannelMessageStatus.sent
            : existing.status,
      );
      if (promotedFromPending) {
        _pendingChannelSentQueue.remove(existing.messageId);
      }
    } else {
      messages.add(processedMessage);
      _appDebugLogService?.info(
        'CHAN FILED slot $channelIndex "${lookup.channel?.name ?? ''}" psk '
        '${AppSettingsService.pskFingerprint(lookup.channel?.pskHex)} '
        '(${lookup.source}), window psk '
        '${AppSettingsService.pskFingerprint(_windowPskHex[channelIndex])}, '
        'radio ${AppSettingsService.radioScopePrefix(selfPublicKeyHex)}, '
        'sender=${processedMessage.senderName}',
        tag: 'Ingest',
        noNotify: true,
      );
    }

    // A message just landed, so a reaction that arrived before it may now have
    // its target (#382).
    _pendingReactions.retry(
      _channelScopeKey(channelIndex),
      (info, reactingSender) =>
          _processReaction(messages, info, reactingSender),
      DateTime.now(),
    );

    unawaited(_saveChannelChanges(channelIndex, messages, before));
    return isNew;
  }

  String _channelScopeKey(int channelIndex) => 'channel:$channelIndex';

  /// The PocketMesh / MeshCore One reaction format, wrapped for matching.
  /// Receive-only: we never emit it.
  ReactionInfo? _parsePocketMeshReaction(String text, {required bool isDm}) {
    final parsed = PocketMeshReaction.parse(text, isDm: isDm);
    return parsed == null ? null : ReactionInfo.pocketMesh(parsed);
  }

  bool _processReaction(
    List<ChannelMessage> messages,
    ReactionInfo reactionInfo,
    String reactingSender,
  ) {
    return ReactionHelper.applyReaction<ChannelMessage>(
      messages: messages,
      reactionInfo: reactionInfo,
      reactingSender: reactingSender,
      shouldSkip: (_) => false,
      getTimestampSecs: (msg) => msg.timestamp.millisecondsSinceEpoch ~/ 1000,
      getSenderName: (msg) => msg.senderName,
      getMessageText: (msg) => msg.text,
      getReactions: (msg) => msg.reactions,
      getReactionSenders: (msg) => msg.reactionSenders,
      updateMessage: (i, reactions, senders) {
        messages[i] = messages[i].copyWith(
          reactions: reactions,
          reactionSenders: senders,
        );
        notifyListeners();
      },
    );
  }

  int _findChannelRepeatIndex(
    List<ChannelMessage> messages,
    ChannelMessage incoming,
  ) {
    // First pass: match by packet hash (exact dedup)
    final incomingHash = incoming.packetHash;
    if (incomingHash != null) {
      for (int i = messages.length - 1; i >= 0; i--) {
        final existingHash = messages[i].packetHash;
        if (existingHash != null && existingHash == incomingHash) {
          return i;
        }
      }
    }
    // Second pass: heuristic fallback (outgoing echo, old messages without hash)
    for (int i = messages.length - 1; i >= 0; i--) {
      if (_isChannelRepeat(messages[i], incoming)) {
        return i;
      }
    }
    return -1;
  }

  /// A repeat is the same packet heard again, so it carries the sender's exact
  /// send second; that second is inside the encrypted payload and both receive
  /// paths read it. Two sends get different seconds, so they never match (#1183).
  bool _isChannelRepeat(ChannelMessage existing, ChannelMessage incoming) {
    if (existing.text != incoming.text) return false;

    if (existing.timestamp.millisecondsSinceEpoch ~/ 1000 !=
        incoming.timestamp.millisecondsSinceEpoch ~/ 1000) {
      return false;
    }

    if (existing.senderName == incoming.senderName) return true;

    if (existing.isOutgoing && !incoming.isOutgoing) {
      final selfName = _selfName ?? 'Me';
      if (incoming.senderName == selfName || existing.senderName == selfName) {
        return true;
      }
    }

    return false;
  }

  bool _shouldDropSelfChannelMessage(String senderName, Uint8List pathBytes) {
    final trimmed = senderName.trim();
    if (trimmed.isEmpty) return false;

    final selfName = _selfName?.trim();
    if (selfName == null || selfName.isEmpty) return false;

    // If sender name doesn't match, keep the message
    if (trimmed != selfName) return false;

    // Name matches - this is from self
    // Drop only if pathBytes is empty (direct broadcast)
    // Keep if pathBytes has data (repeated through another node)
    return pathBytes.isEmpty;
  }

  Uint8List _selectPreferredPathBytes(Uint8List existing, Uint8List incoming) {
    if (incoming.isEmpty) return existing;
    if (existing.isEmpty) return incoming;
    if (incoming.length > existing.length) return incoming;
    return existing;
  }

  List<Uint8List> _mergePathVariants(
    List<Uint8List> existing,
    List<Uint8List> incoming,
  ) {
    if (incoming.isEmpty) return existing;
    if (existing.isEmpty) return incoming;

    final merged = <Uint8List>[...existing];
    for (final candidate in incoming) {
      var already = false;
      for (final current in merged) {
        if (_pathsEqual(current, candidate)) {
          already = true;
          break;
        }
      }
      if (!already && candidate.isNotEmpty) {
        merged.add(candidate);
      }
    }
    return merged;
  }

  bool _pathsEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _handleDisconnection() {
    _stopBatteryPolling();
    _stopGpsLocationPolling();
    _stopRadioStatsPolling();
    _latestRadioStats = null;
    radioStatsNotifier.value = null;
    _prevTotalAirSecs = 0;
    _airtimeBumpStopwatch?.stop();
    _airtimeBumpStopwatch = null;

    for (final entry in _pendingRepeaterAcks.values) {
      entry.timeout?.cancel();
    }
    _pendingRepeaterAcks.clear();

    _notifySubscription?.cancel();
    _notifySubscription = null;
    _connectionSubscription?.cancel();
    _connectionSubscription = null;
    // Per-connection debounce timers must not survive the drop and fire against
    // the next radio (#838 review).
    _advertReconcileDebounce?.cancel();
    _channelsChangedDebounce?.cancel();

    _device = null;
    _rxCharacteristic = null;
    _txCharacteristic = null;
    // Preserve deviceId and displayName for UI display during reconnection
    // They're only cleared on manual disconnect via disconnect() method
    _hasReceivedDeviceInfo = false;
    _slotCountKnown = false;
    // But NOT the identity that scopes stored data (#158). A manual
    // disconnect() clears _selfPublicKey; an unexpected drop did not, so
    // every per-radio store, and the one channels_screen builds from
    // `selfPublicKeyHex`, kept the previous radio's prefix. Connect a
    // DIFFERENT radio after a drop and any read before its SELF_INFO lands
    // served the old radio's history. Desktop-only in practice, which is
    // where #158 was seen.
    //
    // Cleared here so those reads fail closed and return nothing, the #754
    // precedent. The names above stay, so the UI can still say which radio it
    // is reconnecting to; it is only the data-scoping identity that goes.
    _clearStorageScopeKeys();
    _maxContacts = _defaultMaxContacts;
    _maxChannels = _defaultMaxChannels;
    _resetSyncProgressState();
    _pendingChannelSentQueue.clear();
    _pendingGenericAckQueue.clear();
    _reactionSendQueueSequence = 0;
    _contactTableNotice = null;
    _radioContactsFull = false;
    _addedThisConnection.clear();

    _setState(MeshCoreConnectionState.disconnected);
    _scheduleReconnect();
  }

  _PendingCommandAck? _trackPendingGenericAck(
    Uint8List data, {
    String? channelSendQueueId,
    required bool expectsGenericAck,
  }) {
    if (!expectsGenericAck || data.isEmpty) return null;
    final pending = _PendingCommandAck(
      commandCode: data[0],
      channelSendQueueId: channelSendQueueId,
    );
    _pendingGenericAckQueue.add(pending);
    return pending;
  }

  String _nextReactionSendQueueId() {
    _reactionSendQueueSequence++;
    return '$_reactionSendQueuePrefix$_reactionSendQueueSequence';
  }

  bool _isReactionSendQueueId(String queueId) {
    return queueId.startsWith(_reactionSendQueuePrefix);
  }

  Map<String, String> _parseKeyValueString(String input) {
    final result = <String, String>{};

    // Split on commas first – empty entries are ignored.
    for (final pair in input.split(',')) {
      final trimmedPair = pair.trim();
      if (trimmedPair.isEmpty) continue;

      // Each pair must contain exactly one ':'.
      final separatorIndex = trimmedPair.indexOf(':');
      if (separatorIndex == -1) continue; // malformed, skip

      final key = trimmedPair.substring(0, separatorIndex).trim();
      final value = trimmedPair.substring(separatorIndex + 1).trim();

      if (key.isNotEmpty) {
        result[key] = value;
      }
    }

    return result;
  }

  /// Parse PUSH_CODE_LOGIN_SUCCESS (0x85) frame and stash the repeater's
  /// reported clock. Frame layout (firmware companion_radio/MyMesh.cpp:678+):
  ///   [0]=0x85, [1]=permissions, [2..7]=pubkey prefix (6 bytes),
  ///   [8..11]=repeater RTC unix seconds (LE), [12]=ACL perms, [13]=fw level
  /// The timestamp is only present in the v7+ "new login response", older
  /// firmware emits a shorter frame that we silently skip.
  void _handleLoginSuccess(Uint8List frame) {
    if (frame.length < 12) return;
    final prefix = pubKeyToHex(frame.sublist(2, 8));
    final ts = ByteData.sublistView(frame, 8, 12).getUint32(0, Endian.little);
    if (ts == 0) return;
    _repeaterLoginClocks[prefix] = DateTime.fromMillisecondsSinceEpoch(
      ts * 1000,
      isUtc: true,
    );
    notifyListeners();
  }

  void _handleCustomVars(Uint8List frame) {
    final buf = BufferReader(frame.sublist(1));
    try {
      _currentCustomVars = _parseKeyValueString(buf.readCString());
      // Reflect current GPS state in the polling timer (handles initial device
      // state on connect as well as external CLI/USB toggles); gated on 0xC1
      // support so stock firmware never gets polled. (#144)
      _reconcileGpsPolling();
    } catch (e) {
      appLogger.warn('Malformed custom vars frame: $e', tag: 'Connector');
    }
  }

  void _setState(MeshCoreConnectionState newState) {
    if (_state != newState) {
      _state = newState;
      notifyListeners();
    }
  }

  void markNotifyDirty() {
    if (_notifyListenersDirty && _notifyListenersTimer != null) {
      return;
    }

    _notifyListenersDirty = true;
    _notifyListenersTimer ??= Timer(
      _notifyListenersDebounce,
      _flushBatchedNotify,
    );
  }

  void _flushBatchedNotify() {
    _notifyListenersTimer = null;
    if (!_notifyListenersDirty) {
      return;
    }

    _notifyListenersDirty = false;
    super.notifyListeners();

    if (_notifyListenersDirty && _notifyListenersTimer == null) {
      _notifyListenersTimer = Timer(
        _notifyListenersDebounce,
        _flushBatchedNotify,
      );
    }
  }

  @override
  void notifyListeners() {
    markNotifyDirty();
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    _usbFrameSubscription?.cancel();
    _notifySubscription?.cancel();
    _notifyListenersTimer?.cancel();
    _reconnectTimer?.cancel();
    _batteryPollTimer?.cancel();
    _gpsLocationPollTimer?.cancel();
    _radioStatsPollTimer?.cancel();
    _channelsChangedDebounce?.cancel();
    _advertReconcileDebounce?.cancel();
    _contactRequestWatchdog?.cancel();
    _pendingKeyCheck?.timer?.cancel();
    _recoverySettleTimer?.cancel();
    // Deliberately NOT cancelled on disconnect: a hold is waiting on a person,
    // not on the link, and the message is on disk either way. Only the process
    // ending ends these. (#1389)
    for (final timer in _introHoldTimers.values) {
      timer.cancel();
    }
    _introHoldTimers.clear();
    radioStatsNotifier.dispose();
    _receivedFramesController.close();
    _usbManager.dispose();
    _tcpConnector.dispose();

    // Flush pending unread writes before disposal
    _unreadStore.flush();

    super.dispose();
  }

  void _handleRxData(Uint8List frame) {
    final packet = BufferReader(frame);
    try {
      packet.skipBytes(1); // Skip frame type byte
      final snr = packet.readInt8() / 4.0;
      packet.skipBytes(1); // Skip RSSI byte
      //final rssi = packet.readByte();
      final header = packet.readByte();
      final routeType = header & 0x03;
      final payloadType = (header >> 2) & 0x0F;
      if (routeType == _routeTransportFlood ||
          routeType == _routeTransportDirect) {
        packet.skipBytes(4); // Skip transport-specific bytes
      }
      final payloadVer = (header >> 6) & 0x03;
      final pathLenRaw = packet.readByte();
      final pathByteLen = _decodePathByteLen(pathLenRaw);
      // The radio logs every reception, including damaged ones it then
      // refuses. Refuse what its parser refuses (Dispatcher::tryParsePacket),
      // or a garbled header turns path bytes into repeater IDs. (#1392)
      if (payloadVer != 0 ||
          isReservedPathWidth(pathLenRaw) ||
          pathByteLen > maxPathSize ||
          pathByteLen > packet.remaining ||
          packet.remaining - pathByteLen > maxPacketPayload) {
        appLogger.info(
          'RX frame dropped: firmware would refuse it '
          '(header 0x${header.toRadixString(16)}, '
          'path byte 0x${pathLenRaw.toRadixString(16)})',
          tag: 'Connector',
        );
        return;
      }
      final pathBytes = packet.readBytes(pathByteLen);
      final payload = packet.readBytes(packet.remaining);
      // Each packet carries its own hop width; it need not match the width
      // our radio sends. Splitting at the wrong one glues bytes of adjacent
      // hops into IDs no repeater has. (#1270)
      final hopWidth = pathHashSizeBytes(pathLenRaw);

      // #186: feed the passive topology map from every routed packet's path,
      // the same firehose that feeds nearest-repeater detection. Cheap: the
      // path is already parsed here. Guarded so a topology-side fault can never
      // stall the RX dispatch that also drives message handling. Only packets
      // at our own width: the graph builds traces, which route at that width.
      if (pathBytes.isNotEmpty && hopWidth == _pathHashByteWidth) {
        try {
          final sp = _selfPublicKey;
          if (sp != null) _topologyService?.setSelf(sp, _pathHashByteWidth);
          _topologyService?.observePath(
            pathBytes,
            width: _pathHashByteWidth,
            lastHopSnr: snr,
          );
        } catch (e) {
          _appDebugLogService?.warn(
            'topology ingest failed: $e',
            tag: 'Topology',
          );
        }
      }

      final rawPacket = frame.sublist(3);
      switch (payloadType) {
        case payloadTypeADVERT:
          _handlePayloadAdvertReceived(
            rawPacket,
            payload,
            pathBytes,
            hopWidth,
            routeType,
            snr,
          );
          break;
        default:
          // #150: every routed packet's last hop is a directly-heard relay.
          // Feed the nearest-repeater SNR from it so detection tracks live
          // traffic, not just the ~12h advert cadence. SNR + path are already
          // parsed above; recordHop is O(<=5) and notifies only on change.
          if (pathBytes.isNotEmpty) {
            final prefix = Uint8List.fromList(
              pathBytes.sublist(
                pathBytes.length >= hopWidth ? pathBytes.length - hopWidth : 0,
              ),
            );
            if (DirectRepeater.recordHop(
              _directRepeaters,
              prefix,
              snr,
              unheard: _unheardRepeaterPrefixes,
            )) {
              notifyListeners();
            }
          }
      }
    } catch (e) {
      appLogger.warn('Malformed RX frame: $e', tag: 'Connector');
      return;
    }
  }

  /// Adds a contact from a pasted advert. Null when the advert is malformed.
  Future<ContactAddResult?> importContact(Uint8List frame) async {
    final packet = BufferReader(frame);
    int payloadType = 0;
    Uint8List pathBytes = Uint8List(0);
    try {
      packet.skipBytes(1); // Skip frame type byte
      packet.skipBytes(1); // Skip SNR byte
      packet.skipBytes(1); // Skip RSSI byte
      final header = packet.readByte();
      final routeType = header & 0x03;
      payloadType = (header >> 2) & 0x0F;
      if (routeType == _routeTransportFlood ||
          routeType == _routeTransportDirect) {
        packet.skipBytes(4); // Skip transport-specific bytes
      }
      //final payloadVer = (header >> 6) & 0x03;
      final pathLenRaw = packet.readByte();
      final pathByteLen = _decodePathByteLen(pathLenRaw);
      pathBytes = packet.readBytes(pathByteLen);
    } catch (e) {
      appLogger.warn('Malformed RX frame: $e', tag: 'Connector');
      return null;
    }
    double? latitude;
    double? longitude;
    String name = '';
    Uint8List publicKey = Uint8List(0);
    int type = 0;
    int timestamp = 0;
    bool hasLocation = false;
    bool hasName = false;
    if (payloadType != payloadTypeADVERT) {
      appLogger.warn('Unexpected payload type: $payloadType', tag: 'Connector');
      return null;
    }
    try {
      publicKey = packet.readBytes(32);
      timestamp = packet.readInt32LE();
      //TODO add signature verification
      packet.skipBytes(64); // Skip signature for now
      final flags = packet.readByte();
      type = flags & 0x0F;
      hasLocation = (flags & 0x10) != 0;
      // For future use:
      //final hasFeature1 = (flags & 0x20) != 0;
      //final hasFeature2 = (flags & 0x40) != 0;
      hasName = (flags & 0x80) != 0;
      if (hasLocation && packet.remaining >= 8) {
        latitude = packet.readInt32LE() / 1e6;
        longitude = packet.readInt32LE() / 1e6;
      }
      // 0,0 is a repeater with no location set, not a place (#1166).
      if (!hasValidLocation(latitude, longitude)) {
        latitude = null;
        longitude = null;
      }
      if (hasName && packet.remaining > 0) {
        name = packet.readCString();
      }
    } catch (e) {
      appLogger.warn('Malformed advert frame: $e', tag: 'Connector');
      return null;
    }

    return importDiscoveredContact(
      Contact(
        rawPacket: frame,
        publicKey: publicKey,
        receivedName: name,
        type: type,
        pathLength: pathBytes.isEmpty ? -1 : pathBytes.length,
        path: Uint8List.fromList(
          pathBytes.reversed.toList(),
        ), // Store path in reverse for easier use in outgoing messages
        latitude: latitude,
        longitude: longitude,
        lastSeen: DateTime.fromMillisecondsSinceEpoch(timestamp * 1000),
      ),
    );
  }

  /// Whether an advert sent at [advertAt] replaces the one applied at
  /// [appliedAt]: not older, unless the applied one is dated ahead of this
  /// phone. Node clocks can be wrong, and one advert from a clock set in the
  /// future must not shut out every correct advert after it (#1166).
  static bool isNewerAdvert(DateTime advertAt, DateTime appliedAt) {
    if (!advertAt.isBefore(appliedAt)) return true;
    return appliedAt.isAfter(DateTime.now().add(const Duration(hours: 1)));
  }

  bool hasValidLocation(double? latitude, double? longitude) {
    const double epsilon = 1e-6;
    final lat = latitude ?? 0.0;
    final lon = longitude ?? 0.0;
    return (lat.abs() > epsilon || lon.abs() > epsilon) &&
        lat >= -90.0 &&
        lat <= 90.0 &&
        lon >= -180.0 &&
        lon <= 180.0;
  }

  void _handlePayloadAdvertReceived(
    Uint8List rawPacket,
    Uint8List payload,
    Uint8List path,
    int hopWidth,
    int routeType,
    double snr,
  ) {
    final advert = BufferReader(payload);
    double? latitude;
    double? longitude;
    String name = '';
    String contactKeyHex = '';
    Uint8List publicKey = Uint8List(0);
    int type = 0;
    int timestamp = 0;
    bool hasLocation = false;
    bool hasName = false;
    try {
      publicKey = advert.readBytes(32);
      contactKeyHex = publicKey
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();

      timestamp = advert.readInt32LE();
      //TODO add signature verification
      advert.skipBytes(64); // Skip signature for now
      final flags = advert.readByte();
      type = flags & 0x0F;
      hasLocation = (flags & 0x10) != 0;
      // For future use:
      //final hasFeature1 = (flags & 0x20) != 0;
      //final hasFeature2 = (flags & 0x40) != 0;
      hasName = (flags & 0x80) != 0;
      if (hasLocation && advert.remaining >= 8) {
        latitude = advert.readInt32LE() / 1e6;
        longitude = advert.readInt32LE() / 1e6;
      }
      // No flag, or 0,0, both mean "no location": never stored as a place.
      hasLocation = hasValidLocation(latitude, longitude);
      if (!hasLocation) {
        latitude = null;
        longitude = null;
      }

      if (hasName && advert.remaining > 0) {
        name = advert.readCString();
      }
    } catch (e) {
      appLogger.warn('Malformed advert frame: $e', tag: 'Connector');
      return;
    }

    //We ignore our own adverts
    if (listEquals(publicKey, _selfPublicKey)) {
      return;
    }

    // Check if this is a new contact
    final isNewContact = !_knownContactKeys.contains(contactKeyHex);

    if (isNewContact) {
      final newContact = Contact(
        rawPacket: rawPacket,
        publicKey: publicKey,
        receivedName: name,
        type: type,
        pathLength: path.length,
        path: Uint8List.fromList(
          path.reversed.toList(),
        ), // Store path in reverse for easier use in outgoing messages
        latitude: latitude,
        longitude: longitude,
        lastSeen: DateTime.fromMillisecondsSinceEpoch(timestamp * 1000),
      );
      // #838: a raw overheard advert is not proof the radio stored the node, so
      // it never joins the persisted contact list (that is what drifted a long
      // session above radio truth). It feeds discovery, and when the radio's own
      // auto-add policy would have added it, a reconcile pulls the radio's real
      // entry in. The persisted list stays a mirror of the contact sync.
      if (_isAutoAddEligible(type)) {
        _handleDiscovery(
          newContact,
          rawPacket,
          noNotify: true,
          addActive: true,
        );
        _scheduleContactReconcile(newContact.publicKeyHex);
      } else {
        _handleDiscovery(newContact, rawPacket);
      }
      _updateDirectRepeater(newContact, snr, path, hopWidth);
      return;
    }

    final existingIndex = _contacts.indexWhere(
      (c) => c.publicKeyHex == contactKeyHex,
    );

    if (existingIndex >= 0) {
      final existing = _contacts[existingIndex];
      final mergedLastMessageAt = existing.lastMessageAt.isAfter(DateTime.now())
          ? DateTime.now()
          : existing.lastMessageAt;

      appLogger.info(
        'Refreshing contact ${existing.name}: devicePath=${_pathDiag(existing.path, existing.pathLength, existing.pathHashWidth)}, existingOverride=${existing.pathOverride}',
        tag: 'Connector',
      );

      // The newest advert sets the location, including "none". One older than
      // the advert already applied (a slow flood copy) leaves the location and
      // its age alone (#1166).
      final advertAt = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
      final isNewer = isNewerAdvert(advertAt, existing.lastSeen);

      // CRITICAL: Preserve user's path override when contact is refreshed from device
      _contacts[existingIndex] = existing.copyWith(
        latitude: isNewer ? latitude : null,
        longitude: isNewer ? longitude : null,
        clearLocation: isNewer && !hasLocation,
        // The received name updates; the user's custom name is untouched, so
        // what they see does not move. This is the whole point of #750: before
        // it, an advert took the user's chosen name back every time, which is
        // why the client could never hold one. `copyWith` leaves `customName`
        // alone unless `clearCustomName` is passed, so nothing else is needed
        // here. A nameless advert (`hasName` false) must not blank the
        // received name either. (T15, T16, T18, T19)
        receivedName: hasName ? name : existing.receivedName,
        path: Uint8List.fromList(path.reversed.toList()),
        pathLength: path.length,
        lastMessageAt: mergedLastMessageAt,
        lastSeen: isNewer ? advertAt : null,
        pathOverride: existing.pathOverride, // Preserve user's path choice
        pathOverrideBytes: existing.pathOverrideBytes,
      );
      if (isNewer) notifyListeners();

      // Add path to history if we have a valid path
      if (_pathHistoryService != null &&
          _contacts[existingIndex].pathLength >= 0) {
        _pathHistoryService!.handlePathUpdated(_contacts[existingIndex]);
      }

      _updateDirectRepeater(_contacts[existingIndex], snr, path, hopWidth);

      appLogger.info(
        'After merge: pathOverride=${_contacts[existingIndex].pathOverride}, devicePath=${_pathDiag(_contacts[existingIndex].path, _contacts[existingIndex].pathLength, _contacts[existingIndex].pathHashWidth)}',
        tag: 'Connector',
      );
    }
  }

  void _updateDirectRepeater(
    Contact contact,
    double snr,
    Uint8List path,
    int hopWidth,
  ) {
    // A chat/sensor advert with no path gives us no last-hop repeater to learn.
    if ((contact.type == advTypeChat || contact.type == advTypeSensor) &&
        path.isEmpty) {
      return;
    }

    // The last hop, at the packet's own hop width, is the directly-heard
    // repeater; fall back to the node's own prefix for a zero-hop advert.
    // (#151, #1270)
    final width = hopWidth;
    final Uint8List prefix;
    if (path.isNotEmpty) {
      prefix = Uint8List.fromList(
        path.sublist(path.length >= width ? path.length - width : 0),
      );
    } else {
      final pk = contact.publicKey;
      prefix = Uint8List.fromList(
        pk.length >= width ? pk.sublist(0, width) : pk,
      );
    }

    // No 30-min hard eviction: a known direct repeater stays usable for routing
    // between reads. recordHop self-caps the list at 5 (weakest-SNR), and
    // isStale()/ranking still mark freshness for display. Notify only on a real
    // change to avoid per-packet UI churn. (#150)
    if (DirectRepeater.recordHop(
      _directRepeaters,
      prefix,
      snr,
      unheard: _unheardRepeaterPrefixes,
    )) {
      notifyListeners();
    }
  }

  void _handleAutoAddConfig(Uint8List frame) {
    final reader = BufferReader(frame);
    try {
      reader.skipBytes(1); // Skip the response code byte
      final flags = reader.readByte();
      _autoAddUsers = (flags & autoAddChatFlag) != 0;
      _autoAddRepeaters = (flags & autoAddRepeaterFlag) != 0;
      _autoAddRoomServers = (flags & autoAddRoomServerFlag) != 0;
      _autoAddSensors = (flags & autoAddSensorFlag) != 0;
      _overwriteOldest = (flags & autoAddOverwriteOldestFlag) != 0;
      // The hop limit is the third byte. Older firmware sends a 2-byte frame,
      // so its absence is normal and leaves the previous value alone. (#578)
      if (frame.length > 2) {
        _autoAddMaxHops = reader.readByte();
      }
      String onOff(bool on) => on ? 'on' : 'off';
      _appDebugLogService?.info(
        'Radio $_radioForLog auto-add: overwrite oldest ${onOff(_overwriteOldest)}, chat '
        '${onOff(_autoAddUsers)}, repeater ${onOff(_autoAddRepeaters)}, room '
        '${onOff(_autoAddRoomServers)}, sensor ${onOff(_autoAddSensors)}, '
        'max hops $_autoAddMaxHops',
        tag: 'ContactSync',
      );
    } catch (e) {
      appLogger.error('Failed to parse auto-add config: $e', tag: 'Connector');
    }
  }

  void _handleDiscovery(
    Contact contact,
    Uint8List rawPacket, {
    bool noNotify = false,
    bool addActive = false,
  }) {
    appLogger.info('Discovered new contact: ${contact.name}', tag: 'Connector');

    final existingIndex = _discoveredContacts.indexWhere(
      (c) => c.publicKeyHex == contact.publicKeyHex,
    );

    // Update existing contact
    if (existingIndex >= 0) {
      final existing = _discoveredContacts[existingIndex];
      // The newest advert sets the location, including "none". An older one
      // arriving late (a slow flood copy) leaves it and its age alone (#1166).
      final isNewer = isNewerAdvert(contact.lastSeen, existing.lastSeen);
      _discoveredContacts[existingIndex] = existing.copyWith(
        rawPacket: rawPacket,
        receivedName: contact.receivedName,
        type: contact.type,
        pathLength: contact.pathLength,
        path: contact.path,
        latitude: isNewer ? contact.latitude : null,
        longitude: isNewer ? contact.longitude : null,
        clearLocation: isNewer && contact.latitude == null,
        lastSeen: isNewer ? contact.lastSeen : null,
        flags: 0,
        isActive: addActive,
      );
      notifyListeners();
      unawaited(_persistDiscoveredContacts());
      return;
    }

    final disContact = Contact(
      rawPacket: rawPacket,
      publicKey: contact.publicKey,
      receivedName: contact.receivedName,
      type: contact.type,
      pathLength: contact.pathLength,
      path: contact.path,
      latitude: contact.latitude,
      longitude: contact.longitude,
      lastSeen: contact.lastSeen,
      lastMessageAt: contact.lastMessageAt,
      isActive: addActive,
      flags: 0,
    );
    _discoveredContacts.add(disContact);

    unawaited(_persistDiscoveredContacts());

    // Show notification for new contact (advertisement)
    if (_appSettingsService != null && !noNotify) {
      final settings = _appSettingsService!.settings;
      if (settings.notificationsEnabled &&
          settings.notifyOnNewAdvert &&
          !(_blockService?.isBlocked(contact.publicKeyHex) ?? false)) {
        _notificationService.showAdvertNotification(
          contactName: contact.name,
          contactType: contact.typeLabelRaw,
          contactId: contact.publicKeyHex,
        );
      }
    }
  }

  void removeAllDiscoveredContacts() {
    _discoveredContacts.clear();
    unawaited(_persistDiscoveredContacts());
    notifyListeners();
  }

  /// Deletes the stored direct messages with [contact] and empties them on
  /// screen. Saving the emptied list, which this used to do, deleted nothing
  /// once saves merged (#343): the conversation came back (#1163).
  Future<void> clearMessagesForContact(Contact contact) async {
    final contactKeyHex = contact.publicKeyHex;
    await _messageStore.clearMessages(contactKeyHex);
    _conversations[contactKeyHex]?.clear();
    // Or the summary read on connect keeps the thread in the DMs list, showing
    // a last message the user just deleted (#1414).
    _conversationPreviews.remove(contactKeyHex);
    markContactRead(contactKeyHex);
    notifyListeners();
  }

  /// Deletes [channel]'s stored message history, by its own key, and empties
  /// it on screen (#1163).
  ///
  /// This used to save the emptied window, and since saves merge (#343) that
  /// deleted nothing: the history came back on the next load.
  Future<void> clearChannelHistory(Channel channel) async {
    await _channelMessageStore.clearChannelMessagesForPsk(
      channel.pskHex,
      channel.index,
    );
    _channelMessages.remove(channel.index);
    _windowPskHex.remove(channel.index);
    markChannelRead(channel.index);
    _appDebugLogService?.info(
      'Cleared channel history: radio '
      '${AppSettingsService.radioScopePrefix(selfPublicKeyHex)} slot '
      '${channel.index} "${channel.name}" psk '
      '${AppSettingsService.pskFingerprint(channel.pskHex)} (#1163)',
      tag: 'Storage',
    );
    notifyListeners();
  }

  /// Deletes the connected radio's message history, channel messages and
  /// direct messages, and empties both on screen. Contacts, channels and
  /// settings stay (#1163). Null when done; otherwise why it was not.
  Future<HistoryWipeRefusal?> deleteMessageHistoryForThisRadio() async {
    final prefix = _channelMessageStore.publicKeyHex;
    if (!isConnected || prefix.isEmpty) {
      return HistoryWipeRefusal.notConnected;
    }
    // Emptied first: a message arriving during the wipe then lands in a fresh
    // window, and the wipe's snapshot leaves its stored copy alone, so it
    // stays both on screen and on disk.
    _channelMessages.clear();
    _windowPskHex.clear();
    _conversations.clear();
    _loadedConversationKeys.clear();
    _conversationPreviews.clear();
    // Every thread is gone, so no flag is left to hide one (#1425).
    _closedThreads.clear();
    _closedThreadsLoaded = true;
    unawaited(_persistClosedThreads());
    notifyListeners();
    final int removed;
    try {
      removed = await wipeRadioMessageHistory(prefix);
    } catch (e) {
      _appDebugLogService?.error(
        'Deleting message history for radio $prefix failed: $e (#1163)',
        tag: 'Storage',
      );
      return HistoryWipeRefusal.failed;
    }
    for (final channel in List<Channel>.of(_channels)) {
      markChannelRead(channel.index);
    }
    for (final key in List<String>.of(_contactUnreadCount.keys)) {
      markContactRead(key);
    }
    _appDebugLogService?.info(
      'Deleted message history for radio $prefix: $removed key(s) and row '
      'group(s), channels and direct messages (#1163)',
      tag: 'Storage',
    );
    notifyListeners();
    return null;
  }

  void deleteAllPaths() {
    _pathHistoryService?.clearAllHistories();
  }
}

const int _phRouteMask = 0x03;
const int _phTypeShift = 2;
const int _phTypeMask = 0x0F;
const int _phVerShift = 6;
const int _phVerMask = 0x03;

const int _routeTransportFlood = 0x00;
const int _routeFlood = 0x01;
const int _routeTransportDirect = 0x03;

const int _payloadTypeGroupText = 0x05;
const int _cipherMacSize = 2;

/// Decodes the firmware's encoded path_len byte into actual byte length.
/// Bits 0-5: hash count (0-63), Bits 6-7: hash size code (0=1byte, 1=2bytes, 2=3bytes).
int _decodePathByteLen(int pathLenRaw) {
  final hashCount = pathLenRaw & 63;
  final hashSize = ((pathLenRaw >> 6) & 0x03) + 1;
  return hashCount * hashSize;
}

class _RawPacket {
  final int header;
  final int routeType;
  final int payloadType;
  final int payloadVer;
  final int pathLenRaw;
  final Uint8List pathBytes;
  final Uint8List payload;

  _RawPacket({
    required this.header,
    required this.routeType,
    required this.payloadType,
    required this.payloadVer,
    required this.pathLenRaw,
    required this.pathBytes,
    required this.payload,
  });

  bool get isFlood =>
      routeType == _routeFlood || routeType == _routeTransportFlood;
}

class _ParsedText {
  final String senderName;
  final String text;

  _ParsedText({required this.senderName, required this.text});
}

class _RepeaterAckContext {
  final String contactKeyHex;
  final PathSelection selection;
  final int pathLength;
  final int messageBytes;
  Timer? timeout;

  _RepeaterAckContext({
    required this.contactKeyHex,
    required this.selection,
    required this.pathLength,
    required this.messageBytes,
  });
}

class _PendingCommandAck {
  final int commandCode;
  final String? channelSendQueueId;

  /// Completed with null for OK or with the error code for ERR, for a caller
  /// that waits on the reply. (#1026)
  final Completer<int?>? reply;

  _PendingCommandAck({
    required this.commandCode,
    this.channelSendQueueId,
    this.reply,
  });

  void answer(int? errCode) {
    final waiter = reply;
    if (waiter != null && !waiter.isCompleted) waiter.complete(errCode);
  }
}

/// A `0xC5` request waiting for its reply.
class _DeviceUiWaiter {
  _DeviceUiWaiter(this.surface, this.matches);
  final DeviceUiSurface surface;
  final bool Function(OffbandUiReply reply) matches;
  final Completer<OffbandUiReply?> completer = Completer();
}

/// How one pass of a slot push ended.
enum _SlotPush { committed, displaced, failed }

/// A BLE connect that Stop or a newer connect took over (#997).
class _ConnectSuperseded implements Exception {
  const _ConnectSuperseded();
}
