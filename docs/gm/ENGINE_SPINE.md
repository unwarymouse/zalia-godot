# Engine spine — initialization order & per-frame event flow

Areas **17** (initialization order) and **16** (event flow) of the
[docs/gm](README.md) set. Everything below is `[V]` — read from the cited
sources in `extracted/code/` during this effort.

---

## §1 Initialization order

### 1.1 The boot room

`rooms/rooms.json` lists 11 rooms in engine order; the game opens in
**`rmB_Start_Wide`** (480×270), whose single placed instance is `obj_start`
(rooms.json; `meta/objects.json`). GM room order matters: `room_goto_(N)`
calls use raw indices — 2 = `rmB_Title`, 4 = `rmB_FileSelect`,
5 = `rmB_NextLife` (`gml_Script_goto_title_rm.gml:14`,
`gml_Script_update_TitleScreen.gml:3`, `gml_Script_FileSelect_Step.gml:166`).

| idx | room | size | placed instances |
|---|---|---|---|
| 0 | rmB_Start_Wide | 480×270 | obj_start |
| 1 | rmB_Start | 256×224 | obj_start (unused narrow variant) |
| 2 | rmB_Title | 256×224 | — |
| 3 | rmB_Death | 256×224 | DeathScreen |
| 4 | rmB_FileSelect | 256×224 | — (created by g_Room_Start if missing) |
| 5 | rmB_NextLife | 256×224 | NextLifeScreen |
| 6 | rmB_GameOver | 256×224 | GameOverScreen |
| 7 | rmB_ContinueSave | 256×224 | ContinueSaveScreen |
| 8 | rmC_Overworld_A | 256×240 | — |
| 9 | rmA_Action | 256×224 | — |
| 10 | rmA_Action_Wide | 480×270 | — |

Room **assets are shells**: action/overworld rooms are resized on every entry
from the scene's tile file (`gml_Script_g_Room_Start.gml:315-341` — width/
height ← tile JSON, ×8 px, snapped down to 256-multiples, min 256; page
counts derived). `room_goto_()` itself re-sizes the view before switching
(`gml_Script_room_goto_.gml`).

### 1.2 obj_start — the creation order

`gml_Script_obj_start_Create.gml` (101 lines), verbatim order:

1. Frame/delta bookkeeping (`:11-21`): `room_speed = 60`, `delta_target`,
   the `App/Room_frame_count` counters.
2. `global.use_pal_swap = 1` (`:22`); **`random_set_seed(0)`** when not
   randomized (`:23-31`) — vanilla runs are deterministically seeded.
3. `AppData01.txt` session file read/rewrite (`:39-66`): app_version
   (`"1.7.12.0"` at `:59`) + session date, previous session's values kept in
   `global.LAST_APP_SESSION_*`.
4. **Instance creation, exact order** (`:67-83`):
   `Input` → `g` → `p` → `Audio` → `PauseMenu` → `LevelUpMenu` →
   `DialogueWindow` → `OptionsMenu` → `QuitAppMenu` → `Surface` → `f` →
   `Overworld` → `RoomData` → `GameObjectData` → `GameObjectMgr` →
   `BurnableMgr` → `PC_create(21, 0, 0)` (the player, object `Lonk` idx 21).
   Each Create event calls its `<Name>_Create`/`_init` script — this is
   where every registry is built (`g_Create` 2,101 lines, `Audio_Create`
   4,271 lines, `GameObjectData` = the object/spawn tables, etc.).
   Dependency direction is strictly left-to-right; e.g. `f` reads maps `g`
   created, `GameObjectData` writes into `g.dm_go_prop`.
5. `init_save_files()` (creates any missing `SaveFile_N.txt`),
   `load_game_pref()`, `window_set_scale(g.WindowScale_scale)` (`:84-86`).
6. `FileSelect`, `Dev_RmWarper`, `Dev_StabToCheat` instances (`:87-89`);
   backdrop clear color (`:90`).

All the managers created here are **persistent objects** (survive every
room change; `meta/objects.json`): obj_view_init, Audio, Sound, Input, g, p,
f, FileSelect, Overworld, GameObjectMgr, **Lonk**, BurnableMgr, PauseMenu,
LevelUpMenu, DialogueWindow, OptionsMenu, QuitAppMenu, Surface + 5 dev tools
(23 total). The PC persisting is why `PC_create` runs exactly once.

