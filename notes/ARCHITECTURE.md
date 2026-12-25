> **SUPERSEDED (2026-07-05)** by [docs/gm/](../docs/gm/README.md) — the
> maintained engineering docs. This early survey contains at least one
> known error ("p = player controller"; p is the palette/presentation
> object — see docs/gm/GLOBALS_CONSTANTS.md §1.3). Kept for history.

# ZALiA — Game Architecture (from decompiled GML)

Source: GM:S 1.4 `data.win` (VM bytecode), decompiled via UndertaleModTool 0.9.1.1 / Underanalyzer.
Game: **ZALiA** — Zelda II: The Adventure of Link remake/reimagining, 480×270, with a built-in
**randomizer** and **2 quests**. All 2066 code entries decompiled with 0 failures → `extracted/code/`.

## Big picture

The dev built a **hand-rolled engine inside GameMaker** — GM's per-object event system is barely
used (165 event stubs, ~1 line each; all logic in 1901 scripts, 167K LOC total). This is *good*
for porting: explicit update order, almost no reliance on GM event-order magic.

- **`g`** (persistent) — master game object. `g.BeginStep` → `g_Step()` = THE game tick.
- **`p`** (persistent) — player controller (input→intent), `global.pc` = player character instance.
- **`Input`** (persistent) — keyboard+gamepad abstraction, async system event for pad hot-plug.
- **`Audio`** (persistent) — `Audio_Create` (4.2K LOC) registers all 498 sounds; `Audio_update()` per tick.
- **`Overworld`** (persistent) — overworld mode (room_type "C").
- **`GameObject`** hierarchy — all in-scene entities:
  `GameObject → GameObjectA..G`; `GOB1 → Enemy (58 subtypes) → Boss (10)`; `GOB2 → Spawner/NPC/Item/
  Elevator/...`; `ProjectileHostile (21)`; `Kakusu` (17, hidden things); `Challenge` (13); `Cutscene` (11).
- **Menus**: PauseMenu, LevelUpMenu, DialogueWindow, OptionsMenu, QuitAppMenu (+ FileSelect,
  TitleScreen, DeathScreen, ... as room-specific objects).
- **Dev tools shipped in the game**: PaletteEditor, GraphicsEffectsEditor, Dev_RmWarper,
  Dev_StabToCheat, RandoDebug01, `dev_automate*` scripts (generate the .txt data caches),
  `dev_create_pc_skin_sprite_1` (19K LOC — programmatic player skin sprite builder).

## Master tick (g_Step)

```
g_Step():
  gmsched resolution (Windows timer, ignore in Godot)
  delta vars (delta_target = 1/room_speed; game is frame-based, 60fps assumed)
  Input_update1 / Input_GameTesting
  update_game_window_1a, update_QuestTimer
  if !can_update_frame() exit            // pause gate
  Audio_update, Input_update2
  overworld softlock rescue combo (Ctrl+Backspace → room 7)
  if !update_QuitAppMenu && !update_OptionsMenu:
    if !update_change_room():
      room_type "A" → g_Step_A1() ... g_Step_A2()   // side-scroll scenes
      room_type "B" → g_Step_B1()                   // menus/title/etc
      room_type "C" → Overworld_Step()              // top-down overworld
    update_game_timers, update_og_rand, ...
```

`g_Step_A1`: zero per-frame x/y_change accumulators on pc + all GameObjects; out-of-bounds failsafe; update_menus.
`g_Step_A2`: `PC_update_death()` → `p` intent → `PC_update_1()` → `PC_update_hitboxes_1a()` →
`go_mgr` (per-GameObject update mgr) → `BurnableMgr_update()` → `PC_update_2()`.

Room types: **A** = side-scrolling scene, **B** = UI/menu rooms, **C** = overworld.
Only 11 GM rooms exist (shells): rmB_Start_Wide, rmB_Start, rmB_Title, rmB_Death, rmB_FileSelect,
... — actual level content streams from Tiled JSON.

## Level data pipeline

Levels are **Tiled 1.11 JSON maps loaded at runtime**:

- Side-scroll scenes: `rm_tile_data/<Area5>/<AreaN_NNN>.json` (664 maps), 64×128 tiles @ 8×8 px
  (= 512×1024 px; screen is 480×270). Loader: `rm_get_file_data(name, quest)` →
  `get_scene_tile_file_name()` (quest 1/2 remapping) → file→string→`json_decode` →
  `scene_enter_add_tiles()` (941 LOC) adds GM tile layers.
- Overworld: `ow_tile_data/OvrwA_00.json` (+ `anarkhya_` variant).
- Areas: TownA, PalcA–PalcH (palaces), MazIs (maze island), EastA, WestA, DthMt (Death Mountain).

### Tiled layer-name DSL (per-map, all tilelayers)

