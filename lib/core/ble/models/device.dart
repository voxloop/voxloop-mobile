import 'dart:convert';

import '../../constants/project_types.dart';

/// Unified device model for voxloop.
///
/// Replaces the original [StubDevice] class with full backward compatibility.
/// All fields from StubDevice are preserved, plus optional BLE metadata
/// fields ([rssi], [serviceUuids], [protocolVersion], [manufacturerData])
/// that are populated when a real BLE device is discovered.
///
/// The static helper methods ([formatLastSeen], [projectTypeLabel],
/// [connectionTypeLabel]) and the [stubDevices] factory are carried over
/// unchanged so that existing UI code works without modification.
class Device {
  const Device({
    required this.id,
    required this.name,
    required this.projectType,
    required this.isOnline,
    required this.connectionType,
    required this.firmwareVersion,
    required this.macAddress,
    required this.lastSeen,
    this.rssi,
    this.serviceUuids,
    this.protocolVersion,
    this.manufacturerData,
    this.wifiSsid,
  });

  /// Creates a [Device] from BLE scan result data.
  ///
  /// Sets sensible defaults for fields that are not available during
  /// scanning: [isOnline] = true, [connectionType] = 'ble',
  /// [firmwareVersion] = 'unknown', [lastSeen] = now.
  factory Device.fromScanResult({
    required String id,
    required String name,
    required String projectType,
    required String macAddress,
    int? rssi,
    List<String>? serviceUuids,
    Map<int, List<int>>? manufacturerData,
  }) {
    return Device(
      id: id,
      name: name,
      projectType: projectType,
      isOnline: true,
      connectionType: 'ble',
      firmwareVersion: 'unknown',
      macAddress: macAddress,
      lastSeen: DateTime.now(),
      rssi: rssi,
      serviceUuids: serviceUuids,
      manufacturerData: manufacturerData,
      wifiSsid: null,
    );
  }

  /// Unique identifier for the device.
  final String id;

  /// User-editable display name.
  final String name;

  /// Project type identifier (e.g. 'led_module', 'unknown_type').
  final String projectType;

  /// Whether the device is currently reachable.
  final bool isOnline;

  /// Active connection method: 'wifi', 'ble', or 'none'.
  final String connectionType;

  /// Firmware version string displayed in the detail view.
  final String firmwareVersion;

  /// Hardware MAC address displayed in the detail view.
  final String macAddress;

  /// Timestamp of the last successful communication with the device.
  final DateTime lastSeen;

  /// BLE received signal strength indicator (dBm).
  ///
  /// Null for stub devices or when not connected via BLE.
  final int? rssi;

  /// List of advertised BLE service UUIDs.
  ///
  /// Null for stub devices or when not discovered via BLE scan.
  final List<String>? serviceUuids;

  /// Protocol version negotiated during BLE handshake.
  ///
  /// Null until the handshake completes.
  final int? protocolVersion;

  /// Raw manufacturer-specific data from BLE advertising.
  ///
  /// Keys are company identifiers, values are the raw byte payloads.
  /// Null for stub devices or when not discovered via BLE scan.
  final Map<int, List<int>>? manufacturerData;

  /// The last WLAN SSID successfully provisioned for the device.
  ///
  /// Null until WiFi provisioning has completed at least once.
  final String? wifiSsid;

  /// Returns a copy of this device with the given fields replaced.
  Device copyWith({
    String? name,
    String? projectType,
    bool? isOnline,
    String? connectionType,
    String? firmwareVersion,
    String? macAddress,
    DateTime? lastSeen,
    int? rssi,
    List<String>? serviceUuids,
    int? protocolVersion,
    Map<int, List<int>>? manufacturerData,
    String? Function()? wifiSsid,
  }) {
    return Device(
      id: id,
      name: name ?? this.name,
      projectType: projectType ?? this.projectType,
      isOnline: isOnline ?? this.isOnline,
      connectionType: connectionType ?? this.connectionType,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      macAddress: macAddress ?? this.macAddress,
      lastSeen: lastSeen ?? this.lastSeen,
      rssi: rssi ?? this.rssi,
      serviceUuids: serviceUuids ?? this.serviceUuids,
      protocolVersion: protocolVersion ?? this.protocolVersion,
      manufacturerData: manufacturerData ?? this.manufacturerData,
      wifiSsid: wifiSsid != null ? wifiSsid() : this.wifiSsid,
    );
  }

