# OPTIONS PARITY CAMPAIGN — plan of record

User directive (2026-07-12): bring the port's O-key options screen to parity
with the GM one. **All coding by the session leader — NO sub-agents.**
Research → this plan → phased coding, each phase gated on the full 7-probe
suite (zero SCRIPT ERRORs) before the next begins; fresh export at the end.

Port baseline: `godot/ui/options_menu.gd` = the W4 reduced two-page menu
(MAIN: volumes + FORCE GAMEOVER + OTHER; OTHER: flashing/dlg-speed/HUD/
quest-timer/torch/shake). Everything below is the delta.

---

## GM ground truth (all cited)

### Window & chrome (OptionsMenu_Create/udp/update/Draw)

- **Geometry** (`udp_OptionsMenu.gml`): drawX = `((view_xl_og+40)>>4)<<4`
  clamped to `[viewXL+32, viewXR-32-w]`; drawY = `viewYT + viewYT_OFF`
  (viewYT_OFF = 0 since Window_H = viewH rounded — Create:632-637).
  Main_CLMS = max(CLMS+10, OPTION_TEXT_WIDTH_MAX/8 + 10) where CLMS =
  (GUI_WIN_CLMS2+2); Main_ROWS = viewH/8. Cursor_xl = drawX+10;
  TextArea1_xl = Cursor_xl+10; TextArea2_xr = drawX+w−12.
- **Backing** (`OptionsMenu_Draw.gml:25-28`, the `switch(3)` live case):
  one 525-stretch rect at (drawX+2, drawY+2, w−4, h−4), color 0 BLACK at
  **alpha 0.9** — the GM window is a translucent black sheet, not opaque.
- **Frame** (`Draw.gml:31-66`): 8px tile ring from `g.dl_MenuFrame_TSRC`
  [0]=horizontal bar, [1]=vertical bar, [2]=corner — drawn through PI_MENU1
  (PI_GUI1). The port's PauseMenu already draws this exact frame
  (`_draw_frame` in pause_menu / file_select `_draw_frame` uses the same
  TSRC ring) — REUSE that pattern. **Corner handles** = TSRC[2] corner
  tiles (the red squares in the screenshot are the corner tile art).
- **Info divider** (`udp:46-55`): a horizontal frame bar INSIDE the window
  at row `draw_rows_max − 6`, drawn on MAIN/DEV_TOOLS/RANDO/OTHER pages;
  the description area starts at divider+9 (`Info_yt`), Info_xr = xr−16.
- **Open/close animation** (`update_OptionsMenu.gml:57-80,119-136` +
  `udp:19-26`): rows revealed = `anim_frame << 1` until anim_frame ==
  ANIM_FRAMES_DEF (= PauseMenu Window_ROWS_DEF >> 1); OPENING1 plays
  `_OpenGUI`, timer=2 between frames... actual cadence: OPENING_ANIM ticks
  anim_frame++ each frame once timer(2) expires the first time (timer only
  set once → per-frame growth after). Close = same in reverse with a second
  `_OpenGUI`. Port: animate `draw_rows_count = anim_frame*2` rows of the
  window per frame, input disabled until fully open.
- **Header** (`Draw.gml:71-100`): centered `-OPTIONS-` (or the page name:
  EDIT CONTROLS / DEV TOOLS / OTHER / RANDO OPTIONS / CUSTOMIZE RANDOM
  AUDIO) at drawY + font_h, PI_MENU1.
- **Footer descriptions** (`Draw_Main.gml:258-296`): rows 2..4 of the
  focused row's registry entry drawn at Info area with `draw_text_plus`
  (word-wrap to Info_xr), 4px pad between entries. For MUSIC_SET /
  PC_SPRITES / APP_SCALE the first description line is prefixed with the
  ◄ ► arrow pair (sprite 690, mirrored + normal, 6px apart).
- **Cursor** = sprite 670 (spr_Menu_Cursor?) centered at (Cursor_xl+w/2,
  row_y+font_h/2). Selected row text = PI_MENU1 (bright), others PI_MENU2
  (GUI3 dimmer). Port equivalent: bottle cursor + C_WHT1 vs C_GRY1 (already
  the port convention).

### MAIN page registry (Create:86-162) — row order, labels, descriptions

