# PALACE OBJECTS PLAN — falling blocks, traps, statues, push puzzles, Kakusu

**Status: ALL PHASES A-G + THE TAIL SLICE SHIPPED 2026-07-05/06 (sessions
18-19) — suite 7/7 green, soaks clean, AWAITING user playtest. The tail slice
(2026-07-06) added: §2.1 data_spawn_2a extraction, §2.2 datakey targets,
Challenge_SwitchB ver 1+3, PushableRefresher, Kakusu005 — plus a MAJOR
side-recovery: the extractor now carries state across decompiler file splits,
restoring ~100 MazIs rooms (MazIs_064+) that were silently absent from
spawns.json. Remaining scraps in DEFERRED.md (Kakusu 001/009/011, Challenge
ver 2/4, PushA ver-3 exit travel, _Anim160 animated break, generic exit
open-flag extraction).**

Progress:
- **Phase A — GmRandom + falling blocks — DONE.** `core/gm_random.gd` (NES LFSR,
  byte-exact vs update_og_rand, probe-verified), `scripts/falling_block.gd`
  (head-clunk + 17f crumble + land→2×2 solid break-160 masonry pile-up),
  `scripts/falling_block_spawner.gd` (16f cadence, RandomOG/irandom columns,
  occlusion, Kakusu014 gate), `world/tile_world.gd` `write_tile` runtime tile-art
  API, `main.gd` GmRandom per-frame tick + dispatch. Answers the user's "no blocks
  clunk Link on the head".
- **Phase B — spike traps — DONE.** `scripts/spike_trap.gd` (slider A + roller B).
- **Phase C — stab statues — DONE.** `scripts/stab_statue.gd` (jar/ambush).
- **Phase D — tile-anim crumble — DONE.** `world/tile_world.gd` dg_tile_anim
  driver (163 ~49f, 171 regen). Fixes the round-4 "too fast" crumble. DEVIATION:
  the 3 sequences are a cited const table transcribed from `tile_data_init.gml`,
  NOT `extract_tile_anims.py` (§2.3 not built); the `_Anim160` sword-strike still
  uses the instant `smash_block` (animated-debris break deferred).
- **Phase E — push puzzles — CORE DONE.** `scripts/pushable.gd` (PushA:
  grid-write footprint = solid instance, bracelet 22f push → 16px slide + carry,
  fall + crush + reset, SaveGame.pushables persistence) + `scripts/pressure_plate.gd`
  (SwchB). 21+2 spawns, markers=0. DEFERRED within E: PushableRefresher (§2.2
  datakey extractor), Challenge_SwitchB (§2.1 data_spawn_2a extractor — the
  plate consumer, so PalcZ_004 plates press but no door opens yet), PushA ver-3
  exit-travel, the build_pal palette patch.
- **Phase F — Kakusu — CORE DONE (session 19).** `scripts/kakusu.gd`: base
  critter (ability bits, walk/hop cadences, jump2 stats) + permanent defeats
  (`SaveGame.kakusu`); shipped 002/003/004/006/008/010/012/014 — 014 completes
  the PalcF_028 falling-block handshake. DEFERRED: 001/005/009/011 + the
  projectile-drop bit.
- **Phase G — one-offs — DONE (session 19).** `scripts/crystal_barrier.gd`
  (BarrA ceremony + persistence), `scripts/barrier_wall.gd` (Barrier2 static),
  `scripts/backwall.gd` (PalcZ_011 lava wall + lethal catch), and the
  decorative-elevator snap in `elevator.gd` — ported literally including the
  PROVEN GM no-op bug in the up branch (find_row_solid fed a pixel-aligned x
  as a column; out of grid for both PalcZ_020 lifts → default). §1.8 stands
  corrected by that finding: "snap UP" never actually fires in GM.

**Original research status: RESEARCH COMPLETE 2026-07-05 (session 18 round 7).**

Scope = the DEFERRED.md "Palace objects" batch: Spawner_FallingBlock,
SpTrA/SpTrB spike traps, SpStA stab-statues, PushA/PushableRefresher/SwchB/
BarrA/Barrier2/Backwall01, the Kakusu trigger family, ElevatorB, the
decorative-elevator ground snap, and the bridge-crumble `dg_tile_anim`
subsystem (its data was FOUND this round — the blocker is gone).

All citations read 2026-07-05 from `extracted/code/`. Object ids resolved via
`extracted/meta/objects_order.txt`; script ids via `meta/scripts_index.json`;
sprite ids via `meta/sprites_order.txt`. Registry rows (sprites, script
bindings, HB/CS/HP/ATK/XP classes) from `gml_Script_GameObjectData_Create.gml`
(line refs below). Current port state: **every object here falls through to an
invisible `SpawnMarker`** (main.gd `_populate_spawns` else-branch).

Two research CLOSURES this round (no port work needed):

- **ElevatorB (obj 197) is unreachable content.** It is spawned nowhere in
  room data; its only creator is `TogglingPathDirectionB_init2:49` (obj 271),
  which itself has zero `data_spawn` rows. Behavior for the record: a thin
  Elevator wrapper (`ElevatorB_init1`: BODY_SPR 546, `moving_dir` var;
  everything else delegates) whose ride ignores input —
  `Elevator_update_1:10-13` swaps `_DIR_RQST = Input.vHeld` for `moving_dir`
  and zeroes `pc.hspd`. DEFERRED entry can be checked off as
  "investigated — dead content".
- **The `_Anim` sequence data lives in `gml_Script_tile_data_init.gml`**
  (lines 101-533). The bridge-crumble DEFERRED item is unblocked — Phase D
  below ports it.

---

## §1 GML ground truth

### 1.1 Spawner_FallingBlock (obj 130) + FallingBlock (obj 203)

