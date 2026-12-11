# Runs the Shorebird CLI with this project's Android/Java/pub settings.
# Usage (from a normal PowerShell window, not Claude's Terminal panel):
#   .\tool\shorebird.ps1 <args>        e.g.  .\tool\shorebird.ps1 patch android
#
# Why not Claude's Terminal panel: it sets safe.bareRepository=explicit for
# git, which blocks Shorebird's internal bare clone of the Flutter versions.
$env:JAVA_HOME = 'D:\dev\jdk-17'
$env:ANDROID_HOME = 'D:\dev\Android'
$env:PUB_CACHE = 'D:\dev\pub-cache'

& "$HOME\.shorebird\bin\shorebird.bat" @args
exit $LASTEXITCODE
