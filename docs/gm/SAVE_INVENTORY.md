# Save system & inventory

Areas **9** (save system) and **14** (inventory) of the
[docs/gm](README.md) set. All `[V]` from cited sources.

---

## §1 Save system

### 1.1 Storage model

Three slots, plain text files in the working directory:
`SaveFile_1.txt … SaveFile_3.txt` (`gml_Script_f_init.gml:28-34`), each one
**JSON-encoded ds_map**. Sidecar files per slot when rando is on
(`SaveFile_N_Rando_Data.txt`, `_RandoDungeonTilesetData.txt`,
`_Rando_Spoiler.txt` — `gml_Script_file_save.gml:104-118`). A settings map
(`global.dm_save_file_settings`) piggybacks on the same encode. At boot all
three files are read once into `global.dm_save_file_data`
(`"_Save_File<N>_Encoded"` cache, `f_init:35-48`) and slot names extracted
(`f_init:50-54`).

### 1.2 Schema — everything `file_save` writes
(`gml_Script_file_save.gml:62-86`; loader mirror
`gml_Script_file_load.gml:22-70`, which clamps levels 1–9 / quest 1–2 and
falls back to defaults)

| key | source field | type / default (from `set_save_props_def`) |
|---|---|---|
| `save_created` | slot populated | bool; blank slot = `{save_name:"        "}` only (`init_save_files`) |
| `save_name` | player name | 8-char string, default 8 spaces |
| `quest_num` | `f.quest_num` | 1 (clamped 1–2 on load) |
| `_Game_Complete_Count` | `f.game_completed_count` | 0 |
| `death_count` | `f.death_count` | 0 |
| `level_atk` / `level_mag` / `level_lif` | levels | 1 each (clamped 1–9) |
| `cont_pieces_hp` / `cont_pieces_mp` | container pieces | `"111213212223313233"` (3 containers; hex pairs `<container><piece>`) |
| `spells` | `f.spells` | 0 (bitfield, GLOBALS_CONSTANTS §3.7) |
| `items` | `f.items` | 0 (bitfield, §3.7) |
| `skills` | `f.skills` | 0 (down/up-stab etc.) |
| `_Skill_Cucco` | `f.Cucco_skills` | 0 |
| `_Cucco_Spell02_Acquired` | `g.CuccoSpell2_Acquired` | 0 |
| `crystals` | `f.crystals` | 0 (6 palace bits) |
| `kakusu` | `json_encode(f.dm_kakusu)` | `{}` (secret finds) |
| `keys` | `json_encode(f.dm_keys)` | defaults map (per-dungeon keys) |
| `locks` | `json_encode(f.dm_openedLocks)` | `{}` |
| `_PBAG` | `json_encode(f.dm_PBags)` | defaults map |
| `link_dolls` | `json_encode(f.dm_1up_doll)` | defaults map |
| `quests` | `json_encode(f.dm_quests)` | seeded by `init_save_data1` (below) |
| `visited_rooms` | `json_encode(f.dm_explored)` | `{}` |
| `fast_travel` | fast-travel unlocks | `{}` |
| `_volume_sound` / `_volume_music` | option volumes | — |
| `_DateTimeOfSave` | timestamp | `date_current_datetime()` (`file_save:62`) |
| `_Quest<N>_Duration` | quest timer | 0 at creation (`init_new_save_file:10`) |

