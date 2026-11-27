# Query, Kabayan! — React Native

Android port of the DAVSU SQL visual novel. The app uses React Native and Expo, with a bundled SQLite practice database, local saves, the original art and audio, and the exported Flutter campaign script. It runs offline and has its own Android application ID, `com.querykabayan.reactnative`.

## Build on Windows

Use Node 22, pnpm, JDK 17, and the Android SDK. Set `JAVA_HOME` and `ANDROID_HOME` before invoking Gradle. On Windows a short checkout path avoids long CMake paths during native compilation.

```powershell
pnpm install --frozen-lockfile
node tools/verify-content.mjs
Set-Location android
.\gradlew.bat :app:assembleRelease "-PreactNativeArchitectures=arm64-v8a,x86_64"
```

Gradle writes the APK to `android/app/build/outputs/apk/release/app-release.apk`. The included Gradle configuration uses the debug key for local installation. Android keeps the Flutter and React Native save files separate.

`tools/export_story.dart` can refresh the campaign JSON from the sibling Flutter project. Run it from this directory with the Dart SDK. The distributed app uses the exported JSON and does not need Dart or Flutter at runtime.
