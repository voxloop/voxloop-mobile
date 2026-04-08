import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:typed_data';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/core/theme/app_theme.dart';
import 'package:voxloop_mobile/features/devices/presentation/providers/device_list_provider.dart';
import 'package:voxloop_mobile/features/devices/presentation/screens/device_detail_screen.dart';
import 'package:voxloop_mobile/features/devices/presentation/screens/device_list_screen.dart';
import 'package:voxloop_mobile/features/ota_updates/data/github_firmware_update_service.dart';
import 'package:voxloop_mobile/features/ota_updates/domain/models/firmware_manifest.dart';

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

  /// Pumps the DeviceDetailScreen for the given [deviceId] inside a
  /// test GoRouter so `context.go()` / `context.pop()` calls resolve.
  Future<void> pumpDeviceDetail(WidgetTester tester, String deviceId) async {
    final testRouter = GoRouter(
      initialLocation: '/devices/$deviceId',
      routes: [
        GoRoute(
          path: '/devices',
          builder: (context, state) => const DeviceListScreen(),
          routes: [
            GoRoute(
              path: ':deviceId',
              builder: (context, state) {
                final id = state.pathParameters['deviceId']!;
                return DeviceDetailScreen(deviceId: id);
              },
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceListProvider.overrideWith(
            () => _TestDeviceListNotifier(Device.stubDevices),
          ),
          firmwareUpdateServiceProvider.overrideWithValue(
            _FakeFirmwareUpdateService(),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: testRouter,
          theme: AppTheme.light(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('DeviceDetailScreen', () {
    group('DEV-02 device info display', () {
      testWidgets('shows device name in header', (tester) async {
        await pumpDeviceDetail(tester, 'stub-001');
        expect(find.text('Wohnzimmer LED'), findsOneWidget);
      });

      testWidgets('shows firmware version', (tester) async {
        await pumpDeviceDetail(tester, 'stub-001');
        expect(find.text('1.2.0'), findsOneWidget);
      });

      testWidgets('shows MAC address', (tester) async {
        await pumpDeviceDetail(tester, 'stub-001');
        expect(find.text('AA:BB:CC:11:22:33'), findsOneWidget);
      });

      testWidgets('shows project type label', (tester) async {
        await pumpDeviceDetail(tester, 'stub-001');
        expect(find.text('LED-Modul'), findsOneWidget);
      });

      testWidgets('shows connection type label', (tester) async {
        await pumpDeviceDetail(tester, 'stub-001');
        expect(find.text('WiFi'), findsAtLeastNWidgets(1));
      });

      testWidgets('shows section header Geräteinformationen', (tester) async {
        await pumpDeviceDetail(tester, 'stub-001');
        expect(find.text('Geräteinformationen'), findsOneWidget);
      });

      testWidgets('shows ota update section', (tester) async {
        await pumpDeviceDetail(tester, 'stub-001');
        expect(find.text('Firmware-Update'), findsOneWidget);
      });

      testWidgets('shows update available state from ota service', (
        tester,
      ) async {
        await pumpDeviceDetail(tester, 'stub-001');
        expect(find.text('Version 1.3.0 ist verfügbar'), findsOneWidget);
        expect(find.text('Update starten'), findsOneWidget);
      });
    });

    group('DEV-03 rename', () {
      testWidgets('PopupMenuButton has Umbenennen option', (tester) async {
        await pumpDeviceDetail(tester, 'stub-001');

        // Open the popup menu
        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pumpAndSettle();

        expect(find.text('Umbenennen'), findsOneWidget);
      });
    });

    group('DEV-04 remove from detail', () {
      testWidgets('PopupMenuButton has Entfernen option', (tester) async {
        await pumpDeviceDetail(tester, 'stub-001');

        // Open the popup menu
        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pumpAndSettle();

        expect(find.text('Entfernen'), findsOneWidget);
      });
    });
  });
}

class _FakeFirmwareUpdateService implements FirmwareUpdateService {
  @override
  Future<FirmwareManifest> fetchManifest(String projectType) async {
    return FirmwareManifest(
      projectType: 'led_module',
      version: '1.3.0',
      assetName: 'led_module-1.3.0.bin',
      downloadUrl: Uri.parse('https://example.com/fw.bin'),
      rollbackSupported: true,
      releaseTitle: 'LED-Modul 1.3.0',
      releaseNotes: 'Manifest release notes',
      sha256: 'abc123',
      assetSize: 4096,
    );
  }

  @override
  Future<Uint8List> downloadFirmware(
    FirmwareManifest manifest, {
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(1.0);
    return Uint8List(0);
  }
}
