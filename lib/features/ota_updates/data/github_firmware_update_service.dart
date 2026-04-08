import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/project_types.dart';
import '../domain/models/firmware_manifest.dart';

final firmwareUpdateServiceProvider = Provider<FirmwareUpdateService>((ref) {
  return GithubFirmwareUpdateService(
    apiClient: GithubReleaseApiClient(
      latestReleaseUri: AppConstants.firmwareLatestReleaseUri,
    ),
  );
});

abstract class FirmwareUpdateService {
  Future<FirmwareManifest> fetchManifest(String projectType);

  Future<Uint8List> downloadFirmware(
    FirmwareManifest manifest, {
    void Function(double progress)? onProgress,
  });
}

enum FirmwareUpdateErrorType {
  noInternet,
  unsupportedProjectType,
  manifestUnavailable,
  downloadFailed,
}

class FirmwareUpdateException implements Exception {
  const FirmwareUpdateException(this.type, this.userMessage);

  final FirmwareUpdateErrorType type;
  final String userMessage;

  factory FirmwareUpdateException.noInternet() {
    return const FirmwareUpdateException(
      FirmwareUpdateErrorType.noInternet,
      'Update-Prüfung übersprungen, kein Internet verfügbar.',
    );
  }

  factory FirmwareUpdateException.unsupportedProjectType(String projectType) {
    return FirmwareUpdateException(
      FirmwareUpdateErrorType.unsupportedProjectType,
      'Für den Projekttyp "$projectType" ist noch kein OTA-Manifest '
      'hinterlegt.',
    );
  }

  factory FirmwareUpdateException.manifestUnavailable(String message) {
    return FirmwareUpdateException(
      FirmwareUpdateErrorType.manifestUnavailable,
      message,
    );
  }

  factory FirmwareUpdateException.downloadFailed() {
    return const FirmwareUpdateException(
      FirmwareUpdateErrorType.downloadFailed,
      'Die Firmware konnte nicht heruntergeladen werden.',
    );
  }

  @override
  String toString() => userMessage;
}

class GithubFirmwareUpdateService implements FirmwareUpdateService {
  GithubFirmwareUpdateService({required GithubReleaseApiClient apiClient})
    : _apiClient = apiClient;

  final GithubReleaseApiClient _apiClient;

  @override
  Future<FirmwareManifest> fetchManifest(String projectType) async {
    try {
      final releaseJson = await _apiClient.getLatestRelease();
      final assets = _parseAssets(releaseJson['assets']);
      final manifestAsset = assets.where((asset) {
        return asset.name == AppConstants.firmwareManifestAssetName;
      }).firstOrNull;

      if (manifestAsset == null) {
        throw FirmwareUpdateException.manifestUnavailable(
          'Im neuesten GitHub Release fehlt die Datei '
          '${AppConstants.firmwareManifestAssetName}.',
        );
      }

      final manifestJson = await _apiClient.getJson(manifestAsset.downloadUrl);
      final manifestEntry = _resolveManifestEntry(manifestJson, projectType);
      final firmwareAsset = _resolveFirmwareAsset(
        projectType,
        manifestEntry,
        assets,
      );

      return FirmwareManifest(
        projectType: projectType,
        version: _readRequiredString(manifestEntry, 'version'),
        assetName: firmwareAsset.name,
        downloadUrl: firmwareAsset.downloadUrl,
        rollbackSupported: manifestEntry['rollback_supported'] == true,
        releaseTitle:
            releaseJson['name'] as String? ??
            releaseJson['tag_name'] as String? ??
            'Firmware Release',
        releaseNotes:
            manifestEntry['release_notes'] as String? ??
            releaseJson['body'] as String? ??
            '',
        sha256: _normalizeSha256(
          manifestEntry['sha256'] as String? ?? firmwareAsset.digest,
        ),
        assetSize: firmwareAsset.size,
      );
    } on FirmwareUpdateException {
      rethrow;
    } on SocketException {
      throw FirmwareUpdateException.noInternet();
    } on TimeoutException {
      throw FirmwareUpdateException.noInternet();
    } catch (_) {
      throw FirmwareUpdateException.manifestUnavailable(
        'Das OTA-Manifest konnte nicht gelesen werden.',
      );
    }
  }

