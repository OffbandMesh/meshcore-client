import 'dart:convert';

import '../utils/app_logger.dart';
import 'prefs_manager.dart';

/// The request keys the user has already been told about, per radio.
///
/// A radio re-offers every sender it is still holding after a full sync, so
/// notifying on each `0x23` frame would announce the same waiting stranger
/// again on every reconnect. The announcement is a once-per-sender event; the
/// row on the DMs screen is what persists.
///
/// Scoped by the first 10 hex chars of the radio's own key, like every other
/// store here: a request waiting on one radio is not a request on another
/// (see radio isolation, #853).
class IntroRequestAnnouncedStore {
  static const String _keyPrefix = 'intro_request_announced';

  String publicKeyHex = '';
  set setPublicKeyHex(String value) =>
      publicKeyHex = value.length >= 10 ? value.substring(0, 10) : '';

  String get keyFor => '$_keyPrefix$publicKeyHex';

  Future<Set<String>> load() async {
    if (publicKeyHex.isEmpty) {
      appLogger.warn(
        'Public key hex is not set. Cannot load announced requests.',
      );
      return {};
    }
    final raw = PrefsManager.instance.getString(keyFor);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return {};
      return decoded.whereType<String>().toSet();
    } catch (e) {
      appLogger.warn('Could not read announced requests: $e');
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