SDNAME constants (the schema's key strings) are declared once at
`f_init:5-27`; a few keys are literals in `file_save` (`_Game_Complete_Count`,
`_Skill_Cucco`, `_PBAG`, `_DateTimeOfSave`).

### 1.3 Defaults & new-file flow

`init_new_save_file(file_num[, quest])` (`gml_Script_init_new_save_file.gml`)
= `set_save_props_def()` → `dm_quests["_Quest_Started"]=0` →
`file_save(N, 0)` → zero the quest timer.
`set_save_props_def` (`gml_Script_set_save_props_def.gml`, 42 lines) resets
every `f` field: quest 1, deaths 0, levels 1/1/1, xp chain 0, spells/skills/
items/crystals 0, container pieces to the 3-container defaults, hp/mp to
max, key/kakusu counts 0, maps copied from `_DEFAULT`s or cleared,
`reen = REEN_NEW_FILE = "_WestA_0000"`, then `init_save_data1()`.

`init_save_data1` (`gml_Script_init_save_data1.gml`) seeds `dm_quests` with
named zeroed flags: `_Quest_Started`, `_Quest_Puzzles_Set`,
`_Boulder_Circle_Complete`, `_ErrorFriend`, `_MidoChurch_Open`,
`_Scroblin_Open_Path`, `_Zelda_Dialogue_State_Quest02`, `_Talo_State`,
`_Malo_State`; challenge completion keys (BlockConfiguration01, SwitchA01,
SwitchB01); Triforce/Crystal barrier states keyed by their scene names; and
`_Merchant<N>0{1,2,3}_Paid` for every merchant in `dm_spawn`.

`init_save_files` (`gml_Script_init_save_files.gml`): for any missing slot
file, write the blank-name JSON, then `set_save_props_def()` +
`file_save(N, 1)` (the `1` = eliminate/fresh flag).

### 1.4 I/O helpers & triggers

- `file_save(file_num, eliminate)` — rebuilds the whole map, encodes, writes;
  also refreshes the `_Save_File<N>_Encoded` cache. Called from: new-file
  creation, the in-game save flow (ContinueSave screen), level-up, game
  completion. `[?` exhaustive caller list — backlog note; the port's
  SaveService owns its own trigger policy`]`
- `file_load(file_num)` (`gml_Script_file_load.gml`, 289 lines) — decodes
  the cached slot, restores every schema field (json_decode for each nested
  map), then rando sidecar data. Called at FileSelect slot pick
  (`gml_Script_FileSelect_Main_update.gml:39`).
- `get_saved_value(file, key, def)` / `set_saved_value(file, key, val)` —
  single-key read (from cache) / read-modify-write of one key.
- **Session-only** (never persisted): position (`f.reen` names the respawn
  exit instead), spawn-permission state (`dm_spawn` runtime bits — reset
  rules in ENGINE_SPINE §1.4 step 7), lives (recomputed on continue),
  room history, timers/counters.

### 1.5 Container-piece encoding

Heart/magic containers are strings of hex pairs `<container><piece>`
(`f_init:78-97`): e.g. `"1112"` = container 1 pieces 1-2. `item_acquired`
scans the string in 4-char strides to test ownership
(`gml_Script_item_acquired.gml:37-56`); acquiring appends. Bounds:
3–9 containers × 3 pieces (GLOBALS_CONSTANTS §3.6); hp/mp cap = containers
× 32 (288 max).

---

## §2 Inventory

### 2.1 The item registry `dm_ITEM` (`gml_Script_g_Create.gml:1311+`)

Built object-by-object; per item id (e.g. `_CANDLE`) and per owning object
name (e.g. `Item_Candle`-style `_name`):

| key pattern | value |
|---|---|
| `<name>_Bit` / `<TYPE>_Bit` | the `f.items` bit (full table: GLOBALS_CONSTANTS §3.7) |
| `<hex bit>_Sprite`, `<bitNum>_Sprite`, `<name>01_Sprite`, `<TYPE>_Sprite` | icon/pickup sprite id |
| `<hex bit>_Object`, `<TYPE>_Object(+_Name)` | the pickup object index |
| `<name>_Item_Type` | the `_TYPE` string (`_CANDLE`, `_GLOVE`, …) |
| `<name>_Hold_Item` | 1 = raise-over-head ceremony item |

### 2.2 Item classes & ownership tests (`gml_Script_item_acquired.gml`)

Type resolution is by ID substring: `_HEART`/`_MAGIC` → `_Container`
(piece-string scan), `_1UP` → doll map, `_PBAG` → bag map, `_KEY` → key
map, `_JAR` → jar map; **default** → `f.items & bit`. The non-bitfield
classes live in their own `f.dm_*` maps keyed
`"<ITEM_ID>_Acquired"`-style, with `_DEFAULT` copies for resets; per-dungeon
key scoping comes from the key ids (`_KEY<dungeon><n>`).

### 2.3 The Item object (`Item`, ancestor 151)

Spawn-time config from `GameObject_create` (ancestor-151 branch): sprite
from `dm_ITEM["<OBJVER>_Sprite"]`, `ITEM_BIT`, `ITEM_TYPE`, `IS_HOLD_ITEM`
(`gml_Script_GameObject_create.gml:69-84`). Lifecycle
(`gml_Script_init_vars_Item.gml:2-5`): `sub_state_IDLE` (on ground) →
`sub_state_HELD` (pickup ceremony) → `sub_state_NONI` (consumed/hidden).
Hold items freeze the PC in a HOLD_ITEM behavior for `HoldItem_DURATION 112`
frames (PC constants, GLOBALS_CONSTANTS §3.5).

### 2.4 Spells & magic

9 spell bits + town mapping: GLOBALS_CONSTANTS §3.7. Costs:
`g.dg_spell_cost` (`(SPELL_COUNT+1) × 9` — column per spell, row per magic
level, filled by `gml_Script_init_data_spells_1a.gml`; rando can rewrite it
via `Rando_randomize_spell_costs`). Casting pipeline order (cast → effects
→ stat restore → xp) is fixed in `g_Step_A2` #3 (ENGINE_SPINE §2.3).
Selection UI: [PRESENTATION_UI.md](PRESENTATION_UI.md) §3 (PauseMenu SPELL
tab).

### 2.5 XP & levels

`f.xp` accumulates; `f.xpNext` = the nearest threshold across the three
tracks (recomputed at room start, `g_Room_Start:416-431`); thresholds table
in GLOBALS_CONSTANTS §1.2. `update_xp` runs every gameplay frame
(`g_Step_A2` #3). Attack damage by level: `dl_ATTACK_DAMAGE`
(GLOBALS_CONSTANTS §3.5). Level-up UI = LevelUpMenu
([PRESENTATION_UI.md](PRESENTATION_UI.md) §3).
