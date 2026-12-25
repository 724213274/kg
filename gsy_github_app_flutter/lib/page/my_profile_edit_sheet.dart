import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/local/local_storage.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';

import 'note/note_api.dart';
import 'note/note_file_picker_stub.dart'
    if (dart.library.html) 'note/note_file_picker_web.dart';
import 'profile_avatar_cache.dart';

const String profileAvatarLocalPathKey = 'profile_avatar_local_path';

Future<RenrenNoteProfile?> showMyProfileEditSheet(
  BuildContext context,
  RenrenNoteProfile profile,
) {
  return showModalBottomSheet<RenrenNoteProfile>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _MyProfileEditSheet(profile: profile),
  );
}

class _MyProfileEditSheet extends StatefulWidget {
  final RenrenNoteProfile profile;

  const new({required this.profile});

  @override
  State<_MyProfileEditSheet> createState() => _MyProfileEditSheetState();
}

class _MyProfileEditSheetState extends State<_MyProfileEditSheet> {
  late final TextEditingController _nicknameController;
  late final TextEditingController _headUrlController;
  bool _saving = false;
  bool _uploading = false;
  String? _error;
  Uint8List? _localAvatarBytes;
  late final String _initialHeadUrl;

  @override
  void initState() {
    super.initState();
    final fallback = widget.profile.nickname.isNotEmpty
        ? widget.profile.nickname
        : widget.profile.username;
    _nicknameController = TextEditingController(text: fallback);
    _headUrlController = TextEditingController(text: widget.profile.headUrl);
    _initialHeadUrl = widget.profile.headUrl;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _headUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    if (_saving || _uploading) return;
    try {
      final files = await pickNoteImages();
      if (files.isEmpty || !mounted) return;
      final file = files.first;
      setState(() {
        _uploading = true;
        _error = null;
      });
      final media = await RenrenNoteApi.uploadMedia(
        name: file.name,
        type: 'image',
        bytes: file.bytes,
      );
      if (!mounted) return;
      final localPath = await ProfileAvatarCache.save(file.bytes);
      if (localPath != null) {
        await LocalStorage.save(profileAvatarLocalPathKey, localPath);
      }
      if (!mounted) return;
      setState(() {
        _headUrlController.text = media.url;
        _localAvatarBytes = file.bytes;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is RenrenApiException ? error.message : '头像上传失败';
      });
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    if (_saving || _uploading) return;
    final nickname = _nicknameController.text.trim();
    if (nickname.isEmpty) {
      setState(() => _error = '请输入昵称');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await RenrenNoteApi.updateProfile(
        nickname: nickname,
        headUrl: _headUrlController.text.trim(),
      );
      final headUrl = _headUrlController.text.trim();
      if (_localAvatarBytes == null &&
          (headUrl.isEmpty || headUrl != _initialHeadUrl)) {
        await LocalStorage.remove(profileAvatarLocalPathKey);
      }
      if (_localAvatarBytes == null && headUrl.isEmpty) {
        await LocalStorage.remove(profileAvatarLocalPathKey);
      }
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is RenrenApiException ? error.message : '保存失败，请稍后重试';
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final headUrl = _headUrlController.text.trim();
    final nickname = _nicknameController.text.trim();
    final letter = nickname.isEmpty
        ? 'A'
        : nickname.characters.first.toUpperCase();
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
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
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      '编辑个人资料',
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: '关闭',
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close_rounded, color: palette.subtext),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        alignment: Alignment.center,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          gradient: NoteColors.warmGradient,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.white.withAlpha(150),
                            width: 2,
                          ),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x331A163C),
                              blurRadius: 20,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: _avatarPreview(headUrl, letter),
                      ),
                      Positioned(
                        right: -10,
                        bottom: -8,
                        child: GestureDetector(
                          onTap: _pickAvatar,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              gradient: NoteColors.primaryGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: palette.surface,
                                width: 2,
                              ),
                            ),
                            child: _uploading
                                ? const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.camera_alt_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '昵称',
                  style: TextStyle(
                    color: palette.subtext,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nicknameController,
                  enabled: !_saving,
                  maxLength: 32,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(color: palette.text, fontSize: 14),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: palette.background,
                    hintText: '请输入昵称',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '头像地址（上传后自动填入）',
                  style: TextStyle(
                    color: palette.subtext,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _headUrlController,
                  enabled: !_saving,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(color: palette.text, fontSize: 12.5),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: palette.background,
                    hintText: 'https://...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: palette.danger,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _saving || _uploading ? null : _save,
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: NoteColors.primaryGradient,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x474C5BFF),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            '保存资料',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatarPreview(String headUrl, String letter) {
    final fallback = Text(
      letter,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 30,
        fontWeight: FontWeight.w900,
      ),
    );
    if (_localAvatarBytes != null) {
      return Image.memory(
        _localAvatarBytes!,
        width: 78,
        height: 78,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (headUrl.isNotEmpty) {
      return Image.network(
        headUrl,
        width: 78,
        height: 78,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return fallback;
  }
}