### 1.3 Boot → title → file select → game

- `obj_start` Begin Step (`gml_Script_obj_start_Step.gml`): waits
  `DURATION1 = 7` frames (flashing the backdrop), then `goto_title_rm()`.
- `goto_title_rm` (`gml_Script_goto_title_rm.gml`): resets `g.counter1`,
  `g.pc_lock`, `g.cutscene`, `g.game_end_state`; `f.reen = "_WestA_0000"`
  (the New-Game re-entry key); clears `g.dm_room_history`; stops the music
  group; `room_goto_(2)` → rmB_Title.
- Title (`gml_Script_update_TitleScreen.gml`, driven from `g_Step_B1`):
  scrolls title/story; on Pause press → `room_goto_(4)` → rmB_FileSelect.
- FileSelect: slot pick → `file_load(save_num_selected)`
  (`gml_Script_FileSelect_Main_update.gml:39`), then `room_goto_(5)` →
  rmB_NextLife (`gml_Script_FileSelect_Step.gml:166`), whose Room-Start
  branch restores hp/mp/lives/xpNext for `coming_from_FILE`
  (`gml_Script_g_Room_Start.gml:362-415`) before entering the action room
  named by `f.reen`.

### 1.4 Room entry — the g_Room_Start chain

`g` owns the Room Start event (`gml_Object_g_Other_4.gml`) →
`gml_Script_g_Room_Start.gml` (1,063 lines). Ordered duties:

1. **Room typing** (`:38-42`): `room_type` = the character before `_` in the
   ROOM name (`rmA_…`→"A" action, `rmB_…`→"B" menu, `rmC_…`→"C" overworld);
   `room_is_type` is a substring test on that letter.
2. **coming_from resolution** (`:49-80`): FILE (title/file-select), CONT,
   DEAD, or RM_A/RM_C from the previous entry in `dm_room_history`.
3. **Scene identity** (`:96-105`): for action rooms the scene is *not* the
   GM room — `area_name`/`rm_num`/`rm_name` parse out of **`f.reen`**
   (`"_WestA_00" + exit digits`), then dungeon/town numbers resolve from
   registries. This is how 2 action-room assets host 636 scenes.
4. **Room history** (`:131-160`): ring buffer in `dm_room_history`
   (256 entries), records room idx / rm_name / area / reen per entry.
5. **Tile file load** (`:286-341`): scene JSON via `rm_get_file_data`
   (fallbacks: previous room, then `_WestA_00`); room resized from it
   (see §1.1); `db_rm_data_Room_Start(FILE_NAME, scene)` loads the tile DB.
6. **Life/stat restore** for rmB_NextLife entries (`:362-415`), XP-next
   recompute.
7. **Spawn-permission reset** (`:432-460`): the `_C1.._C4` conditions —
   C1 fresh file/continue, C2 dungeon-area change, C3 OW→dungeon/town,
   C4 room→OW with previous dungeon/town — trigger
   `spawn_data_set_default()` (revive all), jar-map reset, and overworld
   tile/`_Open`-flag defaults. `[P` pinned by the port's area kill-memory
   probes, `godot/tests/probe_enemy_ai.gd` Area VIII block`]`.
8. **Exit construction** (`:631-686`): for each direction in
   `dl_exit_dirs`, walk exit numbers until a `dm_rm` key is missing;
   `Exit_construct(exit_name)` instantiates each (scene-rando path patches
   geometry from the substituted scene). Then **`exit_enter` = the Exit
   whose `exitName == f.reen`** (`:688-710`); no match → warn, fall back to
   any exit, or hard-reset to `_WestA_0000`.
9. **Spell state reset** on real scene change (`:719-737`).
10. **`EnterRoom_SpawnGO_timer = EnterRoom_SpawnGO_DELAY`** armed and
    **`g_Room_Start_1(...)`** called (`:738-744`) — pass 1 *evaluates* the
    scene's spawn tables into grids (below).
