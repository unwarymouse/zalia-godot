---
name: z2-config-and-flags
description: "Use when launching the ZALiA port with specific scenes or flags (--scene, --frames, --walk, --force, --shot, --hitboxes, --bot, --owcell…), using or adding debug keys / test hooks (ENTER/G/H/F5/F9, GameInput.force_held), changing the boot start scene (HOME_SCENE/HOME_SPAWN), finding which godot/data JSON feeds which system or which extractor produces it, checking GM-side mod_* flag defaults, the save file location/contents, project.godot autoloads/display/physics layers, or the export preset. Catalog of every configuration axis with source-verified defaults and re-verification greps."
---

# z2-config-and-flags — every configuration axis of the ZALiA port

Repo: `Q:\claude_code\z2-gm-port` (not a git repo). The Godot 4.7 port lives in
`godot/`; its single main scene (`scenes/main.tscn` running `scripts/main.gd`)
is simultaneously the game harness, a map viewer, and the CLI test rig. There is
**no player-facing options menu yet** (that is migration step 7, UI/menus — see
ARCHITECTURE.md §III.6): every switch below is a developer/test axis.

Every row in this file was verified against source on **2026-07-05**. Flags and
keys drift — before relying on a row after any main.gd change, run the matching
re-verification grep in the last section.

