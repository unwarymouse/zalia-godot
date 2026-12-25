# OTHER rows: GAME FONT + MARK HIDDEN OVERWORLD EXITS (session 31b)

User-set (2026-07-13): "work on the remaining OTHER rows: game font, hidden OW
exits." Closes the two feasible entries of the session-31 "OTHER rows still
unported" DEFERRED item (HALLOWEEN + GEE remain parked). Leader-coded.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified (suite 7/7 + soaks).

## GM ground truth (pinned this session)

### GAME FONT
- Registry: `dl_game_font = [649, 655, 656, 657, 658, 659, 660, 661]`
  (g_Create:323-326) = spr_Font1 + spr_Font4..spr_Font10; `game_font_COUNT`=8,
  default idx 0 (=649).
- ALL 8 fonts: 53 frames, 8x8, and the SAME 2-slot W/B model as Font1
  (measured: every glyph = white body + blue shadow pixels) → the drop-shadow
  mechanism generalizes; advance width stays 8 for every font.
- Swap point: draw_text_.gml:10 picks the sprite by `game_font_idx` UNLESS the
  caller passes an explicit sprite (FONT2/FONT3 6x6 menu text = explicit →
  unaffected). So the option swaps the DEFAULT 8x8 font everywhere the port
  uses UIFont's main glyphs: HUD, dialogue, pause, level-up, credits
  (Cutscene_GameEnd_1B_draw is a game_font_idx consumer → draw_2slot follows).
- Row: OTHER page after DIALOGUE SPEED (Create:466-470), label "GAME FONT",
  desc "FONT 0 IS THE GAME'S NORMAL FONT", value = the idx digit, cycles
  `% game_font_COUNT` (Other_update:64-74). Pref `_Game_Font`
  (save_game_pref:14), default 0.

### MARK HIDDEN OVERWORLD EXITS
- Data: the OW Tiled JSON's `_Hidden_Exits_Help` tilelayer
  (Overworld_init_data_1:701-708 appends each nonzero cell) — **29 cells** in
  the shipped OvrwA_00.json (godot/data/ow_tile_data), verified.
- Anim (Overworld_udp:229-297, gate `_C1 = room_type=="C" && !exit_owrc` +
  `g.HiddenExitIndicator_enabled`):
  - `counter = (counter+1) & 255` per OW frame.
  - Visible window = `counter & 32`; on entry beats `!(counter & 31)` re-roll
    jitter xoff/yoff each ∈ {0,1,-1} (choose).
  - `_val = counter & 31`; draw when `_val < 24 || !(_val & 1)` (24 solid
    frames then 8 alternating).
  - Sprite ladder: `_val<8` → 620 spr_pop01_1, `<16` → 621 _2, else 622 _3;
    at `_val>=16`: xscale −1 when `_val & 4`, yscale −1 when `_val & 8`.
  - Position per cell: OW-world px `(clm*16+8, row*16+8)` + jitter (GM view
    math folds to the world-anchored cell centre), view-culled.
  - OFF-window randomizer: at `!(counter & 31)` outside the window, 50%
    (`!irandom(1)`) skips the counter +16.
- Sprites 620-622 = spr_pop01_1/2/3, 8x8 origin (4,4) — already in
  assets/enemies. Draw = subimage 0 at centre−(4,4), scales flip about it.
- Pref `_Overworld_Mark_Hidden_Exit` (save_game_pref:21), default 0
  (g_Create:84). Row label "MARK HIDDEN OVERWORLD EXITS", desc (Create:479)
  "ON: MOST OVERWORLD TILES WITH A HIDDEN EXIT WILL BE MARKED WITH A SPARKLE
  ANIMATION"; GM order = right after GAME FONT.

## The changes
- [x] F1. `scripts/extract_game_fonts.py`: bake per-font single-row sheets
      (53 glyphs x 8px = 424x8) `assets/ui/game_fonts/font{0..7}_body.png` +
      `_shadow.png` (white→body mask, blue→shadow mask; the
      extract_font_shadow.py convention). Assert 2-tone per glyph.
- [x] F2. ui_font.gd: `static var game_font := 0`; `_glyph`/`_shadow_glyph`
      return the alt-font sheet slices when `game_font > 0` (font 0 keeps the
      shipped gNN/spr_Font1_shadow atlas — zero-risk default) → draw(),
      draw_2slot (credits), level-up, HUD all follow automatically.
- [x] F3. options OTHER row "GAME FONT" after DIALOGUE SPEED (value = digit,
      wrap-cycle 8) + pref `_Game_Font` save/load (clamped 0..7).
- [x] H1. `scripts/extract_ow_hidden_exits.py` → `data/ow_hidden_exits.json`
      {"cells": [[clm,row] x29]} from the `_Hidden_Exits_Help` layer.
- [x] H2. `godot/scripts/ow_hidden_exits.gd` (class OWHiddenExits, Node2D,
      z 47 — GM draws it before the boots hint): the verbatim counter/jitter/
      blink/ladder state machine; _draw culls to the camera window.
- [x] H3. main.gd: lifecycle + tick beside `_ow_sparkle` (same OW-mode spots);
      options OTHER row "MARK HIDDEN OVERWORLD EXITS" after GAME FONT + pref.
- [x] P. pins: probe_ui (gf_ row cycle + sheet slice + 2-tone literals + the
      credits path following game_font); probe_overworld (hx_ json 29 cells +
      sprite ladder/blink/flip truths + flag default OFF).
- [x] V. imports + suite 7/7 + soaks (OW WestA + town + palace) + export +
      DEFERRED/HANDOFF/memory.
