/// BLE connection lifecycle states.
///
/// Used by [BleConnectionNotifier] to track the current state of the
/// connection to a voxloop device. Transitions follow a strict state
/// machine:
///
/// ```
/// disconnected -> connecting -> connected -> disconnecting -> disconnected
///                    |                           ^
///                    +----- (on error) ----------+
/// ```
///
/// The [scanning] state is used by the scan provider, not the
/// connection provider, but is included here for completeness.
enum BleConnectionState {
  /// No active connection.
  disconnected,

  /// Scanning for devices.
  scanning,

  /// Connection attempt in progress.
  connecting,

  /// Connected and ready for communication.
  connected,

  /// Disconnection in progress.
  disconnecting,
}
