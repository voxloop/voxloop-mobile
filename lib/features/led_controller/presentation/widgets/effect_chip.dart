import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// FilterChip widget for LED effect selection.
///
/// Renders a Material 3 [FilterChip] with custom styling for active/inactive
/// states. When [isSelected] is `true`, the chip uses the accent color fill
/// with white text/icon. When `false`, it uses the secondary surface with
/// subdued text.
///
/// Does NOT own state -- receives [isSelected] and [onSelected] from the
/// parent panel widget which manages effect state via the provider.
class EffectChip extends StatelessWidget {
  const EffectChip({
    super.key,
    required this.effectKey,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.enabled,
    required this.onSelected,
  });

  /// Unique identifier for this effect (e.g. 'rainbow', 'pulse').
  final String effectKey;

  /// Display label shown on the chip (e.g. 'Regenbogen').
  final String label;

  /// Icon displayed as the chip avatar.
  final IconData icon;

  /// Whether this effect is currently active.
  final bool isSelected;

  /// Whether the chip is interactive (disabled when power is off).
  final bool enabled;

  /// Callback when the chip is tapped. Receives `true` if being selected,
  /// `false` if being deselected.
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      avatar: Icon(
        icon,
        size: 18,
        color: isSelected ? colorScheme.onPrimary : AppColors.textSecondary,
      ),
      label: Text(label),
      labelStyle: textTheme.labelLarge?.copyWith(
        color: isSelected ? colorScheme.onPrimary : AppColors.textSecondary,
      ),
      selectedColor: colorScheme.primary,
      backgroundColor: colorScheme.surfaceContainerLow,
      side: BorderSide(
        color: isSelected ? colorScheme.primary : colorScheme.outline,
        width: isSelected ? 2 : 1,
      ),
      onSelected: enabled ? onSelected : null,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
