# ColorMix

**Just Mix It. 🎨**

An offline-first color studio for **Android and iOS**, built with Flutter.

## Build 01
- Mix 2–5 colors using a linear-light RGB blend.
- Enter colors with HEX values.
- View and copy HEX and RGB values.
- Save mixed colors locally on the device.
- Light and dark themes follow the system setting.

## Privacy
ColorMix does not require an account or an internet connection. Saved colors are stored locally on the device.

## Tech
- Flutter / Dart
- Material 3
- Shared Preferences for local saved colors

## Run locally
1. Install the Flutter SDK.
2. Run `flutter pub get`.
3. Run `flutter run`.

The Dart app source is in `lib/`. Generate the native platform folders if needed by running `flutter create . --platforms=android,ios` from the project root.

> iOS builds require macOS and Xcode. Android builds require the Android SDK.

## Continuous integration\nGitHub Actions checks formatting and analysis, runs the widget tests, and builds an Android release APK plus an unsigned iOS device app bundle. Build outputs are published as workflow artifacts; iOS App Store distribution still requires Apple signing and provisioning.\n\n## Roadmap
- [x] Initial color mixing studio
- [x] HEX and RGB display
- [x] Local saved colors
- [ ] Color harmony analysis
- [ ] Smart palette suggestions
- [ ] On-device AI assistant

**Just Mix It.**