| row | label | desc line 1 | extra desc |
|---|---|---|---|
| SND_VOL | `SOUND ` | SOUND-FX VOLUME | |
| MUS_VOL | `MUSIC ` | MUSIC VOLUME | |
| MUSIC_SET | AUDIO SET | : CYCLE THROUGH SETS | PRESS START ON RANDOM-CUSTOM... |
| PC_SPRITES | PLAYER SKIN | : CYCLE THROUGH PLAYER SKINS | THESE ARE ONLY COSMETIC... |
| INPUT_CONFIG | EDIT CONTROLS | INPUT CONFIGURATION FOR CONTROLLERS | |
| FULLSCREEN | FULLSCREEN STATE | TOGGLE FULLSCREEN | 'F'-KEY WILL ALSO TOGGLE FULLSCREEN |
| APP_SCALE | APP SCALE | : ADJUST THE APP'S SCALE | CTRL(OR CTRL+SHIFT) + 'G'-KEY ALSO WORKS |
| DEV_TOOLS | DEV TOOLS | VARIOUS DEVELOPMENT TOOLS: APP PERFORMANCE, HITBOXES, XY COORDS, ETC... | |
| OTHER | OTHER | VARIOUS OTHER OPTIONS: DIALOGUE SPEED, BACKGROUND FLASH COLOR, ETC... | |
| RANDO | RANDO OPTIONS | VARIOUS RANDOMIZATION RELATED OPTIONS | |
| FORCE_GAMEOVER | FORCE GAMEOVER | WARP TO THE CONTINUE-SAVE SCREEN | NOTE: DOING THIS IS CONSIDERED A GAME OVER |
| CLOSE | CLOSE | CLOSE THE OPTIONS MENU | |

Row spacing (`Draw_Main:18-44`): default +4 above; MUS_VOL +1;
MUSIC_SET +4; PC_SPRITES +8; INPUT_CONFIG +2; FULLSCREEN +4; CLOSE +8;
each row then advances font_h (PC_SPRITES advances to below its preview).

- **Volume rows** (`Draw_Main:62-89`): text = label + "+"×lvl + "."×(10−lvl)
  + pad + number; then lvl filled 6x6 squares (525 stretch, palette W color)
  over the "+" glyph cells. ◄►/arrows adjust 0..10 (`Main_update:154-172`),
  saving prefs + live gain.
- **AUDIO SET row** (`Draw_Main:98-118`): label + ": " + creator-name
  lookup `_Audio_Set_Creator_Name<set>` (fallback the set id); "_RandomCustom"
  appends " (PRESS START)". ◄► cycles `dl_AUDIO_SETS` w/ live re-sync of the
  playing track position (`Main_update:174-231`).
- **PLAYER SKIN row** (`Draw_Main:119-176`): label + " idx+1/count: NAME";
  below: "BY: " + creator (comma-split, one part per line, +2 pitch);
  live preview `draw_pc_skin(x, y, 1,1, behavior_WALK1 + PCSpriteWalk_frame,
  0, -1, -1, PI_PC1)` — walk anim ticks every 4 frames through 3 frames
  (Create:50-52, update:7-15). ◄► cycles skins (`Main_update:233-255`):
  set `_Current_Idx`, `Skin_image`, apply `get_pc_skin_palette` into the
  room palette PC slots, save prefs.
- **FULLSCREEN row** (`Draw_Main:177-202`): right-aligned state text
  FULLSCREEN/WINDOWED at TextArea2_xr. Toggle handled in
  `update_game_window_1a.gml:58-77`: confirm press OR ◄► while the row is
  focused (also global 'F'). On leaving fullscreen restores WindowScale.
- **APP SCALE row** (`Draw_Main:203-226`): right-aligned "xN (WxH)" only
  while windowed. ◄► steps scale (`update_game_window_1a:78-98`, also
  global CTRL+G / CTRL+SHIFT+G), forces windowed.
- Navigation (`Main_update:129-148`): vertical wraps and SKIPS unavailable
  rows (`OptionsMenu_option_is_avail` — on MAIN all 12 return 1; port keeps
  RANDO listed but greyed/no-op per the quest-2 scope ruling).
