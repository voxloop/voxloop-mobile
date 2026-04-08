import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Reusable single-page template for onboarding screens.
///
/// Renders a vertically-centered layout with a large icon, heading,
/// body text, and optional children (e.g. Info-Card on screen 2,
/// CTA button on screen 3).
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.icon,
    required this.heading,
    required this.body,
    this.children,
  });

  /// The large icon displayed at the top of the page.
  final IconData icon;

  /// The heading text (e.g. "Was ist voxloop?").
  final String heading;

  /// The body text explaining the screen's purpose.
  final String body;

  /// Optional additional widgets rendered below the body text
  /// (e.g. Info-Card, CTA button).
  final List<Widget>? children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              heading,
              style: theme.textTheme.displayLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (children != null) ...children!,
          ],
        ),
      ),
    );
  }
}
