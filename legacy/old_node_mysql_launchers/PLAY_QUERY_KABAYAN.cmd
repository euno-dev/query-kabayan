@echo off
setlocal EnableExtensions
cd /d "%~dp0"
echo.
echo === Query, Kabayan! : launch ===
where node >nul 2>&1 || (echo ERROR: Node.js not available.& pause& exit /b 1)
where flutter >nul 2>&1 || (echo ERROR: Flutter not available.& pause& exit /b 1)
if not exist "backend\.env" (
  echo ERROR: backend\.env not found. Restore your private local credentials.
  pause
  exit /b 1
)
if not exist "backend\node_modules\express" (
  echo ERROR: Backend packages missing. Double-click PREPARE_ONCE.cmd first.
  pause
  exit /b 1
)
if not exist "flutter_app\.dart_tool\package_config.json" (
  echo ERROR: Flutter packages missing. Double-click PREPARE_ONCE.cmd first.
  pause
  exit /b 1
)
echo Make sure MySQL Server is running. The database is not installed by this launcher.
echo Opening two windows: Express backend and Flutter Chrome app.
start "Query Kabayan - Backend" cmd /k "cd /d ""%~dp0backend"" && node server.js"
timeout /t 3 /nobreak >nul
start "Query Kabayan - Flutter" cmd /k "cd /d ""%~dp0flutter_app"" && flutter run -d chrome"
echo To stop: press Ctrl+C in BOTH terminal windows. MySQL service can stay running.
exit /b 0
