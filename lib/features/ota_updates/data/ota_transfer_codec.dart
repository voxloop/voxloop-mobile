import 'dart:convert';
import 'dart:typed_data';

import '../../../core/ble/ble_constants.dart';
import '../../../core/ble/models/protocol_frame.dart';
import '../domain/models/firmware_manifest.dart';

class OtaTransferCodec {
  const OtaTransferCodec._();

  static Uint8List begin(FirmwareManifest manifest, int byteCount) {
    return _frame(
      MessageType.otaBegin,
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'version': manifest.version,
            'size': byteCount,
            'sha256': manifest.sha256,
            'rollback_supported': manifest.rollbackSupported,
          }),
        ),
      ),
    );
  }

  static Uint8List data(Uint8List chunk) {
    return _frame(MessageType.otaData, chunk);
  }

  static Uint8List end(FirmwareManifest manifest, int byteCount) {
    return _frame(
      MessageType.otaEnd,
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'version': manifest.version,
            'size': byteCount,
            'asset_name': manifest.assetName,
          }),
        ),
      ),
    );
  }

  static Uint8List _frame(MessageType type, Uint8List payload) {
    return Uint8List.fromList(
      ProtocolFrame(
        version: BleConstants.protocolVersion,
        type: type,
        payload: payload,
      ).encode(),
    );
  }
}
