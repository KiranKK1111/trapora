# Imports the project, then loads every script, scene and resource. Any error fails.
. "$PSScriptRoot/_godot.ps1"
Assert-Godot
$ErrorActionPreference = 'Continue'
$output = & $Godot --headless --path $ProjectRoot --import 2>&1 | ForEach-Object { "$_" }
$importExit = $LASTEXITCODE
$output += & $Godot --headless --path $ProjectRoot --script res://tools/check_scripts.gd 2>&1 | ForEach-Object { "$_" }
$checkExit = $LASTEXITCODE
$problems = $output | Select-String -CaseSensitive -Pattern 'ERROR|WARNING|FAILED'
$problems | ForEach-Object { Write-Host $_ }
$output | Select-String -Pattern '^Checked' | ForEach-Object { Write-Host $_ }
if ($importExit -ne 0 -or $checkExit -ne 0 -or $problems) { Write-Host 'Project check failed'; exit 1 }
Write-Host 'Project check passed'
