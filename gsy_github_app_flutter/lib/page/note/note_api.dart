import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';

class RenrenApiException implements Exception {
  final int code;
  final String message;

  const new(this.code, this.message);

  @override
  String toString() => message;
}

class RenrenNoteMedia {
  final String type;
  final String name;
  final String url;
  final int? size;
  final String poster;
  final double? duration;

  const new({
    required this.type,
    required this.name,
    required this.url,
    this.size,
    this.poster = '',
    this.duration,
  });

  // Primary-constructor lint has no valid replacement for a named factory.
  // ignore: unnecessary_type_name_in_constructor
  factory RenrenNoteMedia.fromJson(Map<String, dynamic> json) {
    return RenrenNoteMedia(
      type: json['type']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      size: int.tryParse(json['size']?.toString() ?? ''),
      poster: json['poster']?.toString() ?? '',
      duration: double.tryParse(json['duration']?.toString() ?? ''),
    );
  }
}

class RenrenNote {
  final String id;
  final String title;
  final String subject;
  final String status;
  final String type;
  final String cover;
  final String summary;
  final String content;
  final List<RenrenNoteMedia> media;
  final String creatorName;
  final int? creatorNameID;
  final String? createDate;
  final String? updateDate;
  final bool favorited;
  final int favoriteCount;
  final String? favoriteTime;

  bool get isDraft => status == '草稿';

  const new({
    required this.id,
    required this.title,
    required this.subject,
    required this.status,
    required this.type,
    required this.cover,
    required this.summary,
    required this.content,
    required this.media,
    required this.creatorName,
    required this.creatorNameID,
    this.createDate,
    this.updateDate,
    this.favorited = false,
    this.favoriteCount = 0,
    this.favoriteTime,
  });

  // Primary-constructor lint has no valid replacement for a named factory.
  // ignore: unnecessary_type_name_in_constructor
  factory RenrenNote.fromJson(Map<String, dynamic> json) {
    final rawMedia = json['media'];
    final media = rawMedia is List
        ? rawMedia
              .whereType<Map>()
              .map(
                (item) =>
                    RenrenNoteMedia.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : <RenrenNoteMedia>[];

    return RenrenNote(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      cover: json['cover']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      media: media,
      creatorName: json['creatorName']?.toString() ?? '',
      creatorNameID: int.tryParse(json['creatorNameID']?.toString() ?? ''),
      createDate: json['createDate']?.toString(),
      updateDate: json['updateDate']?.toString(),
      favorited:
          json['favorited'] == true || json['favorited']?.toString() == 'true',
      favoriteCount: int.tryParse(json['favoriteCount']?.toString() ?? '') ?? 0,
      favoriteTime: json['favoriteTime']?.toString(),
    );
  }

  String get displayDate {
    final value = updateDate ?? createDate ?? '';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value.replaceFirst('T', ' ').split('.').first;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(parsed.year, parsed.month, parsed.day);
    final difference = today.difference(date).inDays;
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    if (difference == 0) return '今天 $hour:$minute';
    if (difference == 1) return '昨天';
    if (parsed.year == now.year) return '${parsed.month}月${parsed.day}日';
    return '${parsed.year}年${parsed.month}月${parsed.day}日';
  }

  String get favoriteDisplayDate {
    final value = favoriteTime ?? '';
    if (value.isEmpty) return '刚刚收藏';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value.replaceFirst('T', ' ').split('.').first;

    final local = parsed.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(local.year, local.month, local.day);
    final difference = today.difference(date).inDays;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    if (difference == 0) return '今天 $hour:$minute';
    if (difference == 1) return '昨天 $hour:$minute';
    if (local.year == now.year) return '${local.month}月${local.day}日';
    return '${local.year}年${local.month}月${local.day}日';
  }
}

class RenrenNoteProfile {
  final int userId;
  final String username;
  final String nickname;
  final String headUrl;
  final int joinedDays;
  final int total;
  final int published;
  final int draft;
  final int favoriteCount;
  final int streakDays;
  final int weeklyActiveDays;
  final List<bool> weeklyCheckins;

  const new({
    this.userId = 0,
    this.username = '',
    this.nickname = '',
    this.headUrl = '',
    this.joinedDays = 1,
    this.total = 0,
    this.published = 0,
    this.draft = 0,
    this.favoriteCount = 0,
    this.streakDays = 0,
    this.weeklyActiveDays = 0,
    this.weeklyCheckins = const <bool>[],
  });