  /// Serializes the device for local persistence.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'projectType': projectType,
      'isOnline': isOnline,
      'connectionType': connectionType,
      'firmwareVersion': firmwareVersion,
      'macAddress': macAddress,
      'lastSeen': lastSeen.toIso8601String(),
      'rssi': rssi,
      'serviceUuids': serviceUuids,
      'protocolVersion': protocolVersion,
      'manufacturerData': manufacturerData?.map(
        (key, value) => MapEntry(key.toString(), value),
      ),
      'wifiSsid': wifiSsid,
    };
  }

  /// Restores a device from local persistence JSON.
  factory Device.fromJson(Map<String, dynamic> json) {
    final rawManufacturerData = json['manufacturerData'];
    Map<int, List<int>>? manufacturerData;
    if (rawManufacturerData is Map) {
      manufacturerData = {
        for (final entry in rawManufacturerData.entries)
          int.tryParse(entry.key.toString()) ??
              -1: (entry.value as List<dynamic>)
              .map((item) => item as int)
              .toList(),
      }..remove(-1);
    }

    return Device(
      id: json['id'] as String,
      name: json['name'] as String,
      projectType: json['projectType'] as String? ?? ProjectTypes.unknown,
      isOnline: json['isOnline'] as bool? ?? false,
      connectionType: json['connectionType'] as String? ?? 'none',
      firmwareVersion: json['firmwareVersion'] as String? ?? 'unknown',
      macAddress: json['macAddress'] as String? ?? json['id'] as String,
      lastSeen:
          DateTime.tryParse(json['lastSeen'] as String? ?? '') ??
          DateTime.now(),
      rssi: json['rssi'] as int?,
      serviceUuids: (json['serviceUuids'] as List<dynamic>?)
          ?.map((item) => item as String)
          .toList(),
      protocolVersion: json['protocolVersion'] as int?,
      manufacturerData: manufacturerData,
      wifiSsid: json['wifiSsid'] as String?,
    );
  }

  /// Returns a version suitable for showing a restored device list at startup.
  Device restoredForStartup() {
    return copyWith(isOnline: false, connectionType: 'none');
  }

  /// Encodes a list of devices to JSON for persistence.
  static String encodeList(List<Device> devices) {
    return jsonEncode(devices.map((device) => device.toJson()).toList());
  }

  /// Decodes a persisted device list.
  static List<Device> decodeList(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return [];
    }

    return decoded
        .whereType<Map>()
        .map((item) => Device.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  /// Returns 3 pre-defined stub devices for UI development.
  ///
  /// Covers all visual states:
  /// - Online + WiFi + known project type
  /// - Offline + none + known project type
  /// - Online + BLE + unknown project type
  static List<Device> get stubDevices => [
    Device(
      id: 'stub-001',
      name: 'Wohnzimmer LED',
      projectType: ProjectTypes.ledModule,
      isOnline: true,
      connectionType: 'wifi',
      firmwareVersion: '1.2.0',
      macAddress: 'AA:BB:CC:11:22:33',
      lastSeen: DateTime.now(),
      wifiSsid: 'WLAN Zuhause',
    ),
    Device(
      id: 'stub-002',
      name: 'Werkstatt LED',
      projectType: ProjectTypes.ledModule,
      isOnline: false,
      connectionType: 'none',
      firmwareVersion: '1.1.0',
      macAddress: 'AA:BB:CC:44:55:66',
      lastSeen: DateTime.now().subtract(const Duration(days: 3)),
      wifiSsid: null,
    ),
    Device(
      id: 'stub-003',
      name: 'ESP32-Unknown',
      projectType: ProjectTypes.unknown,
      isOnline: true,
      connectionType: 'ble',
      firmwareVersion: '0.9.1',
      macAddress: 'AA:BB:CC:77:88:99',
      lastSeen: DateTime.now().subtract(const Duration(minutes: 5)),
      wifiSsid: null,
    ),
  ];

  /// Formats a [lastSeen] timestamp into a human-readable German string.
  ///
  /// Returns:
  /// - 'Gerade eben' for less than 1 minute ago
  /// - 'Vor {n} Minuten' for less than 1 hour ago
  /// - 'Vor {n} Stunden' for less than 24 hours ago
  /// - 'Vor {n} Tagen' for 24+ hours ago
  static String formatLastSeen(DateTime lastSeen) {
    final difference = DateTime.now().difference(lastSeen);

    if (difference.inMinutes < 1) {
      return 'Gerade eben';
    } else if (difference.inHours < 1) {
      final minutes = difference.inMinutes;
      return 'Vor $minutes Minuten';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'Vor $hours Stunden';
    } else {
      final days = difference.inDays;
      return 'Vor $days Tagen';
    }
  }

  /// Returns a human-readable German label for the given [projectType].
  static String projectTypeLabel(String projectType) {
    if (ProjectTypes.isLedModule(projectType)) {
      return 'LED-Modul';
    }

    return 'Unbekannt';
  }

  /// Returns a human-readable German label for the given [connectionType].
  static String connectionTypeLabel(String connectionType) {
    switch (connectionType) {
      case 'wifi':
        return 'WiFi';
      case 'ble':
        return 'BLE';
      case 'none':
        return 'Nicht verbunden';
      default:
        return 'Nicht verbunden';
    }
  }
}
