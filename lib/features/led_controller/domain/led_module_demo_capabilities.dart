import '../../../core/constants/project_types.dart';
import 'models/led_effect_definition.dart';
import 'models/led_module_capabilities.dart';

/// Temporary app-side capability snapshot derived from the firmware planning.
///
/// This lets the mobile app stop hardcoding LED-module assumptions in random
/// widgets while the real REST/WebSocket firmware contract is still pending.
const ledModuleDemoCapabilities = LedModuleCapabilities(
  moduleType: ProjectTypes.ledModule,
  maxStrips: 1,
  presetSlots: 16,
  supportsRgbw: true,
  supportsPaletteSelection: true,
  supportsDiagnostics: true,
  supportsTransitions: true,
  supportsApiTokenAuth: true,
  supportedEffects: [
    LedEffectDefinition(
      key: 'rainbow',
      label: 'Regenbogen',
      parameterKeys: ['speed', 'intensity', 'palette'],
      supportsPalette: true,
    ),
    LedEffectDefinition(
      key: 'pulse',
      label: 'Pulsieren',
      parameterKeys: ['speed', 'intensity'],
    ),
    LedEffectDefinition(
      key: 'colorCycle',
      label: 'Farbwechsel',
      parameterKeys: ['speed', 'palette'],
      supportsPalette: true,
    ),
  ],
);
