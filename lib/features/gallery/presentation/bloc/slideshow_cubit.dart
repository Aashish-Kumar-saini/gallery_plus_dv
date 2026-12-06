import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/analytics_service.dart';
import '../../domain/entities/media_item.dart';
import 'slideshow_state.dart';

class SlideshowCubit extends Cubit<SlideshowState> {
  SlideshowCubit({required this._analytics})
      : super(const SlideshowState());

  final AnalyticsService _analytics;
  Timer? _timer;

  void start(List<MediaItem> items, {int initialIndex = 0}) {
    final imagesOnly = items.where((item) => item.isImage).toList();
    if (imagesOnly.isEmpty) return;

    final safeIndex = initialIndex.clamp(0, imagesOnly.length - 1);
    emit(
      SlideshowState(
        items: imagesOnly,
        currentIndex: safeIndex,
        isPlaying: true,
        intervalSeconds: state.intervalSeconds,
      ),
    );
    _analytics.logSlideshowStarted(
      itemCount: imagesOnly.length,
      intervalSeconds: state.intervalSeconds,
    );
    _restartTimer();
  }

  void togglePlayPause() {
    final nextPlaying = !state.isPlaying;
    emit(state.copyWith(isPlaying: nextPlaying));
    if (nextPlaying) {
      _restartTimer();
    } else {
      _timer?.cancel();
    }
  }

  void next() {
    if (state.items.isEmpty) return;
    final nextIdx = (state.currentIndex + 1) % state.items.length;
    emit(state.copyWith(currentIndex: nextIdx));
  }

  void previous() {
    if (state.items.isEmpty) return;
    final prevIdx =
        (state.currentIndex - 1 + state.items.length) % state.items.length;
    emit(state.copyWith(currentIndex: prevIdx));
  }

  void jumpTo(int index) {
    if (state.items.isEmpty) return;
    emit(state.copyWith(currentIndex: index.clamp(0, state.items.length - 1)));
  }

  void setInterval(int seconds) {
    final clamped = seconds.clamp(2, 10);
    emit(state.copyWith(intervalSeconds: clamped));
    if (state.isPlaying) {
      _restartTimer();
    }
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(
      Duration(seconds: state.intervalSeconds),
      (_) => next(),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
