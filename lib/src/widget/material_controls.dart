import 'package:flutter/widgets.dart';

import '../progress_colors.dart';
import 'controls_state.dart';
import 'player_icons.dart';

final ProgressColors _defaultMaterialProgressColors = ProgressColors(
  playedColor: const Color(0xFF2196F3),
  handleColor: const Color(0xFF2196F3),
  bufferedColor: const Color(0x80FFFFFF),
  backgroundColor: const Color(0x809E9E9E),
);

class MaterialControls extends StatefulWidget {
  const MaterialControls({super.key});

  @override
  State<MaterialControls> createState() => MaterialControlsState();
}

class MaterialControlsState extends ControlsState<MaterialControls> {
  @override
  Widget build(BuildContext context) {
    const barHeight = 48.0 * 1.5;
    final controls = Stack(
      children: [
        if (wasLoading) _buildLoading(),
        Positioned(
          left: 0,
          right: 0,
          bottom: controlsConf.paddingBottom + barHeight,
          top: 0,
          child: buildHitArea(
            backgroundColor: controlsConf.materialBackgroundColor,
            iconColor: controlsConf.materialIconColor,
          ),
        ),
        Positioned(
          bottom: controlsConf.paddingBottom,
          left: 0,
          right: 0,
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
      child: GifLoadingIndicator(color: controlsConf.materialIconColor),
    );
  }

  Widget _buildBottomBar(double barHeight) {
    return AnimatedOpacity(
      opacity: !controlsVisible ? 0 : 1,
      duration: const Duration(milliseconds: 300),
      child: Container(
        color: controlsConf.materialBackgroundColor,
        height: barHeight,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(flex: 2, child: Row(children: [_buildPosition()])),
            _buildProgressBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildPosition() {
    final position = controller.value.position;
    final duration = controller.value.duration;
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: '$position ',
        children: [
          TextSpan(
            text: '/ $duration',
            style: TextStyle(
              fontSize: 14.0,
              color: controlsConf.materialIconColor,
              fontWeight: FontWeight.normal,
              decoration: TextDecoration.none,
            ),
          ),
        ],
        style: TextStyle(
          fontSize: 14.0,
          color: controlsConf.materialIconColor,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Flexible(
      child: buildVideoProgressBarAdapter(
        color:
            controlsConf.materialProgressColors ??
            _defaultMaterialProgressColors,
      ),
    );
  }
}
