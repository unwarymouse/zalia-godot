# Ganon 3-form endgame chain — Research (unported mechanics)

**Size estimate: XL — the largest remaining content item.**
Per-phase estimates (coding waves, excluding art extraction):

| Phase | Content | Size |
|---|---|---|
| 1 | Form-chain skeleton + vitals + rooms/flags plumbing | M |
| 2 | Ganon1 (Moai) — summon ritual + jump/charge battle + breakable floor | L |
| 3 | Ganon2 — advancing wall-eater + teleporting crystal + crush damage + slime hand-off | L |
| 4 | Ganon3 — slime + orbiting skull, 4 attacks, rounds model, fire grid, ProjRain, spell hooks | XL |
| 5 | Presentation + death ceremonies + `_GameClear` fanfare + GameEnd handoff | M |

All citations are against the current extraction (re-verified 2026-07-10).
GM file names keep their `gml_Script_` prefix; grep them under `extracted/code/`.

---

## 0. Scope-defining findings (read first)

1. **The chain is FOUR authored spawns across four scenes of Palace H
   ("_Dragmire_Tower", Dungeon 8)** — not one room with three phases:
   - `_PalcH_1C` (tile `PalcH_064`, 512×512 px): **Ganon1** (the Moai statue).
   - `_PalcH_20` (tile `PalcH_032`, 1024×512): **Ganon2** (giant wall-body).
   - `_PalcH_21` (tile `PalcH_033`, 768×512): **Ganon3 "_Phase02"** — a
     non-combat *chase cameo*: the fleeing slime hops across and exits right.
   - `_PalcH_22` (tile `PalcH_255`, 512×512): **Ganon3 "_Phase00"** — the real
     final battle, then the game ends.
   (`gml_Script_rm_data_init_Palc_H.gml:211-291`; room dims from
   `godot/data/rm_tile_data/PalcH/*.json`.)

2. **How the forms chain** (no shared instance — quest flags + level geometry):
   - Ganon1 is *never killed by damage*. His own high-velocity ground-pounds
     destroy a 3-layer breakable floor; breaking the last layer sets the
     Defeated flag and drops both combatants through a full-width pit exit
     into `_PalcH_20` (`Ganon1_update_battle.gml:292-372`;
     pit exit `rm_data_init_Palc_H.gml:224-225` → `"20"+EXU0_`).
   - Ganon2 dies when his teleporting **crystal** is sword-hit 9 times; his
     body explodes and **Form3 (the slime, with the crystal riding on top)
     falls out and hops away off-screen right**
     (`Ganon2_update_battle.gml:183-219`, `Ganon2_update.gml:222-334`). The
     player follows through the right exit into `_PalcH_21`.
   - In `_PalcH_21` the *same slime* (Ganon3 spawn `_Phase02`) is seen hopping
     right across the room; when it leaves (`xl > rm_w`) it sets quest flag
     `Ganon3_Phase02 = 1` and despawns (`Ganon3_update.gml:38-52`). The
     `_Phase02` spawn only exists between Ganon2's death and reaching
     `_PalcH_22` — `Ganon3_init2.gml:115-124` despawns it once the flag is
     set, and `Ganon2_init2.gml:55` *resets* the flag when a Ganon2 fight
     starts.
   - `_PalcH_22` hosts the real Ganon3 battle (`_Phase00` → `sub_state_INTRO1`,
     which sets the flag: `Ganon3_init2.gml:68-70`). On victory:
     `_GameClear` fanfare, then the boss script *forces the player through the
     room's mid door* (`g.exit_leave`) and sets `g.game_end_state = 1`
     (`Ganon3_update.gml:279-347`) — the door's destination is the GameEnd
     room in West Hyrule (§8).

3. **Entry gate (the summon ritual)**: Ganon1 stays dormant until the player,
   holding the **BOTTLE** item (`f.items & 2097152`,
   `g_Create.gml:1737` `_BOTTLE`) with quest `"_Bottle01_State"` set (filled
   after the ShadowBoss fight — `Cutscene_ShadowBoss_2_update.gml:369`),
   **casts SUMMON** (last entry of `g.dl_spell_history == 256`;
   spell-bit registry `g_Create.gml:1875-1885`) in front of the Moai
   (`Ganon1_update.gml:18`).

4. **Vitals corrections — the port's current numbers are partly wrong:**
   - `combat.json` says Ganon1/Ganon2 `hp_idx 6`; the GM rows actually pass
     `_HP1 = 31` (`GameObjectData_Create.gml:867-876`) → `dl_HP[31] = 255`
     (`init_data_hp.gml:32`). *Both* are irrelevant at runtime: each form
     overrides in init — Ganon1 `HP_IDX = 13` → 24 (`Ganon1_init1.gml:5-7`),
     Ganon2 `HP = 9` hard-coded (`Ganon2_init1.gml:54-55`), Ganon3
     `dl_HP_DEFAULT[13]` = 24 (`Ganon3_init2.gml:72-73`).
   - Ganon2's XP row is **32 → `dl_XP[32] = 1000`**, not 900
     (`GameObjectData_Create.gml:876` + `init_data_xp.gml` line 33 of the adds;
     the "900" in BOSS_CHAIN_PLAN §weak-4 and `boss_ganon.gd:118` is an
     off-by-one, dl_XP[31] = 900). Nuance: since Ganon2's death is fully
     scripted (never `damage_gob`-killed, exits via `state = 0`), GM likely
     never *pays* that XP; decide at port time whether to keep the 1000 award.
   - `spawns.json` Ganon1 row has `x: -768` — a broken extractor evaluation of
     `(clm1 - clms3) << 3` (`rm_data_init_Palc_H.gml:217-219`). True value:
     clm1 = 32 (room centre col), clms3 = `64>>3>>1` = 4 (Moai is 64×136) →
     **x = 224, y = (64−17)<<3 = 376**. The port should re-derive at runtime
     (Moai sprite dims + room geometry) rather than trust the row.

5. **None of the three forms use the generic damage pipeline.** Their
   `react_sword = SWDc = 0xFF00` rows never execute: the generic
   `GOB_body_collide_pc_sword` runs only from `GOB_update_2a`, which no Ganon
   script calls (each form implements its own hit handling). Consequently
   sword *power* is irrelevant — every fight counts **hits** (Ganon2 crystal:
   9 hits; Ganon3 skull: 24 hits in 3 rounds of 8; Ganon1: no damage at all).

6. **No ArenaGates, no camera pin.** `Boss_init_2.gml:41` excludes ancestor 36
   (`Ganon`) from gate creation, and no Ganon script sets the boss view lock
   or calls `Boss_update_start` — the rooms scroll normally. Ganon1/3 build
   their own **door-of-blocks** seal instead (§3.2, §5.2). The current
   port `boss_ganon.gd` running `director.frame_gate()` (camera seal) is a
   deviation to remove.

---

## 1. Rooms, spawns, exits (the authored chain)

From `gml_Script_rm_data_init_Palc_H.gml` (area `_PalcH_`, `_Dragmire_Tower`,
music `_Dungeon08`, bg C_BLU3):

| rm (hex) | tile | spawns | exits (relevant) | cite |
|---|---|---|---|---|
| `1C` (28) | `PH_064` | **Ganon1** obj 37 ver 1 at `((clm1−4)<<3, (rows0−17)<<3)` = (224, 376) + prop `_Arena_x100` (=256); registered as `"_Boss_Scene_Name_Dragmire_Tower"` | `EXD0` **pit** spanning clms 4..60 → `"20"+EXU0` (down to rm 32); `EXL0` → rm 1B | :211-230 |
| `20` (32) | `PH_032` | 2× **SpStA** (obj 134, SpawnByStab ver 1 → magic-jar blocks, embedded in the right wall) at (472, row0+14) & (808, row0+16); **Ganon2** obj 38 ver 1 at `((clms0+1)<<3, (row0+5)<<3)` = (1032, 296) | `EXU0` (etA4, top re-entry from the pit); `EXL0`; `EXR0` → `"21"` | :231-251 |
| `21` (33) | `PH_033` | SpStA at (312, row0+19); **Ganon3 ver 1** at (296, row4<<3=440) + `_Arena_x180` + **`_Phase02`** | `EXL0` → `"20"`; `EXR0` → `"22"` | :252-273 |
| `22` (34) | `PH_255` | **Ganon3 ver 1** at (312, 448) + `_Arena_x100` + **`_Phase00`** | **`EXM0`** (mid door, initially reachable? sealed during battle) → dynamic destination `dm_rm["GameEnd1B_..."]` (§8); `EXL0` → `"21"` | :274-291 |

