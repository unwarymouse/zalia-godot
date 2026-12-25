# IT'S HALLOWEEN? — the seasonal theme (task #178)

User-set (2026-07-16): "research and plan the HALLOWEEN theme — no coding."
Research = 4 parallel Opus agents (flag/option/boot · decor objects ·
audio/dialogue/PC · port survey), leader-cross-checked; gaps resolved by the
leader (sound ids, costume odds, disguise port-state). The LAST unported
in-scope OTHER row.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified (suite 7/7 + soaks).
**NO code written this session — every box open by design.**

## GM ground truth (extracted/code; all file:line-cited by the research)

### The flag
`global.Halloween1_enabled = current_month == 10 && current_day == 31`
(g_Create.gml:55) — **auto-ON every real October 31st**, then overridden by
pref `_Halloween01` if saved (load_game_pref.gml:133-137: absent key keeps the
date default). OTHER row idx 11 "IT'S HALLOWEEN?" NO/YES, desc **"THIS MAY BE
SLIGHTLY SPOOKY"** (OptionsMenu_Create.gml:551-557), always available
(option_is_avail:189-191); toggle = flip + eager save + CONFIRM_SOUND1
(Other_update.gml:173-185) — **no live re-theme: everything applies at the
next room start**. Value dims PI_DARK1 when OFF and un-cursored
(Draw_Other.gml:208-222; the shared boolean-dim treatment).

### Decor — the NIAO background-object pool
All decor = NIAO objects (16-slot `dl_niao`, g_Create:1255-1259; generic
GameObjects whose behavior = their authored init script id; spawned by
NIAO_Room_Start from room-data keys `<rm>_NIAO<i>_xy/_version/_init/_pal_idx`,
g_Room_Start:816). **Off-season self-destruct**: each family's init destroys
the instance when the flag is off (Jackolantern ver 1, Skull ver 2, Moon
always) — so authored decor simply vanishes outside Halloween.
- **StarSky** (init 1336, depth **288** = DEPTH_CLOUD+8): procedural — a
  hardcoded 3×~44 star table (g_Create:873-1088: color-seq idx, x, y on a
  256×256 tile) baked into **4 phase-shifted surfaces** (colors from
  p.dg_color_seq col 1); draw tiles them with surface idx `((counter1>>4) +
  i + j) & 3` = a diagonal twinkle wave (StarSky_1_Draw.gml). CAM_LOCKED
  (screen tiling) only in towns; room-space tiling elsewhere. AUTO-SPAWNED on
  Halloween in any room_type-"A" room whose backdrop != C_BLK1, which then
  forces the backdrop to **black** (p_Room_Start.gml:32-50,
  NIAO_create2(0,0,3,1336)).
- **Moon1** (sprite 637 spr_Moon01 64×64, depth **287**, PI_MOB_ORG):
  camera-locked top-right — X_OFF = viewW−32−96, Y_OFF = 64 (**+48 in
  _New_Kasuto**), plus a `div 1024` parallax drift toward the room far
  corner, recomputed per frame (Moon1_init/update). Init destroys itself
  when the flag is off.
- **Jackolantern1** (sprites 633/634/635 16×16, depth 159 default,
  PI_MOB_ORG): 128-frame candle flicker — `_TIME = counter1 & 127`; 0-63 →
  633; 64+ → 635 if `((_TIME-63) div 21.3333…) == 1` else 634
  (Jackolantern1_draw). draw WITHOUT palidx arg (object palette applies).
- **Skull1** (sprite 10 spr_Skull04 16×16, depth 159, PI_MOB_ORG): static;
  draw WITH palidx (Skull1_draw).
- **AdditionalBGGraphics trophy swap** (init:83-99): on Halloween an
  instance whose sprite == SPR_ITEM_TROPHY (473) hides itself and spawns a
  Jackolantern at (x−8, y−8) — every shelf trophy becomes a pumpkin.
- All 6 sprite PNGs exist in extracted/sprites (633/634/635/637/10 + 473
  reference); StarSky needs no art. NONE are shipped in godot/assets yet.
  NOTE: godot/assets' spr_Skull*/GanonSkull* are the boss/item art — a
  DIFFERENT thing.

### Room-start town effects (p_Room_Start / g_Room_Start)
- **Town palette re-skin** (p_Room_Start.gml:184-271): Halloween + type-"A" +
  town ∈ {Rauru, Ruto, Saria, Mido, Nabooru, Darunia, New_Kasuto,
  **Old_Kasuto**} (8 towns): bespoke per-town BGR ramps (orange/violet/gray
  autumn) spliced at PI_BGR1, plus a fixed spooky MOB ramp spliced at
  PI_MOB_ORG (zeroed for Old_Kasuto + non-house/non-outside rooms). House
  rooms get a house variant.
