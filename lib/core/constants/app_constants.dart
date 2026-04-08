/// App-wide constants for voxloop.
class AppConstants {
  AppConstants._();

  /// The display name of the app.
  static const String appTitle = 'voxloop';

  /// The project website URL.
  static const String websiteUrl = 'https://voxloop.de';

  /// Current app version string.
  static const String appVersion = '1.0.0';

  /// Latest GitHub release endpoint for OTA discovery.
  ///
  /// The repository slug is kept here so the OTA flow can be repointed without
  /// changing parser or UI logic.
  static final Uri firmwareLatestReleaseUri = Uri.parse(
    'https://api.github.com/repos/voxloop/voxloop-firmware/releases/latest',
  );

  /// Manifest asset name expected inside the latest release.
  static const String firmwareManifestAssetName = 'manifest.json';
}
