import 'package:flutter_test/flutter_test.dart';
import 'package:gallery_hunter_plus/core/ads/ad_config.dart';
import 'package:gallery_hunter_plus/core/constants/app_constants.dart';

void main() {
  group('AdNetworkType.fromString', () {
    test('parses admob variants as AdNetworkType.admob', () {
      expect(AdNetworkType.fromString('admob'), AdNetworkType.admob);
      expect(AdNetworkType.fromString('AdMob'), AdNetworkType.admob);
      expect(AdNetworkType.fromString(null), AdNetworkType.admob);
    });

    test('parses ad manager variants as AdNetworkType.adManager', () {
      expect(AdNetworkType.fromString('ad_manager'), AdNetworkType.adManager);
      expect(AdNetworkType.fromString('admanager'), AdNetworkType.adManager);
      expect(AdNetworkType.fromString('GAM'), AdNetworkType.adManager);
    });
  });

  group('AdFormatType.fromString', () {
    test('parses supported formats and defaults to adaptiveBanner', () {
      expect(AdFormatType.fromString('banner'), AdFormatType.banner);
      expect(
        AdFormatType.fromString('medium_rectangle'),
        AdFormatType.mediumRectangle,
      );
      expect(AdFormatType.fromString('mrec'), AdFormatType.mediumRectangle);
      expect(
        AdFormatType.fromString('interstitial'),
        AdFormatType.interstitial,
      );
      expect(
        AdFormatType.fromString('adaptive_banner'),
        AdFormatType.adaptiveBanner,
      );
      expect(AdFormatType.fromString(null), AdFormatType.adaptiveBanner);
    });
  });

  group('AdPlacementConfig.toFirestore', () {
    test('serializes all configurable fields', () {
      const config = AdPlacementConfig(
        placementId: AdPlacements.galleryHomeBanner,
        adUnitId: 'ca-app-pub-3940256099942544/6300978111',
        adType: AdNetworkType.admob,
        adFormat: AdFormatType.adaptiveBanner,
        screen: 'gallery_home',
        enabled: true,
      );

      expect(config.toFirestore(), {
        'adUnitId': 'ca-app-pub-3940256099942544/6300978111',
        'adType': 'admob',
        'adFormat': 'adaptive_banner',
        'screen': 'gallery_home',
        'enabled': true,
      });
    });
  });

  group('Test ad collection & defaults', () {
    test('AppConstants switches collection based on useTestAds', () {
      expect(
        AppConstants.activeAdConfigsCollection,
        AppConstants.useTestAds
            ? AppConstants.adConfigsTestCollection
            : AppConstants.adConfigsCollection,
      );
    });

    test('AdPlacements.defaultTestConfigs covers all 7 placements enabled', () {
      final defaults = AdPlacements.defaultTestConfigs;
      expect(defaults.length, 7);
      expect(defaults.values.every((c) => c.enabled), isTrue);
      expect(
        defaults.values.every((c) => c.adUnitId.startsWith('ca-app-pub-3940256099942544/')),
        isTrue,
      );
    });
  });
}
