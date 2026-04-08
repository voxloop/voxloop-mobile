import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxloop_mobile/core/router/app_router.dart'
    show onboardingComplete;
import 'package:voxloop_mobile/features/onboarding/presentation/screens/onboarding_screen.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    onboardingComplete = false;
  });

  tearDown(() {
    onboardingComplete = false;
  });

  /// Pumps the OnboardingScreen inside a test GoRouter so `context.go()`
  /// calls resolve without needing the full VoxloopApp.
  Future<void> pumpOnboarding(WidgetTester tester) async {
    final testRouter = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/devices',
          builder: (context, state) => const Scaffold(body: Text('Devices')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: testRouter)),
    );
    await tester.pumpAndSettle();
  }

  group('OnboardingScreen content', () {
    testWidgets('shows screen 1 content by default', (tester) async {
      await pumpOnboarding(tester);
      expect(find.text('Was ist voxloop?'), findsOneWidget);
      expect(find.byIcon(Icons.rocket_launch_outlined), findsOneWidget);
      expect(
        find.textContaining(
          'Open-Source-Community für DIY-Projekte mit standardisierten '
          'ESP32-Geräten',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows Überspringen link', (tester) async {
      await pumpOnboarding(tester);
      expect(find.text('Überspringen'), findsOneWidget);
    });

    testWidgets('shows 3 page indicator dots', (tester) async {
      await pumpOnboarding(tester);
      expect(find.byType(AnimatedContainer), findsNWidgets(3));
    });

    testWidgets('swipe left reveals screen 2', (tester) async {
      await pumpOnboarding(tester);
      // Swipe left to go to page 2
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Bluetooth verbindet'), findsOneWidget);
      expect(find.byIcon(Icons.bluetooth), findsOneWidget);
    });

    testWidgets('swipe to screen 3 reveals CTA button', (tester) async {
      await pumpOnboarding(tester);
      // Swipe to page 2
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      // Swipe to page 3
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Gerät finden'), findsOneWidget);
      expect(find.text("Los geht's"), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('screen 3 has search icon', (tester) async {
      await pumpOnboarding(tester);
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.search), findsOneWidget);
    });
  });

  group('OnboardingScreen skip behavior', () {
    testWidgets('skip link sets onboarding_complete and navigates', (
      tester,
    ) async {
      await pumpOnboarding(tester);
      await tester.tap(find.text('Überspringen'));
      await tester.pumpAndSettle();

      // Verify SharedPreferences was updated
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_complete'), true);
      // Verify navigated away from onboarding
      expect(find.text('Was ist voxloop?'), findsNothing);
      expect(find.text('Devices'), findsOneWidget);
    });

    testWidgets('CTA button sets flag and navigates', (tester) async {
      await pumpOnboarding(tester);
      // Navigate to screen 3
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      // Tap the CTA button
      await tester.tap(find.text("Los geht's"));
      await tester.pumpAndSettle();

      // Verify completion
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_complete'), true);
      expect(find.text('Gerät finden'), findsNothing);
      expect(find.text('Devices'), findsOneWidget);
    });
  });
}
