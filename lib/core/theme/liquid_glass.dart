import 'dart:ui';
import 'package:flutter/material.dart';
import 'app_colors.dart';

export 'liquid_glass_states.dart';

/// Liquid Glass UI Component Toolkit
/// Provides glassmorphism effects, specular borders, and translucent layering
/// compliant with the SRS UI specification.
class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? surfaceColor;
  final Color? borderColor;
  final double borderWidth;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadows;
  final Gradient? gradient;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.blur = 16.0,
    this.borderRadius = 14.0,
    this.padding,
    this.margin,
    this.surfaceColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.width,
    this.height,
    this.onTap,
    this.shadows,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final defaultSurfaceColor = isDark
        ? AppColors.darkGlassSurface
        : AppColors.lightGlassSurface;

    final defaultBorderColor = isDark
        ? AppColors.darkGlassBorderHighlight
        : AppColors.lightGlassBorderHighlight;

    Widget container = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding ?? const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: surfaceColor ?? defaultSurfaceColor,
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: gradient,
            border: Border.all(
              color: borderColor ?? defaultBorderColor,
              width: borderWidth,
            ),
            boxShadow: shadows ??
                [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withAlpha(50)
                        : const Color(0xFF64748B).withAlpha(20),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
          ),
          child: child,
        ),
      ),
    );

    if (margin != null) {
      container = Padding(padding: margin!, child: container);
    }

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: container,
      );
    }

    return container;
  }
}

/// A specialized glassmorphic card with a subtle top specular highlight and smooth hover scale.
class LiquidGlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? accentColor;
  final Color? surfaceColor;
  final double borderRadius;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.accentColor,
    this.surfaceColor,
    this.borderRadius = 14.0,
  });

  @override
  State<LiquidGlassCard> createState() => _LiquidGlassCardState();
}

class _LiquidGlassCardState extends State<LiquidGlassCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.015 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: LiquidGlassContainer(
          borderRadius: widget.borderRadius,
          padding: widget.padding ?? const EdgeInsets.all(14.0),
          margin: widget.margin,
          surfaceColor: widget.surfaceColor,
          onTap: widget.onTap,
          gradient: widget.surfaceColor != null
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          (widget.accentColor ?? Colors.white).withAlpha(_isHovered ? 30 : 20),
                          AppColors.darkGlassSurface,
                        ]
                      : [
                          (widget.accentColor ?? Colors.white).withAlpha(_isHovered ? 70 : 50),
                          AppColors.lightGlassSurface,
                        ],
                ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Liquid Glass Badge for Status and Roles
class LiquidGlassBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const LiquidGlassBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withAlpha(60),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
