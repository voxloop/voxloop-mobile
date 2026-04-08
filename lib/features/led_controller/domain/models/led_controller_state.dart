import 'package:flutter/painting.dart';

/// Immutable data class representing the state of an LED controller.
///
/// Holds HSV color values (hue, saturation, brightness), the currently
/// active effect, and the power state. Provides computed getters for
/// [hsvColor], [color], and [hexCode] derived from the HSV values.
///
/// Default state: white (#FFFFFF) at 100% brightness, no effect, power on.
class LedControllerState {
  const LedControllerState({
    this.hue = 0.0,
    this.saturation = 0.0,
    this.brightness = 1.0,
    this.activeEffect,
    this.isPowerOn = true,
  });

  /// Hue angle in degrees (0.0 - 360.0).
  final double hue;

  /// Color saturation (0.0 - 1.0). 0.0 = white/gray, 1.0 = fully saturated.
  final double saturation;

  /// Brightness / value (0.0 - 1.0). 0.0 = black, 1.0 = full brightness.
  final double brightness;

  /// Currently active effect name, or null if no effect is active.
  ///
  /// Known values: 'rainbow', 'pulse', 'colorCycle'.
  final String? activeEffect;

  /// Whether the LED strip is powered on.
  final bool isPowerOn;

  /// Current color as an [HSVColor] with full alpha.
  HSVColor get hsvColor => HSVColor.fromAHSV(1.0, hue, saturation, brightness);

  /// Current color as an RGB [Color] with brightness applied.
  Color get color => hsvColor.toColor();

  /// Hex code string in uppercase with '#' prefix (e.g. '#FF8800').
  String get hexCode {
    final c = color;
    final r = (c.r * 255.0).round().clamp(0, 255);
    final g = (c.g * 255.0).round().clamp(0, 255);
    final b = (c.b * 255.0).round().clamp(0, 255);
    return '#${r.toRadixString(16).padLeft(2, '0')}'
        '${g.toRadixString(16).padLeft(2, '0')}'
        '${b.toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();
  }

  /// Returns a copy of this state with the given fields replaced.
  ///
  /// The [activeEffect] parameter uses a `String? Function()?` wrapper so
  /// that null can be explicitly set:
  /// - `copyWith(activeEffect: () => null)` sets effect to null
  /// - Omitting `activeEffect` preserves the current value
  LedControllerState copyWith({
    double? hue,
    double? saturation,
    double? brightness,
    String? Function()? activeEffect,
    bool? isPowerOn,
  }) {
    return LedControllerState(
      hue: hue ?? this.hue,
      saturation: saturation ?? this.saturation,
      brightness: brightness ?? this.brightness,
      activeEffect: activeEffect != null ? activeEffect() : this.activeEffect,
      isPowerOn: isPowerOn ?? this.isPowerOn,
    );
  }
}
