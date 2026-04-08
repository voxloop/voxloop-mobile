import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'ble_adapter.dart';
import 'ble_constants.dart';
import 'models/device.dart';
import 'models/gatt_characteristics.dart';
import 'models/protocol_frame.dart';

enum _MockProvisioningMode {
  success,
  wrongPassword,
  ssidUnreachable,
  pendingForever,
}

class _MockWifiProvisioningSession {
  _MockWifiProvisioningSession({required this.networks});

  final List<Map<String, Object?>> networks;
  String? pendingSsid;
  _MockProvisioningMode mode = _MockProvisioningMode.success;
  int readsSinceSubmit = 0;
}

/// Stub BLE adapter for development and testing.
///
/// Returns [Device.stubDevices] as scan results with simulated delays.
/// All connection and GATT operations complete successfully with
/// reasonable mock data. No real BLE hardware is required.
class MockBleAdapter implements BleAdapter {
  /// Tracks whether a simulated connection is active per device.
  final Map<String, bool> _connected = {};
  final Map<String, _MockWifiProvisioningSession> _wifiSessions = {};
  StreamController<List<ScanResultData>>? _scanController;
  Timer? _scanTimer;

  @override
  Stream<List<ScanResultData>> startScan({Duration? timeout}) {
    _scanTimer?.cancel();
    unawaited(_scanController?.close());

    final controller = StreamController<List<ScanResultData>>(
      onCancel: () {
        _scanTimer?.cancel();
        _scanTimer = null;
      },
    );
    _scanController = controller;

    _scanTimer = Timer(const Duration(milliseconds: 500), () {
      if (controller.isClosed) {
        return;
      }

      controller.add(
        Device.stubDevices
            .map(
              (d) => ScanResultData(
                deviceId: d.id,
                name: d.name,
                rssi: -50,
                serviceUuids: [BleConstants.serviceUuid],
                manufacturerData: const {},
              ),
            )
            .toList(),
      );
    });

    return controller.stream;
  }

  @override
  Future<void> stopScan() async {
    _scanTimer?.cancel();
    _scanTimer = null;
    await _scanController?.close();
    _scanController = null;
  }

  @override
  Future<void> connect(String deviceId, {Duration? timeout}) async {
    // Simulate connection delay.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _connected[deviceId] = true;
  }

  @override
  Future<void> disconnect(String deviceId) async {
    _connected.remove(deviceId);
  }

  @override
  Stream<bool> connectionState(String deviceId) {
    // Emit current state once.
    return Stream.value(_connected[deviceId] ?? false);
  }

  @override
  Future<List<BleServiceData>> discoverServices(String deviceId) async {
    // Return a single service with all 5 voxloop characteristics.
    return [
      BleServiceData(
        uuid: BleConstants.serviceUuid,
        characteristics: [
          BleCharacteristicData(
            uuid: GattCharacteristics.deviceInfo,
            properties: const BleCharProperties(read: true),
          ),
          BleCharacteristicData(
            uuid: GattCharacteristics.control,
            properties: const BleCharProperties(writeWithoutResponse: true),
          ),
          BleCharacteristicData(
            uuid: GattCharacteristics.telemetry,
            properties: const BleCharProperties(notify: true),
          ),
          BleCharacteristicData(
            uuid: GattCharacteristics.config,
            properties: const BleCharProperties(read: true, write: true),
          ),
          BleCharacteristicData(
            uuid: GattCharacteristics.ota,
            properties: const BleCharProperties(writeWithoutResponse: true),
          ),
        ],
      ),
    ];
  }

  @override
  Future<int> requestMtu(String deviceId, int desiredMtu) async {
    // Mock always returns the requested MTU unchanged.
    return desiredMtu;
  }

