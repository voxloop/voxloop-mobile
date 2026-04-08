import 'dart:typed_data';

import '../ble_constants.dart';

/// Message types for the voxloop binary protocol.
///
/// Each type has a unique byte value used in the protocol frame header.
/// Types are grouped by function:
/// - 0x01-0x03: Connection management (heartbeat, version handshake)
/// - 0x10: Real-time control commands
/// - 0x20: Telemetry/sensor data
/// - 0x30-0x31: Device configuration
/// - 0x40-0x42: OTA firmware updates
enum MessageType {
  heartbeat(0x01),
  versionRequest(0x02),
  versionResponse(0x03),
  controlCommand(0x10),
  telemetryData(0x20),
  configRead(0x30),
  configWrite(0x31),
  otaData(0x40),
  otaBegin(0x41),
  otaEnd(0x42);

  const MessageType(this.value);

  /// The byte value used in the protocol frame.
  final int value;

  /// Looks up a [MessageType] by its byte [value].
  /// Returns `null` if no matching type exists.
  static MessageType? fromValue(int value) {
    for (final type in values) {
      if (type.value == value) return type;
    }
    return null;
  }
}

/// Immutable binary protocol frame for voxloop BLE communication.
///
/// Frame format: `[version:1][type:1][length:2-LE][payload:N][crc:1]`
///
/// - **version**: Protocol version byte (currently 1)
/// - **type**: [MessageType] identifying the payload content
/// - **length**: Payload length as little-endian uint16
/// - **payload**: Variable-length data (0 to 65535 bytes)
/// - **crc**: CRC-8 checksum over all preceding bytes
///
/// The minimum frame size is 5 bytes (header + CRC, no payload).
class ProtocolFrame {
  /// Protocol version byte.
  final int version;

  /// The message type of this frame.
  final MessageType type;

  /// The payload data. May be empty.
  final Uint8List payload;

  /// Creates a protocol frame with the given [version], [type], and [payload].
  const ProtocolFrame({
    required this.version,
    required this.type,
    required this.payload,
  });

  /// Creates a heartbeat frame with empty payload.
  ///
  /// Uses [BleConstants.protocolVersion] as the version byte.
  factory ProtocolFrame.heartbeat() {
    return ProtocolFrame(
      version: BleConstants.protocolVersion,
      type: MessageType.heartbeat,
      payload: Uint8List(0),
    );
  }

  /// Creates a version request frame with empty payload.
  ///
  /// Sent to the device to request its protocol version.
  /// Uses [BleConstants.protocolVersion] as the version byte.
  factory ProtocolFrame.versionRequest() {
    return ProtocolFrame(
      version: BleConstants.protocolVersion,
      type: MessageType.versionRequest,
      payload: Uint8List(0),
    );
  }

  /// Checks whether the given [remoteVersion] is compatible
  /// with the current protocol version.
  ///
  /// Returns `true` if [remoteVersion] matches
  /// [BleConstants.protocolVersion], `false` otherwise.
  static bool isCompatible(int remoteVersion) {
    return remoteVersion == BleConstants.protocolVersion;
  }

  /// Encodes this frame into a byte sequence.
  ///
  /// Format: `[version:1][type:1][length:2-LE][payload:N][crc:1]`
  ///
  /// The length field is encoded as a little-endian uint16.
  /// The CRC-8 is calculated over all bytes except the CRC byte itself.
  Uint8List encode() {
    final length = payload.length;
    final frame = Uint8List(5 + length);
    frame[0] = version;
    frame[1] = type.value;
    frame[2] = length & 0xFF; // length low byte (little-endian)
    frame[3] = (length >> 8) & 0xFF; // length high byte
    if (length > 0) {
      frame.setRange(4, 4 + length, payload);
    }
    frame[4 + length] = crc8(frame.sublist(0, 4 + length));
    return frame;
  }

  /// Decodes a byte sequence into a [ProtocolFrame].
  ///
  /// Returns `null` if:
  /// - [data] is shorter than 5 bytes (minimum frame size)
  /// - The length field does not match the actual data length
  /// - The CRC-8 checksum is incorrect
  /// - The message type byte is not a known [MessageType]
  static ProtocolFrame? decode(Uint8List data) {
    if (data.length < 5) return null;

    final length = data[2] | (data[3] << 8);
    if (data.length != 5 + length) return null;

    final expectedCrc = crc8(data.sublist(0, 4 + length));
    if (data[4 + length] != expectedCrc) return null;

    final messageType = MessageType.fromValue(data[1]);
    if (messageType == null) return null;

    return ProtocolFrame(
      version: data[0],
      type: messageType,
      payload: Uint8List.fromList(data.sublist(4, 4 + length)),
    );
  }

  /// Computes a CRC-8 checksum with polynomial 0x07 (standard CRC-8).
  ///
  /// Uses the bit-shift method (no lookup table) for clarity
  /// and small binary size. Initial value is 0x00.
  ///
  /// Reference test vectors:
  /// - `crc8([0x00])` = `0x00`
  /// - `crc8([0x01])` = `0x07`
  static int crc8(List<int> data) {
    int crc = 0x00;
    for (final byte in data) {
      crc ^= byte;
      for (int i = 0; i < 8; i++) {
        if ((crc & 0x80) != 0) {
          crc = ((crc << 1) ^ 0x07) & 0xFF;
        } else {
          crc = (crc << 1) & 0xFF;
        }
      }
    }
    return crc;
  }
}
