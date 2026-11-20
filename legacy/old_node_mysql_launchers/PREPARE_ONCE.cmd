@echo off
setlocal EnableExtensions
cd /d "%~dp0"
echo.
echo === Query, Kabayan! : one-time package setup ===
where node >nul 2>&1 || (echo ERROR: Node.js is not installed or not on PATH.& pause& exit /b 1)
where flutter >nul 2>&1 || (echo ERROR: Flutter is not installed or not on PATH.& pause& exit /b 1)
if not exist "backend\.env" (
  echo NOTE: Your private backend\.env is missing. Copy .env.example to .env and enter your local MySQL credentials.
  echo       Never share the .env file.
)
pushd backend
call npm.cmd ci
if errorlevel 1 (echo ERROR: npm setup failed.& popd& pause& exit /b 1)
popd
pushd flutter_app
if not exist "web\index.html" (
  call flutter create . --platforms=web
  if errorlevel 1 (echo ERROR: Flutter web platform generation failed.& popd& pause& exit /b 1)
)
call flutter pub get
if errorlevel 1 (echo ERROR: Flutter dependency setup failed.& popd& pause& exit /b 1)
popd
echo.
echo Setup finished. MySQL still needs to be installed and your two databases configured.
echo Next time, double-click PLAY_QUERY_KABAYAN.cmd -- npm ci is NOT needed again.
pause
