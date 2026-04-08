import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/providers/led_controller_provider.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/hsv_color_wheel.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestWidget(Widget child, {ProviderContainer? container}) {
    final c = container ?? ProviderContainer();
    return UncontrolledProviderScope(
      container: c,
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  group('HsvColorWheel', () {
    testWidgets('renders CustomPaint widget', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const HsvColorWheel(enabled: true)),
      );
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('renders within 240x240 SizedBox', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const HsvColorWheel(enabled: true)),
      );
      final sizedBox = tester.widgetList<SizedBox>(find.byType(SizedBox)).where(
        (sb) => sb.width == 240 && sb.height == 240,
      );
      expect(sizedBox, isNotEmpty);
    });

    testWidgets('shows Semantics with Farbrad label', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const HsvColorWheel(enabled: true)),
      );
      expect(
        find.bySemanticsLabel(RegExp('Farbrad')),
        findsOneWidget,
      );
    });

    testWidgets('when disabled, shows Opacity with 0.5', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const HsvColorWheel(enabled: false)),
      );
      final opacityWidget = tester.widgetList<Opacity>(
        find.byType(Opacity),
      ).where((o) => o.opacity == 0.5);
      expect(opacityWidget, isNotEmpty);
    });

    testWidgets('when disabled, has an active IgnorePointer', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const HsvColorWheel(enabled: false)),
      );
      // Flutter uses IgnorePointer internally; look for one that is
      // actively ignoring (ignoring: true).
      final activeIgnorePointers = tester
          .widgetList<IgnorePointer>(find.byType(IgnorePointer))
          .where((ip) => ip.ignoring);
      expect(activeIgnorePointers, isNotEmpty);
    });

    testWidgets('when enabled, no active IgnorePointer', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const HsvColorWheel(enabled: true)),
      );
      // When enabled, none of the IgnorePointer widgets should be
      // actively ignoring input.
      final activeIgnorePointers = tester
          .widgetList<IgnorePointer>(find.byType(IgnorePointer))
          .where((ip) => ip.ignoring);
      expect(activeIgnorePointers, isEmpty);
    });

    testWidgets('tap updates provider state', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        buildTestWidget(const HsvColorWheel(enabled: true),
            container: container),
      );

      // Initial state: hue=0, saturation=0
      final initialState = container.read(ledControllerProvider);
      expect(initialState.hue, 0.0);
      expect(initialState.saturation, 0.0);

      // Tap near the edge of the wheel to set some hue/saturation.
      // The wheel is 240x240, center is at (120, 120).
      // Tapping at (200, 120) = right side, hue ~0, saturation ~0.67.
      final wheelFinder = find.byType(GestureDetector).first;
      final wheelCenter = tester.getCenter(wheelFinder);
      await tester.tapAt(Offset(wheelCenter.dx + 80, wheelCenter.dy));
      await tester.pump();

      final updatedState = container.read(ledControllerProvider);
      // Saturation should have changed (not 0 anymore).
      expect(updatedState.saturation, greaterThan(0.0));
    });

    testWidgets('drag updates provider state on pan update', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        buildTestWidget(const HsvColorWheel(enabled: true),
            container: container),
      );

      final wheelFinder = find.byType(GestureDetector).first;
      final wheelCenter = tester.getCenter(wheelFinder);

      // Drag from center to the right.
      await tester.timedDragFrom(
        wheelCenter,
        const Offset(80, 0),
        const Duration(milliseconds: 200),
      );
      await tester.pump();

      final updatedState = container.read(ledControllerProvider);
      expect(updatedState.saturation, greaterThan(0.0));
    });
  });
}
