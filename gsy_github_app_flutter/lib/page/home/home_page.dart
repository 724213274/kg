import 'package:universal_io/universal_io.dart';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:gsy_github_app_flutter/common/localization/extension.dart';
import 'package:gsy_github_app_flutter/common/style/gsy_adaptive_shell.dart';
import 'package:gsy_github_app_flutter/common/style/gsy_style.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/page/my_page.dart';
import 'package:gsy_github_app_flutter/page/note/note_page.dart';
import 'package:gsy_github_app_flutter/page/home/widget/note_bottom_bar.dart';
import 'package:gsy_github_app_flutter/widget/gsy_tabbar_widget.dart';
import 'package:gsy_github_app_flutter/widget/gsy_title_bar.dart';

/// 主页
/// Created by guoshuyu
/// Date: 2018-07-16
class HomePage extends StatefulWidget {
  static const String sName = "home";

  const new({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<NotePageState> noteKey = GlobalKey();
  final GlobalKey<MyPageState> myKey = GlobalKey();

  /// 不退出
  _dialogExitApp(BuildContext context) async {
    ///如果是 android 回到桌面
    if (Platform.isAndroid) {
      AndroidIntent intent = const AndroidIntent(
        action: 'android.intent.action.MAIN',
        category: "android.intent.category.HOME",
      );
      await intent.launch();
    }
  }

  _renderTab(icon, text) {
    return Tab(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[Icon(icon, size: 16.0), Text(text)],
      ),
    );
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    List<Widget> tabs = [
      _renderTab(GSYICons.MAIN_DT, '笔记'),
      _renderTab(GSYICons.MAIN_MY, context.l10n.home_my),
    ];

    // rail 入口用 GSY 抽象的 GSYAdaptiveDestination，具体渲染成
    // Material NavigationRail / 第三方 adaptive shell / Cupertino 侧栏由
    // GSYAdaptiveNavigation 注入的 delegate 决定，页面本身不感知。
    final List<GSYAdaptiveDestination> railDestinations = [
      const GSYAdaptiveDestination(icon: Icons.menu_book_outlined, label: '笔记'),
      GSYAdaptiveDestination(
        icon: Icons.person_outline_rounded,
        label: context.l10n.home_my,
      ),
    ];

    PreferredSizeWidget? appBarBuilder(BuildContext context, int index) {
      if (index == 1) return null;
      final palette = context.noteTheme;
      return AppBar(
        backgroundColor: palette.header,
        elevation: 0,
        title: GSYTitleBar(
          '你今天又进步了一点点',
          titleStyle: NoteTextStyles.chromeTitle,
          rightWidget: InkWell(
            onTap: () => noteKey.currentState?.toggleSearch(),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.search_rounded,
                color: NoteColors.porcelain,
                size: 28,
              ),
            ),
          ),
        ),
      );
    }

    ///增加返回按键监听
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        // P2 §2 修复（2026-09-03）：双栏 Master-Detail 模式下若 detail 栈里有
        // push 出去的页面（如 RepositoryDetailPage），系统 back 应先弹一层
        // detail，退回 GSYTwoPaneDetailPlaceholder，而不是直接把 HomePage 送到
        // 桌面。单栏 / compact 下 detailNavigatorKey 未挂载或栈为空，
        // canPop 会返回 false，走原本的 _dialogExitApp 行为，兼容既有体验。
        final detailNav =
            GSYAdaptiveNavigation.instance.detailNavigatorKey.currentState;
        if (detailNav != null && detailNav.canPop()) {
          detailNav.pop();
          return;
        }
        _dialogExitApp(context);
      },
      child: GSYTabBarWidget(
        type: TabType.bottom,
        useIndexedStack: true,
        // shell 顶层 host：dispose 时清 detail 栈，防御 logout / relogin
        // 快速切换场景下 GlobalKey reparent 到新树可能残留的栈。
        // 语义与副作用详见 [GSYTabBarWidget.clearDetailStackOnDispose]。
        clearDetailStackOnDispose: true,
        tabItems: tabs,
        tabViews: [
          NotePage(key: noteKey),
          MyPage(key: myKey),
        ],
        railDestinations: railDestinations,
        onDoublePress: (index) {
          switch (index) {
            case 0:
              noteKey.currentState?.scrollToTop();
              break;
            case 1:
              myKey.currentState?.scrollToTop();
              break;
          }
        },
        backgroundColor: GSYColors.primarySwatch,
        indicatorColor: NoteColors.graphite,
        bottomBarBackgroundColor: NoteColors.paper,
        tabBarLabelColor: NoteColors.graphite,
        tabBarUnselectedLabelColor: NoteColors.slate,
        appBarBuilder: appBarBuilder,
        bottomBarBuilder: (context, index, onTap, onDoubleTap) => NoteBottomBar(
          selectedIndex: index,
          onTap: onTap,
          onDoubleTap: onDoubleTap,
        ),
        title: GSYTitleBar(
          '你今天又进步了一点点',
          titleStyle: NoteTextStyles.chromeTitle,
          rightWidget: InkWell(
            onTap: () => noteKey.currentState?.toggleSearch(),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.search_rounded,
                color: NoteColors.porcelain,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
