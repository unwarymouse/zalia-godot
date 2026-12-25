# RESEARCH — Platform / Traversal cluster (3 unported mechanics)

Research-only doc. GML ground truth from `extracted/code/` (cross-checked against
`ZALiA-src/objects/`, identical build). Object ids resolved through
`extracted/meta/objects_order.txt`, sprites through `sprites_order.txt`.
No code was changed. All speeds are 4.4 signed-byte fixed point: `px/f = value/16`,
wrapped `&255` (e.g. `224` = `224-256 = -32` → `-2 px/f`).

| # | Mechanic | Obj id | Difficulty | One-line |
|---|----------|--------|-----------|----------|
| 1 | **PlatformA** | 254 | **M** | Waypoint moving platform (Elevator gear+plank). Carry model already exists in `platform_raft.gd`. 10 rows, all `ver 1` (linear), extras COMPLETE. |
| 2 | **Challenge_IntermittentPlatformSequence** | 262 | **M–L** | Rock platforms that wave in/out of the *shared solid grid* as you cross; a traversal hazard, no award. 2 rows (**EastA + WestA, NOT MazIs** — task premise wrong). |
| 3 | **Kakusu001** | 102 | **L** | Invisible 5-platform step-puzzle pinned to room one-way solids; solving it *reveals* a normal Kakusu enemy you then kill for the kakusu count. Falls to SpawnMarker today. |

---

## 1. PlatformA (obj 254) — waypoint moving platform

### 1.1 GML ground truth

Lifecycle scripts (all under `extracted/code/`):
`gml_Script_PlatformA_init_1.gml`, `_init_2.gml`, `_init3.gml`, `_update.gml`,
`_udp.gml`, `_draw.gml`, `_end.gml`. Base: `gml_Script_Platform_init_1.gml`,
`gml_Script_Platform_update_1a.gml`.

**Base solid model** — `Platform_init_1.gml`:
- L3 `solid_type = 2` (one-way / top-solid), L4 `add_to_solid_inst_list(id)` →
  it's a moving **solid instance** (not a tile write). L6 `path_dir = 1`,
  L7-8 `location_a = location_b = 0`.

**Constants** — `PlatformA_init_1.gml`:
- L3 `Body_mid_segments = max(0,(sprite_get_width(spr_Elevator_2a_WRB)>>3)-2)` (default; overwritten by width in init_2)
- L4 `ww = 16 + (Body_mid_segments<<3)`, L5 `ww_ = ww>>1`
- L6 `hh = 8`, L7 `hh_ = 4` → **footprint = ww×8, half-height 4**
- L10 `Gear_SPRITE = 548` (`spr_Elevator_gear_1a_WRB`), L12 `Gear_TIMING1 = 8`
- L13-16 `HSPD = 16`, `VSPD = 16`, `hspd1 = 16`, `vspd1 = 16` (defaults; overwritten by spawn)
- L18 `DELAY1_DUR = 64` (endpoint pause), L19 `DELAY2_DUR = 16` (mid-waypoint pause)
- L22-24 `REV_DUR = 6`, `SPEED1 = 1` (ver-2 circular only)
- L17 `dg_path = ds_grid_create(1,3)` — the waypoint grid: col1 = X-center, col2 = Y-center.

