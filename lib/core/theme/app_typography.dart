import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized typography tokens for voxloop.
///
/// Uses Space Grotesk for display/headline/title roles and Inter for
/// body/label roles, matching the voxloop.de brand identity.
class AppTypography {
  AppTypography._();

  /// Returns the voxloop [TextTheme] with Space Grotesk headings and Inter body.
  ///
  /// Sizes and weights follow the UI-SPEC typography table:
  /// - displayLarge: Space Grotesk 28px / 700 / 1.15
  /// - headlineMedium: Space Grotesk 20px / 600 / 1.2
  /// - bodyLarge: Inter 16px / 600 / 1.5
  /// - bodyMedium: Inter 16px / 400 / 1.5
  /// - bodySmall: Inter 14px / 400 / 1.4
  /// - labelLarge: Inter 14px / 600 / 1.4
  /// - labelMedium: Inter 12px / 600 / 1.4
  ///
  /// **Note:** Call [disableRuntimeFetching] in `main()` before `runApp()`
  /// to ensure fonts work offline. Fonts must be bundled as assets.
  static TextTheme textTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.spaceGrotesk(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.15,
      ),
      displayMedium: GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      displaySmall: GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      headlineLarge: GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      headlineSmall: GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      titleMedium: GoogleFonts.spaceGrotesk(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      titleSmall: GoogleFonts.spaceGrotesk(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
    );
  }

  /// Disables runtime font fetching for offline reliability.
  ///
  /// Must be called in `main()` before `runApp()`. When disabled,
  /// google_fonts will only use bundled font assets and fall back to
  /// the platform default if fonts are not available locally.
  static void disableRuntimeFetching() {
    GoogleFonts.config.allowRuntimeFetching = false;
  }
}
