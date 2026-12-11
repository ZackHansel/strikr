# Android launcher icon

The launcher uses the existing `assets/logo.png`. `assets/launcher_icon.png` is a square black-backed version for standard Android icons. The original transparent logo is configured as the adaptive foreground, with a solid black adaptive background.

From the Strikr project root, run:

```powershell
flutter pub get
dart run flutter_launcher_icons
flutter build apk
```

The generator writes the Android launcher icon sizes and adaptive icon resources. The icon generator was not run in the cloud workspace because Flutter and Dart are unavailable there.
