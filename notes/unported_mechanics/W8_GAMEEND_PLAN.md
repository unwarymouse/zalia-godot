# W8 — GameEnd / credits: the finishable game

Wave W8 of notes/MEGA_SLATE_PLAN.md. USER SCOPE RULING (2026-07-10): the
QUEST-1 path ships first — in GM, quest 1 ends at ShadowBoss → the Triforce
ceremony (`Cutscene_ShadowBoss_2`), then `_WestA_00` (`Cutscene_GameEnd_1A`,
Zelda wakes) → `_WestA_3B` (`Cutscene_GameEnd_1B`, kiss/THE END/credits/
Triforce tableau → title). The Ganon chain (quest-2 super-ending) hands off
into the SAME `_WestA_3B` cutscene via `game_end_state` (W7 armed it).

All GML cites re-read 2026-07-10 against the current extraction.

---

## 0. The authored chain (rooms, spawns, exits)

| room | tile | what | cite |
|---|---|---|---|
| `_PalcG_36` | PalcG_064 (1024×512) | NPC_A 146 v1 (the Triforce Keeper, dlg `09_11_`) at (728,352); ShadowLonk01 35 v1 PRXM at (576,432) `_Arena_x200`(=512); `data_spawn_cutscene(285)` = Cutscene_ShadowBoss_1; **EXM0 → `_WestA_0000`** | `rm_data_init_Palc_G.gml:1400-1417` |
| `_WestA_00` | WestA_000 (768×256) | `data_spawn_cutscene(287)` = GameEnd_1A; 2 torches x0±36−4; **Zelda 150 v1 (asleep) at (368,128)**, Zelda v2 at (400,136) [quest≥2 only, `Zelda_init2.gml:2-9`]; ItmC5 188 quest-2; EXM0 self-reen `_WestA_0000`; **EXM1 → `"3B"+EXM0` = `_WestA_3B00`** (`GameEnd1B_TO_EXIT_NAME`) | `rm_data_init_West_A.gml:23-47` |
| `_WestA_3B` | WestA_059 (1024×512) | music `_WakeZelda`; `GameEnd1B_RM_NAME`; `data_spawn_cutscene(288)` = GameEnd_1B; 4 torches PI_BGR4; **Zelda 150 v1 at (x0+8,y6) = (520,439)** dlg `0Z_00_`; EXM0 → `_WestA_0000` (+`_goto_reen` override routing arrivals into this door) | `rm_data_init_West_A.gml:1194-1217` |

- `rm_w_`/`x0` convention: `rm_w_ = rm_w >> 1` (`g_Room_Start.gml:326`,
  `set_rm_data.gml:332`), `x0 = rm_w_` (`set_rm_data.gml:359`). GM view is
  512 wide; `viewW_() = viewW() >> 1 = 256` (`gml_Script_viewW_.gml`).
- Port data state: `spawns.json rooms` records for all three rooms are correct
  (incl. `_WestA_0001 goto _WestA_3B00` — the extractor already resolved the
  `dm_rm` indirection). Two riders, report-only:
  1. `tiles["WestA_000"]` is owned by `_MazIs_C0` (rm 192 "the Basement",
     `rm_data_init_MazIs_A.gml:422` uses the same `_Tile_WestA_000`) — direct
     `--scene WestA_000` boots bind the wrong room; travels bind `_WestA_00`
     correctly (rooms[...] has its own spawns list, main.gd:2910-2913).
     Same collision gives music.json `WestA_000 → _Basement01` (GM
     `_Overworld_Standard`); 1A stops music at init so it never plays.
  2. `_WestA_3B00`'s stored exit x/spawn_x = 30/31; GM-true = 62/63
     (`clm3 = (x0−8)>>3 = 63` with x0 = 512, `rm_data_init_West_A.gml:1211-1213`
     — the extractor evaluated x0 = 256). Harmless for W8 (1B teleports the
     actors on its 2nd frame; spawn ROW y=55 is correct), noted for extractor-v2.

