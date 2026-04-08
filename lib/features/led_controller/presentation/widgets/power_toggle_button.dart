import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// IconButton + label widget for LED power on/off toggle.
///
/// Displays a power icon with "An" or "Aus" label below it. The icon and
/// label color changes between accent (on) and secondary text (off).
///
/// Does NOT call HapticFeedback directly -- the parent panel handles haptic
/// feedback in the [onToggle] callback.
class PowerToggleButton extends StatelessWidget {
  const PowerToggleButton({
    super.key,
    required this.isPowerOn,
    required this.onToggle,
  });

  /// Whether the LED strip is currently powered on.
  final bool isPowerOn;

  /// Callback invoked when the power button is tapped.
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final color = isPowerOn ? colorScheme.primary : AppColors.textSecondary;

    return Semantics(
      label:
          'Ein-Aus-Schalter, ${isPowerOn ? "eingeschaltet" : "ausgeschaltet"}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.power_settings_new, size: 24),
            color: color,
            onPressed: onToggle,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
          Text(
            isPowerOn ? 'An' : 'Aus',
            style: textTheme.labelLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