- `mus1 = 0` for rooms 32/33/34 (no room music — the boss scripts own audio;
  :230-233).
- Room `22` background `_Color` C_VLT4 and extra NIAO layers (:275-281).
- Rooms 2/3 of the tower climb spawn `SpMoA` (obj 126, MobySpawner) — tower
  hazard, not part of the boss chain (:69, :96).
- Palace H is entered through the giant Moai head in East Hyrule
  (`EXM0` of `_PalcH_06` ↔ `_EastA_65`, :180); the mouth is opened by the
  `Cutscene_MoaiOpenMouth_1/2` objects (289/290) — an item-turn-in cutscene
  (crystal slots, `dg_TurnedIn` — `Cutscene_MoaiOpenMouth_1_update.gml`).
  That entrance quest is adjacent content, not part of this research's port
  slices.

**Spawn-position discipline** (matters for the port):
`GameObject_create` runs init1 → sets spawn coords → runs init2
(`GameObject_create.gml:23,44-46,128-130`, `GameObject_create_1a.gml:8-11`).
So init2 position overrides win:
- Ganon1 keeps data x, buried below floor: `set_xy(id, x, g.rm_h - hh_)`
  (`Ganon1_init2.gml:5`).
- Ganon2 repositions off the right edge: `set_xy(id, g.rm_w + 8 + ww_,
  GROUND_Y - hh_)` (`Ganon2_init2.gml:8-9`).
- Ganon3 keeps data x, snaps to ground (`Ganon3_init2.gml:21`).

---

## 2. Shared plumbing (`Ganon` parent, object 36)

Object tree: `Ganon` (36, parent `Boss`, no events) ← `Ganon1` (37),
`Ganon2` (38), `Ganon3` (39) (`meta/objects.json`, `objects_order.txt`).

Script bindings (`GameObjectData_Create.gml:867-878`, ids via
`scripts_index.json`):

| form | init1 | init2 | update | udp | draw | end |
|---|---|---|---|---|---|---|
| Ganon1 | 461 `Ganon1_init1` | 462 | 463 `Ganon1_update` | 470 | 471 | 460 |
| Ganon2 | 473 `Ganon2_init1` | 474 | 475 `Ganon2_update` | 484 | 485 | 472 |
| Ganon3 | 487 `Ganon3_init1` | 488 | 489 `Ganon3_update` | 505 | 506 | 486 |

`data_go_prop2` rows (palette, BodyHB, CS, HP_IDX, ATK, XP_IDX, respawn,
drop, reactSword, reactProj, reactThun, reactEnigma):

| form | pal | BodyHB row | CS row | atk | XP row | react |
|---|---|---|---|---|---|---|
| Ganon1 | PIb = PI_MOB_RED | 96 = full Moai 64×136 | 26 | **9** | 0 | SWDc/PRJd = 0xFF00 (unused, §0.5) |
| Ganon2 | PIb | 97 = full body 128×176 | 27 | **8** | 32 (=1000) | same |
| Ganon3 | PId = PI_MOB_PUR | 98 (HBaj) = (8,8,32,24) of the 48×32 slime | 28 | **10** | 0 | same |

BodyHB rows: `init_body_hb_data.gml:247-286` — 96/97 are the full placement
sprites; 98 = slime base box; 99/100 = the two *rotated* lean boxes used in
Attack4's wall-cling (`BODY_HB_IDX2/3`, selected in
`Ganon3_update_battle.gml:22-36`); 101 = copy of 98.

`Ganon_init_1` (shared, `gml_Script_Ganon_init_1.gml`): `Boss_init_1()`
(HPBar defaults, 8 units, `MusicBattle_THEME "_Boss01"`), crystal state block
(`Crystal_SPRITE1 = 550` = spr_Crystal_1b, `Crystal_SPRITE2 = 549` =
spr_Crystal_1a, `CrystalAura_SPRITE = 3` = spr_Aura_2a_WRB,
`CrystalSlot_SPRITE = 18` = spr_Stone_Crystal_Slot_1a), slime half-dims from
`g.Ganon3_SPRITE1` (127, spr_Slime_Body1_Large1a 48×32), jump sounds
`_WalkWater01/02`. Placement sprites: `g.Ganon1_SPRITE1 = 624` (spr_Moai_1a),
`Ganon2_SPRITE1 = 339` (spr_Ganon_Form2_1a), `Ganon3_SPRITE1/2 = 127/128`
(`g_Create.gml:1949-1952`).

Other shared helpers:
- `Ganon_update_xy` — `updateX` unless at an arena wall
  (`Ganon3_update_battle_2a`), then `updateY` (slime mover).
- `Ganon2_update_3` — per-frame tail used by Ganon1 *and* Ganon2: cam vars,
  `GO_update_cs`, `update_body_hb_1a`, `update_EF11` (the shared GOB pose
  tail: decrements `stun_timer`, runs `scr_udp`, applies stun palette flash —
  `update_EF11.gml`).
- `Ganon2_update_4` — "is grounded" (`y + Slime_H_ >= GROUND_Y`).
- `Ganon2_update_5(y_max)` — the detached crystal's gravity fall (4.4 sub-add,
  terminal 80).
- `Ganon2_update_6(hspd, dir)` / `_6a` — slime hop mover; `_6a` = 1-in-8
  random hop: `hspd = max(arg±rand(4), pc.HSPD_MAX1+8)`, `vspd = 232±rand(4)`
  (≈ −1.5 px/f), returns 1 when a hop starts.
- STUN: `STUN_DURATION1 = 48` frames (`init_vars_go_2a.gml:2`);
  `g.BOSS_DEATH_FLASH_CUE = 104` (`g_Create.gml:1948`);
  `Audio.SND_BOSS_ROAR` = sound 145 `snd_Z1_Boss_Roar_1a`
  (`Audio_Create.gml:491`).

---

## 3. Ganon1 — the Moai (summon ritual + jump/charge duel + breakable floor)

Files: `Ganon1_init1` (144), `Ganon1_init2` (48), `Ganon1_update` (464),
`Ganon1_update_battle` (373) + `_1/_2/_2a/_3`, `Ganon1_cs4`, `Ganon1_udp` (4),
`Ganon1_draw` (42), `Ganon1_end`.

### 3.1 Init

- HP_IDX 13 → hp 24 (**vestigial**, nothing damages him), `TERMINAL_VELOCITY
  = 96` (6 px/f), projectile obj **238 = Flame1** ver 1
  (`Ganon1_init1.gml:4-11`).
- Intro FSM enum (`:25-45`): SUMMON1→PC_WALK1→(PC_POSITION2/3 re-fight path)→
  SUMMON2..7→POUR_BLOOD→RIVIVING→(DIALOGUE1 unused)→PRE_BATTLE→BATTLE→
  (DIALOGUE2 unused)→REMOVE_FLOOR1/2→DONE.
- Battle FSM enum (`:46-68`): ATTACK1 INIT/IDLE/POSITION(unused)/JUMP1/JUMP2/
  THOMP; ATTACK2 INIT/IDLE/TELL/POSITION/DONE(unused); **ATTACK3_\* and
  ATTACK4_\* exist but every case body is an empty `break` — dead states**
  (`Ganon1_update_battle.gml:206-259`); DECIDE_ATTACK.