## 1. Trigger — how the ceremony knows the Shadow fell

GM: the killing fall ends with `GOB_update_data_defeated(id)` + `state = 0`
(`ShadowBoss_update.gml:39-44`); that writes 4 `dm_quests` keys, the last =
`get_defeated_dk() + dk_spawn` = `_File_Quest01_Defeated__PalcG_36_PRXM00`
(`GOB_update_data_defeated.gml`, `get_defeated_dk.gml`). The cutscene polls
exactly that key every frame (`Cutscene_ShadowBoss_update_1a.gml:8-14`).

Port: R1's `boss_shadowlonk.gd` death block (:150-159) calls
`get_parent().record_kill(spawn_idx, respawn_type)` + frees — no persistent
key ("the post-fight cutscene owns what follows", header :28). W8 writes the
defeated key from **main.record_kill** (shared death bookkeeping — GM's
equivalent is a global helper, not boss-local logic), keyed on the ShadowLonk
spawn in `_PalcG_36`. Optional in-file patch reported for the R1 owner.

## 2. Cutscene_ShadowBoss_2 — the quest-1 Triforce ceremony

Source: `Cutscene_ShadowBoss_2_update.gml` (483 lines; quest-1 ladder =
BATTLE1→POST_BATTLE1→WALK_PC→REVEAL_TK→HOLD_TRIFORCE→DONE), `_init.gml`
(TK_OBJ=146 BOSS_OBJ=35 via `Cutscene_ShadowBoss_init.gml`; TRIFORCE_SPR 479),
`_draw.gml` (quest-1: triforce above the PC). `g.cutscene_timer` decrements
once per frame in `cutscene_update.gml:9-12` (g_Step). Quest-2 branches
(REVEAL_SB/FILL_BOTTLE1-7/HOLD_BOTTLE) are OUT (DEFERRED, user ruling).

| state | gate | actions (quest 1) | cite (update.gml) |
|---|---|---|---|
| every frame | — | `if !ARENA_X: ARENA_X = boss.arena_x` (512); `triforce_pal_update()` | :5-18 |
| BATTLE1 | defeated key set | `_Cast_Spell`; stop music; `can_play_boss_music=0`; Flash_Pal/Bgr/PC = **47**; timer=**63**; part=1; cutscene=1 | :21-37 |
| POST_BATTLE1 | Flash_Bgr==1 | restore pal; boss row → (GRY1,GRY4,BLK1,BLK1) [no quest-1 consumer — boss gone; SKIP w/ cite]; **BackgroundColor_scene = C_BLK1** | :38-45 |
| | timer==0 && pc grounded | clip-correct, hspd=0, pc_lock; `QuestTimer_state=2` (freeze display); timer=**128** | :46-62 |
| WALK_PC | while timer | force IDLE (unless CROUCH) | :64-72 |
| | timer==0 | WalkTo x=ARENA_X (512) hspd_max **16** (1 px/f) | :73-85 |
| | pc.x==512 | face right (xScale=1); **TK teleported to (pc.x+24, GROUND_Y−hh_)**; timer = **212 + g.timer_b** (0..20 jitter, 21-frame slow clock `update_game_timers.gml:1-4`, `timer_b_DURATION1=20` g_Create:234) | :86-110 |
| REVEAL_TK | window | CUE1=**3**, CUE2=**67**; timer∈[3,129]: timer≥68 → TK visible on `counter1&1` only (blink-in); timer≤67 → solid + **tri_can_draw=2** (triforce overhead: +2·xScale, −hh) | :112-133 |
| | timer<3 | Flash trio = **64**; **`g.timer_b1 = 21`** (decrements on timer_b wrap → ≈ 21×21 = 441-frame hold); stop music; **play `_GameClear`** (sound 27 mus_Victory_Fanfare_1a, `Audio_Create.gml:2380-2382`); → HOLD_TRIFORCE | :134-157 |
| HOLD_TRIFORCE | every frame | pc.xScale=1; TK `counter++` & animates (`counter&24` idle/move flip, `NPC_A_udp.gml`); pc_lock; **triforce_can_draw=1** (draw spr 479 at pc.drawX, drawY−hh_−8, strobing); **PC behavior_HOLD_ITEM4 = skin col 13** (`PC_init.gml:60`); arm StatRestore hp+mp = max(255, MAX) (`update_stat_restore.gml`: +2 hp odd frames / +2 mp even, `_CursorSpellMenu` while active) | :175-199 |
| | timer_b1==0 | find exit `(exitNum & 240) == EXIT_DIR_MID(0)` → `exit_leave`; cutscene_part=0; **`game_end_state=1`**; QuestTimer_state=0; → DONE | :200-216 |
| DONE | exit_leave==-4 | (re-entry replay) → WALK_PC. Re-entry path: `Cutscene_ShadowBoss_1_init.gml:22-33` spawns SB2 pre-DONE with **ARENA_X = g.rm_w_ = 512** when the key is already set | :218-225 |

