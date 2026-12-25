# docs/gm/ — ZALiA GameMaker 1.4 engineering documentation

Deep reverse-engineering reference for the decompiled game in `extracted/`.
This folder is the detail layer; [ARCHITECTURE.md](../../ARCHITECTURE.md)
Part I stays the summary map, and [GM_ARCHITECTURE.md](../../GM_ARCHITECTURE.md)
stays the collision/combat volume. Nothing here changes the port — it
documents the GM source the port must match.

## The 18 areas → where they live

| # | Area | Location |
|---|------|----------|
| 1 | Gameplay systems | Digest below + ARCHITECTURE.md Part I §I.1–I.13 |
| 2 | Object hierarchy | [OBJECTS_SCRIPTS.md](OBJECTS_SCRIPTS.md) §1 |
| 3 | Rooms | [ROOMS_DATA.md](ROOMS_DATA.md) §1 |
| 4 | Object interactions | [INTERACTIONS.md](INTERACTIONS.md) |
| 5 | Global variables | [GLOBALS_CONSTANTS.md](GLOBALS_CONSTANTS.md) §1 |
| 6 | Scripts | [OBJECTS_SCRIPTS.md](OBJECTS_SCRIPTS.md) §2 |
| 7 | Macros | [GLOBALS_CONSTANTS.md](GLOBALS_CONSTANTS.md) §2 |
| 8 | Constants | [GLOBALS_CONSTANTS.md](GLOBALS_CONSTANTS.md) §3 |
| 9 | Save system | [SAVE_INVENTORY.md](SAVE_INVENTORY.md) §1 |
| 10 | Audio | [PRESENTATION_UI.md](PRESENTATION_UI.md) §2 |
| 11 | Rendering | [PRESENTATION_UI.md](PRESENTATION_UI.md) §1 |
| 12 | Collision system | [GM_ARCHITECTURE.md](../../GM_ARCHITECTURE.md) §2–7 (canonical; not duplicated here) |
| 13 | UI | [PRESENTATION_UI.md](PRESENTATION_UI.md) §3 |
| 14 | Inventory | [SAVE_INVENTORY.md](SAVE_INVENTORY.md) §2 |
| 15 | AI | [PLAYER_AI.md](PLAYER_AI.md) §2 |
| 16 | Event flow | [ENGINE_SPINE.md](ENGINE_SPINE.md) §2 |
| 17 | Initialization order | [ENGINE_SPINE.md](ENGINE_SPINE.md) §1 |
| 18 | Data formats | [ROOMS_DATA.md](ROOMS_DATA.md) §2 |

Player deep-dive (the FSM source material for migration step 6) =
[PLAYER_AI.md](PLAYER_AI.md) §1.

Overworld & encounter engine (stepping, the step counter, biome encounter
cooldowns) = [OVERWORLD.md](OVERWORLD.md) — an Area-1 deep-dive, same slot as
the Player deep-dive above.

## Area 1 digest — what the game is, in one screen

A Zelda II fan-game built as a **data-driven engine wearing GameMaker**: 11
physical GM rooms (menus + 2 action templates + 1 overworld shell) host 636
scenes described entirely by data scripts (`rm_data_init_*`). One manager
object `g` ticks the whole game from a single Begin Step event; all gameplay
actors live in one `GameObject` hierarchy updated through fixed 32-slot pools
(`go_mgr`), configured by string-keyed registries (`dm_spawn`, `dm_go_prop`,
`dm_rm`, `dm_ITEM`) built once at boot. Movement/combat math is signed-byte
4.4 fixed point. Rendering is palette-indexed sprites through one pal-swap
shader; audio is a theme registry with 13 swappable soundtrack sets; saves
are three JSON text files. The player (`Lonk`, object 21) is a
state × behavior machine (6 states × 17 behaviors) driven by `PC_update_1`.

## Conventions

- Every claim cites its source: `(gml_Script_name.gml:lines)` or
  `(meta/objects.json)`. Filenames keep their `gml_Script_`/`gml_Object_`
  prefixes so they grep directly against `extracted/code/`.
- `[V]` = read from the decompiled source during this effort.
  `[P]` = additionally pinned by a port probe (`godot/tests/…` named).
  `[?]` = inferred, not yet source-verified — **not allowed in core
  sections**; only in explicitly-labeled backlog notes.
