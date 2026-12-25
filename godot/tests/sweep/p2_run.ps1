# p2_run.ps1 -Name <log name> -Cmd "<arguments>" [-Exe <program>] [-Cwd <folder>] [-Out <folder>] [-Timeout s] [-Templates]
# Like godot.ps1, for runs that do not start from the project folder: a .pck or the exported game.
# -KillAfterMs n: this run's own process is ended after n ms, to imitate a crash (its folder stays for a look).
# -Env @{ P2_TEST = 'x' }: extra environment variables. A prepared save goes into <Out>/_ud/<Name>/Godot/app_userdata/zalia-godot first.
# Own user:// folder for every run; all streams go to <Out>/<Name>.log, which is then scanned.
param([Parameter(Mandatory)][string]$Name, [Parameter(Mandatory)][string]$Cmd,
  [string]$Exe = 'Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe', [string]$Cwd = "$([IO.Path]::GetTempPath())zalia_sweep/empty",
  [string]$Out = "$([IO.Path]::GetTempPath())zalia_sweep/runs", [int]$Timeout = 300, [switch]$Templates, [switch]$Quiet,
  [int]$KillAfterMs = 0, [hashtable]$Env = @{})
New-Item -ItemType Directory -Force $Cwd | Out-Null
$ap = Join-Path $Out "_ud/$Name"; New-Item -ItemType Directory -Force "$ap/Godot" | Out-Null
if ($Templates -and -not (Test-Path "$ap/Godot/export_templates")) { New-Item -ItemType Junction -Path "$ap/Godot/export_templates" -Target (Join-Path $env:APPDATA 'Godot/export_templates') | Out-Null }
$log = Join-Path $Out "$Name.log"; $t = [Diagnostics.Stopwatch]::StartNew(); $rc = 'timeout'
$psi = [Diagnostics.ProcessStartInfo]::new($Exe, $Cmd); $psi.WorkingDirectory = (Resolve-Path $Cwd).Path
$psi.Environment['APPDATA'] = (Resolve-Path $ap).Path
foreach ($k in $Env.Keys) { $psi.Environment[$k] = [string]$Env[$k] }
$psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.RedirectStandardInput = $true
$psi.UseShellExecute = $false; $psi.StandardOutputEncoding = [Text.Encoding]::UTF8; $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
$p = [Diagnostics.Process]::Start($psi); $p.StandardInput.Close()
$so = $p.StandardOutput.ReadToEndAsync(); $se = $p.StandardError.ReadToEndAsync()
if ($KillAfterMs -gt 0 -and -not $p.WaitForExit($KillAfterMs)) { $p.Kill($true); $p.WaitForExit(); $rc = 'killed' }
elseif ($p.WaitForExit($Timeout * 1000)) { $p.WaitForExit(); $rc = $p.ExitCode } else { $p.Kill($true) }
Set-Content $log ($so.Result + "`n===== stderr =====`n" + $se.Result) -Encoding utf8
$hits = & "$PSScriptRoot/scan.ps1" -Log $log; $bad = @($hits | Where-Object { -not $_.Known })
[pscustomobject]@{ Name = $Name; Rc = $rc; Secs = [math]::Round($t.Elapsed.TotalSeconds); Bad = $bad.Count; Known = @($hits).Count - $bad.Count
  Verdict = (Select-String $log -Pattern '^PROBE_\w+|CHECKS (PASSED|FAILED)|^QUIT .*|^SWEEP_\w+.*' | Select-Object -Last 1).Line }
if (-not $Quiet) { $bad | Select-Object -First 12 | ForEach-Object { "  $($_.Line): $($_.Text)" } }
