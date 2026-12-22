import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../gif_player_controller.dart';
import '../progress_colors.dart';

class ProgressBar extends StatefulWidget {
  ProgressBar(
    this.controller, {
    ProgressColors? colors,
    this.onDragEnd,
    this.onDragStart,
    this.onDragUpdate,
    super.key,
    required this.barHeight,
    required this.handleHeight,
    required this.drawShadow,
  }) : colors = colors ?? ProgressColors();

  final GifPlayerController controller;
  final ProgressColors colors;
  final Function()? onDragStart;
  final Function()? onDragEnd;
  final Function()? onDragUpdate;

  final double barHeight;
  final double handleHeight;
  final bool drawShadow;

  @override
  State<ProgressBar> createState() => _VideoProgressBarState();
}

class _VideoProgressBarState extends State<ProgressBar> {
  void listener() {
    if (!mounted) return;
    setState(() {});
  }

  bool _controllerWasPlaying = false;

  GifPlayerController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    controller.addListener(listener);
  }

  @override
  void didUpdateWidget(ProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(listener);
      widget.controller.addListener(listener);
    }
  }

  @override
  void dispose() {
    controller.removeListener(listener);
    super.dispose();
  }

  void _seekToRelativePosition(Offset globalPosition) {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || renderObject.size.width <= 0) {
      return;
    }
    final Offset tapPos = renderObject.globalToLocal(globalPosition);
    final double inset = math.min(
      widget.handleHeight,
      renderObject.size.width / 2,
    );
    final double trackWidth = renderObject.size.width - inset * 2;
    final double relative =
        trackWidth <= 0
            ? 0.0
            : ((tapPos.dx - inset) / trackWidth).clamp(0.0, 1.0);
    final int position =
        controller.value.duration <= 0
            ? 0
            : (controller.value.duration * relative).round();
    controller.seekTo(position);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: (DragStartDetails details) {
        if (!controller.value.isInitialized) {
          return;
        }
        _controllerWasPlaying = controller.value.isPlaying;
        if (_controllerWasPlaying) {
          controller.pause();
        }

        widget.onDragStart?.call();
      },
      onHorizontalDragUpdate: (DragUpdateDetails details) {
        if (!controller.value.isInitialized) {
          return;
        }

        _seekToRelativePosition(details.globalPosition);

        widget.onDragUpdate?.call();
      },
      onHorizontalDragEnd: (DragEndDetails details) {
        if (_controllerWasPlaying) {
          controller.play();
          _controllerWasPlaying = false;
        }

        widget.onDragEnd?.call();
      },
      onHorizontalDragCancel: () {
        if (_controllerWasPlaying) {
          controller.play();
          _controllerWasPlaying = false;
        }

        widget.onDragEnd?.call();
      },
      onTapDown: (TapDownDetails details) {
        if (!controller.value.isInitialized) {
          return;
        }
        _seekToRelativePosition(details.globalPosition);
      },
      child: Center(
        child: SizedBox.expand(
          child: ColoredBox(
            color: const Color(0x00000000),
            child: CustomPaint(
              painter: _ProgressBarPainter(
                value: controller.value,
                colors: widget.colors,
                barHeight: widget.barHeight,
                handleHeight: widget.handleHeight,
                drawShadow: widget.drawShadow,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressBarPainter extends CustomPainter {
  const _ProgressBarPainter({
    required this.value,
    required this.colors,
    required this.barHeight,
    required this.handleHeight,
    required this.drawShadow,
  });

  final GifPlayerValue value;
  final ProgressColors colors;

  final double barHeight;
  final double handleHeight;
  final bool drawShadow;

  @override
  bool shouldRepaint(covariant _ProgressBarPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.colors != colors ||
        oldDelegate.barHeight != barHeight ||
        oldDelegate.handleHeight != handleHeight ||
        oldDelegate.drawShadow != drawShadow;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double baseOffset = size.height / 2 - barHeight / 2;
    final double inset = math.min(handleHeight, size.width / 2);
    final double trackWidth = math.max(0.0, size.width - inset * 2);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(
          Offset(inset, baseOffset),
          Offset(inset + trackWidth, baseOffset + barHeight),
        ),
        const Radius.circular(4.0),
      ),
      colors.backgroundPaint,
    );
    if (!value.isInitialized) {
      return;
    }

    final double playedPartPercent =
        value.duration <= 0
            ? 1.0
            : (value.position / value.duration).clamp(0.0, 1.0);
    final double playedPartX = inset + playedPartPercent * trackWidth;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(
          Offset(inset, baseOffset),
          Offset(playedPartX, baseOffset + barHeight),
        ),
        const Radius.circular(4.0),
      ),
      colors.playedPaint,
    );

    final Offset handleCenter = Offset(playedPartX, baseOffset + barHeight / 2);
    if (drawShadow) {
      final Path shadowPath =
          Path()..addOval(
            Rect.fromCircle(center: handleCenter, radius: handleHeight),
          );

      canvas.drawShadow(shadowPath, const Color(0xFF000000), 0.2, false);
    }

    canvas.drawCircle(handleCenter, handleHeight, colors.handlePaint);
  }
}
