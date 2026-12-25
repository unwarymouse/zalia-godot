# ZALiA → Godot: Project Architecture

**Status: documentation phase — no code changes accompany this document.**

Three parts: (I) the reverse-engineered GameMaker architecture, (II) the honest
state of the current Godot port, (III) the target clean-Godot architecture and
the migration strategy that preserves gameplay exactly. Part IV lists every
gap where information is missing and the exact files needed to close it.

Verification discipline: everything in Part I marked **[V]** was read from the
decompiled GML in `extracted/code/` and most of it is additionally locked by
behavioral probes in `godot/tests/`. Anything not read is in Part IV — nothing
here is guessed. Low-level collision/attack detail lives in
[GM_ARCHITECTURE.md](GM_ARCHITECTURE.md); this document is the system map.

---

## Part I — The GameMaker game (reverse-engineered)

> Deep engineering documentation: **[docs/gm/README.md](docs/gm/README.md)**
> (18-area index; boot/frame spine, globals, saves, player/AI, data formats).
> This Part stays the summary map.

2,066 decompiled scripts (`extracted/code/`), 727 sprites, 636 scene rooms.
The game is a data-driven engine wearing GameMaker: nearly all behavior flows
from tables built at boot, interpreted by a small number of framework scripts.

### I.1 Boot & data registries [V]

*Deep: [docs/gm/ENGINE_SPINE.md](docs/gm/ENGINE_SPINE.md) §1 (boot order), [docs/gm/GLOBALS_CONSTANTS.md](docs/gm/GLOBALS_CONSTANTS.md) (registry catalogs).*

- `g_Create` builds the **global registry object `g`**: dozens of `ds_map`/
  `ds_grid`/`ds_list` tables — `dm_spawn` (per-spawn datakeys), `dm_rm`
  (per-room props), `dm_go_prop` (per-object props), `dl_HP`/`dl_XP` (stat
  rows), `dg_solid` (live collision grid), `dl_TILE_DEPTHS`, the GOC/GOB
  pools, `counter1` (global frame counter), `timer_b` (the 21-frame slow
  timer), and the `mod_*` feature flags.
- `GameObjectData_Create` declares every object: `data_go_prop1(id, name,
  base_sprite)`, `data_go_scr(name, init1, init2, update, udp, draw, end)`
  (script bindings by index — resolved via `extracted/meta/scripts_index.json`),
  `data_go_prop2(name+ver, PI palette, HB body row, CS sensor row, …, RSP
  respawn class, DRP drop class, SWD/PRJ/THN react masks, …)`.
- `rm_data_init_*` (16 scripts, one per area) declare rooms: tiles, exits
  (`data_exit`), spawns (`data_spawn`), elevators (`data_Elev`), view flags,
  palettes, music, backdrop color.
- **`f` is the save file object** (quest flags `f.dm_quests`, items `f.items`
  bitfield, jars `f.dm_jars`, rando config `f.dm_rando`). `g` is runtime-only.
- Everything the port needs from these registries is already baked to JSON by
  the `scripts/extract_*.py` pipeline (18 files in `godot/data/`).

### I.2 Room system [V]

*Deep: [docs/gm/ROOMS_DATA.md](docs/gm/ROOMS_DATA.md) + [docs/gm/ENGINE_SPINE.md](docs/gm/ENGINE_SPINE.md) §1.4 (room-start chain).*

- `g_Room_Start` (+ `_1`, `_1a`, `_1c` sub-passes) runs on every room entry:
  resolves `rm_name`/`area_name` (the scene-name prefix = the **connected
  area**), rebuilds `dg_solid` from tiles, evaluates the spawn tables into the
  PRIO (room-entry) and PRXM (proximity-streamed) spawn grids, applies spawn
  permissions and respawn classes, resets permissions on area change / save
  load (`spawn_data_set_default`), starts music, sets the backdrop.
- Rooms are typed A/B/C (`room_is_type`): A = side-scroll scenes, C = the
  overworld. Transitions through C reset area kill-memory.
- **Exits** (`data_exit`): typed edges (0 walk-off, 16 door/UP, 32 elevator
  shaft, 64 pipe), num encodes the edge + slot; each exit names its
  destination exit. The overworld cells (`_AccessRm`) point at specific room
  exits per approach direction.
- **View**: 480×270, camera follows the PC clamped to room bounds;
  `_View_Data` flags bottom-page/horizontal locking for multi-page rooms.

### I.3 GameObject framework [V]

*Deep: [docs/gm/OBJECTS_SCRIPTS.md](docs/gm/OBJECTS_SCRIPTS.md) (313-object tree, ancestor protocol), [docs/gm/ENGINE_SPINE.md](docs/gm/ENGINE_SPINE.md) §2.4 (the pump).*

- One hierarchy: **GO** (base: position, sprite, palette, depth) → **GOB**
  ("big" objects: PC, enemies, NPCs — vitals, CS sensors, combat HBs,
  pushback, state machine) → **GOC** ("small": projectiles, 32-slot pool).
- Lifecycle per object = the six data-bound scripts: `init1` (family init),
  `init2` (per-object), `update` (AI/physics), `udp` ("update draw params" —
  pose/sprite selection), `draw` (custom layered draws), `end` (cleanup).
  `GameObject_create(x, y, obj, ver, dk_spawn, palidx)` instantiates, applies
  data props, runs init chain; the palidx arg is applied AFTER init2.
- **Coordinates**: instance (x, y) = the base sprite's origin (centre for
  nearly everything); `ww/hh` come from the sprite; `xl/yt/xc/yc/xr/yb`
  derived. All hitboxes and sensors are offsets from (xl, yt).
- **State**: `state_NORMAL(1)`, `state_EXPLODE(233)`, `state_DROP(64)`,
  `state_DEATH1(232)`; `GOB_update_2` is the shared tail (timers, palette
  flash, death pipeline, drop spawning, defeat recording).
- **go_mgr**: fixed-size update-index pools (32 GOB slots, 32 GOC slots) —
  the engine's object budget; spawn helpers check `available_update_idx_gob`.
- **Depth**: numeric GM depth; tiles at ±128..±272 (8 BG behind sprites, 8 FG
  in front), GOBs at −26/−16, clouds +280.

### I.4 Movement & physics [V]

