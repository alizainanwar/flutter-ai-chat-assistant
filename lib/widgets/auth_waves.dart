import 'package:flutter/material.dart';

/// The background behind the login / sign up screens: white, with a
/// short orange wave at the top and a short blue wave at the bottom,
/// plus two soft colour blobs behind the glass card so the frost
/// has something to blur. Waves stay short on phones so the form
/// sits on white, not on the colour.
class AuthWaves extends StatelessWidget {
  const AuthWaves({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isNarrow = size.width < 600;
    final topHeight = isNarrow ? size.height * 0.18 : size.height * 0.28;
    final bottomHeight =
        isNarrow ? size.height * 0.14 : size.height * 0.22;
    return Stack(
      children: [
        Container(color: Colors.white),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topHeight,
          child: ClipPath(
            clipper: _TopWaveClipper(),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF8A00), Color(0xFFFF3D00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: bottomHeight,
          child: ClipPath(
            clipper: _BottomWaveClipper(),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2196F3), Color(0xFF00BCD4)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        ),
        // Soft orange glow, top right, behind the glass card.
        Positioned(
          top: size.height * 0.12,
          right: -40,
          child: _GlowBlob(
            size: 220,
            color: const Color(0xFFFF8A00),
          ),
        ),
        // Soft blue glow, bottom left, behind the glass card.
        Positioned(
          bottom: size.height * 0.14,
          left: -50,
          child: _GlowBlob(
            size: 240,
            color: const Color(0xFF2196F3),
          ),
        ),
        child,
      ],
    );
  }
}

/// A soft round glow: colour in the middle fading to transparent.
class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.30),
            color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 1.0],
        ),
      ),
    );
  }
}

/// Top wave: fills the top, bottom edge sags gently in the middle.
class _TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height * 0.72);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 1.0,
      size.width,
      size.height * 0.60,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Bottom wave: fills the bottom, top edge rises gently in the middle.
class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, size.height * 0.38);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.02,
      size.width,
      size.height * 0.34,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
