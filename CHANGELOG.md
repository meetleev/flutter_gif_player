## 0.2.0
* Fixed WebAssembly (Wasm) compatibility by replacing `if (dart.library.html)` conditional import with `if (dart.library.js_interop)` in `GifPlayerController`.
* Migrated all library code to pure `package:flutter/widgets.dart` with custom vector icons/indicators, resolving all Flutter 3.50 `flutter/material.dart` and `flutter/cupertino.dart` deprecation warnings without adding external dependencies.
* Added `GifPlayerDataSource.memory(Uint8List bytes)` for playing GIFs directly from memory (ideal for Web and dynamically loaded bytes).
* Added optional `width` and `height` parameters to `GifPlayer` (forwarded to `RawImage`), and polished custom icon geometry and the `example` app UI & network source.
* Added `playbackSpeed` (`setPlaybackSpeed`), optional `httpClient` injection, `errorBuilder`, `GifPlayerValue.errorDescription`/`hasError`, and `GifPlayerEventType.error`.
* Fixed GPU/image memory leaks by disposing `Codec` instances and decoded `ui.Image` frames on re-initialization, decode errors, and `dispose()`.
* Added request token guards to `initialize()` to prevent concurrent race conditions and eliminated unhandled async errors when `isAutoInitialize` is `true`.
* Replaced `Future.delayed` playback loop with a cancelable `Timer` to prevent duplicate concurrent loops, and emitted `GifPlayerEventType.play` immediately when playback starts.
* Unified `PlayerControls` under a single `ListenableBuilder` so `isInitialized` and `hasError` transitions rebuild automatically.
* Fixed hidden `CenterPlayButton` intercepting taps (`IgnorePointer`), hit-area tap-through (`HitTestBehavior.opaque`), `MaterialControls` colors, backward skip icon arc symmetry, and `TextDecoration.none` for standalone `WidgetsApp` usage.
* Fixed `ProgressBar` drag-cancel recovery (`onHorizontalDragCancel`), handle edge clipping via horizontal inset, single-frame division-by-zero (`NaN`), listener lifecycle (`didUpdateWidget`/`dispose`), and accurate `shouldRepaint`.
* Removed side-effect mutation in `currentFrame` getter, fixed empty network response handling, and guarded `dispose()` race conditions.
* Removed `/test/` from `.gitignore`, fixed `dartdoc` unresolved reference warnings, improved public API documentation, updated `pubspec.yaml` metadata/topics, fixed `README.md` usage snippet and preview URL, cleaned up the example app (including Wasm compatibility and `memory` demo), and added comprehensive unit and widget tests.

## 0.1.1
* Fixed compatibility issues with Flutter Wasm runtime by removing `dart:io` dependency from common code.

## 0.1.0
* Fixed compilation errors encountered when using the package on the Web platform
  
## 0.0.8
* Updates minimum supported SDK version to Flutter 3.29/Dart 3.7.
  
## 0.0.7
* Updates minimum supported SDK version to Flutter 3.19/Dart 3.3.

## 0.0.6
* fixed some bugs
* supported FullScreen;
* Updates minimum supported SDK version to Flutter 3.16/Dart 3.2.
  
## 0.0.5

* fixed some bugs

## 0.0.4

* Fixed an issue where an error was reported when adding GifPlayer to the list with infinite height or infinite width.

## 0.0.1

* initial release.