Layer names carry semantics, comma/space-separated tags:
- `BG0701`, `FG0203`, ... — draw layers; digits encode depth/parallax slot.
- `BGWALL01_01`, `FGWALL01_01` — wall styling layers.
- `SOLIDS -1000` — collision layer (the number = GM depth).
- `BREAK__01` — breakable tiles; `HIDDEN_01` — hidden/secret tiles.
- `LIQUID_02 DIR_02 SPEED_20` — liquid with direction/speed params.
- `palette` — per-tile palette region map.
- `tile_data_system_v.03` — meta/marker layer (tile data system version).
- `_Item_Position_Options` — randomizer item spot candidates.

### Tilesets (per-map `tilesets[]`, firstgid stride 256)

52 unique `.tsx` referenced (dev-local paths, files NOT shipped). Each bank = 256 gids =
128×128 px of 8×8 tiles. Extracted 51 GM backgrounds → `extracted/tilesets/*.png` cover all
*base* art. Missing names = **palette permutations** (`ts_Natural_1a_BWR/RBW/RWB/WBR/BRW` etc. of
the shipped `_WRB` base) rendered via `shd_pal_swapper` at runtime + marker sets never drawn
(`ts_tile_marker_*`, `ts_solid_color_*`(shipped), `ts_text_1a`, `ts_Numbers_1a`, editor guides).
Suffix = NES palette slot arrangement (W/R/B/H/M/S = color slots).

### Pre-baked caches (.txt, GM binary serialization in hex)

Generated by `dev_automate*` scripts from the Tiled JSONs; game regenerates when missing
(`RoomData_Create` fallback paths = reference implementation):
- `rm_tile_data/SceneData01.txt` — `{"keys_data": <hex ds_map, magic 0x192=402>}` per-scene data.
- `rm_tile_data/SceneWallData01.txt` — `{"scene_wall_data": ...}` wall styles per scene
  (keys like `_WallStyle02PalcA_016BG0201, FGWALL01_01`).
- `ow_tile_data/OverworldData01.txt` — `{"dg_tsrc_def": ...}` overworld tile-source defs.
- `other/TilesetData01.txt` — raw hex **ds_list (magic 0x12E=302)**, 12K+ entries like
  `ts_Natural_1a_WRB_TSRC0000` — tileset→tile-source (TSRC) registry.
- `other/automate_code01.txt` — generated GML source of `GameObjectData_Create` (matches
  extracted script).

GM serialization format: `u32 magic (ds_map=402, ds_list=302)`, `u32 count`, then variants
(`u32 type`: 0=f64 real, 1=`u32 len`+utf8 string). Values may nest further encoded blobs.

### Entity spawns

No Tiled object layers! Spawns are code data: `GameObjectData_Create` (1537 LOC, generated) —
per-scene tables keyed `_<Area>_<NNN>` with compact codes (HBa..=hitbox ids, CSa..=?), plus
`rm_data_init_<Area>` scripts (per-area room data: connections, doors, encounters) and
`Overworld_init_data_1/2`.

## Rendering

- 480×270 base res. NES-style palettes EVERYWHERE: `shd_pal_swapper` (per-palette-region tile
  recolor), `p_init_palette_data`, PaletteEditor, `get_palette_via_file_data`.
- `Surface` object (7 events) — surface-based compositing.
- Other shaders: grayscale/sepia/thermal/scanlines/bloom/blur/saturation (options/effects).
- Fonts: none in FONT chunk — text drawn from `ts_text_1a` tile bank / sprite glyphs.

## Save system

`file_save/file_load`, `get_encoded_file_data` (encoded saves), `load_game_pref`,
FileSelect with rando info per slot.

## Randomizer

`Rando_*` scripts (~6K LOC): `Rando_generate`, `Rando_init_location_data`,
`Rando_is_qual_location`, `Rando_randomize_dungeon_tilesets`, `Rando_randomize_file`, seeds/flags
on FileSelect.

## Porting implications for Godot 4.6

1. Keep the **single master tick**: one autoload `Game` with explicit update order mirroring
   `g_Step` — don't scatter logic into per-node `_physics_process`.
2. Tiled JSONs → import directly (custom importer; layer-name DSL → TileMapLayers + collision
   from `SOLIDS`, breakable/hidden/liquid as data layers). 8×8 tiles, 256-gid banks.
3. Palette permutation via a Godot shader port of `shd_pal_swapper` (or bake variant textures).
4. Entity spawns from a GDScript/JSON conversion of `GameObjectData_Create` + `rm_data_init_*`.
5. `gmsched.dll` (timer resolution) — drop; Godot handles frame pacing.
6. Sounds: names preserved 1:1 (`extracted/sounds/`), volumes in `meta/sounds.json`.
7. Sprites: `extracted/sprites/<name>/<name>_<frame>.png` (padded, uniform size);
   origins/bboxes in `meta/sprites.json`.
