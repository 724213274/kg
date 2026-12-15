import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gsy_github_app_flutter/common/local/local_storage.dart';

class RenrenLoginResult {
  final int code;
  final String msg;
  final String? token;
  final int? expire;

  const RenrenLoginResult({
    required this.code,
    required this.msg,
    this.token,
    this.expire,
  });

  bool get success => code == 0 && token != null && token!.isNotEmpty;
}

/// Client for the renren-admin backend used by the mobile build.
///
/// Debug 和 Release 会自动使用不同的后端地址。仅在临时联调时覆盖：
/// `--dart-define=RENREN_API=http://host/renren-admin`
class RenrenApi {
  static const String _apiOverride = String.fromEnvironment('RENREN_API');
  static const String _developmentWebBaseUrl =
      // 'http://192.168.215.249:8080/renren-admin';
      // 'localhost:8080/renren-admin';
      // 'https://lucky-boy.xyz/renren-admin';
      'http://134.175.21.18:8080/renren-admin';
  static const String _developmentDeviceBaseUrl =
      // 'http://192.168.215.249:8080/renren-admin';
      // 'localhost:8080/renren-admin';
      // 'https://lucky-boy.xyz/renren-admin';
      'http://134.175.21.18:8080/renren-admin';
  // static const String _productionBaseUrl = 'https://lucky-boy.xyz/renren-admin';
  static const String _productionBaseUrl = 'http://134.175.21.18:8080/renren-admin';

  static String get baseUrl {
    if (_apiOverride.trim().isNotEmpty) {
      return _removeTrailingSlash(_apiOverride);
    }
    if (kReleaseMode) {
      return _productionBaseUrl;
    }
    if (kDebugMode) {
      debugPrint(
        '当前 renren-admin 后端地址：'
        '${kIsWeb ? _developmentWebBaseUrl : _developmentDeviceBaseUrl}',
      );
    }
    return kIsWeb ? _developmentWebBaseUrl : _developmentDeviceBaseUrl;
  }

  static const String tokenKey = 'renren_token';
  static const String usernameKey = 'renren_username';

  static String _removeTrailingSlash(String value) {
    final url = value.trim();
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  static String newUuid() {
    final random = Random();
    return 'mobile-${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(0xFFFFFFFF)}';
  }

  static Future<Uint8List?> fetchCaptcha(String uuid) async {
    try {
      final response = await _dio.get<List<int>>(
        '/captcha',
        queryParameters: {'uuid': uuid},
        options: Options(responseType: ResponseType.bytes),
      );
      final data = response.data;
      if (data == null || data.isEmpty) return null;
      return Uint8List.fromList(data);
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('图片验证码接口异常：$e');
        debugPrint('堆栈信息：$stackTrace');
      }
      return null;
    }
  }

  static Future<RenrenLoginResult> login({
    required String username,
    required String password,
    required String captcha,
    required String uuid,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        '/login',
        data: {
          'username': username,
          'password': password,
          'captcha': captcha,
          'uuid': uuid,
        },
      );
      final result = _parseLoginResponse(response.data);
      if (result.success) {
        await LocalStorage.save(tokenKey, result.token!);
        await LocalStorage.save(usernameKey, username);
      }
      return result;
    } on DioException catch (e) {
      final parsed = _parseLoginResponse(e.response?.data);
      if (parsed.code != -1 || parsed.msg.isNotEmpty) return parsed;
      return RenrenLoginResult(
        code: -1,
        msg: e.message ?? '无法连接后端，请确认 renren-admin 已启动',
      );
    } catch (e) {
      return RenrenLoginResult(code: -1, msg: e.toString());
    }
  }

  static RenrenLoginResult _parseLoginResponse(dynamic raw) {
    if (raw is! Map) {
      return const RenrenLoginResult(code: -1, msg: '后端返回格式异常');
    }
    final data = Map<String, dynamic>.from(raw);
    final code = int.tryParse(data['code']?.toString() ?? '') ?? -1;
    final msg = data['msg']?.toString() ?? '';
    final payload = data['data'];

    String? token;
    int? expire;
    if (payload is Map) {
      final map = Map<String, dynamic>.from(payload);
      token = map['token']?.toString();
      expire = int.tryParse(map['expire']?.toString() ?? '');
    } else if (payload is String) {
      token = payload;
    }

    return RenrenLoginResult(
      code: code,
      msg: msg,
      token: token,
      expire: expire,
    );
  }

  static Future<String?> getToken() async {
    final value = await LocalStorage.get(tokenKey);
    final token = value?.toString().trim() ?? '';
    return token.isEmpty ? null : token;
  }

  static Future<String?> getUsername() async {
    final value = await LocalStorage.get(usernameKey);
    final username = value?.toString().trim() ?? '';
    return username.isEmpty ? null : username;
  }

  static Future<void> logout() async {
    final token = await getToken();
    try {
      if (token != null) {
        await _dio.post<dynamic>(
          '/logout',
          options: Options(headers: {'token': token}),
        );
      }
    } catch (_) {
      // Local logout must still work when the backend is offline.
    } finally {
      await LocalStorage.remove(tokenKey);
      await LocalStorage.remove(usernameKey);
    }
  }

  static Future<void> clearLocalSession() async {
    await LocalStorage.remove(tokenKey);
    await LocalStorage.remove(usernameKey);
  }
}