- Mechanically generated tables (object tree, censuses, key lists) are
  produced by read-only scripts over `extracted/meta/*.json` and pasted from
  stdout — never hand-typed.
- GML reading traps (full list in
  [GM_PORTING_PLAYBOOK.md](../../GM_PORTING_PLAYBOOK.md)): truthiness is
  `> 0.5` (−1 is falsy), `isVal(x, a, b, …)` = equality-with-any,
  `sign_(0) = −1`, ds_list builders snap with `_a = (_a & 240) + 15`.

## Canon (port-established; overrides any note that contradicts it)

1. Speeds are **signed bytes in 4.4 fixed point** (value/16 px per frame),
   wrapped `& 255` (`core/fixed_math.gd` is the port kernel).
2. **Data-spawn (x, y) are the instance TOP-LEFT** — `GameObject_create`
   stashes the args and the placement-sprite origin round-trips through
   `set_xy`, cancelling exactly (GM_ARCHITECTURE §1).
3. The PC sword boxes anchor at the **PC centre**; sword-vs-world is the
   **SCS point scan** (GM_ARCHITECTURE §5).
4. `timer_b` ticks in **21-frame slow units** (iframes etc. count in units).
5. Bosses have **no gravity** (`Boss_update_2` never calls updateY).

If a source read genuinely contradicts canon, the finding gets a SUPERSEDED
note (the GM_ARCHITECTURE §1 pattern) — never a silent overwrite.

## Censuses [V]

| What | Count | Source |
|---|---|---|
| GML files in `extracted/code/` | 2,066 = 1,901 `gml_Script_*` + 165 `gml_Object_*` event stubs | `ls` census |
| Objects | 313 (23 persistent) | `meta/objects.json` |
| Physical GM rooms | 11 | `rooms/rooms.json` |
| Data-driven scenes | 636 (16 `rm_data_init_*` areas) | `godot/data` extraction |
| Sprites | 727 | `meta/sprites.json` |
| Event stubs by type | Create 71 · Draw 31+5 GUI · Other(3 GameEnd) 19 · Step(Begin) 11 · Other(4 RoomStart) 10 · Other(5 RoomEnd) 8 · Step 4 · Destroy 3 · Step(End) 2 | `meta/objects.json` |

## Discrepancy ledger

Resolved during exploration/planning (do not re-litigate):

- **Script count** "1,901 vs 2,066": both right — scripts vs scripts+object
  stubs. Stated method above.
- **PC sub-scripts** (`PC_update_horizontal/vertical/walk/attack_1/2`…):
  real files, verified — 41 `gml_Script_PC_*` scripts exist.
- **Dialogue text source**: `gml_Script_init_data_dialogue.gml` (what
  `scripts/extract_dialogue.py` parses). An explorer's "not decompiled"
  claim was wrong.
- **"CrHoA = Cross Hook"**: rejected — CrystalHolder (port canon; parent
  GOB2 per objects.json).
- **"8.8 fixed point"**: rejected — 4.4 signed byte (canon #1).
- **Slog parent**: Aneru01, confirmed from objects.json.
- **rmC_Overworld_A "1024×672"**: rooms.json says 256×240 — GM room sizes
  are shells; action/overworld rooms are resized at entry from tile data
  (`g_Room_Start.gml:315-341` sets `room_width/height`). The 1024×672 figure
  described the resized overworld, not the room asset.

Both writing-phase items are now resolved: movement constants re-derived in
canon units (GLOBALS_CONSTANTS §3.4) and the `PC_update_1` dispatch order
read + documented (PLAYER_AI §1.2). Additional ledger entry: `dg_UwU_` is a
draw-transform grid, NOT a behavior-dispatch table (PLAYER_AI §1.1).

## Reading order for new sessions

[ENGINE_SPINE.md](ENGINE_SPINE.md) (how anything runs at all) →
[GLOBALS_CONSTANTS.md](GLOBALS_CONSTANTS.md) (the vocabulary) → whichever
system doc the task touches (overworld/encounter work →
[OVERWORLD.md](OVERWORLD.md)). INTERACTIONS.md last — it assumes the rest.
