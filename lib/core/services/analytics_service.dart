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

  Future<void> logAdRequested({
    required String screen,
    required String placementId,
    required String adType,
    required String adFormat,
  }) {
    return logEvent(
      name: 'ad_requested',
      parameters: {
        'screen': screen,
        'placement_id': placementId,
        'ad_type': adType,
        'ad_format': adFormat,
      },
    );
  }

  Future<void> logAdLoaded({
    required String screen,
    required String placementId,
    required String adType,
    required String adFormat,
    required String adUnitId,
  }) {
    return logEvent(
      name: 'ad_loaded',
      parameters: {
        'screen': screen,
        'placement_id': placementId,
        'ad_type': adType,
        'ad_format': adFormat,
        'ad_unit_id': adUnitId.length > 100
            ? adUnitId.substring(0, 100)
            : adUnitId,
      },
    );
  }

  Future<void> logAdFailed({
    required String screen,
    required String placementId,
    required String adType,
    required String adFormat,
    required int errorCode,
    required String errorMessage,
  }) {
    return logEvent(
      name: 'ad_failed',
      parameters: {
        'screen': screen,
        'placement_id': placementId,
        'ad_type': adType,
        'ad_format': adFormat,
        'error_code': errorCode,
        'error_message': errorMessage.length > 100
            ? errorMessage.substring(0, 100)
            : errorMessage,
      },
    );
  }

  Future<void> logAdImpression({
    required String screen,
    required String placementId,
    required String adType,
    required String adFormat,
  }) {
    return logEvent(
      name: 'ad_impression',
      parameters: {
        'screen': screen,
        'placement_id': placementId,
        'ad_type': adType,
        'ad_format': adFormat,
      },
    );
  }

  Future<void> logAdInteraction({
    required String screen,
    required String placementId,
    required String adType,
    required String adFormat,
    required String interaction,
  }) {
    return logEvent(
      name: 'ad_interaction',
      parameters: {
        'screen': screen,
        'placement_id': placementId,
        'ad_type': adType,
        'ad_format': adFormat,
        'interaction': interaction,
      },
    );
  }
}
