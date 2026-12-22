import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import 'configuration/controls_configuration.dart';
import 'configuration/data_source.dart';
import 'constants.dart';
import 'events/player_event.dart';
import 'events/player_event_type.dart';
import 'gif_file_loader_adapter.dart'
    if (dart.library.io) 'file_loader_adapters/file_loader_io.dart'
    if (dart.library.js_interop) 'file_loader_adapters/file_loader_browser.dart';

/// Immutable playback state exposed by [GifPlayerController].
class GifPlayerValue {
  /// Indicates whether the GIF has been loaded and is ready to play.
  final bool isInitialized;

  /// The last valid frame index of the GIF (`frameCount - 1`).
  final int duration;

  /// The current playback frame index.
  final int position;

  /// Whether the GIF is currently playing.
  final bool isPlaying;

  /// Whether playback loops back to frame `0` after reaching the end.
  final bool isLooping;

  /// Whether the GIF has finished playing to the end.
  final bool isCompleted;

  /// The dimensions of the currently loaded GIF, or [Size.zero] before initialization.
  final Size size;

  /// Whether fullscreen mode is enabled.
  final bool isFullScreen;

  /// Playback speed multiplier applied to frame durations (`1.0` is normal speed).
  final double playbackSpeed;

  /// Human-readable description of the most recent initialization error, if any.
  final String? errorDescription;

  /// Whether loading or decoding the GIF failed.
  bool get hasError => errorDescription != null;

  /// Creates a [GifPlayerValue] describing the player state.
  GifPlayerValue({
    required this.duration,
    this.isInitialized = false,
    this.position = 0,
    this.isPlaying = false,
    this.isLooping = false,
    this.isCompleted = false,
    this.isFullScreen = false,
    this.playbackSpeed = 1.0,
    this.errorDescription,
    Size? size,
  }) : size = size ?? Size.zero;

  /// Returns a copy of this value with the specified fields replaced.
  ///
  /// Pass `clearError: true` to reset [errorDescription] back to `null`.
  GifPlayerValue copyWith({
    int? duration,
    int? position,
    bool? isInitialized,
    bool? isPlaying,
    bool? isLooping,
    bool? isCompleted,
    bool? isFullScreen,
    double? playbackSpeed,
    String? errorDescription,
    bool clearError = false,
    Size? size,
  }) {
    return GifPlayerValue(
      duration: duration ?? this.duration,
      position: position ?? this.position,
      isInitialized: isInitialized ?? this.isInitialized,
      isPlaying: isPlaying ?? this.isPlaying,
      isLooping: isLooping ?? this.isLooping,
      isCompleted: isCompleted ?? this.isCompleted,
      isFullScreen: isFullScreen ?? this.isFullScreen,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      errorDescription:
          clearError ? null : (errorDescription ?? this.errorDescription),
      size: size ?? this.size,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GifPlayerValue &&
        other.isInitialized == isInitialized &&
        other.duration == duration &&
        other.position == position &&
        other.isPlaying == isPlaying &&
        other.isLooping == isLooping &&
        other.isCompleted == isCompleted &&
        other.size == size &&
        other.isFullScreen == isFullScreen &&
        other.playbackSpeed == playbackSpeed &&
        other.errorDescription == errorDescription;
  }

  @override
  int get hashCode => Object.hash(
    isInitialized,
    duration,
    position,
    isPlaying,
    isLooping,
    isCompleted,
    size,
    isFullScreen,
    playbackSpeed,
    errorDescription,
  );
}

const _defaultHideControlsTimer = Duration(seconds: 3);
const _defaultFrameDuration = Duration(milliseconds: 100);

/// Controls playback, decoding, seeking, and events for a `GifPlayer` widget.
class GifPlayerController extends ValueNotifier<GifPlayerValue> {
  /// The data source used to load the GIF.
  final GifPlayerDataSource dataSource;

  /// The widget displayed before the GIF finishes initializing.
  final Widget? placeholder;

  /// Optional builder displayed when [GifPlayerValue.hasError] is `true`.
  final Widget Function(BuildContext context, String error)? errorBuilder;

  /// Whether fullscreen mode is currently active.
  bool get isFullScreen => value.isFullScreen;

