import 'package:flutter/material.dart';

/// A pulsating radar animation with 3 concentric expanding circles
/// and a centered bluetooth_searching icon.
///
/// Each circle scales from 0 to 1 while fading from 0.3 to 0.0 opacity,
/// staggered by 0.3 of the 2000ms animation cycle. Wrapped in
/// [RepaintBoundary] for performance isolation and [Semantics] for
/// screen reader accessibility.
///
/// Respects [MediaQuery.disableAnimations]: when true, shows static
/// circles without animation.
class ScanAnimation extends StatefulWidget {
  const ScanAnimation({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<ScanAnimation> createState() => _ScanAnimationState();
}

class _ScanAnimationState extends State<ScanAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant ScanAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _syncAnimationState();
    }
  }

  void _syncAnimationState() {
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations || !widget.isActive) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return Semantics(
      label: widget.isActive
          ? 'Suche nach Geräten läuft'
          : 'Suche nach Geräten pausiert',
      child: RepaintBoundary(
        child: SizedBox(
          width: 120,
          height: 120,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (disableAnimations) ...[
                // Static circles when animations are disabled
                _buildStaticCircle(colorScheme.primary, 0.10),
                _buildStaticCircle(colorScheme.primary, 0.15, scale: 0.7),
                _buildStaticCircle(colorScheme.primary, 0.20, scale: 0.4),
              ] else ...[
                // Animated circles
                _buildAnimatedCircle(
                  colorScheme.primary,
                  const Interval(0.0, 1.0, curve: Curves.easeOut),
                ),
                _buildAnimatedCircle(
                  colorScheme.primary,
                  const Interval(0.3, 1.0, curve: Curves.easeOut),
                ),
                _buildAnimatedCircle(
                  colorScheme.primary,
                  const Interval(0.6, 1.0, curve: Curves.easeOut),
                ),
              ],
              Icon(
                Icons.bluetooth_searching,
                size: 32,
                color: colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedCircle(Color color, Interval interval) {
    final scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: interval,
    );

    return AnimatedBuilder(
      animation: scaleAnimation,
      builder: (context, child) {
        final value = scaleAnimation.value;
        final opacity = 0.3 * (1.0 - value);
        return Transform.scale(
          scale: value,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: opacity),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStaticCircle(Color color, double opacity, {double scale = 1.0}) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: opacity),
        ),
      ),
    );
  }
}
