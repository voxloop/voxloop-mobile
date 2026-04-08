import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Factory for creating light and dark [ThemeData] for the voxloop app.
///
/// Combines [AppColors], [AppTypography], and component-level theme
/// overrides into complete Material 3 themes.
class AppTheme {
  AppTheme._();

  /// Creates the light-mode [ThemeData].
  static ThemeData light() {
    final colorScheme = AppColors.lightScheme();
    final textTheme = AppTypography.textTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      navigationBarTheme: NavigationBarThemeData(
        surfaceTintColor: Colors.transparent,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        backgroundColor: colorScheme.surfaceContainerLow,
      ),
      scaffoldBackgroundColor: colorScheme.surface,
    );
  }

  /// Creates the dark-mode [ThemeData].
  static ThemeData dark() {
    final colorScheme = AppColors.darkScheme();
    final textTheme = AppTypography.textTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      navigationBarTheme: NavigationBarThemeData(
        surfaceTintColor: Colors.transparent,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        backgroundColor: colorScheme.surfaceContainerLow,
      ),
      scaffoldBackgroundColor: colorScheme.surface,
    );
  }
}
