import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// Informational screen shown when a device's project type is not recognized
/// by the [ProjectUiRegistry].
///
/// Displays a friendly message suggesting the user check for app updates,
/// along with the device ID and (if available) the unrecognized project type.
class FallbackDeviceScreen extends StatelessWidget {
  const FallbackDeviceScreen({
    super.key,
    required this.deviceId,
    this.projectType,
  });

  /// The unique identifier of the connected device.
  final String deviceId;

  /// The unrecognized project type string, if available.
  final String? projectType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.device_unknown,
              size: 64,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Unbekanntes Gerät',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                'Dieser Gerätetyp wird von der App noch nicht '
                'unterstützt. Prüfe, ob ein App-Update verfügbar ist.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (projectType != null)
              Text(
                'Typ: $projectType',
                style: theme.textTheme.labelMedium,
              ),
            Text(
              'Geräte-ID: $deviceId',
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}
