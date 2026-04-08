import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:voxloop_mobile/features/wifi_provisioning/domain/models/wifi_network.dart';

import 'ble_adapter.dart';
import 'ble_constants.dart';
import 'models/gatt_characteristics.dart';
import 'models/protocol_frame.dart';

enum WifiProvisioningFailureReason {
  wrongPassword,
  ssidUnreachable,
  timeout,
  invalidResponse,
  unknown,
}

class WifiProvisioningResult {
  const WifiProvisioningResult._({
    required this.ssid,
    required this.assignedIp,
    required this.failureReason,
  });

  factory WifiProvisioningResult.success({
    required String ssid,
    String? assignedIp,
  }) {
    return WifiProvisioningResult._(
      ssid: ssid,
      assignedIp: assignedIp,
      failureReason: null,
    );
  }

  factory WifiProvisioningResult.failure({
    required String ssid,
    required WifiProvisioningFailureReason failureReason,
  }) {
    return WifiProvisioningResult._(
      ssid: ssid,
      assignedIp: null,
      failureReason: failureReason,
    );
  }

  final String ssid;
  final String? assignedIp;
  final WifiProvisioningFailureReason? failureReason;

  bool get isSuccess => failureReason == null;
}

/// BLE service for ESP32-backed WiFi provisioning.
class WifiProvisioningService {
  const WifiProvisioningService(this._adapter);

  final BleAdapter _adapter;

  Future<List<WifiNetwork>> loadNetworks(String deviceId) async {
    final payload = await _readPayload(deviceId);
    if (payload['op'] != 'wifi_scan_result') {
      throw const FormatException(
        'Expected wifi_scan_result payload from Config read.',
      );
    }

    final rawNetworks = payload['networks'];
    if (rawNetworks is! List) {
      throw const FormatException(
        'wifi_scan_result payload is missing networks.',
      );
    }

    final networks =
        rawNetworks
            .whereType<Map>()
            .map(
              (item) => WifiNetwork.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList()
          ..sort((left, right) => right.rssi.compareTo(left.rssi));

    return networks;
  }

  Future<WifiProvisioningResult> submitCredentials(
    String deviceId, {
    required String ssid,
    required String password,
    Duration timeout = const Duration(seconds: 15),
    Duration pollInterval = const Duration(seconds: 1),
  }) async {
    final frame = ProtocolFrame(
      version: BleConstants.protocolVersion,
      type: MessageType.configWrite,
      payload: Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'op': 'wifi_provision',
            'ssid': ssid,
            'password': password,
          }),
        ),
      ),
    );

    await _adapter.writeCharacteristic(
      deviceId,
      GattCharacteristics.config,
      frame.encode(),
      withResponse: true,
    );

    final stopwatch = Stopwatch()..start();
    while (stopwatch.elapsed < timeout) {
      final payload = await _readPayload(deviceId);
      if (payload['op'] != 'wifi_status') {
        await Future<void>.delayed(pollInterval);
        continue;
      }

      final status = payload['status'] as String? ?? 'pending';
      final responseSsid = payload['ssid'] as String? ?? ssid;

      switch (status) {
        case 'success':
          return WifiProvisioningResult.success(
            ssid: responseSsid,
            assignedIp: payload['ip'] as String?,
          );
        case 'failure':
          return WifiProvisioningResult.failure(
            ssid: responseSsid,
            failureReason: _mapFailureReason(payload['reason'] as String?),
          );
        case 'pending':
        default:
          await Future<void>.delayed(pollInterval);
      }
    }

    return WifiProvisioningResult.failure(
      ssid: ssid,
      failureReason: WifiProvisioningFailureReason.timeout,
    );
  }

  static String failureMessage(WifiProvisioningFailureReason reason) {
    switch (reason) {
      case WifiProvisioningFailureReason.wrongPassword:
        return 'Das Passwort wurde vom Gerät als ungültig gemeldet.';
      case WifiProvisioningFailureReason.ssidUnreachable:
        return 'Das ausgewählte WLAN konnte nicht erreicht werden.';
      case WifiProvisioningFailureReason.timeout:
        return 'Keine Rückmeldung innerhalb von 15 Sekunden erhalten.';
      case WifiProvisioningFailureReason.invalidResponse:
        return 'Das Gerät hat eine unerwartete Antwort gesendet.';
      case WifiProvisioningFailureReason.unknown:
        return 'Die WLAN-Einrichtung ist fehlgeschlagen.';
    }
  }

  Future<Map<String, dynamic>> _readPayload(String deviceId) async {
    final raw = await _adapter.readCharacteristic(
      deviceId,
      GattCharacteristics.config,
    );
    final frame = ProtocolFrame.decode(Uint8List.fromList(raw));
    if (frame == null) {
      throw const FormatException('Config response is not a valid frame.');
    }

    final decoded = jsonDecode(utf8.decode(frame.payload));
    if (decoded is! Map) {
      throw const FormatException(
        'Config response payload is not a JSON object.',
      );
    }

    return Map<String, dynamic>.from(decoded);
  }

  WifiProvisioningFailureReason _mapFailureReason(String? reason) {
    switch (reason) {
      case 'wrong_password':
        return WifiProvisioningFailureReason.wrongPassword;
      case 'ssid_unreachable':
        return WifiProvisioningFailureReason.ssidUnreachable;
      case 'invalid_response':
        return WifiProvisioningFailureReason.invalidResponse;
      case 'timeout':
        return WifiProvisioningFailureReason.timeout;
      default:
        return WifiProvisioningFailureReason.unknown;
    }
  }
}
