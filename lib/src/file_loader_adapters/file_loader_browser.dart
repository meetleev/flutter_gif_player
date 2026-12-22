import 'dart:typed_data';

Future<Uint8List> loadGifDataFromPath(String path) async {
  // On web, File() is not available.
  throw UnsupportedError(
    'Direct file path access is not supported on web. '
    'Use an Asset, Network, or Memory source.',
  );
}
