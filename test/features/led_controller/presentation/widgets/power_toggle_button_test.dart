import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/power_toggle_button.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestWidget(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  group('PowerToggleButton', () {
    testWidgets('shows power_settings_new icon', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(PowerToggleButton(
          isPowerOn: true,
          onToggle: () {},
        )),
      );
      expect(find.byIcon(Icons.power_settings_new), findsOneWidget);
    });

    testWidgets('when power on, shows "An" label', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(PowerToggleButton(
          isPowerOn: true,
          onToggle: () {},
        )),
      );
      expect(find.text('An'), findsOneWidget);
    });

    testWidgets('when power off, shows "Aus" label', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(PowerToggleButton(
          isPowerOn: false,
          onToggle: () {},
        )),
      );
      expect(find.text('Aus'), findsOneWidget);
    });

    testWidgets('tap calls onToggle callback', (tester) async {
      bool toggleCalled = false;

      await tester.pumpWidget(
        buildTestWidget(PowerToggleButton(
          isPowerOn: true,
          onToggle: () {
            toggleCalled = true;
          },
        )),
      );

      await tester.tap(find.byType(IconButton));
      await tester.pump();

      expect(toggleCalled, isTrue);
    });

    testWidgets('has Semantics label with Ein-Aus-Schalter', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(PowerToggleButton(
          isPowerOn: true,
          onToggle: () {},
        )),
      );
      expect(
        find.bySemanticsLabel(RegExp('Ein-Aus-Schalter')),
        findsOneWidget,
      );
    });

    testWidgets('Semantics label includes eingeschaltet when power on',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(PowerToggleButton(
          isPowerOn: true,
          onToggle: () {},
        )),
      );
      expect(
        find.bySemanticsLabel(RegExp('eingeschaltet')),
        findsOneWidget,
      );
    });

    testWidgets('Semantics label includes ausgeschaltet when power off',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(PowerToggleButton(
          isPowerOn: false,
          onToggle: () {},
        )),
      );
      expect(
        find.bySemanticsLabel(RegExp('ausgeschaltet')),
        findsOneWidget,
      );
    });
  });
}
