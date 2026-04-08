import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';

/// A compact badge displaying the device connection type (WiFi, BLE, or none).
///
/// Shows a 16px icon matching the connection type followed by a text label
/// from [Device.connectionTypeLabel]. Both icon and text use
/// [AppColors.textSecondary] for subdued visual weight.
class ConnectionBadge extends StatelessWidget {
  const ConnectionBadge({super.key, required this.connectionType});

  /// The connection type identifier: 'wifi', 'ble', or 'none'.
  final String connectionType;

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    switch (connectionType) {
      case 'wifi':
        icon = Icons.wifi;
      case 'ble':
        icon = Icons.bluetooth;
      default:
        icon = Icons.link_off;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          Device.connectionTypeLabel(connectionType),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      ],
    );
  }
}
