# Android APK build

The `mobile/` directory is a Flutter project. Building an APK requires Flutter SDK and Android build tools. On a phone-only workflow, use a reputable cloud build service that supports Flutter and Android signing.

Example command in a Flutter-enabled environment:
`flutter pub get`
`flutter build apk --release --dart-define=API_BASE_URL=https://YOUR-API-HOST`

The generated APK normally appears at `build/app/outputs/flutter-apk/app-release.apk`.
Do not share a release APK until the backend URL, privacy policy, app identity, payment flow and security have been tested.
