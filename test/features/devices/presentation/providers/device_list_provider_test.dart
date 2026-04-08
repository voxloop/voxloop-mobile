import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/features/devices/presentation/providers/device_list_provider.dart';

void main() {
  Future<ProviderContainer> createContainer({
    List<Device> persistedDevices = const [],
  }) async {
    SharedPreferences.setMockInitialValues(
      persistedDevices.isEmpty
          ? {}
          : {'saved_devices_v1': Device.encodeList(persistedDevices)},
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(deviceListProvider);
    await Future<void>.delayed(const Duration(milliseconds: 1));
    return container;
  }

  group('DeviceListNotifier', () {
    test('initializes empty when no devices are persisted', () async {
      final container = await createContainer();
      final devices = container.read(deviceListProvider);
      expect(devices, isEmpty);
    });

    test('hydrates persisted devices from local storage', () async {
      final container = await createContainer(
        persistedDevices: Device.stubDevices,
      );

      final devices = container.read(deviceListProvider);
      expect(devices, hasLength(3));
      expect(devices.first.id, 'stub-001');
      expect(devices.first.connectionType, 'none');
      expect(devices.first.isOnline, isFalse);
    });

    test('addDevice adds device to list', () async {
      final container = await createContainer();

      final newDevice = Device(
        id: 'test-new',
        name: 'Test Device',
        projectType: 'led_controller',
        isOnline: true,
        connectionType: 'wifi',
        firmwareVersion: '1.0.0',
        macAddress: 'FF:FF:FF:FF:FF:FF',
        lastSeen: DateTime.now(),
      );

      container.read(deviceListProvider.notifier).addDevice(newDevice);
      final devices = container.read(deviceListProvider);
      expect(devices.length, 1);
      expect(devices.last.id, 'test-new');
    });

    test('removeDevice removes correct device', () async {
      final container = await createContainer(
        persistedDevices: Device.stubDevices,
      );

      container.read(deviceListProvider.notifier).removeDevice('stub-001');
      final devices = container.read(deviceListProvider);
      expect(devices.length, 2);
      expect(devices.any((d) => d.id == 'stub-001'), false);
    });

    test('removeDevice with non-existent id does nothing', () async {
      final container = await createContainer(
        persistedDevices: Device.stubDevices,
      );

      container.read(deviceListProvider.notifier).removeDevice('fake-id');
      final devices = container.read(deviceListProvider);
      expect(devices.length, 3);
    });

    test('renameDevice updates device name', () async {
      final container = await createContainer(
        persistedDevices: Device.stubDevices,
      );

      container
          .read(deviceListProvider.notifier)
          .renameDevice('stub-001', 'New Name');
      final devices = container.read(deviceListProvider);
      final device = devices.firstWhere((d) => d.id == 'stub-001');
      expect(device.name, 'New Name');
    });

    test('renameDevice preserves other fields', () async {
      final container = await createContainer(
        persistedDevices: Device.stubDevices,
      );

      final original = container
          .read(deviceListProvider)
          .firstWhere((d) => d.id == 'stub-001');

      container
          .read(deviceListProvider.notifier)
          .renameDevice('stub-001', 'Renamed');

      final updated = container
          .read(deviceListProvider)
          .firstWhere((d) => d.id == 'stub-001');

      expect(updated.id, original.id);
      expect(updated.projectType, original.projectType);
      expect(updated.macAddress, original.macAddress);
      expect(updated.firmwareVersion, original.firmwareVersion);
      expect(updated.name, 'Renamed');
    });

    test('setWifiSsid updates WLAN metadata', () async {
      final container = await createContainer(
        persistedDevices: Device.stubDevices,
      );

      container
          .read(deviceListProvider.notifier)
          .setWifiSsid('stub-003', 'voxloop_lab');

      final updated = container
          .read(deviceListProvider)
          .firstWhere((d) => d.id == 'stub-003');
      expect(updated.wifiSsid, 'voxloop_lab');
    });

    test('setConnectionType updates visible transport state', () async {
      final container = await createContainer(
        persistedDevices: Device.stubDevices,
      );

      container
          .read(deviceListProvider.notifier)
          .setConnectionType('stub-003', 'wifi');

      final updated = container
          .read(deviceListProvider)
          .firstWhere((d) => d.id == 'stub-003');
      expect(updated.connectionType, 'wifi');
    });
  });
}
