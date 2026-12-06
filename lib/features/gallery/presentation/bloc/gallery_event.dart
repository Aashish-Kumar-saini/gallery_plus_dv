import 'package:equatable/equatable.dart';
import '../../../../core/services/wallpaper_service.dart';
import '../../domain/entities/media_item.dart';

enum GalleryViewMode { timeline, albums }

abstract class GalleryEvent extends Equatable {
  const GalleryEvent();

  @override
  List<Object?> get props => [];
}

class LoadGalleryRequested extends GalleryEvent {
  const LoadGalleryRequested({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => [forceRefresh];
}

class SwitchGalleryViewMode extends GalleryEvent {
  const SwitchGalleryViewMode(this.mode);

  final GalleryViewMode mode;

  @override
  List<Object?> get props => [mode];
}

class ToggleSelectionMode extends GalleryEvent {
  const ToggleSelectionMode({this.initialItemId});

  final String? initialItemId;

  @override
  List<Object?> get props => [initialItemId];
}

class ToggleItemSelection extends GalleryEvent {
  const ToggleItemSelection(this.itemId);

  final String itemId;

  @override
  List<Object?> get props => [itemId];
}

class ClearSelection extends GalleryEvent {
  const ClearSelection();
}

class DeleteMediaRequested extends GalleryEvent {
  const DeleteMediaRequested(this.items);

  final List<MediaItem> items;

  @override
  List<Object?> get props => [items];
}

class ShareMediaRequested extends GalleryEvent {
  const ShareMediaRequested(this.items);

  final List<MediaItem> items;

  @override
  List<Object?> get props => [items];
}

class SetWallpaperRequested extends GalleryEvent {
  const SetWallpaperRequested({
    required this.item,
    required this.target,
  });

  final MediaItem item;
  final WallpaperTarget target;

  @override
  List<Object?> get props => [item, target];
}
