# Shared by the other tools: finds Godot and runs it.
$ErrorActionPreference = 'Stop'
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$Toolchain = Join-Path $ProjectRoot '.toolchain'
$GodotVersion = '4.8-stable'
$Godot = if ($env:GODOT) { $env:GODOT } else { Join-Path $Toolchain "godot/Godot_v${GodotVersion}_win64_console.exe" }

# Output folder. The marker file stops Godot from importing what is written there.
$Build = Join-Path $ProjectRoot 'build'
New-Item -ItemType Directory -Force $Build | Out-Null
if (-not (Test-Path (Join-Path $Build '.gdignore'))) { New-Item -ItemType File (Join-Path $Build '.gdignore') | Out-Null }

function Assert-Godot {
    if (-not (Test-Path $Godot)) { throw "Godot not found at $Godot. Run tools/setup_toolchain.ps1 or set GODOT." }
}
