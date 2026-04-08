import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/features/devices/presentation/providers/device_list_provider.dart';
import 'package:voxloop_mobile/features/device_control/presentation/screens/device_control_screen.dart';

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

  group('DeviceControlScreen', () {
    testWidgets('shows fallback for unknown project type', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DeviceControlScreen(
              deviceId: 'dev-1',
              projectType: 'nonexistent_type',
            ),
          ),
        ),
      );
      expect(find.text('Unbekanntes Gerät'), findsOneWidget);
    });

    testWidgets('shows fallback when projectType is null', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: DeviceControlScreen(deviceId: 'dev-1')),
        ),
      );
      expect(find.text('Unbekanntes Gerät'), findsOneWidget);
    });

    testWidgets(
      'dispatches to registered type (led_controller shows non-fallback)',
      (tester) async {
        // Use stub-001 which exists in the default device list provider.
        // ProviderScope is required because LedControllerPanel is a
        // ConsumerWidget.
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              deviceListProvider.overrideWith(
                () => _TestDeviceListNotifier(Device.stubDevices),
              ),
            ],
            child: MaterialApp(
              home: DeviceControlScreen(
                deviceId: 'stub-001',
                projectType: 'led_controller',
              ),
            ),
          ),
        );
        // led_controller exists in registry -- should NOT show fallback
        expect(find.text('Unbekanntes Gerät'), findsNothing);
      },
    );
  });
}
