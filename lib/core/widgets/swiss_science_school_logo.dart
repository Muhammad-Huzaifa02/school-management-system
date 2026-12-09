import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Official Swiss Science School & College Crest Emblem Logo.
/// Renders the vector shield crest, laurel wreaths, banner ribbon, and star.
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
    final logoWidget = SizedBox(
      width: size,
      height: size * 1.15,
      child: CustomPaint(
        painter: _SwissSchoolLogoPainter(
          navyBlue: primaryColor ?? const Color(0xFF2E2B88),
          maroonRed: const Color(0xFF8B1E2E),
          goldYellow: const Color(0xFFD97706),
        ),
      ),
    );

    if (!showText) return logoWidget;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        logoWidget,
        const SizedBox(height: 6),
        Text(
          'SWISS SCIENCE SCHOOL',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: math.max(10.0, size * 0.15),
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: primaryColor ?? const Color(0xFF2E2B88),
          ),
        ),
        Text(
          '& COLLEGE',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: math.max(8.0, size * 0.11),
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            color: const Color(0xFF8B1E2E),
          ),
        ),
      ],
    );
  }
}

class _SwissSchoolLogoPainter extends CustomPainter {
  final Color navyBlue;
  final Color maroonRed;
  final Color goldYellow;

  _SwissSchoolLogoPainter({
    required this.navyBlue,
    required this.maroonRed,
    required this.goldYellow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Center area for shield
    final cx = w * 0.5;

    // 1. Draw Left and Right Outer Laurel Wreaths
    final leafPaint = Paint()
      ..color = navyBlue
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 11; i++) {
      final t = i / 10.0;
      final ly = h * 0.15 + t * (h * 0.55);

      // Left Wreath Leaf
      final lx = w * 0.12 - math.sin(t * math.pi) * (w * 0.06);
      canvas.save();
      canvas.translate(lx, ly);
      canvas.rotate(-0.4 + t * 0.8);
      final leftLeaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-w * 0.04, -h * 0.015, -w * 0.06, 0)
        ..quadraticBezierTo(-w * 0.04, h * 0.015, 0, 0);
      canvas.drawPath(leftLeaf, leafPaint);
      canvas.restore();

      // Right Wreath Leaf
      final rx = w * 0.88 + math.sin(t * math.pi) * (w * 0.06);
      canvas.save();
      canvas.translate(rx, ly);
      canvas.rotate(0.4 - t * 0.8);
      final rightLeaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(w * 0.04, -h * 0.015, w * 0.06, 0)
        ..quadraticBezierTo(w * 0.04, h * 0.015, 0, 0);
      canvas.drawPath(rightLeaf, leafPaint);
      canvas.restore();
    }

    // 2. Double-Line Shield Background & Border
    final outerShieldPath = Path()
      ..moveTo(cx, h * 0.08)
      ..cubicTo(w * 0.32, h * 0.05, w * 0.18, h * 0.15, w * 0.18, h * 0.22)
      ..cubicTo(w * 0.18, h * 0.62, w * 0.22, h * 0.78, cx, h * 0.94)
      ..cubicTo(w * 0.78, h * 0.78, w * 0.82, h * 0.62, w * 0.82, h * 0.22)
      ..cubicTo(w * 0.82, h * 0.15, w * 0.68, h * 0.05, cx, h * 0.08)
      ..close();

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(outerShieldPath, fillPaint);

