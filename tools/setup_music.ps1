# Downloads what is needed to record the music again: FluidSynth and the MuseScore_General instruments (208 MB), checking
# both checksums. The game itself needs neither. Finished steps are skipped, so it is safe to run again.
param([string]$Destination = (Join-Path (Split-Path -Parent $PSScriptRoot) '.toolchain\music'))
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue' # Windows PowerShell downloads very slowly while drawing progress.
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$synthUrl = 'https://github.com/FluidSynth/fluidsynth/releases/download/v2.6.4/fluidsynth-v2.6.4-win10-x64-cpp11.zip'
$synthHash = 'c61d0a5df1228b67efed6d7265ca51075153f6d7edb5d38bbb5fc4b806282ac4'
$fontUrl = 'https://ftp.osuosl.org/pub/musescore/soundfont/MuseScore_General/MuseScore_General.sf2'
$fontHash = 'ee51d2c4b1525e70f19a45909c4fd7a2e26d91d115fa89dbf5a6bc413d8b9bf3'

$synthFolder = Join-Path $Destination 'fluidsynth'
$fontFolder = Join-Path $Destination 'soundfont'
New-Item -ItemType Directory -Force $synthFolder, $fontFolder | Out-Null

function Get-VerifiedFile([string]$Url, [string]$File, [string]$Hash) {
    if (-not (Test-Path $File)) {
        Write-Host "Downloading $(Split-Path -Leaf $File)"
        Invoke-WebRequest $Url -OutFile "$File.part" -UseBasicParsing
        Move-Item "$File.part" $File
    }
    if ((Get-FileHash $File -Algorithm SHA256).Hash -ne $Hash) {
        throw "$File does not match its checksum. Delete it and try again."
    }
}

if (-not (Get-ChildItem $synthFolder -Recurse -Filter 'fluidsynth.exe')) {
    $zip = Join-Path $Destination 'fluidsynth.zip'
    Get-VerifiedFile $synthUrl $zip $synthHash
    Expand-Archive $zip $synthFolder -Force
    Remove-Item $zip
}
Get-VerifiedFile $fontUrl (Join-Path $fontFolder 'MuseScore_General.sf2') $fontHash
Write-Host "Ready. Now: python tools/audio/compose_music.py"
