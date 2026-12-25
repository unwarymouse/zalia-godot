# Overworld & Encounters

Deep-dive on the overworld traversal + random-encounter engine — the
Area-1 (gameplay-systems) material behind [ARCHITECTURE.md](../../ARCHITECTURE.md)
§I.9, in the same "called-out deep-dive" slot as PLAYER_AI §1. All `[V]` from
the cited `extracted/code/` scripts read during this effort; the biome table
(§4) is transcribed from a single cited code block and re-decoded here.

The overworld is the single physical GM room `rmC_Overworld_A` (`room_type ==
"C"`), driven by the `Overworld` object. Its per-frame Step event
(`gml_Object_Overworld_Step_1.gml` → `gml_Script_Overworld_Step.gml`) runs the
whole map: input → stepping → `Overworld_enc_spawn_update()` →
`Overworld_enc_inst_update()` → `Overworld_udp()` (the draw-state builder).

---

## §1 The map model

- **Grid.** The world is a 256×256 cell grid (`OW_CLMS = OW_ROWS = 256`,
  `Overworld_Create:45-46`), each cell `T_SIZE = 16` px (`:26`),
  `SHIFT = 4` so `<< SHIFT` = ×16 (`:27`). Parallel `ds_grid`s hold the data:
  `dg_tsrc` (tile+tileset), `dg_solid` (collision), `dg_area` (which named
  area + room-number a cell belongs to).
- **PC position is a packed cell, not pixels.** `pcrc = (row << 8) | clm`
  (`Overworld_Step:299-303`) — the "**owrc**" (overworld row/column) encoding
  used everywhere. `pcrc_map` mirrors it for the pause-menu map. Pixel
  position for drawing is derived: `pc_ow_x = clm<<4 + 8` (`:626-629`).
- **Solid types** (`dg_solid`, `Overworld_Step:39-42`): `1`/`2` block movement;
  `17`/`18` are water — passable only with **Boots** (`f.items & 8`).

---

## §2 Stepping — cell-committed 16 px movement

Movement is **one-tile-at-a-time and commits once started** — you cannot turn
mid-tile. The gate for accepting new input is
`_C1 = !dest_dist && !exit_owrc && !flute_timer` (`Overworld_Step:1`): free
only when not already crossing a tile, not exiting to a room, not playing the
flute.

- **Starting a step** (`:31-66`): with a direction held and the target cell
  walkable, set `dest_dist = T_SIZE` (16), `mot = MOT_WALK`, and pick the
  speed.
- **Speed & the swamp slowdown** (`:47-63`, enums `Overworld_Create:89-100`):
  `move_SYS = 1`, so the move cadence is **`_IS_MOVE_FRAME = dest_dist &&
  !(g.counter1 & (move_spd - 1))`** (`:284`). Normal terrain uses
  `MOVE_SPD_1 = 1` → moves every frame → **16 frames per tile**. Swamp tiles
  (`tsrc & 255 ∈ {56,57,58,59}`) use `MOVE_SPD_2 = 2` → `!(counter1 & 1)` →
  every other frame → **32 frames per tile = half speed**. (`move_SPEED1/2 =
  1 / 0.5` are the `move_SYS == 2` distance-mode equivalents, unused here.)
- **Per move-frame** (`:292-310`): `dest_dist--`, and when `dest_dist` clears
  a tile boundary (`!(dest_dist & (T_SIZE-1))`) the `pcrc` cell advances. When
  `dest_dist` reaches 0 the step ends and the destination cell's specials
  fire (room entry, raft embark).
- **Room entry** (`:348-358`): landing on a cell with an `_RmName` that is
  `_Open`, with an `_Exit` for the facing direction, sets `exit_owrc = pcrc`
  → the engine transitions into that side-scroll scene.
- **Two entrances for the item shuffle only** (`_Info` with `_Rando`; `_Rando_Exit01_OWRC` $6965, `_Rando_Exit02_OWRC`
  $6057): without `_Randomize_Item_Locations`, each start of a side-scroll room or of the overworld sets their `_Open` to 0,
  and $6965 becomes a mountain ($0410, solid). $6057 is under the boulder of the Rauru pass and keeps it
  (`g_Room_Start.gml:558-583`). [P: `tests/sweep/pass2/shuffle_caves.gd`]
- **Raft** (`f.items & 4`, `:325-347`): landing on a `_Raft` cell auto-embarks
  — `mot = MOT_RAFT`, `dest_dist` set to the whole cross-water distance, glide
  with input locked until the far `_OWRC`.

