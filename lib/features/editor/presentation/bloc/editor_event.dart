import 'dart:typed_data';
import 'dart:ui';
import 'package:equatable/equatable.dart';
import '../../../../core/constants/color_filters.dart';
import '../../domain/entities/celebration_effect.dart';

abstract class EditorEvent extends Equatable {
  const EditorEvent();

  @override
  List<Object?> get props => [];
}

class InitializeEditorRequested extends EditorEvent {
  const InitializeEditorRequested(this.imagePath);

  final String imagePath;

  @override
  List<Object?> get props => [imagePath];
}

class SelectFilterPreset extends EditorEvent {
  const SelectFilterPreset(this.preset);

  final FilterPresetData preset;

  @override
  List<Object?> get props => [preset];
}

class UpdateBrightness extends EditorEvent {
  const UpdateBrightness(this.brightness);

  final double brightness;

  @override
  List<Object?> get props => [brightness];
}

class UpdateContrast extends EditorEvent {
  const UpdateContrast(this.contrast);

  final double contrast;

  @override
  List<Object?> get props => [contrast];
}

class AddStickerRequested extends EditorEvent {
  const AddStickerRequested(this.emoji);

  final String emoji;

  @override
  List<Object?> get props => [emoji];
}

class SelectStickerRequested extends EditorEvent {
  const SelectStickerRequested(this.id);

  final String? id;

  @override
  List<Object?> get props => [id];
}

/// Pushes an undo snapshot before a continuous gesture (drag/pinch/rotate) starts.
class BeginStickerGestureRequested extends EditorEvent {
  const BeginStickerGestureRequested();
}

class UpdateStickerTransform extends EditorEvent {
  const UpdateStickerTransform({
    required this.id,
    required this.position,
    required this.scale,
    required this.rotation,
  });

  final String id;
  final Offset position;
  final double scale;
  final double rotation;

  @override
  List<Object?> get props => [id, position, scale, rotation];
}

class RemoveStickerRequested extends EditorEvent {
  const RemoveStickerRequested(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

class TriggerCelebrationRequested extends EditorEvent {
  const TriggerCelebrationRequested(this.type);

  final CelebrationType type;

  @override
  List<Object?> get props => [type];
}

class UndoLastCelebrationRequested extends EditorEvent {
  const UndoLastCelebrationRequested();
}

class ClearCelebrationStampsRequested extends EditorEvent {
  const ClearCelebrationStampsRequested();
}

class UndoEditorRequested extends EditorEvent {
  const UndoEditorRequested();
}

class ExportEditedImageRequested extends EditorEvent {
  const ExportEditedImageRequested(this.compositedPngBytes);

  final Uint8List compositedPngBytes;

  @override
  List<Object?> get props => [compositedPngBytes];
}
