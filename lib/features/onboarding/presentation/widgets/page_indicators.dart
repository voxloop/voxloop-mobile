import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Animated dot page indicators for the onboarding flow.
///
/// Shows [pageCount] dots in a horizontal row. The active dot is a
/// 24x8 rounded pill in the accent color; inactive dots are 8x8
/// circles in a faded secondary color.
///
/// Animation respects the user's reduced-motion accessibility setting.
class PageIndicators extends StatelessWidget {
  const PageIndicators({
    super.key,
    required this.currentPage,
    required this.pageCount,
  });

  /// The zero-based index of the currently active page.
  final int currentPage;

  /// The total number of pages (dots to display).
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.of(context).disableAnimations;

    return Semantics(
      label: 'Seite ${currentPage + 1} von $pageCount',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(pageCount, (index) {
          final isActive = index == currentPage;

          return AnimatedContainer(
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
            ),
            width: isActive ? 24.0 : 8.0,
            height: 8.0,
            decoration: BoxDecoration(
              color: isActive
                  ? Theme.of(context).colorScheme.primary
                  : AppColors.textSecondary.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(
                AppSpacing.radiusSm,
              ),
            ),
          );
        }),
      ),
    );
  }
}
