import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../storage/usb_port_name_store.dart';
import '../utils/app_logger.dart';
import '../utils/platform_info.dart';
import '../utils/usb_port_labels.dart';
import '../widgets/app_bar_title.dart';
import '../helpers/snack_bar_builder.dart';
import 'channels_screen.dart';
import 'scanner_screen.dart';
import 'tcp_screen.dart';

class UsbScreen extends StatefulWidget {
  /// When set, the screen connects to this port as soon as it lists it: the
  /// last-radio card's Reconnect (#1421).
  final String? reconnectPort;

  const UsbScreen({super.key, this.reconnectPort});

  @override
  State<UsbScreen> createState() => _UsbScreenState();
}

class _UsbScreenState extends State<UsbScreen> {
  final List<String> _ports = <String>[];
  bool _isLoadingPorts = true;
  bool _navigatedToChannels = false;
  bool _didScheduleInitialLoad = false;
  bool _reconnectTried = false;
  Map<String, UsbPortName> _portNames = UsbPortNameStore.load();
  Timer? _hotPlugTimer;
  late final MeshCoreConnector _connector;
  late final VoidCallback _connectionListener;

  bool get _supportsHotPlug =>
      PlatformInfo.isWindows || PlatformInfo.isLinux || PlatformInfo.isMacOS;

