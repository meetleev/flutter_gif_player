import 'package:flutter/painting.dart';

import '../progress_colors.dart';

const Color _defaultCupertinoBackgroundColor = Color.fromRGBO(41, 41, 41, 0.7);
const Color _defaultCupertinoIconColor = Color.fromARGB(255, 200, 200, 200);
const Color _defaultMaterialBackgroundColor = Color(0x1F000000);
const Color _defaultMaterialIconColor = Color(0xFFFFFFFF);

/// Configuration options for the built-in playback controls.
class GifPlayerControlsConfiguration {
  /// Colors used for the Material-style progress bar.
  final ProgressColors? materialProgressColors;

  /// Colors used for the Cupertino-style progress bar.
  final ProgressColors? cupertinoProgressColors;

  /// Bottom offset applied to the controls bar.
  final double paddingBottom;

  /// Background color for the Cupertino-style controls bar.
  final Color cupertinoBackgroundColor;

  /// Background color for the Material-style controls bar.
  final Color materialBackgroundColor;

  /// Icon and text color for the Material-style controls.
  final Color materialIconColor;

  /// Icon and text color for the Cupertino-style controls.
  final Color cupertinoIconColor;

  /// Creates a [GifPlayerControlsConfiguration].
  const GifPlayerControlsConfiguration({
    this.materialProgressColors,
    this.cupertinoProgressColors,
    this.paddingBottom = 0,
    this.materialBackgroundColor = _defaultMaterialBackgroundColor,
    this.materialIconColor = _defaultMaterialIconColor,
    this.cupertinoBackgroundColor = _defaultCupertinoBackgroundColor,
    this.cupertinoIconColor = _defaultCupertinoIconColor,
  });
}
