# RESEARCH — Boot / Title / FileSelect / Options / Continue lane

Research-only decode of the GM menu lane (the "B" rooms) for UI campaign
Phases G/H/I and the SceneDirector lane completion. Everything below was read
from `extracted/code/` + `extracted/meta/` + `extracted/rooms/rooms.json` on
2026-07-10; port-side state from `godot/scripts/main.gd`, `godot/ui/*.gd`,
`godot/scripts/save_game.gd`, `notes/UI_MENUS_PLAN.md`.

**SCOPE FENCE (user decision, DEFERRED.md):** the randomizer (all `Rando_*`
scripts, the FileSelect RANDO state + rando slot-info panel, the OptionsMenu
RANDO page) and quest 2 are **OUT**. Their seams are documented below where
they touch in-scope flow — do NOT port them.

---

## 0. The GM room lane — all 11 physical rooms

`extracted/rooms/rooms.json` (index = the raw resource index used by
`room_goto_(N)`; `gml_Script_room_goto_.gml` clamps optional view w/h args
then calls `room_goto`):

| idx | Room | Size | Placed instances |
|---|---|---|---|
| 0 | `rmB_Start_Wide` | 480×270 | `obj_start` |
| 1 | `rmB_Start` | 256×224 | `obj_start` |
| 2 | `rmB_Title` | 256×224 | — (TitleScreen created by `g_Room_Start`) |
| 3 | `rmB_Death` | 256×224 | `DeathScreen` |
| 4 | `rmB_FileSelect` | 256×224 | — (FileSelect is persistent, created at boot) |
| 5 | `rmB_NextLife` | 256×224 | `NextLifeScreen` |
| 6 | `rmB_GameOver` | 256×224 | `GameOverScreen` |
| 7 | `rmB_ContinueSave` | 256×224 | `ContinueSaveScreen` |
| 8 | `rmC_Overworld_A` | 256×240 | — |
| 9 | `rmA_Action` | 256×224 | — |
| 10 | `rmA_Action_Wide` | 480×270 | — |

Room-type dispatch: `g_Step.gml:60-74` — type `"B"` rooms run `g_Step_B1()`
(`gml_Script_g_Step_B1.gml`: ticks `update_TitleScreen()` only in `rmB_Title`;
FileSelect / Death / NextLife / GameOver / ContinueSave tick themselves via
their own Begin-Step events, `meta/objects.json`). `update_QuitAppMenu()` and
`update_OptionsMenu()` run BEFORE the room dispatch every frame
(`g_Step.gml:56`) but the Options menu self-gates to action rooms (§3).

Persistence (`meta/objects.json`): `g/p/f/Input/Audio/FileSelect/OptionsMenu/
QuitAppMenu` are persistent (created once in `obj_start_Create`); `TitleScreen/
DeathScreen/NextLifeScreen/GameOverScreen/ContinueSaveScreen` are per-room.

The full lane graph:

```
boot(rmB_Start_Wide) --7f--> rmB_Title --Start--> rmB_FileSelect
    rmB_FileSelect --slot picked--> rmB_NextLife --cue 121--> action room (f.reen)
in-game death (PC_update_death.gml:8) --> rmB_Death
    rmB_Death --lives>0--> rmB_NextLife  |  --lives==0--> rmB_GameOver
    rmB_GameOver --242f--> rmB_ContinueSave
    rmB_ContinueSave: CONTINUE -> rmB_NextLife | SAVE&QUIT / QUIT ONLY -> goto_title_rm() -> rmB_Title
overworld softlock combo (g_Step.gml:33-54, Ctrl+Backspace ~held) --> rmB_ContinueSave
OptionsMenu FORCE GAMEOVER -> QuitAppMenu confirm -> lives=0 -> ContinueSave (§3, §4)
```

---

## 1. Boot chain — `obj_start`

**Source:** `gml_Script_obj_start_Create.gml` (101 lines),
`gml_Script_obj_start_Step.gml` (13 lines).

- The game opens in `rmB_Start_Wide` (room 0) which holds one `obj_start`.
- `obj_start_Create`: sets `room_speed = 60`, deterministic RNG
  (`global.randomized = 0` → `random_set_seed(0)`, lines 23-31), reads/writes
  `AppData01.txt` (app version "1.7.12.0" + session date — telemetry only,
  lines 39-66), then creates every persistent manager **in strict order**
  (lines 67-83): `Input, g, p, Audio, PauseMenu, LevelUpMenu, DialogueWindow,
  OptionsMenu, QuitAppMenu, Surface, f, Overworld, RoomData, GameObjectData,
  GameObjectMgr, BurnableMgr`, then `PC_create(21,0,0)`, then
  `init_save_files()` (creates the 3 save files if absent, §2.2) +
  `load_game_pref()` (reads `UserPreferences.txt`, §3.2) +
  `window_set_scale`, then `FileSelect` (persistent) + dev helpers.
- `obj_start_Step`: a **7-frame splash** — `DURATION1 = 7` (Create:32);
  frames 0-2 clear-color `COLOR1 = 7631988` (= 0x747474 gray, Create:34),
  frames 3-6 clear to `p.C_BLK1`, then `goto_title_rm()`
  (`obj_start_Step.gml:1-13`). No key skip; nothing drawn but the clear color.
- **`goto_title_rm()`** (`gml_Script_goto_title_rm.gml`, 14 lines) — the
  reusable "to title" primitive (also used by ContinueSave SAVE&QUIT / QUIT
  ONLY, §4.4): restore wide-view mask, `set_go_can_draw_self(0)`,
  `g.counter1 = 0`, `g.pc_lock = 0`, `g.cutscene = 0`, `g.game_end_state = 0`,
  **`f.reen = "_WestA_0000"`**, `ds_map_clear(g.dm_room_history)`,
  `audio_group_stop_all(1)` (music group), `room_goto_(2)`.

**No demo/attract mode exists** — the title loops its crawl forever until
Start (verified: `update_TitleScreen` has no timeout branch; no room ever
`room_goto_`s out of `rmB_Title` except the Pause press).

---

## 2. Title screen

**Sources:** `gml_Script_TitleScreen_Create.gml` (252),
`gml_Script_update_TitleScreen.gml` (48), `gml_Script_TitleScreen_Draw.gml`
(208), `gml_Script_TitleScreen_Room_End.gml` (surface cleanup only),
`gml_Script_g_Room_Start.gml:1012-1040`, `gml_Script_Audio_Room_Start.gml:10-17`,
`gml_Script_Audio_update.gml:5-15`.

