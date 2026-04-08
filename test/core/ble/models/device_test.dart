import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';

void main() {
  group('stubDevices', () {
    test('returns exactly 3 devices', () {
      expect(Device.stubDevices.length, 3);
    });

    test('all stub devices have null rssi', () {
      for (final device in Device.stubDevices) {
        expect(
          device.rssi,
          isNull,
          reason: '${device.name} should have null rssi',
        );
      }
    });

    test('all stub devices have null protocolVersion', () {
      for (final device in Device.stubDevices) {
        expect(
          device.protocolVersion,
          isNull,
          reason: '${device.name} should have null protocolVersion',
        );
      }
    });

    test('all stub devices have null serviceUuids', () {
      for (final device in Device.stubDevices) {
        expect(
          device.serviceUuids,
          isNull,
          reason: '${device.name} should have null serviceUuids',
        );
      }
    });

    test('all stub devices have null manufacturerData', () {
      for (final device in Device.stubDevices) {
        expect(
          device.manufacturerData,
          isNull,
          reason: '${device.name} should have null manufacturerData',
        );
      }
    });

    test('first device is Wohnzimmer LED', () {
      expect(Device.stubDevices[0].name, 'Wohnzimmer LED');
      expect(Device.stubDevices[0].id, 'stub-001');
      expect(Device.stubDevices[0].projectType, 'led_module');
    });

    test('second device is Werkstatt LED', () {
      expect(Device.stubDevices[1].name, 'Werkstatt LED');
      expect(Device.stubDevices[1].isOnline, false);
    });

    test('third device is ESP32-Unknown', () {
      expect(Device.stubDevices[2].name, 'ESP32-Unknown');
      expect(Device.stubDevices[2].projectType, 'unknown_type');
      expect(Device.stubDevices[2].connectionType, 'ble');
    });

    test('stub devices have unique ids', () {
      final ids = Device.stubDevices.map((d) => d.id).toSet();
      expect(ids.length, 3);
    });
  });

  group('fromScanResult', () {
    test('creates device with isOnline=true', () {
      final device = Device.fromScanResult(
        id: 'scan-001',
        name: 'Test Device',
        projectType: 'led_controller',
        macAddress: 'AA:BB:CC:DD:EE:FF',
      );
      expect(device.isOnline, isTrue);
    });

    test('creates device with connectionType=ble', () {
      final device = Device.fromScanResult(
        id: 'scan-001',
        name: 'Test Device',
        projectType: 'led_controller',
        macAddress: 'AA:BB:CC:DD:EE:FF',
      );
      expect(device.connectionType, 'ble');
    });

    test('creates device with firmwareVersion=unknown', () {
      final device = Device.fromScanResult(
        id: 'scan-001',
        name: 'Test Device',
        projectType: 'led_controller',
        macAddress: 'AA:BB:CC:DD:EE:FF',
      );
      expect(device.firmwareVersion, 'unknown');
    });

    test('preserves rssi value', () {
      final device = Device.fromScanResult(
        id: 'scan-001',
        name: 'Test Device',
        projectType: 'led_controller',
        macAddress: 'AA:BB:CC:DD:EE:FF',
        rssi: -55,
      );
      expect(device.rssi, -55);
    });

    test('preserves serviceUuids', () {
      final device = Device.fromScanResult(
        id: 'scan-001',
        name: 'Test Device',
        projectType: 'led_controller',
        macAddress: 'AA:BB:CC:DD:EE:FF',
        serviceUuids: ['0000ff01-0000-1000-8000-00805f9b34fb'],
      );
      expect(device.serviceUuids, hasLength(1));
      expect(
        device.serviceUuids!.first,
        '0000ff01-0000-1000-8000-00805f9b34fb',
      );
    });

    test('preserves manufacturerData', () {
      final device = Device.fromScanResult(
        id: 'scan-001',
        name: 'Test Device',
        projectType: 'led_controller',
        macAddress: 'AA:BB:CC:DD:EE:FF',
        manufacturerData: {
          0xFFFF: [0x01, 0x02],
        },
      );
      expect(device.manufacturerData, isNotNull);
      expect(device.manufacturerData![0xFFFF], [0x01, 0x02]);
    });

    test('sets lastSeen to approximately now', () {
      final before = DateTime.now();
      final device = Device.fromScanResult(
        id: 'scan-001',
        name: 'Test Device',
        projectType: 'led_controller',
        macAddress: 'AA:BB:CC:DD:EE:FF',
      );
      final after = DateTime.now();
      expect(
        device.lastSeen.isAfter(before.subtract(const Duration(seconds: 1))),
        isTrue,
      );
      expect(
        device.lastSeen.isBefore(after.add(const Duration(seconds: 1))),
        isTrue,
      );
    });
  });

  group('copyWith', () {
    final original = Device(
      id: 'test-001',
      name: 'Original',
      projectType: 'led_controller',
      isOnline: true,
      connectionType: 'wifi',
      firmwareVersion: '1.0.0',
      macAddress: 'AA:BB:CC:DD:EE:FF',
      lastSeen: DateTime(2026, 1, 1),
      rssi: -50,
    );

    test('preserves unchanged fields', () {
      final copied = original.copyWith(name: 'New Name');
      expect(copied.id, original.id);
      expect(copied.projectType, original.projectType);
      expect(copied.macAddress, original.macAddress);
      expect(copied.lastSeen, original.lastSeen);
    });

    test('updates specified fields', () {
      final copied = original.copyWith(name: 'New Name');
      expect(copied.name, 'New Name');
    });

    test('can update isOnline', () {
      final copied = original.copyWith(isOnline: false);
      expect(copied.isOnline, isFalse);
    });

    test('can update connectionType', () {
      final copied = original.copyWith(connectionType: 'ble');
      expect(copied.connectionType, 'ble');
    });

    test('can update BLE-specific fields', () {
      final copied = original.copyWith(rssi: -70);
      expect(copied.rssi, -70);
    });

    test('can update protocolVersion', () {
      final copied = original.copyWith(protocolVersion: 2);
      expect(copied.protocolVersion, 2);
    });

    test('can update firmwareVersion', () {
      final copied = original.copyWith(firmwareVersion: '2.0.0');
      expect(copied.firmwareVersion, '2.0.0');
    });
  });

  group('formatLastSeen', () {
    test('returns Gerade eben for recent timestamp', () {
      expect(Device.formatLastSeen(DateTime.now()), 'Gerade eben');
    });

    test('returns Vor N Minuten for minutes ago', () {
      final fiveMinutesAgo = DateTime.now().subtract(
        const Duration(minutes: 5),
      );
      expect(Device.formatLastSeen(fiveMinutesAgo), 'Vor 5 Minuten');
    });

    test('returns Vor N Stunden for hours ago', () {
      final threeHoursAgo = DateTime.now().subtract(const Duration(hours: 3));
      expect(Device.formatLastSeen(threeHoursAgo), 'Vor 3 Stunden');
    });

    test('returns Vor N Tagen for days ago', () {
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      expect(Device.formatLastSeen(twoDaysAgo), 'Vor 2 Tagen');
    });
  });

  group('projectTypeLabel', () {
    test('returns LED-Modul for led_controller alias', () {
      expect(Device.projectTypeLabel('led_controller'), 'LED-Modul');
    });

    test('returns LED-Modul for led_module', () {
      expect(Device.projectTypeLabel('led_module'), 'LED-Modul');
    });

    test('returns Unbekannt for unknown type', () {
      expect(Device.projectTypeLabel('some_unknown_type'), 'Unbekannt');
    });
  });

  group('connectionTypeLabel', () {
    test('returns WiFi for wifi', () {
      expect(Device.connectionTypeLabel('wifi'), 'WiFi');
    });

    test('returns BLE for ble', () {
      expect(Device.connectionTypeLabel('ble'), 'BLE');
    });

    test('returns Nicht verbunden for none', () {
      expect(Device.connectionTypeLabel('none'), 'Nicht verbunden');
    });

    test('returns Nicht verbunden for unknown type', () {
      expect(Device.connectionTypeLabel('unknown'), 'Nicht verbunden');
    });
  });
}
