# Gallery plus DV — Technical Architecture & Design Document

## 1. Overview
**Gallery plus DV** is a production-grade Android media gallery application built with Flutter using **Clean Architecture** and a **Feature-First** modular structure. It provides album and timeline media browsing, an isolated PIN/biometric-protected Hidden Vault, dynamic theming with a customizable `SliverAppBar` background, a full-screen media viewer with video playback and slideshow mode, an interactive image editor (color matrices, draggable/scalable/rotatable emoji stickers, celebration particle effects), and native Android file actions (Share, Delete via Scoped Storage, Set Wallpaper).

---

## 2. System Architecture Diagram

```mermaid
flowchart TB
    subgraph Presentation["Presentation Layer (UI + BLoC/Cubit)"]
        Pages["Pages & Dialogs"]
        Widgets["Reusable Feature Widgets"]
        BLoCs["GalleryBloc | VaultBloc | EditorBloc | ThemeCubit | SlideshowCubit"]
        Pages --> BLoCs
        Widgets --> BLoCs
    end

    subgraph Domain["Domain Layer (Pure Dart)"]
        Entities["Entities (MediaItem, MediaAlbum, VaultItem, EditorStateConfig)"]
        UseCases["Use Cases (GetMedia, MoveToVault, ExportEditedImage, SetWallpaper)"]
        RepoInterfaces["Repository Interfaces"]
        BLoCs --> UseCases
        UseCases --> RepoInterfaces
    end

    subgraph Data["Data Layer (Repositories & Data Sources)"]
        RepoImpl["Repository Implementations"]
        LocalDS["Local Data Sources (PhotoManager, VaultFileStore, SecureStorage, SharedPreferences)"]
        PlatformDS["Platform Channels (Android WallpaperManager)"]
        RepoInterfaces -.-> RepoImpl
        RepoImpl --> LocalDS
        RepoImpl --> PlatformDS
    end

    subgraph Core["Core Services & Infrastructure"]
        DI["GetIt Service Locator (injection_container.dart)"]
        Observability["AnalyticsService & CrashlyticsService (Firebase)"]
        Security["PinHasher (Salted SHA-256) & BiometricAuthService"]
        Permissions["MediaPermissionService (Scoped Storage)"]
    end

    Presentation --> Core
    Data --> Core
```

---

## 3. Folder & File Structure

```text
lib/
├── main.dart                                  # App entry point, Crashlytics error hooks, DI init
├── app.dart                                   # MaterialApp with ThemeCubit & routing
├── core/
│   ├── constants/
│   │   ├── app_constants.dart                 # Channel names, storage keys, supported formats
│   │   └── color_filters.dart                 # 4x5 ColorMatrix presets (Grayscale, Sepia, Vivid, etc.)
│   ├── di/
│   │   └── injection_container.dart           # GetIt registrations for all layers & services
│   ├── error/
│   │   └── failures.dart                      # Typed Failure hierarchy
│   ├── services/
│   │   ├── analytics_service.dart             # FirebaseAnalytics wrapper with safe fallback
│   │   ├── crashlytics_service.dart           # FirebaseCrashlytics wrapper with safe fallback
│   │   ├── permission_service.dart            # Android 13+ & legacy Scoped Storage permissions
│   │   └── wallpaper_service.dart             # MethodChannel bridge to Android WallpaperManager
│   ├── theme/
│   │   └── app_theme.dart                     # Light & Dark Material 3 themes
│   └── utils/
│       ├── date_grouping.dart                 # Today, Yesterday, Month/Year timeline bucketing
│       └── pin_hasher.dart                    # Salted SHA-256 PIN hashing utility
├── features/
│   ├── gallery/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── media_local_datasource.dart
│   │   │   └── repositories/
│   │   │       └── gallery_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── media_album.dart
│   │   │   │   └── media_item.dart
│   │   │   ├── repositories/
│   │   │   │   └── gallery_repository.dart
│   │   │   └── usecases/
│   │   │       ├── delete_media_items.dart
│   │   │       ├── get_albums.dart
│   │   │       └── get_media_items.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── gallery_bloc.dart
│   │       │   ├── gallery_event.dart
│   │       │   ├── gallery_state.dart
│   │       │   ├── slideshow_cubit.dart
│   │       │   └── slideshow_state.dart
│   │       ├── pages/
│   │       │   ├── gallery_home_page.dart     # Custom SliverAppBar + Timeline/Albums tabs
│   │       │   ├── album_detail_page.dart
│   │       │   ├── media_viewer_page.dart     # Pinch-to-zoom, double-tap, Video, Share, Wallpaper
│   │       │   └── slideshow_page.dart        # Auto-advancing full-screen slideshow
│   │       └── widgets/
│   │           ├── custom_gallery_app_bar.dart
│   │           ├── media_grid_tile.dart
│   │           ├── timeline_section_list.dart
│   │           └── video_player_view.dart
│   ├── vault/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── vault_local_datasource.dart
│   │   │   └── repositories/
│   │   │       └── vault_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── vault_item.dart
│   │   │   ├── repositories/
│   │   │   │   └── vault_repository.dart
│   │   │   └── usecases/
│   │   │       ├── hide_media_to_vault.dart
│   │   │       └── restore_vault_item.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── vault_bloc.dart
│   │       │   ├── vault_event.dart
│   │       │   └── vault_state.dart
│   │       ├── pages/
│   │       │   ├── vault_lock_page.dart       # PIN pad + Biometric prompt
│   │       │   └── vault_page.dart            # Isolated vault grid + restore/delete
│   │       └── widgets/
│   │           └── pin_keypad.dart
│   ├── editor/
│   │   ├── data/
│   │   │   └── repositories/
│   │   │       └── editor_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── celebration_effect.dart
│   │   │   │   ├── filter_preset.dart
│   │   │   │   └── sticker_overlay.dart
│   │   │   └── repositories/
│   │   │       └── editor_repository.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── editor_bloc.dart
│   │       │   ├── editor_event.dart
│   │       │   └── editor_state.dart
│   │       ├── pages/
│   │       │   └── image_editor_page.dart     # Filters, brightness/contrast, emojis, confetti
│   │       └── widgets/
│   │           ├── draggable_sticker_widget.dart
│   │           └── celebration_stamp_painter.dart
│   └── settings/
│       └── presentation/
│           ├── cubit/
│           │   ├── theme_cubit.dart
│           │   └── theme_state.dart
│           └── pages/
│               └── settings_page.dart         # Theme mode, AppBar background, overlay opacity, App Lock
```

