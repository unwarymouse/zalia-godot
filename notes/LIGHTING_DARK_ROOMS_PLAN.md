# LIGHTING_DARK_ROOMS_PLAN — dark palace rooms, torches, the candle

Researched 2026-07-05 (session 18) from the user's screenshot pass: GM
`05_13_26.png` (PalcA_007 dark, orange fairy + bright elevator),
`palace1_bossarea_start_no_light.png` / `_with_light.png` (torch-lit room
palette flip). Port today: always full-bright, torch = a hand-drawn stub.
Every claim below read from the named GML this session.

---

## §1 The GM model

### 1.1 Room brightness state

- `g.rm_brightness` ∈ 0..`RM_BRIGHTNESS_MAX` = **2** (`g_Create:1245-1248`
  [V]: RM_BRIGHTNESS_1=1, RM_BRIGHTNESS_2=2).
- A room is dark-capable iff its scene data carries a `"_Dark<idx>"` prop →
  `dm_rm[<rm>_DarkRoom] = idx` (`set_rm_data:268-276` [V]). The idx is a
  **dark palette class** (column into `p.dg_pal_rm_dark`). PalcA scenes use
  `_Dark01` (`rm_data_init_Palc_A:8,36` [V]); PalcA_007 confirmed dark
  (`:173` — uses `_DARK_DATA`).
- System mod `mod_RM_BRIGHTNESS_SYS` default **2**
  (`init_mod_control_props:17-19` [V], compiled-enum tail): mode 2 = the
  candle itself contributes +1 room brightness.

### 1.2 Entry + per-frame recompute

- Entry (`g_Room_Start_2:10-61` [V]): brightness 0; not-dark room → MAX;
  else +1 if candle (`f.items & 1`, mode 2) + Σ pre-lit bright spawns
  (spawn `_Lit` torches; any spawn/object with a `_Brightness` prop),
  clamp at MAX. (Rando torch-guarantee branches `:62-340` — OUT of scope.)
- Per frame (`update_Pallete_1a:110` → `update_rm_brightness` [V]):
  dark room → recompute 0 + candle + Σ live `GameObject.brightness`
  (lit torches carry 1..2), clamp; **on change** →
  `tile_hidden_update_2a()` (light-gated tiles) + `update_Pallete_1b()`
  (room palette tail swap while below MAX).

### 1.3 What "dark" does to rendering

- **Lit test**: `rm_pal_qual_lit()` [V] — mode 2: `rm_brightness >= MAX`.
- **Objects** (`GO_add_palidx_set` [V]): every GOB palette index gets
  `p.PI_LIT1` or `p.PI_DRK1` appended — UNLESS `GO_pal_qual_lit()` [V]:
  state EXPLODE/DROP, or ancestor of **Blaze01(48), Item(151), ElevA(196),
  LoDoA(198), ReFaA(199), FiRoA(217), Torch(218)/TorchA(219),
  Fireball1/2(236/237), Flame1/2(238/239)** — the always-bright families
  (explains the GM shot: orange fairy + bright elevator in a dark room).
  The PC dims too (`PC_udp:61` [V]).
- **Tiles** (`color_tiles:17-30` [V]): `_DARK_LEVEL` 0/1 selects per-depth
  tile palettes.
- **Room palette content** (`update_Pallete_1b` [V]): while below MAX the
  scene palette's tail is replaced by
  `dg_pal_rm_dark[dark_class][rm_brightness]` — class columns CAV1/DGN1/
  DGN2 = `_RM_PAL_01/_11/_13` strings (`p_init:907-913` [V]) — i.e. each
  brightness level has its own dark palette bank; the GM screenshots'
  blue-monochrome look is the DGN class at brightness 0.
- Scene palettes ship as **lit/dark set pairs** (`PAL_SETS_PER_SCENE = 2`,
  `SET_IDX_LIT 0 / DRK 1` — GLOBALS_CONSTANTS §1.3).

### 1.4 The torch (obj 219 TorchA, family parent 218 Torch)

- Data: placement sprite 562 `spr_Torch_1a`
  (`GameObjectData_Create:474`); ver 3 → sprite 563 `spr_Torch_2a`
  (`TorchA_init2:24-30` [V]). Flame overlay sprite 365 `spr_Flame1` under
  `PI_MOB_ORG` at `FIRE_YOFF = −(hh_ + flame_h/2) − 1`
  (`TorchA_init1` [V]); drawn only while lit (`TorchA_draw` [V]).
