import 'package:dio/dio.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:pub_semver/pub_semver.dart';

class AppVersionInfo {
  final String id;
  final String versionName;
  final String downloadUrl;
  final String fileName;
  final int? fileSize;
  final String releaseNotes;
  final bool forceUpdate;
  final int status;
  final String? createDate;
  final String? updateDate;

  const new({
    required this.id,
    required this.versionName,
    required this.downloadUrl,
    this.fileName = '',
    this.fileSize,
    this.releaseNotes = '',
    this.forceUpdate = false,
    this.status = 1,
    this.createDate,
    this.updateDate,
  });

  // Primary-constructor lint has no valid replacement for a named factory.
  // ignore: unnecessary_type_name_in_constructor
  factory AppVersionInfo.fromJson(Map<String, dynamic> json) {
    return AppVersionInfo(
      id: json['id']?.toString() ?? '',
      versionName: json['versionName']?.toString() ?? '',
      downloadUrl: json['downloadUrl']?.toString() ?? '',
      fileName: json['fileName']?.toString() ?? '',
      fileSize: int.tryParse(json['fileSize']?.toString() ?? ''),
      releaseNotes: json['releaseNotes']?.toString() ?? '',
      forceUpdate:
          json['forceUpdate'] == true ||
          json['forceUpdate']?.toString() == 'true' ||
          json['forceUpdate']?.toString() == '1',
      status: int.tryParse(json['status']?.toString() ?? '') ?? 1,
      createDate: json['createDate']?.toString(),
      updateDate: json['updateDate']?.toString(),
    );
  }

  bool isNewerThan(String currentVersion) {
    final latest = _parse(versionName);
    final current = _parse(currentVersion);
    if (latest != null && current != null) {
      return latest > current;
    }
    return versionName.trim().compareTo(currentVersion.trim()) > 0;
  }

  static Version? _parse(String value) {
    final normalized = value.trim().replaceFirst(RegExp(r'^[vV]'), '');
    if (normalized.isEmpty) return null;
    try {
      return Version.parse(normalized);
    } catch (_) {
      return null;
    }
  }
}

class AppVersionApi {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: RenrenApi.baseUrl,
      connectTimeout: const Duration(seconds: 4),
      receiveTimeout: const Duration(seconds: 6),
      headers: const {'Accept': 'application/json'},
    ),
  );

  /// Public endpoint: App 启动或手动检查更新时读取当前已发布版本。
  static Future<AppVersionInfo?> fetchLatest() async {
    try {
      final response = await _dio.get<dynamic>('/app/version/latest');
      final raw = response.data;
      if (raw is! Map) return null;
      final data = Map<String, dynamic>.from(raw);
      final code = int.tryParse(data['code']?.toString() ?? '') ?? -1;
      if (code != 0) return null;
      final payload = data['data'];
      if (payload is! Map) return null;
      final info = AppVersionInfo.fromJson(Map<String, dynamic>.from(payload));
      if (info.versionName.trim().isEmpty || info.downloadUrl.trim().isEmpty) {
        return null;
      }
      return info;
    } catch (_) {
      return null;
    }
  }
}
