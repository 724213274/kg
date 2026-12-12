import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

class PickedNoteFile {
  final String name;
  final String type;
  final int size;
  final Uint8List bytes;

  const new({
    required this.name,
    required this.type,
    required this.size,
    required this.bytes,
  });
}

Future<List<PickedNoteFile>> pickNoteImages() {
  return _pickFiles(accept: 'image/*', multiple: true, type: 'image');
}

Future<List<PickedNoteFile>> pickNoteVideo() {
  return _pickFiles(accept: 'video/*', multiple: false, type: 'video');
}

Future<List<PickedNoteFile>> _pickFiles({
  required String accept,
  required bool multiple,
  required String type,
}) async {
  final body = web.document.body;
  if (body == null) return const [];

  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept
    ..multiple = multiple;
  input.style
    ..position = 'fixed'
    ..left = '-9999px'
    ..top = '0'
    ..width = '1px'
    ..height = '1px'
    ..opacity = '0';
  body.appendChild(input);

  final selection = Completer<List<web.File>>();
  late final JSFunction changeListener;
  late final JSFunction cancelListener;

  void cleanup() {
    input
      ..removeEventListener('change', changeListener)
      ..removeEventListener('cancel', cancelListener)
      ..remove();
  }

  changeListener = ((web.Event _) {
    final files = input.files;
    final result = <web.File>[];
    if (files != null) {
      for (var index = 0; index < files.length; index++) {
        final file = files.item(index);
        if (file != null) result.add(file);
      }
    }
    cleanup();
    if (!selection.isCompleted) selection.complete(result);
  }).toJS;
  cancelListener = ((web.Event _) {
    cleanup();
    if (!selection.isCompleted) selection.complete(const []);
  }).toJS;

  input
    ..addEventListener('change', changeListener)
    ..addEventListener('cancel', cancelListener)
    ..click();

  final files = await selection.future;
  final result = <PickedNoteFile>[];
  for (final file in files) {
    final buffer = await file.arrayBuffer().toDart;
    result.add(
      PickedNoteFile(
        name: file.name,
        type: type,
        size: file.size,
        bytes: buffer.toDart.asUint8List(),
      ),
    );
  }
  return result;
}
