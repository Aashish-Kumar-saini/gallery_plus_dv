import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Abstraction over Firebase Crashlytics that safely handles unconfigured
/// Firebase projects during local development and tests.
class CrashlyticsService {
  CrashlyticsService({required this._isFirebaseAvailable});

  final bool _isFirebaseAvailable;

  FirebaseCrashlytics? get _crashlytics =>
      _isFirebaseAvailable ? FirebaseCrashlytics.instance : null;

  Future<void> recordFlutterFatalError(FlutterErrorDetails details) async {
    FlutterError.presentError(details);
    try {
      await _crashlytics?.recordFlutterFatalError(details);
    } catch (e) {
      debugPrint('[CrashlyticsService] Flutter fatal fallback: $e');
    }
  }

  Future<void> recordFatalError(Object error, StackTrace stack) async {
    try {
      await _crashlytics?.recordError(error, stack, fatal: true);
    } catch (e) {
      debugPrint('[CrashlyticsService] Fatal fallback: $error');
    }
  }

  Future<void> recordNonFatalError(
    Object error,
    StackTrace stack, {
    String? reason,
  }) async {
    try {
      await _crashlytics?.recordError(
        error,
        stack,
        reason: reason,
        fatal: false,
      );
    } catch (e) {
      debugPrint('[CrashlyticsService] Non-fatal ($reason): $error');
    }
  }

  Future<void> log(String message) async {
    try {
      await _crashlytics?.log(message);
    } catch (_) {}
  }
}
