import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/utils/appearance.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// A translucent, blurred surface used for the "liquid glass" style.
///
/// When liquid glass is disabled this falls back to a plain [ColoredBox] with
/// [fallbackColor] (or the [child] itself when no fallback color is given), so
/// existing layouts keep their original look.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.blur = 18,
    this.tint,
    this.fallbackColor,
    this.border = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double blur;
  final Color? tint;
  final Color? fallbackColor;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!Appearance.instance.liquidGlass.value) {
        if (fallbackColor == null) return child;
        return ColoredBox(color: fallbackColor!, child: child);
      }
      final scheme = Theme.of(context).colorScheme;
      return ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tint ?? scheme.surface.withValues(alpha: .55),
              border: border
                  ? Border.all(
                      color: scheme.outlineVariant.withValues(alpha: .45),
                      width: .5,
                    )
                  : null,
            ),
            child: child,
          ),
        ),
      );
    });
  }
}
