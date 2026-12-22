# gif_player
[![Pub](https://img.shields.io/pub/v/gif_player.svg?style=flat-square)](https://pub.dev/packages/gif_player)
[![Pub Points](https://img.shields.io/pub/points/gif_player?style=flat-square)](https://pub.dev/packages/gif_player/score)
[![License](https://img.shields.io/github/license/meetleev/flutter_gif_player?style=flat-square)](https://github.com/meetleev/flutter_gif_player/blob/main/LICENSE)
[![support](https://img.shields.io/badge/platform-android%20|%20ios%20|%20web%20|%20wasm%20|%20macos%20|%20windows%20|%20linux%20-blue.svg)](https://pub.dev/packages/gif_player)

A Flutter GIF player widget and controller for playing animated GIFs with play, pause, seek, loop, playback speed, and progress bar controls across Android, iOS, macOS, Windows, Linux, and Web (including WebAssembly / Wasm). Built purely on `package:flutter/widgets.dart` with zero Material/Cupertino dependency.

## Preview

![Flutter gif_player animated GIF playback with progress bar controls](https://raw.githubusercontent.com/meetleev/static_resources/main/gif_player/gif_player.gif)

## Getting Started

```bash
flutter pub add gif_player
```

Or add the package manually to your `pubspec.yaml`:

```yaml
dependencies:
  gif_player: ^0.2.0
```

## Features
* Play, pause, seek frame-by-frame, loop, and adjust playback speed (`playbackSpeed` / `setPlaybackSpeed`)
* Load GIFs from **asset**, **network** (with optional `httpClient` injection), **file**, or **memory** (`Uint8List`)
* Built-in error state (`value.hasError`, `value.errorDescription`, `errorBuilder`, and `GifPlayerEventType.error`)
* Built-in platform-adaptive controls bar and progress scrubber, or supply custom controls
* Listen to lifecycle events (`initialized`, `play`, `pause`, `seekTo`, `finished`, `controlsVisibleChange`, `error`)
* Full Web and Wasm compatibility (no `dart:io` or `dart:html` in common code)
* Zero `material.dart` / `cupertino.dart` dependency

## Supported Data Sources

| Data Source | Android | iOS | macOS | Windows | Linux | Web / Wasm |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `GifPlayerDataSource.asset` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `GifPlayerDataSource.network` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `GifPlayerDataSource.memory` (`Uint8List`) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `GifPlayerDataSource.file` | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ |

> **Note for Web / Wasm:** `GifPlayerDataSource.file` is not supported on Web because browser runtimes do not allow direct filesystem path access. Use `GifPlayerDataSource.asset`, `GifPlayerDataSource.network`, or `GifPlayerDataSource.memory` instead.

## Usage

```dart
import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:gif_player/gif_player.dart';
import 'package:http/http.dart' as http;

// Asset source with errorBuilder and playback speed
final assetController = GifPlayerController(
  dataSource: GifPlayerDataSource.asset('assets/test.gif'),
  loop: true,
  playbackSpeed: 1.5,
  errorBuilder: (context, error) => Text('Failed to load GIF: $error'),
);

// Network source (with optional HTTP headers and reusable http.Client)
final client = http.Client();
final networkController = GifPlayerController(
  dataSource: GifPlayerDataSource.network(
    'https://example.com/animation.gif',
    headers: const {'Authorization': 'Bearer token'},
  ),
  httpClient: client,
);

// Memory source (works on all platforms including Web/Wasm)
final memoryController = GifPlayerController(
  dataSource: GifPlayerDataSource.memory(Uint8List.fromList(gifBytes)),
);

// File source (Android, iOS, macOS, Windows, Linux only)
final fileController = GifPlayerController(
  dataSource: GifPlayerDataSource.file('/path/to/animation.gif'),
);

// Listen to playback events
final subscription = assetController.addPlayerEventListener((event) {
  debugPrint('Event: ${event.eventType}, data: ${event.data}');
});

// Change playback speed dynamically
assetController.setPlaybackSpeed(2.0);

// Build the widget (automatically disposes controller by default)
GifPlayer(
  controller: assetController,
  fit: BoxFit.contain,
);

// Cancel your event subscription in State.dispose().
// If you set isAutoDisposeController: false, also call controller.dispose().
// The controller does not close an injected httpClient.
subscription.cancel();
```

## Custom Controls & Styling

Customize the built-in progress bar colors, spacing, placeholder, error UI, or supply your own controls widget:

```dart
final controller = GifPlayerController(
  dataSource: GifPlayerDataSource.asset('assets/test.gif'),
  placeholder: const Center(child: Text('Loading GIF...')),
  errorBuilder: (context, error) => Center(child: Text('Error: $error')),
  controlsConf: GifPlayerControlsConfiguration(
    paddingBottom: 12,
    materialProgressColors: ProgressColors(
      playedColor: const Color(0xFF2196F3),
      handleColor: const Color(0xFFFFFFFF),
      backgroundColor: const Color(0x66FFFFFF),
    ),
    cupertinoProgressColors: ProgressColors(
      playedColor: const Color(0xFFFFFFFF),
      handleColor: const Color(0xFFFFFFFF),
      backgroundColor: const Color(0x33FFFFFF),
    ),
  ),
  // Or hide built-in controls entirely (showControls: false) / provide customControls:
  // customControls: const MyCustomGifControls(),
);
```

## Controller API & Events

| Method / Property | Description |
| :--- | :--- |
| `initialize()` | Loads and decodes GIF frames from `dataSource`. |
| `play()` | Starts or resumes GIF playback. |
| `pause()` | Pauses playback at the current frame. |
| `seekTo(int position)` | Jumps to a frame index (clamped to `[0, duration]`). |
| `setLoop(bool loop)` | Enables or disables looping playback. |
| `setPlaybackSpeed(double speed)` | Adjusts playback speed multiplier (`speed > 0`). |
| `addPlayerEventListener(listener)` | Subscribes to `GifPlayerEvent` updates; returns a `StreamSubscription`. |
| `value` | Current `GifPlayerValue` (`isInitialized`, `isPlaying`, `isLooping`, `isCompleted`, `position`, `duration`, `size`, `playbackSpeed`, `hasError`, `errorDescription`). |
| `dispose()` | Cancels frame timer, releases decoded frame images, and closes the event stream. |

**`GifPlayerEventType` values:** `initialized`, `play`, `pause`, `seekTo`, `finished`, `controlsVisibleChange`, `error`.
