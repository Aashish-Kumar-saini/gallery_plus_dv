import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../constants/app_constants.dart';
import '../services/analytics_service.dart';
import 'ad_config.dart';

/// Listens to Firestore `ad_configs` in real time so ads (AdMob / Ad Manager,
/// ad unit IDs, and show/hide flags) can be configured on the fly.
class AdConfigService {
  AdConfigService({
    required bool isFirebaseAvailable,
    required AnalyticsService analytics,
  })  : _isFirebaseAvailable = isFirebaseAvailable,
        _analytics = analytics;

  final bool _isFirebaseAvailable;
  final AnalyticsService _analytics;

  final StreamController<Map<String, AdPlacementConfig>> _configsController =
      StreamController<Map<String, AdPlacementConfig>>.broadcast();

  Map<String, AdPlacementConfig> _latestConfigs = const {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  bool _mobileAdsInitialized = false;
  DateTime? _lastInterstitialShownAt;

  static const Duration _interstitialCooldown = Duration(seconds: 45);

  Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();
      _mobileAdsInitialized = true;
    } catch (e) {
      debugPrint('[AdConfigService] MobileAds init failed: $e');
    }

    if (!_isFirebaseAvailable) {
      if (AppConstants.useTestAds) {
        _latestConfigs = Map.unmodifiable(AdPlacements.defaultTestConfigs);
        _configsController.add(_latestConfigs);
      } else {
        debugPrint('[AdConfigService] Firebase unavailable; ads disabled.');
      }
      return;
    }

    if (AppConstants.useTestAds) {
      _latestConfigs = Map.unmodifiable(AdPlacements.defaultTestConfigs);
      _configsController.add(_latestConfigs);
    }

    _subscription = FirebaseFirestore.instance
        .collection(AppConstants.activeAdConfigsCollection)
        .snapshots()
        .listen(
      (snapshot) {
        if (snapshot.docs.isEmpty && AppConstants.useTestAds) {
          _latestConfigs = Map.unmodifiable(AdPlacements.defaultTestConfigs);
          _configsController.add(_latestConfigs);
          return;
        }
        final next = <String, AdPlacementConfig>{};
        for (final doc in snapshot.docs) {
          next[doc.id] = AdPlacementConfig.fromFirestore(doc);
        }
        _latestConfigs = Map.unmodifiable(next);
        _configsController.add(_latestConfigs);
      },
      onError: (Object error) {
        debugPrint('[AdConfigService] Firestore stream error: $error');
      },
    );
  }

  bool get isMobileAdsReady => _mobileAdsInitialized;

  AdPlacementConfig? getPlacement(String placementId) =>
      _latestConfigs[placementId];

  Stream<AdPlacementConfig?> watchPlacement(String placementId) async* {
    yield _latestConfigs[placementId];
    await for (final map in _configsController.stream) {
      yield map[placementId];
    }
  }

  /// Loads and shows an interstitial ad (AdMob or Ad Manager) if enabled in
  /// Firestore and outside the cooldown window. Always invokes [onCompleted].
  Future<void> showInterstitialIfEnabled({
    required String placementId,
    required VoidCallback onCompleted,
  }) async {
    final config = _latestConfigs[placementId];
    if (!_mobileAdsInitialized ||
        config == null ||
        !config.enabled ||
        config.adUnitId.isEmpty) {
      onCompleted();
      return;
    }

    final now = DateTime.now();
    if (_lastInterstitialShownAt != null &&
        now.difference(_lastInterstitialShownAt!) < _interstitialCooldown) {
      onCompleted();
      return;
    }

    await _analytics.logAdRequested(
      screen: config.screen,
      placementId: config.placementId,
      adType: config.adType.value,
      adFormat: config.adFormat.value,
    );

    if (config.adType == AdNetworkType.adManager) {
      await _loadAndShowAdManagerInterstitial(config, onCompleted);
    } else {
      await _loadAndShowAdMobInterstitial(config, onCompleted);
    }
  }

  Future<void> _loadAndShowAdMobInterstitial(
    AdPlacementConfig config,
    VoidCallback onCompleted,
  ) async {
    final completer = Completer<void>();
    await InterstitialAd.load(
      adUnitId: config.adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _analytics.logAdLoaded(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            adUnitId: config.adUnitId,
          );
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (_) {
              _lastInterstitialShownAt = DateTime.now();
              _analytics.logAdImpression(
                screen: config.screen,
                placementId: config.placementId,
                adType: config.adType.value,
                adFormat: config.adFormat.value,
              );
            },
            onAdClicked: (_) {
              _analytics.logAdInteraction(
                screen: config.screen,
                placementId: config.placementId,
                adType: config.adType.value,
                adFormat: config.adFormat.value,
                interaction: 'clicked',
              );
            },
            onAdDismissedFullScreenContent: (ad) {
              _analytics.logAdInteraction(
                screen: config.screen,
                placementId: config.placementId,
                adType: config.adType.value,
                adFormat: config.adFormat.value,
                interaction: 'dismissed',
              );
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
              onCompleted();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              _analytics.logAdFailed(
                screen: config.screen,
                placementId: config.placementId,
                adType: config.adType.value,
                adFormat: config.adFormat.value,
                errorCode: error.code,
                errorMessage: error.message,
              );
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
              onCompleted();
            },
          );
          ad.show();
        },
        onAdFailedToLoad: (error) {
          _analytics.logAdFailed(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            errorCode: error.code,
            errorMessage: error.message,
          );
          if (!completer.isCompleted) completer.complete();
          onCompleted();
        },
      ),
    );
    return completer.future;
  }

  Future<void> _loadAndShowAdManagerInterstitial(
    AdPlacementConfig config,
    VoidCallback onCompleted,
  ) async {
    final completer = Completer<void>();
    await AdManagerInterstitialAd.load(
      adUnitId: config.adUnitId,
      request: const AdManagerAdRequest(),
      adLoadCallback: AdManagerInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _analytics.logAdLoaded(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            adUnitId: config.adUnitId,
          );
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (_) {
              _lastInterstitialShownAt = DateTime.now();
              _analytics.logAdImpression(
                screen: config.screen,
                placementId: config.placementId,
                adType: config.adType.value,
                adFormat: config.adFormat.value,
              );
            },
            onAdClicked: (_) {
              _analytics.logAdInteraction(
                screen: config.screen,
                placementId: config.placementId,
                adType: config.adType.value,
                adFormat: config.adFormat.value,
                interaction: 'clicked',
              );
            },
            onAdDismissedFullScreenContent: (ad) {
              _analytics.logAdInteraction(
                screen: config.screen,
                placementId: config.placementId,
                adType: config.adType.value,
                adFormat: config.adFormat.value,
                interaction: 'dismissed',
              );
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
              onCompleted();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              _analytics.logAdFailed(
                screen: config.screen,
                placementId: config.placementId,
                adType: config.adType.value,
                adFormat: config.adFormat.value,
                errorCode: error.code,
                errorMessage: error.message,
              );
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
              onCompleted();
            },
          );
          ad.show();
        },
        onAdFailedToLoad: (error) {
          _analytics.logAdFailed(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            errorCode: error.code,
            errorMessage: error.message,
          );
          if (!completer.isCompleted) completer.complete();
          onCompleted();
        },
      ),
    );
    return completer.future;
  }

  void dispose() {
    _subscription?.cancel();
    _configsController.close();
  }
}
