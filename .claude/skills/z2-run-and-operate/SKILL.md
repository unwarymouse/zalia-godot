---
name: z2-run-and-operate
description: >-
  Use when launching or playing the ZALiA port, picking the right command line
  (windowed play, --scene jump, overworld, headless --frames logic run), running
  scene soaks or walk-through soaks after a batch, regenerating data JSONs with
  scripts\extract_*.py / bake_sprites_meta.py, re-extracting game/data.win with
  UndertaleModTool (.csx), exporting the standalone build\ZALiA.exe, or finding
  where an artifact lands (godot\data, extracted\, build\, notes\*.png,
  user://save.json). Owns OPERATION: command anatomy, soak protocol, pipeline
  table, artifact conventions, process hygiene. NOT for environment setup
  (z2-build-and-env), flag semantics catalog (z2-config-and-flags), or probe
  interpretation (z2-diagnostics-and-tooling).
---

# z2-run-and-operate — running the port, soaking it, regenerating its data

Everything here was verified against the repo on 2026-07-05 (file+line citations
throughout). Claims that come only from session logs are labeled as such.

Jargon used once and defined here:

- **Scene / tile file**: one screen-map JSON (`TownA_007.json`) under
  `godot\data\rm_tile_data\`. What `--scene=` takes.
- **Room key**: the GM logical room id (`_TownA_9`) that owns exits/spawns.
- **Probe**: a headless behavior-assert script in `godot\tests\` (the behavior
  contract). Probes are NOT soaks — see "Soak protocol" below.
- **UTMT**: UndertaleModTool, the decompiler that produced `extracted\` from
  `game\data.win`.
- **GM**: GameMaker Studio 1.4, the engine the original game was built in.

---

## 1. Command anatomy

Every launch has this shape (one line; wrapped here for reading):

```
Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe
    --path Q:\claude_code\z2-gm-port\godot
    [engine args: --headless, --import, -s <script>, --export-release ...]
    -- [user args: --scene=..., --play, --frames=N, --walk=R ...]
```

Rules:

- **The `--` separator is load-bearing.** Args after a standalone `--` are
  ignored by the engine and delivered to the game via
  `OS.get_cmdline_user_args()` (Godot 4.7 API; `main.gd` reads them at
  `godot\scripts\main.gd:241-279`). Put `--scene=` etc. BEFORE the `--` and
  the engine will reject or swallow them.
- Engine args (`--headless`, `--path`, `-s`, `--export-release`) go before
  the `--`.
- Use the `_console` exe so stdout (TRAVEL/QUIT/error lines) reaches your
  terminal. Binary location and why: **z2-build-and-env**.
- `run.bat` at the repo root is the user's launcher: the windowed 4.7 build, no
  flags (4.6.2 until 2026-12-22).

### Worked command lines

Commands 1–3 are **windowed** launches — on this no-display box they are what
you hand the USER (agents run only the headless forms; §3c here,
z2-build-and-env §6).

**1. Bare windowed launch (what "just run it" does):**

```
Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --path Q:\claude_code\z2-gm-port\godot
```

No user args → `HOME_SCENE = "TownA_007"` (main.gd:170), auto-play turns ON
and Link spawns at `HOME_SPAWN = (30, 18)` (main.gd:175, 304-307) — the Saria
town street. The main.gd comment (170-175) says this is a *temporary test
spawn*; the earlier start was TownA_001 (8,18). The GM game's true new-run
entry is room `_WestA_00` / scene WestA_000 (North Palace, main.gd:165-169).
Note: an explicit `-- --scene=TownA_007` is string-equal to HOME_SCENE, so it
also auto-plays (main.gd:304).

**2. Launch into a specific scene, playable:**

```
Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --path Q:\claude_code\z2-gm-port\godot -- --scene=PalcA_016 --play
```

`--scene=` takes a **tile name** (`PalcA_016`), never a room key
(`_PalcA_16`). `--play` spawns Link near the camera — snapped to the 8px
grid, dropped to the first solid below (main.gd:1212-1248) — and populates
the real spawn tables (`_populate_spawns`, main.gd:1249). Without `--play`,
an explicit `--scene=` launch is the fly-cam viewer only (WASD/arrows fly,
Shift fast, +/- zoom, PgUp/PgDn cycle the sorted scene list, main.gd:2-5).
ENTER spawns the player at the camera; ESC returns to fly cam
(main.gd:1754-1758, 1798-1802).

**3. Overworld:**

```
Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --path Q:\claude_code\z2-gm-port\godot -- --overworld
```

Shows the world map (also reachable windowed via the O key, main.gd:1807).
ENTER on the map spawns the OW walker at cell (100,95) (main.gd:1754-1756);
`-- --owcell=143,141` drops the OW player at a specific cell directly
(main.gd:275-279, implies --overworld).

**4. Headless logic run (the soak workhorse — no display needed):**

```
Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --headless --path Q:\claude_code\z2-gm-port\godot -- --scene=TownA_007 --play --walk=R --frames=600
```

`--frames=N` runs exactly N physics frames then quits (main.gd:273-274,
326-339), printing `ROOM_NOW <room> scene=<tile> pc=(x,y)` on every room
change and a final
`QUIT frames=N final_room=<room> scene=<tile> pc=(x,y)` line.
`--walk=R` / `--walk=L` force-holds a direction (`GameInput.force_held`,
main.gd:257-260); `--force=<mask>` force-holds a raw NES bitmask
(main.gd:261-262). This is how you traverse rooms with zero rendering.

Only the operationally-core user args are shown here. The **full flag
catalog and debug-key list** (H hitboxes, G goto-prompt, K/I/P debug grants,
F5/F9 save/load, `--autostab`, `--bot`, `--onelev`, `--spawncell`,
`--debugpal`, `--shotdelay`…) is owned by **z2-config-and-flags**.

---

## 2. Scene and room naming (what you type vs what the logs print)

| Thing | Form | Example | Notes |
|---|---|---|---|
| Scene tile file | `AreaName_NNN`, always 3-digit | `PalcA_016`, `TownA_007` | filename under `godot\data\rm_tile_data\<Area5>\`; area prefix = first 5 chars (main.gd:979) |
| Logical room key | `_AreaName_XX`, hex, **variable width** | `_TownA_9`, `_WestA_32`, `_PalcA_00` | extractor strips leading zeros inconsistently: both `_WestA_3` and `_WestA_32` exist, so no fixed-width slicing (main.gd:992-995); towns strip (`_TownA_2`), palace room 0 keeps (`_PalcA_00`) (scripts\extract_ow_world.py:15-19) |
| Overworld map | `OvrwA_00` | — | separate from the scene list; O key / `--overworld` |

- **663 scene JSONs across 16 area dirs** (counted 2026-07-05; PROGRESS.md
  session 1 and probe_load_all agree on 663): DthMt 29, EastA 119, MazIs 135,
  PalcA 18, PalcB 21, PalcC 17, PalcD 18, PalcE 25, PalcF 30, PalcG 62,
  PalcH 11, PalcZ 21, Title 1, TownA 64, TownB 10, WestA 82.
- One tile can serve several rooms (`WestA_000` → `_WestA_00` AND
  `_MazIs_C0`; main.gd:975-989 prefers the room whose area matches the tile).
- `current_room` (a room key) is what drives exits and appears in
  ROOM_NOW/QUIT lines; `--scene=` and the scene list use tile names.

---

## 3. The soak protocol

A **soak** = run the real game loop (main.gd's travel/spawn pipeline, not a
probe's manual ticking) for a while and demand zero errors. The probe suite
does NOT replace it: probes are `-s` SceneTree scripts with hand-built
runways; soaks exercise scene loading, PRXM spawn streaming (PRXM = GM's
proximity-streamed spawns, waking as the player nears — vs PRIO room-entry
spawns; z2-gml-reference §7), exits, music, saves — the integration layer.
**Both are required per batch** (GM_PORTING_PLAYBOOK.md:128-129 "Full
regression + a live soak after every batch, no exceptions — plus `--play`
scene soaks with the real spawn pipeline"; ARCHITECTURE.md:618 "Every step:
full probe suite + scene soaks + user visual pass"). Pass/fail policy and the
evidence bar live in **z2-validation-and-qa**.

### 3a. In-scene soak

Launch ONE scene with the real spawn pipeline and let it run.

```
Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --headless --path Q:\claude_code\z2-gm-port\godot -- --scene=PalcA_016 --play --frames=700
```

- `--play` = real player + `_populate_spawns` (enemies, elevators, items).
- Watch stdout for `SCRIPT ERROR`, `ERROR`, stack traces. **Acceptance =
  0 error lines** and a sane final `QUIT` line (the full pass bar:
  z2-validation-and-qa §6).
- Historical instances (ARCHITECTURE.md §III.6): "town/palace in-scene soaks
  clean" (step 6-FSM-1), "town soak clean" (6-FSM-4). The step notes record
  the route and "clean", not the frame counts — the counts above are
  reasonable defaults (700f ≈ 11.7 s at 60 fps), size them to the room.

### 3b. Walk-through soak

Traverse rooms via **real exits** under forced input.

```
Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --headless --path Q:\claude_code\z2-gm-port\godot -- --scene=TownA_007 --play --walk=R --frames=900
```

- Every transition prints `TRAVEL <src_tile> -> <dst_tile> via <exit>`
  (main.gd:1064) and `ROOM_NOW <room> ...` (main.gd:333).
- Acceptance = the expected room chain appears AND 0 error lines.
- The canonical historical instance (ARCHITECTURE.md:586-587, step 6-FSM-2):
  "town walk-through soak (TownA_007→_TownA_9, EntryWalk firing each room
  entry) clean" — i.e. start at TownA_007, hold right, confirm you end in
  room `_TownA_9`.
- Headless exit traversal was first verified DthMt_015→016 with
  `--walk=R/--spawncell` (notes\PROGRESS.md:190-191).

### 3c. Windowed play session (user-facing)

```
Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --path Q:\claude_code\z2-gm-port\godot -- --scene=TownA_007 --play
```

The working environment has **no display** — windowed screenshots don't work
and every visual claim needs the user's eyeball pass (DEFERRED.md:57;
CLAUDE.md hard rule). So windowed soaks are what you hand the USER, with an
explicit list of what to eyeball. You run the headless forms above yourself.

### Stdout markers cheat-sheet

| Line | Source | Means |
|---|---|---|
| `TRAVEL A -> B via _Exit` | main.gd:1064 | exit taken (walk-through progress) |
| `ROOM_NOW _Area_XX scene=... pc=(x,y)` | main.gd:333 | room change during `--frames` run |
| `QUIT frames=N final_room=... pc=(x,y)` | main.gd:337 | clean end of a `--frames` run |
| `SAVED <scene>` / `LOADED <scene>` | save_game.gd:36,59 | save write/read |
| `SHOT_SAVED <path>` | main.gd:288,349 | `--shot` capture completed |
| `SCRIPT ERROR:` / stack trace | engine | soak FAILS — investigate |

---

## 4. The data pipeline (regenerating `godot\data\`)

All Python extractors are **zero-argument** (no argparse anywhere in
`scripts\*.py`, verified 2026-07-05) and stdlib-only (no PIL in this
pipeline). Paths are computed from each script's own location, so cwd does
not matter; run from the repo root for tidiness:

```
python Q:\claude_code\z2-gm-port\scripts\extract_spawns.py
```

**Re-extraction / regeneration is a gated change class** (class 5 in
**z2-change-control**): know why the output will change, **byte-diff old vs
new output**, then run the full probe suite — extraction bugs surface far
away.

### Extractor table (verified from each script's source, 2026-07-05)

| Script | Reads | Writes | Re-run when |
|---|---|---|---|
| `extract_spawns.py` | `extracted\code\rm_data_init_*.gml` + `godot\data\rm_tile_data\**` (room dims) | `godot\data\spawns.json` | GML re-extracted, or its expression evaluator fixed. **Run before extract_ow_world.py** |
| `extract_combat.py` | `extracted\code` (init_body_hb_data, init_shield_hb_data, GameObjectData_Create, PC_init) + `extracted\meta\sprites.json` | `godot\data\combat.json` | HB/property tables re-read or evaluator fixed |
| `extract_palettes.py` | `extracted\code\gml_Script_p_init.gml` (+ `game\rm_tile_data\EastA\EastA_014.json` sanity decode) | `godot\data\palettes.json` | palette constants re-read |
| `extract_music.py` | `extracted\code` (set_rm_data music arg, Audio_Create) + `extracted\sounds` | `godot\data\music.json` + copies into `godot\assets\music\` | room-music table changes |
| `extract_dialogue.py` | `extracted\code\gml_Script_init_data_dialogue.gml` | `godot\data\dialogue.json` | dialogue registry re-read |
| `extract_enemies.py` | `extracted\meta\objects.json`, `meta\sprites.json`, `extracted\sprites\*.png` | `godot\data\enemies.json` + copies into `godot\assets\enemies\` | roster/archetype tuning (hand-tuned ROSTER lives IN the script) |
| `extract_view_data.py` | `extracted\code\rm_data_init_*` | `godot\data\scene_view.json` | view-lock bits re-read |
| `extract_backdrop.py` | `extracted\code\rm_data_init_*` | `godot\data\scene_backdrop.json` | backdrop colors re-read |
| `extract_ow_tsrc.py` | `game\ow_tile_data\OverworldData01.txt` | `godot\data\ow_tile_data\ow_tsrc.json` | OW tile grid decode changes |
| `extract_ow_world.py` | `godot\data\ow_tile_data\OvrwA_00.json` + `godot\data\spawns.json` | `godot\data\ow_world.json` | after extract_spawns.py, or OW exit registry logic changes |
| `extract_ow_encounters.py` | `extracted\code\gml_Script_Overworld_Create.gml` | `godot\data\ow_encounters.json` | encounter tables re-read |
| `extract_ow_exit_spawns.py` | `godot\data\ow_tile_data\OvrwA_00.json` | `godot\data\ow_tile_data\ow_exit_spawns.json` | `_AccessOw` parsing changes |
| `bake_sprites_meta.py` | `extracted\meta\sprites.json` + `meta\sprites_order.txt` | `godot\data\sprites_meta.json` | **after dump_sprites_order.csx**, or origins re-baked |

Dependency chains: `extract_all.csx` → everything reading `extracted\`;
`dump_sprites_order.csx` → `bake_sprites_meta.py`;
`extract_spawns.py` → `extract_ow_world.py`.

### JSONs with NO live extractor (do not hunt for a script)

`items.json`, `stats.json`, `ow_map.json`, `audio_themes.json`,
`tilesets_manifest.json` were produced by one-off session scripts that were
not retained in `scripts\`. Their provenance is in `notes\PROGRESS.md`
(items.json + stats.json: :114-123, session 10; ow_map.json: :160-164,
session 8; tilesets_manifest.json: :30; audio_themes.json: :229, session 5).
`ow_tile_data\OvrwA_00.json` (+
`anarkhya_OvrwA_00.json`) and all of `rm_tile_data\**` are **verbatim copies
from `game\`** (663 = 663 JSONs, verified). Treat all of these as
data-of-record; regenerating one means (re)writing its extraction — gated,
see z2-change-control. Note: `docs\gm\ROOMS_DATA.md` §2.6 maps GM sources to
extractors but uses approximate script names (its own caveat) — THE table
above is source-derived and current.

### UTMT re-extraction (full decompile refresh)

```
Q:\claude_code\z2-gm-port\tools\UTMT_CLI\UndertaleModCli.exe load Q:\claude_code\z2-gm-port\game\data.win --scripts Q:\claude_code\z2-gm-port\scripts\extract_all.csx
Q:\claude_code\z2-gm-port\tools\UTMT_CLI\UndertaleModCli.exe load Q:\claude_code\z2-gm-port\game\data.win --scripts Q:\claude_code\z2-gm-port\scripts\dump_sprites_order.csx
```

- `extract_all.csx` regenerates ALL of `extracted\` (code/sprites/sounds/
  fonts/tilesets/rooms/meta; output root hardcoded to
  `Q:\claude_code\z2-gm-port\extracted`, extract_all.csx:17). Session 1
  baseline: 2,066 code entries, 0 failures (notes\PROGRESS.md session 1).
- `dump_sprites_order.csx` writes `extracted\meta\sprites_order.txt`
  (resource index → name — the id space the GML uses); follow with
  `bake_sprites_meta.py`.
- **ScriptMessage hang warning**: UndertaleModCli sometimes hangs after a
  `ScriptMessage` call — wrap the run in a timeout and re-run if needed; the
  output file lands before the hang (notes\PROGRESS.md:128-129).
  `dump_sprites_order.csx` deliberately contains no ScriptMessage (its
  header, line 5); `extract_all.csx` DOES log via ScriptMessage
  (extract_all.csx:20), so expect a possible wedge — run it in the
  background with a generous timeout and kill the process if it lingers.
- A full re-extraction is the heaviest gated change: byte-diff
  `extracted\meta\*` and every regenerated `godot\data\*.json` against the
  old copies, then run all downstream probes (z2-change-control).

---

## 5. Export (standalone build)

```
Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --headless --path Q:\claude_code\z2-gm-port\godot --export-release "Windows Desktop" ../build/ZALiA.exe
```

- Preset name is exactly `"Windows Desktop"` (godot\export_presets.cfg,
  preset.0: `name="Windows Desktop"`, `export_path="../build/ZALiA.exe"`,
  `binary_format/embed_pck=true`, x86_64).
- **The output-path argument resolves relative to the PROJECT dir
  (`godot\`), or absolute — it does NOT respect your cwd** (Godot 4.7
  offline docs, exporting_projects.html). So `../build/ZALiA.exe` (or the
  absolute `Q:\claude_code\z2-gm-port\build\ZALiA.exe`) lands at the repo's
  `build\`; passing plain `build/ZALiA.exe` would create a stray
  `godot\build\` (which does not exist today — verified).
- Prerequisite: Godot 4.7 export templates at
  `%APPDATA%\Godot\export_templates\4.7.stable` (present on this machine,
  verified 2026-07-05). Installation → **z2-build-and-env**.
- Size ballpark: the build on disk is **162,843,560 bytes (~163 MB)**, dated
  2026-07-03 (single-file embed_pck; notes\PROGRESS.md:24 quotes "163MB").
  Expect that order of magnitude; a wildly smaller exe means the PCK didn't
  embed.
- Export is an ENGINE operation — no `--` user args involved.

**Post-export sanity** (why it matters): the first-ever export rendered zero
tiles (`cells:0 skip:1886`) because TileDB enumerated
`res://assets/tilesets/*.png` via `DirAccess.get_files()`, which fails
inside an exported PCK (PNGs become `.ctex`). The fix is
`data\tilesets_manifest.json` (51 names) that TileDB reads, with a DirAccess
fallback in-editor (notes\PROGRESS.md:27-33; godot\scripts\tile_db.gd:54).
Therefore after every export: launch `build\ZALiA.exe`, confirm it boots and
tiles actually render (evidence convention: notes\exported_build2.png). If
any asset-enumeration code changed, re-check the manifest first. In the
current no-display environment the boot-and-render check is a **user**
eyeball item — put it on the batch's eyeball list.

---

## 6. Artifact conventions (what lands where)

| Location | What | Hand-edit? |
|---|---|---|
| `game\` | original game (data.win, ZALiA.exe, options.ini, ow/rm_tile_data) | NEVER — source artifact |
| `extracted\` | UTMT decompiler output (code/, sprites/, meta/, …) | NEVER — regenerable from data.win |
| `godot\data\` | extractor outputs + verbatim tile-JSON copies | NEVER — regenerate via §4 |
| `godot\assets\` | extractor-copied art/audio (music/, enemies/, items/…) | NEVER — extractors copy them |
| `build\` | exported standalone exe only | output dir |
| `notes\*.png` | per-batch visual evidence | see below |
| `user://save.json` | runtime save file | runtime artifact |

- **`notes\*.png` evidence convention**: each batch's visual proof is a PNG
  named for what it proves — `boss_<name>.png`, `shot_<Scene>.png`,
  `final_<Scene>.png`, `exported_build2.png`, `ow_walk2.png`,
  `hitbox_overlay.png`, `travel_test.png` (≈45 files, verified 2026-07-05) —
  and is referenced from the matching `notes\PROGRESS.md` entry ("Screenshot
  notes/boss_helmethead.png"). Historical captures came from `--shot=` /
  F12 when a display existed; **today the environment has no display**
  (DEFERRED.md:57), so new evidence PNGs come from the user's playtest —
  your job is to end the batch with a precise eyeball list (CLAUDE.md hard
  rule).
- **User save**: `user://save.json` (godot\scripts\save_game.gd:6; written
  by F5/town record-keeper, read by F9; prints `SAVED`/`LOADED`). On
  Windows, `user://` for this project resolves to
  `%APPDATA%\Godot\app_userdata\zalia-godot\` (project name `zalia-godot`
  per godot\project.godot:13, no custom user-dir override set; directory and
  save.json empirically confirmed present 2026-07-05). F12 windowed
  screenshots land beside it as `user://shot.png` (main.gd:1813-1816).
- `--shot=C:/some/path.png` writes wherever you point it — use an absolute
  path.

---

## 7. Operational hygiene

- **Kill stray Godot processes after every batch** — wedged headless
  processes burn CPU and starve later runs (GM_PORTING_PLAYBOOK.md:110-111;
  CLAUDE.md "they wedge"):

  ```powershell
  Get-Process Godot* | Select-Object Id, ProcessName, CPU, StartTime   # look first
  Stop-Process -Name 'Godot*' -Force                                   # nuke all
  taskkill /PID <n> /F                                                 # or one PID
  ```

  Look before nuking: `Stop-Process -Name 'Godot*'` also kills a
  legitimately running editor or the user's play session.
- **`--headless` and `--shot=` don't mix** — there is no renderer to
  produce the image (session-log claim 2026-07-04: the run hangs; corroborate
  before relying on the exact failure mode). Headless verification uses
  `--frames=N` + stdout instead; visual claims go to the user
  (DEFERRED.md:57).
- **Long runs go to background with generous timeouts**: probe runtimes are
  volatile — probe_enemy_ai ran 1.1 s on a clean machine (2026-07-05,
  z2-diagnostics-and-tooling's timing) but has taken >2 minutes under
  wedged-process contention, and long `--frames` soaks take real time.
  Budget generously, never leave them foreground-blocking, and check for
  leftover processes afterwards (see above).
- After adding any `class_name` file, run `--headless --import` before any
  headless run will see it (CLAUDE.md hard rule; discipline details →
  **z2-build-and-env**).
- Probe suite command shape, for completeness (interpretation →
  z2-diagnostics-and-tooling; policy → z2-validation-and-qa):

  ```
  Q:\godot_v4.7\Godot_v4.7-stable_win64_console.exe --headless --path Q:\claude_code\z2-gm-port\godot -s tests/probe_services.gd
  ```

  Six probes: services, player, enemy_ai, palace, overworld, load_all
  (godot\tests\, verified 2026-07-05).

---

## When NOT to use this skill

- **Recreating the environment** (binaries, templates, import discipline,
  why the console exe): → `z2-build-and-env`.
- **What a flag/debug key MEANS, full CLI+key catalog, HOME_SCENE/SPAWN as
  config axes, data JSON inventory**: → `z2-config-and-flags`.
- **Interpreting probe output, hitbox overlay, measurement tooling**: →
  `z2-diagnostics-and-tooling`.
- **Whether your batch passed — evidence bar, probe counts, eyeball-list
  templates**: → `z2-validation-and-qa`.
- **Whether you may re-extract / change data at all, and the gates**: →
  `z2-change-control`.
- **Reading the GML you are extracting from**: → `z2-gml-reference`.

---

## Provenance and maintenance

Facts verified against the repo 2026-07-05. Session-log-only claims are
labeled inline (headless `--shot` hang mode; the historical >2-min
probe_enemy_ai runs — measured 1.1 s clean the same day by
z2-diagnostics-and-tooling). The "~163 MB" figure is the actual on-disk exe
size (2026-07-03 build).

Re-verify volatile facts before trusting them later:

```powershell
# HOME_SCENE / HOME_SPAWN (temp test spawn — expected to change)
Select-String -Path Q:\claude_code\z2-gm-port\godot\scripts\main.gd -Pattern 'HOME_SCENE|HOME_SPAWN'
# Export preset name + path
Select-String -Path Q:\claude_code\z2-gm-port\godot\export_presets.cfg -Pattern '^name=|^export_path='
# Scene count (663 as of 2026-07-05)
(Get-ChildItem Q:\claude_code\z2-gm-port\godot\data\rm_tile_data -Recurse -Filter *.json).Count
# Extractor output paths (rebuild §4 table if these move)
Select-String -Path Q:\claude_code\z2-gm-port\scripts\*.py -Pattern 'godot.*data.*\.json'
# CLI user-arg flags (rebuild §1 if the parse block changes)
Select-String -Path Q:\claude_code\z2-gm-port\godot\scripts\main.gd -Pattern 'a\.begins_with\("--|a == "--'
# run.bat names Godot 4.7?
Get-Content Q:\claude_code\z2-gm-port\run.bat
# Exported build size
(Get-Item Q:\claude_code\z2-gm-port\build\ZALiA.exe).Length
```
