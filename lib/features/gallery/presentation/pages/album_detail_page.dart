import 'package:flutter/material.dart';
import '../../../../core/ads/ad_config.dart';
import '../../../../core/ads/configurable_banner_ad.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../domain/entities/media_album.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/usecases/get_media_items.dart';
import '../widgets/media_grid_tile.dart';
import 'media_viewer_page.dart';
import 'slideshow_page.dart';

class AlbumDetailPage extends StatefulWidget {
  const AlbumDetailPage({
    super.key,
    required this.album,
  });

  final MediaAlbum album;

  @override
  State<AlbumDetailPage> createState() => _AlbumDetailPageState();
}

class _AlbumDetailPageState extends State<AlbumDetailPage> {
  late Future<List<MediaItem>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = sl<GetMediaItems>()(album: widget.album, pageSize: 500);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.album.name),
        actions: [
          FutureBuilder<List<MediaItem>>(
            future: _itemsFuture,
            builder: (context, snapshot) {
              final items = snapshot.data;
              if (items == null || items.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: 'Album Slideshow',
                icon: const Icon(Icons.slideshow_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SlideshowPage(items: items),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<MediaItem>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return const Center(child: Text('No media found in this album.'));
          }

          final columns = ResponsiveLayout.mediaGridColumns(
            MediaQuery.sizeOf(context).width,
          );

          return GridView.builder(
            padding: const EdgeInsets.all(6),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return MediaGridTile(
                item: item,
                isSelected: false,
                isSelectionMode: false,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => MediaViewerPage(
                        items: items,
                        initialIndex: index,
                        source: 'album',
                      ),
                    ),
                  );
                },
                onLongPress: () {},
              );
            },
          );
        },
      ),
      bottomNavigationBar: const SafeArea(
        child: ConfigurableBannerAd(
          placementId: AdPlacements.albumDetailBanner,
        ),
      ),
    );
  }
}
