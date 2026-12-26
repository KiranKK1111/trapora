# Downloads Godot, its Android export templates and a JDK into .toolchain/, checking every checksum.
# Finished steps are skipped, so it is safe to run again. The Android SDK is separate: see docs/ANDROID_DESIGN.md.
param([string]$Destination = (Join-Path (Split-Path -Parent $PSScriptRoot) '.toolchain'))
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue' # Windows PowerShell downloads very slowly while drawing progress.
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$version = '4.8-stable'
$release = "https://github.com/godotengine/godot/releases/download/$version"
$editorZip = "Godot_v${version}_win64.exe.zip"
$templatesZip = "Godot_v${version}_export_templates.tpz"
$jdkUrl = 'https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.21.1%2B2/OpenJDK17U-jdk_x64_windows_hotspot_17.0.21.1_2.zip'
$jdkHash = 'eafba0944f777abdc74d5aad16049c9b5a1275b6ce99e2939ba9f7f3e6f08c87'

$downloads = Join-Path $Destination 'downloads'
$godotFolder = Join-Path $Destination 'godot'
$jdkFolder = Join-Path $godotFolder 'editor_data\java-sdk-17' # Where Godot looks by default.
$templateFolder = Join-Path $godotFolder 'editor_data\export_templates\4.8.stable'
$keystore = Join-Path $Destination 'debug.keystore'
New-Item -ItemType Directory -Force $downloads, $godotFolder, $templateFolder | Out-Null
foreach ($marker in (Join-Path $Destination '.gdignore'), (Join-Path $godotFolder '_sc_')) {
    if (-not (Test-Path $marker)) { New-Item -ItemType File $marker | Out-Null }
}

function Get-VerifiedFile([string]$Url, [string]$Name, [string]$Algorithm, [string]$Hash) {
    $file = Join-Path $downloads $Name
    if (-not (Test-Path $file)) {
        Write-Host "Downloading $Name"
        Invoke-WebRequest $Url -OutFile "$file.part" -UseBasicParsing
        Move-Item "$file.part" $file
    }
    if ((Get-FileHash $file -Algorithm $Algorithm).Hash -ne $Hash) {
        throw "$Name does not match its published checksum. Delete $file and try again."
    }
    return $file
}

function Expand-Entries([string]$Archive, [string]$Pattern, [string]$Target) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::OpenRead($Archive)
    try {
        foreach ($entry in $zip.Entries | Where-Object { $_.Name -and $_.FullName -match $Pattern }) {
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $Target $entry.Name), $true)
        }
    } finally { $zip.Dispose() }
}

$sums = Join-Path $downloads 'SHA512-SUMS.txt'
if (-not (Test-Path $sums)) { Invoke-WebRequest "$release/SHA512-SUMS.txt" -OutFile $sums -UseBasicParsing }
function Get-GodotHash([string]$Name) {
    $line = Get-Content $sums | Where-Object { $_ -match "\s\*?$([regex]::Escape($Name))$" }
    if (-not $line) { throw "No checksum published for $Name" }
    return ($line -split '\s+')[0]
}

if (-not (Test-Path (Join-Path $godotFolder "Godot_v${version}_win64_console.exe"))) {
    Expand-Entries (Get-VerifiedFile "$release/$editorZip" $editorZip SHA512 (Get-GodotHash $editorZip)) '\.exe$' $godotFolder
}
if (-not (Test-Path (Join-Path $templateFolder 'android_debug.apk'))) {
    Expand-Entries (Get-VerifiedFile "$release/$templatesZip" $templatesZip SHA512 (Get-GodotHash $templatesZip)) '^templates/(android|version)' $templateFolder
}
if (-not (Test-Path $jdkFolder)) {
    $unpacked = Join-Path $Destination 'jdk-unpacked'
    Expand-Archive (Get-VerifiedFile $jdkUrl 'jdk17.zip' SHA256 $jdkHash) $unpacked -Force
    Move-Item (Get-ChildItem $unpacked -Directory | Select-Object -First 1).FullName $jdkFolder
    Remove-Item $unpacked
}
if (-not (Test-Path $keystore)) {
    # Android's conventional debug identity. It protects nothing and must never sign a release.
    $arguments = '-genkeypair -keystore "{0}" -storepass android -keypass android -alias androiddebugkey -keyalg RSA -validity 10000 -dname "CN=Android Debug,O=Android,C=US"' -f $keystore
    $run = Start-Process (Join-Path $jdkFolder 'bin\keytool.exe') $arguments -Wait -PassThru -WindowStyle Hidden
    if ($run.ExitCode -ne 0) { throw 'keytool could not create the debug keystore' }
}
Write-Host "Toolchain ready in $Destination"
