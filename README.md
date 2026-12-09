# Query, Kabayan!

**DAVSU · Gabo and Jodi · 20 real SQL missions**

## Play v1.0.3

| Edition | Play or download | Source |
| --- | --- | --- |
| Flutter Web | [Play in your browser](https://query-kabayan.woodykey1.chatgpt.site/) | [Flutter](flutter_app/) |
| React Native Web | [Play in your browser](https://query-kabayan-react.woodykey1.chatgpt.site/) | [React Native and Expo](react_native_app/) |
| Flutter Android | [Download the APK artifact](https://github.com/euno-dev/query-kabayan/actions/runs/48092440352/artifacts/16183785054) | [Flutter](flutter_app/) |
| React Native Android | [Download the APK artifact](https://github.com/euno-dev/query-kabayan/actions/runs/48306509445/artifacts/16286841033) | [React Native and Expo](react_native_app/) |

React Native now uses the same compact Sounds & Comfort settings layout as Flutter on Android and the web, with separate volume sliders and a reduced-motion switch.

The [verified web builds](https://github.com/euno-dev/query-kabayan/actions/runs/48306509445) provide both browser ZIPs. GitHub Actions artifacts require a GitHub sign-in and are time-limited. The [releases page](https://github.com/euno-dev/query-kabayan/releases) lists the stable downloads. Browser editions run SQLite locally and keep their saves in browser storage for each site. Android editions save in their own app storage.

The [v1.0.2 Windows release](https://github.com/euno-dev/query-kabayan/releases/tag/v1.0.2) is also available. Extract its full Flutter Windows ZIP and run `query_kabayan.exe` alongside its DLLs and `data` directory.

## Build the browser editions

From the repository root with Flutter 3.47.4, Node 24 and pnpm 11.25.0:

```sh
bash flutter_app/tool/build_web.sh
cd react_native_app
pnpm install --frozen-lockfile
pnpm run build:web
```

Deploy `flutter_app/build/web` or `react_native_app/dist` at the root of a static HTTPS host. Both editions include their own SQLite runtime and bundled databases.

## How it works

- Flutter screens, 20 missions, story, Gabo/Jodi avatar, DAVSU pixel artwork and local sound effects are retained from the original project.
- A Dart service (`flutter_app/lib/api_service.dart`) loads a local `content.sqlite` database and opens a separate `progress.sqlite` save database.
- Flutter mobile evaluates learner SQL in a Dart isolate. Both web editions evaluate it in a Web Worker backed by SQLite WebAssembly. React Native Android uses Expo SQLite.
- Result-set grading compares actual columns and rows to each mission's expected result; scores and hints are saved in SQLite transactions.
- Both clients bundle their game font and PNG artwork with the app. Flutter Web checks each packaged PNG against its source.

### React Native Android

With Node 24, pnpm 11.25.0, JDK 17 and the Android SDK, install dependencies in `react_native_app`, then run `./gradlew :app:assembleRelease -PreactNativeArchitectures=arm64-v8a,x86_64` from `react_native_app/android`. Use `gradlew.bat` in PowerShell. The APK is under `android/app/build/outputs/apk/release/` relative to `react_native_app`.

## Build APK and Windows app on your development PC

**Developer requirements:** Windows 10/11, recent Flutter SDK (Dart >= 3.9), Android SDK, Java and Visual Studio 2022 **Desktop development with C++** workload. Python 3 is needed only to regenerate the databases / ERD. Players need none of these tools.

From project root in PowerShell:

```powershell
flutter doctor
powershell -ExecutionPolicy Bypass -File .\scripts\build_offline_release.ps1
```

This script generates missing Flutter Android/Windows platform shells, applies Android landscape/title settings, runs dependency resolution, `flutter analyze`, `flutter test`, and builds both platforms. If every step passes, output files appear under `dist/`:

- `Query_Kabayan_Android.apk`
- `Query_Kabayan_Windows.zip`

**Important:** The Windows ZIP must be extracted completely. Do not give players only the `.exe` because Flutter needs its runtime DLL and data directory. A separate Windows setup installer is optional, not implemented here.

To develop in Windows:

```powershell
cd flutter_app
flutter create . --platforms=android,windows --org com.querykabayan
python ..\tools\configure_native_shells.py
flutter pub get
flutter run -d windows
# or: flutter run -d <your-Android-device-id>
```

On Windows, maximize the game window or press **F11** for fullscreen on the current monitor. **Esc** or **F11** restores the window. The game preserves its landscape aspect ratio.

## Rebuild data and ERD (optional)

```powershell
python .\tools\build_offline_databases.py
python .\tools\generate_offline_erd.py
```

The DB conversion script asserts all **20 mission solutions** match expected query results. It also checks SQLite foreign keys/integrity. Run `python .\tools\verify_offline_package.py` for additional wrapped-query, read-only, local-save and asset smoke checks. PDF regeneration additionally requires Python ReportLab and `python .\tools\build_professor_report.py`.

## Academic documentation

- [Database design manuscript](docs/offline/Query_Kabayan_Database_Design_Manuscript.pdf)
- [Printable ERD handout](docs/offline/Query_Kabayan_ERD_Handout.pdf)

Start with `docs/offline/PROFESSOR_DEMO_AND_DEFENSE.md`, followed by:

- `docs/offline/SYSTEM_ARCHITECTURE_AND_IMPLEMENTATION.md` — architecture, algorithm, grading, privacy, data flow, tradeoffs.
- `docs/offline/PROFESSOR_PROJECT_REPORT.pdf` — printable professor-facing technical report, architecture, verification, defense guide.
- `docs/offline/ERD_COMPLETE.pdf` and `.svg` — full 15-table entity-relationship model.
- `docs/offline/DATA_DICTIONARY_AND_NORMALIZATION.md` — every table and column with PK/FK/constraints and normalization.
- `docs/offline/TEST_PLAN_AND_RESULTS.md` — verified tests versus remaining device/build checks.
- `docs/offline/GITHUB_REPOSITORY_AND_RELEASE.md` — upload to your GitHub repo, run automated APK/Windows builds.

`backend/`, `database/*.sql` and older `docs/` files preserve the **historical Node.js/MySQL edition**, which is not used by offline runtime and may be useful for comparison with course requirements.

## GitHub

The Web and Android release workflow builds both browser bundles and both APKs on release branches. The native Android and Windows workflow is used for desktop and Android build verification on the main branch.

## Important limitations

- Saved progress is local, not synchronized across devices; users may tamper with their own files.
- The Android software keyboard and Windows desktop UI require real-device validation.
- Original `MySQL`-specific SQL examples may be incompatible with `SQLite`; the 20 canonical solutions have been verified against SQLite as of the database generation step.
- Music and artwork license/attribution should be checked before making a GitHub repository public.

## Earlier Windows launcher files

The pre-conversion `.cmd` launchers and older build instructions were moved to `legacy/old_node_mysql_launchers/` to prevent accidental attempts to start MySQL/Node.js. They remain as historical project evidence and are **not** used by the standalone release.

## Corrected relationship between current and archival records

The practice database has **8 related tables**. `student_registry` is the shared identity parent for both `students` and `archived_student_records`. Foreign keys enforce both relationships. See `docs/offline/SCHEMA_CORRECTION_CURRENT_AND_ARCHIVED.md` and the regenerated **15-table** `docs/offline/ERD_COMPLETE.pdf`. The previous 14-table ERD should not be used for professor assessment. This correction preserves all 20 mission results; Android and Windows builds remain pending verification.