- Speeds are **signed bytes in 4.4 fixed point** (value/16 px per frame),
  wrapped `& 255` everywhere; helpers `byte_negate`, `abs8b`, `sign_`
  (0 → −1), `dir8b`. Gravity = per-frame vspd increment; global clamp
  `vspd_MAX = 112`. A second literal-pixel mover (`updateY2`) exists for the
  Megmat family.
- **CS sensors**: 8 probe points per object from the `dg_CS_OFF` row (full
  table in GM_ARCHITECTURE §3); cs bits 1/2/4/8 = R/L/floor/ceiling blocked,
  16 = touching PC, 32 = sword-hit latch. One-ways qualified by sub-pixel row.
- **GML language traps** (matter when reading any decompiled script):
  truthiness is `> 0.5` (−1 is falsy — `if (facing)` is a facing test);
  `isVal(x, a, b, …)` = equality-with-any, not range; ds_list builders use
  `_a = (_a & 240) + 15` boundary snaps.

### I.5 Combat [V]

Full detail in GM_ARCHITECTURE §5–7. The shape:

- PC sword = **SwordHB** (15×4 blade, per-stance offsets, anchored at the PC
  CENTRE) + **SwordHB2** (15×7 forgiveness box, grounded-vs-grounded only) +
  the **SCS point scan** for world tiles (1–2 points, block-aligned 2×2
  breaks). An intentionally-preserved NES quirk (+2 xoff in a screen band)
  ships active.
- Enemy hit resolution (`GOB_body_collide_pc_sword`): react_sword masks
  (damage / clank / trigger-only bytes), one hit per overlap (cs&32 latch),
  upstab/downstab special rules, `damage_gob` → stun 48f + pushback decay.
- Enemy attacks: per-family SwordHB offsets (spears, blades, maces), ShieldHB
  clank zones checked before damage; the PC's stance shield blocks matching-
  height frontal attacks and projectiles.
- PC iframes tick in `timer_b` units: 4 units ≈ 84 frames.

### I.6 Spawning & persistence [V]

*Deep: [docs/gm/ROOMS_DATA.md](docs/gm/ROOMS_DATA.md) §2.1 (data_spawn grammar), [docs/gm/INTERACTIONS.md](docs/gm/INTERACTIONS.md) §C3.*

- `data_spawn` rows → PRIO (fixed: torches, items, NPCs, doors, emplacements)
  and PRXM (roaming enemies, streamed in within ~248px, despawned ~592px, GOB
  pool capped).
- **`_Spawn_Permission`** per spawn: consumed 0 at spawn, restored 1 only on
  despawning alive; death leaves it 0, so the enemy stays dead until one of
  the four moments below. Respawn classes: 0 once-ever (+ permanent
  `f.dm_quests` defeat counters, ancestor-24 minibosses/items), 1/4 free
  respawn, 2 stays dead (most enemies), 3 fresh per room entry (Octoroks,
  Geldarm, bosses pre-crystal). `spawn_data_set_default()` revives all
  (`g_Room_Start.gml:431-438`) when a run starts (file or CONTINUE), when the
  area name of the side-scroll room entered differs from the one in force (on
  the overworld, that of the land under Link, `Overworld_Step.gml:26-30`), when
  a town or palace is entered from the overworld, or the overworld from one.
  (SUPERSEDED 2026-12-24, bug sweep C007: "any overworld trip revives all". A
  trip over the overworld alone, or a death, brings nobody back.) Encounter
  rooms get theirs back at each entry with a matching encounter type, not after
  a death (`:597-615`). The overworld's own changes (boulders, River Devils,
  opened cells) are undone at the same four moments (`:439-518`).
- **Spawner objects** (Sp**): frame-cadenced emitters (view-edge streamers,
  sky-droppers, water leapers) with live-count caps; their children carry no
  spawn datakey → never tracked.

### I.7 The player [V, large]

*Deep: [docs/gm/PLAYER_AI.md](docs/gm/PLAYER_AI.md) §1 (verified PC_update_1 dispatch, FSM checklist).*

`PC_update_1` (movement/input/behaviors) + `_1b` (enemy interactions), `_1c`
(tile hazards: liquids, spikes, break/crumble, doors), `_2b` (sword vs
world), plus SwordHB/ShieldHB updaters. Behaviors: IDLE/WALK/CROUCH/JUMP,
STAB×4 stances, DAMAGE (control-locked pushback), plus fairy & cucco forms.
Spells (8: SHIELD JUMP LIFE FAIRY FIRE REFLECT SPELL THUNDER), items bitfield
(candle, hammer=break gate `items&2`, boots=water walk `items&8`, raft,
magical key 0x400000, master sword 32768…), XP/level system driven by
`dl_HP/dl_XP` and the attack/magic/life level tables.

### I.8 Enemies & bosses [V for the ported cast]

*Deep: [docs/gm/PLAYER_AI.md](docs/gm/PLAYER_AI.md) §2 (brains + roster tables).*

- ~60 enemy types, each a small `update`/`udp` pair over the shared GOB
  framework; several share brains (`Enemy_update_1` = the Goriya/Daira
  3-zone dance; `IronKnuckle_update` sentry/duel; `Boss_update_1..5` the boss
  chain — **bosses have no gravity**, stride-leg walking, arena gates,
  view lock, HP bar).
- Composite draws are common (Stalfos 3 layers, Grunt 4, Horsehead 4 with an
  independently-flipping head).
- Bosses: Horsehead, Helmethead, Rebonack (mounted IrKn), Carock, Gooma,
  Barba, Thunderbird, ShadowLonk, Ganon×3 phases.

### I.9 Overworld [V]

*Deep: [docs/gm/OVERWORLD.md](docs/gm/OVERWORLD.md) (stepping, the step
counter, the encounter clock, biome cooldown table, blob AI, OW items).*

Typed terrain grid (walk/solid/water-with-boots), cell-committed 16px
stepping, per-direction room entry via `_AccessRm`, biome encounter blobs
(weak/strong/fairy) resolving to literal room tables, raft crossings, swamp
slowdown. Encounter monsters float over all terrain (no solidity). The
encounter clock (`enc_spawn_timer`) ticks in **timer_b 21-frame slow units**,
so per-biome cooldowns (VOLCA 3 → FIELD 32 units) set the difficulty gradient.

### I.10 Presentation [V]

*Deep: [docs/gm/PRESENTATION_UI.md](docs/gm/PRESENTATION_UI.md) §1-2 (palette shader, depth, audio registry).*

