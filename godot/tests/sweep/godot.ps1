# godot.ps1 -Name <log name> -Cmd "<godot arguments>" [-Root <repo root>] [-Out <folder>] [-Timeout s]
# One headless Godot run. All streams go to <Out>/<Name>.log, then the log is scanned: the exit code
# proves nothing. Every run has its own user:// folder, so the player's saves are never opened.
param([Parameter(Mandatory)][string]$Name, [Parameter(Mandatory)][string]$Cmd,
  [string]$Root = "$PSScriptRoot/../../..", [string]$Out = "$([IO.Path]::GetTempPath())zalia_sweep/runs", [int]$Timeout = 900, [switch]$Quiet)
$Root = (Resolve-Path $Root).Path -replace '\\', '/'
$G = 'Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe'
$ud = Join-Path $Out "_ud/$Name/Godot/app_userdata/zalia-godot"
New-Item -ItemType Directory -Force $ud | Out-Null
$prefs = Join-Path $env:APPDATA 'Godot/app_userdata/zalia-godot/preferences.json'
if (Test-Path $prefs) { Copy-Item $prefs $ud -Force }
$log = Join-Path $Out "$Name.log"
$real = $env:APPDATA
$t = [Diagnostics.Stopwatch]::StartNew()
$rc = 'timeout'
$psi = [Diagnostics.ProcessStartInfo]::new($G, "--headless --path `"$Root/godot`" $Cmd")
$psi.Environment['APPDATA'] = (Resolve-Path (Join-Path $Out "_ud/$Name")).Path
$psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.RedirectStandardInput = $true
$psi.UseShellExecute = $false; $psi.StandardOutputEncoding = [Text.Encoding]::UTF8; $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
$p = [Diagnostics.Process]::Start($psi); $p.StandardInput.Close()
$so = $p.StandardOutput.ReadToEndAsync(); $se = $p.StandardError.ReadToEndAsync()
if ($p.WaitForExit($Timeout * 1000)) { $p.WaitForExit(); $rc = $p.ExitCode } else { $p.Kill($true) }
Set-Content $log ($so.Result + "`n===== stderr =====`n" + $se.Result) -Encoding utf8
$hits = & "$PSScriptRoot/scan.ps1" -Log $log
$bad = @($hits | Where-Object { -not $_.Known })
[pscustomobject]@{ Name = $Name; Rc = $rc; Secs = [math]::Round($t.Elapsed.TotalSeconds); Bad = $bad.Count; Known = @($hits).Count - $bad.Count
  Verdict = (Select-String $log -Pattern '^PROBE_\w+|CHECKS (PASSED|FAILED)|^COMPILE_GATE.*|^QUIT .*|^SWEEP_\w+.*' | Select-Object -Last 1).Line }
if (-not $Quiet) { $bad | Select-Object -First 12 | ForEach-Object { "  $($_.Line): $($_.Text)" } }
