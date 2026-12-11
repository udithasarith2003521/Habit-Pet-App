# Habit Pet 🐾

A Flutter habit tracker with a virtual pet that grows when you keep your habits.

## Features
- **Animated pet**: drawn entirely in code with `CustomPainter`, so there are no image assets and the app stays small. It has 5 moods (ecstatic, happy, okay, sad, sick) and 3 stages (Baby → Junior → Adult). It blinks, breathes, and bounces when you tap it.
- **Habits**: each habit has an icon, a colour and a weekday schedule, with streak tracking.
- **Game rules** ([lib/logic/pet_engine.dart](lib/logic/pet_engine.dart)):
  - Each completed habit gives 10 XP. The pet becomes a Junior at level 3 and an Adult at level 6.
  - Health changes when each day ends: all habits done = +10, none done = -10, rest day (nothing scheduled) = +2.
- **Progress**: a 12-week activity heatmap, the 30-day completion rate, and current and best streaks.
- **Light/dark theme** and **in-app updates** (Shorebird code push).
- **Premium launcher icon**: adaptive, round and Android 13+ themed (monochrome) variants, plus a branded splash screen.

## Performance
- Widgets use `context.select` from `provider`, so only the parts that change are rebuilt.
- The pet and the heatmap are wrapped in `RepaintBoundary`. The pet animation only runs while it is visible, and stops when the system "Remove animations" setting is on.
- Habit icons are stored by enum name, which lets the icon font be tree-shaken in release builds.
- No image, font or networking packages.

## Project structure
```
lib/
  main.dart, app.dart          ← entry point, theme, lifecycle
  core/                        ← dates, text formatting, constants
  models/                      ← Habit, Pet
  logic/pet_engine.dart        ← game rules (pure Dart, unit tested)
  data/storage.dart            ← on-device storage (shared_preferences)
  state/app_state.dart         ← ChangeNotifier app state
  services/update_service.dart ← Shorebird in-app updates
  ui/                          ← theme, screens, widgets
test/                          ← unit tests
tool/
  build_apk.ps1                ← installs missing Android SDK packages and builds release APKs
  shorebird.ps1                ← runs the Shorebird CLI with this project's environment
  shorebird_first_release.ps1  ← one-time Shorebird login, init and first release
  icon/generate_icon.py        ← generates all launcher icons (Python + Pillow + numpy)
```

---

## 1. Setup
Requirements:
- **Flutter SDK** 3.50 (stable)
- **JDK 17**
- **Android SDK**: `platform-tools`, `platforms/android-36`, `build-tools/36.0.0` and `ndk/28.2.13676358`

The helper scripts in `tool/` expect them at these paths. Edit the scripts if yours are installed somewhere else.

| Tool | Path |
|---|---|
| Flutter | `D:\dev\flutter` |
| JDK 17 | `D:\dev\jdk-17` |
| Android SDK | `D:\dev\Android` |
| Pub cache | `D:\dev\pub-cache` |

After cloning, run:
```powershell
flutter pub get
```
```powershell
flutter test
```

## 2. Build a release APK
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tool\build_apk.ps1
```
This builds one APK per CPU type in `build\app\outputs\flutter-apk\`:

| File | Use it for |
|---|---|
| `app-arm64-v8a-release.apk` | Most Android phones from 2017 onwards. **Install this one.** |
| `app-armeabi-v7a-release.apk` | Very old or low-end phones |
| `app-x86_64-release.apk` | Emulators |

> The default config signs release builds with the **debug key**. That is fine for installing on your own phone, but you need a proper release key before publishing to the Play Store. See [Build and release an Android app](https://docs.flutter.dev/deployment/android).

## 3. In-app updates (Shorebird code push)
Shorebird lets you ship Dart code changes to installed copies of the app without installing a new APK.

> Run the Shorebird commands in a **normal PowerShell window**. Some embedded terminals set `safe.bareRepository=explicit` for git, which blocks Shorebird's internal git clone.

### First release (once)
```powershell
powershell -ExecutionPolicy Bypass -File .\tool\shorebird_first_release.ps1
```
The script:
1. Runs `shorebird login`, which opens a browser to sign in.
2. Runs `shorebird init` to register the app and create `shorebird.yaml`. Commit this file; its `app_id` is not a secret.
3. Adds `auto_update: false` to `shorebird.yaml`, so the app's own "Update ready → Restart" UI decides when updates download.
4. Runs `shorebird release android --artifact apk --flutter-version=3.50.2`.

Install `build\app\outputs\flutter-apk\app-release.apk` over the existing app. It uses the same signing key, so the app's data is kept.

### Every change after that
```powershell
.\tool\shorebird.ps1 patch android
```
The next time the app opens, it downloads the patch in the background and shows an "Update ready" banner. Tapping **Restart** closes the app; the new version runs when it is opened again.

> A patch can only change **Dart code** (UI and logic). Adding a plugin, changing native Android files (including the app icon), or changing `version` in `pubspec.yaml` needs a new release: bump the build number (`+N`) and run `.\tool\shorebird.ps1 release android --artifact apk`.

> In-app updates only work in builds made with `shorebird release`. Builds from `flutter run` or `flutter build` show "Updates unavailable" in Settings, which is expected.

## 4. App icon
The icons are generated by code. To change the colours or the design, edit [tool/icon/generate_icon.py](tool/icon/generate_icon.py) and run:
```powershell
python tool/icon/generate_icon.py
```
This writes every `mipmap-*` icon, [tool/icon/play_store_512.png](tool/icon/play_store_512.png) for the Play Store, and [tool/icon/preview.png](tool/icon/preview.png).
