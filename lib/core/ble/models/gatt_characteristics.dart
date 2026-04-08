/// GATT characteristic UUID constants for the voxloop BLE service.
///
/// The voxloop GATT service defines 5 characteristics:
///
/// | Characteristic | Short UUID | Properties           | Purpose                              |
/// |----------------|------------|----------------------|--------------------------------------|
/// | DeviceInfo     | 0xFF02     | Read                 | Protocol version, device name, type  |
/// | Control        | 0xFF03     | Write without Resp.  | LED color, brightness, effects       |
/// | Telemetry      | 0xFF04     | Notify               | Heartbeat, sensor data, status       |
/// | Config         | 0xFF05     | Read/Write           | WiFi credentials, device name        |
/// | OTA            | 0xFF06     | Write without Resp.  | Firmware data transfer               |
///
/// All UUIDs use the BLE SIG base UUID format with custom short UUIDs
/// in the 0xFF00 range.
class GattCharacteristics {
  GattCharacteristics._();

  /// DeviceInfo characteristic (Read).
  ///
  /// Returns protocol version, device name, project type,
  /// and firmware version.
  static const String deviceInfo =
      '0000ff02-0000-1000-8000-00805f9b34fb';

  /// Control characteristic (Write without Response).
  ///
  /// Accepts control commands: LED color, brightness, effects,
  /// motor commands, etc. Uses Write without Response for
  /// lowest latency.
  static const String control =
      '0000ff03-0000-1000-8000-00805f9b34fb';

  /// Telemetry characteristic (Notify).
  ///
  /// Sends periodic updates from device to app: heartbeat,
  /// sensor readings, battery status, and other telemetry data.
  /// App subscribes via BLE notifications.
  static const String telemetry =
      '0000ff04-0000-1000-8000-00805f9b34fb';

  /// Config characteristic (Read/Write).
  ///
  /// Used for device configuration: WiFi credentials,
  /// device name, and other persistent settings.
  static const String config =
      '0000ff05-0000-1000-8000-00805f9b34fb';

  /// OTA characteristic (Write without Response).
  ///
  /// Receives firmware update data in chunks during
  /// OTA (Over-The-Air) firmware updates.
  static const String ota =
      '0000ff06-0000-1000-8000-00805f9b34fb';

  /// All 5 characteristic UUIDs in a list.
  ///
  /// Useful for service discovery validation (ensuring
  /// all expected characteristics are present).
  static const List<String> allUuids = [
    deviceInfo,
    control,
    telemetry,
    config,
    ota,
  ];

  /// Returns a human-readable name for a given characteristic UUID.
  ///
  /// Returns `'Unknown'` if the UUID does not match any known
  /// voxloop characteristic.
  static String nameForUuid(String uuid) {
    switch (uuid) {
      case deviceInfo:
        return 'DeviceInfo';
      case control:
        return 'Control';
      case telemetry:
        return 'Telemetry';
      case config:
        return 'Config';
      case ota:
        return 'OTA';
      default:
        return 'Unknown';
    }
  }
}
