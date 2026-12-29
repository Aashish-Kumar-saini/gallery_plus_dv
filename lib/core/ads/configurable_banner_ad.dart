import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../di/injection_container.dart';
import '../services/analytics_service.dart';
import 'ad_config.dart';
import 'ad_config_service.dart';

/// Renders an AdMob or Google Ad Manager banner/MREC ad driven in real time
/// by Firestore `ad_configs/{placementId}`. Automatically hides when disabled
/// or unconfigured, and logs load/fail/impression/interaction analytics.
class ConfigurableBannerAd extends StatefulWidget {
  const ConfigurableBannerAd({
    super.key,
    required this.placementId,
    this.padding = EdgeInsets.zero,
  });

  final String placementId;
  final EdgeInsetsGeometry padding;

  @override
  State<ConfigurableBannerAd> createState() => _ConfigurableBannerAdState();
}

class _ConfigurableBannerAdState extends State<ConfigurableBannerAd> {
  AdPlacementConfig? _activeConfig;
  BannerAd? _adMobBanner;
  AdManagerBannerAd? _adManagerBanner;
  AdSize? _loadedSize;
  bool _isLoaded = false;
  int _lastWidth = 0;

  @override
  void dispose() {
    _disposeAds();
    super.dispose();
  }

  void _disposeAds() {
    _adMobBanner?.dispose();
    _adMobBanner = null;
    _adManagerBanner?.dispose();
    _adManagerBanner = null;
    _loadedSize = null;
    _isLoaded = false;
  }

  Future<void> _syncAdForConfig(
    AdPlacementConfig? config,
    int availableWidth,
  ) async {
    final adService = sl<AdConfigService>();
    if (!adService.isMobileAdsReady ||
        config == null ||
        !config.enabled ||
        config.adUnitId.isEmpty) {
      if (_adMobBanner != null || _adManagerBanner != null) {
        _disposeAds();
        if (mounted) setState(() {});
      }
      _activeConfig = config;
      return;
    }

    final needsReload = _activeConfig != config ||
        (_loadedSize == null) ||
        (config.adFormat == AdFormatType.adaptiveBanner &&
            _lastWidth != availableWidth);
    if (!needsReload) return;

    _activeConfig = config;
    _lastWidth = availableWidth;
    _disposeAds();

    final targetSize = await _resolveAdSize(config.adFormat, availableWidth);
    if (!mounted || targetSize == null) return;

    final analytics = sl<AnalyticsService>();
    await analytics.logAdRequested(
      screen: config.screen,
      placementId: config.placementId,
      adType: config.adType.value,
      adFormat: config.adFormat.value,
    );

    if (config.adType == AdNetworkType.adManager) {
      final ad = AdManagerBannerAd(
        adUnitId: config.adUnitId,
        sizes: [targetSize],
        request: const AdManagerAdRequest(),
        listener: AdManagerBannerAdListener(
          onAdLoaded: (ad) {
            analytics.logAdLoaded(
              screen: config.screen,
              placementId: config.placementId,
              adType: config.adType.value,
              adFormat: config.adFormat.value,
              adUnitId: config.adUnitId,
            );
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() {
              _loadedSize = targetSize;
              _isLoaded = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            analytics.logAdFailed(
              screen: config.screen,
              placementId: config.placementId,
              adType: config.adType.value,
              adFormat: config.adFormat.value,
              errorCode: error.code,
              errorMessage: error.message,
            );
            ad.dispose();
            if (mounted) {
              setState(() => _isLoaded = false);
            }
          },
          onAdImpression: (_) => analytics.logAdImpression(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
          ),
          onAdClicked: (_) => analytics.logAdInteraction(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            interaction: 'clicked',
          ),
          onAdOpened: (_) => analytics.logAdInteraction(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            interaction: 'opened',
          ),
          onAdClosed: (_) => analytics.logAdInteraction(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            interaction: 'closed',
          ),
        ),
      );
      _adManagerBanner = ad;
      await ad.load();
    } else {
      final ad = BannerAd(
        adUnitId: config.adUnitId,
        size: targetSize,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            analytics.logAdLoaded(
              screen: config.screen,
              placementId: config.placementId,
              adType: config.adType.value,
              adFormat: config.adFormat.value,
              adUnitId: config.adUnitId,
            );
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() {
              _loadedSize = targetSize;
              _isLoaded = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            analytics.logAdFailed(
              screen: config.screen,
              placementId: config.placementId,
              adType: config.adType.value,
              adFormat: config.adFormat.value,
              errorCode: error.code,
              errorMessage: error.message,
            );
            ad.dispose();
            if (mounted) {
              setState(() => _isLoaded = false);
            }
          },
          onAdImpression: (_) => analytics.logAdImpression(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
          ),
          onAdClicked: (_) => analytics.logAdInteraction(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            interaction: 'clicked',
          ),
          onAdOpened: (_) => analytics.logAdInteraction(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            interaction: 'opened',
          ),
          onAdClosed: (_) => analytics.logAdInteraction(
            screen: config.screen,
            placementId: config.placementId,
            adType: config.adType.value,
            adFormat: config.adFormat.value,
            interaction: 'closed',
          ),
        ),
      );
      _adMobBanner = ad;
      await ad.load();
    }
  }

  Future<AdSize?> _resolveAdSize(AdFormatType format, int width) async {
    switch (format) {
      case AdFormatType.mediumRectangle:
        return AdSize.mediumRectangle;
      case AdFormatType.banner:
        return AdSize.banner;
      case AdFormatType.adaptiveBanner:
      case AdFormatType.interstitial:
        final clampedWidth = width.clamp(300, 1024);
        return AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
          clampedWidth,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width.truncate();
    return StreamBuilder<AdPlacementConfig?>(
      stream: sl<AdConfigService>().watchPlacement(widget.placementId),
      initialData: sl<AdConfigService>().getPlacement(widget.placementId),
      builder: (context, snapshot) {
        final config = snapshot.data;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _syncAdForConfig(config, width);
          }
        });

        final AdWithView? activeAd = _adManagerBanner ?? _adMobBanner;
        if (!_isLoaded || activeAd == null || _loadedSize == null) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: widget.padding,
          child: Center(
            child: SizedBox(
              width: _loadedSize!.width.toDouble(),
              height: _loadedSize!.height.toDouble(),
              child: AdWidget(ad: activeAd),
            ),
          ),
        );
      },
    );
  }
}
