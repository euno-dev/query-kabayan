# Decisions and Assumptions

## Confirmed by user

- The SQL learning game is a proposed group project; professor approval is not yet guaranteed.
- Two group members.
- App Development and Information Management have equal importance.
- Target users: general audience, especially SQL beginners.
- The professor needs a working prototype and ERD on Friday, 13 November 2026.
- Final submission is before 27 November 2026.
- Flutter Web in Chrome first; Web and Android are final targets.
- User has Flutter in VS Code and MySQL Server + MySQL Workbench installed.
- MySQL is preferred; PostgreSQL is allowed if there is a concrete reason.
- The player should type and execute real SQL.
- Valid equivalent queries should be accepted.
- Wrong query feedback should include database errors, beginner-friendly explanation, hints, retry, and solution explanation.
- Attempts should be limited, not unlimited.
- Schema viewer is desired.
- Narrative hybrid is preferred: student protagonist, campus/home/town settings, nostalgic slice-of-life mood.
- Player selects boy/girl visual presentation.
- Landscape orientation.
- Static backgrounds and character portraits are acceptable.
- Friday guest/local progress is acceptable; online progress and leaderboard are desired later.
- No teacher/admin dashboard needed.
- Free deployment/services only for the final public version.
- The user prefers a functioning application over excessive explanation, but must be able to understand and defend the main implementation.
- Use Claude Desktop only. FCC/NVIDIA route has been abandoned because Claude Code kept hanging.

## Practical defaults for the Friday MVP

- Temporary name: `Query, Kabayan!`.
- English instruction text with natural short Filipino/Taglish dialogue.
- Node.js + Express + mysql2 local API; Node.js installation status has not been confirmed.
- Two MySQL schemas: `sql_game_app` and `sql_game_practice`.
- Guest profile only; no password/authentication.
- One chapter and three real SQL challenges: SELECT/FROM, WHERE, LIKE (optionally ORDER BY).
- Five submissions maximum per challenge; after five failed submissions reveal a worked solution and allow progression at reduced score.
- Hints and wrong attempts lower score; score calculated by backend.
- Original pixel-inspired Flutter drawing or locally generated assets; no remote images/copyrighted game assets.
- No cloud hosting, accounts, leaderboard, or Android release work before Friday MVP is stable.

## Unconfirmed environment detail

Node.js and npm have not yet been checked. The generated Windows setup guide must include commands to check them and explain how to install the current Node.js LTS only if needed.

## Later decisions

The public cloud database and hosting provider will be selected only after the local app works. Verify current free quotas, no-credit-card requirements, sleep behavior, and eligibility before recommending any service.

## Implementation decisions made while building the Friday prototype

- Added table `player_challenge_status` (hints/attempts/score per player and mission). Reason: hints and attempt counts must be server-side and survive a browser reload.
- Renamed `player_progress.best_score` to `total_score` (it is a chapter total). Added `challenges.solution_explanation`.
- Backend validator rejections (DROP, comments, multiple statements, etc.) do not use up one of the five attempts; SQL errors and wrong results do.
- Scoring: 100 start, -10 per wrong attempt, -15 per hint, floor 0; after 5 failed attempts the solution is shown and the mission scores 10.
- Hints: two per mission, unlocked one at a time through the backend.
- Guest player is fixed to `player_id = 1`; the profile is saved by `PUT /api/players/1/profile`. Progress is read back from MySQL on reload.
- Story dialogue lives in the Flutter code; mission text, hints and solutions live in MySQL.
- MySQL accounts are created for both `localhost` and `127.0.0.1` because Node connects over TCP.
- Flutter web scaffolding (`web/`) is generated locally with `flutter create . --platforms=web` instead of being shipped in the ZIP.