  /// Whether playback controls are displayed over the GIF.
  final bool showControls;

  /// Whether the center play/replay button is displayed when paused or finished.
  final bool showPlayButton;

  /// Custom controls widget to use instead of the default platform controls.
  ///
  /// See `MaterialControls` or `CupertinoControls` for reference implementations.
  final Widget? customControls;

  /// Duration before playback controls automatically hide while playing.
  final Duration hideControlsTimer;

  /// Appearance configuration for the built-in controls and progress bar.
  final GifPlayerControlsConfiguration controlsConfiguration;

  /// Whether playback starts automatically after initialization completes.
  final bool isAutoPlay;

  final http.Client? _httpClient;

  final StreamController _streamController = StreamController.broadcast();

  final List<FrameInfo> _gifFrames = [];

  Timer? _frameTimer;
  bool _isDisposed = false;
  int _initializeToken = 0;

  /// Creates a [GifPlayerController] for the given [dataSource].
  ///
  /// When [isAutoInitialize] is `true`, [initialize] starts immediately and
  /// errors are recorded in [GifPlayerValue.errorDescription] and emitted as
  /// [GifPlayerEventType.error] instead of causing an unhandled async error.
  ///
  /// Supply an optional [httpClient] to customize or mock network requests; the
  /// controller does not close the provided client on [dispose].
  GifPlayerController({
    required this.dataSource,
    this.placeholder,
    this.errorBuilder,
    this.showControls = true,
    this.showPlayButton = true,
    this.customControls,
    this.isAutoPlay = true,
    bool isAutoInitialize = true,
    bool isFullScreen = false,
    bool loop = false,
    double playbackSpeed = 1.0,
    http.Client? httpClient,
    this.hideControlsTimer = _defaultHideControlsTimer,
    GifPlayerControlsConfiguration? controlsConf,
  }) : assert(playbackSpeed > 0, 'playbackSpeed must be greater than 0'),
       _httpClient = httpClient,
       controlsConfiguration =
           controlsConf ?? const GifPlayerControlsConfiguration(),
       super(
         GifPlayerValue(
           duration: 0,
           isFullScreen: isFullScreen,
           isLooping: loop,
           playbackSpeed: playbackSpeed,
         ),
       ) {
    if (isAutoInitialize) {
      unawaited(initialize().catchError((_) {}));
    }
  }

  /// Returns a stream of emitted events matching type [T].
  Stream<T> on<T>() {
    if (dynamic == T) {
      return _streamController.stream as Stream<T>;
    }
    return _streamController.stream.where((event) => event is T).cast<T>();
  }

  /// Emits an [event] to active listeners if the controller has not been disposed.
  void emit<T>(T event) {
    if (!_isDisposed && !_streamController.isClosed) {
      _streamController.add(event);
    }
  }

  /// Subscribes [listener] to [GifPlayerEvent] emissions from this controller.
  StreamSubscription<GifPlayerEvent> addPlayerEventListener(
    GifPlayerEventListener listener,
  ) {
    return on<GifPlayerEvent>().listen(listener);
  }

  /// Starts or resumes GIF playback.
  Future<void> play() async {
    if (_isDisposed || !value.isInitialized || _gifFrames.isEmpty) {
      return;
    }
    if (value.isPlaying && _frameTimer != null) {
      return;
    }
    _frameTimer?.cancel();
    _frameTimer = null;

    if (value.duration <= 0) {
      value = value.copyWith(
        isPlaying: false,
        isCompleted: !value.isLooping,
        position: 0,
      );
      emit(GifPlayerEvent(eventType: GifPlayerEventType.play));
      if (!value.isLooping) {
        emit(GifPlayerEvent(eventType: GifPlayerEventType.finished));
      }
      return;
    }

    int? position;
    if (value.isCompleted || value.position >= value.duration) {
      position = 0;
    }
    value = value.copyWith(
      isPlaying: true,
      isCompleted: false,
      position: position,
    );
    emit(GifPlayerEvent(eventType: GifPlayerEventType.play));
    _scheduleNextFrame();
  }

  /// Pauses GIF playback.
  void pause() {
    _frameTimer?.cancel();
    _frameTimer = null;
    if (_isDisposed) {
      return;
    }
    value = value.copyWith(isPlaying: false);
    emit(GifPlayerEvent(eventType: GifPlayerEventType.pause));
  }