    final strokePaint = Paint()
      ..color = navyBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, w * 0.025);
    canvas.drawPath(outerShieldPath, strokePaint);

    // Inner Accent Shield Line
    final innerShieldPath = Path()
      ..moveTo(cx, h * 0.10)
      ..cubicTo(w * 0.34, h * 0.07, w * 0.21, h * 0.16, w * 0.21, h * 0.23)
      ..cubicTo(w * 0.21, h * 0.60, w * 0.25, h * 0.75, cx, h * 0.91)
      ..cubicTo(w * 0.75, h * 0.75, w * 0.79, h * 0.60, w * 0.79, h * 0.23)
      ..cubicTo(w * 0.79, h * 0.16, w * 0.66, h * 0.07, cx, h * 0.10)
      ..close();

    final innerStroke = Paint()
      ..color = navyBlue.withAlpha(150)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, w * 0.012);
    canvas.drawPath(innerShieldPath, innerStroke);

    // 3. Top Maroon Sun Circle
    final sunPaint = Paint()
      ..color = maroonRed
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, h * 0.21), w * 0.065, sunPaint);

    // 4. Central Rising Hands / Wings Motif
    final handsPath = Path();
    handsPath.moveTo(cx, h * 0.48);
    // Left Hand Cupped Wing
    handsPath.cubicTo(w * 0.35, h * 0.42, w * 0.28, h * 0.30, w * 0.36, h * 0.25);
    handsPath.cubicTo(w * 0.40, h * 0.32, w * 0.45, h * 0.42, cx, h * 0.48);
    // Right Hand Cupped Wing
    handsPath.cubicTo(w * 0.55, h * 0.42, w * 0.60, h * 0.32, w * 0.64, h * 0.25);
    handsPath.cubicTo(w * 0.72, h * 0.30, w * 0.65, h * 0.42, cx, h * 0.48);
    handsPath.close();

    final handsPaint = Paint()
      ..color = navyBlue
      ..style = PaintingStyle.fill;
    canvas.drawPath(handsPath, handsPaint);

    // Central Maroon Flame / Figure Core
    final figurePath = Path();
    figurePath.moveTo(cx, h * 0.27);
    figurePath.cubicTo(w * 0.44, h * 0.32, w * 0.42, h * 0.40, cx, h * 0.46);
    figurePath.cubicTo(w * 0.58, h * 0.40, w * 0.56, h * 0.32, cx, h * 0.27);
    figurePath.close();

    canvas.drawPath(figurePath, sunPaint);

    // 5. Curved Banner Ribbon Across Lower Shield
    final bannerRibbon = Path();
    bannerRibbon.moveTo(w * 0.10, h * 0.60);
    bannerRibbon.quadraticBezierTo(cx, h * 0.53, w * 0.90, h * 0.60);
    bannerRibbon.lineTo(w * 0.86, h * 0.73);
    bannerRibbon.quadraticBezierTo(cx, h * 0.66, w * 0.14, h * 0.73);
    bannerRibbon.close();

    final ribbonPaint = Paint()
      ..color = maroonRed
      ..style = PaintingStyle.fill;
    canvas.drawPath(bannerRibbon, ribbonPaint);

    // Banner Left Tail
    final leftTail = Path()
      ..moveTo(w * 0.12, h * 0.68)
      ..lineTo(w * 0.04, h * 0.67)
      ..lineTo(w * 0.07, h * 0.72)
      ..lineTo(w * 0.04, h * 0.77)
      ..lineTo(w * 0.13, h * 0.73)
      ..close();
    canvas.drawPath(leftTail, ribbonPaint);

    // Banner Right Tail
    final rightTail = Path()
      ..moveTo(w * 0.88, h * 0.68)
      ..lineTo(w * 0.96, h * 0.67)
      ..lineTo(w * 0.93, h * 0.72)
      ..lineTo(w * 0.96, h * 0.77)
      ..lineTo(w * 0.87, h * 0.73)
      ..close();
    canvas.drawPath(rightTail, ribbonPaint);

    // Banner Border Outline
    final bannerStroke = Paint()
      ..color = goldYellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, w * 0.012);
    canvas.drawPath(bannerRibbon, bannerStroke);

    // 6. Text inside Banner: "SWISS SCIENCE SCHOOL"
    if (w >= 36) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: 'SWISS SCIENCE SCHOOL',
          style: TextStyle(
            color: Colors.white,
            fontSize: math.max(6.0, w * 0.055),
            fontWeight: FontWeight.w900,
            letterSpacing: 0.2,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(cx - textPainter.width / 2, h * 0.62),
      );
    }

    // 7. Lower Section Text "&" and "COLLEGE"
    if (w >= 36) {
      // "&" text in Gold/Yellow
      final ampersandPainter = TextPainter(
        text: TextSpan(
          text: '&',
          style: TextStyle(
            color: goldYellow,
            fontSize: math.max(6.0, w * 0.06),
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      ampersandPainter.layout();
      ampersandPainter.paint(
        canvas,
        Offset(cx - ampersandPainter.width / 2, h * 0.73),
      );

      // "COLLEGE" text in Navy Blue
      final collegePainter = TextPainter(
        text: TextSpan(
          text: 'COLLEGE',
          style: TextStyle(
            color: navyBlue,
            fontSize: math.max(6.5, w * 0.075),
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      collegePainter.layout();
      collegePainter.paint(
        canvas,
        Offset(cx - collegePainter.width / 2, h * 0.79),
      );
    }

    // 8. Bottom 5-Point Star
    final starPath = _createStarPath(cx, h * 0.88, w * 0.028, w * 0.012);
    final starPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final starStroke = Paint()
      ..color = navyBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.5, w * 0.006);

    canvas.drawPath(starPath, starPaint);
    canvas.drawPath(starPath, starStroke);
  }

  Path _createStarPath(double cx, double cy, double outerRadius, double innerRadius) {
    final path = Path();
    const points = 5;
    const angleStep = math.pi / points;

    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = i * angleStep - math.pi / 2;
      final x = cx + radius * math.cos(angle);
      final y = cy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
