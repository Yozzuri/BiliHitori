import 'dart:io';

import 'package:PiliPlus/utils/appearance.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Full-bleed page background that shows a user selected image.
///
/// It always paints an opaque base color, so pages can safely become
/// transparent and rely on this layer even when no custom image is set.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key, required this.image});

  /// The reactive image path holder (home / dynamics / video).
  final RxnString image;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final base = theme.scaffoldBackgroundColor;
      final path = image.value;
      if (path == null || path.isEmpty) {
        return ColoredBox(color: base);
      }
      final opacity = Appearance.instance.bgOpacity.value
          .clamp(0.0, 1.0)
          .toDouble();
      return Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: base),
          Opacity(
            opacity: opacity,
            child: Image.file(
              File(path),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          ColoredBox(color: scheme.surface.withValues(alpha: .15)),
        ],
      );
    });
  }
}