  /// Seeks playback to the frame at [position], clamped to valid bounds.
  Future<void> seekTo(int position) async {
    if (_isDisposed || !value.isInitialized) {
      return;
    }
    final bool wasPlaying = value.isPlaying;
    _frameTimer?.cancel();
    _frameTimer = null;
    final int clamped = _fixPosition(position);
    value = value.copyWith(position: clamped, isCompleted: false);
    emit(GifPlayerEvent(eventType: GifPlayerEventType.seekTo, data: clamped));
    if (wasPlaying) {
      _scheduleNextFrame();
    }
  }

  /// Enables or disables looping playback.
  void setLoop(bool loop) {
    if (_isDisposed) {
      return;
    }
    value = value.copyWith(isLooping: loop);
  }

  /// Sets the playback [speed] multiplier (must be greater than `0`).
  void setPlaybackSpeed(double speed) {
    if (_isDisposed || speed <= 0) {
      return;
    }
    value = value.copyWith(playbackSpeed: speed);
    if (value.isPlaying) {
      _scheduleNextFrame();
    }
  }

  Never _failInitialize(Object err, int token) {
    if (!_isDisposed && token == _initializeToken) {
      value = value.copyWith(
        isInitialized: false,
        isPlaying: false,
        errorDescription: err.toString(),
      );
      emit(GifPlayerEvent(eventType: GifPlayerEventType.error, data: err));
    }
    throw err;
  }

  /// Loads and decodes the GIF frames from [dataSource].
  Future<void> initialize() async {
    final int token = ++_initializeToken;
    _frameTimer?.cancel();
    _frameTimer = null;
    if (!_isDisposed && value.hasError) {
      value = value.copyWith(clearError: true);
    }

    Uint8List? imageData;
    FlutterErrorDetails? error;
    switch (dataSource.type) {
      case GifPlayerDataSourceType.network:
        try {
          final uri = Uri.parse(dataSource.url);
          final response =
              _httpClient != null
                  ? await _httpClient.get(uri, headers: dataSource.headers)
                  : await http.get(uri, headers: dataSource.headers);
          if (200 == response.statusCode) {
            final bodyBytes = response.bodyBytes;
            if (bodyBytes.isEmpty) {
              error = FlutterErrorDetails(
                exception: 'gif is an empty file: ${dataSource.url}',
                library: Constants.libraryName,
              );
            } else {
              imageData = bodyBytes;
            }
          } else {
            error = FlutterErrorDetails(
              exception: 'http ${response.statusCode}',
              library: Constants.libraryName,
            );
          }
        } catch (e, s) {
          error = FlutterErrorDetails(
            exception: e,
            stack: s,
            library: Constants.libraryName,
          );
        }
        break;
      case GifPlayerDataSourceType.asset:
        try {
          final image = AssetImage(dataSource.url, package: dataSource.package);
          AssetBundleImageKey imageKey = await image.obtainKey(
            const ImageConfiguration(),
          );
          final data = await imageKey.bundle.load(imageKey.name);
          imageData = data.buffer.asUint8List();
        } catch (e, s) {
          error = FlutterErrorDetails(
            exception: e,
            stack: s,
            library: Constants.libraryName,
          );
        }
        break;
      case GifPlayerDataSourceType.file:
        try {
          imageData = await loadGifDataFromPath(dataSource.url);
        } catch (e, s) {
          if (e is String) {
            error = FlutterErrorDetails(
              exception: e,
              library: Constants.libraryName,
            );
          } else {
            error = FlutterErrorDetails(
              exception: e,
              stack: s,
              library: Constants.libraryName,
            );
          }
        }
        break;
      case GifPlayerDataSourceType.memory:
        final bytes = dataSource.bytes;
        if (bytes == null || bytes.isEmpty) {
          error = FlutterErrorDetails(
            exception: 'gif memory bytes are empty',
            library: Constants.libraryName,
          );
        } else {
          imageData = bytes;
        }
        break;
    }

    if (_isDisposed || token != _initializeToken) {
      return;
    }
    if (imageData == null) {
      _failInitialize(error ?? 'unknown error', token);
    }

    final List<FrameInfo> decodedFrames = [];
    Size? size;
    Codec? codec;
    try {
      codec = await instantiateImageCodec(imageData, allowUpscaling: false);
      for (int i = 0; i < codec.frameCount; i++) {
        final imageInfo = await codec.getNextFrame();
        size ??= Size(
          imageInfo.image.width.toDouble(),
          imageInfo.image.height.toDouble(),
        );
        decodedFrames.add(imageInfo);
      }
    } catch (e, s) {
      for (final frame in decodedFrames) {
        frame.image.dispose();
      }
      decodedFrames.clear();
      if (_isDisposed || token != _initializeToken) {
        return;
      }
      _failInitialize(
        FlutterErrorDetails(
          exception: e,
          stack: s,
          library: Constants.libraryName,
        ),
        token,
      );
    } finally {
      codec?.dispose();
    }

    if (_isDisposed || token != _initializeToken) {
      for (final frame in decodedFrames) {
        frame.image.dispose();
      }
      return;
    }
    if (decodedFrames.isEmpty) {
      _failInitialize(
        FlutterErrorDetails(
          exception: 'gif contains no frames',
          library: Constants.libraryName,
        ),
        token,
      );
    }

    _disposeFrames();
    _gifFrames.addAll(decodedFrames);

    value = value.copyWith(
      duration: _gifFrames.length - 1,
      position: 0,
      isInitialized: true,
      isCompleted: false,
      isPlaying: false,
      size: size,
      clearError: true,
    );
    emit(GifPlayerEvent(eventType: GifPlayerEventType.initialized));
    if (isAutoPlay) {
      await play();
    }
  }

