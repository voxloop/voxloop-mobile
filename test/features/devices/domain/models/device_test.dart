import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';

void main() {
  group('Device', () {
    test('stubDevices returns 3 devices', () {
      final devices = Device.stubDevices;
      expect(devices.length, 3);
    });

    test('stubDevices has correct IDs', () {
      final devices = Device.stubDevices;
      expect(devices[0].id, 'stub-001');
      expect(devices[1].id, 'stub-002');
      expect(devices[2].id, 'stub-003');
    });

    test('copyWith updates name', () {
      final device = Device.stubDevices[0];
      final updated = device.copyWith(name: 'New Name');
      expect(updated.name, 'New Name');
      expect(updated.id, device.id);
      expect(updated.projectType, device.projectType);
    });

    test('copyWith updates isOnline', () {
      final device = Device.stubDevices[0];
      expect(device.isOnline, true);
      final updated = device.copyWith(isOnline: false);
      expect(updated.isOnline, false);
      expect(updated.id, device.id);
    });

    test('copyWith updates wifiSsid', () {
      final device = Device.stubDevices[2];
      final updated = device.copyWith(wifiSsid: () => 'MakerSpace');
      expect(updated.wifiSsid, 'MakerSpace');
      expect(updated.id, device.id);
    });

    test('formatLastSeen returns Gerade eben for recent time', () {
      final result = Device.formatLastSeen(DateTime.now());
      expect(result, 'Gerade eben');
    });

    test('formatLastSeen returns Vor N Minuten', () {
      final past = DateTime.now().subtract(const Duration(minutes: 5));
      final result = Device.formatLastSeen(past);
      expect(result, contains('Minuten'));
    });

    test('formatLastSeen returns Vor N Stunden', () {
      final past = DateTime.now().subtract(const Duration(hours: 3));
      final result = Device.formatLastSeen(past);
      expect(result, contains('Stunden'));
    });

    test('formatLastSeen returns Vor N Tagen', () {
      final past = DateTime.now().subtract(const Duration(days: 2));
      final result = Device.formatLastSeen(past);
      expect(result, contains('Tagen'));
    });

    test('projectTypeLabel for led_controller', () {
      expect(Device.projectTypeLabel('led_controller'), 'LED-Modul');
    });

    test('projectTypeLabel for led_module', () {
      expect(Device.projectTypeLabel('led_module'), 'LED-Modul');
    });

    test('projectTypeLabel for unknown', () {
      expect(Device.projectTypeLabel('unknown_type'), 'Unbekannt');
    });

    test('connectionTypeLabel for wifi', () {
      expect(Device.connectionTypeLabel('wifi'), 'WiFi');
    });

    test('connectionTypeLabel for ble', () {
      expect(Device.connectionTypeLabel('ble'), 'BLE');
    });

    test('connectionTypeLabel for none', () {
      expect(Device.connectionTypeLabel('none'), 'Nicht verbunden');
    });

    test('stub wifi metadata is available for configured device', () {
      expect(Device.stubDevices.first.wifiSsid, 'WLAN Zuhause');
    });

    test('toJson and fromJson roundtrip preserves core fields', () {
      final original = Device.stubDevices.first;
      final restored = Device.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.firmwareVersion, original.firmwareVersion);
      expect(restored.wifiSsid, original.wifiSsid);
    });

    test('restoredForStartup clears stale online state', () {
      final restored = Device.stubDevices.first.restoredForStartup();
      expect(restored.isOnline, isFalse);
      expect(restored.connectionType, 'none');
    });
  });
}
