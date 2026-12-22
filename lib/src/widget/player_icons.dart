import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A lightweight rotating arc loading indicator built on `flutter/widgets.dart`.
class GifLoadingIndicator extends StatefulWidget {
  final double size;
  final Color color;
  final double strokeWidth;

  const GifLoadingIndicator({
    super.key,
    this.size = 24.0,
    this.color = const Color(0xFFFFFFFF),
    this.strokeWidth = 2.5,
  });

  @override
  State<GifLoadingIndicator> createState() => _GifLoadingIndicatorState();
}

class _GifLoadingIndicatorState extends State<GifLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.rotate(
            angle: _controller.value * 2 * math.pi,
            child: child,
          );
        },
        child: CustomPaint(
          painter: _SpinnerPainter(
            color: widget.color,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final trackPaint =
        Paint()
          ..color = color.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 0.75,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// A vector replay icon built on `flutter/widgets.dart`.
class ReplayIcon extends StatelessWidget {
  final Color? color;
  final double size;

  const ReplayIcon({super.key, this.color, this.size = 32.0});

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? const Color(0xFFFFFFFF);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ReplayIconPainter(color: iconColor)),
    );
  }
}

class _ReplayIconPainter extends CustomPainter {
  const _ReplayIconPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = math.max(1.8, math.min(w, h) * 0.09);
    final center = Offset(w / 2, h / 2 + h * 0.03);
    final radius = math.min(w, h) * 0.32;

    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi * 0.5;
    const sweepAngle = math.pi * 1.55;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );

    // Arrowhead pointing counter-clockwise from the top of the circle.
    final tip = Offset(center.dx - stroke * 1.5, center.dy - radius);
    final arrowSize = stroke * 1.6;
    final arrowPath =
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(tip.dx + arrowSize * 1.25, tip.dy - arrowSize * 0.9)
          ..lineTo(tip.dx + arrowSize * 1.25, tip.dy + arrowSize * 0.9)
          ..close();

    final fillPaint =
        Paint()
          ..color = color
          ..style = PaintingStyle.fill;
    canvas.drawPath(arrowPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _ReplayIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Morphs between a play triangle (`progress == 0`) and two pause bars (`progress == 1`).
class PlayPauseIconPainter extends CustomPainter {
  const PlayPauseIconPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final w = size.width;
    final h = size.height;

    Offset lerpOffset(Offset a, Offset b) {
      return Offset(
        (a.dx + (b.dx - a.dx) * t) * w,
        (a.dy + (b.dy - a.dy) * t) * h,
      );
    }

    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.fill;

    // Left half morphs from left half of triangle to left pause bar.
    final leftPath =
        Path()
          ..moveTo(
            lerpOffset(const Offset(0.22, 0.16), const Offset(0.20, 0.18)).dx,
            lerpOffset(const Offset(0.22, 0.16), const Offset(0.20, 0.18)).dy,
          )
          ..lineTo(
            lerpOffset(const Offset(0.51, 0.33), const Offset(0.41, 0.18)).dx,
            lerpOffset(const Offset(0.51, 0.33), const Offset(0.41, 0.18)).dy,
          )
          ..lineTo(
            lerpOffset(const Offset(0.51, 0.67), const Offset(0.41, 0.82)).dx,
            lerpOffset(const Offset(0.51, 0.67), const Offset(0.41, 0.82)).dy,
          )
          ..lineTo(
            lerpOffset(const Offset(0.22, 0.84), const Offset(0.20, 0.82)).dx,
            lerpOffset(const Offset(0.22, 0.84), const Offset(0.20, 0.82)).dy,
          )
          ..close();

    // Right half morphs from right half of triangle to right pause bar.
    final rightPath =
        Path()
          ..moveTo(
            lerpOffset(const Offset(0.50, 0.32), const Offset(0.59, 0.18)).dx,
            lerpOffset(const Offset(0.50, 0.32), const Offset(0.59, 0.18)).dy,
          )
          ..lineTo(
            lerpOffset(const Offset(0.84, 0.50), const Offset(0.80, 0.18)).dx,
            lerpOffset(const Offset(0.84, 0.50), const Offset(0.80, 0.18)).dy,
          )
          ..lineTo(
            lerpOffset(const Offset(0.84, 0.50), const Offset(0.80, 0.82)).dx,
            lerpOffset(const Offset(0.84, 0.50), const Offset(0.80, 0.82)).dy,
          )
          ..lineTo(
            lerpOffset(const Offset(0.50, 0.68), const Offset(0.59, 0.82)).dx,
            lerpOffset(const Offset(0.50, 0.68), const Offset(0.59, 0.82)).dy,
          )
          ..close();

    canvas.drawPath(leftPath, paint);
    canvas.drawPath(rightPath, paint);
  }

  @override
  bool shouldRepaint(covariant PlayPauseIconPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// A circular skip-1-frame icon built on `flutter/widgets.dart`.
class SkipFrameIcon extends StatelessWidget {
  final bool forward;
  final Color color;
  final double size;

  const SkipFrameIcon({
    super.key,
    required this.forward,
    required this.color,
    this.size = 18.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _SkipArcPainter(forward: forward, color: color),
          ),
          Transform.translate(
            offset: Offset(0, size * 0.06),
            child: Text(
              '1',
              style: TextStyle(
                color: color,
                fontSize: size * 0.42,
                fontWeight: FontWeight.bold,
                height: 1.0,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkipArcPainter extends CustomPainter {
  const _SkipArcPainter({required this.forward, required this.color});

  final bool forward;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = math.max(1.2, math.min(w, h) * 0.085);
    final center = Offset(w / 2, h / 2 + h * 0.06);
    final radius = math.min(w, h) * 0.39;

    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi * 0.5;
    final sweepAngle = forward ? -math.pi * 1.55 : math.pi * 1.55;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );

    final arrowSize = stroke * 1.65;
    final tipY = center.dy - radius;
    final tipX = center.dx + (forward ? arrowSize * 0.8 : -arrowSize * 0.8);
    final baseX = center.dx + (forward ? -arrowSize * 0.55 : arrowSize * 0.55);

    final arrowPath =
        Path()
          ..moveTo(tipX, tipY)
          ..lineTo(baseX, tipY - arrowSize * 0.8)
          ..lineTo(baseX, tipY + arrowSize * 0.8)
          ..close();

    final fillPaint =
        Paint()
          ..color = color
          ..style = PaintingStyle.fill;
    canvas.drawPath(arrowPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _SkipArcPainter oldDelegate) =>
      oldDelegate.forward != forward || oldDelegate.color != color;
}
