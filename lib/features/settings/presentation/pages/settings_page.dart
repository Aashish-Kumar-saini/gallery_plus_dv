import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/ads/ad_config.dart';
import '../../../../core/ads/configurable_banner_ad.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../gallery/domain/entities/media_item.dart';
import '../../../gallery/presentation/bloc/gallery_bloc.dart';
import '../../../gallery/presentation/bloc/gallery_state.dart';
import '../../../gallery/presentation/widgets/media_grid_tile.dart';
import '../cubit/theme_cubit.dart';
import '../cubit/theme_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Appearance')),
      body: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          final hasBg = themeState.appBarBackgroundPath != null &&
              File(themeState.appBarBackgroundPath!).existsSync();

          return ResponsiveLayout.centeredConstrained(
            child: ListView(
              padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Theme Mode',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('System'),
                    icon: Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Light'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Dark'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {themeState.themeMode},
                onSelectionChanged: (selection) {
                  context.read<ThemeCubit>().setThemeMode(selection.first);
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Custom AppBar Background',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    if (hasBg)
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: SizedBox(
                          height: 120,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(themeState.appBarBackgroundPath!),
                                fit: BoxFit.cover,
                              ),
                              Container(
                                color: Colors.black.withValues(
                                  alpha: themeState.appBarOverlayOpacity,
                                ),
                              ),
                              const Center(
                                child: Text(
                                  'Gallery plus DV',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ListTile(
                      leading: const Icon(Icons.wallpaper_outlined),
                      title: const Text('Choose Banner Image'),
                      subtitle: Text(
                        hasBg ? 'Tap to change' : 'Pick a photo from gallery',
                      ),
                      trailing: hasBg
                          ? IconButton(
                              tooltip: 'Clear Banner',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                context
                                    .read<ThemeCubit>()
                                    .setAppBarBackground(null);
                              },
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: () => _pickBackgroundImage(context),
                    ),
                    if (hasBg)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Overlay Opacity: ${(themeState.appBarOverlayOpacity * 100).round()}%',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Slider(
                              value: themeState.appBarOverlayOpacity,
                              min: 0.0,
                              max: 0.85,
                              onChanged: (value) {
                                context
                                    .read<ThemeCubit>()
                                    .setAppBarOverlayOpacity(value);
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Security',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: SwitchListTile(
                  secondary: const Icon(Icons.lock_person_outlined),
                  title: const Text('App Launch Lock'),
                  subtitle: const Text(
                    'Require PIN or Biometrics when opening Gallery plus DV',
                  ),
                  value: themeState.appLockEnabled,
                  onChanged: (enabled) {
                    context.read<ThemeCubit>().setAppLockEnabled(enabled);
                  },
                ),
              ),
              const SizedBox(height: 24),
              const ConfigurableBannerAd(
                placementId: AdPlacements.settingsBanner,
              ),
            ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickBackgroundImage(BuildContext context) async {
    final galleryState = context.read<GalleryBloc>().state;
    if (galleryState is! GalleryLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gallery media is not loaded yet.')),
      );
      return;
    }

    final images =
        galleryState.allItems.where((item) => item.isImage).toList();
    if (images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No images available in gallery.')),
      );
      return;
    }

    final MediaItem? picked = await showModalBottomSheet<MediaItem>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Select AppBar Background',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    controller: controller,
                    padding: const EdgeInsets.all(8),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: ResponsiveLayout.mediaGridColumns(
                        MediaQuery.sizeOf(context).width,
                      ),
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                    itemCount: images.length,
                    itemBuilder: (_, index) {
                      final item = images[index];
                      return MediaGridTile(
                        item: item,
                        isSelected: false,
                        isSelectionMode: false,
                        onTap: () => Navigator.of(sheetCtx).pop(item),
                        onLongPress: () {},
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (picked == null || !context.mounted) return;
    final path = await picked.getFilePath();
    if (path != null && context.mounted) {
      await context.read<ThemeCubit>().setAppBarBackground(path);
    }
  }
}
