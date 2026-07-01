import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final Color color;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final BorderSide? border;
  final List<BoxShadow>? shadow;
  final Gradient? gradient;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 15.0,
    this.opacity = 0.1,
    this.color = Colors.white,
    this.borderRadius = 24.0,
    this.padding = const EdgeInsets.all(20.0),
    this.border,
    this.shadow,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final defaultShadow = [
      BoxShadow(
        color: isDark
            ? Colors.black.withOpacity(0.3)
            : const Color(0xFF9E9E9E).withOpacity(0.08),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ];

    final defaultBorder = BorderSide(
      color: (isDark ? Colors.white : Colors.black).withOpacity(
        isDark ? 0.05 : 0.04,
      ),
      width: 1.5,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: shadow ?? defaultShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: gradient != null
                  ? null
                  : (color.withOpacity(isDark ? opacity * 0.5 : opacity)),
              gradient: gradient,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.fromBorderSide(border ?? defaultBorder),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