### 2.1 Setup

`g_Room_Start` `_ROOM_B1` block (`g_Room_Start.gml:1012-1040`): on every
title entry it resets `counter1=0, pc_lock=0, cutscene=0, game_end_state=0`,
**`f.reen = "_WestA_0000"`** again, clears room history, creates `TitleScreen`
if absent and re-arms its scroll fields (`counter=256, cycle_num=0,
story_y=TITLE_Y_START+STORY_YOFF, title_y=-(story_y+Story_H), cover_can_draw=1`).
The title scene identity is `rm_name = "_Title_00"` (`g_Room_Start.gml:1090-1095`).
`TitleScreen_Create` also forces `f.quest_num = 1` (line 9).

### 2.2 What is drawn (all named)

| Element | Sprite / data | Citation |
|---|---|---|
| Logo | sprite **718 `spr_Title_screen_Title`** | `TitleScreen_Create.gml:132`, `meta/sprites_order.txt` |
| Master sword (bottom, palette `PI_MOB_ORG`) | sprite **719 `spr_Title_screen_Sword_1a`** at `(g.rm_w_, rm_h - h/2 - 60)` | `Create:153-156`, `Draw:207` |
| Copyright glyph in the crawl | sprite **663 `spr_copyright_char`** + text "1987 NINTENDO" | `Draw:98-99` |
| Star sky | 25 procedural points (`dg_STAR_SKY`, 4 pre-rendered surfaces cycled by `(g.counter1>>4)&3`) + one "shooting star" that steps (+3,+2) every 4f for 24 moves, re-armed each music cycle at counter==364 | `Create:16-131`, `Draw:1-57`, `update:39-47` |
| Story crawl | 12 hard-coded text lines ("AFTER GANON WAS DESTROYED, …ADVENTURESOME QUEST YET...") baked to a 256×224 surface, palette `PI_BGR4`/`PI_BGR1` | `Draw:62-105` |
| Terrain art | tile file **`_Title_00`** (port copy already exists: `godot/data/rm_tile_data/Title/Title_000.json`), BG0/FG0 layers palette-swapped via layer-name-encoded palette index | `Create:196-247`, `Draw:106-194` |
| Sea sparkle | 11-point table `dg_SeaSparkle`, colors cycled from `p.dg_color_seq` row 1 by `g.counter1>>4` | `Create:162-195`, `Draw:195-206` |

Camera: pinned at `(g.rm_w_ - viewW_(), rm_h - viewH() - 3)`
(`Create:249-251`); the logo/story scroll vertically past it.

### 2.3 Scroll + music sync (the load-bearing quirk)

`update_TitleScreen.gml`:

- `counter` starts at **256** (Create:145) and increments every frame; the
  scroll phase is `_count = counter >> 8`.
- Scroll cadence: **1 px up every 4th frame** (`!(counter & 3)`), but only
  once `_count >= SCROLL2_DELAY (8)` **or** `title_y > 0` (lines 18-29).
  `story_y = title_y + STORY_YOFF` (STORY_YOFF = HOME_Y+144).
- **The loop is re-synced by the MUSIC, not a frame count**: `_RESET` fires
  when the silent timing track's playback position wraps
  (`Audio.timing_sound_position_curr == 0 || curr < prev`) while
  `snd_Default_Title_no_volume` is playing (lines 7-16) → `counter =
  COUNTER_START (-1)`, `cycle_num++`, `title_y = TITLE_Y_RESET`.
  The Audio manager keeps a dedicated inaudible copy of the title track for
  timing: sounds **3 `snd_Default_Title_Intro_no_volume` / 4
  `snd_Default_Title_no_volume`** (`Audio_update.gml:5-15`, `meta/sounds.json`),
  playing alongside the audible `_Title` theme (default set body/intro =
  sounds **6 `mus_Title_Body_1a` / 5 `mus_Title_Intro_1a`**,
  `Audio_Create.gml:1983-1985`; Z1 set uses 168 `mus_Z1_Title`).
- A black cover hides the first 4 frames (`cover_can_draw` until
  `g.counter1 >= 4`, lines 31-38).

### 2.4 Input

`update_TitleScreen.gml:1-6`: **Start (`Input.Pause_pressed`) →
`room_goto_(4)`** (rmB_FileSelect) and clear the wide-view mask. That is the
entire title input surface.

---

## 3. FileSelect (rmB_FileSelect)

**Sources (in-scope core):** `FileSelect_Create.gml` (286),
`FileSelect_Step.gml` (291), `FileSelect_Main_update.gml` (85),
`FileSelect_Register_update.gml` (88), `FileSelect_Eliminate_update.gml` (70),
`FileSelect_cursor_move.gml` (80), `FS_cursor_char_move.gml` (43),
`FileSelect_Draw.gml` (136), `FileSelect_build_surfaces.gml` (88),
`FileSelect_build_surfaces_1.gml` (178), `FileSelect_udp.gml` (131),
`FileSelect_Room_Start.gml` (105), `FileSelect_register_file.gml` (166),
`FS_set_stats.gml` (24), `FS_set_options.gml` (23), storage layer §3.2.
Out-of-scope siblings (`FileSelect_*Rando*`, `build_surfaces_2` rando panel,
`FileSelect_Draw_Rando*`) are seams only.

### 3.1 State machine + cue cover

States (`Create:14-22`): `NULL(0) / MAIN(1) / REGISTER(2) / RANDO(3, OUT) /
ELIMINATE(4)`. Transitions run through `state=NULL` + a **cue system on
`g.counter1`** (`Step:41-86,169-179`): each transition zeroes `g.counter1`
and arms three cues — `cue_cover_start` (screen goes black),
`cue_change_state` (the state flips + cursors reset under the cover),
`cue_cover_stop` (cover lifts). Constants (`Create:201-218`):

| Transition | change_state | cover_stop | cover_start |
|---|---|---|---|
| room-entry → MAIN | `0A` = 8 | `0A` = 9 | — (starts covered) |
| MAIN → REGISTER | `1A` = 4 | `1A` = 5 | `1A` = 2 |
| REGISTER/RANDO → MAIN | `1B` = 13 | `1B` = 14 | `1B` = 10 |
| MAIN → ELIMINATE | `2A` = 5 | `2A` = 6 | `2A` = 2 |
| ELIMINATE → REGISTER | `3A` = 4 | `3A` = 5 | `3A` = 2 |
| slot picked → NextLife | `CUE_CHANGE_ROOM` = 8 → `room_goto_(5)` | | |

