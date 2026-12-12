import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Browser code viewer using selectable source text.
class CodeDetailPageWeb extends StatelessWidget {
  final String? userName;
  final String? reposName;
  final String? path;
  final String? data;
  final String? title;
  final String? branch;
  final String? htmlUrl;
  final String? lang;

  const CodeDetailPageWeb({
    super.key,
    this.title,
    this.userName,
    this.reposName,
    this.path,
    this.data,
    this.lang,
    this.branch,
    this.htmlUrl,
  });

  Future<void> _openOnGitHub() async {
    final target = htmlUrl;
    if (target == null || target.isEmpty) return;
    await launchUrl(Uri.parse(target), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final code = data ?? '';
    final header = [
      if (path != null && path!.isNotEmpty) path!,
      if (branch != null && branch!.isNotEmpty) branch!,
      if (lang != null && lang!.isNotEmpty) lang!,
    ].join(' · ');

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          title ?? path ?? 'Code',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Open on GitHub',
            onPressed: htmlUrl == null ? null : _openOnGitHub,
            icon: const Icon(Icons.open_in_new),
          ),
        ],
      ),
      body: code.isNotEmpty
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (header.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        header,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  SelectableText(
                    code,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.code, size: 48),
                    const SizedBox(height: 12),
                    Text(path ?? 'No code available'),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: htmlUrl == null ? null : _openOnGitHub,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open on GitHub'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