- Sounds: cursor `_CursorSpellMenu`, confirm `_ChooseChar`, back `_Stab`,
  open/close `_OpenGUI` (Create:41-43).

### EDIT CONTROLS page (InputConfig)

- **GAMEPAD-ONLY remapping.** Rows (Create:165-214): RIGHT LEFT DOWN UP
  MAGIC PAUSE ATTACK JUMP / SET DEFAULTS / BACK. Draw
  (`Draw_InputConfig.gml`): label at TextArea1_xl, binding NAME at
  +12 or +16 chars (from `Input.Buttons_dm[val_Name]`), double row pitch
  (2×font_h), +8 before SET DEFAULTS; while EDITING all other rows dim
  (PI_DARK2).
- Update (`InputConfig_update.gml`): MAIN state = cursor v-nav, confirm →
  EDITING; EDITING = ESC/Backspace cancels; the next gamepad button press
  binds — **swap semantics**: if another action held the pressed button, it
  receives the edited action's old button (:151-226). Persist per-gamepad
  by device name into `dm_UserInputConfig` → prefs `_Input_Preferences`
  (:227-262). SET DEFAULTS = gamepad_set_default().
- Port mapping: the port reads input via GameInput (InputMap actions).
  Implementation = remap the JOYPAD events on the 8 actions (button index
  from the pressed JoyButton), same swap semantics, persisted in
  preferences.json under `_Input_Preferences` as {action: button_idx},
  re-applied at boot. Keyboard stays fixed (GM parity).

### DEV TOOLS page

19 rows (Create:221-278): DEV TOOLS STATE / SET ALL TO DEFAULT / APP
PERFORMANCE / HITBOXES / SOLID COLLISION POINTS / XY POINTS / ORIGINAL GAME
CAMERA OUTLINE / HP / SPRITE OUTLINES / APP FRAME COUNT / EXITS / HIGHLIGHT
SOLID TILES / HIGHLIGHT UNIQUE TILES / COMPLETE DUNGEON MAPS / ADD ITEMS
CHEAT / FASTER MOVEMENT SPEED / EDIT BACKGROUND COLOR / EDIT ROOM COLORS /
BACK. **Port disposition: NOT a 1:1 port** — the port's debug system
(ui/debug_menu.gd, BACKSLASH) is richer where it counts. Phase A ships the
DEV TOOLS row opening/closing the debug panel (`debug toggle`), footer
description verbatim. A 1:1 page stays in DEFERRED.

### PLAYER SKIN system (the real feature)

- **GM PC is ALWAYS drawn through the skin sheet**: `PC_draw.gml:57` →
  `draw_pc_skin(...)`. The default Link IS skin 0 (sprite 19).
- **44 built-in skins** (`PC_init.gml:72-116`), sprite ids 19-62 —
  spritesheet sprites `spr_PCSkin_<Creator>_<Name>01`: **64x64 frames,
  origin (32,32), 112 subimages** (16 columns × 7 rows), CONFIRMED on disk
  in `extracted/sprites/` (112 PNGs each).
- **Sheet layout** (`PC_init.gml:43-71`): subimage = row*16 + column.
  Rows: `_Row_Shield01`=0, `_Row_Shield02`=1, `_Row_Body01`=2,
  `_Row_Body02`=3, `_Row_Sword01`=4, `_Row_Sword02`=5 (row 6 = the
  disguise-head extras reached via Body02*16 + 5 + head*5). Columns =
  behavior: IDLE 0, CROUCH 1, WALK1-3 2-4, DRAWBACK 5, STAB_STAND 6,
  STAB_CROUCH 7, STAB_DOWN 8, STAB_UP 9, DAMAGE 10, HOLD_ITEM3 11,
  HOLD_ITEM1/2 12, HOLD_ITEM4 13, HOLD_ITEM5 14, POSE1 15.
- **Composite draw** (`draw_pc_skin.gml:44-65`, built-in path): through
  PI_PC1 pal-swap draw Shield(1+has _SHIELD item bit 4096) row, then
  Body(1 or 2 if disguise), then Sword(1+has sword item bit 32768) row —
  three stacked 64x64 cells of the SAME column. Disguise adds the head
  overlay. All at the PC anchor with xScale mirroring about origin 32.
