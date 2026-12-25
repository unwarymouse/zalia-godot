# kill_stray_godot.ps1 -- kill wedged/stray Godot processes on this machine.
#
# Part of the z2-diagnostics-and-tooling skill. PowerShell 5 and 7 compatible.
#
# House rule (repo CLAUDE.md): "Kill stray Godot processes after batches (they
# wedge)." A wedged headless Godot burns CPU forever and starves later runs
# (GM_PORTING_PLAYBOOK.md section 2). probe_player wedges on EVERY run by
# design flaw (its quit() is unreachable), so run this after any probe work.
#
# Matches 'Godot*' -- catches both Godot_v4.7-stable_win64_console.exe (the
# console wrapper) and Godot_v4.7-stable_win64.exe (the engine it spawns).
# CAUTION: this also kills a Godot editor if one is open; this project is
# operated headless, so that is the accepted trade (same as the repo's
# documented `Stop-Process -Name 'Godot*'` practice).
#
# Exit code: 0 when no Godot processes remain, 1 if any survived the kill.

$stray = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like 'Godot*' })
if ($stray.Count -eq 0) {
    Write-Host "No stray Godot processes -- nothing to do."
    exit 0
}

Write-Host ("Killing {0} Godot process(es):" -f $stray.Count)
foreach ($p in $stray) {
    $cpu = 0.0
    try { $cpu = [math]::Round($p.CPU, 1) } catch { }
    Write-Host ("  PID {0,-7} {1,-34} cpu {2}s" -f $p.Id, $p.ProcessName, $cpu)
}
$stray | Stop-Process -Force -Confirm:$false -ErrorAction SilentlyContinue

# Teardown is asynchronous: wait until they are really gone (max 5 s) before
# reporting, or a freshly killed process still shows up in Get-Process.
$deadline = (Get-Date).AddSeconds(5)
while ((Get-Date) -lt $deadline) {
    $left = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like 'Godot*' })
    if ($left.Count -eq 0) { break }
    Start-Sleep -Milliseconds 250
}

$left = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like 'Godot*' })
if ($left.Count -eq 0) {
    Write-Host "Done -- no Godot processes remain."
    exit 0
}
Write-Host ("WARNING: {0} Godot process(es) survived the kill (elevated? zombie?):" -f $left.Count)
$left | ForEach-Object { Write-Host ("  PID {0} {1}" -f $_.Id, $_.ProcessName) }
exit 1
