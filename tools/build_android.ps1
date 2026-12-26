# Checks the project and builds the debug APK. Needs the Android SDK: see docs/ANDROID_DESIGN.md.
# -Emulator builds for the x86-64 emulator instead of phones.
param([switch]$Emulator)
. "$PSScriptRoot/_godot.ps1"
Assert-Godot
& "$PSScriptRoot/run_tests.ps1"
if ($LASTEXITCODE -ne 0) { exit 1 }
$env:GODOT_ANDROID_KEYSTORE_DEBUG_PATH = Join-Path $Toolchain 'debug.keystore'
$env:GODOT_ANDROID_KEYSTORE_DEBUG_USER = 'androiddebugkey'
$env:GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD = 'android'
$preset, $file = if ($Emulator) { 'Android Emulator', 'trapora-emulator.apk' } else { 'Android Debug', 'trapora-debug.apk' }
$apk = Join-Path $Build $file
if (Test-Path $apk) { Remove-Item $apk }
$ErrorActionPreference = 'Continue'
& $Godot --headless --path $ProjectRoot --export-debug $preset $apk 2>&1 | ForEach-Object { "$_" } | Select-String 'ERROR|configur|Unable|Invalid|SDK|keystore'
if (-not (Test-Path $apk)) { Write-Host 'No APK was produced'; exit 1 }
Write-Host ("Built {0} ({1:N1} MB)" -f $apk, ((Get-Item $apk).Length / 1MB))
