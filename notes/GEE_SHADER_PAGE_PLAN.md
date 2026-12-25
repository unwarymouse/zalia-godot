# GEE — GraphicsEffectsEditor: retro-shader pipeline + config page (task #176)

User-set (2026-07-16): "get started on the GEE shader page — research and plan
first, NO coding." Research = 4 parallel Opus agents (editor FSM / effect
sub-pages+prefs / Surface pipeline+GLSL / port survey), leader-cross-checked;
this doc is the synthesis. The LAST unported OTHER row besides HALLOWEEN.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified (suite 7/7 + soak).
**NO code written this session — every box below is open by design.**

## GM ground truth (all claims re-cited to extracted/code + ZALiA-src/shaders)

### The system in one paragraph
GM object 311 `GraphicsEffectsEditor` ("GEE") is created at Surface boot
(Surface_Create.gml:56) and owns a 4-effect post-process chain over the
`application_surface` plus its own full-screen config menu under
`gui_state_GEE` (g_Create.gml:2059). The chain runs in **Draw GUI Begin**
(Surface_Draw_GUI_Begin.gml), i.e. AFTER world draw + screen-shake
(Surface_Draw_End) and BEFORE all HUD/menu drawing — **the HUD and menus are
never shaded**. Master toggle `RetroShaders_enabled` ships **0 = OFF**
(g_Create.gml:223-226); each effect's own STATE ships ON, so flipping the
master on lights everything at once.

### The render chain (Surface_Draw_GUI_Begin.gml, serial, order-fixed)
1. **Saturation/Brightness** (`shd_SaturationBrightness`) — render app-surface
   through the shader into `_srf1`, `surface_copy` back (:5-17).
2. **Scanlines** (`shd_ScanLines01`) — same in-place copy-back (:18-31).
3. **Bloom** (`shd_Bloom01`) — same (:32-53).
4. **Blur** (`shd_Blur01`) — rendered to `_srf_blur`, NOT copied back; the
   base is blitted then the blurred copy is drawn ON TOP at alpha =
   `Blur_EDIT` (default **0.85**) via draw_surface_ext (:54-72).
No ping-pong anywhere — each effect is ONE fragment pass; chaining is
CPU-side copy-back. Screen-shake shifts the surface BEFORE the chain
(Surface_Draw_End.gml:19-37), so the effects grade the shifted image.

Per-frame gates (Surface_Step.gml:101-121): master `RetroShaders_can_draw` =
CAN_USE && enabled && any effect STATE on; per-pass flags read the GEE grids'
ENABLE cells; amounts are `EDIT * (ENABLE > 0)` (:115-116) — a disabled
effect contributes 0 but keeps its stored value.

### Shader math (ZALiA-src/shaders; verbatim-portable)
- **shd_SaturationBrightness**: RGB→HSV (branchless IQ form), `hsv.y =
  clamp(hsv.y + u_saturation, 0, 1)`, `hsv.z = clamp(hsv.z + u_brightness,
  0, 1)` (u_effect_type hardcoded 1 = additive, Draw_GUI_Begin:12), HSV→RGB.
  Amounts: Saturation default **−0.075**, Brightness default **0.05**.
- **shd_ScanLines01**: `if (mod(floor(u_texture_h * uv.y), u_line_height*2)
  < u_line_height) rgb *= u_line_brightness;` — u_line_brightness =
  Scanlines_EDIT (default **0.5**), u_line_height =
  `max(1, RetroShaders_surface_scale/2)` (Surface_Step.gml:118; = 1 at the
  default scale 2), u_texture_h = the surface height (270·s).
- **shd_Bloom01**: a single **48-tap gather** — offsets x∈{−4..3}, y∈{−3..2}
  texels, each offset × `u_a` (spread, default **0.1655**), each tap weighted
  `u_g` (default **0.16**), texel = `1/surface_w`, `1/surface_h`
  (Surface_Step.gml:110-111). Then a 3-way threshold on the centre pixel's
  **RED channel only**: `r < u_e (0.44)` → `sum*sum*u_b (0.006) + base`;
  `r < u_f (0.51)` → `sum*sum*u_c (0.02) + base`; else `sum*sum*u_d
  (0.013) + base`. `sum*sum` is component-wise.
- **shd_Blur01**: 9-tap box (centre + 8 neighbours at ±1 texel) / 9. The
  u_pixel_scale uniform is computed but UNUSED (dead branch).
