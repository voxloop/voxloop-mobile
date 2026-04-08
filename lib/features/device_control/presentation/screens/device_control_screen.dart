import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/current_control_device_provider.dart';
import '../registry/project_ui_registry.dart';
import 'fallback_device_screen.dart';

/// Dispatcher screen that resolves the correct project-specific UI for a
/// connected device.
///
/// If the [projectType] is recognized in [ProjectUiRegistry], the
/// corresponding widget builder is used. Otherwise, [FallbackDeviceScreen]
/// is shown with an informational message.
class DeviceControlScreen extends StatelessWidget {
  const DeviceControlScreen({
    super.key,
    required this.deviceId,
    this.projectType,
  });

  /// The unique identifier of the connected device.
  final String deviceId;

  /// The project type identifier (e.g. 'led_controller'). If `null` or
  /// unrecognized, the fallback screen is displayed.
  final String? projectType;

  @override
  Widget build(BuildContext context) {
    final builder = ProjectUiRegistry.resolve(projectType ?? '');
    final body = builder != null
        ? builder(context, deviceId)
        : FallbackDeviceScreen(deviceId: deviceId, projectType: projectType);

    return Scaffold(
      appBar: AppBar(title: Text(deviceId)),
      body: ProviderScope(
        overrides: [currentControlDeviceIdProvider.overrideWithValue(deviceId)],
        child: body,
      ),
    );
  }
}
