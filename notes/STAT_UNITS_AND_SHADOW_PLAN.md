# Stat units (GM 32-scale + central restore) + game-wide GUI drop-shadow

Session 30, user-set: "work on: the game-wide GUI drop-shadow, and the
stat-restore meter granularity." Two coupled slices — both are FELT changes, so
each ends with an explicit eyeball list.

STATUS legend: `[ ]` not started · `[~]` coded, unverified · `[x]` verified
(suite 7/7 + soaks green). Never pre-fill `[x]`.

---

## Part A — game-wide GUI drop-shadow

### GM behavior (pinned)
- `p_init.gml:747`: default text palette `PI_GUI1 = build_pal(WHT1, RED3, VLT3)`.
  Every `spr_Font1` (sprite 649) glyph is a **2-index image**: WHITE = base slot 0
  = the BODY, BLUE = base slot 2 = the **DROP-SHADOW** (base order "WRBGYMKC",
  p_init.gml:3-46). So GM renders EVERY dialogue/HUD/menu glyph 2-tone: white body
  over a **VLT3 `#2038EC`** shadow baked 1px down-right.
- The 6×6 option fonts `spr_Font2` (652) / `spr_Font3` (653) are **single-tone
  white** — measured: 723 / 640 opaque pixels, all `(255,255,255)`, ZERO blue.
  GM does NOT drop-shadow them. → the shadow is exclusive to the 8×8 main font.

### Port state
- `ui_font.gd`: `font/gNN.png` kept only the white body; `spr_Font1_shadow.png`
  (53 glyphs, 424×8, `extract_font_shadow.py`) is the recovered blue-pixel mask.
  `draw_2slot(ci, x, y, text, body, shadow)` already exists (built for the credits
  ladders); `draw()` currently renders body-only (single texture per glyph).

### The fix
- `draw()` renders the shadow glyph (VLT3) then the body glyph (`color`) — the
  same 2-slot mechanism. Layout-neutral: the shadow mask carries the pixels at
  their ORIGINAL in-glyph positions, so drawing both at `(x,y)` reconstructs GM's
  2-tone glyph exactly; the advance width is unchanged. All 39 `UIFont.draw()`
  sites (HUD, dialogue, pause, level-up, cast flashes) inherit the shadow.
- `draw_small` (font 2/3) stays flat — GM-confirmed single-tone.
- `draw_2slot` (credits) unaffected — it never calls `draw()`.
- Const `SHADOW := Color("#2038EC")` (VLT3). Static `shadow_enabled := true` so a
  caller can opt a run of flat text out; default on = game-wide.

### STATUS
- [x] A1. Route `draw()` through the VLT3 shadow; keep `draw_small` flat.
      (suite 7/7 + side/palace/OW soaks green; probe_ui shd_ pins.)

---

## Part B — HP/MP GM 32-unit scale + central `update_stat_restore`

### The defect (why this is more than "granularity")
The port models **16 HP/MP per container** (`HP_MAX=64`, `hud HP_PER_CELL=16`) —
a deliberate "option (ii)" — but `combat.json enemy_damage` is the **GM 32-scale
table applied raw** (row1=[16,12,…], row4=[96,72,…]). So a tier-4 hit at level 1
= 96 damage on a 64-HP player ≈ instant death, while GM's 128-HP player survives.
The port player is **half as durable as GM**. The "restore meter granularity"
note is the visible symptom of this whole-unit mismatch.

### GM model (pinned, `f_init.gml:62-99`, `Item_update_1`, `update_stat_restore`)
- Unit = **32 / container**. `CONT_MIN=3`, `CONT_MAX=9`, `CONT_PIECE_PER=3`.
- HP/MP tracked as PIECES: `get_stat_max = cont_cnt × 32`, `cont_cnt =
  cont_piece_cnt div 3`. New quest-1 file default = `CONT_MIN` = **3 containers =
  9 pieces = 96 HP / 96 MP**; cap 9 containers = **288**.
- Each `_HEART`/`_MAGIC` item = **+1 PIECE** (sprite is `…Container_Piece_HP`),
  not a whole container. → the port's current "+16 whole container" gives 3× the
  max-HP GM does for the same spawn table (over-powered divergence).
- `update_stat_restore.gml` (runs every gameplay frame, `g_Step_A2`, before
  `update_xp`; runs under `_GUI_CONDITION` = NONE/DIALOGUE1-3):
  1. PENDANT passive MP regen — `items & 16384 && !timer_mp && mp<max &&
     !(counter0 & 127)` → on `!(counter0&255) || mp&4`, `adjust_stat(0,2)`.
  2. if both timers 0 → exit.
  3. keepalive `_CursorSpellMenu` chime while restoring
     (`if !audio_is_playing(track) aud_play_sound`).
  4. `counter1 & 1` → HP `adjust_stat(2,0)`, `timer_hp--` (0 at max).
  5. `!(counter1 & 1)` → MP `adjust_stat(0,2)`, `timer_mp--` (0 at max).
  - `counter0` (g_Step:25) and `counter1` (update_game_timers) BOTH increment
    `(c+1)&255` per frame → phase-locked → the port's `GameObj.gcounter1` serves
    the parity (`&1`) and the 128-mask (`&127`).
