import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ble/models/device.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/ota_update_state.dart';
import '../providers/ota_update_provider.dart';

class OtaUpdateSection extends ConsumerStatefulWidget {
  const OtaUpdateSection({super.key, required this.device});

  final Device device;

  @override
  ConsumerState<OtaUpdateSection> createState() => _OtaUpdateSectionState();
}

class _OtaUpdateSectionState extends ConsumerState<OtaUpdateSection> {
  String? _checkedDeviceId;

  @override
  void initState() {
    super.initState();
    _scheduleCheck();
  }

  @override
  void didUpdateWidget(covariant OtaUpdateSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.device.id != widget.device.id) {
      _checkedDeviceId = null;
      _scheduleCheck();
    }
  }

  void _scheduleCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _checkedDeviceId == widget.device.id) {
        return;
      }

      _checkedDeviceId = widget.device.id;
      ref.read(otaUpdateProvider.notifier).checkForUpdate(widget.device);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(otaUpdateProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Firmware-Update',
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
                    Icon(Icons.system_update_alt, color: colorScheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _titleForState(state),
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            _descriptionForState(state),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: _messageColor(theme, state),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (state.manifest != null &&
                    state.stage == OtaUpdateStage.updateAvailable) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Installiert: ${widget.device.firmwareVersion}  |  '
                    'Neu: ${state.manifest!.version}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (state.manifest!.shortReleaseNotes.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      state.manifest!.shortReleaseNotes,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (!state.manifest!.rollbackSupported) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Dieses Release blockiert die Installation, weil kein '
                      'Rollback-Schutz deklariert ist.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ],
                ],
                if (state.stage == OtaUpdateStage.downloading ||
                    state.stage == OtaUpdateStage.transferring) ...[
                  const SizedBox(height: AppSpacing.md),
                  LinearProgressIndicator(
                    value: state.progress.clamp(0.0, 1.0),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${(state.progress * 100).round()}%',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: Alignment.centerRight,
                  child: _buildAction(theme, state),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAction(ThemeData theme, OtaUpdateState state) {
    final notifier = ref.read(otaUpdateProvider.notifier);

    switch (state.stage) {
      case OtaUpdateStage.updateAvailable:
        return FilledButton(
          onPressed: state.canInstall
              ? () => notifier.installUpdate(widget.device)
              : null,
          child: const Text('Update starten'),
        );
      case OtaUpdateStage.checking:
      case OtaUpdateStage.downloading:
      case OtaUpdateStage.transferring:
        return const SizedBox.shrink();
      case OtaUpdateStage.idle:
      case OtaUpdateStage.skippedOffline:
      case OtaUpdateStage.upToDate:
      case OtaUpdateStage.success:
      case OtaUpdateStage.failure:
        return FilledButton.tonal(
          onPressed: () => notifier.checkForUpdate(widget.device),
          child: Text(
            state.stage == OtaUpdateStage.idle
                ? 'Auf Update prüfen'
                : 'Erneut prüfen',
          ),
        );
    }
  }

  String _titleForState(OtaUpdateState state) {
    switch (state.stage) {
      case OtaUpdateStage.idle:
        return 'Noch kein Update-Check gestartet';
      case OtaUpdateStage.checking:
        return 'Prüfe auf Updates...';
      case OtaUpdateStage.skippedOffline:
        return 'Update-Prüfung übersprungen';
      case OtaUpdateStage.upToDate:
        return 'Firmware ist aktuell';
      case OtaUpdateStage.updateAvailable:
        return 'Version ${state.manifest?.version ?? ""} ist verfügbar';
      case OtaUpdateStage.downloading:
        return 'Update wird heruntergeladen';
      case OtaUpdateStage.transferring:
        return 'Firmware wird übertragen';
      case OtaUpdateStage.success:
        return 'Update abgeschlossen';
      case OtaUpdateStage.failure:
        return 'Update fehlgeschlagen';
    }
  }

  String _descriptionForState(OtaUpdateState state) {
    if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
      return state.errorMessage!;
    }
    if (state.statusMessage != null && state.statusMessage!.isNotEmpty) {
      return state.statusMessage!;
    }

    return 'Die App prüft GitHub Releases und überträgt Firmware über WiFi.';
  }

  Color _messageColor(ThemeData theme, OtaUpdateState state) {
    if (state.stage == OtaUpdateStage.failure) {
      return theme.colorScheme.error;
    }
    if (state.stage == OtaUpdateStage.success) {
      return theme.colorScheme.primary;
    }

    return AppColors.textSecondary;
  }
}
