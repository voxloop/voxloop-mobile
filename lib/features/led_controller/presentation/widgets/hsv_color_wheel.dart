import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/led_controller_provider.dart';

/// CustomPainter that draws a circular HSV hue/saturation plane.
///
/// Renders two layered gradients:
/// 1. A [SweepGradient] for the hue spectrum (red -> yellow -> green ->
///    cyan -> blue -> magenta -> red).
/// 2. A [RadialGradient] overlay from opaque white (center) to transparent
///    white (edge) for the saturation axis.
///
/// The painter is static (the gradient never changes), so [shouldRepaint]
/// always returns `false`.
class HsvWheelPainter extends CustomPainter {
  const HsvWheelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    // Hue layer: sweep gradient around the circle.
    // 7 colors with the last matching the first to close the loop
    // (prevents SweepGradient seam pitfall).
    final hueColors = [
      const Color.fromARGB(255, 255, 0, 0), // 0 red
      const Color.fromARGB(255, 255, 255, 0), // 60 yellow
      const Color.fromARGB(255, 0, 255, 0), // 120 green
      const Color.fromARGB(255, 0, 255, 255), // 180 cyan
      const Color.fromARGB(255, 0, 0, 255), // 240 blue
      const Color.fromARGB(255, 255, 0, 255), // 300 magenta
      const Color.fromARGB(255, 255, 0, 0), // 360 red (closes the loop)
    ];

    final sweepShader = SweepGradient(colors: hueColors)
        .createShader(Rect.fromCircle(center: center, radius: radius));

    final huePaint = Paint()
      ..shader = sweepShader
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, huePaint);

    // Saturation layer: radial gradient from white center to transparent edge.
    final saturationShader = RadialGradient(
      colors: [
        Colors.white,
        Colors.white.withValues(alpha: 0),
      ],
    ).createShader(Rect.fromCircle(center: center, radius: radius));

    final saturationPaint = Paint()
      ..shader = saturationShader
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, saturationPaint);
  }

  @override
  bool shouldRepaint(covariant HsvWheelPainter oldDelegate) => false;
}

/// Interactive HSV color wheel widget.
///
/// Renders a circular hue/saturation plane using [HsvWheelPainter] and
/// converts touch positions to HSV values via polar coordinate math.
/// A white circle indicator follows the current hue/saturation position.
///
/// Touch interaction updates the [ledControllerProvider] via
/// [LedControllerNotifier.setHueSaturation] on every pan/tap event
/// (no debounce per CONTEXT.md locked decision).
///
/// When [enabled] is `false` (power off), the widget is dimmed to 50%
/// opacity and touch interaction is disabled via [IgnorePointer].
class HsvColorWheel extends ConsumerStatefulWidget {
  const HsvColorWheel({super.key, required this.enabled});

  /// Controls interaction. When `false`, the wheel is dimmed and
  /// touch events are ignored.
  final bool enabled;

  @override
  ConsumerState<HsvColorWheel> createState() => _HsvColorWheelState();
}

class _HsvColorWheelState extends ConsumerState<HsvColorWheel> {
  static const double _wheelSize = 240.0;
  static const double _wheelRadius = _wheelSize / 2;
  static const double _indicatorSize = 12.0;

  /// Converts a touch position to HSV hue and saturation, then updates
  /// the provider.
  void _handleTouch(Offset localPosition) {
    final center = const Offset(_wheelRadius, _wheelRadius);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;

    // Hue from angle (atan2 returns -pi to pi, convert to 0-360).
    double hue = (math.atan2(dy, dx) * 180 / math.pi) % 360;
    if (hue < 0) hue += 360;

    // Saturation from distance (clamped to 0-1).
    final distance = math.sqrt(dx * dx + dy * dy);
    final saturation = (distance / _wheelRadius).clamp(0.0, 1.0);

    ref.read(ledControllerProvider.notifier).setHueSaturation(hue, saturation);
  }

  /// Converts HSV hue and saturation back to a position on the wheel
  /// for the indicator circle.
  Offset _indicatorPosition(double hue, double saturation) {
    final angle = hue * math.pi / 180;
    final distance = saturation * _wheelRadius;
    return Offset(
      _wheelRadius + distance * math.cos(angle),
      _wheelRadius + distance * math.sin(angle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ledControllerProvider);
    final indicatorPos = _indicatorPosition(state.hue, state.saturation);

    final wheel = SizedBox(
      width: _wheelSize,
      height: _wheelSize,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (details) => _handleTouch(details.localPosition),
        onPanUpdate: (details) => _handleTouch(details.localPosition),
        onTapDown: (details) => _handleTouch(details.localPosition),
        child: Stack(
          children: [
            CustomPaint(
              painter: const HsvWheelPainter(),
              size: const Size(_wheelSize, _wheelSize),
            ),
            // Indicator circle at current hue/saturation position.
            Positioned(
              left: indicatorPos.dx - _indicatorSize / 2,
              top: indicatorPos.dy - _indicatorSize / 2,
              child: Container(
                width: _indicatorSize,
                height: _indicatorSize,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x44000000),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // Wrap in Semantics for accessibility.
    final semanticWheel = Semantics(
      label: 'Farbrad. Aktuelle Farbe: ${state.hexCode}. '
          'Berühren und ziehen um Farbe zu ändern.',
      child: widget.enabled
          ? wheel
          : IgnorePointer(
              child: Opacity(
                opacity: 0.5,
                child: wheel,
              ),
            ),
    );

    return semanticWheel;
  }
}
