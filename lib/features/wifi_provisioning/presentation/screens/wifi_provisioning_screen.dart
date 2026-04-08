import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../devices/presentation/providers/device_list_provider.dart';
import '../../domain/models/wifi_provisioning_state.dart';
import '../providers/wifi_provisioning_provider.dart';
import '../widgets/wifi_network_tile.dart';
import '../widgets/wifi_provisioning_status_card.dart';

/// Fullscreen BLE-backed WiFi provisioning flow for a single device.
class WifiProvisioningScreen extends ConsumerStatefulWidget {
  const WifiProvisioningScreen({super.key, required this.deviceId});

  final String deviceId;

  @override
  ConsumerState<WifiProvisioningScreen> createState() =>
      _WifiProvisioningScreenState();
}

class _WifiProvisioningScreenState
    extends ConsumerState<WifiProvisioningScreen> {
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _passwordController.addListener(_handlePasswordChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(wifiProvisioningProvider.notifier).load(widget.deviceId);
    });
  }

  @override
  void dispose() {
    _passwordController
      ..removeListener(_handlePasswordChanged)
      ..dispose();
    super.dispose();
  }

  void _handlePasswordChanged() {
    ref
        .read(wifiProvisioningProvider.notifier)
        .setPassword(_passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(wifiProvisioningProvider);
    final devices = ref.watch(deviceListProvider);
    final deviceIndex = devices.indexWhere(
      (device) => device.id == widget.deviceId,
    );

    if (_passwordController.text != state.password) {
      _passwordController.value = TextEditingValue(
        text: state.password,
        selection: TextSelection.collapsed(offset: state.password.length),
      );
    }

    if (deviceIndex == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('WLAN einrichten')),
        body: const Center(child: Text('Gerät nicht gefunden')),
      );
    }

    final device = devices[deviceIndex];
    final isBusy =
        state.stage == WifiProvisioningStage.connectingBle ||
        state.stage == WifiProvisioningStage.loadingNetworks ||
        state.stage == WifiProvisioningStage.submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('WLAN einrichten')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(context, device.name, device.wifiSsid),
            const SizedBox(height: AppSpacing.lg),
            if (_shouldShowStatus(state)) ...[
              _buildStatusCard(state),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text(
              'Verfügbare Netzwerke',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (state.networks.isEmpty &&
                state.stage == WifiProvisioningStage.ready)
              Text(
                'Keine WLANs gefunden. Lade die Liste erneut.',
                style: theme.textTheme.bodyMedium,
              )
            else
              ...state.networks.map(
                (network) => WifiNetworkTile(
                  network: network,
                  selected: state.selectedNetwork?.ssid == network.ssid,
                  enabled: !isBusy,
                  onTap: () {
                    ref
                        .read(wifiProvisioningProvider.notifier)
                        .selectNetwork(network);
                  },
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Passwort',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _passwordController,
              enabled: state.selectedNetwork != null && !isBusy,
              obscureText: !state.isPasswordVisible,
              decoration: InputDecoration(
                hintText: state.selectedNetwork?.secured == false
                    ? 'Optional für offenes WLAN'
                    : 'WLAN-Passwort eingeben',
                suffixIcon: IconButton(
                  tooltip: state.isPasswordVisible
                      ? 'Passwort verbergen'
                      : 'Passwort anzeigen',
                  onPressed: state.selectedNetwork == null
                      ? null
                      : () {
                          ref
                              .read(wifiProvisioningProvider.notifier)
                              .togglePasswordVisibility();
                        },
                  icon: Icon(
                    state.isPasswordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              state.selectedNetwork?.secured == false
                  ? 'Dieses Netzwerk ist offen. Ein Passwort ist optional.'
                  : 'Das Passwort bleibt nur während dieses Vorgangs im Speicher.',
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: state.canSubmit && !isBusy
                    ? () {
                        ref
                            .read(wifiProvisioningProvider.notifier)
                            .submit(widget.deviceId);
                      }
                    : null,
                icon: const Icon(Icons.wifi),
                label: const Text('Mit WLAN verbinden'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: isBusy
                    ? null
                    : () {
                        ref
                            .read(wifiProvisioningProvider.notifier)
                            .load(widget.deviceId);
                      },
                child: const Text('Netzwerke erneut laden'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String deviceName,
    String? wifiSsid,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(deviceName, style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              wifiSsid == null
                  ? 'Noch kein WLAN eingerichtet'
                  : 'Aktuelles WLAN: $wifiSsid',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Nach erfolgreicher Einrichtung wechselt die App automatisch '
              'auf WiFi und fällt bei Störungen wieder auf BLE zurück.',
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _shouldShowStatus(WifiProvisioningState state) {
    return state.stage != WifiProvisioningStage.ready &&
        state.stage != WifiProvisioningStage.idle;
  }

  Widget _buildStatusCard(WifiProvisioningState state) {
    switch (state.stage) {
      case WifiProvisioningStage.connectingBle:
        return const WifiProvisioningStatusCard(
          tone: WifiProvisioningStatusTone.info,
          title: 'BLE-Verbindung wird hergestellt',
          message:
              'Wir verbinden uns mit dem Gerät, damit das ESP32 nach WLANs suchen kann.',
          loading: true,
        );
      case WifiProvisioningStage.loadingNetworks:
        return const WifiProvisioningStatusCard(
          tone: WifiProvisioningStatusTone.info,
          title: 'Netzwerke werden geladen',
          message: 'Das ESP32 scannt nach verfügbaren WLANs in deiner Nähe.',
          loading: true,
        );
      case WifiProvisioningStage.submitting:
        return const WifiProvisioningStatusCard(
          tone: WifiProvisioningStatusTone.info,
          title: 'WLAN wird eingerichtet',
          message:
              'Die Zugangsdaten werden über BLE übertragen. Das kann bis zu 15 Sekunden dauern.',
          loading: true,
        );
      case WifiProvisioningStage.success:
        final suffix = state.assignedIp == null
            ? ''
            : ' IP: ${state.assignedIp}.';
        final transportMessage = state.transportMessage == null
            ? ''
            : ' ${state.transportMessage}';
        return WifiProvisioningStatusCard(
          tone: WifiProvisioningStatusTone.success,
          title: 'WLAN eingerichtet',
          message:
              'Das Gerät hat sich mit ${state.completedSsid ?? "dem ausgewählten Netzwerk"} verbunden.$suffix$transportMessage',
        );
      case WifiProvisioningStage.failure:
        return WifiProvisioningStatusCard(
          tone: WifiProvisioningStatusTone.error,
          title: 'Verbindung fehlgeschlagen',
          message:
              state.errorMessage ?? 'Die WLAN-Einrichtung ist fehlgeschlagen.',
        );
      case WifiProvisioningStage.idle:
      case WifiProvisioningStage.ready:
        return const SizedBox.shrink();
    }
  }
}
