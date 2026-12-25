# run_tests.ps1 [-Root <worktree>] [-Only <group or test name>[,..]] [-Jobs n]
# Runs the sweep tests (one Godot each, at most 6 at a time) against <Root>/godot and prints a table.
# A test counts only if it reached its SWEEP_TESTS line and its log holds no script error. ERROR = neither.
param([string]$Root = "$PSScriptRoot/../../../..", [string[]]$Only = @(), [ValidateRange(1, 6)][int]$Jobs = 6,
  [string]$Out = "$([IO.Path]::GetTempPath())zalia_sweep/pass1")
$Root = (Resolve-Path $Root).Path -replace '\\', '/'
$Only = @($Only | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$tests = Get-ChildItem $PSScriptRoot -Filter *.gd | Where-Object { $_.Name -ne 'base.gd' }
if ($Only) { $tests = $tests | Where-Object { $b = $_.BaseName; $Only | Where-Object { $b -eq $_ -or $b -like "$($_.ToLower())_*" } } }
$run = "$PSScriptRoot/../godot.ps1"
$res = $tests | ForEach-Object -ThrottleLimit $Jobs -Parallel {
  $r = & $using:run -Name $_.BaseName -Root $using:Root -Out $using:Out -Timeout 300 -Quiet -Cmd "-s `"$($_.FullName -replace '\\','/')`""
  $log = Join-Path $using:Out "$($_.BaseName).log"
  $txt = Get-Content $log
  $end = $txt | Where-Object { $_ -match '^SWEEP_TESTS .* pass=(\d+) fail=(\d+)' } | Select-Object -Last 1
  $pass = 0; $fail = 0
  if ($end) { $null = $end -match 'pass=(\d+) fail=(\d+)'; $pass = [int]$Matches[1]; $fail = [int]$Matches[2] }
  $ids = ($txt | Where-Object { $_ -match '^FAIL (C\d+)' } | ForEach-Object { ($_ -split ' ')[1] } | Sort-Object -Unique) -join ' '
  $verdict = if (-not $end -or $r.Bad) { 'ERROR' } elseif ($fail) { 'FAIL' } elseif ($pass) { 'PASS' } else { 'EMPTY' }
  [pscustomobject]@{ Test = $_.BaseName; Verdict = $verdict; Pass = $pass; Fail = $fail; Bad = $r.Bad; Secs = $r.Secs; Failing = $ids }
} | Sort-Object Test
$res | Format-Table -AutoSize | Out-String -Width 200
foreach ($r in $res | Where-Object { $_.Verdict -eq 'ERROR' }) {
  & "$PSScriptRoot/../scan.ps1" -Log (Join-Path $Out "$($r.Test).log") | Where-Object { -not $_.Known } | Select-Object -First 4 | ForEach-Object { "$($r.Test):$($_.Line) $($_.Text)" }
}
"SWEEP_SUITE root=$Root tests=$(@($res).Count) pass=$(@($res | Where-Object Verdict -eq 'PASS').Count) fail=$(@($res | Where-Object Verdict -eq 'FAIL').Count) error=$(@($res | Where-Object Verdict -notin 'PASS','FAIL').Count)"
