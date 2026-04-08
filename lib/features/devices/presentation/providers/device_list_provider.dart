import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:voxloop_mobile/core/ble/models/device.dart';
import '../../data/device_persistence_store.dart';

/// Riverpod provider for the device list state.
///
/// Manages the locally persisted list of known [Device] instances.
final deviceListProvider = NotifierProvider<DeviceListNotifier, List<Device>>(
  DeviceListNotifier.new,
);

/// Notifier that manages the saved device list.
class DeviceListNotifier extends Notifier<List<Device>> {
  bool _hydrated = false;
  bool _hydrating = false;

  @override
  List<Device> build() {
    if (!_hydrated && !_hydrating) {
      _hydrating = true;
      unawaited(_hydrate());
    }
    return [];
  }

  /// Appends a new device to the list.
  void addDevice(Device device) {
    final existingIndex = state.indexWhere((d) => d.id == device.id);
    if (existingIndex == -1) {
      state = [...state, device];
      _persist();
      return;
    }

    state = [
      for (final existing in state)
        if (existing.id == device.id)
          _mergeExisting(existing, device)
        else
          existing,
    ];
    _persist();
  }

  /// Removes the device with the given [id] from the list.
  void removeDevice(String id) {
    state = state.where((d) => d.id != id).toList();
    _persist();
  }

  /// Renames the device with the given [id] to [newName].
  ///
  /// Uses [Device.copyWith] to create a new instance with the updated
  /// name, preserving all other fields.
  void renameDevice(String id, String newName) {
    state = [
      for (final device in state)
        if (device.id == id) device.copyWith(name: newName) else device,
    ];
    _persist();
  }

  /// Persists the provisioned WLAN name for a device in presentation state.
  void setWifiSsid(String id, String ssid) {
    state = [
      for (final device in state)
        if (device.id == id) device.copyWith(wifiSsid: () => ssid) else device,
    ];
    _persist();
  }

  /// Syncs the UI-visible transport badge for a device.
  void setConnectionType(String id, String connectionType) {
    state = [
      for (final device in state)
        if (device.id == id)
          device.copyWith(connectionType: connectionType)
        else
          device,
    ];
    _persist();
  }

  void setFirmwareVersion(String id, String firmwareVersion) {
    state = [
      for (final device in state)
        if (device.id == id)
          device.copyWith(
            firmwareVersion: firmwareVersion,
            lastSeen: DateTime.now(),
          )
        else
          device,
    ];
    _persist();
  }

  void markSeen(
    String id, {
    required bool isOnline,
    required String connectionType,
  }) {
    state = [
      for (final device in state)
        if (device.id == id)
          device.copyWith(
            isOnline: isOnline,
            connectionType: connectionType,
            lastSeen: DateTime.now(),
          )
        else
          device,
    ];
    _persist();
  }

  Future<void> _hydrate() async {
    if (_hydrated) {
      return;
    }

    try {
      final loaded = await ref
          .read(devicePersistenceStoreProvider)
          .loadDevices();
      final current = state;
      if (current.isEmpty) {
        state = loaded;
      } else {
        state = _mergeLists(loaded, current);
        _persist();
      }
      _hydrated = true;
    } finally {
      _hydrating = false;
    }
  }

  void _persist() {
    if (!_hydrated && state.isEmpty) {
      return;
    }

    unawaited(ref.read(devicePersistenceStoreProvider).saveDevices(state));
  }

  List<Device> _mergeLists(List<Device> left, List<Device> right) {
    final merged = <String, Device>{
      for (final device in left) device.id: device,
    };
    for (final device in right) {
      final existing = merged[device.id];
      merged[device.id] = existing == null
          ? device
          : _mergeExisting(existing, device);
    }
    return merged.values.toList();
  }

  Device _mergeExisting(Device existing, Device incoming) {
    return existing.copyWith(
      projectType: incoming.projectType,
      isOnline: incoming.isOnline,
      connectionType: incoming.connectionType,
      firmwareVersion: incoming.firmwareVersion == 'unknown'
          ? existing.firmwareVersion
          : incoming.firmwareVersion,
      macAddress: incoming.macAddress,
      lastSeen: incoming.lastSeen,
      rssi: incoming.rssi ?? existing.rssi,
      serviceUuids: incoming.serviceUuids ?? existing.serviceUuids,
      protocolVersion: incoming.protocolVersion ?? existing.protocolVersion,
      manufacturerData: incoming.manufacturerData ?? existing.manufacturerData,
      wifiSsid: () => existing.wifiSsid ?? incoming.wifiSsid,
    );
  }
}
