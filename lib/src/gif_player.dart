import 'package:flutter/widgets.dart';

import 'configuration/image_configuration.dart';
import 'gif_player_controller.dart';
import 'widget/player_controls.dart';

/// Displays an animated GIF controlled by a [GifPlayerController].
class GifPlayer extends StatefulWidget {
  /// The controller that manages GIF loading, playback, and events.
  final GifPlayerController controller;

  /// Whether to automatically dispose [controller] when this widget is removed
  /// or replaced with a different controller.
  final bool isAutoDisposeController;

  /// Optional width passed to [RawImage.width].
  final double? width;

  /// Optional height passed to [RawImage.height].
  final double? height;

  /// Scale factor passed to [RawImage.scale].
  final double scale;

  /// Color filter passed to [RawImage.color].
  final Color? color;

  /// Opacity animation passed to [RawImage.opacity].
  final Animation<double>? opacity;

  /// How the GIF image should be inscribed into the space allocated during layout.
  final BoxFit? fit;

  /// Blend mode passed to [RawImage.colorBlendMode].
  final BlendMode? colorBlendMode;

  /// Alignment passed to [RawImage.alignment].
  final AlignmentGeometry alignment;

  /// Repeat mode passed to [RawImage.repeat].
  final ImageRepeat repeat;

  /// Center slice passed to [RawImage.centerSlice].
  final Rect? centerSlice;

  /// Whether to paint the image in the direction of the [TextDirection].
  final bool matchTextDirection;

  /// Whether the colors of the image are inverted when drawn.
  final bool invertColors;

  /// Rendering quality of the image passed to [RawImage.filterQuality].
  final FilterQuality filterQuality;

  /// Whether to paint the image with anti-aliasing.
  final bool isAntiAlias;

  /// Creates a [GifPlayer] widget bound to [controller].
  const GifPlayer({
    super.key,
    required this.controller,
    this.isAutoDisposeController = true,
    this.width,
    this.height,
    this.scale = 1.0,
    this.color,
    this.opacity,
    this.colorBlendMode,
    this.fit,
    this.alignment = Alignment.center,
    this.repeat = ImageRepeat.noRepeat,
    this.centerSlice,
    this.matchTextDirection = false,
    this.invertColors = false,
    this.filterQuality = FilterQuality.low,
    this.isAntiAlias = false,
  });

  @override
  State<GifPlayer> createState() => GifPlayerState();
}

/// State object for [GifPlayer].
class GifPlayerState extends State<GifPlayer> {
  @override
  Widget build(BuildContext context) {
    return GifPlayerControllerProvider(
      controller: widget.controller,
      child: PlayerControls(
        controller: widget.controller,
        imageConfiguration: GifImageConfiguration(
          width: widget.width,
          height: widget.height,
          scale: widget.scale,
          color: widget.color,
          opacity: widget.opacity,
          colorBlendMode: widget.colorBlendMode,
          fit: widget.fit,
          alignment: widget.alignment,
          repeat: widget.repeat,
          centerSlice: widget.centerSlice,
          matchTextDirection: widget.matchTextDirection,
          invertColors: widget.invertColors,
          filterQuality: widget.filterQuality,
          isAntiAlias: widget.isAntiAlias,
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(GifPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller &&
        oldWidget.isAutoDisposeController) {
      oldWidget.controller.dispose();
    }
  }

  @override
  void dispose() {
    if (widget.isAutoDisposeController) {
      widget.controller.dispose();
    }
    super.dispose();
  }
}