- **PC disguise** (g_Room_Start.gml:249-255): Halloween + town ∈ the SAME
  list MINUS Old_Kasuto (7 towns) → `pc.Disguise_enabled = 1` (Link wears
  the costume). The two lists differ deliberately.

### Audio (Audio_Create.gml:2851-2869 + Audio_Room_Start.gml:93-138)
`dl_Halloween_TOWN_MUSIC` — a 6-track pool (leader-resolved ids via
extracted/meta/sounds.json):
mus_Wyng1_MazeIsland_Body · mus_IsabelleChiming_OldKasuto ·
mus_Wyng1_OldKasuto_Body · **173 = mus_Z1_Dungeon_Triangle_1a** ·
**195 = mus_Castlevania2_BloodyTears_Body** · **193 =
mus_Castlevania2_Town_Body**. On load/continue the pool is SHUFFLED and one
track assigned per town key (`"_Halloween_Music"+town`, wrap %6) — stable per
session, random across sessions. Room-start: type-"A" + Halloween + town in
the 7-town list + theme is _House01/a town key + room flagged
_Town_Outside/_Town_House → `mus_rm_body` overridden with the town's
assigned track. Game_End frees the pool (cleanup only).

### Dialogue (init_data_dialogue.gml:1319-1486 + update_Dialogue.gml:241-247)
An **indirection map**: `"_Halloween"+<normalKey> → <halloweenKey>` for ~48
normal keys across 5 replacement blocks (_DK0050-005A, _DK0150-015A,
_DK0250-0257, _DK0350-035D, _DK0450-0452; some many-to-one). Town signs
become "GHOST TOWN OF RAURU"/"CURSED TOWN OF RUTO"/…; townsfolk get spooky
lines ("GIVE ME YOUR BRAINS!"). Selected at talk time (update_Dialogue:
241-247, suppressed for `_dialogue_is_special`) AND at townsfolk spawn
(Spawner_NPC_update:170-173 rewrites dialogue_datakey).

### Townsfolk + candy house (Spawner_NPC_update + update_Dialogue:695-742)
- Costume: `Halloween1_enabled && !irandom(3)` = **25%** (1 in 4;
  leader-adjudicated — one agent said 75%, GML `!irandom(3)` is truthy only
  at 0) → sprite datakey `_Castlevania02_NPC0<VER>` or
  `_Castlevania02_Enemy0<VER>` (irandom(1) pick); speeds unchanged;
  _Bulblin town exempt.
- Candy/monster house: fires in ALL towns on Halloween (:697; off-season
  only Saria/Darunia w/ RNG); 35% upgrades the spawn from Ache01(40) to
  Bot_A(52) (:701-708); the emerging creature is FORCED NON-HOSTILE (:736-738
  — a costumed trick-or-treater, not an attack).

### PC delta (PC_update_1:357-384 + PC_update_vertical:100-110)
`(!Disguise_enabled || Halloween1_enabled)` in the Cucco-move guards — i.e.
Halloween unlocks the FULL CUCCO MOVESET (crouch-dash, slow-fall) while the
town disguise is worn. **Port-state (leader-verified): the player Disguise
system + the cucco moveset are UNPORTED and parked with the cucco content by
standing user ruling** → this arm is out of scope; record in DEFERRED (see
"Scope decisions").

## Port design

Follow the OWHiddenExits precedent for the flag (`static var enabled` +
OTHER row + pref) and the CloudLayer/OWSparkle precedents for decor nodes.
New `scripts/halloween.gd` (class Halloween) holds `enabled`, the date
default (`Time.get_date_dict_from_system()` month==10 && day==31 — verbatim
GM), and the apply seams.

Extractor work (both faithful-path):
- **extract_spawns.py gains `data_NIAO_1a`** → new `data/niao.json`
  ({scene: [{slot, x, y, ver, init, pal}]}) — the authored decor placements
  (clouds included; the port's procedural CloudLayer stays as-is, the NIAO
  rows drive ONLY the Halloween props to avoid churn — decision recorded).
- **extract_dialogue.py gains** (a) the direct-datakey set-form (the
  `_DK0050+` ghost-town blocks — the extractor's own comment at :42-45
  documents the gap) and (b) the `_Halloween` remap table → a
  `"_halloween_remap"` block in dialogue.json.

Assets: whitelist sprites 633/634/635/637/10 in extract_sprites.py +
re-bake; census the 6 pool oggs + the `_Castlevania02_NPC0x/_Enemy0x`
costume sheets in godot/assets and ship the missing (all exist in
extracted/sounds + extracted/sprites).

