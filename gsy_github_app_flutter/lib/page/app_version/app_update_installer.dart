import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

class AppUpdateInstaller {
  static const MethodChannel _channel = MethodChannel('app_update/install');

  static Future<void> installApk(String path) async {
    final status = await Permission.requestInstallPackages.request();
    if (!status.isGranted) {
      throw StateError('请允许安装未知应用后重试');
    }
    final result = await _channel.invokeMethod<bool>(
      'installApk',
      <String, dynamic>{'path': path},
    );
    if (result != true) {
      throw StateError('无法调起系统安装器');
    }
  }
}
