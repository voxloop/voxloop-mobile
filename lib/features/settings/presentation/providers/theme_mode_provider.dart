import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Riverpod provider for the app's [ThemeMode] setting.
///
/// Defaults to [ThemeMode.system] and persists the user's choice to
/// [SharedPreferences] so it survives app restarts.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Notifier that manages the app's [ThemeMode] with local persistence.
///
/// On initialization, it asynchronously loads the saved preference and
/// updates the state. Until the async load completes, the default
/// [ThemeMode.system] is used.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    _loadFromPrefs();
    return ThemeMode.system; // Default until async load completes
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value != null) {
      state = ThemeMode.values.firstWhere(
        (m) => m.name == value,
        orElse: () => ThemeMode.system,
      );
    }
  }

  /// Sets the [ThemeMode] and persists it to [SharedPreferences].
  ///
  /// The UI rebuilds immediately because [state] is updated synchronously.
  /// The persistence write happens asynchronously in the background.
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}
