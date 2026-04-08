import 'package:flutter/material.dart';

import '../../../../core/constants/project_types.dart';
import '../../../led_controller/presentation/screens/led_controller_panel.dart';

/// Signature for a function that builds a project-specific device control UI.
///
/// Receives the [BuildContext] and the [deviceId] of the connected device.
typedef ProjectUiBuilder =
    Widget Function(BuildContext context, String deviceId);

/// Compile-time registry mapping project type identifiers to their widget builders.
///
/// Each voxloop ESP32 project (e.g. LED controller, robot dog) registers a
/// builder here. The [DeviceControlScreen] uses [resolve] to look up the
/// correct UI for a given device type.
///
/// Unknown types return `null`, causing the fallback screen to be shown.
class ProjectUiRegistry {
  ProjectUiRegistry._();

  static Widget _buildLedModuleUi(BuildContext context, String deviceId) {
    return LedControllerPanel(deviceId: deviceId);
  }

  static final Map<String, ProjectUiBuilder> _registry = {
    ProjectTypes.ledController: _buildLedModuleUi,
    ProjectTypes.ledModule: _buildLedModuleUi,
  };

  /// Returns the [ProjectUiBuilder] for [projectType], or `null` if unknown.
  static ProjectUiBuilder? resolve(String projectType) {
    return _registry[projectType];
  }

  /// Returns the set of all currently registered project type identifiers.
  static Set<String> get registeredTypes => _registry.keys.toSet();
}
