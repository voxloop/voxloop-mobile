import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// An 8x8 circular indicator showing device online/offline status.
///
/// Renders green when [isOnline] is true, gray when false. Uses dark-mode
/// aware color variants from [AppColors]. Wrapped in [Semantics] for
/// screen reader accessibility.
class OnlineStatusDot extends StatelessWidget {
  const OnlineStatusDot({super.key, required this.isOnline});

  /// Whether the device is currently online.
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color color;
    if (isOnline) {
      color = isDark ? AppColors.onlineBadgeDark : AppColors.onlineBadge;
    } else {
      color = isDark ? AppColors.offlineBadgeDark : AppColors.offlineBadge;
    }

    return Semantics(
      label: isOnline ? 'Status: Online' : 'Status: Offline',
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
