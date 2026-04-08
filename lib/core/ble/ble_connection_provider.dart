import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ble_constants.dart';
import 'ble_scan_provider.dart';
import 'models/ble_connection_state.dart';

/// Riverpod provider for the BLE connection state machine.
///
/// Manages the full connection lifecycle including auto-reconnect
/// with up to [BleConstants.maxReconnectAttempts] attempts and
/// [BleConstants.reconnectDelay] between retries.
final bleConnectionProvider =
    NotifierProvider<BleConnectionNotifier, BleConnectionState>(
      BleConnectionNotifier.new,
    );

/// Notifier managing the BLE connection state machine.
///
/// State transitions:
/// ```
/// disconnected -> connecting -> connected -> disconnecting -> disconnected
///                    |                           ^
///                    +----- (on error) ----------+
/// ```
///
/// On unexpected disconnect, auto-reconnect is attempted up to
/// [BleConstants.maxReconnectAttempts] times with
/// [BleConstants.reconnectDelay] between attempts.
class BleConnectionNotifier extends Notifier<BleConnectionState> {
  String? _activeDeviceId;
  final Set<String> _connectedDeviceIds = {};
  final Map<String, int> _reconnectCounts = {};
  final Map<String, StreamSubscription<bool>> _connectionSubs = {};

  @override
  BleConnectionState build() {
    ref.onDispose(() {
      for (final sub in _connectionSubs.values) {
        sub.cancel();
      }
    });
    return BleConnectionState.disconnected;
  }

  /// The device ID of the currently connected device, or `null` if
  /// not connected.
  String? get connectedDeviceId => _activeDeviceId;

  /// All currently connected device IDs.
  Set<String> get connectedDeviceIds =>
      Set<String>.unmodifiable(_connectedDeviceIds);

  /// Connects to the device with the given [deviceId].
  ///
  /// After a successful connection:
  /// 1. MTU is negotiated (Android: [BleConstants.desiredMtu]).
  /// 2. GATT services are discovered.
  /// 3. A subscription monitors for unexpected disconnects.
  Future<void> connect(String deviceId) async {
    if (_connectedDeviceIds.contains(deviceId)) {
      _activeDeviceId = deviceId;
      state = BleConnectionState.connected;
      return;
    }

    state = BleConnectionState.connecting;

    try {
      final adapter = ref.read(bleAdapterProvider);

      await adapter.connect(deviceId, timeout: BleConstants.connectTimeout);

      _connectedDeviceIds.add(deviceId);
      _activeDeviceId = deviceId;
      _reconnectCounts[deviceId] = 0;

      // Request MTU (no-op on iOS, negotiated via flutter_blue_plus on Android).
      await adapter.requestMtu(deviceId, BleConstants.desiredMtu);

      // Discover services for characteristic access.
      await adapter.discoverServices(deviceId);

      state = BleConnectionState.connected;

      // Monitor connection state for unexpected disconnects.
      await _connectionSubs[deviceId]?.cancel();
      _connectionSubs[deviceId] = adapter.connectionState(deviceId).listen((
        connected,
      ) {
        if (!connected && _connectedDeviceIds.contains(deviceId)) {
          unawaited(_handleDisconnect(deviceId));
        }
      });
    } catch (_) {
      if (_connectedDeviceIds.isEmpty) {
        state = BleConnectionState.disconnected;
        _activeDeviceId = null;
      } else {
        _activeDeviceId ??= _connectedDeviceIds.first;
        state = BleConnectionState.connected;
      }
    }
  }

  /// Disconnects from the currently connected device.
  ///
  /// No-op if no device is connected.
  Future<void> disconnect([String? deviceId]) async {
    final targetDeviceId = deviceId ?? _activeDeviceId;
    if (targetDeviceId == null) {
      return;
    }

    final disconnectingActive = targetDeviceId == _activeDeviceId;
    if (disconnectingActive) {
      state = BleConnectionState.disconnecting;
    }

    await _connectionSubs[targetDeviceId]?.cancel();
    _connectionSubs.remove(targetDeviceId);

    try {
      final adapter = ref.read(bleAdapterProvider);
      await adapter.disconnect(targetDeviceId);
    } finally {
      _connectedDeviceIds.remove(targetDeviceId);
      _reconnectCounts.remove(targetDeviceId);
      if (_activeDeviceId == targetDeviceId) {
        _activeDeviceId = _connectedDeviceIds.isEmpty
            ? null
            : _connectedDeviceIds.first;
      }
      state = _connectedDeviceIds.isEmpty
          ? BleConnectionState.disconnected
          : BleConnectionState.connected;
    }
  }

  /// Handles an unexpected disconnect by attempting auto-reconnect.
  ///
  /// Gives up after [BleConstants.maxReconnectAttempts] consecutive
  /// failures and transitions to [BleConnectionState.disconnected].
  Future<void> _handleDisconnect(String deviceId) async {
    final reconnectCount = _reconnectCounts[deviceId] ?? 0;
    if (reconnectCount >= BleConstants.maxReconnectAttempts) {
      _connectedDeviceIds.remove(deviceId);
      _reconnectCounts.remove(deviceId);
      await _connectionSubs[deviceId]?.cancel();
      _connectionSubs.remove(deviceId);
      if (_activeDeviceId == deviceId) {
        _activeDeviceId = _connectedDeviceIds.isEmpty
            ? null
            : _connectedDeviceIds.first;
      }
      state = _connectedDeviceIds.isEmpty
          ? BleConnectionState.disconnected
          : BleConnectionState.connected;
      return;
    }

    _reconnectCounts[deviceId] = reconnectCount + 1;
    if (_activeDeviceId == deviceId) {
      state = BleConnectionState.connecting;
    }
    await Future<void>.delayed(BleConstants.reconnectDelay);

    // Only attempt reconnect if still in a state where it makes sense.
    if (!_connectedDeviceIds.contains(deviceId)) {
      return;
    }

    try {
      final adapter = ref.read(bleAdapterProvider);
      await adapter.connect(deviceId, timeout: BleConstants.connectTimeout);
      await adapter.requestMtu(deviceId, BleConstants.desiredMtu);
      await adapter.discoverServices(deviceId);
      _reconnectCounts[deviceId] = 0;
      _activeDeviceId ??= deviceId;
      state = BleConnectionState.connected;
      await _connectionSubs[deviceId]?.cancel();
      _connectionSubs[deviceId] = adapter.connectionState(deviceId).listen((
        connected,
      ) {
        if (!connected && _connectedDeviceIds.contains(deviceId)) {
          unawaited(_handleDisconnect(deviceId));
        }
      });
    } catch (_) {
      await _handleDisconnect(deviceId);
    }
  }
}