- `triforce_pal_update.gml`: palette at triforce_pi cycles `p.dg_pal_seq` row 0
  col `(counter1>>2)&3` = slots (W,R,B,G) ← (WHT1,ORG3,WHT1,BLK1) /(…ORG2…)
  /(…ORG1…)×2 (`p_init.gml:1042-1049`) — a 4f orange pulse. Port hex (BGR→RGB):
  ORG3 #C84C0C, ORG2 #FC9838, ORG1 #FCD8A8, WHT1 #FCFCFC, BLK1 #010101.
- Port shape: `cutscene_shadowboss2.gd`, room-keyed spawn in
  `_populate_spawns` (`_EastA_59` CutsceneWaterfall precedent, main.gd:2946).
  PC poses via lock + composite overlay (player.gd is fenced and its Behavior
  enum lacks col 13): hide the Player node, draw the skin composite col 13
  with `player.material` (recipe = ShadowBoss_draw's own `draw_pc_skin` copy,
  boss_shadowlonk.gd:266-282 — the GM cutscene itself draws PC composites,
  `Cutscene_ShadowBoss_2_draw.gml:12`). WalkTo = manual 1 px/f + WALK1-3
  column cycle (GM WalkTo_hspd_max 16; port entry-walk is 1.5 px/f — too fast).
  TK visuals from WALK_PC on = cutscene-drawn Triforce_Keeper_1a/1b composite
  (real NPC node hidden; its townsfolk-letter art is an R2-lane gap, patch
  reported). Camera stays pinned centre 512 (GM view_lock_boss persists
  through the ceremony — `Cutscene_ShadowBoss_1_update.gml:63-66` set it and
  quest-1 never clears it) via a new main.gd cutscene cam pin.
- Flash primitive: port `screen_flash()` is fixed 32f (W5/W7 accepted
  deviation) — extend with a frames arg (main.gd is W8-owned) so 47/64 are
  exact; `player.spell_flash_timer` set directly for the PC strobe.

## 3. Cutscene_GameEnd_1A — `_WestA_00`, Zelda wakes

Source: `Cutscene_GameEnd_1A_init.gml` (23), `_update.gml` (151), `_draw.gml`,
`_end.gml`. `DUR1 = 95` (`Cutscene_init_vars.gml`). Interlock: init
self-destructs when `!g.game_end_state` (:1-4) — a normal new-game visit shows
sleeping Zelda, no cutscene.

