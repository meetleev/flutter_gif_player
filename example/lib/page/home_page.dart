import 'package:example/constants.dart';
import 'package:example/page/data_source_page.dart';
import 'package:example/page/gif_player_event_page.dart';
import 'package:example/utils/asset_file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'progress_bar_padding_bottom_page.dart';

class MaterialHomePage extends StatefulWidget {
  const MaterialHomePage({super.key, required this.title});

  final String title;

  @override
  State<MaterialHomePage> createState() => _MaterialHomePageState();
}

class _MaterialHomePageState extends State<MaterialHomePage> {
  @override
  void initState() {
    super.initState();
    _saveAssetVideoToFile();
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildExampleItems();
    return Scaffold(
      appBar: AppBar(title: const Text('gif player test')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) => items[index],
      ),
    );
  }

  List<Widget> _buildExampleItems() {
    return [
      _buildExampleElementWidget(
        icon: Icons.perm_media_outlined,
        title: 'Data source',
        subtitle: 'Asset, network, file, and memory sources with speed & loop',
        onTap: () => _navigateToPage(const DataSourcePage()),
      ),
      _buildExampleElementWidget(
        icon: Icons.vertical_align_bottom_outlined,
        title: 'GifPlayer bottom bar padding bottom',
        subtitle: 'Adjust the controls bar bottom offset dynamically',
        onTap: () => _navigateToPage(const ProgressBarPaddingBottomPage()),
      ),
      _buildExampleElementWidget(
        icon: Icons.bolt_outlined,
        title: 'GifPlayer event',
        subtitle: 'Inspect initialized, play, pause, seek, and finish events',
        onTap: () => _navigateToPage(const GifPlayerEventPage()),
      ),
    ];
  }

  Future<void> _navigateToPage(Widget routeWidget) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => routeWidget),
    );
  }

  Widget _buildExampleElementWidget({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          child: Icon(icon),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  /// Save gif to file, so we can use it later
  Future<void> _saveAssetVideoToFile() async {
    if (kIsWeb) return;
    final content = await rootBundle.load(assetGifUrl);
    await saveAssetBytesToFile(content.buffer.asUint8List(), fileGifName);
  }
}
