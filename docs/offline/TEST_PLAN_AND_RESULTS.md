# Offline release verification — tests and evidence

**Audit date:** 2026-11-20  
**Scope:** Android + Windows standalone conversion from latest 20-mission ZIP  
**Evidence rule:** “Verified” means an actual tool ran and returned success. Static review does not equal a Flutter build or a device run.

## Verified in this preparation environment

| Check | Tool / command | Outcome |
|---|---|---|
| Rebuild practice and content databases | `python tools/build_offline_databases.py` | **PASS** — SQLite files created from historical MySQL seed data. |
| All 20 canonical SQL solutions | Same script, Python's SQLite runtime | **PASS** — every solution returned expected columns and multiset rows; required ordering also matched. |
| SQLite foreign keys | `PRAGMA foreign_key_check` on both generated DBs | **PASS** — no invalid FKs. |
| SQLite integrity | `PRAGMA integrity_check` on both generated DBs | **PASS** — `ok`. |
| ERD and dictionary generation | `python tools/generate_offline_erd.py` / Graphviz | **PASS** — 15-table ERD in DOT, SVG, PNG and PDF plus column dictionary. |
| Student registry relationship check | `python tools/verify_student_registry_relationship.py` | **PASS** — shared identity FKs, 20 current joins, 5 archival joins; orphan archive rejected. |
| Offline package verification | `python tools/verify_offline_package.py` | **PASS** — 9 checks: 20 wrapped native-style queries, practice write denial, save persistence after reopen, 61 artwork files, 8 audio files, runtime dependency scan, documentation existence, DB counts and integrity. |
| Professor printable report | `python tools/build_professor_report.py`; PDF render | **PASS** — 7-page report rendered and visually inspected. |

## Not verified in this preparation environment

| Check | Why not run / how to verify |
|---|---|
| `flutter pub get` | Flutter/Dart toolchain not installed in current environment; run on Windows or GitHub Actions. |
| `flutter analyze` | Same blocker. This must pass before final release. |
| `flutter test` (including new offline SQL validator tests) | Same blocker; tests are included but not yet executed. |
| `flutter build apk --release` | Android SDK / Flutter not present here. |
| `flutter build windows --release` | Requires Windows host and Visual Studio C++ toolchain. |
| Physical Android testing, landscape keyboard/audio | No device attached to this execution environment. |
| Windows app startup and save persistence | No Windows host available to run generated executable. |
| Airplane-mode and no-network verification | Requires physical device or isolated test environment. |
| Mobile/desktop security penetration testing | Not performed. Validator and read-only DB reviewed in source only. |

## Reproduce on Windows

In PowerShell from the extracted project root:

```powershell
python .\tools\build_offline_databases.py
python .\tools\generate_offline_erd.py
python .\tools\verify_student_registry_relationship.py
python .\tools\verify_offline_package.py
powershell -ExecutionPolicy Bypass -File .\scripts\build_offline_release.ps1
```

Required development tools **only for the developer**, not game players: Flutter with Dart >=3.9, Android SDK/Java, Visual Studio 2022 with Desktop development with C++, Python 3, Graphviz only if regenerating diagrams. See `README.md` for distribution details.

The build script intentionally **stops on failed analyze or tests**. Do not distribute an APK from a failed run.

## Acceptance matrix (update with actual evidence)

| Scenario | Android | Windows | Expected result |
|---|---|---|---|
| Fresh install, all radios/internet off | Pending | Pending | Menu opens and local DB reports ready. |
| Choose Gabo and save | Pending | Pending | Character and dialogue selection persists. |
| Choose Jodi and save | Pending | Pending | Character and dialogue selection persists. |
| Mission 1 wrong result | Pending | Pending | Wrong-result feedback, decrements attempts. |
| Mission 1 correct result | Pending | Pending | Completes and records score. |
| Mission 20 canonical solution | Pending | Pending | Expected rows and conclusion, after legitimate progression. |
| SQL `DROP TABLE students` | Pending | Pending | Rejected, does not consume attempt. |
| SQL `SELECT ...; DELETE ...` | Pending | Pending | Rejected, does not consume attempt. |
| Query time-bomb / enormous join | Pending | Pending | Worker time limit gives feedback, UI stays usable. |
| SQL editor with software keyboard | Pending | N/A | Unscaled Android edit dialog is usable. |
| Progress survives force quit/relaunch | Pending | Pending | Previous score and first incomplete mission restored. |
| Repeated app launch and data migration | Pending | Pending | Content kept current, saves intact. |
| Sound and portrait assets | Pending | Pending | No asset errors, audio works. |
| Offline network trace | Pending | Pending | No HTTP requests or cloud dependencies. |

## Known risk items for code review

- The Dart SQLite adapter has not been analyzed by the Flutter compiler here. Check analyzer errors and fix before claiming a build.
- SQLite 3.x uses Dart native-asset build hooks; the Windows and Android build toolchains must support them.
- Expensive SELECT queries may consume CPU before the timeout; read-only DB + isolates mitigate but do not guarantee strict memory resource isolation.
- Save files are not encrypted or tamper-resistant. Offline games cannot guarantee central anti-cheat.
- The standalone app intentionally does not target web without a different storage/SQLite adapter.

## When tests pass

Add the exact Flutter version, Android device model/Android version, Windows version, build date/commit SHA, `flutter analyze` output, `flutter test` totals, screenshot evidence, APK checksum and Windows ZIP checksum. This report currently makes **no such claims**.
