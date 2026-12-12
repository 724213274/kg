import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gsy_github_app_flutter/common/config/config.dart';
import 'package:gsy_github_app_flutter/common/local/local_storage.dart';
import 'package:gsy_github_app_flutter/common/localization/extension.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/repositories/repos_repository.dart';
import 'package:gsy_github_app_flutter/common/style/gsy_style.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/common/utils/common_utils.dart';
import 'package:gsy_github_app_flutter/common/utils/navigator_utils.dart';
import 'package:gsy_github_app_flutter/model/user.dart';
import 'package:gsy_github_app_flutter/provider/app_state_provider.dart';
import 'package:gsy_github_app_flutter/redux/gsy_state.dart';
import 'package:gsy_github_app_flutter/redux/login_redux.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:redux/redux.dart';

import 'my_page_widgets.dart';

/// “我的”页：头像、本周记录、偏好设置和退出登录。
class MyPage extends StatefulWidget {
  const new({super.key});

  @override
  MyPageState createState() => MyPageState();
}

class MyPageState extends State<MyPage> with AutomaticKeepAliveClientMixin {
  final ScrollController scrollController = ScrollController();
  String? _renrenUsername;
  String _versionName = 'v1.0.0';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadLocalData();
  }

  Future<void> _loadLocalData() async {
    final username = await RenrenApi.getUsername();
    PackageInfo? packageInfo;
    try {
      packageInfo = await PackageInfo.fromPlatform();
    } catch (_) {
      packageInfo = null;
    }
    if (!mounted) return;
    setState(() {
      _renrenUsername = username;
      if (packageInfo != null && packageInfo.version.isNotEmpty) {
        _versionName = 'v${packageInfo.version}';
      }
    });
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
    super.dispose();
  }

  void _showAbout(BuildContext context) {
    NavigatorUtils.showGSYDialog(
      context: context,
      builder: (context) => AboutDialog(
        applicationName: context.l10n.app_name,
        applicationVersion: '${context.l10n.app_version}: $_versionName',
        applicationIcon: Image.asset(
          GSYICons.DEFAULT_USER_ICON,
          width: 50,
          height: 50,
        ),
        applicationLegalese: 'http://github.com/CarGuo',
      ),
    );
  }

  Widget _avatar(User user) {
    final fallback = Image.asset(
      GSYICons.DEFAULT_USER_ICON,
      width: 64,
      height: 64,
      fit: BoxFit.cover,
    );
    final url = user.avatar_url;
    if (url == null || url.isEmpty) return fallback;
    return Image.network(
      url,
      width: 64,
      height: 64,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }

  Widget _buildHeader(BuildContext context, User user) {
    final palette = context.noteTheme;
    final name = user.name?.trim().isNotEmpty == true
        ? user.name!
        : (user.login?.trim().isNotEmpty == true
              ? user.login!
              : (_renrenUsername ?? 'admin'));
    return Container(
      width: double.infinity,
      color: palette.header,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: NoteColors.porcelain.withAlpha(60)),
                ),
                child: ClipOval(child: _avatar(user)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: NoteColors.porcelain,
                        fontSize: 20,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '把每天的进步留下来',
                      style: TextStyle(
                        color: NoteColors.porcelain.withAlpha(175),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(height: 1, color: NoteColors.porcelain.withAlpha(40)),
          const SizedBox(height: 12),
          const ProfileWeekStrip(),
        ],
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
        final vibrationEnable = ref.watch(appVibrationStateProvider);
        final greyEnable = ref.watch(appGrepStateProvider);
        final forceFull = ref.watch(appForceFullScreenDetailStateProvider);
        final darkMode = themeData.brightness == Brightness.dark;

        return StoreBuilder<GSYState>(
          builder: (context, store) {
            final user = store.state.userInfo ?? User.empty();
            return ColoredBox(
              color: palette.background,
              child: SafeArea(
                bottom: false,
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    _buildHeader(context, user),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SettingsSection(
                            label: '偏好设置',
                            children: [
                              SettingsRow(
                                label: context.l10n.home_change_theme,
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
                                onTap: () =>
                                    CommonUtils.showLanguageDialog(ref),
                                trailing: ValueChevron(
                                  value: _languageLabel(context),
                                ),
                              ),
                              SettingsRow(
                                label: context.l10n.home_vibration,
                                delegateTrailingTap: true,
                                onTap: () {
                                  ref
                                      .read(appVibrationStateProvider.notifier)
                                      .changeVibration(!vibrationEnable);
                                },
                                trailing: NotePreferenceSwitch(
                                  value: vibrationEnable,
                                  onChanged: (value) {
                                    ref
                                        .read(
                                          appVibrationStateProvider.notifier,
                                        )
                                        .changeVibration(value);
                                  },
                                ),
                              ),
                              SettingsRow(
                                label: context
                                    .l10n
                                    .home_force_full_screen_detail_title,
                                delegateTrailingTap: true,
                                subtitle: context
                                    .l10n
                                    .home_force_full_screen_detail_subtitle,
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
                          const SizedBox(height: 24),
                          SettingsSection(
                            label: '关于进步笔记',
                            children: [
                              SettingsRow(
                                label: context.l10n.home_check_update,
                                onTap: () {
                                  ReposRepository.getNewsVersion(context, true);
                                },
                                trailing: const ValueChevron(value: '已是最新版本'),
                              ),
                              SettingsRow(
                                label: context.l10n.home_about,
                                onTap: () => _showAbout(context),
                                onLongPress: () {
                                  NavigatorUtils.goDebugDataPage(context);
                                },
                                trailing: ValueChevron(value: _versionName),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => _confirmLogout(store),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: NoteColors.graphite,
                                minimumSize: const Size.fromHeight(48),
                                side: const BorderSide(
                                  color: NoteColors.graphite,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    NoteMetrics.controlRadius,
                                  ),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              child: Text(context.l10n.login_out),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: palette.surface,
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actionsOverflowButtonSpacing: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border),
        ),
        title: const Text('退出登录'),
        titleTextStyle: TextStyle(
          color: palette.text,
          fontFamily: NoteTextStyles.sansFamily,
          fontSize: 17,
          height: 1.3,
          fontWeight: FontWeight.w700,
        ),
        content: const Text('确定退出登录？'),
        contentTextStyle: NoteTextStyles.summary.copyWith(
          color: palette.subtext,
          fontFamily: NoteTextStyles.sansFamily,
          fontSize: 15,
          height: 1.6,
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.text,
              side: BorderSide(color: palette.text),
              minimumSize: const Size(72, 40),
              textStyle: const TextStyle(
                fontFamily: NoteTextStyles.sansFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: palette.coral,
              foregroundColor: Colors.white,
              minimumSize: const Size(72, 40),
              textStyle: const TextStyle(
                fontFamily: NoteTextStyles.sansFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('退出'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      store.dispatch(LogoutAction(context));
    }
  }
}
