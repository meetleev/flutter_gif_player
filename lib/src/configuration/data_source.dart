import 'dart:typed_data';

/// The source type used to load a GIF for playback.
enum GifPlayerDataSourceType {
  /// The GIF is bundled in the app's asset files.
  asset,

  /// The GIF is downloaded over the network.
  network,

  /// The GIF is loaded from the local filesystem.
  ///
  /// Not supported on Web; use [asset], [network], or [memory] instead.
  file,

  /// The GIF is loaded directly from raw bytes in memory.
  memory,
}

/// Describes the data source passed to `GifPlayerController`.
class GifPlayerDataSource {
  /// The type of source from which the GIF is loaded.
  final GifPlayerDataSourceType type;

  /// The URL, asset path, or filesystem path of the GIF.
  final String url;

  /// Optional HTTP headers used when loading a [GifPlayerDataSourceType.network] source.
  final Map<String, String> headers;

  /// The package name containing the asset (only used for [GifPlayerDataSourceType.asset]).
  final String? package;

  /// Raw GIF bytes used when loading a [GifPlayerDataSourceType.memory] source.
  final Uint8List? bytes;

  /// Creates a [GifPlayerDataSource] with the given [type] and [url].
  GifPlayerDataSource(
    this.type,
    this.url, {
    this.package,
    this.headers = const {},
    this.bytes,
  });

  /// Creates a data source that loads a GIF from a network [url].
  GifPlayerDataSource.network(this.url, {this.headers = const {}})
    : type = GifPlayerDataSourceType.network,
      package = null,
      bytes = null;

  /// Creates a data source that loads a GIF from an asset path.
  GifPlayerDataSource.asset(this.url, {this.package})
    : type = GifPlayerDataSourceType.asset,
      headers = const {},
      bytes = null;

  /// Creates a data source that loads a GIF from a local file path.
  GifPlayerDataSource.file(this.url)
    : type = GifPlayerDataSourceType.file,
      package = null,
      headers = const {},
      bytes = null;

  /// Creates a data source from raw GIF [bytes] in memory.
  GifPlayerDataSource.memory(Uint8List this.bytes)
    : type = GifPlayerDataSourceType.memory,
      url = '',
      package = null,
      headers = const {};
}
