import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';
import 'ad_config.dart';

/// One-time helper to create `ad_configs` (production, disabled by default)
/// and `ad_configs_test` (test ad IDs, enabled) in Cloud Firestore.
///
/// Remove the call in `lib/main.dart` (and optionally this file) once both
/// collections exist in Firestore.
Future<void> seedFirestoreAdCollections() async {
  try {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();

    final testConfigs = AdPlacements.defaultTestConfigs;
    for (final entry in testConfigs.entries) {
      final placementId = entry.key;
      final testConfig = entry.value;

      // 1. Seed `ad_configs_test` with Google's official test ad unit IDs.
      final testRef = db
          .collection(AppConstants.adConfigsTestCollection)
          .doc(placementId);
      batch.set(testRef, testConfig.toFirestore(), SetOptions(merge: true));

      // 2. Seed `ad_configs` with the same schema, disabled until you add
      //    your production AdMob / Ad Manager IDs.
      final prodConfig = AdPlacementConfig(
        placementId: placementId,
        adUnitId: '',
        adType: testConfig.adType,
        adFormat: testConfig.adFormat,
        screen: testConfig.screen,
        enabled: false,
      );
      final prodRef =
          db.collection(AppConstants.adConfigsCollection).doc(placementId);
      batch.set(prodRef, prodConfig.toFirestore(), SetOptions(merge: true));
    }

    await batch.commit();
    debugPrint(
      '[AdConfigSeeder] Seeded ${AppConstants.adConfigsCollection} and '
      '${AppConstants.adConfigsTestCollection} in Firestore.',
    );
  } catch (e) {
    debugPrint('[AdConfigSeeder] Failed to seed Firestore ad collections: $e');
  }
}
