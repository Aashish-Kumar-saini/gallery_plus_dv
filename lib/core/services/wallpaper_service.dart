import 'package:flutter/services.dart';
import '../constants/app_constants.dart';
import '../error/failures.dart';

enum WallpaperTarget {
  home('home', 'Home Screen'),
  lock('lock', 'Lock Screen'),
  both('both', 'Home & Lock Screens');

  const WallpaperTarget(this.channelValue, this.label);
  final String channelValue;
  final String label;
}

/// Bridges to Android's native WallpaperManager via MethodChannel.
class WallpaperService {
  static const MethodChannel _channel =
      MethodChannel(AppConstants.wallpaperChannel);

  Future<void> setWallpaper({
    required String filePath,
    required WallpaperTarget target,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'setWallpaper',
        <String, dynamic>{
          'filePath': filePath,
          'target': target.channelValue,
        },
      );
      if (result != true) {
        throw const MediaActionFailure('Failed to apply wallpaper.');
      }
    } on PlatformException catch (e) {
      throw MediaActionFailure(e.message ?? 'Wallpaper operation failed.');
    }
  }
}
