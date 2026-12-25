import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/login/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('登录卡片居中、验证码对齐，聚焦后折叠品牌区且不溢出', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetViewInsets();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pump(const Duration(milliseconds: 50));

    final cardFinder = find.byKey(const ValueKey<String>('login-card'));
    final beforeKeyboard = tester.getRect(cardFinder);
    final scaffoldRect = tester.getRect(find.byType(Scaffold).first);
    expect(
      beforeKeyboard.center.dx,
      closeTo(scaffoldRect.center.dx, 0.5),
      reason: '登录卡片应在页面水平居中',
    );
    expect(find.text('记住密码'), findsOneWidget);
    expect(find.text('账号由管理员开通'), findsNothing);
    expect(find.text('看不清？点击图片刷新'), findsOneWidget);

    final captchaFieldCenter = tester.getCenter(find.byType(TextField).at(2));
    final captchaImageCenter = tester.getCenter(
      find.byKey(const ValueKey<String>('login-captcha-image')),
    );
    expect(
      (captchaFieldCenter.dy - captchaImageCenter.dy).abs(),
      lessThanOrEqualTo(0.5),
      reason: '验证码输入框和验证码图片应垂直居中对齐',
    );
    final passwordCenter = tester.getCenter(find.byType(TextField).at(1));
    final captchaRight = tester.getRect(
      find.byKey(const ValueKey<String>('login-captcha-image')),
    );
    final passwordRight = tester.getRect(find.byType(TextField).at(1));
    expect(
      (captchaRight.right - passwordRight.right).abs(),
      lessThanOrEqualTo(1),
      reason: '验证码图片右边缘应与上方密码输入框右边缘对齐',
    );
    expect(passwordCenter.dy, lessThan(captchaFieldCenter.dy));

    final usernameIconX = tester
        .getCenter(find.byIcon(Icons.person_outline_rounded))
        .dx;
    final passwordIconX = tester
        .getCenter(find.byIcon(Icons.lock_outline_rounded))
        .dx;
    final captchaIconX = tester
        .getCenter(find.byIcon(Icons.verified_user_outlined))
        .dx;
    expect(
      captchaIconX,
      closeTo(usernameIconX, 0.5),
      reason: '验证码输入框图标应与账号图标左对齐',
    );
    expect(
      captchaIconX,
      closeTo(passwordIconX, 0.5),
      reason: '验证码输入框图标应与密码图标左对齐',
    );

    tester.view.viewInsets = const FakeViewPadding(bottom: 780);
    await tester.pumpAndSettle();
    final afterKeyboard = tester.getRect(cardFinder);
    expect(afterKeyboard.width, closeTo(beforeKeyboard.width, 0.5));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(TextField).first);
    await tester.pump(const Duration(milliseconds: 260));
    expect(tester.testTextInput.isVisible, isTrue);
    expect(find.text('欢迎回来'), findsNothing);
    expect(find.text('登录进步笔记'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
