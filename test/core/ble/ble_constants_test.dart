import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/core/ble/ble_constants.dart';
import 'package:voxloop_mobile/core/ble/models/gatt_characteristics.dart';

void main() {
  group('BleConstants', () {
    test('protocolVersion is 1', () {
      expect(BleConstants.protocolVersion, 1);
    });

    test('serviceUuid is a valid 128-bit UUID string', () {
      expect(
        BleConstants.serviceUuid,
        matches(RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        )),
      );
    });

    test('scanTimeout is 15 seconds', () {
      expect(BleConstants.scanTimeout, const Duration(seconds: 15));
    });

    test('connectTimeout is 15 seconds', () {
      expect(BleConstants.connectTimeout, const Duration(seconds: 15));
    });

    test('heartbeatInterval is 5 seconds', () {
      expect(BleConstants.heartbeatInterval, const Duration(seconds: 5));
    });

    test('heartbeatTimeout is 15 seconds (3 missed heartbeats)', () {
      expect(BleConstants.heartbeatTimeout, const Duration(seconds: 15));
      // heartbeatTimeout should be 3x heartbeatInterval
      expect(
        BleConstants.heartbeatTimeout,
        BleConstants.heartbeatInterval * 3,
      );
    });

    test('desiredMtu is 512', () {
      expect(BleConstants.desiredMtu, 512);
    });

    test('minMtu is 23', () {
      expect(BleConstants.minMtu, 23);
    });

    test('maxReconnectAttempts is 3', () {
      expect(BleConstants.maxReconnectAttempts, 3);
    });

    test('reconnectDelay is 2 seconds', () {
      expect(BleConstants.reconnectDelay, const Duration(seconds: 2));
    });

    test('manufacturerDataCompanyId is 0xFFFF', () {
      expect(BleConstants.manufacturerDataCompanyId, 0xFFFF);
    });
  });

  group('GattCharacteristics', () {
    test('deviceInfo UUID is valid 128-bit UUID', () {
      expect(
        GattCharacteristics.deviceInfo,
        matches(RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        )),
      );
    });

    test('control UUID is valid 128-bit UUID', () {
      expect(
        GattCharacteristics.control,
        matches(RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        )),
      );
    });

    test('telemetry UUID is valid 128-bit UUID', () {
      expect(
        GattCharacteristics.telemetry,
        matches(RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        )),
      );
    });

    test('config UUID is valid 128-bit UUID', () {
      expect(
        GattCharacteristics.config,
        matches(RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        )),
      );
    });

    test('ota UUID is valid 128-bit UUID', () {
      expect(
        GattCharacteristics.ota,
        matches(RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        )),
      );
    });

    test('allUuids contains exactly 5 UUIDs', () {
      expect(GattCharacteristics.allUuids.length, 5);
    });

    test('allUuids contains all characteristic UUIDs', () {
      expect(GattCharacteristics.allUuids, contains(GattCharacteristics.deviceInfo));
      expect(GattCharacteristics.allUuids, contains(GattCharacteristics.control));
      expect(GattCharacteristics.allUuids, contains(GattCharacteristics.telemetry));
      expect(GattCharacteristics.allUuids, contains(GattCharacteristics.config));
      expect(GattCharacteristics.allUuids, contains(GattCharacteristics.ota));
    });

    test('all 5 UUIDs are unique', () {
      final uuids = GattCharacteristics.allUuids;
      expect(uuids.toSet().length, 5);
    });

    test('all UUIDs are different from service UUID', () {
      for (final uuid in GattCharacteristics.allUuids) {
        expect(uuid, isNot(equals(BleConstants.serviceUuid)),
            reason: 'Characteristic UUID should differ from service UUID');
      }
    });

    test('nameForUuid returns correct names', () {
      expect(GattCharacteristics.nameForUuid(GattCharacteristics.deviceInfo), 'DeviceInfo');
      expect(GattCharacteristics.nameForUuid(GattCharacteristics.control), 'Control');
      expect(GattCharacteristics.nameForUuid(GattCharacteristics.telemetry), 'Telemetry');
      expect(GattCharacteristics.nameForUuid(GattCharacteristics.config), 'Config');
      expect(GattCharacteristics.nameForUuid(GattCharacteristics.ota), 'OTA');
    });

    test('nameForUuid returns Unknown for unrecognized UUID', () {
      expect(GattCharacteristics.nameForUuid('00000000-0000-0000-0000-000000000000'), 'Unknown');
    });
  });
}
