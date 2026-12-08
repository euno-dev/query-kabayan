# Query, Kabayan! — Standalone Offline System Architecture and Implementation

**Version:** Offline integration candidate, 20 November 2026  
**Academic project:** Filipino-themed SQL learning game at fictional DAVSU campus  
**Target platforms:** Android (`.apk`) and Windows (packaged native Flutter executable + data DLLs)  
**Runtime requirement for players:** Neither internet nor a separate MySQL/Node.js installation  
**Build verification at time of writing:** SQLite content verified; native Flutter compilation and device testing pending.

## 1. Executive summary

Query, Kabayan! is a story-driven educational application that teaches SQL through 20 missions organized into five chapters. Players choose **Gabo** or **Jodi**; supporting characters and a fictional archived-records investigation guide the learner through increasingly complex database tasks. Every submission is executed by a **real embedded SQLite engine** against fictional, locally bundled practice tables. Learners see query results, feedback, hints, score deductions, evidence unlocks, and a narrative conclusion.

The application was originally designed as Flutter → Express/Node.js → MySQL. The offline edition preserves the Flutter interface and story content while replacing the HTTP service with a Dart-native, local SQLite service. It requires no accounts, cloud services, fees, or network requests at gameplay time.

## 2. Development evolution and justification

| Revision | Architecture | Role | Limitation |
|---|---|---|---|
| Initial local prototype | Flutter Web + Node.js/Express + MySQL app and practice databases | Established 20 missions, graded SQL, history and artwork | Every user's computer required Node.js/MySQL setup. |
| Online-integration experimental branch | Browser → hosted Express/MySQL, guest tokens | Explored public sharing and separate cloud progress | Requires secured deployment, network and operating costs. |
| **This standalone offline edition** | Flutter native → Dart service → SQLite files | Required Android and Windows deliverables | No cloud sync; local user can inspect/tamper with files; device builds must be tested. |

**Why SQLite?** It is an embedded, transactional SQL engine available inside the application. It allows actual `SELECT`, `WHERE`, `JOIN`, `GROUP BY`, and related SQL without requiring a network or database administrator. Portability of the existing 20 mission solutions has been confirmed against the SQLite dataset. SQLite has differences from MySQL, so we explain that distinction to learners and assess the target SQLite dialect.

## 3. System context and trust boundaries

```mermaid
flowchart TB
  Player[Student on Android or Windows] --> UI[Flutter Game UI]
  UI --> Service[Dart ApiService — local adapter]
  Service --> Course[(content.sqlite — local read-only)]
  Service --> Saves[(progress.sqlite — local writable)]
  Service --> Worker[Isolated SQL worker]
  Worker --> Practice[(practice.sqlite — read-only)]
  Audio[Bundled PNG and MP3 assets] --> UI
  Internet[(External server / Internet)]:::off
  classDef off fill:#eee,stroke:#888,stroke-dasharray:5 5;
```

There is no runtime edge to `Internet`. The optional GitHub release infrastructure is used only to build and distribute application files, not to play them.

## 4. Deployment architecture

### 4.1 Flutter shell

- `flutter_app/lib/main.dart`: initializes Flutter, requests landscape orientation, holds `GameRoot` state and routes between home, setup, story, mission, and complete stages.
- `flutter_app/lib/screens/home_screen.dart`: start/continue, instructions, local database status and settings.
- `flutter_app/lib/screens/setup_screen.dart`: selects Gabo/Jodi and persists `avatar_choice`.
- `flutter_app/lib/screens/story_screen.dart`: narrative dialogue, choices and story beats.
- `flutter_app/lib/screens/mission_screen.dart`: lesson, schema viewer, SQL editor, hint and execution controls, result grid, feedback and score.
- `flutter_app/lib/screens/complete_screen.dart`: final completion summary.
- `flutter_app/lib/widgets/`: pixel-style UI, artwork, dialogue portraits and 1280×720 landscape viewport.
- `flutter_app/lib/story_data.dart` and `case_file_data.dart`: narrative definitions and evidence, separate from practice data.
- `flutter_app/assets/art` and `assets/audio`: packaged image and sound assets. All content is local.

The app uses one root state machine: `home → setup → story → mission → story … → complete`. Mission IDs are discovered from the content database, not hard-coded in the Flutter screen. Continuing a game loads the first incomplete mission from local saves.

