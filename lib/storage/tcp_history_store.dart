import 'dart:convert';

import '../utils/app_logger.dart';
import 'prefs_manager.dart';

/// A TCP address a radio answered on (#1422).
class TcpHistoryEntry {
  final String host;
  final int port;

  /// The radio's own name when it last answered here.
  final String radioName;
  final DateTime connectedAt;

  const TcpHistoryEntry({
    required this.host,
    required this.port,
    required this.radioName,
    required this.connectedAt,
  });

  bool sameAddress(String otherHost, int otherPort) =>
      host.toLowerCase() == otherHost.toLowerCase() && port == otherPort;

  Map<String, dynamic> toJson() => {
    'host': host,
    'port': port,
    'radio_name': radioName,
    'connected_at': connectedAt.toUtc().toIso8601String(),
  };

  static TcpHistoryEntry? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final host = json['host'];
    final port = json['port'];
    final name = json['radio_name'];
    final at = DateTime.tryParse(json['connected_at'] as String? ?? '');
    if (host is! String || host.isEmpty || port is! int || port < 1) {
      return null;
    }
    return TcpHistoryEntry(
      host: host,
      port: port,
      radioName: name is String ? name : '',
      connectedAt: at ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

/// TCP addresses connected to before, newest first (#1422). Global, not
/// scoped per radio: it is read before any radio is connected.
class TcpHistoryStore {
  static const String _key = 'tcp_history';
  static const int maxEntries = 10;

  /// The saved addresses, newest first. Entries that can't be read are
  /// skipped; a list that can't be read at all is empty.
  static List<TcpHistoryEntry> load() {
    try {
      final raw = PrefsManager.instance.getString(_key);
      if (raw == null) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .map(TcpHistoryEntry.fromJson)
          .whereType<TcpHistoryEntry>()
          .toList();
    } catch (e) {
      appLogger.warn(
        'Saved TCP addresses could not be read: $e',
        tag: 'TcpHistory',
      );
      return const [];
    }
  }

  /// Puts [entry] first, dropping an older entry for the same address and
  /// anything past [maxEntries].
  static Future<List<TcpHistoryEntry>> add(TcpHistoryEntry entry) async {
    final entries = [
      entry,
      ...load().where((e) => !e.sameAddress(entry.host, entry.port)),
    ].take(maxEntries).toList();
    await _write(entries);
    return entries;
  }

  static Future<List<TcpHistoryEntry>> remove(String host, int port) async {
    final entries = load().where((e) => !e.sameAddress(host, port)).toList();
    await _write(entries);
    return entries;
  }

  /// The one address saved in settings before history existed becomes the
  /// first entry, once, so upgrading loses nothing.
  static Future<void> seedIfEmpty(String host, int port) async {
    if (host.trim().isEmpty || port < 1) return;
    if (PrefsManager.instance.containsKey(_key)) return;
    await _write([
      TcpHistoryEntry(
        host: host.trim(),
        port: port,
        radioName: '',
        connectedAt: DateTime.now(),
      ),
    ]);
  }

  static Future<void> _write(List<TcpHistoryEntry> entries) => PrefsManager
      .instance
      .setString(_key, jsonEncode(entries.map((e) => e.toJson()).toList()));
}
