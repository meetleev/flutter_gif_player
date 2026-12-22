import 'dart:async';

import 'package:example/constants.dart';
import 'package:flutter/material.dart';
import 'package:gif_player/gif_player.dart';

class GifPlayerEventPage extends StatefulWidget {
  const GifPlayerEventPage({super.key});

  @override
  State<GifPlayerEventPage> createState() => _GifPlayerEventPageState();
}

class _GifPlayerEventPageState extends State<GifPlayerEventPage> {
  late final GifPlayerController _controller;
  StreamSubscription<GifPlayerEvent>? _eventSubscription;
  String _event = 'waiting...';

  @override
  void initState() {
    super.initState();
    _controller = GifPlayerController(
      isFullScreen: true,
      dataSource: GifPlayerDataSource.asset(assetGifUrl),
      controlsConf: const GifPlayerControlsConfiguration(paddingBottom: 20),
      placeholder: const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
    _eventSubscription = _controller.addPlayerEventListener(_onPlayerEvent);
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _eventSubscription = null;
    super.dispose();
  }

  void _onPlayerEvent(GifPlayerEvent event) {
    final params = event.data;
    switch (event.eventType) {
      case GifPlayerEventType.initialized:
        _event = 'initialized';
        break;
      case GifPlayerEventType.play:
        _event = 'play';
        break;
      case GifPlayerEventType.pause:
        _event = 'pause';
        break;
      case GifPlayerEventType.seekTo:
        _event = 'seekTo $params';
        break;
      case GifPlayerEventType.controlsVisibleChange:
        _event =
            'controlsVisibleChange ${params as bool ? 'visible' : 'invisible'}';
        break;
      case GifPlayerEventType.finished:
        _event = 'finished';
        break;
      case GifPlayerEventType.error:
        _event = 'error $params';
        break;
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GifPlayer Event')),
      body: ColoredBox(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: GifPlayer(controller: _controller, fit: BoxFit.contain),
            ),
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Event: $_event',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
