import 'dart:ui' show PlatformDispatcher, Brightness;

import 'package:PiliPlus/models/common/theme/theme_type.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';

enum GlassQualityLevel {
  minimal('省电 / 最轻量'),
  standard('标准'),
  premium('高质量（需要 Impeller）');

  const GlassQualityLevel(this.label);

  final String label;
}

/// Global reactive holder for appearance settings (background & liquid glass).
///
/// Hive boxes are not watched, so this singleton mirrors the persisted [Pref]
/// values into [Rx] fields that widgets can observe with `Obx`.
class Appearance {
  Appearance._();

  static final Appearance instance = Appearance._();

  final RxBool liquidGlass = Pref.enableLiquidGlass.obs;
  final RxInt glassQuality = Pref.glassQuality.obs;
  final RxDouble glassBlur = Pref.glassBlur.obs;
  final RxDouble glassFrost = Pref.glassFrost.obs;
  final RxDouble glassTint = Pref.glassTint.obs;
  final RxnString bgGlobal = RxnString(Pref.bgGlobal);
  final RxDouble bgOpacity = Pref.bgOpacity.obs;
  final RxDouble bgScrim = Pref.bgScrim.obs;
  final RxDouble overlayBlur = Pref.overlayBlur.obs;

  /// Whether the absolutely-global background image should be shown right now.
  /// Pure-black theme disables it.
  bool get globalBackgroundActive {
    final path = bgGlobal.value;
    if (path == null || path.isEmpty) return false;
    if (Pref.isPureBlackTheme) {
      final type = Pref.themeType;
      final isDark = type == ThemeType.dark ||
          (type == ThemeType.system &&
              PlatformDispatcher.instance.platformBrightness ==
                  Brightness.dark);
      if (isDark) return false;
    }
    return true;
  }

  GlassQualityLevel get qualityLevel {
    final values = GlassQualityLevel.values;
    final i = glassQuality.value;
    return values[i < 0 ? 0 : (i >= values.length ? values.length - 1 : i)];
  }

  void reload() {
    liquidGlass.value = Pref.enableLiquidGlass;
    glassQuality.value = Pref.glassQuality;
    glassBlur.value = Pref.glassBlur;
    glassFrost.value = Pref.glassFrost;
    glassTint.value = Pref.glassTint;
    bgGlobal.value = Pref.bgGlobal;
    bgOpacity.value = Pref.bgOpacity;
    bgScrim.value = Pref.bgScrim;
    overlayBlur.value = Pref.overlayBlur;
  }
}
