import 'dart:convert';

import '../utils/app_logger.dart';
import 'prefs_manager.dart';

/// What the app knows about one USB port (#1423).
class UsbPortName {
  /// The radio's own name the last time it answered on this port.
  final String? lastRadio;

  /// The user's name for the port. Wins over [lastRadio].
  final String? userName;

  const UsbPortName({this.lastRadio, this.userName});

  Map<String, dynamic> toJson() => {
    if (lastRadio != null) 'last_radio': lastRadio,
    if (userName != null) 'user_name': userName,
  };

  static UsbPortName? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    String? text(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
    final entry = UsbPortName(
      lastRadio: text(json['last_radio']),
      userName: text(json['user_name']),
    );
    return entry.lastRadio == null && entry.userName == null ? null : entry;
  }
}

/// Names for USB ports, keyed by the port's name (COM13, /dev/ttyACM0).
/// Global, not per radio: the list is read before any radio is connected.
///
/// Keyed on the port name by owner decision (#1450): if the OS moves a radio
/// to another port, the old port keeps its label until another radio answers
/// there, and the new one learns the name the first time the radio does.
class UsbPortNameStore {
  static const String _key = 'usb_port_names';

  static Map<String, UsbPortName> load() {
    try {
      final raw = PrefsManager.instance.getString(_key);
      if (raw == null) return const {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final e in decoded.entries) e.key: ?UsbPortName.fromJson(e.value),
      };
    } catch (e) {
      appLogger.warn('USB port names could not be read: $e', tag: 'UsbPorts');
      return const {};
    }
  }

  // The connector names a port while the USB screen may rename one. Each
  // reads, changes and calls setString with no await in between, and
  // SharedPreferences updates its cache synchronously inside setString, so
  // the two can't interleave. Keep it that way: an await before _write would
  // let one overwrite the other.

  static Future<void> rememberRadio(String port, String radioName) {
    final names = Map.of(load());
    names[port] = UsbPortName(
      lastRadio: radioName,
      userName: names[port]?.userName,
    );
    return _write(names);
  }

  /// An empty [name] clears the user's name, so the last radio shows again.
  static Future<Map<String, UsbPortName>> setUserName(
    String port,
    String name,
  ) async {
    final names = Map.of(load());
    final trimmed = name.trim();
    final updated = UsbPortName(
      lastRadio: names[port]?.lastRadio,
      userName: trimmed.isEmpty ? null : trimmed,
    );
    if (updated.lastRadio == null && updated.userName == null) {
      names.remove(port);
    } else {
      names[port] = updated;
    }
    await _write(names);
    return names;
  }

  static Future<void> _write(Map<String, UsbPortName> names) =>
      PrefsManager.instance.setString(
        _key,
        jsonEncode(names.map((k, v) => MapEntry(k, v.toJson()))),
      );
}
