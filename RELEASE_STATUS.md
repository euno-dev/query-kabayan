# Release / implementation status (2026-11-20)

## Implemented in source

- Native-only Flutter offline service replacing the HTTP client while retaining all original screens/story dialogue.
- Bundled SQLite content and practice DBs; local progress DB created on first launch.
- Real learner SELECT queries evaluated against read-only practice.sqlite in a Dart isolate, with query limits and results grading.
- Local hints, attempts, scores, chapter progression and restart-safe save schema.
- Gabo/Jodi, DAVSU art, 20 lessons/challenges, all original audio, mobile-oriented SQL editing dialog.
- Android/Windows build automation and GitHub CI workflow.
- Complete 14-table ERD with physical/virtual references, data dictionary, 1NF-3NF notes, architecture and professor report.

## Actually verified here

- `python tools/build_offline_databases.py`: all 20 original solution queries returned expected rows/columns in SQLite.
- `python tools/verify_offline_package.py`: nine checks passed, including all 20 nested worker-style SQLite queries, read-only database write rejection, save reopen, visual/audio assets, and no HTTP client dependencies in the Flutter runtime.
- `python tools/generate_offline_erd.py`: produced ERD/dictionary; PDF and 7-page report inspected after rendering.
- Source contains no real `.env` secrets; old dev and backend artifacts are retained for traceability but are not used in native runtime.

## Not verified; do not claim as passed

- Dart analyzer, Flutter unit tests, or any native Android/Windows build: Flutter/Dart and Android/Windows build toolchain are not installed in this environment.
- Android device keyboard/landscape and audio, Windows application launch, or persistence from native app.
- Runtime penetration testing / exhaustive resource limits.
- New GitHub repo creation/upload: the connected GitHub service has read/commit tools but no new-repository creation action; the project includes a one-command owner-side upload script.

## Recommended acceptance order

1. Run `powershell -ExecutionPolicy Bypass -File .\scripts\build_offline_release.ps1` on a Windows PC with Flutter and SDK toolchains.
2. Fix any actual compiler warnings/errors (no build has been run at the time of this document).
3. Test the APK and Windows ZIP with all networking disabled and verify SQL grading, hints, story, audio, restart saves and all 20 missions.
4. Use `powershell -ExecutionPolicy Bypass -File .\scripts\create_private_github_repo.ps1` to create your private GitHub repo under euno-dev, after signing into GitHub CLI.
5. Check GitHub Actions results and download platform build artifacts only after green checks.
