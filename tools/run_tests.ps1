# Runs every test file in tests/ (test_*.gd) in parallel, each in its own process.
. "$PSScriptRoot/_godot.ps1"
Assert-Godot
$logs = Join-Path $Build 'test-logs'
New-Item -ItemType Directory -Force $logs | Out-Null
& "$PSScriptRoot/check_project.ps1"
if ($LASTEXITCODE -ne 0) { exit 1 }

# Only Windows opens a window for each process.
$hidden = if ($env:OS -eq 'Windows_NT') { @{ WindowStyle = 'Hidden' } } else { @{} }
$files = Get-ChildItem (Join-Path $ProjectRoot 'tests') -Recurse -Filter 'test_*.gd'
$runs = foreach ($file in $files) {
    $log = Join-Path $logs "$($file.BaseName).log"
    $arguments = "--headless --fixed-fps 60 --path `"$ProjectRoot`" -s res://addons/gut/gut_cmdln.gd " +
        "-gtest=res://tests/$($file.Directory.Name)/$($file.Name) -gexit -gdisable_colors"
    $process = Start-Process $Godot $arguments -PassThru @hidden -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    $null = $process.Handle # Keeps the exit code available after the process ends.
    [pscustomobject]@{ Name = "$($file.Directory.Name)/$($file.BaseName)"; Process = $process; Log = $log }
}
$failed = $false
$total = 0
foreach ($run in $runs) {
    if (-not $run.Process.WaitForExit(180000)) { $run.Process.Kill(); Write-Host "$($run.Name): timed out"; $failed = $true; continue }
    $text = Get-Content $run.Log
    $passing = ($text | Select-String '^Passing Tests\s+(\d+)').Matches.Groups
    $scriptErrors = Get-Content $run.Log, "$($run.Log).err" | Select-String 'SCRIPT ERROR|Parse Error'
    $ok = $run.Process.ExitCode -eq 0 -and $passing -and -not $scriptErrors
    Write-Host ("{0}: {1}, {2} passing" -f $run.Name, $(if ($ok) { 'passed' } else { 'FAILED' }), $(if ($passing) { $passing[1].Value } else { 0 }))
    if ($passing) { $total += [int]$passing[1].Value }
    if (-not $ok) { $failed = $true; $text | Select-String '\[Failed\]|at line|^- test' ; $scriptErrors; Write-Host "Log: $($run.Log)" }
}
Write-Host "$total tests passing in $(@($files).Count) files"
if ($failed) { exit 1 }
