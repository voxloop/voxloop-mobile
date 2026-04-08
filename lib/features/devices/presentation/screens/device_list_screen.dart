import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/device_list_provider.dart';
import '../widgets/device_list_tile.dart';

/// The main device list screen (Geräte tab).
///
/// Shows an empty-state placeholder when the device list is empty, or a
/// scrollable list of [DeviceListTile] widgets with a FAB when 1+ devices
/// exist. Uses [deviceListProvider] via Riverpod to reactively rebuild
/// when devices are added, removed, or renamed.
class DeviceListScreen extends ConsumerWidget {
  const DeviceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(deviceListProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (devices.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.devices,
                size: 64,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Noch keine Geräte',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: Text(
                  'Verbinde dein erstes voxloop-Gerät, um es hier zu sehen.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => context.push('/devices/scan'),
                child: const Text('Gerät hinzufügen'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView.builder(
          itemCount: devices.length,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          itemBuilder: (context, index) {
            final device = devices[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: DeviceListTile(
                device: device,
                onTap: () => context.push('/devices/${device.id}'),
                onRemove: () => ref
                    .read(deviceListProvider.notifier)
                    .removeDevice(device.id),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/devices/scan'),
        tooltip: 'Gerät hinzufügen',
        backgroundColor: colorScheme.primary,
        child: Icon(
          Icons.add,
          color: colorScheme.onPrimary,
        ),
      ),
    );
  }
}
