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
      placeholder: const Center(
        child: CircularProgressIndicator(color: Colors.white),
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
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('progress bar padding bottom')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Bottom padding (px)',
                style: Theme.of(context).textTheme.labelLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Center(
                child: GroupButton(
                  controller: _groupButtonController,
                  buttons: const [20, 40, 60, 80, 100],
                  options: GroupButtonOptions(
                    spacing: 8,
                    runSpacing: 8,
                    borderRadius: BorderRadius.circular(20),
                    selectedColor: colorScheme.primary,
                    unselectedColor: colorScheme.surfaceContainerHighest,
                    selectedTextStyle: TextStyle(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedTextStyle: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  onSelected: (int title, idx, selected) {
                    _groupButtonController.selectIndex(idx);
                    _loadGif(title.toDouble());
                  },
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ColoredBox(
                    color: Colors.black,
                    child: GifPlayer(
                      controller: _controller,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
