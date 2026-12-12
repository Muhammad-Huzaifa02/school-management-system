import 'package:flutter/material.dart';

/// Official Swiss Science School & College Crest Emblem Logo.
/// Uses the official logo image from assets/logo.jpeg.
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
    final logoWidget = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: Image.asset(
        'assets/logo.jpeg',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.school_rounded,
            size: size,
            color: primaryColor ?? const Color(0xFF2E2B88),
          );
        },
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
            fontSize: (size * 0.22).clamp(10.0, 16.0),
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: primaryColor ?? const Color(0xFF2E2B88),
          ),
        ),
        Text(
          '& COLLEGE',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: (size * 0.16).clamp(8.0, 13.0),
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            color: const Color(0xFF8B1E2E),
          ),
        ),
      ],
    );
  }
}
