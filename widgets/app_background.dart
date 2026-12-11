import 'package:flutter/material.dart';

/// App Background Wrapper with Organic Purple Fluid Waves matching target design.
class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({
    super.key,
    required this.child,
    this.isDarkHeader = true,
  });

  final Widget child;
  final bool isDarkHeader;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base Background Gradient
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDarkHeader
                    ? [
                        const Color(0xFF0F0638), // Deep Dark Purple Top
                        const Color(0xFF38148E), // Rich Violet
                        const Color(0xFF6B21A8), // Purple Glow
                        const Color(0xFFF5F3FF), // Soft Lavender Body
                        const Color(0xFFEBE5FF),
                      ]
                    : [
                        const Color(0xFFE2D1F9),
                        const Color(0xFFD4E2FE),
                        const Color(0xFFF5F3FF),
                      ],
                stops: isDarkHeader
                    ? const [0.0, 0.18, 0.32, 0.44, 1.0]
                    : const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),

        // Fluid Wave Overlay
        Positioned.fill(
          child: CustomPaint(
            size: Size.infinite,
            painter: HeaderWavePainter(isDarkHeader: isDarkHeader),
          ),
        ),

        // Page Contents - Guarantees full width & height
        Positioned.fill(
          child: child,
        ),
      ],
    );
  }
}

class HeaderWavePainter extends CustomPainter {
  HeaderWavePainter({required this.isDarkHeader});
  final bool isDarkHeader;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDarkHeader
            ? [const Color(0x33A78BFA), const Color(0x187C3AED)]
            : [const Color(0x44C4B5FD), const Color(0x118B5CF6)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.45));

    final path = Path();
    path.moveTo(0, size.height * 0.28);
    path.cubicTo(
      size.width * 0.35,
      size.height * 0.36,
      size.width * 0.65,
      size.height * 0.24,
      size.width,
      size.height * 0.32,
    );
    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