- **Per-skin palette** (`get_pc_skin_palette.gml`): built-in skins define
  none → the CURRENT room PC palette applies unchanged (all 44 calls pass
  3 args — no `_Palette` keys). So the port needs NO per-skin palettes:
  render the sheet through the existing PC palette material.
  **SUPERSEDED 2026-12-24:** wrong. The calls pass no palette, but on the
  first frame `p_Draw_1.gml:72-138` reads three (W R B of PI_PC1-3) out of
  every sheet, row 3 column 15 (a file sheet: row 15 column 15), and
  `get_pc_skin_palette.gml:28-30` lays them over the room's in every room but
  title and file select. Only 4 of the 44 have Link's. Now
  `PCSkins.palette()` and `Player.palette_colors()`.
- **Persistence**: prefs `_PC_Sprite_Set` = current idx (save_game_pref:10,
  PC_init:146-163 loads + clamps). GLOBAL pref, not per-save.
- **Custom folder** (`PC_init:118-145`): up to 4 images from
  `custom_playercharacter_graphics/` (name format `Char_Creator.png`), the
  file path uses the `_source_is_file` single-image layout (10 stacked
  64-row bands, `draw_pc_skin:67-98`). DEFERRED (needs the file-layout
  draw variant; niche).
- **Port design (Phase C)**:
  1. `scripts/extract_pc_skins.py`: assemble each of the 44 sprites'
     112 frames into ONE 1024x448 sheet PNG (16×7 grid of 64x64) →
     `godot/assets/pc_skins/<name>.png` + `godot/data/pc_skins.json`
     [{name, creator, sheet, sprite_id}] in the PC_init order (idx 0-43).
  2. `PCSkins` helper (autoload-free static class): loads the registry,
     current idx (from OptionsMenu prefs), exposes
     `draw_skin(canvas, x, y, behavior, xscale, shield_lv, sword_lv, mat)`
     drawing the 3 composite cells via `draw_texture_rect_region` with the
     PC palette material.
  3. `player.gd` draw hook: when `PCSkins.current != 0`, `_draw` routes to
     the sheet path instead of the pose textures — behavior→column via the
     GM _Clm table; anchor = the GM PC draw anchor (xl+ww/2, yt+hh/2 —
     match the port's existing pose draw anchor); mirror via xscale.
     Skin 0 (Link) KEEPS the port's existing pose pipeline (identical art,
     zero regression risk on the default look).
  4. Options row + preview + BY credit + walk cycle (4f, 3 frames).
  5. Deviation note: GM composites shield/body/sword rows even for skin 0;
     port skin 0 = existing pipeline (art-identical; avoids re-verifying
     every PC pose during the campaign).

### AUDIO SET system

- `dl_AUDIO_SETS` (Audio_Create:24-129): `_Default` ("ZELDA II (NES)") +
  asset-gated sets ALL PRESENT in the shipped build (sound census:
  _Zelda2_FDS 17 files, _Nikos8BitStereo 28, _IsabelleChiming 88,
  _SteelCrescent 1-5 172, _Wyng 29, _Castlevania2 9; `_Zelda1` maps
  existing NES tracks) + `_Random1` + `_RandomCustom`.
- Resolution (`get_audio_theme_track.gml`): `dm[theme + set]` with
  `dm[theme + "_Default"]` fallback; RANDOM* picks per-play.
