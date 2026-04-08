import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// AnimatedContainer showing the current LED color preview.
///
/// Displays a full-width rounded rectangle filled with the current color
/// (or dark when power is off). A contrast-adaptive hex code label is
/// centered inside the swatch.
///
/// The color transition is animated at 100ms for smooth visual feedback
/// during slider/wheel interaction. If the user has enabled reduced motion
/// via [MediaQuery.disableAnimations], the animation duration is set to
/// [Duration.zero] for an instant transition.
class PreviewSwatch extends StatelessWidget {
  const PreviewSwatch({
    super.key,
    required this.color,
    required this.hexCode,
    required this.isPowerOn,
  });

  /// The current LED color derived from HSV state.
  final Color color;

  /// Hex code string to display (e.g. '#FF8800').
  final String hexCode;

  /// Whether the LED strip is powered on. When `false`, the swatch
  /// shows a dark color regardless of the selected color.
  final bool isPowerOn;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final displayColor =
        isPowerOn ? color : const Color(0xFF1A1A1A);

    // Contrast-adaptive text: white on dark swatches, black on light swatches.
    final textColor = displayColor.computeLuminance() < 0.5
        ? Colors.white
        : const Color(0xFF1A1A1A);

    // Respect reduced motion preference.
    final disableAnimations =
        MediaQuery.of(context).disableAnimations;
    final animationDuration =
        disableAnimations ? Duration.zero : const Duration(milliseconds: 100);

    return Semantics(
      label: 'Farbvorschau: $hexCode',
      child: AnimatedContainer(
        duration: animationDuration,
        curve: Curves.easeInOut,
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          color: displayColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colorScheme.outline, width: 1),
        ),
        child: Center(
          child: Text(
            hexCode,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
