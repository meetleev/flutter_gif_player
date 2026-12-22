import 'package:example/constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gif_player/gif_player.dart';
import 'package:group_button/group_button.dart';
import 'package:path_provider/path_provider.dart';

class DataSourcePage extends StatefulWidget {
  const DataSourcePage({super.key});

  @override
  State<DataSourcePage> createState() => _DataSourcePageState();
}

class _DataSourcePageState extends State<DataSourcePage> {
  static const List<double> _speedOptions = [0.5, 1.0, 2.0];

  GifPlayerController? _controller;
  bool _loop = false;
  double _playbackSpeed = 1.0;

  final GroupButtonController _groupButtonController = GroupButtonController(
    selectedIndex: 0,
  );

  List<GifPlayerDataSourceType> get _availableTypes => [
    GifPlayerDataSourceType.asset,
    GifPlayerDataSourceType.network,
    if (!kIsWeb) GifPlayerDataSourceType.file,
    GifPlayerDataSourceType.memory,
  ];

  GifPlayerController _createController(
    GifPlayerDataSource dataSource, {
    GifPlayerControlsConfiguration? controlsConf,
  }) {
    return GifPlayerController(
      dataSource: dataSource,
      loop: _loop,
      playbackSpeed: _playbackSpeed,
      controlsConf: controlsConf,
      placeholder: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(color: Colors.white),
        ),
      ),
      errorBuilder:
          (context, error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Load failed: $error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
    );
  }

  @override
  void initState() {
    super.initState();
    _controller = _createController(GifPlayerDataSource.asset(assetGifUrl));
  }

  void _loadGif(GifPlayerDataSourceType type) {
    switch (type) {
      case GifPlayerDataSourceType.asset:
        _controller = _createController(GifPlayerDataSource.asset(assetGifUrl));
        setState(() {});
        break;
      case GifPlayerDataSourceType.network:
        _controller = _createController(
          GifPlayerDataSource.network(remoteGifUrl),
          controlsConf: const GifPlayerControlsConfiguration(paddingBottom: 10),
        );
        setState(() {});
        break;
      case GifPlayerDataSourceType.file:
        getTemporaryDirectory().then((directory) {
          if (!mounted) return;
          final String url = '${directory.path}/$fileGifName';
          _controller = _createController(GifPlayerDataSource.file(url));
          setState(() {});
        });
        break;
      case GifPlayerDataSourceType.memory:
        rootBundle.load(assetGifUrl).then((data) {
          if (!mounted) return;
          _controller = _createController(
            GifPlayerDataSource.memory(data.buffer.asUint8List()),
          );
          setState(() {});
        });
        break;
    }
  }

  void _toggleLoop(bool value) {
    setState(() {
      _loop = value;
      _controller?.setLoop(value);
    });
  }

  void _changeSpeed(double speed) {
    setState(() {
      _playbackSpeed = speed;
      _controller?.setPlaybackSpeed(speed);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final availableTypes = _availableTypes;
    final buttonLabels = availableTypes.map((type) => type.name).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Data source')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: GroupButton(
                  controller: _groupButtonController,
                  buttons: buttonLabels,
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
                  onSelected: (title, idx, selected) {
                    _groupButtonController.selectIndex(idx);
                    _loadGif(availableTypes[idx]);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ColoredBox(
                    color: Colors.black,
                    child:
                        _controller != null
                            ? GifPlayer(
                              controller: _controller!,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.contain,
                            )
                            : const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Loop'),
                          const SizedBox(width: 4),
                          Switch(value: _loop, onChanged: _toggleLoop),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final speed in _speedOptions) ...[
                            ChoiceChip(
                              label: Text('${speed}x'),
                              selected: _playbackSpeed == speed,
                              onSelected: (_) => _changeSpeed(speed),
                            ),
                            if (speed != _speedOptions.last)
                              const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ],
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
