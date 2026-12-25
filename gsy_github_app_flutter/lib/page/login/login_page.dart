import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:gsy_github_app_flutter/common/local/local_storage.dart';
import 'package:gsy_github_app_flutter/common/net/renren_api.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:gsy_github_app_flutter/common/toast.dart';
import 'package:gsy_github_app_flutter/model/user.dart';
import 'package:gsy_github_app_flutter/redux/gsy_state.dart';
import 'package:gsy_github_app_flutter/redux/login_redux.dart';
import 'package:gsy_github_app_flutter/redux/user_redux.dart';

/// Renren Admin login for the browser/mobile build.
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
  static const String _rememberKey = 'note_login_remember';
  static const String _savedUsernameKey = 'note_login_username';
  static const String _savedPasswordKey = 'note_login_password';

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _captchaController = TextEditingController();
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _captchaFocus = FocusNode();
  final _usernameFieldKey = GlobalKey();
  final _passwordFieldKey = GlobalKey();
  final _captchaFieldKey = GlobalKey();

  late String _uuid;
  Future<Uint8List?>? _captchaFuture;
  bool _loading = false;
  String? _error;
  bool _obscurePassword = true;
  bool _rememberPassword = true;
  bool _keyboardOpen = false;

  @override
  void initState() {
    super.initState();
    _uuid = RenrenApi.newUuid();
    _captchaFuture = RenrenApi.fetchCaptcha(_uuid);
    _usernameFocus.addListener(_onFocusChange);
    _passwordFocus.addListener(_onFocusChange);
    _captchaFocus.addListener(_onFocusChange);
    _restoreRememberedCredentials();
  }

  @override
  void dispose() {
    _usernameFocus.removeListener(_onFocusChange);
    _passwordFocus.removeListener(_onFocusChange);
    _captchaFocus.removeListener(_onFocusChange);
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    _captchaFocus.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _captchaController.dispose();
    super.dispose();
  }

  Future<void> _restoreRememberedCredentials() async {
    try {
      final remember = await LocalStorage.get(_rememberKey);
      final username = await LocalStorage.get(_savedUsernameKey);
      final password = await LocalStorage.get(_savedPasswordKey);
      if (!mounted) return;
      if (remember == 'false') {
        setState(() => _rememberPassword = false);
        return;
      }
      if (username is String && username.isNotEmpty) {
        _usernameController.text = username;
      }
      if (password is String && password.isNotEmpty) {
        _passwordController.text = password;
      }
      if (remember == 'true' || username != null || password != null) {
        if (mounted) setState(() => _rememberPassword = true);
      }
    } catch (_) {
      // Local storage is optional; login remains fully usable without it.
    }
  }

  Future<void> _persistRemembered(String username, String password) async {
    try {
      if (_rememberPassword) {
        await LocalStorage.save(_rememberKey, 'true');
        await LocalStorage.save(_savedUsernameKey, username);
        await LocalStorage.save(_savedPasswordKey, password);
      } else {
        await LocalStorage.save(_rememberKey, 'false');
        await LocalStorage.remove(_savedUsernameKey);
        await LocalStorage.remove(_savedPasswordKey);
      }
    } catch (_) {
      // Ignore storage failures; never block a successful login.
    }
  }

  void _onFocusChange() {
    FocusNode? focusedNode;
    for (final node in <FocusNode>[
      _usernameFocus,
      _passwordFocus,
      _captchaFocus,
    ]) {
      if (node.hasFocus) {
        focusedNode = node;
        break;
      }
    }
    final open = focusedNode != null;
    if (open != _keyboardOpen) {
      setState(() => _keyboardOpen = open);
    }
    if (focusedNode == null) return;
    final targetKey = focusedNode == _usernameFocus
        ? _usernameFieldKey
        : focusedNode == _passwordFocus
        ? _passwordFieldKey
        : _captchaFieldKey;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = targetKey.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          alignment: 0.42,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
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
    if (captcha.length != 5) {
      setState(() => _error = '请输入 5 位验证码');
      return;
    }

    FocusScope.of(context).unfocus();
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
      await _persistRemembered(username, password);
      if (!mounted) return;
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

  void _toggleRemember() {
    setState(() => _rememberPassword = !_rememberPassword);
    if (!_rememberPassword) {
      LocalStorage.remove(_savedUsernameKey);
      LocalStorage.remove(_savedPasswordKey);
      LocalStorage.save(_rememberKey, 'false');
    }
  }

  InputDecoration _controlDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    final palette = context.noteTheme;
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: palette.background,
      hintText: hint,
      hintStyle: TextStyle(
        color: palette.textMuted,
        fontSize: 13.8,
        fontWeight: FontWeight.w400,
      ),
      prefixIcon: Icon(icon, size: 17, color: palette.textMuted),
      prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 44),
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      contentPadding: const EdgeInsets.only(top: 13, bottom: 12, right: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: palette.primary.withAlpha(122)),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      counterText: '',
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF59627E),
          fontSize: 11.8,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _rememberRow(NoteThemeData palette) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        key: const ValueKey<String>('login-remember-password'),
        behavior: HitTestBehavior.opaque,
        onTap: _toggleRemember,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: _rememberPassword ? palette.primary : palette.surface,
                  borderRadius: BorderRadius.circular(5.5),
                  border: Border.all(
                    color: _rememberPassword
                        ? palette.primary
                        : const Color(0xFFD5DBEA),
                    width: 1.5,
                  ),
                  boxShadow: _rememberPassword
                      ? const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x3D4C5BFF),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 140),
                  opacity: _rememberPassword ? 1 : 0,
                  child: const Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '记住密码',
                style: TextStyle(
                  color: palette.subtext,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '下次自动填充',
                style: TextStyle(color: palette.textMuted, fontSize: 10.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _captchaImage(NoteThemeData palette) {
    return InkWell(
      key: const ValueKey<String>('login-captcha-image'),
      onTap: _refreshCaptcha,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: 122,
        height: 44,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: <Color>[Color(0xFFEEF0FF), Color(0xFFF6F0FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: const Color(0xFFE4E8F4)),
          borderRadius: BorderRadius.circular(13),
        ),
        child: FutureBuilder<Uint8List?>(
          future: _captchaFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: palette.primary,
                  ),
                ),
              );
            }
            final bytes = snapshot.data;
            if (bytes == null) {
              return Center(
                child: Text(
                  '点击刷新',
                  style: TextStyle(
                    color: palette.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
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

  Widget _loginButton(NoteThemeData palette) {
    return GestureDetector(
      onTap: _loading ? null : _login,
      child: Container(
        height: 46,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: NoteColors.primaryGradient,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x474C5BFF),
              blurRadius: 22,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: _loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 17,
                    color: Colors.white,
                  ),
                  SizedBox(width: 7),
                  Text(
                    '登录',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: palette.background,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFFEEF0FF),
                Color(0xFFF4F6FC),
                Color(0xFFFFF1E8),
              ],
              stops: <double>[0, 0.45, 1],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -110,
                top: -70,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: <Color>[Color(0x387B5CFF), Color(0x007B5CFF)],
                      stops: <double>[0, 0.68],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -120,
                bottom: -70,
                child: Container(
                  width: 230,
                  height: 230,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: <Color>[Color(0x33FF8A4C), Color(0x00FF8A4C)],
                      stops: <double>[0, 0.68],
                    ),
                  ),
                ),
              ),
              SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    0,
                    18,
                    24 + viewInsets.bottom,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: _keyboardOpen
                                ? Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      6,
                                      16,
                                      6,
                                      4,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '登录进步笔记',
                                        style: TextStyle(
                                          color: palette.primary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  )
                                : Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      6,
                                      topInset > 24 ? 12 : 24,
                                      6,
                                      8,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            boxShadow: const <BoxShadow>[
                                              BoxShadow(
                                                color: Color(0x474C5BFF),
                                                blurRadius: 22,
                                                offset: Offset(0, 10),
                                              ),
                                            ],
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: Image.asset(
                                            'static/images/app_icon_v14.png',
                                            width: 42,
                                            height: 42,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                  Icons.auto_awesome_rounded,
                                                  color: Colors.white,
                                                  size: 22,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          '欢迎回来',
                                          style: TextStyle(
                                            color: palette.text,
                                            fontSize: 23,
                                            height: 1.3,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: -0.4,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '登录进步笔记，继续记录今天的进步',
                                          style: TextStyle(
                                            color: palette.subtext,
                                            fontSize: 12,
                                            height: 1.6,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                          AnimatedPadding(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: EdgeInsets.only(
                              top: _keyboardOpen ? 10 : 12,
                            ),
                            child: Container(
                              key: const ValueKey<String>('login-card'),
                              padding: const EdgeInsets.fromLTRB(
                                15,
                                16,
                                15,
                                15,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(240),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withAlpha(242),
                                ),
                                boxShadow: const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x1A273859),
                                    blurRadius: 40,
                                    offset: Offset(0, 18),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(
                                    key: _usernameFieldKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _fieldLabel('账号'),
                                        TextField(
                                          controller: _usernameController,
                                          focusNode: _usernameFocus,
                                          enabled: !_loading,
                                          textInputAction: TextInputAction.next,
                                          onSubmitted: (_) =>
                                              _passwordFocus.requestFocus(),
                                          style: TextStyle(
                                            color: palette.text,
                                            fontSize: 13.8,
                                          ),
                                          decoration: _controlDecoration(
                                            hint: '请输入用户名/手机号',
                                            icon: Icons.person_outline_rounded,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    key: _passwordFieldKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _fieldLabel('密码'),
                                        TextField(
                                          controller: _passwordController,
                                          focusNode: _passwordFocus,
                                          enabled: !_loading,
                                          obscureText: _obscurePassword,
                                          textInputAction: TextInputAction.next,
                                          onSubmitted: (_) =>
                                              _captchaFocus.requestFocus(),
                                          style: TextStyle(
                                            color: palette.text,
                                            fontSize: 13.8,
                                          ),
                                          decoration: _controlDecoration(
                                            hint: '请输入密码',
                                            icon: Icons.lock_outline_rounded,
                                            suffix: IconButton(
                                              tooltip: _obscurePassword
                                                  ? '显示密码'
                                                  : '隐藏密码',
                                              onPressed: () => setState(
                                                () => _obscurePassword =
                                                    !_obscurePassword,
                                              ),
                                              icon: Icon(
                                                _obscurePassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                          .visibility_off_outlined,
                                                size: 17,
                                                color: palette.textMuted,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  _rememberRow(palette),
                                  const SizedBox(height: 4),
                                  Container(
                                    key: _captchaFieldKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _fieldLabel('验证码'),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: SizedBox(
                                                height: 44,
                                                child: TextField(
                                                  controller:
                                                      _captchaController,
                                                  focusNode: _captchaFocus,
                                                  enabled: !_loading,
                                                  maxLength: 5,
                                                  textCapitalization:
                                                      TextCapitalization
                                                          .characters,
                                                  textInputAction:
                                                      TextInputAction.done,
                                                  onSubmitted: (_) => _login(),
                                                  style: TextStyle(
                                                    color: palette.text,
                                                    fontSize: 13.8,
                                                  ),
                                                  decoration: _controlDecoration(
                                                    hint: '请输入 5 位验证码',
                                                    icon: Icons
                                                        .verified_user_outlined,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            _captchaImage(palette),
                                          ],
                                        ),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: GestureDetector(
                                            onTap: _refreshCaptcha,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                top: 4,
                                              ),
                                              child: Text(
                                                '看不清？点击图片刷新',
                                                style: TextStyle(
                                                  color: palette.textMuted,
                                                  fontSize: 10.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (_error != null) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      _error!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: palette.danger,
                                        fontSize: 12.3,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  _loginButton(palette),
                                ],
                              ),
                            ),
                          ),
                          if (!_keyboardOpen)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text.rich(
                                TextSpan(
                                  style: TextStyle(
                                    color: palette.textMuted,
                                    fontSize: 11,
                                  ),
                                  children: [
                                    const TextSpan(text: '还没有账号？'),
                                    TextSpan(
                                      text: '请联系管理员开通',
                                      style: TextStyle(
                                        color: palette.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
