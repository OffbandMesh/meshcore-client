import 'prefs_manager.dart';

/// Remembers BLE devices a user-initiated attach proved are NOT MeshCore
/// radios, so the scanner stops surfacing them (#570 / #808).
///
/// The `systemDevices` merge is the #49 coexistence door: it lists every
/// device the OS has a GATT connection to, which includes a paired watch or
/// PC. We cannot drop those by name without also hiding a legitimate radio
/// another app connected (which may carry no recognizable name). Instead, once
/// the user taps such a device to attach and NUS service discovery fails, we
/// know for certain it is not a radio and hide it from then on.
///
/// Global, NOT scoped per connected radio: "this watch is not a radio" is true
/// regardless of which radio the app later connects to. Learned ONLY from
/// user-initiated attach failures, never from passive scans.
class NonRadioDeviceStore {
  static const String _key = 'non_radio_device_ids';

  /// The remembered non-radio remote ids. Empty when nothing learned yet or
  /// when SharedPreferences is unavailable.
  static Set<String> load() {
    try {
      return PrefsManager.instance.getStringList(_key)?.toSet() ?? <String>{};
    } catch (_) {
      return <String>{};
    }
  }

  /// Remember [remoteId] as not-a-radio. Idempotent. Returns the updated set.
  static Set<String> add(String remoteId) {
    final ids = load()..add(remoteId);
    try {
      PrefsManager.instance.setStringList(_key, ids.toList());
    } catch (_) {
      // Best effort: suppression still holds for this session via the
      // in-memory set the connector keeps; it just won't survive a restart.
    }
    return ids;
  }

  /// Forget [remoteId] (e.g. if it later turns out to be a radio). Returns the
  /// updated set.
  static Set<String> remove(String remoteId) {
    final ids = load()..remove(remoteId);
    try {
      PrefsManager.instance.setStringList(_key, ids.toList());
    } catch (_) {}
    return ids;
  }
}
