# OTHER-page consumers + S4/S5 host-system threads (tasks #208 + #209)

Session 40g (2026-07-18). Read passes: two Opus agents (reports:
scratchpad read_208.md / read_209.md), leader-verified against the GML on
every load-bearing claim below. GML cites = `extracted/code/gml_Script_*.gml`
line numbers per the Read tool. Rule of the house: boxes tick only when the
work is DONE and verified.

Shared plumbing fact (both tasks): the three OTHER settings live in the
slot's `_Save_File_Settings` (written at register,
`FileSelect_Rando_get_rando_settings:65-67`) and load UNCONDITIONALLY into
`global.dm_save_file_settings` (`file_load.gml:66-75`) — they apply on
NON-rando files too. Port mirror: `SaveGame.file_settings` read via
`SaveGame.setting(key, def)` (save_game.gd:45-46). Consumers must NOT gate
on a rando overlay.

---

## P1 — `_ForceQuitPenalty` + the QuitAppMenu (task #208a)

GM ground truth (update_QuitAppMenu.gml, QuitAppMenu_Create/_Draw/_udp/
_trigger_open.gml — all read in full):

- Per-frame poll (`update_QuitAppMenu:12-33`), state-gated: fires at
  rmB_Title / rmB_FileSelect, or in "A" rooms while gui_state is
  NONE/PAUSE/LEVEL_UP/DIALOGUE1-3. Combo `:16` =
  `GP_Other5_held && GP_Other6_held && GP_Magic_held` = **LT + RT + SELECT
  held** (Input_Create.gml:70/73/74: gp_shoulderlb/gp_shoulderrb/gp_select);
  OR `:17` ESC **pressed** when `!g.Fullscreen_toggled`.
- At Title/FileSelect the combo calls `game_end()` (`:23-27`) — quits the
  app. In-game it opens the QUIT-APP MENU (`QuitAppMenu_trigger_open`,
  gui_state → QUIT_APP).
- The menu (Create:18-46, Draw): frame box CLMS=35 ROWS=10, opening anim
  2 rows/frame (`udp:9 anim_frame << 1`), texts
  `"GO TO THE CONTINUE-SAVE SCREEN?"` / `"THIS IS CONSIDERED A GAME OVER."`,
  `YES`/`NO` rows + sprite-702 cursor; **cursor_option starts 0 = NO**
  (Draw:44 `!cursor_option << 3` puts the cursor on NO); toggle via
  vertical dir or Magic/SELECT (`update:113-118`, `_CursorSpellMenu` sfx);
  confirm = Pause pressed, cancel = GP_Other1 or ESC (`update:68-70`);
  `_OpenGUI` sfx on open (`:43`) and close (`:127`).
- CONFIRM on YES in-game (`update:95-106`): pc → state_DEAD + hidden,
  **penalty gate `:97-98` `is_undefined(_val) || _val`** (absent ⇒ ON;
  only a present 0 skips) → `f.xp = round(f.xp * 0.25)` (
  `mod_Gameover_XP_PENALTY`, init_mod_control_props.gml:48; GM `round` =
  banker's — use the port's GM-rounding helper, NOT Godot round) then
  `clamp(0, 9999)`; `f.death_count += lives; lives = 0`; music body
  stopped; close anim; then `room_goto_(7)` = the ContinueSave screen
  (`:158-161`).

Port design:

- NEW `godot/ui/quit_app_menu.gd`, pumped from main beside the existing
  menu tick (precedent: main.gd `_menus.tick`, trigger-axis read
  main.gd:1966-1977). Combo: LT axis + RT axis + JOY_BUTTON_BACK held;
  ESC pressed (skip when the port's fullscreen toggle consumed it, if such
  a lane exists — implementer verifies; if the port has no ESC-fullscreen
  coupling, ESC just opens the menu). State gate mirrors GM: title screen /
  file select → quit app (`get_tree().quit()`); gameplay rooms while no
  menu or pause/level-up/dialogue → the box.