"Covered" = the whole frame clears to `p.C_BLK1` (`FileSelect_udp.gml:127-130`).
While covered no state update runs (`Step:180`). On state arrival the cursor
is forced to the LAST option then `cursor_move(state, 1)` wraps it to the
first legal one (`Step:50-60`).

### 3.2 The save-slot model (GM storage)

- **3 slots.** Files `SaveFile_1.txt / SaveFile_2.txt / SaveFile_3.txt` in
  `working_directory`, each one JSON map (`f_init.gml:28-34`;
  `init_save_files.gml` creates empties at boot with `save_name` = 8 spaces
  then `file_save(n, 1)` to stamp the eliminated-shape defaults).
- Key names (`f_init.gml:5-27`): `save_created, save_name, quest_num,
  death_count, level_atk, level_mag, level_lif, cont_pieces_hp,
  cont_pieces_mp, spells, items, skills, crystals, kakusu, keys, locks,
  pbags, link_dolls, quests, visited_rooms, fast_travel, _volume_sound,
  _volume_music` — plus unprefixed extras written by `file_save.gml:62-86`:
  `_DateTimeOfSave, _Quest0X_Duration, _Game_Complete_Count, _Skill_Cucco,
  _Cucco_Spell02_Acquired, _PBAG`, and by save-NPC/continue flow:
  `_Save_Town_Num, _XP` (`update_Dialogue.gml:46-55`,
  `ContinueSaveScreen_step.gml:44-48`). Rando adds `_Save_File_Settings`,
  seeds `_Rando_Seed_FileXX_QuestXX` (`get_file_seed_dk.gml`) and 3 sibling
  files per slot (`<prefix>_Rando_Data/_Rando_Spoiler/_RandoDungeonTilesetData.txt`,
  `file_save.gml:23-47`) — **all OUT; seam only.**
- Container model: hp/mp are stored as **hex-pair piece strings**
  (`cont_pieces_hp = "010102010301…"`, container# + piece#; 3 pieces per
  container, 3 containers min, 9 max; 1 container = 32 GM hp units:
  `f_init.gml:62-99`). New-file defaults: `set_save_props_def.gml` (quest 1,
  3 lives, levels 1/1/1, xp 0, empty bitfields, `reen = "_WestA_0000"`).
- Accessors: `get_saved_value(file, key, default)` /
  `set_saved_value` re-parse the cached encoded string in
  `global.dm_save_file_data["_Save_FileXX_Encoded"]`
  (`get_saved_value.gml`). `file_save(n, will_eliminate)` merges into the
  existing JSON (`file_save.gml:49-98`); `file_load(n)` (290 lines) restores
  every `f.*` field with clamps (`quest_num` 1-2, levels 1-9) and re-derives
  `xp` from `_XP` (`file_load.gml:22-50`); its rando tail (lines 96-283) is a
  seam.
- **Eliminate** = `file_save(n, 1)`: rewrite the file as
  `{save_name: "        "}` + `save_created = 0` stamp — files always exist.

### 3.3 MAIN state — slot select

Layout (`build_surfaces.gml`): header **"S E L E C T"**, column header
**"-NAME-     -LEVEL-"**, a 28-col menu frame (`dl_MenuFrame_TSRC` tiles from
`g.TS_MENU`), 3 slot rows 24px apart, then **"REGISTER YOUR NAME"** and
**"ELIMINATION MODE"** rows. Per-slot live draw (`FileSelect_Draw.gml:35-77`):

- name (8 chars, `f.dl_save_names`), colored `PI_GUI1` if registered else
  dark `PI_GUI2` (`udp.gml:1-11`);
- Link doll icon **667 `spr_Doll_PC_1a_WRB`** per row (`PI_PC1` when lit,
  `Draw:116-130`);
- quest-2 icon **668 `spr_2nd_quest_icon`** if `quest_num == 2`
  (`Draw:50-57`) — **seam: draw it if a legacy save says so; never create
  quest-2 runs**;
- deaths, 3-digit zero-padded (`Draw:58-66`);
- ATK/MAG/LIF level digits under stat icons (`Draw:67-75`,
  icons `global.SPR_ICON_ATK/MAG/LIF`, `Create:232-235`).
- Slot stats come from `dg_stats` (3×7) filled by `FS_set_stats.gml`:
  col 0 `save_created`, 1 `quest_num`, 2 `death_count`, 3-5 levels,
  6 `crystals`. **Col 6 (crystals) is never drawn** in `FileSelect_Draw` —
  the crystal sprite 549 that appears beside a slot belongs to the RANDO
  info panel (`build_surfaces_2.gml:360-395`, `draw_savefile_rando_info.gml`)
  — OUT. (UI_MENUS_PLAN Phase H line 253 lists "crystals" in slot stats;
  correct reading: fetched but unused for non-rando saves.)
- Cursor = animated **fairy** (sprites **665 `spr_FairyA` / 666
  `spr_FairyB`**, toggled every 4 frames on `!(timer & 3)`,
  `Step:222-227`; the port already ships both PNGs in `godot/assets/items/`).

Input (`Main_update.gml`): **SELECT (`Input.Magic_pressed`) or d-pad
vertical** (`GUI_NAV1_VER == 2` in this build, `g_Create.gml:44`; repeat via
`gui_tmr_cursor_v` — reload 16 on change / 7 held) moves the cursor;
`cursor_move` skips unregistered slots, hides REGISTER when all 3 slots are
full and ELIMINATE when none exist (`FileSelect_cursor_move.gml:6-52`).
**START on a slot** (lines 22-48): reset the mutable registries to defaults
(dm_spawn, PBags, dolls, keys, XP/HP lists, spell costs, xp_next, enemy
damage — lines 26-36), `set_save_props_def()`, `save_num_selected =
cursor+1`, **`file_load(n)`**, and since `g.mod_ContinueFrom` has the TWN2
bit (final value `DNGN|TWN1|TWN2`, `init_mod_control_props.gml:32-44`):
`f.reen_new_run = get_continue_reen()` (§4.5) — a loaded file resumes at its
save town. Then state→NULL, `g.counter1=0`, and at `counter1 ==
CUE_CHANGE_ROOM (8)` the Step body (`Step:91-167`) runs the new-quest
initializers — puzzle sequences `new_quest_init_puzzles(4)` (already
mirrored in port `save_game.gd:60-108`) and the `_Target_Game_Order`
shuffle-string (`Step:131-159`, unported; drives the tri-force-room order —
separate research topic) — and `room_goto_(5)` (NextLife). START on
REGISTER/ELIMINATE rows arms the cue transition (lines 49-84); Register
pre-picks the first empty slot (`Register_file_num`, lines 56-65).