  // Primary-constructor lint has no valid replacement for a named factory.
  // ignore: unnecessary_type_name_in_constructor
  factory RenrenNoteProfile.fromJson(Map<String, dynamic> json) {
    final rawCheckins = json['weeklyCheckins'];
    final checkins = rawCheckins is List
        ? rawCheckins
              .map((item) => item == true || item?.toString() == 'true')
              .toList()
        : const <bool>[];
    int intValue(String key) => int.tryParse(json[key]?.toString() ?? '') ?? 0;
    return RenrenNoteProfile(
      userId: intValue('userId'),
      username: json['username']?.toString() ?? '',
      nickname: json['nickname']?.toString() ?? '',
      headUrl: json['headUrl']?.toString() ?? '',
      joinedDays: intValue('joinedDays'),
      total: intValue('total'),
      published: intValue('published'),
      draft: intValue('draft'),
      favoriteCount: intValue('favoriteCount'),
      streakDays: intValue('streakDays'),
      weeklyActiveDays: intValue('weeklyActiveDays'),
      weeklyCheckins: checkins,
    );
  }
}

class RenrenNoteSearchSuggestions {
  final List<String> recent;
  final List<String> hot;

  const new({this.recent = const <String>[], this.hot = const <String>[]});
}

class RenrenNotePage {
  final int total;
  final List<RenrenNote> list;

  const new({required this.total, required this.list});
}

class RenrenNoteDraft {
  final String? id;
  final String title;
  final String subject;
  final String status;
  final String content;
  final List<RenrenNoteMedia> media;

  const new({
    this.id,
    required this.title,
    required this.subject,
    required this.status,
    required this.content,
    required this.media,
  });
}

class RenrenNoteApi {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: RenrenApi.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  static Future<RenrenNotePage> page({
    int page = 1,
    int limit = 10,
    String? keyword,
    String? subject,
    String? status,
    String? id,
    String? favorite,
    String? favoriteSort,
  }) async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请退出后重新登录');
    }

    try {
      final response = await _dio.get<dynamic>(
        '/note/page',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (keyword != null && keyword.trim().isNotEmpty)
            'keyword': keyword.trim(),
          if (subject != null && subject.isNotEmpty) 'subject': subject,
          if (status != null && status.isNotEmpty) 'status': status,
          if (id != null && id.isNotEmpty) 'id': id,
          if (favorite != null && favorite.isNotEmpty) 'favorite': favorite,
          if (favoriteSort != null && favoriteSort.isNotEmpty)
            'favoriteSort': favoriteSort,
        },
        options: Options(headers: {'token': token}),
      );
      final raw = response.data;
      if (raw is! Map) {
        throw const RenrenApiException(-1, '笔记接口返回格式异常');
      }
      final data = Map<String, dynamic>.from(raw);
      final code = int.tryParse(data['code']?.toString() ?? '') ?? -1;
      final message = data['msg']?.toString() ?? '';
      if (code != 0) {
        throw RenrenApiException(code, message.isEmpty ? '笔记加载失败' : message);
      }

      final payload = data['data'];
      if (payload is! Map) {
        return const RenrenNotePage(total: 0, list: []);
      }
      final pageData = Map<String, dynamic>.from(payload);
      final list = (pageData['list'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => RenrenNote.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      final total =
          int.tryParse(pageData['total']?.toString() ?? '') ?? list.length;
      return RenrenNotePage(total: total, list: list);
    } on DioException catch (e) {
      final raw = e.response?.data;
      if (raw is Map) {
        final data = Map<String, dynamic>.from(raw);
        final code = int.tryParse(data['code']?.toString() ?? '') ?? -1;
        final message = data['msg']?.toString() ?? '';
        throw RenrenApiException(code, message.isEmpty ? '笔记加载失败' : message);
      }
      throw RenrenApiException(-1, e.message ?? '无法连接后端，请确认 renren-admin 已启动');
    }
  }

