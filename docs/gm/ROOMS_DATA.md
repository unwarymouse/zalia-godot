# Rooms & data formats

Areas **3** (rooms) and **18** (data formats) of the [docs/gm](README.md)
set. All `[V]` from cited sources.

---

## §1 Rooms

### 1.1 Physical rooms vs scenes

11 GM room assets (full table + sizes: [ENGINE_SPINE.md](ENGINE_SPINE.md)
§1.1): 8 `rmB_*` menu/screen rooms, `rmC_Overworld_A`, and the two action
**templates** `rmA_Action` / `rmA_Action_Wide`. `room_type` = the letter
before `_` in the room name (`gml_Script_g_Room_Start.gml:38-42`);
`room_is_type` is a substring test. Every side-scroll scene in the game is
**data**: the template room is resized and repopulated on entry from the
scene named by `f.reen` (ENGINE_SPINE §1.4 — sizing at
`g_Room_Start:315-341`, exits built per `dm_rm`, spawns per `dm_spawn`).

### 1.2 Scene naming & areas

Scene id = `<area><rm hex>` (e.g. `_WestA_00`, `_DthMt_06`); exit id =
scene id + 2 more hex digits (e.g. `_WestA_0000`). 16 areas, each declared
by one `rm_data_init_<Area>.gml` script (~700+ lines each) that runs at boot
under `RoomData` and fills the registries below. The port's scene keys
(`WestA_000`-style) are direct translations.

### 1.3 What a `rm_data_init_*` declares, per scene

- `set_rm_data(rm_name, music, palette, tile file, view axis, map area
  name)` — the scene row in `dm_rm` (+ `_OWRC` overworld cell, `_View_Data`
  lock bits, `_ow_axis`).
- `data_exit(...)` exits (§2.2), `data_spawn(...)` spawns (§2.1),
  `data_NIAO_1a(...)` non-interactive area objects (decor/effects),
  `data_Elev(...)` elevator shafts, `data_path_conditions(exit1, exit2, …)`
  conditional connectivity.

### 1.4 Tiles

Tile data ships as per-scene JSON (Tiled-format; the port reads the same
files from `godot/data/rm_tile_data/<Area>/<Scene>.json`). Layer roles
(seen in every scene file): `SOLIDS` (collision grid), tile layers named
`<TAG><tileset>_<n>` whose **first tag letters BG/FG select the depth
slot** (`dl_TILE_DEPTHS`, 8 behind + 8 in front of sprites —
GLOBALS_CONSTANTS §3.8), `palette` (per-tile palette indices),
`tile_data_system_v.03` (tile-behavior ids: break/liquid/spike/hidden),
`_Item_Position_Options` (editor hints). At room entry the grids
`dg_solid`, `dg_RmTile_Break/Liquid/Spike/Current` are rebuilt from the
file (`db_rm_data_Room_Start`, called at `g_Room_Start:340`).

---

## §2 Data formats

### 2.1 `data_spawn` (`gml_Script_data_spawn.gml`)

```
data_spawn(<scene>_PRIO|_PRXM datakey, OBJECT, VERSION, XL, YT, [extras…])
```