- **Port disposition**: Phase D (optional tail, ~340 sound extractions +
  music.json per-set registry + GameAudio set-aware resolve + the cycle
  row + RANDOM/RANDOM-CUSTOM). Phase A ships the row DISPLAY ("AUDIO SET:
  ZELDA II (NES)", greyed cycle) so the screen reads at parity; the full
  multi-set feature is its own later batch, gated on user demand.

### Prefs (save_game_pref.gml keys)

Port keeps `user://preferences.json` with GM key names. New keys this
campaign: `_Fullscreen`, `_Window_Scale`, `_PC_Sprite_Set`,
`_Input_Preferences`, `_Music_Set` (display-only until Phase D).

---

## PHASES (leader-coded, suite-gated each)

### Phase A — window parity + simple rows  [STATUS: DONE — suite 7/7 clean; options_menu.gd rewritten (GM window/frame/divider/anim/footer + FULLSCREEN/APP SCALE/DEV TOOLS/AUDIO SET/RANDO rows + F & CTRL+G chords), UIFont gained 6x6 Font2/Font3 (sheets baked from extracted glyphs) + draw_small_wrapped]
options_menu.gd rewrite of the MAIN page:
- GM window: translucent black sheet (alpha 0.9) + the TSRC frame ring +
  info divider at rows−6 + centered `-OPTIONS-`/page header.
- Row-reveal open/close animation (anim rows = frame*2, `_OpenGUI` at both
  ends; input gated until open).
- Full 12-row registry in GM order w/ GM spacing, footer description area
  (word-wrapped, ◄► arrow prefix on the cycle rows), bright/dim selection.
- Volume rows redrawn GM-style ("+"/"." + filled squares + number).
- FULLSCREEN STATE row (right-aligned state; confirm/◄► toggles;
  DisplayServer fullscreen; global 'F' key already exists? — add if not)
  + APP SCALE row (xN (WxH); ◄± steps 1..6 clamp to screen; forces
  windowed; CTRL+G/CTRL+SHIFT+G global chords) + prefs.
- DEV TOOLS row → toggles the debug panel. RANDO row greyed (scope
  ruling). AUDIO SET row display-only. PLAYER SKIN row appears in Phase C
  (hidden until then).

### Phase B — EDIT CONTROLS (InputConfig)  [STATUS: DONE — suite 7/7 clean. NOTE: the port had NO gamepad support at all; GameInput gained the full GM pad path (GM defaults DPad/Face1 jump/Face3 attack/Start pause/Select magic, Input_Create.gml:61-70), gp_bind swap semantics, `_Input_Preferences` persistence, and main casts on the pad's magic button (keyboard 'C' unchanged). options_menu.gd gained the CONTROLS page (double pitch, binding names, EDITING dim, SET DEFAULTS/BACK)]
- New page in options_menu.gd: 8 action rows + SET DEFAULTS + BACK,
  double pitch, binding names right column, EDITING dim state.
- Gamepad-only remap with GM swap semantics on the InputMap joypad events;
  SET DEFAULTS restores project defaults; persisted `_Input_Preferences`
  re-applied at boot (GameInput hook).

### Phase C — PLAYER SKIN  [STATUS: DONE — suite 7/7 + skn_ pins clean.
KEY FINDING: the port's Player ALREADY drew from a GM-layout skin sheet
(assets/pc_skin_link01.png, BEHAVIOR_COL = the _Clm table) — Phase C became a
plug-in: extract_pc_skins.py (44 sheets 1024x448 + data/pc_skins.json in
PC_init call order, diff-gated 44/112/64x64), new PCSkins registry class,
player.gd picks the sheet by PCSkins.current (skin 0 = the shipped atlas,
zero-risk) AND now honors the GM Shield02/Sword02 item rows
(draw_pc_skin:49-64 — a fidelity fix; the port always drew L1 rows),
options row + BY credit + palette-baked walk preview (4f cadence),
`_PC_Sprite_Set` pref round-trip]
- extract_pc_skins.py → 44 sheets + pc_skins.json (diff-gate: exactly 44
  sheets, 1024x448 each, registry order = PC_init order).
- PCSkins static class + player.gd skin draw path (skin 0 = existing
  pipeline) + ShadowLonk/cutscene PC-draws stay on their own pipelines
  (GM parity there is already shipped separately).
- Options row + preview + credit + cycle + `_PC_Sprite_Set` pref.
- Probe pins (probe_ui): registry count 44, default idx 0, behavior→column
  table literals, sheet cell math.

### Phase D — audio sets (user-set NEXT TASK, session 30)

**GM ground truth (all researched 2026-07-12):**

- **Registry** (`add_sound_data.gml`): every row writes `dm[theme+set]` /
  `+"_Body"` / `+"_Intro"` (first-write-wins per theme+set), appends to the
  per-theme `_Track` list `{sound, set, body, intro}` in registration order,
  and mirrors into `_Track_Music`/`_Track_Sound` sublists by audio group
  (group = filename prefix: `mus`→1, `snd`→2, add_sound_data:42-43). The
  `_Unique_Track` list dedupes by sound name. Theme+`_Description` labels the
  AudioCustom rows. 622 rows total; 513 non-Default across 11 alt sets
  (idiom census: set arg = string literal or `_set_ZELDA2_FDS`/`_set_ZELDA1`
  vars; body = `_val` from tracked `asset_get_index` or numeric id; vol =
  numeric or `_VOL_*` vars (Audio_Create:7-15, `_VOL_WYNG2` = 0.57); intro =
  numeric id or `max(0, asset_get_index("..."))`).
