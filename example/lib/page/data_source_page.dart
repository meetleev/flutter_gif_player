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
  GifPlayerController? _controller;

  GifPlayerController get controller => _controller!;
  final GroupButtonController _groupButtonController = GroupButtonController(
    selectedIndex: 0,
  );

  List<GifPlayerDataSourceType> get _availableTypes => [
    GifPlayerDataSourceType.asset,
    GifPlayerDataSourceType.network,
    if (!kIsWeb) GifPlayerDataSourceType.file,
    GifPlayerDataSourceType.memory,
  ];

  @override
  void initState() {
    super.initState();
    _controller = GifPlayerController(
      dataSource: GifPlayerDataSource.asset(assetGifUrl),
    );
  }

  void _loadGif(GifPlayerDataSourceType type) {
    switch (type) {
      case GifPlayerDataSourceType.asset:
        _controller = GifPlayerController(
          dataSource: GifPlayerDataSource.asset(assetGifUrl),
        );
        setState(() {});
        break;
      case GifPlayerDataSourceType.network:
        _controller = GifPlayerController(
          dataSource: GifPlayerDataSource.network(remoteGifUrl),
          controlsConf: const GifPlayerControlsConfiguration(paddingBottom: 10),
        );
        setState(() {});
        break;
      case GifPlayerDataSourceType.file:
        getTemporaryDirectory().then((directory) {
          if (!mounted) return;
          final String url = '${directory.path}/$fileGifName';
          _controller = GifPlayerController(
            dataSource: GifPlayerDataSource.file(url),
          );
          setState(() {});
        });
        break;
      case GifPlayerDataSourceType.memory:
        rootBundle.load(assetGifUrl).then((data) {
          if (!mounted) return;
          _controller = GifPlayerController(
            dataSource: GifPlayerDataSource.memory(data.buffer.asUint8List()),
          );
          setState(() {});
        });
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableTypes = _availableTypes;
    final buttonLabels = availableTypes.map((type) => type.name).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Data source')),
      body:
          null != _controller
              ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      alignment: Alignment.topCenter,
                      child: GroupButton(
                        controller: _groupButtonController,
                        buttons: buttonLabels,
                        onSelected: (title, idx, selected) {
                          _groupButtonController.selectIndex(idx);
                          _loadGif(availableTypes[idx]);
                        },
                      ),
                    ),
                    GifPlayer(controller: controller),
                  ],
                ),
              )
              : const SizedBox.shrink(),
    );
  }
}