**Line-number caveat:** `godot/scripts/main.gd` is large and under **active
development** — it grew by 13 lines while this skill was being authored (its
current line count is owned by z2-architecture-contract; measure, don't quote).
Line numbers quoted below were re-verified against the 2026-07-05 state
(`HOME_SCENE` line 170, parse loop line 248, key block ~line 1767+), but
they go stale fast: always re-locate by symbol/grep pattern, never by counting.

---

## 1. How to pass flags (the `--` rule)

Godot only exposes arguments placed **after a literal `--`** to the game
(`OS.get_cmdline_user_args()`). Everything before `--` belongs to the engine
(`--path`, `--headless`, …). Canonical binary (repo CLAUDE.md):
`Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe`.

Full example command lines (run from repo root `Q:\claude_code\z2-gm-port`):

```
:: windowed viewer of one scene with hitbox overlay + auto-spawned player
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --path godot -- --scene=EastA_014 --play --hitboxes

:: headless logic run: bare home start, tick 120 physics frames, print end state, quit
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -- --frames=120

:: headless forced-walk soak: spawn in a scene, hold RIGHT for 300 frames
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -- --scene=WestA_000 --play --walk=R --frames=300

:: windowed screenshot (NEVER with --headless -- it hangs, see table)
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --path godot -- --scene=PalcA_016 --shot=Q:/tmp/palc.png --shotdelay=60
```

This working environment has **no display** (CLAUDE.md hard rule): don't launch
windowed yourself — hand windowed/visual commands to the user. Headless
processes can wedge; kill strays after batches (`taskkill /PID <n> /F`).
Operating procedure, soaks, and export runs: **z2-run-and-operate**. Probe
commands and interpretation: **z2-diagnostics-and-tooling** (probes = the six
headless contract-test scripts under `godot/tests/` that pin gameplay behavior;
they run via `-s tests/probe_*.gd`, which **replaces** the main scene —
main.gd never runs, so none of these flags can affect probes).

---

## 2. CLI flags table

All flags are parsed in `godot/scripts/main.gd` — the `elif` chain in
`_ready()` starting at `for a in OS.get_cmdline_user_args():` (line 248),
plus three direct membership checks (`--hitboxes` line 241, `--onelev` line
313, `--bot` line 321). **No other file in godot/ (including tests/) reads
user args** (verified: `get_cmdline_user_args` greps to main.gd only).

Status legend: **viewer op** = harness navigation; **test hook** = exists for
automated/headless verification; **debug visual** = on-screen diagnostic.
None are production player options.

| Flag | Syntax | Status | What it does (from the implementing code) |
|---|---|---|---|
| `--scene=` | `--scene=EastA_014` | viewer op | Selects the start scene by tile-file name (the names under `godot/data/rm_tile_data/<Area>/`, e.g. `TownA_007`, `PalcA_016`). **Warning:** unknown names fall back silently to the first scene (`idx = maxi(0, scenes.find(want))`) — a typo gives you the wrong room with no error. |
| `--overworld` | flag | viewer op | Builds the overworld map in fly-cam viewer mode instead of a scene. Press ENTER afterwards to enter OW walking mode at cell (100,95). |
| `--play` | flag | viewer op / test hook | Sets `auto_play`: after the scene builds, spawns the player (`_spawn_player()`): snaps to the camera-centred 8-px cell (or `--spawncell`), scans **downward** for the first solid, places Link on it, waits 30 settle frames, enters SIDE_SCROLL mode. Without `--play` (and outside the home scene) you get the bare fly-cam viewer, no player. |
| `--autostab` | flag | test hook | Every tick where the player is not in scene-entry auto-walk (`entry_walk == 0`) and not mid-swing (`attack_phase == 0`), forces `attack_pressed` — continuous stabbing (built for the sword-beam demo). |
| `--walk=R` / `--walk=L` | one of two literals | test hook | Sets `GameInput.force_held` to the R (1) or L (2) NES bit. While `force_held != 0`, `GameInput.poll()` ignores the keyboard entirely and synthesizes held/pressed/released from the mask. Needs a player to matter (add `--play` or use the home scene). |
| `--force=` | `--force=129` | test hook | `GameInput.force_held = int(value)` — a **raw NES pad bitmask**: R=1 L=2 D=4 U=8 B(attack)=64 A(jump)=128 (game_input.gd, mirrors GM `Input_Create`). Example: 129 = hold right + jump. Supersedes `--walk`. |
| `--spawncell=` | `--spawncell=30,18` | test hook | Overrides the ground-search seed cell (8-px grid cells, x,y) used by `_spawn_player()`; also pre-empts `HOME_SPAWN` on a home-scene launch. |
| `--debugpal` | flag | debug visual | Palette repro: draws an 8-square strip through the PalcA_016 BGR1 palette material and prints `TABLE BGR1: …` (expected row `FCFCFC B2B2B2 010101 010101 …`). **Early-returns before any scene/player setup** — combine only with `--shot=` (which then captures and quits); other flags are dead in this branch. |
| `--shot=` | `--shot=C:/path.png` | viewer op | After the scene builds (+ `--shotdelay` physics frames + 3 process frames), saves the viewport to the PNG path, prints `SHOT_SAVED <path>`, and **quits**. **HANGS under `--headless`** (no rendered frames ever arrive; session-verified 2026-07-05) — for headless logic runs use `--frames=N` instead. |
| `--shotdelay=` | `--shotdelay=60` | viewer op | N physics frames to wait before the `--shot` capture (lets entities settle/animate). No effect without `--shot`. |
| `--room=` | `--room=_PalcB_18` | boot | Boot by ROOM id (session 40q): resolves the room's `tile` scene from spawns.json (leading `_` optional), prints `ROOM <id> -> scene <file>`; in `_FAST_PATH_FLAGS` so it direct-boots. Retires the scene-file≠room-id lookup gotcha. |
| `--items=` | `--items=4194304` | boot grant | OR a bitmask into `Player.items` after the scene is up (session 40q; 4194304 = MAGICAL KEY bit 22 — opens locked doors, unblocks whole-palace walks). Prints `BOOT_ITEMS`. |
| `--keys=` | `--keys=3` | boot grant | +n keys for the CURRENT dungeon, applied post-boot when `Player.current_dungeon` is set (session 40q). Prints `BOOT_KEYS`. |
| `--cleanhud` | flag | viewer op | Hide the debug overlays — the DebugMenu SPEED% banner + the bottom scene/status label — for clean art shots (session 40q). The real in-game HUD stays. |
| `--statedump=` | `--statedump=500` | digest | Periodic `_dump_debug_state` JSONs to `screenshots/statedump_NNN.json` every N ms (headless-safe; runs until quit — bound with `--frames=`), printing `STATE_DUMPED` (session 40q). With `--screenshot` armed the loop is skipped and every shot gets a paired `<n>_NN.json` instead. |
| `--inputscript=` | `--inputscript=Q:/tmp/run.txt` | digest | Deterministic timed input playback (session 40q): `frame,bitmask` lines set `GameInput.force_held` at those physics frames (edges derive from mask CHANGES, game_input.gd:94-98; `0` releases the override; `#` comments ok; frame 0 = first physics tick — the driver runs BEFORE the DEL engine-pause gate). Prints `INPUTSCRIPT <path>: N events`. |
| `--screenshot` | `--screenshot n=boss a=5 t=1000` | viewer op | Batch capture (session 40p, user request): after the scene is up, waits `t` ms, saves `Q:/claude_code/z2-gm-port/screenshots/<n>_NN.png`, repeats every `t` ms for `a` shots, prints `SCREENSHOT_SAVED <path> (i/a, ok)` per shot, then **quits**. Companion tokens `n=`/`a=`/`t=` are separate args, order-independent, inert without `--screenshot`; defaults `n=shot a=1 t=1000`. WINDOWED only (headless never renders — same class as the `--shot` hang); `--walk=`/`--force=` keep driving input between shots (a moving film strip); do NOT combine with `--frames=` (it quits first); a bare `--screenshot` launch title-boots and films the title/menu lane. 60 physics frames == 1000 ms. |
| `--frames=` | `--frames=300` | test hook | **The headless workhorse.** Runs N physics frames, prints `ROOM_NOW <room> scene=<scene> pc=(x,y)` on every room transition and a final `QUIT frames=N final_room=… scene=… pc=…`, then quits. Works with no display ("No rendering needed" — main.gd comment). Player position prints `(x,y)`, or `ow` in overworld mode, or `none` with no player. |
| `--owcell=` | `--owcell=100,95` | test hook | Implies `--overworld` and drops the OW walking player at overworld map cell (x,y) (16-px OW cells). |
| `--debugkeys` | flag | dev switch | Debug keys and texts on for this run (2026-12-22). Every launch that opens a room directly has them anyway (`DevFlags.launch_has_keys`). |
| `--hitboxes` | flag | debug visual | Hitbox overlay visible from boot (`H` toggles it any time): player bbox cyan, sword blade yellow, sword contact box orange, enemy body boxes red. Interpretation of the boxes: **z2-diagnostics-and-tooling**. |
| `--onelev` | flag | test hook | Only under auto-play: after the 30 settle frames, teleports the player onto the first elevator's lift floor (groups `elevators`), zeroing vspd — elevator logic tests. |
| `--bot` | flag | test hook | Only under auto-play: spawns an `EnemyBot` 6 8-px cells ahead of the player (facing direction), then 30 more settle frames — combat-target-on-demand. `B` key does the same at runtime. |

Interaction notes:

- `--shot` implies quit; `--screenshot` implies quit (after its last capture); `--frames` implies quit; `--debugpal` short-circuits everything else.
- `--walk`/`--force` set input **before** the player exists; the forced input then drives entry-walk, movement, everything, from the first ticked frame.
- Launching `--scene=<HOME_SCENE>` explicitly behaves like a bare launch (auto-play triggers on `want == HOME_SCENE`, not on "no args").
- The header comment of main.gd (lines 2–5) advertises only `--scene= | --overworld | --shot=` — it is a **partial, stale list**; the parse block is the truth.
- **Repo-root `game-cli.md` (session 40q)** is the user-facing full CLI reference (all flags + recipes + gotchas) — keep it in lockstep with the parse block and this table when flags change.

---

## 3. Debug keys table

**Since 2026-12-22 all of them need `DevFlags.keys_on()`** (OPTIONS > DEV TOOLS > DEV TOOLS STATE,
`--debugkeys`, or a launch that opens a room directly). The table below is older than that; the
`match` in `main.gd _unhandled_key_input` is the truth.

All debug/viewer keys live in `main.gd` → `func _unhandled_key_input(...)`
(tail of the file, `match k.physical_keycode:`). **player.gd contains no key
handling** — historical debug keys (L, P, …) all live here now. All keys below
exist as of 2026-07-05; none of the historically documented ones were removed.

| Key | Effect (verified in code) |
|---|---|
| ENTER | Spawn (or move) the player near the camera: snap to 8-px grid, drop to first solid below. On the overworld **view** (map `OvrwA_00`): enters OW walking mode at cell (100,95) instead. |
| ESC | Exit OW mode AND despawn the player (`queue_free`) — back to the fly-cam viewer. |
| PgUp / PgDn | Previous / next scene in the scene list (wraps). |
| O | Show the overworld map (viewer mode). |
| G | Scene-jump prompt: type a name prefix (case-insensitive), Enter jumps to the first match; the fly-cam and other keys are suspended while typing. |
| B | Spawn a Bot enemy 6 cells ahead of the player. |
| H | Toggle the hitbox overlay (same drawing as `--hitboxes`). |
| Tab | Cycle the selected spell (skips unlearned; order SHIELD/JUMP/LIFE/REFLECT/FAIRY). |
| C | Cast the selected spell (checks learned + MP cost). |
| P | Debug: learn the next spell in acquisition order (in-code comment: "until wizards do it"). |
| K | Debug: `Player.keys += 1` (key grant). |
| I | Debug: `Player.items \|= 4` (raft bit grant). |
| L | Debug: summon a Shadow Lonk boss 80 px right of the player (added to `enemies`/`boss`/`spawned` groups). Requires a player. |
| F5 | Save the run (`Svc.save.save_run` → user://save.json). |
| F9 | Load the run: revives area-kill memory (`_area_tick("LOAD")` — GM `_C1`: loading revives everything), jumps to the saved scene, spawns the player. |
| F12 | Screenshot to `user://shot.png` (prints the path). |
| = / numpad + | Camera zoom ×2. |
| − / numpad − | Camera zoom ×0.5. |
| WASD / arrows | Fly-cam pan — **only when no player exists** (and no G-prompt open); Shift = fast (900 vs 300 px/s). |

Gameplay (NES pad emulation, `godot/scripts/game_input.gd::poll()`):
**arrows** = d-pad, **X** = jump (A bit, 128), **Z** = attack (B bit, 64), with
an opposing-directions guard (L+R and U+D cancel, as on a real NES pad).
Fan-game bindings that look wrong but are correct: **NPC talk = the ATTACK
button** (Z near a townsfolk; main.gd consumes the press so no sword swing),
**Up (held)** = enter doors/houses, ride elevators, up-thrust with the skill.
The static `GameInput.force_held` is the single input test hook — when nonzero
it fully replaces the keyboard (this is what `--walk`/`--force` set).

---

## 4. Boot configuration (HOME_SCENE / HOME_SPAWN)

`godot/scripts/main.gd` (verified byte-exact, 2026-07-05):

```gdscript
const HOME_SCENE := "TownA_007"        # line 170
const HOME_SPAWN := Vector2i(30, 18)   # line 175
```

- Current start = **Saria town street** (Town_A room 7 — shops + the
  Saria-spell wizard, per the in-file comment). Spawn seed col 30 / row 18 —
  chosen on an NPC column so the downward ground search is guaranteed a floor
  (lands ~y=184).
- **This is a deliberate temporary test start** that the team moves as test
  focus moves. In-code comment records the history: previous was Rauru
  `TownA_001 (8,18)`; the original home was the North Palace `WestA_000`.
  **Trap:** the comment block immediately above `HOME_SCENE` (lines 165–169)
  still describes the North Palace start — it is stale prose; the constant is
  the truth.
- **What a bare launch does** (`--path godot`, no user args): `_ready()` builds
  TileDB, loads the data JSONs (§6), adds HUD + dialogue UI + hidden hitbox
  overlay, selects `HOME_SCENE`, and because `want == HOME_SCENE` sets
  `auto_play = true` and `spawn_cell_override = HOME_SPAWN` — so Link spawns in
  Saria and the game plays immediately (SIDE_SCROLL mode, music from
  music.json). Any explicit `--scene=`/`--overworld`/`--debugpal` launch gets
  the bare fly-cam viewer instead (unless `--play`).
- **To change the start:** edit both constants; keep HOME_SPAWN a cell with
  solid ground somewhere below it (the search scans down from that cell and
  gives up at the map bottom). The test start is a **user-directed axis** (the
  current Saria start is the user's chosen temp start): move it only for a
  stated test purpose, and surface the move in the end-of-batch message to the
  user — not just the batch log (z2-docs-and-writing conventions).

---

## 5. project.godot axes

Verified from `godot/project.godot` (2026-07-05). `config/name="zalia-godot"`,
main scene `res://scenes/main.tscn`, features `4.7` + `GL Compatibility`.

**Autoloads — 6, all under `godot/services/`** (each is a migration-step-1
facade; duties from the class headers):

| Autoload | File | Duty |
|---|---|---|
| Events | services/events.gd | Enumerated cross-system signal bus; signals carry OUTCOMES for decoupled listeners (audio/FX/save/UI); gameplay resolution stays synchronous for probe determinism. |
| Pad | services/pad.gd | NES-pad input service — facade over the `GameInput` statics (named Pad because "Input" would shadow Godot's singleton). |
| Audio | services/audio.gd | SFX/music service — facade over `GameAudio` statics; the in-tree node also hosts the stream players. |
| Save | services/save.gd | Persistence service — facade over `SaveGame` statics (GM-schema expansion lands here later; ARCHITECTURE §I.11). |
| Game | services/game.gd | Run-state service — facade over the `Player`/`GameObj` statics (the GM "f"/"g" split: file state + world context). |
| Data | services/data.gd | Typed data-registry service — facade over the static loaders (CombatData/SpriteMeta/TileDB). |

**`Svc` (`services/svc.gd`) is NOT an autoload** — it is the static service
locator. Autoload identifiers don't compile under `godot -s` probe runs, so all
gameplay code reaches services as `Svc.audio` / `Svc.save` / …; services
self-register, and probes install them via `tests/service_boot.gd`.

**Display / rendering:** viewport 480×270; window override 1440×810 (3×);
`stretch/mode="viewport"` with `scale_mode="integer"`; renderer
`gl_compatibility` (desktop + mobile keys); `default_texture_filter=0`
(nearest); 2D snap of transforms AND vertices to pixel.

**2D physics layer names (1–8):** world, player, player_attack, enemy,
enemy_attack, pickup, trigger, elevator.

---

## 6. Data JSON inventory (godot/data/)

16 top-level `.json` files + 2 directories (counted 2026-07-05). "Producer"
verified by reading each extractor's OUT path in `scripts/`; "consumer"
verified by grepping the loader (`res://data/…`). Extraction pipeline operation
(how/when to re-run): **z2-run-and-operate**.

**Warning — docs drift:** `docs/gm/ROOMS_DATA.md` §2.6 names
`extract_audio.py`, `extract_overworld.py`, `build_sprites_meta.py`; those
files do not exist. The actual pipeline is below.

| godot/data file | Producer | Main consumer(s) |
|---|---|---|
| combat.json | `scripts/extract_combat.py` (writes ONLY this file) | combat_data.gd |
| dialogue.json | `scripts/extract_dialogue.py` | npc.gd |
| enemies.json | `scripts/extract_enemies.py` | main.gd (`enemy_db`); probe_services, probe_enemy_ai |
| music.json | `scripts/extract_music.py` | main.gd (`music_db.rooms` → per-scene theme) |
| ow_encounters.json | `scripts/extract_ow_encounters.py` | main.gd (biome masks — coerced to PackedInt32Array at load: JSON floats vs strict `in`); probe_overworld |
| ow_world.json | `scripts/extract_ow_world.py` | main.gd (`ow_world` exit registry); probe_overworld |
| palettes.json | `scripts/extract_palettes.py` | palette.gd |
| scene_backdrop.json | `scripts/extract_backdrop.py` | main.gd, scene_loader.gd (per-scene clear colour) |
| scene_view.json | `scripts/extract_view_data.py` | main.gd (`_exit_landing` — bit 1 bottom-lock / bit 2 horiz-lock) |
| spawns.json | `scripts/extract_spawns.py` | main.gd (`spawn_db`, exits backlink); probe_overworld |
| sprites_meta.json | `scripts/bake_sprites_meta.py` (needs `extracted/meta/sprites_order.txt` from `scripts/dump_sprites_order.csx` — the sprite RESOURCE-ORDER ids) | sprite_meta.gd |
| audio_themes.json | **no extractor in scripts/** — one-off session parse of GM `Audio_Create` `_Default` set (notes/PROGRESS.md "SFX system" entry; 59 themes) | game_audio.gd |
| items.json | **no extractor in scripts/** — one-off decode of `g_Create` `dm_ITEM` blocks (notes/PROGRESS.md session 10; 34 objects) | item_pickup.gd |
| ow_map.json | **no extractor in scripts/** — one-off parse of the OW Tiled map's `_Exit_*`/`_Scene_OWRC` object props (notes/PROGRESS.md session 8; 268 exits, 316 scene_owrc). main.gd applies a **row−1 fix at load** (Tiled TILE objects are bottom-left anchored). | main.gd (`ow_db`) |
| stats.json | **no extractor in scripts/** — one-off dump of GM stat tables `dg_enemy_damage` 16×9, `dl_HP` (40), `dl_XP` (37) (notes/PROGRESS.md session 10) | **NO runtime consumer** (verified by grep) — validation/reference data only |
| tilesets_manifest.json | **no extractor in scripts/** — one-off list of 51 tileset names, created as an export fix | tile_db.gd — **exists because `DirAccess.get_files()` cannot enumerate res:// PNGs inside an exported PCK** (sources become .ctex; only `load()`-by-path remaps). DirAccess remains as the editor fallback. |
| ow_tile_data/OvrwA_00.json | shipped-verbatim Tiled map (original game data) | scene_loader.gd `build_overworld()` (default map name) |
| ow_tile_data/anarkhya_OvrwA_00.json | shipped-verbatim Tiled map | **NO consumer** — deferred alt-overworld (DEFERRED.md "Anarkhya alt-overworld") |
| ow_tile_data/ow_exit_spawns.json | `scripts/extract_ow_exit_spawns.py` | main.gd (`ow_exit_db` — OW landing per entrance cell) |
| ow_tile_data/ow_tsrc.json | `scripts/extract_ow_tsrc.py` (base64 typed walk grid + tile pairs) | main.gd, scene_loader.gd, probe_overworld |
| rm_tile_data/ (16 area dirs: DthMt, EastA, MazIs, PalcA–H, PalcZ, Title, TownA, TownB, WestA) | shipped-verbatim per-scene Tiled JSONs (original game data; scene_loader.gd header: "shipped verbatim") | scene_loader.gd (`SCENE_DATA_DIR`) — the scene list itself |

For the five "no extractor" files, **the JSON in the repo is the source of
record**: regenerating them means writing an extractor (mini-interpreter
discipline — see z2-analysis-toolkit / GM_PORTING_PLAYBOOK §1 before trusting
any hand evaluation of GM grid builders).

---

## 7. GM-side `mod_*` feature flags (documentation of GM behavior — NOT port switches)

The original GameMaker game initializes **102 distinct `mod_*` globals** in
`extracted/code/gml_Script_init_mod_control_props.gml` (197 lines; called from
`g_Create`). **These are not settings of the Godot port** — they document which
variant of each behavior the shipped GM game runs, i.e. which variant the port
must reproduce.

**Reading rule:** the decompiled file assigns many flags several times in
sequence (the author's option lines, flattened). GML executes top-to-bottom, so
**the LAST assignment is the effective value**. No writes were found outside
this file (grep hits elsewhere are consumers).

Flags the port's docs of record actually cite:

| GM flag | Effective value | Meaning for the port |
|---|---|---|
| `mod_fix_og_swordhb_exploit` | **0 (fix OFF)** | The OG Zelda II sword-hitbox +2px xoff exploit band **ships ACTIVE in GM — and therefore ships ACTIVE in the port too** (GM_ARCHITECTURE.md §5 area: "ships ACTIVE (mod_fix defaults off)"). Do not "fix" it. Consumer: `PC_update_sword_hb.gml`. |
| `mod_HowDownStabAffectsVSPD` | **0** | Down-stab bounce uses the "set" variant (`vspd = vspd_bounce`), not additive (notes/COMBAT_FIDELITY_PLAN.md). The port implements the =0 branch. |
| `mod_CRUMBLE_TILES` | **1 (ON)** | Crumble-tile standing sensors active in GM (`PC_update_1c`; GM_ARCHITECTURE.md CS notes). |
| `mod_STALFOS_CHAIN` | **1 (ON)** | Stalfos ceiling-chain behavior active in GM; **not yet implemented in the port** — tracked in DEFERRED.md ("Stalfos ceiling-chain mod"). |

Everything else (dialogue speed `mod_DLG_SPEED = 2`, game-over XP penalty
`mod_Gameover_XP_PENALTY = 0.25`, per-boss tweaks, …): read the GML file
directly and apply the last-assignment rule. The flags live in the
`docs/gm/GLOBALS_CONSTANTS.md` §1.1 bucket table ("mods/rando" row) alongside
the randomizer globals — the `Rando_*`/quest-2 material in that bucket is
**out of scope by user decision** (see z2-change-control's out-of-scope
registry; seams like `f.dm_rando` are kept as no-ops).

When a `mod_*` flag governs behavior you're porting, cite the GML file and the
effective value in your derivation (probe-literal rule — z2-validation-and-qa).

---

## 8. Save / persistence configuration

Implementation: `godot/scripts/save_game.gd` (statics) behind the `Save`
autoload facade (`Svc.save`). Verified 2026-07-05:

- **Location:** `const PATH := "user://save.json"` — on Windows that is
  `%APPDATA%\Godot\app_userdata\zalia-godot\save.json` (project name
  `zalia-godot` from project.godot).
- **Format:** plain JSON (the GM game's encoded save format is intentionally
  NOT replicated — save_game.gd header).
- **What persists (13 keys):** `scene` (name only — not position), `hp`, `xp`,
  `keys`, `items` (quest-item bitmask), `mp`, `hp_max`, `mp_max`, `lives`,
  `palaces` (palaces_done), `spells` (spells_learned bitmask), `atk`
  (atk_level), `consumed` ({scene: [spawn indices]} — collected pickups /
  opened doors stay gone).
- **What does NOT persist:** active spell effects (`spells_active`), spell
  selection, in-scene position, and the per-area kill memory (`_area_dead` in
  main.gd — session-only by design, like GM's runtime `dm_spawn`; loading a
  file revives everything via `_area_tick("LOAD")`).
- **Save triggers:** F5 key; town save-house service (`house_service("save")`);
  boss-defeat autosave (`_on_boss_defeated`). Load: F9.
- The GM game's full 28-key save schema (docs/gm/SAVE_INVENTORY.md) is the
  expansion target for a later migration step — the port schema above is the
  current truth, not that document.

---

## 9. Export preset

`godot/export_presets.cfg`, verified 2026-07-05: one preset, `[preset.0]`
**name="Windows Desktop"**, platform Windows Desktop, runnable,
`export_path="../build/ZALiA.exe"` (→ repo `build\ZALiA.exe`),
`binary_format/embed_pck=true` (single-file exe), arch x86_64, encryption off,
product name "ZALiA". Built artifact present: `build\ZALiA.exe`
(162,843,560 bytes, dated 2026-07-03).

Export command (session-log form, 2026-07-03 — templates must be installed;
operation details in z2-run-and-operate / z2-build-and-env):

```
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot --export-release "Windows Desktop" ../build/ZALiA.exe
```

The output path resolves **relative to the project dir (`godot/`)**, so it must
be `../build/ZALiA.exe` to land in repo `build\` — a bare `build/ZALiA.exe`
would silently create a stray `godot\build\` (see z2-run-and-operate §5, which
matches the preset's own `export_path`).

The exported exe parses the same CLI flags and keys as the editor run (main.gd
ships in the PCK). Remember the tilesets_manifest.json PCK gotcha (§6) if you
add asset-directory enumeration.

---

## 10. Add-a-flag checklist

1. **Pick the form.** Boolean: `"--myflag" in OS.get_cmdline_user_args()`
   at the point of use (pattern of `--hitboxes`/`--onelev`/`--bot`). Valued:
   add an `elif a.begins_with("--myflag="):` + `a.get_slice("=", 1)` to the
   parse chain in `main.gd _ready()` (anchor:
   `for a in OS.get_cmdline_user_args():`). Lowercase, `--` prefix, no spaces.
2. **Default must be a no-op.** With the flag absent, a bare launch, a
   `--frames=N` soak, and the exported exe must behave byte-identically to
   before. (Probes can't see main.gd flags at all — but soaks and the QUIT
   line output can regress.)
3. **Forced input goes through `GameInput.force_held`** (raw NES bitmask), not
   synthesized InputEvents — that is the only input test seam.
4. **Classify the change per z2-change-control before implementing** — every
   change gets classified, not just the ones that feel risky. A no-op-default
   dev flag is typically class 2; anything a player could feel when the flag is
   enabled is class 3. When in doubt, the stricter class.
5. **Document it**: add a row to §2 of this skill; update the (stale, partial)
   `## CLI (after --)` header comment at the top of main.gd; if the effect is
   visual, end the batch with the user-eyeball note (CLAUDE.md hard rule).
6. **Re-verify**: run the flags grep (§12) to confirm the table matches the
   code, then the probe suite + a headless `--frames=60` smoke
   (commands: z2-diagnostics-and-tooling), killing any wedged Godot process.

---

## 11. Removed / stale ledger (as of 2026-07-05)

- **No flag or debug key from the port's history has been removed** — every
  candidate checked (all 15 flags — counting `--walk=R`/`--walk=L` as one — and
  all keys in §3) exists in current code.
- Stale/partial things you WILL trip over:
  - `main.gd` header comment (lines 2–5) lists 3 of the 15 flags and a subset
    of keys — partial, not the inventory.
  - The comment block above `HOME_SCENE` (lines 165–169) describes the retired
    North Palace start; the constant says `TownA_007`.
  - `docs/gm/ROOMS_DATA.md` §2.6 names three extractor scripts that don't
    exist under those names (§6 warning above).
  - `game_audio.gd` header says audio_themes.json comes "from scripts/ audio
    extraction" — that extractor was a one-off; it is not in scripts/.
  - `stats.json` is loaded by nothing (reference data — §6).

---

## 12. When NOT to use this skill

- **Environment setup** (binaries, export templates, `--headless --import`
  discipline, process hygiene, machine paths) → **z2-build-and-env**.
- **Actually running things** (viewer sessions, soak protocol, export runs,
  re-running the extraction pipeline) → **z2-run-and-operate**.
- **Probe commands, pass/fail meaning, `--hitboxes`/`--frames` as measuring
  instruments, PIL pixel tooling** → **z2-diagnostics-and-tooling** (policy:
  **z2-validation-and-qa**).
- **What a GM behavior/mod actually does in GML** → **z2-gml-reference**.
- **Whether you're allowed to change a behavior** → **z2-change-control**.

---

## 13. Provenance and maintenance

All facts verified against the repo on **2026-07-05** (byte-level line checks
via python on main.gd; every producer/consumer greped). Flags, keys, and
HOME_SCENE drift with normal work — re-verify before trusting a table.
Commands below are Git-Bash `grep` from repo root; in PowerShell use
`Select-String -Pattern <re> <files>` with the same patterns.

| Table | One-line re-verification |
|---|---|
| §2 CLI flags | `grep -rn "get_cmdline_user_args" godot/ --include="*.gd"` then read the `for a in OS.get_cmdline_user_args():` block plus the 3 membership checks it finds |
| §3 debug keys | `grep -n "KEY_" godot/scripts/main.gd godot/scripts/game_input.gd` (all handling is in these two files) |
| §4 boot | `grep -n "HOME_SCENE :=\|HOME_SPAWN :=" godot/scripts/main.gd` |
| §5 project axes | `cat godot/project.godot` (~50 lines — just read it) |
| §6 inventory | `ls godot/data` ; producers: `grep -n "godot.*data.*json\|OUT = " scripts/*.py` ; consumers: `grep -rn "res://data/" godot --include="*.gd"` |
| §7 mod flags | `cat extracted/code/gml_Script_init_mod_control_props.gml` — last assignment per flag wins; consumers: `grep -rln "mod_<FLAG>" extracted/code/` |
| §8 save | `grep -n "user://\|Player\." godot/scripts/save_game.gd` |
| §9 export | `cat godot/export_presets.cfg` ; artifact: `ls -la build/` |

If a row here disagrees with source, **source wins** — fix the row and date the
edit. Never fork the canon list or migration state into this file: canon lives
in docs/gm/README.md, migration state in ARCHITECTURE.md §III.6.
