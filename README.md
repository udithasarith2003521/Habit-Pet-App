# Habit Pet 🐾

හුරුපුරුදු (habits) හරියට කරනකොට ලොකු වෙන virtual සතෙක් ඉන්න Flutter app එකක්.

## Features
- **Animated pet**: සම්පූර්ණයෙන්ම code එකෙන් අඳින (CustomPainter) pet කෙනෙක්. Image files නැති නිසා app එක පොඩියි. Mood 5ක් තියෙනවා (ecstatic, happy, okay, sad, sick). Stage 3ක් තියෙනවා (Baby → Junior → Adult). Pet ව tap කළාම බෝල වගේ පනිනවා.
- **Habits**: හැම habit එකකටම icon එකක්, color එකක් සහ ඒක කරන්න ඕනේ දවස් (weekdays) තෝරන්න පුළුවන්. Streak එකත් track වෙනවා.
- **Game rules** ([lib/logic/pet_engine.dart](lib/logic/pet_engine.dart)):
  - එක habit එකක් complete කළාම XP 10ක් ලැබෙනවා. Level 3 වුණාම Junior වෙනවා, Level 6 වුණාම Adult වෙනවා.
  - දවස ඉවර වෙනකොට health එක වෙනස් වෙනවා: ඔක්කොම habits කළොත් +10, එකක්වත් නොකළොත් -10, habits නැති rest day එකකට +2.
- **Progress**: පහුගිය සති 12 පෙන්නන heatmap එකක්, 30-day completion rate එක, current සහ best streaks.
- **Light/Dark theme** සහ **in-app updates** (Shorebird).

## Optimization
- `provider` එකේ `context.select` පාවිච්චි කරන නිසා, වෙනස් වුණ කොටස විතරයි ආයේ build වෙන්නේ.
- Pet එකයි heatmap එකයි `RepaintBoundary` ඇතුළේ තියෙන්නේ. Pet animation එක run වෙන්නේ screen එකේ පේනකොට විතරයි. Phone එකේ "Remove animations" setting එක on කරලා තිබ්බොත් animation නවතිනවා.
- Habit icons save කරන්නේ enum name එකෙන්. ඒ නිසා release build එකේදී icon font එක tree-shake වෙනවා.
- Image, font හෝ network packages නෑ. Dependencies තියෙන්නේ 3ක් විතරයි.

## Project structure
```
lib/
  main.dart, app.dart          ← app එක පටන් ගන්න තැන, theme, lifecycle
  core/                        ← dates, text format, constants
  models/                      ← Habit, Pet
  logic/pet_engine.dart        ← game rules (pure Dart, tests තියෙනවා)
  data/storage.dart            ← phone එක ඇතුළේ data save කරන තැන (shared_preferences)
  state/app_state.dart         ← ChangeNotifier
  services/update_service.dart ← Shorebird in-app updates
  ui/                          ← theme, screens, widgets
test/                          ← unit tests
```

---

## 1. Tools install කරගන්න (එක පාරක් කළාම ඇති)
1. **Flutter SDK** (stable) සහ **Android Studio** install කරන්න (Android SDK, JDK ඒකත් එක්කම එනවා).
2. `flutter doctor` run කරන්න. එතන ✓ ලකුණු ඔක්කොම පේනකම් ඒකේ කියන දේවල් හදන්න.
3. Project folder එක ඇතුළේ Android platform folder එක හදාගන්න:
   ```powershell
   flutter create --org com.habitpet --platforms android --project-name habit_pet .
   ```
4. `android/app/src/main/AndroidManifest.xml` file එකේ `<application` tag එකට උඩින් මේ line එක එකතු කරන්න. Release build එකට update download කරන්න මේක ඕනේ:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
   ඒ file එකේම `android:label` එක `Habit Pet` කියලා වෙනස් කරන්න.
5. Run කරන්න:
   ```powershell
   flutter pub get
   ```
   ```powershell
   flutter test
   ```
   ```powershell
   flutter run
   ```

## 2. In-app updates (Shorebird code push)
App එක phone එකට install කළාට පස්සේ ඔයා code එකේ කරන වෙනස්කම්, අලුත් APK එකක් install නොකරම phone එකට යවන්න Shorebird පාවිච්චි කරනවා.

### එක පාරක් කරන්න ඕනේ setup එක
1. Shorebird CLI එක install කරන්න (https://docs.shorebird.dev බලන්න), ඊට පස්සේ:
   ```powershell
   shorebird login
   ```
   ```powershell
   shorebird init
   ```
   `shorebird init` එකෙන් `shorebird.yaml` file එක හදලා ඒක pubspec එකේ assets වලට එකතු කරනවා.
2. App එක ඇතුළේ තියෙන "Update ready → Restart" UI එක වැඩ කරන්න, `shorebird.yaml` එකට මේ line එක එකතු කරන්න:
   ```yaml
   auto_update: false
   ```
3. පළවෙනි **release** එක හදලා phone එකට install කරන්න:
   ```powershell
   shorebird release android --artifact apk
   ```
   ඒකෙන් හැදෙන APK එක (`build/app/outputs/flutter-apk/app-release.apk`) phone එකට දාලා install කරන්න.

### හැම වෙනස්කමකට පස්සේම
```powershell
shorebird patch android
```
ඊළඟ පාර app එක open කළාම ඒක පිටිපස්සෙන් patch එක download කරගන්නවා. එතකොට "Update ready" banner එක පේනවා. **Restart** එබුවම app එක close වෙනවා. ආයෙත් open කළාම අලුත් version එක එනවා.

> ⚠️ Shorebird patch එකකින් යවන්න පුළුවන් **Dart code** වල වෙනස්කම් (UI, logic) විතරයි. අලුත් plugin/package එකක් එකතු කළොත්, Android native settings වෙනස් කළොත්, නැත්නම් `version` එක වෙනස් කළොත්, `pubspec.yaml` එකේ build number එක (`+N`) වැඩි කරලා අලුත් `shorebird release` එකක් හදලා APK එක ආයේ install කරන්න ඕනේ.

> `flutter run` හරි සාමාන්‍ය `flutter build` හරි කරලා හදන build වල updates වැඩ කරන්නේ නෑ. Settings එකේ "Updates unavailable" කියලා පේන්නේ ඒකයි. ඒක සාමාන්‍ය දෙයක්.

## 3. Release build (Shorebird නැතුව)
```powershell
flutter build apk --release --split-per-abi
```
`--split-per-abi` දැම්මම phone එකේ CPU type එකට විතරක් ගැලපෙන කුඩා APK හැදෙනවා. ගොඩක් phone වලට ගැලපෙන්නේ `app-arm64-v8a-release.apk` එකයි.

### Play Store එකට දාන්න කලින්
- Release signing key එකක් හදලා `android/key.properties` file එකට config කරන්න ([Flutter docs: Build and release an Android app](https://docs.flutter.dev/deployment/android)).
- `flutter create` එකෙන් හදන default config එකේ release build එක sign වෙන්නේ **debug key** එකෙන්. ඒක phone එකක install කරලා test කරන්න ඇති. Play Store එකට දාන්න ඒක මදි.