### 3.4 REGISTER state — name entry

Layout (`build_surfaces_1.gml`, `_Register` arm): title strip
**" REGISTER YOUR NAME "** inline in the frame border, the 3 slot rows
(doll + name at the REGISTER positions), a **"RANDO"** row (+ON/OFF text —
seam, render OFF/grayed or omit), a **"DONE"** row, and the **character
table** in its own tile frame.

The char grid (`Create:38-53`):

```
dl rows:  "A B C D E F G H I J K"   (11)
          "L M N O P Q R S T U V"   (11)
          "W X Y Z - ."             (6 + 5 null pad)
          "0 1 2 3 4 5 6 7 8 9"     (10 + trailing space = 11)
CharTable_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ-." + "?????" + "0123456789 "
                  (44 cells; '?' = CHAR_NULL padding, unreachable)
CharTable_Text_CLMS = 11, rows = 4; cursor cell pitch 16px both axes
(Step:266-267: x = CURSOR_CHAR_X1 + (c % 11)<<4, y = CURSOR_CHAR_Y1 + (c div 11)<<4 + 16)
```

Cursor movement (`FS_cursor_char_move.gml`): d-pad ±1 / ±11 with wraparound
mod 44; landing on a `?` cell repeats the SAME step up to 5 more times until
a real glyph (so Down from "Y" jumps through the pad row into the digit
row). Sound `_CursorRegisterName`.

Row cursor (`Register_update.gml`): SELECT/d-pad-vertical moves between the
name row (only `Register_file_num`'s row is reachable — `cursor_move`
case `State_REGISTER`, line 61), RANDO (cursor 3, seam: START would enter
State_RANDO, lines 43-56 — OUT), and DONE (cursor 4). On the name row:

- **A or START** = write `CharTable_CHARS[cursor]` at position
  `REGISTER_new_save_file_name` (delete+insert, lines 30-33) **then advance**
  the position `(pos+1) % 8`; **B** = advance WITHOUT writing (line 26-35 —
  the `input_b_pressed` branch skips only the write). Sound `_ChooseChar`.
- Names are exactly **8 chars**, space-padded.
- Blinking cursors: two 8×8 `C_ORG2` rectangles (sprite 525 `spr_1x1_WHT`
  scaled) over the name position and the grid cell, visible on `timer & 8`
  (`Draw:132-136`).

**DONE** (cursor > 3, lines 57-88): if the slot is still unregistered —
all-spaces name becomes `"-"` (lines 63-78) — then
**`FileSelect_register_file(n)`** (`register_file.gml`):
`init_new_save_file(n, quest)` (= `set_save_props_def` + `file_save(n,0)` +
zero `_QuestXX_Duration`, `init_new_save_file.gml`), `cont_run_town_num=0` +
`_Save_Town_Num` stamp, seeds (seam), rando start-state overrides (lines
52-138, seam), `Rando_randomize_file` call (line 142-147, seam — no-op when
all settings off). **Quest-2 seam** (`register_file.gml:25-29`): non-rando, a
name containing "ZELDA" with everything else spaces → `_QUEST_NUM = 2`.
Port: record `quest_num=2` in the slot + show icon 668, but the run itself
stays quest 1 (out of scope). Then back to MAIN via cue `1B`.

### 3.5 ELIMINATE state

`build_surfaces_1.gml` `_Eliminate` arm: title **" ELIMINATION MODE "**,
the 3 rows + DONE (no RANDO row; `_Y2 = _Y1`). `Eliminate_update.gml`:
cursor stops only on registered slots or DONE (`cursor_move:67-78`); START
on a slot = blank the name, **`file_save(n, 1)`**, re-roll that slot's rando
seed (seam), cursor advances, sound **`_EliminateFile`**. DONE: if an empty
slot now exists → straight to REGISTER (cue `3A`), else back to MAIN (cue
`1B`) (lines 35-69).

### 3.6 Sounds + music

`Create:220-224`: confirm `_ChooseChar` / `_ItemDrop`, cursor
`_CursorSpellMenu` (options) and `_CursorFileSelect` (slots), plus
`_CursorRegisterName`, `_EliminateFile`. Room music theme: scene key
`"_FileSelect_00"` → theme `"_FileSelect"` (`Audio_Room_Start.gml:15-17`,
`RoomData_Create.gml:941 set_rm_data("_FileSelect_00", "_FileSelect")`).
Title theme registration for reference: `RoomData_Create.gml:940`
(`set_rm_data(rm_name, "_Title", …, "_Tile_Title_000")`).

### 3.7 NextLife hand-off (slot → game)

`rmB_NextLife` is a black interstitial (`NextLifeScreen_Create/Step/Draw`):
shows `save_name` dot-padded to 8 + `* <lives>` at `counter1 >= 5`, Link
idle pose at `>= 6`; at **`counter1 == 121`** it fires
`update_change_room_1a()` with `ChangeRoom_timer = ChangeRoom_ENTER_DURATION1+1`
(35; `g_Create.gml:2018`). `lives` here is GM's built-in global.
`g_Room_Start` on NextLife entry (`g_Room_Start.gml:214-, 362-391`):
FILE/CONT/DEAD all refill `f.hp/f.mp` to max; FILE additionally zeroes
`xpPending` and treasure-map marks; FILE/CONT reset
**`lives = STARTING_LIVES(3) + get_life_doll_count()`**
(`mod_START_RUN_LIVES = 1`, `init_mod_control_props.gml:28-29`;
`STARTING_LIVES = 3`, `g_Create.gml:1843`) and recompute `xpNext` from `f.xp`.
Then `update_change_room_1a` (`update_change_room_1a.gml:4-19`) picks the
destination by the **`coming_from`** latch (set on B-room entry,
`g_Room_Start.gml:49-62`: Title/FileSelect→FILE, ContinueSave→CONT,
Death→DEAD):

