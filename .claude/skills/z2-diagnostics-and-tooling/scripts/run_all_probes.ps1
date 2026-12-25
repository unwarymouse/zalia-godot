# run_all_probes.ps1 -- run the z2-gm-port probe suite sequentially and summarize.
#
# Part of the z2-diagnostics-and-tooling skill. PowerShell 5 and 7 compatible.
# READ-ONLY with respect to the repo: it only reads the project and spawns/kills
# Godot processes. All logs go to a temp directory (default: $env:TEMP\z2_probe_logs).
#
# Why this is not just "run six commands":
#   * probe_player prints its verdict line (PROBE_PLAYER_OK) and then NEVER exits
#     (its quit() call is unreachable -- observed 2026-07-05). Exit codes alone
#     cannot judge the suite; this script watches the output for each probe's
#     verdict line and kills the process once the verdict is in.
#   * Headless Godot processes wedge (repo CLAUDE.md hard rule: kill strays after
#     batches). This script kills stray Godot* processes before each probe, after
#     each probe, and on the way out.
#   * Each run spawns TWO processes: Godot_v4.7-stable_win64_console.exe (wrapper)
#     + Godot_v4.7-stable_win64.exe (engine). The 'Godot*' kill pattern catches both.
#
# Usage:
#   powershell -File run_all_probes.ps1                          # full suite
#   powershell -File run_all_probes.ps1 -Probes probe_services,probe_load_all
#   powershell -File run_all_probes.ps1 -EnemyAiTimeoutSec 600   # slow machine
#
# Exit code: 0 if every probe verdict is OK, 1 otherwise.

param(
    # Canonical binary per repo CLAUDE.md.
    [string]$GodotExe = 'Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe',

    # Repo root. Default: resolved from this script's location
    # (<repo>\.claude\skills\z2-diagnostics-and-tooling\scripts\ -> 4 levels up).
    [string]$RepoRoot = '',

    # Per-probe timeout for the five fast probes (measured 0.4-3 s each on
    # 2026-07-05; the default leaves lots of slack for cold caches).
    [int]$TimeoutSec = 180,

    # probe_enemy_ai ran 1.1 s on a clean machine (2026-07-05) but has taken
    # >2 min under wedged-process contention -- give it its own generous
    # budget anyway.
    [int]$EnemyAiTimeoutSec = 480,

    # After a verdict line appears, how long to wait for a clean self-exit
    # before declaring the process wedged and killing it (probe_player always
    # takes this path).
    [int]$GraceSec = 6,

    # Where per-probe stdout/stderr logs are written. NEVER inside the repo.
    [string]$LogDir = (Join-Path $env:TEMP 'z2_probe_logs'),

    # Which probes to run, in order. Default = the canonical six.
    [string[]]$Probes = @('probe_services', 'probe_player', 'probe_enemy_ai',
                          'probe_palace', 'probe_overworld', 'probe_load_all', 'probe_ui')
)

$ErrorActionPreference = 'Stop'

# When invoked as `powershell -File ... -Probes a,b` the comma list arrives as
# ONE string (only in-session calls bind real arrays) -- split it ourselves.
$Probes = @($Probes | ForEach-Object { $_ -split '[,;]' } |
    ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })

# ---------------------------------------------------------------- resolve paths
if ([string]::IsNullOrEmpty($RepoRoot)) {
    $up4 = Join-Path $PSScriptRoot '..\..\..\..'
    try { $RepoRoot = (Resolve-Path $up4).Path } catch { $RepoRoot = 'Q:\claude_code\z2-gm-port' }
}
if (-not (Test-Path (Join-Path $RepoRoot 'godot\project.godot'))) {
    Write-Host "ERROR: '$RepoRoot' does not look like the z2-gm-port repo (no godot\project.godot)."
    exit 1
}
if (-not (Test-Path $GodotExe)) {
    Write-Host "ERROR: Godot binary not found: $GodotExe"
    exit 1
}
if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir -Force | Out-Null }

