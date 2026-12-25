# ZALiA (GM 1.4) — collision / hitbox / attack architecture

Reference distilled from the decompiled GML in `extracted/code/`. Everything here
was read from source, not guessed. Port-side counterparts are named at the end.
This is the **collision/combat volume (area 12)** of the engineering-doc set
indexed at [docs/gm/README.md](docs/gm/README.md).

## 1. Coordinate model

- **Instance (x, y)** = the origin point of the current sprite (`xl = x −
  sprite_xoffset`, `yt = y − sprite_yoffset` — `init_vars_go_1a`/`set_xy`).
  `ww/hh = sprite_width/height`; `xc/yc/xr/yb` derive from xl/yt.
- **Spawn-data (x, y) are the instance TOP-LEFT, not the centre.**
  `GameObject_create(_XL, _YT, …)` stashes `spawn_xl/spawn_yt = the args`,
  applies the placement sprite (`GameObject_create_3a` →
  `GO_sprite_init(dm_go_prop[name + "_Placement_spr"])`), then calls
  `set_xy(id, spawn_xl + sprite_xoff, spawn_yt + sprite_yoff)` — the origin
  **round-trips and cancels**, so `xl = data x, yt = data y` exactly, for every
  data spawn AND every spawner emit (their computed `_X/_Y` go through the same
  call). Port: `_place_spawn` = plain top-left `place_px`. Proof-by-terrain:
  DthMt octorok spawns (x ≡ 0 mod 16) land exactly in the floor notches.
  (An earlier centre-anchor reading — "placement sprites are centre-origined,
  so (x,y) is the centre" — held for the *visual* origin but not for spawn
  placement; it shifted every data spawn 8px left/up. SUPERSEDED.)
- **Bosses are the exception to watch**: `Horsehead_init2` defers a sprite swap
  (`GO_set_sprite` sets a pending `sprite`, applied later) and `Boss_init_2b`
  re-runs `set_xy` against **arena geometry** (x from `arena_x`, y re-anchored
  through whatever sprite_index is live). The port freezes Horsehead at his
  user-verified net (−8, −24 from data) pending the boss draw-model sweep.
  hh still comes from the sprite — Horsehead's base 306 is 16×48 → hh 48.
- **All hitboxes and sensors hang off (xl, yt)**: BodyHB, ShieldHB, SwordHB,
  CS points — every one is `xl + xoff, yt + yoff` (`update_body_hb`,
  `update_shield_hb`, `GOB_update_sword_hb_1a`, `update_cs_points_1`).
- Draw: sprites render at `(drawX, drawY)` = (x, y) minus their own origin;
  `xScale = facing_dir` mirrors about the origin. Art can overhang the
  placement box freely (Horsehead's 48-canvas layers are slotted: head pixels
  rows 0-15, torso 16-31, legs canvas 16-31 drawn at +8 → feet at yt+47).
- **Depth**: `dl_TILE_DEPTHS` = 16 tile-layer slots — 8 BACKGROUND at +128..
  +272 (behind sprites) and 8 FOREGROUND at −128..−272 (drawn OVER sprites —
  cave overhangs, arches; layer names `BG….`/`FG….` carry the slot). GOB
  default depth −26/−16, clouds +280 (behind everything). Port z ladder:
  torch 20 < BG tiles 0..~15 < poof 45 / beam 46 / projectile 47 / enemy 48 /
  bot+marker 49 / player 50 < FG tiles 60+ < debug overlay 100.

## 2. Solid world

- `global.dg_solid` — 8px cell grid; values are **solid_type**: 0 air,
  1 solid, 2 one-way (stand on top only). `collide_solid_grid(px, py)` returns
  the cell's type.
- Solid **instances** (pushables, doors, elevators…) carry `solid_type` too;
  `inst_collide_solid_type(me, px, py)` checks instances first, then the grid.
