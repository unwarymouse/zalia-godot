# RESEARCH — BubbA CLING wall-crawler (ver bit `$20`)

**Size estimate: L** (a self-contained 9×9 `ds_grid` state machine + a 4-way
surface-crawl FSM with inside/outside-corner wrapping and a per-frame rotation
draw). It is not a "few constants" job; it is a small subsystem that lives
*inside* `enemy_bubble.gd`.

Research-only doc. GML ground truth is `ZALiA-src/scripts/*.gml` (preferred),
cross-checked against `extracted/code/gml_Script_*.gml` (identical build — the two
copies of every cling script are byte-identical). No code, data, or existing doc
was modified.

Reading conventions (project law):
- Speeds are 4.4 signed-byte fixed point: `px/f = value/16`, stored `&$FF`.
  `$10 = 16 → 1 px/f`; `$20 = 32 → 2 px/f`; a negated speed like `-16 &$FF = $F0
  = 240 → 240-256 = -16 → -1 px/f`.
- Data-spawn `(x,y)` = **TOP-LEFT**. The bubble's live `x,y` are its **CENTRE**
  (`init_vars_go_1a.gml:16,22`: `ww_ = ww>>1 = 8`, `xc = xl+ww_`; the bubble
  object literally uses `x,y` as centre). Keep this straight — the cling code is
  written entirely in centre coordinates, the port is written in `xl,yt`.
- `TID_SOLID1 = $01` (`ZALiA.project.gmx:16789`). `collide_solid_grid(x,y)`
  returns `global.dg_solid[#x>>3, y>>3]` and the cling code masks `& TID_SOLID1`,
  i.e. "is this 8-px cell solid?" (`collide_solid_grid.gml:1-12`).

---

## 0. Where CLING lives in the frame

`Bubble_init2.gml:86-89`:
```
if (ver & VER_BIT_CLNG)      // VER_BIT_CLNG = $20  (init2:12)
    Bubble_cling_init(_DIR_DATA);
```
`Bubble_update.gml:84-121` (the whole cling path):
```
updateX(); updateY();          // 86-87  free 4.4 integration first
GO_update_cs();                // 89     (standard cs bitmask — cling ignores it)
if (ver&VER_BIT_CLNG)          // 96
    Bubble_cling_update_1a();  // 98     ← the crawl FSM
GOB_update_2();                // 106
if (cs&CS_BD1) {               // 107    body-contact w/ PC
    enemy_collide_pc_body();   // 109    contact damage
    mp_drain_counter++;        // 110
    if!(mp_drain_counter&$1) adjust_stat(0,-2);  // 111  −2 MP every other frame
}
if (ver&VER_BIT_CLNG) exit;    // 118-120 ← cling SKIPS giant-split, STAB, ricochet
```

So a cling bubble: (1) integrates `hspd/vspd` normally, then (2) `cling_update_1a`
**overwrites** its position/velocity to hug the wall, then (3) still does the
normal body-contact damage + MP drain, then (4) `exit`s before the giant-split
(`update:130`), STAB-reverse (`update:168`), and the screen-edge/wall ricochet
(`update:209-228`) that the base bubble runs. **Cling bubbles never split, never
STAB-bounce, never ricochet off the view edge** — those are mutually exclusive
with the crawl.

Draw is shared (`Bubble_draw.gml`), with one cling-only line:
`_ROT = rotation * 90` (`Bubble_draw.gml:7-8`).

---

## 1. The `dg_cling` grid

### 1.1 Construction (`Bubble_cling_init.gml:76-105`)

```
dg_cling = ds_grid_create(4+4+1, 3+3+3);   // 9 columns × 9 rows
ds_grid_clear(dg_cling, 0);
var _I2 = ds_grid_width(dg_cling)-4;  // = 5   (start of the 4 CENTRE columns)
var _I1 = _I2-4;                      // = 1   (start of the 4 CORNER columns)
var _I3 = ds_grid_height(dg_cling)-2; // = 7   (row index used as a ±1 pivot)
```
`CLING_VER` is set to `1` then immediately `2` (`init:6-7`) and the commented-out
lines `78-79` show both branches build the *same* 9×9 grid — **`CLING_VER` is
vestigial, always 2, unused**. Do not port it.

### 1.2 Column semantics

