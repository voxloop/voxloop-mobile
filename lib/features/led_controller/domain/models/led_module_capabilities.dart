import 'led_effect_definition.dart';

/// App-side contract for the planned voxloop LED module API surface.
///
/// The current UI only uses a subset of these fields, but the structure
/// already mirrors the firmware planning: effect catalog, preset capacity,
/// strip count, palette support, diagnostics, and token-auth expectations.
class LedModuleCapabilities {
  const LedModuleCapabilities({
    required this.moduleType,
    required this.maxStrips,
    required this.presetSlots,
    required this.supportedEffects,
    this.supportsRgbw = false,
    this.supportsPaletteSelection = false,
    this.supportsDiagnostics = false,
    this.supportsTransitions = false,
    this.supportsApiTokenAuth = false,
  });

  final String moduleType;
  final int maxStrips;
  final int presetSlots;
  final List<LedEffectDefinition> supportedEffects;
  final bool supportsRgbw;
  final bool supportsPaletteSelection;
  final bool supportsDiagnostics;
  final bool supportsTransitions;
  final bool supportsApiTokenAuth;
}