### `pc_step_counter` — the step tally

**`pc_step_counter` increments once per move-frame while walking, wrapping at
256:** `if (mot == MOT_WALK) pc_step_counter = (pc_step_counter + 1) & 255`
(`Overworld_Step:315-318`). It is set to `1` on every overworld room entry
(`Overworld_Room_Start:14`). It is **not** the encounter clock by itself — its
job is to gate the encounter cooldown (§3): a spawn's cooldown only re-arms
while the player has been stepping, and the entry-grace + safe-zone checks key
off it.

---

## §3 The encounter clock — how random battles are timed

This is the heart of the "authentic Zelda II" feel. Two variables cooperate:
**`enc_spawn_timer`** (the cooldown) and **`pc_step_counter`** (the step gate).

### The cooldown ticks in 21-frame slow units, NOT per frame

`enc_spawn_timer` decrements inside the `if (timer_b < 0)` block of
`update_game_timers` (`gml_Script_update_game_timers.gml:13-16`). **`timer_b`
runs in 21-frame slow units** (`timer_b_DURATION1 = 20`, counts 20→−1 =
canon #4). So one unit of `enc_spawn_timer` ≈ **21 frames ≈ 0.35 s** at 60 fps.
This is the single most important fact about encounter pacing: the biome
cooldowns below are in slow units, so a cooldown of 3 means ~1 s and 32 means
~11 s between spawn opportunities.

### The spawn gate (`Overworld_enc_spawn_update`)

Called every overworld frame (`Overworld_Step:311`). In order:

1. **Bail on flute / raft** (`:1-12`): no spawns while the flute plays or while
   rafting (`mot && mot != MOT_WALK`). `BAIT_timer` ticks down here.
2. **Cooldown + step gate** (`:15-28`): **while `enc_spawn_timer > 0`, if
   `pc_step_counter != 0`, exit** — no spawn. When `pc_step_counter == 0`
   (just wrapped, or the entry frame) a further check exits inside the
   **North-Palace safe cell `_WestA_01`** so the starting tile never spawns.
3. **Resolve the biome** of the cell being entered (`:29-54`): `dg_tsrc` →
   `Biome_dm["_TSRC<hex>_Biome"]`. If the biome is undefined or its
   `_Can_Spawn_EncounterInstance` flag is 0 (e.g. roads), exit.
4. **Re-arm the cooldown** (`:55-58`): `if (pc_step_counter) enc_spawn_timer =
   <biome>_Spawn_Cooldown`. Because `pc_step_counter` is ~always non-zero
   while moving, the cooldown re-arms after each spawn — so the **effective
   spawn interval ≈ biome_cooldown × 21 frames**.
5. **Roll the composition and spawn a wave** (§5).

**Standing still still spawns:** `enc_spawn_timer` is timer_b-driven, not
movement-driven, so it keeps counting down when the player is idle (only raft
and flute suppress it). This matches Zelda II — you get jumped even standing
on the map.

### Entry grace + post-battle grace

- On overworld room entry `enc_spawn_timer = 8 (+ enc_spawn_timer_add)`
  (`Overworld_Room_Start:34-36`) — ~8 slow units (~2.8 s) before the first
  possible spawn.
- **Returning from a battle adds 2 units**: `g_Room_Start:623-629` sets
  `enc_spawn_timer_add = 2` when `encounter_type && !in_safe_encounter`, so
  you get a short breather after every fight before blobs resume.

---

## §4 Biome table [V]

Registered in `Overworld_Create:274-289` via `Overworld_init_data_biome(name,
tsrc_string, …)` (TSRC→biome map) + `Overworld_init_data_encounter1(biome,
has_scene, can_spawn, cooldown, duration, chances)`. `_TS1` is the overworld
tileset index; the low byte is the tile id listed below. Cooldown/duration are
in **timer_b slow units** (~21 frames); "chances" are the wave-composition
thresholds decoded from the packed hex string (§5).

| Biome | Tile ids | Cooldown | Inst. duration | Chance thresholds | ≈ spawn interval |
|---|---|---|---|---|---|
| `_FIELD` | 32,33,34,35 | 32 | 10 | 208,176,96,0 | ~11 s |
| `_DESER` | 36,37,38,213 | 24 | 10 | 240,208,96,0 | ~8 s |
| `_BEACH` | 64,65,66,67 | 24 | 10 | 240,208,96,0 | ~8 s |
| `_FORES` | 48,49,50,51 | 24 | 24 | 224,192,96,0 | ~8 s |
| `_SWAMP` | 56,57,58,59 | 32 | 24 | 240,187,80,0 | ~11 s |
| `_CEMET` | 44,45,46,47 | 9 | 48 | 248,215,87,0 | ~3 s |
| `_VOLCA` | 40 | 3 | 48 | 255,215,87,0 | ~1 s |
| `_PATH_` | 240,212 | — (no spawn) | — | — | never |

**The cooldown gradient IS the difficulty curve:** open fields/swamp are calm
(~11 s), desert/beach/forest moderate (~8 s), and the **graveyard (`_CEMET`,
~3 s) and lava (`_VOLCA`, ~1 s) swarm you** — with longer instance durations
(48 units) so those blobs also linger and chase harder. Roads (`_PATH_`) are
always safe.

---

## §5 Encounter composition — weak / strong / fairy waves

An encounter "blob" carries a type: **`ENC_WEAK = 1`, `ENC_STRG = 2`,
`ENC_FARY = 4`** (`g_Create:1236-1241`). A spawn event places a *wave* of up to
four blobs, whose type mix is chosen from a fixed composition grid.

- **Roll the row** (`Overworld_enc_spawn_update:59-71`): pull a byte from the
  NES RNG list `g.dl_RandomOG` and find the first biome chance-threshold it
  clears — `for _i: _obj_id_idx1 = _i; if (RandomOG[..] >= chance[_i+1])
  break`. With descending thresholds (e.g. `240,208,96,0`), higher rolls pick
  the earlier, weaker rows; lower rolls pick later, fairy-heavier rows.
- **The composition grid** `dg_enc_obj_id_spawn_data_2`
  (`Overworld_Create:293-317`) — 4 rows × 4 slots of ENC tokens:

  | Row | Slots (0..3) |
  |---|---|
  | 0 | WEAK, STRG, WEAK, WEAK |
  | 1 | WEAK, WEAK, WEAK, STRG |
  | 2 | STRG, WEAK, STRG, WEAK |
  | 3 | WEAK, FARY, WEAK, FARY |

  The selected row's tokens fill the free slots of `dg_enc_inst` (the live
  blob grid, `Overworld_Create:180`), each placed `_DIST = 2` tiles off the
  player in a spread pattern (`:77-166`), with the blob's life set to the
  biome's **instance duration** (`ENC_INST_TMR_IDX` timer, also ticked in the
  slow-unit block of `update_game_timers:22-27`).