- Bottle props: `BottleTop_SPRITE 510`, `Bottle_SPRITE1/2 = 513/512`, liquid
  fill sprites 523..516 (8 levels, `dl_BottleLiquid_SPRITES`, drawn while
  pouring), blood color `p.C_ORG4`, drawn with sprite 525 `spr_1x1_WHT`
  stretched (`Ganon1_init1.gml:83-111`, `Ganon1_draw.gml:6-10`).
- Door-of-blocks seal: `Door_xl = arena_xl - 16`, top found via
  `find_row_solid`, `DoorBlocks_COUNT = (GROUND_Y - Door_yt) >> 4` 2×2-tile
  blocks, tileset 22 tsrc 238 (`:112-120`).
- Breakable floor: `dg_Ground` = 3 columns × (state,hp); layer HPs **5/4/3**
  (`Ground_HP1 = 4, Ground_HP2 = 1`, `:121-131`).
- One-way platform bookkeeping: all `dg_solid==2` cells captured in
  `dl_ONEWAY_RC`; cells inside Ganon's body are temporarily de-solidified each
  frame (`:132-142`, `Ganon1_update.gml:427-441`).
- `Boss_set_MusicBattle_props("_Ganon1")`, quest `"_Has_Reached_Ganon1"`.
- init2 re-fight shortcuts (`Ganon1_init2.gml:32-48`): already Defeated →
  buried below room, straight to REMOVE_FLOOR1 (re-opens the pit); fought
  before but not beaten → skip ritual, crystal already red, PC_POSITION2.

### 3.2 The summon ritual (`Ganon1_update.gml:11-262`)

SUMMON1 gate (:18): BOTTLE item + `_Bottle01_State` + last spell == SUMMON
(256). Then: stop all music, `g.pc_lock = 16777211` (locks all but one bit),
PC faces the Moai; if PC left of the arena, WalkTo x = `arena_xl + 56` at
hspd 16 (1 px/f). SUMMON2: wait grounded + no flash; if PC stands on the Moai
head, remember to walk him off later (`walking_pc_to_target`,
target x = 168, :443-463). SUMMON3: the bottle materializes blinking and
floats up 1px per 8 frames to `Bottle_y_MIN` (start_y − 20). SUMMON4 (96f):
liquid appears (8 levels). POUR_BLOOD: bottle flips (`yscale = −1`,
sprite → 513), a 2px-wide blood column (sprite 525 tinted C_ORG4) grows down
to `yt + 32`, liquid level drains 1 per 16f; crystal turns red mid-pour.
SUMMON5 (64f): bottle blink-out; then crystal starts strobing
(`Crystal_sprite_state = 3`), screen flash (`p.SpellFlash_DURATION1` on both
`Flash_Pal/Bgr_timer`), `_Cast_Spell` sfx. SUMMON6 (128f): scene background →
black; at flash end the BGR4 palette row is rebuilt to
`(GRY4, ORG2, BLK1, BLK1, …)` (:184-190); the Moai strobes PI_BGR4 ↔
PI_MOB_RED every 2 frames. SUMMON7 (48f): settles on PI_MOB_RED (he is now
"alive"). RIVIVING: rises 1 px per 8f with screenshake + `_BridgeCrumble`;
in alternation the **door blocks build bottom-up** sealing the left exit
(`tile_change_1a`, `_BlockBreak` per block). When risen and sealed →
PRE_BATTLE: locks clear, `_Battle_Count` quest++, snap to ground,
`Boss_play_battle_music()` (theme `_Ganon1` = sound 24 `mus_Boss_Battle_1a`,
`Audio_Create.gml:1854-1857`), `timer1 = 192` grace, BATTLE.

### 3.3 The battle (`Ganon1_update_battle.gml`)

Two live attacks + a decision state (85/15 with counters):

- **ATTACK1 — jump pursuit + thomp.** IDLE (:9-59): settle to ground
  (`_battle_3` = gravity-2 fall until `Ganon1_cs4` foot-scan hits solid);
  after `timer1`, pick hspd tier by horizontal distance to PC — bands
  `hh-width`, `+40`, `+96`: hspd 16/48/80/96 (1/3/5/6 px/f); if PC is close
  (`< _DIST2`) jump **toward arena centre** at hspd 96 with launch
  `vspd = 208 − 2` (≈ −3.1 px/f) → JUMP2 (short escape hop, gravity 2, lands
  with small shake, no floor damage). Otherwise JUMP1 (:60-99): rise with
  gravity 3, steer horizontally; while airborne every 16 frames **drops a
  Flame1 (obj 238) at his feet** (`GOC1_create(x−4, yb−8, …)` hspd 0 — it
  falls and burns on the ground, `update_Flame1.gml`); while rising, contact
  from below damages the PC (`_battle_2`); when he crosses over the PC / hits
  a wall / nears the view top, he **freezes mid-air 24f** (hspd/vspd 0)
  → THOMP (:100-123): gravity-3 freefall; if landing speed ≥ ¾ terminal
  (vspd ≥ 72 = 4.5 px/f) → `aud_play_combo1(15)`, 32f screenshake and
  **floor damage** (below).
- **ATTACK2 — the charge.** INIT/IDLE (:145-163): settle, 40f tell. TELL
  (:165-181): accelerates *backwards* 1/frame capped 32 (2 px/f). POSITION
  (:182-205): accelerates toward the PC 1/frame capped 96 (6 px/f) until he
  hits a wall (`cs & 3`) → crash sfx combo1(15), 32f x-shake, then
  `timer1 = 192 ± rand(64)` and back to ATTACK1_INIT. (The charge's contact
  damage block at :282-291 is gated `Collision_VER == 1` — **dead code**,
  the shipped `Collision_VER = 3`.)
- **DECIDE (:260-280):** cooldown `128 ± rand(64)`; forces ATTACK1 if the PC
  is grounded above him; 25% chance to force ATTACK2 after 3 consecutive
  ATTACK1s; else 85% ATTACK1.

**PC body-push collision** (Collision_VER 3 tail, `Ganon1_update.gml:355-441`):
the Moai is a solid body — on overlap-entry the PC is clamped to the nearer
free side (x clamped into `pc_x_min/max` = arena ±2 adjusted by PC CS offsets)
or placed on his head / squeezed below, with hspd transfer (`hspd = min(|Δx|,
4) << 4`). `Ganon1_update_battle_2a` deals the actual **contact damage**: only
when the PC is squeezed between Moai and arena wall, or the Moai is
descending onto him (attack level 9 via `PC_take_damage(id)`).

**The floor system** (:292-372): three stacked 2-row layers starting at
`GROUND_Y`. Each qualifying thomp decrements the *topmost intact* layer:
at hp 1 → cracked art (TS 13, tsrc "8E8F9E9F", still solid, `_BlockBreak`);
at hp 0 → non-solid rubble (TS 7 "4F4F5F5F"), `Ground_y` drops 16px,
`timer2 = 9` → 8 frames later the rubble tiles clear to empty. **When the
LAST layer reaches 0, `get_defeated_dk() + dk_spawn` is incremented — that IS
the victory condition** (:315-319). Total: 5+4+3 = 12 heavy thomps. Everything
then falls through the room-wide pit exit into `_PalcH_20`.

No death ceremony, no explosion, no XP for Ganon1 — the "defeat" is the floor
collapse. On later re-entry init2 routes to REMOVE_FLOOR1/2 which paints and
then deletes the whole arena floor in one shot (`Ganon1_update.gml:296-345`).

### 3.4 Ganon1 presentation

- Draw (`Ganon1_draw.gml`): body via `GameObject_draw_1a` (Moai sprite 624,
  palette strobed during summon, PI_MOB_RED after); blood column ×2 offset
  passes; crystal above head (yoff −36) — state 1 blue (`PI_MOB_BLU`,
  sprite 550), 2 red (549 + PI_MOB_RED), 3 strobe (`PI_MOB_ORG +
  ((counter1>>1)&3)`); bottle + liquid drawn under a forced PI_MOB_RED
  `pal_swap_set`.