Rooms (spawns.json): PalcB_007, PalcC_003, PalcE_007, PalcF_025 ×2,
PalcF_028 ×2 — 7 spawns, vers 1 and 2. Registry: spawner = `data_go_scr(359,
972, 973)` (GameObjectB_init, Spawner_FallingBlock_init2/update), RSPb, no
body. Block = obj 203 "FallingBlock", sprite 552 `spr_Block_01a`, scripts
(359, 964, 965, 966) = init2/update/udp, prop2 `PIe, HBa, CSa, HPMax, atk 1,
SWDe`.

**Spawner_FallingBlock_init2:**

- `is_active = 1` UNLESS the room's spawn-prio grid contains obj id 115
  (= Kakusu014) — `init2:2-11`. PalcF_028 has a Kakusu014, so both its
  spawners start OFF and are driven by the Kakusu switch (§1.7).
- `SPAWN_OBJ = 203; SPAWNED_MAX = 6`.
- ver 1: `CLMS = 10; GRID_XL = align16(xl) − 176 + (256 − 160)` =
  **align16(xl) − 80** (`init2:17-18`).
- ver 2: `CLMS` from a `_Clms<hex>` extras string (str_hex tail), clamp
  [1, rm_w/16 − 1]; `GRID_XL = clamp(xl>>4, 0, rm_w/16 − CLMS) << 4`; the
  spawner re-anchors to GRID_XL and stretches itself (sprite 527 scaled
  CLMS·16 × 16, PAD 2 tiles when CLMS > 4) so the on-camera check covers the
  strip (`init2:20-66`).

**Spawner_FallingBlock_update — cadence and placement:**

- Gates: `is_active && ocsH1(id) && !(g.counter1 & 15)` — one attempt every
  16 frames while any sensor column is on camera (`ocsH1` = `(ocs & 31) < 31`).
- Cap: ver 1 `max(4, 6 − instance_number(GameObjectB))` (busy rooms spawn
  fewer); ver 2 flat 5. Counts live blocks (`state != 0`) of obj 203.
- Spawn row: `_Y2 = viewYT() − 16` (one tile above the view top);
  `_Y1 = align16(viewYT() + 24)` is the occlusion probe row.
- X pick per attempt i (up to cap, ONE spawn per tick — `break` after
  create):
  - ver 1: `x = dl_RandomOG[1 + i] & 240 − 96`, skip if negative
    (`update:35-40`). **dl_RandomOG is the NES-Zelda-II RNG** — see §1.9.
  - ver 2: `x = irandom(CLMS − 1) << 4`; also a 6-in-16 skip roll per
    attempt (`irandom(15) < 6`, `update:28`).
- Occlusion: skip when solid at `(x>>3, _Y1>>3)`, or when solid two rows
  lower AND another block already overlaps rect `(x, _Y2, 16, 48)`
  (`update:51-58`).
- Spawn: `GameObject_create(x, _Y2 − 1, 203, 1)` with `is_from_spawner = 1;
  vspd = 16; counter = 0` — blocks always spawn as ver 1 at 1 px/f initial
  fall.

**FallingBlock:**

- init2: palette `PI_BGR1` (a BACKGROUND palette — blocks look like room
  masonry), `LAND_DEPTH = 128`, `vspd_grav = 2` (accel 2/16 px/f²),
  `_PalcG_` override ATTACK_LEVEL 3 (else atk 1 from prop2).
- update (`FallingBlock_update`):
  - Break state (`counter != 0`): sinks 1 px/f, `counter++`, despawns at
    counter 17; sprites via udp: 552 normal, 553 while counter<8, 554 after
    (`FallingBlock_udp`).
  - Falling: `updateY()` + `GO_update_cs()`; despawn below
    `cam_yb_max() + 24`. Sword contact first (`GOB_body_collide_pc_sword`,
    exit if blocked); then PC body (`GOB_body_collide_pc_body_1a` sets
    cs bit 16).
  - `cs & 48` (PC body or sword): if cs&16 → `enemy_collide_pc_body()`
    (**the clunk on the head**), play `_BlockBreak`, `counter = 1` (start
    the 17f break-fall).
  - **Landing (`cs & 4`)**: the block converts itself into FOUR 8×8 tiles
    (2×2) at depth 128 via `tile_change_1a(128, x, y, ts 7,
    tsrc "90"/"91"/"92"/"93", SOLID 1, unique 160 | depthIdx<<8, HIDDEN 1)`
    (`update:44-55`) — i.e. it becomes a **solid, strike-breakable (code
    160) block identical to authored break blocks**, plays `_BridgeCrumble`,
    despawns. Blocks PILE UP and can be re-broken by the player
    (`tile_change_1a:20-42` writes dg_solid + dg_RmTile_Break).

### 1.2 SpikeTrapA (SpTrA, obj 206) and SpikeTrapB (SpTrB, obj 207)

Rooms: SpTrA ×15 (PalcD_004, PalcF_034, PalcZ_009 ×2, WestA_074 + more),
SpTrB ×7 (EastA_127, PalcA_014). Registry: A = sprite 575
`spr_Spike_ball_2a`, scripts (359, 789-792), prop2 `PIc, HBaa, CSf, hp 0,
atk 3 (PalcF/PalcG: 6), SWDc, RSPd`. B = sprite 232 `spr_Myu_2a`, scripts
(359, 793-795), prop2 `PIc, HBx, CSg, hp 0, atk 3, SWDc`.

**SpikeTrapA — sliding spike ball (`SpikeTrapA_init2/update/udp/draw`):**

- Sprite 575 for all; a `_Skull` extras string swaps to sprite 585
  `spr_SpikeBall09` (init2:25-38; PalcZ_009 uses it). Palette PI_MOB_BLU.
