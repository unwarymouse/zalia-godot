---
name: z2-build-and-env
description: "Use when setting up the z2-gm-port environment, after moving machines or drives, when Godot 4.7 / --import / export templates / Python extractors / UndertaleModTool CLI tooling misbehaves, when the Godot binary can't be found or run.bat launches the wrong version, when headless Godot processes wedge and burn CPU, or before first contact with the repo. Covers machine layout, from-scratch setup checklist, import discipline, process hygiene, the no-display constraint, and source-artifact rules. NOT for day-to-day running (z2-run-and-operate), CLI flags (z2-config-and-flags), or probe interpretation (z2-diagnostics-and-tooling)."
---

# z2-build-and-env — recreate the working environment from scratch

This skill documents THIS machine's environment (Windows 10, drive `Q:\`) for the
z2-gm-port project: what must exist, where, why, and the traps that waste hours.
All paths below are **machine-specific by design** — this repo hardcodes them
(see §4 step 0). Everything stated here was verified against the live filesystem
on **2026-07-05** unless labeled "session-log".

Glossary (terms used throughout, defined once):

| Term | Meaning |
|---|---|
| headless | Godot's `--headless` flag: no window, no rendering. How ALL automated runs happen here (this box has no display). |
| probe | A headless behavior test in `godot\tests\probe_*.gd` (6 probes + `service_boot.gd` installer). The probe suite is the port's behavior contract. |
| `class_name` | GDScript global type registration. New `class_name` files are invisible to headless runs until an `--import` pass. |
| autoload | Godot project-level singleton. This project has 6: Events, Pad, Audio, Save, Game, Data (`godot\project.godot`). |
| data.win | The compiled GameMaker Studio 1.4 data archive in `game\` — the original game being ported. |
| UTMT | UndertaleModTool — the GameMaker decompiler. Its CLI ships in-repo and regenerates `extracted\`. |
| .csx | C# script files that `UndertaleModCli.exe` runs against `data.win`. |

## When NOT to use this skill

- **Running the game/viewer, scene jumps, soak protocol, exporting, regenerating data** → `z2-run-and-operate` (operations; this skill only proves the environment CAN do those things).
- **Debug keys, `--scene=`/`--shot=`/`--frames=` and other CLI flags, HOME_SCENE, mod_* flags** → `z2-config-and-flags`.
- **Interpreting probe output, probe failures, pixel-measurement tooling** → `z2-diagnostics-and-tooling`.
- **A Godot landmine hit mid-debugging** (JSON floats, packed-array aliasing, frozen physics frames…) → `z2-debugging-playbook` and `GM_PORTING_PLAYBOOK.md` §2.
- **Changing anything in the repo — including "fixing" run.bat** → `z2-change-control` first. This skill is read-only reconnaissance.

## 1. Machine layout (verified 2026-07-05)

| What | Where | Notes |
|---|---|---|
| Repo | `Q:\claude_code\z2-gm-port\` | **NOT a git repo** — a plain folder. The docs of record + `notes\PROGRESS.md` are the history. No git commands, ever. |
| Canonical Godot binary | `Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe` | Pinned by repo `CLAUDE.md`. ~198 KB — it is a console *wrapper*, see below. |
| Full Godot editor exe | `Q:\godot_v4.7\Godot_v4.7-stable_win64.exe` | ~178 MB. The wrapper launches this; **both files must sit side by side**. |
| Offline Godot docs | `Q:\godot_v4.7\godot-docs-html-stable\index.html` | Unzipped HTML docs (+ the source .zip alongside). Also `Q:\godot_v4.7\godot_4_7_notes\GODOT_4.7_NOTES.md` (4.7-changes notes). |
| Python | `python` on PATH | **3.10.11** verified 2026-07-05. Any 3.x should work — see §4 step 3 for the (tiny) dependency story. |
| UTMT CLI | `Q:\claude_code\z2-gm-port\tools\UTMT_CLI\UndertaleModCli.exe` | Ships **in-repo**, self-contained .NET (runtime DLLs beside it). Nothing to install. |
| UTMT GUI | `Q:\claude_code\z2-gm-port\tools\UTMT_GUI\` | Also in-repo; needs a display, so of limited use on this box. |
| Export templates | `%APPDATA%\Godot\export_templates\4.7.stable\` | Present on this machine (full set incl. `windows_release_x86_64*.exe`; `version.txt` = `4.7.stable`). Needed ONLY for exporting — see §4 step 6. |
| Exported build | `Q:\claude_code\z2-gm-port\build\ZALiA.exe` | Single-file embed_pck export (exists; ~163 MB per session log). |

**Why the `_console` variant is canonical:** on Windows the main Godot exe is a
GUI-subsystem binary — launched from a terminal it detaches and prints nothing.
The small `_console.exe` wrapper attaches to the console so stdout/stderr (probe
output, `print`, parse errors) is visible in the terminal. Automated work is
useless without that. The wrapper requires the full exe next to it; the official
Godot Windows 64-bit zip ships both files together.

**Project identity** (`godot\project.godot`, verified): features flag
`PackedStringArray("4.7", "GL Compatibility")`, renderer `gl_compatibility`,
viewport 480×270 with integer scaling, main scene `scenes/main.tscn`, autoloads
Events/Pad/Audio/Save/Game/Data. Do not switch the renderer or "upgrade" the
features flag — that is a change-control matter.

## 2. run.bat (Godot 4.7 since 2026-12-22)

`Q:\claude_code\z2-gm-port\run.bat` starts the game in a window for the user, with
`Q:\godot_v4.7\Godot_v4.7-stable_win64.exe`. It pointed at Godot 4.6.2 until 2026-12-22.

- **4.7 is canonical.** Never launch the project with another version.
- Do not start run.bat yourself: it opens a window (see §6).
- Residue confirming the old era: `%APPDATA%\Godot\export_templates\` also holds
  a `4.6.2.stable` folder next to `4.7.stable`. Harmless.

## 3. Source-artifact rules (what you may and may not touch)

Three tiers, from sacred to disposable:

1. **`game\` — the ORIGINAL GAME. Never modify, never regenerate.**
   Contents (verified): `data.win`, `ZALiA.exe`, `audiogroup1.dat`,
   `audiogroup2.dat`, `D3DX9_43.dll`, `gmsched.dll`, `options.ini`,
   `ow_tile_data\`, `rm_tile_data\`, `other\`. This is the source of truth for
   the entire port. If it is lost, the project is dead — back it up first when
   moving machines.
2. **`extracted\` — REGENERABLE decompiler output. Never hand-edit.**
   2,066 `.gml` files under `extracted\code\` plus `sprites\ sounds\ fonts\
   tilesets\ rooms\ masks\ meta\` (all verified). Regenerate with:
   ```
   Q:\claude_code\z2-gm-port\tools\UTMT_CLI\UndertaleModCli.exe load Q:\claude_code\z2-gm-port\game\data.win --scripts Q:\claude_code\z2-gm-port\scripts\extract_all.csx
   ```
   (Command form corroborated in `notes\PROGRESS.md`. When/why to re-extract is
   `z2-run-and-operate`'s domain.)
3. **`godot\data\*.json` — regenerated by `scripts\extract_*.py`.** 16 JSONs plus
   `ow_tile_data\` and `rm_tile_data\` (verified). Each extractor writes its
   output path itself (e.g. `extract_combat.py` → `godot/data/combat.json`);
   pipeline details live in `z2-run-and-operate`.

**UTMT / .csx traps (all verified in source on 2026-07-05):**

- **ScriptMessage hangs the CLI.** `notes\PROGRESS.md` (~line 128): "UndertaleModCli
  sometimes hangs after ScriptMessage — wrap in `timeout` and re-run; output file
  lands before the hang." Current state of the two shipped scripts:
  - `scripts\extract_all.csx` **still calls ScriptMessage** (line 20:
    `void Log(string s) => ScriptMessage(s);`) — so a full re-extraction may hang
    AFTER its outputs are written. Run it with a timeout, verify the outputs
    landed, then kill the process: `Stop-Process -Name UndertaleModCli -Force`.
  - `scripts\dump_sprites_order.csx` deliberately avoids ScriptMessage (header
    comment) and just writes its file. **This is the pattern for any new .csx:
    write results to files, never call ScriptMessage.**
- **The .csx files hardcode absolute output paths** (`extract_all.csx` line 17:
  `const string OUT = @"Q:\claude_code\z2-gm-port\extracted"`; similar in
  `dump_sprites_order.csx`). If the repo ever moves off `Q:\claude_code\z2-gm-port`,
  re-extraction silently writes to the OLD location (or fails) until those
  constants are updated — a change-control item. The Python extractors, by
  contrast, use script-relative paths and move cleanly.

## 4. From-scratch setup checklist (new machine / rebuilt machine)

**Step 0 — reproduce the layout exactly.** The repo hardcodes machine paths in:
`CLAUDE.md` (Godot binary), `run.bat` (Godot path), `scripts\*.csx`
(absolute output paths, §3). Putting things anywhere other than
`Q:\claude_code\z2-gm-port` and `Q:\godot_v4.7\` means editing repo files, which
requires change control. Strongly prefer recreating the same drive layout.

1. **Repo folder** → copy the whole tree to `Q:\claude_code\z2-gm-port\`
   (it is NOT git — plain file copy; there is no clone/checkout). Confirm the
   crown jewels arrived:
   ```powershell
   Test-Path Q:\claude_code\z2-gm-port\CLAUDE.md
   Test-Path Q:\claude_code\z2-gm-port\game\data.win
   Test-Path Q:\claude_code\z2-gm-port\godot\project.godot
   Test-Path Q:\claude_code\z2-gm-port\godot\tests\probe_services.gd
   Test-Path Q:\claude_code\z2-gm-port\tools\UTMT_CLI\UndertaleModCli.exe
   ```
   Then read `CLAUDE.md` — it is the entry doc and lists the hard rules this
   skill enforces environmentally.
2. **Godot 4.7 stable win64** → `Q:\godot_v4.7\` containing BOTH
   `Godot_v4.7-stable_win64.exe` and `Godot_v4.7-stable_win64_console.exe`
   (one official zip ships both — extract side by side). Optional but present on
   the reference machine: the offline HTML docs zip, unzipped alongside.
3. **Python 3.x on PATH.** Verify: `python --version` (reference machine:
   `Python 3.10.11`). Dependency story, verified 2026-07-05 by grepping every
   import in `scripts\*.py`: the extraction pipeline is **pure standard library**
   — only `json`, `os`, `re`, `glob`, `struct`, `base64`, `shutil`.
   **No third-party module is required to regenerate data.**
   Optional: **Pillow (PIL)** — installed here (12.1.1) and used only for ad-hoc
   pixel-measurement diagnostics (see `z2-diagnostics-and-tooling`;
   `GM_PORTING_PLAYBOOK.md` §1 "verify with pixels"). Install on demand:
   `python -m pip install Pillow`.
4. **UndertaleModTool CLI — nothing to install.** It ships in-repo at
   `tools\UTMT_CLI\` as a self-contained .NET deployment (all runtime DLLs
   beside the exe). Release is consistent with UndertaleModTool **v0.9.1.1**
   (the bundled README documents that release; the exe's own metadata reports a
   generic `1.0.0+<commit>` because UTMT does not stamp release numbers into
   assemblies). The GUI variant sits in `tools\UTMT_GUI\`.
5. **First import** — REQUIRED before any headless run on a fresh copy if
   `godot\.godot\` (the import cache) is missing, and again **after adding any
   `class_name` file** (repo hard rule). Harmless to re-run.
   PowerShell:
   ```powershell
   Set-Location Q:\claude_code\z2-gm-port
   & 'Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe' --headless --path godot --import
   Stop-Process -Name 'Godot*' -Force -ErrorAction SilentlyContinue   # see §5
   ```
   cmd:
   ```bat
   cd /d Q:\claude_code\z2-gm-port
   Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --headless --path godot --import
   taskkill /IM Godot_v4.7-stable_win64_console.exe /F 2>nul
   taskkill /IM Godot_v4.7-stable_win64.exe /F 2>nul
   ```
6. **Export templates — required ONLY when exporting the standalone exe.**
   They must end up at `%APPDATA%\Godot\export_templates\4.7.stable\`
   (PowerShell: `$env:APPDATA\Godot\export_templates\4.7.stable`). Verified
   PRESENT on the reference machine 2026-07-05 (full template set;
   `version.txt` = `4.7.stable`). If missing on a new machine: install via the
   Godot editor's "Manage Export Templates" dialog, or download the official
   4.7-stable export-templates `.tpz` (it is a zip) and place the contents of
   its `templates/` folder into that `4.7.stable\` directory. The export preset
   itself is in-repo (`godot\export_presets.cfg`, preset `"Windows Desktop"`,
   `embed_pck=true`, x86_64, output `../build/ZALiA.exe`) — the export
   *workflow* belongs to `z2-run-and-operate`.
7. **Run the sanity sequence** (§7). If it ends with `PROBE_SERVICES_OK`, the
   environment is real.

## 5. Process hygiene: headless Godot processes WEDGE

Repo hard rule (`CLAUDE.md`): *"Kill stray Godot processes after batches (they
wedge)."* A wedged headless Godot burns a full CPU core forever and **starves
every later run** (probes crawl or time out mysteriously). Observed 2026-07-05:
even a **successful** probe run (exit 0, correct output) left a lingering Godot
process that had to be killed. Assume every headless invocation leaks until
proven otherwise.

**After EVERY batch of headless runs** (probes, `--import`, exports):

PowerShell:
```powershell
Stop-Process -Name 'Godot*' -Force -ErrorAction SilentlyContinue
```
cmd:
```bat
taskkill /IM Godot_v4.7-stable_win64_console.exe /F 2>nul
taskkill /IM Godot_v4.7-stable_win64.exe /F 2>nul
```

**Detecting a wedge:**
```powershell
Get-Process Godot* -ErrorAction SilentlyContinue | Select-Object Id, ProcessName, CPU, StartTime
```
- Your command returned (or produced its final output) but a `Godot*` process is
  still listed → wedged.
- The `CPU` column (total CPU seconds) climbs between two polls → actively
  burning a core.
- A process alive minutes after a probe should have exited → wedged.
  Calibration: on a clean machine every probe finishes in seconds
  (probe_enemy_ai measured 1.1 s on 2026-07-05 — z2-diagnostics-and-tooling's
  timing table); historical >2-minute probe_enemy_ai runs were themselves
  wedge-contention artifacts, so budget timeouts generously but treat
  minutes-long runs as a contention signal. Known always-wedge: `probe_player`
  prints its verdict then never exits (unreachable `quit()`) — kill it, it is
  not your bug.
- Kill by PID when you want to spare an unrelated run: `taskkill /PID <n> /F`
  (cmd or PowerShell) or `Stop-Process -Id <n> -Force`.

The same discipline applies to `UndertaleModCli.exe` after re-extractions (§3):
`Stop-Process -Name UndertaleModCli -Force -ErrorAction SilentlyContinue`.

## 6. The no-display constraint

This environment has **no display** (repo hard rule in `CLAUDE.md`). Consequences:

- **Never launch the windowed game/editor** (that includes run.bat). Windowed
  launches have no display to render to; the GL Compatibility context cannot
  present, so windowed screenshot attempts do not work (session-log).
- The project's screenshot hook `--shot=<path>` (a project CLI flag in
  `godot\scripts\main.gd`; inventory in `z2-config-and-flags`) **HANGS when
  combined with `--headless`** (session-log). There is **no automated screenshot
  path on this machine.**
- Headless logic runs use frame-count hooks (`--frames=N`) and the probes.
- Policy consequence: **every work batch must end by telling the user exactly
  what to verify visually in-game** — the user's eyeballs are the display. The
  eyeball-list protocol lives in `z2-change-control` / `z2-validation-and-qa`.

## 7. The 10-minute "is my environment sane?" sequence

Run top to bottom in PowerShell from any directory. Every step lists its
expected result; stop and fix at the first deviation.

```powershell
# 1. Repo + crown jewels (each: True)
Test-Path Q:\claude_code\z2-gm-port\CLAUDE.md
Test-Path Q:\claude_code\z2-gm-port\game\data.win
Test-Path Q:\claude_code\z2-gm-port\godot\project.godot
Test-Path Q:\claude_code\z2-gm-port\tools\UTMT_CLI\UndertaleModCli.exe

