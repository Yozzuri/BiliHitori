import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/utils/appearance.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Paints the single global background image (base surface → image → scrim) as
/// an **opaque** layer, so it can sit behind a page's content and also stop the
/// previous route showing through during a transition animation.
///
/// Implemented with [Container] + [DecorationBox] (no [Stack] with forced
/// expand) so it is safe to use in any constraint context.
class GlobalPageBackground extends StatelessWidget {
  const GlobalPageBackground({
    super.key,
    required this.child,
    this.fit = BoxFit.cover,
  });

  final Widget child;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final appearance = Appearance.instance;
      final path = appearance.bgGlobal.value;
      if (!appearance.globalBackgroundActive ||
          path == null ||
          path.isEmpty) {
        return child;
      }
      final base = ThemeUtils.theme.colorScheme.surface;
      final opacity = appearance.bgOpacity.value.clamp(0.0, 1.0).toDouble();
      final scrim = appearance.bgScrim.value.clamp(0.0, 1.0).toDouble();
      final file = File(path);
      final hasImage = file.existsSync();
      return Container(
        decoration: BoxDecoration(
          color: base,
          image: hasImage
              ? DecorationImage(
                  image: FileImage(file),
                  fit: fit,
                  opacity: opacity,
                )
              : null,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: scrim),
          ),
          child: child,
        ),
      );
    });
  }
}

/// Root-level background behind the whole Navigator.
class GlobalBackground extends StatelessWidget {
  const GlobalBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GlobalPageBackground(child: child);
}

/// Global overlay mask used by FlutterSmartDialog: blurs whatever is behind a
/// dialog / bottom sheet / menu, with an adjustable strength.
class OverlayMask extends StatelessWidget {
  const OverlayMask({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final blur = Appearance.instance.overlayBlur.value
          .clamp(0.0, 40.0)
          .toDouble();
      final scrim = Container(
        color: Colors.black.withValues(alpha: .30),
      );
      if (blur <= 0) return scrim;
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: scrim,
      );
    });
  }
}