- `Idle_DURATION1` default 64, `_Duration` extras override, min 1.
- `_DIRECTION` default 4, `_Direction` extras, clamp 1..12. Bits: 1 = +x,
  2 = −x, 4 = +y, 8 = −y. Both-bits forms aim at the PC:
  `(dir&3)==3 → 1 << (x > pc.x)`; `(dir&12)==12 → 4 << (y > pc.y)`
  (init2:68-78). PalcZ_009's `_Direction3` = horizontal, aimed at Link.
- `SPEED1` default 32 (2 px/f), `_Speed` extras, clamp 1..127. Sign =
  `sign_(dir & 5)` — **sign_(0) = −1**, so bits 2/8 give negative speed
  (init2:79-85). Axis: `dir & 3` → hspd else vspd.
- update: waits `Idle_timer`, then slides on its axis; on ANY cs wall bit
  (cs & 15): snap to the 8px grid per side (update:19-34), re-probe cs,
  `byte_negate` the speed, `Idle_timer = Idle_DURATION1`. So: slide
  wall-to-wall, pause 64f, return. `GOB_update_2()` (standard combat —
  SWDc = sword clanks, hp 0 = unkillable), `cs & 16 →
  enemy_collide_pc_body()`. Despawns 8px outside the camera box
  (`SpikeTrap_out_of_bounds`).
- udp: sprite SPR_A; `GOB_udp_1(8)` anim only while moving.

**SpikeTrapB — rolling ledge-walker:**

- Sprites 232/233 (`spr_Myu_2a/2b`), gravity `vspd_grav = 2`. Speed:
  `speed1` default 2, `_Speed` extras, clamp 1..4, `<<3` → 8..32 4.4 units
  (0.5–2 px/f); `_Direction` extras → hspd_dir sign (init2:6-18).
- update runs **two cs probes**: one at `cs_off_idx = CS_OFF_IDX + 1`
  (lookahead profile, result `_CSB`), one at the normal profile (`_CSA`)
  (update:3-8). Grounded → `solid_clip_correction(0)`, vspd 0. Turn when
  `_CSA & 3` (wall) **or ver 2: `!(_CSB & 3)`** (lookahead reports NO
  ground/wall ahead = ledge → turn instead of falling off, update:14).
  Snap to tile boundary ± `(csLft1_xoff + 1)`, `byte_negate(hspd)`.
- ver 1 = falls off ledges; ver 2 = ledge-aware patroller.
- `GOB_udp_1(16)` anim; touch damage via cs & 16; same out-of-bounds
  despawn.

### 1.3 SpawnByStab (SpStA, obj 134) — the stab statue

34 spawns across every palace (ver 1: PalcA/B/D/E/F/H; ver 2:
PalcC/D/E/F/G — 8 in PalcG). Registry: sprite 531 `spr_Placement_16x16`
(**invisible** — the statue is room tile art), scripts (359, 920, 921),
prop2 ver 01/02 `PIb, HBa, CSa, HPbf, RSPc, SWDa, SPLa`.

Effective mods (`init_mod_control_props`, last-wins straight-line
assignments): `mod_SpawnByStab_Block = 1`, `mod_SpawnByStab_DungeonEntrance
= 1`, `mod_destroy_go_on_death = 1`.

- init2: `IS_BREAK_BLOCK` = marker cell holds break code 160/168
  (`SpawnByStab_init2:6-8`).
- update behavior 0 (armed), only while fully on camera (`if (ocs) break`):
  - On a break block (mod_Block path): fires only when the sword POINT
    (`pc.SCS_x/SCS_y`) is inside the 16×16 cell AND `f.items & 2` (glove)
    AND SwordHB_collidable — i.e. exactly when the block is broken
    (update:14).
  - Not a break block: body-vs-sword, `cs & 32` (update:21-25).
  - Hit → `_StrikeEnemy`, behavior STBD.
- STBD (update:46-83):
  - ver 1: always spawn the jar.
  - ver 2 (mod_DungeonEntrance=1): `irandom(99) > 14` → jar (85%), else
    **ambush**: `GameObject_create(xl+3, yt, 71 /*IrKnA*/, 2)` — PalcG
    swaps to `(60 /*FokkA*/, 1)` — with `HP_IDX 13` (dl_HP[13] = 24),
    `counter 17`, inherited facing/hspd/cs, `stun_timer 8`, no respawn.
  - Jar = `GameObject_create(xl+3, yt, 190 /*ItmE0 = _JAR*/, 1)` with
    hp 0, `stun_timer 24`, inherited hspd (update:117-130).
- With `mod_destroy_go_on_death = 1` the AFTR/CFRM bookkeeping is skipped —
  one trigger per room load, marker stays inert afterwards.

### 1.4 Pushable (PushA, obj 213) + PushableRefresher (obj 214) + SwitchB (SwchB, obj 212) + Challenge_SwitchB (obj 264)

Rooms: PushA ×21 (EastA block puzzles ×13, WestA_097 ×3, MazIs_217,
TownA_117, PalcF_034, PalcZ_004/005 ver 3), PushableRefresher ×1
(PalcZ_005), SwchB ×2 (PalcZ_004). Challenge_SwitchB is spawned via
**`data_spawn_2a("_Challenge", ...)`** — a spawn form the extractor does
NOT yet capture (§2.1): ver 3 in PalcZ_004 (`rm_data_init_MazIs_A.gml:292` —
that file also holds PalcZ), ver 4 ×2 + ver 1 ×2 in MazIs
(`rm_data_init_MazIs_A_2.gml:809/951/1127/1223`).

**Pushable (`Pushable_init2/update`, `destroy_Pushable`):** registry sprite
533 (placement), real art `g.Pushable_SPR1 = 595` / `SPR2 = 597`
(`g_Create:1104-1105`; statue sprites — ver 3 uses SPR2), prop2 vers 01-03
`PIa, CSe, atk 2, RSPd, SWDc`.

