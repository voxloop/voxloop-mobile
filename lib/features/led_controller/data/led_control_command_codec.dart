import 'dart:convert';
import 'dart:typed_data';

import '../../../core/ble/ble_constants.dart';
import '../../../core/ble/models/protocol_frame.dart';
import '../domain/models/led_controller_state.dart';

class LedControlCommandCodec {
  const LedControlCommandCodec._();

  static Uint8List encode(LedControllerState state) {
    final payload = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'power': state.isPowerOn,
          'hue': state.hue,
          'saturation': state.saturation,
          'brightness': state.brightness,
          'effect': state.activeEffect,
        }),
      ),
    );

    return Uint8List.fromList(
      ProtocolFrame(
        version: BleConstants.protocolVersion,
        type: MessageType.controlCommand,
        payload: payload,
      ).encode(),
    );
  }
}