### 4.2 Dart local service

`flutter_app/lib/api_service.dart` replaces the HTTP API but **retains the original methods and response-model shapes** to minimize UI changes:

| Method | Data read/written | Responsibility |
|---|---|---|
| `health()` | bundled content and save initialization | Ensures local SQLite assets can be opened. |
| `ensureGuest()` | local single-player identity | Returns local player ID 1; no online guest token. |
| `getProgress(1)` | `players`, `player_challenge_status` | Restores character, mission completion and score. |
| `saveProfile(1,...)` | `players` | Saves Gabo/Jodi selection. |
| `getCourse()` | `content.chapters/lessons/challenges` | Produces the 20-mission order. |
| `getSchema()` | `practice` SQLite metadata | Populates schema viewer, including PK/FK flags. |
| `getChallenge(id,1)` | content + save | Lesson, objective, starter SQL, remaining attempts and unlocked hints. |
| `useHint(id,1)` | save | Applies two-hint limit and persists hint use. |
| `execute(id,1,sql)` | worker + content + save | Validation, real SQL, comparison, scoring and transaction. |

`models.dart` still defines `ChallengeBundle`, `ExecuteResponse`, `Progress`, `SchemaTable`, etc. This adapter pattern preserved screens instead of rewriting the game.

### 4.3 Three SQLite databases / files

| File | Installed source | Permissions | Responsibility |
|---|---|---|---|
| `content.sqlite` | Copy from `assets/database` into app-support directory | Opened read-only | Chapters, lessons, 20 challenges, worked solutions and expected results. |
| `practice.sqlite` | Copy from `assets/database` into app-support directory | Opened **read-only** in a dedicated worker | Eight fictional teaching tables and their rows. |
| `progress.sqlite` | Created in application-support directory at first launch | Writable by game service only | One player's avatar, attempts, hints, scores, chapter summaries. |

**Why separate files?** The learner's SQL connection can see only the practice database. It cannot query or update the saved progress or the answer key because those tables are in distinct SQLite files and the worker never attaches them. The read-only handle prevents legitimate and malicious write statements even if a string validator were bypassed. This is a stronger boundary than using one writable SQLite file for everything.

The original MySQL `.sql` files remain under `database/` as historical source data. `tools/build_offline_databases.py` reproducibly creates the bundled SQLite files. `database/offline/progress_schema.sql` defines the save schema; the identical runtime copy is shipped under `flutter_app/assets/database/`.

## 5. End-to-end mission execution

```mermaid
sequenceDiagram
  actor Student
  participant UI as Flutter MissionScreen
  participant API as Dart ApiService
  participant DB as Content SQLite
  participant W as Worker isolate
  participant P as Read-only Practice SQLite
  participant Save as Progress SQLite
  Student->>UI: Type SELECT and tap Run Query
  UI->>API: execute(missionId, playerId=1, sql)
  API->>DB: Fetch expected result and maxScore
  API->>Save: Check attempts / completion
  API->>API: Validate SELECT, length, comments, statements and banned tokens
  alt Rejected
    API-->>UI: Rejected (no attempt used)
  else Accepted
    API->>W: Spawn worker with SQL and practice DB path
    W->>P: Execute capped SELECT (read-only)
    P-->>W: Columns and result rows
    W-->>API: Data / SQL error / timeout
    API->>API: Compare columns, multiset rows, optional row order
    API->>Save: BEGIN IMMEDIATE; insert attempt and update status/score; COMMIT
    API-->>UI: Feedback, result table, remaining attempts and score
  end
  UI-->>Student: Show feedback and evidence / solution as appropriate
```

### Detailed algorithm

1. Reject unknown player ID or a completed mission.
2. Validate the SQL as **one SELECT**, maximum 1,000 characters, with no control comments, DDL/DML or prohibited functions. A rejected query does **not** consume an attempt.
3. Spawn a new Dart isolate for SQL execution with the practice DB opened read-only; apply an outer `LIMIT 501` to keep result materialization bounded and stop the worker after three seconds. The worker is terminated after its reply or timeout.
4. Compare the actual result with `expected_result_json`, checking column names and order, exact row multiplicity, and row ordering when the mission requires it. The result display shows at most 200 rows.
5. For accepted submissions, persist a history row and update status/score in one `BEGIN IMMEDIATE` transaction. Incorrect submissions consume an attempt; fifth failed attempt reveals the worked solution and awards ten points. A correct result completes the mission.
6. Recompute chapter completion and total score. This is a derived cache in `player_progress`.
7. UI shows short explanations, schema hints and game progression.

