import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated aurora background: three coloured glows slowly drift
/// over a deep dark gradient. Pure code — no image asset needed.
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0B0620),
                Color(0xFF1E1B4B),
                Color(0xFF2E1065),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final size = MediaQuery.of(context).size;
            final t = _controller.value * 2 * math.pi;
            return Stack(
              children: [
                _blob(
                  size.width * 0.75 + 60 * math.sin(t * 0.9),
                  size.height * 0.12 + 40 * math.cos(t * 0.7),
                  380,
                  const Color(0xFF7C3AED),
                ),
                _blob(
                  size.width * 0.1 + 50 * math.cos(t * 0.6 + 2),
                  size.height * 0.55 + 60 * math.sin(t * 0.8 + 2),
                  340,
                  const Color(0xFFDB2777),
                ),
                _blob(
                  size.width * 0.55 + 70 * math.sin(t * 0.5 + 4),
                  size.height * 0.75 + 40 * math.cos(t * 0.9 + 4),
                  320,
                  const Color(0xFF0891B2),
                ),
              ],
            );
          },
        ),
        widget.child,
      ],
    );
  }

  static Widget _blob(double left, double top, double size, Color color) {
    return Positioned(
      left: left - size / 2,
      top: top - size / 2,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.45),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