11. **PC placement** (`:745-753`): `set_pc_spawn_xy()` from the entry exit,
    then `set_xy(pc, spawn_xl + placement-origin, spawn_yt + …)` — the same
    origin round-trip as data spawns (top-left canon), used here to update
    explored-map data, then restored.
12. **`g_Room_Start_2(...)`** (`:754-757`) — pass 2 *instantiates* PRIO
    spawns (below).
13. **Camera** (`:758-783`): final PC set_xy + `update_view_og()` +
    `rm_set_cam_1a`; `_View_Data` lock bits (1 = bottom-page lock →
    `view_lock_rm |= 12`, 2 = horizontal centre-lock → `|= 3`).
14. **Tail**: `scene_enter_add_tiles()` (hidden/added tiles), disguise
    checks, **`instance_create(viewXC()-viewW_(), viewYT(), HUD)`** (the HUD
    is per-room, not persistent), `PC_Room_Start()`,
    `GameObjectMgr_Room_Start()`, `NIAO_Room_Start()`, fast-travel exit
    palettes, music start, **`counter1 = 0`** (`:1014`) — the global frame
    counter resets every room.

**The spawn-pass sub-scripts** (the "six passes" are one chain):

- `g_Room_Start_1` (165 lines): clears/rebuilds `dg_spawn_prio` +
  `dg_spawn_prxm` from `dm_spawn` counts; each entry evaluated by
  `g_Room_Start_1a`.
- `g_Room_Start_1a` (143 lines): one spawn-table row → grid row: reads
  `_obj_idx`, `_Version`, **`_x`/`_y` (top-left)**, permission bits, quest
  filter; computes centre from `_x + w_/2` for the PRXM distance test.
- `g_Room_Start_1b` (9 lines): object filter used by the scene-rando merge.
- `g_Room_Start_1c` (101 lines): merges the randomized scene's spawn rows
  (rando only).
- `g_Room_Start_1d` (2 lines): trivial helper.
- `g_Room_Start_2` (340 lines): walks `dg_spawn_prio` and instantiates each
  qualified row via `GameObject_create` — the room-entry (PRIO) spawn pass.
  PRXM rows stay in the grid for proximity streaming
  (`update_go_spawn_1b`, §2.3).

The **delayed variant**: `EnterRoom_SpawnGO_timer` counts down in `g_Step`
(`gml_Script_g_Step.gml:82-89`); when it hits 0, `go_spawn_enter_room()`
runs — g_Step_A2 (gameplay) is gated off until this fires, so enemies
appear a fixed delay after the room fades in.

---

## §2 Per-frame event flow

### 2.1 Who ticks

**`g` is the only gameplay ticker.** Of 165 object-event stubs
(`meta/objects.json`): the Begin-Step owners are `obj_start`, `g`, the five
menu screens (DeathScreen/NextLifeScreen/GameOverScreen/ContinueSaveScreen/
FileSelect), and dev tools; plain-Step owners are HUD, Surface, and dev
tools. **No enemy, projectile, platform, or the PC owns a Step event** —
all gameplay updates are function calls inside `g`'s Begin Step
(`gml_Object_g_Step_1.gml` → `g_Step()`), in a deterministic order. The GM
event system is used only as: Create (71 stubs), Draw (31 + GUI draws),
Game End (19), Room Start (10), Room End (8).

### 2.2 g_Step — the frame

`gml_Script_g_Step.gml` (96 lines), in order:

1. Delta bookkeeping; `App_frame_count++` (`:5-8`).
2. `Input_update1()` (OS read), `Input_GameTesting()` (dev cheats) (`:9-16`).
3. `update_game_window_1a()`, `update_QuestTimer()` (`:17-18`).
4. **Pause gate** (`:19-22`): `can_update_frame()` =
   `!g.app_paused || g.app_adv_frame`
   (`gml_Script_can_update_frame.gml`) — false exits the frame (app pause
   with a frame-advance debug escape).
5. Unpaused counters: `App_frame_count_unpaused`, `Room_frame_count`,
   **`counter0 = (counter0 + 1) & 255`** (`:23-25`) — counter0 ticks even
   during dialogue; counter1 does not (see §2.4).
6. Per-frame flags reset: `spell_cast_this_frame`,
   `dialogue_started_this_frame` (`:26-27`).
