/// Centralized spacing and border radius tokens for voxloop.
///
/// All values follow a 4px base grid. Widgets must use these tokens
/// instead of hardcoded numeric values for consistent spacing.
class AppSpacing {
  AppSpacing._();

  // -- Spacing scale (multiples of 4) --

  /// 4px -- Icon gaps, inline padding between icon and label
  static const double xs = 4.0;

  /// 8px -- Compact element spacing, list item internal padding
  static const double sm = 8.0;

  /// 16px -- Default element spacing, card content padding
  static const double md = 16.0;

  /// 24px -- Section padding, space between card groups
  static const double lg = 24.0;

  /// 32px -- Layout gaps between major sections
  static const double xl = 32.0;

  /// 48px -- Major section breaks, screen top/bottom safe area padding
  static const double xxl = 48.0;

  /// 64px -- Page-level spacing (reserved, not used in Phase 1)
  static const double xxxl = 64.0;

  // -- Border radius tokens --

  /// 8px -- Chips, small interactive elements
  static const double radiusSm = 8.0;

  /// 12px -- Cards, input fields, bottom sheet corners
  static const double radiusMd = 12.0;

  /// 16px -- Modal dialogs, large cards
  static const double radiusLg = 16.0;

  /// 24px -- Bottom navigation bar indicator, pill shapes
  static const double radiusXl = 24.0;
}