- **Palettes**: NES-style 256-color LUT + per-scene 4-palette tables; every
  sprite/tile drawn through `pal_swap_set(palidx)` (port: shader materials).
  Dungeon variants of the mob palettes inside palaces.
- **Tiles**: 16 depth-slotted layers (BG/FG), 8px cells, hazard grids
  (liquid/spike/break/hidden) parallel to the art.
- **Audio**: theme-track indirection (`get_audio_theme_track("_Stab")`) over
  a registry (`Audio_Create`); per-scene music assignment.
- **HUD/menus**: LIFE/MAGIC cells, XP, keys, P-bag counter; PauseMenu (13
  scripts), FileSelect (12), OptionsMenu — **not yet reverse-engineered**
  (Part IV).

### I.11 Menus & game flow [V]

*Deep: [docs/gm/PRESENTATION_UI.md](docs/gm/PRESENTATION_UI.md) §3 (screens), [docs/gm/SAVE_INVENTORY.md](docs/gm/SAVE_INVENTORY.md) (save schema).*

- **PauseMenu** (world-freezing modal via `g.menu_state`): three tabs cycled
  with A/B — SPELL (vertical cursor over learned `f.spells` bits; selection
  IS the equipped spell: `g.spell_selected`/`g.spell_ready`), ITEM (quest
  items with per-quest layout, bottles, lives ×N, keys ×N or "A" with the
  Magical Key, kakusu count, container pieces), MAP (overworld paper map in
  8×8/16×16 modes with area names, or the dungeon map rendered from VISITED
  rooms with a PC marker + entrance arrows, cursor-scrollable when larger
  than the paper). Slide-open window animation; GM surface plumbing is noise.
- **FileSelect**: NULL→MAIN (3 save slots + rando setup + eliminate) →
  REGISTER (8-char name entry from a char table; **naming a file exactly
  "ZELDA" starts quest 2**) / ELIMINATE (wipe slot). Registering resets the
  default tables; loading calls `file_load(n)` and boots the run.
- **OptionsMenu**: a data-driven option registry (`dm_options` datakeys with
  per-option state texts/descriptions) with sub-pages MAIN / InputConfig
  (gamepad remap with an editing capture state) / AudioCustom (music-set
  picker + per-theme track preview) / Other / DevTools / RandoOptions.
- **Save file schema** (`f_init` SDNAME keys): saveCreated, save_name,
  questNum, quests (the big `dm_quests` map), items, spells, skills,
  level_atk/mag/lif, crystals, kakusu, linkDolls, cont_pieces_hp/mp,
  deathCount, exploredRooms, openedLocks, takenKeys, takenPBags, fastTravel,
  volume_music/sound — one JSON blob per slot + `_Save_File_Settings`
  (encoded rando config).
- **Audio registry** (`Audio_Create`, 4,270 lines): theme→track maps grouped
  into selectable AUDIO SETS (Default, Zelda1, Zelda2_FDS, RandomCustom…);
  per-track volume trims; music/sfx audio groups. The port's `_Default`
  mapping is one set of several.

### I.12 Cutscenes [V]

A generic Cutscene object family: each cutscene is a `scr_step` script over
shared state (`cutscene_part`/`cutscene_ctr`/`cutscene_timer`), driving
scripted world changes — CreateWaterfall (tile-change event that also revokes
a spawn permission), FloorTrap, MoaiOpenMouth 1/2 (Death Mountain doors),
DaruniaChimney/EnterFromChimney, SariaBridge, MagicalKeyHouse, ShadowBoss
intro (2 parts), GameEnd 1A/1B/2 (endings). Target: a CutsceneRunner state
in the SceneDirector FSM with per-cutscene timeline scripts.

### I.13 Challenge rooms, traps, platforms [V]

- **Kakusu005**: light every Torch in the room → the crumbled 163/171 tiles
  restore (path re-solidifies) + secret jingle; `f.kakusu_count` scoring.
- **Challenge_DefeatAllA**: watches a grid of enemy instances; all dead →
  `f.dm_challenges[id_Complete] = 1` → reward sequence.
  **Challenge_SpellSequenceA**: cast spells in a required order; same
  completion record. **Challenge_BlockConfiguration**: match a break-block
  pattern (scans `dg_RmTile_Break`).
- **SmasherTrap01**: floor trigger under the PC's feet sensors → DELAY →
  TELL (telegraph) → ATTACK (slam along an axis) → DONE.
- **TogglingPathDirectionB**: branching elevator-track junctions — routes a
  companion lift between track locations; `Input.heldV` picks the branch at
  junctions; exact-arrival via simulated position change.
- **PlatformA**: waypoint-path moving platform (byte speeds, pauses at
  nodes, reverses at ends/collisions); **PlatformCloud**: drifting platform;
  both carry the PC via a shared ride HB (`Platform_update_1a`). In the port
  every solid object registers in `GameObj.solid_insts` (`g.dl_solid_inst`)
  and is met by its own box; the solid grid holds tiles only.

### I.14 Explicitly out of scope (user decision 2026-07-04)

**Randomizer** (`Rando_*`, incl. the reachability solver and all FileSelect/
OptionsMenu rando pages) and **quest 2 / cucco mode / TownB second-quest
content**. Tracked in DEFERRED.md; the architecture leaves seams (quest_num
in the save schema, `f.dm_rando` lookups become a no-op provider).

---

## Part II — The current Godot port (honest state)

42 scripts, ~9,600 lines, Godot 4.7. Gameplay-verified through 108 tracked
tasks and a 5-probe headless suite; the user play-tests visually each batch.

### II.1 What is already good

- **The data pipeline**: 18 JSON extracts (`godot/data/`) regenerated by
  deterministic Python extractors — combat tables, spawns, exits, elevators,
  stats, palettes, view flags, OW world, dialogue, music. This is the
  foundation the clean architecture will formalize into Resources.
- **The probe suite** (`godot/tests/`): ~2300 deterministic behavioral asserts
  across seven probes (probe_services, probe_player, probe_enemy_ai,
  probe_palace, probe_overworld, probe_load_all, probe_ui; 2306 static /
  2346 executing check sites, measured 2026-07-25 session 40t) + headless
  scene soaks. **This is the gameplay-preservation contract for any
  rewrite.**
- Byte-exact GM arithmetic helpers already centralized on the base class
  (`step_x_44`, `step_y_44`, `abs8b`, cs-sensor walker).
