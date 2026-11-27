# Query, Kabayan! — Standalone Offline Edition

**DAVSU • Gabo and Jodi • 20 real SQL missions • Android and Windows**

## Download and source folders

The installable builds are attached to [release v1.0.0](https://github.com/euno-dev/query-kabayan/releases/tag/v1.0.0) in the private repository.

| Edition | Source | Release file |
| --- | --- | --- |
| Flutter for Android | [flutter_app](flutter_app/) | `Query_Kabayan_Android.apk` |
| Flutter for Windows | [flutter_app](flutter_app/) | `Query_Kabayan_Flutter_Windows.zip` |
| React Native for Android | [react_native_app](react_native_app/) | `Query_Kabayan_React_Native.apk` |

Extract the Windows ZIP and run `query_kabayan.exe` with the accompanying DLLs and `data` directory in place. Each Android edition has its own application ID and local save. The React Native edition currently targets Android. Its Windows icon source is in [react_native_app/branding](react_native_app/branding/).

## What players need

Install the APK for the Android edition you want, or extract the Flutter Windows release. Both editions run offline with local saves.

## How it works

- Flutter screens, 20 missions, story, Gabo/Jodi avatar, DAVSU pixel artwork and local sound effects are retained from the original project.
- A Dart service (`flutter_app/lib/api_service.dart`) loads a local `content.sqlite` database and opens a separate `progress.sqlite` save database.
- Each student query is executed in a Dart isolate using SQLite against `practice.sqlite`, opened read-only.
- Result-set grading compares actual columns and rows to each mission's expected result; scores and hints are saved in SQLite transactions.
- Google Fonts network fetching was removed for true offline use; fallback platform typography is used.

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

Start with `docs/offline/PROFESSOR_DEMO_AND_DEFENSE.md`, followed by:

- `docs/offline/SYSTEM_ARCHITECTURE_AND_IMPLEMENTATION.md` — architecture, algorithm, grading, privacy, data flow, tradeoffs.
- `docs/offline/PROFESSOR_PROJECT_REPORT.pdf` — printable professor-facing technical report, architecture, verification, defense guide.
- `docs/offline/ERD_COMPLETE.pdf` and `.svg` — full 15-table entity-relationship model.
- `docs/offline/DATA_DICTIONARY_AND_NORMALIZATION.md` — every table and column with PK/FK/constraints and normalization.
- `docs/offline/TEST_PLAN_AND_RESULTS.md` — verified tests versus remaining device/build checks.
- `docs/offline/GITHUB_REPOSITORY_AND_RELEASE.md` — upload to your GitHub repo, run automated APK/Windows builds.

`backend/`, `database/*.sql` and older `docs/` files preserve the **historical Node.js/MySQL edition**, which is not used by offline runtime and may be useful for comparison with course requirements.

## GitHub

The connected account is `euno-dev`; a **new repository has not yet been created or uploaded**. Follow `docs/offline/GITHUB_REPOSITORY_AND_RELEASE.md` for a reproducible new private repo setup. After upload, the included GitHub Actions workflow can attempt Android and Windows builds and publish artifacts on successful runs.

## Important limitations

- This native SQLite edition does **not** currently build as a PWA/browser game. It targets Android/Windows first.
- Saved progress is local, not synchronized across devices; users may tamper with their own files.
- The Android software keyboard and Windows desktop UI require real-device validation.
- Original `MySQL`-specific SQL examples may be incompatible with `SQLite`; the 20 canonical solutions have been verified against SQLite as of the database generation step.
- Music and artwork license/attribution should be checked before making a GitHub repository public.

## Earlier Windows launcher files

The pre-conversion `.cmd` launchers and older build instructions were moved to `legacy/old_node_mysql_launchers/` to prevent accidental attempts to start MySQL/Node.js. They remain as historical project evidence and are **not** used by the standalone release.

## Corrected relationship between current and archival records

The practice database has **8 related tables**. `student_registry` is the shared identity parent for both `students` and `archived_student_records`. Foreign keys enforce both relationships. See `docs/offline/SCHEMA_CORRECTION_CURRENT_AND_ARCHIVED.md` and the regenerated **15-table** `docs/offline/ERD_COMPLETE.pdf`. The previous 14-table ERD should not be used for professor assessment. This correction preserves all 20 mission results; Android and Windows builds remain pending verification.