  static Future<RenrenNoteMedia> uploadMedia({
    required String name,
    required String type,
    required Uint8List bytes,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请重新登录');
    }

    try {
      final response = await _dio.post<dynamic>(
        '/sys/oss/upload',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: name),
        }),
        options: Options(headers: {'token': token}),
        onSendProgress: onSendProgress,
      );
      final data = _responseData(response.data, fallback: '文件上传失败');
      final payload = data['data'];
      if (payload is! Map) {
        throw const RenrenApiException(-1, '上传接口返回格式异常');
      }
      final source =
          Map<String, dynamic>.from(payload)['src']?.toString() ?? '';
      if (source.isEmpty) {
        throw const RenrenApiException(-1, '上传成功但未返回文件地址');
      }
      final map = Map<String, dynamic>.from(payload);
      final poster = map['poster']?.toString() ?? '';
      final duration = double.tryParse(map['duration']?.toString() ?? '');
      return RenrenNoteMedia(
        type: type,
        name: name,
        url: source,
        size: bytes.length,
        poster: poster,
        duration: duration,
      );
    } on DioException catch (e) {
      throw _dioException(e, fallback: '文件上传失败');
    }
  }

  static Future<String> create(RenrenNoteDraft draft) async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请重新登录');
    }

    try {
      final response = await _dio.post<dynamic>(
        '/note',
        data: _draftPayload(draft),
        options: Options(headers: {'token': token}),
      );
      final data = _responseData(response.data, fallback: '笔记保存失败');
      final payload = data['data'];
      if (payload is Map) {
        return Map<String, dynamic>.from(payload)['id']?.toString() ?? '';
      }
      return '';
    } on DioException catch (e) {
      throw _dioException(e, fallback: '笔记保存失败');
    }
  }

  static Future<void> update(RenrenNoteDraft draft) async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请重新登录');
    }
    final id = draft.id?.trim() ?? '';
    if (id.isEmpty) {
      throw const RenrenApiException(-1, '缺少笔记 ID，无法更新');
    }

    try {
      final response = await _dio.put<dynamic>(
        '/note',
        data: <String, dynamic>{'id': id, ..._draftPayload(draft)},
        options: Options(headers: {'token': token}),
      );
      _responseData(response.data, fallback: '笔记更新失败');
    } on DioException catch (e) {
      throw _dioException(e, fallback: '笔记更新失败');
    }
  }

  static Future<void> delete(String id) async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请重新登录');
    }
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw const RenrenApiException(-1, '缺少笔记 ID，无法删除');
    }

    try {
      final response = await _dio.delete<dynamic>(
        '/note',
        data: <String>[normalizedId],
        options: Options(headers: {'token': token}),
      );
      _responseData(response.data, fallback: '笔记删除失败');
    } on DioException catch (e) {
      throw _dioException(e, fallback: '笔记删除失败');
    }
  }

  static Future<RenrenNoteProfile> profile() async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请重新登录');
    }
    try {
      final response = await _dio.get<dynamic>(
        '/note/profile',
        options: Options(headers: {'token': token}),
      );
      final data = _responseData(response.data, fallback: '个人数据加载失败');
      final payload = data['data'];
      if (payload is! Map) {
        return const RenrenNoteProfile();
      }
      return RenrenNoteProfile.fromJson(Map<String, dynamic>.from(payload));
    } on DioException catch (e) {
      throw _dioException(e, fallback: '个人数据加载失败');
    }
  }

  static Future<RenrenNoteProfile> updateProfile({
    required String nickname,
    String? headUrl,
  }) async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请重新登录');
    }
    try {
      final response = await _dio.put<dynamic>(
        '/note/profile',
        data: <String, dynamic>{
          'nickname': nickname.trim(),
          'headUrl': (headUrl ?? '').trim(),
        },
        options: Options(headers: {'token': token}),
      );
      final data = _responseData(response.data, fallback: '个人资料保存失败');
      final payload = data['data'];
      if (payload is Map) {
        return RenrenNoteProfile.fromJson(Map<String, dynamic>.from(payload));
      }
      return await profile();
    } on DioException catch (e) {
      throw _dioException(e, fallback: '个人资料保存失败');
    }
  }

  static Future<Map<String, dynamic>> toggleFavorite(String id) async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请重新登录');
    }
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw const RenrenApiException(-1, '缺少笔记 ID');
    }
    try {
      final response = await _dio.post<dynamic>(
        '/note/$normalizedId/favorite',
        options: Options(headers: {'token': token}),
      );
      final data = _responseData(response.data, fallback: '收藏操作失败');
      final payload = data['data'];
      if (payload is Map) {
        return Map<String, dynamic>.from(payload);
      }
      return const <String, dynamic>{};
    } on DioException catch (e) {
      throw _dioException(e, fallback: '收藏操作失败');
    }
  }

  static Future<Map<String, dynamic>> removeFavorite(String id) async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请重新登录');
    }
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw const RenrenApiException(-1, '缺少笔记 ID');
    }
    try {
      final response = await _dio.delete<dynamic>(
        '/note/$normalizedId/favorite',
        options: Options(headers: {'token': token}),
      );
      final data = _responseData(response.data, fallback: '取消收藏失败');
      final payload = data['data'];
      if (payload is Map) {
        return Map<String, dynamic>.from(payload);
      }
      return const <String, dynamic>{};
    } on DioException catch (e) {
      throw _dioException(e, fallback: '取消收藏失败');
    }
  }

  static Future<RenrenNoteSearchSuggestions> searchSuggestions() async {
    final token = await RenrenApi.getToken();
    if (token == null) {
      throw const RenrenApiException(-1, '登录已失效，请重新登录');
    }
    try {
      final response = await _dio.get<dynamic>(
        '/note/search/suggestions',
        options: Options(headers: {'token': token}),
      );
      final data = _responseData(response.data, fallback: '搜索建议加载失败');
      final payload = data['data'];
      if (payload is! Map) {
        return const RenrenNoteSearchSuggestions();
      }
      final map = Map<String, dynamic>.from(payload);
      List<String> readList(String key) {
        final raw = map[key];
        if (raw is! List) return const <String>[];
        return raw
            .map((item) => item?.toString().trim() ?? '')
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
      }

      return RenrenNoteSearchSuggestions(
        recent: readList('recent'),
        hot: readList('hot'),
      );
    } on DioException catch (e) {
      throw _dioException(e, fallback: '搜索建议加载失败');
    }
  }

  static Future<void> recordSearchHistory(String keyword) async {
    final token = await RenrenApi.getToken();
    if (token == null) return;
    final normalized = keyword.trim();
    if (normalized.isEmpty) return;
    try {
      final response = await _dio.post<dynamic>(
        '/note/search/history',
        data: <String, dynamic>{'keyword': normalized},
        options: Options(headers: {'token': token}),
      );
      _responseData(response.data, fallback: '搜索历史保存失败');
    } on DioException catch (e) {
      throw _dioException(e, fallback: '搜索历史保存失败');
    }
  }

  static Map<String, dynamic> _draftPayload(RenrenNoteDraft draft) {
    return <String, dynamic>{
      'title': draft.title,
      'subject': draft.subject,
      'status': draft.status,
      'content': draft.content,
      'media': draft.media
          .map(
            (item) => <String, dynamic>{
              'type': item.type,
              'name': item.name,
              'url': item.url,
              'size': item.size,
              if (item.poster.isNotEmpty) 'poster': item.poster,
              if (item.duration != null) 'duration': item.duration,
            },
          )
          .toList(growable: false),
    };
  }

  static Map<String, dynamic> _responseData(
    dynamic raw, {
    required String fallback,
  }) {
    if (raw is! Map) {
      throw RenrenApiException(-1, '$fallback：接口返回格式异常');
    }
    final data = Map<String, dynamic>.from(raw);
    final code = int.tryParse(data['code']?.toString() ?? '') ?? -1;
    final message = data['msg']?.toString() ?? '';
    if (code != 0) {
      throw RenrenApiException(code, message.isEmpty ? fallback : message);
    }
    return data;
  }

  static RenrenApiException _dioException(
    DioException error, {
    required String fallback,
  }) {
    final raw = error.response?.data;
    if (raw is Map) {
      final data = Map<String, dynamic>.from(raw);
      final code = int.tryParse(data['code']?.toString() ?? '') ?? -1;
      final message = data['msg']?.toString() ?? '';
      return RenrenApiException(code, message.isEmpty ? fallback : message);
    }
    return RenrenApiException(
      -1,
      error.message ?? '无法连接后端，请确认 renren-admin 已启动',
    );
  }
}
