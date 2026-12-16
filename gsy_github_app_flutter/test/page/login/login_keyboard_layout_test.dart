import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gsy_github_app_flutter/page/login/login_page.dart';

void main() {
  testWidgets('键盘唤起后登录表单位置不变且输入框可正常聚焦', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetViewInsets();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pump(const Duration(milliseconds: 50));

    final cardFinder = find.byType(Card);
    final beforeKeyboard = tester.getRect(cardFinder);
    final scaffoldRect = tester.getRect(find.byType(Scaffold).first);

    expect(
      beforeKeyboard.center.dx,
      closeTo(scaffoldRect.center.dx, 0.5),
      reason: '登录表单应在页面水平居中',
    );
    expect(
      beforeKeyboard.center.dy,
      closeTo(scaffoldRect.center.dy, 0.5),
      reason: '登录表单应在页面垂直居中',
    );

    final captchaFieldCenter = tester.getCenter(find.byType(TextField).at(2));
    final captchaImageCenter = tester.getCenter(
      find.byKey(const ValueKey<String>('login-captcha-image')),
    );
    expect(
      (captchaFieldCenter.dy - captchaImageCenter.dy).abs(),
      lessThanOrEqualTo(0.5),
      reason: '验证码输入框和验证码图片应垂直居中对齐',
    );

    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pump();

    final afterKeyboard = tester.getRect(cardFinder);
    expect(afterKeyboard, beforeKeyboard);

    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.pump(const Duration(milliseconds: 50));
  });
}
