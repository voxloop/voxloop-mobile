import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ble/ble_constants.dart';
import '../../../../core/ble/ble_connection_provider.dart';
import '../../../../core/ble/ble_scan_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/device_list_provider.dart';
import '../widgets/scan_animation.dart';
import '../widgets/scan_result_card.dart';

/// Scan screen backed by the real BLE scan provider.
///
/// Uses [ConsumerStatefulWidget] to access both [WidgetRef] for
/// the device list provider and [StatefulWidget] lifecycle for
/// starting and stopping the scan session.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  bool _scanStarted = false;
  bool _isSearching = false;
  bool _scanCompleted = false;
  late final BleScanNotifier _scanNotifier;
  Timer? _scanCycleTimer;

  @override
  void initState() {
    super.initState();
    _scanNotifier = ref.read(bleScanProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scanStarted) {
        return;
      }

      _scanStarted = true;
      unawaited(_startScanCycle(clearPreviousResults: true));
    });
  }

  @override
  void dispose() {
    _scanCycleTimer?.cancel();
    _scanCycleTimer = null;
    _scanNotifier.stopScan();
    super.dispose();
  }

  Future<void> _startScanCycle({required bool clearPreviousResults}) async {
    _scanCycleTimer?.cancel();
    _scanCycleTimer = null;

    if (mounted) {
      setState(() {
        _isSearching = true;
        _scanCompleted = false;
      });
    }

    await _scanNotifier.startScan(clearPreviousResults: clearPreviousResults);

    _scanCycleTimer = Timer(
      BleConstants.scanTimeout,
      _handleScanCycleCompleted,
    );
  }

  void _handleScanCycleCompleted() {
    _scanNotifier.stopScan();

    if (!mounted) {
      return;
    }

    setState(() {
      _isSearching = false;
      _scanCompleted = true;
    });
  }

  void _restartScanFromScratch() {
    unawaited(_startScanCycle(clearPreviousResults: true));
  }

  String _statusText(int deviceCount) {
    if (_isSearching && deviceCount == 0) {
      return 'Noch nichts gefunden. Schalte dein Gerät jetzt ein, '
          'solange die Suche noch läuft.';
    }

    if (_isSearching && deviceCount > 0) {
      return 'Geräte gefunden. Die Suche läuft weiter nach weiteren '
          'voxloop-Geräten.';
    }

    if (_scanCompleted && deviceCount == 0) {
      return 'Keine Geräte gefunden. Starte die Suche erneut, wenn dein '
          'Gerät jetzt bereit ist.';
    }

    if (_scanCompleted && deviceCount > 0) {
      return 'Suche abgeschlossen. Mit Wiederholen kannst du noch einmal '
          'nach weiteren Geräten suchen.';
    }

    return 'Suche nach voxloop-Geräten...';
  }

  @override
  Widget build(BuildContext context) {
    final foundDevices = ref.watch(bleScanProvider);
    final showEmptyState =
        foundDevices.isEmpty && _scanCompleted && !_isSearching;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Gerät suchen', style: theme.textTheme.headlineMedium),
        actions: [
          IconButton(
            onPressed: _restartScanFromScratch,
            tooltip: 'Suche neu starten',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: showEmptyState
          ? _ScanEmptyState(onRestart: _restartScanFromScratch)
          : Column(
              children: [
                const SizedBox(height: AppSpacing.lg),
                Center(child: ScanAnimation(isActive: _isSearching)),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _statusText(foundDevices.length),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: ListView.builder(
                    itemCount: foundDevices.length,
                    itemBuilder: (context, index) {
                      final device = foundDevices[index];
                      return TweenAnimationBuilder<double>(
                        key: ValueKey(device.id),
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: child,
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.sm,
                            left: AppSpacing.md,
                            right: AppSpacing.md,
                          ),
                          child: ScanResultCard(
                            device: device,
                            onConnect: (device) async {
                              await ref
                                  .read(bleConnectionProvider.notifier)
                                  .connect(device.id);
                              ref
                                  .read(deviceListProvider.notifier)
                                  .addDevice(device);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _ScanEmptyState extends StatelessWidget {
  const _ScanEmptyState({required this.onRestart});

  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.power_settings_new,
              size: 40,
              color: colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Noch kein Gerät sichtbar',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Schalte dein voxloop-Gerät jetzt ein oder bringe es in die '
              'Nähe des Smartphones. Die App sucht weiter und du kannst '
              'jederzeit einen frischen Suchlauf starten.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.tonalIcon(
              onPressed: onRestart,
              icon: const Icon(Icons.refresh),
              label: const Text('Wiederholen'),
            ),
          ],
        ),
      ),
    );
  }
}