  void _scheduleNextFrame() {
    _frameTimer?.cancel();
    _frameTimer = null;
    if (_isDisposed || !value.isPlaying || _gifFrames.isEmpty) {
      return;
    }
    final Duration raw = currentFrame.duration;
    final Duration baseDelay =
        raw > Duration.zero ? raw : _defaultFrameDuration;
    final int scaledMicros =
        (baseDelay.inMicroseconds / value.playbackSpeed).round();
    final Duration delay = Duration(
      microseconds: scaledMicros > 0 ? scaledMicros : 1,
    );
    _frameTimer = Timer(delay, _onFrameTick);
  }

  void _onFrameTick() {
    _frameTimer = null;
    if (_isDisposed || !value.isPlaying) {
      return;
    }
    if (value.position < value.duration) {
      value = value.copyWith(position: value.position + 1);
    } else if (value.isLooping) {
      value = value.copyWith(position: 0);
    } else {
      value = value.copyWith(isCompleted: true, isPlaying: false);
      emit(GifPlayerEvent(eventType: GifPlayerEventType.finished));
      return;
    }
    if (value.isPlaying) {
      _scheduleNextFrame();
    }
  }

  /// The [FrameInfo] for the current playback position.
  FrameInfo get currentFrame => _gifFrames[_fixPosition(value.position)];

  int _fixPosition(int position) {
    if (value.duration <= 0) {
      return 0;
    }
    return position.clamp(0, value.duration);
  }

  void _disposeFrames() {
    for (final frame in _gifFrames) {
      frame.image.dispose();
    }
    _gifFrames.clear();
  }

  @override
  void dispose() {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    _initializeToken++;
    _frameTimer?.cancel();
    _frameTimer = null;
    _disposeFrames();
    _streamController.close();
    super.dispose();
  }

  /// Returns the nearest ancestor [GifPlayerController] from [context].
  static GifPlayerController of(BuildContext context) {
    final provider =
        context
            .dependOnInheritedWidgetOfExactType<GifPlayerControllerProvider>()!;
    return provider.controller;
  }
}

/// Provides a [GifPlayerController] to descendant widgets.
class GifPlayerControllerProvider extends InheritedWidget {
  /// The controller exposed to descendants.
  final GifPlayerController controller;

  /// Creates a [GifPlayerControllerProvider].
  const GifPlayerControllerProvider({
    super.key,
    required super.child,
    required this.controller,
  });

  @override
  bool updateShouldNotify(GifPlayerControllerProvider oldWidget) =>
      oldWidget.controller != controller;
}
