import 'dart:io';

import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/switch_item.dart';
import 'package:PiliPlus/utils/appearance.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;

class BackgroundGlassPage extends StatefulWidget {
  const BackgroundGlassPage({super.key});

  @override
  State<BackgroundGlassPage> createState() => _BackgroundGlassPageState();
}

class _BackgroundGlassPageState extends State<BackgroundGlassPage> {
  final _appearance = Appearance.instance;

  Future<void> _pickBackground(
    String key,
    RxnString target,
  ) async {
    try {
      final files = await FilePicker.pickFiles(type: FileType.image);
      if (files.isEmpty) return;
      final srcPath = files.first.path;
      if (srcPath == null) return;
      final ext = path.extension(srcPath);
      final dest = File(path.join(appSupportDirPath, 'background_$key$ext'));
      if (dest.existsSync()) {
        dest.deleteSync();
      }
      await File(srcPath).copy(dest.path);
      await GStorage.setting.put(key, dest.path);
      target.value = dest.path;
      Get.updateMyAppTheme();
      if (mounted) setState(() {});
    } catch (e) {
      SmartDialog.showToast('设置背景失败：$e');
    }
  }

  Future<void> _clearBackground(String key, RxnString target) async {
    final old = target.value;
    if (old != null && old.isNotEmpty) {
      final file = File(old);
      if (file.existsSync()) file.deleteSync();
    }
    await GStorage.setting.delete(key);
    target.value = null;
    Get.updateMyAppTheme();
    if (mounted) setState(() {});
  }

  Widget _backgroundTile({
    required String title,
    required String key,
    required RxnString target,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Obx(
      () => ListTile(
        leading: const Icon(Icons.image_outlined),
        title: Text(title),
        subtitle: Text(
          target.value == null ? '未设置' : '已设置（点击右侧按钮更换）',
          style: TextStyle(color: colorScheme.outline),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () => _pickBackground(key, target),
              child: const Text('选择'),
            ),
            if (target.value != null)
              IconButton(
                tooltip: '清除',
                onPressed: () => _clearBackground(key, target),
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SimpleScaffold(
      appBar: AppBar(title: const Text('背景与液态玻璃')),
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom + 100,
        ),
        children: [
          SetSwitchItem(
            title: '液态玻璃',
            subtitle: '为底栏、搜索框、分类栏启用 iOS 风格液态玻璃，并让顶栏悬浮',
            leading: const Icon(Icons.blur_on),
            setKey: SettingBoxKey.enableLiquidGlass,
            onChanged: (value) {
              _appearance.liquidGlass.value = value;
              Get.updateMyAppTheme();
            },
          ),
          ListTile(
            leading: const Icon(Icons.tune),
            title: const Text('液态玻璃质量'),
            subtitle: Obx(() => Text('当前：${_appearance.qualityLevel.label}')),
            onTap: () async {
              final result = await showDialog<GlassQualityLevel>(
                context: context,
                builder: (context) => SelectDialog<GlassQualityLevel>(
                  title: '液态玻璃质量',
                  value: _appearance.qualityLevel,
                  values: GlassQualityLevel.values
                      .map((e) => (e, e.label))
                      .toList(),
                ),
              );
              if (result != null) {
                final index = result.index;
                await GStorage.setting.put(SettingBoxKey.glassQuality, index);
                _appearance.glassQuality.value = index;
              }
            },
          ),
          const Divider(height: 1),
          _backgroundTile(
            title: '全局背景（所有页面共用）',
            key: SettingBoxKey.bgGlobal,
            target: _appearance.bgGlobal,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.opacity),
            title: const Text('背景不透明度'),
            subtitle: Obx(
              () => Slider(
                value: _appearance.bgOpacity.value,
                min: .05,
                max: .9,
                onChanged: (value) => _appearance.bgOpacity.value = value,
                onChangeEnd: (value) =>
                    GStorage.setting.put(SettingBoxKey.bgOpacity, value),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.contrast),
            title: const Text('遮罩强度'),
            subtitle: Obx(
              () => Slider(
                value: _appearance.bgScrim.value,
                min: 0,
                max: 1,
                onChanged: (value) => _appearance.bgScrim.value = value,
                onChangeEnd: (value) =>
                    GStorage.setting.put(SettingBoxKey.bgScrim, value),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.blur_on),
            title: const Text('玻璃模糊强度'),
            subtitle: Obx(
              () => Slider(
                value: _appearance.glassBlur.value,
                min: 0.0,
                max: 20.0,
                onChanged: (value) => _appearance.glassBlur.value = value,
                onChangeEnd: (value) =>
                    GStorage.setting.put(SettingBoxKey.glassBlur, value),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.grain),
            title: const Text('玻璃磨砂强度'),
            subtitle: Obx(
              () => Slider(
                value: _appearance.glassFrost.value,
                min: 0.0,
                max: 1.0,
                onChanged: (value) => _appearance.glassFrost.value = value,
                onChangeEnd: (value) =>
                    GStorage.setting.put(SettingBoxKey.glassFrost, value),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('玻璃染色强度'),
            subtitle: Obx(
              () => Slider(
                value: _appearance.glassTint.value,
                min: 0.0,
                max: 0.6,
                onChanged: (value) => _appearance.glassTint.value = value,
                onChangeEnd: (value) =>
                    GStorage.setting.put(SettingBoxKey.glassTint, value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