Runtime:
- Decor: new `night_sky_layer.gd` (StarSky star table VERBATIM from
  g_Create:873-1088 + the 4-phase twinkle + Moon child; z behind tiles,
  camera-locked; attached per room when Halloween.enabled — town screen-tile
  branch + the p_Room_Start auto-spawn rule w/ backdrop-to-black via the
  session-32 `backdrop_override`) + `halloween_props.gd` (jack-o-lantern
  flicker + skull, placed from niao.json; trophy swap where
  AdditionalBGGraphics rows carry sprite 473).
- Audio: pool + per-session shuffled town assignment (seeded at load/
  continue like GM) + the room-theme override branch in main._room_theme
  (the exc01 town-redirect precedent).
- Dialogue/townsfolk: remap applied in spawn_townsperson + npc.gd's dlg_key
  lookup; 25% costume branch; the candy-house Halloween arm (all towns, 35%
  Bot, non-hostile — needs the `is_hostile` lever on the fenced gag GameObj,
  npc.gd:815 DEFERRED note).
- Town palette re-skin: the p_Room_Start:184-271 per-town ramps as authored
  palette splices over the scene materials (the session-32 SB1 blackout
  showed the mutation+restore pattern; here it's a swap of the built
  layer_material palettes at populate — restore on room exit for free since
  it recomputes per entry).

### Scope decisions (flag for the user at coding time)
1. **PC disguise + cucco-moveset arm: DEFER** (recommended) — depends on the
   unported Disguise/cucco systems, parked by standing user ruling. Record
   in DEFERRED with citations (g_Room_Start:249-255, PC_update_1:357-384,
   PC_update_vertical:100-110). Everything else ships without it.
2. **Date auto-arm**: port verbatim (auto-ON on real Oct 31) — it's the GM
   behavior and the row lets the user turn it off; the pref only overrides
   when a saved value exists (absent key keeps the date default — mirror
   exactly).
3. **Town palette re-skin** is the largest sub-job (8 towns × bespoke ramps
   + house variants + the mob ramp) — plan it as its own slice (H6) so the
   visible wins (H1-H5) land first.

## The changes (2-3 slices)
- [x] H1. `scripts/halloween.gd` (enabled + Oct-31 date default) + the OTHER
      row "IT'S HALLOWEEN?" (idx after the port's dbljump — GM order has the
      parked ANARKHYA row between; note the deviation) + pref `_Halloween01`
      (absent-key-keeps-date-default semantics) + prefs/apply wiring.
- [x] H2. Assets: sprite whitelist (633/634/635/637/10) + costume sheets
      census (`_Castlevania02_NPC01-04/_Enemy01-04`) + the 6 pool oggs
      census; re-bake sprites_meta.
- [x] H3. Extractors: data_NIAO_1a → data/niao.json (diff-gate: NEW file
      only, spawns.json unchanged); extract_dialogue direct-datakey blocks +
      `_halloween_remap` (diff-gate: dialogue.json gains the _DK0050+ pages
      + the remap block, existing entries unchanged).
- [x] H4. Decor runtime: night_sky_layer.gd (verbatim star table + 4-phase
      twinkle + moon anchor math incl. the New_Kasuto +48 and the div-1024
      parallax) + halloween_props.gd (flicker cadence verbatim, trophy→
      pumpkin swap) + the p_Room_Start auto-sky rule (backdrop_override
      black) + populate/scene_loader attach, all gated Halloween.enabled.
- [x] H5. Audio + dialogue + townsfolk: the shuffled town-music pool (6
      tracks) + room-theme override; the dialogue remap at spawn + talk
      time; the 25% costume branch; the candy-house Halloween arm w/ the
      is_hostile lever.
- [x] H6. Town palette re-skin (p_Room_Start:184-271): the 8-town BGR ramps
      + house variants + the PI_MOB_ORG spooky ramp, applied at populate.
- [x] P. pins: hw_ date-default truth-table, pref-absent semantics, star
      table row-count + sample literals, jack-o-lantern flicker frames at
      sample counters, moon anchor math (incl. New_Kasuto), pool track list
      + shuffle-assignment determinism seam, remap table samples (sign keys
      → ghost-town text), 25% costume odds gate, candy-house 35%/non-hostile
      literals, palette-ramp literals per town.
- [x] V. imports + suite 7/7 + soaks (TownA street/house w/ flag on: sky +
      music + costumes + signs; trophy room; off-season = zero delta) +
      export + DEFERRED tick (+ the PC-disguise arm DEFER entry) + HANDOFF +
      memory.
