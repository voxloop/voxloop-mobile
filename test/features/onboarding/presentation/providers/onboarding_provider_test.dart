import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxloop_mobile/features/onboarding/presentation/providers/onboarding_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('OnboardingNotifier', () {
    test('defaults to false (show onboarding)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final value = container.read(onboardingProvider);
      expect(value, false);
    });

    test('completeOnboarding sets state to true', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(onboardingProvider.notifier).completeOnboarding();
      expect(container.read(onboardingProvider), true);
    });

    test('completeOnboarding persists to SharedPreferences', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(onboardingProvider.notifier).completeOnboarding();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_complete'), true);
    });

    test('loads persisted true value from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({'onboarding_complete': true});
      final container = ProviderContainer();

      // Read the provider to trigger build() and _loadFromPrefs()
      container.read(onboardingProvider);

      // Wait for the async _loadFromPrefs to resolve
      // SharedPreferences.getInstance() is the only async gap
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(container.read(onboardingProvider), true);
      container.dispose();
    });

    test('resetOnboarding sets state to false', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(onboardingProvider.notifier).completeOnboarding();
      await container.read(onboardingProvider.notifier).resetOnboarding();

      expect(container.read(onboardingProvider), false);
    });

    test('resetOnboarding persists false to SharedPreferences', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(onboardingProvider.notifier).completeOnboarding();
      await container.read(onboardingProvider.notifier).resetOnboarding();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_complete'), false);
    });
  });
}
