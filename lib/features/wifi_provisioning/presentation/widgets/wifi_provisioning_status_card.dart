import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

enum WifiProvisioningStatusTone { info, success, error }

/// Inline status card for provisioning progress and result feedback.
class WifiProvisioningStatusCard extends StatelessWidget {
  const WifiProvisioningStatusCard({
    super.key,
    required this.tone,
    required this.title,
    required this.message,
    this.loading = false,
  });

  final WifiProvisioningStatusTone tone;
  final String title;
  final String message;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = switch (tone) {
      WifiProvisioningStatusTone.info => colorScheme.primary,
      WifiProvisioningStatusTone.success => colorScheme.tertiary,
      WifiProvisioningStatusTone.error => colorScheme.error,
    };

    return Card(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(color: accentColor, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (loading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: accentColor,
                ),
              )
            else
              Icon(_iconForTone(tone), color: accentColor),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(message, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForTone(WifiProvisioningStatusTone tone) {
    switch (tone) {
      case WifiProvisioningStatusTone.info:
        return Icons.info_outline;
      case WifiProvisioningStatusTone.success:
        return Icons.check_circle_outline;
      case WifiProvisioningStatusTone.error:
        return Icons.error_outline;
    }
  }
}