| coming_from | f.reen source |
|---|---|
| FILE | `f.reen_new_run` (§3.3: continue-town or `"_WestA_0000"`) |
| CONT | `get_continue_reen()` (§4.5) |
| DEAD | `dm_room_history[last-RmA + "_reen"]` — the reen recorded when the death room was entered (`g_Room_Start.gml:134-143`) |

---

## 4. Continue / GameOver flow

### 4.1 Death → rmB_Death

`PC_update_death.gml:8` → `room_goto_(3)`. `DeathScreen`
(`DeathScreen_Create/Step/Draw.gml`): flash arms at counter 4, beats **7
timer_b reloads** (21f each), background = `dg_color_seq` strobe (or solid
`C_RED3` when `p.BackgroundFlash_setting != 1`) with a **black Link
silhouette** clamped into view (fairy/cucco variants, `Draw:15-32`), then a
3-frame black tail → `f.death_count++; lives--;` → `lives > 0` ?
`room_goto_(5)` : `room_goto_(6)` (`Step:1-17`). **Already ported
faithfully** in `godot/ui/death_screen.gd` (constants pinned at lines 24-56).

### 4.2 rmB_GameOver

`GameOverScreen_Create.gml`: Ganon sprite **720 `spr_Game_Over_Screen`**
(bottom-center, `PI_MOB_ORG`), text "GAME  OVER" / "RETURN OF GANON" in
`PI_MOB_RED`, plays **`_GannonLaugh`** (line 12 — flow owns the trigger; the
audio campaign owns the asset), and applies the XP penalty
`f.xp = clamp(round(f.xp * 0.25), 0, 9999)` (`mod_Gameover_XP_PENALTY`,
`init_mod_control_props.gml:47-48`). Background `p.GameOverScreen_BGR_COLOR`;
`p_Room_Start.gml:290-293` also rewrites the MOB2 palette strip to
WHT/RED/BLK for this room. Timer **242** frames → `room_goto_(7)`
(`Step.gml`). Ported in death_screen.gd (`_enter_gameover`), minus the Ganon
art (source PNG available: `ZALiA-src/sprites/images/spr_Game_Over_Screen_0.png`).

### 4.3 rmB_ContinueSave

`ContinueSaveScreen_init/step/draw.gml`: options **CONTINUE / SAVE & QUIT /
QUIT ONLY** (cursor sprite **670 `spr_menu_bottle_icon`**), the framed
CAUTION text block, music theme `"_ContinueSave"`
(`Audio_Room_Start.gml:28-31`), BGR1 palette strip rewritten RED2/RED3
(`p_Room_Start.gml:294-297`). Select with START (`step.gml:42-52`):

- **CONTINUE** → dwell to counter 8 → `audio_group_stop_all(1)` +
  `room_goto_(5)` — through NextLife with `coming_from = CONT` → lives reset
  + `get_continue_reen()`.
- **SAVE & QUIT** → immediately `file_save(f.file_num, 0)` +
  `set_saved_value(f.file_num, "_XP", f.xp)` (lines 44-47; note the
  gameover-penalized xp is what gets saved), SAVE row blinks 8 times
  (`SaveFlash`, `draw.gml:58-66`), then at counter 72 → **`goto_title_rm()`**.
- **QUIT ONLY** → counter 32 → `goto_title_rm()` (no save).

Ported in death_screen.gd `_tick_continue_save` (cues pinned); `SAVE & QUIT`
and `QUIT ONLY` both call the **unbuilt `main.goto_title()`** (fallback =
re-enter, `death_screen.gd:359-365`).

### 4.4 Other roads to ContinueSave (documented, low priority)

- Overworld softlock escape: hold gamepad combo / Ctrl+Backspace while
  `overworld_paused` → `room_goto_(7)` (`g_Step.gml:33-54`).
- Options **FORCE GAMEOVER** → QuitAppMenu confirm → PC forced DEAD,
  xp penalty (unless `_ForceQuitPenalty` cleared), `f.death_count += lives;
  lives = 0;` → continue-save chain (`update_QuitAppMenu.gml:85-107`).

### 4.5 `get_continue_reen()` — THE continue-room rule

`gml_Script_get_continue_reen.gml` (23 lines), with
`mod_ContinueFrom = DNGN|TWN1|TWN2` (all bits set,
`init_mod_control_props.gml:32-44`):

1. **Dungeon rung** — only when `coming_from != coming_from_FILE`: take the
   last ACTION room from `g.dm_room_history` (`"_Last_RmA_Datakey"` → its
   `_RmName`); if `get_dungeon_num()` says it is in a palace, return that
   palace's **entrance exit-name**
   (`dm_rm[get_dk_dungeon_entrance(n)]`, default `"_WestA_0000"`; the
   `f.dm_rando` override on line 13 is a seam). I.e. **game-over inside a
   palace → CONTINUE restarts at that palace's entrance.**
2. **Town rung** — otherwise return
   `dm_town["_Continue_Exit_Town_Num" + hex(f.cont_run_town_num)]`, default
   `"_WestA_0000"`. `cont_run_town_num` = the town where the player last
   used a **save NPC** (`update_Dialogue.gml:46-50`: save dialogue sets it to
   `g.town_num`, `file_save`s, and stamps `_Save_Town_Num` into the slot;
   `register_file.gml:31-32` zeroes it for new files; `file_load.gml:46-49`
   restores it). **Game-over outside a palace → CONTINUE restarts at the
   last-saved town's continue exit.**
3. Fallback `"_WestA_0000"` (North Palace).

Called from: `FileSelect_Main_update.gml:42` (file start, FILE — dungeon
rung skipped → town/west), `g_Room_Start.gml:89` and
`update_change_room_1a.gml:12` (CONT).

**Port relation:** the port's `death_refresh()` (main.gd:1655) implements the
**DEAD** rung (life lost, lives remain → re-enter the room you died in at
its entry reen) — that matches GM (§3.7 DEAD row). What is missing is the
**CONT** rung after GAME OVER: GM does NOT rebuild the death room — it
re-enters at the palace entrance / continue town. The port's DeathScreen
`_reenter(true)` currently reuses death_refresh (documented divergence in
death_screen.gd:341-353).

---

## 5. Options menu

**Sources:** `OptionsMenu_Create.gml` (668), `update_OptionsMenu.gml` (147),
`OptionsMenu_Main_update.gml` (262), `OptionsMenu_Other_update.gml` (227),
`OptionsMenu_InputConfig_update.gml` (275), `OptionsMenu_AudioCustom_update.gml`
(256), `OptionsMenu_option_is_avail.gml` (204), `OptionsMenu_Draw*.gml`,
`load_game_pref.gml` (200) / `save_game_pref.gml` (75).