**Fairy blobs** (`ENC_FARY`, row 3) are the good encounter — catching one is a
restore, not a fight (the port heals +32 HP; §7).

---

## §6 Blob behaviour & the battle trigger (`Overworld_enc_inst_update`)

Each live blob moves every frame; **direction is re-chosen every 16 frames**
(`_is_new_dir_frame = !(g.counter1 & 15)`, `:19`).

- **Wander, then hunt** (`:91-127`, movement version 2 overrides 1 at `:5-6`):
  while `g.counter1 < 64` the blob just picks a random axis/direction from
  `dl_RandomOG`. **Once `g.counter1 >= 64` it begins homing** — it steps toward
  the player along the greater-distance axis, except when it is still far on
  *both* axes (each `> 2` tiles, no bait), where it keeps wandering (`:101-104`).
  So a fresh blob drifts lazily and you can outrun it, but one that closes to
  within ~2 tiles locks on. **Fairy blobs never home** (`ENC_FARY` is excluded
  from the chase, `:46/:93`) — they only wander, which is why they're easy to
  miss.
- **The trigger hitbox** (`:132-157`): when a blob's point falls inside a
  **`ENC_TRIG_HB_W × ENC_TRIG_HB_H = 10 × 16`** box centred on the player
  (`Overworld_Create:177-178`), the encounter fires. It resolves the target
  scene from the biome + area name + a sub-zone table
  (`_Rm<biome><area><zone>`, `:171-207`), sets `g.encounter_type` to the
  blob's ENC token, `exit_owrc = pcrc`, and `enc_reen` to the re-entry room —
  transitioning into the matching side-scroll battle. A cell tagged
  `_Special_Encounter` overrides with a fixed scene (`:150-156`).
- **Expiry**: a blob whose instance timer hits 0 is cleared
  (`:25-33`); the port mirrors this with a per-blob life countdown.

---

## §7 Overworld items (traversal + bait)

Item bits in `f.items` gate overworld abilities:

