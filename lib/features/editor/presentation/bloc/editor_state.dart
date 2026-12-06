import 'package:equatable/equatable.dart';
import '../../../../core/constants/color_filters.dart';
import '../../domain/entities/celebration_effect.dart';
import '../../domain/entities/sticker_overlay.dart';

class EditorState extends Equatable {
  const EditorState({
    this.sourcePath = '',
    this.selectedFilter = ColorFilterPresets.original,
    this.brightness = 0.0,
    this.contrast = 1.0,
    this.stickers = const [],
    this.selectedStickerId,
    this.celebrationStamps = const [],
    this.celebrationBurstCount = 0,
    this.canUndo = false,
    this.isExporting = false,
    this.exportSuccessPath,
    this.errorMessage,
  });

  final String sourcePath;
  final FilterPresetData selectedFilter;
  final double brightness;
  final double contrast;
  final List<StickerOverlay> stickers;
  final String? selectedStickerId;
  final List<CelebrationStamp> celebrationStamps;
  final int celebrationBurstCount;
  final bool canUndo;
  final bool isExporting;
  final String? exportSuccessPath;
  final String? errorMessage;

  List<double> get composedColorMatrix => ColorFilterPresets.composeMatrix(
        baseMatrix: selectedFilter.matrix,
        brightness: brightness,
        contrast: contrast,
      );

  EditorState copyWith({
    String? sourcePath,
    FilterPresetData? selectedFilter,
    double? brightness,
    double? contrast,
    List<StickerOverlay>? stickers,
    String? selectedStickerId,
    bool clearSelectedSticker = false,
    List<CelebrationStamp>? celebrationStamps,
    int? celebrationBurstCount,
    bool? canUndo,
    bool? isExporting,
    String? exportSuccessPath,
    bool clearExportSuccess = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return EditorState(
      sourcePath: sourcePath ?? this.sourcePath,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      stickers: stickers ?? this.stickers,
      selectedStickerId: clearSelectedSticker
          ? null
          : (selectedStickerId ?? this.selectedStickerId),
      celebrationStamps: celebrationStamps ?? this.celebrationStamps,
      celebrationBurstCount:
          celebrationBurstCount ?? this.celebrationBurstCount,
      canUndo: canUndo ?? this.canUndo,
      isExporting: isExporting ?? this.isExporting,
      exportSuccessPath: clearExportSuccess
          ? null
          : (exportSuccessPath ?? this.exportSuccessPath),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        sourcePath,
        selectedFilter,
        brightness,
        contrast,
        stickers,
        selectedStickerId,
        celebrationStamps,
        celebrationBurstCount,
        canUndo,
        isExporting,
        exportSuccessPath,
        errorMessage,
      ];
}