- GM-faithful draw model (`draw_gm`: centre anchor + sprite origin + mirror)
  and palette-shader materials.

### II.2 The GameMaker-shaped debt (what the rewrite removes)

| Debt | Where | Target |
|---|---|---|
| God object: scene mgmt + travel + spawning + break tiles + input routing + HUD + debug in one file | `main.gd` (1,896 lines) | Split into services + scene composition |
| Global spaghetti via `class_name` statics (no autoloads at all) | `GameInput.held`, `SaveGame.*`, `GameObj.dungeon_scene/area_prefix`, `Player.hp` static | Typed autoload singletons + injected context; signals |
| Inheritance-only enemies: 8 kind-enum "archetype" classes with flag fields (`fencer`, `irkn_brain`, `thrower_brain`…) | `enemy_walker.gd` (565 lines, 4 kinds + 3 brains) etc. | Composition: brain/body/weapon components + per-enemy Resources |
| Manual tick fan-out: main iterates the `"enemies"` group calling `tick(player)` | `main._physics_process` | `_physics_process` per node driven by injected clock; signals for cross-cutting |
| Polling everywhere (boss-defeat detection = "group emptied since last frame") | main | `died` signals |
| Stringly-typed dispatch (`SPAWNER_MAP`, oname `match`es in 3 places) | main/spawner | SpawnTable Resources + factory |
| Untyped Variants at boundaries (JSON dicts flow raw into gameplay) | everywhere | Typed Resource loaders at boot |
| Magic z-numbers (45..50, 60+, 100) | scattered | One RenderLayers constant table |
| Per-class copy-paste physics/interaction tails | every enemy class | One MotionComponent + one CombatantComponent |

### II.3 Intentional GM semantics that MUST survive the rewrite

These look like debt but are the gameplay:

- 4.4 fixed-point signed-byte speeds with `& 255` wraparound (encapsulate,
  never float-ify).
- Frame-counter cadences (`counter & 127` etc.), the 21-frame `timer_b`
  iframe clock, seeded-random attack rolls.
- Centre-anchored hitbox tables, CS sensor points, react masks, spawn
  permissions & respawn classes, GM draw anchoring/mirroring, palette LUTs.
- Preserved NES quirks (SwordHB xoff exploit).

---

## Part III — Target Godot architecture

### III.1 Shape

```
res://
  core/            # engine-agnostic gameplay kernel (typed, no Node deps)
    fixed_math.gd            # 4.4 byte math (static, pure)
    gm_random.gd             # rand()&mask semantics, seedable
    frame_clock.gd           # counter1/timer_b equivalents
  resources/       # typed Resource definitions + .tres/.json importers
    enemy_def.gd  combat_row.gd  spawn_table.gd  area_def.gd
    exit_def.gd   palette_set.gd item_def.gd     dialogue_set.gd
  components/      # composable Node behaviors
    motion_44.gd             # 4.4 mover + gravity + terminal
    cs_sensors.gd            # dg_CS_OFF row walker → `blocked` signals
    hurtbox.gd hitbox.gd     # BodyHB / SwordHB / ShieldHB as Area-less rects
    health.gd                # hp/stun/pushback/iframes; `died`, `stunned` signals
    palette_swap.gd          # material mgmt incl. dungeon variant + flash
    gm_sprite.gd             # draw_gm (centre anchor, origin, mirror, layers)
    brain/…                  # FSM states (see III.4)
  actors/          # thin scene compositions: Player, Enemy, Boss, NPC, Projectile
  world/           # SceneBuilder, TileWorld (solid/break/hazard grids), Camera
  services/        # autoloads (the ONLY globals)
    Game (run state, area kill-memory, quest flags)
    Input (NES pad), Audio, Save, Data (Resource registry)
    Mods (first: files next to the program go over the built-in ones, core/mod_files.gd; a changed overworld
      map for Tiled is turned into the ow_* tables by scripts/ow_map_tables.gd)
    Events (cross-system signal bus — small, enumerated)
  ui/              # HUD, dialogue, menus
  hard mode        # core/hard_mode.gd is the switch and the way in; scripts/hard_extras, item_guard, hard_boss, shadow_phases hang on
                   # it, scripts/enemy_variant works without it too. In Normal none of them does anything (PORT_HANDOFF.md 4r)
  editor/          # ZALiA.exe --edit NAME: rooms, entities, doors, numbers (core/balance.gd) of an adventure in mods/NAME; not part of the game
  tests/           # the probe suite (kept green throughout)
```

### III.2 Composition model

An enemy is a scene, not a subclass:

```
Enemy (Node2D, ~50-line coordinator)
 ├─ Motion44          # byte physics; owns hspd/vspd/subpixels
 ├─ CSSensors         # emits floor_hit / wall_hit / ceiling_hit
 ├─ Health            # hp/stun/iframes; emits died(respawn_class)
 ├─ Hurtbox           # BodyHB row; queried by the sword resolver
 ├─ PaletteSwap
 ├─ GMSprite          # layered draw list driven by the brain's pose
 └─ Brain (FSM)       # ONE brain per enemy family, data-configured
```

All tuning comes from an `EnemyDef` Resource (today's enemies.json +
combat.json rows merged): sprites, palette, hp/xp indices, hitbox rows,
react masks, respawn class, brain id + brain params (speeds, cadences,
distances, projectile kind). Adding an enemy = new .tres + possibly a new
Brain state class — no new archetype subclass.

### III.3 Signals replacing polling (the enumerated event map)

| Signal | Emitter → Listener | Replaces |
|---|---|---|
| `health.died(respawn_class)` | any combatant → Room (kill-memory), Drops, Audio | group-emptied polling, die_start parent calls |
| `room.entered(area, room)` / `room.exited` | SceneDirector → Game (area reset), Music, Spawner | `_area_tick` call sites, populate side-effects |
| `player.landed / jumped / stabbed(stance)` | Player FSM → Audio, FX | scattered inline calls |
| `sword.clanked(at)` | HitResolver → Audio, Player recoil | duplicated clank blocks (fencer/Horsehead/tiles) |
| `boss.defeated(boss_id)` | Boss → Room, Save, CrystalHolder | `_had_boss` frame diffing |
| `tile.block_broken(cell)` | TileWorld → FX, Audio | inline poof/sound in main |
| `input.pressed(action)` | Input service → Player, UI | static `GameInput.held` reads in AI (enemies that read input — the Wosu side-pick, Goriya dance — get it via a PlayerContext, not the global) |