- Confirm-YES routes to the SAME tail the options FORCE GAMEOVER row uses
  (options_menu.gd:667-676 → main.force_continue_save()), now with the
  penalty applied per the GM block (gated, banker's-rounded).
- `options_menu.gd:671` — the existing FORCE GAMEOVER row must gate its
  penalty on `SaveGame.setting("_ForceQuitPenalty", 1) != 0` too (today it
  applies unconditionally; same mechanic, same gate).

STATUS
- [x] P1-CODE (quit_app_menu.gd + main pump + options row gate)
- [x] P1-VERIFY (pins: penalty gate ON default/0-off, banker's rounding,
      death_count/lives math; menu FSM drive)

## P2 — `_Crystal_Required_Count` → crystal_barrier.gd (task #208b)

GM ground truth:

- Default = `global.RandoDungeonRequirement_MAX` = 6 (g_Create.gml:110);
  `Barrier_ADJUST_IN_GAME = 1` (g_Create:108) skips the init_2 load-time
  arm — the LIVE reads gate.
- IDLE start-gate `Barrier_update_2:74-77`: recount complete, then
  **break if `complete >= bitCount(f.crystals) && req != 0`** — i.e. the
  ceremony starts when a placed crystal awaits its pillar OR when
  req == 0 (the zero-requirement escape).
- Next-pillar `Barrier_update_2a` (read in full): first not-complete
  pillar whose crystal bit is set (`:2-9`); ELSE if
  `complete >= bitCount(crystals) && complete >= req` → first not-complete
  pillar unconditionally (`:10-20`) — with req met, the remaining pillars
  open too (one at a time as RAISING loops).

Port edits (crystal_barrier.gd):

- `:122` IDLE gate: replace `complete_count() >= mini(Player.palaces_done,
  COUNT)` with the GM shape: req := `SaveGame.setting(
  "_Crystal_Required_Count", 6)`; return-if
  `complete_count() >= mini(Player.palaces_done, COUNT) and req != 0`.
- `_next_pillar()` `:160-164`: add the 2a second branch (complete >=
  placed && complete >= req → first non-complete index). Port crystal
  model note stays (palaces_done = bitCount; pillars in order).
- Retire the ":12 out-of-scope" docstring line.

STATUS
- [x] P2-CODE
- [x] P2-VERIFY (pins: req=6 vanilla identity; req=3 with 3 placed opens
      all 6 via the 2a branch; req=0 escape starts the ceremony; setting
      read is overlay-independent)

## P3 — `_Kakusu_Required_Count` → the Moai reward object (task #208c)

GM ground truth (Cutscene_MoaiOpenMouth_1_init_2/_update read in full):

- The ONLY reader. Object 289 `Cutscene_MoaiOpenMouth_1` spawns via
  `data_spawn_cutscene(289, 1, 1, 0)` in rm_data_init_West_A:1492 —
  room **`_WestA_49`** (tile WestA_019, rm_num 73); its EXM0 mid exit
  `_WestA_4900` → `_EastA_4200` is authored `open: 0` (spawns.json —
  verified). extract_spawns.py has NO data_spawn_cutscene handler (11 call
  sites) → hand-wire in main populate like prior cutscene objects.
- `DEFEATED_GOAL = val(settings "_Kakusu_Required_Count", _MAX_KAKUSU)`
  where `_MAX_KAKUSU = val(dm_spawn "_Kakusu_Count", 12)` (init_2:20-21);
  `_Kakusu_Count` counts data_spawn registrations descending from obj 98
  (data_spawn.gml:171-172) = **12** (port spawns.json: 12 Kakusu rows —
  verified). `DEFEATED_COUNT = get_kakusu_count()` = port
  `SaveGame.kakusu_count()`.
- FSM (update): IDLE → pc x within an 8px band of statue x → pc_lock +
  cutscene, ACTV1; ACTV1 turns in one defeated-but-unturned kakusu per
  DUR1 beat (slot grid marks col0=1, flash col2=DUR3, `_StrikeEnemy`,
  persist `dk_spawn + "_Turned_In_Count"` into f.dm_quests); when
  TurnedIn >= GOAL → `_Secret` + OPEN1 statue rise (one 8px row per DUR2,
  `_ElevatorMove`+`_BridgeCrumble`, ROWS rows) → OPEN2 mid-Exit open=1 →
  DONE (locks released). TurnedIn < DEFEATED_COUNT but < GOAL → DONE
  (partial turn-in persists).
- init_2 re-entry: TurnedIn >= GOAL ⇒ exit already open + statue up +
  DONE; TurnedIn >= DEFEATED_COUNT ⇒ straight DONE. 12-slot layout grid
  (x==0 arm: CLM1=47, CLMS1=10, CLMS2=29; 3 rows of 4, 7-row spacing,
  from rm_rows-32+24), slime sprite type per slot = f.dm_kakusu
  `<hex>_Sprite_Type` fallback irandom(2). Statue at
  `spawn_xl = 572 - ww_`, `spawn_yt = (ROW0+27)<<3`.
- Implementer reads init_1 (ROWS/DUR1/DUR2/DUR3/sprites) + `_udp`/draw +
  `get_kakusu_count` + MoaiOpenMouth2 (obj 290 — creator-less, expect
  dead; record) before coding.

Port design: NEW `godot/scripts/moai_reward.gd` (Node2D, hand-dispatched
in main populate on `current_room == "_WestA_49"`), goal =
`SaveGame.setting("_Kakusu_Required_Count", 12)`, turned-in persisted via
the port quests map, exit opened via the port's opened-exits latch
(implementer matches the existing cutscene-exit-open precedent).
PLUS: `ui/file_select_rando.gd` kakusu default 6 → **12** (GM seeds the
row with `_Kakusu_Count`, FileSelect_Create_Rando:743 — the port's 6 was
a defect; range clamp 1..12 per RandoOTHER_REQUIRE_update:40-46).

STATUS
- [x] P3-CODE
- [x] P3-VERIFY (pins: goal default 12 + setting override, turn-in
      persistence across re-entry, exit-open latch at goal, FSM drive;
      file-select default corrected; WestA_49 soak)

P1-P3 SHIP NOTE (session 40g): implemented by an Opus teammate,
leader-reviewed line-by-line vs the GML + suite re-run 7/7 zero SCRIPT
ERROR. Files: NEW ui/quit_app_menu.gd (~350 ln) + NEW scripts/
moai_reward.gd (~270 ln); main.gd (_quit_menu pump + _quit_ctx + the
Moai dispatch at populate ~5119); options_menu.gd _force_gameover ->
QuitAppMenu.apply_gameover_penalty(); crystal_barrier.gd (:133 req gate +
_next_pillar 2a branch); save_game.gd (moai map + accessors, additive
key); file_select_rando.gd kakusu default 6 -> 12. oc_ pins: 6 probe_ui +
13 probe_palace. LEADER CORRECTIONS on review: (1) _quit_ctx gained
Mode.OVERWORLD (GM room_type "A" spans both play modes, g_Room_Start:39 —
the agent had side-scroll only); (2) the plan's "x==0 arm" for the Moai
slot grid was WRONG — the agent correctly read
data_spawn_cutscene(289,1,1,0) => X=1 => the x!=0 arm (CLM1=50/CLMS2=23);
plan stands corrected here. Recorded deviations (in file headers): no
ESC<->fullscreen coupling => ESC always eligible; Moai slot palette-flash
+ 525 shadow bars omitted (renderer detail); port SaveGame stores no
kakusu _Sprite_Type => irandom(2) arm; obj 290 MoaiOpenMouth2 is a
SEPARATE live-looking cutscene with no data_spawn_cutscene creator found
in West_A — left unported, noted.

> **SUPERSEDED 2026-12-20 (port audit, Wave 4 H3):** MoaiOpenMouth2 (obj 290,
> GameObjectData_Create.gml:267-270) DOES have a creator — in Town_A, not West_A:
> `data_spawn_cutscene(290, 1, 0, 0, -1, _exit)` at rm_data_init_Town_A.gml:1027, in room
> `_TownA_54` (tile TownA_083, Mido house, rm_num 84, :1007-1008), bound to the etB2
> exit to East_A "1B" declared at :1026. It is live content and still unported
> (spawns.json carries no cutscene rows; the port has only moai_reward.gd = obj 289).


## P4 — the three pause-map threads (task #209a)

GM ground truth (agent-verified + leader spot-checks; GMX-source line
numbers from ZALiA-src where noted):

- Cursor: `PauseMenu_udp` (GMX :205-208): `_owrc = val(dm_rm[rm_name +
  "_OWRC"], pcrc_map)` then `val(f.dm_rando[rm_name + "_OWRC"], _owrc)`
  — rando > static > pcrc_map. Decode `clm = owrc & 255`,
  `row = (owrc >> 8) & 255`.
- Label: `PauseMenu_update` (GMX :86-87): `val(f.dm_rando[rm_name +
  "_Map_Area_Name"], val(dm_rm[...], "???"))`.
- Explored: `update_explored_data` (GMX :22-23), a ROOM-ENTRY writer
  (called g_Room_Start:1089): `_SCENE_NAME = val(f.dm_rando[rm_name +
  "_Scene_Name"], rm_name)` keys the explored page mark.

Port edits:

- pause_menu.gd `_link_ow_cell` (:476-488): top-insert
  `RandoData.rd(mn.current_room + "_OWRC")` → decode &255 / >>8&255;
  null ⇒ existing body. Key = `main.current_room` (matches the generator
  writers rando_gen.gd:2192/:2305/:2473 — port-canonical room names,
  never re-pad, never scenes[idx]).
- pause_menu.gd `_room_area_name` (:450-462): after the Bulblin guard,
  overlay `_Map_Area_Name` wins over _room_names.
- main.gd explored mark (:2110-2113): re-key via
  `RandoData.rd(current_room + "_Scene_Name")`. DIALECT NOTE: the overlay
  VALUE is a ROOM name (`_PalcB_14`, rando_gen.gd:2263) while the port
  marks by TILE (`scenes[idx]`) — resolve the swapped room's tile through
  the spawn DB (`rooms[room].tile`) before marking; null ⇒ scenes[idx]
  unchanged. (GM keys explored by rm_name; the port's tile-keyed store is
  a recorded pre-existing dialect — honor it.)

STATUS
- [x] P4-CODE
- [x] P4-VERIFY (pins: overlay-first cursor decode under a $C0FFEE-style
      fixture, label override, explored re-key marks the HOST tile;
      vanilla identity = zero behavior change)

## P5 — `_Warp_Qualified` flute lane + `_Overworld_Town_Name` (task #209b)

GM ground truth (leader-read in full: Overworld_Step:195-511,
Overworld_Create:410-469, g_Room_Start town block, g_Create:98):

- Credit write (g_Room_Start, GMX :157-166 / extracted :125-128): entering
  a town room (town_num && town_name) sets f.dm_quests
  `_Warp_Qualified` = 1 AND `_Warp_Qualified<TOWN>` = 1 where TOWN =
  `val(f.dm_rando[rm_name + "_Overworld_Town_Name"], town_name)` — the
  S5 overlay row credits the HOSTING slot. Persists with dm_quests
  (file_save:133). Port: room→town via spawns.json `towns`; store in the
  port quests lane (SaveGame).
- Reader gate (Overworld_Step:201-243): OW, **Attack_pressed** with the
  flute (f.items & 16); qualified branch iff `Rando_FLUTE_WARPING`
  (constant 1, g_Create:98) && **Magic_held** && quests `_Warp_Qualified`
  && ANY of settings `_Randomize_Item_Locations` /
  `_Randomize_Spell_Locations` / `_Randomize_Dungeon_Locations` /
  `_Randomize_Town_Locations` (`:208`). Else the vanilla `_Flute` path
  (`:244-248`) — unchanged port behavior.
- Warp flute: `!exit_owrc` and Warp_state in {0, FLUTE, SPIN_UP}: state 0
  starts the FLUTE theme (`Warp_FLUTE_THEME`), flute_timer = sound length
  + 8, `Warp_owrc = pcrc`; every press advances `Warp_destination_num`
  (1-based wrap) to the next town whose `_Warp_Qualified<town>` is set
  (`:227-240`) — unqualified towns are SKIPPED.
- Destinations grid (Overworld_Create:414-461): 9 rows
  (_Rauru.._Bulblin), col1 = `g.OWRC_TOWN_<T>1` = the VANILLA cells
  (Overworld_init_data:25-34 — S5 does NOT override these: warping "to
  RAURU WOODS" lands at the geographic slot, whatever town lives there),
  col2 labels: RAURU WOODS / RUTO MOUNTAINS / SARIA RIVER / MIDO HARBOR /
  NABOORU FIELD / DARUNIA MOUNTAINS / HIDDEN TOWN / KASUTO RIVER /
  DRAGMIRE TOWN. Port source: town_rando.json towns[t].owrc (same rows —
  cross-checked S5).
- FSM (Overworld_Step:424-510): FLUTE (until Warp_timer 0) → SPIN_UP
  (DURATION2; commits `Warp_is_warping` ONLY if `pcrc == Warp_owrc &&
  !exit_owrc` — moving cancels) → VANISH (DURATION3) → OWRC_CHANGE (32f,
  screen cleared C_BLK1; `pcrc = destinations[num-1].col1`, tile refresh,
  BAIT reset, `enc_spawn_timer = 8 + add`, enc grid cleared) → APPEAR
  (DURATION3) → SPIN_DOWN (DURATION1) → idle. The `:364` gate
  (`Warp_state != Warp_state_FLUTE`) SUPPRESSES the river-devil banish /
  three-eye reveal during a warp flute. WarpText (Create:462-468) shows
  the current label. Implementer reads the Warp_DURATION* constants, the
  spin/vanish draw arm, and the `_C1` context around :244 before coding.
- Port home: ow_player.gd (flute today = river-devil + three-eye only —
  the whole warp lane is ADDITIVE; no behavior exists to replace).

STATUS
- [x] P5-CODE (credit write + quests persistence + the OW warp lane +
      WarpText + evidence print `RANDO flute warp -> <label> @<owrc>`)
- [x] P5-VERIFY (pins: credit write vanilla + overlay-redirected,
      qualification gate incl. the 4-settings OR, destination cycling
      skips unqualified, landing cells vs town_rando.json, move-cancel;
      OW soak under --rando-gen)

---

## Verify wrap (both tasks)

- [x] Suite 7/7 zero SCRIPT ERROR (run directly)
- [x] Soaks: WestA_49 Moai lane; GP barrier room vanilla regression; OW
      flute-warp under `--rando-gen=777`; one vanilla soak (zero rando
      lines)
- [x] Export + HANDOFF/DEFERRED/memory + eyeball list

---

P4-P5 SHIP NOTE (session 40g): implemented by a second Opus teammate,
leader-reviewed vs the GML (incl. a fresh read of Overworld_Step:1-260 —
`_C1 = !dest_dist && !exit_owrc && !flute_timer`, and the Attack poll's
`!dest_dist`-only gate that makes mid-tune destination cycling GM-real);
suite re-run 7/7 zero SCRIPT ERROR. Files: pause_menu.gd (_link_ow_cell +
_room_area_name overlay-first), main.gd (explored_tile_for +
warp_credit_token statics, the populate credit write, _ow_warp_reset +
the OWRC_CHANGE black-screen visibility toggle), ow_player.gd (the whole
warp-flute lane: consts 112/64/48 + "_Warp_Flute" [leader-verified vs
Overworld_Create:393-398], _flute_attack split, _warp_cycle_destination,
_warp_fsm, WarpText), game_input.gd magic_held. wq_ pins: 6 probe_ui +
18 probe_overworld. Recorded dialects (code comments): no lingering
exit_owrc port-side => those guards pass; tile refresh is a no-op (full
OW terrain resident); warp spin sprites 620-623 omitted (renderer
detail), black screen via terrain+avatar hide. Soak evidence:
`RANDO warp-qualified _Nabooru` (seed-777 TownA_007 — the S5 redirect
live); `RANDO flute warp -> MIDO HARBOR @$7264` (pin-driven). The
`--overworld/--owcell + --play` OOB remains the KNOWN pre-existing
debug-lane bug (DEFERRED §R5 S6 notes); the OW soak lane is --owcell
without --play.
