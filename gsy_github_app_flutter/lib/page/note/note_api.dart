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

  const new({
    required this.type,
    required this.name,
    required this.url,
    this.size,
  });

  // Primary-constructor lint has no valid replacement for a named factory.
  // ignore: unnecessary_type_name_in_constructor
  factory RenrenNoteMedia.fromJson(Map<String, dynamic> json) {
    return RenrenNoteMedia(
      type: json['type']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      size: int.tryParse(json['size']?.toString() ?? ''),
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
      return RenrenNoteMedia(
        type: type,
        name: name,
        url: source,
        size: bytes.length,
      );
    } on DioException catch (e) {
      throw _dioException(e, fallback: '文件上传失败');
    }
  }

  static Future<void> create(RenrenNoteDraft draft) async {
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
      _responseData(response.data, fallback: '笔记保存失败');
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
