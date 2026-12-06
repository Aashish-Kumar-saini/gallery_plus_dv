import 'package:flutter/material.dart';
import '../../domain/entities/sticker_overlay.dart';

class DraggableStickerWidget extends StatefulWidget {
  const DraggableStickerWidget({
    super.key,
    required this.sticker,
    required this.isSelected,
    required this.onSelect,
    required this.onGestureStart,
    required this.onTransformChanged,
    required this.onDelete,
  });

  final StickerOverlay sticker;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onGestureStart;
  final void Function(Offset position, double scale, double rotation)
      onTransformChanged;
  final VoidCallback onDelete;

  @override
  State<DraggableStickerWidget> createState() => _DraggableStickerWidgetState();
}

class _DraggableStickerWidgetState extends State<DraggableStickerWidget> {
  late Offset _basePosition;
  late double _baseScale;
  late double _baseRotation;
  Offset? _lastFocalPoint;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.sticker.position.dx,
      top: widget.sticker.position.dy,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onSelect,
        onLongPress: widget.onDelete,
        onScaleStart: (details) {
          widget.onSelect();
          widget.onGestureStart();
          _basePosition = widget.sticker.position;
          _baseScale = widget.sticker.scale;
          _baseRotation = widget.sticker.rotation;
          _lastFocalPoint = details.focalPoint;
        },
        onScaleUpdate: (details) {
          final delta =
              details.focalPoint - (_lastFocalPoint ?? details.focalPoint);
          final nextPos = _basePosition + delta;
          final nextScale = (_baseScale * details.scale).clamp(0.4, 5.0);
          final nextRotation = _baseRotation + details.rotation;
          widget.onTransformChanged(nextPos, nextScale, nextRotation);
        },
        child: Transform.rotate(
          angle: widget.sticker.rotation,
          child: Transform.scale(
            scale: widget.sticker.scale,
            child: Container(
              constraints: const BoxConstraints(minWidth: 92, minHeight: 92),
              alignment: Alignment.center,
              padding: const EdgeInsets.all(14),
              decoration: widget.isSelected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.75),
                        width: 1.5,
                      ),
                    )
                  : null,
              child: Text(
                widget.sticker.emoji,
                style: const TextStyle(fontSize: 44),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
