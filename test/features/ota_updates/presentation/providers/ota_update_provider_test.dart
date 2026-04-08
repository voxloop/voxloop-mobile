import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/core/transport/mdns_service.dart';
import 'package:voxloop_mobile/core/transport/tcp_transport.dart';
import 'package:voxloop_mobile/core/transport/transport_connection_provider.dart';
import 'package:voxloop_mobile/core/transport/transport_connection_state.dart';
import 'package:voxloop_mobile/core/transport/udp_transport.dart';
import 'package:voxloop_mobile/features/devices/presentation/providers/device_list_provider.dart';
import 'package:voxloop_mobile/features/ota_updates/data/github_firmware_update_service.dart';
import 'package:voxloop_mobile/features/ota_updates/domain/models/firmware_manifest.dart';
import 'package:voxloop_mobile/features/ota_updates/domain/models/ota_update_state.dart';
import 'package:voxloop_mobile/features/ota_updates/presentation/providers/ota_update_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OtaUpdateNotifier', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test(
      'checkForUpdate skips quietly when no internet is available',
      () async {
        final container = ProviderContainer(
          overrides: [
            firmwareUpdateServiceProvider.overrideWithValue(
              _FakeFirmwareUpdateService(
                fetchError: FirmwareUpdateException.noInternet(),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(otaUpdateProvider.notifier)
            .checkForUpdate(_device);

        final state = container.read(otaUpdateProvider);
        expect(state.stage, OtaUpdateStage.skippedOffline);
        expect(state.errorMessage, isNull);
        expect(state.statusMessage, contains('kein Internet'));
      },
    );

    test(
      'installUpdate uploads over TCP and updates firmware version',
      () async {
        final tcpTransport = _RecordingTcpTransport();
        final container = ProviderContainer(
          overrides: [
            firmwareUpdateServiceProvider.overrideWithValue(
              _FakeFirmwareUpdateService(
                manifest: _manifest,
                bytes: Uint8List.fromList(
                  List<int>.generate(1500, (i) => i % 255),
                ),
              ),
            ),
            mdnsServiceProvider.overrideWithValue(
              _StaticMdnsService(
                endpoint: const MdnsEndpoint(
                  instanceName: 'voxloop._voxloop._tcp.local',
                  hostName: 'voxloop.local',
                  ipAddress: '192.168.0.77',
                  port: 4211,
                ),
              ),
            ),
            udpTransportFactoryProvider.overrideWithValue(
              _StaticUdpTransportFactory(_NoopUdpTransport()),
            ),
            tcpTransportFactoryProvider.overrideWithValue(
              _StaticTcpTransportFactory(tcpTransport),
            ),
            deviceListProvider.overrideWith(
              () => _TestDeviceListNotifier([_device]),
            ),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(otaUpdateProvider.notifier);
        await notifier.checkForUpdate(_device);
        await notifier.installUpdate(_device);

        final state = container.read(otaUpdateProvider);
        final updatedDevice = container
            .read(deviceListProvider)
            .firstWhere((device) => device.id == _device.id);

        expect(state.stage, OtaUpdateStage.success);
        expect(updatedDevice.firmwareVersion, _manifest.version);
        expect(
          container.read(transportConnectionProvider).activeTransport,
          ActiveTransport.wifi,
        );
        expect(tcpTransport.sentPayloads.length, greaterThanOrEqualTo(3));
      },
    );
  });
}

final _device = Device(
  id: 'stub-001',
  name: 'Wohnzimmer LED',
  projectType: 'led_controller',
  isOnline: true,
  connectionType: 'ble',
  firmwareVersion: '1.2.0',
  macAddress: 'AA:BB:CC:11:22:33',
  lastSeen: DateTime(2026, 4, 8),
);

final _manifest = FirmwareManifest(
  projectType: 'led_controller',
  version: '1.3.0',
  assetName: 'led_controller-1.3.0.bin',
  downloadUrl: Uri.parse('https://example.com/fw.bin'),
  rollbackSupported: true,
  releaseTitle: 'LED Controller 1.3.0',
  releaseNotes: 'OTA release',
  sha256: 'abc123',
  assetSize: 1500,
);

class _FakeFirmwareUpdateService implements FirmwareUpdateService {
  _FakeFirmwareUpdateService({
    FirmwareManifest? manifest,
    Uint8List? bytes,
    this.fetchError,
  }) : manifest = manifest ?? _manifest,
       bytes = bytes ?? Uint8List(0);

  final FirmwareManifest manifest;
  final Uint8List bytes;
  final FirmwareUpdateException? fetchError;

  @override
  Future<FirmwareManifest> fetchManifest(String projectType) async {
    if (fetchError != null) {
      throw fetchError!;
    }
    return manifest;
  }

  @override
  Future<Uint8List> downloadFirmware(
    FirmwareManifest manifest, {
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(1.0);
    return bytes;
  }
}

class _StaticMdnsService implements MdnsService {
  _StaticMdnsService({required this.endpoint});

  final MdnsEndpoint? endpoint;

  @override
  Future<MdnsEndpoint?> discoverVoxloopService({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    return endpoint;
  }
}

class _StaticUdpTransportFactory implements UdpTransportFactory {
  _StaticUdpTransportFactory(this.transport);

  final UdpTransport transport;

  @override
  Future<UdpTransport> connect({
    required String host,
    required int port,
  }) async {
    return transport;
  }
}

class _StaticTcpTransportFactory implements TcpTransportFactory {
  _StaticTcpTransportFactory(this.transport);

  final TcpTransport transport;

  @override
  Future<TcpTransport> connect({
    required String host,
    required int port,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    return transport;
  }
}

class _NoopUdpTransport implements UdpTransport {
  @override
  Future<void> close() async {}

  @override
  Future<void> send(Uint8List bytes) async {}
}

class _RecordingTcpTransport implements TcpTransport {
  final _disconnectController = StreamController<void>.broadcast();
  final List<List<int>> sentPayloads = [];

  @override
  Stream<void> get onDisconnected => _disconnectController.stream;

  @override
  Future<void> close() async {
    await _disconnectController.close();
  }

  @override
  Future<void> send(Uint8List bytes) async {
    sentPayloads.add(bytes.toList());
  }
}

class _TestDeviceListNotifier extends DeviceListNotifier {
  _TestDeviceListNotifier(this._devices);

  final List<Device> _devices;

  @override
  List<Device> build() => _devices;
}
