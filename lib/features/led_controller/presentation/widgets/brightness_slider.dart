import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/led_controller_provider.dart';

/// Material 3 Slider wrapper for LED brightness control.
///
/// Displays a "Helligkeit" label with the current percentage value and a
/// [Slider] ranging from 0% to 100% in 1% increments. When [enabled] is
/// `false` (power off), the slider's `onChanged` callback is set to `null`,
/// which triggers Material 3's built-in disabled styling automatically.
///
/// Reads brightness from [ledControllerProvider] and updates it in real time
/// on every drag event (no debounce).
class BrightnessSlider extends ConsumerWidget {
  const BrightnessSlider({super.key, required this.enabled});

  /// When `false`, the slider is disabled (power off state).
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledState = ref.watch(ledControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Helligkeit',
              style: textTheme.labelLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '${(ledState.brightness * 100).round()}%',
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: colorScheme.primary,
            inactiveTrackColor: colorScheme.outline,
            thumbColor: colorScheme.primary,
          ),
          child: Slider(
            value: ledState.brightness,
            min: 0.0,
            max: 1.0,
            divisions: 100,
            onChanged: enabled
                ? (v) =>
                    ref.read(ledControllerProvider.notifier).setBrightness(v)
                : null,
          ),
        ),
      ],
    );
  }
}
