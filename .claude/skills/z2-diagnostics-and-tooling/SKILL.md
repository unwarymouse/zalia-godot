---
name: z2-diagnostics-and-tooling
description: Use when running or interpreting the z2-gm-port probe suite (probe_services/player/enemy_ai/palace/overworld/load_all), judging PROBE_*_OK / CHECKS FAILED output, measuring behavior or sprite pixels instead of eyeballing, using the in-game debug instruments (--hitboxes overlay, --frames headless runs, --force/--walk input forcing, --spawncell, --debugpal), automating the suite (run_all_probes.ps1), counting checks, or dealing with wedged/stray headless Godot processes. Ships working scripts in this skill's own scripts\ directory (not the repo's scripts\).
---

# z2-diagnostics-and-tooling: measure, don't eyeball

This skill is the instrument manual for the z2-gm-port repo (`Q:\claude_code\z2-gm-port`):
what each diagnostic tool measures, how to run it, what its output means, and the
shipped automation. The port's rule is that every behavior claim needs a measurement —
a probe check, a headless `--frames` run, or a pixel count — never "looks right".

Jargon used below, defined once:

- **probe** — a headless GDScript test (`godot/tests/probe_*.gd`) that `extends SceneTree`,
  builds its own world, ticks actors manually, and asserts exact values. The six probes
  are the behavior contract for the whole port (repo `CLAUDE.md`).
- **headless** — running Godot with `--headless` (no window, no GPU). The only way this
  environment can run the project; there is no display here.
- **check** — one assertion inside a probe, made through each probe's `check(cond, msg)`
  helper.
- **wedged process** — a headless Godot process that never exits; it burns CPU forever
  and starves later runs (`GM_PORTING_PLAYBOOK.md` §2).
- **NES mask** — the input bitfield from `godot/scripts/game_input.gd`:
  R=1 L=2 D=4 U=8 B=64(attack) A=128(jump).

