import 'dart:io';

import 'package:PiliPlus/utils/appearance.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Paints the single, absolutely-global background image once, behind the
/// whole Navigator, so every page shows the same picture. Pages themselves are
/// made transparent (theme / SimpleScaffold / MainApp) to let it through.
///
/// When there is no background, or the pure-black theme is active, this is a
/// no-op and returns [child] unchanged.
class GlobalBackground extends StatelessWidget {
  const GlobalBackground({super.key, required this.child});

  final Widget child;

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
      final scheme = ThemeUtils.theme.colorScheme;
      final opacity = appearance.bgOpacity.value.clamp(0.0, 1.0).toDouble();
      final scrim = appearance.bgScrim.value.clamp(0.0, 1.0).toDouble();
      return Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: scheme.surface),
          Opacity(
            opacity: opacity,
            child: Image.file(
              File(path),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          if (scrim > 0)
            ColoredBox(color: Colors.black.withValues(alpha: scrim)),
          child,
        ],
      );
    });
  }
}
