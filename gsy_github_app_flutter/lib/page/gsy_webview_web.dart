import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

/// Browser WebView replacement backed by an iframe.
class GSYWebView extends StatefulWidget {
  final String url;
  final String? title;

  const GSYWebView(this.url, this.title, {super.key});

  @override
  State<GSYWebView> createState() => _GSYWebViewState();
}

class _GSYWebViewState extends State<GSYWebView> {
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'gsy-webview-${identityHashCode(this)}';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = html.IFrameElement()
        ..src = widget.url
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.title ?? widget.url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: HtmlElementView(viewType: _viewType),
    );
  }
}
