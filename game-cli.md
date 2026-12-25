# ZALiA — Game CLI Reference

Every command-line option the game understands, and how to combine them.
The parse block in `godot/scripts/main.gd` (search `"--`) is the source of
truth — when this file and the code disagree, the code wins.

## Invocation

Game flags go **after the `--` separator** (everything before it belongs to
Godot itself):

```
# from the editor binary + project folder:
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --path godot -- <game flags>

# headless (logic only — nothing ever renders, screenshots impossible):
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -- <game flags>

# the exported build takes the same flags (no separator quirks):
build\ZALiA.exe -- <game flags>
```

**Windowed vs headless:** anything that captures pixels (`--shot`,
`--screenshot`) needs a WINDOWED run — headless never produces a frame
(`--shot` under `--headless` HANGS; session-verified). Logic runs
(`--frames`, `--statedump`, soaks, seed walks) are headless-safe.

**Title vs direct boot:** a bare launch (or `--title`) boots GM-style —
splash → title → FileSelect. Any scene-selecting flag (`--scene=`, `--room=`,
`--overworld`, `--owcell=`, `--play`, `--walk=`, `--force=`, `--spawncell=`,
`--debugpal`, `--shot=`, `--bot`, `--autostab`, `--onelev`, `--home`) skips
the title and boots directly (`MenuDirector._FAST_PATH_FLAGS`). Note
`--screenshot` is NOT in that list on purpose: a bare
`--screenshot`-only launch films the title/menu lane.

## Scene selection & spawning

| Flag | Example | What it does |
|---|---|---|
| `--scene=<file>` | `--scene=TownA_007` | Boot a scene by its TILE FILE name. ⚠ Scene file names are NOT room ids (`_PalcB_18` lives in `PalcB_026`) — prefer `--room=` when you know the room. |
| `--room=<id>` | `--room=_PalcB_18` or `--room=PalcB_18` | Boot by ROOM id — resolves the room's `tile` scene from spawns.json and prints `ROOM <id> -> scene <file>`. Leading `_` optional. Unknown id prints `ROOM ... NOT FOUND` and falls back to the default scene. |
| `--overworld` | | Boot onto the overworld map (viewer mode unless combined with a spawn). |
| `--owcell=<x>,<y>` | `--owcell=99,60` | Drop the OW player at that overworld cell (implies `--overworld`). Cells are OW map cells (owrc = `(y<<8)\|x`). |
| `--play` | | Spawn Link in the booted scene (otherwise you get the bare fly-viewer). |
| `--spawncell=<x>,<y>` | `--spawncell=124,20` | Side-scroll spawn override. ⚠ **8-pixel cells** (`px >> 3`), not 16px tiles — the ground probe scans DOWN from `y`, so aim a little above the floor. Read a room's door columns from its `exits[].spawn_x/spawn_y` in spawns.json (also 8px units). |
| `--home` | | Legacy fast path into the debug home town (equivalent to the bare `--scene=TownA_007` + `--play` combo). |
| `--title` | | Force the GM title boot even with other flags present. |

## Driving input

| Flag | Example | What it does |
|---|---|---|
| `--walk=R` / `--walk=L` | | Hold right/left every frame (`GameInput.force_held`). |
| `--force=<bitmask>` | `--force=129` | Hold a raw NES bitmask every frame. Bits: `R=1 L=2 D=4 U=8 B=64 A=128` (game_input.gd). 129 = right+jump-held (note: a HELD A only jumps once — edges come from mask CHANGES). |
| `--inputscript=<file>` | `--inputscript=Q:/tmp/run.txt` | **Deterministic timed input playback.** Each line is `frame,bitmask` — at that physics frame the mask becomes the forced-held state and stays until the next line. Press/release edges derive from mask *changes*, so to press A twice write e.g. `30,128` / `32,0` / `40,128`. `0` releases the override entirely (keyboard resumes — reads as all-released in a digest). `#` comments and blank lines allowed. Frame 0 = first physics tick after boot; prints `INPUTSCRIPT <path>: N events` at load. |

Input-script example — walk right, jump once, keep walking:

```
# frames are absolute physics frames (60/sec)
10,1        # hold right
60,129      # right + A pressed (jump edge fires here)
64,1        # release A, keep walking
180,0       # release everything
```

