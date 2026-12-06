import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Abstraction over Firebase Analytics that degrades gracefully when
/// Firebase is not configured (e.g., local builds without google-services.json).
class AnalyticsService {
  AnalyticsService({required this._isFirebaseAvailable});

  final bool _isFirebaseAvailable;

  FirebaseAnalytics? get _analytics =>
      _isFirebaseAvailable ? FirebaseAnalytics.instance : null;

  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    try {
      await _analytics?.logEvent(name: name, parameters: parameters);
    } catch (e) {
      debugPrint('[AnalyticsService] Skipped "$name": $e');
    }
  }

  Future<void> logMediaViewed({
    required String mediaType,
    required String source,
  }) {
    return logEvent(
      name: 'media_viewed',
      parameters: {'media_type': mediaType, 'source': source},
    );
  }

  Future<void> logFilterApplied({required String filterName}) {
    return logEvent(
      name: 'filter_applied',
      parameters: {'filter_name': filterName},
    );
  }

  Future<void> logEditorExported({
    required String filterName,
    required int stickerCount,
    required bool hasCelebration,
  }) {
    return logEvent(
      name: 'editor_exported',
      parameters: {
        'filter_name': filterName,
        'sticker_count': stickerCount,
        'has_celebration': hasCelebration ? 1 : 0,
      },
    );
  }

  Future<void> logVaultUnlocked({required String method}) {
    return logEvent(
      name: 'vault_unlocked',
      parameters: {'method': method},
    );
  }

  Future<void> logVaultItemsMoved({required int count}) {
    return logEvent(
      name: 'vault_item_moved',
      parameters: {'count': count},
    );
  }

  Future<void> logWallpaperSet({required String target}) {
    return logEvent(
      name: 'wallpaper_set',
      parameters: {'target': target},
    );
  }

  Future<void> logSlideshowStarted({
    required int itemCount,
    required int intervalSeconds,
  }) {
    return logEvent(
      name: 'slideshow_started',
      parameters: {
        'item_count': itemCount,
        'interval_seconds': intervalSeconds,
      },
    );
  }

  Future<void> logThemeChanged({required String mode}) {
    return logEvent(
      name: 'theme_changed',
      parameters: {'mode': mode},
    );
  }
}