| part | gate | actions | cite (update.gml) |
|---|---|---|---|
| init | game_end_state | HUD destroyed; music stopped + intr/body=0; TRIFORCE 479 pi=PI_MOB_PUR; 3×3 grid; **f.hp/f.mp = max (instant)** | init:1-23 |
| every frame | — | pc_lock; xScale=1; **behavior_HOLD_ITEM5 = skin col 14** (`PC_init.gml:64`); `triforce_pal_update`; Zelda xScale=1 | :5-15 |
| 0 | — | 3 triforce sprites at (pc.spawn_xl+ww_, pc.spawn_yt−8) [the door]; stop music; timer=95 | :18-35 |
| 1 | timer==0 | play **`_WakeZelda`** (loop, PRIORITY_TOP; quest≥2 `_WakeZelda02` OUT); timer=95 | :38-56 |
| 2 | timer==0 | every 8f: piece2 x−1, piece1 x+1, piece0 y−1; every 32f while piece1.y > pc.yt−28: all y−1; **exit when \|pc.x − piece1.x\| ≥ 76** (≈608f); timer=95 | :57-87 |
| 3 | timer==0 | Flash trio = **96** + `_Cast_Spell` | :88-99 |
| 4 | flash done && timer==0 | timer=95 | :100-111 |
| 5 | timer==0 | **Zelda sub_state = WAKE** (spr 407 sits up); timer=95 | :112-123 |
| 6 | timer==0 | timer=95 | :124-131 |
| 7 | timer==0 | force exit **exitNum == 1** (EXM1 → `_WestA_3B00`); HoldItem_timer=0; part=0 | :132-150 |

Draw: 3× triforce at grid positions, `p.triforce_pi` strobe; cutscene depth
just in front of Zelda (`_draw.gml:1-11`).

Zelda actor (new `zelda.gd`, port of `Zelda_init2/update/udp/draw`):
sprites 406 Asleep / 407 Awake / 408 Talk / 410 Pose_3a (`Zelda_init2.gml:11-15`),
palette `GO_init_palidx(PI_BGR3)` (:16); ver-2 self-frees in quest 1 unless in
`GameEnd1B_RM_NAME` (:2-9); SLEP state clanks the sword (collide → `cs|32` +
`PC_set_bounce`, `Zelda_update.gml:41-52`); KISS/TALK draw_yoff=1
(`Zelda_udp.gml`).

## 4. Cutscene_GameEnd_1B — `_WestA_3B`: kiss, THE END, credits, tableau

Source: `Cutscene_GameEnd_1B_init.gml` (310 — sub-state enum :9-28, curtain
:30-47, credits palettes :54-80, DURs :81-88, **the credits table :89-307**),
`_update.gml` (600), `_update_1a.gml` (curtain machine), `_draw.gml`,
`Zelda_update_talk_sound.gml` (the `_FairyFly` type-out warble,
`aud_play_fairy1.gml`). Room music `_WakeZelda` plays from room start.

Ladder (all waits = DUR1 95 unless noted; `g.cutscene_part` axis):

