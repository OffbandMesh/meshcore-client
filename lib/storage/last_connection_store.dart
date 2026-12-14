import 'dart:convert';

import '../models/last_connection.dart';
import '../utils/app_logger.dart';
import 'prefs_manager.dart';

/// Saves the radio the app last connected to (#1421).
///
/// Global, not scoped per radio: it is the record of which radio to go back
/// to, read before any radio is connected.
class LastConnectionStore {
  static const String _key = 'last_connection';

  /// The saved record, or null when there is none or it can't be read.
  static LastConnection? load() {
    try {
      final raw = PrefsManager.instance.getString(_key);
      if (raw == null) return null;
      final record = LastConnection.fromJson(jsonDecode(raw));
      if (record == null) {
        appLogger.warn(
          'Saved last connection is unreadable; not offered',
          tag: 'LastConnection',
        );
      }
      return record;
    } catch (e) {
      appLogger.warn(
        'Saved last connection could not be read: $e',
        tag: 'LastConnection',
      );
      return null;
    }
  }

  static Future<void> save(LastConnection record) =>
      PrefsManager.instance.setString(_key, jsonEncode(record.toJson()));

  static Future<void> clear() => PrefsManager.instance.remove(_key);

  static const String _autoKey = 'last_connection_auto';

  /// The user's choice to reconnect to the saved radio when the app opens.
  /// Off unless they turned it on.
  static bool loadAutoReconnect() =>
      PrefsManager.instance.getBool(_autoKey) ?? false;

  static Future<void> saveAutoReconnect(bool value) =>
      PrefsManager.instance.setBool(_autoKey, value);
}
