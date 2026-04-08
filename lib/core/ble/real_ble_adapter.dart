import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'ble_adapter.dart';
import 'ble_constants.dart';

/// Production BLE adapter wrapping flutter_blue_plus.
///
/// All flutter_blue_plus usage is isolated in this class. No other
/// file in the codebase should import flutter_blue_plus directly.
class RealBleAdapter implements BleAdapter {
  /// Cache of discovered services per device to avoid redundant
  /// discovery calls within the same connection session.
  final Map<String, List<BluetoothService>> _serviceCache = {};

  @override
  Stream<List<ScanResultData>> startScan({Duration? timeout}) {
    FlutterBluePlus.startScan(
      withServices: [Guid(BleConstants.serviceUuid)],
      timeout: timeout ?? BleConstants.scanTimeout,
    );

    return FlutterBluePlus.onScanResults.map((results) {
      return results.map((r) {
        return ScanResultData(
          deviceId: r.device.remoteId.str,
          name: r.device.platformName,
          rssi: r.rssi,
          serviceUuids: r.advertisementData.serviceUuids
              .map((guid) => guid.str)
              .toList(),
          manufacturerData: r.advertisementData.manufacturerData,
        );
      }).toList();
    });
  }

  @override
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  @override
  Future<void> connect(String deviceId, {Duration? timeout}) async {
    final device = BluetoothDevice(
      remoteId: DeviceIdentifier(deviceId),
    );
    await device.connect(
      license: License.free,
      timeout: timeout ?? BleConstants.connectTimeout,
      mtu: _isAndroid ? BleConstants.desiredMtu : null,
    );
  }

  @override
  Future<void> disconnect(String deviceId) async {
    _serviceCache.remove(deviceId);
    final device = BluetoothDevice(
      remoteId: DeviceIdentifier(deviceId),
    );
    await device.disconnect();
  }

  @override
  Stream<bool> connectionState(String deviceId) {
    final device = BluetoothDevice(
      remoteId: DeviceIdentifier(deviceId),
    );
    return device.connectionState.map(
      (s) => s == BluetoothConnectionState.connected,
    );
  }

  @override
  Future<List<BleServiceData>> discoverServices(String deviceId) async {
    final device = BluetoothDevice(
      remoteId: DeviceIdentifier(deviceId),
    );
    final services = await device.discoverServices();
    _serviceCache[deviceId] = services;
    return services.map(_mapService).toList();
  }

  @override
  Future<int> requestMtu(String deviceId, int desiredMtu) async {
    if (!_isAndroid) {
      // iOS negotiates MTU automatically; return the current value.
      final device = BluetoothDevice(
        remoteId: DeviceIdentifier(deviceId),
      );
      return device.mtuNow;
    }
    final device = BluetoothDevice(
      remoteId: DeviceIdentifier(deviceId),
    );
    await device.requestMtu(desiredMtu);
    return device.mtuNow;
  }

  @override
  Future<List<int>> readCharacteristic(
    String deviceId,
    String charUuid,
  ) async {
    final char = _findCharacteristic(deviceId, charUuid);
    return await char.read();
  }

  @override
  Future<void> writeCharacteristic(
    String deviceId,
    String charUuid,
    List<int> data, {
    bool withResponse = false,
  }) async {
    final char = _findCharacteristic(deviceId, charUuid);
    await char.write(data, withoutResponse: !withResponse);
  }

  @override
  Stream<List<int>> onCharacteristicChanged(
    String deviceId,
    String charUuid,
  ) {
    final char = _findCharacteristic(deviceId, charUuid);
    return char.onValueReceived;
  }

  @override
  Future<void> setNotification(
    String deviceId,
    String charUuid,
    bool enable,
  ) async {
    final char = _findCharacteristic(deviceId, charUuid);
    await char.setNotifyValue(enable);
  }

  @override
  Future<bool> get isBluetoothAvailable async {
    return FlutterBluePlus.adapterStateNow == BluetoothAdapterState.on;
  }

  @override
  Stream<bool> get bluetoothState {
    return FlutterBluePlus.adapterState.map(
      (s) => s == BluetoothAdapterState.on,
    );
  }

  // -- Helpers --------------------------------------------------------

  /// Finds a [BluetoothCharacteristic] by its UUID from the cached
  /// service discovery results.
  ///
  /// Throws [StateError] if services have not been discovered yet or
  /// the characteristic UUID does not exist.
  BluetoothCharacteristic _findCharacteristic(
    String deviceId,
    String charUuid,
  ) {
    final services = _serviceCache[deviceId];
    if (services == null) {
      throw StateError(
        'Services not discovered for device $deviceId. '
        'Call discoverServices() first.',
      );
    }

    final targetGuid = Guid(charUuid);
    for (final service in services) {
      for (final char in service.characteristics) {
        if (char.characteristicUuid == targetGuid) {
          return char;
        }
      }
    }

    throw StateError(
      'Characteristic $charUuid not found on device $deviceId.',
    );
  }

  /// Maps a flutter_blue_plus [BluetoothService] to the platform-agnostic
  /// [BleServiceData].
  BleServiceData _mapService(BluetoothService service) {
    return BleServiceData(
      uuid: service.uuid.str,
      characteristics: service.characteristics.map((char) {
        final props = char.properties;
        return BleCharacteristicData(
          uuid: char.uuid.str,
          properties: BleCharProperties(
            read: props.read,
            write: props.write,
            writeWithoutResponse: props.writeWithoutResponse,
            notify: props.notify,
          ),
        );
      }).toList(),
    );
  }

  /// Returns `true` if the current platform is Android.
  bool get _isAndroid => !kIsWeb && Platform.isAndroid;
}
