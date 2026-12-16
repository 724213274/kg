import 'dart:convert';

import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_quill_delta_from_html/flutter_quill_delta_from_html.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

const HtmlEscape _htmlEscape = HtmlEscape();

/// Converts backend/editor HTML into a valid Quill Delta.
Delta noteHtmlToDelta(String html) {
  final source = _preserveHtmlTextLineBreaks(_sourceForHtmlToDelta(html));
  final delta = source.trim().isEmpty
      ? Delta()
      : HtmlToDelta(
          replaceNormalNewLinesToBr: true,
          isBlockValidator: _isHtmlBlock,
        ).convert(source);
  final operations = delta.toList();
  if (operations.isEmpty) {
    delta.insert('\n');
    return delta;
  }
  final last = operations.last;
  if (last.isInsert &&
      last.data is String &&
      (last.data as String).endsWith('\n')) {
    return delta;
  }
  delta.insert('\n');
  return delta;
}

String _sourceForHtmlToDelta(String html) {
  final trimmed = html.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.contains('<')) return trimmed;
  return trimmed.split(RegExp(r'\r?\n')).map(_htmlEscape.convert).join('<br>');
}

bool _isHtmlBlock(String localName) {
  switch (localName) {
    case 'p':
    case 'div':
    case 'ul':
    case 'ol':
    case 'li':
    case 'blockquote':
    case 'pre':
    case 'code':
      return true;
  }
  return RegExp(r'^h[1-6]$').hasMatch(localName);
}

/// The upstream converter strips every raw `\n` from HTML before parsing,
/// while its default block detector also excludes `<p>`. Convert text-node
/// newlines to `<br>` here so paragraphs and manual line breaks both survive
/// the HTML -> Delta editing round-trip.
String _preserveHtmlTextLineBreaks(String html) {
  if (!html.contains('\n') && !html.contains('\r')) return html;
  final fragment = html_parser.parseFragment(html);
  var changed = false;

  void visit(dom.Node node) {
    if (node is dom.Text) {
      final value = node.data;
      if ((!value.contains('\n') && !value.contains('\r')) ||
          value.trim().isEmpty) {
        return;
      }
      final normalized = value.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
      final parts = normalized.split('\n');
      final replacements = <dom.Node>[];
      for (var index = 0; index < parts.length; index++) {
        if (parts[index].isNotEmpty) {
          replacements.add(dom.Text(parts[index]));
        }
        if (index < parts.length - 1) {
          replacements.add(dom.Element.tag('br'));
        }
      }
      final parent = node.parentNode;
      if (parent == null) return;
      final nodeIndex = parent.nodes.indexOf(node);
      if (nodeIndex < 0) return;
      parent.nodes.replaceRange(nodeIndex, nodeIndex + 1, replacements);
      changed = true;
      return;
    }
    for (final child in List<dom.Node>.from(node.nodes)) {
      visit(child);
    }
  }

  visit(fragment);
  return changed ? fragment.outerHtml : html;
}

/// Converts the limited rich-text feature set used by the note editor back to
/// the HTML format stored by renren-admin.
String noteDeltaToHtml(Delta delta) {
  final lines = <_DeltaLine>[];
  var segments = <_DeltaSegment>[];

  for (final operation in delta.toList()) {
    if (!operation.isInsert) continue;
    final attributes = operation.attributes ?? const <String, dynamic>{};
    final data = operation.data;
    if (data is String) {
      var start = 0;
      for (var index = 0; index < data.length; index++) {
        if (data.codeUnitAt(index) != 10) continue;
        final text = data.substring(start, index);
        if (text.isNotEmpty) {
          segments.add(_DeltaSegment(text, attributes));
        }
        lines.add(_DeltaLine(segments, attributes));
        segments = <_DeltaSegment>[];
        start = index + 1;
      }
      if (start < data.length) {
        segments.add(_DeltaSegment(data.substring(start), attributes));
      }
    } else if (data is Map) {
      final image = data['image'];
      if (image is String && image.trim().isNotEmpty) {
        segments.add(_DeltaSegment(_imageTag(image), const {}, rawHtml: true));
      }
    }
  }

  if (segments.isNotEmpty) {
    lines.add(_DeltaLine(segments, const <String, dynamic>{}));
  }

  final hasContent = lines.any(
    (line) => line.segments.any(
      (segment) => segment.rawHtml || segment.text.trim().isNotEmpty,
    ),
  );
  if (!hasContent) return '';

  final output = StringBuffer();
  var index = 0;
  while (index < lines.length) {
    final line = lines[index];
    final listType = _listType(line.attributes);
    if (listType != null) {
      final ordered = listType == 'ordered';
      output.write(ordered ? '<ol>' : '<ul>');
      while (index < lines.length &&
          _listType(lines[index].attributes) == listType) {
        final prefix = listType == 'checked'
            ? '☑ '
            : listType == 'unchecked'
            ? '☐ '
            : '';
        output.write(
          '<li>$prefix${_renderSegments(lines[index].segments)}</li>',
        );
        index++;
      }
      output.write(ordered ? '</ol>' : '</ul>');
      continue;
    }

    final content = _renderSegments(line.segments);
    final header = _asInt(line.attributes['header']);
    if (header != null && header > 0) {
      final level = header.clamp(1, 6);
      output.write('<h$level>$content</h$level>');
    } else if (line.attributes['code-block'] == true) {
      output.write('<pre><code>$content</code></pre>');
    } else if (line.attributes['blockquote'] == true) {
      output.write('<blockquote>$content</blockquote>');
    } else {
      final align = line.attributes['align'];
      final style = align is String && align.isNotEmpty
          ? ' style="text-align:${_htmlEscape.convert(align)}"'
          : '';
      output.write('<p$style>${content.isEmpty ? '<br>' : content}</p>');
    }
    index++;
  }
  return output.toString();
}

String _renderSegments(List<_DeltaSegment> segments) {
  final output = StringBuffer();
  for (final segment in segments) {
    if (segment.rawHtml) {
      output.write(segment.text);
      continue;
    }

    var html = _htmlEscape
        .convert(segment.text)
        .replaceAll(RegExp(r'\r?\n'), '<br>');
    final attributes = segment.attributes;
    if (attributes['code'] == true) html = '<code>$html</code>';
    if (attributes['strike'] == true) html = '<s>$html</s>';
    if (attributes['underline'] == true) html = '<u>$html</u>';
    if (attributes['italic'] == true) html = '<em>$html</em>';
    if (attributes['bold'] == true) html = '<strong>$html</strong>';
    final link = attributes['link'];
    if (link is String && link.trim().isNotEmpty) {
      final href = _htmlEscape.convert(link.trim());
      html =
          '<a href="$href" target="_blank" rel="noopener noreferrer">$html</a>';
    }
    output.write(html);
  }
  return output.toString();
}

String _imageTag(String url) {
  final src = _htmlEscape.convert(url.trim());
  return '<img src="$src" alt="">';
}

String? _listType(Map<String, dynamic> attributes) {
  final value = attributes['list'];
  return value is String ? value : null;
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

class _DeltaLine {
  final List<_DeltaSegment> segments;
  final Map<String, dynamic> attributes;

  const new(this.segments, this.attributes);
}

class _DeltaSegment {
  final String text;
  final Map<String, dynamic> attributes;
  final bool rawHtml;

  const new(this.text, this.attributes, {this.rawHtml = false});
}