| Col | Role | Which probe point |
|-----|------|-------------------|
| **0** | STATE column (not a probe point) | — |
| 1 | corner | **top-left**  (`_ib=0`) |
| 2 | corner | **top-right** (`_ib=1`) |
| 3 | corner | **bottom-left** (`_ib=2`) |
| 4 | corner | **bottom-right** (`_ib=3`) |
| 5 (`_I2+0`) | centre | **RIGHT** edge midpoint |
| 6 (`_I2+1`) | centre | **LEFT** edge midpoint |
| 7 (`_I2+2`) | centre | **BOTTOM** edge midpoint |
| 8 (`_I2+3`) | centre | **TOP** edge midpoint |

(ordering fixed by the `_ib=(_i-1)&3` walk in `update_2a:11-34`; the code comments
confirm "corners: 0 top-lft 1 top-rgt 2 btm-lft 3 btm-rgt" and "centres: 0 rgt 1
lft 2 btm 3 top".)

### 1.3 Row semantics

For **probe columns 1–8** (`update_2a:17-40`):

| Row | Meaning |
|-----|---------|
| 0 | colliding-this-frame (`collide_solid_grid(px,py) & TID_SOLID1`, else bounds/chain flag) |
| 1 | probe point world **x** |
| 2 | probe point world **y** |
| 3 | previous-frame colliding (row0 copied) |
| 4 | previous x (row1 copied) |
| 5 | previous y (row2 copied) |
| 6 | *(centre cols only)* grid-column of one adjacent corner |
| 7 | unused (always 0) |
| 8 | *(centre cols only)* grid-column of the other adjacent corner |

For the **STATE column 0**:

| Row | Meaning |
|-----|---------|
| 0 | **cling side** — which body edge is anchored to the wall: `0` (airborne) or bit `$1`=RGT / `$2`=LFT / `$4`=BTM / `$8`=TOP |
| 1 | cling side, previous frame |
| 2 | colliding-sides (init `-1` = "not yet determined"; never re-used after init) |
| 3 | colliding-sides prev frame |
| 4 | **OR of every probe's row-0** (`0` ⇒ *no* point is colliding ⇒ fully airborne). Recomputed each `update_2a`. |
| 5–8 | unused |

### 1.4 The corner-index cross-reference (`init:86-96`) — transcribed mechanically

These eight writes fill rows 6 and 8 of the four centre columns with the
**grid-column index of the two corners flanking that centre point**, so the crawl
code can jump "centre → the corner ahead of me" in one lookup. `_I2=5, _I1=1,
_I3=7` ⇒ `_I3-1=6, _I3+1=8`; `_I1+0..3 = 1,2,3,4`:

| GML line | cell written | value | reads as |
|----------|-------------|-------|----------|
| `init:86` | `[5, 8]` (RGT centre, row 8) | `_I1+3 = 4` | RGT edge's **bottom-right** corner = col 4 |
| `init:87` | `[5, 6]` (RGT centre, row 6) | `_I1+1 = 2` | RGT edge's **top-right** corner = col 2 |
| `init:89` | `[6, 8]` (LFT centre, row 8) | `_I1+2 = 3` | LFT edge's **bottom-left** corner = col 3 |
| `init:90` | `[6, 6]` (LFT centre, row 6) | `_I1+0 = 1` | LFT edge's **top-left** corner = col 1 |
| `init:92` | `[7, 8]` (BTM centre, row 8) | `_I1+3 = 4` | BTM edge's **bottom-right** corner = col 4 |
| `init:93` | `[7, 6]` (BTM centre, row 6) | `_I1+2 = 3` | BTM edge's **bottom-left** corner = col 3 |
| `init:95` | `[8, 8]` (TOP centre, row 8) | `_I1+1 = 2` | TOP edge's **top-right** corner = col 2 |
| `init:96` | `[8, 6]` (TOP centre, row 6) | `_I1+0 = 1` | TOP edge's **top-left** corner = col 1 |

**Lookup rule** (`update_1a:99`): `_IDX1 = dg_cling[#_IDX2, _I3 + -bit_dir(_MOVE_DIR)]`.
`bit_dir` returns `+1` for a right/down move, `-1` for left/up (`bit_dir.gml`).
So a **right/down** crawl reads row `7-1 = 6`; a **left/up** crawl reads row
`7+1 = 8`. That selects the corner *in the direction of travel* along the wall —
the corner that will be the first to leave the wall at an outside corner.

### 1.5 Full 9×9 grid snapshot (values that are constant across the object's life)

Only rows 6/7/8 of the centre columns hold permanent constants (set once in init);
everything else (rows 0–5) is recomputed every frame from geometry. `·` = 0/derived.

```
        col0    c1     c2     c3     c4     c5(RGT) c6(LFT) c7(BTM) c8(TOP)
        STATE  tl-cnr tr-cnr bl-cnr br-cnr  centre  centre  centre  centre
row0    side    coll   coll   coll   coll    coll    coll    coll    coll   (per-frame)
row1    side'   x      x      x      x       x       x       x       x      (per-frame)
row2   collS    y      y      y      y       y       y       y       y      (per-frame)
row3   collS'   coll'  coll'  coll'  coll'   coll'   coll'   coll'   coll'  (per-frame)
row4   anyColl  x'     x'     x'     x'      x'      x'      x'      x'     (per-frame)
row5     ·      y'     y'     y'     y'      y'      y'      y'      y'     (per-frame)
row6     ·      ·      ·      ·      ·       2       1       3       1      ← const (init)
row7     ·      ·      ·      ·      ·       0       0       0       0      ← unused
row8     ·      ·      ·      ·      ·       4       3       4       2      ← const (init)
```

### 1.6 Probe-point geometry (`update_2a:23-34`) — the 8-point cross

`POINT_OFF = ww_ - WALL_PAD = 8 - 4 = 4` (`init:17-18`). `sign_(0) = -1`
(`sign_.gml`: returns `-1` for anything not `>0`). Working the `_ib` arithmetic:

| Point (col) | offset from centre `(x,y)` |
|-------------|-----------------------------|
| top-left (1) | `(x-5, y-5)` |
| top-right (2) | `(x+4, y-5)` |
| bottom-left (3) | `(x-5, y+4)` |
| bottom-right (4) | `(x+4, y+4)` |
| RIGHT centre (5) | `(x+4, y)` |
| LEFT centre (6) | `(x-5, y)` |
| BOTTOM centre (7) | `(x, y+4)` |
| TOP centre (8) | `(x, y-5)` |

Note the asymmetry: the "+1" in `(POINT_OFF + !(...))` pushes the left/top points
to −5 while right/bottom stay +4. For a 16×16 body (`x=xl+8`, sprite spans
`xl..xl+15 = x-8..x+7`) these 9 points sit 3–4 px inside each edge.

`update_2a` also promotes a point to "colliding" when it is **over a `dg_chain`
tile** (moving-platform chain tiles, `2a:47-49`) or **outside the camera's
travel rectangle** (`2a:53-57`, `!pointInRect(px,py, cam_xl_min(), cam_yt_min(),
cam_x_range(), cam_y_range())`). ⇒ **The camera bounds and chain tiles act as
walls for the crawl** (the bubble stays on-screen and can ride chain tiles).

---

## 2. The crawl update (`Bubble_cling_update_1a` + helpers)

Per frame, `Bubble_update` has already done `updateX/updateY` (free drift), then:

### 2.0 `update_2a` — refresh all 9 probes (`Bubble_cling_update_2a.gml`)
Copies rows 0/1/2 → 3/4/5 (history), recomputes each probe's world position from
the *current* centre, sets row0 = solid/chain/off-camera, and ORs the lot into
`[#0,4]`.

### 2.1 `update_1a` — the FSM (`Bubble_cling_update_1a.gml`)

```
Bubble_cling_update_2a();                         // 1a:4  refresh probes
_MOVE_DIR = byte_bit_dir(hspd,vspd);              // 1a:20  $1/$2/$4/$8 (or $0)
_IDX      = bitNum(_MOVE_DIR)-1;                   // 1a:26  0=RGT 1=LFT 2=BTM 3=TOP
```
`byte_bit_dir` (`byte_bit_dir.gml`): `$00→0, $01-$7F→$1, $80-$FF→$2` for hspd; `×4`
for vspd. Since a clung bubble has exactly one of hspd/vspd non-zero, `_MOVE_DIR`
is a single bit = **the leading edge in the direction of travel**.

There are three mutually-exclusive cases:

**Case A — leading centre point hit a wall (inside corner / re-attach), `1a:29-94`.**
`if (dg_cling[#_I2+_IDX,0])` — the centre probe on the moving edge is solid.
- `_NEW_DIR = -sign_(dg_cling[#_idx3,0])` where `_idx3` is the *perpendicular*
  pair (`RGT/LFT` if moving vertically, `BTM/TOP` if moving horizontally,
  `1a:31-34`). If neither perpendicular side is colliding, `_NEW_DIR =
  sign_(irandom(1))` — a **coin-flip turn** (`1a:36-40`).
- Snap flush to the wall and turn 90°: `_OFF = -(point&$7)` or `$7+_OFF` toward
  the wall; the perpendicular axis gets `abs(_OFF)*_NEW_DIR` (`1a:47-56`).
  `set_xy`, then `hspd/vspd` become `spdBase*_NEW_DIR` along the *other* axis
  (`1a:86-89`). `dg_cling[#0,0] = _MOVE_DIR` (new cling side), then
  `Bubble_cling_update_3a()` rotates the sprite (`1a:91-93`).
  → This is the **inside-corner** turn (crawling down a wall, hit the floor, now
  crawl along the floor).

**Case B — cling side lost the wall (outside corner / wrap), `1a:95-173`.**
`else if (dg_cling[#0,0])` — still nominally clung but the leading centre did *not*
collide. Look up the leading corner via `_IDX1 = dg_cling[#_IDX2, _I3 -
bit_dir(_MOVE_DIR)]` (§1.4).
- `if (!centre_colliding && !leading_corner_colliding)` (`1a:102-103`) — the wall
  has ended. Compute a wrap-around target one pixel past the corner (`switch
  _MOVE_DIR`, `1a:109-149`) and probe it with `collide_solid_grid(_x,_y) &
  TID_SOLID1`:
  - **solid there** (`1a:153`) ⇒ **wrap around the outside corner**: snap, set
    velocity on the new axis, and flip the cling side to the adjacent face
    (`dg_cling[#0,0] = _MOVE_DIR ^ $3` for a horizontal move, `^ $C` for vertical,
    `1a:163-164`), `update_3a` rotate.
  - **nothing there and `!dg_cling[#0,4]`** (no point colliding at all, `1a:168`)
    ⇒ **DETACH**: `dg_cling[#0,0] = 0`, `Bubble_cling_update_4a()` re-orients the
    sprite for a clean re-attach. The bubble keeps its current `hspd/vspd` and
    drifts as a free bubble until a leading point next hits solid (Case A).

**Case C — no leading collision and no cling side** ⇒ nothing happens this frame
(it drifts; probes were still refreshed). It re-enters Case A the moment a point
touches solid.

### 2.2 Speed
Every attach/turn sets the moving-axis speed to `(spdBase*_NEW_DIR) &$FF`
(`1a:88-89, 159-160`). `spdBase = $10` (1 px/f) for ver 32, `$20` (2 px/f) for
ver 34 (`FAST`). The stationary axis is forced to `0`. So a clung bubble crawls at
a constant 1 or 2 px/f **along** the surface and never accelerates.

### 2.3 Does it ever detach?
Yes — only at an **outside corner into open space** (Case B detach, `1a:168-171`).
It does **not** detach on damage, on stun, or when the PC touches it. On stun,
`Bubble_update.gml:73-77` exits before the cling call entirely (frozen in place).

### 2.4 Moving / breakable tiles
- **Chain tiles**: treated as solid walls (`2a:47`). A cling bubble will crawl
  onto/around moving-platform chains.
- **Breakable blocks**: no special code — while intact their cell is solid, so the
  bubble clings; when broken the cell clears and the bubble hits Case B (wrap or
  detach) next frame. Nothing bespoke.

---

## 3. Initial attach (`Bubble_cling_init.gml`)

1. **Speed / direction seed** (from `init2` *before* `cling_init`):
   `spdBase = $10` (ver32) or `$20` (ver34). `_DIR_DATA` = the spawn `_Direction`
   value (`init2:46-49`, default `$A`).
2. **`_direction` resolve** (`init:22-54`): starts `= argument[0]` (`_DIR_DATA`);
   overridden by the spawn's `STR_Direction` value if present and non-zero
   (`init:26-33`); finally `clamp(bit1st(_direction), $1, $8)` — reduced to a
   **single bit** `$1/$2/$4/$8`. The `_TowardsPC` block (`init:35-52`) is fully
   commented out — ignore it.
3. **Grid-snap** (`init:57`): `set_xlyt(id, (xl>>3)<<3, (yt>>3)<<3)` — snaps the
   TOP-LEFT to the nearest 8-px tile origin (down-left). Centre then = `xl+8,
   yt+8`.
4. **Seed velocity** (`init:62-71`): `hspd = byte(spdBase*bit_dir(_direction&$3))`,
   `vspd = byte(spdBase*bit_dir(_direction&$C))`. Exactly one is non-zero
   (`_direction` is a single bit).
5. **Forced cling side from data** (`init:99-100`): `dg_cling[#0,0] =
   clamp(bit1st(val(dm_spawn[?dk_spawn+"_Data02"])), 0, 8)`. None of the 14 quest-1
   spawns carry a `_Data02` key ⇒ `val(undefined)=0` ⇒ cling side starts `0`.
6. **First probe + flush** (`init:108-123`): `update_2a`, then compute a sub-tile
   `_X_OFF/_Y_OFF` (`init:111-121`) to seat the body flush against whichever wall a
   centre point already touches, `set_xy`.
7. **Attach decision** (`init:127-175`) — run `update_2a` again, then:
   - `_direction & $3` (bubble seeded moving **horizontally**, seek a *vertical*
     wall): if a BTM/TOP centre already collides → provisionally cling to
     floor/ceiling (`$4<<(top!=0)`). If the RGT centre collides & `_direction&$1`,
     **or** the LFT centre collides & `_direction&$2` → **cling to that side**:
     `dg_cling[#0,0]=_direction`, `hspd=0`, and `vspd = -spdBase` (up) if a floor is
     below else `+spdBase` (down) (`init:141-151`).
   - `else` (`_direction & $C`, seeded moving **vertically**, seek a *horizontal*
     wall): symmetric — cling to a RGT/LFT wall found, else if BTM/TOP collides &
     matching `_direction` bit → **cling to floor/ceiling**: `vspd=0`, `hspd =
     -spdBase` (left) if RGT wall present else `+spdBase` (right) (`init:155-172`).
   - If nothing was found (`!dg_cling[#0,0]`) → `Bubble_cling_update_4a()` sets the
     rest orientation for the eventual free-drift re-attach (`init:179`).

**In plain terms:** a `_Direction` with a horizontal bit (`$1`/`$2`) means "drift
sideways until you hit a **vertical wall**, then crawl **up/down** it"; a
`_Direction` with a vertical bit (`$4`/`$8`) means "drift up/down until you hit a
**floor/ceiling**, then crawl **left/right** along it." Which way it turns first is
decided by what solid is already adjacent at spawn (spawns are hand-placed against
their wall).

**ver 34 = CLING | FAST**: identical logic, `spdBase` just doubles to `$20`
(2 px/f). No other behavioural change.

---

## 4. Draw (`Bubble_draw.gml` + `_3a`/`_4a`)

- `_ROT = rotation * 90` (`Bubble_draw.gml:7-8`); `rotation` ∈ {0,1,2,3}.
- Non-giant draw (`Bubble_draw.gml:23-26`):
  ```
  draw_sprite_(spr_aura, 0, drawX,drawY, -1, xScale,yScale);                 // NO rotation
  draw_sprite_(spr_skul, 0, drawX,drawY, -1, xScale,yScale, c_white,1, _ROT);// skull rotated
  ```
  ⇒ **only the skull rotates** about its centre; the aura stays upright.
  `spr_Skull_1a_WRB` is 16×16, origin `(8,8)` — centre-pivot rotation
  (`spr_Skull_1a_WRB.sprite.gmx:4-5,20-21`).
- `rotation` is advanced by `Bubble_cling_update_3a.gml`:
  ```
  if (hspd && rotation&$1)  rotation += byte_dir(hspd) * sign_(dg_cling[#0,0]&$8);
  if (vspd && !(rotation&$1)) rotation += byte_dir(vspd) * sign_(dg_cling[#0,0]&$1);
  ```
  gated by `ROTATION_TIMING=(1<<3)-1=7` conceptually (the `rotation_ctr` is set up
  in init:13-14 but the shipped `_3a` steps rotation every turn, not every 8
  frames — `rotation_ctr` is unused in `_3a`). `_4a` re-seats orientation on detach
  (`rotation &= $3`). The `Bubble_udp.gml:23-28` comment gives the spin sense:
  ```
  cling 1 RGT, move  1: CCW, move -1:  CW
  cling 2 LFT, move  1:  CW, move -1: CCW
  cling 4 BTM, move  1:  CW, move -1: CCW
  cling 8 TOP, move  1: CCW, move -1:  CW
  ```
  i.e. the skull keeps "up" pointing **away from the wall** as it rounds corners.

**Port delta:** the shipped `enemy_bubble.gd:_draw()` (lines 268-282) draws the
aura and skull as un-rotated textures at `(0,0)`. Cling needs the **skull texture
rotated by `rotation*90°` about the body centre `(8,8)`**, aura left upright.

---

## 5. Combat

Same as the base bubble — cling changes **nothing** about how it takes or deals
damage:
- **Takes** full sword damage and reacts to sword/proj/thunder/spell (cling is not
  dormant, so `init2:121-132`'s dormant zero-out of `react_*` does **not** run).
- **Deals** contact damage + drains **−2 MP every other frame** on body contact
  (`Bubble_update.gml:107-112`, executed for cling *before* the `ver&CLNG exit`).
- HP = `dl_HP[$1F] = 255` (the port already assigns `hp_idx = 31` for
  giant/dorm/cling in `enemy_bubble.gd:84-85`). Cling bubbles are as tanky as
  giants — kill them with the crawl, they are a nuisance/MP-drain, not a threat.
- Cling **skips** giant-split, STAB-reverse, and ricochet (`update:118-120`).

---

## 6. Spawn reality — the 14 quest-1 CLING rows

From `godot/data/spawns.json` (`tiles` → per-scene `spawns`), `obj=="BubbA"` and
`ver & $20`. Prior note said "MazIs_170/171 + PalcE"; **reality adds PalcG_047**
(2 rows). `_Direction` bits: `$1`=RGT, `$2`=LFT, `$4`=DOWN/BTM, `$8`=TOP.

| # | Scene | Room | ver | x (TL) | y (TL) | `dir` | extra | seed motion → seeks |
|---|-------|------|-----|-----|-----|-----|-------|---------------------|
| 1 | MazIs_170 | _MazIs_AA | **32** | 192 | 268 | 2 | `_Direction2` | drift LEFT → vertical wall, crawl up/down |
| 2 | MazIs_170 | _MazIs_AA | **32** | 304 | 268 | 1 | `_Direction1` | drift RIGHT → vertical wall |
| 3 | MazIs_171 | _MazIs_AB | 34 | 312 | 308 | 2 | `_Direction2` | drift LEFT → vertical wall (FAST) |
| 4 | MazIs_171 | _MazIs_AB | 34 | 440 | 308 | 2 | `_Direction2` | " |
| 5 | MazIs_171 | _MazIs_AB | 34 | 568 | 308 | 2 | `_Direction2` | " |
| 6 | MazIs_171 | _MazIs_AB | 34 | 696 | 308 | 2 | `_Direction2` | " |
| 7 | PalcE_014 | _PalcE_F | 34 | 856 | 112 | 4 | `_Direction4` | drift DOWN → floor, crawl left/right |
| 8 | PalcE_023 | _PalcE_1D | 34 | 128 | 128 | 4 | `_Direction4` | " |
| 9 | PalcE_023 | _PalcE_1D | 34 | 256 | 192 | 4 | `_Direction4` | " |
| 10 | PalcE_023 | _PalcE_1D | 34 | 512 | 192 | 4 | `_Direction4` | " |
| 11 | PalcE_023 | _PalcE_1D | 34 | 368 | 80 | 4 | `_Direction4` | " |
| 12 | PalcE_023 | _PalcE_1D | 34 | 624 | 80 | 4 | `_Direction4` | " |
| 13 | PalcG_047 | _PalcG_44 | 34 | 856 | 112 | 4 | `_Direction4` | drift DOWN → floor |
| 14 | PalcG_047 | _PalcG_44 | 34 | 944 | 64 | 2 | `_Direction2` | drift LEFT → vertical wall |

All 14 are `trigger=PRXM` (proximity-spawn). Note **rows 1/2 in MazIs_170 are the
only `ver 32` (slow, 1 px/f) cling bubbles in quest 1**; every other cling is `ver
34` (FAST, 2 px/f). PalcG rows also get the PalcG buff check (`init2:96-115`), but
that only fires for `ver ∈ {01,02,04,06,10,12,20,22}` — `$22 = 34` **is** in the
list, so **PalcG cling bubbles get `HP=dl_HP[$1F]` and `attack_level=$04`**
(already 255 HP; attack bumped to 4).

---

## 7. Worked trace

### 7.1 Deterministic init (geometry-independent) — pin these

Row #1, **MazIs_170 (192,268) ver 32 dir 2**:

| Step | GML | Result |
|------|-----|--------|
| spdBase | `init2:67-70`, no FAST | `$10 = 16` → 1 px/f |
| `_direction` | `init:22-54`, spawn `_Direction=2` | `clamp(bit1st(2),1,8) = 2` (LEFT) |
| snap | `init:57` `(192>>3)<<3, (268>>3)<<3` | `xl=192, yt=264` (y 268→264); centre `x=200, y=272` |
| hspd | `init:69` `byte(16*bit_dir(2&3=2))` = `byte(16*-1)` | `$F0 = 240` → **−1 px/f (left)** |
| vspd | `init:70` `byte(16*bit_dir(2&$C=0))` | `0` |
| cling side | `init:99-100`, no `_Data02` | `0` |
| rotation | `init:12` | `0` |

Row #7, **PalcE_014 (856,112) ver 34 dir 4**:

| Step | Result |
|------|--------|
| spdBase | FAST → `$20 = 32` → **2 px/f** |
| `_direction` | `clamp(bit1st(4),1,8) = 4` (DOWN/BTM) |
| snap | `xl=856, yt=112` (both already tile-aligned); centre `x=864, y=120` |
| hspd | `byte(32*bit_dir(4&3=0)) = 0` |
| vspd | `byte(32*bit_dir(4&$C=4)) = byte(32*+1) = $20` → **+2 px/f (down)** |
| cling side | `0` (no `_Data02`) |

These seven init values per spawn are **exact** and geometry-free — ideal probe
pins (§8.1).

### 7.2 Surface-crawl trace (symbolic — needs the room tilemap for exact frames)

The per-frame *positions* after attach depend on the actual `dg_solid` of the room,
which this doc does not have loaded. What is deterministic is the **transition
logic**. Example: a bubble clung to a **LEFT wall** (cling side `$2`) crawling
**DOWN** (`vspd=+spdBase`, `_MOVE_DIR=$4`), reaching a floor:

1. Free `updateY` moves centre `y += spdBase/16` (`update:87`).
2. `update_2a` refreshes probes; BOTTOM centre (col 7) now reads solid (floor hit).
3. `update_1a` Case A (`1a:29`): `_MOVE_DIR=$4`, `_IDX=2`. Perpendicular pair =
   RGT/LFT (`1a:31-33`). LFT still colliding ⇒ `_NEW_DIR = -sign_(LFT_coll) = -1`.
4. Snap flush up to the floor (`_OFF = -(btm_pt_y & $7)`), turn: `vspd=0`,
   `hspd = spdBase*_NEW_DIR = -spdBase` (**crawl LEFT along the floor**),
   `dg_cling[#0,0] = $4` (now clung to floor). `update_3a` spins the skull.
5. Continues left until either the floor ends (Case B: wrap down around the outside
   corner onto the wall face, `1a:163` `$4^$3`… note `^$C` path for a vertical
   move — here move is now horizontal so `^$3`), or it hits a wall (Case A inside
   corner → turn up/down).

To turn this into *positional* probe expectations, load the `MazIs_170` /
`_MazIs_AA` tile solids and hand-run `update_2a`/`update_1a` for ~8 frames. Flagged
as an open item (§9) rather than guessed.

---

## 8. Port integration sketch

The port grid model **matches GM 1:1** where it matters:
- `TileWorld` uses 8-px cells (`tile_world.gd:20` `px >> 3`), and
  `GameObj.collide_solid_grid(px,py)` returns the raw solid cell value
  (`game_obj.gd:608-611`) — identical to GM's `collide_solid_grid`. `& 1`
  (`TID_SOLID1`) is the solid test. **A cling port can call
  `collide_solid_grid` directly for every probe point** — no new TileWorld API
  needed for the basic crawl.
- Needed extras the port does **not** yet expose to the bubble:
  - **Chain-tile test** (GM `global.dg_chain[#cx,cy]`, `2a:47`). Port `TileWorld`
    has `break_tiles`/`liquid`/`spike` PackedInt32Arrays but I did not find a
    `chain` grid. If no cling spawn sits near a moving-platform chain, this can be
    deferred (record in DEFERRED.md); otherwise add a `chain_at(px,py)` query.
  - **Camera-bounds-as-wall test** (`2a:53-57`). The port must reproduce
    `cam_xl_min/cam_yt_min/cam_x_range/cam_y_range` (the room-clamped camera travel
    rect) so the bubble treats the visible edge as a wall. `enemy_bubble.gd`
    already computes a view rect (`_view_xl/_view_yt`, lines 258-265) for ricochet
    — reuse/extend that.

**Recommended shape:** a **CLING state inside `enemy_bubble.gd`**, not a subclass.
Rationale (matches `z2-architecture-contract` "facade-forward, one family = one
script"): cling shares init2 (`make`), draw, and combat with the base bubble; only
the *movement* branch differs, exactly as GM keeps it one object with a `ver` bit.
Concretely:
- Add `var is_cling` (already present, line 44), a `dg_cling`-equivalent (a small
  fixed struct: 8 probe points × {colliding,x,y} + `cling_side` + `rotation`), and
  a `_tick_cling(player)` that mirrors `updateX/Y → update_1a → contact/MP → exit`.
- Keep the 9-point cross as its own probe set — **do not** reuse `CSSensors`. The
  cs component is a 4-side/2-point-each model producing the `cs` bitmask
  (`cs_sensors.gd:16-22`); the cling crawl needs 4 corners **and** 4 edge centres
  with sub-tile `&$7` offsets and the corner-cross-reference lookup. That is a
  distinct probe topology; forcing it through `CSSensors` would be the kind of
  wrong-abstraction the failure-archaeology warns about.
- Centre vs top-left: GM cling math is in centre coords. In the port, work in
  `xl,yt` and add the `+8` centre offset locally (or keep a `cx=xl+8, cy=yt+8`),
  and translate the `&$7` sub-tile snaps carefully — the −5/+4 probe asymmetry
  (§1.6) must be preserved exactly or the flush-snap drifts.
- Draw: rotate only the skull texture by `rotation*90°` about `(8,8)`.

**Mismatch to watch:** the port `CSSensors._probe` returns `collide_solid_grid(a)
| collide_solid_grid(b)` (OR of two points), whereas the cling code needs each of
the 9 points *individually* (it inspects them separately for corner logic). Use
`collide_solid_grid` per point, not the cs facade.

---

## 9. Proposed probe pins (GML-derived)

All numbers below are geometry-independent (init math) unless marked
"needs tilemap".

**P1 — ver-32 slow cling init** (MazIs_170 row #1, spawn `192,268,_Direction2`):
after `_tick`/spawn, expect `spd_base==16`, `hspd==0xF0` (−1 px/f), `vspd==0`,
`xl==192`, `yt==264` (snapped), `rotation==0`, cling side `==0`.
Cites: `init2:67-70`, `init:57,69-70,99-100,12`.

**P2 — ver-34 FAST cling init** (PalcE_014 row #7, `856,112,_Direction4`):
`spd_base==32`, `hspd==0`, `vspd==0x20` (+2 px/f), `xl==856`, `yt==112`.
Cites: `init2:67-69`, `init:57,69-70`.

**P3 — cling combat parity**: a cling bubble in body contact drains exactly
2 MP every 2nd frame and deals contact damage, same as base bubble; it does **not**
split, STAB-reverse, or ricochet. Cites: `update:107-120`.

**P4 — PalcG cling buff**: a `ver 34` cling in `area_name==PalcG` gets
`attack_level==4` and `hp==dl_HP[$1F]` (255). Cites: `init2:96-115`.

**P5 — probe-point offsets** (unit-testable without a room): for centre `(x,y)`
the 8 probe points are exactly `TL(x-5,y-5) TR(x+4,y-5) BL(x-5,y+4) BR(x+4,y+4)
R(x+4,y) L(x-5,y) B(x,y+4) T(x,y-5)`. Cites: `update_2a:23-34` (worked in §1.6).

**P6 — crawl step & turn** *(needs `MazIs_170`/`_MazIs_AA` tilemap)*: after N free
frames the bubble attaches to its wall, thereafter moves at |1| px/f along the
surface and turns 90° at the first inside corner. Positions require hand-running
`update_2a`/`update_1a` against the room solids — derive once the tilemap is loaded.

---

## 10. Open questions / missing files (by exact name)

1. **Room tilemaps for the trace.** To pin P6 with real positions, load the
   `dg_solid` for scenes `MazIs_170` (`_MazIs_AA`) and `PalcE_023` (`_PalcE_1D`).
   These come from the room tile layers (port `godot/world/tile_world.gd` +
   the room `.tscn`/tile data); not hand-derivable from `spawns.json` alone.
2. **`global.dg_chain` source in the port.** GM cling treats chain tiles as walls
   (`Bubble_cling_update_2a.gml:47`). Port `TileWorld` (`tile_world.gd:9-12`) has
   `solid/break_tiles/liquid/spike` but **no `chain` array visible**. Confirm
   whether any of the 14 cling rooms contain moving-platform chains; if none,
   deferring `chain_at()` is safe (log in `DEFERRED.md`).
3. ~~**`rotation_ctr` / `ROTATION_TIMING`.**~~ **RESOLVED:** grep of
   `extracted/code/*.gml` shows `rotation_ctr` is *only* written (`init:14`),
   never read. Vestigial — the port ignores it and steps `rotation` every turn.
4. ~~**`STR_Data` value.**~~ **RESOLVED:** `STR_Data = "_Data"`
   (`ZALiA.project.gmx:16257`), so the cling-side override key is `..._Data02`.
   Confirmed absent on all 14 quest-1 rows ⇒ cling side always starts `0`.
5. ~~**`set_xlyt` vs `set_xy`.**~~ **RESOLVED:** `set_xlyt.gml:1-6` =
   `set_xy(id, xl + sprite_index_xoff, yt + sprite_index_yoff)`. For the 16×16
   centre-origin skull (`xoff=yoff=8`), `set_xlyt(192,264) → set_xy(200,272)` —
   exactly the trace in §7.1. The snap is TL→tile-origin, then converted to the
   centre `x,y` the cling math uses.