- udp (`Ganon1_udp.gml`): trivially keeps crystal glued to the body.
- Sounds: `_WalkWater01/02` (jump), combo1(15) (thomp/crash), `_BlockBreak`,
  `_BridgeCrumble`, `_Cast_Spell`.

---

## 4. Ganon2 — the advancing wall (crystal duel)

Files: `Ganon2_init1` (145), `Ganon2_init2` (56), `Ganon2_update` (355),
`Ganon2_update_battle` (250), `Ganon2_udp` (31), `Ganon2_draw` (66),
`Ganon2_end`, plus `Ganon2_update_1/2`.

### 4.1 Init

- `SPRITE1 = 339` spr_Ganon_Form2_1a (128×176), `Face_SPRITE = 340`
  spr_Ganon_Form2_Face1a, palette PI_MOB_RED; **HP = 9 hard-coded**
  (`Ganon2_init1.gml:54-55`); solid; spawns just past the right room edge on
  the ground (`Ganon2_init2.gml:8-9`).
- Sub-state FSM (`:12-29`): RM_ENTER→(DIALOGUE1 unused)→INTRO1→INTRO2→(INTRO3
  unused)→BATTLE→POST_BATTLE1..3→EXPLODE_BODY→NextForm_FALL→NextForm_LEAVE1/2/
  LEAVE→(DIALOGUE2 unused)→DONE. Battle FSM declared (IDLE/FADE_IN/FADE_OUT/
  Attack1_SHOOT/Attack2_SHOOT/DECIDE) but the battle actually runs on the
  crystal's own `Crystal_fade_state` machine — the BattleState enum is unused.
- `projectile_OBJ = 250` (SpikeBall1) ver 2; **`dg_Positions` 4×5** — crystal
  anchor points relative to body centre with a projectile per slot
  (`:73-96`): pos0 = (0,−44) the stone **slot** on his brow (idle, safe);
  pos1 = (−60, −56) fires **SpikeBall1 (250)**; pos2 = (−60, +16) fires
  **Flame2 (239)**; pos3 = (−60, +64) fires **Rock1 (243)**.
- Form3 (slime hand-off) sprite grid: {127,128,130} large + {131,132,134}
  variant rows (`:56-68`); explosion timing constants EXPLOSION_DUR1 144,
  DUR2 160, DUR3 80, cues (`:111-121`); wall/break tile depths discovered
  from the room's layer names FGWALL/BREAK (`:122-142`).
- `MusicBattle_THEME = "_Ganon2"` (sound 25 `mus_Shadow_Link_1a`,
  `Audio_Create.gml:1902-1905`); quest `"_Has_Reached_Ganon2"`; EnergyBall
  palette override — PI_MOB_PUR row rebuilt to (WHT1, ORG2, ORG1, BLK1)
  (`Ganon2_init2.gml:19-23`); `Ganon3_Phase02` flag reset (`:55`); Defeated →
  parked off-screen, DONE (`:39-44`); refought → skip most of the intro
  (`:47-54`).

### 4.2 Intro (`Ganon2_update.gml:11-64`)

RM_ENTER: PC locked walking in until grounded, then 192f stare-down (INTRO1).
INTRO2: continuous screenshake + `_BridgeCrumble` every 8f; **he steps left
1px every 4 frames** until `x <= StartBattle_X` (`rm_w − 80 + ww_`) — then
locks clear, `Boss_play_battle_music()`, BATTLE.

### 4.3 Battle (`Ganon2_update_battle.gml`)

- **Advance + wall-eating (:5-55).** While hp > 0 he creeps left with a
  sub-pixel accumulator: per-frame add `32 + 40 × (HP−hp)/HP` (rounded,
  clamped 32..72) into `hspd_sub`; on overflow ≥256 he moves 1px left and
  **deletes any wall tiles overlapping his left edge** (checks every 8px of
  his height, `tile_change_1a(depth,…,0,0,0)` on the FGWALL or BREAK layer),
  with shake + combo1(7). Speed thus scales from 0.125 px/f (full hp) to
  ~0.28 px/f (1 hp). Embedded `SpStA` stab-blocks pop automatically when he
  eats their tile (`with (SpStA) behavior = BVR_STBD` :36-43) — each ver-1
  block spawns a **Magic Jar** (obj 190, `SpawnByStab_update.gml:121-137`).
- **The crystal (:60-115).** State machine `Crystal_fade_state`: 0 visible,
  2 fade-out (blink at `counter1 & 4`), 1 fade-in. Cycle: sits in the brow
  slot (pos0) for `DURATION4 = 64 ± 16`f → fades → reappears at a random slot
  1-3 (`choose(1,2,3)`) for `DURATION5 = 255 + rand` frames → fades back to
  pos0. On arrival at a firing slot there is a `DURATION7 = 16`f grace before
  it can be hit (`timer2`).
- **Slot projectiles (:117-180).** While the crystal is visible at slot 1-3,
  every 64f (Bullet1/Rock1/SwordBeam class: `isVal(_OBJ,233,243,248)`) or
  128f (SpikeBall1/Flame2), spawn the slot's projectile just left of his
  edge: SpikeBall1 hspd −32 vspd ±32 (HSPD1/VSPD1 = 32,
  `SpikeBall1_init_1.gml:3-4`, purple pal); Flame2 hspd 224 (−2) vspd 252
  (−0.25, lands and burns); Rock1 hspd 224. (Bullet1 / SwordBeam branches
  exist defensively; the grid only ever holds 250/239/243.)
- **Damage gate (:181-226).** The crystal's hurtbox is **4×6 px** at
  `(Crystal_X−2, Crystal_Y−3)`, sword bits only (`attack_bits & 3`), one hit
  per swing latch (`cs & 32`): pushback (PC hspd 252 = −0.25), `_StrikeEnemy`,
  `hp--`, 48f stun + crystal immediately fades and relocates. **At hp 0:**
  Defeated++, `_EnemyDeath` sfx, all music stopped, POST_BATTLE1 with
  `timer2 = 176`, `stun_timer ≈ 120`.
- **Crush damage (:228-250).** If the PC overlaps his body while a solid is
  ≤1px to the PC's left: damage = `get_stat_max("_Heart")` (a FULL max-hearts
  kill) when pinned against the actual left wall (`x < LEFT_WALL_XR`,
  bypasses iframes), else half max. His body also simply pushes the PC left
  (`Ganon2_update_1`).

### 4.4 Death → slime hand-off (`Ganon2_update.gml:74-334`)

POST_BATTLE1: crystal blinks; at cues `combo1(11)` + `despawn_all_goc()`,
`_Boss_Explode`; explosion sprays **BossExplosion (obj 249)** GOCs around the
crystal slot every other frame. POST_BATTLE2: rebuilds the PI_MOB_PUR row to
(WHT1, RED3, BLK1, BLK1) for the skull flicker, `combo1(12)`, arms the big
`EXPLODE_BODY` (timer2 160, flash at `BOSS_DEATH_FLASH_CUE` 104 remaining):
1-2 explosions per odd frame across the whole body, screen flash + long
shake, body hidden. Then **NextForm_FALL**: the slime (`Form3_can_draw`,
large-slime sprite, PI_BGR1 = "wet/pale" palette) falls out with gravity 2;
crystal follows it down (`Ganon2_update_5`); landing shakes. LEAVE1/LEAVE2:
64f settle, crystal touches down onto the slime (`Crystal_YOFF1 = −5`), a
`_Cast_Spell` + `_StrikeEnemy` sting with a brief **skull flicker inside the
slime** (`draw_skull_1a(x,y,…,preset 1)` when `Form3_sprite_idx == 1`,
`Ganon2_draw.gml:1-4`). LEAVE: the slime **hops right** (`Ganon2_update_6a(32,
1)` → hspd ≥ pc max +8) until fully off-view → `g.pc_lock = 0`, DONE,
`state = 0` (silent despawn — no XP payout, no exit force; the player walks
right into `_PalcH_21`).

