import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxloop_mobile/core/ble/ble_connection_provider.dart';
import 'package:voxloop_mobile/core/ble/ble_scan_provider.dart';
import 'package:voxloop_mobile/core/ble/mock_ble_adapter.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/core/ble/models/gatt_characteristics.dart';
import 'package:voxloop_mobile/core/ble/models/protocol_frame.dart';
import 'package:voxloop_mobile/core/transport/mdns_service.dart';
import 'package:voxloop_mobile/core/transport/tcp_transport.dart';
import 'package:voxloop_mobile/core/transport/transport_connection_provider.dart';
import 'package:voxloop_mobile/core/transport/transport_connection_state.dart';
import 'package:voxloop_mobile/core/transport/udp_transport.dart';
import 'package:voxloop_mobile/features/devices/presentation/providers/device_list_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TransportConnectionNotifier', () {
    late ProviderContainer container;
    late RecordingBleAdapter bleAdapter;
    late FakeMdnsService mdnsService;
    late FakeUdpTransport udpTransport;
    late FakeTcpTransport tcpTransport;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      bleAdapter = RecordingBleAdapter();
      mdnsService = FakeMdnsService(
        endpoint: const MdnsEndpoint(
          instanceName: 'voxloop._voxloop._tcp.local',
          hostName: 'voxloop.local',
          ipAddress: '192.168.0.77',
          port: 4211,
        ),
      );
      udpTransport = FakeUdpTransport();
      tcpTransport = FakeTcpTransport();

      container = ProviderContainer(
        overrides: [
          bleAdapterProvider.overrideWithValue(bleAdapter),
          mdnsServiceProvider.overrideWithValue(mdnsService),
          udpTransportFactoryProvider.overrideWithValue(
            FakeUdpTransportFactory(udpTransport),
          ),
          tcpTransportFactoryProvider.overrideWithValue(
            FakeTcpTransportFactory(tcpTransport),
          ),
          deviceListProvider.overrideWith(
            () => _TestDeviceListNotifier(Device.stubDevices),
          ),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test(
      'upgradeToWifi switches active transport and device badge to wifi',
      () async {
        await container
            .read(bleConnectionProvider.notifier)
            .connect('stub-003');

        await container
            .read(transportConnectionProvider.notifier)
            .upgradeToWifi('stub-003');

        final transportState = container.read(transportConnectionProvider);
        final device = container
            .read(deviceListProvider)
            .firstWhere((entry) => entry.id == 'stub-003');

        expect(transportState.activeTransport, ActiveTransport.wifi);
        expect(transportState.ipAddress, '192.168.0.77');
        expect(device.connectionType, 'wifi');
        expect(udpTransport.connectedHost, '192.168.0.77');
        expect(udpTransport.connectedPort, 4210);
        expect(tcpTransport.connectedHost, '192.168.0.77');
        expect(tcpTransport.connectedPort, 4211);
      },
    );

    test(
      'upgradeToWifi falls back to BLE when mDNS finds no service',
      () async {
        await container
            .read(bleConnectionProvider.notifier)
            .connect('stub-003');
        mdnsService.endpoint = null;

        await container
            .read(transportConnectionProvider.notifier)
            .upgradeToWifi('stub-003');

        final transportState = container.read(transportConnectionProvider);
        final device = container
            .read(deviceListProvider)
            .firstWhere((entry) => entry.id == 'stub-003');

        expect(transportState.activeTransport, ActiveTransport.ble);
        expect(device.connectionType, 'ble');
        expect(transportState.statusMessage, contains('BLE aktiv'));
      },
    );

    test('sendControl prefers UDP while WiFi transport is active', () async {
      await container.read(bleConnectionProvider.notifier).connect('stub-003');
      await container
          .read(transportConnectionProvider.notifier)
          .upgradeToWifi('stub-003');

      await container
          .read(transportConnectionProvider.notifier)
          .sendControl('stub-003', Uint8List.fromList([1, 2, 3]));

      expect(udpTransport.sentPayloads, hasLength(1));
      expect(udpTransport.sentPayloads.single, [1, 2, 3]);
      expect(
        bleAdapter.writes.where(
          (write) => write.characteristic == GattCharacteristics.control,
        ),
        isEmpty,
      );
    });

    test('sendConfig falls back to BLE when TCP send fails', () async {
      await container.read(bleConnectionProvider.notifier).connect('stub-003');
      await container
          .read(transportConnectionProvider.notifier)
          .upgradeToWifi('stub-003');
      tcpTransport.throwOnSend = true;

      await container
          .read(transportConnectionProvider.notifier)
          .sendConfig('stub-003', Uint8List.fromList([9, 8, 7]));

      final transportState = container.read(transportConnectionProvider);
      final device = container
          .read(deviceListProvider)
          .firstWhere((entry) => entry.id == 'stub-003');

      expect(transportState.activeTransport, ActiveTransport.ble);
      expect(device.connectionType, 'ble');
      expect(
        bleAdapter.writes.any(
          (write) => write.characteristic == GattCharacteristics.config,
        ),
        isTrue,
      );
    });

    test('tcp disconnect stream triggers BLE fallback', () async {
      await container.read(bleConnectionProvider.notifier).connect('stub-003');
      await container
          .read(transportConnectionProvider.notifier)
          .upgradeToWifi('stub-003');

      tcpTransport.emitDisconnect();
      await Future<void>.delayed(Duration.zero);

      final transportState = container.read(transportConnectionProvider);
      final device = container
          .read(deviceListProvider)
          .firstWhere((entry) => entry.id == 'stub-003');

      expect(transportState.activeTransport, ActiveTransport.ble);
      expect(device.connectionType, 'ble');
      expect(transportState.statusMessage, contains('wieder über BLE'));
    });

    test('sendOta uses TCP while WiFi transport is active', () async {
      await container.read(bleConnectionProvider.notifier).connect('stub-003');
      await container
          .read(transportConnectionProvider.notifier)
          .upgradeToWifi('stub-003');

      final payload = ProtocolFrame(
        version: 1,
        type: MessageType.otaData,
        payload: Uint8List.fromList([4, 5, 6]),
      ).encode();

      await container
          .read(transportConnectionProvider.notifier)
          .sendOta('stub-003', payload);

      expect(tcpTransport.sentPayloads, hasLength(1));
      expect(tcpTransport.sentPayloads.single, payload);
    });

    test('sendOta throws when WiFi transport is not active', () async {
      expect(
        () => container
            .read(transportConnectionProvider.notifier)
            .sendOta('stub-003', Uint8List.fromList([1, 2, 3])),
        throwsA(isA<StateError>()),
      );
    });
  });
}

