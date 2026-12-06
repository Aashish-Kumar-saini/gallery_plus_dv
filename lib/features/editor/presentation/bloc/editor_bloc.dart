import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/color_filters.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/entities/celebration_effect.dart';
import '../../domain/entities/sticker_overlay.dart';
import '../../domain/repositories/editor_repository.dart';
import 'editor_event.dart';
import 'editor_state.dart';

class _EditorSnapshot {
  const _EditorSnapshot({
    required this.selectedFilter,
    required this.brightness,
    required this.contrast,
    required this.stickers,
    required this.celebrationStamps,
  });

  final FilterPresetData selectedFilter;
  final double brightness;
  final double contrast;
  final List<StickerOverlay> stickers;
  final List<CelebrationStamp> celebrationStamps;
}

class EditorBloc extends Bloc<EditorEvent, EditorState> {
  EditorBloc({
    required this._repository,
    required this._analytics,
    required this._crashlytics,
  }) : super(const EditorState()) {
    on<InitializeEditorRequested>(_onInitialize);
    on<SelectFilterPreset>(_onSelectFilter);
    on<UpdateBrightness>(_onUpdateBrightness);
    on<UpdateContrast>(_onUpdateContrast);
    on<AddStickerRequested>(_onAddSticker);
    on<SelectStickerRequested>(_onSelectSticker);
    on<BeginStickerGestureRequested>(_onBeginStickerGesture);
    on<UpdateStickerTransform>(_onUpdateSticker);
    on<RemoveStickerRequested>(_onRemoveSticker);
    on<TriggerCelebrationRequested>(_onTriggerCelebration);
    on<UndoLastCelebrationRequested>(_onUndoLastCelebration);
    on<ClearCelebrationStampsRequested>(_onClearCelebrationStamps);
    on<UndoEditorRequested>(_onUndoEditor);
    on<ExportEditedImageRequested>(_onExportEditedImage);
  }

  final EditorRepository _repository;
  final AnalyticsService _analytics;
  final CrashlyticsService _crashlytics;
  final Random _random = Random();
  final List<_EditorSnapshot> _undoStack = [];

  void _pushSnapshot() {
    _undoStack.add(
      _EditorSnapshot(
        selectedFilter: state.selectedFilter,
        brightness: state.brightness,
        contrast: state.contrast,
        stickers: List<StickerOverlay>.from(state.stickers),
        celebrationStamps: List<CelebrationStamp>.from(state.celebrationStamps),
      ),
    );
  }

  void _onInitialize(
    InitializeEditorRequested event,
    Emitter<EditorState> emit,
  ) {
    _undoStack.clear();
    emit(EditorState(sourcePath: event.imagePath));
  }

  void _onSelectFilter(
    SelectFilterPreset event,
    Emitter<EditorState> emit,
  ) {
    if (state.selectedFilter.id == event.preset.id) return;
    _pushSnapshot();
    emit(
      state.copyWith(
        selectedFilter: event.preset,
        canUndo: _undoStack.isNotEmpty,
        clearError: true,
      ),
    );
    _analytics.logFilterApplied(filterName: event.preset.id);
  }

  void _onUpdateBrightness(
    UpdateBrightness event,
    Emitter<EditorState> emit,
  ) {
    _pushSnapshot();
    emit(
      state.copyWith(
        brightness: event.brightness.clamp(-0.5, 0.5),
        canUndo: _undoStack.isNotEmpty,
      ),
    );
  }

  void _onUpdateContrast(
    UpdateContrast event,
    Emitter<EditorState> emit,
  ) {
    _pushSnapshot();
    emit(
      state.copyWith(
        contrast: event.contrast.clamp(0.5, 1.5),
        canUndo: _undoStack.isNotEmpty,
      ),
    );
  }

  void _onAddSticker(
    AddStickerRequested event,
    Emitter<EditorState> emit,
  ) {
    _pushSnapshot();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final updated = List<StickerOverlay>.from(state.stickers)
      ..add(StickerOverlay(id: id, emoji: event.emoji));
    emit(
      state.copyWith(
        stickers: updated,
        selectedStickerId: id,
        canUndo: _undoStack.isNotEmpty,
      ),
    );
  }

