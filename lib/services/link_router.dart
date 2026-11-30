import 'package:flutter/foundation.dart';

import '../connector/meshcore_protocol.dart';
import '../models/channel.dart';
import '../models/contact.dart';
import '../utils/address_bar.dart';

/// A share link Offband can act on.
sealed class ShareLink {
  const ShareLink();

  /// What the link adds, for "Connect a radio to add ...", or null when the
  /// link does not say.
  String? get displayName;
}

class ChannelShareLink extends ShareLink {
  const ChannelShareLink(this.channel);
  final Channel channel;

  @override
  String get displayName => channel.name;
}

class ContactShareLink extends ShareLink {
  const ContactShareLink(this.uri, this.contact);

  /// The link as received. The add-contact dialog parses it again itself, so
  /// a link and a paste fill the dialog the same way.
  final String uri;
  final Contact contact;

  @override
  String get displayName => contact.name;
}

/// The older `meshcore://<signed advert hex>` form, which "Copy Advert to
/// Clipboard" still produces. The radio imports it as is, so it is carried
/// as bytes; the name is inside the signed advert and only the radio reads
/// it.
class AdvertShareLink extends ShareLink {
  const AdvertShareLink(this.advert);
  final Uint8List advert;

  @override
  String? get displayName => null;
}

// An advert is at least 98 bytes: key, timestamp, signature, flags. It fits
// in one radio packet, so anything past 255 bytes is not one.
final _advertLink = RegExp(r'^meshcore://((?:[0-9a-fA-F]{2}){98,255})$');

/// The hosts whose `/add/...` links are Offband share links. The app is
/// verified for both (#1309), so these open it instead of the browser.
const shareLinkHosts = {'offband.app', 'dev.offband.app'};

/// The `meshcore://` twin of an `https://offband.app/add/channel#...` or
/// `/add/contact#...` link, or null if [raw] is not one (#1309).
///
/// The fields sit after `#`, which browsers never send to the server, so a
/// channel secret stays out of the server's logs. They are the same fields
/// as the `meshcore://` link's query, so one parser reads both.
String? meshcoreFormOf(String raw) {
  final uri = Uri.tryParse(raw.trim());
  if (uri == null || !_isShareAddress(uri)) return null;
  final path = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (path.length != 2) return null;
  if (path[1] != 'channel' && path[1] != 'contact') return null;
  if (uri.query.isNotEmpty || uri.fragment.isEmpty) return null;
  return 'meshcore://${path[1]}/add?${uri.fragment}';
}

/// True for any `https://offband.app/add/...` address, well formed or not.
bool _isShareAddress(Uri uri) =>
    uri.scheme.toLowerCase() == 'https' &&
    !uri.hasPort &&
    shareLinkHosts.contains(uri.host.toLowerCase()) &&
    uri.pathSegments.where((s) => s.isNotEmpty).firstOrNull == 'add';

/// Parses [raw] into a link Offband can add, or null if it is not one.
ShareLink? parseShareLink(String raw) {
  final trimmed = meshcoreFormOf(raw) ?? raw.trim();
  final channel = Channel.fromShareUri(trimmed);
  if (channel != null) return ChannelShareLink(channel);
  final contact = Contact.fromShareUri(trimmed);
  if (contact != null) return ContactShareLink(trimmed, contact);
  final advert = _advertLink.firstMatch(trimmed);
  if (advert != null) return AdvertShareLink(hex2Uint8List(advert[1]!));
  return null;
}

/// The one place a share link goes, wherever it came from: a tap in a
/// message, the OS, the web client's address bar (#1289).
///
/// A link is never acted on here. It is held until the app can show its
/// confirmation, and `LinkRouterHost` shows it. Only the latest link is held,
/// and only in memory: an old link must not pop up days later.
class LinkRouter extends ChangeNotifier {
  LinkRouter({void Function()? clearAddressLink})
    : _clearAddressLink = clearAddressLink ?? clearShareLinkFromAddressBar;

  final void Function() _clearAddressLink;
  ShareLink? _pending;
  bool _pendingAnnounced = false;
  String? _rejected;

  ShareLink? get pending => _pending;

  /// True once the user has been told the pending link is waiting for a
  /// radio, so the message is shown once per link, not on every change.
  bool get pendingAnnounced => _pendingAnnounced;

  /// Takes a link from any source. Returns false if it is not one Offband
  /// can add; the host then tells the user so.
  bool handle(String raw) {
    final link = parseShareLink(raw);
    if (link == null) {
      _rejected = raw;
    } else {
      _pending = link;
      _pendingAnnounced = false;
    }
    notifyListeners();
    return link != null;
  }

  /// Takes a link the OS opened the app with (#1291). Only share links are
  /// acted on: the OS also reports ordinary launches, and on web the page's
  /// own address arrives as the "initial link", neither of which is the
  /// user asking to add anything, so they are ignored rather than reported.
  ///
  /// An offband.app `/add/...` address is a share link even when its fields
  /// are missing or broken, so that is reported. On web it is the page's own
  /// address: once read, it is cleared from the address bar so a reload
  /// does not ask again (#1309).
  void handleFromOs(Uri uri) {
    if (uri.scheme.toLowerCase() == 'meshcore') {
      handle(uri.toString());
    } else if (_isShareAddress(uri)) {
      handle(uri.toString());
      _clearAddressLink();
    }
  }

  /// The pending link if its confirmation can be shown now, removing it.
  ///
  /// Adding anything needs a connected radio. A channel also waits for the
  /// channel table to settle: right after connecting, the connector empties
  /// its channel list while it syncs, so a duplicate check would miss a
  /// channel the radio already has, and the slot picker would refuse.
  ShareLink? takeIfReady({
    required bool connected,
    required bool channelTableBusy,
  }) {
    final link = _pending;
    if (link == null || !connected) return null;
    if (link is ChannelShareLink && channelTableBusy) return null;
    _pending = null;
    _pendingAnnounced = false;
    return link;
  }

  void markPendingAnnounced() => _pendingAnnounced = true;

  /// The last link that could not be parsed, removing it.
  String? takeRejected() {
    final rejected = _rejected;
    _rejected = null;
    return rejected;
  }
}