### Grading rules, preserved from the Node.js prototype

- Maximum **five** accepted submissions per mission and **two** hints.
- Correct submission: `max(0, maxScore – 10 × previous_wrong_submissions – 15 × hints_used)`.
- On final failed attempt: reveal worked solution, award **10** points (capped by maximum score).
- Rejected unsafe submissions do not count against attempts.
- SQL syntax/runtime errors count as an attempt because SQL actually reached the practice engine.
- Ordered missions require exact row order; unordered missions ignore order but retain duplicate multiplicity.

**Offline academic integrity:** The final APK/Windows binary contains content and answers. A determined user can inspect local assets or manipulate their own save file. Offline mode prioritizes accessibility and device privacy, not tamper-proof examination. Do not describe scoring as centrally verified or cheat-resistant.

## 6. Relational model and normalization

The **complete 15-table ERD** is in `docs/offline/ERD_COMPLETE.svg` (zoomable), `ERD_COMPLETE.pdf` (printable) and `ERD_COMPLETE.dot` (editable Graphviz source). See `DATA_DICTIONARY_AND_NORMALIZATION.md` for every column and primary/foreign key.

### Practice data (eight tables)

- `programs (program_id PK)` 1:N `students (student_id PK, program_id FK)`.
- `subjects (subject_id PK)` 1:N `enrollments (enrollment_id PK, subject_id FK)`; `students` 1:N `enrollments`.
- `student_registry (registry_id PK)` 1:0..1 `students (registry_id FK, UNIQUE)` and 1:N `archived_student_records (registry_id FK)`. This is the necessary shared identity and makes current/historical datasets part of the same relational model. Archive names are a historical snapshot; registry names are the canonical identities.
- `archived_student_records (archive_id PK)` 1:N `support_requests (request_id PK, archive_id FK)`.
- `archived_student_records` 1:N `case_notes (note_id PK, archive_id FK)`.

The enrollment bridge represents a many-to-many student/subject relationship with semester, year, and enrollment status associated with the relationship, rather than duplicated student or subject attributes.

### Educational content (three tables)

- `chapters (chapter_id PK)` 1:N `lessons (lesson_id PK, chapter_id FK)`.
- `lessons` 1:N `challenges (challenge_id PK, lesson_id FK)`.

### Local saves (four tables)

- `players (player_id PK)` 1:N `player_challenge_status (player_id + challenge_id composite PK)`.
- `players` 1:N `challenge_attempts (attempt_id PK)`; one row per submitted query with uniqueness on `(player_id, challenge_id, attempt_number)`.
- `players` 1:N `player_progress (progress_id PK)`; uniqueness on `(player_id, chapter_id)`.
- `challenge_id` and `chapter_id` in save tables are **logical references across files**; SQLite cannot enforce a foreign key pointing to an attached different DB, so Dart checks valid missions before writes.

### Normal forms

- **1NF:** Every cell contains one attribute; no lists of students embedded in courses or subjects. Unique IDs identify entities.
- **2NF:** In the only composite-PK table, `player_challenge_status`, attempts/hints/completion depend on the full `(player_id,challenge_id)` pair, not just the player or challenge.
- **3NF:** Program name resides in `programs`, not repeated in `students`; subject attributes reside in `subjects`, not `enrollments`; chapter description resides in `chapters`, not lessons/challenges. Archival student details are kept separate from individual requests and case notes.
- **Intentional denormalization:** `player_progress` caches aggregate chapter status and points, and `expected_result_json` stores a fixed exercise's canonical output. These choices are documented rather than mislabeled as fully normalized operational entities.

## 7. Security and privacy model

| Risk | Mitigation | Remaining limitation |
|---|---|---|
| SQL injection into player-save queries | All user-controlled save identifiers use positional `?` parameters | App files can be modified on a rooted/local machine. |
| SQL writing practice data | Validator + SQLite **read-only** connection | SELECT can still be computationally expensive. |
| Multiple SQL statements | Single-statement validator + read-only handle | Validator is a teaching constraint, not a proven SQL parser. |
| Large result sets | Outer LIMIT 501, UI cap 200 | Expensive joins can consume CPU before cap; worker killed after 3 s, not an absolute system resource guarantee. |
| External breach | No network backend, no account credentials, local only | Physical compromise, malicious software and backups can expose local files. |
| Save corruption | SQLite transactions and PK/unique/FK constraints within saves | No cross-device sync or built-in cloud backup. |
| Content cheats | Separate read-only content DB | Offline answers cannot be cryptographically hidden from a device owner. |

