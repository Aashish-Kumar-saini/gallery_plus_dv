import 'dart:io';
import 'dart:ui' as ui;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/ads/ad_config.dart';
import '../../../../core/ads/ad_config_service.dart';
import '../../../../core/constants/color_filters.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/celebration_effect.dart';
import '../bloc/editor_bloc.dart';
import '../bloc/editor_event.dart';
import '../bloc/editor_state.dart';
import '../widgets/celebration_stamp_painter.dart';
import '../widgets/draggable_sticker_widget.dart';

class ImageEditorPage extends StatefulWidget {
  const ImageEditorPage({
    super.key,
    required this.imagePath,
  });

  final String imagePath;

  @override
  State<ImageEditorPage> createState() => _ImageEditorPageState();
}

class _ImageEditorPageState extends State<ImageEditorPage> {
  final GlobalKey _canvasKey = GlobalKey();
  late final ConfettiController _confettiController;
  int _activeTab = 0; // 0: Filters, 1: Adjust, 2: Stickers, 3: Effects

  static const List<String> _emojis = [
    '😍',
    '🔥',
    '🎉',
    '✨',
    '💖',
    '😎',
    '🥳',
    '🌟',
    '🦋',
    '🌸',
    '👑',
    '💫',
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _exportCanvas(BuildContext context) async {
    context.read<EditorBloc>().add(const SelectStickerRequested(null));
    await Future<void>.delayed(const Duration(milliseconds: 32));
    if (!context.mounted) return;

    final boundary = _canvasKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return;

    final image = await boundary.toImage(pixelRatio: 2.5);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null || !context.mounted) return;

    context
        .read<EditorBloc>()
        .add(ExportEditedImageRequested(byteData.buffer.asUint8List()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EditorBloc>(
      create: (_) =>
          sl<EditorBloc>()..add(InitializeEditorRequested(widget.imagePath)),
      child: BlocConsumer<EditorBloc, EditorState>(
        listener: (context, state) {
          if (state.exportSuccessPath != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Edited image saved to Gallery!')),
            );
            sl<AdConfigService>().showInterstitialIfEnabled(
              placementId: AdPlacements.editorSaveInterstitial,
              onCompleted: () {
                if (context.mounted) {
                  Navigator.of(context).pop(true);
                }
              },
            );
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          final isCompact = MediaQuery.sizeOf(context).height < 640;

          return Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              title: const Text('Edit Photo'),
              actions: [
                IconButton(
                  tooltip: 'Undo',
                  icon: const Icon(Icons.undo),
                  onPressed: state.canUndo
                      ? () => context
                          .read<EditorBloc>()
                          .add(const UndoEditorRequested())
                      : null,
                ),
                if (state.isExporting)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  TextButton.icon(
                    onPressed: () => _exportCanvas(context),
                    icon: const Icon(Icons.save_alt, color: Colors.white),
                    label: const Text(
                      'Save',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => context
                        .read<EditorBloc>()
                        .add(const SelectStickerRequested(null)),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        RepaintBoundary(
                          key: _canvasKey,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ColorFiltered(
                                colorFilter: ColorFilter.matrix(
                                  state.composedColorMatrix,
                                ),
                                child: Image.file(
                                  File(widget.imagePath),
                                  fit: BoxFit.contain,
                                ),
                              ),
                              IgnorePointer(
                                child: CustomPaint(
                                  painter: CelebrationStampPainter(
                                    stamps: state.celebrationStamps,
                                  ),
                                ),
                              ),
                              ...state.stickers.map(
                                (sticker) => DraggableStickerWidget(
                                  key: ValueKey(sticker.id),
                                  sticker: sticker,
                                  isSelected:
                                      state.selectedStickerId == sticker.id,
                                  onSelect: () => context
                                      .read<EditorBloc>()
                                      .add(SelectStickerRequested(sticker.id)),
                                  onGestureStart: () => context
                                      .read<EditorBloc>()
                                      .add(const BeginStickerGestureRequested()),
                                  onTransformChanged: (pos, scale, rot) {
                                    context.read<EditorBloc>().add(
                                          UpdateStickerTransform(
                                            id: sticker.id,
                                            position: pos,
                                            scale: scale,
                                            rotation: rot,
                                          ),
                                        );
                                  },
                                  onDelete: () {
                                    context
                                        .read<EditorBloc>()
                                        .add(RemoveStickerRequested(sticker.id));
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.topCenter,
                          child: ConfettiWidget(
                            confettiController: _confettiController,
                            blastDirectionality: BlastDirectionality.explosive,
                            shouldLoop: false,
                            numberOfParticles: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildBottomControls(context, state, isCompact: isCompact),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomControls(
    BuildContext context,
    EditorState state, {
    required bool isCompact,
  }) {
    return SafeArea(
      top: false,
      child: Container(
        color: const Color(0xFF141418),
        padding: EdgeInsets.only(top: isCompact ? 6 : 10, bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: isCompact ? 80 : 94,
              child: switch (_activeTab) {
                0 => _buildFiltersList(context, state),
                1 => _buildAdjustSliders(context, state),
                2 => _buildStickersList(context),
                _ => _buildCelebrationControls(context, state),
              },
            ),
            const Divider(color: Colors.white12, height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _EditorTabButton(
                    icon: Icons.auto_fix_high,
                    label: 'Filters',
                    selected: _activeTab == 0,
                    onTap: () => setState(() => _activeTab = 0),
                  ),
                  _EditorTabButton(
                    icon: Icons.tune,
                    label: 'Adjust',
                    selected: _activeTab == 1,
                    onTap: () => setState(() => _activeTab = 1),
                  ),
                  _EditorTabButton(
                    icon: Icons.emoji_emotions_outlined,
                    label: 'Stickers',
                    selected: _activeTab == 2,
                    onTap: () => setState(() => _activeTab = 2),
                  ),
                  _EditorTabButton(
                    icon: Icons.celebration_outlined,
                    label: 'Effects',
                    selected: _activeTab == 3,
                    onTap: () => setState(() => _activeTab = 3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersList(BuildContext context, EditorState state) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: ColorFilterPresets.all.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final preset = ColorFilterPresets.all[index];
        final selected = state.selectedFilter.id == preset.id;
        return GestureDetector(
          onTap: () =>
              context.read<EditorBloc>().add(SelectFilterPreset(preset)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.white24,
                    width: selected ? 2.5 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: ColorFiltered(
                    colorFilter: ColorFilter.matrix(preset.matrix),
                    child: Image.file(
                      File(widget.imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                preset.name,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.white70,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdjustSliders(BuildContext context, EditorState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              children: [
                const SizedBox(
                  width: 72,
                  child: Text(
                    'Brightness',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: state.brightness,
                    min: -0.5,
                    max: 0.5,
                    onChanged: (v) =>
                        context.read<EditorBloc>().add(UpdateBrightness(v)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                const SizedBox(
                  width: 72,
                  child: Text(
                    'Contrast',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: state.contrast,
                    min: 0.5,
                    max: 1.5,
                    onChanged: (v) =>
                        context.read<EditorBloc>().add(UpdateContrast(v)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickersList(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _emojis.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final emoji = _emojis[index];
        return Center(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () =>
                context.read<EditorBloc>().add(AddStickerRequested(emoji)),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 30)),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCelebrationControls(BuildContext context, EditorState state) {
    final hasStamps = state.celebrationStamps.isNotEmpty;
    return ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final type in CelebrationType.values) ...[
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                _confettiController.play();
                context
                    .read<EditorBloc>()
                    .add(TriggerCelebrationRequested(type));
              },
              icon: Text(type.icon),
              label: Text(type.label),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Center(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(
                color: hasStamps ? Colors.white54 : Colors.white24,
              ),
            ),
            onPressed: hasStamps
                ? () => context
                    .read<EditorBloc>()
                    .add(const UndoLastCelebrationRequested())
                : null,
            icon: const Icon(Icons.undo, size: 18),
            label: const Text('Undo Effect'),
          ),
        ),
        const SizedBox(width: 10),
        Center(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: BorderSide(
                color: hasStamps ? Colors.white54 : Colors.white24,
              ),
            ),
            onPressed: hasStamps
                ? () => context
                    .read<EditorBloc>()
                    .add(const ClearCelebrationStampsRequested())
                : null,
            icon: const Icon(Icons.layers_clear, size: 18),
            label: const Text('Clear'),
          ),
        ),
      ],
    );
  }
}

class _EditorTabButton extends StatelessWidget {
  const _EditorTabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primaryContainer
        : Colors.white60;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: color, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