| state | actions | cite (update.gml) |
|---|---|---|
| INIT_1A | view_lock_rm 15; **camera left = rm_w_ − viewW_()** (centre = 512); GROUND_Y/CEILNG_Y scans at viewXC; curtain per-column state from the authored **CURTAINS layer** art at (start_row−2) (pillar flag 1+(tsrc&1)); CURTAIN_CLMS = viewW()>>3 = **64** cols from CLM (rm_w_>>3)−32 = 32 (px 256..768 — the full GM view) | :26-99, init:30-47 |
| INIT_2A | can_draw_L_and_Z=1; **Zelda at (rm_w_+8, y)=(520,439) xScale −1, PC at 504 xScale 1**; Zelda TALK1; cucco branch OUT | :100-126 |
| DLOG_1A | open dialogue **`0Z_00_` ver A** = "YOU SAVED<HYRULE AND<YOU ARE A<REAL HERO!" (skip NONE), source Zelda, box depth → 0 (front); timer=4 | :127-145 |
| DLOG_1B | wait type-out (`writ_char_pos` + `Zelda_update_talk_sound` — `_FairyFly` keepalive on odd visible chars) | :146-161 |
| CURT_1B | **curtain falls** `_1a(3=every 8f, +1, end_pad 2)` — stops 2 rows above ground (feet visible) | :162-173 |
| KISS_1A | both step **4px** toward each other (pc 508, Zelda 516); Zelda KISS | :174-191 |
| OTHR_1A | wait | :192-199 |
| OTHR_1B | **THE_END_can_draw=1**; stop music; **play `_Credits`** (sound 36 mus_End_Credits_1a, `Audio_Create.gml:2502-2504`; default set has no intro → `_will_loop` defaults TRUE → loops) | :200-232 |
| CURT_2A | wait (THE END shows) | :233-241 |
| CURT_2B | curtain falls fully (end_pad 0) → close dialogue (`menu_state=CLOS1`); **can_draw_L_and_Z=0** | :242-256 |
| CURT_3A | trim curtain to the contiguous middle span (centre-out scan per half); box depth restore | :257-287 |
| CURT_3B | **curtain rises** `_1a(3, −1, 4)` (erases; leaves the middle pelmet); timer=95+2 | :288-300 |
| CRDT_1A | staff pal = PAL1; row0 = [idx 1, step 0, dur 7, hdr 1] | :301-312 |
| CRDT_1B | the 12-step credit machine (below) | :313-418 |
| TRIF_1A | wait 32 → **triforce_can_draw=1** (tableau); timer=8 | :419-428 |
| RPLY_1A | wait; then **Pause (START)** → quest-2 new-game+ init [PARKED — out of scope] or **Magic (SELECT)** → no save; both: stop music, QuestTimer off, `spawn_data_set_default`; timer=95 | :429-565 |
| RSET_1A | clear-color black; wait → **`goto_title_rm()`** | :566-574 |
| tail | while can_draw_L_and_Z: PC **behavior_POSE1 = skin col 15** (`PC_init.gml:65`) xScale 1; Zelda z in front of PC | :576-600 |

Credit machine (CRDT_1B): per credit, step timer counts down; steps 1-4 =
title color ladder (8f each; step 4 holds **176f** = CREDITS_DUR1 192−16),
steps 5-8 = names ladder (8f; hold 176 at 8), steps 9-11 = fade-out (8f),
step 12 = next credit (header dur 7 = CREDITS_DUR3). Header text toggles at
group boundaries (row3 parity, :323-326 + :381-384). idx==COUNT−2 hides the
header; idx==COUNT−1 → end. **Pause skips** (allowed when idx>1 or step≥9)
→ white pals → tableau shows the LAST card ("THANKS A MILLION! / START - 2ND
QUEST / SELECT - DO NOT SAVE"). **CREDITS_COUNT1 = 24** (the authored table:
zero row + 14 fan/patron rows + 8 staff rows + the thanks card, init:89-307).

Color ladders (GM `change_pal` on the text palettes; port = UIFont color per
step; the port font is single-color so slot-0 face carries the ladder —
documented simplification): title PNK4 #A80010 → PNK3 #E40058 → PNK2 #FC74B4
→ WHT1; names BLU4 #0000A8 → VLT3 #2038EC → VLT2 #5C94FC → WHT1; header
white (STAF_PAL1 face WHT1). (BGR ints `p_init.gml:49-83` → RGB.)

Draw (`_draw.gml`): THE END at (rm_w_−44, GROUND_Y−13) / (rm_w_+18, same)
[X1 = rm_w_−32−12; X2 = rm_w_+32−12−2]; header centred at GROUND_Y−138
(last card −148); title at CLM2<<3 (CLM2 = (viewXC>>3)−5−4+1 = 56 → 448),
+24 y (last +32); names at CLM1<<3 −20 (CLM1 = 59 → 472; last −40+32),
+16 pitch, centred when the row's col-6 flag; tableau = 3× triforce at
(viewXC−16+8(i+1), GROUND_Y−132, middle −16 higher) + "-CLEAR QUEST TIME-"
centred at GROUND_Y−48 + `QuestTimer_text` below (+8+4).

