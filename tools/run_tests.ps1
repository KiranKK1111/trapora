# Runs every test file in tests/ (test_*.gd) in its own process, as many at the same time as there are processors.
. "$PSScriptRoot/_godot.ps1"
Assert-Godot
$logs = Join-Path $Build 'test-logs'
New-Item -ItemType Directory -Force $logs | Out-Null
& "$PSScriptRoot/check_project.ps1"
if ($LASTEXITCODE -ne 0) { exit 1 }

# Only Windows opens a window for each process.
$hidden = if ($env:OS -eq 'Windows_NT') { @{ WindowStyle = 'Hidden' } } else { @{} }
# The long ones first, so that nobody waits for them at the end.
$files = @(Get-ChildItem (Join-Path $ProjectRoot 'tests') -Recurse -Filter 'test_*.gd' |
    Sort-Object { if ($_.Directory.Name -eq 'procedural') { 0 } else { 1 } }, Name)
# More at the same time than there are processors would only make all of them slower.
# On a computer that is short of memory, set TRAPORA_TEST_PLACES to run fewer test files at the same time.
$places = if ($env:TRAPORA_TEST_PLACES) { [Math]::Max([int]$env:TRAPORA_TEST_PLACES, 1) } else { [Math]::Max([Environment]::ProcessorCount, 2) }
$limit = [TimeSpan]::FromSeconds(300)
$failed = $false
$total = 0

function Start-TestFile($file) {
    $log = Join-Path $logs "$($file.BaseName).log"
    $arguments = "--headless --fixed-fps 60 --path `"$ProjectRoot`" -s res://addons/gut/gut_cmdln.gd " +
        "-gtest=res://tests/$($file.Directory.Name)/$($file.Name) -gexit -gdisable_colors"
    $process = Start-Process $Godot $arguments -PassThru @hidden -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    $null = $process.Handle # Keeps the exit code available after the process ends.
    [pscustomobject]@{ Name = "$($file.Directory.Name)/$($file.BaseName)"; Process = $process; Log = $log; Clock = [Diagnostics.Stopwatch]::StartNew() }
}

function Complete-TestFile($run) {
    $seconds = [int]$run.Clock.Elapsed.TotalSeconds
    if (-not $run.Process.HasExited) {
        $run.Process.Kill()
        Write-Host "$($run.Name): timed out after $seconds s"
        $script:failed = $true
        return
    }
    $text = Get-Content $run.Log
    $passing = ($text | Select-String '^Passing Tests\s+(\d+)').Matches.Groups
    $scriptErrors = Get-Content $run.Log, "$($run.Log).err" | Select-String 'SCRIPT ERROR|Parse Error'
    $ok = $run.Process.ExitCode -eq 0 -and $passing -and -not $scriptErrors
    $count = if ($passing) { [int]$passing[1].Value } else { 0 }
    $script:total += $count
    Write-Host ("{0}: {1}, {2} passing, {3} s" -f $run.Name, $(if ($ok) { 'passed' } else { 'FAILED' }), $count, $seconds)
    if (-not $ok) { $script:failed = $true; $text | Select-String '\[Failed\]|at line|^- test' ; $scriptErrors; Write-Host "Log: $($run.Log)" }
}

$waiting = [Collections.Generic.Queue[object]]::new([object[]]$files)
$running = @()
while ($waiting.Count -gt 0 -or $running.Count -gt 0) {
    while ($waiting.Count -gt 0 -and $running.Count -lt $places) { $running += Start-TestFile $waiting.Dequeue() }
    Start-Sleep -Milliseconds 200
    $ended = @($running | Where-Object { $_.Process.HasExited -or $_.Clock.Elapsed -gt $limit })
    foreach ($run in $ended) { Complete-TestFile $run }
    $running = @($running | Where-Object { $ended -notcontains $_ })
}
Write-Host "$total tests passing in $($files.Count) files"
if ($failed) { exit 1 }
