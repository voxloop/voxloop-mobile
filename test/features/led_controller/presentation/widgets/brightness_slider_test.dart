import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/providers/led_controller_provider.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/brightness_slider.dart';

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

  group('BrightnessSlider', () {
    testWidgets('renders Slider widget', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const BrightnessSlider(enabled: true)),
      );
      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('shows "Helligkeit" label', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const BrightnessSlider(enabled: true)),
      );
      expect(find.text('Helligkeit'), findsOneWidget);
    });

    testWidgets('shows percentage text for default value', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const BrightnessSlider(enabled: true)),
      );
      // Default brightness is 1.0 = 100%
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('when disabled, Slider onChanged is null', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const BrightnessSlider(enabled: false)),
      );
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.onChanged, isNull);
    });

    testWidgets('when enabled, Slider onChanged is not null', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const BrightnessSlider(enabled: true)),
      );
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.onChanged, isNotNull);
    });

    testWidgets('slider drag updates provider', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        buildTestWidget(const BrightnessSlider(enabled: true),
            container: container),
      );

      // Default brightness is 1.0
      expect(container.read(ledControllerProvider).brightness, 1.0);

      // Drag the slider to the left to decrease brightness.
      final sliderFinder = find.byType(Slider);
      final sliderCenter = tester.getCenter(sliderFinder);
      await tester.timedDragFrom(
        sliderCenter,
        const Offset(-100, 0),
        const Duration(milliseconds: 200),
      );
      await tester.pump();

      final updatedBrightness =
          container.read(ledControllerProvider).brightness;
      expect(updatedBrightness, lessThan(1.0));
    });
  });
}
