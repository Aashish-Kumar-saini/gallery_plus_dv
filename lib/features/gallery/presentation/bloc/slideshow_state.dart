import 'package:equatable/equatable.dart';
import '../../domain/entities/media_item.dart';

class SlideshowState extends Equatable {
  const SlideshowState({
    this.items = const [],
    this.currentIndex = 0,
    this.isPlaying = true,
    this.intervalSeconds = 3,
  });

  final List<MediaItem> items;
  final int currentIndex;
  final bool isPlaying;
  final int intervalSeconds;

  MediaItem? get currentItem =>
      items.isEmpty ? null : items[currentIndex.clamp(0, items.length - 1)];

  SlideshowState copyWith({
    List<MediaItem>? items,
    int? currentIndex,
    bool? isPlaying,
    int? intervalSeconds,
  }) {
    return SlideshowState(
      items: items ?? this.items,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      intervalSeconds: intervalSeconds ?? this.intervalSeconds,
    );
  }

  @override
  List<Object?> get props => [items, currentIndex, isPlaying, intervalSeconds];
}
