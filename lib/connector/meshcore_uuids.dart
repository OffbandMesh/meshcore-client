class MeshCoreUuids {
  static const String service = "6e400001-b5a3-f393-e0a9-e50e24dcca9e";
  static const String rxCharacteristic = "6e400002-b5a3-f393-e0a9-e50e24dcca9e";
  static const String txCharacteristic = "6e400003-b5a3-f393-e0a9-e50e24dcca9e";

  static const List<String> deviceNamePrefixes = [
    "MeshCore-",
    "Offband-",
    "Whisper-",
    "WisCore-",
    "Seeed",
    "Lilygo",
    "HT-",
    "LowMesh_MC_",
    "NRF52",
  ];

  /// Whether [name] looks like a radio by its advertised/cached name (#570).
  /// Case-insensitive: BLE device names carry no guaranteed casing, so a
  /// firmware variant advertising `meshcore-...` or `seeed...` must still
  /// match.
  static bool matchesDeviceNamePrefix(String name) {
    final lower = name.toLowerCase();
    return deviceNamePrefixes.any((p) => lower.startsWith(p.toLowerCase()));
  }
}
