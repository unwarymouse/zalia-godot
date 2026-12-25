# Rendering, audio & UI

Areas **11** (rendering), **10** (audio), **13** (UI) of the
[docs/gm](README.md) set.

---

## §1 Rendering

### 1.1 The palette pipeline (per-pixel swap shader)

All sprite color comes from **one shader**: `global.Pal_Shader`
(`extracted/meta/shaders.json`; set up by
`gml_Script_pal_swap_init_system.gml`). `pal_swap_set(image, palette_index)`
(`gml_Script_pal_swap_set.gml:1-30` [V]) guards on `global.use_pal_swap`,
sets the shader, binds the palette image texture (surface or sprite —
`global.palette_image_IS_SURFACE`) to `global.Pal_Texture`, and passes
texel size + index uniforms; `pal_swap_reset()` unsets. Draw helpers
(`draw_sprite_(sprite, subimg, x, y, [palidx], …)`) wrap every draw with
the right palette index.

- Palette image geometry: width = palettes-per-scene, height =
  `global.COLORS_PER_PALETTE` (8); serialized palettes are strings of
  6-char color entries (`global.PAL_CHAR_PER_COLOR`), mutated with
  `change_pal`/`strReplaceAt` and located with `get_pal_pos`
  (`gml_Script_change_pal.gml`, `gml_Script_get_pal_pos.gml`).
- Palette indices (`PI_*`) and the lit/dark set model:
  [GLOBALS_CONSTANTS.md](GLOBALS_CONSTANTS.md) §1.3. Scene palettes are
  cached per scene (`dm_scene_palette`, key `"<scene>_BGR"`) and loaded
  from the tile JSONs (`get_palette_via_file_data`).