- **shd_grayscale / shd_sepia / shd_thermal: DEAD ASSETS** — zero references
  in any GML (only the asset manifest); no GEE rows exist for them. SKIP;
  record in DEFERRED as unreferenced GM assets.

### The DETAIL (surface-scale) mechanism — the one hard design fork
`RetroShaders_surface_scale` ∈ {2,3,4}, default **2**. While enabled, GM
resizes `application_surface` to **480s × 270s**
(update_shaders_surf_resize.gml:1-8) and disables the auto blit
(`application_surface_draw_enable(false)`), blitting manually. Consequence:
the effects run at 2-4× internal resolution — at s=2 the scanline bands are
1 surface-pixel = **half a game pixel**. The port renders at native 480×270
(`stretch/mode=viewport`, `integer`, project.godot:28-33) where half-pixel
bands are unrepresentable. See "Port design → DETAIL" below.

### The editor (GraphicsEffectsEditor_* scripts)
- **States**: CLOSED/OPEN_INIT/OPEN; `timer` debounce DURATION0=4 (per
  action) / DURATION1=8 (page change); input all edge-triggered, no key
  repeat; fine/medium/coarse step modifiers = `Other6_held`/`Other5_held`.
- **Open**: OPTIONS → OTHER row `Other_GEE` (label **"GRAPHICS EFFECTS
  EDITOR"**, desc **"ADJUST BRIGHTNESS, SATURATION, BLOOM, BLUR, SCANLINES"**,
  second-to-last before BACK, OptionsMenu_Create.gml:569-580, NEVER dimmed —
  option_is_avail:195-197). Selecting it retracts the OptionsMenu
  (sub_state IDLE_CLOSED) and sets gui_state = gui_state_GEE
  (OptionsMenu_Other_update.gml:199-213).
- **Close**: back-out from a sub-page → MAIN; back-out from MAIN →
  **`gui_state_NONE` — straight to gameplay, NOT back to the OptionsMenu**
  (update_backout.gml; `gui_state_at_sess_start` is written but never read).
  Preserve verbatim — do not "fix" into return-to-options.
- ~~The sim is NOT frozen~~ **SUPERSEDED at coding time (2026-07-16, leader-verified)**: gui_state_GEE is NOT in g_Step's _GUI_CONDITION (g_Step.gml:76) — update_game_timers/g_Step_A2 never run, so the SIM IS FROZEN like every menu state (the GEE scripts just don't do the freezing themselves). Port: MenuDirector's default sim_frozen() covers it; the QuestTimer suppression is likewise automatic. The original (wrong) note: the menu draws over the live game image the menu draws text over a
  transparent 480×270 surface with the LIVE game underneath (Draw_GUI.gml:7-9)
  — edits preview in real time. gui_state_GEE only suppresses: QuestTimer
  accrual + draw (update_QuestTimer.gml:7,29) and the fullscreen-Esc toggle
  (update_game_window_1a.gml:48). Esc/Backspace = back-out inside GEE.
