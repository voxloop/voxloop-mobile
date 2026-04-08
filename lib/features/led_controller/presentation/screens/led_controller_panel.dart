import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import '../../../devices/presentation/providers/device_list_provider.dart';
import '../../../devices/presentation/widgets/online_status_dot.dart';
import '../../domain/led_module_demo_capabilities.dart';
import '../providers/led_controller_provider.dart';
import '../widgets/brightness_slider.dart';
import '../widgets/effect_chip.dart';
import '../widgets/hex_code_display.dart';
import '../widgets/hsv_color_wheel.dart';
import '../widgets/power_toggle_button.dart';
import '../widgets/preview_swatch.dart';

/// Main panel widget assembling all LED control widgets.
///
/// This is the body content of [DeviceControlScreen] -- it does NOT create
/// its own Scaffold (the parent provides it). Reads device metadata from
/// [deviceListProvider] for the header and LED state from
/// [ledControllerProvider] for all controls.
///
/// Layout order (per UI-SPEC):
/// 1. Device header card (name, status dot, connection type, power toggle)
/// 2. Preview swatch (current color / dark when off)
/// 3. Color picker section (color wheel + hex code)
/// 4. Brightness slider section
/// 5. Effects section (3 filter chips)
///
/// When power is off, all controls below the header are dimmed to 50%
/// opacity via [AnimatedOpacity] and interaction is disabled.
class LedControllerPanel extends ConsumerWidget {
  const LedControllerPanel({super.key, required this.deviceId});

  /// The unique identifier of the device to control.
  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledState = ref.watch(ledControllerProvider);
    final devices = ref.watch(deviceListProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Find the device by ID.
    final deviceIndex = devices.indexWhere((d) => d.id == deviceId);
    if (deviceIndex == -1) {
      return const Center(child: Text('Gerät nicht gefunden'));
    }
    final device = devices[deviceIndex];

    // Respect reduced motion preference for power dimming animation.
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    final dimmingDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 200);

    // Connection subtitle.
    final connectionSubtitle = device.connectionType == 'none'
        ? 'Nicht verbunden'
        : '${Device.connectionTypeLabel(device.connectionType)} verbunden';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // DEVICE HEADER SECTION
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              0,
            ),
            child: Card(
              color: colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              OnlineStatusDot(isOnline: device.isOnline),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                device.name,
                                style: textTheme.headlineMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            connectionSubtitle,
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PowerToggleButton(
                      isPowerOn: ledState.isPowerOn,
                      onToggle: () {
                        HapticFeedback.mediumImpact();
                        ref.read(ledControllerProvider.notifier).togglePower();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Controls area -- dimmed when power is off.
          AnimatedOpacity(
            opacity: ledState.isPowerOn ? 1.0 : 0.5,
            duration: dimmingDuration,
            curve: Curves.easeOut,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PREVIEW SWATCH SECTION
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: PreviewSwatch(
                    color: ledState.color,
                    hexCode: ledState.hexCode,
                    isPowerOn: ledState.isPowerOn,
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // COLOR PICKER SECTION
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: _buildColorSection(context, ref, ledState, textTheme),
                ),

                const SizedBox(height: AppSpacing.lg),

                // BRIGHTNESS SECTION
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: BrightnessSlider(enabled: ledState.isPowerOn),
                ),

                const SizedBox(height: AppSpacing.lg),

                // EFFECTS SECTION
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: _buildEffectsSection(
                    context,
                    ref,
                    ledState,
                    textTheme,
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the color picker section with label, HSV wheel, and hex display.
  Widget _buildColorSection(
    BuildContext context,
    WidgetRef ref,
    dynamic ledState,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Farbe',
          style: textTheme.labelLarge?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(child: HsvColorWheel(enabled: ledState.isPowerOn)),
        const SizedBox(height: AppSpacing.md),
        Center(child: HexCodeDisplay(hexCode: ledState.hexCode)),
      ],
    );
  }

  /// Builds the effects section with label and horizontally scrollable chips.
  Widget _buildEffectsSection(
    BuildContext context,
    WidgetRef ref,
    dynamic ledState,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Effekte',
          style: textTheme.labelLarge?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final effect
                  in ledModuleDemoCapabilities.supportedEffects) ...[
                EffectChip(
                  effectKey: effect.key,
                  label: effect.label,
                  icon: _iconForEffect(effect.key),
                  isSelected: ledState.activeEffect == effect.key,
                  enabled: ledState.isPowerOn,
                  onSelected: (sel) => ref
                      .read(ledControllerProvider.notifier)
                      .setEffect(sel ? effect.key : null),
                ),
                if (effect != ledModuleDemoCapabilities.supportedEffects.last)
                  const SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ],
    );
  }

  IconData _iconForEffect(String effectKey) {
    switch (effectKey) {
      case 'rainbow':
        return Icons.auto_awesome;
      case 'pulse':
        return Icons.waves;
      case 'colorCycle':
        return Icons.palette;
      default:
        return Icons.blur_on;
    }
  }
}
