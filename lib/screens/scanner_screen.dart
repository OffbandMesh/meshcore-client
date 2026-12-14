import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/platform_info.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../models/last_connection.dart';
import '../services/linux_ble_error_classifier.dart';
import '../utils/app_logger.dart';
import '../utils/usb_port_labels.dart';
import '../widgets/app_bar_title.dart';
import '../widgets/battery_optimization_banner.dart';
import '../widgets/device_tile.dart';
import '../widgets/last_radio_card.dart';
import '../helpers/snack_bar_builder.dart';
import 'channels_screen.dart';
import 'settings/app_only_settings_screen.dart';
import 'tcp_screen.dart';
import 'usb_screen.dart';

/// Screen for scanning and connecting to MeshCore devices
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _changedNavigation = false;

  /// Re-entrancy guard for routing into the app. Distinct from
  /// [_changedNavigation], which records that we entered at least once and
  /// gates the disconnect-on-dispose cleanup.
  bool _routingIntoApp = false;
  late final MeshCoreConnector _connector;
  late final VoidCallback _connectionListener;
  BluetoothAdapterState _bluetoothState = BluetoothAdapterState.unknown;
  late StreamSubscription<BluetoothAdapterState> _bluetoothStateSubscription;
  bool _savedUsbPortMissing = false;
  Timer? _usbPortPoll;

  @override
  void initState() {
    super.initState();
    _connector = Provider.of<MeshCoreConnector>(context, listen: false);

    _connectionListener = () {
      final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;
      if (_connector.state == MeshCoreConnectionState.disconnected) {
        _changedNavigation = false;
        unawaited(_checkSavedUsbPort());
      } else if (_connector.state == MeshCoreConnectionState.connected &&
          isCurrentRoute &&
          !_routingIntoApp) {
        // Route in whenever this screen is showing while connected, not just
        // on the first connect. Otherwise landing back here with a live
        // connection is a dead end: Connect does nothing, because there is
        // nothing left to connect.
        //
        // Deliberately transport-agnostic. This was bluetooth-only, which left
        // the same dead end for USB and TCP users, who cannot connect their way
        // out of it either. The first-connect path for those transports is not
        // affected: their own screen sits on top while connecting, so
        // isCurrentRoute is false here and they still navigate themselves.
        _routeIntoApp();
      }
    };

    _connector.addListener(_connectionListener);
    unawaited(_checkSavedUsbPort());
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _maybeReconnectAtLaunch(),
    );

    _bluetoothStateSubscription = FlutterBluePlus.adapterState.listen(
      (state) {
        if (mounted) {
          setState(() {
            _bluetoothState = state;
          });
          // Cancel scan if Bluetooth turns off while scanning
          if (state != BluetoothAdapterState.on) {
            unawaited(_connector.stopScan());
          }
        }
      },
      onError: (Object e) {
        appLogger.warn('Adapter state stream error: $e', tag: 'ScannerScreen');
      },
    );
  }

  void _routeIntoApp() {
    _changedNavigation = true;
    _routingIntoApp = true;
    if (mounted) {
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (context) => const ChannelsScreen()))
          .then((_) {
            if (mounted) _routingIntoApp = false;
          });
    }
  }

  /// App-level settings, reachable with no radio so a user whose radio will
  /// not connect can still share the log (#693).
  Future<void> _openAppSettings() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AppOnlySettingsScreen()));
    // A connection that completed while settings were open routed nowhere,
    // because this screen was not the current route. Route in now, as the
    // connection listener would have, and under the same condition: only if
    // this screen is current again, not covered by some other route. The
    // settings route is already out of the "present" set by the time its
    // future completes, so it does not count against that check.
    if (mounted &&
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        _connector.state == MeshCoreConnectionState.connected &&
        !_routingIntoApp) {
      _routeIntoApp();
    }
  }

  @override
  void dispose() {
    _connector.removeListener(_connectionListener);
    _usbPortPoll?.cancel();
    unawaited(_bluetoothStateSubscription.cancel());
    if (!_changedNavigation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_connector.disconnect(manual: true));
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      appBar: FitAppBar(
        leading: canPop
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  appLogger.info('Back button pressed', tag: 'ScannerScreen');
                  Navigator.of(context).maybePop();
                },
              )
            : null,
        title: AppBarTitle(context.l10n.scanner_title),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: context.l10n.settings_title,
            onPressed: _openAppSettings,
          ),
        ],
      ),
      body: BatteryOptimizationBanner(
        child: SafeArea(
          top: false,
          child: Consumer<MeshCoreConnector>(
            builder: (context, connector, child) {
              return Column(
                children: [
                  // Bluetooth off warning
                  if (_bluetoothState == BluetoothAdapterState.off)
                    _bluetoothOffWarning(context),

                  // Unconfirmed BLE release: the OS never confirmed the last
                  // disconnect, so this device may still hold the radio and
                  // keep it from advertising (#689). Persistent until
                  // dismissed, per the error-visibility standard.
                  if (connector.bleReleaseUnconfirmed)
                    _bleReleaseWarning(context, connector),

                  // Status bar
                  _buildStatusBar(context, connector),

                  // Capped and scrollable, so large text can't push the
                  // device list off the screen.
                  if (_offersLastRadio(connector))
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                      ),
                      child: SingleChildScrollView(
                        child: _buildLastRadioCard(context, connector),
                      ),
                    ),

                  // Device list
                  Expanded(child: _buildDeviceList(context, connector)),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: Consumer<MeshCoreConnector>(
        builder: (context, connector, child) {
          final isScanning =
              connector.state == MeshCoreConnectionState.scanning;
          final isBluetoothOff = _bluetoothState == BluetoothAdapterState.off;
          final usbSupported = PlatformInfo.supportsUsbSerial;
          final tcpSupported = !PlatformInfo.isWeb;

          return SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (usbSupported)
                    FloatingActionButton.extended(
                      onPressed: () {
                        appLogger.info(
                          'USB selected, opening UsbScreen',
                          tag: 'ScannerScreen',
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const UsbScreen()),
                        );
                      },
                      heroTag: 'scanner_usb_action',
                      icon: const Icon(Icons.usb),
                      label: Text(context.l10n.connectionChoiceUsbLabel),
                    ),
                  if (usbSupported) const SizedBox(width: 12),
                  if (tcpSupported)
                    FloatingActionButton.extended(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const TcpScreen()),
                        );
                      },
                      heroTag: 'scanner_tcp_action',
                      icon: const Icon(Icons.lan),
                      label: Text(context.l10n.connectionChoiceTcpLabel),
                    ),
                  if (tcpSupported) const SizedBox(width: 12),
                  FloatingActionButton.extended(
                    heroTag: 'scanner_ble_action',
                    onPressed: isBluetoothOff
                        ? null
                        : () {
                            if (isScanning) {
                              connector.stopScan();
                            } else {
                              unawaited(
                                connector.startScan().catchError((Object e) {
                                  _reportScanFailure(e);
                                }),
                              );
                            }
                          },
                    icon: isScanning
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.bluetooth_searching),
                    label: Text(
                      isScanning
                          ? context.l10n.scanner_stop
                          : context.l10n.scanner_scan,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBar(BuildContext context, MeshCoreConnector connector) {
    String statusText;
    Color statusColor;

    final l10n = context.l10n;
    switch (connector.state) {
      case MeshCoreConnectionState.scanning:
        statusText = l10n.scanner_scanning;
        statusColor = Colors.blue;
        break;
      case MeshCoreConnectionState.connecting:
        statusText = l10n.scanner_connecting;
        statusColor = Colors.orange;
        break;
      case MeshCoreConnectionState.connected:
        statusText = l10n.scanner_connectedTo(connector.deviceDisplayName);
        statusColor = Colors.green;
        break;
      case MeshCoreConnectionState.disconnecting:
        statusText = l10n.scanner_disconnecting;
        statusColor = Colors.orange;
        break;
      case MeshCoreConnectionState.disconnected:
        statusText = l10n.scanner_notConnected;
        statusColor = Colors.grey;
        break;
    }

    // An automatic retry, or one that gave up, says so and offers a way out,
    // rather than a bare "Connecting..." nobody can stop (#997).
    final target = connector.autoReconnectTargetName ?? '';
    Widget? action;
    if (connector.isAutoReconnecting) {
      statusText = l10n.scanner_reconnecting(
        target,
        connector.autoReconnectAttempt,
        connector.autoReconnectMaxAttempts,
      );
      statusColor = Colors.orange;
      action = TextButton(
        onPressed: connector.stopAutoReconnect,
        child: Text(l10n.common_stop),
      );
    } else if (connector.autoReconnectGaveUp &&
        connector.state == MeshCoreConnectionState.disconnected) {
      statusText = l10n.scanner_reconnectGaveUp(target);
      statusColor = Colors.red;
      // The last-radio card's Reconnect is the one control when it shows, so
      // there is never a Retry and a Reconnect side by side (#1421).
      if (!_offersLastRadio(connector)) {
        action = TextButton(
          onPressed: connector.retryLastDevice,
          child: Text(l10n.common_retry),
        );
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: statusColor.withValues(alpha: 0.1),
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: statusColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              statusText,
              style: TextStyle(color: statusColor, fontWeight: FontWeight.w500),
            ),
          ),
          ?action,
        ],
      ),
    );
  }

  /// Whether the saved radio can be offered here: there is one, nothing is
  /// connected, and this platform has its transport (#1421).
  bool _offersLastRadio(MeshCoreConnector connector) {
    final record = connector.lastConnection;
    if (record == null) return false;
    if (connector.state == MeshCoreConnectionState.connected) return false;
    return switch (record.transport) {
      MeshCoreTransportType.bluetooth => true,
      MeshCoreTransportType.tcp => !PlatformInfo.isWeb,
      MeshCoreTransportType.usb => PlatformInfo.supportsUsbSerial,
    };
  }

  /// Native only: the web lists only the ports the user has granted, by
  /// label, so a saved port name can't be matched there.
  bool get _checksUsbPorts => !PlatformInfo.isWeb;

  /// Re-checks the saved USB port while it is offered, so plugging the radio
  /// in clears the "not plugged in" note without leaving this screen.
  void _pollSavedUsbPort() {
    _usbPortPoll ??= Timer.periodic(const Duration(seconds: 3), (_) {
      if (_connector.state == MeshCoreConnectionState.disconnected) {
        unawaited(_checkSavedUsbPort());
      }
    });
  }

  Future<void> _checkSavedUsbPort() async {
    final record = _connector.lastConnection;
    if (record == null ||
        record.transport != MeshCoreTransportType.usb ||
        !_checksUsbPorts) {
      _usbPortPoll?.cancel();
      _usbPortPoll = null;
      return;
    }
    _pollSavedUsbPort();
    try {
      final ports = await _connector.listUsbPorts();
      final present = ports.map(normalizeUsbPortName).contains(record.deviceId);
      if (mounted) setState(() => _savedUsbPortMissing = !present);
    } catch (e) {
      appLogger.warn('USB port check failed: $e', tag: 'ScannerScreen');
      if (mounted) setState(() => _savedUsbPortMissing = false);
    }
  }

  Widget _buildLastRadioCard(
    BuildContext context,
    MeshCoreConnector connector,
  ) {
    final record = connector.lastConnection!;
    final busy =
        connector.isAutoReconnecting ||
        connector.state == MeshCoreConnectionState.connecting ||
        connector.state == MeshCoreConnectionState.disconnecting;
    final bluetoothOff =
        record.transport == MeshCoreTransportType.bluetooth &&
        _bluetoothState == BluetoothAdapterState.off;
    return LastRadioCard(
      record: record,
      reconnectEnabled: !busy && !bluetoothOff,
      portMissing:
          record.transport == MeshCoreTransportType.usb && _savedUsbPortMissing,
      onReconnect: () => _reconnectLastRadio(context, connector, record),
      onForget: () => unawaited(connector.forgetLastConnection()),
      autoReconnect: _canReconnectAtLaunch(record)
          ? connector.autoReconnectLastRadio
          : null,
      onAutoReconnectChanged: (value) =>
          unawaited(connector.setAutoReconnectLastRadio(value)),
    );
  }

  /// Chrome connects only to a Bluetooth device the user picks, so the web
  /// can't reconnect one by itself.
  bool _canReconnectAtLaunch(LastConnection record) =>
      !(PlatformInfo.isWeb &&
          record.transport == MeshCoreTransportType.bluetooth);

  /// One attempt when the app opens, if the user turned it on (#1421). A
  /// failure shows its usual error and leaves the connect screen to choose.
  void _maybeReconnectAtLaunch() {
    if (!mounted || !_connector.takeLaunchReconnect()) return;
    final record = _connector.lastConnection!;
    if (!_offersLastRadio(_connector) || !_canReconnectAtLaunch(record)) {
      return;
    }
    appLogger.info('Reconnecting to the last radio at launch', tag: 'Scanner');
    _reconnectLastRadio(context, _connector, record);
  }

  void _reconnectLastRadio(
    BuildContext context,
    MeshCoreConnector connector,
    LastConnection record,
  ) {
    appLogger.info(
      'Reconnect to last radio over ${record.transport.name}',
      tag: 'ScannerScreen',
    );
    switch (record.transport) {
      case MeshCoreTransportType.bluetooth:
        if (PlatformInfo.isWeb) {
          // Chrome only connects to a device the user picks in its chooser.
          unawaited(
            connector.startScan().catchError((Object e) {
              _reportScanFailure(e);
            }),
          );
        } else {
          unawaited(
            _connectBleDevice(
              context,
              connector,
              BluetoothDevice.fromId(record.deviceId!),
              record.radioName,
            ),
          );
        }
      case MeshCoreTransportType.tcp:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TcpScreen(
              reconnectHost: record.tcpHost,
              reconnectPort: record.tcpPort,
            ),
          ),
        );
      case MeshCoreTransportType.usb:
        _openUsbScreen(reconnectPort: _checksUsbPorts ? record.deviceId : null);
    }
  }

  void _openUsbScreen({String? reconnectPort}) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => UsbScreen(reconnectPort: reconnectPort),
          ),
        )
        .then((_) => _checkSavedUsbPort());
  }

  Widget _buildDeviceList(BuildContext context, MeshCoreConnector connector) {
    if (connector.scanResults.isEmpty) {
      // Scrolls rather than overflowing when the last-radio card and large
      // text leave it little room (#1421).
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bluetooth, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                connector.state == MeshCoreConnectionState.scanning
                    ? context.l10n.scanner_searchingDevices
                    : context.l10n.scanner_tapToScan,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    // #570/#809: split the list. A live advertiser, or an OS-connected device
    // whose name looks like a radio, lists normally. Other OS-connected
    // devices (a paired watch/PC the systemDevices merge surfaces, kept so a
    // never-handshaked radio is never hidden, #49) go in a collapsed
    // "Connected to this phone" group with an honest badge, still attachable.
    final main = <ScanResult>[];
    final otherConnected = <ScanResult>[];
    for (final result in connector.scanResults) {
      final id = result.device.remoteId.str;
      final adv = result.advertisementData.advName;
      final name = adv.isNotEmpty ? adv : result.device.platformName;
      if (connector.isSystemConnected(id) &&
          !connector.looksLikeRadioName(name)) {
        otherConnected.add(result);
      } else {
        main.add(result);
      }
    }

    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final result in main) ...[
          DeviceTile(
            scanResult: result,
            systemConnected: connector.isSystemConnected(
              result.device.remoteId.str,
            ),
            onTap: () => _connectToDevice(context, connector, result),
          ),
          const Divider(),
        ],
        if (otherConnected.isNotEmpty)
          ExpansionTile(
            leading: const Icon(Icons.devices_other),
            title: Text(
              context.l10n.scanner_connectedToPhone(otherConnected.length),
            ),
            subtitle: Text(context.l10n.scanner_connectedToPhoneHint),
            initiallyExpanded: false,
            children: [
              for (final result in otherConnected)
                DeviceTile(
                  scanResult: result,
                  systemConnected: true,
                  onTap: () => _connectToDevice(context, connector, result),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _connectToDevice(
    BuildContext context,
    MeshCoreConnector connector,
    ScanResult result,
  ) {
    // Prefer the live advertised name over the cached platformName. (#189)
    final adv = result.advertisementData.advName;
    final name = adv.isNotEmpty ? adv : result.device.platformName;
    return _connectBleDevice(context, connector, result.device, name);
  }

  Future<void> _connectBleDevice(
    BuildContext context,
    MeshCoreConnector connector,
    BluetoothDevice device,
    String name,
  ) async {
    try {
      await connector.connect(
        device,
        displayName: name,
        linuxPairingPinProvider: PlatformInfo.isLinux
            ? () async {
                if (!context.mounted) return null;
                return _promptLinuxPairingPin(context, name);
              }
            : null,
      );
    } catch (e) {
      final errorText = e.toString();
      final suppressTransientLinuxConnectError =
          PlatformInfo.isLinux &&
          connector.isAutoReconnectScheduled &&
          isLinuxBleConnectFailureText(errorText);
      if (suppressTransientLinuxConnectError) {
        appLogger.info(
          'Suppressing transient Linux connect error while auto-reconnect is active: $e',
          tag: 'ScannerScreen',
        );
        return;
      }
      // Never show a raw exception to the user (#522/#698): the full detail
      // goes to the log, the snackbar gets a plain-language message and
      // persists until dismissed.
      appLogger.error('Connect failed: $e', tag: 'ScannerScreen');
      if (context.mounted) {
        showDismissibleSnackBar(
          context,
          content: Text(
            context.l10n.scanner_connectionFailed(_describeConnectError(e)),
          ),
          backgroundColor: Colors.red,
          persist: true,
        );
      }
    }
  }

  /// A scan that cannot start must say so (#1033). It used to be logged only,
  /// so a phone with Location off showed nothing while every tap failed. The
  /// detail goes to the log; the user gets a plain-language message that
  /// stays until dismissed. Scan stays pressable: a later tap tries again.
  void _reportScanFailure(Object e) {
    appLogger.error('Scan failed: $e', tag: 'ScannerScreen');
    if (!mounted) return;
    showDismissibleSnackBar(
      context,
      content: Text(_describeScanError(e)),
      backgroundColor: Colors.red,
      persist: true,
    );
  }

  /// On Android 11 and below the BLE plugin refuses to scan while system
  /// Location is off, with this exact message
  /// (`FlutterBluePlusPlugin.java:505-507`). Anything else, including a
  /// reworded plugin message, gets the generic text rather than nothing.
  String _describeScanError(Object e) {
    final l10n = context.l10n;
    if (e is PlatformException &&
        e.code == 'startScan' &&
        (e.message ?? '').contains('Location services are required')) {
      return l10n.scanner_scanFailedLocationOff;
    }
    return l10n.scanner_scanFailedGeneric;
  }

  String _describeConnectError(Object e) {
    final l10n = context.l10n;
    if (e is FlutterBluePlusException && e.code == 133) {
      return l10n.scanner_connectFailedTransient;
    }
    if (e is TimeoutException ||
        (e is FlutterBluePlusException && e.function == 'connect')) {
      return l10n.scanner_connectFailedTimeout;
    }
    return l10n.scanner_connectFailedGeneric;
  }

  Future<String?> _promptLinuxPairingPin(
    BuildContext context,
    String deviceName,
  ) async {
    final l10n = context.l10n;
    var pinValue = '';
    var obscure = true;
    appLogger.info(
      'Showing Linux BLE pairing PIN prompt for $deviceName',
      tag: 'ScannerScreen',
    );
    final pin = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(l10n.scanner_linuxPairingPinTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.scanner_linuxPairingPinPrompt(deviceName)),
                    const SizedBox(height: 12),
                    TextField(
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      obscureText: obscure,
                      enableSuggestions: false,
                      autocorrect: false,
                      onChanged: (value) {
                        pinValue = value.trim();
                      },
                      onSubmitted: (value) {
                        Navigator.of(dialogContext).pop(value.trim());
                      },
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                          onPressed: () {
                            setDialogState(() {
                              obscure = !obscure;
                            });
                          },
                          icon: Icon(
                            obscure ? Icons.visibility : Icons.visibility_off,
                          ),
                          tooltip: obscure
                              ? l10n.scanner_linuxPairingShowPin
                              : l10n.scanner_linuxPairingHidePin,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(null),
                  child: Text(l10n.common_cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(pinValue),
                  child: Text(l10n.common_connect),
                ),
              ],
            );
          },
        );
      },
    );
    if (pin == null) {
      appLogger.info(
        'Linux BLE pairing PIN prompt cancelled for $deviceName',
        tag: 'ScannerScreen',
      );
      return null;
    }
    appLogger.info(
      'Linux BLE pairing PIN prompt completed for $deviceName',
      tag: 'ScannerScreen',
    );
    return pin;
  }

  Widget _bleReleaseWarning(BuildContext context, MeshCoreConnector connector) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: errorColor.withValues(alpha: 0.15),
      child: Row(
        children: [
          Icon(Icons.bluetooth_connected, size: 24, color: errorColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.scanner_bleReleaseWarning,
                  style: TextStyle(
                    color: errorColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.scanner_bleReleaseWarningMessage,
                  style: TextStyle(
                    color: errorColor.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: connector.clearBleReleaseWarning,
            child: Text(context.l10n.common_ok),
          ),
        ],
      ),
    );
  }

  Widget _bluetoothOffWarning(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: errorColor.withValues(alpha: 0.15),
      child: Row(
        children: [
          Icon(Icons.bluetooth_disabled, size: 24, color: errorColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.scanner_bluetoothOff,
                  style: TextStyle(
                    color: errorColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.scanner_bluetoothOffMessage,
                  style: TextStyle(
                    color: errorColor.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (PlatformInfo.isAndroid)
            TextButton(
              onPressed: () => FlutterBluePlus.turnOn(),
              child: Text(context.l10n.scanner_enableBluetooth),
            ),
        ],
      ),
    );
  }
}
