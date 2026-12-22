import 'package:flutter/widgets.dart';

import 'player_icons.dart';

class CenterPlayButton extends StatelessWidget {
  const CenterPlayButton({
    super.key,
    required this.backgroundColor,
    this.iconColor,
    required this.show,
    required this.isPlaying,
    required this.isFinished,
    this.onPressed,
  });

  final Color backgroundColor;
  final Color? iconColor;
  final bool show;
  final bool isPlaying;
  final bool isFinished;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IgnorePointer(
        ignoring: !show,
        child: AnimatedOpacity(
          opacity: show ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          child: Container(
            constraints: const BoxConstraints.tightFor(width: 72, height: 72),
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: AdaptiveButton(
              icon:
                  isFinished
                      ? ReplayIcon(color: iconColor, size: 32)
                      : AnimatedPlayPause(
                        color: iconColor,
                        playing: isPlaying,
                        scale: 1.8,
                      ),
              onPressed: onPressed,
            ),
          ),
        ),
      ),
    );
  }
}

/// A widget that animates implicitly between a play and a pause icon.
class AnimatedPlayPause extends StatefulWidget {
  const AnimatedPlayPause({
    super.key,
    required this.playing,
    this.scale = 1,
    this.size = 24.0,
    this.color,
  });

  final double scale;
  final double size;
  final bool playing;
  final Color? color;

  @override
  State<StatefulWidget> createState() => AnimatedPlayPauseState();
}

class AnimatedPlayPauseState extends State<AnimatedPlayPause>
    with SingleTickerProviderStateMixin {
  late final animationController = AnimationController(
    vsync: this,
    value: widget.playing ? 1 : 0,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void didUpdateWidget(AnimatedPlayPause oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing != oldWidget.playing) {
      if (widget.playing) {
        animationController.forward();
      } else {
        animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: widget.scale,
      child: AnimatedBuilder(
        animation: animationController,
        builder: (context, _) {
          return CustomPaint(
            size: Size.square(widget.size),
            painter: PlayPauseIconPainter(
              progress: animationController.value,
              color: widget.color ?? const Color(0xFFFFFFFF),
            ),
          );
        },
      ),
    );
  }
}

class AdaptiveButton extends StatelessWidget {
  final double? iconSize;
  final VoidCallback? onPressed;
  final Widget icon;

  const AdaptiveButton({
    super.key,
    this.iconSize,
    this.onPressed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final Widget content = Center(
      child: IconTheme.merge(
        data: IconThemeData(size: iconSize ?? 24.0),
        child: icon,
      ),
    );
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: MouseRegion(
        cursor:
            onPressed != null ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: SizedBox(
            width: iconSize != null ? iconSize! * 2 : null,
            height: iconSize != null ? iconSize! * 2 : null,
            child: content,
          ),
        ),
      ),
    );
  }
}
