---
name: z2-debugging-playbook
description: >-
  Use when debugging a live symptom in the z2-gm-port repo
  (Q:\claude_code\z2-gm-port): something feels off / off-center / biased /
  half a block wrong; a system is silently dead with no errors (encounters
  never spawn, a lookup never matches); an enemy has the wrong art or wrong
  behavior; colors are wrong game-wide or tinted per-pixel; a probe fails with
  a parse error, hangs, or pegs the CPU; group queries come back empty inside
  a probe; the player gets chain-stun-locked on touch; the sword visually
  touches but misses, or clips through blocks; entities are misplaced only in
  large rooms; the exported build renders no tiles; an elevator won't ride up.
  Gives a symptom→triage table, the traps that cost real time, and
  discriminating experiments (--frames, --force, --hitboxes, one-frame probe
  repros, PIL pixel measurement). NOT for the deep incident chronicle
  (z2-failure-archaeology), probe-output interpretation
  (z2-diagnostics-and-tooling), evidence policy (z2-validation-and-qa), or
  change gating (z2-change-control).
---

# z2-debugging-playbook — symptom → triage for this port's failure modes

This repo is a **behavior-exact port** of ZALiA (a GameMaker Studio 1.4
Zelda II fan-game, decompiled into `extracted/`) to Godot 4.7 (`godot/`), now
in a clean-architecture rewrite that must preserve gameplay exactly. Almost
every bug here has been one of a small number of recurring shapes. This skill
is the fast path from a symptom to the right first check, with the historical
incident that proves the shape is real.

All paths are relative to the repo root `Q:\claude_code\z2-gm-port` unless
absolute. Shell examples are PowerShell (the primary shell on this machine).

## Vocabulary (defined once)

| Term | Meaning |
|---|---|
| **GM / GML** | GameMaker Studio 1.4 / GameMaker Language. The decompiled source in `extracted/code/` (2,066 `.gml` files) is the behavioral ground truth. |
| **probe** | A deterministic headless test script in `godot/tests/` (fixed seed, manual `tick()` loops, exact-value asserts). Six probes: `probe_services`, `probe_player`, `probe_enemy_ai`, `probe_palace`, `probe_overworld`, `probe_load_all`. They print `OK`/`FAIL` per check and end with `PROBE_*_OK`/`ALL ... PASSED` or a failure line. Exit codes (`quit(1)` on failure / `$LASTEXITCODE`) are trustworthy for every probe **except probe_player**, whose `quit()` is unreachable — it prints `PROBE_PLAYER_OK` then wedges (observed 2026-07-05): judge it by the token, then kill the process (z2-diagnostics-and-tooling §1.5). |
| **4.4 fixed point** | GM speeds are signed bytes: value/16 px per frame, wrapped `& 255` (224 = −2 px/f). Kernel: `godot/core/fixed_math.gd`. Never float-ify (CLAUDE.md hard rule). |
| **xl / yt / ww / hh** | Instance top-left x, top-left y, width, height. GM instance `(x, y)` is the sprite ORIGIN (usually its centre); `xl = x − sprite_xoffset`. `ww/hh` come FROM the base sprite. See GM_ARCHITECTURE.md §1. |
| **timer_b** | GM's slow clock: one unit = 21 frames. Some durations (PC iframes = 4) count in **units**, not frames. |
| **SCS** | The sword collision-scan **point** — sword-vs-WORLD (tiles/solids) is a 1–2 point scan, a completely separate pipeline from sword-vs-enemy boxes. GM `PC_update_2b`; port `player.sword_scan_point()` + `godot/world/tile_world.gd tick_break()`. |
| **GOB / GOC** | GM's GameObject (actors) / projectile pool (32 slots). Port: `godot/scripts/game_obj.gd`, `projectile.gd`. |
| **UTMT** | UndertaleModTool (`tools/UTMT_CLI/UndertaleModCli.exe`) — the decompiler. `extracted/` is regenerable output; never hand-edit. |
| **cs bits** | Per-object contact sensors: 1 right, 2 left, 4 grounded, 8 ceiling (`game_obj.gd`); GM adds 16 = touching PC, 32 = sword-hit latch (GM_ARCHITECTURE.md §3, §6). |