- **Set list** (`Audio_Create:24-129`): dl_AUDIO_SETS order = _Default,
  _Zelda2_FDS, _Nikos8BitStereo, _Zelda1, _IsabelleChiming, _SteelCrescent,
  _SteelCrescent2, _SteelCrescent3, _SteelCrescent4, _SteelCrescent5, _Wyng
  (all asset-gated, ALL present) — AudioSets_COUNT=11 — then _Random1 +
  _RandomCustom appended (list size 13). Display names via
  `_Audio_Set_Creator_Name`+set. `_IsabelleChiming2`, `_Castlevania2`,
  `"_Other"` register tracks/names but are NOT in dl_AUDIO_SETS (reachable
  only through RANDOM track pools).
- **Resolve** (`get_audio_theme_track.gml`): non-random = `dm[theme+set]`
  w/ `dm[theme+"_Default"]` fallback. RANDOM* =
  `get_audio_theme_track_random`: pool = the theme's `_Track` bodies;
  _Random1 drops `_Rando_Value02` assets and keeps `_Rando_Value01` assets
  only on `!irandom(3)`; _RandomCustom pools `_Unique_Track_Music` bodies
  gated by `dm_random_custom[theme+hex(i)+"_Qualified"]` (falls back to the
  ungated unique list when no Qualified keys count). Shuffle, take [0].
- **Room start** (`Audio_Room_Start:122-134`): RANDOM sets re-pick ONLY when
  the theme CHANGED; fixed sets resolve every entry.
- **Exception01** (scene redirect): rooms flagged `_SceneMusicThemeException01`
  in their set_rm_data row (roadside/encounter rooms) + the CURRENT SET also
  flagged (only _IsabelleChiming(2), _SteelCrescent1-5, _Wyng, _Castlevania2;
  on RANDOM: the flag of the PREVIOUS body asset, dl1 list Audio_Create:
  2926-4011) → theme overridden: town → `g.town_name`, dungeon →
  `"_Dungeon"+hex(dungeon_num)`, else the OW-area ladder
  (Audio_Room_Start:44-89). Alt sets have one town/dungeon suite, not
  per-room variety.
- **Exception02** (resume-after-jingle): flagged THEMES = _Encounter_Enter/
  _Leave (:412-421) + the 6 jingles _GetSpell/_SaveGame/_LevelUp/_Fanfare/
  _GetItem01/02 (:2546-2798); flagged ASSETS = the dl2 alt-track list
  (:2927-4019). When a flagged jingle interrupts a flagged playing body
  (aud_play_sound:25-31), the body's last position is remembered
  (Audio_update:36-39) and the restart seeks back to it with a 0→vol 500 ms
  fade (Audio_update_2:61-73).
- **Loop windows** (single-file intro+body, Wyng only): `_Intro_Length` +
  `_Body_Length` per asset (Audio_Create:4020-4129, 11 tracks, e.g.
  mus_Wyng1_Overworld01 = 11.319/77.617). Playback: pos ≥ intro+body →
  seek pos−body (Audio_update_2:1-18); entry with consumed intro starts at
  `intro_len + 0.001` (Audio_update_2:36-44).
- **Options row cycle** (`OptionsMenu_Main_update:174-231`): ◄► wraps
  through dl_AUDIO_SETS; save pref; if the set really changed AND room music
  is playing: resolve the new body for the playing theme; swap streams
  carrying the PERCENTAGE played (intro→new intro only if the new set has
  one; intro w/ no new intro = keep playing, the re-resolved body takes over
  on finish); skip when the resolved file is already the playing one. Then
  `mus_rm_body`/`mus_rm_intr` re-resolve for the room theme.
