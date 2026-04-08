/// Central BLE constants for the voxloop protocol.
///
/// Contains protocol version, service UUID, timeouts, MTU values,
/// and other BLE-related configuration constants.
///
/// All values are compile-time constants. This class cannot be instantiated.
class BleConstants {
  BleConstants._();

  // -- Protocol --

  /// Current protocol version byte.
  /// Incremented when breaking changes are made to the frame format.
  static const int protocolVersion = 1;

  // -- Service UUID --

  /// Primary voxloop BLE GATT service UUID.
  ///
  /// Uses the BLE SIG base UUID format with custom short UUID 0xFF01
  /// in the voxloop namespace. This UUID is used to filter scan results
  /// so only voxloop devices appear.
  static const String serviceUuid =
      '0000ff01-0000-1000-8000-00805f9b34fb';

  // -- Timeouts --

  /// Maximum duration for a BLE scan operation.
  static const Duration scanTimeout = Duration(seconds: 15);

  /// Maximum time to wait for a BLE connection to establish.
  static const Duration connectTimeout = Duration(seconds: 15);

  /// Interval at which heartbeat frames are sent to the device.
  static const Duration heartbeatInterval = Duration(seconds: 5);

  /// Time without heartbeat response before considering the connection lost.
  /// Equals 3 missed heartbeats (3 x [heartbeatInterval]).
  static const Duration heartbeatTimeout = Duration(seconds: 15);

  /// Delay between automatic reconnection attempts.
  static const Duration reconnectDelay = Duration(seconds: 2);

  // -- MTU --

  /// Desired MTU to request on Android after connection.
  /// iOS negotiates MTU automatically.
  static const int desiredMtu = 512;

  /// BLE specification minimum MTU (default if negotiation fails).
  static const int minMtu = 23;

  // -- Reconnect --

  /// Maximum number of automatic reconnection attempts
  /// before giving up and showing offline status.
  static const int maxReconnectAttempts = 3;

  // -- Manufacturer Data --

  /// Placeholder company ID for BLE manufacturer-specific advertising data.
  /// 0xFFFF is reserved for testing per Bluetooth SIG specification.
  static const int manufacturerDataCompanyId = 0xFFFF;
}
