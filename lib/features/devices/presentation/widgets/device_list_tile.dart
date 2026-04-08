import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'connection_badge.dart';
import 'online_status_dot.dart';
import 'project_type_icon.dart';
import 'remove_dialog.dart';

/// A card-wrapped ListTile representing a single device in the device list.
///
/// Shows [ProjectTypeIcon], device name with [OnlineStatusDot], project type
/// subtitle, and [ConnectionBadge]. Wrapped in a [Dismissible] for
/// swipe-to-delete with left-swipe only ([DismissDirection.endToStart]).
///
/// The swipe confirmation shows a [RemoveDialog] before calling [onRemove].
/// Tapping the tile triggers [onTap] for navigation to the detail view.
class DeviceListTile extends StatelessWidget {
  const DeviceListTile({
    super.key,
    required this.device,
    required this.onTap,
    required this.onRemove,
  });

  /// The device data to display.
  final Device device;

  /// Called when the tile is tapped (navigates to detail view).
  final VoidCallback onTap;

  /// Called when the device is confirmed for removal via swipe-to-delete.
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      label: '${device.name}, '
          '${Device.projectTypeLabel(device.projectType)}, '
          '${device.isOnline ? "Online" : "Offline"}, '
          'Verbindung: ${Device.connectionTypeLabel(device.connectionType)}',
      child: Dismissible(
        key: ValueKey(device.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: (direction) async {
          HapticFeedback.lightImpact();
          final result = await showDialog<bool>(
            context: context,
            builder: (context) => RemoveDialog(deviceName: device.name),
          );
          return result ?? false;
        },
        onDismissed: (_) => onRemove(),
        background: Container(
          color: colorScheme.error,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: AppSpacing.md),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.delete,
                color: colorScheme.onError,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Entfernen',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onError,
                ),
              ),
            ],
          ),
        ),
        child: Card(
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            side: BorderSide(
              color: colorScheme.outline,
              width: 1,
            ),
          ),
          child: ListTile(
            onTap: onTap,
            leading: ProjectTypeIcon(projectType: device.projectType),
            title: Row(
              children: [
                OnlineStatusDot(isOnline: device.isOnline),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    device.name,
                    style: theme.textTheme.bodyLarge,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            subtitle: Text(
              Device.projectTypeLabel(device.projectType),
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            trailing: ConnectionBadge(connectionType: device.connectionType),
          ),
        ),
      ),
    );
  }
}
