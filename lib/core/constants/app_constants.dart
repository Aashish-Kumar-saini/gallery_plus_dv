/// Application-wide constants for channels, storage keys, and media formats.
abstract final class AppConstants {
  static const String appName = 'Gallery plus DV';
  static const String wallpaperChannel = 'com.example.gallery_hunter_plus/wallpaper';

  // SharedPreferences keys
  static const String prefThemeMode = 'theme_mode';
  static const String prefAppBarBgPath = 'app_bar_bg_path';
  static const String prefAppBarOverlayOpacity = 'app_bar_overlay_opacity';
  static const String prefAppLockEnabled = 'app_lock_enabled';

  // SecureStorage keys
  static const String securePinHash = 'vault_pin_hash';
  static const String securePinSalt = 'vault_pin_salt';

  // Vault directory name inside app documents
  static const String vaultDirName = 'hidden_vault';
  static const String vaultIndexFileName = 'vault_index.json';

  static const Set<String> supportedImageExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'heic',
    'heif',
    'dng',
    'raw',
    'cr2',
    'nef',
    'arw',
  };

  static const Set<String> supportedVideoExtensions = {
    'mp4',
    'mkv',
    'mov',
    'avi',
    'webm',
    '3gp',
    'm4v',
  };
}
