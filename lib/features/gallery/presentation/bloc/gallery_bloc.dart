import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../../../core/services/wallpaper_service.dart';
import '../../../../core/utils/date_grouping.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/repositories/gallery_repository.dart';
import '../../domain/usecases/delete_media_items.dart';
import '../../domain/usecases/get_albums.dart';
import '../../domain/usecases/get_media_items.dart';
import 'gallery_event.dart';
import 'gallery_state.dart';

class GalleryBloc extends Bloc<GalleryEvent, GalleryState> {
  GalleryBloc({
    required this._repository,
    required this._getAlbums,
    required this._getMediaItems,
    required this._deleteMediaItems,
    required this._wallpaperService,
    required this._analytics,
    required this._crashlytics,
  })  : super(const GalleryInitial()) {
    on<LoadGalleryRequested>(_onLoadGallery);
    on<SwitchGalleryViewMode>(_onSwitchViewMode);
    on<ToggleSelectionMode>(_onToggleSelectionMode);
    on<ToggleItemSelection>(_onToggleItemSelection);
    on<ClearSelection>(_onClearSelection);
    on<DeleteMediaRequested>(_onDeleteMedia);
    on<ShareMediaRequested>(_onShareMedia);
    on<SetWallpaperRequested>(_onSetWallpaper);
  }

  final GalleryRepository _repository;
  final GetAlbums _getAlbums;
  final GetMediaItems _getMediaItems;
  final DeleteMediaItems _deleteMediaItems;
  final WallpaperService _wallpaperService;
  final AnalyticsService _analytics;
  final CrashlyticsService _crashlytics;

