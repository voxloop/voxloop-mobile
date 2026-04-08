import 'ble_adapter.dart';

/// Status of BLE permissions and hardware availability.
///
/// Used by the UI to show appropriate messages before initiating a
/// scan. The [explanationText] and [settingsButtonText] helpers
/// return German user-facing strings for each status.
enum BlePermissionStatus {
  /// All permissions granted, Bluetooth is on.
  granted,

  /// User denied permission but can be asked again.
  denied,

  /// User permanently denied permission ("don't ask again").
  permanentlyDenied,

  /// Bluetooth adapter is powered off.
  bluetoothOff,

  /// Device has no BLE hardware.
  unavailable,
}

/// Pre-check helper for BLE permissions and hardware state.
///
/// flutter_blue_plus handles runtime permission requests internally
/// during [BleAdapter.startScan] and [BleAdapter.connect]. This
/// handler provides a quick pre-check so the UI can display
/// explanation text *before* triggering a scan.
class BlePermissionHandler {
  BlePermissionHandler._();

  /// Checks whether BLE is available and the adapter is powered on.
  ///
  /// Returns [BlePermissionStatus.granted] if scanning can proceed,
  /// or a more specific status if there is a problem.
  static Future<BlePermissionStatus> checkPermissions(
    BleAdapter adapter,
  ) async {
    final available = await adapter.isBluetoothAvailable;
    if (!available) {
      // Distinguish between "no hardware" and "adapter off" by
      // checking the adapter state stream. If the adapter emits any
      // value, hardware exists but may be turned off.
      final stateAvailable = await adapter.bluetoothState
          .first
          .timeout(
            const Duration(seconds: 2),
            onTimeout: () => false,
          );
      if (!stateAvailable) {
        return BlePermissionStatus.bluetoothOff;
      }
      return BlePermissionStatus.unavailable;
    }

    return BlePermissionStatus.granted;
  }

  /// Returns a German user-facing explanation for the given [status].
  ///
  /// Returns an empty string for [BlePermissionStatus.granted].
  static String explanationText(BlePermissionStatus status) {
    switch (status) {
      case BlePermissionStatus.granted:
        return '';
      case BlePermissionStatus.denied:
        return 'Bluetooth-Berechtigung wird benötigt um '
            'voxloop-Geräte zu finden.';
      case BlePermissionStatus.permanentlyDenied:
        return 'Bitte erlaube Bluetooth in den Einstellungen.';
      case BlePermissionStatus.bluetoothOff:
        return 'Bitte aktiviere Bluetooth um Geräte zu suchen.';
      case BlePermissionStatus.unavailable:
        return 'Dieses Gerät unterstützt kein '
            'Bluetooth Low Energy.';
    }
  }

  /// Returns a German button label appropriate for the given [status].
  ///
  /// Returns an empty string when no action button should be shown.
  static String settingsButtonText(BlePermissionStatus status) {
    switch (status) {
      case BlePermissionStatus.permanentlyDenied:
        return 'Einstellungen öffnen';
      case BlePermissionStatus.bluetoothOff:
        return 'Bluetooth aktivieren';
      case BlePermissionStatus.granted:
      case BlePermissionStatus.denied:
      case BlePermissionStatus.unavailable:
        return '';
    }
  }
}