### 4.5 Ganon2 presentation

Draw order (`Ganon2_draw.gml`): dying skull flicker → detached crystal →
Form3 slime (idx/blink per leave-phase; stunned slime uses the lit palette
sequence `p.dg_PI_SEQ` row 0) → body (sprite 339 + face 340 + the crystal
slot sprite 18 at pos0) → crystal + **aura** (sprite 3 spr_Aura_2a_WRB,
`CrystalAura_pi` animates `PI_MOB_ORG + ((counter1>>2)&3)`, inverted when
stunned, drawn every other frame). udp handles the crystal sprite/palette
states (blue/red/strobe — same trio as Ganon1).

---

## 5. Ganon3 — the slime + the skull (final battle)

Files: `Ganon3_init1` (229), `Ganon3_init2` (129), `Ganon3_update` (364),
`Ganon3_update_battle` (752), `_1a/_1b/_1c/_2a/_3a`,
`Ganon3_skull_update_1a/2a/3a`, `Ganon3_update_skull_hb`,
`Ganon3_Fire_update(_1a)`, `Ganon3_SlimeSpawn_update`,
`Ganon3_ProjRain_update(_1a)`, `Ganon3_udp` (45), `Ganon3_draw` (157),
`Ganon3_end`.

### 5.1 Model — rounds, not raw HP

- hp = `dl_HP_DEFAULT[13]` = **24** (rando-proof, `Ganon3_init2.gml:72-73`;
  same read in `Boss_HPBar_udp.gml:16-18`). Split into
  `dg_AttackRounds` = **3 rounds × [orig_pool=8, pool, body_hits=6,
  hits_to_emerge=8]** (`:74-92`).
- The **slime body cannot be damaged**. Sword hits on the body
  (`Ganon3_update_battle_1c`) give pushback/down-stab bounce and:
  while the skull is hidden → 48f stun + `hits_to_emerge--`; at 0 →
  **Attack1 (skull emerges)**. While the skull is out, body hits just clank
  (`_ElevatorMove` + `_Stab` + step sfx).
- The **skull** (10×16 HB, radius 8) is the damage target, only while free
  (Attack1): each sword hit = `hp--` and `pool--`, 48f stun, skull rebounds
  along the PC's swing direction with round-3 speed juggling
  (`Ganon3_update_battle.gml:224-294`).
- Pool exhausted → skull flies above the body (MERGE1), then dives back in
  (MERGE2, speed 112 = 7 px/f vertical), escalating screenshake per round; if
  it was the 3rd round → **hp = 0, defeat** (:406-420). If the player is too
  slow (skull free 768f without finishing the pool — `Attack1Timeout_
  DURATION2`), the skull re-merges and the round's pool **refills to at least
  half** with `hits_to_emerge` halved to 3, and hp is recomputed from the
  pools (:436-461) — slowness is punished, but re-emerging gets easier.
- A second emerge trigger: **fire coverage** (§5.4).

### 5.2 Phases and intro

`_PhaseNN` spawn prop parsed from spawn data (`Ganon3_init2.gml:22-41`,
clamped 0-4; PHASE1/3/4 states exist as empty stubs):
- **PHASE2** (rm `_PalcH_21`): arena widened to the whole room ±32; after the
  room-entry control timer the slime hops right (pale PI_BGR1 palette,
  `Ganon2_update_6(32, 1)`); off the right edge → flag + despawn
  (`Ganon3_update.gml:38-52`). Despawns immediately if the flag is already
  set (`init2:115-124`).
- **PHASE00 = INTRO1** (rm `_PalcH_22`): sets the flag; waits until
  `|pc.x − x| < 152` → pc_lock; INTRO2 builds the same **door-of-blocks**
  as Ganon1 (2×2 blocks every 16f, TS 22/tsrc 238, `combo1(13)`) sealing the
  left exit; INTRO3: unlock, `Boss_play_battle_music()`
  (`_Ganon3` = body 208 `mus_Ganon_Battle1_Body` + intro 207
  `..._Intro`, `Audio_Create.gml:1945-1948`), then BATTLE with
  DECIDE_ATTACK (`Ganon3_update.gml:85-134`). Already Defeated → straight to
  EXIT_RM (`init2:125-128`).

### 5.3 The four attacks (`Ganon3_update_battle.gml`)

Per-frame preamble: `Boss_HPBar_udp` (the standard 8-unit boss HP bar IS
drawn for Ganon3); `SlimeChange_timer` big/small sprite-set flicker; body HB
picks the lean boxes during Attack4's wall cling; **THUNDER cast**
(`g.spell_cast_this_frame == 128`) freezes slime movement for 256f
(`StunMovement_timer`, :37-40); contact damage source = skull HB during
Attack1, body HB otherwise (attack level 10; :46-77).

- **Attack1 — skull orbit** (:80-461): INIT resets skull speeds/counters and
  queues the **roar** (13f delay then `SND_BOSS_ROAR`; roar re-triggers on a
  256f+rand cooldown while the pool lasts). INIT2 settles the slime. IDLE:
  the *next body sword-hit* launches the skull (`cs & 32`), speed by round —
  round 1: 48 (3 px/f), rounds 2/3: 64 (4 px/f), round 3 sometimes mixes;
  384f with no hit → give up (DONE with refill penalty). EMERGE: skull flies
  free (aura appears) until > `Slime_W_` from the body. Attack1 proper: the
  skull bounces around the arena box (`skull_update_3a` — wall/bound
  reflection; round 3 has 25% random re-speed on each bounce, and while free
  **lobs Flame2s** every 128f — 64f once the pool is half — hspd 16/24
  toward the arena centre-ish, vspd −2/−1.5 so they arc and land burning;
  :195-219). Skull movement = 4.4 whole-px steps (`skull_update_1a`), clamped
  to the arena+view box (`_2a`).
- **Attack2 — hop pursuit** (:463-574): settle, 40f tell (`Tell1_timer` also
  drives a squash pose), then one big hop at the PC: hspd tier 48/64/80/96 by
  the same distance bands, vspd −(48|64) (−3 or −4 px/f); **at the apex drops
  a Flame2 straight down** (vspd 16); lands, 16f, DECIDE.
- **Attack3 — the rain cast** (:576-609): screen flash
  (`SpellFlash_DURATION1` on pal/bgr2/GOB timers) + `_Cast_Spell`, arms
  **ProjRain** for 256f with a 512f cooldown, then DECIDE. Selection sets
  ProjRainCast_count max 2 per skull cycle (:733-736,750 — note the
  unreachable `+=` after `break` at :750, decompiler artifact; the cap works
  via the `irandom` gate).
- **Attack4 — the wall charge** (:611-719): picks the wall *behind* him,
  hops there (`Ganon2_update_6(max(40, pc_max+16), dir)`), climbs to a
  cling height, 32f delay **rotated 90° against the wall** (draw applies
  `_rotation`, lean HBs active), then rockets horizontally at 96 (6 px/f)
  across the arena, bounces off the far wall (hspd ∓24, vspd −24), lands,
  DECIDE.
- **DECIDE** (:721-748): choice set {2,3,4}, or {2,4} while ProjRain is on
  cooldown; random forced Attack3 as above. Attack1 is *never chosen* — it is
  only entered via body-hit counter or fire coverage.

### 5.4 The fire grid (`Ganon3_Fire_update(_1a)`, `_update_battle_1b`)

`dg_fire` = one cell per 8×8 of the slime's box, 6 columns (0/1 = random
draw offsets — **initialized but never drawn/used**, vestigial; 2 = state
(1 flammable, 0 burning, −1 the two protected corner cells); 3 = burn timer).
PC **fire projectiles** (`type_bits & BIT_FIR1` — the FIRE-spell sword flames
etc.) that touch the body ignite the touched cell (64f burn,
`_update_battle_1b:23-45`; sword *beams* explode + push him back). Burning
cells spread to a random flammable neighbor (1/3 chance per frame in the
active window, `Fire_update:60-100`); fast slime movement (≥1.5 px/f) burns
timers down double-speed ("shakes off" the fire). **When ≥6 cells are in the
mature burn window simultaneously → forced skull EMERGE** (all burn timers
collapse, `_StrikeEnemy`, stun 48, `Attack_id = Attack1`,
`Fire_update:40-58`).

