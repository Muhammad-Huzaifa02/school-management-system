import 'package:flutter/material.dart';

/// Swiss Science School & College official emblem logo widget.
/// Renders a vector-rendered shield crest badge or asset image.
class SwissScienceSchoolLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? primaryColor;

  const SwissScienceSchoolLogo({
    super.key,
    this.size = 48.0,
    this.showText = false,
    this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size * 1.1,
          child: CustomPaint(
            painter: _SwissSchoolLogoPainter(
              brandBlue: primaryColor ?? const Color(0xFF1E3A8A),
              maroonRed: const Color(0xFF8B1E2E),
              goldAccent: const Color(0xFFD97706),
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 6),
          Text(
            'SWISS SCIENCE SCHOOL',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: size * 0.16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: primaryColor ?? const Color(0xFF1E3A8A),
            ),
          ),
          Text(
            '& COLLEGE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: size * 0.12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: const Color(0xFF8B1E2E),
            ),
          ),
        ],
      ],
    );
  }
}

class _SwissSchoolLogoPainter extends CustomPainter {
  final Color brandBlue;
  final Color maroonRed;
  final Color goldAccent;

  _SwissSchoolLogoPainter({
    required this.brandBlue,
    required this.maroonRed,
    required this.goldAccent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Draw Outer Shield Outline
    final shieldPath = Path();
    shieldPath.moveTo(w * 0.1, h * 0.15);
    shieldPath.quadraticBezierTo(w * 0.5, h * 0.05, w * 0.9, h * 0.15);
    shieldPath.quadraticBezierTo(w * 0.92, h * 0.65, w * 0.5, h * 0.95);
    shieldPath.quadraticBezierTo(w * 0.08, h * 0.65, w * 0.1, h * 0.15);
    shieldPath.close();

    final shieldStroke = Paint()
      ..color = brandBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04;

    final shieldFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawPath(shieldPath, shieldFill);
    canvas.drawPath(shieldPath, shieldStroke);

    // 2. Inner Emblem Sun Circle
    final sunPaint = Paint()
      ..color = maroonRed
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.25), w * 0.09, sunPaint);

    // 3. Central Rising Wings / Hands Motif
    final wingPath = Path();
    wingPath.moveTo(w * 0.5, h * 0.55);
    wingPath.cubicTo(w * 0.3, h * 0.45, w * 0.25, h * 0.32, w * 0.38, h * 0.28);
    wingPath.cubicTo(w * 0.42, h * 0.38, w * 0.48, h * 0.48, w * 0.5, h * 0.55);
    wingPath.cubicTo(w * 0.52, h * 0.48, w * 0.58, h * 0.38, w * 0.62, h * 0.28);
    wingPath.cubicTo(w * 0.75, h * 0.32, w * 0.7, h * 0.45, w * 0.5, h * 0.55);
    wingPath.close();

    final wingPaint = Paint()
      ..color = brandBlue
      ..style = PaintingStyle.fill;
    canvas.drawPath(wingPath, wingPaint);

    // Central Figure Core
    final figurePath = Path();
    figurePath.moveTo(w * 0.5, h * 0.32);
    figurePath.cubicTo(w * 0.44, h * 0.38, w * 0.42, h * 0.46, w * 0.5, h * 0.52);
    figurePath.cubicTo(w * 0.58, h * 0.46, w * 0.56, h * 0.38, w * 0.5, h * 0.32);
    figurePath.close();

    final figurePaint = Paint()
      ..color = maroonRed
      ..style = PaintingStyle.fill;
    canvas.drawPath(figurePath, figurePaint);

    // 4. Curved Ribbon Banner for Text
    final bannerPath = Path();
    bannerPath.moveTo(w * 0.05, h * 0.62);
    bannerPath.quadraticBezierTo(w * 0.5, h * 0.56, w * 0.95, h * 0.62);
    bannerPath.lineTo(w * 0.9, h * 0.78);
    bannerPath.quadraticBezierTo(w * 0.5, h * 0.72, w * 0.1, h * 0.78);
    bannerPath.close();

    final bannerPaint = Paint()
      ..color = maroonRed
      ..style = PaintingStyle.fill;
    canvas.drawPath(bannerPath, bannerPaint);

    // Ribbon Border Gold Line
    final goldStroke = Paint()
      ..color = goldAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.015;
    canvas.drawPath(bannerPath, goldStroke);

    // 5. Bottom Star Emblem
    final starPaint = Paint()
      ..color = brandBlue
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.86), w * 0.04, starPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
