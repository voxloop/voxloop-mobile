import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/core/ble/ble_constants.dart';
import 'package:voxloop_mobile/core/ble/mock_ble_adapter.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/core/ble/models/gatt_characteristics.dart';

void main() {
  late MockBleAdapter adapter;

  setUp(() {
    adapter = MockBleAdapter();
  });

  group('startScan', () {
    test('returns ScanResultData list', () async {
      final results = await adapter.startScan().first;
      expect(results, isNotEmpty);
    });

    test('scan results have correct deviceIds from stubDevices', () async {
      final results = await adapter.startScan().first;
      final stubIds = Device.stubDevices.map((d) => d.id).toSet();
      for (final result in results) {
        expect(stubIds, contains(result.deviceId),
            reason: '${result.deviceId} should be a stub device ID');
      }
    });

    test('scan results include voxloop serviceUuid', () async {
      final results = await adapter.startScan().first;
      for (final result in results) {
        expect(result.serviceUuids, contains(BleConstants.serviceUuid),
            reason: '${result.deviceId} should advertise voxloop service');
      }
    });

    test('scan results have rssi values', () async {
      final results = await adapter.startScan().first;
      for (final result in results) {
        expect(result.rssi, isA<int>());
      }
    });
  });

  group('connect', () {
    test('connect completes without error', () async {
      await expectLater(adapter.connect('stub-001'), completes);
    });
  });

  group('requestMtu', () {
    test('returns desired value', () async {
      await adapter.connect('stub-001');
      final mtu = await adapter.requestMtu('stub-001', 512);
      expect(mtu, 512);
    });

    test('returns any requested value unchanged', () async {
      await adapter.connect('stub-001');
      final mtu = await adapter.requestMtu('stub-001', 256);
      expect(mtu, 256);
    });
  });

  group('discoverServices', () {
    test('returns voxloop service UUID', () async {
      await adapter.connect('stub-001');
      final services = await adapter.discoverServices('stub-001');
      expect(services, isNotEmpty);
      expect(services.first.uuid, BleConstants.serviceUuid);
    });

    test('returns 5 characteristics', () async {
      await adapter.connect('stub-001');
      final services = await adapter.discoverServices('stub-001');
      expect(services.first.characteristics.length, 5);
    });

    test('characteristics match GattCharacteristics', () async {
      await adapter.connect('stub-001');
      final services = await adapter.discoverServices('stub-001');
      final charUuids =
          services.first.characteristics.map((c) => c.uuid).toSet();
      for (final uuid in GattCharacteristics.allUuids) {
        expect(charUuids, contains(uuid),
            reason: 'Missing characteristic $uuid');
      }
    });
  });

  group('bluetooth availability', () {
    test('isBluetoothAvailable returns true', () async {
      expect(await adapter.isBluetoothAvailable, isTrue);
    });

    test('bluetoothState emits true', () async {
      final state = await adapter.bluetoothState.first;
      expect(state, isTrue);
    });
  });

  group('connectionState', () {
    test('emits false before connect', () async {
      final state = await adapter.connectionState('stub-001').first;
      expect(state, isFalse);
    });

    test('emits true after connect', () async {
      await adapter.connect('stub-001');
      final state = await adapter.connectionState('stub-001').first;
      expect(state, isTrue);
    });
  });

  group('disconnect', () {
    test('disconnect completes without error', () async {
      await adapter.connect('stub-001');
      await expectLater(adapter.disconnect('stub-001'), completes);
    });

    test('connectionState returns false after disconnect', () async {
      await adapter.connect('stub-001');
      await adapter.disconnect('stub-001');
      final state = await adapter.connectionState('stub-001').first;
      expect(state, isFalse);
    });
  });

  group('stopScan', () {
    test('completes without error', () async {
      await expectLater(adapter.stopScan(), completes);
    });
  });
}
