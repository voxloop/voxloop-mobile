import 'firmware_manifest.dart';

enum OtaUpdateStage {
  idle,
  checking,
  skippedOffline,
  upToDate,
  updateAvailable,
  downloading,
  transferring,
  success,
  failure,
}

class OtaUpdateState {
  const OtaUpdateState({
    this.stage = OtaUpdateStage.idle,
    this.manifest,
    this.progress = 0,
    this.statusMessage,
    this.errorMessage,
  });

  final OtaUpdateStage stage;
  final FirmwareManifest? manifest;
  final double progress;
  final String? statusMessage;
  final String? errorMessage;

  bool get isBusy =>
      stage == OtaUpdateStage.checking ||
      stage == OtaUpdateStage.downloading ||
      stage == OtaUpdateStage.transferring;

  bool get canInstall =>
      stage == OtaUpdateStage.updateAvailable &&
      manifest != null &&
      manifest!.rollbackSupported;

  OtaUpdateState copyWith({
    OtaUpdateStage? stage,
    FirmwareManifest? Function()? manifest,
    double? progress,
    String? Function()? statusMessage,
    String? Function()? errorMessage,
  }) {
    return OtaUpdateState(
      stage: stage ?? this.stage,
      manifest: manifest != null ? manifest() : this.manifest,
      progress: progress ?? this.progress,
      statusMessage: statusMessage != null
          ? statusMessage()
          : this.statusMessage,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
