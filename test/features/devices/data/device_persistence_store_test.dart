import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/features/devices/data/device_persistence_store.dart';

void main() {
  group('SharedPreferencesDevicePersistenceStore', () {
    late SharedPreferencesDevicePersistenceStore store;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      store = const SharedPreferencesDevicePersistenceStore();
    });

    test('loadDevices returns empty list when nothing is persisted', () async {
      final devices = await store.loadDevices();
      expect(devices, isEmpty);
    });

    test(
      'saveDevices persists JSON and loadDevices restores offline state',
      () async {
        await store.saveDevices(Device.stubDevices);

        final loaded = await store.loadDevices();

        expect(loaded, hasLength(3));
        expect(loaded.first.id, 'stub-001');
        expect(loaded.first.isOnline, isFalse);
        expect(loaded.first.connectionType, 'none');
        expect(loaded.first.wifiSsid, 'WLAN Zuhause');
      },
    );
  });
}