- Strobe/flash sequences: `dg_PI_SEQ` (stun strobes), `dg_pal_seq` — driven
  each frame by `p.update_Pallete_1a()` (g_Step_A2 #4, ENGINE_SPINE §2.3).
- The port's equivalent is per-object swap **materials** baked from
  `godot/data/palettes.json` — same table, different mechanism.

### 1.2 Depth model

Numeric GM depth sorts everything (lower = in front):
`dl_TILE_DEPTHS = [128,144,160,176,224,240,256,272 | −128,−144,−160,−176,
−224,−240,−256,−272]` — 8 BG slots behind sprites, 8 FG in front
(`gml_Script_g_Create.gml`); tile layers pick slots by their BG/FG name
tags ([ROOMS_DATA.md](ROOMS_DATA.md) §1.4). GOBs sit at −26/−16, clouds
+280, PC shadow 127; managers park far in front (g −283, Audio −281,
f −279) but draw GUI-space. Port z-ladder mapping: GM_ARCHITECTURE §1.

### 1.3 View & window

480×270 view (`VIEW_W/H`), camera clamped to the room with page-lock bits
(`view_lock`, `_View_Data` — ENGINE_SPINE §1.4 step 13), helpers
`viewXL()/viewXT()/viewXC()/viewYB()…`. Window scale
`g.WindowScale_scale` → `window_set_scale` at boot
(`gml_Script_obj_start_Create.gml:86`). The camera runs twice per frame
around the object pump (`update_view_1`, g_Step_A2 #9/#14).

### 1.4 Surfaces & transitions

Pre-rendered UI surfaces: FileSelect `MAIN/REGISTER/ELIMINATE_surf`,
PauseMenu `MenuFrame_srf_SPELL/ITEM/MAP`, DialogueWindow
`WINDOW_FRAME1/2_SRF`, TitleScreen `dl_STAR_SKY` (4 animated star
surfaces), story text `Story_srf` — rebuilt on room start when lost
(`FileSelect_build_surfaces*`). Screen transitions are timer-driven fades
in `update_change_room` (leave durations, fall-scene variant —
ENGINE_SPINE §2.2 #10) plus `draw_falling_scene` for pit deaths. Rain and
star-sky overlays draw from `g_Draw` (`gml_Object_g_Draw_0.gml`).

### 1.5 Actor draws

Per-object `scr_draw` bindings (`"_draw_"+name`) render layered composites
at (x, y) minus each sprite's origin, mirrored by `xScale`
(GM_ARCHITECTURE §1/§8 — the draw model the port's `draw_gm` replicates);
`drawSprOutline` for outlines, `brightness`/`GO_pal_*` for tint states.
The PC's pose compose is `PC_udp` (PLAYER_AI §1.1).

---

## §2 Audio

### 2.1 The registry (`gml_Script_Audio_Create.gml`, 4,271 lines)

Everything audio is a **theme registry** in the Audio object's `dm`:
`add_sound_data(asset, volume, theme_name, audio_set[, intro_asset])`
(`gml_Script_add_sound_data.gml:1-12` [V] — volume clamped 0–1) registers
each track under a string theme (`"_StrikeEnemy"`, `"_Overworld_Standard"`,
`"_Saria"`, …) per **audio set**. Playback resolves
`get_audio_theme_track(theme)` → the current set's asset;
`aud_play_sound(track)` plays.

- **Audio sets** (13, selectable in Options): `"_Default"` (NES),
  `"_Zelda2_FDS"`, `"_Nikos8BitStereo"`, `"_Zelda1"`, `"_Castlevania2"`,
  Isabelle/SteelCrescent/Wyng packs, `"_Random1"`, `"_RandomCustom"` —
  `dl_AUDIO_SETS`, current in `audio_set`.
- **Groups**: music = group 1, SFX = group 2
  (`Audio_Create:19-20` [V]); volumes 0–10 sliders →
  `audio_group_set_gain(group, vol/10, 0)` (`:133-135` [V]).
- **Music**: per-scene themes assigned in `set_rm_data`
  ([ROOMS_DATA.md](ROOMS_DATA.md) §1.3), many with intro tracks (the
  5-arg form); zone/town/palace theme names in the port's
  `godot/data/music.json`; full SFX theme table in
  `godot/data/audio_themes.json` (both GM-extracted — reference, not
  restated).
- `Audio_update()` runs early in g_Step (#7) — track sequencing/loops;
  `Audio_Room_Start` starts scene music.

---

## §3 UI

All menu screens are objects with their own Draw events (the only non-`g`
draw owners — census in OBJECTS_SCRIPTS §2.3 appendix); their *input*
runs inside the frame via `update_menus`/`update_OptionsMenu`/
`update_QuitAppMenu` gates (ENGINE_SPINE §2.2-2.3), so the sim freezes
while they're open (the A2 gate).

### 3.1 HUD (`gml_Script_HUD_Draw.gml`; instance created per room —
`g_Room_Start` tail, ENGINE_SPINE §1.4 step 14)

Meters draw as: fill bar = **sprite 525 stretched** to `MeterFill_w_*` at
`MeterFill_COLOR_*`, then container row, then `MeterHead_SPRITE_*`
(`HUD_Draw:6-27` [V] — MP first, then HP). Level icons (ATK/MAG/LIF =
sprites 669/670/671) with `f.level_*` digits; XP text; lives (icon 672) and
keys (icon 673) counts; queued-spell icon + name. Whole HUD renders under
`PI_MENU1`. The `p_Draw` chain (`gml_Object_p_Draw_0.gml` → `p_Draw`,
`p_Draw_1`) owns PC-attached presentation.

### 3.2 Menus & screens (owners + states)

| screen | scripts | states/notes |
|---|---|---|
| Title | `TitleScreen_*`, `update_TitleScreen` | starfield surfaces + scroll; Pause → FileSelect (ENGINE_SPINE §1.3) |
| FileSelect | `FileSelect_*` | `State_MAIN / REGISTER / ELIMINATE`; 3 slots (name/quest/deaths/levels); rando pages; pick → `file_load` → NextLife |
| Pause subscreen | `PauseMenu_Draw` + `_draw_spell_menu/_draw_inventory/_draw_map` | 3 tabs (SPELL/ITEM/MAP), L/R tab nav, area-name footer, frame surfaces |
| Level-up | `LevelUpMenu_*` | ATK/MAG/LIF pick at threshold (SAVE_INVENTORY §2.5) |
| Options | `OptionsMenu_Draw_Main/_InputConfig/_AudioCustom/_DevTools/_RandoOptions/_Other` | 5+1 sub-pages |
| Game-over chain | `DeathScreen_*`, `GameOverScreen_*`, `ContinueSaveScreen_*`, `NextLifeScreen_*` | death → continue/save → NextLife re-entry (ENGINE_SPINE §1.3) |
| Quit dialog | `QuitAppMenu_*` | frame-gating confirm |

### 3.3 Dialogue windows

`DialogueWindow` (persistent) + `update_Dialogue(_1a)`:
**letter-by-letter** typing via `writ_char_pos/writ_line_idx` with the
`"_TypeChar"` tick (`gml_Script_update_Dialogue.gml:24-89` [V]); `<` and
`>` are line/segment control characters embedded in the text data
(`:171-172,236` [V]; source format ROOMS_DATA §2.4). Frames render from
pre-built tile surfaces (`WINDOW_FRAME1_SRF` standard, `2` shop variant)
under `PI_GUI1`; font sprite selectable via `dl_game_font` (default 649).
Dialogue GUI states (`gui_state_DIALOGUE1/2/3`) keep A1 menus + timers
alive while freezing A2 (ENGINE_SPINE §2.2 #13/#15).

Deep mechanics (verified 2026-07-05 for the port's dialogue upgrade):

- **Control chars** (`g_Create:315-317` [V]): `CHAR_BLANK = "_"`,
  `CHAR_END_LINE1 = "<"`, `CHAR_END_LINE2 = ">"`. The char writer
  (`update_Dialogue.gml:383-411` [V]) advances `writ_line_idx` on EITHER
  line-end char (they differ only in the post-char delay: `dg_DIALOGUE_
  DELAYS` cols 2 vs 3, `:427-433`); `_` writes a blank, and a run of two
  blanks fast-forwards the writer (`:389-392`). Lines accumulate in
  `dl_lines_written` — one list entry per line.
- **No pagination — the window auto-fits.** `DialogueWindow_Draw.gml:96-122`
  [V] draws `min(writ_line_idx + 1, _SECTIONS − 1)` lines at a **16-px
  pitch** (`_y = _y1 + (_i << 4)`); the window's row count comes from the
  dialogue's own line count, so long dialogues make TALLER windows
  (reference screenshot `screenshots/game maker npc dialog - save
  lady.png`: a 4-line floating window near the speaker). There is no page
  system.
- **Chrome** (same reference): white double-line frame over a blue fill
  with red corner squares — the prebuilt `WINDOW_FRAME1_SRF` look.
- Per-char delay comes from `dg_DIALOGUE_DELAYS[mod_DLG_SPEED]` (col 1
  normal chars; `TYPE_ZLDA2` shrine text uses a fixed 12); attack-press
  skips to the end when the skip type allows (`:370-383`).

Port status (2026-07-05): dialogue_box.gd implements the auto-fit window,
16-px pitch, both line-end chars, and the frame chrome; divergences (noted
in notes/UI_MENUS_PLAN.md): bottom-centre placement (GM floats the window
near the speaker), fixed 1-frame char delay, no `_TypeChar` tick yet.