  Future<void> _onLoadGallery(
    LoadGalleryRequested event,
    Emitter<GalleryState> emit,
  ) async {
    final currentMode = state is GalleryLoaded
        ? (state as GalleryLoaded).viewMode
        : GalleryViewMode.timeline;

    if (state is! GalleryLoaded || event.forceRefresh) {
      emit(const GalleryLoading());
    }

    try {
      final hasPermission = await _repository.ensurePermissions();
      if (!hasPermission) {
        emit(const GalleryPermissionDenied());
        return;
      }

      final albums = await _getAlbums();
      final items = await _getMediaItems(page: 0, pageSize: 500);
      final sections = _groupByTimeline(items);

      emit(
        GalleryLoaded(
          allItems: items,
          albums: albums,
          timelineSections: sections,
          viewMode: currentMode,
        ),
      );
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'GalleryBloc._onLoadGallery',
      );
      emit(GalleryError('Failed to load gallery media: $e'));
    }
  }

  void _onSwitchViewMode(
    SwitchGalleryViewMode event,
    Emitter<GalleryState> emit,
  ) {
    final current = state;
    if (current is GalleryLoaded) {
      emit(current.copyWith(viewMode: event.mode, clearFeedback: true));
    }
  }

  void _onToggleSelectionMode(
    ToggleSelectionMode event,
    Emitter<GalleryState> emit,
  ) {
    final current = state;
    if (current is! GalleryLoaded) return;

    final nextIds = <String>{};
    if (event.initialItemId != null) {
      nextIds.add(event.initialItemId!);
    }
    emit(
      current.copyWith(
        isSelectionMode: !current.isSelectionMode || event.initialItemId != null,
        selectedIds: nextIds,
        clearFeedback: true,
      ),
    );
  }

  void _onToggleItemSelection(
    ToggleItemSelection event,
    Emitter<GalleryState> emit,
  ) {
    final current = state;
    if (current is! GalleryLoaded) return;

    final updated = Set<String>.from(current.selectedIds);
    if (updated.contains(event.itemId)) {
      updated.remove(event.itemId);
    } else {
      updated.add(event.itemId);
    }

    emit(
      current.copyWith(
        selectedIds: updated,
        isSelectionMode: updated.isNotEmpty,
        clearFeedback: true,
      ),
    );
  }

  void _onClearSelection(
    ClearSelection event,
    Emitter<GalleryState> emit,
  ) {
    final current = state;
    if (current is GalleryLoaded) {
      emit(
        current.copyWith(
          selectedIds: const <String>{},
          isSelectionMode: false,
          clearFeedback: true,
        ),
      );
    }
  }

  Future<void> _onDeleteMedia(
    DeleteMediaRequested event,
    Emitter<GalleryState> emit,
  ) async {
    final current = state;
    if (current is! GalleryLoaded || event.items.isEmpty) return;

    try {
      final ids = event.items.map((e) => e.id).toList();
      final deletedIds = await _deleteMediaItems(ids);
      final remaining = current.allItems
          .where((item) => !deletedIds.contains(item.id))
          .toList();

      emit(
        current.copyWith(
          allItems: remaining,
          timelineSections: _groupByTimeline(remaining),
          selectedIds: const <String>{},
          isSelectionMode: false,
          feedbackMessage: deletedIds.isEmpty
              ? 'Delete cancelled.'
              : 'Deleted ${deletedIds.length} item(s).',
          isFeedbackError: false,
        ),
      );
      add(const LoadGalleryRequested(forceRefresh: false));
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'GalleryBloc._onDeleteMedia',
      );
      emit(
        current.copyWith(
          feedbackMessage: 'Could not delete selected media.',
          isFeedbackError: true,
        ),
      );
    }
  }

  Future<void> _onShareMedia(
    ShareMediaRequested event,
    Emitter<GalleryState> emit,
  ) async {
    final current = state;
    if (event.items.isEmpty) return;

    try {
      final files = <XFile>[];
      for (final item in event.items) {
        final path = await item.getFilePath();
        if (path != null) {
          files.add(XFile(path));
        }
      }
      if (files.isEmpty) {
        if (current is GalleryLoaded) {
          emit(
            current.copyWith(
              feedbackMessage: 'Unable to resolve file paths for sharing.',
              isFeedbackError: true,
            ),
          );
        }
        return;
      }

      await SharePlus.instance.share(
        ShareParams(files: files),
      );
      if (current is GalleryLoaded) {
        emit(
          current.copyWith(
            selectedIds: const <String>{},
            isSelectionMode: false,
            clearFeedback: true,
          ),
        );
      }
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'GalleryBloc._onShareMedia',
      );
      if (current is GalleryLoaded) {
        emit(
          current.copyWith(
            feedbackMessage: 'Share failed: $e',
            isFeedbackError: true,
          ),
        );
      }
    }
  }

  Future<void> _onSetWallpaper(
    SetWallpaperRequested event,
    Emitter<GalleryState> emit,
  ) async {
    final current = state;
    try {
      final path = await event.item.getFilePath();
      if (path == null) {
        if (current is GalleryLoaded) {
          emit(
            current.copyWith(
              feedbackMessage: 'Image file unavailable.',
              isFeedbackError: true,
            ),
          );
        }
        return;
      }

      await _wallpaperService.setWallpaper(
        filePath: path,
        target: event.target,
      );
      await _analytics.logWallpaperSet(target: event.target.channelValue);

      if (current is GalleryLoaded) {
        emit(
          current.copyWith(
            feedbackMessage: 'Wallpaper set to ${event.target.label}.',
            isFeedbackError: false,
          ),
        );
      }
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'GalleryBloc._onSetWallpaper',
      );
      if (current is GalleryLoaded) {
        emit(
          current.copyWith(
            feedbackMessage: 'Failed to set wallpaper: $e',
            isFeedbackError: true,
          ),
        );
      }
    }
  }

  List<TimelineSection> _groupByTimeline(List<MediaItem> items) {
    final grouped = <String, List<MediaItem>>{};
    final now = DateTime.now();
    for (final item in items) {
      final header = DateGrouping.formatTimelineHeader(item.createdAt, now: now);
      grouped.putIfAbsent(header, () => <MediaItem>[]).add(item);
    }
    return grouped.entries
        .map((e) => TimelineSection(header: e.key, items: e.value))
        .toList();
  }
}
