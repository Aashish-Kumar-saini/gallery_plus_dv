# Gallery plus DV

A fast, privacy-first Flutter gallery app for organizing, viewing, editing, and securing your photos and videos—all locally on your device.

---

## Why Gallery plus DV?

Most default gallery apps are either cluttered with cloud-sync prompts or lack built-in privacy and editing tools. **Gallery plus DV** brings everything into one clean, offline-ready experience:

- **Private by default:** Your photos, videos, and Hidden Vault stay locally on your device—no account or login required.
- **All-in-one workflow:** Browse by date or album, watch HD videos, edit photos with filters and stickers, run slideshows, set wallpapers, and lock sensitive media behind a PIN or biometrics without switching apps.
- **Adaptive & customizable:** Responsive grids adapt to phones and tablets, with Light/Dark/System themes and a custom AppBar banner.

---

## Key Features

### Photo & Video Browsing
- **Timeline & Albums Views:** Browse media grouped by date (`Today`, `Yesterday`, `Month Year`) or by device albums, with responsive column counts across phones and tablets.
- **Multi-Select Actions:** Long-press any item to batch **Share**, **Move to Hidden Vault**, or **Delete**.
- **Full-Screen Media Viewer:** Swipe through photos and videos with pinch-to-zoom image viewing and a full-featured video player (seek bar, mute toggle, and fullscreen support via `video_player` + `chewie`).
- **One-Tap Wallpaper:** Set any image directly as your Home screen, Lock screen, or both.

### Built-In Photo Editor
- **Color Filters & Adjustments:** Apply preset color filters and fine-tune brightness and contrast.
- **Stickers & Celebration Effects:** Add draggable, scalable, rotatable stickers, celebration stamps, and confetti animations.
- **Undo & Export:** Step back with undo support and export edited images directly back to your gallery.

### Slideshow Mode
- Play an animated slideshow from your Timeline, any Album, or the Media Viewer with configurable transition intervals (`2s`, `3s`, `5s`, `8s`, `10s`) and playback controls.

### Hidden Vault & App Launch Lock
- **4-Digit PIN & Biometrics:** Protect private photos and videos using a salted PIN hash (`flutter_secure_storage`) and Fingerprint/Face unlock (`local_auth`).
- **App Launch Lock:** Optionally require PIN or biometrics every time **Gallery plus DV** opens.
- **Full Control:** View hidden items securely inside the vault, restore them to the gallery, or delete them permanently.

### Personalization
- **Theme Modes:** Switch between System, Light, and Dark themes.
- **Custom AppBar Banner:** Pick any photo from your gallery as the home AppBar background with an adjustable overlay opacity slider.

### Remote Ad & Analytics Architecture
- **On-the-Fly Ad Configuration:** Real-time Cloud Firestore integration (`ad_configs` / `ad_configs_test`) supporting both **AdMob** and **Google Ad Manager** with instant show/hide toggles, non-intrusive placements, and a `useTestAds` switch in `AppConstants`.
- **Event & Stability Tracking:** Integrated `firebase_analytics` (media views, editor exports, vault unlocks, slideshows, and per-screen ad load/fail/impression/interaction events) and `firebase_crashlytics`.

---

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.13.0`)
- **State Management:** `flutter_bloc` (BLoC & Cubit), `equatable`
- **Dependency Injection:** `get_it`
- **Media & Editing:** `photo_manager`, `video_player`, `chewie`, `image`, `confetti`, `share_plus`
- **Security & Storage:** `flutter_secure_storage`, `local_auth`, `crypto`, `shared_preferences`, `path_provider`
- **Firebase & Ads:** `firebase_core`, `cloud_firestore`, `firebase_analytics`, `firebase_crashlytics`, `google_mobile_ads`

---

## Project Structure

```text
lib/
├── app.dart                        # Root MaterialApp, BLoC providers & App Lock gate
├── main.dart                       # App initialization, Firebase & Crashlytics setup
├── core/
│   ├── ads/                        # Firestore-driven AdMob / Ad Manager config & widgets
│   ├── constants/                  # AppConstants (useTestAds toggle, keys, extensions) & filters
│   ├── di/                         # GetIt service locator setup
│   ├── services/                   # Analytics, Crashlytics, Permissions, Wallpaper services
│   ├── theme/                      # Light & Dark Material 3 themes
│   └── utils/                      # Responsive layout, date grouping, PIN hasher
└── features/
    ├── editor/                     # Photo editor (filters, stickers, celebration effects)
    ├── gallery/                    # Timeline, albums, media viewer, video player, slideshow
    ├── settings/                   # Theme & custom AppBar banner settings
    └── vault/                      # PIN/biometric lock screen & encrypted hidden vault
```

---

## Getting Started

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Run tests:**
   ```bash
   flutter test
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```
4. **Build release App Bundle (Android):**
   Ensure you have configured a release keystore in `android/app/build.gradle.kts` and your production AdMob App ID in `android/app/src/main/AndroidManifest.xml`, then run:
   ```bash
   flutter build appbundle --release
   ```
