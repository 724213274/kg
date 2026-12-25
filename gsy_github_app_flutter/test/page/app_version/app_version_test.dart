import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/app_version/app_version_api.dart';

void main() {
  test('AppVersionInfo parses latest version payload', () {
    final info = AppVersionInfo.fromJson(<String, dynamic>{
      'id': '1',
      'versionName': '8.2.0',
      'downloadUrl': 'https://example.com/app.apk',
      'fileName': 'today-8.2.0.apk',
      'fileSize': '30123456',
      'releaseNotes': '修复已知问题',
      'forceUpdate': 1,
      'status': 1,
    });
    expect(info.versionName, '8.2.0');
    expect(info.downloadUrl, 'https://example.com/app.apk');
    expect(info.fileSize, 30123456);
    expect(info.forceUpdate, isTrue);
  });

  test('version comparison supports v prefix and semantic versions', () {
    const info = AppVersionInfo(
      id: '1',
      versionName: 'v8.1.2',
      downloadUrl: 'https://example.com/app.apk',
    );
    expect(info.isNewerThan('8.1.1'), isTrue);
    expect(info.isNewerThan('8.1.2'), isFalse);
    expect(info.isNewerThan('8.2.0'), isFalse);
  });
}
