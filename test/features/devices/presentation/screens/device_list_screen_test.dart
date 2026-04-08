import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/core/theme/app_theme.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/features/devices/presentation/providers/device_list_provider.dart';
import 'package:voxloop_mobile/features/devices/presentation/screens/device_list_screen.dart';
import 'package:voxloop_mobile/features/devices/presentation/widgets/connection_badge.dart';
import 'package:voxloop_mobile/features/devices/presentation/widgets/device_list_tile.dart';
import 'package:voxloop_mobile/features/devices/presentation/widgets/online_status_dot.dart';
import 'package:voxloop_mobile/features/devices/presentation/widgets/project_type_icon.dart';

/// Test notifier that initializes with a custom device list.
class TestDeviceListNotifier extends DeviceListNotifier {
  TestDeviceListNotifier(this._initialDevices);

  final List<Device> _initialDevices;

  @override
  List<Device> build() => _initialDevices;
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  /// Pumps the DeviceListScreen inside a test GoRouter, optionally
  /// overriding the device list with [devices].
  Future<void> pumpDeviceList(
    WidgetTester tester, {
    List<Device>? devices,
  }) async {
    final initialDevices = devices ?? Device.stubDevices;
    final testRouter = GoRouter(
      initialLocation: '/devices',
      routes: [
        GoRoute(
          path: '/devices',
          builder: (context, state) => const DeviceListScreen(),
          routes: [
            GoRoute(
              path: 'scan',
              builder: (context, state) => const Scaffold(body: Text('Scan')),
            ),
            GoRoute(
              path: ':deviceId',
              builder: (context, state) => const Scaffold(body: Text('Detail')),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceListProvider.overrideWith(
            () => TestDeviceListNotifier(initialDevices),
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

  group('DeviceListScreen', () {
    group('empty state', () {
      testWidgets('shows empty state icon', (tester) async {
        await pumpDeviceList(tester, devices: []);
        expect(find.byIcon(Icons.devices), findsOneWidget);
      });

      testWidgets('shows heading Noch keine Geräte', (tester) async {
        await pumpDeviceList(tester, devices: []);
        expect(find.text('Noch keine Geräte'), findsOneWidget);
      });

      testWidgets('shows body text', (tester) async {
        await pumpDeviceList(tester, devices: []);
        expect(
          find.text(
            'Verbinde dein erstes voxloop-Gerät, um es hier zu sehen.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('shows enabled CTA button', (tester) async {
        await pumpDeviceList(tester, devices: []);
        final button = find.widgetWithText(FilledButton, 'Gerät hinzufügen');
        expect(button, findsOneWidget);
        final widget = tester.widget<FilledButton>(button);
        expect(widget.onPressed, isNotNull);
      });
    });

    group('populated state', () {
      testWidgets('shows device tiles', (tester) async {
        await pumpDeviceList(tester, devices: Device.stubDevices);
        expect(find.byType(DeviceListTile), findsNWidgets(3));
      });

      testWidgets('shows device names', (tester) async {
        await pumpDeviceList(tester, devices: Device.stubDevices);
        expect(find.text('Wohnzimmer LED'), findsOneWidget);
        expect(find.text('Werkstatt LED'), findsOneWidget);
        expect(find.text('ESP32-Unknown'), findsOneWidget);
      });

      testWidgets('shows FAB', (tester) async {
        await pumpDeviceList(tester, devices: Device.stubDevices);
        expect(find.byType(FloatingActionButton), findsOneWidget);
      });

      testWidgets('does not show empty state heading', (tester) async {
        await pumpDeviceList(tester, devices: Device.stubDevices);
        expect(find.text('Noch keine Geräte'), findsNothing);
      });
    });

    group('DEV-01 device list shows required info', () {
      testWidgets('shows project type icon', (tester) async {
        await pumpDeviceList(tester, devices: Device.stubDevices);
        expect(find.byType(ProjectTypeIcon), findsNWidgets(3));
      });

      testWidgets('shows online status dot', (tester) async {
        await pumpDeviceList(tester, devices: Device.stubDevices);
        expect(find.byType(OnlineStatusDot), findsNWidgets(3));
      });

      testWidgets('shows connection badge', (tester) async {
        await pumpDeviceList(tester, devices: Device.stubDevices);
        expect(find.byType(ConnectionBadge), findsNWidgets(3));
      });
    });

    group('DEV-04 swipe to delete', () {
      testWidgets('swiping left reveals delete background', (tester) async {
        await pumpDeviceList(tester, devices: Device.stubDevices);

        // Find the first DeviceListTile and swipe left
        await tester.drag(
          find.byType(DeviceListTile).first,
          const Offset(-300, 0),
        );
        await tester.pump();

        // Verify the delete icon appears
        expect(find.byIcon(Icons.delete), findsOneWidget);
      });
    });
  });
}
