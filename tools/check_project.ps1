# Imports the project, then loads every script, shader, scene and resource. Any error fails.
. "$PSScriptRoot/_godot.ps1"
Assert-Godot
$ErrorActionPreference = 'Continue'
$output = & $Godot --headless --path $ProjectRoot --import 2>&1 | ForEach-Object { "$_" }
$importExit = $LASTEXITCODE
# The files are shared out, because loading them all takes a while.
$parts = 4
$jobs = 0..($parts - 1) | ForEach-Object {
    Start-Job -ArgumentList $Godot, $ProjectRoot, $_, $parts {
        param($Godot, $ProjectRoot, $Part, $Parts)
        & $Godot --headless --path $ProjectRoot --script res://tools/check_scripts.gd -- $Part $Parts 2>&1 | ForEach-Object { "$_" }
        "EXIT $LASTEXITCODE"
    }
}
$checked = $jobs | Wait-Job | Receive-Job
$jobs | Remove-Job
$checkExit = $parts - @($checked | Where-Object { $_ -eq 'EXIT 0' }).Count
$output += $checked
$problems = $output | Select-String -CaseSensitive -Pattern 'ERROR|WARNING|FAILED'
$problems | ForEach-Object { Write-Host $_ }
$output | Select-String -Pattern '^Checked' | ForEach-Object { Write-Host $_ }
if ($importExit -ne 0 -or $checkExit -ne 0 -or $problems) { Write-Host 'Project check failed'; exit 1 }
Write-Host 'Project check passed'