## Player state grants

| Flag | Example | What it does |
|---|---|---|
| `--god` | | Invincible Link (no damage/knockback). The go-to for walk-throughs. |
| `--fly` | | Free-fly movement (no gravity/collision) — with `--god`, the visual-survey combo. |
| `--items=<bits>` | `--items=4194304` | OR a bitmask into `Player.items` after the scene is up. Bits come from items.json; the one you want most: **4194304 = MAGICAL KEY** (bit 22 — opens every locked door without consuming keys, which un-blocks whole-palace walks). Prints `BOOT_ITEMS`. |
| `--keys=<n>` | `--keys=3` | Grant n normal keys for the CURRENT dungeon (applied after boot, when `Player.current_dungeon` is known — so combine with a palace `--scene=`/`--room=`). Prints `BOOT_KEYS`. |
| `--litcandle` | | Candle lit (dark rooms render their art — use for screenshots of dark rooms). |
| `--castspell=<bit>` | `--castspell=64` | Soak hook: at frame 30, learn + cast that spell bit (8=FAIRY 16=FIRE 32=REFLECT 64=ENIGMA 128=THUNDER...). Prints `SOAK_CAST`. |
| `--cucco` | | Boot in cucco player mode. |
| `--mask` | | Grant the MASK (Bulblin-town disguise). |
| `--quest2` | | Boot with quest 2 state. |
| `--autostab` | | Auto-fire stabs every few frames (beam demo). |
| `--noshieldknockback` | | Disable shield-clank knockback (test hook). |

## Capture & digest (the eyes)