### 5.5 Spell hooks (all three exist ONLY in this fight)

| spell (bit) | effect | cite |
|---|---|---|
| THUNDER (128) | slime movement frozen 256f | `Ganon3_update_battle.gml:37-40` |
| ENIGMA (64) | slime ejects 6-10 **Bot_A** minions (obj 52 ver 4, random mob palettes, hspd ±(32..48), vspd −(24..40)) one per 16f | `Ganon3_SlimeSpawn_update.gml` |
| FIRE (16) | (indirectly) its flames feed the fire grid | §5.4 |

### 5.6 ProjRain (`Ganon3_ProjRain_update(_1a)`, draw at `Ganon3_draw:110-141`)

Up to 16 concurrent falling rocks (`dg_ProjRain` 16×6: x, y, dx, dy, state,
splash timer). While armed: **sky turns C_RED4** for the first 20f of the
wave, C_ORG4 for ~7f, then back (:oil `COLOR0/1/2`); a new rock spawns every
16f from a diagonal band above the view, dx = −(1|2), dy = +(1|2) px/f
(falling down-left). Per rock: shield-blockable (`collide_pc_shield` →
`_HitShield`, rock pops up 2px and lingers 14f as a splash), otherwise
`PC_take_damage(id, 12)` (fixed 12). Visuals: `spr_Rock1` (357) with a
counter-driven mirror flicker; splash = `spr_Projectile_Disintegrate1/2`
(361/362); all under `ProjRain_PI = PI_MOB_RED`.

### 5.7 Death, fanfare, and the forced door (`Ganon3_update.gml:135-347`)

`Ganon3_update_battle()` returns 1 on final-round completion →
`_EnemyDeath`, all music stopped. `DEV_BattleEnding_current = 2` (the `= 1`
"fall out of the world" ending at `:161-183` is dev-superseded —
`Ganon3_init1.gml:61-62` assigns 1 then immediately 2). POST_BATTLE1(2):
`despawn_all_goc`, `combo1(12)`, stun; POST_BATTLE2 arms
`Explosion_timer = 160`; EXPLODE_BODY: explosion shower (obj 249) around the
**skull** every odd frame (1-2, denser mid-window) plus early extra bursts
across the body; screen flash at cue 104; long shake; the body/skull flicker
out in staggered cues (EXPLOSION_CUE6/7/8 = 48/72/96, `Ganon3_udp.gml:4-15`).
When done: hide, stop room music, 96f. **FANFARE_PRE1**: PC snapped to
ground + idle, pc_lock, `QuestTimer_state = 2`, play `_GameClear`
(default sound 27 `mus_Victory_Fanfare_1a`, `Audio_Create.gml:2380-2382`;
failsafe timer = track length × 60 + 8, `Ganon3_init1.gml:90-93`). FANFARE
waits for the music to end → 96f → **EXIT_RM**: find the room's
`EXIT_DIR_MID` exit, set `g.exit_leave` (forces the room transition),
`g.cutscene_part = 0`, **`g.game_end_state = 1`**, QuestTimer off → DONE.

### 5.8 Ganon3 presentation

- **Skull composite** — `draw_skull_1a(x, y, xs, ys, pal, preset)`
  (`gml_Script_draw_skull_1a.gml`): 6 layers mouth→horns→main→nose→eyes→
  pupils; presets: 1 = clinging/inside (Mouth**2a** 345, mouth_open 1),
  2 = free (Mouth1a 343, skull lifted −1, mouth at +1), 3 = roaring/stunned/
  dead (Mouth1a at +2). All presets use Main1a(341)/Horns1a(346)/Nose1a(347)/
  Eyes1a(348)/Pupils2a(355). **Main2a(342), Mouth1b(344), Eyes1b-2b
  (349-353), Pupils1a(354) are reachable only via explicit args no caller
  passes — unused variants** (callers: `Ganon2_draw.gml:3`,
  `Ganon3_draw.gml:44`). The port's `boss_ganon.gd` preset choice (2 free /
  3 hurt) matches.
- Preset selection live: 3 while the roar sound plays, hp==0, or stunned
  while free; else 2 free / 1 clinging (`Ganon3_draw.gml:36-43`).
- Skull palette `PI_MOB_RED`; stun → lit-palette strobe
  (`p.dg_PI_SEQ` row 0 + `PI_LIT1`); spell-flash palette during Attack3.
- **Skull aura** = sprite 6 `spr_Aura_3a_1` (24×24), drawn only while free,
  every 4th frame, strobing lit palettes (`Ganon3_draw.gml:18-23`;
  `SkullCS_OFFSET1 = aura_half − 2 = 10` is the skull's wall-collision
  radius, `Ganon3_init1.gml:203`).
- **Crystal rides the skull** (decor, not hittable): `(Skull_x, Skull_y−5)`,
  strobing `PI_MOB_ORG+seq` (`Ganon3_draw.gml:46-53`).
- Slime body: large set (127/128/129 + shine 130) vs variant set
  (131/132/133 + shine 134); idx toggles on hits/tells; shine layer drawn
  tinted C_WHT1; PHASE2 uses pale `PI_BGR1`, battle uses `PI_MOB_PUR`;
  Attack4 cling rotates the sprite 90/270° (`Ganon3_draw.gml:54-108`).
  `change_pal(... PAL_MOB_SET3)` recolors PI_MOB_ORG at init2:18 (aura
  colors), same override Carock-ver2 uses.

---

## 6. Full call tree (one line each)

Ganon1_update → the intro/battle dispatcher + PC body-push + one-way toggles.
- `Ganon1_update_battle` — battle FSM + floor-damage cascade.
  - `Ganon1_update_battle_1` — airborne stepper: gravity fall, land-snap; returns 1 on landing.
  - `Ganon1_update_battle_2` — dispatch contact damage by Collision_VER (1: direct, 2: → 2a).
  - `Ganon1_update_battle_2a` — V3 contact rule: damage only when squeezed at arena edge or descended-onto.
  - `Ganon1_update_battle_3` — grounded settle (gravity until foot scan); returns 1 when grounded.
  - `Ganon1_cs4` — foot solid scan across the body width (every 8px).
- `Ganon2_update_3` — shared tail: cam vars + CS + body HB + `update_EF11` (stun flash + udp).
- `walk_pc_to_x` — post-summon PC walk-off (target x = 168).

Ganon2_update → intro/battle/death dispatcher.
- `Ganon2_update_battle` — advance + wall-eat + crystal machine + crush.
- `Ganon2_update_1` — PC pushed left of his body; PC cs bit 1 set at his edge.
- `Ganon2_update_2` — restores PC control when grounded mid-cutscene.
- `Ganon2_update_4/5/6/6a` — grounded test / crystal fall / slime hop mover / random hop kick (also used by Ganon3).
- `SpawnByStab_update` (SpStA, obj 134) — wall jar blocks; BVR_STBD ver 1 → Jar_Magic (190).

Ganon3_update → phase/intro/battle/death/fanfare/exit dispatcher; per-frame
tail: `update_EF11`, `GO_update_cs`, `Ganon3_Fire_update`,
`Ganon3_ProjRain_update`.
- `Ganon3_update_battle` — the 752-line battle core (returns 1 = defeated).
  - `Ganon3_update_battle_1a` = `_1b` (projectile-vs-body: beams explode+push, fire ignites grid) + `_1c` (sword-vs-body: stun/counter or clank).
  - `Ganon3_update_battle_2a` — "at an arena wall" test.
  - `Ganon3_update_battle_3a` — skull homing accel toward a target (x,y, hcap, vcap).
  - `Ganon3_skull_update_1a` — skull 4.4 position step.
  - `Ganon3_skull_update_2a` — clamp to arena+view.
  - `Ganon3_skull_update_3a` — wall/bound bounce (+ round-3 randomization); returns collided sides.
  - `Ganon3_update_skull_hb` — publish skull HB (+debug draw flag).
  - `Ganon3_SlimeSpawn_update` — ENIGMA → Bot_A ejection.
  - `Boss_HPBar_udp` — standard 8-unit bar (dl_HP_DEFAULT for Ganon3).
