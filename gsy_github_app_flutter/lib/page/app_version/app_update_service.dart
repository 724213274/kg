import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/toast.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app_update_dialog.dart';
import 'app_version_api.dart';

class AppUpdateService {
  static bool _busy = false;

  /// 启动时静默检查：有更新才弹窗，网络失败不打扰用户。
  static Future<void> checkOnStartup(BuildContext context) async {
    if (_busy) return;
    _busy = true;
    try {
      final info = await AppVersionApi.fetchLatest();
      if (info == null) return;
      final packageInfo = await PackageInfo.fromPlatform();
      if (!info.isNewerThan(packageInfo.version)) return;
      if (!context.mounted) return;
      await showAppUpdateDialog(
        context,
        info: info,
        currentVersion: packageInfo.version,
        force: info.forceUpdate,
      );
    } catch (_) {
      // Startup update check is best-effort.
    } finally {
      _busy = false;
    }
  }

  /// 「我的 → 检测更新」手动检查。
  static Future<void> checkManually(BuildContext context) async {
    if (_busy) return;
    _busy = true;
    try {
      final info = await AppVersionApi.fetchLatest();
      final packageInfo = await PackageInfo.fromPlatform();
      if (!context.mounted) return;
      if (info == null) {
        showToast('检查更新失败或暂无可用版本');
        return;
      }
      if (!info.isNewerThan(packageInfo.version)) {
        showToast('已是最新版本');
        return;
      }
      await showAppUpdateDialog(
        context,
        info: info,
        currentVersion: packageInfo.version,
        force: info.forceUpdate,
      );
    } catch (_) {
      showToast('检查更新失败，请稍后重试');
    } finally {
      _busy = false;
    }
  }
}
