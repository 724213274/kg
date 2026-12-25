import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';

void main() {
  group('RenrenApi.resolveBaseUrl', () {
    test('Debug Web 使用本机后端地址', () {
      expect(
        RenrenApi.resolveBaseUrl(
          override: '',
          isRelease: false,
          isWeb: true,
          platform: TargetPlatform.android,
        ),
        'http://127.0.0.1:8080/renren-admin',
      );
    });

    test('Debug Android 使用 adb reverse 本机地址', () {
      expect(
        RenrenApi.resolveBaseUrl(
          override: '',
          isRelease: false,
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        'http://127.0.0.1:8080/renren-admin',
      );
    });

    test('Debug iOS 模拟器使用本机后端地址', () {
      expect(
        RenrenApi.resolveBaseUrl(
          override: '',
          isRelease: false,
          isWeb: false,
          platform: TargetPlatform.iOS,
        ),
        'http://127.0.0.1:8080/renren-admin',
      );
    });

    test('RENREN_API 覆盖拥有最高优先级并移除末尾斜杠', () {
      expect(
        RenrenApi.resolveBaseUrl(
          override: ' http://192.168.1.20:8080/renren-admin/ ',
          isRelease: true,
          isWeb: true,
          platform: TargetPlatform.android,
        ),
        'http://192.168.1.20:8080/renren-admin',
      );
    });
  });

  test('Debug Android 的 baseUrl 自动选择 127.0.0.1', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    expect(RenrenApi.baseUrl, 'http://127.0.0.1:8080/renren-admin');
  });
}