### 5.1 Where it lives

The OptionsMenu is persistent, pumped every frame from `g_Step.gml:56`, but
**only opens in ACTION rooms**: `update_OptionsMenu.gml:1-4` returns
immediately unless `g.room_type == "A"`, and the open gate re-checks
`g.gui_state == NONE && g.room_type == "A"` (lines 38-41). Opener = **the
'O' key (`OpenClose_Key_KEY = 79`, `Create:53`) or gamepad chord
GP_Other3+GP_Other4 held + GP_Other2 pressed** (line 28). It is NOT on the
title or file select. Open/close plays `_OpenGUI` with a row-reveal
animation (`anim_frame`, `ANIM_FRAMES_DEF = PauseMenu.Window_ROWS_DEF >> 1`).
It has its own gui_state (`gui_state_OPTIONS`) and restores the backup on
close.

### 5.2 MAIN page registry (`Create:86-154`) — dispositions

| Row | Behavior (cite) | Port disposition |
|---|---|---|
| SOUND (SND_VOL) | 0-10, L/R adjusts, gain = vol/10 on group 2, `save_game_pref()` each change (`Main_update:154-163`) | IN — Godot SFX bus |
| MUSIC (MUS_VOL) | same on group 1 (`:164-173`) | IN — music bus |
| AUDIO SET | L/R cycles `Audio.dl_AUDIO_SETS`; START on RANDOM-CUSTOM opens the per-track toggle page (`:174-232`, `AudioCustom_*`) | SEAM — port has one music set today; defer page |
| PLAYER SKIN | L/R cycles `pc.dm_skins` + live palette swap (`:233-256`) | SEAM — port has 1 skin sheet |
| EDIT CONTROLS | INPUT_CONFIG page: RIGHT/LEFT/DOWN/UP/MAGIC/PAUSE/ATTACK/JUMP + SET DEFAULTS + BACK, capture-next-press editing (`InputConfig_update`) | IN (own slice per plan Phase G) |
| FULLSCREEN STATE | toggle (also F key) | IN — Godot window mode |
| APP SCALE | window scale (also Ctrl+G) | IN — window scale |
| DEV TOOLS | 19-row debug page (`Create:221-278`) | SEAM — port has its own DebugMenu |
| OTHER | §5.3 | IN (subset) |
| RANDO OPTIONS | rando page (`Create:339-441`) | **OUT (fence)** |
| FORCE GAMEOVER | opens QuitAppMenu confirm → gameover chain (`Main_update:111-127`) | IN once the GameOver lane exists (S) |
| CLOSE | close (`Main_update:3-17`) | IN |

Navigation: vertical cursor with availability skip
(`option_is_avail` — every MAIN row returns 1; rando rows gate on save
settings; `Other_DOUBLE_JUMP` gates on `f.items & 134217728`), horizontal =
value edit. Fonts 652/653, arrow sprite 690 `spr_arrow_1b`, cursor 670.

### 5.3 OTHER page registry (`Create:446-581`) — dispositions

| Row | States / default | Port disposition |
|---|---|---|
| BACKGROUND FLASHING | color choice; default `p.BackgroundFlash_setting = 2` (`p_init.gml:682`) | IN (port has cast/death flashes) |
| DIALOGUE SPEED | 1-5; default `mod_DLG_SPEED = 2` (`init_mod_control_props.gml:30-31`) | IN |
| GAME FONT | cycles `dl_game_font`; default = sprite 649 (`g_Create.gml:326`) | SEAM until other font sheets extracted |
| MARK HIDDEN OVERWORLD EXITS | NO/YES; default 0 (`g_Create.gml:84`) | SEAM (OW sparkle marker unported) |
| HUD STATE | HIDE/MINIMAL/FULL; default 2=FULL (`g_Create.gml:89-93`) | IN — HUD ladder already planned (plan:349) |
| QUEST TIMER | HIDE/SHOW; default 0 (`g_Create.gml:38`) | SEAM (timer display unported) |
| TORCH LIGHTING | STAB/AUTO; default 1=AUTO (`g_Create.gml:87-88`) | IN — port torches support both |
| SCREEN SHAKE | OFF/ON; default **`g.ScreenShake_user_pref = 1`** (`g_Create.gml:247`) | IN — wire to `BossDirector.screen_shake_enabled` (already waiting) |
| BACKGROUND COLOR BLACK ONLY | OFF/ON; default 0 (`g_Create.gml:85`) | SEAM (GPU workaround, likely skip) |
| STAB FRENZY | OFF/ON (`mod_StabFrenzy`) | SEAM — gameplay-affecting; user gate |
| ALTERNATE OVERWORLD GRAPHICS | Anarkhya OW art | SEAM (art set not extracted) |
| IT'S HALLOWEEN? | spooky music/art | SEAM |
| FEATHER ITEM (DOUBLE JUMP) | only if `items & (1<<27)` | SEAM — gameplay item |
| GRAPHICS EFFECTS EDITOR | GEE shader page | OUT of Phase G (retro shader stack) |
| BACK | | IN |

### 5.4 Preferences persistence

`UserPreferences.txt` (JSON, `save_game_pref.gml` / `load_game_pref.gml`) —
saved on every single option change. Full in-scope key list: `_volume_sound,
_volume_music, _Music_Set, _Fullscreen, _Window_Scale, _PC_Sprite_Set,
_Background_Flashing, _Screen_Shake, _Dialogue_Speed, _Game_Font,
_Torch_Lighting, _HUD_Type, _Quest_Timer_Show, _Frenzy_Stab,
_Input_Preferences` (+ rando/dev/GEE keys — seams; `save_game_pref.gml:4-41`).
Loaded once at boot (`obj_start_Create.gml:85`). Port proposal:
`user://prefs.json` (plan Phase G already says this) with the same key names
for greppability.

---

## 6. Port integration proposal

Current port state (verified): `main.gd:607-635` — `enum Mode { BOOT,
SIDE_SCROLL, OVERWORLD }` + `_set_mode()` choke point; boot goes
`_ready → _show_scene(HOME_SCENE "TownA_000")` (main.gd:256,364,424-440)
with `--scene= / --overworld / --owcell=` fast paths;
`MenuDirector.GuiState {NONE, PAUSE, LEVEL_UP, DEATH}` pumps modals in the
A1 slot (menu_director.gd:12); the DeathScreen chain is DONE as one modal
(death_screen.gd) except `goto_title()`; `SaveGame` is a single static
`user://save.json` (save_game.gd:6).

