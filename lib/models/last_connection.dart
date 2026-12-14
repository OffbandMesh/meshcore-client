import '../connector/meshcore_connector.dart' show MeshCoreTransportType;

/// The radio the app last connected to, saved so a fresh launch can offer it
/// again (#1421). Written only once the radio has answered with its identity.
class LastConnection {
  final MeshCoreTransportType transport;

  /// Bluetooth remote id, or USB port name. Null for TCP.
  final String? deviceId;
  final String? tcpHost;
  final int? tcpPort;

  /// The radio's own node name, from its identity frame.
  final String radioName;

  /// First 10 hex chars of the radio's public key, the app's per-radio scope.
  final String radioPrefix;
  final DateTime connectedAt;

  const LastConnection({
    required this.transport,
    this.deviceId,
    this.tcpHost,
    this.tcpPort,
    required this.radioName,
    required this.radioPrefix,
    required this.connectedAt,
  });

  Map<String, dynamic> toJson() => {
    'transport': transport.name,
    'device_id': ?deviceId,
    'tcp_host': ?tcpHost,
    'tcp_port': ?tcpPort,
    'radio_name': radioName,
    'radio_prefix': radioPrefix,
    'connected_at': connectedAt.toUtc().toIso8601String(),
  };

  /// Null when [json] is not a complete record this version understands.
  static LastConnection? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final transport = MeshCoreTransportType.values
        .where((t) => t.name == json['transport'])
        .firstOrNull;
    final name = json['radio_name'];
    final prefix = json['radio_prefix'];
    final at = DateTime.tryParse(json['connected_at'] as String? ?? '');
    if (transport == null || name is! String || prefix is! String) {
      return null;
    }
    if (at == null) return null;
    final deviceId = json['device_id'];
    final host = json['tcp_host'];
    final port = json['tcp_port'];
    final record = LastConnection(
      transport: transport,
      deviceId: deviceId is String ? deviceId : null,
      tcpHost: host is String ? host : null,
      tcpPort: port is int ? port : null,
      radioName: name,
      radioPrefix: prefix,
      connectedAt: at,
    );
    return record.isReachable ? record : null;
  }

  /// Whether the record carries what its transport needs to connect.
  bool get isReachable => switch (transport) {
    MeshCoreTransportType.bluetooth ||
    MeshCoreTransportType.usb => deviceId?.isNotEmpty ?? false,
    MeshCoreTransportType.tcp =>
      (tcpHost?.isNotEmpty ?? false) && (tcpPort ?? 0) > 0,
  };
}
