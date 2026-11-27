# Query, Kabayan! — Professor demonstration and oral defense

## 1. Opening script (45 seconds)

“Good day, Professor. Query, Kabayan! is a Filipino-themed, story-driven SQL teaching game set at fictional DAVSU. Learners choose Gabo or Jodi, follow 20 missions and inspect evidence through actual database queries. This edition is completely self-contained on Android and Windows: there is no MySQL server, Node.js process or internet connection required for players.”

## 2. Live demo checklist (about 7 minutes)

1. **Disconnect Wi-Fi / enable airplane mode.** Launch the Android APK or the packaged Windows app (once builds are verified). State explicitly which device and build are being demonstrated.
2. **Main menu and character choice.** Highlight DAVSU background, local database status, Gabo/Jodi selection and avatar-specific dialogue.
3. **Story context.** Play the prologue, explain the case-file / evidence narrative and the educational objective of Mission 1.
4. **SQL editor, schema viewer and query execution.** Display the available table and field names. Submit an intentionally incorrect result (e.g. `SELECT first_name FROM students`) and show real returned rows, feedback and attempt count.
5. **Run a correct query.** Mission 1 canonical solution: `SELECT first_name, last_name, city FROM students;` (verify the mission objective against the bundled content). Show successful grading and progression.
6. **Demonstrate safety.** Try `DROP TABLE students;` — the statement must be rejected without consuming an attempt. Then run a harmless SELECT to show the practice tables remain available.
7. **Save and resume.** Exit the application fully, reopen offline, and show the previously saved score and next mission.
8. **End on ERD.** Open `ERD_COMPLETE.pdf` and explain practice tables, content tables, save tables, PK/FK edges, and cross-file logical references.

## 3. Expected questions and grounded answers

**Is this real SQL or simulated checking?** Real SQLite evaluates the player's SELECT statement. The app compares actual columns and rows with canonical exercise results, not raw SQL text. A different valid SQL expression may pass if it returns the correct results.

**Why SQLite instead of MySQL?** A serverless embedded RDBMS enables a genuine database app installed with one APK/Windows bundle. MySQL would require a separate server and setup. The original MySQL design is preserved in the repository and the difference in database dialect is documented.

**Where are records stored?** Fictional practice records are bundled in `practice.sqlite`, lessons and expected results are in `content.sqlite`, player progress is saved in a locally created `progress.sqlite` in the operating system's application-support directory.

**Why three databases?** Separation of concerns. Learner SQL sees only read-only practice data; game content/answers and mutable saves are outside its SQLite connection. This reduces risk that a submitted SQL string can overwrite scores or delete game data.

**How does scoring work?** A mission starts at a maximum of 100 points; each previous wrong attempt reduces a successful score by 10 and each hint by 15. Five unsuccessful attempts reveal a solution and award 10 points. Unsafe rejected SQL does not count as an attempt.

**How is the database normalized?** Student registry identities connect the current roster and archived records; students reference programs; enrollment rows bridge students and subjects; case notes and support requests reference archived students; lessons reference chapters; challenges reference lessons. Progress caches a few derived totals deliberately. A 15-table detailed diagram and dictionary accompany the code.

**What if players edit their files?** Since the game is fully offline, the local player ultimately controls the device and can manipulate saves or inspect answers. For a classroom learning tool this is an acceptable limitation, unlike a high-stakes centrally graded examination.

**Can many people use it?** Yes. Each device is independent and runs an embedded local database. There is no centralized concurrency limit or hosting bill, but also no cloud leaderboard or automatic save synchronization.

**What is proof that the mobile and PC apps run?** A successful Flutter build plus Android-device and Windows-PC run logs/screenshots, including airplane-mode tests. At publication of this documentation, those steps have not been executed and are listed as final acceptance criteria.

## 4. Evidence to present

- `docs/offline/ERD_COMPLETE.pdf` — detailed visual ERD.
- `docs/offline/DATA_DICTIONARY_AND_NORMALIZATION.md` — column-level constraints and normalization.
- `docs/offline/SYSTEM_ARCHITECTURE_AND_IMPLEMENTATION.md` — layered design and lifecycle.
- `docs/offline/TEST_PLAN_AND_RESULTS.md` — reproducible tests and known gaps.
- `flutter_app/assets/database/` — actual SQLite databases; no external server.
- `flutter_app/lib/api_service.dart` — real query execution, grade comparison, save transactions.
- `flutter_app/lib/offline_sql_safety.dart` — accepted/rejected SQL gate.
- `tools/build_offline_databases.py` — reproducible conversion and 20-solution verification.

## 5. Non-negotiable acceptance tests before a final professor presentation

Pass Flutter analyzer/test suite, build an APK and Windows release, run each on hardware, complete Missions 1 and 20, demonstrate rejected SQL, verify persisted saves after restart and launch both with the internet disconnected. Record screenshots or video as evidence and update the test report with the exact commands, device names and results. Do not present unrun tests as passed.
