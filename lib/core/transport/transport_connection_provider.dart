import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ble/ble_connection_provider.dart';
import '../ble/ble_scan_provider.dart';
import '../ble/models/ble_connection_state.dart';
import '../ble/models/gatt_characteristics.dart';
import '../../features/devices/presentation/providers/device_list_provider.dart';
import 'mdns_service.dart';
import 'tcp_transport.dart';
import 'transport_connection_state.dart';
import 'udp_transport.dart';

const int transportControlPort = 4210;
const int transportConfigPort = 4211;

final mdnsServiceProvider = Provider<MdnsService>((ref) {
  return RealMdnsService();
});

final udpTransportFactoryProvider = Provider<UdpTransportFactory>((ref) {
  return const SocketUdpTransportFactory();
});

final tcpTransportFactoryProvider = Provider<TcpTransportFactory>((ref) {
  return const SocketTcpTransportFactory();
});

final transportConnectionProvider =
    NotifierProvider<TransportConnectionNotifier, TransportConnectionState>(
      TransportConnectionNotifier.new,
    );

class TransportConnectionNotifier extends Notifier<TransportConnectionState> {
  UdpTransport? _udpTransport;
  TcpTransport? _tcpTransport;
  StreamSubscription<void>? _tcpDisconnectSub;

  @override
  TransportConnectionState build() {
    ref.onDispose(() {
      unawaited(_disposeWifiTransports());
    });

    return const TransportConnectionState();
  }

  Future<void> upgradeToWifi(String deviceId) async {
    if (state.isUpgrading) {
      return;
    }

    if (state.deviceId != null && state.deviceId != deviceId) {
      await fallbackToBle(state.deviceId!);
    }

    state = state.copyWith(
      deviceId: () => deviceId,
      isUpgrading: true,
      statusMessage: () => null,
    );

    final endpoint = await ref
        .read(mdnsServiceProvider)
        .discoverVoxloopService();
    if (endpoint == null) {
      await _applyBleFallback(
        deviceId,
        statusMessage:
            'WiFi ist eingerichtet. Bis das Gerät im Netzwerk gefunden wird, '
            'bleibt BLE aktiv.',
      );
      return;
    }

    try {
      await _disposeWifiTransports();

      final udpTransport = await ref
          .read(udpTransportFactoryProvider)
          .connect(host: endpoint.ipAddress, port: transportControlPort);
      final tcpTransport = await ref
          .read(tcpTransportFactoryProvider)
          .connect(
            host: endpoint.ipAddress,
            port: endpoint.port == 0 ? transportConfigPort : endpoint.port,
          );

      _udpTransport = udpTransport;
      _tcpTransport = tcpTransport;
      _tcpDisconnectSub = tcpTransport.onDisconnected.listen((_) {
        unawaited(
          _applyBleFallback(
            deviceId,
            statusMessage:
                'WiFi wurde getrennt. Die Verbindung läuft wieder über BLE.',
          ),
        );
      });

      ref.read(deviceListProvider.notifier).setConnectionType(deviceId, 'wifi');
      state = state.copyWith(
        deviceId: () => deviceId,
        activeTransport: ActiveTransport.wifi,
        ipAddress: () => endpoint.ipAddress,
        hostName: () => endpoint.hostName,
        isUpgrading: false,
        statusMessage: () =>
            'Die App nutzt das Gerät jetzt automatisch über WiFi.',
      );
    } catch (_) {
      await _applyBleFallback(
        deviceId,
        statusMessage:
            'WiFi ist eingerichtet, aber der Netzwerkkanal konnte nicht '
            'geöffnet werden. BLE bleibt aktiv.',
      );
    }
  }

  Future<void> fallbackToBle(String deviceId) async {
    await _applyBleFallback(deviceId);
  }

  Future<void> sendControl(String deviceId, Uint8List bytes) async {
    if (state.deviceId == deviceId &&
        state.activeTransport == ActiveTransport.wifi &&
        _udpTransport != null) {
      try {
        await _udpTransport!.send(bytes);
        return;
      } catch (_) {
        await _applyBleFallback(
          deviceId,
          statusMessage:
              'WiFi-Steuerung ist ausgefallen. Die App sendet wieder über BLE.',
        );
      }
    }

    await ref
        .read(bleAdapterProvider)
        .writeCharacteristic(
          deviceId,
          GattCharacteristics.control,
          bytes,
          withResponse: false,
        );
  }

  Future<void> sendConfig(String deviceId, Uint8List bytes) async {
    if (state.deviceId == deviceId &&
        state.activeTransport == ActiveTransport.wifi &&
        _tcpTransport != null) {
      try {
        await _tcpTransport!.send(bytes);
        return;
      } catch (_) {
        await _applyBleFallback(
          deviceId,
          statusMessage:
              'WiFi-Konfiguration ist ausgefallen. Die App fällt auf BLE '
              'zurück.',
        );
      }
    }

    await ref
        .read(bleAdapterProvider)
        .writeCharacteristic(
          deviceId,
          GattCharacteristics.config,
          bytes,
          withResponse: true,
        );
  }

  Future<void> sendOta(String deviceId, Uint8List bytes) async {
    if (state.deviceId == deviceId &&
        state.activeTransport == ActiveTransport.wifi &&
        _tcpTransport != null) {
      try {
        await _tcpTransport!.send(bytes);
        return;
      } catch (_) {
        await _applyBleFallback(
          deviceId,
          statusMessage:
              'WiFi-OTA ist ausgefallen. Das Gerät bleibt über BLE '
              'erreichbar, aber das Update wurde gestoppt.',
        );
      }
    }

    throw StateError('Firmware-Updates brauchen eine aktive WiFi-Verbindung.');
  }

  Future<void> _applyBleFallback(
    String deviceId, {
    String? statusMessage,
  }) async {
    await _disposeWifiTransports();

    final bleIsReady =
        ref.read(bleConnectionProvider) == BleConnectionState.connected &&
        ref
            .read(bleConnectionProvider.notifier)
            .connectedDeviceIds
            .contains(deviceId);
    final nextTransport = bleIsReady
        ? ActiveTransport.ble
        : ActiveTransport.none;
    final nextConnectionType = bleIsReady ? 'ble' : 'none';

    ref
        .read(deviceListProvider.notifier)
        .setConnectionType(deviceId, nextConnectionType);
    state = state.copyWith(
      deviceId: () => deviceId,
      activeTransport: nextTransport,
      ipAddress: () => null,
      hostName: () => null,
      isUpgrading: false,
      statusMessage: () => statusMessage,
    );
  }

  Future<void> _disposeWifiTransports() async {
    await _tcpDisconnectSub?.cancel();
    _tcpDisconnectSub = null;

    if (_tcpTransport != null) {
      await _tcpTransport!.close();
      _tcpTransport = null;
    }

    if (_udpTransport != null) {
      await _udpTransport!.close();
      _udpTransport = null;
    }
  }
}
