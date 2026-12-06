import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/wallpaper_service.dart';
import '../../../editor/presentation/pages/image_editor_page.dart';
import '../../../vault/presentation/bloc/vault_bloc.dart';
import '../../../vault/presentation/bloc/vault_event.dart';
import '../../domain/entities/media_item.dart';
import '../bloc/gallery_bloc.dart';
import '../bloc/gallery_event.dart';
import '../widgets/video_player_view.dart';
import 'slideshow_page.dart';

class MediaViewerPage extends StatefulWidget {
  const MediaViewerPage({
    super.key,
    required this.items,
    required this.initialIndex,
    this.source = 'timeline',
  });

  final List<MediaItem> items;
  final int initialIndex;
  final String source;

  @override
  State<MediaViewerPage> createState() => _MediaViewerPageState();
}

class _MediaViewerPageState extends State<MediaViewerPage> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.items.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
    _logViewed(_currentIndex);
  }

  void _logViewed(int index) {
    if (widget.items.isEmpty) return;
    final item = widget.items[index];
    sl<AnalyticsService>().logMediaViewed(
      mediaType: item.isVideo ? 'video' : 'image',
      source: widget.source,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  MediaItem get _currentItem => widget.items[_currentIndex];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        title: Text(
          _currentItem.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Slideshow',
            icon: const Icon(Icons.slideshow_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SlideshowPage(
                    items: widget.items,
                    initialIndex: _currentIndex,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.items.length,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
          _logViewed(index);
        },
        itemBuilder: (context, index) {
          final item = widget.items[index];
          return FutureBuilder<String?>(
            future: item.getFilePath(),
            builder: (context, snapshot) {
              final path = snapshot.data;
              if (path == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (item.isVideo) {
                return VideoPlayerView(filePath: path);
              }
              return _ZoomableImageView(filePath: path);
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (_currentItem.isImage)
                Flexible(
                  child: _ViewerAction(
                    icon: Icons.edit_outlined,
                    label: 'Edit',
                    onTap: () => _openEditor(context),
                  ),
                ),
              Flexible(
                child: _ViewerAction(
                  icon: Icons.share_outlined,
                  label: 'Share',
                  onTap: () {
                    context
                        .read<GalleryBloc>()
                        .add(ShareMediaRequested([_currentItem]));
                  },
                ),
              ),
              if (_currentItem.isImage)
                Flexible(
                  child: _ViewerAction(
                    icon: Icons.wallpaper_outlined,
                    label: 'Wallpaper',
                    onTap: () => _showWallpaperSheet(context),
                  ),
                ),
              Flexible(
                child: _ViewerAction(
                  icon: Icons.lock_outline,
                  label: 'Hide',
                  onTap: () {
                    context
                        .read<VaultBloc>()
                        .add(MoveToVaultRequested([_currentItem]));
                    context
                        .read<GalleryBloc>()
                        .add(const LoadGalleryRequested(forceRefresh: false));
                    Navigator.of(context).pop();
                  },
                ),
              ),
              Flexible(
                child: _ViewerAction(
                  icon: Icons.delete_outline,
                  label: 'Delete',
                  onTap: () => _confirmDelete(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openEditor(BuildContext context) async {
    final path = await _currentItem.getFilePath();
    if (path == null || !context.mounted) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ImageEditorPage(imagePath: path),
      ),
    );
    if (saved == true && context.mounted) {
      context
          .read<GalleryBloc>()
          .add(const LoadGalleryRequested(forceRefresh: false));
    }
  }

  void _showWallpaperSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Set as Wallpaper',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              for (final target in WallpaperTarget.values)
                ListTile(
                  leading: const Icon(Icons.smartphone),
                  title: Text(target.label),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    context.read<GalleryBloc>().add(
                          SetWallpaperRequested(
                            item: _currentItem,
                            target: target,
                          ),
                        );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Media'),
        content: const Text(
          'Are you sure you want to delete this item from your device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<GalleryBloc>().add(DeleteMediaRequested([_currentItem]));
      Navigator.of(context).pop();
    }
  }
}

class _ZoomableImageView extends StatefulWidget {
  const _ZoomableImageView({required this.filePath});

  final String filePath;

  @override
  State<_ZoomableImageView> createState() => _ZoomableImageViewState();
}

class _ZoomableImageViewState extends State<_ZoomableImageView> {
  final TransformationController _transformationController =
      TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
    } else {
      final pos = _doubleTapDetails?.localPosition ?? Offset.zero;
      _transformationController.value = Matrix4.identity()
        ..translateByDouble(-pos.dx * 1.5, -pos.dy * 1.5, 0, 1)
        ..scaleByDouble(2.5, 2.5, 1, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTapDetails = details,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 1.0,
        maxScale: 5.0,
        child: Center(
          child: Image.file(
            File(widget.filePath),
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class _ViewerAction extends StatelessWidget {
  const _ViewerAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
