import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';

/// Global reactive holder for appearance settings (background & liquid glass).
///
/// Hive boxes are not watched, so this singleton mirrors the persisted [Pref]
/// values into [Rx] fields that widgets can observe with `Obx`.
class Appearance {
  Appearance._();

  static final Appearance instance = Appearance._();

  final RxBool liquidGlass = Pref.enableLiquidGlass.obs;
  final RxnString bgHome = RxnString(Pref.bgHome);
  final RxnString bgDynamics = RxnString(Pref.bgDynamics);
  final RxnString bgVideo = RxnString(Pref.bgVideo);
  final RxDouble bgOpacity = Pref.bgOpacity.obs;

  void reload() {
    liquidGlass.value = Pref.enableLiquidGlass;
    bgHome.value = Pref.bgHome;
    bgDynamics.value = Pref.bgDynamics;
    bgVideo.value = Pref.bgVideo;
    bgOpacity.value = Pref.bgOpacity;
  }
}
