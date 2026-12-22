import 'dart:io' show File;
import 'dart:typed_data';

Future<Uint8List> loadGifDataFromPath(String path) async {
  final file = File(path);
  if (await file.exists()) {
    return file.readAsBytes();
  }
  throw 'file does not exist: $path';
}