- `dg_RmTile_Break` — parallel grid of breakable-tile ids (low byte):
  **160/168 = sword-breakable**, **163/171 = stand-on crumble**. Blocks are
  **2×2 cells (16×16 px)** and all 4 cells carry the id.

## 3. CS sensor system (dg_CS_OFF)

Every object has 8 probe POINTS (2 per side) from its `cs_off` row, offsets
from (xl, yt). `update_cs_points_1` computes them; `GO_update_cs_1` sets bits:

- cs bit 1 = RIGHT blocked, 2 = LEFT blocked, 4 = BOTTOM (grounded),
  8 = TOP (ceiling), 16 = touching the PC body, 32 = sword-hit latch.
- Left/right are checked only on the side being moved toward (hspd sign).
- Bottom qualifies one-ways via sub-pixel row alignment (`csBtm_qual_oneway`).

Full table (evaluated from `init_cs_points_data`; layout top1 top2 | btm1 btm2 |
rgt1 rgt2 | lft1 lft2):

```
row  0 PC:        (4,0)(12,0)   (4,32)(12,32)   (15,6)(15,26)   (1,6)(1,26)
row  1 fairy:     (6,8)(10,8)   (6,26)(10,26)   (13,12)(6,24)   (3,12)(-6,24)
row  2 16x16:     (5,0)(11,0)   (5,16)(11,16)   (13,4)(13,12)   (3,4)(3,12)
row  3 squat16:   (5,7)(11,7)   (5,16)(11,16)   (13,12)x2       (3,12)x2
row  4 slim16:    (8,1)x2       (8,16)x2        (14,5)(14,11)   (2,5)(2,11)
row  5 16x32:     (8,10)x2      (8,32)x2        (14,7)(14,24)   (2,7)(2,24)
row  6 8x16:      (4,1)x2       (4,16)x2        (7,5)(7,11)     (1,5)(1,11)
row  8 fat16x32:  (1,-1)(15,-1) (1,32)(15,32)   (16,6)(16,25)   (-1,6)(-1,25)
row  9 15x15:     (3,0)(12,0)   (3,15)(12,15)   (15,3)(15,12)   (0,3)(0,12)
row 13 24x48:     (4,0)(19,0)   (4,47)(19,47)   (23,4)(23,43)   (0,4)(0,43)
row 15 40x32:     (7,0)(32,0)   (7,32)(32,32)   (39,7)(39,24)   (0,7)(0,24)
row 23/24 16x48:  (1,2)(14,2)   (1,48)(14,48)   (16,7)(16,40)   (-1,7)(-1,40)
row 26/27 32x48:  (8,0)(23,0)   (8,48)(23,48)   (31,12)(31,35)  (0,12)(0,35)
```
(Complete dump incl. rows 7-31 in the scratch eval; combat.json `objects[*].cs_off`
gives each object's row. Horsehead uses row 5 — its btm point y=32 is
irrelevant to him because bosses have no vertical physics; see §7.)

## 4. Movement

- Speeds are signed bytes in **4.4 fixed point**: value/16 px per frame
  (hspd 16 = 1 px/f; vspd 224 = −2 px/f). `& 255` wraps everywhere;
  `byte_negate`, `abs8b`, `sign_(x)` (0 → −1), `dir8b(b)` (true→1, false→2).
- `updateX`/`updateY` step with sub-pixel carry; gravity = `vspd += vspd_grav`
  per frame (grav also 4.4); global clamp `vspd_MAX = 112`.
- A second literal-pixel mover `updateY2` (Megmat family) treats vspd as whole
  px/f with a fractional gravity accumulator.
- Timers: `g.counter1` = global frame counter (all `& mask` cadences);
  `timer_b` = the slow timer, period 21 frames (`timer_b_DURATION1 = 20`) —
  **PC iframes tick in timer_b units** (4 units ≈ 84 frames).

## 5. PC sword