  @override
  Future<List<int>> readCharacteristic(String deviceId, String charUuid) async {
    if (charUuid == GattCharacteristics.deviceInfo) {
      // Simulate a version response frame.
      return ProtocolFrame.versionRequest().encode().toList();
    }

    if (charUuid == GattCharacteristics.config) {
      final session = _sessionFor(deviceId);
      if (session.pendingSsid == null) {
        return _encodeConfigResponse(MessageType.configRead, {
          'op': 'wifi_scan_result',
          'networks': session.networks,
        });
      }

      session.readsSinceSubmit++;

      if (session.mode == _MockProvisioningMode.pendingForever ||
          session.readsSinceSubmit < 2) {
        return _encodeConfigResponse(MessageType.configRead, {
          'op': 'wifi_status',
          'status': 'pending',
          'ssid': session.pendingSsid,
        });
      }

      final ssid = session.pendingSsid!;
      session.pendingSsid = null;
      session.readsSinceSubmit = 0;

      switch (session.mode) {
        case _MockProvisioningMode.success:
          return _encodeConfigResponse(MessageType.configRead, {
            'op': 'wifi_status',
            'status': 'success',
            'ssid': ssid,
            'ip': '192.168.0.77',
          });
        case _MockProvisioningMode.wrongPassword:
          return _encodeConfigResponse(MessageType.configRead, {
            'op': 'wifi_status',
            'status': 'failure',
            'ssid': ssid,
            'reason': 'wrong_password',
          });
        case _MockProvisioningMode.ssidUnreachable:
          return _encodeConfigResponse(MessageType.configRead, {
            'op': 'wifi_status',
            'status': 'failure',
            'ssid': ssid,
            'reason': 'ssid_unreachable',
          });
        case _MockProvisioningMode.pendingForever:
          return _encodeConfigResponse(MessageType.configRead, {
            'op': 'wifi_status',
            'status': 'pending',
            'ssid': ssid,
          });
      }
    }

    return <int>[];
  }

  @override
  Future<void> writeCharacteristic(
    String deviceId,
    String charUuid,
    List<int> data, {
    bool withResponse = false,
  }) async {
    if (charUuid != GattCharacteristics.config) {
      return;
    }

    final frame = ProtocolFrame.decode(Uint8List.fromList(data));
    if (frame == null || frame.type != MessageType.configWrite) {
      return;
    }

    final decoded = jsonDecode(utf8.decode(frame.payload));
    if (decoded is! Map<String, dynamic>) {
      return;
    }

    if (decoded['op'] != 'wifi_provision') {
      return;
    }

    final session = _sessionFor(deviceId);
    final ssid = decoded['ssid'] as String? ?? '';
    final password = decoded['password'] as String? ?? '';
    final network = session.networks.cast<Map<String, Object?>>().firstWhere(
      (candidate) => candidate['ssid'] == ssid,
      orElse: () => const <String, Object?>{},
    );

    session.pendingSsid = ssid;
    session.readsSinceSubmit = 0;

    if (password == 'timeout123') {
      session.mode = _MockProvisioningMode.pendingForever;
      return;
    }

    if (ssid == 'OfflineNetz') {
      session.mode = _MockProvisioningMode.ssidUnreachable;
      return;
    }

    final isSecured = network['secured'] as bool? ?? true;
    if ((isSecured && password.trim().isEmpty) || password == 'falsch123') {
      session.mode = _MockProvisioningMode.wrongPassword;
      return;
    }

    session.mode = _MockProvisioningMode.success;
  }

  @override
  Stream<List<int>> onCharacteristicChanged(String deviceId, String charUuid) {
    return const Stream<List<int>>.empty();
  }

  @override
  Future<void> setNotification(
    String deviceId,
    String charUuid,
    bool enable,
  ) async {
    // No-op for mock adapter.
  }

  @override
  Future<bool> get isBluetoothAvailable async => true;

  @override
  Stream<bool> get bluetoothState => Stream.value(true);

  _MockWifiProvisioningSession _sessionFor(String deviceId) {
    return _wifiSessions.putIfAbsent(
      deviceId,
      () => _MockWifiProvisioningSession(
        networks: <Map<String, Object?>>[
          {'ssid': 'voxloop_lab', 'rssi': -42, 'secured': true},
          {'ssid': 'MakerSpace', 'rssi': -58, 'secured': true},
          {'ssid': 'OpenBench', 'rssi': -67, 'secured': false},
          {'ssid': 'OfflineNetz', 'rssi': -71, 'secured': true},
        ],
      ),
    );
  }

  List<int> _encodeConfigResponse(
    MessageType type,
    Map<String, Object?> payload,
  ) {
    return ProtocolFrame(
      version: BleConstants.protocolVersion,
      type: type,
      payload: Uint8List.fromList(utf8.encode(jsonEncode(payload))),
    ).encode();
  }
}
