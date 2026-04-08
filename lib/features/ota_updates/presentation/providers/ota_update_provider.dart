import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ble/models/device.dart';
import '../../../../core/transport/transport_connection_provider.dart';
import '../../../../core/transport/transport_connection_state.dart';
import '../../../devices/presentation/providers/device_list_provider.dart';
import '../../data/github_firmware_update_service.dart';
import '../../data/ota_transfer_codec.dart';
import '../../domain/models/firmware_manifest.dart';
import '../../domain/models/ota_update_state.dart';

final otaUpdateProvider = NotifierProvider<OtaUpdateNotifier, OtaUpdateState>(
  OtaUpdateNotifier.new,
);

class OtaUpdateNotifier extends Notifier<OtaUpdateState> {
  static const int _chunkSize = 1024;

  @override
  OtaUpdateState build() => const OtaUpdateState();

  Future<void> checkForUpdate(Device device) async {
    state = state.copyWith(
      stage: OtaUpdateStage.checking,
      manifest: () => null,
      progress: 0,
      statusMessage: () => 'Prüfe auf Updates...',
      errorMessage: () => null,
    );

    try {
      final manifest = await ref
          .read(firmwareUpdateServiceProvider)
          .fetchManifest(device.projectType);

      if (manifest.isNewerThan(device.firmwareVersion)) {
        state = state.copyWith(
          stage: OtaUpdateStage.updateAvailable,
          manifest: () => manifest,
          progress: 0,
          statusMessage: () => 'Version ${manifest.version} ist verfügbar.',
          errorMessage: () => null,
        );
        return;
      }

      state = state.copyWith(
        stage: OtaUpdateStage.upToDate,
        manifest: () => manifest,
        progress: 0,
        statusMessage: () =>
            'Firmware ${device.firmwareVersion} ist bereits aktuell.',
        errorMessage: () => null,
      );
    } on FirmwareUpdateException catch (error) {
      if (error.type == FirmwareUpdateErrorType.noInternet) {
        state = state.copyWith(
          stage: OtaUpdateStage.skippedOffline,
          manifest: () => null,
          progress: 0,
          statusMessage: () => error.userMessage,
          errorMessage: () => null,
        );
        return;
      }

      state = state.copyWith(
        stage: OtaUpdateStage.failure,
        manifest: () => null,
        progress: 0,
        statusMessage: () => null,
        errorMessage: () => error.userMessage,
      );
    }
  }

  Future<void> installUpdate(Device device) async {
    final manifest = state.manifest;
    if (manifest == null) {
      return;
    }

    if (!manifest.rollbackSupported) {
      state = state.copyWith(
        stage: OtaUpdateStage.failure,
        progress: 0,
        statusMessage: () => null,
        errorMessage: () =>
            'Dieses Release meldet keinen Rollback-Schutz und wird deshalb '
            'nicht installiert.',
      );
      return;
    }

    state = state.copyWith(
      stage: OtaUpdateStage.downloading,
      progress: 0,
      statusMessage: () => 'Bereite WiFi-Update vor...',
      errorMessage: () => null,
    );

    await ref
        .read(transportConnectionProvider.notifier)
        .upgradeToWifi(device.id);
    final transportState = ref.read(transportConnectionProvider);
    if (transportState.activeTransport != ActiveTransport.wifi) {
      state = state.copyWith(
        stage: OtaUpdateStage.failure,
        progress: 0,
        statusMessage: () => null,
        errorMessage: () =>
            transportState.statusMessage ??
            'Firmware-Updates brauchen eine aktive WiFi-Verbindung.',
      );
      return;
    }

    try {
      final firmwareBytes = await ref
          .read(firmwareUpdateServiceProvider)
          .downloadFirmware(
            manifest,
            onProgress: (progress) {
              state = state.copyWith(
                stage: OtaUpdateStage.downloading,
                progress: progress * 0.5,
                statusMessage: () => 'Firmware wird heruntergeladen...',
                errorMessage: () => null,
              );
            },
          );

      await _transferFirmware(device, manifest, firmwareBytes);
      ref
          .read(deviceListProvider.notifier)
          .setFirmwareVersion(device.id, manifest.version);
      state = state.copyWith(
        stage: OtaUpdateStage.success,
        progress: 1.0,
        statusMessage: () =>
            'Firmware ${manifest.version} wurde übertragen. Das Gerät '
            'startet jetzt neu.',
        errorMessage: () => null,
      );
    } on FirmwareUpdateException catch (error) {
      if (error.type == FirmwareUpdateErrorType.noInternet) {
        state = state.copyWith(
          stage: OtaUpdateStage.failure,
          progress: 0,
          statusMessage: () => null,
          errorMessage: () =>
              'Der Firmware-Download wurde durch fehlendes Internet '
              'unterbrochen.',
        );
        return;
      }

      state = state.copyWith(
        stage: OtaUpdateStage.failure,
        progress: 0,
        statusMessage: () => null,
        errorMessage: () => error.userMessage,
      );
    } on StateError catch (error) {
      state = state.copyWith(
        stage: OtaUpdateStage.failure,
        progress: 0,
        statusMessage: () => null,
        errorMessage: () => error.message,
      );
    } catch (_) {
      state = state.copyWith(
        stage: OtaUpdateStage.failure,
        progress: 0,
        statusMessage: () => null,
        errorMessage: () => 'Die Firmware konnte nicht übertragen werden.',
      );
    }
  }

  Future<void> _transferFirmware(
    Device device,
    FirmwareManifest manifest,
    Uint8List firmwareBytes,
  ) async {
    await ref
        .read(transportConnectionProvider.notifier)
        .sendOta(
          device.id,
          OtaTransferCodec.begin(manifest, firmwareBytes.length),
        );

    int offset = 0;
    while (offset < firmwareBytes.length) {
      final end = (offset + _chunkSize) > firmwareBytes.length
          ? firmwareBytes.length
          : offset + _chunkSize;
      final chunk = Uint8List.fromList(firmwareBytes.sublist(offset, end));
      await ref
          .read(transportConnectionProvider.notifier)
          .sendOta(device.id, OtaTransferCodec.data(chunk));
      offset = end;

      final transferProgress = firmwareBytes.isEmpty
          ? 1.0
          : offset / firmwareBytes.length;
      state = state.copyWith(
        stage: OtaUpdateStage.transferring,
        progress: 0.5 + (transferProgress * 0.5),
        statusMessage: () => 'Firmware wird übertragen...',
        errorMessage: () => null,
      );
    }

    await ref
        .read(transportConnectionProvider.notifier)
        .sendOta(
          device.id,
          OtaTransferCodec.end(manifest, firmwareBytes.length),
        );
  }
}