# Verdict lines each probe prints (read from the probe sources, 2026-07-05).
# The '  FAIL ' check lines and the *_FAILED/CHECKS FAILED verdicts go to stderr
# (printerr); OK lines go to stdout -- so both streams are scanned.
$VERDICTS = @{
    'probe_services'  = @{ ok = '^PROBE_SERVICES_OK';          fail = 'PROBE_SERVICES_FAILED' }
    'probe_player'    = @{ ok = '^PROBE_PLAYER_OK';            fail = 'PROBE_PLAYER_FAILED' }
    'probe_enemy_ai'  = @{ ok = 'ALL ENEMY-AI CHECKS PASSED';  fail = 'CHECKS FAILED' }
    'probe_palace'    = @{ ok = 'ALL PALACE CHECKS PASSED';    fail = 'PALACE CHECKS FAILED' }
    'probe_overworld' = @{ ok = 'ALL OVERWORLD CHECKS PASSED'; fail = 'CHECKS FAILED' }
    'probe_load_all'  = @{ ok = '^PROBE_OK';                   fail = '^FAIL' }
    'probe_ui'        = @{ ok = '^PROBE_UI_OK';                fail = 'PROBE_UI_FAILED' }
}

# ------------------------------------------------------------------- helpers
function Get-GodotProcs {
    # -ErrorAction handles the race where a process exits mid-enumeration.
    @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like 'Godot*' })
}

function Stop-StrayGodot([string]$label) {
    $procs = Get-GodotProcs
    if ($procs.Count -eq 0) { return }
    $ids = ($procs | ForEach-Object { $_.Id }) -join ', '
    Write-Host ("  [cleanup/{0}] killing {1} Godot process(es): {2}" -f $label, $procs.Count, $ids)
    $procs | Stop-Process -Force -Confirm:$false -ErrorAction SilentlyContinue
    # Teardown is asynchronous: freshly killed processes still show up in
    # Get-Process for a moment. Wait until they are really gone (max 5 s).
    $deadline = (Get-Date).AddSeconds(5)
    while ((Get-Date) -lt $deadline) {
        if ((Get-GodotProcs).Count -eq 0) { break }
        Start-Sleep -Milliseconds 250
    }
}

# -CaseSensitive matters: probe_load_all prints "failed loads: 0 []" on every
# clean pass, which a case-insensitive '^FAIL' would misread as a failure.
function Test-Pattern([string[]]$files, [string]$pattern) {
    foreach ($f in $files) {
        if ((Test-Path $f) -and (Select-String -Path $f -Pattern $pattern -CaseSensitive -Quiet)) { return $true }
    }
    return $false
}

function Count-Pattern([string[]]$files, [string]$pattern) {
    $n = 0
    foreach ($f in $files) {
        if (Test-Path $f) { $n += @(Select-String -Path $f -Pattern $pattern -CaseSensitive).Count }
    }
    return $n
}

# ------------------------------------------------------------------ main loop
Write-Host "=== z2 probe suite ==="
Write-Host "binary : $GodotExe"
Write-Host "repo   : $RepoRoot"
Write-Host "logs   : $LogDir"
Write-Host ""