  @override
  void initState() {
    super.initState();
    _connector = context.read<MeshCoreConnector>();
    _connectionListener = () {
      if (!mounted) return;
      if (_connector.state == MeshCoreConnectionState.disconnected) {
        _navigatedToChannels = false;
      }
      if (_connector.state == MeshCoreConnectionState.connected &&
          _connector.isUsbTransportConnected &&
          !_navigatedToChannels) {
        _navigatedToChannels = true;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ChannelsScreen()),
        );
      }
    };
    _connector.addListener(_connectionListener);
    _startHotPlugTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _connector.setUsbRequestPortLabel(context.l10n.usbScreenStatus);
    _connector.setUsbFallbackDeviceName(context.l10n.usbFallbackDeviceName);
    if (!_didScheduleInitialLoad) {
      _didScheduleInitialLoad = true;
      unawaited(_loadPorts());
    }
  }

  @override
  void dispose() {
    _hotPlugTimer?.cancel();
    _hotPlugTimer = null;
    _connector.removeListener(_connectionListener);
    if (!_navigatedToChannels &&
        _connector.activeTransport == MeshCoreTransportType.usb &&
        _connector.state != MeshCoreConnectionState.disconnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_connector.disconnect(manual: true));
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FitAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: AppBarTitle(context.l10n.usbScreenTitle),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: Consumer<MeshCoreConnector>(
          builder: (context, connector, child) {
            return Column(
              children: [
                _buildStatusBar(context, connector),
                Expanded(child: _buildPortList(context, connector)),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: Consumer<MeshCoreConnector>(
        builder: (context, connector, child) {
          final isLoading = _isLoadingPorts;
          final showBle = true;
          final showTcp = !PlatformInfo.isWeb;

          return SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (showTcp)
                    FloatingActionButton.extended(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const TcpScreen()),
                        );
                      },
                      heroTag: 'usb_tcp_action',
                      extendedPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      icon: const Icon(Icons.lan),
                      label: Text(context.l10n.connectionChoiceTcpLabel),
                    ),
                  if (showTcp && showBle) const SizedBox(width: 12),
                  if (showBle)
                    FloatingActionButton.extended(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const ScannerScreen(),
                          ),
                        );
                      },
                      heroTag: 'usb_ble_action',
                      extendedPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      icon: const Icon(Icons.bluetooth),
                      label: Text(context.l10n.connectionChoiceBluetoothLabel),
                    ),
                  if ((showTcp || showBle) && !_supportsHotPlug)
                    const SizedBox(width: 12),
                  if (!_supportsHotPlug)
                    FloatingActionButton.extended(
                      onPressed: isLoading ? null : _loadPorts,
                      heroTag: 'usb_refresh_action',
                      extendedPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      icon: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.usb),
                      label: Text(context.l10n.scanner_scan),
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
    final l10n = context.l10n;
    String statusText;
    Color statusColor;

    if (_isLoadingPorts) {
      statusText = l10n.usbStatus_searching;
      statusColor = Colors.blue;
    } else if (connector.isUsbTransportConnected) {
      switch (connector.state) {
        case MeshCoreConnectionState.connected:
          statusText = l10n.scanner_connectedTo(
            connector.activeUsbPortDisplayLabel ?? 'USB',
          );
          statusColor = Colors.green;
        case MeshCoreConnectionState.disconnecting:
          statusText = l10n.scanner_disconnecting;
          statusColor = Colors.orange;
        default:
          statusText = l10n.usbStatus_notConnected;
          statusColor = Colors.grey;
      }
    } else if (connector.state == MeshCoreConnectionState.connecting &&
        connector.activeTransport == MeshCoreTransportType.usb) {
      statusText = l10n.usbStatus_connecting;
      statusColor = Colors.orange;
    } else {
      statusText = l10n.usbStatus_notConnected;
      statusColor = Colors.grey;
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
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortList(BuildContext context, MeshCoreConnector connector) {
    final l10n = context.l10n;

    if (_isLoadingPorts) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.usb, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              l10n.usbStatus_searching,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    if (_ports.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.usb, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              l10n.usbScreenEmptyState,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    final isConnecting =
        connector.state == MeshCoreConnectionState.connecting &&
        connector.activeTransport == MeshCoreTransportType.usb;

    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: _ports.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final port = _ports[index];
        final rawName = normalizeUsbPortName(port);
        final isWebPort = rawName.startsWith('web:');
        final saved = isWebPort ? null : _portNames[rawName];
        final title = saved?.userName ?? friendlyUsbPortName(port);
        final subtitle = [
          if (rawName != title && !isWebPort) rawName,
          if (saved?.userName == null &&
              saved?.lastRadio != null &&
              saved?.lastRadio != title)
            l10n.usbPort_lastSeen(saved!.lastRadio!),
        ].join(' · ');

        return ListTile(
          leading: const Icon(Icons.usb),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: subtitle.isEmpty ? null : Text(subtitle),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isWebPort)
                IconButton(
                  tooltip: l10n.usbPort_rename(rawName),
                  icon: const Icon(Icons.edit_outlined),
                  // A connect that finishes under the dialog would replace
                  // the dialog, not this screen.
                  onPressed: isConnecting
                      ? null
                      : () => _renamePort(rawName, saved),
                ),
              ElevatedButton(
                onPressed: isConnecting ? null : () => _connectPort(port),
                child: Text(l10n.common_connect),
              ),
            ],
          ),
          onTap: isConnecting ? null : () => _connectPort(port),
        );
      },
    );
  }

  Future<void> _renamePort(String port, UsbPortName? saved) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _PortNameDialog(port: port, saved: saved),
    );
    if (name == null) return;
    final names = await UsbPortNameStore.setUserName(port, name);
    if (mounted) setState(() => _portNames = names);
  }

  void _startHotPlugTimer() {
    if (!_supportsHotPlug) return;
    _hotPlugTimer?.cancel();
    _hotPlugTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _pollHotPlug();
    });
  }

  Future<void> _pollHotPlug() async {
    if (_isLoadingPorts) return;
    if (!mounted) return;
    // Don't poll while connecting or connected, unless that is only an
    // automatic BLE retry the user can preempt from this screen (#997).
    if (_connector.state != MeshCoreConnectionState.disconnected &&
        !_connector.isAutoReconnecting) {
      return;
    }
    try {
      final ports = await _connector.listUsbPorts();
      if (!mounted) return;
      final added = ports.where((p) => !_ports.contains(p)).toList();
      final removed = _ports.where((p) => !ports.contains(p)).toList();
      if (added.isEmpty && removed.isEmpty) return;
      setState(() {
        _ports
          ..clear()
          ..addAll(ports);
        _portNames = UsbPortNameStore.load();
      });
    } catch (_) {
      // Silent, hot-plug failures are non-critical.
    }
  }

  Future<void> _loadPorts() async {
    if (!mounted) return;
    _connector.setUsbRequestPortLabel(context.l10n.usbScreenStatus);

    setState(() {
      _isLoadingPorts = true;
    });

    try {
      final ports = await _connector.listUsbPorts();
      if (!mounted) return;
      setState(() {
        _ports
          ..clear()
          ..addAll(ports);
        _portNames = UsbPortNameStore.load();
        _isLoadingPorts = false;
      });
      _reconnectSavedPort(ports);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _ports.clear();
        _isLoadingPorts = false;
      });
      _showError(error);
    }
  }

  /// Once, on the first listing: connect to the saved port if it is there,
  /// otherwise say so and leave the list to choose from. Never opens a port
  /// that isn't listed.
  void _reconnectSavedPort(List<String> ports) {
    final saved = widget.reconnectPort;
    if (saved == null || _reconnectTried) return;
    _reconnectTried = true;
    final match = ports
        .where((p) => normalizeUsbPortName(p) == saved)
        .firstOrNull;
    if (match != null) {
      unawaited(_connectPort(match));
      return;
    }
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.lastRadio_portMissingOnOpen(saved)),
      persist: true,
    );
  }

  Future<void> _connectPort(String port) async {
    // An automatic BLE retry yields to this connect (#997). Anything else
    // that holds the connection is said out loud, never dropped silently.
    if (_connector.state != MeshCoreConnectionState.disconnected &&
        !_connector.isAutoReconnecting) {
      appLogger.warn(
        'Connect tap for $port ignored: connection is ${_connector.state}',
        tag: 'UsbScreen',
      );
      showDismissibleSnackBar(context, content: Text(context.l10n.connectBusy));
      return;
    }

    final rawPortName = normalizeUsbPortName(port);
    appLogger.info(
      'Connect tapped for $port (raw: $rawPortName)',
      tag: 'UsbScreen',
    );

    try {
      await _connector.connectUsb(portName: rawPortName);
    } catch (error, stackTrace) {
      appLogger.error(
        'Connect failed for $rawPortName: $error\n$stackTrace',
        tag: 'UsbScreen',
      );
      if (!mounted) return;
      _showError(error);
      unawaited(_loadPorts());
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    showDismissibleSnackBar(
      context,
      content: Text(_friendlyErrorMessage(error)),
      backgroundColor: Colors.red,
    );
  }

  String _friendlyErrorMessage(Object error) {
    final l10n = context.l10n;

    if (error is PlatformException) {
      switch (error.code) {
        case 'usb_permission_denied':
          return l10n.usbErrorPermissionDenied;
        case 'usb_device_missing':
        case 'usb_device_detached':
          return l10n.usbErrorDeviceMissing;
        case 'usb_invalid_port':
          return l10n.usbErrorInvalidPort;
        case 'usb_busy':
          return l10n.usbErrorBusy;
        case 'usb_not_connected':
          return l10n.usbErrorNotConnected;
        case 'usb_open_failed':
        case 'usb_driver_missing':
          return l10n.usbErrorOpenFailed;
        case 'usb_connect_failed':
          return l10n.usbErrorConnectFailed;
      }
    }

    if (error is UnsupportedError) {
      return l10n.usbErrorUnsupported;
    }

    if (error is StateError) {
      final msg = error.message;
      if (msg.contains('already active')) return l10n.usbErrorAlreadyActive;
      if (msg.contains('No USB serial device selected')) {
        return l10n.usbErrorNoDeviceSelected;
      }
      if (msg.contains('not open') || msg.contains('closed')) {
        return l10n.usbErrorPortClosed;
      }
      if (msg.contains('Timed out')) return l10n.usbErrorConnectTimedOut;
      if (msg.contains('Failed to open')) return l10n.usbErrorOpenFailed;
    }

    if (error is TimeoutException) {
      return l10n.usbErrorConnectTimedOut;
    }

    return error.toString();
  }
}

/// Names a USB port (#1423). Pops the new name, '' to clear it, or null.
/// Owns its controller, so the closing animation never builds a disposed one.
class _PortNameDialog extends StatefulWidget {
  final String port;
  final UsbPortName? saved;

  const _PortNameDialog({required this.port, required this.saved});

  @override
  State<_PortNameDialog> createState() => _PortNameDialogState();
}

class _PortNameDialogState extends State<_PortNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.saved?.userName ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lastRadio = widget.saved?.lastRadio;
    return AlertDialog(
      title: Text(l10n.usbPort_rename(widget.port)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: lastRadio ?? l10n.usbPort_nameHint,
          helperText: lastRadio == null
              ? null
              : l10n.usbPort_lastSeen(lastRadio),
        ),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.common_cancel),
        ),
        if (widget.saved?.userName != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop(''),
            child: Text(l10n.common_clear),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.common_save),
        ),
      ],
    );
  }
}
