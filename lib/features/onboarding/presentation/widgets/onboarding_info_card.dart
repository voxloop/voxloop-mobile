import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Android-only Info-Card explaining the location permission requirement.
///
/// On Android, BLE scanning requires location permission. This card
/// contextually explains why, before the app actually requests it.
/// On iOS and other platforms, this widget renders nothing.
///
/// Uses [defaultTargetPlatform] instead of `Platform.isAndroid` from
/// `dart:io` so the widget is testable via [debugDefaultTargetPlatformOverride].
class OnboardingInfoCard extends StatelessWidget {
  const OnboardingInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Semantics(
      label: 'Hinweis: Android braucht Standort-Zugriff für '
          'Bluetooth-Scan. Deine Position wird nicht gespeichert.',
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              size: 24,
              color: theme.colorScheme.primary.withValues(alpha: 0.6),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Standort-Berechtigung',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Android braucht Standort-Zugriff für '
                    'Bluetooth-Scan. Deine Position wird '
                    'nicht gespeichert.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
