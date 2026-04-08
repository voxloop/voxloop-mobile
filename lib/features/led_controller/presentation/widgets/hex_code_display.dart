import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Icon + text row widget for displaying the current hex color code.
///
/// Shows a tag icon followed by the hex code string (e.g. '#FF8800').
/// This is a simple stateless widget that does not read any provider --
/// it receives the hex code as a parameter from the parent.
class HexCodeDisplay extends StatelessWidget {
  const HexCodeDisplay({super.key, required this.hexCode});

  /// The hex color code string to display (e.g. '#FF8800').
  final String hexCode;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.tag,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          hexCode,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
