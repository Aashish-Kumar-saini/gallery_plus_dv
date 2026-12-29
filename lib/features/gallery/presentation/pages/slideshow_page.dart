import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/ads/ad_config.dart';
import '../../../../core/ads/ad_config_service.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/media_item.dart';
import '../bloc/slideshow_cubit.dart';
import '../bloc/slideshow_state.dart';

class SlideshowPage extends StatelessWidget {
  const SlideshowPage({
    super.key,
    required this.items,
    this.initialIndex = 0,
  });

  final List<MediaItem> items;
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SlideshowCubit>(
      create: (_) =>
          sl<SlideshowCubit>()..start(items, initialIndex: initialIndex),
      child: const _SlideshowView(),
    );
  }
}

class _SlideshowView extends StatelessWidget {
  const _SlideshowView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SlideshowCubit, SlideshowState>(
      builder: (context, state) {
        final item = state.currentItem;
        if (item == null) {
          return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            sl<AdConfigService>().showInterstitialIfEnabled(
              placementId: AdPlacements.slideshowExitInterstitial,
              onCompleted: () {
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
            );
          },
          child: Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            body: const Center(
              child: Text(
                'No images available for slideshow.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ));
        }

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            sl<AdConfigService>().showInterstitialIfEnabled(
              placementId: AdPlacements.slideshowExitInterstitial,
              onCompleted: () {
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
            );
          },
          child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black54,
            foregroundColor: Colors.white,
            title: Text(
              'Slideshow (${state.currentIndex + 1}/${state.items.length})',
            ),
            actions: [
              PopupMenuButton<int>(
                tooltip: 'Transition Interval',
                icon: const Icon(Icons.timer_outlined),
                initialValue: state.intervalSeconds,
                onSelected: (sec) =>
                    context.read<SlideshowCubit>().setInterval(sec),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 2, child: Text('2 seconds')),
                  PopupMenuItem(value: 3, child: Text('3 seconds')),
                  PopupMenuItem(value: 5, child: Text('5 seconds')),
                  PopupMenuItem(value: 8, child: Text('8 seconds')),
                  PopupMenuItem(value: 10, child: Text('10 seconds')),
                ],
              ),
            ],
          ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: FutureBuilder<String?>(
                  key: ValueKey(item.id),
                  future: item.getFilePath(),
                  builder: (context, snapshot) {
                    final path = snapshot.data;
                    if (path == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Center(
                      child: Image.file(
                        File(path),
                        fit: BoxFit.contain,
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 24,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      icon: const Icon(Icons.skip_previous),
                      onPressed: () =>
                          context.read<SlideshowCubit>().previous(),
                    ),
                    const SizedBox(width: 16),
                    IconButton.filled(
                      iconSize: 32,
                      icon: Icon(
                        state.isPlaying ? Icons.pause : Icons.play_arrow,
                      ),
                      onPressed: () =>
                          context.read<SlideshowCubit>().togglePlayPause(),
                    ),
                    const SizedBox(width: 16),
                    IconButton.filledTonal(
                      icon: const Icon(Icons.skip_next),
                      onPressed: () => context.read<SlideshowCubit>().next(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        );
      },
    );
  }
}