### 6.1 Mode additions (SceneDirector lanes)

```gdscript
enum Mode { BOOT, TITLE, FILE_SELECT, SIDE_SCROLL, OVERWORLD }
```

- **TITLE and FILE_SELECT are SceneDirector modes, not MenuDirector
  states** — GM models them as rooms (whole-frame owners with their own
  music and no sim), and MenuDirector's contract is "modal over a live
  action room". `_tick_title()` / `_tick_file_select()` delegate to
  `ui/title_screen.gd` / `ui/file_select.gd` (mirroring how
  `_tick_side_scroll` delegates to `_menus.tick`).
- The NextLife interstitial does NOT need a mode: it is already a
  DeathScreen phase; file-start reuses it by opening the DeathScreen modal
  directly in its NEXTLIFE phase after `_show_scene` (or an equivalent
  90/121-frame black overlay inside the FILE_SELECT→game transition).
  Keeping GM's `coming_from` trichotomy explicit in one enum
  (`ReentryKind {FILE, CONT, DEAD}`) is recommended — it decides lives
  reset + reen source (§3.7 table).
- **`goto_title()`** (new, on main): mirror `goto_title_rm.gml` —
  stop music (`music_player.stop()`), clear transient state
  (`pc_lock`-analogues, boss/camera state via the existing scene teardown),
  reset the future reen field to `"_WestA_0000"`-equivalent
  (`HOME-of-run scene`), clear the room-history analogue (death-room
  snapshot fields), `_set_mode(Mode.TITLE)`. DeathScreen `_quit_to_title`
  already calls it by name (death_screen.gd:359-365).
- **HOME_SCENE interaction** (plan Phase I already states this): default
  boot becomes BOOT → 7-frame gray/black flash → TITLE. The current
  `HOME_SCENE` fast path (Saria/TownA temp start, main.gd:424-440) and all
  `--scene=/--overworld/--owcell/--debugpal` launches must SKIP the title
  (straight to SIDE_SCROLL/OVERWORLD as today) or every probe/soak breaks.
  Suggest: title only when NO scene-selecting flag is present and a new
  `--title` flag for testing it headless; keep the temp start behind
  `--home` during transition.

### 6.2 New files

- `godot/ui/title_screen.gd` — starfield tables + crawl + `_Title_00` tile
  render (tile JSON already in `godot/data/rm_tile_data/Title/Title_000.json`)
  + logo/sword sprites; scroll cadence 1px/4f; **music-position sync**: port
  analog = reset the crawl when the title music stream loops
  (`AudioStreamPlayer.get_playback_position()` wrap detection — same
  prev/curr comparison GM uses). Start → FILE_SELECT.
- `godot/ui/file_select.gd` — MAIN/REGISTER/ELIMINATE with the cue-cover
  timings (§3.1 table), fairy cursor, char grid, cursor-skip rules.
- `godot/ui/options_menu.gd` (Phase G) — reduced registry per §5.2/5.3
  dispositions + `user://prefs.json`.
- Art extraction: add the lane sprites to the port pipeline —
  718/719/663 (title), 720 (Ganon), 667/668/670/690 (fileselect/options),
  665/666 already shipped. All PNGs exist at `ZALiA-src/sprites/images/`
  (verified: `spr_Title_screen_Title_0.png`, `spr_Title_screen_Sword_1a_0.png`,
  `spr_Game_Over_Screen_0.png`, `spr_Doll_PC_1a_WRB_0.png`,
  `spr_2nd_quest_icon_0.png`, `spr_copyright_char_0.png`,
  `spr_menu_bottle_icon_0.png`, `spr_arrow_1b_0.png`).

### 6.3 SaveGame multi-slot mapping

Keep the flat JSON but make the store slot-addressed:

- `user://save_<n>.json` for n = 1..3 (GM: `SaveFile_<n>.txt`), same schema
  as today's `save.json` **plus** the slot-card fields the FileSelect needs:
  `save_created` (bool), `save_name` (8-char), `quest_num` (1; 2 only as
  legacy display seam), `death_count` (exists via Player.on_death — persist
  it), `game_completed_count`, `_Save_Town_Num` (int town id — written by the
  save-NPC path when towns get save NPCs; 0 until then). GM's `level_mag/lif`,
  `skills`, `lives` are already in the port schema (save_game.gd:195-213).
- Migration (user decision recorded in plan Phase H): existing
  `user://save.json` → slot 1 with `save_created = 1`, `save_name = "LINK"`
  space-padded; or discard.
- `SaveGame.load_save()/save()` grow a `slot` parameter + a static
  `active_slot`; `FS_set_stats` analog = a light `read_slot_card(n)` that
  parses only the card fields (do not hydrate Player statics).
- Eliminate = write the empty-card file (`save_created = 0`, blank name) —
  matches GM "files always exist" (§3.2), which keeps `read_slot_card`
  branch-free.
- Options prefs go in `user://prefs.json`, NOT in the save slots (GM keeps
  volumes/fullscreen/etc. per-install in `UserPreferences.txt`, §5.4).

### 6.4 Continue-rule adoption (death lane fix, independent of title work)

Adopt §4.5 in `death_screen.gd::_reenter(true)` (the CONT path): instead of
death_refresh-in-place, resolve the continue scene —
(a) if the death scene's dungeon id ≠ 0 → that palace's entrance scene +
entry exit (port analog of `get_dk_dungeon_entrance`; the dungeon-entrance
reen data lives in `dm_rm` — needs a small extractor addition or a lookup in
existing exits data), (b) else the last-save town continue exit
(`_Save_Town_Num`; until save NPCs exist, the slot's saved `scene` is the
honest stand-in), (c) else the North-Palace start scene. The DEAD path
(life remaining) stays exactly `death_refresh()` — already GM-correct.

---

## 7. Proposed probe pins (all literals GML-derived, cite in probe comments)

1. **Boot flash**: 7 frames before title; frames 0-2 clear 0x747474, 3-6
   black (`obj_start_Create.gml:32,34`; `obj_start_Step.gml:1-12`).
2. **Title scroll**: 1px per 4 frames; scroll starts at phase
   `counter>>8 == 8`; counter starts 256; shooting star = 24 steps of
   (+3,+2) every 4th frame; re-arm at counter 364
   (`TitleScreen_Create.gml:124-145`, `update_TitleScreen.gml:17-47`).