- **Boots `& 8`** — walk on water tiles (`Overworld_Step:42`); also drives the
  `WaterSparkle` shimmer overlay on nearby water (`:305-307,524-624`).
- **Raft `& 4`** — auto-glide across `_Raft` cells (§2).
- **Flute `& 16`** (`:202-249`, `FLUTE_DURATION1 = 144`) — plays the flute;
  dries the **River Devil** blocking a bridge and reveals the hidden **Three-
  Eye-Rock palace** (`:361-418`). The multi-destination **warp** state machine
  (`FLUTE → SPIN_UP → VANISH → OWRC_CHANGE → APPEAR → SPIN_DOWN`,
  `:424-511`) is randomizer-only (`g.Rando_FLUTE_WARPING`, OUT of scope).
- **Hammer `& 64`** (`:70-200`) — smashes overworld boulders and forest
  blockers, including the **Boulder-Circle** ordered puzzle (`:156-198`).
- **Bait `& 2048`** (`Overworld_enc_spawn_update:105-125`) — drops a lure tile;
  weak/strong blobs are pulled toward `BAIT_owrc` instead of the player
  (`enc_inst_update:14-18,54-64`), buying safe passage. `BAIT_DURATION1 = 256`.

---

## §8 Port mapping & known divergences

The port implements the overworld encounter loop in `main.gd`
(`_tick_overworld` → `_tick_ow_monsters` / `_spawn_ow_blob` / `_enter_encounter`;
avatar `ow_player.gd`, blobs `ow_monster.gd`), fed by
`godot/data/ow_encounters.json` (`biome_tiles` + per-biome `params`
{cooldown, chances} + `rooms`, produced from the GM tables above) and
`ow_world.json` / `ow_map.json`. All tables that come from the author's Tiled map can
also be made from a changed one while the game starts: `scripts/ow_map_tables.gd`, a
translation of `Overworld_init_data_1.gml`. Cell-committed 16 px stepping, the biome
cooldown/chance tables, terrain-matched battle scenes, exact-cell return, and
the fairy-restore are all present and match the GM data.

> **[SUPERSEDED 2026-07-08]** Findings 1, 2, and the grace-timing gap below
> described the pre-"faithful blob system" port (this doc was authored
> 2026-07-06, before that rewrite). The live `_tick_ow_monsters` /
> `_ow_spawn_pass` now match GM:
> - **Cooldown is in 21-frame slow units** (`_ow_timer_b` counts 20→−1 =
>   21 frames, then decrements `_ow_spawn_timer`; `main.gd:1016-1020`), and
>   re-arms with the **raw** biome cooldown (`_ow_spawn_timer =
>   params.cooldown`; `:1070`) — the `params.cooldown` values ARE the GM
>   units (VOLCA 3 / CEMET 9 / DESER·BEACH·FORES 24 / FIELD·SWAMP 32). The
>   `×6` frame model is gone; pacing is GM-exact (finding 1 resolved).
> - **Multi-blob wave**: `_ow_spawn_pass` walks 6 slots placing up to 4 typed
>   blobs from `_ENC_TABLE[idx1][idx2]` with the `RandomOG[2]&3` skip
>   (`:1080-1101`), not a single blob (finding 2 resolved).
> - **Post-battle grace** is now the GM `enc_spawn_timer_add` mechanism
>   (`_ow_timer_add`; `main.gd:876,937`), not the `_ow_safe = 90` approximation.
>
> Only finding 3 (Bait item `& 2048`) remains open.

**Remaining open finding** (not yet gated — a fidelity decision):

3. **No Bait item** (`& 2048`) — the lure mechanic (§7) is unimplemented.

---

## Provenance

Authored 2026-07-06 against `Q:\claude_code\z2-gm-port`. Sources read this
effort: `gml_Script_Overworld_Step.gml`, `_udp`, `_enc_spawn_update`,
`_enc_inst_update`, `_init_data_biome`, `_init_data_encounter1`, `_Create`
(constants + biome/composition tables), `_Room_Start`;
`gml_Script_update_game_timers.gml`, `gml_Script_g_Create.gml:1236-1241`
(ENC tokens), `gml_Script_g_Room_Start.gml:623-629`. Port cross-check:
`godot/scripts/main.gd` (`_tick_overworld`/`_tick_ow_monsters`/`_spawn_ow_blob`),
`godot/data/ow_encounters.json`. Volatile: the ×6 port cooldown factor and the
one-blob spawn are current-code findings — re-verify against `main.gd` before
relying.