7. `Audio_update()`; `Input_update2()` (processed input) (`:28-32`).
8. Overworld softlock escape combo (room_type "C" only, `:33-55`).
9. **Menu gates** (`:56`): `update_QuitAppMenu()` then
   `update_OptionsMenu()` — either returning true swallows the frame.
10. **Room-transition gate** (`:58`): `update_change_room()` — the
    ChangeRoom/FallScene timer machine
    (`gml_Script_update_change_room.gml`: leave durations, fall-scene
    variant, encounter enter/leave stingers); while a transition is armed
    the frame does room-exit processing instead of gameplay.
11. **Room-type dispatch** (`:60-74`): "A" → `g_Step_A1()`; "B" →
    `g_Step_B1()` (title/menu screens); "C" → `Overworld_Step()`.
12. Debug hook `d_l0__oo__0l_b()` (`:75`).
13. **Game timers** (`:76-81`): only when `gui_state` is NONE or
    DIALOGUE1/2/3 and no flute warp: `update_game_timers()` +
    `update_og_rand()`.
14. `EnterRoom_SpawnGO_timer` countdown → `go_spawn_enter_room()` (`:82-89`).
15. **`g_Step_A2()`** (`:90-93`): only for room_type "A", only when the
    spawn timer is spent, only under the same GUI condition — **A1 runs
    every action frame (even in menus); A2 is the gameplay simulation.**
16. `cutscene_update()` (`:95`).

### 2.3 g_Step_A1 and g_Step_A2

**A1** (`gml_Script_g_Step_A1.gml`, runs unconditionally for action rooms):
- PC displacement bookkeeping: `x/y_change_prev = change1 + change2`, all
  change accumulators zeroed — for the PC and every `GameObject` (`:1-13`).
- `update_out_of_bounds_fail_safe()` (`:14`).
- `update_menus()` (`:15-21`) — pause/subscreen input, gated off during
  cutscenes unless a dialogue GUI is up.

**A2** (`gml_Script_g_Step_A2.gml`, the simulation, exact order):

| # | call | notes |
|---|---|---|
| 1 | `set_go_can_draw_self(0)` | draw-flag reset |
| 2 | `PC_update_death()` | **early-exits the whole frame** while dying |
| 3 | `update_cast_spell()` → `update_spell_effects()` → `update_stat_restore()` → `update_xp()` | spell/stat pipeline |
| 4 | `p.update_Pallete_1a()` | palette animation/strobes |
| 5 | `update_Platforms()` | platforms move **before** the PC |
| 6 | `update_low_hp_sound()` | |
| 7 | `global.pc.PC_update_1()` | the player brain (PLAYER_AI.md §1); elevator pc_lock release + `colliding_elevator/-locked_door` reset just after |
| 8 | snapshot `x/y_change1 = pc.x/y_change` | PC-own displacement |
| 9 | `update_view_1()` | camera follows the PC's own move |
| 10 | `PC_update_hitboxes_1a()` | body/sword/shield boxes for this frame |
| 11 | `update_pc_proj_2a()` | PC projectile pass A |
| 12 | `go_mgr.update_GameObjectMgr()` | **all enemies/projectiles/GOB2** — only if `pc.state` truthy |
| 13 | snapshot `x/y_change2` | displacement enemies caused (pushback, riding) |
| 14 | `update_view_1()` again | only if the PC moved during 12 |
| 15 | `update_NIAO()` | non-interactive area objects |
| 16 | `update_pc_proj_1a()` → `update_pc_proj()` | PC projectile passes B/C |
| 17 | `BurnableMgr_update()` | torches/burnables |
| 18 | `update_tile_anims()` | animated tiles |
| 19 | `global.pc.PC_update_2()` | PC post-pass (late collision/hazards) |

The `x_change1` vs `x_change2` split is deliberate protocol: change1 = what
the PC did to itself, change2 = what the world did to the PC — platforms and
elevators read `_prev` next frame (set in A1) to carry riders.

### 2.4 update_GameObjectMgr — the object pump

`gml_Script_update_GameObjectMgr.gml` (112 lines). Order within call #12:

