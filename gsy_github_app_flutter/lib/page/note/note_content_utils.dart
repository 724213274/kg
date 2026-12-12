import 'package:html/parser.dart' as html_parser;

String plainNoteText(String html) {
  if (html.trim().isEmpty) return '';
  try {
    final document = html_parser.parse(html);
    final text = document.documentElement?.text.trim() ?? '';
    if (text.isNotEmpty) return text;
  } catch (_) {}
  return html
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

List<String> noteParagraphs(String html) {
  if (html.trim().isEmpty) return const <String>[];
  if (!html.contains('<')) {
    return html
        .split(RegExp(r'\n+'))
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList(growable: false);
  }
  if (RegExp(r'<br\s*/?>', caseSensitive: false).hasMatch(html)) {
    return html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(
          RegExp(r'</(?:p|div|li|blockquote)>', caseSensitive: false),
          '\n\n',
        )
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .split(RegExp(r'\n+'))
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList(growable: false);
  }
  try {
    final normalized = html.replaceAll(
      RegExp(r'</(?:p|div|li|blockquote)>', caseSensitive: false),
      '\n\n',
    );
    final document = html_parser.parse(normalized);
    final blocks = document.querySelectorAll(
      'p, li, h1, h2, h3, h4, blockquote',
    );
    final paragraphs = blocks
        .expand((element) => element.text.split(RegExp(r'\n+')))
        .map((text) => text.trim())
        .where((text) => text.isNotEmpty)
        .toList(growable: false);
    if (paragraphs.isNotEmpty) return paragraphs;
  } catch (_) {}

  final text = plainNoteText(html);
  if (text.isEmpty) return const <String>[];
  return text
      .split(RegExp(r'\n{2,}'))
      .map((paragraph) => paragraph.trim())
      .where((paragraph) => paragraph.isNotEmpty)
      .toList(growable: false);
}
