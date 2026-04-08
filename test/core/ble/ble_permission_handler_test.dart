import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/core/ble/ble_permission_handler.dart';
import 'package:voxloop_mobile/core/ble/mock_ble_adapter.dart';

void main() {
  group('explanationText', () {
    test('granted returns empty string', () {
      expect(
        BlePermissionHandler.explanationText(BlePermissionStatus.granted),
        '',
      );
    });

    test('denied returns Bluetooth-Berechtigung text', () {
      final text = BlePermissionHandler.explanationText(
        BlePermissionStatus.denied,
      );
      expect(text, contains('Bluetooth-Berechtigung'));
    });

    test('permanentlyDenied returns Einstellungen text', () {
      final text = BlePermissionHandler.explanationText(
        BlePermissionStatus.permanentlyDenied,
      );
      expect(text, contains('Einstellungen'));
    });

    test('bluetoothOff returns Bluetooth aktiviere text', () {
      final text = BlePermissionHandler.explanationText(
        BlePermissionStatus.bluetoothOff,
      );
      expect(text, contains('Bluetooth'));
      expect(text, contains('aktiviere'));
    });

    test('unavailable returns Bluetooth Low Energy text', () {
      final text = BlePermissionHandler.explanationText(
        BlePermissionStatus.unavailable,
      );
      expect(text, contains('Bluetooth Low Energy'));
    });

    test('all statuses return non-null strings', () {
      for (final status in BlePermissionStatus.values) {
        expect(
          BlePermissionHandler.explanationText(status),
          isA<String>(),
          reason: '${status.name} should return a string',
        );
      }
    });
  });

  group('settingsButtonText', () {
    test('permanentlyDenied returns Einstellungen öffnen', () {
      expect(
        BlePermissionHandler.settingsButtonText(
          BlePermissionStatus.permanentlyDenied,
        ),
        'Einstellungen öffnen',
      );
    });

    test('bluetoothOff returns Bluetooth aktivieren', () {
      expect(
        BlePermissionHandler.settingsButtonText(
          BlePermissionStatus.bluetoothOff,
        ),
        'Bluetooth aktivieren',
      );
    });

    test('granted returns empty string', () {
      expect(
        BlePermissionHandler.settingsButtonText(
          BlePermissionStatus.granted,
        ),
        '',
      );
    });

    test('denied returns empty string', () {
      expect(
        BlePermissionHandler.settingsButtonText(
          BlePermissionStatus.denied,
        ),
        '',
      );
    });

    test('unavailable returns empty string', () {
      expect(
        BlePermissionHandler.settingsButtonText(
          BlePermissionStatus.unavailable,
        ),
        '',
      );
    });
  });

  group('checkPermissions', () {
    test('returns granted for MockBleAdapter', () async {
      final adapter = MockBleAdapter();
      final status = await BlePermissionHandler.checkPermissions(adapter);
      expect(status, BlePermissionStatus.granted);
    });
  });
}
