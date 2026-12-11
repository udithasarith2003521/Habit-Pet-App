# One-time Shorebird setup + first release APK.
# Run from a normal PowerShell window (Start menu -> PowerShell):
#   cd 'D:\AI_Proj\Mobile App'
#   powershell -ExecutionPolicy Bypass -File .\tool\shorebird_first_release.ps1
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$sb = Join-Path $PSScriptRoot 'shorebird.ps1'

function Invoke-Shorebird {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $sb @args
    if ($LASTEXITCODE -ne 0) { throw "shorebird $args failed" }
}

Write-Host '== 1/4 Sign in to Shorebird (a browser window will open) ==' -ForegroundColor Cyan
Invoke-Shorebird login

if (-not (Test-Path 'shorebird.yaml')) {
    Write-Host '== 2/4 Register the app with Shorebird ==' -ForegroundColor Cyan
    Invoke-Shorebird init --display-name 'Habit Pet'
} else {
    Write-Host '== 2/4 shorebird.yaml already exists, skipping init ==' -ForegroundColor Cyan
}

Write-Host '== 3/4 Let the app control when updates download ==' -ForegroundColor Cyan
$yaml = Get-Content 'shorebird.yaml' -Raw
if ($yaml -notmatch '(?m)^auto_update:') {
    Add-Content 'shorebird.yaml' "`nauto_update: false"
}
Get-Content 'shorebird.yaml'

Write-Host '== 4/4 Build the first release APK ==' -ForegroundColor Cyan
Invoke-Shorebird release android --artifact apk --flutter-version=3.50.2

Write-Host ''
Write-Host 'DONE. Install this APK on your phone:' -ForegroundColor Green
Get-ChildItem 'build\app\outputs\flutter-apk\app-release.apk' | Select-Object FullName, @{ n = 'MB'; e = { [math]::Round($_.Length / 1MB, 1) } }
