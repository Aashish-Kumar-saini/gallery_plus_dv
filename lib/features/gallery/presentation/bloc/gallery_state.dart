import 'package:equatable/equatable.dart';
import '../../domain/entities/media_album.dart';
import '../../domain/entities/media_item.dart';
import 'gallery_event.dart';

class TimelineSection extends Equatable {
  const TimelineSection({
    required this.header,
    required this.items,
  });

  final String header;
  final List<MediaItem> items;

  @override
  List<Object?> get props => [header, items];
}

abstract class GalleryState extends Equatable {
  const GalleryState();

  @override
  List<Object?> get props => [];
}

class GalleryInitial extends GalleryState {
  const GalleryInitial();
}

class GalleryLoading extends GalleryState {
  const GalleryLoading();
}

class GalleryPermissionDenied extends GalleryState {
  const GalleryPermissionDenied();
}

class GalleryLoaded extends GalleryState {
  const GalleryLoaded({
    required this.allItems,
    required this.albums,
    required this.timelineSections,
    this.viewMode = GalleryViewMode.timeline,
    this.selectedIds = const <String>{},
    this.isSelectionMode = false,
    this.feedbackMessage,
    this.isFeedbackError = false,
  });

  final List<MediaItem> allItems;
  final List<MediaAlbum> albums;
  final List<TimelineSection> timelineSections;
  final GalleryViewMode viewMode;
  final Set<String> selectedIds;
  final bool isSelectionMode;
  final String? feedbackMessage;
  final bool isFeedbackError;

  List<MediaItem> get selectedItems =>
      allItems.where((item) => selectedIds.contains(item.id)).toList();

  GalleryLoaded copyWith({
    List<MediaItem>? allItems,
    List<MediaAlbum>? albums,
    List<TimelineSection>? timelineSections,
    GalleryViewMode? viewMode,
    Set<String>? selectedIds,
    bool? isSelectionMode,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? isFeedbackError,
  }) {
    return GalleryLoaded(
      allItems: allItems ?? this.allItems,
      albums: albums ?? this.albums,
      timelineSections: timelineSections ?? this.timelineSections,
      viewMode: viewMode ?? this.viewMode,
      selectedIds: selectedIds ?? this.selectedIds,
      isSelectionMode: isSelectionMode ?? this.isSelectionMode,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      isFeedbackError: isFeedbackError ?? this.isFeedbackError,
    );
  }

  @override
  List<Object?> get props => [
        allItems,
        albums,
        timelineSections,
        viewMode,
        selectedIds,
        isSelectionMode,
        feedbackMessage,
        isFeedbackError,
      ];
}

class GalleryError extends GalleryState {
  const GalleryError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
