import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/screens/led_controller_panel.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/brightness_slider.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/effect_chip.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/hex_code_display.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/hsv_color_wheel.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/power_toggle_button.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/preview_swatch.dart';
import 'package:voxloop_mobile/features/devices/presentation/providers/device_list_provider.dart';
import 'package:voxloop_mobile/features/devices/presentation/widgets/online_status_dot.dart';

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

  Widget buildPanel({String deviceId = 'stub-001'}) {
    return ProviderScope(
      overrides: [
        deviceListProvider.overrideWith(
          () => _TestDeviceListNotifier(Device.stubDevices),
        ),
      ],
      child: MaterialApp(
        home: Scaffold(body: LedControllerPanel(deviceId: deviceId)),
      ),
    );
  }

  group('LedControllerPanel', () {
    testWidgets('renders device name from stub data', (tester) async {
      await tester.pumpWidget(buildPanel());
      expect(find.text('Wohnzimmer LED'), findsOneWidget);
    });

    testWidgets('renders OnlineStatusDot', (tester) async {
      await tester.pumpWidget(buildPanel());
      expect(find.byType(OnlineStatusDot), findsOneWidget);
    });

    testWidgets('renders power toggle button', (tester) async {
      await tester.pumpWidget(buildPanel());
      expect(find.byType(PowerToggleButton), findsOneWidget);
    });

    testWidgets('renders preview swatch', (tester) async {
      await tester.pumpWidget(buildPanel());
      expect(find.byType(PreviewSwatch), findsOneWidget);
    });

    testWidgets('renders color wheel', (tester) async {
      await tester.pumpWidget(buildPanel());
      expect(find.byType(HsvColorWheel), findsOneWidget);
    });

    testWidgets('renders brightness slider', (tester) async {
      await tester.pumpWidget(buildPanel());
      expect(find.byType(BrightnessSlider), findsOneWidget);
    });

    testWidgets('renders 3 effect chips', (tester) async {
      await tester.pumpWidget(buildPanel());
      expect(find.byType(EffectChip), findsNWidgets(3));
    });

    testWidgets('renders hex code display', (tester) async {
      await tester.pumpWidget(buildPanel());
      expect(find.byType(HexCodeDisplay), findsOneWidget);
    });

    testWidgets('renders section headers', (tester) async {
      await tester.pumpWidget(buildPanel());
      expect(find.text('Farbe'), findsOneWidget);
      expect(find.text('Helligkeit'), findsOneWidget);
      expect(find.text('Effekte'), findsOneWidget);
    });

    testWidgets('renders connection type text', (tester) async {
      await tester.pumpWidget(buildPanel());
      // stub-001 has connectionType 'wifi', so label is 'WiFi verbunden'
      expect(find.text('WiFi verbunden'), findsOneWidget);
    });

    testWidgets('invalid deviceId shows error message', (tester) async {
      await tester.pumpWidget(buildPanel(deviceId: 'nonexistent'));
      expect(find.text('Gerät nicht gefunden'), findsOneWidget);
    });

    testWidgets('default hex code is #FFFFFF', (tester) async {
      await tester.pumpWidget(buildPanel());
      // #FFFFFF appears in both PreviewSwatch and HexCodeDisplay
      expect(find.text('#FFFFFF'), findsNWidgets(2));
    });

    // LED-04 specific tests
    testWidgets('power toggle changes button label', (tester) async {
      await tester.pumpWidget(buildPanel());

      // Initially power is on, so label is 'An'
      expect(find.text('An'), findsOneWidget);

      // Tap the power button (IconButton inside PowerToggleButton)
      await tester.tap(find.byType(IconButton));
      await tester.pump();

      // After toggle, label should be 'Aus'
      expect(find.text('Aus'), findsOneWidget);
    });

    testWidgets('effect chip tap activates chip', (tester) async {
      await tester.pumpWidget(buildPanel());

      // Scroll down so the Effekte section is visible.
      // Use .first to target the vertical SingleChildScrollView
      // (the horizontal one for chips is nested inside it).
      await tester.scrollUntilVisible(
        find.text('Regenbogen'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();

      // Tap the Regenbogen chip
      await tester.tap(find.text('Regenbogen'));
      await tester.pump();

      // Find all FilterChips and check the first one is selected
      final chips = tester.widgetList<FilterChip>(find.byType(FilterChip));
      final rainbowChip = chips.first;
      expect(rainbowChip.selected, isTrue);
    });

    testWidgets('tapping active effect chip deactivates it', (tester) async {
      await tester.pumpWidget(buildPanel());

      // Scroll down so the Effekte section is visible.
      await tester.scrollUntilVisible(
        find.text('Regenbogen'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();

      // Tap Regenbogen to activate
      await tester.tap(find.text('Regenbogen'));
      await tester.pump();

      // Tap again to deactivate
      await tester.tap(find.text('Regenbogen'));
      await tester.pump();

      // All chips should be unselected
      final chips = tester.widgetList<FilterChip>(find.byType(FilterChip));
      for (final chip in chips) {
        expect(chip.selected, isFalse);
      }
    });
  });
}
