import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/core/ble/ble_scan_provider.dart';
import 'package:voxloop_mobile/core/ble/mock_ble_adapter.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [bleAdapterProvider.overrideWithValue(MockBleAdapter())],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('BleScanNotifier', () {
    test('initial state is empty list', () {
      final devices = container.read(bleScanProvider);
      expect(devices, isEmpty);
    });

    test('startScan populates results', () async {
      final notifier = container.read(bleScanProvider.notifier);
      await notifier.startScan();

      // MockBleAdapter emits after 500ms delay; wait for stream to deliver
      await Future<void>.delayed(const Duration(milliseconds: 700));

      final devices = container.read(bleScanProvider);
      expect(devices, isNotEmpty);
    });

    test('scan results are Device objects', () async {
      final notifier = container.read(bleScanProvider.notifier);
      await notifier.startScan();
      await Future<void>.delayed(const Duration(milliseconds: 700));

      final devices = container.read(bleScanProvider);
      for (final device in devices) {
        expect(device, isA<Device>());
      }
    });

    test('scan results have connectionType ble', () async {
      final notifier = container.read(bleScanProvider.notifier);
      await notifier.startScan();
      await Future<void>.delayed(const Duration(milliseconds: 700));

      final devices = container.read(bleScanProvider);
      for (final device in devices) {
        expect(
          device.connectionType,
          'ble',
          reason: '${device.name} should have ble connectionType',
        );
      }
    });

    test('scan results have rssi values', () async {
      final notifier = container.read(bleScanProvider.notifier);
      await notifier.startScan();
      await Future<void>.delayed(const Duration(milliseconds: 700));

      final devices = container.read(bleScanProvider);
      for (final device in devices) {
        expect(
          device.rssi,
          isNotNull,
          reason: '${device.name} should have rssi from scan',
        );
      }
    });

    test('stopScan does not throw', () {
      final notifier = container.read(bleScanProvider.notifier);
      expect(() => notifier.stopScan(), returnsNormally);
    });

    test('startScan clears previous results', () async {
      final notifier = container.read(bleScanProvider.notifier);
      await notifier.startScan();
      await Future<void>.delayed(const Duration(milliseconds: 700));

      // Start a new scan -- should clear state first
      await notifier.startScan();
      expect(container.read(bleScanProvider), isEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 700));
      final devices = container.read(bleScanProvider);
      expect(devices, isNotEmpty);
    });

    test(
      'startScan can preserve previous results across repeated scans',
      () async {
        final notifier = container.read(bleScanProvider.notifier);
        await notifier.startScan();
        await Future<void>.delayed(const Duration(milliseconds: 700));

        final initialDevices = container.read(bleScanProvider);
        expect(initialDevices, isNotEmpty);

        await notifier.startScan(clearPreviousResults: false);
        expect(container.read(bleScanProvider), isNotEmpty);
      },
    );
  });
}