Determinism note: combat resolution stays a synchronous per-frame pass (a
`CombatResolver` service iterating registered hurtboxes), NOT physics-engine
areas — Godot Area2D ordering is frame-nondeterministic and would break
probe-exactness. Signals carry outcomes, they don't schedule gameplay.

### III.4 Finite state machines

- **Player**: today's `behavior` enum becomes a State-object FSM (Idle, Walk,
  Jump/Fall, Crouch, Stab(stance), Damaged, EntryWalk, Fairy, Riding) — each
  state a small class with enter/tick/exit; transition table mirrors
  PC_update_1 exactly.
- **Enemy brains**: one FSM per family — Walker(Patrol/Approach/Dance/
  Attack), Sentry(IrKn: Patrol/Chase/Dance/Draw/Stab), Thrower(Goriya),
  Turret(Octorok), Leaper(Bago/Tektite), Ambusher(roost/swoop), Caster
  (teleport cycle), Emplacement(Geldarm scrunch cycle) — states carry the
  byte-exact cadences from the GML.
- **Boss chain**: BossDirector FSM (Waiting → ViewLock → Intro(start_timer)
  → Duel → Dying(127f) → Defeated) shared by all bosses; per-boss brains as
  duel-state children (Horsehead stride-legs already documented).
- **Game flow**: SceneDirector FSM (Boot → Title/FileSelect → SideScroll ↔
  Overworld ↔ Encounter → GameOver), replacing main.gd's implicit mode flags.

### III.5 Resources (data layer)

The Python extractors stay (data provenance from data.win). They emit the
same JSONs; a boot-time `Data` service parses them ONCE into typed Resources:

- `EnemyDef` (per name+ver), `CombatRow` (body/shield/sword tables),
  `AreaDef` (rooms, prefix, palettes, music), `RoomDef` (tiles ref, exits[],
  spawns[], elevators[], view flags, backdrop), `SpawnEntry` (obj, ver, xy,
  trigger, respawn class), `ItemDef`, `DialogueSet`, `PaletteSet`,
  `OWWorld`. Baking to .tres is optional later; typed loaders first.

### III.6 Migration strategy (strangler fig, probes always green)

Order chosen so each step is independently shippable and probe-verified:

1. **Services**: introduce autoloads (Game/Pad/Audio/Save/Data/Events);
   statics become thin forwarders, then call sites migrate, then forwarders
   delete. Zero behavior change. **[DONE 2026-07-04 — with two constraints
   discovered empirically]** (a) under `godot -s` (the probe harness) project
   autoloads are neither instanced NOR compilable as bare identifiers —
   `Audio.play()` is a parse error there. Access therefore goes through the
   typed static locator `Svc` (services self-register in `_init`); probes
   call `ServiceBoot.install(get_root())`, the game boots them via
   `[autoload]`. The locator is the transitional seam — components receive
   injected context in step 5 and Svc shrinks to the boot layer. (b) nodes
   added during a SceneTree's `_init` are not yet in-tree, so registration
   must happen in `_init`, not `_enter_tree`. Step-1 facades: Pad→GameInput,
   Audio→GameAudio (the service node is the SFX host), Save→SaveGame,
   Game→Player/GameObj statics, Data→CombatData/SpriteMeta; Events declares
   the §III.3 signal set. main.gd's 18 Audio/Save call sites migrated;
   `tests/probe_services.gd` (12 checks) pins locator wiring + facade↔static
   equivalence.
2. **Core kernel** **[DONE 2026-07-04]**: `core/fixed_math.gd` (abs8b/
   byte_to_int/byte_dir/bit_dir/step_44, pure + typed) extracted; GameObj
   forwards. Known-vector unit checks in probe_services (hspd 16 = 1 px/f,
   8 = 0.5 via sub carry, 224 = −2, 193 = −63/16). frame_clock/gm_random
   deferred until they gain a consumer (SceneDirector / seeded replays).
3. **TileWorld** **[DONE 2026-07-04, first slice]**: `world/tile_world.gd`
   owns the solid/break/liquid/spike grids + ALL tile mutation (the sword
   SCS strike scan, run-parity block alignment, 2×2 smash incl. art erase +
   poof + `Events.block_broken`, stand-on crumble timers — moved verbatim
   from main). scene_loader attaches a TileWorld per scene; main holds
   `world` and delegates. Torch extracted from main's inner class to
   `scripts/torch.gd`. FOUNDATION PINNED in probe_services: Godot 4 packed
   arrays share by REFERENCE (no 3.x COW) — every actor's grid fields alias
   TileWorld's buffers, so smashes propagate; grids-as-refs is safe. Bonus
   bug fix: main's crumble dict leaked stale cell keys across scene swaps;
   TileWorld is per-scene. Typed RoomDef loading remains for a later slice.
4. **Combat tail dedup** **[DONE 2026-07-04, in-tick form]**:
   `GameObj.combat_tail(player, sword_ok)` — the sword-resolve + body-touch
   block every enemy tick ended with, deduplicated across ground/ambush/
   caster/float/bot/bago (6 sites; walker/jumper/emplace keep their variant
   tails: shield-clank order, Stalfos upstab whiff, Geldarm column).
   Deliberately NOT a post-tick resolver pass: probes (and GM) resolve
   combat inside each enemy's update, and reordering would break exactness.