Curtain machine (`_update_1a.gml`): every 8f (arg0 3), tail frame cycles
tsrc list [108, 122, 124, 126, 110] TS 7 pairs (tsrc, tsrc+1); on frame-wrap
the body row (tsrc 108/109) is stamped and the write row advances ±1; falling
stops per column at ground−end_pad; rising erases to ceil+end_pad. Port: the
cutscene node DRAWS the curtain state (no TileWorld writes — the port's
runtime tile layer sits under actors; the curtain must cover Link+Zelda).
Art: the room's `FG0201. CURTAINS` TileMapLayer's tileset texture
(ts_Man_made_7a_WRB; pillar flags read from its authored cells via
`get_cell_atlas_coords`).

QuestTimer: GM accumulates `QuestTimer_time += delta_time` (μs) while
state==1, gameplay rooms, not paused, `!game_end_state`
(`update_QuestTimer.gml:1-9`); persisted as save key
`"_Quest" + hex(quest_num) + "_Duration"` (`file_save.gml:63`,
`file_load.gml:23-24` restores + state=1). Port (new): Main accumulates
1_000_000/60 μs per gameplay frame (fixed-step determinism vs GM wall-clock —
documented deviation), SaveGame persists `_Quest01_Duration`; text H:MM:SS
(GM zero-pads M/S to 2).

## 5. Ganon3 handoff receiver (quest-2 super-ending, reachability gated)

