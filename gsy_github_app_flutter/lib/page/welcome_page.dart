import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/repositories/user_repository.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/common/utils/navigator_utils.dart';
import 'package:gsy_github_app_flutter/model/user.dart';
import 'package:gsy_github_app_flutter/page/app_version/app_update_service.dart';
import 'package:gsy_github_app_flutter/redux/gsy_state.dart';
import 'package:gsy_github_app_flutter/redux/login_redux.dart';
import 'package:gsy_github_app_flutter/redux/user_redux.dart';
import 'package:redux/redux.dart';

/// 品牌启动页：渐变光晕、应用图标浮动、轨道旋转和流光加载动效。
class WelcomePage extends ConsumerStatefulWidget {
  static const String sName = '/';

  const new({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage>
    with TickerProviderStateMixin {
  late final AnimationController _orbitController;
  late final AnimationController _floatController;
  late final AnimationController _progressController;
  bool _hadInit = false;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _floatController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hadInit) return;
    _hadInit = true;
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 3500), () async {
        if (!mounted) return;
        final Store<GSYState> store = StoreProvider.of<GSYState>(context);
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
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StoreBuilder<GSYState>(
      builder: (context, store) {
        return Material(
          color: const Color(0xFF2632D8),
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: NoteColors.heroGradient),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _SplashBackdrop(rotation: _orbitController),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxHeight < 680;
                      return Column(
                        children: [
                          Expanded(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 26,
                                  vertical: compact ? 10 : 28,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildIcon(compact),
                                    SizedBox(height: compact ? 18 : 30),
                                    _kicker(),
                                    SizedBox(height: compact ? 11 : 15),
                                    const Text(
                                      '进步笔记',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 34,
                                        height: 1.22,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 2.6,
                                        fontFamily: NoteTextStyles.sansFamily,
                                        shadows: <Shadow>[
                                          Shadow(
                                            color: Color(0x33080A2E),
                                            blurRadius: 24,
                                            offset: Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '把每一次认真，都留在今天',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white.withAlpha(194),
                                        fontSize: 13,
                                        height: 1.7,
                                        letterSpacing: 0.5,
                                        fontFamily: NoteTextStyles.sansFamily,
                                      ),
                                    ),
                                    SizedBox(height: compact ? 24 : 38),
                                    _progressBar(),
                                    const SizedBox(height: 10),
                                    Text(
                                      '正在整理你的学习节奏…',
                                      style: TextStyle(
                                        color: Colors.white.withAlpha(158),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.4,
                                        fontFamily: NoteTextStyles.sansFamily,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(28, 0, 28, 22),
                            child: Row(
                              children: [
                                Text(
                                  '记录 · 复盘 · 进步',
                                  style: TextStyle(
                                    color: Colors.white.withAlpha(154),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.35,
                                    fontFamily: NoteTextStyles.sansFamily,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(20),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.white.withAlpha(41),
                                    ),
                                  ),
                                  child: Text(
                                    'v1.0.2',
                                    style: TextStyle(
                                      color: Colors.white.withAlpha(158),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: NoteTextStyles.sansFamily,
                                    ),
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIcon(bool compact) {
    final size = compact ? 104.0 : 132.0;
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        final dy = -6 + (_floatController.value * 12);
        final angle = -0.018 + (_floatController.value * 0.036);
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(angle: angle, child: child),
        );
      },
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.zero,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(compact ? 29 : 36),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x5C090C36),
              blurRadius: 68,
              offset: Offset(0, 30),
            ),
            BoxShadow(
              color: Color(0x22FFFFFF),
              blurRadius: 0,
              spreadRadius: 7,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          'static/images/app_icon_v14.png',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => DecoratedBox(
            decoration: const BoxDecoration(gradient: NoteColors.heroGradient),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: compact ? 48 : 60,
            ),
          ),
        ),
      ),
    );
  }

  Widget _kicker() {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(36),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withAlpha(51)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFFFB36B),
              shape: BoxShape.circle,
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x33FFB36B),
                  blurRadius: 0,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Text(
            '今日有进 · 每天进步一点点',
            style: TextStyle(
              color: Colors.white.withAlpha(232),
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              fontFamily: NoteTextStyles.sansFamily,
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        width: 162,
        height: 4,
        color: Colors.white.withAlpha(46),
        child: AnimatedBuilder(
          animation: _progressController,
          builder: (context, child) {
            final left = -120 + (_progressController.value * 310);
            return Stack(
              children: [
                Positioned(
                  left: left,
                  top: 0,
                  bottom: 0,
                  width: 112,
                  child: child!,
                ),
              ],
            );
          },
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  Color(0xFFFFB56B),
                  Color(0xFFFFF3DA),
                  Color(0xFFFFFFFF),
                ],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Color(0xCCFFCF96),
                  blurRadius: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashBackdrop extends StatelessWidget {
  final Animation<double> rotation;

  const new({required this.rotation});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            right: -120,
            top: -100,
            child: Container(
              width: 390,
              height: 390,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[Color(0x40FFFFFF), Color(0x00FFFFFF)],
                  stops: <double>[0, 0.68],
                ),
              ),
            ),
          ),
          Positioned(
            left: -150,
            bottom: -96,
            child: Container(
              width: 340,
              height: 340,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[Color(0x4DFF905B), Color(0x00FF905B)],
                  stops: <double>[0, 0.68],
                ),
              ),
            ),
          ),
          Center(
            child: RotationTransition(
              turns: rotation,
              child: SizedBox(
                width: 330,
                height: 330,
                child: CustomPaint(painter: _SplashOrbitPainter()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashOrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withAlpha(30);
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withAlpha(42);
    canvas.drawCircle(center, size.shortestSide / 2, outer);
    canvas.drawCircle(center, size.shortestSide * 0.34, inner);

    final dashPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withAlpha(38);
    final radius = size.shortestSide / 2;
    const dashCount = 44;
    for (var index = 0; index < dashCount; index += 1) {
      final start = (index / dashCount) * 6.28318530718;
      final end = start + 0.035;
      final path = Path()
        ..arcTo(
          Rect.fromCircle(center: center, radius: radius),
          start,
          end - start,
          false,
        );
      canvas.drawPath(path, dashPaint);
    }
    canvas.drawCircle(
      Offset(center.dx, center.dy - radius),
      3.2,
      Paint()..color = const Color(0xCCFFD2A1),
    );
  }

  @override
  bool shouldRepaint(covariant _SplashOrbitPainter oldDelegate) => false;
}
