import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import '../../../ota_updates/presentation/widgets/ota_update_section.dart';
import '../providers/device_list_provider.dart';
import '../widgets/connection_badge.dart';
import '../widgets/online_status_dot.dart';
import '../widgets/project_type_icon.dart';
import '../widgets/remove_dialog.dart';
import '../widgets/rename_dialog.dart';

/// Full-screen detail view for a single device.
///
/// Shows a header card with device name, status, and connection badge,
/// followed by an info section with firmware version, MAC address,
/// last seen, project type, and connection type. Uses [PopupMenuButton]
/// in the [AppBar] for rename and remove actions.
///
/// If the device is not found in the provider (e.g. removed by another
/// action), navigates back to `/devices` automatically.
class DeviceDetailScreen extends ConsumerWidget {
  const DeviceDetailScreen({super.key, required this.deviceId});

  /// The unique identifier of the device to display.
  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(deviceListProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Find the device in the provider state.
    final deviceIndex = devices.indexWhere((d) => d.id == deviceId);
    if (deviceIndex == -1) {
      // Device was removed -- navigate back on next frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go('/devices');
        }
      });
      return Scaffold(appBar: AppBar());
    }

    final device = devices[deviceIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) =>
                _handleMenuAction(context, ref, value, device),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'rename', child: Text('Umbenennen')),
              const PopupMenuItem(value: 'remove', child: Text('Entfernen')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _buildHeaderCard(
                context,
                theme,
                colorScheme,
                isDark,
                device,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _buildInfoSection(context, theme, colorScheme, device),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _buildWifiSection(context, theme, colorScheme, device),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: OtaUpdateSection(device: device),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  /// Builds the WLAN provisioning section.
  Widget _buildWifiSection(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    Device device,
  ) {
    final isConfigured = device.wifiSsid != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'WLAN',
          style: theme.textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            side: BorderSide(color: colorScheme.outline, width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isConfigured ? Icons.wifi : Icons.wifi_find,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isConfigured
                                ? 'Verbunden mit ${device.wifiSsid}'
                                : 'Noch kein WLAN eingerichtet',
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'BLE bleibt als Rückfallebene verbunden. Nach '
                            'erfolgreicher Einrichtung wird WiFi automatisch '
                            'bevorzugt.',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonal(
                    onPressed: () {
                      context.push('/devices/${device.id}/provisioning');
                    },
                    child: Text(
                      isConfigured ? 'WLAN ändern' : 'WLAN einrichten',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the header card showing device name, status, and connection.
  Widget _buildHeaderCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    bool isDark,
    Device device,
  ) {
    final statusColor = device.isOnline
        ? (isDark ? AppColors.onlineBadgeDark : AppColors.onlineBadge)
        : (isDark ? AppColors.offlineBadgeDark : AppColors.offlineBadge);

    return Card(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProjectTypeIcon(projectType: device.projectType, size: 48),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(device.name, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      OnlineStatusDot(isOnline: device.isOnline),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        device.isOnline ? 'Online' : 'Offline',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ConnectionBadge(connectionType: device.connectionType),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the info section with 5 info rows inside a bordered card.
  Widget _buildInfoSection(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    Device device,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Geräteinformationen',
          style: theme.textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            side: BorderSide(color: colorScheme.outline, width: 1),
          ),
          child: Column(
            children: [
              _buildInfoRow(
                theme,
                colorScheme,
                'Firmware Version',
                device.firmwareVersion,
              ),
              Divider(height: 1, thickness: 1, color: colorScheme.outline),
              _buildInfoRow(
                theme,
                colorScheme,
                'MAC-Adresse',
                device.macAddress,
              ),
              Divider(height: 1, thickness: 1, color: colorScheme.outline),
              _buildInfoRow(
                theme,
                colorScheme,
                'Letzter Kontakt',
                Device.formatLastSeen(device.lastSeen),
              ),
              Divider(height: 1, thickness: 1, color: colorScheme.outline),
              _buildInfoRow(
                theme,
                colorScheme,
                'Projekttyp',
                Device.projectTypeLabel(device.projectType),
              ),
              Divider(height: 1, thickness: 1, color: colorScheme.outline),
              _buildInfoRow(
                theme,
                colorScheme,
                'Verbindung',
                Device.connectionTypeLabel(device.connectionType),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds a single info row with label on the left and value on the right.
  Widget _buildInfoRow(
    ThemeData theme,
    ColorScheme colorScheme,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  /// Handles PopupMenuButton actions for rename and remove.
  Future<void> _handleMenuAction(
    BuildContext context,
    WidgetRef ref,
    String action,
    Device device,
  ) async {
    switch (action) {
      case 'rename':
        final newName = await showDialog<String>(
          context: context,
          builder: (context) => RenameDialog(currentName: device.name),
        );
        if (newName != null && newName.isNotEmpty) {
          ref.read(deviceListProvider.notifier).renameDevice(deviceId, newName);
        }
      case 'remove':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => RemoveDialog(deviceName: device.name),
        );
        if (confirmed == true) {
          ref.read(deviceListProvider.notifier).removeDevice(deviceId);
          if (context.mounted) {
            context.go('/devices');
          }
        }
    }
  }
}
