import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gsy_github_app_flutter/common/config/config.dart';
import 'package:gsy_github_app_flutter/common/local/local_storage.dart';
import 'package:gsy_github_app_flutter/common/localization/extension.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/common/utils/common_utils.dart';
import 'package:gsy_github_app_flutter/common/utils/navigator_utils.dart';
import 'package:gsy_github_app_flutter/model/user.dart';
import 'package:gsy_github_app_flutter/provider/app_state_provider.dart';
import 'package:gsy_github_app_flutter/redux/gsy_state.dart';
import 'package:gsy_github_app_flutter/redux/login_redux.dart';
import 'package:gsy_github_app_flutter/redux/user_redux.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:redux/redux.dart';

import 'my_page_widgets.dart';
import 'my_profile_edit_sheet.dart';
import 'app_version/app_update_service.dart';
import 'note/note_api.dart';
import 'note/note_favorites_page.dart';
import 'profile_avatar_cache.dart';

/// “我的”页：渐变个人卡、偏好设置和退出登录。
class MyPage extends StatefulWidget {
  final VoidCallback? onOpenNotes;

  const new({super.key, this.onOpenNotes});

  @override
  MyPageState createState() => MyPageState();
}

class MyPageState extends State<MyPage> with AutomaticKeepAliveClientMixin {
  final ScrollController scrollController = ScrollController();
  final ValueNotifier<String?> _renrenUsername = ValueNotifier<String?>(null);
  final ValueNotifier<String> _versionName = ValueNotifier<String>('v1.0.2');
  RenrenNoteProfile? _profile;
  String? _avatarLocalPath;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadLocalData();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await RenrenNoteApi.profile();
      if (!mounted) return;
      setState(() => _profile = profile);
    } catch (_) {
      // Keep the last loaded profile if the refresh fails.
    }
  }

  void refreshProfile() {
    _loadProfile();
  }

  Future<void> _openEditProfile() async {
    final updated = await showMyProfileEditSheet(
      context,
      _profile ?? const RenrenNoteProfile(),
    );
    if (!mounted || updated == null) return;
    final localPath = await LocalStorage.get(profileAvatarLocalPathKey);
    if (!mounted) return;
    setState(() {
      _profile = updated;
      _avatarLocalPath = localPath is String && localPath.isNotEmpty
          ? localPath
          : null;
    });
    final store = StoreProvider.of<GSYState>(context, listen: false);
    final user = store.state.userInfo ?? User.empty();
    user.name = updated.nickname;
    store.dispatch(UpdateUserAction(user));
    _showMessage(context, '个人资料已更新');
  }

  Future<void> _openFavorites() async {
    final result = await Navigator.of(context, rootNavigator: true)
        .push<NoteFavoritesResult>(
          PageRouteBuilder<NoteFavoritesResult>(
            settings: const RouteSettings(name: 'note/favorites'),
            transitionDuration: const Duration(milliseconds: 300),
            reverseTransitionDuration: const Duration(milliseconds: 220),
            pageBuilder: (routeContext, animation, secondaryAnimation) =>
                NavigatorUtils.pageContainer(
                  const NoteFavoritesPage(),
                  routeContext,
                ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  final curved = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  );
                  return FadeTransition(
                    opacity: curved,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.045),
                        end: Offset.zero,
                      ).animate(curved),
                      child: child,
                    ),
                  );
                },
          ),
        );
    if (!mounted) return;
    await _loadProfile();
    if (!mounted) return;
    if (result == NoteFavoritesResult.goNotes) {
      widget.onOpenNotes?.call();
    }
  }

  Future<void> _loadLocalData() async {
    final username = await RenrenApi.getUsername();
    final avatarPath = await LocalStorage.get(profileAvatarLocalPathKey);
    PackageInfo? packageInfo;
    try {
      packageInfo = await PackageInfo.fromPlatform();
    } catch (_) {
      packageInfo = null;
    }
    if (!mounted) return;
    _renrenUsername.value = username;
    if (avatarPath is String && avatarPath.isNotEmpty && mounted) {
      setState(() => _avatarLocalPath = avatarPath);
    }
    if (packageInfo != null && packageInfo.version.isNotEmpty) {
      _versionName.value = 'v${packageInfo.version}';
    }
  }

  void scrollToTop() {
    if (!scrollController.hasClients) return;
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 560),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    _renrenUsername.dispose();
    _versionName.dispose();
    super.dispose();
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          backgroundColor: const Color(0xE6131A2D),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  Widget _avatar(
    User user,
    String displayName, {
    String headUrl = '',
    String? localPath,
    double size = 56,
    double radius = 19,
    double fontSize = 24,
  }) {
    final url = headUrl.trim().isNotEmpty ? headUrl : user.avatar_url;
    if (url != null && url.isNotEmpty && localPath != null) {
      final provider = ProfileAvatarCache.providerFor(localPath);
      if (provider != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image(
            image: provider,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _avatarLetter(
              displayName,
              size: size,
              radius: radius,
              fontSize: fontSize,
            ),
          ),
        );
      }
    }
    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _avatarLetter(
            displayName,
            size: size,
            radius: radius,
            fontSize: fontSize,
          ),
        ),
      );
    }
    return _avatarLetter(
      displayName,
      size: size,
      radius: radius,
      fontSize: fontSize,
    );
  }

  Widget _avatarLetter(
    String displayName, {
    double size = 56,
    double radius = 19,
    double fontSize = 24,
  }) {
    final letter = displayName.trim().isEmpty
        ? 'A'
        : displayName.trim().characters.first.toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: NoteColors.warmGradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.white.withAlpha(210),
          width: size >= 120 ? 4 : 2,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x331A163C),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ).copyWith(fontSize: fontSize),
      ),
    );
  }

  Future<void> _openAvatarPreview(
    BuildContext context,
    User user,
    String displayName, {
    String headUrl = '',
    String? localPath,
  }) {
    final enlarged = _avatar(
      user,
      displayName,
      headUrl: headUrl,
      localPath: localPath,
      size: 184,
      radius: 56,
      fontSize: 78,
    );
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭头像大图',
      barrierColor: const Color(0x9E0C1026),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final topInset = MediaQuery.paddingOf(dialogContext).top;
        return GestureDetector(
          key: const ValueKey<String>('avatar-preview-overlay'),
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(dialogContext).pop(),
          child: Material(
            color: Colors.transparent,
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(60),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x66000000),
                              blurRadius: 72,
                              offset: Offset(0, 34),
                            ),
                          ],
                        ),
                        child: enlarged,
                      ),
                      const SizedBox(height: 19),
                      Text(
                        displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '点击大图或蒙层任意位置关闭',
                        style: TextStyle(
                          color: Colors.white.withAlpha(174),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: topInset + 18,
                  right: 18,
                  child: IconButton(
                    tooltip: '关闭头像大图',
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withAlpha(33),
                      side: BorderSide(color: Colors.white.withAlpha(51)),
                      minimumSize: const Size(40, 40),
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 30,
                  child: Text(
                    '点击任意位置关闭',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withAlpha(148),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.88, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withAlpha(194),
              fontSize: 10.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, User user) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, topInset + 8, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          gradient: NoteColors.heroGradient,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x474C5BFF),
              blurRadius: 30,
              offset: Offset(0, 16),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -80,
              top: -95,
              child: Container(
                width: 220,
                height: 220,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[Color(0x38FFFFFF), Color(0x00FFFFFF)],
                    stops: <double>[0, 0.68],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ValueListenableBuilder<String?>(
                          valueListenable: _renrenUsername,
                          builder: (context, renrenUsername, _) {
                            final profile = _profile;
                            final name =
                                profile?.nickname.trim().isNotEmpty == true
                                ? profile!.nickname.trim()
                                : (user.name?.trim().isNotEmpty == true
                                      ? user.name!
                                      : (profile?.username.trim().isNotEmpty ==
                                                true
                                            ? profile!.username.trim()
                                            : (user.login?.trim().isNotEmpty ==
                                                      true
                                                  ? user.login!
                                                  : (renrenUsername ??
                                                        'admin'))));
                            final headUrl = profile?.headUrl ?? '';
                            final localPath =
                                headUrl.trim().isNotEmpty && _avatarLocalPath != null
                                ? _avatarLocalPath
                                : null;
                            return Row(
                              children: [
                                GestureDetector(
                                  key: const ValueKey<String>('my-avatar'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _openAvatarPreview(
                                    context,
                                    user,
                                    name,
                                    headUrl: headUrl,
                                    localPath: localPath,
                                  ),
                                  child: _avatar(
                                    user,
                                    name,
                                    headUrl: headUrl,
                                    localPath: localPath,
                                  ),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          height: 1.2,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '已加入 ${profile?.joinedDays ?? 1} 天 · 坚持学习中',
                                        style: TextStyle(
                                          color: Colors.white.withAlpha(204),
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: '编辑资料',
                        child: GestureDetector(
                          onTap: _openEditProfile,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(41),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withAlpha(64),
                              ),
                            ),
                            child: const Icon(
                              Icons.edit_outlined,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(33),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: Colors.white.withAlpha(56)),
                    ),
                    child: Row(
                      children: [
                        _stat('${_profile?.total ?? 0}', '篇笔记'),
                        Container(
                          width: 1,
                          height: 30,
                          color: Colors.white.withAlpha(41),
                        ),
                        _stat('${_profile?.streakDays ?? 0}', '连续天数'),
                        Container(
                          width: 1,
                          height: 30,
                          color: Colors.white.withAlpha(41),
                        ),
                        _stat('${_profile?.published ?? 0}', '已发布'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ProfileWeekStrip(checkins: _profile?.weeklyCheckins),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer(
      builder: (context, ref, _) {
        final palette = context.noteTheme;
        final themeData = ref.watch(appThemeStateProvider);
        final greyEnable = ref.watch(appGrepStateProvider);
        final forceFull = ref.watch(appForceFullScreenDetailStateProvider);
        final darkMode = themeData.brightness == Brightness.dark;

        return StoreBuilder<GSYState>(
          builder: (context, store) {
            final user = store.state.userInfo ?? User.empty();
            return ColoredBox(
              color: palette.background,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: NoteMetrics.contentMaxWidth,
                  ),
                  child: ListView(
                    controller: scrollController,
                    padding: EdgeInsets.zero,
                    children: [
                      _buildHeader(context, user),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 104),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FavoritesEntryCard(
                              count: _profile?.favoriteCount ?? 0,
                              onTap: _openFavorites,
                            ),
                            const SizedBox(height: 14),
                            SettingsSection(
                              label: '偏好设置',
                              children: [
                                SettingsRow(
                                  label: context.l10n.home_change_theme,
                                  icon: Icons.dark_mode_outlined,
                                  iconBackground: palette.primarySoft,
                                  iconColor: palette.primary,
                                  delegateTrailingTap: true,
                                  onTap: () {
                                    ref
                                        .read(appThemeStateProvider.notifier)
                                        .changeBrightness(!darkMode);
                                    LocalStorage.save(
                                      Config.THEME_COLOR,
                                      darkMode ? '0' : 'dark',
                                    );
                                  },
                                  trailing: NotePreferenceSwitch(
                                    value: darkMode,
                                    onChanged: (value) {
                                      ref
                                          .read(appThemeStateProvider.notifier)
                                          .changeBrightness(value);
                                      LocalStorage.save(
                                        Config.THEME_COLOR,
                                        value ? 'dark' : '0',
                                      );
                                    },
                                  ),
                                ),
                                SettingsRow(
                                  label: context.l10n.home_change_language,
                                  icon: Icons.public_rounded,
                                  iconBackground: palette.greenSoft,
                                  iconColor: palette.green,
                                  onTap: () =>
                                      CommonUtils.showLanguageDialog(ref),
                                  trailing: ValueChevron(
                                    value: _languageLabel(context),
                                  ),
                                ),
                                SettingsRow(
                                  label: context
                                      .l10n
                                      .home_force_full_screen_detail_title,
                                  icon: Icons.fullscreen_rounded,
                                  iconBackground: const Color(0xFFF2EDFF),
                                  iconColor: const Color(0xFF7B5CFF),
                                  delegateTrailingTap: true,
                                  onTap: () {
                                    ref
                                        .read(
                                          appForceFullScreenDetailStateProvider
                                              .notifier,
                                        )
                                        .change(!forceFull);
                                  },
                                  trailing: NotePreferenceSwitch(
                                    value: forceFull,
                                    onChanged: (value) {
                                      ref
                                          .read(
                                            appForceFullScreenDetailStateProvider
                                                .notifier,
                                          )
                                          .change(value);
                                    },
                                  ),
                                ),
                                SettingsRow(
                                  label: context.l10n.home_change_grey,
                                  icon: Icons.contrast_rounded,
                                  iconBackground: const Color(0xFFEEF1F8),
                                  iconColor: const Color(0xFF6A7492),
                                  delegateTrailingTap: true,
                                  onTap: () {
                                    ref
                                        .read(appGrepStateProvider.notifier)
                                        .changeGrey(!greyEnable);
                                  },
                                  trailing: NotePreferenceSwitch(
                                    value: greyEnable,
                                    onChanged: (value) {
                                      ref
                                          .read(appGrepStateProvider.notifier)
                                          .changeGrey(value);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SettingsSection(
                              label: '关于今日有进',
                              children: [
                                SettingsRow(
                                  label: context.l10n.home_check_update,
                                  icon: Icons.refresh_rounded,
                                  iconBackground: palette.greenSoft,
                                  iconColor: palette.green,
                                  onTap: () {
                                    AppUpdateService.checkManually(context);
                                  },
                                  trailing: const ValueChevron(value: '已是最新版本'),
                                ),
                                SettingsRow(
                                  label: context.l10n.home_about,
                                  icon: Icons.info_outline_rounded,
                                  iconBackground: palette.primarySoft,
                                  iconColor: palette.primary,
                                  onTap: () => _showMessage(context, '暂无关于'),
                                  onLongPress: () {
                                    NavigatorUtils.goDebugDataPage(context);
                                  },
                                  trailing: ValueListenableBuilder<String>(
                                    valueListenable: _versionName,
                                    builder: (context, version, _) =>
                                        ValueChevron(value: version),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: () => _confirmLogout(store),
                              child: Container(
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: palette.dangerSoft,
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(
                                    color: palette.danger.withAlpha(32),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.logout_rounded,
                                      color: palette.danger,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      context.l10n.login_out,
                                      style: TextStyle(
                                        color: palette.danger,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _languageLabel(BuildContext context) {
    switch (Localizations.localeOf(context).languageCode) {
      case 'en':
        return 'English';
      case 'ja':
        return '日本語';
      case 'ko':
        return '한국어';
      default:
        return '简体中文';
    }
  }

  Future<void> _confirmLogout(Store<GSYState> store) async {
    final palette = context.noteTheme;
    final confirmed = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '取消退出',
      barrierColor: const Color(0x7A0F1630),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return SafeArea(
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 340,
                margin: const EdgeInsets.symmetric(horizontal: 22),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x470F1636),
                      blurRadius: 48,
                      offset: Offset(0, 24),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '退出登录',
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '退出后，未发布的草稿仍保存在本机。确定要退出吗？',
                      style: TextStyle(
                        color: palette.subtext,
                        fontSize: 13.2,
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _LogoutDialogButton(
                            label: '取消',
                            onTap: () => Navigator.of(dialogContext).pop(false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _LogoutDialogButton(
                            label: '退出',
                            primary: true,
                            onTap: () => Navigator.of(dialogContext).pop(true),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
    if (confirmed == true && mounted) {
      store.dispatch(LogoutAction(context));
    }
  }
}

class _LogoutDialogButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool primary;

  const new({required this.label, required this.onTap, this.primary = false});

  @override
  Widget build(BuildContext context) {
    final button = Container(
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: primary ? null : const Color(0xFFF1F4FB),
        gradient: primary
            ? const LinearGradient(
                colors: <Color>[Color(0xFFFF9A55), Color(0xFFFF6B5C)],
              )
            : null,
        borderRadius: BorderRadius.circular(14),
        boxShadow: primary
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x40FF6A56),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: primary ? Colors.white : const Color(0xFF65708D),
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: button,
      ),
    );
  }
}
