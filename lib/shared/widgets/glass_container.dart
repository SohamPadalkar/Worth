import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = AppSpacing.radiusXl,
    this.blur = AppSpacing.glassBlur,
    this.tint,
    this.glowColor,
    this.opacity = 0.55,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blur;
  final Color? tint;
  final Color? glowColor;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final surface = tint ?? (isDark ? const Color(0xFF1C1C21) : Colors.white);

    final borderColor = isDark ? Colors.white : Colors.black;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          // Top-lit specular border
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                borderColor.withValues(alpha: 0.12),
                borderColor.withValues(alpha: 0.02),
                borderColor.withValues(alpha: 0.05),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius - 1),
                color: surface.withValues(alpha: opacity),
                gradient: glowColor == null
                    ? null
                    : RadialGradient(
                        center: Alignment.topLeft,
                        radius: 1.5,
                        colors: [
                          glowColor!.withValues(alpha: 0.18),
                          surface.withValues(alpha: 0.1),
                        ],
                      ),
              ),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