- `BRIGHTNESS` prop 1..2 (object or spawn `_Brightness` override, clamp
  1..2); spawn `_Lit` pre-lights (`TorchA_init2:5-23` [V]).
- Ignition (`TorchA_update:1-57` [V]), any of:
  1. `cs & 64` (fire-projectile contact class) or `cs & 32 && f.items & 1`
     (PC touch while holding the candle);
  2. **walk-by** (the default: `g.torch_lighting_method` default 1,
     `g_Create:87-88` [V], Options-togglable): candle owned + a 6×6 box at
     `(pc.x − 3, pc.y − 4)` overlaps the torch body HB;
  3. hostile fire projectiles (objects 236-239), FiRoA fire-rope
     collision, Blaze (obj 48) family contact.
- `Torch_ignite()` [V]: `is_lit = 1`, `brightness = BRIGHTNESS`,
  invuln (`react_* = 0`, `cs &= ~96`); fire SFX loop 20f
  (`aud_play_fire`).
- PalcA_007 carries three TorchA + the ReFaA fairy
  (`rm_data_init_Palc_A:172-201` [V]).

### 1.5 Related but separate

- `Challenge_LightTorchesA` (+ Kakusu005 trigger) = the "light all
  torches" room challenge — its own DEFERRED entry, not this plan.
- `tile_hidden_update_2a` light-gated tiles (e.g.
  Challenge_IntermittentPlatformSequence draws only when bright) — Phase
  2 here.

## §2 Port state (2026-07-05)

- No room brightness anywhere; every scene renders the lit palettes.
- `torch.gd` = decorative placeholder (brown rect + tinted small-flame
  texture, always burning); spawned for every TorchA (663 spawns).
- Candle exists as inventory bit 1 (items.json) but gates nothing.
- Palettes: baked swap materials from `palettes.json`
  (`game_obj.gd::apply_mob_palette` etc.); scene tile palettes applied at
  build. Whether the extracted palettes include the DARK sets needs a
  pipeline check (extract_palettes.py) — GM stores them as the second set
  per scene.

## §3 Target design (port)

- Scene data gains `dark: <class idx>` (extend the rm_data extractor to
  parse `_Dark<idx>` props).
- `main` (SceneDirector) owns `rm_brightness`: entry compute + per-frame
  recompute over live torches (candle bit + Σ lit `Torch.brightness`),
  clamp 0..2. Signal/state read by the renderers.
- Tiles: per-scene dark palette variants (extract `dg_pal_rm_dark`
  classes + the scene dark sets) → swap tile materials when
  `rm_brightness < 2` (mirror of `update_Pallete_1b`).
- Objects: palette materials pick the DRK set unless the object is in the
  always-bright families or EXPLODE/DROP (mirror `GO_add_palidx_set`);
  Player included.
- `torch.gd` → real entity: sprites 562/563 + flame 365 (PI_MOB_ORG) when
  lit; ignition rules §1.4 (walk-by default); `is_lit`/`brightness`;
  spawn `_Lit` support.
- `tile_hidden` light-gated tiles: Phase 2 (with the Challenge family).

## §4 Phases (each: plan-gate → code → suite green → soak → playtest)

| # | Phase | Contents | Felt? |
|---|---|---|---|
| 0 | Torch entity — **SHIPPED (session-18 batch + round-2 fixes: box/flame/centre)** | correct sprites/flame, ignition rules, is_lit/brightness fields | yes |
| 1 | Room darkness — **SHIPPED (session-18 round 2)**: `extract_dark_palettes.py` (245 dark scenes), Main rm_brightness recompute, dark tile materials (Palette.dark_layer_material), dark mob palettes w/ the brightness-1 W↔R nuance, dark/shield/ring PC palettes; always-bright families untouched (their nodes carry own materials) | **yes** |
| 2 | Light-gated tiles + polish | `tile_hidden_update_2a` equivalents, fire-sound loop, `torch_lighting_method` Options toggle (Phase G tie-in) | edge polish |

