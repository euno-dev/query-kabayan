# Query, Kabayan! — React Native

React Native edition of the DAVSU SQL visual novel for Android and the browser. The app uses React Native and Expo, with a bundled SQLite practice database, local saves, the original art and audio, and the exported Flutter campaign script. The Android app runs offline and uses the application ID `com.querykabayan.reactnative`.

## Run in a browser

[Play React Native Web](https://query-kabayan-react.woodykey1.chatgpt.site/).

The web and Android editions share the Flutter-style Sounds & Comfort panel. Open Settings from the title or story to adjust background music, sound effects, and reduced motion.

To build with Node 24 and pnpm 11.25.0:

```sh
pnpm install --frozen-lockfile
pnpm run build:web
```

Serve `dist` at the root of an HTTPS host. SQL grading uses bundled SQLite in a Web Worker, and progress is stored in IndexedDB.

## Build Android on Windows

Use Node 22, pnpm, JDK 17, and the Android SDK. Set `JAVA_HOME` and `ANDROID_HOME` before invoking Gradle. On Windows a short checkout path avoids long CMake paths during native compilation.

```powershell
pnpm install --frozen-lockfile
node tools/verify-content.mjs
Set-Location android
.\gradlew.bat :app:assembleRelease "-PreactNativeArchitectures=arm64-v8a,x86_64"
```

Gradle writes the APK to `android/app/build/outputs/apk/release/app-release.apk`. The included Gradle configuration uses the debug key for local installation. Android keeps the Flutter and React Native save files separate.

`tools/export_story.dart` can refresh the campaign JSON from the sibling Flutter project. Run it from this directory with the Dart SDK. The distributed app uses the exported JSON and does not need Dart or Flutter at runtime.