---

## 4. BLoC State & Event Mapping

### 4.1 `GalleryBloc`
- **Events:**
  - `LoadGalleryRequested({bool forceRefresh})` — Requests permissions, loads albums and timeline items.
  - `SwitchGalleryViewMode(GalleryViewMode mode)` — Toggles between `timeline` and `albums`.
  - `SelectAlbumRequested(MediaAlbum album)` — Loads media items for a specific album.
  - `ToggleSelectionMode({String? initialItemId})` / `ToggleItemSelection(String id)` / `ClearSelection()` — Multi-select for batch Share, Delete, or Hide to Vault.
  - `DeleteSelectedMediaRequested()` — Deletes selected items via `PhotoManager.editor.deleteWithIds` (Scoped Storage safe).
  - `ShareMediaRequested(List<MediaItem> items)` — Invokes native Android share sheet via `share_plus`.
  - `SetWallpaperRequested({required MediaItem item, required WallpaperTarget target})` — Sets Home, Lock, or Both screens via `WallpaperService`.
- **States:** `GalleryInitial`, `GalleryLoading`, `GalleryPermissionDenied`, `GalleryLoaded(albums, timelineSections, selectedIds, viewMode, activeAlbumItems)`, `GalleryActionFeedback(message, isError)`, `GalleryError(message)`.

### 4.2 `SlideshowCubit`
- **State (`SlideshowState`):** `items`, `currentIndex`, `isPlaying`, `intervalSeconds` (default `3`, configurable `2`–`10`s).
- **Methods:** `start(items, initialIndex)`, `play()`, `pause()`, `togglePlayPause()`, `next()`, `previous()`, `setInterval(int seconds)`, `jumpTo(int index)`.

### 4.3 `VaultBloc`
- **Events:**
  - `CheckVaultStatusRequested()` — Checks if PIN is configured and whether app/vault lock is enabled.
  - `SetupVaultPinRequested(String pin)` — Generates random salt, hashes PIN with SHA-256, stores in `flutter_secure_storage`.
  - `UnlockWithPinRequested(String pin)` — Verifies salted SHA-256 hash.
  - `UnlockWithBiometricsRequested()` — Triggers `local_auth` Fingerprint/Face unlock.
  - `LockVaultRequested()` — Clears unlocked session state.
  - `LoadVaultItemsRequested()` — Lists isolated files in app-private `vault/` directory.
  - `MoveToVaultRequested(List<MediaItem> items)` — Copies files into app-private isolated storage, updates metadata index, deletes original via `MediaStore`.
  - `RestoreFromVaultRequested(VaultItem item)` — Saves file back to public gallery via `PhotoManager.editor.saveImage` / `saveVideo`, removes from vault.
  - `DeleteVaultItemRequested(VaultItem item)` — Permanently deletes file from private vault directory.
- **States:** `VaultState` (status: `locked`, `needsSetup`, `unlocked`, `loading`, `error`; `items`, `biometricsAvailable`, `appLockEnabled`, `errorMessage`).

### 4.4 `EditorBloc`
- **Events:**
  - `InitializeEditorRequested(String imagePath)`
  - `SelectFilterPreset(FilterPreset preset)`
  - `UpdateBrightness(double brightness)` / `UpdateContrast(double contrast)`
  - `AddStickerRequested(String emoji)`
  - `UpdateStickerTransform(String id, Offset position, double scale, double rotation)`
  - `RemoveStickerRequested(String id)`
  - `TriggerCelebrationEffect(CelebrationType type)` — Fires live `ConfettiController` and optionally stamps celebratory particles onto the canvas.
  - `ClearCelebrationStamps()`
  - `ExportEditedImageRequested(Uint8List compositedPngBytes)` — Encodes and saves final image to device gallery.
