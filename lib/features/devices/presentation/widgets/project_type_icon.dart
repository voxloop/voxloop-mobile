import 'package:flutter/material.dart';

import '../../../../core/constants/project_types.dart';
import '../../../../core/theme/app_colors.dart';

/// A tinted circular icon container representing a device's project type.
///
/// Displays [Icons.lightbulb_outline] for LED module types (accent-tinted)
/// or [Icons.developer_board] for unknown types (gray-tinted). The icon
/// is centered within a circular container of the given [size].
class ProjectTypeIcon extends StatelessWidget {
  const ProjectTypeIcon({super.key, required this.projectType, this.size = 40});

  /// The project type identifier (e.g. 'led_module').
  final String projectType;

  /// Container diameter in logical pixels. Defaults to 40.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final IconData icon;
    final Color backgroundColor;
    final Color iconColor;

    switch (projectType) {
      case ProjectTypes.ledController:
      case ProjectTypes.ledModule:
        icon = Icons.lightbulb_outline;
        backgroundColor = colorScheme.primary.withValues(alpha: 0.15);
        iconColor = colorScheme.primary;
      default:
        icon = Icons.developer_board;
        backgroundColor = AppColors.textSecondary.withValues(alpha: 0.10);
        iconColor = AppColors.textSecondary;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Center(
        child: Icon(icon, size: size * 0.5, color: iconColor),
      ),
    );
  }
}