- init2: palette PI_BGR4 or per-spawn `_pal_idx`; patches the room palette
  with `build_pal(16569540, 6579300, C_BLK1, C_BLK1)` at `palidx + 1`
  (init2:27-29). Spawn x snapped to 8px. **Position persists in
  `f.dm_quests`** (`<dk>_Rm/_XL/_YT`, init2:32-49) — reload restores where
  you left it. CS_OFF_IDX by height: hh 32→8, 40→24, 48→23. BodyHB = full
  body (statue sprites 594/595/598/599/601/602 get yoff +3, spr_Statue_5a
  +1). **`solid_type = 1; add_to_solid_inst_list(id)`** — a solid INSTANCE
  (Link stands on it; other objects collide with it). Gravity: vspd_grav 4,
  cap 112 (7 px/f). `PUSH_DUR = 22`, `MOVE_DIST1 = 16`, `HSPD1 = 8`
  (0.5 px/f).
- Push qualify (update:213-276): grounded block, `f.items & 128`
  (**BRACELET**, items.json ItmA9 `_BRACELET` bit 128 — NOT the glove), PC
  not crouching, holding toward the block, PC side sensors touching it, the
  opposite side clear (8px column scan at ±(ww_+1) per body row);
  `push_counter` +1/frame qualified, −1 otherwise (floor 0); at 22 →
  `moving_dir = Input.heldH`.
- Slide (update:136-210): 0.5 px/f until 16 px traveled; carries the PC
  when the PC touches the push side or STANDS on it (`set_xy(pc, x+diff)`,
  update:174-203); sound `_ElevatorMove`; stops early if blocked
  (column scan) → `moving_dir = 0`.
- Fall (update:87-134): unsupported + x aligned → `moving_dir = 4`;
  while falling **crushes enemies** (any Enemy overlapping the bottom
  half → `damage_gob(id, hp, 0)` = full-HP kill) and if it lands on the
  PC: `destroy_Pushable` + `_BlockBreak` + `enemy_collide_pc_body()`
  (atk 2). Landing on ANOTHER SOLID INSTANCE (`cs_btm_inst`) destroys the
  block (reset-to-spawn); landing on tiles = `solid_clip_correction` +
  `_BlockBreak` sound.
- ver 2: despawns if it ends below `cam_yb_max() + 24` (saved position
  kept). ver 3 (PalcZ): pushed through an OPEN standard exit with
  `(exitNum>>4) & 4` → **travels to the next room** (dm_quests `_Rm` =
  goToRoom, `_YT = −hh` → falls in from the ceiling,
  `_Spawn_Permission = 1`), update:62-84.
- `destroy_Pushable(id, reset)`: state_EXPLODE + `_EnemyDeath`; with reset,
  dm_quests reverts to the ORIGINAL spawn (`dm_spawn <dk>_Rm_Name/_x/_y`) —
  the block respawns at home on next room load.

**PushableRefresher (`PushableRefresher_*`):** sprite 631 base + orb 364
(rotating, PI_MOB_ORG) / countdown 620/621/622 / sparkle 592; palette
PI_BGR1 or `_pal_idx`; its footprint cells are written SOLID at init
(`tile_change_1a(0, ., ., −1, 0, 1)` per 8px cell, init2:25-35). Extras
carry the TARGET: a string `"PushA_SpawnDatakey" + <dk of the target
PushA>` — in the raw data `object_get_name(PushA) + "_SpawnDatakey" + _dk`
where `_dk` is the RETURN VALUE of the target's `data_spawn` call
(`rm_data_init_MazIs_A.gml:309-310`; `data_spawn.gml:485` returns
`_SPAWN_DATAKEY`). Update: sword strike (cs & 32) → destroy the live target
block (reset-to-spawn) or reset its saved position; `_StrikeEnemy`; 32f
countdown (sprites 3-2-1) → respawn the block at `XL 184,
YT = viewYT() − sprH(597)` (falls from the ceiling), `_Version` from data
(default 3) → 224f cooldown (sparkle) → idle.

**SwitchB — floor pressure plate (`Switch_init`, `SwitchB_init/update/udp`):**
sprites 641 up / 642 down (`spr_SwitchB_1a` + next); palette PI_BGR4 or
`_pal_idx`; plate body 12×3 at ground level; its two base cells are written
solid (init:35-36). Pressed when: its own cells hold a solid == 1 (a block
ON it), or `collide_solid_inst(x, y−1)` (a Pushable overlapping), or the PC
stands on it (`pc.cs & 4` + cp1 point in plate box); extras
`_Other_Objects_Can_Press` widens to any grounded GameObjectB
(update:12-26). Press/release both play `_Stab`. The plate itself has no
effect — consumers read `.pressed`.

**Challenge_SwitchB (obj 264) — the plate consumer (`Challenge_SwitchB_*`):**

- ver 3 (PalcZ_004): while ALL SwchB pressed → the room's **exit with
  `exitNum == 0` opens** (`open = complete`, doorway sprite swaps to
  `g.Doorway1_SPR`, else 717 closed; `_Open_LockedDoor` sound;
  update:110-127 of the CHANGING2 case). Releasing re-closes. State
  persisted per change in `f.dm_challenges`. pc_lock held during the 64f
  ceremony (DUR_DELAY1/2/3 = 64/32/16).
- ver 1 (MazIs): spawns a LockedDoor `(198, ver 3)` at its position when
  incomplete; all plates pressed once → permanent complete
  (f.dm_challenges), door's `counter = −1` (opens). Port has LockedDoor.
- ver 4 (MazIs): waterfall shut-off — scans the LIQUID_03 tile layer into
  waterfall column spans, deletes the layer, redraws dynamically; while
  complete the fall narrows 2px per 8f then retracts upward; falls
  extinguish burnables they cover. **DEFER** (§6).

### 1.5 Barrier (BarrA, obj 201) — Great Palace crystal barrier

