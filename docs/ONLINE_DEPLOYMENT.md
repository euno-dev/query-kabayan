# Query, Kabayan! — Online web release (no Play Store)

**Status:** The repository now contains online guest sessions and a same-origin web
hosting arrangement. **It is not deployed merely by extracting this ZIP.** The
backend still needs a live hosted MySQL instance, a build of Flutter web, and a
hosting account. The local guest demo continues to work without `PUBLIC_MODE`.

## What changes for players

- Each new browser/device gets a randomly generated, 256-bit guest token.
- The server stores only its SHA-256 hash; the browser stores the token using
  `shared_preferences`. All player-specific API routes validate the token and
  check that the requested player ID belongs to that session.
- Tokens expire after **180 days**. Clearing site storage, changing browsers,
  or reaching expiry loses access to that guest's progress. There is currently
  **no account, login, or save recovery**. Do not promise cross-device sync.
- SQL still runs against the restricted practice-user MySQL account on the
  backend. No database credentials or reference answers are sent to Flutter.
- Deployment mode includes a small, in-memory guest-creation (12/hour/IP)
  and SQL submission (60/minute/session) rate limiter. This is suitable for
  controlled pilot testing, not proof of public internet hardening or scale.

## Recommended simple hosting: one Railway Node service + one Railway MySQL service

Official references:
- https://railway.com/guides/express
- https://docs.railway.com/databases/mysql
- https://docs.railway.com/variables
- https://docs.flutter.dev/deployment/web

Railway provisions service HTTPS domains; a single Express process hosts both
`/api/*` and Flutter static files under the **same HTTPS origin**. This avoids
separate frontend hosting and CORS mistakes. Railway pricing and available
quotas can change; inspect the dashboard before enabling paid services.

### Step A — Test the current game locally first

Follow `docs/SETUP_WINDOWS.md`. Verify Node, Flutter, both MySQL schemas, and
`/api/health`. Keep your working `.env` local. Back up `sql_game_app` if it
contains progress you want to retain.

### Step B — Prepare the browser release on Windows

From the extracted project root, in **PowerShell**:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\prepare_online_web.ps1
```

This runs `flutter pub get`, `flutter analyze`, `flutter test` and builds:

```powershell
flutter build web --release --dart-define=PUBLIC_MODE=true
```

It copies `flutter_app/build/web` to `backend/public`. All pages/assets are
served by the same Node app, so **do not add an API URL** to the web build.
The public build automatically uses the website's HTTPS origin.

### Step C — Create a hosted MySQL database and initialize it

1. Create a Railway project and add its MySQL database service. Keep its
   database connection **private** for the deployed Node service.
2. To seed it, connect as the database administrator using `railway connect`
   with SSH tunneling or a temporary TCP proxy. If you enabled public TCP
   access for setup, disable it after seeding. Do not paste database secrets
   into chat or commit them to source control.
3. Copy `database/09_cloud_users.template.sql` to
   `database/09_cloud_users.local.sql` and replace both `CHANGE_ME` strings
   with different, strong passwords. Run the local copy as administrator.
4. For a **fresh** cloud database, run these in order as administrator:
   `database/01_app_schema.sql`, `database/02_practice_schema.sql`,
   `database/03_seed_app.sql`, `database/04_seed_practice.sql`.
5. For a previously populated database, **do not run scripts 01–04**.
   Instead run `database/08_online_guest_sessions.sql`, which creates only
   the new table without erasing game progress.
6. Check that both databases contain the 20 missions and practice records.
   Avoid using the administrative DB account in the Node app.

### Step D — Deploy to Railway

1. Put the **prepared source folder**, including `backend/public`, in a
   private GitHub repository. Ensure `backend/.env`, any `.local.sql`, and
   `node_modules` are not committed. Repository access is controlled by you.
2. Create a Railway service from that repository and set the **root
   directory** to `backend`. Railway's Node detection should install the
   packages and run the existing `npm start` script. Set the start command
   explicitly if the platform does not detect it.
3. In Railway's backend **Variables** panel (not GitHub), enter:

```dotenv
PUBLIC_MODE=true
NODE_ENV=production
WEB_DIST_DIR=./public
APP_DB_NAME=sql_game_app
PRACTICE_DB_NAME=sql_game_practice
DB_HOST=<MySQL private hostname provided by Railway>
DB_PORT=3306
APP_DB_USER=sql_game_api
APP_DB_PASSWORD=<value chosen in your local cloud grants script>
PRACTICE_DB_USER=sql_game_practice_ro
PRACTICE_DB_PASSWORD=<different value chosen in your local cloud grants script>
```

Do not set `PORT`; Railway provides it. `PUBLIC_MODE=true` makes the server
bind on `0.0.0.0`. The website and `/api/*` live on the same domain, so
`CORS_ORIGINS` is optional. Only set `CORS_ORIGINS` if using a separate
frontend domain; give exact HTTPS origins, separated by commas.
4. Deploy and generate the public HTTPS domain in Railway. Visit:
   `https://YOUR-DOMAIN/api/health` (must show both databases as `ok`), then
   open `https://YOUR-DOMAIN/` to play. These URLs are examples, not live
   addresses.

### Step E — Verify before sharing the link

1. Play in a normal browser; choose Gabo. Finish a mission and reload: it
   should preserve progress.
2. Open an incognito window; choose Jodi. It should start with *new* progress.
3. Confirm that a no-token request to `/api/progress/1` returns **401** and
   a logged-in browser can't fetch another user's progress (403).
4. Test two devices and concurrent SQL submissions while watching server
   logs and resource use. Enable backups for the hosted MySQL instance.
5. Share the link only after a successful run of the full 20-mission campaign.

## Limitations and release gates

This is a **deployment-ready integration candidate**, not a public security
certification or a completed live deployment. Do not publicize it widely until
we have validated a real hosted build, MySQL grants, multi-browser player
isolation, HTTPS, backups, API abuse controls, error handling and query load.
For more users, upgrade in-memory rate limiting to a shared store, add proper
account recovery, and consider stricter query resource limits. Never put your
hosted DB root password in frontend code or in `backend/public`.

## Local demo still works

Start `npm start` in `backend` using your local `.env` and run Flutter **without**
`--dart-define=PUBLIC_MODE=true`. It remains at `127.0.0.1:3000` with guest ID 1
for the original classroom workflow. To test public mode locally, create the
`player_sessions` table first, run the server with `PUBLIC_MODE=true` and
`API_HOST=127.0.0.1` in its environment, then:

```powershell
flutter run -d chrome --dart-define=PUBLIC_MODE=true --dart-define=API_BASE_URL=http://127.0.0.1:3000
```

The online guest mode is intentionally not used by the older end-to-end
scripts, which still rely on local guest ID 1.
