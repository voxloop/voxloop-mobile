import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/ble/models/device.dart';

final devicePersistenceStoreProvider = Provider<DevicePersistenceStore>((ref) {
  return const SharedPreferencesDevicePersistenceStore();
});

abstract class DevicePersistenceStore {
  Future<List<Device>> loadDevices();
  Future<void> saveDevices(List<Device> devices);
}

class SharedPreferencesDevicePersistenceStore
    implements DevicePersistenceStore {
  const SharedPreferencesDevicePersistenceStore();

  static const String _key = 'saved_devices_v1';

  @override
  Future<List<Device>> loadDevices() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.trim().isEmpty) {
      return [];
    }

    try {
      return Device.decodeList(
        raw,
      ).map((device) => device.restoredForStartup()).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveDevices(List<Device> devices) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, Device.encodeList(devices));
  }
}