- `Ganon3_Fire_update` / `_1a` — burn timers, spread, coverage → forced skull emerge.
- `Ganon3_ProjRain_update` / `_1a` — rock rain spawner/mover + shield/body resolution.
- `draw_skull_1a` — the 6-layer skull composite (shared with Ganon2's death flicker).

Projectiles (GOC): 238 Flame1 (drops, lands, burns — `update_Flame1.gml`),
239 Flame2 (launched, lands, burns — `update_Flame2.gml`), 243 Rock1,
250 SpikeBall1 (HSPD1=VSPD1=32), 249 BossExplosion, 52 Bot_A ver 4 (minion).

---

## 7. Presentation inventory

### 7.1 Sprites (id → name; dims; **in godot/assets/enemies?**)

| id | name | dims | in port? |
|---|---|---|---|
| 624 | spr_Moai_1a | 64×136 (origin 32,68) | **NO** |
| 339 | spr_Ganon_Form2_1a | 128×176 | **NO** |
| 340 | spr_Ganon_Form2_Face1a | 48×80 | **NO** |
| 127-129 | spr_Slime_Body1_Large1a/1b/1c | 48×32 | **NO** |
| 130 | …Large1a_Shine1a | 48×32 | **NO** |
| 131-133 | …Large2a/2b/2c | 48×32 | **NO** |
| 134 | …Large2a_Shine1a | 48×32 | **NO** |
| 341/343/346/347/348/355 | GanonSkull Main1a/Mouth1a/Horns1a/Nose1a/Eyes1a/Pupils2a | 24×24 | yes |
| 345 | GanonSkull_Mouth2a (preset 1 — clinging/death-flicker) | 24×24 | **NO** |
| 342/344/349-354 | Main2a/Mouth1b/Eyes1b-2b/Pupils1a | 24×24 | **NO** (unused variants — see §5.8; extract for completeness or skip) |
| 549/550 | spr_Crystal_1a/1b | 8×16 | yes |
| 3 | spr_Aura_2a_WRB (crystal aura) | 16×16 | **NO** (1a WRB/WBR present) |
| 6 | spr_Aura_3a_1 (skull aura) | 24×24 | **NO** |
| 18 | spr_Stone_Crystal_Slot_1a | 8×8 | **NO** |
| 509-513 | Item_Bottle_8a/_Top/8b/8c/8d | 8×16 | **NO** |
| 516-523 | Item_Bottle_8_Liquid_1b_1..8 | 8×16 | **NO** |
| 525 | spr_1x1_WHT (blood strip) | 1×1 | trivially synthesizable |
| 357 | spr_Rock1 (ProjRain) | 8×16 | check items/enemies (Rock1 proj may exist) |
| 361/362 | spr_Projectile_Disintegrate1/2 | — | Disintegrate1 present |
| 7-10 | spr_Skull_1a/2a_WRB, Skull03, Skull04 | 16×16 | 1a/2a present; **Skull04 NO** (not referenced by the Ganon scripts I read — verify its consumer before bundling) |

### 7.2 Audio

| theme/sfx | GM default | port status |
|---|---|---|
| `_Ganon1` battle | sound 24 `mus_Boss_Battle_1a` (`Audio_Create:1854-1857`) | ogg present (as the generic boss theme) |
| `_Ganon2` battle | sound 25 `mus_Shadow_Link_1a` (:1902-1905) | **missing** |
| `_Ganon3` battle | 208 `mus_Ganon_Battle1_Body` + intro 207 (:1945-1948) | **missing** |
| `_GameClear` | 27 `mus_Victory_Fanfare_1a` (:2380-2382) | **missing** |
| `_WakeZelda` (GameEnd) | present as `mus_Wake_Zelda_1a.ogg` | ok |
| `SND_BOSS_ROAR` | 145 `snd_Z1_Boss_Roar_1a` | **missing** |
| combos | `aud_play_combo1(7/11/12/13/15/19)` | port combo coverage TBD |
| misc | `_WalkWater01/02`, `_BridgeCrumble`, `_BlockBreak`, `_Cast_Spell`, `_StrikeEnemy`, `_EnemyDeath`, `_Boss_Explode`, `_HitShield`, `_ElevatorMove`, `_Stab`, `_GannonLaugh` (port currently plays this on kill — GM does NOT use it in this chain; it's a theme registered at `Audio_Create:139`) | mostly present |

### 7.3 Screen/palette effects

- Summon: bg→black, BGR4 row rebuild, body strobe BGR4↔MOB_RED
  (`Ganon1_update.gml:184-207`).
- Ganon2: PI_MOB_PUR row rebuilds (EnergyBall at init2:19-23; skull flicker
  at POST_BATTLE2 :126-129); PI_MOB_ORG → `PAL_MOB_SET3` for Ganon3
  (init2:18).
- ProjRain sky strobe C_RED4/C_ORG4 (§5.6). Boss death flash at cue 104 on
  `Flash_Pal/Bgr/SpellFlash_PC` timers; screenshake ramps
  (`inRange(timer,8,64)` → strength 3/2).

---

## 8. The GameEnd handoff (summary — credits are a separate slice)

- `_PalcH_22`'s mid exit destination is **dynamic**: `dm_rm["GameEnd1B_TO_
  EXIT_NAME"] + "_goto_reen"` → falls back to `GameEnd1B_RM_NAME + EXM0`
  (`rm_data_init_Palc_H.gml:287-290`). Both keys are authored in West Hyrule:
  `GameEnd1B_TO_EXIT_NAME` = the second mid-door of `_WestA_00`
  (`rm_data_init_West_A.gml:40`), `GameEnd1B_RM_NAME` = **`_WestA_3B`
  (rm 59, "North Castle", music `_WakeZelda`)** (`:1196`), and the
  `_goto_reen` override routes into rm 59's own mid door (`:1214`).
- So: Ganon3's EXIT_RM walks the player through the door → scene transition
  drops him in North Castle with `g.game_end_state = 1`.
- **`Cutscene_GameEnd_1B`** (obj 288, spawned in `_WestA_3B` via
  `data_spawn_cutscene(288,…)` `:1197`) runs the ending: destroys the HUD,
  curtain reveal, Zelda wakes (`Zelda_init2.gml:2` gates Zelda's behavior on
  this room), kiss, **credits (`SUB_STATE_CRDT_*`), Triforce tableau, replay/
  reset** (`Cutscene_GameEnd_1B_init.gml:9-29`, 310+600 lines — port as its
  own slice).
- **`Cutscene_GameEnd_1A`** (obj 287, in `_WestA_00`): the approach — PC
  holds the Triforce overhead (behavior_HOLD_ITEM5), hp/mp refilled,
  `_WakeZelda` (or `_WakeZelda02` on quest ≥ 2) starts
  (`Cutscene_GameEnd_1A_init.gml`, `_update.gml:1-80`). It self-destructs if
  `g.game_end_state` is not set (:1-4) — the flag is the interlock.
- Quest-2 nuance: `Audio_Room_Start.gml:38` special-cases the rm-59 music on
  `f.quest_num >= 2`. Quest 2 is out of scope (DEFERRED.md), keep the flag
  plumbing but only the quest-1 path.

---

## 9. Current-port gap list (`godot/scripts/boss_ganon.gd`, `main.gd:2411-2420`)

The port's single `BossGanon` (24 hp skull with teleport + fireballs) stands
in for all three ids. Its deviations from GM, for the record:
- Uses `director.frame_gate` camera seal + start ceremony — GM Ganon has
  **no gate, no camera pin, no standard boss frame** (§0.6).
- Sword-POWER damage (`Player.sword_power()`) — GM is hit-count based (§0.5).
- Awards 900 XP + `_GannonLaugh` — GM: XP row is 1000 and likely unpaid;
  no laugh in the chain (§7.2).
- Teleport-on-hit, sine drift, spear-type fireballs — none of these are GM
  mechanics for any form.
- Runs the standard 127/255 director death ceremony — GM Ganon2/3 have their
  own explosion sequences (with the shared flash cue 104), Ganon1 has none.
- `probe_enemy_ai.gd:2130-2140` pins the current stand-in ("hp 24, no gate")
  — these pins must be rewritten per phase below (change-control: probe
  literal changes need the plan-doc citation trail).

Data fixes needed: `combat.json` hp_idx 6→(document 31/255 but note the init
overrides); `spawns.json` Ganon1 x=−768 (broken ev() of `clm1−clms3`,
true 224 — or better, derive at runtime like GM).

---

## 10. Phased port proposal (probe-gated)

General wiring for all phases: split `main.gd:2411` into three classes
(`boss_ganon1.gd`, `boss_ganon2.gd`, `boss_ganon3.gd`), keep them Node2D
bosses (per BOSS_CHAIN_PLAN Phase-7 status) but **without** ArenaGate/camera
seal; add a tiny `GanonChain` helper (or SaveGame keys) for the three quest
flags: `_Has_Reached_GanonN`, `get_defeated_dk()+dk_spawn`,
`Fought/Battle_Count`, `Ganon3_Phase02`, `_Bottle01_State`.

**Phase 1 — chain skeleton + vitals + data (M).**
New: `boss_ganon1/2/3.gd` skeletons (spawn placement per §1's init2 rules),
spawn dispatch by id 37/38/39 + `_Phase` extra, quest-flag plumbing,
Ganon1 spawn-x runtime derivation, tile-mutation service check (door blocks +
floor tiles + wall-eating all need runtime `tile_change_1a` equivalents —
verify TileWorld supports solid-flag flips; the bridge-crumble dg_tile_anim
subsystem from Round 4 is the closest precedent).
Probes: spawn-row presence for all 4 scenes; flag round-trip
(G1 defeated → G1 re-entry routes to floor-removal; G2 defeated → parked;
Phase02 consumed after rm-21 crossing). Soaks: PalcH_064/032/033/255 load.
GML cites: §1, §0.2-0.4.

**Phase 2 — Ganon1 (L).**
Summon ritual FSM (bottle/blood/palette strobe/rise/door — §3.2), battle FSM
(ATTACK1/2 + DECIDE — §3.3), Flame1 drops, Collision_VER-3 body push +
one-way toggling + battle_2a damage rule, the 3-layer floor grid with the
Defeated trigger, pit fall chain into PalcH_032, REMOVE_FLOOR re-entry path.
Art: Moai_1a, bottle set (509-513, 516-523), Crystal slot 18, Aura_2a (3).
Probes: floor-layer literals (5/4/3 HPs; crack at 1; Ground_y drop 16),
thomp damage gate `vspd ≥ 72`, hspd tiers 16/48/80/96, jump vspd 206,
charge caps 32/96, DECIDE 85/25 branches, door block count formula,
summon gate (BOTTLE bit 0x200000 + SUMMON 256). Soak: scripted playthrough of
PalcH_064 with forced thomps (bot or --force), verify fall-through lands in
PalcH_032.

**Phase 3 — Ganon2 (L).**
Advance accumulator (32..72 sub-px by hp), wall-tile eating + SpStA pops,
crystal position/fade machine + 4×5 grid, slot projectiles (SpikeBall1 ver 2 /
Flame2 / Rock1 with the exact speed bytes §4.3), 4×6 crystal hurtbox
hit-latch, crush damage (max-hearts / half), death ceremony
(explosion cues §4.4), slime+crystal hand-off hop-out.
Art: Ganon_Form2_1a + Face1a, Slime_Body1_Large sets (127-134), slot 18.
Audio: `mus_Shadow_Link_1a` via extract_music.py.
Probes: hp 9; advance rate at hp 9 vs 1 (32/256 vs 72/256 px/f); crystal
timers 64/255/16/40; projectile speed bytes (−32/±32, 224/252, 224);
crush = get_stat_max vs half; LEFT_WALL_XR derivation. Soak: PalcH_032
end-to-end (enter from pit, kill crystal 9 hits, watch slime leave right).

**Phase 4 — Ganon3 + skull (XL).**
Phase02 chase cameo (rm 33); Phase00 intro + door; the rounds model
(3×[8,8,6,8] grid + refill penalty), skull free-flight
(speeds 48/64, bounce, round-3 randomization, homing merge at 112), skull HB
10×16 r8 + hit rebound rules, Attack2 hop + apex Flame2, Attack3 cast +
ProjRain subsystem (16 rocks, shield/body, sky strobe, damage 12), Attack4
wall-cling (rotation + lean HBs 99/100) + 6 px/f cross, fire grid (ignite/
spread/shake-off/coverage-6 emerge), spell hooks (THUNDER 128 freeze,
ENIGMA 64 Bot ejection), Boss_HPBar (dl_HP_DEFAULT read), contact source
switching (skull vs body).
Art: Mouth2a (345), Aura_3a_1 (6), slime sets if not done in P3, Rock1.
Audio: `mus_Ganon_Battle1_Body/_Intro`, `snd_Z1_Boss_Roar_1a`.
Probes: rounds arithmetic (24/3, refill max(cur, 4), emerge counter 8→3),
skull speed grid {32,48,64} init + battle speeds 48/64/112, timeout literals
384/768, ProjRain literals (16f cadence, dx −1..−2, dmg 12, DUR 256/512),
fire literals (64f burn, coverage 6, corner cells −1), THUNDER/ENIGMA hooks.
Soak: PalcH_033 crossing + PalcH_255 full fight with forced spells.

**Phase 5 — death/fanfare/GameEnd handoff + polish (M).**
Ganon2/Ganon3 bespoke explosion ceremonies (cues table §4.4/§5.7 — reuse the
director's shower plumbing but with the Ganon constants), `_GameClear`
fanfare state machine + failsafe, EXIT_RM forced mid-door leave +
`game_end_state`, the dynamic exit destination (WestA_3B), and a minimal
GameEnd stub (arrive at North Castle, `_WakeZelda` plays, Zelda present —
full Cutscene_GameEnd_1A/1B/credits as a SEPARATE follow-up slice; put it in
DEFERRED.md with pointers to `Cutscene_GameEnd_1A_init/update`,
`Cutscene_GameEnd_1B_init/update`, obj 287/288 spawns
`rm_data_init_West_A.gml:30,1197`).
Probes: flash cue 104, fanfare failsafe formula, exit_leave targeting
EXIT_DIR_MID, game_end_state set. Soak: kill Ganon3 → door walk → land in
WestA_3B with `_WakeZelda` playing.

Retire `boss_ganon.gd` and its probe pins at the end of Phase 4 (the
single-form stand-in stays live until then so PalcH remains playable between
waves).

---

*Researched 2026-07-10. Sources: `extracted/code/` (all `gml_Script_Ganon*`,
`Boss_*`, `draw_skull_1a`, `data_go_*`, `init_data_hp/xp`,
`init_body_hb_data`, `init_cs_points_data`, `GameObject_create*`,
`GOB_body_collide_pc_sword`, `SpawnByStab_*`, `update_Flame1/2`,
`Ganon3_*` subsystems, `Cutscene_GameEnd_*`, `Audio_Create`,
`rm_data_init_Palc_H`, `rm_data_init_West_A`), `extracted/meta/`
(objects_order, sprites_order, sprites.json BY NAME, sounds.json,
scripts_index), `godot/` (boss_ganon.gd, boss_director.gd, main.gd,
data/spawns.json, data/combat.json, data/rm_tile_data/PalcH,
assets/enemies, assets/music, tests/probe_enemy_ai.gd).*
