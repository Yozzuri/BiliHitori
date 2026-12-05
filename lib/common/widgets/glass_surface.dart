import 'package:PiliPlus/utils/appearance.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show
        GlassContainer,
        GlassQuality,
        LiquidGlassSettings,
        LiquidRoundedSuperellipse;
import 'package:material_ui/material_ui.dart';

GlassQuality _glassQualityOf(GlassQualityLevel level) => switch (level) {
  GlassQualityLevel.minimal => GlassQuality.minimal,
  GlassQualityLevel.standard => GlassQuality.standard,
  GlassQualityLevel.premium => GlassQuality.premium,
};

/// Current glass rendering quality (premium by default), for call sites that
/// build a [GlassContainer] directly.
GlassQuality currentGlassQuality() =>
    _glassQualityOf(Appearance.instance.qualityLevel);

/// The single visual style used whenever liquid glass is enabled: Apple's
/// "clear" material. The low / standard / premium setting only changes the
/// rendering precision, never the look.
LiquidGlassSettings glassStyle(BuildContext context) =>
    LiquidGlassSettings.clear(context);

/// A real "liquid glass" surface backed by the community
/// `liquid_glass_widgets` package (Apple iOS 26/27 style: refraction, frost,
/// rim highlight and tint), instead of a plain backdrop blur.
///
/// When liquid glass is disabled this falls back to a plain [ColoredBox] with
/// [fallbackColor] (or the [child] itself when no fallback color is given), so
/// existing layouts keep their original look.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 22,
    this.tint,
    this.fallbackColor,
  });

  final Widget child;
  final double radius;
  final Color? tint;
  final Color? fallbackColor;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final glass = Appearance.instance.liquidGlass.value;
      if (!glass) {
        if (fallbackColor == null) return child;
        return ColoredBox(color: fallbackColor!, child: child);
      }
      final quality = _glassQualityOf(Appearance.instance.qualityLevel);
      return GlassContainer(
        shape: LiquidRoundedSuperellipse(borderRadius: radius),
        useOwnLayer: true,
        quality: quality,
        settings: glassStyle(context),
        color: tint,
        clipBehavior: Clip.antiAlias,
        child: child,
      );
    });
  }
}

/// Wraps [child] in a detached, floating liquid-glass pill when enabled.
///
/// When disabled it returns [child] unchanged (or a [ColoredBox] with
/// [fallbackColor]), so the original layout is preserved.
Widget glassFloating(
  Widget child, {
  double radius = 22,
  double horizontal = 10,
  double vertical = 0,
  Color? fallbackColor,
}) {
  return Obx(() {
    final glass = Appearance.instance.liquidGlass.value;
    final quality = _glassQualityOf(Appearance.instance.qualityLevel);
    if (!glass) {
      return fallbackColor == null
          ? child
          : ColoredBox(color: fallbackColor, child: child);
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
      child: Builder(
        builder: (context) => GlassContainer(
          shape: LiquidRoundedSuperellipse(borderRadius: radius),
          useOwnLayer: true,
          quality: quality,
          settings: glassStyle(context),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  });
}