  void _onSelectSticker(
    SelectStickerRequested event,
    Emitter<EditorState> emit,
  ) {
    emit(
      state.copyWith(
        selectedStickerId: event.id,
        clearSelectedSticker: event.id == null,
      ),
    );
  }

  void _onBeginStickerGesture(
    BeginStickerGestureRequested event,
    Emitter<EditorState> emit,
  ) {
    _pushSnapshot();
    emit(state.copyWith(canUndo: _undoStack.isNotEmpty));
  }

  void _onUpdateSticker(
    UpdateStickerTransform event,
    Emitter<EditorState> emit,
  ) {
    final updated = state.stickers.map((s) {
      if (s.id == event.id) {
        return s.copyWith(
          position: event.position,
          scale: event.scale.clamp(0.4, 5.0),
          rotation: event.rotation,
        );
      }
      return s;
    }).toList();
    emit(state.copyWith(stickers: updated));
  }

  void _onRemoveSticker(
    RemoveStickerRequested event,
    Emitter<EditorState> emit,
  ) {
    _pushSnapshot();
    final updated = state.stickers.where((s) => s.id != event.id).toList();
    emit(
      state.copyWith(
        stickers: updated,
        clearSelectedSticker: state.selectedStickerId == event.id,
        canUndo: _undoStack.isNotEmpty,
      ),
    );
  }

  void _onTriggerCelebration(
    TriggerCelebrationRequested event,
    Emitter<EditorState> emit,
  ) {
    _pushSnapshot();
    final stamp = CelebrationStamp(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: event.type,
      seed: _random.nextInt(100000),
    );
    final updated = List<CelebrationStamp>.from(state.celebrationStamps)
      ..add(stamp);
    emit(
      state.copyWith(
        celebrationStamps: updated,
        celebrationBurstCount: state.celebrationBurstCount + 1,
        canUndo: _undoStack.isNotEmpty,
      ),
    );
  }

  void _onUndoLastCelebration(
    UndoLastCelebrationRequested event,
    Emitter<EditorState> emit,
  ) {
    if (state.celebrationStamps.isEmpty) return;
    _pushSnapshot();
    final updated = List<CelebrationStamp>.from(state.celebrationStamps)
      ..removeLast();
    emit(
      state.copyWith(
        celebrationStamps: updated,
        canUndo: _undoStack.isNotEmpty,
      ),
    );
  }

  void _onClearCelebrationStamps(
    ClearCelebrationStampsRequested event,
    Emitter<EditorState> emit,
  ) {
    if (state.celebrationStamps.isEmpty) return;
    _pushSnapshot();
    emit(
      state.copyWith(
        celebrationStamps: const [],
        canUndo: _undoStack.isNotEmpty,
      ),
    );
  }

  void _onUndoEditor(
    UndoEditorRequested event,
    Emitter<EditorState> emit,
  ) {
    if (_undoStack.isEmpty) return;
    final previous = _undoStack.removeLast();
    emit(
      state.copyWith(
        selectedFilter: previous.selectedFilter,
        brightness: previous.brightness,
        contrast: previous.contrast,
        stickers: previous.stickers,
        celebrationStamps: previous.celebrationStamps,
        canUndo: _undoStack.isNotEmpty,
        clearSelectedSticker: true,
        clearError: true,
      ),
    );
  }

  Future<void> _onExportEditedImage(
    ExportEditedImageRequested event,
    Emitter<EditorState> emit,
  ) async {
    emit(
      state.copyWith(
        isExporting: true,
        clearExportSuccess: true,
        clearError: true,
      ),
    );
    try {
      final path = await _repository.saveEditedImage(event.compositedPngBytes);
      emit(
        state.copyWith(
          isExporting: false,
          exportSuccessPath: path,
        ),
      );
      await _analytics.logEditorExported(
        filterName: state.selectedFilter.id,
        stickerCount: state.stickers.length,
        hasCelebration: state.celebrationStamps.isNotEmpty,
      );
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'EditorBloc._onExportEditedImage',
      );
      emit(
        state.copyWith(
          isExporting: false,
          errorMessage: 'Failed to export edited image: $e',
        ),
      );
    }
  }
}
