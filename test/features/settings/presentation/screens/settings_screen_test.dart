import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxloop_mobile/core/router/app_router.dart'
    show onboardingComplete;
import 'package:voxloop_mobile/core/theme/app_theme.dart';
import 'package:voxloop_mobile/features/settings/presentation/screens/settings_screen.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    onboardingComplete = true;
  });

  Future<void> pumpSettingsScreen(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Onboarding'))),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('SettingsScreen', () {
    testWidgets('shows onboarding restart option', (tester) async {
      await pumpSettingsScreen(tester);

      expect(find.text('Einstellungen'), findsOneWidget);
      expect(find.text('Entwicklung'), findsOneWidget);
      expect(find.text('Onboarding erneut starten'), findsOneWidget);
    });

    testWidgets('tapping onboarding restart resets flag and navigates', (
      tester,
    ) async {
      await pumpSettingsScreen(tester);

      await tester.tap(find.text('Onboarding erneut starten'));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_complete'), false);
      expect(onboardingComplete, false);
      expect(find.text('Onboarding'), findsOneWidget);
    });
  });
}