- **AudioCustom page** (`OptionsMenu_AudioCustom_*`): rows = BACK,
  TOGGLE ALL, TOGGLE SETS, divider, then one row per MUSIC theme
  (`_Theme_Music` order, label = `_Description`). START toggles (row =
  whole theme, sub-row = one track, TOGGLE SETS sub-row = all tracks of a
  set, TOGGLE ALL = everything); ◄/► or confirm opens/closes the sub-list
  (sub-rows = the theme's `_Track_Music` entries labeled by their set's
  creator name); SPACEBAR/pad-Y previews the highlighted track (loops until
  re-pressed); 3-state indicator squares (off / 2x2 partial / 4x4 full) via
  refresh_indicator_states; page opens ONLY from the row confirm while
  audio_set == "_RandomCustom" (Main_update:31-43) and STOPS the music
  (can_play_mus_rm_body=0); BACK restarts the room theme. Scrolled list
  centered on the cursor (Draw_AudioCustom).
- **Prefs** (`save_game_pref:6-7`): `_Music_Set` = the set key,
  `_Audio_Random_Custom` = the Qualified map as JSON. dm_random_custom
  defaults to ALL qualified (Audio_Create:2880-2889).
- **Title crawl safety**: GM syncs the crawl to SILENT DEFAULT-set timing
  streams (Audio_update:4-14, snd_Default_Title_*_no_volume) — the crawl
  timing is set-independent, so the port's frame-count model stays correct
  on every set. No title work needed.
- **Size**: alt banks = 368 files / 275 MB (extracted/sounds). The export
  grows ~171→~450 MB — GM ships them all; faithful = include.

**Port slices (leader-coded, suite-gated each):**

#### D1 — extractors  [STATUS: DONE — new scripts/extract_audio_sets.py (585
rows parsed, 90 themes, 49 music themes; the battle for-loop UNROLLED per
iteration; `max(_VOL_STCR, 0.8)` vol idiom; diff-gate vs music.json +
audio_themes.json GREEN; 339 alt files copied ≈275 MB) + extract_music.py v3
(music.json gains exception_rooms: 98, themes/rooms byte-identical).
FINDING: the alt SFX gaps are GM-TRUE — e.g. snd_ZeldaII_FDS_PCDamage is NOT
in the shipped build, so FDS PC-damage falls back to Default in GM too (the
FDS set ships 17 mus_ files, 0 snd_).]
- extract_music.py v3: parse ALL add_sound_data rows (not just _Default) w/
  the idiom set above → music.json v3: `themes` (Default, UNCHANGED shape),
  `sets` (ordered key+display list), `alt[theme][set]` entries
  ({file, vol, intro, intro_len, body_len}), `tracks[theme]` = ordered
  music-track rows ({set, file, vol, intro, rando1, rando2}) for the RANDOM
  pools + AudioCustom, `music_themes` ordered list + `descriptions`,
  `exception_rooms` (set_rm_data flag scan), `exc01_sets`, `exc02_themes`,
  `exc02_assets` (dl1/dl2 scans), `loop_windows`. Copy every referenced
  file into godot/assets/music. Diff-gate: Default themes/rooms byte-equal
  to v2 output; counts printed.
- extract_sounds.py v2: audio_themes.json rows gain `sets` ({set: {file,
  vol}}) + `tracks` (ordered, for SFX RANDOM). Default fields unchanged.
  Copy alt snd_ files into godot/assets/sounds.

#### D2 — engine resolve  [STATUS: DONE — new scripts/audio_sets.gd
(AudioSets registry: current/qualified/random-pick cache, entry_fixed w/
Default fallback, entry_random w/ rando1/rando2 + Qualified gates,
unique-vs-track index spaces replicated, exc01/exc02/loop-window lookups);
main.gd `_theme_entry` (Default path byte-identical — AudioSets consulted
only off-Default), `_room_theme` exc01 redirect (OW-area branch only,
data-proven; falls back _Overworld_Standard when _ow_return_cell unset —
micro-deviation vs GM's persistent pcrc, documented), per-track music volume
(apply_music_volume), `_music_window_tick` in the frame spine, exc02
jingle-interrupt capture + resume-with-0.5s-fade in _resume_room_body,
loop0 override; GameAudio theme_entry set-overlay (play/keepalive/is_jingle;
one RANDOM roll per play). GOTCHA: AudioStreamWAV has loop_mode not .loop —
the Wyng bank ships .wav and hit the latent branch (caught by the Wyng soak).]
- New `scripts/audio_sets.gd` (`class_name AudioSets`, static): current set
  key, set list + display names, `qualified` map (random-custom),
  `resolve(theme, entry_default, alt, tracks)` helpers, RANDOM pick w/ GM
  gates (GmRandom irandom for the 25% rule ok — non-sim RNG), per-theme
  random pick cache (re-pick on theme change only, Audio_Room_Start:124-130).
