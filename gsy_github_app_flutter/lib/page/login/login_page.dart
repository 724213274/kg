import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/style/gsy_style.dart';
import 'package:gsy_github_app_flutter/common/toast.dart';
import 'package:gsy_github_app_flutter/model/user.dart';
import 'package:gsy_github_app_flutter/redux/gsy_state.dart';
import 'package:gsy_github_app_flutter/redux/login_redux.dart';
import 'package:gsy_github_app_flutter/redux/user_redux.dart';
import 'package:gsy_github_app_flutter/widget/animated_background.dart';
import 'package:gsy_github_app_flutter/widget/particle/particle_widget.dart';

/// Renren Admin login for the browser build.
///
/// Endpoint: POST /renren-admin/login
/// Payload: username + password + captcha + uuid
/// Success: data = { token, expire }
class LoginPage extends StatefulWidget {
  static const String sName = 'login';

  const new({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _captchaController = TextEditingController();

  late String _uuid;
  Future<Uint8List?>? _captchaFuture;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _uuid = RenrenApi.newUuid();
    _captchaFuture = RenrenApi.fetchCaptcha(_uuid);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _captchaController.dispose();
    super.dispose();
  }

  void _refreshCaptcha({bool clearError = true}) {
    setState(() {
      _uuid = RenrenApi.newUuid();
      _captchaFuture = RenrenApi.fetchCaptcha(_uuid);
      _captchaController.clear();
      if (clearError) _error = null;
    });
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final captcha = _captchaController.text.trim();

    if (username.isEmpty || password.isEmpty || captcha.isEmpty) {
      setState(() => _error = '用户名、密码和验证码不能为空');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final result = await RenrenApi.login(
      username: username,
      password: password,
      captcha: captcha,
      uuid: _uuid,
    );
    if (!mounted) return;

    setState(() => _loading = false);
    if (result.success) {
      final user = User.empty();
      user.login = username;
      user.name = username;
      final store = StoreProvider.of<GSYState>(context);
      store.dispatch(UpdateUserAction(user));
      store.dispatch(LoginSuccessAction(context, true));
      return;
    }

    final message = result.msg.isEmpty ? '登录失败，请检查账号或验证码' : result.msg;
    setState(() => _error = message);
    showToast(message);
    _refreshCaptcha(clearError: false);
  }

  Widget _captchaImage() {
    return InkWell(
      key: const ValueKey<String>('login-captcha-image'),
      onTap: _refreshCaptcha,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 120,
        height: 50,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black12),
          borderRadius: BorderRadius.circular(6),
          color: Colors.white,
        ),
        child: FutureBuilder<Uint8List?>(
          future: _captchaFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }
            final bytes = snapshot.data;
            if (bytes == null) {
              return const Center(child: Text('点击刷新'));
            }
            return Image.memory(
              bytes,
              fit: BoxFit.contain,
              gaplessPlayback: true,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        color: Theme.of(context).primaryColor,
        child: Stack(
          children: [
            const Positioned.fill(child: AnimatedBackground()),
            const Positioned.fill(child: ParticlesWidget(30)),
            Positioned.fill(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 16, 26, 16),
                  child: Align(
                    alignment: Alignment.center,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: SizedBox(
                        width: double.infinity,
                        child: Card(
                          elevation: 6,
                          color: GSYColors.cardWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 30, 28, 22),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // const Image(
                                //   image: AssetImage(GSYICons.DEFAULT_USER_ICON),
                                //   width: 78,
                                //   height: 78,
                                // ),
                                const SizedBox(height: 12),
                                const Text(
                                  '笔记上传系统',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                // const Text(
                                //   '使用 Renren Admin 账号登录',
                                //   style: TextStyle(color: GSYColors.subTextColor),
                                // ),
                                const SizedBox(height: 22),
                                TextField(
                                  controller: _usernameController,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: '用户名',
                                    prefixIcon: Icon(Icons.person_outline),
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 12,
                                    ), // 调整这里
                                  ),
                                ),
                                const SizedBox(height: 14),
                                TextField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: '密码',
                                    prefixIcon: Icon(Icons.lock_outline),
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 12,
                                    ), // 调整这里
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _captchaController,
                                        textInputAction: TextInputAction.done,
                                        onSubmitted: (_) => _login(),
                                        decoration: const InputDecoration(
                                          labelText: '验证码',
                                          prefixIcon: Icon(
                                            Icons.verified_user_outlined,
                                          ),
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(
                                            vertical: 14,
                                            horizontal: 12,
                                          ), // 调整这里
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    _captchaImage(),
                                  ],
                                ),
                                // const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: _refreshCaptcha,
                                    child: const Text('看不清？点击图片刷新'),
                                  ),
                                ),
                                if (_error != null) ...[
                                  // const SizedBox(height: 4),
                                  Text(
                                    _error!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ],
                                // const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: FilledButton(
                                    onPressed: _loading ? null : _login,
                                    child: _loading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text('登录'),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                // Text(
                                //   '后端：${RenrenApi.baseUrl}',
                                //   textAlign: TextAlign.center,
                                //   style: const TextStyle(
                                //     fontSize: 11,
                                //     color: GSYColors.subTextColor,
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
