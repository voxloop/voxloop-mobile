import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/core/transport/mdns_service.dart';
import 'package:voxloop_mobile/core/transport/tcp_transport.dart';
import 'package:voxloop_mobile/core/transport/transport_connection_provider.dart';
import 'package:voxloop_mobile/core/transport/udp_transport.dart';
import 'package:voxloop_mobile/features/devices/presentation/providers/device_list_provider.dart';
import 'package:voxloop_mobile/features/wifi_provisioning/presentation/screens/wifi_provisioning_screen.dart';

class _TestDeviceListNotifier extends DeviceListNotifier {
  _TestDeviceListNotifier(this._devices);

  final List<Device> _devices;

  @override
  List<Device> build() => _devices;
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildScreen() {
    return ProviderScope(
      overrides: [
        deviceListProvider.overrideWith(
          () => _TestDeviceListNotifier(Device.stubDevices),
        ),
        mdnsServiceProvider.overrideWithValue(
          _FakeMdnsService(
            endpoint: const MdnsEndpoint(
              instanceName: 'voxloop._voxloop._tcp.local',
              hostName: 'voxloop.local',
              ipAddress: '192.168.0.77',
              port: 4211,
            ),
          ),
        ),
        udpTransportFactoryProvider.overrideWithValue(
          _FakeUdpTransportFactory(),
        ),
        tcpTransportFactoryProvider.overrideWithValue(
          _FakeTcpTransportFactory(),
        ),
      ],
      child: const MaterialApp(
        home: WifiProvisioningScreen(deviceId: 'stub-001'),
      ),
    );
  }

  Future<void> pumpReadyState(WidgetTester tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
  }

  group('WifiProvisioningScreen', () {
    testWidgets('loads and shows scanned WLANs', (tester) async {
      await pumpReadyState(tester);

      expect(find.text('WLAN einrichten'), findsOneWidget);
      expect(find.text('voxloop_lab'), findsOneWidget);
      expect(find.text('OpenBench'), findsOneWidget);
    });

    testWidgets('password visibility toggle updates TextField', (tester) async {
      await pumpReadyState(tester);

      await tester.tap(find.text('voxloop_lab'));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'geheim123');
      await tester.pump();

      final hiddenField = tester.widget<TextField>(find.byType(TextField));
      expect(hiddenField.obscureText, isTrue);

      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();

      final visibleField = tester.widget<TextField>(find.byType(TextField));
      expect(visibleField.obscureText, isFalse);
    });

    testWidgets('successful submission shows success state', (tester) async {
      await pumpReadyState(tester);

      await tester.tap(find.text('voxloop_lab'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'geheim123');
      await tester.pump();

      await tester.tap(find.text('Mit WLAN verbinden'));
      await tester.pump();

      expect(find.text('WLAN wird eingerichtet'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));

      expect(find.text('WLAN eingerichtet'), findsOneWidget);
      expect(find.textContaining('voxloop_lab'), findsWidgets);
      expect(find.textContaining('WiFi'), findsWidgets);
    });

    testWidgets('wrong password shows inline error state', (tester) async {
      await pumpReadyState(tester);

      await tester.tap(find.text('MakerSpace'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'falsch123');
      await tester.pump();

      await tester.tap(find.text('Mit WLAN verbinden'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      expect(find.text('Verbindung fehlgeschlagen'), findsOneWidget);
      expect(find.textContaining('Passwort'), findsOneWidget);
    });
  });
}

class _FakeMdnsService implements MdnsService {
  const _FakeMdnsService({required this.endpoint});

  final MdnsEndpoint endpoint;

  @override
  Future<MdnsEndpoint?> discoverVoxloopService({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    return endpoint;
  }
}

class _FakeUdpTransportFactory implements UdpTransportFactory {
  @override
  Future<UdpTransport> connect({
    required String host,
    required int port,
  }) async {
    return _FakeUdpTransport();
  }
}

class _FakeUdpTransport implements UdpTransport {
  @override
  Future<void> close() async {}

  @override
  Future<void> send(Uint8List bytes) async {}
}

class _FakeTcpTransportFactory implements TcpTransportFactory {
  @override
  Future<TcpTransport> connect({
    required String host,
    required int port,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    return _FakeTcpTransport();
  }
}

class _FakeTcpTransport implements TcpTransport {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  @override
  Stream<void> get onDisconnected => _controller.stream;

  @override
  Future<void> close() async {
    await _controller.close();
  }

  @override
  Future<void> send(Uint8List bytes) async {}
}