  @override
  Future<Uint8List> downloadFirmware(
    FirmwareManifest manifest, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      return await _apiClient.downloadBytes(
        manifest.downloadUrl,
        onProgress: onProgress,
      );
    } on SocketException {
      throw FirmwareUpdateException.downloadFailed();
    } on TimeoutException {
      throw FirmwareUpdateException.downloadFailed();
    } on FirmwareUpdateException {
      rethrow;
    } catch (_) {
      throw FirmwareUpdateException.downloadFailed();
    }
  }

  Map<String, dynamic> _resolveManifestEntry(
    Map<String, dynamic> manifestJson,
    String projectType,
  ) {
    for (final candidate in ProjectTypes.otaLookupOrder(projectType)) {
      if (manifestJson['project_type'] == candidate) {
        return manifestJson;
      }

      final projects = manifestJson['projects'];
      if (projects is Map<String, dynamic>) {
        final entry = projects[candidate];
        if (entry is Map<String, dynamic>) {
          return entry;
        }
        if (entry is Map) {
          return Map<String, dynamic>.from(entry);
        }
      }
    }

    throw FirmwareUpdateException.unsupportedProjectType(projectType);
  }

  _GithubReleaseAsset _resolveFirmwareAsset(
    String projectType,
    Map<String, dynamic> manifestEntry,
    List<_GithubReleaseAsset> assets,
  ) {
    final candidateTypes = ProjectTypes.otaLookupOrder(projectType);
    final assetName = manifestEntry['asset_name'] as String?;
    if (assetName != null) {
      final match = assets
          .where((asset) => asset.name == assetName)
          .firstOrNull;
      if (match != null) {
        return match;
      }
    }

    final binAssets = assets
        .where((asset) => asset.name.endsWith('.bin'))
        .toList();
    final projectMatch = binAssets.where((asset) {
      return candidateTypes.any(asset.name.contains);
    }).firstOrNull;
    if (projectMatch != null) {
      return projectMatch;
    }
    if (binAssets.length == 1) {
      return binAssets.single;
    }

    throw FirmwareUpdateException.manifestUnavailable(
      'Im GitHub Release wurde kein passendes Firmware-Asset gefunden.',
    );
  }

  String _readRequiredString(Map<String, dynamic> json, String key) {
    final value = json[key] as String?;
    if (value == null || value.trim().isEmpty) {
      throw FirmwareUpdateException.manifestUnavailable(
        'Im OTA-Manifest fehlt das Feld "$key".',
      );
    }

    return value;
  }

  String? _normalizeSha256(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    if (value.startsWith('sha256:')) {
      return value.substring('sha256:'.length);
    }

    return value;
  }

  List<_GithubReleaseAsset> _parseAssets(Object? rawAssets) {
    if (rawAssets is! List) {
      return const [];
    }

    return rawAssets
        .whereType<Map>()
        .map(
          (asset) =>
              _GithubReleaseAsset.fromJson(Map<String, dynamic>.from(asset)),
        )
        .toList();
  }
}

class GithubReleaseApiClient {
  GithubReleaseApiClient({
    required Uri latestReleaseUri,
    HttpClient Function()? httpClientFactory,
  }) : _latestReleaseUri = latestReleaseUri,
       _httpClientFactory = httpClientFactory ?? HttpClient.new;

  final Uri _latestReleaseUri;
  final HttpClient Function() _httpClientFactory;

  Future<Map<String, dynamic>> getLatestRelease() => getJson(_latestReleaseUri);

  Future<Map<String, dynamic>> getJson(Uri uri) async {
    final client = _httpClientFactory();
    try {
      final response = await _get(client, uri, acceptJson: true);
      final body = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map) {
        throw FirmwareUpdateException.manifestUnavailable(
          'GitHub hat kein JSON-Objekt für das OTA-Manifest geliefert.',
        );
      }

      return Map<String, dynamic>.from(decoded);
    } finally {
      client.close(force: true);
    }
  }

  Future<Uint8List> downloadBytes(
    Uri uri, {
    void Function(double progress)? onProgress,
  }) async {
    final client = _httpClientFactory();
    try {
      final response = await _get(client, uri, acceptJson: false);
      final bytes = BytesBuilder(copy: false);
      final totalBytes = response.contentLength > 0
          ? response.contentLength
          : null;
      int receivedBytes = 0;

      await for (final chunk in response) {
        bytes.add(chunk);
        receivedBytes += chunk.length;
        if (onProgress != null && totalBytes != null) {
          onProgress((receivedBytes / totalBytes).clamp(0.0, 1.0));
        }
      }

      onProgress?.call(1.0);
      return bytes.takeBytes();
    } finally {
      client.close(force: true);
    }
  }

  Future<HttpClientResponse> _get(
    HttpClient client,
    Uri uri, {
    required bool acceptJson,
  }) async {
    final request = await client
        .getUrl(uri)
        .timeout(const Duration(seconds: 10));
    request.headers.set(HttpHeaders.userAgentHeader, 'voxloop-mobile');
    if (acceptJson) {
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      request.headers.set('X-GitHub-Api-Version', '2022-11-28');
    }

    final response = await request.close().timeout(const Duration(seconds: 20));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }

    await response.drain<void>();
    throw FirmwareUpdateException.manifestUnavailable(
      'GitHub Release konnte nicht geladen werden (HTTP ${response.statusCode}).',
    );
  }
}

class _GithubReleaseAsset {
  const _GithubReleaseAsset({
    required this.name,
    required this.downloadUrl,
    this.size,
    this.digest,
  });

  factory _GithubReleaseAsset.fromJson(Map<String, dynamic> json) {
    return _GithubReleaseAsset(
      name: json['name'] as String? ?? '',
      downloadUrl: Uri.parse(json['browser_download_url'] as String),
      size: json['size'] as int?,
      digest: json['digest'] as String?,
    );
  }

  final String name;
  final Uri downloadUrl;
  final int? size;
  final String? digest;
}