3. **FileSelect cue table**: the §3.1 matrix (change 8/4/13/5/4, stop
   9/5/14/6/5, start 2/10/2/2, room-change 8)
   (`FileSelect_Create.gml:201-218`).
4. **Char grid shape**: 4 rows × 11 cols, 44-cell wrap, `?`-skip repeats ≤5,
   16px cell pitch, name length 8, `(pos+1)%8` advance, blank→"-"
   (`FileSelect_Create.gml:38-53`, `FS_cursor_char_move.gml`,
   `Register_update.gml:30-35,75-78`).
5. **Cursor skip rules**: MAIN skips unregistered slots / hides REGISTER
   when full / hides ELIMINATE when empty; ELIMINATE stops only on
   registered+DONE; REGISTER name-row locked to `Register_file_num`
   (`FileSelect_cursor_move.gml`).
6. **Slot card fields**: name8 / quest icon iff quest_num==2 / deaths
   zero-padded to 3 / atk/mag/lif digits; crystals col fetched but NOT drawn
   (`FS_set_stats.gml`, `FileSelect_Draw.gml:35-77`).
7. **Slot schema round-trip**: register → the `set_save_props_def` defaults
   (lives 3, levels 1/1/1, quest 1, `reen "_WestA_0000"`, containers 3+3);
   eliminate → `{save_created:0, save_name:"        "}` shape
   (`set_save_props_def.gml`, `file_save.gml:8-21,62-86`).
8. **NextLife cues**: info at counter1≥5, Link at ≥6, room change at ==121,
   counter1 starts 2; FILE/CONT lives = 3 (+dolls when doll inventory
   lands); hp+mp refilled on FILE/CONT/DEAD
   (`NextLifeScreen_Create.gml:3-6`, `g_Room_Start.gml:362-391`).
9. **Continue-room rule cases** (§4.5): (a) die in palace, game over,
   CONTINUE → palace entrance; (b) game over in the wild after town-save →
   town continue exit; (c) fresh file → `_WestA_0000`; (d) life lost (not
   game over) → same room's entry reen (`get_continue_reen.gml`,
   `update_change_room_1a.gml:4-19`, `g_Room_Start.gml:83-90,134-143`).
10. **GameOver**: timer 242, xp `round(xp*0.25)` clamp 9999, Ganon hidden
    for the final 2 frames (`timer > 2` draw gate), `_GannonLaugh` on entry
    (`GameOverScreen_*.gml`). ContinueSave dwell cues 8/72/32 + save-first
    ordering (already pinned in death_screen.gd — extend probe_ui to assert).
11. **Options defaults**: screen_shake 1, HUD 2, torch AUTO(1), flash 2,
    dlg speed 2, quest timer 0, volumes 5/10 (`g_Create.gml:38,87-93,247`,
    `p_init.gml:682`, `init_mod_control_props.gml:30`,
    `Audio_Create.gml:131-134`); options only openable in action rooms
    (`update_OptionsMenu.gml:1-4,38-41`).

---

## 8. Sizing

| Piece | Size | Notes |
|---|---|---|
| `goto_title()` + Mode.TITLE/FILE_SELECT lanes + boot flash | **S/M** | Mode enum + choke point already exist; flash is trivial; wiring `--scene` skip paths is the care point |
| Title screen visuals (starfield/crawl/tiles/logo/sword) | **M** | data + art all available; music-sync loop is the fiddly part |
| Title/lane sprite + music extraction additions | **S** | 8 PNGs from ZALiA-src; `_Title`/`_FileSelect`/`_ContinueSave` themes via existing extract_music.py pattern |
| SaveGame multi-slot schema + migration | **M** | mechanical but touches every SaveGame call site (`slot` param) + user migration decision |
| FileSelect MAIN screen + cue covers + fairy cursor | **M** | |
| FileSelect REGISTER (char grid) + ELIMINATE | **M** | grid logic is small; layout fidelity is the time |
| Options Phase G (reduced MAIN+OTHER, prefs.json) | **M** | registry + per-row dispositions above; INPUT_CONFIG rebind its own slice (M) |
| Continue-rule adoption (CONT rung) | **S/M** | S if palace-entrance reen already derivable from exits data; M if extractor addition needed |
| GameOver polish (Ganon art, `_GannonLaugh` hookup) | **S** | chain already built |
| FORCE GAMEOVER row + QuitAppMenu confirm | **S** | after the lanes exist |

---

## 9. Open questions

1. **Migration of `user://save.json`** → slot 1 vs discard (plan Phase H
   gate; user decision).
2. **HP units**: slots store GM container hex-pairs (32 units/container);
   the port runs option-(ii) units (plan header). Adopt GM units at schema
   time or store port units + convert for display? (Plan says revisit at
   Phase H.)
3. **Palace-entrance reen data**: `get_dk_dungeon_entrance` reads `dm_rm` —
   confirm the port's exits/scene data already contains each dungeon's
   entrance reen or extend an extractor (affects §6.4 sizing).
4. **Save NPCs**: `_Save_Town_Num`/`cont_run_town_num` only matter once the
   town save-dialogue path is ported (`update_Dialogue.gml:46-55`). Until
   then, is "slot's saved scene" an acceptable continue-town stand-in?
5. **Title music timing track**: GM syncs the crawl to a silent duplicate
   stream; the port can read the audible stream's position directly — any
   fidelity reason to keep a separate timing clock? (Believed no.)
6. **`_Target_Game_Order` shuffle** (`FileSelect_Step:131-159`) — consumed
   by the Great-Palace/endgame room ordering; not a menu concern but it is
   generated at slot-select. Needs its own research note before the endgame
   wave (flagged, not sized here).
7. **NextLife lives display**: GM shows GM-global `lives` AFTER the
   g_Room_Start reset when coming from FILE/CONT (i.e. already-reset 3+dolls)
   but pre-reset when from DEAD? — No: g_Room_Start runs on room entry,
   before the screen's first draw, for ALL three; FILE/CONT reset applies,
   DEAD skips the reset (keeps the decremented count). Port death_screen.gd
   currently resets lives in `_reenter` (on EXIT of NextLife) — display-order
   nuance: GM shows the fresh 3 on the CONT NextLife screen, the port shows
   the pre-reset count. One-line fix when the lanes land (move the reset to
   `_enter_nextlife(true)`).
