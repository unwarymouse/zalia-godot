# pack_smoke.ps1 [-Root <worktree>] [-NoExport]
# Exports the pack and the release program from <Root>/godot into <Out>/pack, plays both (parts/pack_play.gd, put in as an
# autoload by an override.cfg in the folder they start in), scans all logs and looks at what is in the pack (Q21).
param([string]$Root = "$PSScriptRoot/../../../..", [switch]$NoExport, [string]$Out = "$([IO.Path]::GetTempPath())zalia_sweep/pass2")
$Root = (Resolve-Path $Root).Path -replace '\\', '/'
$run = "$PSScriptRoot/../p2_run.ps1"; $here = $PSScriptRoot -replace '\\', '/'; $o = "$Out/pack" -replace '\\', '/'
New-Item -ItemType Directory -Force $o | Out-Null
$fail = 0; function Say($ok, $t) { if ($ok) { "PASS $t" } else { "FAIL $t"; $script:fail++ } }
if (-not $NoExport) {
  $r = & $run -Name pack_export -Out $Out -Quiet -Templates -Timeout 400 -Cmd "--headless --path `"$Root/godot`" --export-pack `"Windows Desktop`" `"$o/z.pck`""
  Say ($r.Bad -eq 0 -and (Test-Path "$o/z.pck")) "PACK export of the pack, error lines: $($r.Bad)"
  $r = & $run -Name pack_export_rel -Out $Out -Quiet -Templates -Timeout 400 -Cmd "--headless --path `"$Root/godot`" --export-release `"Windows Desktop`" `"$o/ZALiA.exe`""
  Say ($r.Bad -eq 0 -and (Test-Path "$o/ZALiA.exe")) "PACK export of the release program, error lines: $($r.Bad)"
}
Set-Content "$o/override.cfg" "[autoload]`nP2Harness=`"*$here/parts/pack_play.gd`"" -Encoding ascii
foreach ($c in @(@{ N = 'pack_run'; E = $null; A = "--headless --fixed-fps 60 --main-pack `"$o/z.pck`"" }, @{ N = 'pack_run_rel'; E = "$o/ZALiA.exe"; A = '--headless --fixed-fps 60' })) {
  Remove-Item -Recurse -Force "$Out/_ud/$($c.N)" -ErrorAction Ignore
  $a = @{ Name = $c.N; Out = $Out; Cmd = $c.A; Cwd = $o; Timeout = 60; Quiet = $true }; if ($c.E) { $a.Exe = $c.E }
  $r = & $run @a; $t = Get-Content "$Out/$($c.N).log"
  Say ($r.Rc -eq 0 -and $t -match '^SWEEP_SMOKE done') "PACK $($c.N): plays to the end, code $($r.Rc), $($r.Secs) s"
  Say ($r.Bad -eq 0) "PACK $($c.N): error lines $($r.Bad)"
  foreach ($w in 'file plays true', 'rooms 8', 'overworld true', 'saved true', 'title true') { Say ([bool]($t -match "^SMOKE $w")) "PACK $($c.N): $w" }
}
$ex = (Select-String "$Root/godot/export_presets.cfg" -Pattern '^exclude_filter="(.*)"').Matches[0].Groups[1].Value
$list = & $run -Name pack_list -Out $Out -Quiet -Cwd $o -Cmd "--headless --main-pack `"$o/z.pck`" -s `"$here/parts/pack_list.gd`""
$l = Get-Content "$Out/pack_list.log" | Where-Object { $_ -match '^INPACK ' }
Say (-not ($l -match ' (tests|addons/godot_ai) [1-9]')) "PACK no tests and no editor add-on in it"
foreach ($d in 'tools', 'assets/sounds_all') { Say (-not ($l -match " $d [1-9]")) "Q21 $d is not in the pack: $($l -match " $d ")" }
Say ([bool]($l -match ' assets/sprites_all [1-9]')) "PACK assets/sprites_all is in it"
"SWEEP_PACK fail=$fail pack=$([math]::Round((Get-Item "$o/z.pck").Length / 1MB)) MB exclude=$ex"