**Caution:** A security feature being present in code does not mean an Android or Windows security penetration test has been performed. Device-level offline security tests remain required before final acceptance.

## 8. Platform packaging and distribution

### Android

Flutter builds native Android UI and packages the SQLite engine, game code, sound and images into an APK. The only installation step for the player is accepting and installing the APK. For a private classroom handout, no Google Play Store is required.

### Windows

Flutter builds a desktop program. Distribute the **entire** Release directory including `*.exe`, DLLs and the `data/` directory—not just the `.exe` alone. `scripts/build_offline_release.ps1` compresses it into one ZIP. A setup `.exe` installer is optional; a zipped application is a valid no-server software deliverable.

### Web

Flutter and React Native each target Android and the browser. Flutter also has a Windows edition. On Android the clients open SQLite in app storage, using Dart SQLite in Flutter and Expo SQLite in React Native. On the web, both clients ship SQLite WebAssembly, run learner queries in a Web Worker and persist progress in browser storage. Browser saves are specific to each site and browser profile. See the repository README for build commands and the Web and Android workflow for downloadable artifacts.

### Release automation

- Local Windows: `scripts/build_offline_release.ps1` runs `flutter analyze`, `flutter test`, APK and Windows builds.
- GitHub Actions: `.github/workflows/offline-releases.yml` has independent Android and Windows CI jobs, providing downloadable build artifacts on success.

## 9. Known limitations and required validation

1. **Neither APK nor Windows binary was compiled in the audit environment** (Flutter/Android SDK/Windows compiler unavailable). All Dart code and third-party dependencies need compiler verification on a configured Windows machine or GitHub Actions.
2. **No real Android device test** yet; confirm landscape rotation, SQL keyboard, viewport scale, taps, audio and persistent saves after app restart.
3. **No Windows runtime test** yet; confirm packaging includes DLLs and the game opens without development tools.
4. Two font faces previously fetched through `google_fonts` were replaced by device-local Roboto/monospace to ensure no internet font loading. Text appearance is slightly different.
5. This edition has one local save/player per installation. It cannot automatically synchronize progress between a phone and PC.
6. The historical Node.js/MySQL implementation remains in source for comparison and possible professor requirements, but it is **not** used by the standalone runtime.
7. The absence of any network access must be verified on a device with airplane mode / Wi-Fi disconnected during final acceptance.

## 10. Source traceability and reproducibility

| Design element | File(s) |
|---|---|
| MySQL practice seed and original content | `database/02_practice_schema.sql`, `04_seed_practice.sql`, `03_seed_app.sql`, `06_upgrade_to_20_missions.sql` |
| SQLite conversion + all 20 answer checks | `tools/build_offline_databases.py` |
| Embedded SQL and save databases | `flutter_app/assets/database/` |
| Standalone runtime adapter / grader / scoring | `flutter_app/lib/api_service.dart` |
| SQL restriction gate | `flutter_app/lib/offline_sql_safety.dart` |
| UI / narrative / artwork / sounds | `flutter_app/lib/screens/`, `story_data.dart`, `case_file_data.dart`, `assets/` |
| Source-generated ERD + dictionary | `tools/generate_offline_erd.py`, `docs/offline/` |
| Verification | `flutter_app/test/`, `docs/offline/TEST_PLAN_AND_RESULTS.md` |
| Release | `scripts/build_offline_release.ps1`, `.github/workflows/offline-releases.yml` |

## 11. What a professor can independently check

The application does not merely recognize typed SQL strings. Change a query from `WHERE city = 'Imus'` to a different valid predicate and observe a different SQLite result. Confirm that a correct alternative query (which returns identical columns and rows) is accepted. Check `practice.sqlite` with a SQLite viewer or Python `sqlite3` and run the same query outside Flutter. Inspect the `progress.sqlite` schema and verify changes to attempts and scores. Disconnect all network connectivity during the same demonstration.