1. `counter = (counter + 1) mod 32` (`:1-8`) — the manager's own slot clock.
2. **GOB2 pass** (`:9-31`): iterate `dl_gob2` **backwards** (newest last
   added → oldest… reverse index), each live instance: `update_idx = i`,
   `timer--` if set, `script_execute(scr_step)`.
3. **32-slot loop** (`:32-70`): for `update_idx` 0..31: run `dl_gob1[i]`
   (enemies) if it exists and `state` truthy — then `dl_goc1[i]`
   (hostile projectiles) same. **Interleaved per slot**, not two passes:
   gob1[0], goc1[0], gob1[1], goc1[1], …
4. `update_go_spawn_1b(0)` (`:71`) — PRXM proximity spawning/despawning
   against the view (the streaming pass).
5. **Challenge step** (`:72-78`): the active Challenge object's `scr_step`.
6. **Cleanup every 4th frame** (`:79-112`, `!(g.counter1 & 3)`): destroy
   any `GOB1` with `state == 0` or not in `dl_gob1`; same for
   `ProjectileHostile` vs `dl_goc1`; trim dead tail entries off `dl_gob2`
   then destroy `GOB2` instances no longer listed. Death is therefore a
   **state flag first, instance destruction up to 4 frames later** — the
   poof/drop pipeline lives in that window.

Slot allocation (`gml_Script_GameObjectMgr_Create.gml`): `dl_gob1` = 32
slots pre-filled with −4, `dl_goc1` = 32, `dl_goc2` = 6 (friendly
projectiles: sword beam etc.), `dl_gob2` = unbounded list;
`available_update_idx`/`add_to_update_list_b1` find the first −4/dead slot —
full pool ⇒ `GameObject_create` returns −4 and the spawn silently fails
(the engine's population budget).

### 2.5 Timers — update_game_timers

`gml_Script_update_game_timers.gml` (called from g_Step #13, so **frozen
during menus/dialogue**):

- `timer_b` counts down; at <0 reloads `timer_b_DURATION1` — the
  **21-frame slow unit** (canon #4). On each reload: `timer_b1--`,
  `pc.iframes_timer--`, overworld encounter timers tick (`:1-29`).
- Per-frame: `boss_stun_timer`, `pc.stun_timer`, `pc.attack_timer`,
  `EnterRoom_control_timer`, `control1_timer`, `WalkAnim_timer` (`:30-53`).
- **`counter1 = (counter1 + 1) & 255`** (`:54`) — THE global animation/AI
  cadence counter (enemy anims, spawner cadences `& 127`, cleanup `& 3`).
  Reset to 0 on every room entry (`g_Room_Start:1014`) and by
  `goto_title_rm`. Because it only ticks under the GUI condition, **all
  counter1-keyed behavior freezes during dialogue/menus** while counter0
  (g_Step:25) keeps running.
- `timer_a1` (32-bit wrap), `timer_a2` (every counter1 wrap = 256 frames),
  `timer_a3` (every 64) (`:55-57`).

### 2.6 Draw side & the other events

- `g` Draw (`gml_Object_g_Draw_0.gml` → `g_Draw()`): surface/backdrop
  management, rain overlay, star-sky regeneration. Actor rendering is
  per-object Draw events dispatched to their `scr_draw` bindings
  (PRESENTATION_UI.md §1); depth ordering does the layering
  (GM_ARCHITECTURE §1).
- Room End: `g_Room_End` (`gml_Object_g_Other_5.gml`) +
  per-object Room-End handlers (8 stubs).
- Game End: 19 objects clean registries via `_Game_End` handlers
  (`gml_Object_g_Other_3.gml`, `gml_Object_GameObjectMgr_Other_3.gml`, …).

### 2.7 Port mapping (informative)

The port's `main.gd` `_physics_process` replicates A2's shape: player tick →
camera → enemy group tick → projectiles → tiles; `update_GameObjectMgr`'s
slot pump maps to the port's `enemies` group iteration + the GOC pool cap;
`counter1` maps to per-scene frame counters (a known cosmetic divergence —
DEFERRED.md "GM global-frame anim sync"). The A1/A2 split is the GM
statement of the port's "menus pause the sim" rule, and `x_change1/2` is
the contract behind elevator/platform riding (Fidelity III-C).
