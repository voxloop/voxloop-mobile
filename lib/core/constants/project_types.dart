class ProjectTypes {
  ProjectTypes._();

  static const String ledController = 'led_controller';
  static const String ledModule = 'led_module';
  static const String unknown = 'unknown_type';

  static bool isLedModule(String projectType) {
    return projectType == ledController || projectType == ledModule;
  }

  static List<String> otaLookupOrder(String projectType) {
    switch (projectType) {
      case ledModule:
        return const [ledModule, ledController];
      case ledController:
        return const [ledController, ledModule];
      default:
        return [projectType];
    }
  }
}
