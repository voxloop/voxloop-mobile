import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/features/ota_updates/data/github_firmware_update_service.dart';
import 'package:voxloop_mobile/features/ota_updates/domain/models/firmware_manifest.dart';

void main() {
  group('GithubFirmwareUpdateService', () {
    test('parses manifest asset from latest release', () async {
      final service = GithubFirmwareUpdateService(
        apiClient: _FakeGithubReleaseApiClient(
          latestRelease: {
            'name': 'LED Controller 1.3.0',
            'tag_name': 'v1.3.0',
            'body': 'Release notes from GitHub',
            'assets': [
              {
                'name': 'manifest.json',
                'browser_download_url': 'https://example.com/manifest.json',
                'size': 321,
              },
              {
                'name': 'led_controller-1.3.0.bin',
                'browser_download_url': 'https://example.com/fw.bin',
                'size': 4096,
                'digest': 'sha256:abc123',
              },
            ],
          },
          jsonByUri: {
            'https://example.com/manifest.json': {
              'projects': {
                'led_controller': {
                  'version': '1.3.0',
                  'asset_name': 'led_controller-1.3.0.bin',
                  'rollback_supported': true,
                  'release_notes': 'Manifest release notes',
                },
              },
            },
          },
        ),
      );

      final manifest = await service.fetchManifest('led_controller');

      expect(manifest.version, '1.3.0');
      expect(manifest.assetName, 'led_controller-1.3.0.bin');
      expect(manifest.downloadUrl.toString(), 'https://example.com/fw.bin');
      expect(manifest.rollbackSupported, isTrue);
      expect(manifest.sha256, 'abc123');
      expect(manifest.releaseTitle, 'LED Controller 1.3.0');
      expect(manifest.shortReleaseNotes, 'Manifest release notes');
    });

    test('maps socket failures to no-internet errors', () async {
      final service = GithubFirmwareUpdateService(
        apiClient: _FakeGithubReleaseApiClient(
          latestReleaseError: const SocketException('offline'),
        ),
      );

      expect(
        () => service.fetchManifest('led_controller'),
        throwsA(
          isA<FirmwareUpdateException>().having(
            (error) => error.type,
            'type',
            FirmwareUpdateErrorType.noInternet,
          ),
        ),
      );
    });

    test('passes through binary download bytes and progress', () async {
      final manifest = FirmwareManifest(
        projectType: 'led_controller',
        version: '1.3.0',
        assetName: 'led_controller-1.3.0.bin',
        downloadUrl: Uri.parse('https://example.com/fw.bin'),
        rollbackSupported: true,
        releaseTitle: 'Release',
        releaseNotes: '',
        sha256: 'abc123',
        assetSize: 4,
      );
      final service = GithubFirmwareUpdateService(
        apiClient: _FakeGithubReleaseApiClient(
          latestRelease: const {},
          downloadBytesValue: Uint8List.fromList([1, 2, 3, 4]),
        ),
      );

      double? observedProgress;
      final bytes = await service.downloadFirmware(
        manifest,
        onProgress: (progress) => observedProgress = progress,
      );

      expect(bytes, [1, 2, 3, 4]);
      expect(observedProgress, 1.0);
    });

    test(
      'supports led_module lookup when manifest still uses led_controller',
      () async {
        final service = GithubFirmwareUpdateService(
          apiClient: _FakeGithubReleaseApiClient(
            latestRelease: {
              'name': 'LED Controller 1.3.0',
              'assets': [
                {
                  'name': 'manifest.json',
                  'browser_download_url': 'https://example.com/manifest.json',
                  'size': 321,
                },
                {
                  'name': 'led_controller-1.3.0.bin',
                  'browser_download_url': 'https://example.com/fw.bin',
                  'size': 4096,
                },
              ],
            },
            jsonByUri: {
              'https://example.com/manifest.json': {
                'projects': {
                  'led_controller': {
                    'version': '1.3.0',
                    'asset_name': 'led_controller-1.3.0.bin',
                    'rollback_supported': true,
                  },
                },
              },
            },
          ),
        );

        final manifest = await service.fetchManifest('led_module');

        expect(manifest.projectType, 'led_module');
        expect(manifest.version, '1.3.0');
        expect(manifest.assetName, 'led_controller-1.3.0.bin');
      },
    );
  });
}

class _FakeGithubReleaseApiClient extends GithubReleaseApiClient {
  _FakeGithubReleaseApiClient({
    this.latestRelease = const {},
    this.latestReleaseError,
    this.jsonByUri = const {},
    this.downloadBytesValue,
  }) : super(latestReleaseUri: Uri.parse('https://example.com/latest'));

  final Map<String, dynamic> latestRelease;
  final Object? latestReleaseError;
  final Map<String, Map<String, dynamic>> jsonByUri;
  final Uint8List? downloadBytesValue;

  @override
  Future<Map<String, dynamic>> getLatestRelease() async {
    if (latestReleaseError != null) {
      throw latestReleaseError!;
    }
    return latestRelease;
  }

  @override
  Future<Map<String, dynamic>> getJson(Uri uri) async {
    final value = jsonByUri[uri.toString()];
    if (value == null) {
      throw FirmwareUpdateException.manifestUnavailable('missing json');
    }
    return value;
  }

  @override
  Future<Uint8List> downloadBytes(
    Uri uri, {
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(1.0);
    return downloadBytesValue ?? Uint8List(0);
  }
}
