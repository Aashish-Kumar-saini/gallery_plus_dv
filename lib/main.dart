import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'app.dart';
import 'core/di/injection_container.dart';
import 'core/services/crashlytics_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var isFirebaseAvailable = false;
  try {
    await Firebase.initializeApp();
    isFirebaseAvailable = true;
  } catch (e) {
    debugPrint('[Main] Firebase not configured locally: $e');
  }

  await initDependencies(isFirebaseAvailable: isFirebaseAvailable);


  final crashlytics = sl<CrashlyticsService>();
  FlutterError.onError = (FlutterErrorDetails details) {
    crashlytics.recordFlutterFatalError(details);
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    crashlytics.recordFatalError(error, stack);
    return true;
  };

  runApp(const GalleryPlusDvApp());
}
