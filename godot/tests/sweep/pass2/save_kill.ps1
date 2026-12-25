# save_kill.ps1 [-Root <worktree>] [-Runs n]
# Q01, Q05. The program is ended the hard way at a random moment while it saves (parts/save_loop.gd); a second run with
# the same user folder then looks at the slot as the game does. Wanted: the game is there, every time.
param([string]$Root = "$PSScriptRoot/../../../..", [int]$Runs = 12, [string]$Out = "$([IO.Path]::GetTempPath())zalia_sweep/pass2")
$Root = (Resolve-Path $Root).Path -replace '\\', '/'
$run = "$PSScriptRoot/../p2_run.ps1"; $rnd = [Random]::new(1337)
$jobs = foreach ($i in 1..$Runs) { [pscustomobject]@{ N = $i; Mode = 'loop'; Ms = 60 + $rnd.Next(400) } }
# making a randomizer file takes 1 to 2 s: ended in the middle of it
$jobs += foreach ($i in 1..6) { [pscustomobject]@{ N = 100 + $i; Mode = 'register'; Ms = 200 * $i } }
$res = $jobs | ForEach-Object -ThrottleLimit 4 -Parallel {
  $n = "kill_$($_.N)"; $cmd = "--headless --path `"$using:Root/godot`" -s $($using:PSScriptRoot -replace '\\','/')/parts/save_loop.gd"
  Remove-Item -Recurse -Force "$using:Out/_ud/$n" -ErrorAction Ignore
  $null = & $using:run -Name $n -Out $using:Out -Cmd $cmd -Quiet -Timeout 60 -Env @{ MODE = $_.Mode; KILL_MS = $_.Ms }
  $null = & $using:run -Name $n -Out $using:Out -Cmd $cmd -Quiet -Timeout 60 -Env @{ MODE = 'check' }
  $l = (Select-String "$using:Out/$n.log" -Pattern '^SWEEP_KILL' | Select-Object -Last 1).Line
  $ok = if ($l -notmatch 'ready=true') { 'early' }
    elseif ($_.Mode -eq 'loop') { if ($l -match 'created=true name=HERO ret=WestA_000 xp=[1-9]\d{3}') { 'PASS' } else { 'FAIL' } }
    # a slot that says it is a randomizer game has its world; or the slot is not made yet
    else { if ($l -match 'created=false' -or $l -match 'items_moved=[1-9]') { 'PASS' } else { 'FAIL' } }
  [pscustomobject]@{ N = $_.N; Mode = $_.Mode; Ms = $_.Ms; Verdict = $ok; Found = $l }
} | Sort-Object N
$res | ForEach-Object { "$($_.Verdict) $(if ($_.Mode -eq 'loop') {'Q01'} else {'Q05'}) $($_.Mode) ended after $($_.Ms) ms: $($_.Found)" }
"SWEEP_KILL_SUITE pass=$(@($res | ? Verdict -eq PASS).Count) fail=$(@($res | ? Verdict -eq FAIL).Count) too_early=$(@($res | ? Verdict -eq early).Count)"
