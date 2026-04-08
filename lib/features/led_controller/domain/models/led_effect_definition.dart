class LedEffectDefinition {
  const LedEffectDefinition({
    required this.key,
    required this.label,
    this.parameterKeys = const [],
    this.supportsPalette = false,
  });

  final String key;
  final String label;
  final List<String> parameterKeys;
  final bool supportsPalette;
}
