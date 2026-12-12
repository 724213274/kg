import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Browser-safe explanation page for the native GitHub OAuth flow.
class LoginWebView extends StatelessWidget {
  final String url;
  final String title;

  const LoginWebView(this.url, this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.public, size: 56),
              const SizedBox(height: 16),
              Text(
                'Web 版暂不支持 GitHub OAuth 登录',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Text(
                '请返回并使用游客浏览查看公开仓库。GitHub 移动端 OAuth 回调依赖自定义协议，浏览器无法完成同样的握手。',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('返回游客浏览'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => launchUrl(
                  Uri.parse(url),
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(Icons.open_in_new),
                label: const Text('在浏览器打开 GitHub 登录'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