W7 seam: `boss_ganon3.gd::_ss_exit_rm` forces the mid door with
`goto _WestA_3B00`, sets `main.game_end_state = 1`, and **clears pc_lock**
(documented deviation). GM keeps the PC locked (`Ganon3_update.gml:568-591`
never clears it; 1B re-asserts every frame, `Cutscene_GameEnd_1B_update:6`).
W8: 1B asserts pc_lock from its first tick (covers the port gap to 1 frame);
the exact 2-line boss_ganon3.gd patch (delete the clear) is REPORTED (file
fenced to W7's owner). Arrival at `_WestA_3B` builds 1B from the room-keyed
spawn — the same cutscene quest-1 uses; `GameEnd_1B_init.gml:29` forces
`g.game_end_state = 1` itself, so the receiver is entry-order-proof.

## 6. Port implementation map

| piece | file | notes |
|---|---|---|
| Zelda actor | `godot/scripts/zelda.gd` (NEW) | §3; sprites 404-410 land via extract_sprites.py literal-path scan |
| SB2 ceremony | `godot/scripts/cutscene_shadowboss2.gd` (NEW) | §2 |
| GameEnd 1A | `godot/scripts/cutscene_gameend_1a.gd` (NEW) | §3 |
| GameEnd 1B + credits | `godot/scripts/cutscene_gameend_1b.gd` (NEW) | §4 |
| dispatch + glue | `godot/scripts/main.gd` | Zelda spawn branch; room-keyed cutscene spawns (`_PalcG_36`/`_WestA_00`/`_WestA_3B`); defeated-key write in record_kill (§1); `cutscene_active` (blocks the pause menu — GM update_menus cutscene gate — and keeps cutscenes ticking while the dialogue box is open, GM g_Step order: `cutscene_update` :? runs above the dialogue dispatch); cutscene camera pin; `screen_flash(frames)`; QuestTimer accumulation |
| save keys | `godot/services/save_game.gd`-equivalent | `_Quest01_Duration` (additive); defeated key via the existing quest-key API |
| `_Credits` music row | `scripts/extract_music.py` CODE_TRIGGERED + rerun | +1 themes row (diff-gated); ogg copy to assets/music (W2 location-copy mechanism) |
| art | `scripts/extract_sprites.py` rerun | Zelda 406/407/408/410, TK 404/405 (spr 479 Triforce + 525 1x1_WHT already shipped) |
| pins | `tests/probe_palace.gd` (ge_ prefix), `tests/probe_ui.gd` | §7 |

Reported patches (fenced files): boss_ganon3.gd pc_lock clear removal (§5);
optional boss_shadowlonk.gd in-file defeated-key write (§1); optional npc.gd
NPC_A ver-1 Triforce-Keeper art (pre-fight fidelity, R2 lane).

## 7. Probe pins (literals from GML, cited above)

probe_palace `ge_`: defeated-key name; SB2 ladder literals (flash 47, timer
63, wait 128, walk 1px/f→512, TK +24, reveal 212 base + CUE 3/67/129 window,
flash 64, hold = timer_b1 21 on the 21f wrap clock, HOLD col 13, restore arm
max(255,·), mid-exit num&240==0, game_end_state 1, QuestTimer 2→0, re-entry
replay ARENA_X 512); 1A ladder (DUR1 95, spread 8/32, exit ≥76, flash 96,
col 14, forced exitNum 1, instant hp/mp refill); 1B ladder (curtain 64 cols
@ CLM 32, end pads 2/0/4, kiss step 4, credits COUNT 24 + DURs 176/8/7,
skip gate idx>1||step≥9, POSE1 col 15, Zelda spots 520/504, camera centre
512); receiver (WestA_3B00 goto row intact, 1B pc_lock frame-1, arrival
spawns 1B once).
probe_ui `ge_`: dialogue 0Z_00_ raw text + skip NONE; `_Credits` theme row
(loop, file); `_WakeZelda` room row WestA_059; credits color ladder hexes;
THE END / tableau draw offsets; HUD hidden during game-end; quest-timer
H:MM:SS format + persistence key.

## 8. Deviations / deferrals (→ DEFERRED.md via report)

- Quest-2 branches of SB2 (bottle fill) and RPLY's 2ND-QUEST save init:
  PARKED (user scope ruling; SELECT path = the shipped exit; START behaves
  like SELECT until quest-2 lite).
- Cutscene_ShadowBoss_1 (the pre-fight materialization intro, obj 285):
  NOT in W8's deliverables; R1's director seal covers the fight start.
  Pointers: `Cutscene_ShadowBoss_1_update.gml` (camera latch :35-66, boss
  moulds out of the PC :120-160).
- Port font is single-color → credit palette ladders ride the face slot only.
- QuestTimer accumulates fixed 1/60s per frame vs GM wall-clock delta_time.
- Flash primitive: exact frame counts now passed to screen_flash; the port's
  strobe pattern itself stays the W5-accepted 4-color cycle.
- The `Zelda_Hint` rando NPC (Zelda_init2:30-36) and cucco branches: OUT.

## STATUS

- research: DONE (2026-07-10)
- plan: THIS DOC
- quest-1 ceremony (SB2): DONE — cutscene_shadowboss2.gd + the record_kill
  defeat-key write; re-entry replay included
- credits/1B (+1A): DONE — cutscene_gameend_1a.gd / cutscene_gameend_1b.gd /
  zelda.gd; `_Credits` music row shipped via extract_music CODE_TRIGGERED;
  quest clock (Main accumulation + SaveGame `_Quest01_Duration`)
- Ganon3 receiver: DONE — 1B self-arms game_end_state (init:29) + pc_lock
  from frame 1; the boss_ganon3.gd pc_lock-clear removal is a REPORTED patch
  (file fenced to W7's owner)
- verification: DONE (2026-07-10) — 68 ge_ OK pins in probe_palace + 17 in
  probe_ui; suite 7/7 + probe_batch4 green, 0 SCRIPT ERRORs. Soaks:
  `--scene=PalcG_064 --play --frames=3600 --gameend-kill=180` runs the whole
  quest-1 ending hands-off (TRAVEL PalcG_064→WestA_000 via `_WestA_0000`,
  then →WestA_059 via `_WestA_3B00`; final pc = the post-kiss (500,439));
  WestA_059 direct arrival 900f + 14000f full natural credits roll clean;
  TownA_000 600f / PalcG_064-duel-intact 900f / WestA_000-direct 300f
  regressions clean. (The RPLY→title press is probe-covered; soaks cannot
  inject the Pause key.)
