import 'package:example/constants.dart';
import 'package:flutter/material.dart';
import 'package:gif_player/gif_player.dart';
import 'package:group_button/group_button.dart';

class ProgressBarPaddingBottomPage extends StatefulWidget {
  const ProgressBarPaddingBottomPage({super.key});

  @override
  State<ProgressBarPaddingBottomPage> createState() =>
      _ProgressBarPaddingBottomPageState();
}

class _ProgressBarPaddingBottomPageState
    extends State<ProgressBarPaddingBottomPage> {
  late GifPlayerController _controller;
  final GroupButtonController _groupButtonController = GroupButtonController(
    selectedIndex: 0,
  );

  @override
  void initState() {
    super.initState();
    _controller = _createController(20);
  }

  GifPlayerController _createController(double paddingBottom) {
    return GifPlayerController(
      dataSource: GifPlayerDataSource.asset(assetGifUrl),
      controlsConf: GifPlayerControlsConfiguration(
        paddingBottom: paddingBottom,
      ),
    );
  }

  void _loadGif(double paddingBottom) {
    setState(() {
      _controller = _createController(paddingBottom);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('progress bar padding bottom')),
      body: ListView(
        children: [
          GroupButton(
            controller: _groupButtonController,
            buttons: const [20, 40, 60, 80, 100],
            onSelected: (int title, idx, selected) {
              _groupButtonController.selectIndex(idx);
              _loadGif(title.toDouble());
            },
          ),
          GifPlayer(controller: _controller),
        ],
      ),
    );
  }
}
