import 'player_event_type.dart';

/// Callback signature for listening to [GifPlayerEvent] emissions.
typedef GifPlayerEventListener = void Function(GifPlayerEvent event);

/// Event emitted by `GifPlayerController` during playback lifecycle changes.
class GifPlayerEvent {
  /// The type of event. See [GifPlayerEventType].
  final GifPlayerEventType eventType;

  /// Optional payload associated with the event (e.g., frame index for
  /// [GifPlayerEventType.seekTo] or visibility bool for
  /// [GifPlayerEventType.controlsVisibleChange]).
  final Object? data;

  /// Creates a [GifPlayerEvent] with the given [eventType] and optional [data].
  GifPlayerEvent({required this.eventType, this.data});
}
