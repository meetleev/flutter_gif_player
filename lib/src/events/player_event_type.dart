/// Types of events emitted by `GifPlayerController`.
enum GifPlayerEventType {
  /// Emitted once GIF frames have been decoded and the player is ready.
  initialized,

  /// Emitted when playback starts or resumes.
  play,

  /// Emitted when playback pauses.
  pause,

  /// Emitted when seeking to a frame index; event `data` is the clamped `int` index.
  seekTo,

  /// Emitted when non-looping playback reaches the last frame.
  finished,

  /// Emitted when controls visibility changes; event `data` is a `bool`.
  controlsVisibleChange,

  /// Emitted when loading or decoding the GIF fails; event `data` is the error object.
  error,
}
