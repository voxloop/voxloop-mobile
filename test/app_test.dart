import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxloop_mobile/app.dart';
import 'package:voxloop_mobile/core/router/app_router.dart'
    show onboardingComplete;

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    onboardingComplete = false;
  });

  tearDown(() {
    onboardingComplete = false;
  });

  group('VoxloopApp', () {
    testWidgets('renders without errors in light mode', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: VoxloopApp()),
      );
      await tester.pumpAndSettle();

      // App renders successfully -- MaterialApp.router is still a MaterialApp
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('renders without errors (default system theme)',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: VoxloopApp()),
      );
      await tester.pumpAndSettle();

      // Verify the app title is set
      final materialApp =
          tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.title, 'voxloop');
    });

    testWidgets('has both light and dark themes configured', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: VoxloopApp()),
      );
      await tester.pumpAndSettle();

      final materialApp =
          tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.theme, isNotNull);
      expect(materialApp.darkTheme, isNotNull);
      expect(materialApp.themeMode, ThemeMode.system);
    });
  });

  group('Onboarding redirect', () {
    testWidgets(
        'redirects to /onboarding when onboarding_complete is false',
        (tester) async {
      onboardingComplete = false;
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(
        const ProviderScope(child: VoxloopApp()),
      );
      await tester.pumpAndSettle();

      // Should show onboarding content, not device list
      expect(find.text('Was ist voxloop?'), findsOneWidget);
    });

    testWidgets(
        'shows device list when onboarding_complete is true',
        (tester) async {
      onboardingComplete = true;
      SharedPreferences.setMockInitialValues(
        {'onboarding_complete': true},
      );

      await tester.pumpWidget(
        const ProviderScope(child: VoxloopApp()),
      );
      await tester.pumpAndSettle();

      // Should show device list, not onboarding
      expect(find.text('Was ist voxloop?'), findsNothing);
    });
  });
}
