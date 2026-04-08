import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ble_adapter.dart';
import 'ble_constants.dart';
import 'mock_ble_adapter.dart';
import 'models/device.dart';

/// Injection point for the BLE adapter.
///
/// Defaults to [MockBleAdapter] so the app works without real BLE
/// hardware during development. Override with [RealBleAdapter] in
/// `main.dart` for production:
///
/// ```dart
/// ProviderScope(
///   overrides: [
///     bleAdapterProvider.overrideWithValue(RealBleAdapter()),
///   ],
///   child: const MyApp(),
/// )
/// ```
final bleAdapterProvider = Provider<BleAdapter>((ref) {
  return MockBleAdapter();
});

/// Riverpod provider for BLE scan results.
///
/// Manages an accumulated list of [Device] objects discovered during
/// a scan. Results are deduplicated by device ID (latest RSSI wins).
final bleScanProvider = NotifierProvider<BleScanNotifier, List<Device>>(
  BleScanNotifier.new,
);

/// Notifier that drives BLE scanning and converts raw scan results
/// to [Device] objects.
class BleScanNotifier extends Notifier<List<Device>> {
  StreamSubscription<List<ScanResultData>>? _scanSub;

  @override
  List<Device> build() {
    ref.onDispose(() {
      _scanSub?.cancel();
    });
    return [];
  }

  /// Starts a BLE scan with the configured adapter.
  ///
  /// Clears previous results by default. Incoming [ScanResultData]
  /// items are converted to [Device] via [Device.fromScanResult] and
  /// deduplicated by [Device.id] (latest RSSI and data win).
  Future<void> startScan({bool clearPreviousResults = true}) async {
    final adapter = ref.read(bleAdapterProvider);

    if (_scanSub != null) {
      await _scanSub?.cancel();
      _scanSub = null;
      await adapter.stopScan();
    }

    if (clearPreviousResults) {
      state = [];
    }

    final stream = adapter.startScan(timeout: BleConstants.scanTimeout);

    _scanSub = stream.listen((results) {
      final deviceMap = <String, Device>{};

      // Keep existing devices.
      for (final device in state) {
        deviceMap[device.id] = device;
      }

      // Merge new results (overwrite duplicates with fresh data).
      for (final result in results) {
        deviceMap[result.deviceId] = Device.fromScanResult(
          id: result.deviceId,
          name: result.name.isNotEmpty ? result.name : 'Unbekannt',
          projectType: 'unknown_type',
          macAddress: result.deviceId,
          rssi: result.rssi,
          serviceUuids: result.serviceUuids,
          manufacturerData: result.manufacturerData,
        );
      }

      state = deviceMap.values.toList();
    });
  }

  /// Stops the active scan and cancels the result stream subscription.
  void stopScan() {
    _scanSub?.cancel();
    _scanSub = null;
    ref.read(bleAdapterProvider).stopScan();
  }
}
