# ColorMix

**Just Mix It. 🎨**

ColorMix is an offline-first color studio for **Android and iOS**, built with Flutter.

## Current features

- Mix 2–5 colors with a linear-light RGB blend.
- Add colors using HEX values or the built-in HSV color picker.
- View and copy HEX and RGB values.
- Save mixed colors locally on the device.
- Light and dark themes follow the system setting.
- Get local color-harmony insights.
- Explore analogous, complementary, and triadic palette suggestions.

> **About the intelligence feature:** Color-harmony insights and palette suggestions currently use local algorithms. ColorMix does not yet include a generative AI model or an on-device AI assistant.

## Privacy

ColorMix does not require an account or an internet connection for its core features. Saved colors are stored locally on the device.

## Tech stack

- Flutter / Dart
- Material 3
- Shared Preferences for local saved colors

## Run locally

1. Install the Flutter SDK.
2. Generate the native project folders if they are not present:
   `flutter create . --platforms=android,ios`
3. Install dependencies: `flutter pub get`
4. Run the app: `flutter run`

iOS builds require macOS and Xcode. Android builds require the Android SDK.

## Continuous integration

GitHub Actions runs formatting checks, static analysis, and widget tests. It then builds:

- A release APK for Android.
- An unsigned iOS Simulator app bundle.

Both outputs are uploaded as workflow artifacts. The iOS Simulator build is for testing and is not an App Store-ready archive; App Store distribution requires Apple signing and provisioning.

## Roadmap

- [x] Initial color mixing studio
- [x] HEX and RGB display
- [x] Local saved colors
- [x] HSV color picker
- [x] Color harmony insights (algorithmic)
- [x] Palette suggestions
- [ ] Dedicated unit tests for color mathematics
- [ ] Optional on-device AI assistant

**Just Mix It.**
