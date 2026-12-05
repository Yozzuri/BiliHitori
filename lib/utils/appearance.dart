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
  final RxnString bgHome = RxnString(Pref.bgHome);
  final RxnString bgDynamics = RxnString(Pref.bgDynamics);
  final RxnString bgVideo = RxnString(Pref.bgVideo);
  final RxDouble bgOpacity = Pref.bgOpacity.obs;

  GlassQualityLevel get qualityLevel {
    final values = GlassQualityLevel.values;
    final i = glassQuality.value;
    return values[i < 0 ? 0 : (i >= values.length ? values.length - 1 : i)];
  }

  void reload() {
    liquidGlass.value = Pref.enableLiquidGlass;
    glassQuality.value = Pref.glassQuality;
    bgHome.value = Pref.bgHome;
    bgDynamics.value = Pref.bgDynamics;
    bgVideo.value = Pref.bgVideo;
    bgOpacity.value = Pref.bgOpacity;
  }
}