class _TestDeviceListNotifier extends DeviceListNotifier {
  _TestDeviceListNotifier(this._devices);

  final List<Device> _devices;

  @override
  List<Device> build() => _devices;
}

class FakeMdnsService implements MdnsService {
  FakeMdnsService({this.endpoint});

  MdnsEndpoint? endpoint;

  @override
  Future<MdnsEndpoint?> discoverVoxloopService({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    return endpoint;
  }
}

class FakeUdpTransportFactory implements UdpTransportFactory {
  FakeUdpTransportFactory(this.transport);

  final FakeUdpTransport transport;

  @override
  Future<UdpTransport> connect({
    required String host,
    required int port,
  }) async {
    transport
      ..connectedHost = host
      ..connectedPort = port;
    return transport;
  }
}

class FakeUdpTransport implements UdpTransport {
  String? connectedHost;
  int? connectedPort;
  bool closed = false;
  final List<List<int>> sentPayloads = [];

  @override
  Future<void> close() async {
    closed = true;
  }

  @override
  Future<void> send(Uint8List bytes) async {
    if (closed) {
      throw StateError('UDP transport is closed.');
    }

    sentPayloads.add(bytes.toList());
  }
}

class FakeTcpTransportFactory implements TcpTransportFactory {
  FakeTcpTransportFactory(this.transport);

  final FakeTcpTransport transport;

  @override
  Future<TcpTransport> connect({
    required String host,
    required int port,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    transport
      ..connectedHost = host
      ..connectedPort = port;
    return transport;
  }
}

class FakeTcpTransport implements TcpTransport {
  final StreamController<void> _disconnectController =
      StreamController<void>.broadcast();
  String? connectedHost;
  int? connectedPort;
  bool closed = false;
  bool throwOnSend = false;
  final List<List<int>> sentPayloads = [];

  @override
  Stream<void> get onDisconnected => _disconnectController.stream;

  @override
  Future<void> close() async {
    if (closed) {
      return;
    }

    closed = true;
    await _disconnectController.close();
  }

  void emitDisconnect() {
    if (!closed) {
      _disconnectController.add(null);
    }
  }

  @override
  Future<void> send(Uint8List bytes) async {
    if (throwOnSend) {
      throw StateError('Simulated TCP failure');
    }

    if (closed) {
      throw StateError('TCP transport is closed.');
    }

    sentPayloads.add(bytes.toList());
  }
}

class RecordingBleAdapter extends MockBleAdapter {
  final List<BleWriteCall> writes = [];

  @override
  Future<void> writeCharacteristic(
    String deviceId,
    String charUuid,
    List<int> data, {
    bool withResponse = false,
  }) async {
    writes.add(
      BleWriteCall(
        deviceId: deviceId,
        characteristic: charUuid,
        data: List<int>.from(data),
        withResponse: withResponse,
      ),
    );
    await super.writeCharacteristic(
      deviceId,
      charUuid,
      data,
      withResponse: withResponse,
    );
  }
}

class BleWriteCall {
  const BleWriteCall({
    required this.deviceId,
    required this.characteristic,
    required this.data,
    required this.withResponse,
  });

  final String deviceId;
  final String characteristic;
  final List<int> data;
  final bool withResponse;
}
