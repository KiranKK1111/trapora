# Installs the Android SDK packages needed for debug builds into .toolchain/.
# Google's licence terms apply: https://developer.android.com/studio/terms. The installer may ask you to accept them. Run tools/setup_toolchain.ps1 first.
. "$PSScriptRoot\_godot.ps1"
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$name = 'commandlinetools-win-17093898_latest.zip'
$hash = '967ec3b35648fec8bb5720e2745b04073767a1ce' # SHA-1, as published in Google's repository manifest.
$packages = 'platform-tools', 'build-tools/36.1.0', 'platforms/android-36'

$editorData = Join-Path $Toolchain 'godot\editor_data'
$sdk = Join-Path $editorData 'android-sdk' # Where Godot looks by default.
$env:JAVA_HOME = Join-Path $editorData 'java-sdk-17'
if (-not (Test-Path $env:JAVA_HOME)) { throw 'JDK not found. Run tools/setup_toolchain.ps1 first.' }

$manager = Join-Path $sdk 'cmdline-tools\latest\bin\android.exe'
if (-not (Test-Path $manager)) {
    $zip = Join-Path $Toolchain "downloads\$name"
    if (-not (Test-Path $zip)) {
        Write-Host "Downloading $name"
        Invoke-WebRequest "https://dl.google.com/android/repository/$name" -OutFile "$zip.part" -UseBasicParsing
        Move-Item "$zip.part" $zip
    }
    if ((Get-FileHash $zip -Algorithm SHA1).Hash -ne $hash) { throw "$name does not match its published checksum" }
    $unpacked = Join-Path $Toolchain 'cmdline-tools-unpacked'
    Expand-Archive $zip $unpacked -Force
    New-Item -ItemType Directory -Force (Join-Path $sdk 'cmdline-tools') | Out-Null
    Move-Item (Join-Path $unpacked 'cmdline-tools') (Join-Path $sdk 'cmdline-tools\latest')
    Remove-Item $unpacked
}
& $manager --sdk=$sdk sdk install $packages
foreach ($package in $packages) {
    if (-not (Test-Path (Join-Path $sdk "$package\package.xml"))) { throw "$package was not installed" }
}
Write-Host "Android SDK ready in $sdk"