$results = @()
try {
    foreach ($probe in $Probes) {
        if (-not $VERDICTS.ContainsKey($probe)) {
            Write-Host "SKIP unknown probe '$probe' (known: $($VERDICTS.Keys -join ', '))"
            $results += [pscustomobject]@{ Probe = $probe; Result = 'FAIL'; Seconds = 0; Checks = '-'; Note = 'unknown probe name' }
            continue
        }
        $scriptRel = "tests/$probe.gd"
        if (-not (Test-Path (Join-Path $RepoRoot ("godot\tests\$probe.gd")))) {
            $results += [pscustomobject]@{ Probe = $probe; Result = 'FAIL'; Seconds = 0; Checks = '-'; Note = 'probe file missing' }
            continue
        }

        Stop-StrayGodot 'pre'
        $outFile = Join-Path $LogDir "$probe.out.txt"
        $errFile = Join-Path $LogDir "$probe.err.txt"
        Remove-Item $outFile, $errFile -Force -ErrorAction SilentlyContinue

        $budget = $TimeoutSec
        if ($probe -eq 'probe_enemy_ai') { $budget = $EnemyAiTimeoutSec }
        Write-Host ("--- {0} (timeout {1}s)" -f $probe, $budget)

        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $p = Start-Process -FilePath $GodotExe `
            -ArgumentList @('--headless', '--path', 'godot', '-s', $scriptRel) `
            -WorkingDirectory $RepoRoot `
            -RedirectStandardOutput $outFile -RedirectStandardError $errFile `
            -NoNewWindow -PassThru
        $null = $p.Handle   # PS5 quirk: cache the handle or ExitCode reads back null

        $verdictAt = -1.0
        while ($sw.Elapsed.TotalSeconds -lt $budget) {
            if ($p.HasExited) { break }
            if ($verdictAt -lt 0) {
                $ok = Test-Pattern @($outFile, $errFile) $VERDICTS[$probe].ok
                $bad = Test-Pattern @($outFile, $errFile) $VERDICTS[$probe].fail
                if ($ok -or $bad) { $verdictAt = $sw.Elapsed.TotalSeconds }
            }
            elseif ($sw.Elapsed.TotalSeconds -gt ($verdictAt + $GraceSec)) {
                break   # verdict printed but no exit: wedged (probe_player does this)
            }
            Start-Sleep -Milliseconds 250
        }
        $sw.Stop()

        $exited = $p.HasExited
        $exitCode = $null
        if ($exited) { $exitCode = $p.ExitCode }
        else {
            Stop-Process -Id $p.Id -Force -Confirm:$false -ErrorAction SilentlyContinue
        }
        Stop-StrayGodot 'post'

        # Judge from the captured output (authoritative), exit code second.
        $sawOk = Test-Pattern @($outFile, $errFile) $VERDICTS[$probe].ok
        $sawFail = Test-Pattern @($outFile, $errFile) $VERDICTS[$probe].fail
        $okChecks = Count-Pattern @($outFile, $errFile) '^  OK '
        $failChecks = Count-Pattern @($outFile, $errFile) '^  FAIL '

        $result = 'TIMEOUT'
        $note = ("killed at timeout after {0}s" -f $budget)
        if ($sawFail) {
            $result = 'FAIL'
            if ($exited) { $note = "exit $exitCode" } else { $note = 'verdict printed; process killed' }
        }
        elseif ($sawOk) {
            $result = 'OK'
            if ($exited) { $note = "exit $exitCode" } else { $note = 'no self-exit (wedged); killed' }
        }
        elseif ($exited) {
            $result = 'FAIL'
            $note = "exit $exitCode, no verdict line (crash/parse error? read $outFile / $errFile)"
        }

        $secs = [math]::Round($sw.Elapsed.TotalSeconds, 1)
        Write-Host ("    {0}  {1}s  checks {2}/{3}  ({4})" -f $result, $secs, $okChecks, $failChecks, $note)
        $results += [pscustomobject]@{
            Probe = $probe; Result = $result; Seconds = $secs
            Checks = "$okChecks/$failChecks"; Note = $note
        }
    }
}
finally {
    Stop-StrayGodot 'final'
}

# -------------------------------------------------------------------- summary
Write-Host ""
Write-Host "=== summary ==="
Write-Host ("{0,-18} {1,-8} {2,9} {3,10}  {4}" -f 'probe', 'result', 'seconds', 'checks', 'note')
foreach ($r in $results) {
    Write-Host ("{0,-18} {1,-8} {2,9} {3,10}  {4}" -f $r.Probe, $r.Result, $r.Seconds, $r.Checks, $r.Note)
}
$badCount = @($results | Where-Object { $_.Result -ne 'OK' }).Count
Write-Host ""
if ($badCount -gt 0) {
    Write-Host "SUITE: $badCount probe(s) not OK. Logs: $LogDir"
    exit 1
}
Write-Host "SUITE: all $(@($results).Count) probes OK. Logs: $LogDir"
exit 0
