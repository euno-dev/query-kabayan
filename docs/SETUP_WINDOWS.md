# Windows Setup Guide

Open **PowerShell** for the commands below. You need: MySQL Server + Workbench (installed), Flutter + VS Code (installed), Node.js (unconfirmed - step 1).

## 1. Check tools
```powershell
node --version
npm --version
flutter --version
```
If `node` or `npm` is not found, install the current **LTS** from https://nodejs.org (or `winget install OpenJS.NodeJS.LTS`), then **close and reopen PowerShell** and re-check. Do not reinstall Flutter unless `flutter doctor` shows a real problem.

## 2. Extract the ZIP
Extract it and open the `filipino_sql_game` folder in VS Code.

## 3. Create or upgrade the databases (MySQL Workbench)

**Already running the earlier 3-mission build?** Back up `sql_game_app` and `sql_game_practice` using Workbench (Server → Data Export). Then run **`database/06_upgrade_to_20_missions.sql` as an administrator**. It preserves your database users and core practice data but **resets guest challenge attempts/progress** because mission IDs are reassigned. Skip the new-install scripts 00–04 below in that case.

**Fresh installation only:**
1. Open `database/00_create_databases_and_users.sql` in a text editor. Use **Find and Replace > Replace All** so that all **four** `CHANGE_ME_...` lines change: `CHANGE_ME_api_password` (appears twice) and `CHANGE_ME_practice_password` (appears twice). Choose your own passwords and remember them for step 4. Then use **File > Save As** to save it as `database/00_create_databases_and_users.local.sql` and run that copy: `.local.sql` files are ignored by Git, so your passwords cannot be committed by accident.
2. In Workbench connect with your admin (root) account. For each file **in this order**, use File > Open SQL Script, then click the lightning bolt (execute whole script):
   `00_create_databases_and_users.local.sql`, `01_app_schema.sql`, `02_practice_schema.sql`, `03_seed_app.sql`, `04_seed_practice.sql`
3. Check: `SELECT COUNT(*) FROM sql_game_practice.students;` returns 20 and `SELECT COUNT(*) FROM sql_game_app.challenges;` returns 20. `support_requests` contains 8 and `case_notes` contains 6 fictional rows.
   For a fresh start, back up your data first, then run `01`, `02`, `03`, `04` again in order. `01` and `02` drop/rebuild tables and **erase saved progress**. `00` can also be re-run, but it does not change the password of a user that already exists (to change a password use `ALTER USER` as admin).
4. If your MySQL runs on a port other than 3306, note it for `DB_PORT` in step 4.

## 4. Start the backend
```powershell
cd backend
Copy-Item .env.example .env
notepad .env        # put in the two passwords from step 3
npm ci
npm test            # unit tests only; needs no MySQL and no running backend
npm start
```
`npm test` should end with `# fail 0`. Open http://127.0.0.1:3000/api/health - expect `{"api":"ok","appDatabase":"ok","practiceDatabase":"ok"}`. **Keep this tab open while presenting**: if the game says the server is offline, this page shows which database is the problem.
Leave the terminal running. The API listens on this computer only (127.0.0.1), so other devices on the Wi-Fi cannot reach it and Windows should not show a firewall prompt. If Windows does show one, click Cancel/"Private networks only"; the game still works.

Optional full check (end to end): with the backend running and MySQL seeded, in a **second** terminal run `cd backend` then `npm run test:e2e`. **It plays the whole game as the guest player and changes the saved progress**, so run `database/05_reset_demo.sql` in Workbench afterwards. Never run it right before presenting without resetting.

## 5. Start the Flutter Web app (second PowerShell)
```powershell
cd flutter_app
flutter create . --platforms=web     # REQUIRED, one time only: adds the web/ folder; keeps lib/ and pubspec.yaml
flutter pub get
flutter run -d chrome
```
If `flutter create .` adds a file `flutter_app/test/widget_test.dart`, delete it: it is the default counter-app test and does not match this app (it would only make `flutter analyze` / `flutter test` report an error; `flutter run` is unaffected). Our real Flutter test is `test/models_test.dart`.

**Optional check before opening Chrome** (backend running, database reset): `dart run tool/api_check.dart` in `flutter_app/`. It runs the app's real client code (`api_service.dart` + `models.dart`) through the whole game against your backend and runs through all 20 missions and prints a PASS/FAIL report. It plays the guest player, so run `database/05_reset_demo.sql` again afterwards; if progress already exists it stops and tells you to reset. If `dart run` complains about Flutter, tell me the message and skip this step.
The title screen shows a green "Server and databases connected" light when the backend is reachable.

## 6. Troubleshooting
| Symptom | Fix |
|---|---|
| Title screen says "Server offline" | The backend is not running. Start it (`npm start` in `backend/`). |
| Title screen says "Server is running but a database is not ready" | MySQL is stopped or a password in `backend/.env` is wrong. Open http://127.0.0.1:3000/api/health: it names the failing database and the MySQL error code. |
| Health shows `ECONNREFUSED` | MySQL service not running, or wrong `DB_PORT`. |
| Health shows `ER_ACCESS_DENIED_ERROR` | Passwords in `.env` differ from those in script 00. |
| Port 3000 already used | Set `PORT=3001` in `.env` and run `flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:3001`. |
| "This project is not configured for the web" | Run `flutter create . --platforms=web` inside `flutter_app`. |
| Need a clean demo | Run `database/05_reset_demo.sql` as admin, then reload the browser. (The script turns off Workbench's "safe updates" for its own session; if you still see error 1175, turn off Safe Updates in Edit > Preferences > SQL Editor and reconnect.) |
| `npm test` shows failures | It should need nothing running. Send me the first `not ok` line. (`npm run test:e2e` is the one that needs the backend and MySQL.) |
| Another device must reach the API (not needed for the demo) | Set `API_HOST=0.0.0.0` in `.env`. This exposes the API to your network; do not do it on campus Wi-Fi. |

## 7. Before presenting
Restart from clean: start MySQL service, run 05 reset, `npm start`, `flutter run -d chrome`, play at least the opening missions, then reset again. Type the demo queries or paste them from `docs/DEMO_SCRIPT.md` in VS Code. Do not copy them from Word, Docs or slides: those convert quotes to curly quotes (`‘Imus’`), which MySQL cannot read. The game now stops them with a clear message and does not use up an attempt, but typing the queries is still the safest.
