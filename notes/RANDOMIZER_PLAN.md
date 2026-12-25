# RANDOMIZER — plan (researched as #185; EXECUTING as #200/#201)

Researched 2026-07-16 (task #185, no code). **UNGATED 2026-07-17: the R0
user decision pass ran (session 37) and the rulings are:**

1. **Scope = THE FULL 26 toggles eventually** — including the structural
   tail (dungeon rooms/locations/boss, town moves, OW biomes, tilesets,
   scenes). R5 keeps its own separate gate and ships one structural
   randomizer at a time; milestones still slice as below.
2. **Seeds = PORT-LOCAL determinism** (same seed → same world between port
   players). NO GM-seed compatibility — do not chase GM's RNG call order.
   **SUPERSEDED 2026-12-24 (user decision): a seed of the shipped original
   (1.7.12.0) builds the same world here.** `RandoGen` rolls GM's dice
   (`core/gm_engine_rng.gd`) in GM's order; every "ruling #2" and "port-local"
   below is history. Proof and how to repeat it: `scripts/rando_oracle/README.md`.
3. **UI = FULL 807-line FileSelect parity** (all pages/toggles/presets,
   GM-styled), not the compact page. Lands with milestone 2 (R6); milestone
   1 may use boot flags + a minimal row in the interim.
4. **Ordering resolved by history**: quest 2 shipped first (#198), as
   recommended — the per-(file,quest) seed + `_FileName_Quest` plumbing
   exists.
5. **Spoiler sidecar = KEEP** (`<file>_Rando_Data.txt`, GM-faithful).

Task #200 = R0 (this ruling + the leader read pass) + R1 + R2.
Task #201 = R3 + probes + bridge seed walks. R4/R6 next milestone; R5 gated.

Leader-researched directly in the GML; claims cited file:line.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.

## Scale (measured)

**10,397 lines across ~75 `Rando_*` scripts** + the 807-line
`FileSelect_Create_Rando` settings UI + the hint system + a per-file
`*_Rando_Data.txt` sidecar. The single biggest unported system left. For
comparison: the whole Halloween theme was ~1 session; this is a **multi-
session campaign (rough est. 4-7 sessions)** even with aggressive slicing.

## How GM's randomizer works (3 layers)

### Layer 1 — CONFIG (per save file)
`global.dm_save_file_settings`: **26 `_Randomize_*` toggles** (census ✔):
Item/PBAG/Key/Skill/Spell/Kakusu locations; Spell/Level costs; XP;
Enemy {Method(type), HP, Damage, Spawner, ENIGMA-pool, Difficulty 1..MAX};
Dungeon {Room, Locations, Boss, Tileset}; Town locations; Overworld biomes;
Palette; Scene — plus start levels/containers (`_File_Start_Level_*`,
`_File_Start_Container_*`), obscurity/dark-room difficulty, and the hint
options (`_Item_Location_Hint`, `_Zelda_Hint`) (Rando_randomize_file.gml:
29-58). Edited on FileSelect's rando pages (FileSelect_Create_Rando.gml,
807 lines); the seed is per (file_num, quest_num)
(`FileSelect_get_file_seed`, FileSelect_Step.gml:106; drawn on the file
card via Rando_draw_seed).

### Layer 2 — GENERATE (once, at file creation / quest-2 rollover)
`Rando_randomize_file` → `Rando_generate` (1,061 lines):
- **The location database**: `Rando_init_location_data` (1,584 lines — a
  giant authored table of every placeable location w/ region + flags) +
  `Rando_is_qual_location` (1,993 lines — the qualification rules engine)
  + add/qual helpers.
- **Sub-randomizers**, each its own script: items (385+631+250+117+28
  lines across the `_items*` family — progression-aware placement with
  guaranteed-progression pools), keys (place_keys + sweep_keys),
  spells/skills, PBags, container pieces, spell costs (127), level costs,
  XP, enemy type/HP/damage/spawners + the ENIGMA pool (244+75+55),
  **dungeon tilesets (735)**, **town locations (553 — moves towns on the
  OW)**, dungeon rooms/locations/boss, OW biomes (60), palettes (303),
  scenes (31), hints (291+238+53).
- **The reachability solver** woven through placement: ~40 small
  `Rando_can_reach_*`/`can_traverse_*` predicates (the hand-authored world
  graph: regions, bridges, caves, towns, palace entries — e.g.
  can_reach_CrystalHolder 83 lines = the win condition) + the
  `Rando_sweep_keys/spells/skills/combo` fixpoint sweeps +
  `Rando_is_attainable`. Placement = shuffle candidate location lists,
  place, re-sweep; progression items validated so the seed is completable
  (Rando_randomize_items_1 loop census ✔).
- Output = one big key→value overlay map written INTO the save file +
  the `<file>_Rando_Data.txt` spoiler/hints sidecar
  (Cutscene_GameEnd_1B_update.gml:487-505 rewrites it on quest rollover).

### Layer 3 — RUNTIME (the overlay)
`f.dm_rando` loads with the file; **49 GML files** consult it with the
`val(ds_map_find_value(f.dm_rando, KEY), default)` idiom (count ✔) — the
port's shipped code is the `default` arm of exactly these reads. Key
overlay classes (frequency census ✔): `<dk>_Randomized`/`_OBJVER` (enemy
type swaps at spawn), `<scene>_FileName_Quest<N>` (alternate tile files —
the SAME hook quest 2 uses), `_OWRC` rows (town/cave location moves),
`_SceneRando_Scene_Randomized` (dungeon room shuffles), `_Dungeon…_Num`
(palace entry mapping), palettes (`_Palette_PC01`…), spell/level costs,
`_Rando_Hint` (NPC hint dialogue + the Zelda hint, Zelda_init2.gml:30),
`_Map_Area_Name` overrides (PauseMenu_update:70).

## What the port already has

- **The no-op provider seam** (the 2026-07-04 decision): every ported
  script that had an `f.dm_rando` read shipped as the default arm — the
  insertion points are documented by the GM sources themselves.
- **Per-save generated-content precedent**: spell_sequences + boulder_order
  are already generated-once-then-saved (the non-rando cousins of the
  overlay model), and `GmRandom` (Phase A) provides deterministic rolls.
- **Alternate-tile-file plumbing arrives with quest 2** (QUEST2_PLAN Q2 —
  `_FileName_Quest` resolution is the same mechanism rando overrides).
- Save schema is JSON and extensible; quest_num shipped; the ENIGMA
  difficulty pool tables (`dm_RandoEnemy`) exist in the GML for extraction.

## Preliminary phases

- [x] R0. **Decision + verify pass** (DONE session 37): rulings above;
      leader read Rando_generate + randomize_items(+_1) + set_data_1a +
      file_load + add_location/init_location_data + the consumer sites in
      full. Results appendix below. (S)
- [x] R1. **Runtime overlay foundation FIRST** (SHIPPED session 37): a `RandoData` provider
      (per-save overlay dict; empty = today's behavior, zero regression)
      + thread the top consumer classes verified by R0: the enemy
      `_OBJVER` swap at spawn (both methods, g_Room_Start_1a:60-114
      semantics), the tile-file override (rando-first precedence,
      g_Room_Start:344-345), `_Level_Cost` load-apply (file_load:170-183),
      and the item-placement override map (file_load:233-247, stored; the
      item-object metamorphosis lane consumes it in R3 alongside the
      dm_ITEM table). Hints threading MOVED to R6 (its own dialogue
      subsystem: g_Room_Start:1040+, update_Dialogue, recorder
      persistence). `_Spell_Cost` apply GATED on the MP-units question
      (see R0 results #9). Testable with HAND-WRITTEN overlay files via
      the new `--rando-file=` flag. (M)
- [x] R2. **Location DB as data** (SHIPPED session 37): bake `Rando_init_location_data`'s 174
      authored rows (+ hints, ALLKEY ratings, condition tags) into
      `data/rando_locations.json` via a diff-gated extractor. The
      qualification RULES (is_qual_location, 1,993 lines) move to
      R3/#201 with the solver — they are generation-time-only code, and
      so is the spawn-datakey resolution pass (init_location_data:
      1524-1580, resolved against live spawn data at generation). (M)
- [x] R3. **The core generator** (SHIPPED session 37b, #201): seed per (file, quest); the reachability
      predicates ported verbatim (~40 small functions) + the sweeps;
      items/keys/spells/skills/PBags/containers placement ("core item
      rando"). Determinism contract: same seed → same overlay (port-local;
      see Open questions on GM seed compat). (L)
- [ ] R4. **Stat randomizers**: enemy type/HP/damage/spawner + ENIGMA pool
      (extract dm_RandoEnemy), spell/level costs, XP, palettes. (M)
- [ ] R5. **Structural randomizers (HIGHEST RISK — own gate)**: dungeon
      rooms/locations/boss, town locations (OW rewiring), OW biomes,
      dungeon tilesets (735 lines), scenes. Each rewires world plumbing
      the port treats as static (ow_world.json, scene graph, tileset
      manifests) — propose shipping the R1-R4 randomizer FIRST and gating
      R5 separately. (L-XL)
- [ ] R6. **UI + hints**: FileSelect rando settings page(s) (GM = 807
      lines; a trimmed port is fine — see Open questions), per-file
      settings persistence + seed display on the file card, NPC/Zelda
      hint dialogue, the `_Rando_Data.txt` spoiler sidecar. (M-L)
- [ ] R7. **Verify**: rn_ probes (determinism: fixed seed → byte-equal
      overlay; solver: N generated seeds all satisfy
      can_reach_CrystalHolder; overlay off = zero delta), `--rando-seed=`
      soak flag, suite + export + docs. (M)

## R3 EXECUTION PLAN (task #201, session 37b — written before code)

**Scope**: the CORE-ITEMS generator = the milestone-1 slice of Rando_generate:
items/PBags/keys/spells placement + the solver, PLUS the cheap inline phases
(level costs, XP, spell costs — generation only; their runtime applies stay
as gated in R1/R4). EXCLUDED (later milestones): enemies, palettes, biomes,
scenes, tilesets, town/dungeon-loc/boss (R4/R5), hint GENERATION (R6 — the
set_data_1a hint block ports behind `hints_enabled = false`).

**Architecture** (3 pieces):
- `godot/scripts/rando_gen.gd` — `RandoGen` (RefCounted, hand-ported): all GM
  Rando-instance state as fields (pools, placed lists, dm_LOCATIONS, the
  overlay-under-construction `sd_map`), the PRNG, the generate spine, the
  items pipeline (randomize_items + _1 + _1a + _1a_1 + _2 + set_data_1a +
  place_keys + place_container_pieces + set_loc_num_options + sweeps +
  attainability), sidecar/spoiler writers, seed plumbing.
- `godot/scripts/rando_qual.gd` — **GENERATED by a transpiler**: the
  1,993-line `Rando_is_qual_location` switch + `_1a` + the ~40
  `can_reach_*`/`can_traverse_*`/`can_get_*`/`can_cross_*`/
  `can_fast_travel_*` predicates, all as `static func f(g: RandoGen)`.
  (`is_qual_location_v1/_v2` are EMPTY dead scripts in the build — census
  session 37b; nothing calls them.)
- `scripts/transpile_rando_logic.py` — GML->GDScript transpiler for exactly
  those files. CLOSED grammar (any unrecognized construct = hard error, no
  guessing): switch/case/if/return/break over the call vocabulary
  `Rando_is_attainable(...)`, `Rando_are_attainable(...)`,
  `Rando_attainable_key_count(n)`, `Rando_is_qual_location(x[, item])`,
  `Rando_can_*()`, `val(ds_map_find_value(dm_save_data, K), D)` -> `g.sd(K,
  D)`, `val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num"+X), n)` ->
  `g.dungeon_num(X, n)`, settings/QUEST_NUM/required_spell fields, string
  ops on the LOCATION_ID arg. Regenerable + diff-gated (loop-unroller
  precedent, tasks #74-76) — mechanical fidelity instead of 3k hand-typed
  boolean lines.

**PRNG (port-local, ruling #2; SUPERSEDED 2026-12-24, see ruling #2)**: a port-owned xorshift32 inside RandoGen
(`_srand(seed)`, `_irandom(n)` GM-inclusive, `_irandom_range(a,b)`,
`_choose([...])`, `_shuffle(arr)` = Fisher-Yates). NOT GM's stream and NOT
Godot's RandomNumberGenerator (engine-version-proof shareable seeds). GM's
per-phase `random_set_seed(Rando_SEED)` structure is kept verbatim.

**Seeds**: quest-1 seed stored in the slot save JSON (`rando_seed`); quest-2
seed = `seed ^ 0xFFFFFFFF` (FileSelect_change_rando_seed:6-11, CASE 1 live;
CASE 2's independent-seed branch is dead). New-seed = randi() 32-bit
(Rando_get_new_seed = randomize()+random_get_seed(), non-deterministic by
design). Boot flag `--rando-gen=SEED` = generate for the current slot with
the milestone settings (items+pbags+keys+spells+costs+xp ON), write the
sidecars, then RandoData reloads — end-to-end playable seed with no UI.

**Puzzle re-roll** (Rando_generate:237-260): GM re-rolls
new_quest_init_puzzles under the rando seed (boulder-circle order + the
spell-sequence tablets) then collects the sequences' spells into the
progression-spell pool. Port: RandoGen re-rolls SaveGame.spell_sequences
(the port's own GM-verbatim model, save_game.gd) + boulder_order with the
DETERMINISTIC generator RNG, and collects the union of tablet spell bits ->
spell names. Rando_SpellSequence_SPELL_COUNT global = read from g_Create at
coding time.

**dm_LOCATIONS build** (generation-time): rando_locations.json rows
quest-filtered then NUMBERED sequentially (add_location:14), ALLKEY ratings/
hints attached, then the spawn-datakey resolution pass (init_location_data:
1524-1580) against spawns.json `_PRIO` rows — needs an ItmXX-object ->
item-type map (GM dm_ITEM; extracted or static-table-with-citation at
coding time) — and the 5 count rows into the overlay. Spell locations skip
resolution (GM :1530-1532). The 9 wise-man rooms' town names = a cited
static table (TownA_60..6B + TownB_60).

**Port-dialect divergences (SUPERSEDED 2026-12-24: the rows are keyed by room as in
GM; files with the old rows still load)**: tile-file
override rows are FILE-keyed — the GM-hardcoded `_WestA_40_FileName_Quest
<NN> = "WestA_002"` row (randomize_items:234) is emitted as `<file(_WestA_
40)>_FileName_Quest<NN>` via the spawns.json tiles[].room reverse lookup.

**Verify (the R7 slice for this milestone)**: rn_ pins — (1) DETERMINISM:
generate(seed X) twice -> byte-identical overlay JSON; (2) SOLVER: N=20
seeds, every one places ALL progression items + passes
`can_reach_CrystalHolder` for the 6 crystal palaces post-placement + zero
"did NOT get placed" leftovers; (3) round-trip: a generated sidecar loads
through RandoData with the R1 lanes live; (4) overlay-off zero delta
(existing R1 pins). Suite 7/7 zero SCRIPT ERROR + soaks (a generated seed
booted via --rando-gen) + export. BRIDGE seed walks (notes/digest_rando/)
run only after the user's bridge go-ahead.

STATUS boxes: R3 stays `[ ]` until the pins above are green.

## R4+R6 EXECUTION PLAN (task #203, session 38 — written before code)

**Scope** = milestone 3: R4 stat randomizers (enemies/HP/damage/XP/spell costs/
palettes + every runtime lane they need) + R6 full FileSelect parity (ruling
#3) + the per-file settings store + hints. R5 structural stays gated.

**USER RULING (2026-07-17, session 38): ADOPT THE GM SPELL-COST GRID.** The
Phase-H MP-units gate is RESOLVED — the port adopts `dg_spell_cost` =
10 cols (spell 0 + 9 bits) x 9 rows (MAG level 1-9), cost =
`grid[bitNum(spell)][level_mag-1]` (get_spell_cost.gml:15); the cucco
toggle keeps its 32/16 literals OUTSIDE the grid (get_spell_cost:2-12).
Grid literals = init_data_spells_1a:1-103; `_Rando_Cost_Max` map =
:104-114 (min(cap, grid[bit][0]); caps 96 / FAIRY 128 / REFLECT 64 /
THUNDER 160). This is a FELT slice (costs become MAG-level-scaled GM
values on the GM-unit bar #169 built) — flagged for the playtest.

### R4 ground truth (read pass, cited)

- **Stat ladders**: `dl_HP` = 40 values 0..960 (init_data_hp.gml:1-41),
  `dl_XP` = 37 values 0..2000 (init_data_xp.gml:1-38); enemies carry
  HP_IDX/XP_IDX and resolve `hp = dl_HP[HP_IDX]` at init2 (universal —
  grep shows zero literal hp assigns in init2 scripts). The port baked
  the RESOLVED values into defs; combat.json objects[] already carries
  per-objver `hp_idx`/`xp_idx`/`atk_lvl`/`respawn` (data_go_prop2 args).
- **Damage grid**: `dg_enemy_damage` 9 wide (level_lif-1 = 0..8) x 16 high
  (attack_level 0..15), data_stat_damage.gml:1-152; consumer
  `ds_grid_get(g.dg_enemy_damage, f.level_lif - 1, _INST.attack_level)`
  (PC_take_damage:26). Overlay keys `_Enemy_Damage<hex x><hex y>` =
  grid (x, y) = (life-1, atk).
- **Load applies** (file_load.gml:144-262), each gated on
  `dm_save_file_settings[_Randomize_*]`: `_Enemy_HP<i>` -> dl_HP with NO
  fallback (:150 — generator writes ALL rows incl. zeros); `_Enemy_Damage`
  falls back to current (:164); `_Level_Cost` falls back (:180, R1
  shipped); `_XP<i>` NO fallback (:190); `_Spell_Cost<i><j>` nonzero-only
  + `_Rando_Cost_Max` clamp (:194-213); spell locations -> the wise-man
  spawn's `_Spell_Bit<dk>` per town (:214-231; port hook = npc.gd NPC_7
  teach-bit resolution); the RE-CLAMP block (:248-262) runs whenever
  item-loc OR spell-loc OR spell-cost rando is on (item rando ALONE caps
  all costs at Rando_Cost_Max — GM quirk, kept). Spell-seq dialogue
  rewires (:263-283) are quest-data driven — the port's SaveGame
  sequences already carry them (verify at coding).
- **Generator — enemies** (Rando_randomize_enemies.gml): method from
  `_Randomize_Enemy_Method` (1 = per-spawn, 2 = type<->type); echo rows
  `_Randomize_Enemy_Method`/`_Difficulty` (:8-10). Candidate registry =
  data_spawn_3a:47-66 (every spawn whose OBJVER is in the 3 static pools
  registers `_Randomize_Enemy_Spawn_Count`/`<n>_Spawn_Datakey` in
  authored data order). Pools = g_Create:1957-2007 STATIC lists (OBJVER1
  ground incl. GlzmA/TektA/ZoraA/WizaA/Blaze/FiRoA/SpTrC, OBJVER2
  flyers Boon/BubbA/GiruA/Moa_A/Moa_B/MobyA/Ra__A, OBJVER3 spawners
  SpPoA/SpRoA/SpBaA/SpMaA/SpMoA). Filters: room `_EnemyRandoOmit` (a
  set_rm_data EXTRA — MazIs rm_num 64+ carry it, rm_data_init_MazIs_A_1:4
  etc.; the dm_spawn-level omit check has NO writer = dead); the
  `_MazIs_` string guard (:41) reads char 9 only = provably inert (kept
  verbatim); difficulty `dm_RandoEnemy[objver_Difficulty] <= setting`.
  Method 1: 3 buckets shuffled independently; bucket 3 skipped unless
  `EnemySpawners_WILL_RANDOMIZE` via the `b1[0]==A3[0]` first-element
  comparison (:79, quirk kept); pairs write `_Randomize_Enemy_Spawn<dk1>
  _Spawn_Datakey_Randomized`+`_OBJVER_Randomized` (:94-95). Method 2:
  unique-objver lists, symmetric pair writes iterated size-1 DOWN to 0
  (later pairs overwrite — NOT an involution; verbatim). HP jitter
  (:200-218): per ladder index, nonzero values +/-25% (val0 =
  max(round(v*.25),1), irandom inclusive, min 1), EVERY index written.
  Damage jitter (:219-244): +/-10%, min 1, i/j DESCENDING.
- **Pool data** (Rando_init_enemy_data.gml, 75 RandoData_enemy rows):
  RandoData_enemy(obj, ver, diff[, enigma, dripper]) builds
  `<OBJVER>_Difficulty` + per-tier indexed buckets `_Difficulty<t><n>_
  Object/_Version/_OBJVER` + `_ENIGMA_Difficulty...`/`_Dripper_...`
  variants when nonzero; `RandoEnemy_difficulty_MAX` = max tier = 4.
- **XP generation** (Rando_generate:329-355): per dl_XP index, nonzero
  +/-25% min 1, `_XP<i>` rows (zeros written as 0).
- **Spell-cost generation** (Rando_randomize_spell_costs.gml): the live
  arm is CASE 3 (:86-126; cases 1/2 dead): cols width-1..1 (col 0
  skipped), max_cost = min(RandoCostMax[bit], grid[i][0]); j ASCENDING
  0..8: jitter [v-25%, v+10%], forced strictly-decreasing (min(val,
  prev - 2*(j>0))), clamp [2, max_cost], rounded DOWN to even.
- **Swap consumer resize** (g_Room_Start_1a:95-108): new w/h from
  dm_go_prop `<name>_Width/_Height` (= PLACEMENT SPRITE dims,
  data_go_prop1:9-10; authored in GameObjectData_Create), re-anchor
  centre-x (`xl = xc - w/2`) + bottom-y (`yt = yt_old + h_old - h_new`);
  obj 90 (TektA) extra `yt -= 16` (:104-107); permission re-set +
  respawn-3 override (:109-115). The ITEM metamorphosis lane
  (:37-59) uses the SAME resize; `item_acquired` gates on the
  RANDOMIZED id (go_spawn_priorities:27-45).
- **Method-1 extras/pal substitution**: enemy init2s + GameObject_
  create_3a:6-15 redirect the spawn-datakey through `_Randomize_Enemy_
  Spawn<dk>_Spawn_Datakey_Randomized` — the swapped-in enemy reads the
  PAIRED row's extras + pal_idx. Port shape: populate substitutes the
  paired ROW's fields (all but x/y/slot), then resizes vs dk1's
  authored geometry.
- **ENIGMA pool consumer** (update_spell_effects:106-131): gated on the
  `_Randomize_Enemy_ENIGMA` SETTING; tier rolls 1/128->4, 1/64->3,
  1/8->2 (only if <= the file's difficulty setting), clamp [1, MAX];
  bucket `_ENIGMA_Difficulty<t>` needs count > 1. **Dripper**
  (update_Drop:1-33): same rolls, `_Dripper_Difficulty<t>` buckets,
  gated on `_Randomize_Enemy_Spawner`.
- **Palettes** (Rando_randomize_palettes.gml 1-303 +
  p_Room_Start_palette_rando.gml): dungeon areas get 2 generated
  palettes + a derived dark BGR4 colour spliced at fixed positions;
  non-dungeon scenes re-roll 1 (1/16: 2) BGR palette slots with
  LIQUID/BURNABLE layers protected; `_Palette_PC01`/`_Palette_Cucco01`
  tunic builds; runtime splices into pal_rm_def + the FGWALL/BGWALL
  shade pass. Depends on get_random_palette2 (GM HSV + dl_COLOR01
  snaps) — its OWN sub-slice, LAST in R4.
- **HP-bar quirk**: Boss_HPBar_udp:16-23 — ShadowLonk01/Ganon3 compute
  the per-unit from dl_HP_DEFAULT (rando-immune); all others from the
  LIVE dl_HP.

### R6 ground truth (read pass, cited)

- **Editor structure** (FileSelect_Create_Rando.gml, 807): states MAIN/
  ITEM/SPELL/DUNGEON/ENEMY/OTHER/SEED; OTHER has 5 sub-states (MAIN/
  ITEMS/SPELLS/SKILLS/REQUIRE). Row grids carry (x, y, value, label,
  desc, desc2); all labels/descs port VERBATIM. MAIN rows: ITEMS/
  SPELLS/ENEMIES/DUNGEONS AND TOWNS/LEVEL COSTS/XP/OTHER/SEED/DONE.
  ITEM page: GENERAL ITEMS/PBAGS/KEY-SANITY/LIMIT OBSCURE/DARK ROOM
  DIFFICULTY/ITEM HINTS/ZELDA HINT/BACK. SPELL: TOWN SPELL/SPELL
  COSTS/BACK. DUNGEON: LOCATIONS/BOSSES/TOWN LOCATIONS/BACK (structural
  toggles EXIST but their generators are R5-gated — the port SHOWS the
  rows; generation ignores them until R5 lands; recorded). ENEMY:
  DIFFICULTY(1..4 slider)/METHOD(0/1/2)/SPAWNERS/ENIGMA/HP/DAMAGE/BACK.
  OTHER MAIN: WARP PENALTY/RANDOMIZE COLORS/SHUFFLE DUNGEON GRAPHICS
  (R5-gated)/START QUEST/START ATK/MAG/LIFE/START ITEMS/START SPELLS/
  START SKILLS/ADJUST REQUIREMENTS/BACK; OTHER ITEMS = 14-item icon row
  (+dolls/HP/MP containers); OTHER SPELLS = 8 start-spell toggles;
  SKILLS = down/up thrust; REQUIRE = crystals count + kakusu count.
  SEED: EDIT SEED (8 hex chars)/NEW SEED/BACK.
- **Settings JSON** (FileSelect_Rando_get_rando_settings.gml:1-71): the
  full key census incl. `_File_Start_Quest/_Items(bitmask)/_<ITEM>/
  _<SPELL>/_STABDOWN/_STABUP/_Dolls/_Container_HP/_MP`,
  `_Kakusu_Required_Count`, `_Crystal_Required_Count`,
  `_ForceQuitPenalty`. Defaults (init_rando_settings): all 0 except
  ENEMY_DIFF=1, WARP_PENALTY=1, QUEST=1, ATK/MAG/LIFE=1, containers =
  CONT_MIN. `FileSelect_Rando_is_on(page|-1)` EXCLUDES the handicaps.
- **Seeds**: `dm_RandoSeeds[get_file_seed_dk(file, quest)]`; change_
  rando_seed CASE 1 = q2 = q1 ^ $FFFFFFFF, both persisted as saved
  values `_File_Seed_Quest<N>` (:24-25).
- **Generation triggers**: FileSelect_register_file:142-147 (on
  REGISTER, settings JSON snapshot -> `_Save_File_Settings` in the save
  + Rando_randomize_file(file, quest, seed, settings));
  Cutscene_GameEnd_1B_update:556-560 (quest-2 rollover regen).
  FileSelect_Step:72-76 clears dm_rando + re-inits settings outside
  REGISTER/RANDO states; :84 clears the file card info on REGISTER.
- **Settings store**: `_Save_File_Settings` (JSON) in the slot save,
  loaded file_load:66-77 into global.dm_save_file_settings — the R4
  apply gates read THIS (the R1 presence-gate deviation dies here).
- **Hints**: generation = set_data_1a:142-213 (inline at placement,
  already ported behind hints_enabled) + Rando_generate_hints;
  runtime = NPC '?' hint dialogue (g_Room_Start:1040+, update_Dialogue),
  Zelda hint (Zelda_init2:30), found-hint recorder ->
  `_Found_Hint` in the sidecar (file_save:109-118, file_load:126-137);
  pause SPELL-menu hold-B found-hints / hold-Y key info views.
- **Port seam**: godot/ui/file_select.gd already enums STATE_RANDO = 3
  with the register-row stub at :416; the scope fence comment comes out.

### R6b ground truth (read pass, session 38b, cited)

- **The live hint model is VER 2** (`global.RandoHints_VER = 2`,
  g_Create:104) — the whole `RandoHints_VER == 1` block of
  Rando_generate_hints:4-161 is DEAD; generate_hints reduces to a
  re-seed + THE ZELDA HINT switch (:162-289). The NPC hints are chosen
  by `Rando_prepare_hints` + attached inline by set_data_1a:142-213.
- **Seed set + vanilla-hint marks live in init_data_dialogue.gml ONLY**:
  39 `ds_map_set(g.dm_RandoHints, _dk, 1)` lines = the hint-capable
  dialogue datakeys; 21 `_dk + "A" + "_Hint"` marks = vanilla dialogues
  that were hints (drive the "SORRY" fallback, update_Dialogue:148-158:
  Rauru/Saria/Darunia -> "SORRY,<NOTHING." else "SORRY.<I KNOW<NOTHING.").
- **The hint-NPC census** (g.dm_RandoHints numbered rows) is built at
  DATA LOAD in data_spawn:360-400: every spawn whose `_Dialogue<dk>`
  extras dk is in the seed set gets `<N>_Dialogue_Datakey/_Spawn_Datakey/
  _Area/_Rm_Name/_Scene_Hint_Num` rows (area = the room's town name via
  `dm_rm[<rm>_Town_Num]`, else "_Other"; scene num = per-room counter in
  authored row order). The `"_Rando_Hint"` extras tag writes
  `<dk>_Rando_Hint_Qualified` (data_spawn:409) — **ZERO consumers, dead**.
  Port data: spawns.json carries the rows (BOTH branches — tiles owner
  rooms + rooms-branch non-owner lists, the 35b lesson) but NOT town
  attribution -> extract_spawns.py gains a `towns` map (set_rm_data
  `"_Town" + name` extras, both literal + `_town_name1` var forms);
  NEW extract_rando_hints.py bakes seed dks + marks + the census ->
  data/rando_hints.json. Census global numbering = port walk order
  (tiles branch then rooms branch; per-room scene numbering authored-
  exact) — recorded dialect under ruling #2 (port-local seeds).
- **prepare_hints** (Rando_prepare_hints.gml): re-seed; per location
  1..COUNT shuffle its `_Hint<j>` list, store `<loc>_ChosenHintDialogue`
  (choice [1] if [0] names a boss and DungeonBoss_WILL_RANDOMIZE);
  build `dl_hint_loc_nums_shuffled` (1..census count, shuffled) + the
  22-item `dl_hint_items` list. Hint texts come from rando_locations.json
  rows (conds: `no_town_rando`/`no_dungeon_loc_rando`/
  `no_dungeon_boss_rando` = include only while that toggle is OFF —
  responds to the R6a settings even though R5 generation is gated).
- **set_data_1a:142-213 attach**: placed item in dl_hint_items; skip
  _ALLKEY under key rando, _MASK outside q2, the Zelda-hint item
  (setting 1 skips _FLUTE / 2 skips _ALLKEY); walk the shuffled census
  until `Rando_is_qual_hint_location(rm, scene_hint_num)` passes (a
  36-case switch keyed `<rm><scene_hint_num_hex2>` over
  Rando_is_qual_location(town) + can_reach_RoyalCemetery/Saria2/
  DaruniaField + is_attainable(_CROSS/_BOOTS) — hand-ported, NOT
  transpiled); `&` in the chosen dialogue -> string_letters(item).upper;
  write `_Rando_Hint_Count`, `_Rando_Hint<NN>_Dialogue{,_Datakey}`,
  `_Rando_Hint<NN>_Item`, `_Rando_Hint<dlg_dk>{,_Hint_Num}`; the used
  census slot leaves the shuffled list.
- **generate_hints ZELDA tail**: setting 1 = FLUTE loc's hint list, 2 =
  ALLKEY loc's, 3 = the hardcoded per-town JUMP switch (`_JUMP_Location`
  town, `_Town_Rando_<town>A` default = itself); writes the same
  `_Rando_Hint<NN>_*` family under dk `_Zelda_Hint` +
  `_Zelda_Hint_Dialogue`.
- **Runtime**: RandoHints_enabled = GM global PREF latched at last
  generation (NPC_GIVE_HINTS || ZELDA_HINT, Rando_generate:973 +
  save_game_pref) — port derives it PER FILE from the loaded settings
  (recorded dialect; strictly kills a cross-file leak). NPC lane gate =
  enabled && `_Randomize_Item_Locations`; Zelda lane gate = enabled &&
  `_Zelda_Hint`. NPC_init2:314-330 = `RandoHint_hint_num` (0 once the
  recorder has the hint); NPC_draw:6-8 / Zelda_draw:5-8 = the `"?"` at
  (x-4, yt-7); update_Dialogue:130-197 = the text override + SORRY
  fallback + THE RECORDER (first read: append 2-hex num to
  `_Found_Hint_Num`, store _Dialogue with `<`/`>` -> spaces, _Item,
  _Text01/_Text02 split around the item word); Zelda_init2:30-36 = q1
  spawns an NPC_0 v1 at (x-8, y-4) with dk `_Zelda_Hint` (the q2 awake-
  Zelda TYPE_ZLDA2 page-"01" arm rides the same override);
  g_Room_Start:1041-1062 = per room-A recompute of
  `_Hint<i>_Item_Found` (spells & bit, else item_acquired).
- **Persistence**: file_save:101-118 merges `_Found_Hint` =
  json_encode(recorder) into the `_Rando_Data.txt` sidecar (only when
  recorder non-empty && item rando); file_load:126-137 decodes it back;
  FileSelect_Room_Start:48 / file_save:31 (eliminate) / GameEnd_1B:486
  clear it.
- **Pause hold views** (Surface_Step:76-90 + Surface_Draw_End:52-59):
  paused, tab != MAP; F3/GP_Other1 (pad X) alone + NPC lane ->
  draw_rando_hints (spr_Font2 6x6 rows, W = 16+4+44*6 snapped, panel
  left of the menu; found items grey out); F4/GP_Other2 (pad Y) alone +
  `_Randomize_Key_Locations` -> draw_key_stats ("P<i>
  <acquired>/<total>  key* <held>" per dungeon 1-6,
  get_key_count_acquired / dm_spawn `_Dungeon<i>_Key_Count` /
  get_key_count).
- **KEY-SANITY SEMANTICS GAP found (R4e residue, fixed here)**: GM keys
  are IDed `_KEY<dungeon><ordinal>` — a rando key credits ITS OWN
  dungeon wherever picked up (get_key_count digs f.dm_keys by id). The
  port's `Player.add_key()` credited the CURRENT dungeon; the
  metamorphosis pickup now routes the rando key id's dungeon digit.
  Panel totals = generator-written `_Dungeon<NN>_Key_Count` overlay rows
  (port-local extension; equals GM's data-census values). Acquired =
  NEW `Player.keys_acquired_by_dungeon` (monotone, persisted; missing on
  old saves -> seeded from held, recorded).

### R4f ground truth (read pass, session 38b, cited)

- **Generation** (Rando_randomize_palettes.gml): :1-8 latches the
  RandoPalette_state PREF (2 when `_Randomize_Colors`, else 0) — the
  ROWS generate UNCONDITIONALLY (gates are runtime). :10-42 = 15 base
  hues (BGR literals -> hue ±irandom(5), + a -2 "greyscale" sentinel,
  shuffled). :43-112 DUNGEON lane (areas _PalcA_.._PalcH_; PalcZ takes
  the non-dungeon lane): per area, BGR1 = get_random_palette2(hue[i]),
  BGR2 = grp2(hue[i+1]), BGR4's "B" slot = BGR1's B-slot colour dimmed
  (value clamp [4,64]) — spliced over every room's file palette ->
  per-room `_Palette_Rando<rm>` rows (identical within an area).
  :113-259 NON-DUNGEON lane: per room, census the file's BG0x/FG0x
  layer PIs (LIQUID/BURNABLE layers' PIs = protected, :148-190),
  shuffle, count = 1 + !irandom(15); **GM QUIRK: every k splices over
  the PRISTINE palette and overwrites the row -> only the LAST column
  survives** (:248-256, kept verbatim). :262-293 = `_Palette_PC01` /
  `_Palette_Cucco01`: 3 tiers x build_pal(skin/legs, tunic_i/body,
  outline/accent_i, C_BLK1) from a shuffled 15-entry tunic-colour list
  (11 families' tier-2/3/4 + C_WHT2/GRY4/BLK1 + 4 shuffled brights).
- **get_random_palette2.gml**: HGH/MID/SHD via GM-HSV rolls (0-255
  scales; sat/lum choose-ladders; hue ±irandom(31)); any roll that
  lands EXACTLY on a pal-swap KEY colour (C_WHT0..C_CYN0/C_ALPHA0)
  snaps to a dl_COLOR01 grid entry (mid/hgh) or C_BLK1 (shd); returns
  build_pal(hgh,mid,shd,BLK ×2) = slots [W=hgh R=mid B=shd G=BLK ...].
- **Runtime** (p_Room_Start_palette_rando.gml): gate = RandoPalette_
  state && room-type A && not title/fileselect; dungeon rooms need
  dungeon_num || state==2. Splice `_Palette_Rando<scene>` over
  pal_rm_def at PI_BGR1; dungeons additionally derive FGWALL01_01's
  PI shade x0.8-value -> write into every BGWALL01_01/WINDOW01 layer
  PI's shade slot (key-colour collisions -> C_BLK1). `_Palette_PC01`/
  `_Palette_Cucco01` splice at PI_PC1/PI_CUCCO1 (tunic tiers; the dark
  PC set PAL_PC_7/A/B stays fixed). GM also has an OPTIONS RandoOptions
  page toggling state 1/2 post-hoc — DEFERRED (residue row).
- **Port shape (dialects, ruling #2, cosmetic lane)**: rows keyed by
  TILE name (`_Palette_Rando<Tile>`, quest-resolved; shared-tile
  borrower rooms take the surviving row) + per-AREA dungeon rows
  (`_Palette_RandoArea<_PalcX_>`); values = JSON dicts of #RRGGBB
  lists (the port palette = pal_table columns, Palette.scene_table).
  Layer-PI census + p_init named colours baked by NEW
  extract_rando_palette_pis.py (GM iterates live dm_tile_layer_data).
  GM-HSV helpers reimplemented on 0-255 scales — key-colour guard runs
  against the PORT's key set (self-consistent; exact GM rounding not
  load-bearing under port-local seeds). Runtime applies in
  scene_loader (columns 0/1 + col3 slot-B + the wall shade pass) and
  player.gd `_apply_palette` (PC tiers 0-2 skin/tunic_i/hair, cucco
  tiers 10-12 legs/body/accent_i; dark tiers untouched; the port keeps
  the Y sword-highlight slot — GM writes a -2 sentinel there).

### Execution order (suite green at every boundary)

- [x] **R4a settings store** (SHIPPED session 38): SaveGame.file_settings
      + file_seeds persisted per slot; every RandoData apply + the
      enemy-swap method gate read GM-exact settings (settings-first w/ the
      generator's own overlay echo row as the hand-fixture fallback —
      recorded); `--rando-gen` installs SESSION debug settings
      (RandoData.debug_settings) so the slot JSON stays untouched.
      Clears the R1 presence-gate DEFERRED row.
- [x] **R4b StatTables + applies + consumers** (SHIPPED session 38):
      stat_tables.gd (DL_HP 40 / DL_XP 37 ladders + the 10x9 spell-cost
      grid + `_Rando_Cost_Max`, live/default split); GameObj.set_vitals
      value->tier remap (identity when pristine; off-ladder literals like
      Ganon2's 9 pass through); ShadowLonk/Ganon3 = set_vitals_default
      (their GML reads dl_HP_DEFAULT — vitals AND bar rando-immune);
      CombatData.enemy_damage routed live-first; THE FELT SPELL-COST
      ADOPTION (main.gd cast + pause-menu display via
      StatTables.spell_cost_for; cucco toggle = the GM 32/16 literals);
      RandoData applies HP/damage/XP/spell-cost w/ the no-fallback
      quirks + the re-clamp block (item rando alone caps costs — kept);
      wise-man `<town>_Spell` override (main populate -> npc.gd NPC_7);
      NPC_D map-shop `_Map1/2_Cost` override (NPC_D_init2:14-27).
- [x] **R4c pool extraction** (SHIPPED session 38, class 5):
      scripts/extract_rando_enemy.py -> data/rando_enemies.json (pools
      49/12/5 objvers; 75 tiered objvers + ENIGMA 33 / Dripper 47 tier
      buckets; difficulty_max 4; 109 omit-room keys (padded+unpadded);
      198 go_prop placement sizes + indices, TektA=90 confirmed).
      Deterministic reruns; assertion battery; the three data_go_prop1
      authored forms all parsed.
- [x] **R4d generator lanes** (SHIPPED session 38): randomize_enemies
      (spawns.json registry walk in stored order — port-local dialect,
      ruling #2 — + the 3-bucket shuffle w/ the b1[0]==A3[0] spawner
      gate + method-2 downward symmetric writes) + HP ±25% / damage ±10%
      jitters + the XP block + spell-costs CASE 3 (even-rounded,
      descending-by-≥2, cost-max clamped) + the REAL pbag-average MAP
      pricing arm (JAR-objver XP indices via combat.json). `_gm_round`
      (banker's) replaces roundi in EVERY jitter envelope — fixes the R3
      level-cost envelope quirk too. Full-settings seed: 5025 overlay
      rows.
- [x] **R4e runtime swap tail** (SHIPPED session 38): populate bottom-
      anchored resize (centre-x halves, +TektA -16) via go_prop sizes;
      method-1 paired-row adoption (all fields but x/y/slot — extras +
      pal follow the swapped-in enemy); item metamorphosis (typed-id ->
      Itm object + overlay `<id>_Version` rows, "RANDO item" boot line;
      acquired gate = the consumed-slot record); ENIGMA transform pool
      roll in GameObj.enigma_target (tier rolls 1/128 / 1/64 / 1/8,
      is_ver(52,1) hp-0 rule). Dripper: the host mechanic (Drop landing
      -> Bot, update_Drop) was NEVER PORTED (the drop spawner kind emits
      a hazard projectile only) -> the pool data ships, the consumer
      rides the new DEFERRED row.
- [x] **R6a FileSelect rando editor** (SHIPPED session 38):
      ui/file_select_rando.gd — all 7 states + the OTHER 5 sub-pages, GM
      labels/descs/values (SPAWNS/TYPES, FLUTE/ALLKEY/JUMP TOWN...), the
      dependent-row skip, zelda-hint ALLKEY-skip + hint/key kick rules,
      the 8-nibble seed editor + NEW SEED, per-file seeds w/ the
      q2 = q1^$FFFFFFFF relation; file_select.gd STATE_RANDO live (cue
      transitions, RANDO row opens the editor, register DONE ->
      _register_file = settings snapshot + seeds + start handicaps
      (SaveGame.apply_start_handicaps) + the ALWAYS-runs generator;
      Step:72-76 settings reset); the file-card RANDO + seed line; the
      quest-2 rollover regen (SaveGame.quest2_rollover). Recorded
      dialects: port menu chrome (rows/labels, not a Draw_Rando pixel
      clone); START ITEMS as a labeled list (GM: icon strip); start
      dolls add LIVES directly (GM marks world doll ids acquired);
      pre-register seed edits persist only on register.
- [x] **R6b hints** (SHIPPED session 38b): NEW scripts/extract_rando_
      hints.py -> data/rando_hints.json (39 seed dks / 13 unique vanilla
      marks (21 authored lines) / the 38-NPC census — EXACTLY the 38
      Rando_is_qual_hint_location cases, 1:1, town-attributed via the
      NEW spawns.json `towns` branch, 97 rooms, tiles+rooms byte-
      identical); rando_gen prepare_hints + the set_data_1a:142-213
      attach (skips/churn/&-replace/removal verbatim) + the hand-ported
      38-case qual switch (GM-padded rm_gm keys — hex_str pads EVEN) +
      generate_hints ZELDA tail (FLUTE/ALLKEY loc hints + the 7-town
      JUMP switch, no _Nabooru case kept) + location `_Hint<j>` rows
      (R5-cond filtered) + `_Dungeon<N>_Key_Count` overlay rows;
      runtime: RandoData recorder (load/clear/record/refresh/rows) +
      per-file hints_enabled (recorded dialect vs GM's global pref),
      npc.gd '?' + the talk() override + SORRY fallback + first-read
      recorder, main.gd populate refresh + the Zelda-hint NPC_0 spawn
      (Zelda_init2:30-36), SaveGame.save `_Found_Hint` sidecar merge,
      pause hold-F3/padX hints + hold-F4/padY keys panels; the R4e
      KEY-SANITY routing fix (rando `_KEY<d><o>` credits its own
      dungeon) + monotone keys_acquired counters (persisted, migrated).
      Verify: 5 services + 10 ui rn_ pins; suite 7/7 zero SCRIPT ERROR;
      seed-777 TownA_000 soak (hint lane live via debug_lane_settings
      `_Item_Location_Hint`) + 3 vanilla soaks zero leak.
- [x] **R4f palettes** (SHIPPED session 38b): NEW scripts/extract_rando_
      palette_pis.py -> data/rando_palette_pis.json (662 tiles' used/
      protected layer-PI census, GM two-pass w/ LIQUID/BURNABLE
      protection + 63 p_init named colours); rando_gen GM-HSV helpers
      (0-255 scales) + _grp2 (get_random_palette2: choose-ladder
      sat/lum rolls, ±31 hue offsets, the key-colour snap tables ->
      dl_COLOR01 grid / C_BLK1) + randomize_palettes (15 base hues ±5 +
      greyscale sentinel, 8 dungeon-area BGR1/BGR2 rows + the dimmed
      BGR4 B slot [4,64], per-tile non-dungeon column re-rolls incl.
      the GM last-k-wins quirk, the 37-entry tunic list -> _Palette_
      PC01/_Palette_Cucco01 3-tier rows; rows generate UNCONDITIONALLY,
      GM :1-8) wired before randomize_enemies; runtime: RandoData.
      apply_palette_rando in scene_loader (cols 0/1 + BGR4 shade + the
      FGWALL->BGWALL/WINDOW shade pass) gated on `_Randomize_Palette`,
      player.gd tunic hooks (PC tiers 0-2 skin/tunic/hair, cucco tiers
      10-12 legs/body/accent; dark set + disguise rando-immune).
      Recorded dialects (plan "R4f ground truth"): per-TILE/per-AREA
      keying, port-JSON row values, port-HSV rounding, Y-slot kept.
      Verify: 6 new rn_ pins (probe_services), suite 7/7 zero SCRIPT
      ERROR, seed-777 PalcA_016 + TownA_000 soaks + vanilla zero-leak.
      Residue -> DEFERRED: the GM OPTIONS RandoOptions page (post-hoc
      state 1/2 toggle).
- [~] **Verify/wrap**: session 38 verified the R4a-R4e + R6a slice —
      27 new rn_ pins (12 services / 9 enemy_ai / 6 ui), suite 7/7 zero
      SCRIPT ERROR, soaks (seed-777 full-settings PalcA_016 w/ all 5
      PRXM swaps varied + the PalcA_000 "RANDO item" metamorphosis line;
      TownA_007/PalcA_016 vanilla regression w/ zero rando leak), build
      re-exported, docs/DEFERRED updated. Session 38b verified R6b+R4f:
      21 more rn_ pins (11 services / 10 ui — suite totals now 7/7 zero
      SCRIPT ERROR), seed-777 soaks (TownA_000 hint lane + PalcA_016/
      TownA_000 palette lanes) + 4 vanilla zero-leak soaks, build
      re-exported (22:26). REMAINING: the bridge digest of the new UI
      (rando editor pages, the '?' NPCs + a hint dialogue, the pause
      hold panels, a recoloured dungeon/town pair, the rando tunic) +
      a live jittered-stat spot check — NEEDS the user's editor +
      godot-ai bridge reconnected; then #203 closes.

## R3 SHIP RECORD (task #201, session 37b, 2026-07-17)

- **rando_qual.gd GENERATED** (transpile_rando_logic.py, closed grammar): the
  1,993-line qual switch + _1a + 33 predicates = 35 funcs / 1,370 lines,
  zero hand-typed logic, import-clean, spot-verified vs GML.
  is_qual_location_v1/_v2 = EMPTY dead scripts (nothing calls them);
  Rando_randomize_items_2 = DEAD CODE (zero callers) — both skipped.
- **rando_gen.gd hand-ported** (~850 lines): xorshift32 port-PRNG w/
  per-phase re-seed; dm_LOCATIONS build from rando_locations.json (quest
  filter -> sequential numbering -> ALLKEY/hints attach -> the spawn-dk
  RESOLUTION pass vs spawns.json PRIO rows w/ per-room override lists +
  padded/unpadded room-name canonicalization — dks emitted in the PORT-
  canonical room form so overlay rows equal the runtime hook's composed
  keys); puzzles re-roll (boulder + 3 tablets, GM model w/ our RNG,
  SPELL_COUNT=3) + sequence-spell collection; the FULL items pipeline
  (randomize_items wrapper, items_1 progression engine w/ the trial test +
  ALLKEY lottery/lazy-backfill + FallingKey lane, items_1a(_1) Mido
  bootstrap, set_data_1a, set_loc_num_options, place_keys, container
  pieces, sweeps); spell-locations phase; level costs; MAP pricing
  (pbag-average arm falls to the GM-authored 350/550 fallback until R4's
  dl_XP data — recorded); sidecar/spoiler writers (merge-both-quests, q2
  seed = q1 ^ $FFFFFFFF); `--rando-gen=SEED` boot flag.
- **Port-local derivations (recorded, ruling #2)**: key ids `_KEY<dngn>
  <ordinal>` from the location DB (GM derives from the data_spawn walk;
  runtime never reads them until the metamorphosis lane; R4 restores
  exact ids), typed vanilla-id stand-ins for non-key spawns, XP-row
  generation deferred to R4 with the dl_XP data (runtime apply is R4
  anyway), spell-cost generation deferred with the units gate.
- **Verify**: rn_ pins — determinism (same seed -> byte-identical 750-row
  overlay), difference, SOLVER (8 seeds x 6 palaces CrystalHolder + 15
  progression items ALL completable; ALLKEY deliberately excluded — GM's
  lazy backfill only fires when its spot qualifies, the key-count OR-arm
  carries completability), round-trip through RandoData (159 spawn
  overrides), q2-seed relation. Suite 7/7 zero SCRIPT ERROR. Soak:
  `--rando-gen=12345` boots clean (both quests generated, 362 spoiler
  lines, 750 rows loaded); the soak's sidecars were removed from the live
  user:// slot afterwards. 3 generator defects found+fixed during bring-up
  (rooms-branch tile mapping, per-room spawn-list overrides, room-name
  canonicalization).

## MILESTONE-1 SHIP RECORD (R0-R2, task #200, session 37, 2026-07-17)

- **R2**: `scripts/extract_rando_locations.py` -> `godot/data/
  rando_locations.json` — 174 locations / 519 hints / 128 ALLKEY ratings,
  authored order + condition tags (7 quest-gated locations; hint conds
  8 town / 90 dungeon-loc / 65 boss = the wrapper census exactly);
  deterministic (byte-identical reruns); spot-verified vs the GML
  (EastA_26 conditional hints, the `_PalcF_13` falling-key row incl. its
  `falling_key` marker). LocCatID/_ALLKEY_RATING vars resolved from
  Rando_generate:261-275 / init:1-5.
- **R1**: NEW `godot/scripts/rando_data.gd` (overlay/full/tileset stores,
  `rd()` idiom, GM-shape + flat-dict sidecar parsing, per-quest selection,
  `apply_on_load` = `_Level_Cost` -> the NEW mutable `Player.dg_xp_next`
  (DG_XP_NEXT stays the const default) + the item-placement override map
  w/ the "undefined"-spawn-dk skip). Wired: `SaveGame.load_save()` tail +
  clear-on-missing; `SceneLoader.quest_tile_file()` rando-first precedence
  (file-keyed port dialect — recorded); main populate: per-trigger
  authored-ordinal GM spawn datakeys + the enemy swap (methods 1/2,
  g_Room_Start_1a semantics incl. the _EastA_59 GeldA/GlzmA/LeevA guard +
  the SpMaA/SpWoA cam-range guard) applied BEFORE all branches so the
  PRXM queue carries swapped rows; `--rando-file=` boot flag (loads after
  the arg loop — order-independent vs --quest2); a "RANDO swap" boot-log
  line per substitution (seed-walk evidence for R3).
- **Verify**: 15 new rn_ pins (probe_services provider block: GM-shape
  parse, quest selection, level-cost live-table apply + reset, override
  map; probe_enemy_ai consumer block: tile precedence x4, swap methods,
  settings gate, split_objver, clear-restores). Suite 7/7 zero SCRIPT
  ERROR. Soaks: WestA_000 vanilla + overlay (the tile override moved the
  PC landing spot — geometry demonstrably swapped), PalcA_016 vanilla +
  overlay (**boot log: all 5 PRXM rows swapped, `_PalcA_10_PRXM00`-`04`,
  GeldA<->GlzmA, ElevA untouched**). Fixture =
  `godot/tests/rando_overlay_sample.json`.
- **Residues** -> DEFERRED.md "Randomizer R1 residue (#200)" (swap resize
  anchor, method-1 extras substitution, `_Spell_Cost` units gate, enemy
  HP/damage/XP applies, hints, TSRC/tileset consumers, item metamorphosis).

## R0 READ-PASS RESULTS (session 37, 2026-07-17 — leader-read, file:line cited)

### 1. Storage model — THREE sidecar files, not the save file
`Rando_randomize_file.gml:63-99`: the generator writes
- `<prefix>_Rando_Data.txt` — the overlay, as `{_Quest<NN>_Rando_Data:
  json_encode(overlay), _Quest<NN>_Rando_Debug_Data: ...}`; an existing file
  is read and MERGED first (:65-77), so quest-1 + quest-2 overlays coexist.
- `<prefix>_RandoDungeonTilesetData.txt` — its own map (tileset rando).
- `<prefix>_Rando_Spoiler.txt` — the human spoiler (dm_debug_data rows).
The plan's old "written INTO the save file" claim was WRONG. `file_save.gml:
109-118` re-writes `_Found_Hint` (the hint recorder) into the SAME sidecar.

### 2. Runtime load = file_load.gml:78-280, a TWO-LANE model
Lane A (load-time APPLY into live tables, each behind its
`dm_save_file_settings[_Randomize_*]` gate):
- `_Enemy_HP<i>` -> g.dl_HP (NO fallback — bare val(), missing row = 0!);
- `_Enemy_Damage<i><j>` -> g.dg_enemy_damage (falls back to current);
- `_Level_Cost<i><j>` -> f.dg_xp_next (falls back);
- `_XP<i>` -> g.dl_XP (NO fallback);
- `_Spell_Cost<i><j>` -> g.dg_spell_cost (only nonzero; clamped by
  dm_Spell `<bit>_Rando_Cost_Max`, re-clamped :248-262);
- spell locations -> g.dm_spawn `_Spell_Bit<wise_man_dk>` per town;
- item placements: `_Location<N>_Spawn_Datakey`+`_Item_ID_Randomized` ->
  g.dm_spawn `<dk>_Item_ID_Randomized` + `<item>_Spawn_Datakey_Randomized`;
- `_Overworld_TSRC_Randomized` -> OVERWORLD.dm_Rando_TSRC; tileset sidecar
  `_Randomized_Tiles01` -> global.dm_randomized_tiles01 (ds_map_read!);
- spell-sequence dialogue rewires (:263+).
Lane B (lazy `val(ds_map_find_value(f.dm_rando, K), default)` reads at the
49 consumer sites). `FileSelect_Step.gml:74` clears dm_rando outside the
REGISTER/RANDO states; `f_init.gml:130-132` creates the maps.

### 3. Determinism contract — PER-PHASE RE-SEED
Every sub-randomizer starts with `random_set_seed(Rando_SEED)`
(Rando_generate:239/285/331/376/582/848; randomize_items:1/:235, etc.), so
phases are RNG-independent: toggling one randomizer does not change
another's rolls. The port generator mirrors this with GmRandom re-seeded
per phase. Seed store = FileSelect `dm_RandoSeeds[get_file_seed_dk(file,
quest)]` (FileSelect_get_file_seed.gml); register writes both quests'
seeds; generate's DEBUG block previews quest-2 as `seed ^ $FFFFFFFF`
(Rando_generate:130) — display only.

### 4. Rando_generate ordering (the phase spine)
init lists + vanilla spell<->town table written UNCONDITIONALLY (:65-82,
`_<SPELL>_Location`/`_<Town>_Spell`; quest 2 adds _SUMMON/_Bulblin :45-61)
+ `_Rando_Seed` (:97) -> RESET globals from *_DEFAULT copies (:228-236) ->
[if items||spells] puzzles re-init + spell-seq spell collection +
`Rando_init_location_data()` (:237-277) -> overworld_biomes -> scenes ->
dungeon_tilesets -> palettes -> enemies (:278-282, gates internal) ->
LevelCosts inline (:283-328, +/-25%% jitter, monotonic clamp min=prev+1
max=9999-remaining, iterates stat columns width-1 DOWN to 0) -> XP inline
(:329-355, +/-25%%, min 1) -> town_locations (:356) -> **DungeonRooms =
EMPTY BLOCK (:360-362, a GM NO-OP!)** -> DungeonLocations palace-entry
shuffle (:363-568) -> DungeonBoss arena shuffle (:569-838, palaces A-F) ->
**SkillLocations = EMPTY BLOCK (:839-841, NO-OP; skills only participate
via reachability sweeps)** -> spell_costs (:842) -> SpellLocations
(:846-961, constrained JUMP/FAIRY pairs when items off; JUMP excluded from
Nabooru + q2 Bulblin 7/8 roll when items on) -> `_<SPELL>_Location_Num`
rows (:962-970) -> [if items] hints prep + `Rando_randomize_items()` +
`Rando_generate_hints()` (:971-991).

### 5. Items placement discipline (randomize_items + _1 + set_data_1a)
- Pools: A = progression (CANDLE GLOVE RAFT BOOTS FLUTE CROSS HAMMER
  BRACELET BOOK RFAIRY NOTE + quest items TROPHY/MIRROR/FLOWER/CHILD
  [+MASK q2] with dm_spell_quest town bindings); B/C = the rest (MEAT
  SHIELD RING PENDANT SWORD MAP1 MAP2 [+BOTTLE q2 if INCLUDE_BOTTLE], 1UP
  x4(q1)/x3(q2), HEART/MAGIC container pieces, PBags if included).
  CONTAINER_METHOD=3, CONTROL_ALLKEY=2 hardcoded (randomize_items:5-6).
- ALLKEY pre-lottery (items_1:8-63): weighted by `_ALLKEY_Rating` (1/2/3/
  4/5 -> 4/12/14/16/18 tickets) modulated by `_Obscure` (2 -> 3, 3 -> 1);
  the winner is remembered and ALLKEY is LAZILY placed by set_data_1a the
  moment that location qualifies (:226-238).
- Loop: `Rando_sweep_combo(2)` fixpoint -> bootstrap `items_1a` if Mido
  unreachable -> progression loop (max |prog|*16 passes): per item,
  `set_loc_num_options` computes qualified spots, the "adds progression?"
  TRIAL (place hypothetically, `place_keys(0,0)`, does any unqualified
  location become qualified? roll back lists) or the quest-item town-spell
  shortcut; place via `Rando_set_data_1a`, re-sweep -> place all keys ->
  leftover prog items -> HEART/MAGIC weighted fill (non-obscure x3) into
  QUALIFIED spots -> bulk fill from the shuffled location list, no qual
  check -> final sweeps. FallingKey backfill + `_WestA_40_FileName_Quest
  <NN> = "WestA_002"` hardcoded (randomize_items:234!) + MAP1/MAP2 price
  rolls from what landed there (:235-363).
- set_data_1a overlay rows per placement: `_Location<N>_Spawn_Datakey`,
  `_Location<N>_Item_ID_Randomized`, `<spawn_dk>_Item_ID_Randomized`,
  `<item>_Location_Num_Randomized`; spells add `_Location<N>_Spell` +
  `<SPELL>_Location`/`_Town_Name` pairs; HINTS ARE WRITTEN INLINE AT
  PLACEMENT TIME (`_Rando_Hint...` family, & replaced by the item name,
  set_data_1a:142-213).

### 6. Location DB (init_location_data, 1,584 lines) — extractor-ready
174 `Rando_add_location(rm, slot, LocCatID, obscure, desc, item_type,
type_num[, safe])` calls; 519 `_Hint<NN>` rows; 128 `_ALLKEY_Rating`
rows. Conditions: 7 locations quest-gated (6x `QUEST_NUM == 2`, 1x
`INCLUDE_BOTTLE_LOCATION && QUEST_NUM == 2`); hint rows additionally
gated by `!TownLocations/!DungeonLocations/!DungeonBoss_WILL_RANDOMIZE`
(8/90/65 wrappers). Location NUMBERS are assigned sequentially AT
GENERATION (add_location:14) — the JSON keeps authored order + condition
tags and the generator numbers after filtering. The tail (:1509-1518)
writes the 5 `*_Location_Count` rows into the overlay; the final pass
(:1524-1580) resolves each location's `_Spawn_Datakey` = the Nth spawn of
that item type among the room's `_PRIO` rows (against g.dm_spawn — port =
generation-time code against spawns.json) and derives the vanilla
dl_ITEMS/dl_PBAGS/dl_KEYS pools from what it finds.

### 7. Enemy rando vocabulary + the swap site
Generator (Rando_randomize_enemies): `_Randomize_Enemy_Spawn_Method` (1=
per-spawn shuffle, 2=type<->type) + `_Difficulty` echo; method-1 rows
`_Randomize_Enemy_Spawn<dk>_Spawn_Datakey_Randomized`+`_OBJVER_Randomized`
(:94-95); method-2 symmetric `..._Type<objver>_OBJVER_Randomized` pairs
(:190-191). Readers: **g_Room_Start_1a:37-114** (and _1c:40-60 for
scene-rando rooms): item substitution FIRST (`<dk>_Item_ID_Randomized` is
a string -> spawn becomes that item's object, bottom-anchored resize);
else the enemy swap behind `EnemyRando_enabled && settings method`:
objver split = name(1..len-2) + str_hex(last 2), resolve via dm_go_prop
`_Object_Idx`, guards (NabooruQuest room excludes objs 62/63/72;
!cam_xl_range() excludes 125/128), bottom-anchored resize (obj 90 extra
-16 yt), permission re-set + respawn-3 override. Enemy init2 scripts +
GameObject_create_3a additionally substitute the EXTRAS/palette source
datakey via `_Randomize_Enemy_Spawn<dk>_Spawn_Datakey_Randomized`.
Difficulty pools = dm_RandoEnemy authored by Rando_init_enemy_data via
RandoData_enemy (R4 extraction).

### 8. Tile-file + scene consumers (the quest-2 seam carries rando)
g_Room_Start:257-265 — quest-2 existence check consults dm_rm OR dm_rando;
:344-345 — `_FILE_NAME = val(f.dm_rando[dk], val(dm_rm[dk]))` — **rando
overrides the static table**, same dk family `<scene>_FileName_Quest<NN>`
quest 2 shipped. SceneRando (`_SceneRando_Scene_Randomized<rm>`) resolves
_scene_used (:113-118, also go_spawn_priorities:5); `<rm>_Dungeon_Num/
_Area`, `<rm>_Overworld_Town_Name` reads nearby (:120-129, :432).

### 9. Port-side scope gates found (recorded, not silent)
- **`_Spell_Cost` apply is GATED on the MP-units question**: GM cost =
  `dg_spell_cost[bitNum(spell)][level_mag-1]` (get_spell_cost.gml:15), a
  9x9 grid authored in init_data_spells_1a (240-unit magic bar, costs
  drop with MAG level, + the `_Rando_Cost_Max` clamp map :104-114). The
  port runs a FLAT documented economy (main.gd:226-235 SPELL_COSTS, "the
  Phase-H units question — see UI_MENUS_PLAN"). Threading rando spell
  costs first requires adopting the GM grid — bundle with R4/R6 and the
  units decision, NOT here.
- **Enemy HP/damage/XP applies land in R4**: the port bakes GM dl_HP/
  dl_XP/damage values into enemy_stats/probe pins; the live-table
  indirection (dl_HP as a mutable list consulted at spawn) doesn't exist
  yet. R4 builds it (and honors the GM no-fallback quirk above).
- **R1 settings gates**: GM double-gates applies on the save file's
  `_Save_File_Settings`; the port has no per-file settings store until
  the R6 UI. R1 gates on ROW PRESENCE instead — behavior-equal for
  generator-produced overlays (the generator only writes rows for enabled
  randomizers). Restore condition: when R6 lands the settings store,
  switch the applies to settings gates (GM-exact).
- The port keys spawns by room+ordinal (`_dead_key`); GM-form spawn
  datakeys (`<scene>_<TRIG><NN>`) are COMPOSED per row at populate for
  the rando lookups (the ShadowBoss defeat key already proves the form).

## Recommended milestone slicing

**Milestone 1 "core item rando"** = R0+R1+R2+R3 + a minimal settings row
set + R7: a playable item/key/spell randomizer with the solver, no
structural rewiring. **Milestone 2** = R4 (+R6 full UI). **Milestone 3**
= R5, one structural randomizer at a time. This matches the GM authoring
seams and keeps every step suite-green.

## Open questions — ANSWERED by the R0 rulings (header of this doc, session 37)

Kept verbatim below for the record; the numbered rulings at the top of this
file are the authority (1 -> full 26; 2 -> port-local, SUPERSEDED 2026-12-24 by
"same world as the original"; 3 -> full parity;
4 -> resolved by history; 5 -> keep).

1. **Which sub-randomizers do you actually want?** All 26 toggles, or the
   core set (items/keys/spells/skills + enemy stats + costs)? Scenes/
   biomes/town-moves/dungeon-rooms are the expensive tail.
2. **GM seed compatibility**: recommend NO — matching GM's RNG call
   sequence across 10k lines is impractical; port-local determinism
   (shareable seeds between port players) is the useful property.
3. **UI scope**: GM's full 807-line FileSelect rando editor vs a compact
   settings page (recommend compact, GM-styled).
4. **Ordering**: after quest 2 (shares the `_FileName_Quest`/per-quest-seed
   plumbing) — recommended — or standalone?
5. Keep the `_Rando_Data.txt` spoiler sidecar? (Cheap, useful for
   debugging the solver — recommend yes.)
