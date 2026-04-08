/// Immutable WLAN network metadata returned by the ESP32 scan.
class WifiNetwork {
  const WifiNetwork({
    required this.ssid,
    required this.rssi,
    required this.secured,
  });

  final String ssid;
  final int rssi;
  final bool secured;

  factory WifiNetwork.fromJson(Map<String, dynamic> json) {
    return WifiNetwork(
      ssid: json['ssid'] as String? ?? 'Unbekannt',
      rssi: json['rssi'] as int? ?? -100,
      secured: json['secured'] as bool? ?? true,
    );
  }

  Map<String, Object?> toJson() {
    return {'ssid': ssid, 'rssi': rssi, 'secured': secured};
  }

  /// Maps RSSI to a 1-4 bar display level.
  int get signalLevel {
    if (rssi >= -55) return 4;
    if (rssi >= -67) return 3;
    if (rssi >= -75) return 2;
    return 1;
  }
}
