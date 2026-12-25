import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_update_installer.dart';
import 'app_update_storage.dart';
import 'app_version_api.dart';

Future<void> showAppUpdateDialog(
  BuildContext context, {
  required AppVersionInfo info,
  required String currentVersion,
  required bool force,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !force,
    builder: (dialogContext) => PopScope(
      canPop: !force,
      child: _AppUpdateDialog(
        info: info,
        currentVersion: currentVersion,
        force: force,
      ),
    ),
  );
}

class _AppUpdateDialog extends StatefulWidget {
  final AppVersionInfo info;
  final String currentVersion;
  final bool force;

  const new({
    required this.info,
    required this.currentVersion,
    required this.force,
  });

  @override
  State<_AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<_AppUpdateDialog> {
  bool _downloading = false;
  bool _installed = false;
  int _received = 0;
  int _total = 0;
  String? _error;

  bool get _android {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  double? get _progress {
    if (_total <= 0) return null;
    return (_received / _total).clamp(0.0, 1.0);
  }

  String get _safeFileName {
    final raw = widget.info.fileName.trim().isNotEmpty
        ? widget.info.fileName.trim()
        : 'today-progress-${widget.info.versionName}.apk';
    var name = raw.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    if (!name.toLowerCase().endsWith('.apk')) {
      name = '$name.apk';
    }
    return name;
  }

  Future<void> _startUpdate() async {
    if (_downloading) return;
    setState(() {
      _error = null;
      _installed = false;
    });

    if (!_android) {
      final ok = await launchUrl(
        Uri.parse(widget.info.downloadUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!mounted) return;
      if (!ok) {
        setState(() => _error = '无法打开下载地址，请检查下载链接');
      } else if (!widget.force) {
        Navigator.of(context).maybePop();
      }
      return;
    }

    setState(() {
      _downloading = true;
      _received = 0;
      _total = widget.info.fileSize ?? 0;
    });

    try {
      final path = await resolveUpdateDownloadPath(_safeFileName);
      if (path == null) {
        final ok = await launchUrl(
          Uri.parse(widget.info.downloadUrl),
          mode: LaunchMode.externalApplication,
        );
        if (!mounted) return;
        setState(() {
          _downloading = false;
          if (!ok) _error = '无法打开下载地址，请检查下载链接';
        });
        return;
      }

      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(minutes: 15),
        ),
      );
      await dio.download(
        widget.info.downloadUrl,
        path,
        deleteOnError: true,
        onReceiveProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _received = received;
            if (total > 0) _total = total;
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _downloading = false;
        if (_total <= 0) _total = _received;
        _received = _total;
      });
      await AppUpdateInstaller.installApk(path);
      if (mounted) {
        setState(() => _installed = true);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        if (error is StateError) {
          _error = error.message;
        } else {
          _error = '下载或安装失败，请检查网络后重试';
        }
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes >= 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '$bytes B';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final notes = widget.info.releaseNotes.trim().isEmpty
        ? '优化体验，修复已知问题。'
        : widget.info.releaseNotes.trim();
    final percent = _progress == null ? null : (_progress! * 100).round();
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(26),
          boxShadow: NoteMetrics.cardShadow,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      gradient: NoteColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.system_update_alt_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '发现新版本',
                          style: TextStyle(
                            color: palette.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'v${widget.info.versionName}  ·  当前 v${widget.currentVersion}',
                          style: TextStyle(
                            color: palette.subtext,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.force)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: palette.danger.withAlpha(22),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '强制更新',
                        style: TextStyle(
                          color: palette.danger,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '更新内容',
                      style: TextStyle(
                        color: palette.subtext,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notes,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 13,
                        height: 1.65,
                      ),
                    ),
                    if ((widget.info.fileSize ?? 0) > 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        '安装包大小：${_formatBytes(widget.info.fileSize!)}',
                        style: TextStyle(
                          color: palette.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (_downloading || _received > 0 || _error != null) ...[
                const SizedBox(height: 14),
                if (_downloading || _received > 0) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 7,
                      backgroundColor: palette.border,
                      color: NoteColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        _downloading
                            ? (percent == null
                                  ? '正在下载 ${_formatBytes(_received)}'
                                  : '正在下载 $percent%')
                            : (_installed
                                  ? '安装包已下载，已调起系统安装器'
                                  : '下载完成，正在调起安装器…'),
                        style: TextStyle(
                          color: palette.subtext,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_formatBytes(_received)}${_total > 0 ? ' / ${_formatBytes(_total)}' : ''}',
                        style: TextStyle(
                          color: palette.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: palette.danger,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!widget.force) ...[
                    Expanded(
                      child: GestureDetector(
                        onTap: _downloading
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: palette.background,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '稍后再说',
                            style: TextStyle(
                              color: palette.subtext,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: widget.force ? 1 : 2,
                    child: GestureDetector(
                      onTap: _downloading ? null : _startUpdate,
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: NoteColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x334C5BFF),
                              blurRadius: 18,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Text(
                          _downloading
                              ? (percent == null ? '下载中…' : '下载中 $percent%')
                              : _installed
                              ? '重新安装'
                              : (_android ? '立即更新' : '前往下载'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