Execution ground rules (2 and 3 are repo `CLAUDE.md` hard rules; 1 and 4 are
this skill's operating rules from observed practice):

1. Run probes/headless commands **sequentially**, never in parallel (parallel
   headless runs contend and skew timings; wedges multiply).
2. **Kill stray Godot processes** after every batch (`scripts/kill_stray_godot.ps1`).
3. Never launch the windowed game from an agent session; visual verification is the
   user's job — end batches by telling the user what to eyeball.
4. The repo has no git; do not "revert" with git commands.

---

## 1. The probe suite as instruments

### 1.1 Canonical command

Run from the repo root (`Q:\claude_code\z2-gm-port`); `--path godot` is relative:

```powershell
Set-Location Q:\claude_code\z2-gm-port
& "Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe" --headless --path godot -s tests/probe_services.gd
```

Prerequisite: if any new `class_name` file was added since the last headless run,
import first or the probe will not see it (repo `CLAUDE.md` hard rule):

```powershell
& "Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe" --headless --path godot --import
```

Each invocation spawns TWO processes: `Godot_v4.7-stable_win64_console.exe` (console
wrapper) plus `Godot_v4.7-stable_win64.exe` (engine). The `Godot*` kill pattern
catches both.

### 1.2 The six instruments

Runtimes measured 2026-07-05 on this machine via `scripts/run_all_probes.ps1`, suite
green. Runtimes are volatile — contention with a wedged process inflates them badly
(session logs once recorded probe_enemy_ai at >2 min; tonight, on a clean machine,
it ran in 1.1 s). Budget generously regardless.

| probe | measures (domain) | run (`... --headless --path godot -s <this>`) | measured | success line (stdout) | failure line (stderr) | exits by itself? |
|---|---|---|---|---|---|---|
| probe_services | service locator/facade seam, FixedMath 4.4 vectors, Motion44/CSSensors/Health components, EnemyDef families, packed-array sharing, Events bus | `tests/probe_services.gd` | 0.6 s | `PROBE_SERVICES_OK` | `PROBE_SERVICES_FAILED (<n>)` | yes (exit 0/1) |
| probe_player | player physics on a real map runway: settle/walk/friction/jump, EntryWalk, hazards+DROWN/RESCUE, hold-item, sword geometry (exact boxes), beam gate, iframes, XP/death pipeline, Bot/Octorok/fencer duels | `tests/probe_player.gd` | 6.6 s* | `PROBE_PLAYER_OK` | `PROBE_PLAYER_FAILED (<n>)` | **NO — always wedges** (§1.5) |
| probe_enemy_ai | per-enemy AI state machines (Megmat…IronKnuckle), projectiles, GOC pool, BodyHB table rows, spawner geometry, break-block alignment, spawn anchor, boss no-gravity, area kill memory (**Area VIII currently dead — §1.5**) | `tests/probe_enemy_ai.gd` | 1.1 s | `ALL ENEMY-AI CHECKS PASSED` | `<n> CHECKS FAILED` | yes (exit 0/1) |
| probe_palace | elevator ride/gating physics, locked doors + Magical Key, SwordHB2 wide box, sprite-meta ids, per-version palettes, crystal ceremony | `tests/probe_palace.gd` | 0.5 s | `ALL PALACE CHECKS PASSED` | `<n> PALACE CHECKS FAILED` | yes (exit 0/1) |
| probe_overworld | typed OW walkability/boots/swamp, directional cave/town entry, two-mouth tunnels, palace entry guard, biome→encounter tables, the JSON-float coercion regression | `tests/probe_overworld.gd` | 0.5 s | `ALL OVERWORLD CHECKS PASSED` | `<n> CHECKS FAILED` | yes (exit 0/1) |
| probe_load_all | loader smoke test: TileDB + EVERY scene JSON + overworld build; totals, unresolved tilesets, failed loads | `tests/probe_load_all.gd` | 3.4 s | `PROBE_OK` | `FAIL` (or `FAIL: no scene data`) | yes (exit 0/1) |
| probe_ui | pause-menu open/close ladder timing (3+11), freeze semantics, press consumption, churn micro-soak (UI campaign Phase A+, added 2026-07-05) | `tests/probe_ui.gd` | 0.5 s | `PROBE_UI_OK` | `PROBE_UI_FAILED (<n>)` | yes (exit 0/1) |

\* probe_player prints its verdict at ~0.6 s; the 6.6 s includes the runner's 6 s
wedge-grace before killing it.

### 1.3 Output grammar

From each probe's `check()` helper (read them — they are 5 lines each):

- Passing check → **stdout**: `  OK   <message>` (two spaces, `OK`, three spaces)
- Failing check → **stderr**: `  FAIL <message>` (via `printerr`)
- Final verdict: OK line → stdout; `*_FAILED` / `CHECKS FAILED` line → stderr.

Consequence: when you capture stdout and stderr to separate files, **a probe can look
all-green in stdout while stderr holds every failure**. Always scan both streams.
probe_load_all has no `check()` helper at all — it prints loader totals
(`scene JSONs found: 663`, `totals: {...}`, `elapsed_ms: N`) and a bare verdict.

Exit codes: `quit(1 if fails > 0 else 0)` — trustworthy for every probe except
probe_player, which never reaches its `quit()` (§1.5).

### 1.4 Check census (volatile counts, 2026-07-05)

Count check call-sites per probe (tested command, run from repo root):

```powershell
Select-String -Path godot\tests\probe_*.gd -Pattern '^\s*check\(' |
  Group-Object Filename | Sort-Object Name | Format-Table Name, Count -AutoSize
```

| probe | static call sites | runtime OK lines (green run) | gap explanation |
|---|---|---|---|
| probe_services | 63 | 63 | — |
| probe_player | 85 | 85 | — |
| probe_enemy_ai | 137 | 127 | 10 Area-VIII checks silently aborted (§1.5) |
| probe_palace | 30 | 30 | — |
| probe_overworld | 29 | 29 | — |
| probe_load_all | 0 | 0 | smoke test, no check() |
| probe_ui | 16 | 16 | added 2026-07-05 (UI campaign Phase A) |

Suite total on a green run: **334 OK lines** (docs elsewhere say "~250 checks" —
that figure has drifted; re-run the census, don't quote stale totals).

Count runtime OK/FAIL lines in a captured run:

```powershell
(Select-String -Path $out,$err -Pattern '^  OK ' -CaseSensitive).Count
(Select-String -Path $out,$err -Pattern '^  FAIL ' -CaseSensitive).Count
```

Use `-CaseSensitive` — probe_load_all prints `failed loads: 0 []` on every clean
pass, which a case-insensitive `FAIL` scan misreads as a failure.

### 1.5 Known quirks — observed 2026-07-05 (pre-existing; repo deliberately untouched)

**probe_player never exits.** Its `quit(1 if fails > 0 else 0)` sits after a
`return` inside `_stab_fires_beam()` (unreachable), and `_init()` ends without
calling `quit()`. Observed: prints `PROBE_PLAYER_OK` at ~0.6 s, then idles forever.
Judge probe_player by its verdict line, then kill the process. `run_all_probes.ps1`
does this automatically.

**probe_enemy_ai's Area VIII section silently never runs.** Verbatim from stderr of
a "green" run:

```
SCRIPT ERROR: Invalid assignment of property or key 'scenes' with value of type 'Array' on a base object of type 'Node2D (main.gd)'.
   at: _area_viii_checks (res://tests/probe_enemy_ai.gd:980)
```

`main.gd` declares `var scenes: Array[String]`; line 980 assigns an untyped Array
literal through an untyped reference, which Godot rejects at runtime. The script
error aborts `_area_viii_checks` at its first statement, so its 10 checks (area
kill-memory model + respawn classes) never execute — and because `fails` stays 0,
the probe still prints `ALL ENEMY-AI CHECKS PASSED`. **Moral: a green verdict line
is necessary but not sufficient. Scan stderr for `SCRIPT ERROR`, and compare the
runtime OK count against the static census (§1.4) — a gap means checks were skipped,
not passed.**

**Exit-noise is normal.** probe_enemy_ai prints `ERROR: ... RID allocations ... were
leaked at exit`, `WARNING: ... ObjectDB instances were leaked` on green runs (probe
objects freed at process exit under the dummy renderer). These are not failures.
The failure signals are `  FAIL `, `CHECKS FAILED`, `*_FAILED`, and `SCRIPT ERROR:`.

**External Godot launches exist on this machine.** During tonight's session, short-
lived Godot process pairs appeared that this session did not start (other sessions /
the user). Before blaming your own run for strays, check `StartTime`; kill strays
anyway before measuring — a wedged process invalidates runtime comparisons.

---

## 2. Interpretation guide

### 2.1 A check FAILs

1. Read the failing message — probe messages embed the expected literal and usually
   the got-value (e.g. `stand box == (116,107,15,4) got ...`).
2. Open the probe source at that check. The block above it names the GML derivation
   (e.g. probe_player's sword section cites `PC_update_sword_hb.gml`; probe_services'
   EnemyDef block says values are "GML-derived, not read back from the port's
   output").
3. **Never edit the expected literal to make the probe pass.** Changing a probe
   literal requires a fresh derivation from the decompiled GML in `extracted/code/`,
   cited in the probe comment. That policy — and the evidence bar for it — is owned
   by **z2-validation-and-qa**. (History: sword-box literals were once computed from
   the port's own buggy math and "passed" for weeks — `GM_PORTING_PLAYBOOK.md` §3.)
4. Fix the port, re-run the failing probe, then the full suite.

### 2.2 A PARSE/compile error instead of a run

Typical causes, in order of likelihood:

- **A script references an autoload by bare identifier** (`Audio.play(...)` instead
  of `Svc.audio.play(...)`). Under `godot -s` a custom SceneTree replaces the main
  loop and project autoloads are neither instanced nor compilable — a bare autoload
  name is a parse error in any script the probe loads (`GM_PORTING_PLAYBOOK.md` §2;
  `godot/services/svc.gd` header documents the why). Fix the gameplay code to go
  through `Svc.*`, not the probe.
- **A new `class_name` file wasn't imported** — run the `--import` command (§1.1)
  once, then retry.
- A real syntax error in whatever you just edited (the error names file:line).

### 2.3 A hang (no output, or output stopped)

- probe_player "hanging" **after** `PROBE_PLAYER_OK` is its normal wedge (§1.5) —
  kill it and move on.
- Anything else: the process is wedged. Detect: `Get-Process Godot* |
  Select-Object Id, CPU, StartTime` twice a few seconds apart — climbing CPU with
  no new output = busy-wedge. Kill with `scripts/kill_stray_godot.ps1`. Then check
  the captured output tail for where it stopped, and stderr for `SCRIPT ERROR`.
- Never leave a wedged process running "to see if it finishes" — it starves every
  later run on the machine (`GM_PORTING_PLAYBOOK.md` §2).

### 2.4 Why probes boot differently from the game

At game boot, `godot/project.godot`'s `[autoload]` list instances the six services
(Events, Pad, Audio, Save, Game, Data). Under `-s` none of that happens — probe_services'
very first check asserts `get_node_or_null("Audio") == null` ("autoloads absent
under -s (the documented constraint)"). The bridge:

- `godot/tests/service_boot.gd` — `ServiceBoot.install(root)` instantiates the same
  six scripts by path and adds them under the same node names. Its list is kept "in
  lockstep with [autoload] in project.godot" (its own header). Idempotent.
- Each service self-registers on the `Svc` static locator **in `_init()`**
  (`services/*.gd`: `Svc.save = self`, etc.) — in `_init` and not `_enter_tree`
  because nodes added during `SceneTree._init` are not yet in-tree (`_enter_tree`
  never fires there). Note: `svc.gd`'s header comment says "_enter_tree"; the code
  registers in `_init()` — trust the code (this stale-header warning's home is
  z2-architecture-contract §2.2; if the header gets fixed, update both places).
- Consequence of the same not-in-tree rule: **group queries return nothing during
  `_init`** — probe_enemy_ai runs its group-dependent GOC-pool test via
  `call_deferred("_pool_and_finish")` on the first real frame. Copy that pattern
  for any new group-dependent check.

Probes that exercise service-using code call `ServiceBoot.install(get_root())`
first (probe_services, probe_enemy_ai do; the pure-physics probes don't need it).

---

## 3. The manual-tick model (what a probe actually is)

Probes do not run the game loop. They build actors and tick them by hand:

- **Construction**: `Player.new()` / `EnemyWalker.make("Octorok01", 1)` / etc.;
  assign `solid` (a `PackedInt32Array` grid), `solid_w`, `solid_h`; place with
  `place_at(cell_x, cell_y)` (8-px cells) or `place_px(x, y)`; then loop
  `p.tick()` / `e.tick(player)` N times and assert.
- **Worlds** are either real maps (see runways below) or synthetic grids built
  inline (probe_player's 20×10 hazard world with a spike and a lava pool;
  probe_palace's 40×40 elevator shaft).
- **Input** is forced, not polled from a keyboard. Two styles, both verified:
  - write `GameInput` statics directly per tick (probe_player's `_input_held(bits)`
    / `_input_none()` helpers; also sets `jump_*`/`attack_*` booleans);
  - set `GameInput.force_held = <NES mask>` then `GameInput.poll()` (probe_services,
    probe_enemy_ai) — `poll()` short-circuits on `force_held` and derives
    pressed/released edges from the previous frame.
- **Time**: `Engine.get_physics_frames()` never advances under manual ticking —
  actors keep per-instance counters instead (`GM_PORTING_PLAYBOOK.md` §2). Do not
  write a probe check that waits on engine frame counters.
- **Determinism**: global RNG is seeded at probe start — `seed(1337)` in
  probe_player (comment: "EnemyBot hop AI uses global randi(); keep the probe
  deterministic"), probe_overworld, probe_enemy_ai; `seed(1)` in probe_services
  (before its EnemyDef randomness). probe_palace and probe_load_all are unseeded
  (fully deterministic content). New probes with any `randi()` in the code under
  test must seed first.
- **Runways**: physics probes scan REAL maps for a flat stretch —
  probe_player tries `["PalcA_016", "WestA_062", "TownA_252", "EastA_014",
  "EastA_104"]` for a 14-cell run with 10 rows of headroom; probe_enemy_ai wants a
  20-cell run from 4 maps. Gotcha (notes/PROGRESS.md, "Probe gotchas"): EastA_014's
  bottom-left pocket is **enclosed** (a walk test there hits a real cliff) and left
  map edges are **open exits** — which is why the runway finder demands headroom
  and scans multiple maps. If a runway check fails after map data changes, suspect
  the map/loader before the physics.

---

## 4. In-game instruments (main scene test hooks)

All parsed in `godot/scripts/main.gd` from `OS.get_cmdline_user_args()` — i.e. the
flags go **after a bare `--`** on the command line. Verified in source 2026-07-05;
the full flag/debug-key inventory is owned by **z2-config-and-flags** — this table
covers the diagnostic ones.

| instrument | what to read from it (verified in code; flag SEMANTICS catalog: z2-config-and-flags §2) |
|---|---|
| `--hitboxes` / **H key** | Toggles the `HitboxOverlay`: PC bounding box **cyan**, `sword_box()` **yellow**, `sword_box2()` **orange**, every enemy body box **red**. Windowed use only (it draws); the flag just pre-enables it. |
| `--frames=N` | Headless logic run: after boot, awaits N physics frames, prints `ROOM_NOW <room> scene=<s> pc=(x,y)` on every room transition, then `QUIT frames=N final_room=<room> scene=<s> pc=(x,y)` and quits. THE way to test movement/exit logic without a window. |
| `--force=<mask>` | Sets `GameInput.force_held` to a raw NES mask: **R=1 L=2 D=4 U=8 B=64 A=128** (sum them: 129 = A+right). Caution: the force path skips the keyboard's opposing-direction guard, so masks like 3 (L+R) create pad states real hardware can't. |
| `--walk=R` / `--walk=L` | Sugar for `--force=1` / `--force=2`. |
| `--spawncell=X,Y` | Overrides the player-spawn ground-search seed cell (8-px cells). The spawner scans DOWN from (X,Y) for the first solid cell and places the player at cell (X−1, that row). Only matters when a player spawns (home scene or `--play`). |
| `--debugpal` | Renders the 8-square palette strip through the PalcA_016 BGR1 material and prints `TABLE BGR1: ...`; expected row per the code comment: `FCFCFC B2B2B2 010101 010101 FCFCFC B2B2B2 010101 010101`. |
| `--shot=path.png`, `--shotdelay=N` | Screenshot after N frames, then quit. **Windowed only — hangs under `--headless`** (no viewport is ever rendered; verified the hard way, session logs 2026-07-05). Since agents must not launch the windowed game, treat these as user-only. F12 in-game saves `user://shot.png`. |

Related but not diagnostics (see z2-config-and-flags): `--scene=<name>`,
`--overworld`, `--owcell=x,y`, `--play`, `--autostab`, `--bot`, `--onelev`.

Worked example — measured 2026-07-05 (exit 0, ~2 s, no stray left):

```powershell
Set-Location Q:\claude_code\z2-gm-port
& "Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe" --headless --path godot -- --scene=TownA_007 --walk=R --frames=60
# ... QUIT frames=60 final_room=_TownA_9 scene=TownA_007 pc=(348,184)
```

Read it as: Link spawned at the home spawn, held Right for 60 frames, ended in room
`_TownA_9` at pixel (348,184). Assert on those printed values in scripts; they are
deterministic for a fixed scene+spawn+input.

---

## 5. Measurement recipes

### 5.1 Sprite pixel extents with PIL (settles draw/anchor disputes)

Extracted sprites live one directory per sprite: `extracted\sprites\<name>\<name>_<frame>.png`
(727 sprite dirs as of 2026-07-05). Sprite canvases are oversized and slotted —
when draw math contradicts itself, measure the opaque extents instead of arguing
(`GM_PORTING_PLAYBOOK.md` §1). Tested snippet (Python 3.10 + PIL are on PATH):

```python
import sys
from PIL import Image

path = sys.argv[1]
img = Image.open(path).convert("RGBA")
alpha = img.getchannel("A")
w, h = img.size
px = alpha.load()
rows = [y for y in range(h) if any(px[x, y] > 0 for x in range(w))]
cols = [x for x in range(w) if any(px[x, y] > 0 for y in range(h))]
print("canvas %dx%d" % (w, h))
print("opaque rows %d..%d (%d tall)" % (rows[0], rows[-1], rows[-1] - rows[0] + 1))
print("opaque cols %d..%d (%d wide)" % (cols[0], cols[-1], cols[-1] - cols[0] + 1))
```

Actual outputs (2026-07-05), reproducing the documented Horsehead slotting
(head rows 0–15, torso 16–31, on 16×48 canvases):

```
> python pil_extents.py extracted\sprites\spr_Horsehead_body1A\spr_Horsehead_body1A_0.png
canvas 16x48
opaque rows 16..31 (16 tall)
opaque cols 0..15 (16 wide)

> python pil_extents.py extracted\sprites\spr_Horsehead_head1\spr_Horsehead_head1_0.png
canvas 16x48
opaque rows 0..15 (16 tall)
opaque cols 1..15 (15 wide)
```

This is how "boss knee-deep in the floor"-class disputes get settled: `hh` comes
from the base sprite canvas (48), not from where the pixels sit.

### 5.2 Check census and runtime counting

See §1.4 — run the census after any probe edit and compare static vs runtime counts;
a gap = silently skipped checks (the §1.5 enemy_ai abort was found exactly this way).

### 5.3 Timing a probe

`run_all_probes.ps1` prints per-probe seconds. For a one-off:

```powershell
$sw=[System.Diagnostics.Stopwatch]::StartNew()
& "Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe" --headless --path godot -s tests/probe_palace.gd
$sw.Stop(); $sw.Elapsed.TotalSeconds
```

Kill strays first — a wedged process inflates every timing.

### 5.4 GML grid disputes → mini-interpreter, not hand-reading

When a probe literal depends on a GML `ds_grid`/`ds_list` builder, do NOT trace it
by hand. The repo precedent: `scripts/extract_combat.py` (`parse_grid` — "a tiny
interpreter tracks local var assignments (var X = e; X = e; X++) so the
variable-indexed rows … resolve") and `scripts/extract_spawns.py` (`ev()` with the
`POSTINC` rule — its comment records that a naive `+` split "silently dropped every
house-door exit"). The step-by-step recipe with a worked example is owned by
**z2-analysis-toolkit**.

---

## 6. Shipped scripts (in this skill's `scripts\` directory)

Both are PowerShell 5/7-compatible, read-only with respect to the repo (logs go to
`$env:TEMP`), and were tested green on 2026-07-05.

### 6.1 `run_all_probes.ps1` — the suite runner

Runs the probes **sequentially**, watches each probe's output for its verdict line
(exit codes alone can't judge probe_player, §1.5), kills stray Godot processes
before/after every probe and on exit, and prints a summary table. Exit 0 iff every
probe verdict is OK.

```powershell
# full suite
powershell -File .claude\skills\z2-diagnostics-and-tooling\scripts\run_all_probes.ps1
# subset / bigger budget
powershell -File ...\run_all_probes.ps1 -Probes probe_services,probe_load_all
powershell -File ...\run_all_probes.ps1 -EnemyAiTimeoutSec 600
```

Parameters: `-GodotExe` (default the canonical 4.7 console binary), `-RepoRoot`
(default: resolved from the script location), `-TimeoutSec` (180, fast probes),
`-EnemyAiTimeoutSec` (480 — generous on purpose; see §1.2 runtime volatility),
`-GraceSec` (6 — wait after a verdict line before declaring a wedge), `-LogDir`
(default `$env:TEMP\z2_probe_logs` — per-probe `.out.txt`/`.err.txt` kept for
inspection), `-Probes` (default all six).

Result classes: `OK` (verdict OK seen; note says `exit 0` or `no self-exit
(wedged); killed`), `FAIL` (failure verdict seen, or exit without any verdict —
the note then points at the logs for the crash/parse error), `TIMEOUT` (no verdict
within budget; process killed).

Measured full-suite run, 2026-07-05 (all six OK, suite wall time ≈ 15 s):

```
probe              result     seconds     checks  note
probe_services     OK             0.6       63/0  exit 0
probe_player       OK             6.6       85/0  no self-exit (wedged); killed
probe_enemy_ai     OK             1.1      127/0  exit 0
probe_palace       OK             0.5       30/0  exit 0
probe_overworld    OK             0.5       29/0  exit 0
probe_load_all     OK             3.4        0/0  exit 0
```

### 6.2 `kill_stray_godot.ps1` — process hygiene

Lists and force-kills every `Godot*` process, waits for real teardown (freshly
killed processes linger in `Get-Process` for a moment), and reports survivors.
Exit 0 when none remain. Run it after ANY batch that touched headless Godot —
and note it also kills an open Godot editor, the accepted trade on this
headless-operated machine.

```powershell
powershell -File .claude\skills\z2-diagnostics-and-tooling\scripts\kill_stray_godot.ps1
```

---

## 7. When NOT to use this skill

- **Pass/fail POLICY, evidence bar, adding a probe, the literals-from-GML rule** —
  z2-validation-and-qa (this skill tells you how to run and read instruments; that
  one tells you what counts as proof and when a literal may change).
- **"The game does X wrong, where do I start?"** symptom→cause triage —
  z2-debugging-playbook.
- **Running/soaking the game, scene jumps, exports, re-extraction pipeline** —
  z2-run-and-operate.
- **Full CLI-flag / debug-key / data-file inventory** — z2-config-and-flags.
- **Environment setup, binaries, import discipline from scratch** — z2-build-and-env.
- **Reading GML / id spaces / extracted/ navigation** — z2-gml-reference.
- **First-principles proof recipes (anchor round-trips, 4.4 derivations, grid
  mini-interpreter walkthrough)** — z2-analysis-toolkit.
- **Why past incidents happened** — z2-failure-archaeology.

---

## 8. Provenance and maintenance

Authored 2026-07-05 from: probe sources (`godot/tests/*.gd`), `godot/tests/service_boot.gd`,
`godot/services/svc.gd` + `services/*.gd`, `godot/scripts/main.gd` (flag parsing at
the `OS.get_cmdline_user_args()` loop; HitboxOverlay class; `--frames` block),
`godot/scripts/game_input.gd`, `GM_PORTING_PLAYBOOK.md` §1–3, repo `CLAUDE.md`,
`notes/PROGRESS.md` (EastA_014 gotcha), plus live measured runs of the full suite,
one `--frames` game run, and the PIL snippet — all executed and observed 2026-07-05.

Volatile facts — re-verify before relying on exact numbers:

| fact (as of 2026-07-05) | re-verify with |
|---|---|
| runtimes: services 0.6 s, player verdict ~0.6 s (wedge), enemy_ai 1.1 s, palace 0.5 s, overworld 0.5 s, load_all 3.4 s | `powershell -File ...\scripts\run_all_probes.ps1` |
| check counts 63/85/137(127 run)/30/29/0; suite 334 OK lines | census command in §1.4, then a suite run |
| probe_player wedges (unreachable `quit()`) | tail of `godot/tests/probe_player.gd` (`_stab_fires_beam`) — if someone fixed it, drop the wedge caveats |
| probe_enemy_ai line-980 SCRIPT ERROR skips 10 Area-VIII checks | `Select-String $env:TEMP\z2_probe_logs\probe_enemy_ai.err.txt -Pattern 'SCRIPT ERROR'` after a suite run |
| scene JSONs found: 663; 727 extracted sprite dirs | probe_load_all output; `(Get-ChildItem extracted\sprites -Directory).Count` |
| home scene `TownA_007` (temp test spawn), flag list | `Select-String godot\scripts\main.gd -Pattern 'HOME_SCENE|begins_with\("--'` |
| Godot binary path `Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe` | repo `CLAUDE.md`; `Test-Path` it |

If any probe's verdict string or the `check()` output format changes, update §1.2/§1.3
AND the `$VERDICTS` table inside `scripts/run_all_probes.ps1` in the same commit-less
change (no git here — same edit session).
