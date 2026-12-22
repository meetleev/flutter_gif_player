import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gif_player/gif_player.dart';
import 'package:gif_player/src/widget/progress_bar.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Minimal valid 1x1 single-frame GIF89a (100ms delay).
final Uint8List _singleFrameGifBytes = Uint8List.fromList([
  0x47, 0x49, 0x46, 0x38, 0x39, 0x61, // GIF89a
  0x01, 0x00, 0x01, 0x00, // 1x1
  0x80, 0x00, 0x00, // GCT flag=1, 2 colors
  0xFF, 0x00, 0x00, // color 0: red
  0x00, 0x00, 0xFF, // color 1: blue
  0x21, 0xF9, 0x04, 0x00, 0x0A, 0x00, 0x00, 0x00, // GCE: 100ms delay
  0x2C, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, // descriptor
  0x02, 0x02, 0x4C, 0x01, 0x00, // LZW data (color 1)
  0x3B, // trailer
]);

/// Minimal valid 1x1 two-frame animated GIF89a (100ms delay per frame).
final Uint8List _twoFrameGifBytes = Uint8List.fromList([
  0x47, 0x49, 0x46, 0x38, 0x39, 0x61, // GIF89a
  0x01, 0x00, 0x01, 0x00, // 1x1
  0x80, 0x00, 0x00, // GCT flag=1, 2 colors
  0xFF, 0x00, 0x00, // color 0: red
  0x00, 0x00, 0xFF, // color 1: blue
  // NETSCAPE2.0 looping extension
  0x21, 0xFF, 0x0B,
  0x4E, 0x45, 0x54, 0x53, 0x43, 0x41, 0x50, 0x45, 0x32, 0x2E, 0x30,
  0x03, 0x01, 0x00, 0x00, 0x00,
  // Frame 0 (red, 100ms)
  0x21, 0xF9, 0x04, 0x04, 0x0A, 0x00, 0x00, 0x00,
  0x2C, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00,
  0x02, 0x02, 0x44, 0x01, 0x00,
  // Frame 1 (blue, 100ms)
  0x21, 0xF9, 0x04, 0x04, 0x0A, 0x00, 0x00, 0x00,
  0x2C, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00,
  0x02, 0x02, 0x4C, 0x01, 0x00,
  0x3B, // trailer
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GifPlayerDataSource', () {
    test('factory constructors set expected fields', () {
      final asset = GifPlayerDataSource.asset('assets/a.gif', package: 'pkg');
      expect(asset.type, GifPlayerDataSourceType.asset);
      expect(asset.url, 'assets/a.gif');
      expect(asset.package, 'pkg');
      expect(asset.headers, isEmpty);
      expect(asset.bytes, isNull);

      final network = GifPlayerDataSource.network(
        'https://example.com/a.gif',
        headers: const {'X-Test': '1'},
      );
      expect(network.type, GifPlayerDataSourceType.network);
      expect(network.url, 'https://example.com/a.gif');
      expect(network.headers, const {'X-Test': '1'});
      expect(network.package, isNull);
      expect(network.bytes, isNull);

      final file = GifPlayerDataSource.file('/tmp/a.gif');
      expect(file.type, GifPlayerDataSourceType.file);
      expect(file.url, '/tmp/a.gif');
      expect(file.package, isNull);
      expect(file.headers, isEmpty);
      expect(file.bytes, isNull);

      final memory = GifPlayerDataSource.memory(_singleFrameGifBytes);
      expect(memory.type, GifPlayerDataSourceType.memory);
      expect(memory.url, isEmpty);
      expect(memory.package, isNull);
      expect(memory.headers, isEmpty);
      expect(memory.bytes, _singleFrameGifBytes);
    });
  });

  group('GifPlayerValue', () {
    test('defaults, copyWith, equality, and hashCode work correctly', () {
      final v1 = GifPlayerValue(duration: 3);
      expect(v1.isInitialized, isFalse);
      expect(v1.duration, 3);
      expect(v1.position, 0);
      expect(v1.isPlaying, isFalse);
      expect(v1.isLooping, isFalse);
      expect(v1.isCompleted, isFalse);
      expect(v1.isFullScreen, isFalse);
      expect(v1.size, Size.zero);

      final v2 = GifPlayerValue(duration: 3);
      expect(v1, equals(v2));
      expect(v1.hashCode, equals(v2.hashCode));

      final v3 = v1.copyWith(isInitialized: true, position: 2, isPlaying: true);
      expect(v3.isInitialized, isTrue);
      expect(v3.position, 2);
      expect(v3.isPlaying, isTrue);
      expect(v3.duration, 3);
      expect(v3, isNot(equals(v1)));

      expect(v1.playbackSpeed, 1.0);
      expect(v1.hasError, isFalse);
      final v4 = v1.copyWith(playbackSpeed: 2.0, errorDescription: 'boom');
      expect(v4.playbackSpeed, 2.0);
      expect(v4.hasError, isTrue);
      expect(v4.errorDescription, 'boom');
      final v5 = v4.copyWith(clearError: true);
      expect(v5.hasError, isFalse);
      expect(v5.errorDescription, isNull);
    });
  });

  group('GifPlayerController', () {
    test('initializes 2-frame memory GIF and emits initialized', () async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
      );
      addTearDown(controller.dispose);

      final events = <GifPlayerEventType>[];
      final sub = controller.addPlayerEventListener(
        (e) => events.add(e.eventType),
      );
      addTearDown(sub.cancel);

      await controller.initialize();
      await pumpEventQueue();

      expect(controller.value.isInitialized, isTrue);
      expect(controller.value.duration, 1);
      expect(controller.value.position, 0);
      expect(controller.value.size, const Size(1, 1));
      expect(events, [GifPlayerEventType.initialized]);
    });

    test('play emits play immediately and finishes non-looping GIF', () async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
        loop: false,
      );
      addTearDown(controller.dispose);

      final events = <GifPlayerEventType>[];
      final sub = controller.addPlayerEventListener(
        (e) => events.add(e.eventType),
      );
      addTearDown(sub.cancel);

      await controller.initialize();
      await controller.play();
      await pumpEventQueue();

      // play event is emitted immediately before playback completes.
      expect(controller.value.isPlaying, isTrue);
      expect(events, contains(GifPlayerEventType.play));
      expect(events, isNot(contains(GifPlayerEventType.finished)));

      // Repeated play() calls are idempotent and do not emit duplicate play events.
      await controller.play();
      expect(events.where((e) => e == GifPlayerEventType.play).length, 1);

      // Wait for 2 frames (100ms each) to finish with generous buffer.
      await Future<void>.delayed(const Duration(milliseconds: 350));

      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.isCompleted, isTrue);
      expect(controller.value.position, 1);
      expect(events, [
        GifPlayerEventType.initialized,
        GifPlayerEventType.play,
        GifPlayerEventType.finished,
      ]);
    });

    test('pause stops progression and emits pause', () async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
        loop: true,
      );
      addTearDown(controller.dispose);

      final events = <GifPlayerEventType>[];
      final sub = controller.addPlayerEventListener(
        (e) => events.add(e.eventType),
      );
      addTearDown(sub.cancel);

      await controller.initialize();
      await controller.play();
      controller.pause();
      final pausedPosition = controller.value.position;

      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.position, pausedPosition);
      expect(events.last, GifPlayerEventType.pause);
    });

    test('setLoop wraps position from last frame back to 0', () async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
      );
      addTearDown(controller.dispose);

      await controller.initialize();
      controller.setLoop(true);
      expect(controller.value.isLooping, isTrue);

      await controller.play();
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.isCompleted, isFalse);
      expect(controller.value.position, inInclusiveRange(0, 1));
    });

    test('seekTo clamps bounds, emits seekTo, and preserves state', () async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
      );
      addTearDown(controller.dispose);

      final seekEvents = <Object?>[];
      final sub = controller.addPlayerEventListener((e) {
        if (e.eventType == GifPlayerEventType.seekTo) {
          seekEvents.add(e.data);
        }
      });
      addTearDown(sub.cancel);

      await controller.initialize();

      await controller.seekTo(-5);
      expect(controller.value.position, 0);
      expect(controller.value.isPlaying, isFalse);

      await controller.seekTo(99);
      await pumpEventQueue();
      expect(controller.value.position, 1);
      expect(controller.value.isPlaying, isFalse);

      expect(seekEvents, [0, 1]);

      await controller.seekTo(0);
      await controller.play();
      await controller.seekTo(1);
      expect(controller.value.isPlaying, isTrue);
      expect(controller.value.position, 1);
    });

    test('handles single-frame GIF cleanly', () async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_singleFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
        loop: false,
      );
      addTearDown(controller.dispose);

      final events = <GifPlayerEventType>[];
      final sub = controller.addPlayerEventListener(
        (e) => events.add(e.eventType),
      );
      addTearDown(sub.cancel);

      await controller.initialize();
      expect(controller.value.duration, 0);
      expect(controller.value.position, 0);

      await controller.play();
      await pumpEventQueue();
      expect(controller.value.isPlaying, isFalse);
      expect(controller.value.isCompleted, isTrue);
      expect(events, [
        GifPlayerEventType.initialized,
        GifPlayerEventType.play,
        GifPlayerEventType.finished,
      ]);
    });

    test('empty memory bytes throws on initialize', () async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(Uint8List(0)),
        isAutoInitialize: false,
        isAutoPlay: false,
      );
      addTearDown(controller.dispose);

      await expectLater(controller.initialize(), throwsA(anything));
      expect(controller.value.isInitialized, isFalse);
    });

    test('dispose is idempotent and stops timer safely', () async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
      );
      await controller.initialize();
      await controller.play();
      controller.dispose();
      controller.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });

    test('loads network GIF using injected httpClient', () async {
      final client = MockClient((request) async {
        expect(request.headers['X-Custom'], 'abc');
        return http.Response.bytes(_twoFrameGifBytes, 200);
      });
      addTearDown(client.close);

      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.network(
          'https://example.com/test.gif',
          headers: const {'X-Custom': 'abc'},
        ),
        httpClient: client,
        isAutoInitialize: false,
        isAutoPlay: false,
      );
      addTearDown(controller.dispose);

      await controller.initialize();
      expect(controller.value.isInitialized, isTrue);
      expect(controller.value.hasError, isFalse);
      expect(controller.value.duration, 1);
    });

    test('records error and emits error event on empty 200 response', () async {
      final client = MockClient(
        (_) async => http.Response.bytes(const [], 200),
      );
      addTearDown(client.close);

      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.network(
          'https://example.com/empty.gif',
        ),
        httpClient: client,
        isAutoInitialize: false,
        isAutoPlay: false,
      );
      addTearDown(controller.dispose);

      final events = <GifPlayerEventType>[];
      final sub = controller.addPlayerEventListener(
        (e) => events.add(e.eventType),
      );
      addTearDown(sub.cancel);

      await expectLater(controller.initialize(), throwsA(anything));
      await pumpEventQueue();
      expect(controller.value.hasError, isTrue);
      expect(controller.value.isInitialized, isFalse);
      expect(events, [GifPlayerEventType.error]);
    });

    test('records error and emits error event on 404 response', () async {
      final client = MockClient((_) async => http.Response('Not Found', 404));
      addTearDown(client.close);

      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.network(
          'https://example.com/missing.gif',
        ),
        httpClient: client,
        isAutoInitialize: false,
        isAutoPlay: false,
      );
      addTearDown(controller.dispose);

      final events = <GifPlayerEventType>[];
      final sub = controller.addPlayerEventListener(
        (e) => events.add(e.eventType),
      );
      addTearDown(sub.cancel);

      await expectLater(controller.initialize(), throwsA(anything));
      await pumpEventQueue();
      expect(controller.value.hasError, isTrue);
      expect(controller.value.errorDescription, contains('404'));
      expect(events, [GifPlayerEventType.error]);
    });

    test(
      'auto-initialize failure records error without unhandled exception',
      () async {
        final controller = GifPlayerController(
          dataSource: GifPlayerDataSource.memory(Uint8List(0)),
          isAutoInitialize: true,
          isAutoPlay: false,
        );
        addTearDown(controller.dispose);

        await pumpEventQueue();
        expect(controller.value.hasError, isTrue);
        expect(controller.value.errorDescription, isNotNull);
        expect(controller.value.isInitialized, isFalse);
      },
    );

    test(
      'concurrent initialize calls complete cleanly without error',
      () async {
        final client = MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return http.Response.bytes(_twoFrameGifBytes, 200);
        });
        addTearDown(client.close);

        final controller = GifPlayerController(
          dataSource: GifPlayerDataSource.network(
            'https://example.com/slow.gif',
          ),
          httpClient: client,
          isAutoInitialize: false,
          isAutoPlay: false,
        );
        addTearDown(controller.dispose);

        await Future.wait([controller.initialize(), controller.initialize()]);
        expect(controller.value.isInitialized, isTrue);
        expect(controller.value.duration, 1);
      },
    );

    test(
      'setPlaybackSpeed updates speed and ignores non-positive values',
      () async {
        final controller = GifPlayerController(
          dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
          isAutoInitialize: false,
          isAutoPlay: false,
          playbackSpeed: 1.5,
        );
        addTearDown(controller.dispose);

        expect(controller.value.playbackSpeed, 1.5);
        controller.setPlaybackSpeed(0);
        controller.setPlaybackSpeed(-1);
        expect(controller.value.playbackSpeed, 1.5);

        await controller.initialize();
        controller.setPlaybackSpeed(2.0);
        expect(controller.value.playbackSpeed, 2.0);

        await controller.play();
        await Future<void>.delayed(const Duration(milliseconds: 220));
        expect(controller.value.isCompleted, isTrue);
        expect(controller.value.isPlaying, isFalse);
      },
    );
  });

  group('GifPlayer widget', () {
    testWidgets('renders purely with WidgetsApp/Directionality (no Material)', (
      tester,
    ) async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
        placeholder: const Text('loading'),
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 300)),
            child: SizedBox(
              width: 200,
              height: 150,
              child: GifPlayer(controller: controller),
            ),
          ),
        ),
      );

      expect(find.text('loading'), findsOneWidget);
      expect(find.byType(RawImage), findsNothing);

      await tester.runAsync(() => controller.initialize());
      await tester.pump();

      expect(find.text('loading'), findsNothing);
      expect(find.byType(RawImage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders single-frame GIF progress bar without NaN errors', (
      tester,
    ) async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_singleFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 300)),
            child: SizedBox(
              width: 200,
              height: 150,
              child: GifPlayer(controller: controller),
            ),
          ),
        ),
      );

      await tester.runAsync(() => controller.initialize());
      await tester.pump();

      expect(find.byType(RawImage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'cancels event subscription cleanly when isAutoDisposeController is false',
      (tester) async {
        final controller = GifPlayerController(
          dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
          isAutoInitialize: false,
          isAutoPlay: false,
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(400, 300)),
              child: GifPlayer(
                controller: controller,
                isAutoDisposeController: false,
              ),
            ),
          ),
        );

        await tester.pumpWidget(const SizedBox.shrink());

        // Initializing after widget disposal must not trigger setState errors.
        await tester.runAsync(() => controller.initialize());
        await tester.pump();

        expect(controller.value.isInitialized, isTrue);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('renders errorBuilder when initialization fails', (
      tester,
    ) async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(Uint8List(0)),
        isAutoInitialize: false,
        isAutoPlay: false,
        errorBuilder: (context, error) => Text('ERR: $error'),
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 300)),
            child: GifPlayer(controller: controller),
          ),
        ),
      );

      await expectLater(controller.initialize(), throwsA(anything));
      await tester.pump();

      expect(find.textContaining('ERR:'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'tapping center while playing hides controls instead of pausing',
      (tester) async {
        final controller = GifPlayerController(
          dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
          isAutoInitialize: false,
          isAutoPlay: false,
          isFullScreen: true,
          loop: true,
        );

        final visibilityEvents = <bool>[];
        final sub = controller.addPlayerEventListener((e) {
          if (e.eventType == GifPlayerEventType.controlsVisibleChange) {
            visibilityEvents.add(e.data! as bool);
          }
        });
        addTearDown(sub.cancel);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(400, 300)),
              child: SizedBox(
                width: 300,
                height: 200,
                child: GifPlayer(
                  controller: controller,
                  fit: BoxFit.fill,
                  isAutoDisposeController: true,
                ),
              ),
            ),
          ),
        );

        await tester.runAsync(() => controller.initialize());
        await tester.runAsync(() => controller.play());
        await tester.pump();

        expect(controller.value.isPlaying, isTrue);

        await tester.tapAt(tester.getCenter(find.byType(GifPlayer)));
        await tester.pump();
        await tester.pump();

        expect(controller.value.isPlaying, isTrue);
        expect(visibilityEvents, contains(false));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('ProgressBar drag cancel restores playing state', (
      tester,
    ) async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_twoFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
        loop: true,
      );

      await tester.runAsync(() => controller.initialize());
      await tester.runAsync(() => controller.play());

      bool dragEnded = false;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 200,
              height: 40,
              child: ProgressBar(
                controller,
                barHeight: 6,
                handleHeight: 6,
                drawShadow: false,
                onDragEnd: () => dragEnded = true,
              ),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(ProgressBar));
      final gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(controller.value.isPlaying, isFalse);

      // Simulate pointer cancel (e.g., interrupted by parent scrollable/system).
      await gesture.cancel();
      await tester.pump();

      expect(dragEnded, isTrue);
      expect(controller.value.isPlaying, isTrue);
      controller.dispose();
      expect(tester.takeException(), isNull);
    });

    testWidgets('forwards width and height to RawImage', (tester) async {
      final controller = GifPlayerController(
        dataSource: GifPlayerDataSource.memory(_singleFrameGifBytes),
        isAutoInitialize: false,
        isAutoPlay: false,
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 300)),
            child: GifPlayer(
              controller: controller,
              width: 200,
              height: 150,
              fit: BoxFit.contain,
            ),
          ),
        ),
      );

      await tester.runAsync(() => controller.initialize());
      await tester.pump();

      final rawImage = tester.widget<RawImage>(find.byType(RawImage));
      expect(rawImage.width, 200);
      expect(rawImage.height, 150);
      expect(rawImage.fit, BoxFit.contain);
      expect(tester.takeException(), isNull);
    });
  });
}
