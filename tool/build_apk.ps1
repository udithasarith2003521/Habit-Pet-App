# Installs the Android SDK packages Flutter needs (first run only) and builds
# release APKs. Usage:  & '.\tool\build_apk.ps1'
$ErrorActionPreference = 'Stop'

$env:JAVA_HOME = 'D:\dev\jdk-17'
$env:ANDROID_HOME = 'D:\dev\Android'
$env:PUB_CACHE = 'D:\dev\pub-cache'
$env:Path = "D:\dev\flutter\bin;D:\dev\jdk-17\bin;D:\dev\Android\platform-tools;$env:Path"

# Versions Flutter 3.50 expects (see FlutterExtension.kt in the Flutter SDK).
$packages = @('platform-tools', 'platforms/android-36', 'build-tools/36.0.0', 'ndk/28.2.13676358')
$missing = $packages | Where-Object { -not (Test-Path (Join-Path 'D:\dev\Android' $_)) }
if ($missing) {
    Write-Host "== Installing Android SDK packages: $missing ==" -ForegroundColor Cyan
    & 'D:\dev\Android\cmdline-tools\latest\bin\android.exe' sdk --sdk=D:\dev\Android install @missing
    if ($LASTEXITCODE -ne 0) { throw 'android sdk install failed' }
}

Set-Location (Split-Path $PSScriptRoot -Parent)
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }

Write-Host '== Building release APKs ==' -ForegroundColor Cyan
flutter build apk --release --split-per-abi
if ($LASTEXITCODE -ne 0) { throw 'flutter build failed' }

Get-ChildItem build\app\outputs\flutter-apk\*.apk |
    Select-Object Name, @{ n = 'MB'; e = { [math]::Round($_.Length / 1MB, 1) } } |
    Format-Table -AutoSize
Write-Host 'BUILD_DONE' -ForegroundColor Green