# 2. Godot 4.7 binaries, both halves (each: True)
Test-Path Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe
Test-Path Q:\godot_v4.7\Godot_v4.7-stable_win64.exe

# 3. Python (expect: Python 3.x — 3.10.11 on the reference machine)
python --version

# 4. Import cache (True; if False, run the --import from §4 step 5 first)
Test-Path Q:\claude_code\z2-gm-port\godot\.godot

# 5. No pre-existing Godot processes (expect: no output)
Get-Process Godot* -ErrorAction SilentlyContinue

# 6. The known-good probe (finishes in seconds)
Set-Location Q:\claude_code\z2-gm-port
& 'Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe' --headless --path godot -s tests/probe_services.gd
$LASTEXITCODE   # expect: 0

# 7. MANDATORY cleanup — even after success (see §5)
Stop-Process -Name 'Godot*' -Force -ErrorAction SilentlyContinue
Get-Process Godot* -ErrorAction SilentlyContinue   # expect: no output
```

Step 6's **expected final output line is exactly `PROBE_SERVICES_OK`**
(printed at `godot\tests\probe_services.gd:332`; last verified green with exit 0
on 2026-07-05). Anything else — parse errors, missing autoload identifiers,
assertion output — is a probe-interpretation job: hand off to
`z2-diagnostics-and-tooling`. If instead the *command itself* fails to start,
recheck steps 1–5 here.

cmd equivalents where syntax differs: `if exist <path> (echo True)` for the
Test-Path lines; `echo %ERRORLEVEL%` for the exit code; the taskkill pair from
§5 for cleanup.

## 8. Godot-4 environment landmines (setup view)

Full landmine list: `GM_PORTING_PLAYBOOK.md` §2; debugging-time view:
`z2-debugging-playbook`. The ones that masquerade as a *broken environment*:

1. **Autoloads do not exist under `godot -s <script>`** (the probe harness) —
   a bare autoload identifier is a **parse error**, NOT a broken install; the
   repo bridges it with the `Svc` locator + `ServiceBoot.install(get_root())`
   (mechanism/rationale: z2-architecture-contract §2.2; probe-boot side:
   z2-diagnostics-and-tooling §2.4). Never smoke-test the environment with a
   quick `-s` script that references autoloads directly.
2. **New `class_name` files are invisible to headless runs** until
   `--headless --path godot --import` is run (§4 step 5). Symptom: "Could not
   find type X" / parse errors for a class that plainly exists.
3. **Missing `godot\.godot\` cache** on a fresh copy → resource-load failures
   in headless runs. Same fix: run the import pass.
4. **Renderer is GL Compatibility on purpose** (`project.godot`). Do not switch
   rendering method to "fix" display errors — there is no display (§6).

## 9. Provenance and maintenance

Facts marked **verified** were checked against the live filesystem on
**2026-07-05** by static inspection (file reads, listings, version metadata —
no game launches). "Session-log" facts come from the porting sessions
(2026-07-02 → 2026-07-05) with their repo corroboration named. The probe-green
claim (exit 0 + `PROBE_SERVICES_OK`) is from the lead's run on **2026-07-05**.

Re-verify volatile facts before relying on them (one-liners, PowerShell):

| Volatile fact | Re-verification |
|---|---|
| Godot binaries still at `Q:\godot_v4.7\` | `Test-Path Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe, Q:\godot_v4.7\Godot_v4.7-stable_win64.exe` |
| Python version | `python --version` (3.10.11 on 2026-07-05) |
| Extractors still stdlib-only | `Select-String -Path Q:\claude_code\z2-gm-port\scripts\*.py -Pattern '^\s*(import|from)\s'` — scan for any non-stdlib name |
| Pillow present (optional dep) | `python -c "import PIL; print(PIL.__version__)"` (12.1.1 on 2026-07-05) |
| Export templates installed | `Test-Path "$env:APPDATA\Godot\export_templates\4.7.stable"` |
| run.bat names Godot 4.7 | `Get-Content Q:\claude_code\z2-gm-port\run.bat` |
| UTMT CLI present | `Test-Path Q:\claude_code\z2-gm-port\tools\UTMT_CLI\UndertaleModCli.exe` |
| Probe success literal unchanged | `Select-String -Path Q:\claude_code\z2-gm-port\godot\tests\probe_services.gd -Pattern 'PROBE_SERVICES_OK'` |
| Import cache exists | `Test-Path Q:\claude_code\z2-gm-port\godot\.godot` |
| Export preset name/output | `Select-String -Path Q:\claude_code\z2-gm-port\godot\export_presets.cfg -Pattern 'name=|export_path'` |
| .csx hardcoded paths (machine-move trap) | `Select-String -Path Q:\claude_code\z2-gm-port\scripts\*.csx -Pattern 'Q:\\claude_code'` |

Standing session-log claims (corroborated but not re-executable statically):
`--shot` hangs under `--headless`; windowed screenshots fail (no display);
a successful probe run can still leave a lingering Godot process (observed
2026-07-05); UndertaleModCli sometimes hangs after ScriptMessage with outputs
already written (`notes\PROGRESS.md` ~line 128); exported build ≈163 MB
(artifact `build\ZALiA.exe` exists; preset verified).
