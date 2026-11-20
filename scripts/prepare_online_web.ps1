# Build the public browser game, then bundle it with the existing Express backend.
# No MySQL passwords are copied. Run from any directory with PowerShell on Windows.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$flutterDir = Join-Path $root 'flutter_app'
$backendDir = Join-Path $root 'backend'
$webOutput = Join-Path $flutterDir 'build/web'
$backendWeb = Join-Path $backendDir 'public'

Push-Location $flutterDir
try {
    if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
        throw 'Flutter is not installed or is missing from PATH.'
    }
    if (-not (Test-Path (Join-Path $flutterDir 'web/index.html'))) {
        flutter create . --platforms=web
        if ($LASTEXITCODE -ne 0) { throw 'Flutter platform generation failed.' }
    }
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed.' }
    flutter analyze
    if ($LASTEXITCODE -ne 0) { throw 'Flutter analysis failed. Fix its errors before deploying.' }
    flutter test
    if ($LASTEXITCODE -ne 0) { throw 'Flutter tests failed. Fix tests before deploying.' }
    # Empty API_BASE_URL uses the same HTTPS origin as the loaded website.
    flutter build web --release --dart-define=PUBLIC_MODE=true
    if ($LASTEXITCODE -ne 0) { throw 'Flutter web release build failed.' }
} finally {
    Pop-Location
}
if (-not (Test-Path (Join-Path $webOutput 'index.html'))) {
    throw 'Flutter build/web/index.html was not produced.'
}
if (Test-Path $backendWeb) { Remove-Item $backendWeb -Recurse -Force }
New-Item -Path $backendWeb -ItemType Directory | Out-Null
Copy-Item -Path (Join-Path $webOutput '*') -Destination $backendWeb -Recurse -Force
Write-Host 'Browser release copied to backend/public.' -ForegroundColor Green
Write-Host 'Next: initialize hosted MySQL, configure private variables, then deploy backend/.'