- **States:** `EditorState` (`sourcePath`, `selectedFilter`, `brightness`, `contrast`, `stickers`, `celebrationStamps`, `activeCelebration`, `isExporting`, `exportSuccessPath`, `errorMessage`).

### 4.5 `ThemeCubit`
- **State (`ThemeState`):** `themeMode` (`ThemeMode.system`, `light`, `dark`), `appBarBackgroundPath` (`String?`), `appBarOverlayOpacity` (`double`, `0.0`–`0.85`), `appLockEnabled` (`bool`).
- **Methods:** `loadPreferences()`, `setThemeMode(ThemeMode)`, `setAppBarBackground(String? path)`, `setAppBarOverlayOpacity(double opacity)`, `setAppLockEnabled(bool enabled)`.

---

## 5. Android Permissions & Scoped Storage Strategy

### 5.1 `AndroidManifest.xml`
- **Android 13+ (API 33+):**
  - `android.permission.READ_MEDIA_IMAGES`
  - `android.permission.READ_MEDIA_VIDEO`
- **Android 12 and below (API ≤ 32):**
  - `android.permission.READ_EXTERNAL_STORAGE` (`android:maxSdkVersion="32"`)
  - `android.permission.WRITE_EXTERNAL_STORAGE` (`android:maxSdkVersion="29"`)
- **Biometrics & Wallpaper:**
  - `android.permission.USE_BIOMETRIC`
  - `android.permission.SET_WALLPAPER`
  - `android.permission.SET_WALLPAPER_HINTS`

### 5.2 `build.gradle.kts` & `MainActivity.kt`
- `minSdk = 24` (required by modern `photo_manager`, `local_auth`, and Firebase SDKs), `compileSdk` & `targetSdk` set to Flutter's latest Android SDK (`35`/`36`).
- `MainActivity` extends `FlutterFragmentActivity` so `local_auth` biometric dialogs attach properly to the Android FragmentManager.
- Native `MethodChannel("com.example.gallery_hunter_plus/wallpaper")` in `MainActivity.kt` uses `android.app.WallpaperManager` with `FLAG_SYSTEM`, `FLAG_LOCK`, or `FLAG_SYSTEM | FLAG_LOCK`.

---

## 6. Hidden Vault Security Model
1. **PIN Storage:**
   - A 16-byte cryptographic random salt is generated using `Random.secure()`.
   - The PIN is hashed as `SHA-256(salt + ":" + pin)` via `package:crypto`.
   - Both `vault_pin_hash` and `vault_pin_salt` are stored in `FlutterSecureStorage` (backed by Android Keystore / EncryptedSharedPreferences).
2. **Biometric Authentication:**
   - `local_auth` checks device hardware (`canCheckBiometrics` / `isDeviceSupported`) and authenticates with `biometricOnly: false` or `true` depending on user fallback.
3. **File Isolation:**
   - Vault media is copied into `getApplicationDocumentsDirectory()/hidden_vault/` (app-private internal storage, inaccessible to other apps and excluded from Android `MediaStore` indexing via a `.nomedia` file).
   - Once verified in private storage, the original public `MediaStore` entry is deleted using `PhotoManager.editor.deleteWithIds`.

---

## 7. Firebase Crashlytics & Analytics Event Schema

### 7.1 Crashlytics Initialization
- `Firebase.initializeApp()` is wrapped in a `try/catch` block in `main.dart` so local builds without `google-services.json` degrade gracefully without crashing.
- `FlutterError.onError` and `PlatformDispatcher.instance.onError` route uncaught framework and async errors to `CrashlyticsService.recordFatalError(...)`.
- Non-fatal errors across repositories/BLoCs call `CrashlyticsService.recordNonFatalError(error, stackTrace, reason: ...)`.

### 7.2 Analytics Events
| Event Name | Parameters | Trigger |
|---|---|---|
| `media_viewed` | `media_type` (`image`/`video`), `source` (`timeline`/`album`) | Opening item in `MediaViewerPage` |
| `filter_applied` | `filter_name` | Selecting a color matrix filter in `ImageEditorPage` |
| `editor_exported` | `filter_name`, `sticker_count`, `has_celebration` | Saving edited image to gallery |
| `vault_unlocked` | `method` (`pin`/`biometric`) | Successful unlock of Hidden Vault |
| `vault_item_moved` | `count` | Moving media items into Hidden Vault |
| `wallpaper_set` | `target` (`home`/`lock`/`both`) | Setting an image as Android wallpaper |
| `slideshow_started` | `item_count`, `interval_seconds` | Launching slideshow mode |
| `theme_changed` | `mode` (`light`/`dark`/`system`) | Changing app theme in Settings |
