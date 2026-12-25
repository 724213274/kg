import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ConsumerState, ConsumerStatefulWidget;

import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/repositories/user_repository.dart';
import 'package:gsy_github_app_flutter/redux/gsy_state.dart';
import 'package:gsy_github_app_flutter/common/style/gsy_style.dart';
import 'package:gsy_github_app_flutter/common/utils/navigator_utils.dart';
import 'package:gsy_github_app_flutter/model/user.dart';
import 'package:gsy_github_app_flutter/page/app_version/app_update_service.dart';
import 'package:gsy_github_app_flutter/redux/login_redux.dart';
import 'package:gsy_github_app_flutter/redux/user_redux.dart';
import 'package:gsy_github_app_flutter/widget/diff_scale_text.dart';
import 'package:gsy_github_app_flutter/widget/mole_widget.dart';
import 'package:redux/redux.dart';

/// 欢迎页
/// Created by guoshuyu
/// Date: 2018-07-16

class WelcomePage extends ConsumerStatefulWidget {
  static const String sName = "/";

  const new({super.key});

  @override
  _WelcomePageState createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  bool hadInit = false;

  String text = "";
  double fontSize = 76;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (hadInit) {
      return;
    }
    hadInit = true;

    ///防止多次进入
    Store<GSYState> store = StoreProvider.of(context);
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        text = "Welcome";
        fontSize = 60;
      });
    });
    Future.delayed(const Duration(seconds: 1, milliseconds: 500), () {
      setState(() {
        text = "今日有进";
        fontSize = 60;
      });
    });
    Future.delayed(const Duration(seconds: 3, milliseconds: 500), () async {
      // Keep theme/local initialization, but Renren token decides the entry.
      try {
        await UserRepository.initUserInfo(store, ref);
      } catch (_) {
        // A missing GitHub profile must not block Renren login.
      }
      if (!mounted) return;
      await AppUpdateService.checkOnStartup(context);
      if (!mounted) return;
      final token = await RenrenApi.getToken();
      if (!mounted) return;
      if (token != null) {
        final username = await RenrenApi.getUsername() ?? 'user';
        if (!mounted) return;
        final user = User.empty();
        user.login = username;
        user.name = username;
        store.dispatch(UpdateUserAction(user));
        store.dispatch(LoginSuccessAction(context, true));
      } else {
        NavigatorUtils.goLogin(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return StoreBuilder<GSYState>(
      builder: (context, store) {
        return Material(
          child: Container(
            color: GSYColors.white,
            child: Stack(
              children: <Widget>[
                const Center(
                  child: Image(image: AssetImage('static/images/welcome.png')),
                ),
                Align(
                  alignment: const Alignment(0.0, 0.3),
                  child: DiffScaleText(
                    text: text,
                    textStyle: const TextStyle(fontFamily: 'Akronim').copyWith(
                      color: GSYColors.primaryDarkValue,
                      fontSize: fontSize,
                    ),
                  ),
                ),
                const Align(alignment: Alignment(0.0, 0.8), child: Mole()),
                Align(
                  alignment: const Alignment(0.0, .9),
                  child: Icon(
                    Icons.flutter_dash,
                    size: 80,
                    color: GSYColors.primaryDarkValue,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