- main.gd: `_theme_entry(theme)` = set-aware entry (used by _play_music /
  _resume_room_body / same-file guard); per-track volume applied to
  music_player (GM audio_sound_gain: vol arg × group gain); exception01
  redirect ladder at theme pick time; loop-window seek service in the frame
  spine; exception02 jingle interrupt/resume w/ 0.5 s fade.
- GameAudio: set-aware resolve_stream/play (alt SFX + RANDOM per play).

#### D3 — AUDIO SET row live  [STATUS: DONE — row un-fenced, ◄► wrap-cycle,
"AUDIO SET: <creator name>" display, main.music_set_changed() percentage
carry (same-file skip, intro→new-intro only, retargeted _on_intro_finished
picks up the re-resolved body — GM's :228 double-roll bookkeeping quirk
collapsed to one roll, audibly identical), prefs `_Music_Set` (+ validated
load) and `_Audio_Random_Custom` round-trip.]
- options_menu.gd: row avail when >1 set; ◄► cycle w/ wrap; display
  "AUDIO SET: <name>"; live swap w/ percentage carry + same-file skip +
  intro semantics (Main_update:189-227); `_Music_Set` pref round-trip
  (load applies at boot).

#### D4 — RANDOM + AudioCustom page  [STATUS: DONE — Page.AUDIO_CUSTOM:
BACK/TOGGLE ALL/TOGGLE SETS + 49 music-theme rows (labels = _Description),
divider, centered scroll, 3-state indicators (6x6 outline/2x2 partial/4x4
full), sub-menus (sets list / per-track set names), START toggle semantics
(partial→ON), SPACEBAR/pad-Y looping preview on the music player, footer
key legend, entry gated on the row confirm while _RandomCustom (music
stops), BACK restarts the room body. The GM Qualified INDEX-SPACE MISMATCH
(page writes _Track_Music indices, resolver reads unique indices — live on
the 14 dupe themes) is replicated faithfully and commented.]
- _Random1/_RandomCustom cycle entries; confirm on the row while on
  _RandomCustom opens Page.AUDIO_CUSTOM (music stops, boss-music flag
  saved/restored); the full GM page (rows/sub-rows/indicators/preview/
  footer keys); `_Audio_Random_Custom` pref (Qualified map JSON).

#### D5 — pins + verify  [STATUS: DONE — 20 `aud_` pins in probe_ui (set
list order/names, Default fallback, cycle wrap, exc01 set/RANDOM/room gates,
exc02 theme list, Wyng window 11.319/77.617, _Loop 0 override, dupe-theme
unique count, Qualified default/empty-pool fallback/pool filter, alt SFX
resolve + _VOL_NIKO 0.58, FDS fallback-is-GM-true). Suite 7/7 zero SCRIPT
ERRORs; soaks: title/side/OW on Default + Wyng side + Random1 OW +
RandomCustom town + Niko title ALL clean (`--` separator used). Fresh
build/ZALiA.exe 2026-07-12 6:32 PM = 301.2 MB (alt banks +130 MB packed).]

### Verify wave (after A-C)
Full suite + fresh export + HANDOFF/DEFERRED updates + eyeball list.

---

## DEFERRED (recorded now)
- DEV TOOLS 1:1 page (port debug panel is the equivalent).
- Custom skin folder (`custom_playercharacter_graphics`, file-layout draw).
- ~~AudioCustom page + audio sets~~ SHIPPED (Phase D, 2026-07-12).
- GM `Other` rows not yet in the port's OTHER page: GAME FONT,
  HIDDEN OW EXITS marker, BLACK BGR, STAB FRENZY, ANARKHYA OW (parked
  with Anarkhya), HALLOWEEN1, DOUBLE JUMP (item-gated), GEE. Cheap adds,
  but each needs its consumer verified — separate slice.
