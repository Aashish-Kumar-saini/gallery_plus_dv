import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/ads/ad_config.dart';
import '../../../../core/ads/configurable_banner_ad.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../vault/presentation/bloc/vault_bloc.dart';
import '../../../vault/presentation/bloc/vault_event.dart';
import '../../../vault/presentation/pages/vault_page.dart';
import '../../domain/entities/media_album.dart';
import '../bloc/gallery_bloc.dart';
import '../bloc/gallery_event.dart';
import '../bloc/gallery_state.dart';
import '../widgets/custom_gallery_app_bar.dart';
import '../widgets/media_grid_tile.dart';
import 'album_detail_page.dart';
import 'media_viewer_page.dart';
import 'slideshow_page.dart';

class GalleryHomePage extends StatelessWidget {
  const GalleryHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GalleryBloc, GalleryState>(
      listener: (context, state) {
        if (state is GalleryLoaded && state.feedbackMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.feedbackMessage!),
              backgroundColor: state.isFeedbackError
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
          );
        }
      },
      builder: (context, state) {
        final isSelectionMode =
            state is GalleryLoaded ? state.isSelectionMode : false;
        final selectedCount =
            state is GalleryLoaded ? state.selectedIds.length : 0;

        return Scaffold(
          body: RefreshIndicator(
            onRefresh: () async {
              context
                  .read<GalleryBloc>()
                  .add(const LoadGalleryRequested(forceRefresh: true));
            },
            child: CustomScrollView(
              slivers: [
                CustomGalleryAppBar(
                  isSelectionMode: isSelectionMode,
                  selectedCount: selectedCount,
                  onClearSelection: () =>
                      context.read<GalleryBloc>().add(const ClearSelection()),
                  onShareSelected: () {
                    if (state is GalleryLoaded) {
                      context
                          .read<GalleryBloc>()
                          .add(ShareMediaRequested(state.selectedItems));
                    }
                  },
                  onHideSelected: () {
                    if (state is GalleryLoaded &&
                        state.selectedItems.isNotEmpty) {
                      context
                          .read<VaultBloc>()
                          .add(MoveToVaultRequested(state.selectedItems));
                      context.read<GalleryBloc>().add(const ClearSelection());
                      context
                          .read<GalleryBloc>()
                          .add(const LoadGalleryRequested(forceRefresh: false));
                    }
                  },
                  onDeleteSelected: () {
                    if (state is GalleryLoaded) {
                      context
                          .read<GalleryBloc>()
                          .add(DeleteMediaRequested(state.selectedItems));
                    }
                  },
                  onOpenSlideshow: () {
                    if (state is GalleryLoaded && state.allItems.isNotEmpty) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SlideshowPage(items: state.allItems),
                        ),
                      );
                    }
                  },
                  onOpenVault: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const VaultPage(),
                      ),
                    );
                  },
                  onOpenSettings: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsPage(),
                      ),
                    );
                  },
                ),
                if (state is GalleryLoading || state is GalleryInitial)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state is GalleryPermissionDenied)
                  SliverFillRemaining(
                    child: _PermissionDeniedView(
                      onRetry: () => context
                          .read<GalleryBloc>()
                          .add(const LoadGalleryRequested(forceRefresh: true)),
                    ),
                  )
                else if (state is GalleryError)
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(state.message, textAlign: TextAlign.center),
                      ),
                    ),
                  )
                else if (state is GalleryLoaded) ...[
                  if (state.viewMode == GalleryViewMode.timeline)
                    ..._buildTimelineSlivers(context, state)
                  else
                    _buildAlbumsSliver(context, state.albums),
                ],
              ],
            ),
          ),
          bottomNavigationBar: state is GalleryLoaded
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isSelectionMode)
                      const ConfigurableBannerAd(
                        placementId: AdPlacements.galleryHomeBanner,
                      ),
                    NavigationBar(
                      selectedIndex:
                          state.viewMode == GalleryViewMode.timeline ? 0 : 1,
                      onDestinationSelected: (idx) {
                        context.read<GalleryBloc>().add(
                              SwitchGalleryViewMode(
                                idx == 0
                                    ? GalleryViewMode.timeline
                                    : GalleryViewMode.albums,
                              ),
                            );
                      },
                      destinations: const [
                        NavigationDestination(
                          icon: Icon(Icons.photo_library_outlined),
                          selectedIcon: Icon(Icons.photo_library),
                          label: 'Timeline',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.folder_outlined),
                          selectedIcon: Icon(Icons.folder),
                          label: 'Albums',
                        ),
                      ],
                    ),
                  ],
                )
              : null,
        );
      },
    );
  }

  List<Widget> _buildTimelineSlivers(
    BuildContext context,
    GalleryLoaded state,
  ) {
    if (state.timelineSections.isEmpty) {
      return const [
        SliverFillRemaining(
          child: Center(child: Text('No photos or videos found on device.')),
        ),
      ];
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final gridColumns = ResponsiveLayout.mediaGridColumns(screenWidth);

    final slivers = <Widget>[];
    for (var i = 0; i < state.timelineSections.length; i++) {
      final section = state.timelineSections[i];
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              section.header,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ),
      );

      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: gridColumns,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = section.items[index];
                final isSelected = state.selectedIds.contains(item.id);
                return MediaGridTile(
                  item: item,
                  isSelected: isSelected,
                  isSelectionMode: state.isSelectionMode,
                  onTap: () {
                    if (state.isSelectionMode) {
                      context
                          .read<GalleryBloc>()
                          .add(ToggleItemSelection(item.id));
                    } else {
                      final globalIndex = state.allItems
                          .indexWhere((element) => element.id == item.id);
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MediaViewerPage(
                            items: state.allItems,
                            initialIndex: globalIndex < 0 ? 0 : globalIndex,
                            source: 'timeline',
                          ),
                        ),
                      );
                    }
                  },
                  onLongPress: () {
                    context
                        .read<GalleryBloc>()
                        .add(ToggleSelectionMode(initialItemId: item.id));
                  },
                );
              },
              childCount: section.items.length,
            ),
          ),
        ),
      );
      if (i == 0 && state.timelineSections.length > 1) {
        slivers.add(
          const SliverToBoxAdapter(
            child: ConfigurableBannerAd(
              placementId: AdPlacements.galleryHomeInline,
              padding: EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        );
      }
    }

    slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 24)));
    return slivers;
  }

  Widget _buildAlbumsSliver(BuildContext context, List<MediaAlbum> albums) {
    if (albums.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: Text('No albums found.')),
      );
    }

    final albumColumns = ResponsiveLayout.albumGridColumns(
      MediaQuery.sizeOf(context).width,
    );

    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: albumColumns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final album = albums[index];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AlbumDetailPage(album: album),
                  ),
                );
              },
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: album.coverItem != null
                          ? MediaGridTile(
                              item: album.coverItem!,
                              isSelected: false,
                              isSelectionMode: false,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        AlbumDetailPage(album: album),
                                  ),
                                );
                              },
                              onLongPress: () {},
                            )
                          : const Center(
                              child: Icon(Icons.folder_outlined, size: 48),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            album.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${album.assetCount} items',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          childCount: albums.length,
        ),
      ),
    );
  }
}

class _PermissionDeniedView extends StatelessWidget {
  const _PermissionDeniedView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.perm_media_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'Media Permission Required',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Gallery plus DV needs access to your photos and videos to organize albums, play media, and protect your private vault.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            children: [
              FilledButton(
                onPressed: onRetry,
                child: const Text('Grant Access'),
              ),
              OutlinedButton(
                onPressed: () => sl<MediaPermissionService>().openSettings(),
                child: const Text('Open Settings'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
