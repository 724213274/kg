import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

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

final ImagePicker _imagePicker = ImagePicker();

Future<List<PickedNoteFile>> pickNoteImages() async {
  final files = await _imagePicker.pickMultiImage(requestFullMetadata: false);
  return _readFiles(files, 'image');
}

Future<List<PickedNoteFile>> pickNoteVideo() async {
  final file = await _imagePicker.pickVideo(source: ImageSource.gallery);
  return file == null ? const [] : _readFiles([file], 'video');
}

Future<List<PickedNoteFile>> _readFiles(List<XFile> files, String type) async {
  final result = <PickedNoteFile>[];
  for (final file in files) {
    result.add(
      PickedNoteFile(
        name: file.name,
        type: type,
        size: await file.length(),
        bytes: await file.readAsBytes(),
      ),
    );
  }
  return result;
}
