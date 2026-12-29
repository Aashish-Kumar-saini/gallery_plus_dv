import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Supported ad networks configurable from Firestore.
enum AdNetworkType {
  admob('admob'),
  adManager('ad_manager');

  const AdNetworkType(this.value);
  final String value;

  static AdNetworkType fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    if (normalized == 'ad_manager' ||
        normalized == 'admanager' ||
        normalized == 'gam') {
      return AdNetworkType.adManager;
    }
    return AdNetworkType.admob;
  }
}

/// Supported ad formats configurable from Firestore.
enum AdFormatType {
  adaptiveBanner('adaptive_banner'),
  banner('banner'),
  mediumRectangle('medium_rectangle'),
  interstitial('interstitial');

  const AdFormatType(this.value);
  final String value;

  static AdFormatType fromString(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'banner':
        return AdFormatType.banner;
      case 'medium_rectangle':
      case 'mrec':
        return AdFormatType.mediumRectangle;
      case 'interstitial':
        return AdFormatType.interstitial;
      case 'adaptive_banner':
      default:
        return AdFormatType.adaptiveBanner;
    }
  }
}

/// Known placement IDs matching documents in `ad_configs` / `ad_configs_test`.
abstract final class AdPlacements {
  static const String galleryHomeBanner = 'gallery_home_banner';
  static const String galleryHomeInline = 'gallery_home_inline';
  static const String albumDetailBanner = 'album_detail_banner';
  static const String settingsBanner = 'settings_banner';
  static const String vaultBanner = 'vault_banner';
  static const String editorSaveInterstitial = 'editor_save_interstitial';
  static const String slideshowExitInterstitial = 'slideshow_exit_interstitial';

  static String get _testAdaptiveBannerId => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/2435281174'
      : 'ca-app-pub-3940256099942544/9214589741';

  static String get _testStandardBannerId => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/2934735716'
      : 'ca-app-pub-3940256099942544/6300978111';

  static String get _testInterstitialId => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/4411468910'
      : 'ca-app-pub-3940256099942544/1033173712';

  /// Official Google test ad configs used when `AppConstants.useTestAds` is
  /// `true` and `ad_configs_test` has not been populated in Firestore yet.
  static Map<String, AdPlacementConfig> get defaultTestConfigs => {
        galleryHomeBanner: AdPlacementConfig(
          placementId: galleryHomeBanner,
          adUnitId: _testAdaptiveBannerId,
          adType: AdNetworkType.admob,
          adFormat: AdFormatType.adaptiveBanner,
          screen: 'gallery_home',
          enabled: true,
        ),
        galleryHomeInline: AdPlacementConfig(
          placementId: galleryHomeInline,
          adUnitId: _testStandardBannerId,
          adType: AdNetworkType.admob,
          adFormat: AdFormatType.mediumRectangle,
          screen: 'gallery_home',
          enabled: true,
        ),
        albumDetailBanner: AdPlacementConfig(
          placementId: albumDetailBanner,
          adUnitId: _testAdaptiveBannerId,
          adType: AdNetworkType.admob,
          adFormat: AdFormatType.adaptiveBanner,
          screen: 'album_detail',
          enabled: true,
        ),
        settingsBanner: AdPlacementConfig(
          placementId: settingsBanner,
          adUnitId: _testStandardBannerId,
          adType: AdNetworkType.admob,
          adFormat: AdFormatType.mediumRectangle,
          screen: 'settings',
          enabled: true,
        ),
        vaultBanner: AdPlacementConfig(
          placementId: vaultBanner,
          adUnitId: _testAdaptiveBannerId,
          adType: AdNetworkType.admob,
          adFormat: AdFormatType.adaptiveBanner,
          screen: 'vault',
          enabled: true,
        ),
        editorSaveInterstitial: AdPlacementConfig(
          placementId: editorSaveInterstitial,
          adUnitId: _testInterstitialId,
          adType: AdNetworkType.admob,
          adFormat: AdFormatType.interstitial,
          screen: 'image_editor',
          enabled: true,
        ),
        slideshowExitInterstitial: AdPlacementConfig(
          placementId: slideshowExitInterstitial,
          adUnitId: _testInterstitialId,
          adType: AdNetworkType.admob,
          adFormat: AdFormatType.interstitial,
          screen: 'slideshow',
          enabled: true,
        ),
      };
}

/// Remote ad placement configuration stored in Firestore `ad_configs/{id}`.
class AdPlacementConfig extends Equatable {
  const AdPlacementConfig({
    required this.placementId,
    required this.adUnitId,
    required this.adType,
    required this.adFormat,
    required this.screen,
    required this.enabled,
  });

  final String placementId;
  final String adUnitId;
  final AdNetworkType adType;
  final AdFormatType adFormat;
  final String screen;
  final bool enabled;

  factory AdPlacementConfig.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return AdPlacementConfig(
      placementId: doc.id,
      adUnitId: (data['adUnitId'] as String? ?? '').trim(),
      adType: AdNetworkType.fromString(data['adType'] as String?),
      adFormat: AdFormatType.fromString(data['adFormat'] as String?),
      screen: (data['screen'] as String? ?? doc.id).trim(),
      enabled: data['enabled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'adUnitId': adUnitId,
      'adType': adType.value,
      'adFormat': adFormat.value,
      'screen': screen,
      'enabled': enabled,
    };
  }

  @override
  List<Object?> get props => [
        placementId,
        adUnitId,
        adType,
        adFormat,
        screen,
        enabled,
      ];
}
