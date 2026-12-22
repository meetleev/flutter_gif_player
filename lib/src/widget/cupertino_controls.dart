import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../progress_colors.dart';
import 'center_play_button.dart';
import 'controls_state.dart';
import 'player_icons.dart';

final ProgressColors _defaultCupertinoProgressColors = ProgressColors(
  playedColor: const Color.fromARGB(120, 255, 255, 255),
  handleColor: const Color.fromARGB(255, 255, 255, 255),
  bufferedColor: const Color.fromARGB(60, 255, 255, 255),
  backgroundColor: const Color.fromARGB(20, 255, 255, 255),
);

class CupertinoControls extends StatefulWidget {
  const CupertinoControls({super.key});

  @override
  State<CupertinoControls> createState() => CupertinoControlsState();
}

class CupertinoControlsState extends ControlsState<CupertinoControls> {
  final marginSize = 5.0;

  @override
  Widget build(BuildContext context) {
    final mediaData = MediaQuery.maybeOf(context);
    final orientation = mediaData?.orientation ?? Orientation.portrait;
    final barHeight = orientation == Orientation.portrait ? 26.0 : 47.0;
    final controls = Stack(
      alignment: AlignmentDirectional.center,
      children: [
        if (wasLoading) _buildLoading(),
        Positioned(
          left: 0,
          right: 0,
          bottom: controlsConf.paddingBottom + barHeight,
          top: 0,
          child: buildHitArea(),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: controlsConf.paddingBottom,
          child: SizedBox(height: barHeight, child: _buildBottomBar(barHeight)),
        ),
      ],
    );
    return buildMain(
      child: AbsorbPointer(
        absorbing: !controlsVisible,
        child: controller.isFullScreen ? SafeArea(child: controls) : controls,
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: GifLoadingIndicator(color: controlsConf.cupertinoIconColor),
    );
  }

  Widget _buildBottomBar(double barHeight) {
    final iconColor = controlsConf.cupertinoIconColor;
    return AnimatedOpacity(
      opacity: !controlsVisible ? 0 : 1,
      duration: const Duration(milliseconds: 300),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: marginSize),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: barHeight,
              color: controlsConf.cupertinoBackgroundColor,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  _buildSkipBack(iconColor),
                  _buildPlayPause(iconColor),
                  _buildSkipForward(iconColor),
                  _buildPosition(iconColor),
                  _buildProgressBar(),
                  _buildRemaining(iconColor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10.0),
        child: buildVideoProgressBarAdapter(
          color:
              controlsConf.cupertinoProgressColors ??
              _defaultCupertinoProgressColors,
        ),
      ),
    );
  }

  Widget _buildPosition(Color? iconColor) {
    final position = controller.value.position;
    return Text(
      position.toString(),
      style: TextStyle(
        color: iconColor,
        fontSize: 12.0,
        decoration: TextDecoration.none,
      ),
    );
  }

  Widget _buildRemaining(Color? iconColor) {
    final position = controller.value.duration - controller.value.position;
    return Text(
      '-$position',
      style: TextStyle(
        color: iconColor,
        fontSize: 12.0,
        decoration: TextDecoration.none,
      ),
    );
  }

  Widget _buildPlayPause(Color iconColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      child: GestureDetector(
        onTap: playPause,
        child: AnimatedPlayPause(
          color: iconColor,
          playing: controller.value.isPlaying,
          size: 16.0,
        ),
      ),
    );
  }

  GestureDetector _buildSkipBack(Color iconColor) {
    return GestureDetector(
      onTap: skipBack,
      child: SkipFrameIcon(forward: false, color: iconColor, size: 18.0),
    );
  }

  GestureDetector _buildSkipForward(Color iconColor) {
    return GestureDetector(
      onTap: skipForward,
      child: Container(
        margin: const EdgeInsets.only(right: 8.0),
        child: SkipFrameIcon(forward: true, color: iconColor, size: 18.0),
      ),
    );
  }
}
