import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String?> resolveUpdateDownloadPath(String fileName) async {
  Directory? base;
  try {
    base = await getExternalStorageDirectory();
  } catch (_) {
    base = null;
  }
  base ??= await getApplicationDocumentsDirectory();
  final dir = Directory('${base.path}/updates');
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  return '${dir.path}/$fileName';
}
