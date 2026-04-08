/// Parsed OTA manifest entry for a single voxloop project type.
class FirmwareManifest {
  const FirmwareManifest({
    required this.projectType,
    required this.version,
    required this.assetName,
    required this.downloadUrl,
    required this.rollbackSupported,
    required this.releaseTitle,
    required this.releaseNotes,
    this.sha256,
    this.assetSize,
  });

  final String projectType;
  final String version;
  final String assetName;
  final Uri downloadUrl;
  final bool rollbackSupported;
  final String releaseTitle;
  final String releaseNotes;
  final String? sha256;
  final int? assetSize;

  bool isNewerThan(String installedVersion) {
    return compareVersions(version, installedVersion) > 0;
  }

  String get shortReleaseNotes {
    final trimmed = releaseNotes.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    return trimmed.split('\n').first.trim();
  }

  static int compareVersions(String left, String right) {
    final leftParts = _numericParts(left);
    final rightParts = _numericParts(right);
    final maxLength = leftParts.length > rightParts.length
        ? leftParts.length
        : rightParts.length;

    for (int index = 0; index < maxLength; index++) {
      final leftValue = index < leftParts.length ? leftParts[index] : 0;
      final rightValue = index < rightParts.length ? rightParts[index] : 0;
      if (leftValue != rightValue) {
        return leftValue.compareTo(rightValue);
      }
    }

    return 0;
  }

  static List<int> _numericParts(String input) {
    final matches = RegExp(r'\d+').allMatches(input);
    if (matches.isEmpty) {
      return const [0];
    }

    return matches.map((match) => int.parse(match.group(0)!)).toList();
  }
}
