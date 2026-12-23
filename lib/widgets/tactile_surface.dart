import 'package:flutter/material.dart';
import '../theme/wishy_theme.dart';

/// Overhead-lit tactile container matching Wishy's physical lighting model:
/// - Subtle top specular catchlight where overhead light strikes the upper rim
/// - Crisp solid underside 3D lip (`lipHeight`) right below the lower contour
/// - Soft downward ambient drop shadow cast below the component
class TactileSurface extends StatelessWidget {
  const TactileSurface({
    super.key,
    required this.child,
    this.borderRadius = WishyShapes.card,
    this.backgroundColor,
    this.gradient,
    this.borderColor,
    this.lipColor,
    this.lipHeight = 2.5,
    this.shadowColor,
    this.shadowBlur = 14,
    this.shadowOffsetY = 7,
    this.padding = const EdgeInsets.all(12),
    this.onTap,
  });

  final Widget child;
  final double borderRadius;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? borderColor;
  final Color? lipColor;
  final double lipHeight;
  final Color? shadowColor;
  final double shadowBlur;
  final double shadowOffsetY;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final radius = BorderRadius.circular(borderRadius);
    final effectiveLip = lipColor ?? t.cardLip;
    final effectiveShadow = shadowColor ?? t.cardDropShadow;

    final surface = Container(
      decoration: BoxDecoration(
        color: gradient == null ? (backgroundColor ?? t.cardBg) : null,
        gradient: gradient,
        borderRadius: radius,
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : Border.all(
                color: gradient == null ? t.cardBorder : Colors.transparent,
                width: 1,
              ),
        boxShadow: [
          if (lipHeight > 0)
            BoxShadow(
              color: effectiveLip,
              offset: Offset(0, lipHeight),
              blurRadius: 0,
              spreadRadius: 0,
            ),
          BoxShadow(
            color: effectiveShadow,
            offset: Offset(0, shadowOffsetY),
            blurRadius: shadowBlur,
            spreadRadius: -1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            // Overhead top specular catchlight
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 1.4,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: gradient != null
                        ? Colors.white.withValues(alpha: 0.32)
                        : t.topSpecular,
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );

    if (onTap == null) return surface;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: surface,
      ),
    );
  }
}