Two hitboxes + a tile-scan point, refreshed by `PC_update_sword_hb` each query:

- **SwordHB** (the blade, 15×4): per-stance xoff (stand ±(8+w/2), down −1−w/2,
  idle carry offsets), yoff 7 (stab) or 0 (thrusts). This is the box enemies
  test against their BodyHB. **ANCHORED AT LINK'S CENTRE** — `SwordHB_x =
  viewXL + view_xl_dist + xoff` where `view_xl_dist = x − viewXL` and x is the
  centre-origined instance position. Facing right the blade spans
  [xl+16, xl+31] (starts at his front edge); facing left [xl−14, xl+1] —
  symmetric. Anchoring at xl instead skews every stab 8px left (7px reach
  right vs 22 left — "hitboxes biased right"). GML gotcha in this function:
  `if (x_scale_prev)` is a FACING test because GML truth is `> 0.5`, so −1
  (facing left) is falsy — but the arithmetic still uses the numeric −1.
  The `qual_SwordHB_xoff_bug` OG exploit (+2 xoff facing right while
  `x_prev & 255 < 24`) ships ACTIVE (mod_fix defaults off).
- **SwordHB2** (the contact box, 15×7 + 3 when stabbing): only `attack_bits&3`
  (stand/crouch stab). A GROUNDED enemy (`cs&4 && !vspd`) with a GROUNDED PC
  (`!pc.ogr`) counts a SwordHB2 overlap as a hit even when the blade misses —
  the "close enough" forgiveness box.
- **SCS scan point** (`PC_update_2b`) — sword vs the WORLD (tiles/solid
  instances), separate from enemy hits:
  - stance points: STAND (xc+20·xscale, yt+3), CROUCH (…, yt+19),
    DOWN (xc+4, yt+36), UP (xc−2+4·hspd_dir, yt−4).
  - horizontal stabs probe **2 points**: the tip, then 8px closer to Link;
    the first point inside solid type 1 is the strike (no solid → no strike,
    no sound).
  - solid INSTANCE at the point → clank + pushback, done.
  - strike cell in `dg_RmTile_Break` ∈ {160,168} (and `f.items & 2`) →
    **align to the block top-left** (walk left/up through the contiguous
    run of {160,168}; if the cell is an odd offset from the run edge, step
    back 1) → `break_block(clm,row)` clears the **entire 2×2**, animates via
    `dg_tile_anim`, plays `_BlockBreak`. Thrust-breaks zero vspd (no pogo).
  - plain solid → `_StrikeSolid`. Horizontal stabs always end with
    `control1_timer = Pushback_DURATION(24)` + `hspd = 12·−xscale` recoil.
  - crumble ids {163,171} break the same aligned way from the PC's FEET
    sensors while standing (`PC_update_1c`, mod_CRUMBLE_TILES).

## 6. Enemy-side hit resolution (GOB_body_collide_pc_sword)

Runs on the enemy; the canonical order:

1. No PC swing / react_sword 0 / not NORMAL → clear latch, exit.
2. SwordHB2 qualification: enemy `cs&4 && !vspd`, PC `!ogr`, SwordHB2 live,
   BodyHB ∩ SwordHB2 → remember as a hit candidate.
3. BodyHB ∩ SwordHB (blade) → the main candidate. Neither → clear latch, exit.
4. **react_sword mask** (per object, combat.json): low byte & attack_bits =
   damage; `>>8` byte & bits = CLANK (solid body — `_StrikeSolid` + pogo for
   downstabs + pushback; the Master Sword item bit 32768 overrides clank to
   damage); `>>24` = collide-but-no-damage (trigger objects). No bits → pass
   through entirely.
5. STAB_UP whiffs when the PC's top is above the enemy's top (pc.yt < yt);
   a landed STAB_UP stalls the PC (`vspd = 0`).
6. **Latch cs&32**: one `damage_gob(pc_attack_damage)` per continuous overlap;
   STAB_DOWN also `PC_set_bounce()` (pogo).

Damage: `damage_gob(inst, dmg, flags)` → hp −= dmg (dg_enemy_damage scaling),
stun_timer = 48 (flash via palette strobe), `hspd_pushback = 12` away decaying
1/frame (`GOB_update_1(1)`), death → state EXPLODE/DROP pipeline.

## 7. Enemy attack hitboxes

- **Enemy SwordHB** (Geru/IrKn/Moblin/Grunt/Horsehead…): same xl/yt-relative
  fields; `GOB_update_sword_offsets` has per-family branches (ancestor 57
  plain, 60/71/30 fencers with the timer 3-12 xoff DOUBLING, 64 IrKn ±8 low,
  80/69 Grunt pose swing back/forward, 26 Horsehead −16 drawback/+16 swing at
  yoff 25). `GOB_sword_collision_1a` = hurt the PC on overlap (+ boss launch
  for ancestor 25: vspd doubled, hspd 24 away); `GOB_sword_collision_2a` =
  spear vs the PC's SHIELD first (clank + mutual pushback).
- **ShieldHB** (dg_ShieldHB rows, `[xoff_r, xoff_l(col by !facing), yoff, w, h]`):
  a clank zone checked BEFORE damage (`GOB_shield_collision_1a` also explodes
  arriving PC projectiles). idx 255 = mirror the BodyHB. Horsehead's row 8 =
  (0, 3, 16+1, 32+1) covers lower-head+torso+upper-legs → only his crown
  (BodyHB row 14 pokes to yt−10) takes damage = the jump-stab weak point.
- **PC shield**: `collide_pc_shield` vs Link's stance shield box (high 3×14 /
  low 3×9 at the front edge) — blocks enemy melee pokes and projectiles.

## 8. Bosses

- `Boss_update_1` start/lock/death gates; `Boss_update_2` = EF11 (timers/pal),
  pushback, cs, **updateX only — BOSSES HAVE NO GRAVITY/updateY**; they stand
  wherever the spawn placement put them (Horsehead: yt = spawn_y − 24, art
  feet land at yt+47 = floor−1).
- `Boss_update_3` stride-leg walk brain (counter low7 = leg ticks at 1 px/f
  halved by the every-other-frame decrement; bit7 = walk away; 3a arms legs /
  rolls melee at 1/8 within DISTANCE1; re-face every 32 frames when idle).
- `Boss_update_5` converts any non-NORMAL state to pending_death (127f flash).
- Arena: `Boss_init_2` computes arena_xl/xr from solid scans + spawns two
  ArenaGate walls (obj 221); `Boss_update_start` locks the view.

## 9. Spawn permissions (the area kill-memory)

Every data-spawn has `dm_spawn[dk + "_Spawn_Permission"]` (default 1):

- **Consumed → 0 when the instance spawns** (`update_go_spawn_1b`); a spawn
  slot only fires while permission == 1.
- **Restored → 1 only on despawning ALIVE**: streamed out of range
  (`GOB_despawn`) or still alive at room end (`GOB_rm_end_clean_up_1`).
  **Death does NOT restore it** — the enemy stays gone on room re-entry.
- `respawn_type` (`data_go_prop2` RSPa..RSPd → combat.json `respawn`) modifies:
  - **0**: once-ever gate — `!respawn_type && defeated_count → skip`; the
    permanent count lives in `f.dm_quests["_File_QuestN_Defeated_"...]`
    written by `GOB_update_data_defeated` (ancestor 24) on death. Items/boss
    explosions are 0.
  - **1 / 4**: death itself calls `GOB_despawn` → permission back to 1 →
    respawn freely (Bots, Wosu, Myu, Ache, Ra).
  - **2**: the classic "stays dead for the palace visit" class (Iron Knuckles,
    Stalfos, Moblins, Goriya, Geru, Tektite, most of the cast).
  - **3**: `g_Room_Start_1/1a/1c` force permission → 1 on every room start
    (unless −1 = permanently off) → fresh every room re-entry (Octoroks,
    Geldarm, Bubbles, Deelers, Horsehead/Helmethead).
- **The revive** (`g_Room_Start` _C1.._C4): entering a room whose `area_name`
  (scene-name prefix = the connected area: `_PalcA_`, `_DthMt_`, `_WestA_`…)
  differs from the previous room's (on the overworld: that of the land under
  Link), entering a town or palace from the overworld or the overworld from one,
  or a run start (file, CONTINUE) → `spawn_data_set_default()` resets every
  permission (and jars), and the overworld's changes are undone. A trip over the
  overworld alone, or a death, resets nothing.
- Spawner-emitted enemies have no `dk_spawn` → never tracked, always fresh.
- Encounter rooms force-reset their permissions on every entry with a matching
  encounter type, except after a death.

Port: `main._area_dead` dict keyed `room|spawn_i`, cleared by `_world_default`
(with the overworld reset `OWPlayer.ow_reset_session`): `_area_room_start`
decides for a side-scroll room, `_enter_ow_mode` for the overworld,
`_encounter_room_start` for encounter rooms, `_area_tick` serves the dev starts
(before 2026-12-24 every overworld entry cleared it: SUPERSEDED, C007);
`GameObj.spawn_idx` +
`respawn_type` (set_combat) + `die_start → main.record_kill`; PRXM sweep
routes killed 1/4 → back in the queue, only the view test decides ("distance re-arm" SUPERSEDED 2026-12-24), 3 → back on next populate, 0/2 → dead
for the area.

## 10. Projectiles (GOC)

32-slot pool (`avail_uidx_goc(32)`); `GOC1_create(x, y, facing, obj, ver,
src, palidx)`. `Projectile_collision_1a/2a` vs PC body/shield; `update_Rock2`
pins vspd = −2 every frame until `collided_shield`. `collide_pc_proj` supports
circle HBs (`BodyHB_r`).

## 11. Port mapping

| GM | Port |
|---|---|
| dg_solid / solid_type | `player.solid` PackedInt32Array (typed) |
| dg_RmTile_Break | `player.break_tiles` (`break_grid` meta) |
| CS points / GO_update_cs_1 | `GameObj.update_cs_base` + per-class `cs_top/btm/rgt/lft` |
| updateX/updateY 4.4 | `step_x_44` / `step_y_44` (+ `step_y2` literal) |
| PC_update_sword_hb | `player.sword_box()` / `sword_box2()` |
| PC_update_2b (SCS scan) | `player.sword_scan_point()` + `main._check_break_tiles` (2-pt scan, `_align_block`, `_smash_block`) |
| GOB_body_collide_pc_sword | `GameObj.resolve_sword_hit` (latch `_sword_latch`, SwordHB2 fallback, react_sword) |
| break_block | `main._smash_block` (2×2 + tile erase + poof) |
| damage_gob | `GameObj.damage_from_sword` + stun/pushback fields |
| dg_BODY_HB / dg_ShieldHB | `combat.json body_hb/shield_hb` via `body_box()` / `shield_rect()` |
| GOB_sword_collision_1a/2a | enemy blade rects / Grunt spear parry in `enemy_walker.gd`, mace in `boss_horsehead.gd` |
| Boss_update_2 (no gravity) | `boss_horsehead.gd` (no step_y since Hitbox VII) |
| timer_b iframes | `Player.IFRAMES_HIT = 84` |
| GOC pool | `Projectile.pool_free` + group "goc" + `main.spawn_enemy_shot` |

Known intentional deviations: react_sword clank masks partially applied (FIRE/
THUNDER missing — see DEFERRED.md); `f.items & 2` break gate not enforced;
per-instance anim counters instead of g.counter1.
