import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart' show einkModeNotifier;

class DramaFeaturePreferences {
  DramaFeaturePreferences._() {
    enabled.addListener(_updateVisibility);
    einkModeNotifier.addListener(_updateVisibility);
  }

  static final instance = DramaFeaturePreferences._();
  static const _key = 'drama_feature_enabled';

  /// 入口和播放页只看生效状态。切换外观不会改写用户保存的偏好。
  static ValueListenable<bool> get visibility => instance._visibility;
  static bool get visible => visibility.value;

  static String get hiddenReason =>
      einkModeNotifier.value ? '墨水屏模式下自动隐藏短剧和漫剧' : '短剧功能已关闭';

  static bool allowsKind(String? kind) =>
      visible || (kind != 'video' && kind != 'manju');

  static bool isDramaLabel(String label) =>
      const {'短剧', '漫剧', '视频', '看剧', '有声漫画'}.contains(label.trim());

  static bool allowsLabel(String label) => visible || !isDramaLabel(label);

  /// 用户偏好，仅用于设置和持久化。
  // 精减版：短剧/漫剧整块关闭，设置项也不再提供打开入口。
  final ValueNotifier<bool> enabled = ValueNotifier(false);
  // 精减版：初值必须为 false，否则首帧会先亮出短剧 tab（enabled 已是 false，
  // 后续 _updateVisibility 因值未变不会通知）。
  final _visibility = ValueNotifier(false);

  void _updateVisibility() {
    // 精减版恒定关闭，墨水屏开关不再参与。
    _visibility.value = false;
  }

  void load(SharedPreferences preferences) {
    // 精减版忽略历史偏好，恒定关闭。
    enabled.value = false;
  }

  Future<void> setEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_key, value)) {
      throw StateError('Could not save short drama preference');
    }
    enabled.value = value;
  }
}
