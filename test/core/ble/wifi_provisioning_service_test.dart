import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/core/ble/mock_ble_adapter.dart';
import 'package:voxloop_mobile/core/ble/wifi_provisioning_service.dart';

void main() {
  group('WifiProvisioningService', () {
    late WifiProvisioningService service;

    setUp(() {
      service = WifiProvisioningService(MockBleAdapter());
    });

    test('loadNetworks parses and sorts networks by strongest RSSI', () async {
      final networks = await service.loadNetworks('stub-001');

      expect(networks.length, 4);
      expect(networks.first.ssid, 'voxloop_lab');
      expect(networks.first.rssi, greaterThan(networks.last.rssi));
      expect(networks[2].ssid, 'OpenBench');
      expect(networks[2].secured, isFalse);
    });

    test('submitCredentials succeeds for valid secured network', () async {
      final result = await service.submitCredentials(
        'stub-001',
        ssid: 'voxloop_lab',
        password: 'geheim123',
        pollInterval: const Duration(milliseconds: 10),
      );

      expect(result.isSuccess, isTrue);
      expect(result.ssid, 'voxloop_lab');
      expect(result.assignedIp, '192.168.0.77');
    });

    test('submitCredentials allows empty password on open network', () async {
      final result = await service.submitCredentials(
        'stub-001',
        ssid: 'OpenBench',
        password: '',
        pollInterval: const Duration(milliseconds: 10),
      );

      expect(result.isSuccess, isTrue);
      expect(result.ssid, 'OpenBench');
    });

    test(
      'submitCredentials returns wrongPassword on invalid password',
      () async {
        final result = await service.submitCredentials(
          'stub-001',
          ssid: 'MakerSpace',
          password: 'falsch123',
          pollInterval: const Duration(milliseconds: 10),
        );

        expect(result.isSuccess, isFalse);
        expect(
          result.failureReason,
          WifiProvisioningFailureReason.wrongPassword,
        );
      },
    );

    test(
      'submitCredentials returns ssidUnreachable for offline network',
      () async {
        final result = await service.submitCredentials(
          'stub-001',
          ssid: 'OfflineNetz',
          password: 'geheim123',
          pollInterval: const Duration(milliseconds: 10),
        );

        expect(result.isSuccess, isFalse);
        expect(
          result.failureReason,
          WifiProvisioningFailureReason.ssidUnreachable,
        );
      },
    );

    test('submitCredentials times out when device stays pending', () async {
      final result = await service.submitCredentials(
        'stub-001',
        ssid: 'voxloop_lab',
        password: 'timeout123',
        timeout: const Duration(milliseconds: 45),
        pollInterval: const Duration(milliseconds: 10),
      );

      expect(result.isSuccess, isFalse);
      expect(result.failureReason, WifiProvisioningFailureReason.timeout);
    });
  });
}
