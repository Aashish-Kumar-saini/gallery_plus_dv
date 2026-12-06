import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../settings/presentation/cubit/theme_cubit.dart';
import '../../../settings/presentation/cubit/theme_state.dart';

/// SliverAppBar supporting a user-selected background image with adjustable
/// overlay opacity for legibility.
class CustomGalleryAppBar extends StatelessWidget {
  const CustomGalleryAppBar({
    super.key,
    required this.isSelectionMode,
    required this.selectedCount,
    required this.onClearSelection,
    required this.onShareSelected,
    required this.onHideSelected,
    required this.onDeleteSelected,
    required this.onOpenSlideshow,
    required this.onOpenVault,
    required this.onOpenSettings,
  });

  final bool isSelectionMode;
  final int selectedCount;
  final VoidCallback onClearSelection;
  final VoidCallback onShareSelected;
  final VoidCallback onHideSelected;
  final VoidCallback onDeleteSelected;
  final VoidCallback onOpenSlideshow;
  final VoidCallback onOpenVault;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        final bgPath = themeState.appBarBackgroundPath;
        final hasBg = bgPath != null && File(bgPath).existsSync();
        final colorScheme = Theme.of(context).colorScheme;

        if (isSelectionMode) {
          return SliverAppBar(
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: onClearSelection,
            ),
            title: Text('$selectedCount selected'),
            actions: [
              IconButton(
                tooltip: 'Share',
                icon: const Icon(Icons.share_outlined),
                onPressed: onShareSelected,
              ),
              IconButton(
                tooltip: 'Move to Hidden Vault',
                icon: const Icon(Icons.lock_outline),
                onPressed: onHideSelected,
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: onDeleteSelected,
              ),
            ],
          );
        }

        return SliverAppBar(
          pinned: true,
          expandedHeight: hasBg ? 180 : 112,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsetsDirectional.only(
              start: 16,
              bottom: 14,
            ),
            title: Text(
              AppConstants.appName,
              style: TextStyle(
                color: hasBg ? Colors.white : colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            background: hasBg
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(
                        File(bgPath),
                        fit: BoxFit.cover,
                      ),
                      Container(
                        color: Colors.black.withValues(
                          alpha: themeState.appBarOverlayOpacity,
                        ),
                      ),
                    ],
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          colorScheme.primaryContainer.withValues(alpha: 0.45),
                          colorScheme.surface,
                        ],
                      ),
                    ),
                  ),
          ),
          actions: [
            IconButton(
              tooltip: 'Slideshow',
              icon: Icon(
                Icons.slideshow_outlined,
                color: hasBg ? Colors.white : null,
              ),
              onPressed: onOpenSlideshow,
            ),
            IconButton(
              tooltip: 'Hidden Vault',
              icon: Icon(
                Icons.enhanced_encryption_outlined,
                color: hasBg ? Colors.white : null,
              ),
              onPressed: onOpenVault,
            ),
            IconButton(
              tooltip: 'Settings',
              icon: Icon(
                Icons.tune_outlined,
                color: hasBg ? Colors.white : null,
              ),
              onPressed: onOpenSettings,
            ),
          ],
        );
      },
    );
  }
}