**Spawn read + path decode** — `PlatformA_init_2.gml`:
- L9 `path_dir = sign(val(dm_spawn[dk+"_Direction"]))`
- L10-29 optional `_Path`, `_Start`, `_HSPD`, `_VSPD`, `_Width` overrides
- L31-34 `Body_mid_segments = max(0,(_width>>3)-2)`, `ww = 16+(mid<<3)` → **width $20=32 ⇒ mid=2, ww=32**; width `24 ⇒ mid=1, ww=24**
- **ver 1 waypoint decode** (L45-75): `_COUNT = string_length(_path)>>3` = 8-char blocks. Each block is **`YYYYXXXX`** (hex):
  - L53 col1(X) = `str_hex(copy(_path, i*8+5, 4))` **+ ww_**
  - L54 col2(Y) = `str_hex(copy(_path, i*8+1, 4))` **+ hh_**
  - i.e. path coords are raw **top-left**, then centered by +ww_/+hh_ (matches the SPAWN-ANCHOR-XI rule: data spawn = top-left).
  - L59 `_start = clamp(_start,-1,_COUNT-1)`; L60-63 sets `location_a = location_b = _start`
  - L65-72 pick `location_b = location_a + path_dir` (flip dir if out of range)
  - L73 `set_xy(id, dg_path[a].x, dg_path[a].y)`; L74 `timer = DELAY1_DUR` (starts paused 64f)
- **ver 2 circular** (L76-95): `radius = str_hex(_path)<<3`, `angle = _start%360`,
  `REV_DUR = 3*(radius>>5)`, `SPEED1 = 360/rev_dur/room_speed`. **Not used by any live spawn** (all 10 rows are ver 1).
- L97-100 `BodyHB_xl/xr/yt/yb` = centered box `x-ww_ .. +ww`, `y-hh_ .. +hh`.

**Movement** — `PlatformA_update.gml` ver-1 (L9-85):
- L14-28 `timer` countdown; on hit 0, set `hspd/vspd` toward `location_b`:
  - L20 `hspd = (hspd1 * hspd_dir) & 255`, L22 `vspd = (vspd1 * vspd_dir) & 255`
- L29-36 `updateX()`/`updateY()` only when not blocked by solid on that side
- L39-53 solid clip-correction (snap to 8px grid if it drives into a wall)
- L59-84 arrival test `_X_DIST1 = (x - dg_path[b].x) * sign8b(hspd)`: when `>=0` snap to `location_b`, then `location_a = location_b`, pick next `location_b`:
  - L72-76 if next is out of range → reverse `path_dir`, `timer = DELAY1_DUR` (64f endpoint pause)
  - L78-80 else `timer = DELAY2_DUR` (16f)
  - L82-83 `hspd = vspd = 0`
- **PC carry** = `Platform_update_1a.gml` → L9 `update_go_xy_on_moving_platform(dx,dy)`
  (`gml_Script_update_go_xy_on_moving_platform.gml`): every GO that is
  `is_ancestor_(object_index, 20,23,135,151)` (GameObjectA/GOB1/NPC/Item — includes the PC)
  **and** whose `cs_btm_inst == this platform` gets the platform's per-frame `dx` added to
  its x (L28-32, guarded so the platform can't shove the rider into a wall) and `dy` added to its y (L34-38).

**Draw** — `PlatformA_draw.gml`:
- L10-18 builds `Body_surf` once from sprite **545 `spr_Elevator_2a_WRB`**: left cap (0..8), `Body_mid_segments` middle tiles, right cap.
- L21-22 two gears (`draw_sprite_(548,...)`) at `drawX ∓ (ww_-4)`, x-flipped mirror pair; `Gear_yscale` spins with position (`_udp.gml`: `sign_(xl & 8)` / `sign_(yt & 8)`).
- L23 `draw_surface(Body_surf, drawX-ww_, drawY-hh_)`. Palette `pal_swap_set(palette_image, palidx)` (spawn `pal:"ORG"`).

### 1.2 Spawn reality — `godot/data/spawns.json`

All **10 rows are `ver 1`, `id 254`, `trigger PRIO`, `pal ORG`, `dir 1`**. Extras are
**COMPLETE** — the extractor emits every field the GML reads (`dir=_Direction`,
`start=_Start`, `path=_Path`, `hspd=_HSPD`, `vspd=_VSPD`, `width=_Width`). No ver-2
fields needed (no circular platform is placed).

| Tile | Room | x,y (TL) | path (YYYYXXXX×2) | decoded travel | hspd/vspd | width | start |
|------|------|----------|-------------------|----------------|-----------|-------|-------|
| MazIs_129 | _MazIs_81 | 424,176 | `00B0 01A8`→`00B0 0238` | X 424→568, Y 176 | 24 / 0 → 1.5 px/f | 32 | 0 |
| MazIs_138 | _MazIs_8A | 192,144 | `0090 00C0`→`0090 0160` | X 192→352, Y 144 | 16 / 0 → 1.0 | 32 | 1 |
| MazIs_138 | _MazIs_8A | 416,144 | `0090 01A0`→`0090 0240` | X 416→576, Y 144 | 16 / 0 | 32 | 0 |
| MazIs_138 | _MazIs_8A | 640,144 | `0090 0280`→`0090 0320` | X 640→800, Y 144 | 16 / 0 | 32 | 1 |
| MazIs_142 | _MazIs_8E | 184,144 | `0090 00B8`→`0090 0158` | X 184→344, Y 144 | 16 / 0 | 32 | 1 |
| MazIs_142 | _MazIs_8E | 416,144 | `0090 01A0`→`0090 0240` | X 416→576, Y 144 | 16 / 0 | 32 | 0 |
| MazIs_142 | _MazIs_8E | 648,144 | `0090 0288`→`0090 0328` | X 648→808, Y 144 | 16 / 0 | 32 | 1 |
| MazIs_143 | _MazIs_8F | 96,432 | `01B0 0060`→`01B0 0160` | X 96→352, Y 432 | 24 / 0 → 1.5 | 32 | 1 |
| MazIs_159 | _MazIs_9F | 100,384 | `0180 0064`→`02C0 0064` | Y 384→704, X 100 | 0 / 16 → 1.0 (vert) | 24 | 1 |
| MazIs_159 | _MazIs_9F | 324,128 | `0080 0144`→`0180 0144` | Y 128→384, X 324 | 0 / 16 (vert) | 24 | 1 |

(Decoded X/Y are raw top-left endpoints; `set_xy` uses +ww_/+hh_ centers internally.)
All live in the **Maze Island** side-scroll rooms.

### 1.3 Port integration plan sketch

- **New file:** `godot/scripts/platform_a.gd` — `class_name PlatformA extends GameObj`,
  mirroring `platform_raft.gd`'s structure. Register a dispatch in the spawner
  (wherever `PlatformRaft`/`Kakusu` dispatch lives) so `obj:"PlatformA"` stops
  falling to SpawnMarker.
- **Reuse from `platform_raft.gd`:** the whole carry pattern — `_apply_footprint()`
  (write value `2` one-way into `solid[]` under the deck each frame, track owned
  cells in a `PackedInt32Array`, release in `_exit_tree`), `_pc_riding()`, and the
  `player.xl += dx` horizontal carry. PlatformA additionally needs the **vertical**
  carry (`player.yt += dy`) for the two vertical MazIs_159 platforms — raft is
  horizontal-only; port `update_go_xy_on_moving_platform`'s dy branch (L34-38).
- **Waypoint model:** store the decoded `dg_path` as a small `Array[Vector2i]`
  (already centered), plus `location_a/b`, `path_dir`, `timer`, `DELAY1=64`,
  `DELAY2=16`. Movement uses the existing `step_x_44()`/`step_y_44()` helpers (raft
  uses `step_x_44`) rather than re-deriving 4.4.
- **Path decode helper:** 8-char `YYYYXXXX` blocks, `str_hex`, `+ww_/+hh_`. Ver-2
  circular can be deferred (no live spawn) — document in `DEFERRED.md`.
- **Draw / z:** raft uses `z_index = 49` (just behind the PC z=50) via
  `GO_depth_init(DEPTH_PC_MAIN-1)`; PlatformA's `_draw.gml` never calls a depth
  init in the ver-1 path, so use the family default. Draw = plank from
  `spr_Elevator_2a_WRB` (545) + two mirrored gears `spr_Elevator_gear_1a_WRB` (548);
  simplest port draw = repeat the plank tile `ww>>3` times + two gear sprites (gears
  are pure cosmetic — the `Gear_yscale` flip can be a later polish).

### 1.4 Proposed probe pins (derived from GML, not port output)

- Footprint size `ww×hh = 32×8` for width-32 rows, `24×8` for width-24 rows
  (`init_1` L4-6, `init_2` L31-34).
- MazIs_129 travel span = `568-424 = 144 px` at `24/16 = 1.5 px/f` ⇒ **96 frames** one-way
  (+64f `DELAY1` endpoint pause) (`init_2` path decode; `update` L20; `DELAY1_DUR` L18).
- MazIs_159 (vertical) span = `704-384 = 320 px` at `16/16 = 1.0 px/f` ⇒ **320 frames**.
- Carrier eligibility: only a GO with `cs_btm_inst == platform` is carried
  (`update_go_xy_on_moving_platform` L5).

### 1.5 Open questions / missing files
- None missing. `updateX`/`updateY`/`update_cs_points_1`/`GO_update_cs_1` are the
  standard GameObj sensor helpers already ported for other families; confirm the
  port equivalents cover a **top-solid moving instance** (raft already proves they do).

---

## 2. Challenge_IntermittentPlatformSequence (obj 262)

### 2.1 GML ground truth

Scripts: `gml_Script_Challenge_IntermittentPlatformSequence_init.gml`,
`_update.gml`, `_draw.gml`, `_end.gml` (+ `gml_Object_..._Draw_0.gml` → calls draw).

**States** (`init` L2-7): `SLEEP=1, TELL=2, ANIM_IN=3, ANIM_OUT=4, FULL=5`.

**Timings** — `init` L9-32 selects `_CASE = 3` (hard-coded, NOT the spawn `ver`):
```
DUR_TELL = 24    DUR_ANIM = 24    DUR_FULL = 144
DUR_START = 128  DUR_SLEEP = 255            (init L33-34)
```
**Sprites** (`init` L35-37): `SPR_PLAT_1A = 589` (`spr_Platform_Rock_01a`),
`1B = 590 (_01b)`, `1C = 591 (_01c)`.

**HIDDEN flag** (`init` L38-49): reads `dk+"_Data01"`, finds `"HIDDEN"` + 2 hex →
`HIDDEN_TYPE`. Draw L1-4: `if (!rm_brightness && HIDDEN_TYPE==1) exit` — hidden in dark
rooms only.

**Platform table** `dg_platform` — `PLATFORMS` × 7 props: col0 `state`, col1 `timer`,
col2 `CLM` (tile col), col3 `ROW` (tile row), col4 `CLMS` (col span, tiles),
col5 `ROWS` (row span, tiles), col6 `is_solid` flag. Built per `ver`:
- **ver 2** (`init` L148-217): `PLATFORMS = 9`, hard-coded col/row/span table (e.g. p0 = CLM44,ROW15,2×2; some CLMS=4).
- **ver 3** (`init` L219-320): `PLATFORMS = 12`, hard-coded (p0 = CLM28,ROW20,4×2; p1 = 36,20,2×2; …).
- `dg_restart` (2 cols) = left & right trigger rects derived from the first/last platform
  columns and the camera/room bounds (`init` L135-146 / 309-319).
- L401-407: if `_View_Data & 1 && rm_row0`, all rows shift by `rm_row0` (large-room offset).

**Update** — `_update.gml`:
- L1-56 restart logic: if PC BodyHB overlaps a `dg_restart` rect **and** `seq_dir` differs,
  and no platform is currently in-view/active (L11-38), flip `seq_dir` and re-arm platform
  0 (or last) with `DUR_START` — restarts the wave from the side the PC entered.
- L57-159 the wave: for each platform (front-to-back per `seq_dir`), decrement its timer and
  run its state machine:
  - **SLEEP** (L74-89): p0 arms `TELL/DUR_TELL` when its timer hits 0; others arm when the
    *previous* platform is `FULL` with `timer ≤ 32+DUR_TELL+DUR_ANIM` (= 80) — a staggered wave.
  - **TELL** (L90-96): after `DUR_TELL` (24f) → `ANIM_IN/DUR_ANIM`.
  - **ANIM_IN** (L97-121): on timer 0, **write value `1` (full solid)** into
    `global.dg_solid` AND `g.dg_RmTile_TempSolid` for the whole `CLMS×ROWS` block
    (L104-113), play `_BlockBreak` if in view, → `FULL/DUR_FULL` (144f).
  - **FULL** (L122-137): sets `is_solid=1`; on timer 0 play `_BridgeCrumble`, → `ANIM_OUT/DUR_ANIM`.
  - **ANIM_OUT** (L138-158): on timer 0, **clear solids back to 0** for the block, → `SLEEP`
    (`timer = DUR_SLEEP*!_i` — only platform 0 gets the 255f cooldown).

**Draw** — `_draw.gml`: per platform, palette `PI_LIT1/PI_DRK1` on `palidx = PI_BGR1`,
draws `CLMS>>1` copies of the rock sprite (`_x + (_j<<4)`, i.e. a 16px rock per 2 tile-cols).
Sprite chosen by state/timer to animate the pop-in / pop-out (1C→1B→1A on the way in,
1A solid while FULL, reverse on the way out).

**Collision model:** the platform IS the **shared room solid grid** — it writes `1` into
`global.dg_solid` while FULL and clears it when gone. There is **no per-instance body**;
the PC collides via the normal tile-solid path. There is **no challenge-completion state /
award** — it's a repeating traversal hazard that reverses direction based on which edge the
PC is standing at.

### 2.2 Spawn reality

Task premise says "2 spawns in MazIs" — **incorrect**. The two rows are:

| Tile | Room | ver | trigger | extras |
|------|------|-----|---------|--------|
| EastA_109 | _EastA_B1 | **3** | CHALLENGE | `["HIDDEN1"]` |
| WestA_071 | _WestA_21 | **2** | CHALLENGE | `["HIDDEN1"]` |

`x=y=0` (geometry is entirely in the hard-coded `dg_platform` table, positioned by
tile col/row). Extras **COMPLETE**: the only spawn field the GML reads is `_Data01`
(→ `HIDDEN1` → `HIDDEN_TYPE = 0x01`, so both are hidden while the room is dark). Both
use the CHALLENGE trigger. **No MazIs spawn of this object exists.**

### 2.3 Port integration plan sketch

- **New file:** `godot/scripts/challenge_intermittent_platforms.gd`
  (`extends GameObj` or a lighter `Node2D`, since it has no body of its own).
- **Reuse:** the `solid[]`/`solid_w`/`solid_h` write pattern from
  `platform_raft.gd::_apply_footprint` — but writing value **`1` (full solid)**, not
  one-way, and over a `CLMS×ROWS` block, gated on the platform's FULL state. Track owned
  cells for clean release on `ANIM_OUT` and `_exit_tree`.
- **State machine:** direct port of the 5-state per-platform timer machine; hard-code the
  ver-2 (9) and ver-3 (12) tables verbatim from `init`. `_CASE=3` timings are constant.
- **Draw:** rock sprites `spr_Platform_Rock_01a/b/c` (589/590/591), palette `PI_BGR1`
  +`PI_LIT1/PI_DRK1`. z: family default (background-ish); it draws room-colored rocks.
- **Audio:** `_BlockBreak` (appear) and `_BridgeCrumble` (crumble) — both already used
  elsewhere in the port (bridge-crumble is cited in MEMORY as a shipped theme track).
- **Dark gate:** honor `HIDDEN_TYPE==1` → skip draw when `rm_brightness==0` (dark-room
  system already exists in the port).

### 2.4 Proposed probe pins (from GML)

- Full per-platform cycle = `DUR_TELL + DUR_ANIM + DUR_FULL + DUR_ANIM = 24+24+144+24 = 216`
  frames (+ the front platform's `DUR_SLEEP=255` cooldown) (`init` L23-34).
- Wave stagger: platform N arms when platform N-1 is FULL with `timer ≤ 80`
  (`update` L84: `32 + DUR_TELL + DUR_ANIM`).
- ver 3 = 12 platforms, ver 2 = 9 platforms (`init` L219/L148).
- ver-3 platform 0 solid block = tiles (CLM 28, ROW 20, 4×2) ⇒ px rect
  `(224,160,32,16)` while FULL (`init` L224-227, `<<3`).

### 2.5 Open questions / missing files
- None missing. Confirm the port exposes `rectInView` / camera-view test and
  `_View_Data & 1 / rm_row0` large-room row shift (used for the EastA large room).

---

## 3. Kakusu001 (DthMt_015, obj 102) — invisible 5-platform reveal puzzle

### 3.1 GML ground truth

Scripts: `gml_Script_Kakusu001_init2.gml`, `_update.gml`, `_draw.gml`, `_draw_1.gml`,
`_end.gml`. Base: `Kakusu_init.gml`, `Kakusu_init2.gml`, `Kakusu_update.gml`,
`Kakusu_update_defeated.gml`.

**Sub-states** (`init2` L1-5): `CHLG_1A=1, CHLG_1B=2, ACTV=3`; starts `CHLG_1A`.
Abilities set (L6-8): `|2 |8 |4` (walk, hop, speed-phase — used only after reveal).

**Platform grid build** — `init2`:
- L14 `Platform_COUNT = 5`, L15 `PLATFORM_DEPTH = 144`, L16 `PLATFORM_PI = PI_BGR2`.
- L25 `dg_platform = ds_grid_create(5, 5)`; cols: `0=activated flag`, `1=tile CLM`,
  `2=tile ROW`, `SURF_IDX=3`, `TSRC_IDX=4`.
- L34-64 a `_dl_TSRC` list of 10 packed tile-source words is repacked (nibble→tile-source
  byte) and 5 of them assigned to the 5 platforms — this is only the **camouflage tile art**
  each hidden platform draws (built into a 16×16 surface from background tiles 15/16/17/21).
- **Layout scan** (L66-85): for each of the 5 platforms, starting 3 columns right of the
  previous platform's column (`_clm = dg_platform[idx].CLM + 3`), scan columns rightward and
  rows **bottom-up**; the first cell with `global.dg_solid[_j,_k] & 2` (a **one-way / top-solid**
  cell) becomes that platform's `(CLM,ROW)`. → The 5 invisible platforms are pinned to the
  5 successive top-solid ledges of the room, left to right.
- L86-89 the object parks itself at platform index `Platform_COUNT-3 = 2` (the middle one):
  `x = (dg_platform[2].CLM<<3)+ww_`, `y = (dg_platform[2].ROW<<3)-hh_`.
- L90 `Kakusu_init2()` (normal body/eye sprite setup; body_type/eyes stay 1).

**Puzzle update** — `Kakusu001_update.gml`:
- **CHLG_1A** (L3-20): while PC not airborne (`!pc.ogr`), if the PC's bottom sensor
  (`csBtm1X..csBtm2X`, ~16px) sits within platform 0's cell **at platform 0's row**
  (`pc.csBtm1Y>>3 == dg_platform[0].ROW`) → clear all activated flags, mark platform 0
  active, `aud_play_combo1(3)`, → CHLG_1B.
- **CHLG_1B** (L21-91): requires PC grounded (`pc.cs & 4`). Reads the two solid cells under
  the PC's feet; if either has bit 2 (`_SOLID1&2 || _SOLID2&2`) it checks whether the PC's
  16px footprint overlaps the **next** platform `_i` or the **previous** `_i-1`
  (`rectInRect`, L56-57):
  - stepping on the correct next platform → mark it active (L62), advance `PlatformNext_idx`,
    `aud_play_combo1(3)`.
  - reaching the **last** platform (`_i+1 == Platform_COUNT`, L63) → **REVEAL**: `facing_dir=-1`,
    `hspd=(hspd_jump*-1)&255 = 224 (-2 px/f)`, `vspd = VSPD_REVEAL`, `ogr=1`, set `stun_timer`,
    play `_StrikeEnemy` + `SND_REVEAL` (`_Secret`), → **ACTV** (L64-73).
  - stepping anywhere else / off-sequence → reset all flags, `aud_play_combo1(3)`, back to CHLG_1A (L85-90).
- **ACTV** (L92-94): `Kakusu_update()` — from here it's a normal hopping Kakusu enemy.

`VSPD_REVEAL = vspd_jump` (`init2` L9); `vspd_jump = VSPD_JUMP_HGH = 158`
(`Kakusu_init.gml` L18-20) ⇒ `158-256 = -98 → -6.125 px/f` upward launch.

**Draw** — `Kakusu001_draw.gml`: in CHLG states it draws only the **next un-activated**
platform (L3-12 finds first flag==0) as a faint camouflaged hint: `draw_sprite_(525,...,16,16)`
(`spr_1x1_WHT` block) then the 16×16 tile-camouflage surface built in `_draw_1.gml` from
background tiles (ts 15/16/17/21), palette `PLATFORM_PI` +LIT/DRK, `depth = PLATFORM_DEPTH-1`.
After reveal it falls through to `Kakusu_draw()` (normal enemy).

**Award** — `Kakusu_update_defeated.gml` (unchanged from the family): when the revealed
enemy dies (`state == state_EXPLODE`) and its `dk_spawn` isn't already recorded:
`f.kakusu_count++`, `dm_kakusu[dk_spawn]=1`, `dm_kakusu["_Defeated_Count"]=count`. That count
is what `get_kakusu_count` (`return dm_kakusu["_Defeated_Count"]`) feeds to the Maze-Island Moai.

### 3.2 Spawn reality

Single row:

| Tile | Room | ver | trigger | extras |
|------|------|-----|---------|--------|
| DthMt_015 | _DthMt_F | 1 | PRIO | `treasure_map:1`, `["_Treasure_Map01"]` |

`x=y=0` — the whole geometry is discovered at runtime by scanning the room's one-way
solids, so **no spawn geometry is needed and extras are COMPLETE** for what the GML consumes
(`dk_spawn` for the defeat key; `_Treasure_Map01` is the separate DthMt treasure-map reward
handled by the treasure-map system, not by Kakusu001 itself).

### 3.3 Port integration plan sketch

- **Extend `godot/scripts/kakusu.gd`** rather than a new file — add a
  `Special.PLATFORM_PUZZLE` (or `sub_state` path) alongside the existing
  `BLOCK_SWITCH`/`STAB_REVEAL` hidden-tick pattern (`kakusu.gd` L139-150 already gates on
  `special`/`revealed`). Add `"Kakusu001"` to `CONFIG`.
- **Reuse:**
  - `SaveGame.defeat_kakusu(scene_key, spawn_i)` + the `_recorded` one-shot
    (`kakusu.gd` L124-129) — the award path already works; the reveal just needs to reach
    the normal death pipeline.
  - The shared `solid[]`/`solid_w`/`solid_h` on `GameObj` (same array raft/kakusu use) to
    run the **`& 2` one-way scan** for the 5 platform anchors. `game_obj.gd` comments
    confirm `value 2 = one-way` (`tile_world.gd` L13; `game_obj.gd` L609 solid-read helper).
  - Player bottom-sensor fields (`csBtm*`, `cs`, `ogr`) already exposed on the port Player.
- **New logic:** the CHLG_1A/1B step-sequence FSM, the 5-anchor scan, and the camouflage
  hint draw. The tile-camouflage surface (`_draw_1.gml`) can be simplified to a faint block
  or a single tile-region draw for a first pass (document the simplification in `DEFERRED.md`).
- **z / draw:** hint uses `PLATFORM_DEPTH = 144` (background band); after reveal use the
  normal Kakusu depth.

### 3.4 Proposed probe pins (from GML)

- `Platform_COUNT = 5`, anchors scanned left→right each starting `+3` columns past the
  previous, first `dg_solid & 2` cell bottom-up (`init2` L14, L66-84).
- Object parks at platform index `2` (`Platform_COUNT-3`), `x=(CLM2<<3)+ww_`,
  `y=(ROW2<<3)-hh_` (`init2` L86-89; `ww_=8, hh_=8` for a 16×16 body).
- Reveal launch: `hspd = 224 (-2 px/f)`, `vspd = 158 (-6.125 px/f)` (`update` L66-67,
  `init2` L9, `Kakusu_init` L18).
- Completion award: `_Defeated_Count += 1` exactly once, only on `state_EXPLODE`
  (`Kakusu_update_defeated` L1-5).

### 3.5 Open questions / missing files
- None missing. **One thing to verify against the room data:** the `& 2` one-way scan
  assumes DthMt_015 (`_DthMt_F`) actually has 5 successive top-solid ledges in the port's
  solid grid. If the port's tile→solid extraction doesn't set bit 2 (one-way) on those
  ledges the same way GM's `dg_solid` does, the scan finds fewer than 5 anchors. Confirm the
  port solid grid distinguishes bit 2 (one-way) from bit 1 (full solid) for DthMt tiles
  before wiring the puzzle (`tile_world.gd` solid-build path).

---

## Cross-cutting notes

- **Shared carry / footprint primitive.** All three lean on the same idea already proven in
  `platform_raft.gd`: own a set of cells in the global `solid[]` grid, rewrite them each
  frame, release on exit. PlatformA writes **one-way (2)** like the raft; the Intermittent
  sequence writes **full solid (1)**; Kakusu001 only *reads* the grid (`& 2`). Factoring the
  raft's `_apply_footprint`/`_exit_tree` release into a tiny shared mixin would serve #1 and #2.
- **4.4 speeds:** PlatformA `hspd/vspd` = raw bytes 16/24 → 1.0/1.5 px/f; Kakusu reveal
  `224 = -2`, `158 = -6.125`. Use the existing `step_x_44`/`step_y_44` helpers.
- **Task-premise corrections found:** (a) `Challenge_IntermittentPlatformSequence` spawns are
  in **EastA_109 (ver 3)** and **WestA_071 (ver 2)**, not MazIs; (b) its internal timing
  `_CASE` is hard-coded `3`, independent of the spawn `ver` (which only picks the platform
  table). All PlatformA rows are ver-1 linear; no circular platform is placed anywhere.
