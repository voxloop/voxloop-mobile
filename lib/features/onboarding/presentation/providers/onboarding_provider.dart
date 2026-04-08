import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Riverpod provider for the onboarding completion state.
///
/// Defaults to `false` (show onboarding) and persists the completion
/// flag to [SharedPreferences] so returning users skip onboarding.
final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);

/// Notifier that manages whether the user has completed onboarding.
///
/// Follows the same pattern as [ThemeModeNotifier]: synchronous default
/// in [build], async load from [SharedPreferences], single mutation method.
class OnboardingNotifier extends Notifier<bool> {
  static const _key = 'onboarding_complete';

  @override
  bool build() {
    _loadFromPrefs();
    return false; // Default: show onboarding until async load completes
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  /// Marks onboarding as complete and persists the flag.
  ///
  /// The UI rebuilds immediately because [state] is updated synchronously.
  /// The persistence write happens asynchronously in the background.
  Future<void> completeOnboarding() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  /// Resets the onboarding completion flag so the intro flow can be shown again.
  Future<void> resetOnboarding() async {
    state = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, false);
  }
}
