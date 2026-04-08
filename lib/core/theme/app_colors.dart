import 'package:flutter/material.dart';

/// Centralized brand color constants and ColorScheme builders for voxloop.
///
/// All color values are defined here -- widgets must reference these tokens
/// or use `Theme.of(context).colorScheme` instead of hardcoded hex values.
class AppColors {
  AppColors._();

  // -- Brand colors --

  /// Primary accent: warm orange-brown from voxloop.de
  static const Color primary = Color(0xFFB8602A);

  /// Lightened primary for dark mode (better contrast on dark backgrounds)
  static const Color primaryDark = Color(0xFFD4844E);

  /// Secondary: taupe
  static const Color secondary = Color(0xFF9B9088);

  // -- Surface colors --

  /// Dominant background for light mode (60% rule)
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Dominant background for dark mode (60% rule)
  static const Color surfaceDark = Color(0xFF121212);

  /// Cards, NavigationBar surface -- light mode (30% rule)
  static const Color surfaceContainerLight = Color(0xFFF5F3F1);

  /// Cards, NavigationBar surface -- dark mode (30% rule)
  static const Color surfaceContainerDark = Color(0xFF1E1E1E);

  // -- Text colors --

  /// Primary text color for light mode
  static const Color textPrimary = Color(0xFF1A1A1A);

  /// Primary text color for dark mode
  static const Color textPrimaryDark = Color(0xFFF0F0F0);

  /// Secondary text color (same in both modes)
  static const Color textSecondary = Color(0xFF9B9088);

  // -- Border colors --

  /// Card borders, dividers -- light mode
  static const Color surfaceBorderLight = Color(0xFFE5E2DF);

  /// Card borders, dividers -- dark mode
  static const Color surfaceBorderDark = Color(0xFF2C2C2C);

  // -- Semantic colors --

  /// Destructive action color -- light mode
  static const Color destructiveLight = Color(0xFFD32F2F);

  /// Destructive action color -- dark mode
  static const Color destructiveDark = Color(0xFFEF5350);

  /// Device online status badge -- light mode
  static const Color onlineBadge = Color(0xFF4CAF50);

  /// Device online status badge -- dark mode (higher luminance for contrast)
  static const Color onlineBadgeDark = Color(0xFF66BB6A);

  /// Device offline status badge -- light mode
  static const Color offlineBadge = Color(0xFF9E9E9E);

  /// Device offline status badge -- dark mode (lower luminance for subtlety)
  static const Color offlineBadgeDark = Color(0xFF757575);

  /// Builds the light-mode [ColorScheme] using the voxloop brand seed color.
  ///
  /// Uses [ColorScheme.fromSeed] as a base and overrides key surface and text
  /// slots to match the voxloop design system.
  static ColorScheme lightScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    );

    return base.copyWith(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFFFDBC9),
      onPrimaryContainer: const Color(0xFF3A1500),
      secondary: secondary,
      surface: surfaceLight,
      surfaceContainerLow: surfaceContainerLight,
      onSurface: textPrimary,
      error: destructiveLight,
      outline: surfaceBorderLight,
    );
  }

  /// Builds the dark-mode [ColorScheme] using the voxloop brand seed color.
  ///
  /// Uses [ColorScheme.fromSeed] as a base and overrides key surface and text
  /// slots to match the voxloop design system.
  static ColorScheme darkScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    );

    return base.copyWith(
      primary: primaryDark,
      onPrimary: const Color(0xFF3A1500),
      primaryContainer: const Color(0xFF5C3117),
      onPrimaryContainer: const Color(0xFFFFDBC9),
      secondary: secondary,
      surface: surfaceDark,
      surfaceContainerLow: surfaceContainerDark,
      onSurface: textPrimaryDark,
      error: destructiveDark,
      outline: surfaceBorderDark,
    );
  }
}
