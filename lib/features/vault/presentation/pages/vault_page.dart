import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/ads/ad_config.dart';
import '../../../../core/ads/configurable_banner_ad.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../gallery/presentation/bloc/gallery_bloc.dart';
import '../../../gallery/presentation/bloc/gallery_event.dart';
import '../../../gallery/presentation/widgets/video_player_view.dart';
import '../../domain/entities/vault_item.dart';
import '../bloc/vault_bloc.dart';
import '../bloc/vault_event.dart';
import '../bloc/vault_state.dart';
import 'vault_lock_page.dart';

class VaultPage extends StatelessWidget {
  const VaultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VaultBloc, VaultState>(
      listener: (context, state) {
        if (state.feedbackMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.feedbackMessage!)),
          );
          context
              .read<GalleryBloc>()
              .add(const LoadGalleryRequested(forceRefresh: false));
        }
      },
      builder: (context, state) {
        if (state.status != VaultStatus.unlocked) {
          return const VaultLockPage(title: 'Hidden Vault');
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Hidden Vault'),
            actions: [
              IconButton(
                tooltip: 'Lock Vault',
                icon: const Icon(Icons.lock_outline),
                onPressed: () {
                  context.read<VaultBloc>().add(const LockVaultRequested());
                },
              ),
            ],
          ),
          body: state.items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.enhanced_encryption_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Your Hidden Vault is empty',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Long-press any photo or video in your gallery and tap the lock icon to move it here securely.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: ResponsiveLayout.mediaGridColumns(
                      MediaQuery.sizeOf(context).width,
                    ),
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: state.items.length,
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    return GestureDetector(
                      onTap: () => _openVaultItem(context, item),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (item.isImage)
                              Image.file(
                                File(item.vaultPath),
                                fit: BoxFit.cover,
                              )
                            else
                              Container(
                                color: Colors.black87,
                                child: const Center(
                                  child: Icon(
                                    Icons.play_circle_fill,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          bottomNavigationBar: state.items.isNotEmpty
              ? const SafeArea(
                  child: ConfigurableBannerAd(
                    placementId: AdPlacements.vaultBanner,
                  ),
                )
              : null,
        );
      },
    );
  }

  void _openVaultItem(BuildContext context, VaultItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(item.fileName),
            actions: [
              IconButton(
                tooltip: 'Restore to Gallery',
                icon: const Icon(Icons.restore_outlined),
                onPressed: () {
                  context
                      .read<VaultBloc>()
                      .add(RestoreFromVaultRequested(item));
                  Navigator.of(context).pop();
                },
              ),
              IconButton(
                tooltip: 'Delete Permanently',
                icon: const Icon(Icons.delete_forever_outlined),
                onPressed: () {
                  context
                      .read<VaultBloc>()
                      .add(DeleteVaultItemRequested(item));
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: item.isVideo
              ? VideoPlayerView(filePath: item.vaultPath)
              : Center(
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Image.file(File(item.vaultPath)),
                  ),
                ),
        ),
      ),
    );
  }
}
