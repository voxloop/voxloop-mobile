import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/core/ble/ble_constants.dart';
import 'package:voxloop_mobile/core/ble/models/protocol_frame.dart';

void main() {
  group('MessageType', () {
    test('heartbeat has value 0x01', () {
      expect(MessageType.heartbeat.value, 0x01);
    });

    test('versionRequest has value 0x02', () {
      expect(MessageType.versionRequest.value, 0x02);
    });

    test('versionResponse has value 0x03', () {
      expect(MessageType.versionResponse.value, 0x03);
    });

    test('controlCommand has value 0x10', () {
      expect(MessageType.controlCommand.value, 0x10);
    });

    test('telemetryData has value 0x20', () {
      expect(MessageType.telemetryData.value, 0x20);
    });

    test('configRead has value 0x30', () {
      expect(MessageType.configRead.value, 0x30);
    });

    test('configWrite has value 0x31', () {
      expect(MessageType.configWrite.value, 0x31);
    });

    test('otaData has value 0x40', () {
      expect(MessageType.otaData.value, 0x40);
    });

    test('otaBegin has value 0x41', () {
      expect(MessageType.otaBegin.value, 0x41);
    });

    test('otaEnd has value 0x42', () {
      expect(MessageType.otaEnd.value, 0x42);
    });

    test('enum has exactly 10 values', () {
      expect(MessageType.values.length, 10);
    });
  });

  group('CRC-8', () {
    test('crc8([0x00]) returns 0x00', () {
      expect(ProtocolFrame.crc8([0x00]), 0x00);
    });

    test('crc8([0x01]) returns 0x07', () {
      expect(ProtocolFrame.crc8([0x01]), 0x07);
    });

    test('crc8 of empty list returns 0x00', () {
      expect(ProtocolFrame.crc8([]), 0x00);
    });

    test('crc8 produces consistent results', () {
      final data = [0x01, 0x02, 0x03];
      final crc1 = ProtocolFrame.crc8(data);
      final crc2 = ProtocolFrame.crc8(data);
      expect(crc1, crc2);
    });

    test('crc8 changes with different data', () {
      final crc1 = ProtocolFrame.crc8([0x01, 0x02]);
      final crc2 = ProtocolFrame.crc8([0x01, 0x03]);
      expect(crc1, isNot(equals(crc2)));
    });
  });

  group('ProtocolFrame.encode()', () {
    test('produces correct format [version:1][type:1][length:2-LE][payload:N][crc:1]', () {
      final frame = ProtocolFrame(
        version: 1,
        type: MessageType.heartbeat,
        payload: Uint8List(0),
      );
      final encoded = frame.encode();

      // 5 bytes for empty payload: version + type + length(2) + crc
      expect(encoded.length, 5);
      expect(encoded[0], 1); // version
      expect(encoded[1], 0x01); // heartbeat type
      expect(encoded[2], 0); // length low byte
      expect(encoded[3], 0); // length high byte
      // Last byte is CRC
    });

    test('encodes payload correctly', () {
      final payload = Uint8List.fromList([0x01, 0x02, 0x03]);
      final frame = ProtocolFrame(
        version: 1,
        type: MessageType.controlCommand,
        payload: payload,
      );
      final encoded = frame.encode();

      expect(encoded.length, 8); // 5 + 3 payload bytes
      expect(encoded[0], 1); // version
      expect(encoded[1], 0x10); // controlCommand
      expect(encoded[2], 3); // length low byte
      expect(encoded[3], 0); // length high byte
      expect(encoded[4], 0x01); // payload byte 0
      expect(encoded[5], 0x02); // payload byte 1
      expect(encoded[6], 0x03); // payload byte 2
      // encoded[7] is CRC
    });

    test('length field is little-endian for payloads > 255 bytes', () {
      final payload = Uint8List(300);
      final frame = ProtocolFrame(
        version: 1,
        type: MessageType.otaData,
        payload: payload,
      );
      final encoded = frame.encode();

      // 300 = 0x012C -> LE: low=0x2C, high=0x01
      expect(encoded[2], 0x2C); // length low byte
      expect(encoded[3], 0x01); // length high byte
    });
  });

  group('ProtocolFrame.decode()', () {
    test('returns null for data shorter than 5 bytes', () {
      expect(ProtocolFrame.decode(Uint8List.fromList([0x01, 0x02])), isNull);
      expect(ProtocolFrame.decode(Uint8List.fromList([0x01, 0x02, 0x03, 0x04])), isNull);
    });

    test('returns null for CRC mismatch', () {
      final frame = ProtocolFrame(
        version: 1,
        type: MessageType.heartbeat,
        payload: Uint8List(0),
      );
      final encoded = frame.encode();
      // Corrupt the CRC byte
      encoded[encoded.length - 1] ^= 0xFF;
      expect(ProtocolFrame.decode(encoded), isNull);
    });

    test('returns null for length field mismatch', () {
      // Create a valid frame, then truncate
      final data = Uint8List.fromList([
        1, // version
        0x01, // type
        0x05, 0x00, // length = 5 (but no payload follows)
        0x00, // CRC (wrong, but we test length first)
      ]);
      expect(ProtocolFrame.decode(data), isNull);
    });

    test('returns null for unknown message type', () {
      // Use an unknown type value 0xFF
      final version = 1;
      final typeValue = 0xFF; // unknown
      final length = 0;
      final header = [version, typeValue, length & 0xFF, (length >> 8) & 0xFF];
      final crc = ProtocolFrame.crc8(header);
      final data = Uint8List.fromList([...header, crc]);
      expect(ProtocolFrame.decode(data), isNull);
    });
  });

  group('Round-trip encode/decode', () {
    test('round-trips correctly with empty payload', () {
      final original = ProtocolFrame(
        version: 1,
        type: MessageType.heartbeat,
        payload: Uint8List(0),
      );
      final decoded = ProtocolFrame.decode(original.encode());

      expect(decoded, isNotNull);
      expect(decoded!.version, original.version);
      expect(decoded.type, original.type);
      expect(decoded.payload.length, 0);
    });

    test('round-trips correctly with payload [0x01, 0x02, 0x03]', () {
      final original = ProtocolFrame(
        version: 1,
        type: MessageType.controlCommand,
        payload: Uint8List.fromList([0x01, 0x02, 0x03]),
      );
      final decoded = ProtocolFrame.decode(original.encode());

      expect(decoded, isNotNull);
      expect(decoded!.version, original.version);
      expect(decoded.type, original.type);
      expect(decoded.payload, orderedEquals([0x01, 0x02, 0x03]));
    });

    test('round-trips correctly with max-size payload (512 bytes)', () {
      final payload = Uint8List(512);
      for (int i = 0; i < 512; i++) {
        payload[i] = i & 0xFF;
      }
      final original = ProtocolFrame(
        version: 1,
        type: MessageType.otaData,
        payload: payload,
      );
      final decoded = ProtocolFrame.decode(original.encode());

      expect(decoded, isNotNull);
      expect(decoded!.version, original.version);
      expect(decoded.type, original.type);
      expect(decoded.payload.length, 512);
      expect(decoded.payload, orderedEquals(payload));
    });

    test('round-trips with all message types', () {
      for (final msgType in MessageType.values) {
        final original = ProtocolFrame(
          version: 1,
          type: msgType,
          payload: Uint8List.fromList([0xAA, 0xBB]),
        );
        final decoded = ProtocolFrame.decode(original.encode());
        expect(decoded, isNotNull,
            reason: 'Failed for ${msgType.name}');
        expect(decoded!.type, msgType,
            reason: 'Type mismatch for ${msgType.name}');
      }
    });
  });

  group('Factory constructors', () {
    test('heartbeat() creates frame with type=heartbeat, empty payload', () {
      final frame = ProtocolFrame.heartbeat();

      expect(frame.type, MessageType.heartbeat);
      expect(frame.payload.length, 0);
      expect(frame.version, BleConstants.protocolVersion);
    });

    test('versionRequest() creates frame with type=versionRequest, empty payload', () {
      final frame = ProtocolFrame.versionRequest();

      expect(frame.type, MessageType.versionRequest);
      expect(frame.payload.length, 0);
      expect(frame.version, BleConstants.protocolVersion);
    });
  });

  group('isCompatible', () {
    test('returns true for matching protocol version', () {
      expect(ProtocolFrame.isCompatible(BleConstants.protocolVersion), isTrue);
    });

    test('returns false for different protocol version', () {
      expect(ProtocolFrame.isCompatible(BleConstants.protocolVersion + 1), isFalse);
      expect(ProtocolFrame.isCompatible(0), isFalse);
      expect(ProtocolFrame.isCompatible(255), isFalse);
    });
  });
}
