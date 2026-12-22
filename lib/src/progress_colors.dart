import 'package:flutter/rendering.dart';

/// Paint styles used to render the GIF playback progress bar.
class ProgressColors {
  /// Creates a [ProgressColors] configuration.
  ProgressColors({
    Color playedColor = const Color.fromRGBO(255, 0, 0, 0.7),
    Color bufferedColor = const Color.fromRGBO(30, 30, 200, 0.2),
    Color handleColor = const Color.fromRGBO(200, 200, 200, 1.0),
    Color backgroundColor = const Color.fromRGBO(200, 200, 200, 0.5),
  }) : playedPaint = Paint()..color = playedColor,
       bufferedPaint = Paint()..color = bufferedColor,
       handlePaint = Paint()..color = handleColor,
       backgroundPaint = Paint()..color = backgroundColor;

  /// Paint used for the played portion of the progress bar.
  final Paint playedPaint;

  /// Paint used for the buffered portion of the progress bar.
  final Paint bufferedPaint;

  /// Paint used for the scrubber handle.
  final Paint handlePaint;

  /// Paint used for the inactive background track.
  final Paint backgroundPaint;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProgressColors &&
        other.playedPaint.color == playedPaint.color &&
        other.bufferedPaint.color == bufferedPaint.color &&
        other.handlePaint.color == handlePaint.color &&
        other.backgroundPaint.color == backgroundPaint.color;
  }

  @override
  int get hashCode => Object.hash(
    playedPaint.color,
    bufferedPaint.color,
    handlePaint.color,
    backgroundPaint.color,
  );
}
