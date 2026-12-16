import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:gsy_github_app_flutter/page/note/note_rich_text.dart';

void main() {
  test('HTML 转 Delta 再转回 HTML 保留笔记富文本格式', () {
    final delta = noteHtmlToDelta(
      '<h2>标题</h2>'
      '<p>普通 <strong>粗体</strong> 和 <em>斜体</em></p>'
      '<ul><li>第一项</li><li>第二项</li></ul>'
      '<blockquote>引用内容</blockquote>',
    );

    final html = noteDeltaToHtml(delta);

    expect(html, contains('<h2>标题</h2>'));
    expect(html, contains('<strong>粗体</strong>'));
    expect(html, contains('<em>斜体</em>'));
    expect(html, contains('<ul>'));
    expect(html, contains('<li>第一项</li>'));
    expect(html, contains('<blockquote>引用内容</blockquote>'));
  });

  test('纯文本换行可进入编辑器并保存为 HTML', () {
    final delta = noteHtmlToDelta('第一行\n第二行');
    final html = noteDeltaToHtml(delta);
    final text = Document.fromJson(delta.toJson()).toPlainText();

    expect(text, '第一行\n第二行\n');
    expect(html, '<p>第一行</p><p>第二行</p>');
  });

  test('相邻段落重新编辑时保留换行', () {
    final delta = noteHtmlToDelta('<p>第一行</p><p>第二行</p>');
    final text = Document.fromJson(delta.toJson()).toPlainText();

    expect(text, '第一行\n第二行\n');
    expect(noteDeltaToHtml(delta), '<p>第一行</p><p>第二行</p>');
  });

  test('空段落和 HTML 内部原始换行不会在再次编辑时丢失', () {
    final withBlankLine = noteHtmlToDelta('<p>第一行</p><p><br></p><p>第二行</p>');
    expect(
      Document.fromJson(withBlankLine.toJson()).toPlainText(),
      '第一行\n\n第二行\n',
    );
    expect(noteDeltaToHtml(withBlankLine), '<p>第一行</p><p><br></p><p>第二行</p>');

    final rawNewline = noteHtmlToDelta('<p>第一行\n第二行</p>');
    expect(Document.fromJson(rawNewline.toJson()).toPlainText(), '第一行\n第二行\n');
  });

  test('空笔记保存为空 HTML', () {
    expect(noteDeltaToHtml(noteHtmlToDelta('')), isEmpty);
  });
}
