import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../configuration/image_configuration.dart';
import '../gif_player_controller.dart';
import 'cupertino_controls.dart';
import 'material_controls.dart';

class PlayerControls extends StatelessWidget {
  final GifPlayerController controller;
  final GifImageConfiguration imageConfiguration;

  const PlayerControls({
    super.key,
    required this.controller,
    required this.imageConfiguration,
  });

  @override
  Widget build(BuildContext context) {
    final controlsOverlay = Positioned.fill(child: _buildControls(controller));
    return Center(
      child: ListenableBuilder(
        listenable: controller,
        child: controlsOverlay,
        builder: (BuildContext context, Widget? child) {
          return _buildPlayerControls(context, controller, child!);
        },
      ),
    );
  }

  Widget _buildPlayerControls(
    BuildContext context,
    GifPlayerController gifPlayerController,
    Widget controlsOverlay,
  ) {
    if (gifPlayerController.value.hasError &&
        gifPlayerController.errorBuilder != null) {
      return gifPlayerController.errorBuilder!(
        context,
        gifPlayerController.value.errorDescription!,
      );
    }
    if (!gifPlayerController.value.isInitialized) {
      return gifPlayerController.placeholder ?? const SizedBox.shrink();
    }
    final mediaQuery = MediaQuery.maybeOf(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        RawImage(
          image: gifPlayerController.currentFrame.image,
          scale: imageConfiguration.scale,
          color: imageConfiguration.color,
          opacity: imageConfiguration.opacity,
          width:
              imageConfiguration.width ??
              (gifPlayerController.isFullScreen
                  ? mediaQuery?.size.width
                  : null),
          height:
              imageConfiguration.height ??
              (gifPlayerController.isFullScreen
                  ? mediaQuery?.size.height
                  : null),
          fit: imageConfiguration.fit,
          colorBlendMode: imageConfiguration.colorBlendMode,
          alignment: imageConfiguration.alignment,
          repeat: imageConfiguration.repeat,
          centerSlice: imageConfiguration.centerSlice,
          matchTextDirection: imageConfiguration.matchTextDirection,
          invertColors: imageConfiguration.invertColors,
          filterQuality: imageConfiguration.filterQuality,
          isAntiAlias: imageConfiguration.isAntiAlias,
        ),
        controlsOverlay,
      ],
    );
  }

  Widget _buildControls(GifPlayerController gifPlayerController) {
    if (gifPlayerController.showControls) {
      return gifPlayerController.customControls ?? _controlsAdapter();
    }
    return const SizedBox.shrink();
  }

  Widget _controlsAdapter() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
        return const MaterialControls();
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.iOS:
        return const CupertinoControls();
    }
  }
}
