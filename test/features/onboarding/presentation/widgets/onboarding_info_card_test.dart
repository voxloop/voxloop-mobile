import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/features/onboarding/presentation/widgets/onboarding_info_card.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestWidget() {
    return const MaterialApp(
      home: Scaffold(body: OnboardingInfoCard()),
    );
  }

  group('OnboardingInfoCard', () {
    testWidgets('visible on Android', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Standort-Berechtigung'), findsOneWidget);

      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('shows explanation text on Android', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      await tester.pumpWidget(buildTestWidget());
      expect(
        find.text(
          'Android braucht Standort-Zugriff für '
          'Bluetooth-Scan. Deine Position wird '
          'nicht gespeichert.',
        ),
        findsOneWidget,
      );

      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('hidden on iOS', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Standort-Berechtigung'), findsNothing);
      // SizedBox.shrink() is returned
      expect(find.byType(SizedBox), findsWidgets);

      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('shows info icon on Android', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      await tester.pumpWidget(buildTestWidget());
      expect(find.byIcon(Icons.info_outline), findsOneWidget);

      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('hidden on macOS', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Standort-Berechtigung'), findsNothing);

      debugDefaultTargetPlatformOverride = null;
    });
  });
}