- Restore SEEDS (`StatRestore_timer_* = get_stat_max` unless noted):
  - `_HEART` → `timer_hp` (Item_update_1:138); `_MAGIC` → `timer_mp` (:150)
  - `_JAR` → `timer_mp += get_jar_restore_dur(ver)`; small jar (ver 2/3) =
    `1*32>>1 = 16` (:169)
  - LIFE spell → `timer_hp += StatRestore_DURATION1 (=48)`, cap HP_MAX
    (update_spell_effects.gml:163-164) — **gradual, NOT instant**
  - `_RFAIRY`/crystal/ShadowBoss2 also seed — the port already has bespoke
    gradual loops for those (restore_fairy.gd, crystal, cutscene_shadowboss2),
    left as-is (equivalent).

### Port plan
1. **player.gd** — scale + pieces:
   - `HP_MAX/MP_MAX` start **96**, cap **288**. `CONT_PIECE_PER=3`, `CONT_MIN=3`,
     `CONT_MAX=9`, `CONT_PIECE_MAX=27`, `STAT_RESTORE_DUR1=48`.
   - `cont_pieces_hp/mp := 9`; `recompute_stat_max()` sets `HP_MAX =
     (cont_pieces_hp/3)*32` (clamp hp≤HP_MAX). Called on piece change + load.
   - StatRestore state `restore_timer_hp/mp := 0`; static
     `update_stat_restore()` = the 5-step GM loop above (uses `GameObj.gcounter1`
     + `Svc.audio.keepalive("_CursorSpellMenu")`).
2. **main.gd** — call `Player.update_stat_restore()` in the gameplay tick, before
   `Player.update_xp()`, in the region that runs during dialogue (after the
   sim_frozen return). LIFE spell (`_cast_spell` case 4): `restore_timer_hp =
   mini(HP_MAX, restore_timer_hp + 48)` (drop the instant `hp+32`).
3. **item_pickup.gd** — `_HEART`: `cont_pieces_hp = mini(27, +1); recompute;
   restore_timer_hp = HP_MAX` (drop instant `hp=HP_MAX`). `_MAGIC` symmetric.
   `_JAR`: `restore_timer_mp += 16` (drop instant `mp+16`).
4. **hud.gd** — `HP_PER_CELL = 32`; refresh the unit doc block.
5. **save_game.gd** — persist `cont_pieces_hp/mp`; on load, use them (fallback:
   derive `(old hp_max/16)*3` clamped [9,27] for pre-conversion saves), then
   `recompute_stat_max()`. Additive keys (no SAVE_VERSION bump, per the pattern).
   New-file card seeds pieces 9/9, hp/mp/max 96.
6. **npc.gd** — NewKasuto gate: GM-exact `cont_cnt_mp() >= 8` i.e.
   `(cont_pieces_mp/3) >= 8` (was the 16-scale `MP_MAX/16 >= 7`).
7. **level_up_menu.gd** — `_tick_stat_restore` seeds `Player.restore_timer_*` and
   calls `Player.update_stat_restore()` (unify with the central loop).
8. Everything else references `HP_MAX`/`MP_MAX` → scales automatically (backwall
   lethal, ganon2 dmg, smasher, file-select/death full-heals, comparisons).
   **Crystal stays INSTANT** (`hp=HP_MAX`) — it's a save checkpoint; a gradual
   fill would persist a half-filled bar. Documented divergence.

### Probe pins
- probe_player: HP_MAX/MP_MAX 96 start, 288 cap; `cont_pieces` 9→container math;
  `recompute_stat_max`; `update_stat_restore` fills +2 on parity, stops at max,
  PENDANT regen gate; `_HEART` = +1 piece not +32.
- probe_ui: `UIFont.draw` emits the shadow slot (VLT3) for the main font;
  `draw_small` stays flat.

### STATUS
- [x] B1. player.gd scale + pieces + recompute + central loop
- [x] B2. main.gd LIFE seed (StatRestore_timer_hp += 48) + tick call (before update_xp)
- [x] B3. item_pickup piece model + timer seeds (+ debug HEART/MAG spawn ItmB0/B1 → same path)
- [x] B4. hud.gd cell 32 + doc
- [x] B5. save_game persist/migrate cont_pieces (+ hp/mp clamp on load)
- [x] B6. npc.gd NewKasuto gate = (cont_pieces_mp/3) >= 8 (GM quest_is_complete.gml:53)
- [x] B7. level_up_menu — NO CHANGE NEEDED: its `_restore_parity` counter ticks
      during the frozen menu (GM `mod_STAT_RESTORE_1` counter0 path) and fills to
      `Player.HP_MAX/MP_MAX`, so it scales for free. Routing it through the central
      loop would break (`gcounter1` freezes during menus). Documented.
- [x] V.  imports clean; suite 7/7 (0 SCRIPT ERROR); side/palace/OW soaks green.

### Deliberate divergences (documented)
- **Start HP/MP = 96** (GM CONT_MIN 3 containers), up from the port's 64. FELT.
- **Crystal ceremony stays an INSTANT full heal** (crystal_holder RESTORE) — it's a
  save checkpoint; GM's gradual fill would persist a half-filled bar. cutscene/
  file-select/death full-heals and restore-fairy/healer-house gradual loops keep
  their existing behavior (all scale via HP_MAX).
- **Jar = flat +16 gradual** (GM small-jar = 16 at 32-scale). Large jars (ver 1/4 =
  cont_cnt*16) still deferred — ItemPickup carries no `ver`.
