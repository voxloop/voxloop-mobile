import 'dart:async';

/// Platform-agnostic scan result data.
///
/// Wraps the information returned by a BLE scan into a plain Dart
/// object so that no flutter_blue_plus types leak outside [BleAdapter].
class ScanResultData {
  const ScanResultData({
    required this.deviceId,
    required this.name,
    required this.rssi,
    this.serviceUuids = const [],
    this.manufacturerData = const {},
  });

  /// Platform-specific device identifier (MAC on Android, UUID on iOS).
  final String deviceId;

  /// Advertised device name (may be empty if not broadcasting).
  final String name;

  /// Received signal strength indicator in dBm.
  final int rssi;

  /// Advertised service UUIDs (lowercase, full 128-bit format).
  final List<String> serviceUuids;

  /// Manufacturer-specific advertising data keyed by company ID.
  final Map<int, List<int>> manufacturerData;
}

/// Platform-agnostic representation of a discovered GATT service.
class BleServiceData {
  const BleServiceData({
    required this.uuid,
    required this.characteristics,
  });

  /// Service UUID (lowercase, full 128-bit format).
  final String uuid;

  /// Characteristics belonging to this service.
  final List<BleCharacteristicData> characteristics;
}

/// Platform-agnostic representation of a GATT characteristic.
class BleCharacteristicData {
  const BleCharacteristicData({
    required this.uuid,
    required this.properties,
  });

  /// Characteristic UUID (lowercase, full 128-bit format).
  final String uuid;

  /// Supported operations for this characteristic.
  final BleCharProperties properties;
}

/// Boolean flags indicating which operations a characteristic supports.
class BleCharProperties {
  const BleCharProperties({
    this.read = false,
    this.write = false,
    this.writeWithoutResponse = false,
    this.notify = false,
  });

  /// Whether the characteristic supports read operations.
  final bool read;

  /// Whether the characteristic supports write-with-response operations.
  final bool write;

  /// Whether the characteristic supports write-without-response operations.
  final bool writeWithoutResponse;

  /// Whether the characteristic supports notifications.
  final bool notify;
}

/// Abstraction over BLE hardware operations.
///
/// All BLE access in the app goes through this interface. Production
/// code uses [RealBleAdapter] (flutter_blue_plus), tests and dev mode
/// use [MockBleAdapter] (stubbed responses).
///
/// No flutter_blue_plus types appear in this API -- only plain Dart
/// types and the data classes defined above.
abstract class BleAdapter {
  /// Starts a BLE scan filtered by the voxloop service UUID.
  ///
  /// Returns a stream that emits updated scan results as devices are
  /// discovered. The stream stays open until [stopScan] is called or
  /// [timeout] expires.
  Stream<List<ScanResultData>> startScan({Duration? timeout});

  /// Stops an active BLE scan.
  Future<void> stopScan();

  /// Connects to the device identified by [deviceId].
  ///
  /// Throws on timeout or connection failure.
  Future<void> connect(String deviceId, {Duration? timeout});

  /// Disconnects from the device identified by [deviceId].
  Future<void> disconnect(String deviceId);

  /// Stream of connection state for a specific device.
  ///
  /// Emits `true` when connected, `false` when disconnected.
  Stream<bool> connectionState(String deviceId);

  /// Discovers GATT services and characteristics on the connected device.
  Future<List<BleServiceData>> discoverServices(String deviceId);

  /// Requests an MTU size change and returns the actual negotiated MTU.
  ///
  /// On iOS this is a no-op (iOS negotiates automatically) and returns
  /// the current MTU.
  Future<int> requestMtu(String deviceId, int desiredMtu);

  /// Reads the current value of a characteristic.
  Future<List<int>> readCharacteristic(
    String deviceId,
    String charUuid,
  );

  /// Writes data to a characteristic.
  ///
  /// If [withResponse] is `false`, uses write-without-response for
  /// lower latency (suitable for control commands).
  Future<void> writeCharacteristic(
    String deviceId,
    String charUuid,
    List<int> data, {
    bool withResponse = false,
  });

  /// Stream of value updates for a characteristic with notifications
  /// enabled.
  Stream<List<int>> onCharacteristicChanged(
    String deviceId,
    String charUuid,
  );

  /// Enables or disables BLE notifications on a characteristic.
  Future<void> setNotification(
    String deviceId,
    String charUuid,
    bool enable,
  );

  /// Whether Bluetooth hardware is currently available and powered on.
  Future<bool> get isBluetoothAvailable;

  /// Stream that emits `true` when the Bluetooth adapter is on,
  /// `false` when off.
  Stream<bool> get bluetoothState;
}
