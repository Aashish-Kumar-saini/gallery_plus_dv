import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Represents a draggable, scalable, rotatable emoji/sticker placed on an image.
class StickerOverlay extends Equatable {
  const StickerOverlay({
    required this.id,
    required this.emoji,
    this.position = const Offset(120, 120),
    this.scale = 1.0,
    this.rotation = 0.0,
  });

  final String id;
  final String emoji;
  final Offset position;
  final double scale;
  final double rotation;

  StickerOverlay copyWith({
    Offset? position,
    double? scale,
    double? rotation,
  }) {
    return StickerOverlay(
      id: id,
      emoji: emoji,
      position: position ?? this.position,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
    );
  }

  @override
  List<Object?> get props => [id, emoji, position, scale, rotation];
}
