import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ble/ble_connection_provider.dart';
import '../../../../core/ble/ble_scan_provider.dart';
import '../../../../core/ble/models/ble_connection_state.dart';
import '../../../../core/ble/wifi_provisioning_service.dart';
import '../../../../core/transport/transport_connection_provider.dart';
import '../../../../core/transport/transport_connection_state.dart';
import '../../../devices/presentation/providers/device_list_provider.dart';
import '../../domain/models/wifi_network.dart';
import '../../domain/models/wifi_provisioning_state.dart';

final wifiProvisioningServiceProvider = Provider<WifiProvisioningService>((
  ref,
) {
  final adapter = ref.watch(bleAdapterProvider);
  return WifiProvisioningService(adapter);
});

final wifiProvisioningProvider =
    NotifierProvider<WifiProvisioningNotifier, WifiProvisioningState>(
      WifiProvisioningNotifier.new,
    );

/// UI state controller for the WiFi provisioning flow.
class WifiProvisioningNotifier extends Notifier<WifiProvisioningState> {
  @override
  WifiProvisioningState build() => const WifiProvisioningState();

  Future<void> load(String deviceId) async {
    final connectionNotifier = ref.read(bleConnectionProvider.notifier);
    final currentConnection = ref.read(bleConnectionProvider);

    if (currentConnection != BleConnectionState.connected ||
        connectionNotifier.connectedDeviceId != deviceId) {
      state = state.copyWith(
        stage: WifiProvisioningStage.connectingBle,
        errorMessage: () => null,
        failureCode: () => null,
        transportMessage: () => null,
      );

      await connectionNotifier.connect(deviceId);
    }

    if (ref.read(bleConnectionProvider) != BleConnectionState.connected ||
        connectionNotifier.connectedDeviceId != deviceId) {
      state = state.copyWith(
        stage: WifiProvisioningStage.failure,
        errorMessage: () => 'BLE-Verbindung konnte nicht hergestellt werden.',
        failureCode: () => 'ble_verbindung_fehlgeschlagen',
        transportMessage: () => null,
      );
      return;
    }

    state = state.copyWith(
      stage: WifiProvisioningStage.loadingNetworks,
      errorMessage: () => null,
      failureCode: () => null,
      transportMessage: () => null,
    );

    try {
      final networks = await ref
          .read(wifiProvisioningServiceProvider)
          .loadNetworks(deviceId);
      final selected = _preserveSelection(networks);

      state = state.copyWith(
        stage: WifiProvisioningStage.ready,
        networks: networks,
        selectedNetwork: () => selected,
        password: selected?.secured == false ? '' : state.password,
        errorMessage: () => null,
        failureCode: () => null,
        transportMessage: () => null,
      );
    } catch (_) {
      state = state.copyWith(
        stage: WifiProvisioningStage.failure,
        errorMessage: () =>
            'Die WLAN-Liste konnte nicht vom Gerät geladen werden.',
        failureCode: () => 'scan_fehler',
        transportMessage: () => null,
      );
    }
  }

  void selectNetwork(WifiNetwork network) {
    state = state.copyWith(
      selectedNetwork: () => network,
      password: network.secured ? state.password : '',
      errorMessage: () => null,
      failureCode: () => null,
      transportMessage: () => null,
    );
  }

  void setPassword(String password) {
    state = state.copyWith(password: password);
  }

  void togglePasswordVisibility() {
    state = state.copyWith(isPasswordVisible: !state.isPasswordVisible);
  }

  void dismissFailure() {
    if (state.stage != WifiProvisioningStage.failure) {
      return;
    }

    state = state.copyWith(
      stage: WifiProvisioningStage.ready,
      errorMessage: () => null,
      failureCode: () => null,
      transportMessage: () => null,
    );
  }

  Future<void> submit(String deviceId) async {
    if (!state.canSubmit || state.selectedNetwork == null) {
      return;
    }

    final selected = state.selectedNetwork!;
    state = state.copyWith(
      stage: WifiProvisioningStage.submitting,
      completedSsid: () => selected.ssid,
      assignedIp: () => null,
      errorMessage: () => null,
      failureCode: () => null,
      transportMessage: () => null,
    );

    final result = await ref
        .read(wifiProvisioningServiceProvider)
        .submitCredentials(
          deviceId,
          ssid: selected.ssid,
          password: state.password,
        );

    if (result.isSuccess) {
      ref.read(deviceListProvider.notifier).setWifiSsid(deviceId, result.ssid);
      await ref
          .read(transportConnectionProvider.notifier)
          .upgradeToWifi(deviceId);
      final transportState = ref.read(transportConnectionProvider);
      state = state.copyWith(
        stage: WifiProvisioningStage.success,
        completedSsid: () => result.ssid,
        assignedIp: () => result.assignedIp,
        password: '',
        isPasswordVisible: false,
        transportMessage: () => _buildTransportMessage(transportState),
        errorMessage: () => null,
        failureCode: () => null,
      );
      return;
    }

    final failure = result.failureReason!;
    state = state.copyWith(
      stage: WifiProvisioningStage.failure,
      completedSsid: () => result.ssid,
      assignedIp: () => null,
      errorMessage: () => WifiProvisioningService.failureMessage(failure),
      failureCode: () => failure.name,
      transportMessage: () => null,
    );
  }

  WifiNetwork? _preserveSelection(List<WifiNetwork> networks) {
    final current = state.selectedNetwork;
    if (current == null) {
      return null;
    }

    for (final candidate in networks) {
      if (candidate.ssid == current.ssid) {
        return candidate;
      }
    }

    return null;
  }

  String _buildTransportMessage(TransportConnectionState transportState) {
    if (transportState.activeTransport == ActiveTransport.wifi) {
      return transportState.statusMessage ??
          'Die App steuert das Gerät jetzt automatisch über WiFi.';
    }

    return transportState.statusMessage ??
        'WiFi ist eingerichtet. Bis das Gerät im Netzwerk gefunden wird, '
            'bleibt BLE aktiv.';
  }
}