- **MAIN page rows** (verbatim): EFFECTS STATE (ON/OFF) · DETAIL ("2X"-"4X",
  min 2 max 4) · BRIGHTNESS · SATURATION · SCANLINES · BLOOM · BLUR (the five
  = links whose value column mirrors that effect's STATE) · RESTORE ALL
  DEFAULTS · CLOSE. Cursor SKIPS the effect rows + DETAIL while the master is
  OFF (only EFFECTS STATE / RESTORE ALL / CLOSE reachable). Toggling the
  master also calls update_shaders_surf_resize + flips the auto-blit.
- **Sub-pages** (Brightness/Saturation/Scanlines/Blur = STATE·EDIT·RESTORE
  DEFAULTS·BACK; Bloom = STATE·A..G·RESTORE·BACK). STATE toggles on
  `confirm2` (= confirm OR **right**); values adjust left/right with hard
  clamp (no wrap) and the GML-truthiness guard (`_DIR` −1 is falsy → the
  min-side test); every edit saves prefs EAGERLY + plays "_CursorFileSelect".
  With STATE off, only STATE + RESTORE DEFAULTS are cursor-reachable.
- **Parameter table** (range / shipped default / steps small-med-large):
  | param | range | default | steps |
  |---|---|---|---|
  | Brightness EDIT | −1..1 | 0.05 | 0.01 / 0.05 / 0.1 |
  | Saturation EDIT | −1..1 | −0.075 | 0.001 / 0.005 / 0.01 |
  | Scanlines EDIT | 0..1 | 0.5 | 0.005 / 0.01 / 0.05 — **DIRECTION INVERTED** (`_DIR = -sign_(right)`) and the DISPLAYED number is mirrored about the midpoint (= `1 − value`), update_Scanlines.gml:52,69-72 |
  | Bloom A | 0..1 | 0.1655 | 0.0005 / 0.002 / 0.005 |
  | Bloom B/C/D | 0..1 | 0.006 / 0.02 / 0.013 | 0.001 / 0.005 / 0.01 |
  | Bloom E/F/G | 0..1 | 0.44 / 0.51 / 0.16 | 0.01 / 0.05 / 0.1 |
  | Blur EDIT | 0..1 | 0.85 | 0.01 / 0.05 / 0.1 |
  | DETAIL | 2..4 | 2 | 1 (left/right) |
  All STATE toggles ship **1**; the master ships **0**.
- **RESTORE semantics**: col-8 "default" is a **boot snapshot** (= the
  loaded pref value, or the shipped literal on first run) — RESTORE returns
  to the values present at boot, NOT factory constants
  (GraphicsEffectsEditor_Create.gml:131,154). Neither RESTORE touches the
  STATE toggles nor master/DETAIL.
- **Display**: values as `string_format(v,1,4)` (1 int digit + 4 decimals),
  right-aligned; ON/OFF for toggles; "2X" style for DETAIL; font sprite 652
  (FONT2 6x6 — the port's UIFont.draw_small); bright rows PI_GUI1, dim
  PI_GUI2; cursor sprite 702 (704 on the parent row while its sub-page is
  open); sub-page rows drawn INLINE, indented, beneath the parent MAIN row
  (Draw_GUI.gml:60-128) — an accordion, not a separate screen. Layout:
  XL0=16, YT0=40, leading 6, sub-indent 2 chars, cursor xoff −8.
- **Sounds** (vol 0.65): cursor "_CursorSpellMenu"; adjust
  "_CursorFileSelect"; confirm/enter/restore "_ChooseChar"; STATE toggle
  "_ItemDrop"; back "_Stab".
- **Persistence**: top-level keys `_Retro_Shaders_Enabled`,
  `_Retro_Shaders_Surface_Scale`; the 16 effect params nested as ONE
  json-encoded blob under `_Graphics_Effects_Preferences` in the fixed order
  Brightness_State, BrightnessA, Saturation_State, SaturationA,
  Scanlines_State, ScanlinesA, Bloom_State, BloomA..G, Blur_State, BlurA
  (save_game_pref.gml:40-62). Applied at boot immediately (GEE Create reads
  the file, sets globals, calls the resize).

## Port design (synthesis; Godot 4.7, GL Compatibility)

The renderer is **gl_compatibility** (project.godot:49) → WorldEnvironment
glow / CompositorEffect are unavailable. There is NO SubViewport; the world
renders on the root canvas (layer 0) and everything UI lives on one
CanvasLayer (layer 1). Post-processing therefore uses **canvas shaders over
`hint_screen_texture`**:

1. **FX CanvasLayer (layer 5)** added in main._ready(), between the world
   (0) and the UI layer (raised 1 → 10 — one-line change; nothing else
   compares layer numbers). Children = stacked pass pairs, each
   `BackBufferCopy (full rect)` + `ColorRect (PRESET_FULL_RECT,
   ShaderMaterial)`: SatBright → Scanlines → Bloom → Blur. Each ColorRect
   samples `hint_screen_texture` (filter_nearest) = the previous pass's
   output; a pass whose effect is off sets `visible = false` (the GM
   `EDIT * (ENABLE>0)` amount-zeroing folds into visibility + amount
   uniforms). Blur's shader does the GM composite itself:
   `mix(base, blurred, u_alpha)` — one pass replicates blit-base+alpha-blit.
   HUD/menus at layer 10 stay unshaded; the camera/shake sits below the
   chain → GM order preserved by construction.
2. **Shaders** live as SHADER_SRC consts in a new `scripts/gee_effects.gd`
   (the Palette.SHADER_SRC idiom, palette.gd:11-32; scalar/vec4 uniforms
   only — the documented gl_compatibility vec3[] trap). The four fragment
   programs are direct transcriptions of §Shader-math above, with GM texel
   math re-anchored to the VIRTUAL surface size (480s×270s): u_dist =
   1/(480s), scanline row = floor(SCREEN_UV.y * 270 * s), line_height =
   max(1, s/2), threshold/weights verbatim.
3. **DETAIL** (the design fork): to make the virtual-resolution math real,
   the s>—native buffer must exist. RECOMMENDED: while
   `RetroShaders_enabled`, switch the root window to
   `content_scale_mode = CANVAS_ITEMS` (same 480×270 logical size — the
   canvas then rasterizes at window resolution, so the screen texture can
   carry the 480s×270s detail; scanline bands of half a game pixel become
   representable); restore `VIEWPORT` + integer when disabled. This mirrors
   GM's own mode flip (`application_surface_draw_enable(false)` + surface
   resize) 1:1 — both games run a special "manual" presentation mode only
   while effects are on. Fallback if the flip shows artifacts in playtest:
   keep VIEWPORT, clamp the effective s to 2 and accept game-pixel-granular
   scanlines, and note the divergence here. (Decide at coding time; the
   plan carries both.)
4. **The GEE menu** = new `godot/ui/graphics_effects_menu.gd` (a Control on
   the UI layer) + `MenuDirector.GuiState.GEE` (menu_director.gd:12), NOT an
   OptionsMenu Page — GM gives it its own gui_state, its own input model
   (edge-triggered + Other5/6 step modifiers), the accordion draw, and a
   close-to-gameplay exit that OptionsMenu paging can't express.
   **`sim_frozen()` must stay FALSE for GuiState.GEE** — the game runs live
   under the menu (GM truth); only the pause press is consumed (it's
   confirm1 inside GEE). QuestTimer accrual+draw suppressed while open
   (main's _quest_timer_tick + the HUD timer draw gain a GEE check).
   Open: OptionsMenu OTHER row "gee" (label/desc verbatim, after DOUBLE
   JUMP, never dimmed) closes the options menu and asks MenuDirector to
   enter GEE. Close from MAIN → GuiState.NONE (verbatim quirk).
5. **Prefs**: GM-verbatim keys in the existing user://preferences.json via
   OptionsMenu.save_prefs/load_prefs (flatten the nested
   `_Graphics_Effects_Preferences` blob into the same JSON object BUT write
   it as the nested json string exactly like GM — keeps the file
   GM-compatible); `apply_prefs` pushes into gee_effects (uniforms +
   visibilities + the stretch flip) at boot and after every edit. Eager
   save on every press (GM). Boot-snapshot RESTORE: graphics_effects_menu
   captures its `defaults` dict AT LOAD, not from factory consts.
6. **Fidelity musts** carried from research: Scanlines inverted direction +
   mirrored display string; GML-truthiness adjust guard (can't decrement at
   min / increment at max — port as explicit min/max tests); Bloom red-only
   threshold + component-wise sum²; per-param step tiers; debounce 4/8;
   sounds/volume table; cursor skip rules (master off / effect off);
   RESTORE not touching toggles; master default OFF.

## The changes (next session(s) — likely 2 slices)
- [x] G1. `scripts/gee_effects.gd` — the 4 shader sources + the FX
      CanvasLayer builder + `apply(prefs)` (uniforms, visibilities, stretch
      flip) + the DETAIL virtual-resolution constants. main.gd: UI layer
      1→10, build FX at _ready, apply from OptionsMenu.apply_prefs.
- [x] G2. Pipeline pins (probe_ui or probe_services): shader-source literals
      (bloom thresholds 0.44/0.51, weights, 48-tap span, blur /9 + 0.85,
      scanline formula, sat −0.075/bright 0.05 defaults), master-off default,
      amount-zeroing when STATE off.
- [x] G3. `ui/graphics_effects_menu.gd` + MenuDirector.GuiState.GEE (sim NOT
      frozen) + the OptionsMenu OTHER row + QuestTimer suppression.
- [x] G4. Prefs: GM-verbatim keys incl. the nested
      `_Graphics_Effects_Preferences` blob; boot-snapshot RESTORE; eager
      save; apply-on-boot.
- [x] G5. Menu pins: parameter table literals (ranges/steps/defaults),
      scanline inversion + display mirror, cursor skip rules, debounce 4/8,
      close-to-NONE quirk.
- [x] G6. Verify: imports + suite 7/7 + soaks (menu open/adjust in a palace
      + OW; toggle master; DETAIL flip) + export + DEFERRED tick (incl. the
      grayscale/sepia/thermal dead-asset note) + HANDOFF + memory.
