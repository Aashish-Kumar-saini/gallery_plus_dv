import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

/// Handles Android Scoped Storage media permissions across API levels:
/// - Android 13+ (API 33+): READ_MEDIA_IMAGES & READ_MEDIA_VIDEO
/// - Android 12 and below: READ_EXTERNAL_STORAGE
class MediaPermissionService {
  /// Requests media read/write permissions using PhotoManager's Scoped Storage
  /// aware permission flow, with permission_handler fallback.
  Future<bool> requestMediaPermissions() async {
    final PermissionState state = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        androidPermission: AndroidPermission(
          type: RequestType.common,
          mediaLocation: true,
        ),
      ),
    );
    if (state.isAuth || state.hasAccess) {
      return true;
    }

    // Fallback check via permission_handler for granular Android 13+ or legacy
    final statuses = await [
      Permission.photos,
      Permission.videos,
      Permission.storage,
    ].request();

    return statuses.values.any((s) => s.isGranted || s.isLimited);
  }

  Future<void> openSettings() => openAppSettings();
}