1 spawn, PalcG_000 ver 1. Registry: sprite 560 `spr_Barrier_1a`, scripts
(359, 951, 952, 956, 957), prop2 `PIa, HBs, CSa, atk 6, RSPc`.
`mod_BARRIER_LOOK = 1` effective → the live look is **`Barrier_update_2`**
(six per-crystal pillars), not the classic single wall.

- init2 (mod 1 branch, init2:31-87): six 16px-wide barrier columns with
  16px padding (`BARRIER_COUNT = global.DungeonCrystals_COUNT = 6`,
  `g_Create:94`), height = rows to ground (`get_ground_y`); per-pillar
  state persisted in `f.dm_quests "<rm>_Barrier<i>_State"`; crystal gems
  drawn on top (sprites 549/550 `CrystalHolder` art), palette-cycled energy
  columns (PI_SEQ row 8, permut "WBRGYKMC", sprites 560/561 alternating
  rows, `Barrier_draw`).
- update_2: touching a live pillar = `iframes_timer = 0` +
  `enemy_collide_pc_body()` (constant re-damage, atk 6) + horizontal
  knockback toward facing; fairy/cucco form touching = instant death
  (update_2:27-42).
- Ceremony: PC within 48px of the pillar area and vertically inside it →
  `pc_lock`, then per placed crystal bit (`f.crystals & (1 << i)`) one
  pillar at a time: greeting chime (aud 59) 36f → `_RaiseBarrier` + rows−−
  every 4 frames until 0 → COMPLETE persisted (update_2:52-159,
  `Barrier_update_2a` picks the next pillar). All six down = the way in is
  open. (Rando crystal-count settings exist in the GML but are out of
  scope; vanilla requires all 6.)

### 1.6 Barrier2 (obj 202) + Backwall01 (obj 44)