## 0. Ground rules before you debug anything

1. **Believe the specific symptom.** "Biased right", "half a block", "knee-deep"
   each pointed at one exact constant (GM_PORTING_PLAYBOOK.md §5). Do not
   round a precise user report up to a vague one.
2. **Never guess GM behavior.** Read the script in `extracted/code/`, or STOP
   and name the exact file you need (CLAUDE.md hard rule). An educated guess
   here is how the costliest incidents started.
3. **Reproduce before fixing** — ideally as a probe check (see §3.1).
4. **Never edit a probe's expected literal to match the port's output.** New
   literals must be derived from the GML with a citation. The sword-box probe
   once encoded the port's own buggy math and passed for weeks while the
   anchor was 8px off (GM_PORTING_PLAYBOOK.md §3). Policy details:
   z2-validation-and-qa.
5. **After any fix: run all six probes** and end by telling the user exactly
   what to eyeball in-game — there is **no display in this environment**, so
   every visual claim needs the user's eyeball pass (CLAUDE.md).

## 1. Symptom → triage table

Numbers in "Where" are 2026-07-05 line anchors; grep the named symbol if they
drift.

| # | Symptom | First check | Discriminating experiment | Historical incident |
|---|---|---|---|---|
| 1 | Something **feels off-center / biased / half a block off** (placement, reach, feet in floor) | **Audit anchors FIRST.** Is the code treating a centre as a top-left (or vice versa)? Spawn-data (x,y) = instance **TOP-LEFT** (canon #2); sword boxes anchor at the **PC centre** (`xl + 8`, canon #3); `ww/hh` come from the **base** sprite; bosses have **no gravity** (canon #5). GM_ARCHITECTURE.md §1. | Ask the user to run windowed with `--hitboxes` (or press H) — the overlay draws sword/body/shield boxes (`main.gd` `HitboxOverlay`). An anchor bug shows as a box offset by exactly ww/2 or hh/2. Then prove the anchor from the GML create-path round-trip + terrain fit, not sprite-origin inspection (see §2.1). | Three separate user reports — "hitboxes biased right" (7px reach right vs 22 left), "enemies spawn shifted", "Horsehead knee-deep in floor" — were each an anchor off by exactly ww/2 or hh/2. A formally SUPERSEDED centre-anchor ruling shifted every data spawn 8px (GM_ARCHITECTURE.md §1; `player.gd sword_box()` comment). |
| 2 | A system is **silently dead — no errors, nothing happens** | JSON + strict typing: `JSON.parse_string` returns all numbers as **floats**, and GDScript `in`/`has()` compare strictly — `32 in [32.0]` is **false**. Look for raw JSON arrays used in membership tests; coerce to `PackedInt32Array` at load. | Print the two sides of the failing membership test with `typeof()`. Locked by asserts in `probe_overworld.gd` ("BIOME → ENCOUNTER ROOM" block). | The entire overworld encounter system was dead — `_ow_biome` never matched, no encounter ever fired, zero errors. Fix: coercion at load (`main.gd` ~:219, comment states the trap verbatim). |
| 3 | **Enemy has wrong art or wrong behavior** | Id-space misbinding. Numeric sprite ids are GM **resource-order** indices → resolve via `extracted/meta/sprites_order.txt`; object ids via `extracted/meta/objects_order.txt` (format: `id<TAB>name`). **Never trust name prefixes**: `SpBaA` is the **Bago** spawner (not Bot), `MoblB` is "Grunt" (not a Moblin variant). Check `SPAWNER_MAP` in `main.gd` (~:83). | Grep the id in both order files; compare against `godot/data/sprites_meta.json` (baked by `scripts/bake_sprites_meta.py`). If art looks near-right but wrong: measure the frame with PIL (§3.5). | `SpBaA` "BagoSpawner" emitted Bots for weeks; an alphabetized sprite dump had destroyed the id mapping (GM_PORTING_PLAYBOOK.md §1). Four spawners were misbound at once — none of the four real enemies existed in the port (session log, 2026-07-04; end state = today's `SPAWNER_MAP`). |
| 4 | **Colors wrong game-wide** (every palette shifted) | The palette LUT pipeline: GM's `dl_COLOR` builder uses boundary snaps `_a = (_a & 240) + 15`; missing one shifts the whole 256-entry LUT from that point on. Also: GM color ints are **BGR**. Check `scripts/extract_palettes.py` handles the snap (it does — grep `& 240`). | Diff `godot/data/palettes.json` before/after a re-extraction; spot-check a known color index against the `p_init.gml` literals. | Every palette was corrupted once by a missed snap (GM_PORTING_PLAYBOOK.md §1); session log adds the tell — every color from index 0x0E on shifted, NES white came out peach (corroborate before relying). |
| 5 | **Colors wrong per-pixel** (tint multiplied by the art) | Godot 4 `canvas_item` shader: in `fragment()`, `COLOR` arrives **pre-multiplied by the texture sample**. Capture the modulate via a `varying` in `vertex()` instead. | Set a flat modulate like `#B2B2B2` — if red-keyed pixels come out `#B20000`, it's the premultiply trap (notes/PROGRESS.md session 1). | Session 1's first shader bug; the palette-swap shader uses the varying pattern since. |
| 6 | **Probe fails with a PARSE/compile error** | Two usual causes: (a) a script names a project **autoload** as a bare identifier — under `godot -s` autoloads don't compile; reach services via the `Svc` locator + `ServiceBoot.install(get_root())` (mechanism: z2-architecture-contract §2.2; probe-boot side: z2-diagnostics-and-tooling §2.4). (b) A new `class_name` file was added without running `--headless --import` first. | Run the import pass (§5) and re-run. If it still fails, grep the failing script for bare autoload names. | Both are CLAUDE.md hard-rule territory; the playbook (§2) records each being learned the hard way. |
| 7 | **Probe hangs / CPU pegged / later runs stall** | A wedged headless Godot process. They linger after runs, burn CPU forever, and starve subsequent launches. Known shapes: `probe_player` ALWAYS wedges after printing its verdict (unreachable `quit()` — judge by the token, kill the process; z2-diagnostics-and-tooling §1.5); `probe_enemy_ai` runs in seconds on a clean machine (1.1 s measured 2026-07-05) but has taken >2 min under wedge contention — budget generously; `--shot` never completes headless (§3.2). | `Get-Process Godot* \| Select-Object Id,CPU,StartTime` — a stale PID with climbing CPU and an old StartTime is a wedge. Kill: `Stop-Process -Name 'Godot*' -Force` (playbook §2) or `taskkill /PID <n> /F`. | CLAUDE.md: "Kill stray Godot processes after batches (they wedge)." A green probe run can still leave a lingering process (session log, 2026-07-05). |
| 8 | **Group queries empty inside a probe** (`get_nodes_in_group` returns nothing) | Nodes added during `SceneTree._init` are **not yet in-tree**: group queries return nothing and `_enter_tree` doesn't fire. Do registration in `_init`, but defer group-dependent checks to a deferred call. | See `probe_enemy_ai.gd` (~:442): `call_deferred("_pool_and_finish")` with the comment "group queries need a running tree". Copy that pattern. | The GOC pool test only works because it runs deferred (playbook §2). |
| 9 | **Player chain-stun-locked on touch** | Iframe duration units. GM sets `iframes_timer = 4` but ticks it only when **timer_b** wraps — 4 units ≈ **84 frames**. A port that decrements per frame gives 4 frames of mercy. Port constant: `Player.IFRAMES_HIT = 84` (`player.gd` ~:124–128, comment derives it). | Count frames between accepted hits in a probe loop; compare against 84. | The stun-lock feel bug: iframes were being spent 21× too fast (canon #4; GM_ARCHITECTURE.md §4). |
| 10 | **Sword visually touches an enemy but misses** — or hits things it shouldn't | Two separate pipelines. Sword-vs-**enemy** = rect overlap of `SwordHB` (blade, centre-anchored) and `SwordHB2` (grounded-forgiveness box) against the enemy `BodyHB`, resolved by `GameObj.resolve_sword_hit` with a **one-hit-per-continuous-overlap latch** (`_sword_latch`, GM cs&32). Sword-vs-**WORLD** = the 1–2 point SCS scan (§ Vocabulary). Check the right pipeline; then check the enemy's `react_sword` mask in `godot/data/combat.json` — some enemies intentionally clank or pass through (see §2.7). | `--hitboxes` overlay for the boxes; for world strikes, log `player.sword_scan_point()` for the stance in question. Horizontal stabs probe the tip, then a second point 8px closer (`tile_world.gd tick_break`). | "Sword clips through blocks / half-blocks survive": world strikes are a point scan and breakables are 2×2 cells that must be broken from the aligned top-left (`tile_world.gd align_block`; GM_ARCHITECTURE.md §5). The right-bias incident is row 1. |
| 11 | **Entities misplaced only in LARGE rooms** (fine in one-screen rooms) | Two extraction-side causes: (a) multi-page room-dimension vars — `set_rm_data` recomputes `clms0, clmA = clms0−4, rows0, row0 = rows0−32`… per room; if not applied, spawns land relative to the top-left page (`scripts/extract_spawns.py apply_room_dims`, docstring says exactly this). (b) Tiled **tile** objects (they have a `gid`) are **bottom-left anchored**: real cell row = `y/16 − 1` (`scripts/extract_ow_world.py` ~:93, `extract_ow_exit_spawns.py` ~:44). | Compare one misplaced entity's JSON coords against the GML `data_spawn` line for that room; check whether the error equals a page offset (multiple of the room-page size) or exactly one 16px row. | Multi-page rooms once spawned everything top-left (session log; end state = `apply_room_dims`). The bottom-anchor off-by-one broke palace entry AND overworld landing (session 15; both extractors carry the fix + comment). Rafts/`scene_owrc` are still under the same suspicion — open. |
| 12 | **Exported build renders no tiles** (works in editor) | `DirAccess.get_files()` cannot enumerate `res://` PNGs inside an exported PCK (imported PNGs become `.ctex`). TileDB reads `godot/data/tilesets_manifest.json` instead, with a DirAccess fallback for the editor (`godot/scripts/tile_db.gd` ~:51–59). Any NEW code that enumerates res:// directories will re-introduce this. | The log tell: `cells:0 skip:1886` in the exported build vs `cells:1886 skip:0` after the manifest fix (notes/PROGRESS.md session 15). | First export rendered zero tiles; fixed by the manifest (session 15). |
| 13 | **Elevator won't ride up / stops early** | The 24px end plates **overhang** the 16px shaft. Blocking checks must probe the **shaft core** columns (`xl+4` / `xl+12`), not the plate edges — a solid beside the shaft must not block the ride. | `probe_palace.gd` "ELEVATOR GATING" block (~:105–120) is the executable spec: plate-edge solid does NOT block, shaft-core solid does. Extend it for the failing room's geometry. | The gating distinction is pinned by probe because getting it wrong reads as "elevator can't ride to top". |
| 14 | **Encounter blobs never spawn on the overworld** | Row 2's trap applied to biome masks: `ow_enc["biome_tiles"]` must be coerced to `PackedInt32Array` at load or `_ow_biome` never matches (`main.gd` ~:218–223). Note blobs floating over ALL terrain is CORRECT — GM applies no solidity to them (`ow_monster.gd` ~:32). | `probe_overworld.gd` asserts the FIELD/SWAMP masks and that the coercion is what makes the lookup work. Run it first. | The dead-encounter incident (row 2) — this is its concrete site. |
| 15 | **Content simply absent** (doors lead nowhere, items/exits missing) | Extractor silent drops. The extraction pipeline has four known drop shapes, all now handled — but any NEW extractor (or regression) can reintroduce them: `_a++` as a standalone call argument (`extract_spawns.py` POSTINC, comment: "this silently dropped every house-door exit"); assignment-form calls `_dk = data_spawn(...)`; variable-indexed grid writes (handled by `extract_combat.py`'s mini-interpreter, header comment); boundary snaps (row 4). | Re-run the extractor and **diff the JSON output byte-wise** against the checked-in version; row counts are the tell (160 door exits, 172 item spawns were once missing — playbook §1, PROGRESS session 10). | The `_a++` drop hid 160 door exits → spell wizards unreachable; combat.json rows ≥26 were all zeros INCLUDING the PC's own body rows 26/27 (session log; end state = the mini-interpreter, and `player.body_box()` uses rows 26/27/28 today). |

## 2. The traps, in slightly longer form

Deep incident history (full chronology, evidence trail, status) lives in
**z2-failure-archaeology**. These are the debug-time versions.

### 2.1 Anchors — the #1 source of "feels off" (audit these first)

- GM instance `(x, y)` = the **sprite origin**; spawn-data `(x, y)` = instance
  **TOP-LEFT** (an earlier centre-anchor ruling is formally **SUPERSEDED** in
  GM_ARCHITECTURE.md §1 — do not re-litigate). Sword boxes anchor at the PC
  **centre** (`xl + 8`); `ww/hh` come from the base sprite.
- **Bosses are the exception** (`Boss_init_2b` re-runs `set_xy` after a
  deferred sprite swap); Horsehead is FROZEN at his user-verified offset
  pending the boss-anchor audit — do not "fix" his placement.
- Full incident record + reopen conditions: **z2-failure-archaeology E1**;
  the worked round-trip + terrain-fit proof recipe: **z2-analysis-toolkit**.

### 2.2 The id spaces (three — see z2-gml-reference §4)

Decompiled numeric ids are **resource-order** indices, not stable names.
`extracted/meta/sprites_order.txt` and `objects_order.txt` are the only
truth (regenerate with `scripts/dump_sprites_order.csx` — note: no
`ScriptMessage` calls in `.csx`, it hangs the UTMT CLI). Script ids resolve
via `extracted/meta/scripts_index.json`. Name prefixes lie (§1 row 3).

### 2.3 Extractor silent drops

GML data builders are hostile to casual parsing: post-increment arguments,
assignment-form calls, self-referential `ds_grid_set` chains with local vars
and `sprite_get_*` calls, boundary snaps. Rule (playbook §1): **evaluate grid
builders mechanically** — a small Python mini-interpreter
(`extract_combat.py parse_grid` is the model) — never by hand, and diff
re-extractions byte-wise. If you write a new extractor, test it against a
region of the table you can verify independently.

### 2.4 GML reading traps that masquerade as port bugs

- Truthiness is `> 0.5`: with `xScale ∈ {1, −1}`, `if (x_scale_prev)` is a
  **facing test** (−1 is falsy) while the same expression's arithmetic uses
  the numeric −1. Truthiness branches on ±1 vars are never dead code
  (playbook §1; GM_ARCHITECTURE.md §5).
- "Weird large constants" assigned to speeds are negative 4.4 bytes
  (224 = −2 px/f).
- `isVal(x, a, b, …)` = equality-with-ANY, not a range; `sign_(0)` = −1;
  `& 255` on coordinates is a screen-band check.

### 2.5 timer_b units

`g.counter1` is the global frame counter behind `& mask` cadences; `timer_b`
ticks once per 21 frames. When porting a duration, ask **which clock ticks
it** in `update_game_timers` — PC iframes (4 units = 84 frames) was the
incident (§1 row 9).

### 2.6 The sword's two pipelines

Enemy hits: `sword_box()` / `sword_box2()` (both centre-anchored at `xl+8`)
vs enemy `BodyHB`, through `resolve_sword_hit` (latch, SwordHB2
grounded-forgiveness, `react_sword` mask). World strikes: the SCS point scan
→ `TileWorld.tick_break` (tip + one point 8px closer on horizontal stabs;
breakables align to the 2×2 block top-left). A symptom that conflates them
("sword hits enemies but not blocks") is not one bug — triage each pipeline
separately.

### 2.7 Design decisions that LOOK like bugs — do not "fix"

| Looks like | Actually | Source |
|---|---|---|
| Sword pokes 2px further sometimes facing right | `qual_SwordHB_xoff_bug` — OG exploit, ships ACTIVE (`mod_fix` defaults off) | `player.gd sword_box()` comment; GM_ARCHITECTURE.md §5 |
| TektA/WizaA/MagnA take sword damage when GM data says clank/immune | `react_sword` masks intentionally NOT applied — verbatim masks would make them unkillable until FIRE/THUNDER spells exist | DEFERRED.md "Combat" |
| Encounter blobs float over mountains/water | GM applies no solidity to enc instances | `ow_monster.gd` comment |
| NPCs greet on the ATTACK button, not Up | Fangame binding (GM `NPC_update_2`); Up is doors/services | `main.gd` NPC-talk block comment |
| Room change shows an empty screen for 43 frames, then a 9-frame walk-in | GM: `update_change_room.gml` (9 + 34, + 8 for big rooms), `PC_spawn.gml`. The old 28-frame ramp is gone (2026-12-22) | `main.gd _update_change_room`, `_pc_spawn`; `Player.enter_room` |
| Combat resolves mid-tick per enemy instead of a tidy post-tick pass | Deliberate: a post-tick resolver would reorder resolution and break probe exactness | ARCHITECTURE.md §III "Combat tail dedup" note |
| Same-type enemies don't animate in lockstep | Port uses per-instance counters instead of GM's global `g.counter1` — known cosmetic deviation | DEFERRED.md "GM global-frame anim sync" |
| Stand-stab whiffs grounded 16px crawlers | Session-log claim: matches GM (crouch-stab is the real Zelda II answer) — corroborate against `PC_update_sword_hb` geometry before relying | session log, 2026-07-04 |

If a "fix" would touch one of these, route through z2-change-control first.

## 3. Discriminating experiments (the toolbox)

### 3.1 Build a one-frame probe repro FIRST for feel bugs

Turn the report into the smallest deterministic assertion before touching the
fix. Worked example in `probe_enemy_ai.gd`: "GELDARM: a neck-stab scrunches
it on frame 1 (no exclusion/cooldown)" — the port had an exclusion + cooldown
the GM lacks; the one-frame repro (`scrunch_dir 0→1 in one frame`) encoded
the GML truth, and per playbook §3 that repro then caught two later
regressions. Pattern: construct the actor directly (`EnemyEmplace.make(...)`),
feed it a synthetic `player`, tick once, assert the exact state change.

### 3.2 Headless logic runs: `--frames=N`, never `--shot`

Game-side flags go **after `--`** (they're read via
`OS.get_cmdline_user_args()`). `--frames=N` runs N physics frames, prints
`ROOM_NOW ...` on every room change and a final
`QUIT frames=N final_room=... scene=... pc=(x,y)`, then quits — a complete
headless reachability/movement experiment (`main.gd` ~:326–339).

```powershell
$GODOT = "Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe"
# Walk Link right for 300 frames from a chosen scene and print where he ends up:
& $GODOT --headless --path godot -- --scene=DthMt_006 --play --frames=300 --walk=R
```

**Do not use `--shot=` headless**: repo docs state windowed screenshots don't
work in this display-less environment (DEFERRED.md "Systems"), and session
logs record `--shot` hanging rather than erroring under `--headless`. Shots
are for the user's windowed runs.

### 3.3 Forcing raw input: `--force=<mask>`, `--walk=R/L`

`GameInput.force_held` overrides the keyboard entirely while nonzero
(`game_input.gd`). NES bit values (`game_input.gd` constants):

| Bit | Button |
|---|---|
| 1 | Right |
| 2 | Left |
| 4 | Down |
| 8 | Up |
| 64 | B (attack) |
| 128 | A (jump) |

`--walk=R` / `--walk=L` are shorthand for `--force=1` / `--force=2`.
Example — hold Right+B: `--force=65`. Caveats: forced input is *held*, so
edge-triggered actions fire once; `--autostab` (auto-press attack each idle
frame) and NPC-talk are gated off while the scene-entry auto-walk runs
(`entry_walk > 0`, `main.gd` ~:530–560). Full flag-semantics catalog:
z2-config-and-flags §2 — this section is only the experiment side.

### 3.4 The hitbox overlay: `--hitboxes` / H key

`main.gd`'s `HitboxOverlay` draws sword/body/shield boxes over the live
scene; enable at launch with `--hitboxes` (after `--`) or toggle with H.
Windowed-only value — hand the command to the user and tell them exactly
which box relationship to eyeball. This is the standard instrument for row 1
(anchor) and row 10 (sword) symptoms.

### 3.5 Measure sprites with PIL instead of arguing with numbers

Sprite canvases are oversized and slotted (Horsehead's 16×48 base means
hh = 48, and his 48-tall frames keep head pixels in rows 0–15). When draw
math contradicts itself, measure the non-transparent extents
(playbook §1). Frames live at `extracted\sprites\<spr_Name>\<spr_Name>_<n>.png`:

```powershell
python -c "from PIL import Image; im = Image.open(r'extracted\sprites\spr_Bot_Norm\spr_Bot_Norm_0.png').convert('RGBA'); print('canvas', im.size, 'opaque bbox', im.getbbox())"
```

Origins/bboxes per sprite are also baked in `extracted/meta/sprites.json` and
`godot/data/sprites_meta.json` — cross-check both against the pixels.

### 3.6 Wedged-process hygiene

```powershell
Get-Process Godot* -ErrorAction SilentlyContinue | Select-Object Id, CPU, StartTime, ProcessName
Stop-Process -Name 'Godot*' -Force    # after every batch (playbook §2)
```

A wedge presents as: your probe command never returns, OR later runs stall,
OR CPU stays pegged after a "finished" run. Known non-bugs: `probe_player`
always wedges after printing its verdict (unreachable `quit()` — kill it,
don't debug it); `probe_enemy_ai` runs in seconds on a clean machine (1.1 s,
2026-07-05) but has taken >2 min under wedge contention — budget generously
before diagnosing a hang.

### 3.7 When the GML is ambiguous — STOP

If you cannot resolve behavior from the files you have, do not implement a
guess. Name the exact `extracted/code/gml_Script_*.gml` (or meta) file needed
and stop (CLAUDE.md hard rule). Every costly incident in §1 began as a
plausible guess.

## 4. Godot 4 landmine reference (debugging frame)

Each verified the hard way here (GM_PORTING_PLAYBOOK.md §2):

| Observation while debugging | Actual cause | Treat as |
|---|---|---|
| A grid mutates "by itself" when another actor moves | Packed arrays **share buffers by reference** in Godot 4 (no 3.x copy-on-write). Actor grids alias TileWorld's buffers **by design** — pinned by `probe_services.gd` ("packed arrays share by reference") and `probe_enemy_ai.gd` (smash clears solid+break through the shared buffers). | Intended semantics. Check the pinning probes before "fixing" aliasing. |
| A typed-array equality check always passes/fails weirdly in a test | `x == [...] as Array[T]` parses as `(x == [...]) as Array[T]`. | Compare element-wise, or compare `PackedInt32Array`s (the `probe_overworld` pattern). |
| Frame-counter-based logic frozen in a probe | `Engine.get_physics_frames()` never advances under manual-tick probes. | Use per-instance counters (the port already does — see GM_ARCHITECTURE.md §11 deviations). |
| Shader tint multiplied by the art | `canvas_item` `fragment()` receives `COLOR` pre-multiplied by the texture sample. | Capture modulate via a `varying` set in `vertex()`. |
| Membership test silently false on JSON data | JSON numbers are floats; `in`/`has()` are strict. | Coerce to packed arrays at load (§1 rows 2/14). |

## 5. Command crib (copy-paste, from repo root)

```powershell
$GODOT = "Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe"   # canonical binary (CLAUDE.md)
# NOTE: run.bat at repo root opens a window (the user's launcher) -- do not use it here.

# After adding ANY class_name file, before any headless run:
& $GODOT --headless --path godot --import

# One probe (exit code 0 = green for every probe EXCEPT probe_player):
& $GODOT --headless --path godot -s tests/probe_services.gd; $LASTEXITCODE

# All six -- use the shipped runner (watches verdict lines, kills wedges,
# gives probe_enemy_ai its own timeout):
powershell -File .claude\skills\z2-diagnostics-and-tooling\scripts\run_all_probes.ps1
# Do NOT hand-roll an all-six loop gated on $LASTEXITCODE: probe_player prints
# PROBE_PLAYER_OK then never exits (unreachable quit(), observed 2026-07-05),
# so such a loop stalls forever at probe 2 -- judge probe_player by its token,
# then kill the process (z2-diagnostics-and-tooling §1.5).

# Headless scene experiment (game flags AFTER --):
& $GODOT --headless --path godot -- --scene=DthMt_006 --play --frames=300 --walk=R

# For the user's windowed eyeball pass (hitbox overlay on):
#   <godot> --path godot -- --scene=PalcA_012 --play --hitboxes

# Process hygiene after every batch:
Stop-Process -Name 'Godot*' -Force -ErrorAction SilentlyContinue
```

Other verified game flags (all parsed in `main.gd _ready`): `--overworld`,
`--owcell=x,y`, `--spawncell=X,Y`, `--autostab`, `--onelev` (stand on the
lift), `--bot`, `--debugpal`, `--shotdelay=N`. Default launch scene is
`HOME_SCENE = "TownA_007"` (temporary test start).

## 6. When NOT to use this skill

- **Full incident history** (what happened, in order, with evidence and
  status) → **z2-failure-archaeology**. This skill uses incidents only as
  triage signposts.
- **Interpreting probe output / probe instrumentation details / running the
  tooling** → **z2-diagnostics-and-tooling** (owns probe-output judgment and
  ships the probe-runner scripts).
- **Evidence policy** — what counts as proof, probe inventory/counts, the
  add-a-probe checklist, the literals-from-GML rule in full →
  **z2-validation-and-qa**.
- **Deciding whether/how a fix may land** (change class, gates, DEFERRED.md,
  SUPERSEDED notes) → **z2-change-control**.
- **GML language semantics in depth** (reading decompiled code, id spaces as
  a reference) → **z2-gml-reference**.
- **First-principles proof recipes** (anchor round-trip proof, grid
  mini-interpreter, 4.4 derivations) → **z2-analysis-toolkit**.
- **Environment setup / binaries / import discipline from scratch** →
  **z2-build-and-env**; day-to-day running/soaks/export →
  **z2-run-and-operate**; flags as a config registry →
  **z2-config-and-flags**.

## 7. Provenance and maintenance

Verified against the repo on **2026-07-05**. Line numbers cited are from that
date — prefer the named symbols. Items marked "session log" have their end
state in the repo but their narrative only in session memory; corroborate
narrative details before relying on them.

Re-verification one-liners (PowerShell, from repo root):

```powershell
# CLI flags still as documented:
Select-String -Path godot\scripts\main.gd -Pattern '--frames=|--force=|--walk=|--hitboxes|--autostab'
# Input bit values:
Select-String -Path godot\scripts\game_input.gd -Pattern 'const [RLDUBA] :='
# Iframes constant + timer_b derivation:
Select-String -Path godot\scripts\player.gd -Pattern 'IFRAMES_HIT|timer_b'
# Biome coercion + strict-in comment:
Select-String -Path godot\scripts\main.gd -Pattern '32 in \[32\.0\]'
# Elevator shaft-core probe block:
Select-String -Path godot\tests\probe_palace.gd -Pattern 'shaft-core|plate-edge'
# Packed-array aliasing pin:
Select-String -Path godot\tests\probe_services.gd -Pattern 'shares the buffer'
# Geldarm one-frame repro:
Select-String -Path godot\tests\probe_enemy_ai.gd -Pattern 'no exclusion/cooldown'
# Extractor drop guards:
Select-String -Path scripts\extract_spawns.py -Pattern 'POSTINC|apply_room_dims'
Select-String -Path scripts\extract_palettes.py -Pattern '& 240'
# Manifest-based tileset enumeration:
Select-String -Path godot\scripts\tile_db.gd -Pattern 'tilesets_manifest'
# Canonical binary + hard rules:
Select-String -Path CLAUDE.md -Pattern 'godot_v4.7|wedge'
# HOME_SCENE (temporary test start; expect it to change):
Select-String -Path godot\scripts\main.gd -Pattern 'HOME_SCENE :='
```

Volatile facts to re-check when stale: probe check counts (probe_player 85
call sites as of 6-FSM-4, 2026-07-05 — canonical census = z2-validation-and-qa
§3's `^\s*check\(` count; live log: ARCHITECTURE.md §III.6), `HOME_SCENE`,
the frozen Horsehead offset (numbers live in z2-failure-archaeology E1;
DEFERRED.md boss-spawn-anchor item).