5. **Components + EnemyDef**: Motion44/CSSensors/Health/Hurtbox extracted;
   enemy classes shrink to brains; one family at a time converts to the
   composed Enemy scene + EnemyDef (probe pins each family).
   - **5a [DONE 2026-07-04]** — `resources/enemy_def.gd`: typed, .tres-
     bakeable Resource (id/kind/body_size/hp/xp/palette/sprites/
     sword_immune/counter_init/bounce_speed). EnemyFloat pilot:
     `_def_for(name, ver)` assembles the version-resolved static config
     (was inline in `make`), `_apply_def(node, def)` is the reusable
     builder, and BOTH `make` and `make_generic` route through it.
     probe_services gains 8 construction-equivalence checks with GML-
     derived values (def resolution tested separately from application:
     Moa palette RED→PUR@v2, Mau xp 5→7@v2 + counter 255, BubbA immune +
     bounce 16, generic dict→def→node). Next families copy this template;
     the components will consume the same def.
   - **5b [DONE 2026-07-04]** — `EnemyDef.from_json(entry)`: the typed bridge
     from the flat enemies.json schema (hp/xp/pal/sprites/speed/h→body_size)
     into a def, defaulting missing keys. EnemyGround (Megmat/Lowder/Wosu/
     Wheep) converted: `make` = `from_json` + family-local `_apply_def`
     (body_size selects the 16/32 CS row; WosuA is 32-tall, so the tall path
     is exercised). Added `EnemyDef.walk_speed`. probe_services +4 checks vs
     the actual json values; the family's four behavioral probes remain the
     backstop. `from_json` is now the cheap adoption path for the other
     dict-driven families (ambush/emplace/caster/jumper).
   - **5c [DONE 2026-07-04]** — the remaining four dict-driven families
     (EnemyAmbush/Caster/Emplace/Jumper) adopted `from_json` + a family-local
     `_apply_def`, each keeping its extras (attack_dist, Ra vspd, Mago/Wizard
     counter, Magnot move_dirs, Zora 32-tall draw, the Stalfos 3-layer
     composite). Added `EnemyDef.projectile`. probe_services +6 checks (proj
     kinds, OFF_32 on 32-tall Guma/Stalfos, Stalfos composite loads); the
     four families' behavioral probes are the backstop. **The whole
     data-driven cast now constructs through EnemyDef** — only the hardcoded-
     match walker family and the tiny single-types (Bot/Bago) remain outside.
     Application stays family-local (sensors/extra fields differ); the shared
     applier will be the future components, not a god-builder.
   - **5d [DONE 2026-07-04]** — EnemyWalker (the last family): named-roster
     defs via `_def_for(obj, ver)` (GML init2-derived: Octorok v3 art/pal,
     Geru A/B sheets, Myu v2 RED, IrKn pal ladder, Grunt vitals); throwers +
     make_generic ride `from_json`. Brain flags (fencer/irkn_brain/thrower/
     hops) and composite layers (IrKn 4 arm overlays, Grunt legs+spear) stay
     per-kind in `make()`; the Octorok `_EastA_` override (BLU, hp 12/xp 20)
     applies post-def, matching Octorok_init2's own structure. probe_services
     +8 checks. **Every enemy family now constructs through EnemyDef.**

   - **6-FSM-3 [DONE 2026-07-05]** — DROWN sink (felt): liquid-172 contact now
     enters a real `PStateDrown` (state_DROWN=224, PC_update_1 :28-151) instead
     of instant-respawning. Link sinks 1px/frame in the DAMAGE pose until
     submerged past the surface cell (`drown_liquid_y+16`), then dies → respawn.
     Entry moved to `_check_hazards` (plays `_PC_Damage`, records the surface,
     `stun_timer=16`, `state=DROWN`). DROWN rung sits at the top of the ladder.
     probe_player pins drown→sink→respawn.
   - **6-FSM-4 [DONE 2026-07-05]** — HoldItem + Rescue (both felt), completing the
     ladder's reachable rungs. **HoldItem** (`PStateHoldItem`, PC_update_hold_item
     112f): a hold-class item pickup calls `player.begin_hold_item(tex)` →
     Link freezes (grounded: no h-move; airborne: keeps falling) with the item
     drawn overhead, no attack/jump, then resumes. Item classification is a port
     heuristic (hold all but the small drops _KEY/_PBAG/_JAR/_RFAIRY) since
     items.json lacks GM's per-item `_Hold_Item` flag. **Rescue** (`PStateRescue`,
     state_RESCUE=16): owning the FAIRY spell, drowning flies Link back via an
     ease-in-out arc (GM ease_in_out; MIN16/MAX48/DIST2 3) to the spawn cell
     (port simplification of GM's platform targeting), then NORMAL. probe_player
     +8 (rescue DROWN→RESCUE→home; hold-item freeze/lockout/countdown). Full
     suite green + town soak clean. **Deferred (not built — belong to later
     steps, not dead-scaffolded now): SPAWN** (entry placement lives in main.gd's
     travel logic → folds in at the SceneDirector step) and **full-lock**
     (pc_lock=0xFFFFFF is driven by boss ArenaGate/Barrier objects the port
     lacks → the Boss-chain step). Step 6's player-FSM work is complete; the two
     deferred rungs are documented in `_select_state`.
   - **Boss-chain plan (2026-07-05, research only — no code yet):**
     [notes/BOSS_CHAIN_PLAN.md](notes/BOSS_CHAIN_PLAN.md) — the full GM boss
     frame decoded (Boss_update_start/1-5/end, ArenaGate 221 ladder,
     Boss_init_2 arena solid-scan + gate-pair spawn, HP bar, 127f dying +
     room chain-kill + gate ceremony, per-boss start_timers 255/64/255/144).
     8 phases: director skeleton → ArenaGate → camera lock → HP bar →
     anchor audit (weak #1) → death exactness → Node2D bosses (weak #2) →
     draw sweep (weak #3). Key correction: the intro lock = the gate-close
     duration (DOOR_ROWS-dependent), not 6-BOSS-1's fixed 24f.
   - **6-SD-1 [DONE 2026-07-05]** — SceneDirector mode-FSM skeleton (behavior-
     neutral): main.gd's implicit `ow_player != null` / `player != null` flags
     dissolved into an explicit `Mode` enum {BOOT, SIDE_SCROLL, OVERWORLD}.
     `_physics_process` is now a `match mode` dispatcher to extracted
     `_tick_overworld()` / `_tick_side_scroll()` (bodies moved byte-identical;
     the mid-frame `ow_player == null` bail-guards preserved). `mode` set at the
     transition points (`_enter_ow_mode`→OVERWORLD; `_spawn_player`/
     `_respawn_player_at`→SIDE_SCROLL; encounter routes through the latter). BOOT
     idles like the old `player == null` early-return. The port has no Title/
     FileSelect/GameOver modes; Encounter is an OW→side transition; dialogue/
     raft/entry-walk are sub-states. Full suite green + side (TownA_007→_TownA_9)
     and OW (`--owcell`, pc=ow) soaks clean.
   - **6-SD-2 [DONE 2026-07-05]** — `_set_mode(m)` choke point: every mode change
     routes through it (no-ops on same-mode, so room-to-room side travel doesn't
     re-fire), giving one seam for future enter/exit hooks (music, Events
     `room.entered/exited` signals, a Player SPAWN trigger). Verified: boot logs
     `MODE BOOT -> SIDE_SCROLL` / `-> OVERWORLD`, suite + soaks green. **SPAWN
     rung decision: NOT built** — GM's PC_spawn (placement/facing/floor-snap) is
     already covered by the SceneDirector's entry (`_respawn_player_at`/
     `place_at`, which own the scene data) + the EntryWalk rung; a SPAWN player-
     state would only relocate main's placement laterally (documented in
     `player.gd _select_state`). **Deferred: full class extraction** to
     `world/scene_director.gd` — high churn (main.gd's spawns/exits/OW-data/
     camera are deeply entangled), low reward until main.gd is further
     decomposed; the explicit in-main dispatcher already delivers the
     dissolve-implicit-flags goal. Optional later: wire the Events room signals
     through `_set_mode`.
   - **6-BOSS-1 [DONE 2026-07-05]** — Boss-chain slice: the arena-seal +
     intro-lock + the Player **full-lock rung** (the rung deferred from the
     Player FSM). GM Boss_update_start locks the view, seals the arena
     (ArenaGate), sets `pc_lock=0xFFFFFF`, and holds a per-boss `start_timer`.
     Port slice (main/SceneDirector level, zero per-boss edits): (1) Player
     `pc_lock` + `PStateLocked` mode (GM PC_update_1 :224 — no input/gravity,
     just 1d + tail), ladder rung above hold-item; (2) main `_tick_side_scroll`
     boss-room lifecycle — a live boss seals ALL exits (`_check_exits` early
     return + clamp) so you can't flee, and once the entry-walk finishes a brief
     `BOSS_INTRO_FRAMES=24` full-lock fires (the "trapped — fight" beat), lifted
     when the boss dies. probe_player +4 (full-lock freeze/lockout/release),
     suite green, PalcA_012 (Horsehead) soak clean. **Deferred (tracked — the
     bulk of the Boss-chain step): a real BossDirector FSM owning DYING/DEFEATED,
     per-boss GM start_timers + intro animations, camera-lock-to-arena, the
     boss-anchor audit (weak pt #1), Node2D bosses Barba/Thunderbird/Ganon into
     the GameObj framework (weak pt #2), and the boss draw-model sweep (weak
     pt #3).** This slice resolves the full-lock rung and gives every GameObj
     boss the seal/lock beat; the deep boss work remains its own campaign.
   - **6a [DONE 2026-07-04]** — first real component: `core/motion_44.gd`
     (Motion44, RefCounted) owns hspd/vspd + the sub-pixel accumulators +
     vspd_grav, stepping through FixedMath (`step_x`/`step_y`/`step_y_whole`).
     GameObj owns one and FORWARDS `hspd`/`vspd`/`*_sub`/`vspd_grav` as
     properties, so every call site (player, enemies, projectiles, probes)
     keeps its byte math source-identical; step_x_44/step_y_44/update_y2
     delegate and position stays owner-side (the component is velocity only).
     probe_services +6 checks (forwarding, 4.4 steps, updateY2 gravity carry
     + terminal clamp). The facade-forward pattern is proven for
     Health/CSSensors next.
   - **6b [DONE 2026-07-04]** — second component: `core/cs_sensors.gd`
     (CSSensors, RefCounted) owns the dg_CS_OFF point offsets
     (cs_top/btm/rgt/lft), oneway_uses_vsub and the `cs` bitmask, and runs the
     GO_update_cs_1 scan (`scan`/`btm_colliding`/`_qual_oneway`/`_probe`).
     GameObj forwards all six fields as properties (every family's
     `x.cs_top = offs.top` and every `cs & 4` read unchanged) and delegates
     `update_cs_base`/`cs_btm_colliding` to it. The scan reads the host's
     position/grid via a duck-typed `host` (reads .xl/.yt/.vspd, calls
     .collide_solid_grid) so core/ keeps NO scripts/ dependency;
     `collide_solid_grid` (world query, called by the PC too) and
     `solid_clip_correction` (position fix) stay on GameObj. probe_services
     +5 checks (offset forwarding, ground/wall bits, one-way rising skip).
     GameObj's motion + sensor state now both live in components; Health
     (vitals timers + strobe, leaving combat resolution) is the last one
     before the FSM.
   - **6c [DONE 2026-07-04]** — third component: `core/health.gd` (Health,
     RefCounted) owns max_hp/cur_hp/xp_award + the damage-feedback timers
     (hurt_cd/hit_flash/stun_timer) + `set_vitals` + `tick(host)` (the
     white-pop-over-stun-strobe modulate). GameObj forwards all six as
     properties (every combat-resolution site — damage_from_sword/set_pushback/
     die_start/boss death — reads `cur_hp`/`stun_timer`/`hit_flash`
     unchanged) and delegates vitals_tick/set_vitals. **Damage RESOLUTION
     stays in GameObj** (hurt/damage_from_sword/die_start/react masks) — that
     is the future CombatResolver's concern; Health is just the numbers +
     timers + flash. `stun_timer` moved from the combat block into Health
     (forwarded). probe_services +7 checks (set_vitals, stun forward, flash
     pop, stun strobe tint, return-to-white, hurt subtract + cooldown gate).
     **GameObj's motion, collision-sensing, and vitals state now all live in
     composed components** — the class is brains + combat-resolution + draw,
     ready for the Player FSM.
6. **Player FSM**, then **Boss chain**, then **SceneDirector** (main.gd
   dissolves last). *(User did SceneDirector's mode-FSM core before the Boss
   chain — see the 6-SD-* notes below §III.6's step 6.)*
   - **6-FSM-1 [DONE 2026-07-05]** — the FSM skeleton (behavior-neutral):
     `player.gd`'s monolithic `tick()` split into a per-frame **mode dispatch**
     (`_select_state` = the PC_update_1 ladder, PLAYER_AI §1.2/§1.4) plus one
     mode-object per rung (inner classes `PStateNormal/PStateStun/PStateFairy`
     extending `PlayerState`). A "mode" is the GM `state` axis + the early-exit
     timer gates; the `behavior` pose enum stays a Player field driven by the
     PC_update_* sub-scripts, which stay on Player (each mode only composes the
     chain — checklist item 2). Added the `PC_state` enum (the GM world-mode
     axis, pinned to NORMAL) + `_face_from_held` helper. The three live rungs
     (fairy → stun → normal) are byte-identical to the old inline branches;
     the higher rungs (SPAWN/DROWN/RESCUE/full-lock/hold-item/entry-walk) are
     documented in `_select_state` at their exact ladder positions as future
     slices (guards can't fire yet, so behavior is unchanged). probe_player
     71/0 + full suite green + town/palace in-scene soaks clean. Next slices
     fill the real rungs (each a *felt* change, user-playtested): DROWN sink
     sequence (today an instant respawn), entry-walk moved from main.gd into an
     FSM rung, then HOLD_ITEM / RESCUE.
   - **6-FSM-2 [DONE 2026-07-05]** — EntryWalk rung (behavior-neutral relocation):
     the scene-entry auto-walk-in (GM `EnterRoom_control_timer`, PC_update_1
     :484-500) moved out of main.gd's forced-global-input hack into a real
     `PStateEntryWalk` mode (rung below stun, above normal — "stun beats entry-
     walk"). The mode owns the input forcing (inward dir from the exit-derived
     `entry_dir`, attack/jump locked) then runs the NORMAL chain, so the tuned
     28-frame side-walk is byte-identical to before. main.gd now only *initiates*
     entry-walk (`_start_entry_walk` on travel) and skips NPC-talk/autostab while
     `entry_walk > 0` (so the entry press can't greet an NPC or swing). GM uses a
     flat `hspd=±16` toward room centre over 9f; the port keeps its ramped 28f by
     choice — a GM-exact cadence is an optional later felt-slice. probe_player
     75/0 (+4 EntryWalk asserts) + full suite green + town walk-through soak
     (TownA_007→_TownA_9, EntryWalk firing each room entry) clean.
     **SUPERSEDED 2026-12-22 (Wave 5 W5-PLAYER):** the walk is GM's now, `PC_spawn.gml`
     and `PC_update_1.gml:484-500`: speed 16, timer 9, away from `Player.entry_side`;
     `Player.enter_room` starts it, and `main._update_change_room` runs GM's blank
     frames between rooms.
7. **UI/menus** built fresh against Part IV research (see the
   `.claude/skills/z2-ui-menus-campaign` runbook). **Campaign plan =
   [notes/UI_MENUS_PLAN.md](notes/UI_MENUS_PLAN.md) (2026-07-05)** — phases
   A (MenuDirector/pause shell/probe_ui) → B (SPELL tab) → C (ITEM) →
   D (MAP) → E (chrome polish) → F (LevelUp) → G (Options) → H (FileSelect
   5a) → I (GATED: Title/boot/5b/GameOver = the SceneDirector lanes).
   Decisions locked: Enter = pause key; HP-units option (ii) until Phase H;
   MenuDirector modal shape §2(a).
   - **7-HUD-1 [DONE 2026-07-05, needs a screenshot pass]** — HUD Phase-2
     slice 1: extracted the GM HUD sprites (spr_1x1_WHT 525, life/magic
     containers 643/644, meter heads 645/646, level/lives/keys icons
     669-673) into `godot/assets/ui/` and rebuilt `hud.gd` to GM HUD_Draw
     geometry — MP meter (left) | HP meter | ATK/MAG/LIF level icons+digits |
     XP | lives | keys — each meter drawing fill (525 stretched + modulated) →
     8px container cells → head cap, GM order. **HP-unit decision: option (ii)**
     — GM meter *geometry* on PORT units (1 container = 16 hp = one 8px cell;
     GM uses 32), non-felt, defers unit adoption. Builds clean (0 import
     errors, suite green, town soak 0-err). **Open (need a user screenshot — no
     display here): exact PI_GUI1 palette colors (heads render raw-blue, fills
     are RGB stand-ins for C_RED3/C_WHT1), on-screen placement vs the viewport,
     and the sprite-font (spr_Font1 glyph sheet) renderer that replaces the
     fallback-font numbers (XP/levels/lives/keys).** Next HUD slices: font
     renderer + palette + pixel-measured placement; then the pause-menu
     subscreen (Enter to open, per the user's menu-key choice).

Every step: full probe suite + scene soaks + user visual pass, same as the
fidelity batches. DEFERRED.md items get scheduled into the step that owns
their system.

---

## Part IV — Remaining information gaps

Most of the original list was read and folded into Part I (§I.11–I.14) on
2026-07-04. Still open, none blocking migration steps 1–5:

| Gap | Files / work | Blocks |
|---|---|---|
| ~~Tyell as an ENEMY~~ **CLOSED (shipped task #53, PORT_GAP_AUDIT Phase E — Tyell + TyellManager live in the port; re-confirmed by the 2026-07-19 #217 coverage matrix)** | — | — |
| ~~HUD p_Draw chain unread~~ **DOC-CLOSED 2026-07-05** → [docs/gm/PRESENTATION_UI.md](docs/gm/PRESENTATION_UI.md) §3.1 (meter/icon draw structure); pixel-exact implementation remains UI step (7) work | — | — |
| ~~go_mgr pool internals~~ **CLOSED 2026-07-04** → [docs/gm/ENGINE_SPINE.md](docs/gm/ENGINE_SPINE.md) §2.4 (slot pump, 4-frame cleanup, pool sizes 32/32/6) | — | — |
| ~~`init_new_save_file` full defaults~~ **CLOSED 2026-07-04** → [docs/gm/SAVE_INVENTORY.md](docs/gm/SAVE_INVENTORY.md) §1 (28-key schema, defaults, container encoding, I/O flow) | — | — |
| ~~Boss arena gates (obj 221)~~ **CLOSED (shipped with the boss campaigns — arena seal + gate live in the port; #217 audit doc-drift pass 2026-07-19)** | — | — |
| ~~Title/boot rooms~~ **CLOSED 2026-07-04** → [docs/gm/ENGINE_SPINE.md](docs/gm/ENGINE_SPINE.md) §1.1–1.3 (obj_start chain, room indices, title→file-select→NextLife flow) | — | — |
| **Extraction tooling passes** | `dg_ShieldHB` full-table bake; `dg_CS_OFF` bake (currently hardcoded per class). ~~TownB rooms~~ shipped task #183 (#217 audit doc-drift pass) | components step (5) |

---

*Companion docs: [GM_ARCHITECTURE.md](GM_ARCHITECTURE.md) (collision/attack
mechanics), [DEFERRED.md](DEFERRED.md) (fidelity backlog). Probe suite:
`godot/tests/` — the behavioral contract for every step of Part III.*