- **Barrier2** ×1 EastA_104 ver 1 (`Barrier2_init1/init2/update/draw`):
  the Triforce wall — 7×3 grid of 16px blocks (sprite 555 `spr_Block_02a`,
  PI_BGR4) centered on spawn_x, all cells written solid at init
  (init2:41-52); Triforce symbol (sprite 551) floats above (PI_BGR2, flash
  permut). The removal ceremony is **quest-2 only** (`update:9-11
  `if (f.quest_num == 1) break;`). Port scope = static solid wall + art.
- **Backwall01** ×1 PalcZ_011 ver 1 (`Backwall_init2/update/draw`), extras
  `_Depth-145 _Min_Y68 _Direction08 _Speed08 _Delay80`: the Great-Palace
  **rising lava wall**. `_Delay` (str_hex 80 = 128f) then accelerates ±2/f
  (net +1/f — update:16-31 accel then :51-68 decay) toward `_Speed` cap
  (0x08 = 0.5 px/f) in `_Direction` 8 = upward (sign_(8&5) = −1), clamped
  to `[_Min_Y..spawn_y]`. PC caught 8px past the leading edge:
  full-max-heart damage + pc_lock + DAMAGE behavior + `_PC_Damage`, then
  pushed 1 px/f INTO the wall until fully past → `is_dead = 1`
  (update:70-138). Draw ver 1: view-wide animated surface row
  (ts_Natural_1a_WRB rows 0/64 at y, scrolling via counter0) + sprite 525
  stretched from y+16 to the view bottom in the palette's R color
  (draw:1-27).

### 1.7 Kakusu family (objs 98 base; 101-115 = Kakusu000-014)

12 quest-1 spawns, one each: 001 DthMt_015, 002 DthMt_038, 003 PalcC_020,
004 WestA_042, 005 PalcA_222, 006 WestA_073, 008 EastA_072, 009 TownA_111,
010 MazIs_006, 011 EastA_087, 012 EastA_088, 014 PalcF_028. (007/013
unspawned in quest 1.) Registry rows: `GameObjectData_Create:890-957` —
shared stats `_PI1=PIa, _HB1=HBa, _CS1=CSa, _HP1=6, _HP3=20, _ATK1=2,
_ATK2=4, _XP1=XPc2, _XP2=_XP1+4`; per-variant HP/ATK/XP in the rows
(003 = HPbf, 004 = hp 1, 013/014 = hp 16).

**Base behavior (`Kakusu_init/init2/update/udp/draw`,
`Kakusu_update_defeated`):** a hidden bouncy critter with modular draw
(body sprites 108/109/110 type 1 or 124/125/126 type 2; eyes 116/117
type 1 or 11/12/13 type 2 with pupil; mouth colored from the room palette
"B" slot — `Kakusu_udp`). Abilities bitfield: 2 = walks (idle/walk cycle,
timers `192|rand&63` / `64|rand&63`, walk speeds 32/64 4.4), 4 = speed
phase via `RPB = irandom(15)<<4` vs counter1 window, 8 = hops at the PC
(`jump_chance` 128/64 mask roll, hspd_jump 32/48, vspd_jump 158/144),
32 = drops a projectile at jump apex (obj 239 ver 1, or 238 for 011;
`Kakusu_update:99-108`). Touch damage via cs & 16. **Defeat is permanent
per save**: `f.dm_kakusu[dk_spawn] = 1` + `_Defeated_Count`++ +
per-count sprite type recorded (`Kakusu_update_defeated`);
`get_kakusu_count()` feeds `Cutscene_MoaiOpenMouth_1_init_2` (Maze Island
Moai) and `g_Room_Start`.

**Variant gimmicks (each `Kakusu<N>_init2` + own update where noted):**

| Variant | Room | Gimmick |
|---|---|---|
| 001 | DthMt_015 | Disappearing-platform challenge (builds 5 platforms from solid-grid scan + 2×2 tsrc tables, surfaces, PLATFORM_DEPTH 144/TS 15). COMPLEX — own phase/defer. |
| 002 | DthMt_038 | Body type 2, idle sitter — base update. |
| 003 | PalcC_020 | Max HP; dies ONLY to a downstab falling ≥ `drop_dist` 128 px (`_Distance` extras; `Kakusu_update:156-165`). |
| 004 | WestA_042 | hp 1 sitter. |
| 005 | PalcA_222 | **Light-all-torches trigger**: when every Torch `is_lit` → kills burn anims (dg_tile_anim codes 163/171), CLEARS the room's break-tile layer, lays a NEW solid-2 floor row of code-160 tiles from GROUND_CLM to the wall (`tile_change_1a(128, x, y, 7, 160, 2)`), `_BlockBreak`, then reveals itself (jump out) — `Kakusu005_update`. Fires projectile 239 when active. |
| 006 | WestA_073 | Hidden until STABBED (body-sword cs & 32 → reveal hop, `_StrikeEnemy` + `_Secret`) — `Kakusu006_update`. |
| 008 | EastA_072 | High-jumper + projectile 239 — base update. |
| 009 | TownA_111 | Teleports along a `_Locations` waypoint list (4-hex-chars per point, `(rc&255)<<3, (rc>>8)<<3`) each time it's struck (stun ends → next point); heals to full on sword/spell; dies only to a falling BlckB (`Kakusu_update:2-32,53-75`). |
| 010 | MazIs_006 | Walker/hopper — base update. |
| 011 | EastA_087 | Waits in SUB_STATE_SEQU for an EXTERNAL advance (spell-sequence challenge? open question §5), then reveals. Projectile 238. |
| 012 | EastA_088 | Sitter, THNa (thunder-sensitive) — base update. |
| 014 | PalcF_028 | **Falling-block switch**: strike (cs & 32) → `sub_state SWITCH1` for **512 frames**, then 16f rearm. `Kakusu014_update:1-4` drives `Spawner_FallingBlock.is_active = (sub_state == SWITCH1)` every tick. Killed by a falling BlckB landing on it. |

### 1.8 Elevator decorative snap + ElevatorB

- **Decorative lifts** = `_ExitData` present but 0 (`Elevator_init2:15-30`):
  if `pc.y < y` (entering from above) snap UP —
  `yt = find_row_solid(1, alignedX, y>>3, −1, −1, yt>>3) << 3`; else snap
  DOWN — `yt = get_ground_y(x, yb, 1, yt) − hh` (sit on the ground).
  Exactly 2 such lifts exist, both in **PalcZ_020** (spawns.json
  `exit_data == ""`).
- **ElevatorB**: dead content — see the closure note at the top.

### 1.9 dl_RandomOG — the NES Zelda II RNG (new core primitive)

`g_Create:238-246`: 35-byte list, `RandomOG_START_VAL = 165`, all zero
until the PC first gains state, then byte 0 = 165
(`update_og_rand:1-8`). Every frame (`g_Step` → `update_og_rand:10-18`):

```
carry = ((b[0] ^ b[1]) & 2) << 6
for i in 0..34: new_carry = (b[i] & 1) << 7; b[i] = (b[i] >> 1) | carry; carry = new_carry
```

— the classic NES LFSR byte cascade. Consumers read `b[1 + update_idx]`
(`rand.gml`). This batch needs it for Spawner_FallingBlock ver 1 X picks
and SpawnByStab ver 2's `rand() < 128` roll; Aruroda/BossBot/EXPLODE/OW
encounters already use it in GM (port uses randi() there — no change this
batch, but the primitive lands where they can migrate later).

### 1.10 dg_tile_anim — the tile-animation subsystem (bridge crumble)

Data source **`tile_data_init.gml`** (the formerly missing piece):

- `_Anim163` (crumble bridge, one-shot; lines 101-249): 2×2 block, ts 7,
  cues `1, 2, 8, 24, 33, 40, 49` with art 494A/595A intact → (cue 8)
  4B4B5B5B cracking → (cue 24) 4F4F5F5F debris → (cue 40) empty. **~49
  frames total** — the port's current 18f vanish is why the user called it
  "too fast, wrong animation".
- `_Anim171` (regenerating crumble, lines 252-416): same shape, last cue
  +64 (104 total), `val` col 8 = 1 → the driver REVERSES at the end
  (`update_tile_anims:28-60`) and the bridge regrows.
  `_CRUMBLE_FLOOR_REGEN_VER = 2` selects art variant.
- `_Anim160` (strike-break block, lines 418-533): cues `1, 2, 10, 18, 19`;
  frame 2 (cue 2) = cracked art "94959697" with **solid 0, unique 0** —
  breakage is instantly passable, then debris "4F4F5F5F" at cue 10, empty
  at cue 18.
- Frame payload per cell: `_Depth (−1 = slot depth), _rc_offset
  (0/1/256/257), _Tileset_, _TSRC (low nibble = col, high = row, ×8px),
  _Solid, _unique, HIDDEN` — applied by `tile_anim_change_frame` via
  `tile_change_1a`.

Allocation:

- **Crumble (163/171)**: `PC_update_1c:64-131` (gated
  `mod_CRUMBLE_TILES == 1`, effective) — PC bottom sensors on a 163/171
  break cell → find a free slot with a matching code, snap to the 2×2
  block ORIGIN by parity-scanning the contiguous run left/up, seed
  `counter 1, frame 1, packed clm|row<<8, depth` (+ `val 1` for 171),
  clear the 4 break cells, play `_BridgeCrumble` per cell.
- **Strike-break (160/168)**: `break_block.gml:7-29` — clears solids +
  break cells immediately, seeds the anim slot, `_BlockBreak`.
- Driver `update_tile_anims:1-86`: counter ±1/frame; frame advances when
  counter hits the next cue in the `_Sequence` hex string; each advance
  applies the frame via `tile_anim_change_frame`; at the end: loop-flag
  254 or val 1 → restart/reverse, else slot frees (counter 0).
- Slot pool: per-scene; slots carry their anim code in col 0 and are
  re-initialized on scene enter (`scene_enter_add_tiles:919-935`). Pool
  GROWTH happens where break tiles are added — derive the exact sizing in
  implementation from the same script (mechanically, not hand-read).

---

## §2 Extractor work (scripts/)

1. **`data_spawn_2a` support in extract_spawns.py** — same field layout
   (obj/ver/x/y/pal_idx/extras), trigger tag from arg 0 (`"_Challenge"`,
   `"_Platform"`). Emit as normal spawn rows with `trigger: "CHALLENGE"`.
   ~10 rows game-wide (Challenge_SwitchB ×5, 261/262 ×3, 278/279 ×2).
2. **`data_spawn` return-value datakeys** — `_dk = data_spawn(...)` then
   `"..._SpawnDatakey" + _dk` in a later spawn's extras
   (PushableRefresher). Extractor: track locals assigned from data_spawn
   calls; resolve the concatenation to a named field
   `target: {"obj": "PushA", "scene": <scene>, "index": <row idx>}` on the
   refresher row. (One instance today; Challenge_Secret01 uses the same
   `"_NPC_Spawn_Datakey" + _dk` shape.)
3. **`extract_tile_anims.py` (NEW)** — mini-interpret
   `tile_data_init.gml` (playbook rule: never hand-read grid/sequence
   builders) → `godot/data/tile_anims.json`:
   `{ "160": {"loop": 255, "cues": [1,2,10,18,19], "frames": [{cells:
   [{rc, ts, tsrc, solid, unique, hidden, depth}] }]}, "163": ..., "171":
   ... }`. Also capture `_CRUMBLE_FLOOR_REGEN_VER`.
4. No ladder changes needed: `_Skull`, `_Clms`, `_Delay`, `_Min_X/_Max_Y`,
   `_Other_Objects_Can_Press`, `_Locations` already survive as raw extras
   strings (objects scan them GM-style); `_Speed/_Duration/_Direction/
   _Distance` are already parsed named fields.

## §3 Port implementation

New core primitive first, then object phases ordered by user impact.

**Phase A — GmRandom + falling blocks (the headline)**

- `core/gm_random.gd` (static, probe-friendly): 35-byte `PackedByteArray`,
  `seed_now()` (b[0]=165 on first PC state — Main calls it where the GM
  spine does), `tick()` per frame from Main's fixed tick, `byte(i)`.
  This is the §III.1 target-tree `gm_random.gd` gaining its first consumer.
- `scripts/falling_block.gd` (`class_name FallingBlock extends GameObj`):
  fall/gravity via 4.4 steppers, sword-first ordering, cs&16 → PC damage +
  break state (17f, sprites 552/553/554), landing → TileWorld 2×2 solid +
  break-code-160 write + art tiles + `_BridgeCrumble`. Needs TileWorld
  runtime tile-art writes (shared with Phase D — build the tile-write API
  here, the animation driver there).
- `spawner.gd` new kind `falling_block` (or a small dedicated class —
  prefer dedicated: the ver-2 strip/re-anchor logic doesn't fit the
  Spawner shape): 16f cadence, caps, RandomOG/irandom X picks, occlusion
  probes, Kakusu014 `is_active` handshake.
- Kakusu014 arrives in Phase F, so until then PalcF_028's spawners stay
  correctly OFF (is_active gate reads "room has Kakusu014 spawn").

**Phase B — spike traps**

- `scripts/spike_trap.gd`, two kinds. A: axis slider w/ idle pauses,
  aim-at-PC direction forms, `_Skull` sprite, grid snap + byte_negate
  reflection. B: gravity roller w/ the double-cs ledge lookahead (CSSensors
  already supports per-profile probes; expose a "probe at profile idx"
  call). Both: SWDc clank, hp 0, atk from data (+PalcF/G override), camera
  ±8 despawn. Assets: spr_Spike_ball_2a, spr_SpikeBall09, spr_Myu_2a/2b.

**Phase C — stab statues (SpStA)**

- `scripts/stab_statue.gd`: invisible 16×16; break-block detection against
  TileWorld break codes; sword-point (SCS) + glove gate on break blocks,
  sword-box overlap otherwise; ver 2 85/15 jar/ambush roll (RandomOG-
  compatible: mod path uses irandom(99)); jar = existing drop/item pipeline
  (`_JAR`), ambush = existing IrKnA/FokkA families with the stat overrides
  (HP 24, stun 8, counter 17, no-respawn). One trigger per room load.

**Phase D — tile-anim subsystem (fixes bridge crumble, user round-4 defect)**

- TileWorld: `tile_anims.json` loader + slot array + per-frame driver
  (counter/cue/frame walk, reverse for 171) + `apply_frame` (art cell
  writes + solid + break-code updates). Player crumble hook: bottom-sensor
  cell in {163,171} → allocate with the 2×2 origin parity snap; replace
  the current 18f-vanish crumble path. Break path: `break_block` seeds the
  160 anim (keeps today's instant passability — GM-identical — and adds
  the 19f visual). Kakusu005's layer-clear + floor-lay rides this API.
- Art: the 8×8 tsrc cells come from tileset 7 (dungeon) — the port already
  renders room tiles from the same tileset images; reuse that atlas
  lookup.

**Phase E — push puzzles (Pushable ecosystem)**

- TileWorld instance-solid registry (`add_solid_inst(obj)`,
  `collide_solid_inst(px, py)`), consulted by CSSensors' point probe and
  by Player ground checks. This is the one shared-infrastructure change;
  keep it a thin list of AABBs owned by GameObjs (GM
  add_to_solid_inst_list model).
- `scripts/pushable.gd`: solid instance, bracelet-gated 22f push charge,
  16px slides carrying the PC, fall + crush + landing rules,
  dm_quests-equivalent persistence (SaveGame side dict keyed by
  scene+spawn index), ver 2 despawn + ver 3 exit travel
  (`_Spawn_Permission` handshake in Main's populate).
- `scripts/pressure_plate.gd` (SwchB): pressed detection (solid cell /
  solid inst above / PC stand / extras-widened), up/down sprites, `_Stab`
  edges, solid base cells.
- `scripts/pushable_refresher.gd`: solid pillar, strike → destroy/reset
  target (extractor `target` ref) → countdown draw → ceiling respawn →
  cooldown; aux sprites 364/620/621/622/592.
- `scripts/challenge_switch.gd` (Challenge_SwitchB ver 1 + 3): all-pressed
  edge → exit-0 open/close w/ doorway sprite + `_Open_LockedDoor` (ver 3);
  LockedDoor spawn + permanent complete (ver 1); pc_lock ceremony timings
  64/32/16; `f.dm_challenges` persistence. Ver 4 waterfall = DEFERRED.

**Phase F — Kakusu family**

- `scripts/kakusu.gd`: base critter (abilities bits, hop/walk timers,
  modular 4-layer draw, projectile drop at apex, permanent-defeat registry
  `SaveGame.kakusu` + `get_kakusu_count` equivalent) + variant configs.
  Ship: 002/004/010/012 (base sitters/walkers), 003 (downstab-only),
  005 (torch trigger — needs Phase D), 006 (stab reveal), 008 (jumper),
  014 (falling-block switch — completes Phase A's PalcF_028). DEFER: 001
  (platform challenge subsystem), 009 (waypoint rider), 011 (unknown
  external advance — §5).

**Phase G — one-offs**

- Barrier (BarrA) pillar look: solid? No — pillars damage rather than
  block (`HBs` body); ceremony + persistence + draw (palette cycle via
  existing Palette PI_SEQ data; crystal sprites 549/550; caps
  `g.Block2_SPR1`). Gate: crystals count == 6 (`f.crystals` bitCount).
- Barrier2: static 7×3 solid wall + block art + Triforce symbol.
- Backwall01: rising lava wall w/ extras-driven delay/speed/bounds, catch →
  max-damage + sink + death; draw = animated surface row + stretched fill
  (sprite 525).
- Decorative elevator snap (`exit_data == ""`): the two PalcZ_020 lifts;
  ceiling/ground snap per PC approach side (port has find_row_solid +
  get_ground_y equivalents from the LockedDoor/gate work).

## §4 Verification

- Probes: extend `probe_palace.gd` (falling-block spawn cadence/x-picks w/
  seeded GmRandom, landing→tile writes, crumble anim cue walk 163: art at
  8/24/40, solid drop frame; pushable push-charge 22f + 16px slide + carry;
  plate pressed states; SpTrA reflect + 64f pause; SpStA jar/ambush picks
  w/ forced rolls) and `probe_enemy_ai.gd` (Kakusu base hop/walk cadence,
  014 switch window 512f, Gm RandomOG LFSR: assert the first N bytes after
  seeding equal hand-computed values — GML-derived, e.g. b[0]=165 →
  after 1 tick b[0]=82|carry…, compute in the probe from the algorithm,
  cite update_og_rand).
- Soaks: PalcB_007 / PalcC_003 / PalcE_007 (falling blocks), PalcF_028
  (Kakusu014 handshake), PalcD_004 + PalcZ_009 (SpTrA incl. skull),
  EastA_127 + PalcA_014 (SpTrB), PalcA_000/PalcB_000 (statues),
  EastA_135/138 + PalcZ_004/005 (push puzzles + plates + refresher),
  PalcG_000 (barrier), PalcZ_011 (lava wall), PalcZ_020 (decorative
  lifts), PalcA_222 (Kakusu005 torches), bridge rooms from the round-4
  defect report (crumble timing).
- User eyeball list per phase (blocks clunking Link, pile-up stacks,
  spike-ball feel, statue ambush rate, push feel + carry, crumble timing
  vs GM ~49f, barrier ceremony, lava wall pacing).

## §5 Open questions

1. **Kakusu011's external advance** (EastA_087): its SEQU state waits for
   something else to set `sub_state`. Candidate: the spell-sequence
   challenge (obj 277 Challenge_SpellSequenceA — unspawned in room data) or
   a `with` from another room object. Needs a targeted grep before Phase F
   ships 011; shipping it stuck-hidden is GM-identical if nothing advances
   it in quest 1.
2. **dg_tile_anim pool sizing** — derive from `scene_enter_add_tiles`'s
   slot-growth site during Phase D (mechanical read).
3. **`_Anim163/171` per-frame solid flags** — extract_tile_anims.py will
   capture them mechanically; the plan's cue timeline is verified, the
   solid-drop frame for 163 must come from the extractor output, not this
   doc.
4. **PushA palette patch** (`build_pal(16569540, 6579300, ...)`) — port's
   palette pipeline can already patch per-palidx colors (dark rooms work);
   verify the target slot (palidx+1) maps cleanly.

## §6 Non-goals (this batch)

- **ElevatorB / TogglingPathDirectionA+B** — unreachable content (closure
  above).
- **SwitchA (obj 211)** — stab-plunger switch, zero quest-1 spawns.
- **SpikeTrapC/D (objs 208/209)** — zero spawns.
- **Challenge_SwitchB ver 4** (waterfall), **Challenge 261/262/278/279**
  (BlockConfiguration / IntermittentPlatformSequence / PushableMatching1 /
  Secret01) — data captured by §2.1; port later.
- **Kakusu001/009/011** implementations (deferred inside Phase F).
- **Kakusu007/013** — quest-2/unspawned.
- **Barrier2 quest-2 ceremony**, rando crystal-count settings — out of
  scope registry.
- **Migrating existing randi() sites to GmRandom** — only the new
  consumers use it this batch.
