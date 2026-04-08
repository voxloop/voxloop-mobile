import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/preview_swatch.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestWidget(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  group('PreviewSwatch', () {
    testWidgets('renders AnimatedContainer', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const PreviewSwatch(
          color: Colors.red,
          hexCode: '#FF0000',
          isPowerOn: true,
        )),
      );
      expect(find.byType(AnimatedContainer), findsOneWidget);
    });

    testWidgets('shows hex code text', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const PreviewSwatch(
          color: Colors.red,
          hexCode: '#FF0000',
          isPowerOn: true,
        )),
      );
      expect(find.text('#FF0000'), findsOneWidget);
    });

    testWidgets('when power off, shows dark color', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const PreviewSwatch(
          color: Colors.red,
          hexCode: '#FF0000',
          isPowerOn: false,
        )),
      );
      // When power is off, displayColor should be Color(0xFF1A1A1A).
      final animatedContainer = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = animatedContainer.decoration as BoxDecoration;
      expect(decoration.color, const Color(0xFF1A1A1A));
    });

    testWidgets('has Semantics label with Farbvorschau', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const PreviewSwatch(
          color: Colors.red,
          hexCode: '#FF0000',
          isPowerOn: true,
        )),
      );
      expect(
        find.bySemanticsLabel(RegExp('Farbvorschau')),
        findsOneWidget,
      );
    });

    testWidgets('uses contrast-adaptive text color for dark swatch',
        (tester) async {
      // Dark red (low luminance) should use white text.
      await tester.pumpWidget(
        buildTestWidget(const PreviewSwatch(
          color: Color(0xFF800000), // dark red
          hexCode: '#800000',
          isPowerOn: true,
        )),
      );
      final textWidget = tester.widget<Text>(find.text('#800000'));
      final style = textWidget.style!;
      expect(style.color, Colors.white);
    });

    testWidgets('uses contrast-adaptive text color for bright swatch',
        (tester) async {
      // White (high luminance) should use dark text (0xFF1A1A1A).
      await tester.pumpWidget(
        buildTestWidget(const PreviewSwatch(
          color: Colors.white,
          hexCode: '#FFFFFF',
          isPowerOn: true,
        )),
      );
      final textWidget = tester.widget<Text>(find.text('#FFFFFF'));
      final style = textWidget.style!;
      expect(style.color, const Color(0xFF1A1A1A));
    });

    testWidgets('when power on, shows actual color', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const PreviewSwatch(
          color: Colors.blue,
          hexCode: '#0000FF',
          isPowerOn: true,
        )),
      );
      final animatedContainer = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = animatedContainer.decoration as BoxDecoration;
      expect(decoration.color, Colors.blue);
    });
  });
}
