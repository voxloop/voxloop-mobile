import 'wifi_network.dart';

enum WifiProvisioningStage {
  idle,
  connectingBle,
  loadingNetworks,
  ready,
  submitting,
  success,
  failure,
}

/// UI-facing immutable state for the WiFi provisioning flow.
class WifiProvisioningState {
  const WifiProvisioningState({
    this.stage = WifiProvisioningStage.idle,
    this.networks = const [],
    this.selectedNetwork,
    this.password = '',
    this.isPasswordVisible = false,
    this.completedSsid,
    this.assignedIp,
    this.transportMessage,
    this.errorMessage,
    this.failureCode,
  });

  final WifiProvisioningStage stage;
  final List<WifiNetwork> networks;
  final WifiNetwork? selectedNetwork;
  final String password;
  final bool isPasswordVisible;
  final String? completedSsid;
  final String? assignedIp;
  final String? transportMessage;
  final String? errorMessage;
  final String? failureCode;

  bool get requiresPassword => selectedNetwork?.secured ?? true;

  bool get canSubmit {
    if (stage != WifiProvisioningStage.ready || selectedNetwork == null) {
      return false;
    }

    if (!requiresPassword) {
      return true;
    }

    return password.trim().isNotEmpty;
  }

  WifiProvisioningState copyWith({
    WifiProvisioningStage? stage,
    List<WifiNetwork>? networks,
    WifiNetwork? Function()? selectedNetwork,
    String? password,
    bool? isPasswordVisible,
    String? Function()? completedSsid,
    String? Function()? assignedIp,
    String? Function()? transportMessage,
    String? Function()? errorMessage,
    String? Function()? failureCode,
  }) {
    return WifiProvisioningState(
      stage: stage ?? this.stage,
      networks: networks ?? this.networks,
      selectedNetwork: selectedNetwork != null
          ? selectedNetwork()
          : this.selectedNetwork,
      password: password ?? this.password,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      completedSsid: completedSsid != null
          ? completedSsid()
          : this.completedSsid,
      assignedIp: assignedIp != null ? assignedIp() : this.assignedIp,
      transportMessage: transportMessage != null
          ? transportMessage()
          : this.transportMessage,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      failureCode: failureCode != null ? failureCode() : this.failureCode,
    );
  }
}
