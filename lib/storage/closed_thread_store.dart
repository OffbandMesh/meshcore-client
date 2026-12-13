import 'dart:convert';

import '../utils/app_logger.dart';
import 'prefs_manager.dart';

/// The DM threads the user has closed off the list, per radio.
///
/// Closing is not deleting: every message stays on disk and the chat still
/// opens from Contacts. The flag only says "keep this out of the DMs list"
/// (#1425). A new message in the thread, sent or received, clears it, because
/// a thread in use belongs back in the list.
///
/// Scoped by the first 10 hex chars of the radio's own key, like every other
/// store here: closing a thread on one radio says nothing about the same
/// contact on another (see radio isolation, #853).
class ClosedThreadStore {
  static const String _keyPrefix = 'closed_dm_threads';

  String publicKeyHex = '';
  set setPublicKeyHex(String value) =>
      publicKeyHex = value.length >= 10 ? value.substring(0, 10) : '';

  String get keyFor => '$_keyPrefix$publicKeyHex';

  Future<Set<String>> load() async {
    if (publicKeyHex.isEmpty) {
      appLogger.warn('Public key hex is not set. Cannot load closed threads.');
      return {};
    }
    final raw = PrefsManager.instance.getString(keyFor);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return {};
      return decoded.whereType<String>().toSet();
    } catch (e) {
      appLogger.warn('Could not read closed threads: $e');
      return {};
    }
  }

  Future<void> save(Set<String> keys) async {
    if (publicKeyHex.isEmpty) return;
    await PrefsManager.instance.setString(keyFor, jsonEncode(keys.toList()));
  }

  Future<void> clear() async {
    if (publicKeyHex.isEmpty) return;
    await PrefsManager.instance.remove(keyFor);
  }
}
