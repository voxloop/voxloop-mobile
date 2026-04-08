enum ActiveTransport { none, ble, wifi }

class TransportConnectionState {
  const TransportConnectionState({
    this.deviceId,
    this.activeTransport = ActiveTransport.none,
    this.ipAddress,
    this.hostName,
    this.isUpgrading = false,
    this.statusMessage,
  });

  final String? deviceId;
  final ActiveTransport activeTransport;
  final String? ipAddress;
  final String? hostName;
  final bool isUpgrading;
  final String? statusMessage;

  bool get isWifiActive => activeTransport == ActiveTransport.wifi;

  TransportConnectionState copyWith({
    String? Function()? deviceId,
    ActiveTransport? activeTransport,
    String? Function()? ipAddress,
    String? Function()? hostName,
    bool? isUpgrading,
    String? Function()? statusMessage,
  }) {
    return TransportConnectionState(
      deviceId: deviceId != null ? deviceId() : this.deviceId,
      activeTransport: activeTransport ?? this.activeTransport,
      ipAddress: ipAddress != null ? ipAddress() : this.ipAddress,
      hostName: hostName != null ? hostName() : this.hostName,
      isUpgrading: isUpgrading ?? this.isUpgrading,
      statusMessage: statusMessage != null
          ? statusMessage()
          : this.statusMessage,
    );
  }
}
