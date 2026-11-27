# Offline Android + Windows release build, run on a Windows PC with Flutter,
# Android SDK and Visual Studio C++ desktop workload installed.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$flutter = Join-Path $root 'flutter_app'
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
Push-Location $flutter
try {
  flutter --version
  if ($LASTEXITCODE -ne 0) { throw 'Flutter SDK missing.' }
  flutter config --enable-windows-desktop
  flutter create . --platforms=android,windows --org com.querykabayan
  if ($LASTEXITCODE -ne 0) { throw 'Platform generation failed.' }
  python (Join-Path $root 'tools\configure_native_shells.py')
  if ($LASTEXITCODE -ne 0) { throw 'Native branding failed.' }
  flutter pub get
  if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed.' }
  flutter analyze --no-fatal-infos
  if ($LASTEXITCODE -ne 0) { throw 'Dart analyzer failed: release halted.' }
  flutter test
  if ($LASTEXITCODE -ne 0) { throw 'Flutter tests failed: release halted.' }
  flutter build apk --release
  if ($LASTEXITCODE -ne 0) { throw 'Android APK build failed.' }
  Copy-Item 'build\app\outputs\flutter-apk\app-release.apk' (Join-Path $dist 'Query_Kabayan_Android.apk') -Force
  flutter build windows --release
  if ($LASTEXITCODE -ne 0) { throw 'Windows build failed.' }
  $release = 'build\windows\x64\runner\Release'
  if (!(Test-Path $release)) { $release = 'build\windows\runner\Release' }
  if (!(Test-Path $release)) { throw 'Windows release output not found.' }
  $zip = Join-Path $dist 'Query_Kabayan_Windows.zip'
  if (Test-Path $zip) { Remove-Item $zip }
  Compress-Archive -Path "$release\*" -DestinationPath $zip
  Write-Host "RELEASES CREATED: $dist"
  Write-Host 'The Windows ZIP contains executable, DLLs and data; keep them together.'
} finally {
  Pop-Location
}