| Flag | Example | What it does |
|---|---|---|
| `--screenshot` + `n= a= t=` | `--screenshot n=boss a=5 t=1000` | **Batch capture** (windowed only). After the scene is up, waits `t` ms, saves `screenshots/<n>_00.png` (the repo's folder; an exported game uses `user://screenshots`), repeats every `t` ms until `a` shots, prints `SCREENSHOT_SAVED` per shot, then QUITS. `n=`/`a=`/`t=` are separate args, any order, inert without `--screenshot`; defaults `n=shot a=1 t=1000`. `--walk`/`--force`/`--inputscript` keep driving between shots → film strips of motion. Do NOT combine with `--frames=` (it quits first). |
| `--statedump=<ms>` | `--statedump=500` | Periodic full-state JSON dumps (positions, HP, FSM states, room) to `screenshots/statedump_NNN.json`, printing `STATE_DUMPED`. Headless-safe. Runs until quit — bound the run with `--frames=`. **With `--screenshot` armed**: no separate loop; instead every shot gets a paired `<n>_NN.json` on the same cadence (pixels + exact state together). |
| `--cleanhud` | | Hide the debug overlays (the SPEED% banner + the bottom scene/status line) for clean art shots. The real in-game HUD stays. |
| `--shot=<path>` | `--shot=Q:/tmp/x.png` | Legacy single capture: one PNG after the scene builds, then quit. Superseded by `--screenshot` for most uses. HANGS headless. |
| `--shotdelay=<frames>` | `--shotdelay=60` | Physics frames to wait before the `--shot` capture. No effect without `--shot`. |
| `--hitboxes` | | Hitbox overlay (body/sword/scan boxes) — combine with captures for alignment audits. |
| `--debugpal` | | Palette repro strip; early-returns before scene setup — combine only with `--shot=`. |

| `--debugkeys` | | Debug keys and texts on for this run. Any launch that opens a room directly (`--scene=`, `--room=`, `--play` ...) has them anyway; a normal start needs OPTIONS > DEV TOOLS > DEV TOOLS STATE = ON (saved). |

In-game debug keys (windowed, need the switch above): `HOME` = screenshot + paired state JSON into
`screenshots/`, `F12` = screenshot to `user://shot.png`, `DEL` = engine
pause, `G` = scene prefix-jump, `O` = options.

## Headless run control

| Flag | Example | What it does |
|---|---|---|
| `--frames=<n>` | `--frames=600` | Run n physics frames then quit, printing `ROOM_NOW` on each room change and a final `QUIT frames=N final_room=... scene=... pc=(x,y)`. The standard soak (600 = 10 s). |
| `--gameend-kill=<frame>` | | W8 soak hook: at that frame, register the ShadowLonk defeat so the ending chain runs hands-off. |
| `--bot` | | Spawn a test Bot near Link. |
| `--onelev` | | Snap Link onto the first elevator in the room. |

## Randomizer lanes

| Flag | Example | What it does |
|---|---|---|
| `--rando-gen=<seed>` | `--rando-gen=777` | Generate a full rando seed for the current slot (both quests) with every generator toggle ON, write the slot sidecars (`save_1_Rando_Data.txt` + tileset + spoiler in `user://`), and load the overlay for this session. Prints `RANDO generated` + `RANDO overlay loaded`. ⚠ Leaves the sidecar files on disk — delete after a digest (the slot SAVE json is never touched). |
| `--rando-file=<path>` | | Load a hand-written/existing sidecar instead of the slot's. |
| `--rando-scenes` | | Opt the SCENE shuffle into a `--rando-gen` seed (it is excluded from the debug-lane defaults because room swaps destabilize unrelated soaks). Equivalent in real play: the SHUFFLE SCENES FileSelect row. |
| `--quest2` | | (also here) — pick the quest-2 overlay of the seed. |

Watch the `RANDO ...` prints: `ow-enter` (hole rewires), `ow-return` (return
cells), `exit` (in-dungeon reroutes), `boss reskin`, `tileset swap`,
`swap`/`item` (enemy/item lanes), `landing WARN`.

## Cosmetic / mode toggles

| Flag | What it does |
|---|---|
| `--halloween` | Force the Halloween theme on. |
| `--anarkhya` | Alt-overworld mode. |
| `--gee` | Retro-shader pipeline on at boot. |
| `--minigame[=2]` | Boot straight into the MiniGameA gallery (ver 1 or 2). |
| `--minigamecase=<n>` | Pick the gallery course case. |

## Quit semantics (who ends the run)

`--frames=` quits (headless standard) · `--screenshot` quits after its last
capture · `--shot=` quits after its capture · `--debugpal` short-circuits
everything. Everything else runs until closed. **Never blanket-kill**
stragglers — `Stop-Process -Name 'Godot_v4.7-stable_win64_console'` by exact
image name only.

## Recipes

```sh
# film a boss fight, 8 frames 1s apart, no debug chrome, with state JSONs:
... --path godot -- --room=_PalcB_14 --play --god --cleanhud \
    --screenshot n=helmethead a=8 t=1000 --statedump=1

# deterministic menu/gameplay sequence + film strip:
... --path godot -- --scene=TownA_007 --play --inputscript=Q:/tmp/run.txt \
    --screenshot n=strip a=10 t=500

# whole-palace headless walk (magic key opens the locked doors):
... --headless --path godot -- --room=_PalcB_00 --play --god \
    --items=4194304 --walk=R --frames=1800

# rando seed digest: verify a hole rewire live (see the 40o walk):
... --headless --path godot -- --rando-gen=777 --owcell=99,60 --play \
    --walk=R --frames=400        # expect "RANDO ow-enter ..." + ROOM_NOW

# dark-room screenshot:
... --path godot -- --room=_PalcA_222 --play --litcandle --cleanhud \
    --screenshot n=darkroom a=1 t=800
```

## Gotchas (learned the hard way)

- **`--spawncell` and exit coords are 8px cells**, not 16px tiles.
- **Scene file ≠ room id** — always resolve through `--room=` or the
  spawns.json `tile` field.
- A palace's **OW door is often unreachable from the default spawn** (locked
  doors / walls between) — spawn at the door column, or bring
  `--items=4194304`.
- **Probes do not compile main.gd** — after editing main.gd, run a
  `--frames=60` headless boot as the compile check.
- `--force` holds are HELD bits: a button "press" needs the mask to CHANGE
  (use `--inputscript` for press sequences).
- Combining `--frames=` with `--screenshot`/`--shot` means `--frames` quits
  first and no capture happens.

*Written session 40p/40q (2026-07-19, tasks #226/#227). Sibling reference:
the `z2-config-and-flags` skill (same catalog + re-verification greps).*
