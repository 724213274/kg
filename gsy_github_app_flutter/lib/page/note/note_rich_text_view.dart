import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:gsy_github_app_flutter/common/style/note_style.dart';
import 'package:url_launcher/url_launcher.dart';

class NoteRichTextView extends StatelessWidget {
  final String html;

  const new({super.key, required this.html});

  @override
  Widget build(BuildContext context) {
    final palette = context.noteTheme;
    var content = html.trim();
    if (content.isNotEmpty) {
      final singleParagraph = RegExp(
        r'^<p(?:\s[^>]*)?>(.*)</p>$',
        dotAll: true,
      ).firstMatch(content);
      if (singleParagraph != null &&
          !singleParagraph.group(1)!.contains('<p')) {
        content = singleParagraph.group(1)!;
      }
    }
    if (content.isEmpty) {
      return Text(
        '暂无正文内容',
        style: NoteTextStyles.body.copyWith(color: palette.text),
      );
    }

    final textColor = _cssColor(palette.text);
    final subtextColor = _cssColor(palette.subtext);
    final borderColor = _cssColor(palette.border);
    final backgroundColor = _cssColor(palette.background);

    return HtmlWidget(
      content,
      textStyle: NoteTextStyles.body.copyWith(color: palette.text),
      onTapUrl: (url) async {
        final uri = Uri.tryParse(url);
        if (uri == null) return false;
        return launchUrl(uri, mode: LaunchMode.externalApplication);
      },
      customStylesBuilder: (element) {
        switch (element.localName) {
          case 'p':
            return const {'margin': '0 0 14px 0', 'line-height': '1.75'};
          case 'h1':
            return const {
              'font-size': '28px',
              'line-height': '1.35',
              'font-weight': '700',
              'margin': '4px 0 18px 0',
            };
          case 'h2':
            return const {
              'font-size': '23px',
              'line-height': '1.4',
              'font-weight': '700',
              'margin': '4px 0 16px 0',
            };
          case 'h3':
            return const {
              'font-size': '19px',
              'line-height': '1.45',
              'font-weight': '700',
              'margin': '4px 0 14px 0',
            };
          case 'blockquote':
            return {
              'margin': '10px 0 18px 0',
              'padding': '10px 14px',
              'border-left': '3px solid $subtextColor',
              'background-color': backgroundColor,
              'color': subtextColor,
            };
          case 'ul':
          case 'ol':
            return const {'padding-left': '24px', 'margin': '4px 0 18px 0'};
          case 'li':
            return const {'line-height': '1.7', 'margin': '4px 0'};
          case 'code':
            return {
              'font-family': 'monospace',
              'background-color': backgroundColor,
              'border': '1px solid $borderColor',
              'color': textColor,
            };
          case 'pre':
            return {
              'padding': '14px',
              'border-radius': '10px',
              'background-color': backgroundColor,
              'border': '1px solid $borderColor',
              'color': textColor,
              'white-space': 'pre-wrap',
            };
          case 'a':
            return {'color': _cssColor(palette.coral)};
          default:
            return null;
        }
      },
    );
  }

  String _cssColor(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }
}