Phase 1 needs a palette-pipeline check first: confirm extract_palettes.py
already emits the dark sets; if not, extend it (blocked-on gate for
coding).

## §4a Phase 1 GO — pipeline findings + torch fixes (2026-07-05 round 2)

User playtest (`port_screenshots/New folder/`) demands Phase 1 now. The
palette-pipeline gate is ANSWERED:

- **The dark sets are FIXED p_init constants, not scene data.**
  `p_Room_Start:123-157` [V] composes the scene palette string as
  `[LIT set: PAL_SET2 head + scene BGR ×4 + MOB set] + [DARK set]`; the
  dark set = `pal_rm_dark_DEFAULT` or, for dark-class rooms below MAX,
  `dg_pal_rm_dark[class][brightness]` (`:166-174`) = `_RM_PAL_01/11/13` =
  `PAL_SET3 + dark BGR ×4 + _PAL_GRP3 (dark mobs)` (`p_init:790-952` [V];
  dark BGRs e.g. `_BGR07 = build_pal(C_CYN4, C_BLU4, BLK, BLK, -2...)`).
- Set layout (dm_pi order, `p_init:105+` [V]): BASE, GUI1-4, PC1-3,
  DISGUISE_PC, SPELL_PC1.., MOB_ORG/RED/BLU/PUR, BGR1-4, ... —
  `PI_DRK1 = PAL_PER_SET` offsets into the dark half; `+PI_DRK1` per
  palette. GUI palettes identical in both sets (menus stay lit).
- `build_pal` semantics [V]: 8 args W R B G Y M K C; −1 = C_*0 default,
  −2 = second-bank remap (Y←W-arg, M←R-arg, K←B-arg, C←G-arg);
  `color_str` emits the GM BGR int high→low = "BBGGRR" hex.
- Brightness-1 nuance: `update_scene_palette:6-12` [V] swaps each dark
  MOB palette's W with the LIT mob's R at rm_brightness == 1.
- **NEW `scripts/extract_dark_palettes.py`**: evaluates p_init's constant
  assignments (C_* ints, build_pal, string concats) + parses the
  `++_palette_index` layout + parses rm_data `_Dark<idx>` props per scene
  → `godot/data/dark_palettes.json` {layout, dark_default, classes
  {CAV1/DGN1/DGN2 × brightness}, scene_dark {scene: class}, pc_palettes
  {PC1/PC2/PC3 lit + dark}}. PC2/PC3 also fix the SHIELD tunic
  (BOSS_CHAIN_PLAN §6.9).
- Port runtime (Phase 1 scope): `main` owns rm_brightness (entry compute +
  per-frame candle + Σ lit torch brightness, clamp 0..2); on change →
  swap tile-layer materials (dark BGR by each layer's pi — scene_loader
  tags layers with their pi/order meta), player material (dark PC1), and
  enemy mob materials (dark _MOB01-04 + the brightness-1 W↔R nuance);
  always-bright families (§1.3) and GUI keep lit materials.

Torch fixes shipping with round 2 (playtest findings):
- **Flame off-centre flicker** (`palace1_candle_fireAnimation_offcenter`):
  the flip drew a negative-width rect anchored a tile off — replace with a
  draw_set_transform mirror around the flame centre.
- **Walk-by box was 3px high** (`palace1_before_boss_unlit2`): GM's
  rectInRect args are TOP-LEFT + size — the box is
  `(pc.x−3, pc.y−4, 6, 6)` (TorchA_update:13 [V]); the port subtracted an
  extra 3 treating y−4 as a centre, missing floor-standing mounts by 1px.
- Torch base art should CENTRE on the 8×16 body (GM sprites are
  centre-origin; ver-3's taller art otherwise hangs below the mount).

## §5 Verification

- Probes: probe_ui or probe_palace block — rm_brightness entry values
  (PalcA_007 w/o candle = 0, w/ candle = 1, +1 lit torch = 2 = MAX);
  ignition rule unit (walk-by box math `(pc.x−3, pc.y−4, 6, 6)` vs body
  HB); always-bright family membership table.
- Soaks: PalcA_007 QUIT-clean with torches lit/unlit.
- Playtest: user walks PalcA dark → lights torches with candle →
  brightness steps 0→1→2; fairy/elevator stay bright while dark.