Signature verified `:1-6` — **the coordinate args are literally named
`_XL/_YT`** (top-left; canon #2 corroborated at the data layer). The script
derives `_OBJVER = name + hex(ver)`, resolves dungeon/town/OWRC context
from `dm_rm` (`:8-13`), and:

- **Item nudge**: KEY/1UP/PBAG/JAR pickups get `_XL += 3` (`:17-23`).
- **Extras scan** (`:24-35`): any extra string arg `"_PI<hex>"` sets the
  palette-index override; other suffix args attach datakeys (below).
- **Trigger** from the datakey itself: `_PRXM` (proximity-streamed) vs
  `_PRIO` (room-entry) (`:36-40`).

Rows are stored in `g.dm_spawn` as `<datakey><i>_<field>` entries; fields
observed across the writers/readers (`data_spawn*.gml`,
`gml_Script_g_Room_Start_1a.gml`, `gml_Script_GameObject_create.gml`):
`_obj_idx`, `_Version`, `_x`, `_y`, `_Spawn_Permission` (the kill-memory
bit — ENGINE_SPINE §1.4 step 7 + GM_ARCHITECTURE §9),
`_Qualified_Quest_Nums` (quest filter), `_Dialogue_Datakey`, `_Depth`,
`_Palette`, `_Item_Type`, `_Item_ID` (e.g. `_KEY0301` = dungeon 3 key 1),
`_Dungeon_Num`, `_Rando_Location_Num`; per-scene `_PRIO`/`_PRXM` counters.

### 2.2 `data_exit` (`gml_Script_data_exit.gml:1-10`)

```
data_exit(name_or_num, EXIT_TYPE, OPEN, exit_clm, exit_row, w, h,
          pc_clm, pc_row, [goto_exit], [door_id], [palette_idx])
```

Numeric first arg → name auto-built `area + hex(rm_num) + hex(num)`. The
exit NUMBER encodes direction bits (`EXIT_DIR_*`, GLOBALS_CONSTANTS §3.1);
right-edge exits remap their columns onto the last page
(`:26-30` — `(clm & 31) + (pages_x << 5)`). Per-exit `dm_rm` keys:
`_Num`, `_Type`, `_Open`, `_Exit_x/_y`, `_Width/_Height`, `_Spawn_x/_y`
(PC landing tile), `_goto_reen` (destination exit name), `_Page`,
`_Door_ID`, `_Palette_Idx`. Exit instances are constructed from these keys
at room entry (`Exit_construct`, ENGINE_SPINE §1.4 step 8).

### 2.3 `data_go_prop1/2/3` (`gml_Script_data_go_prop*.gml`)

- **prop1** `(OBJECT, FULL_NAME, SPRITE)` → per-object: `_Object_Idx`,
  `_FullName`, `_Placement_spr` (the sprite whose origin round-trips in
  `GameObject_create` — canon #2), `_Width`, `_Height`.
- **prop2** (per `_OBJVER`): `_pal_idx`, `_BodyHB` (row into `dg_BODY_HB`),
  `_CS_Off` (row into `dg_CS_OFF`), `_HP`/`_XP` (indices into
  `dl_HP`/`dl_XP`), `_AttackLevel`, `_Respawn` (respawn class 0-4 —
  GM_ARCHITECTURE §9), `_Drop_ID`, `_React_Sword/_Projectile/_Thunder/
  _Spell` (reaction masks), `_XP_Drain`, `_Bright`.
- **prop3**: spawn-time trigger extras keyed by `_OBJVER`.
- Script bindings live separately in `dm_go_scr` (`"_ini1"+name` … —
  PLAYER_AI §2.1), declared by `data_go_scr` rows in
  `GameObjectData_Create` and resolved via `extracted/meta/scripts_index.json`.

### 2.4 Dialogue (`gml_Script_init_data_dialogue.gml`)

Text registry keyed `"TT_NN_"`-style datakeys with page letters (A/B/C…)
and `<`-prefixed control codes; NPCs reference it via their spawn row's
`_Dialogue_Datakey`. This file is exactly what the port's
`scripts/extract_dialogue.py` parses into `godot/data/dialogue.json`.
Window rendering: [PRESENTATION_UI.md](PRESENTATION_UI.md) §3.

### 2.5 Save-file JSON

Schema + defaults: [SAVE_INVENTORY.md](SAVE_INVENTORY.md) §1.2. Palette
image/serialization format: [PRESENTATION_UI.md](PRESENTATION_UI.md) §1.

### 2.6 GM source → port extraction map

| GM source | extractor | port data |
|---|---|---|
| `rm_data_init_*` spawn/exit/elev rows | `scripts/extract_spawns.py` | `godot/data/spawns.json` |
| per-scene tile JSONs | copied + manifest | `godot/data/rm_tile_data/**`, `tilesets_manifest.json` |
| `GameObjectData_Create` + `data_go_prop2` | `scripts/extract_combat.py` | `godot/data/combat.json`, `stats.json` |
| enemy init2s + prop rows | `scripts/extract_enemies.py` | `godot/data/enemies.json` |
| `init_data_dialogue` | `scripts/extract_dialogue.py` | `godot/data/dialogue.json` |
| `Audio_Create` | `scripts/extract_audio.py` | `godot/data/audio_themes.json`, `music.json` |
| `p_init` palette data | `scripts/extract_palettes.py` | `godot/data/palettes.json` |
| `Overworld_init_data*` | `scripts/extract_overworld.py` | `godot/data/ow_*.json` |
| sprite dumps | `scripts/build_sprites_meta.py` | `godot/data/sprites_meta.json` |

(Extractor names are the repo's `scripts/*.py` pipeline; exact filenames in
that folder.)
