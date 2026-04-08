import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxloop_mobile/app.dart';
import 'package:voxloop_mobile/core/router/app_router.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    onboardingComplete = true;
  });

  group('AppScaffold NavigationBar', () {
    testWidgets('shows 3 navigation destinations', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: VoxloopApp()),
      );
      await tester.pumpAndSettle();

      // Verify NavigationBar exists
      expect(find.byType(NavigationBar), findsOneWidget);

      // Verify 3 destinations with correct labels
      expect(find.text('Geräte'), findsOneWidget);
      expect(find.text('Entdecken'), findsOneWidget);
      expect(find.text('Einstellungen'), findsOneWidget);
    });

    testWidgets('tapping Entdecken tab shows discover content',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: VoxloopApp()),
      );
      await tester.pumpAndSettle();

      // Initially on Geräte tab — shows populated device list (3 stub devices)
      expect(find.text('Geräte'), findsOneWidget);

      // Tap Entdecken
      await tester.tap(find.text('Entdecken'));
      await tester.pumpAndSettle();

      expect(find.text('Bald verfügbar'), findsOneWidget);
    });

    testWidgets('tapping Einstellungen tab shows settings content',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: VoxloopApp()),
      );
      await tester.pumpAndSettle();

      // Tap Einstellungen
      await tester.tap(find.text('Einstellungen'));
      await tester.pumpAndSettle();

      expect(find.text('Erscheinungsbild'), findsOneWidget);
    });
  });
}
