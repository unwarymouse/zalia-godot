# R5 STRUCTURAL randomizers campaign (task #207, begun session 40)

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.
RULE (user, 2026-07-17): ONE sub-randomizer at a time, each behind its own
detailed read-pass box — NO CODE for a slice until its read pass is `[x]`.
This doc is the campaign frame + the per-slice ledgers.

## F0 — Campaign frame (read pass, session 40; all cited)

**The real structural generators in GM 1.7.12** (call sites =
Rando_generate.gml):
| Slice | Script | Lines | Spine call |
|---|---|---|---|
| S1 scenes | Rando_randomize_scenes | 31 | :279 (unconditional; self-gated) |
| S2 OW biomes | Rando_randomize_overworld_biomes | 60 | :278 (self-gated) |
| S3 dungeon tilesets | Rando_randomize_dungeon_tilesets | 735 | :280 (self-gated) |
| S4a dungeon locations | inline in Rando_generate :363-568 | ~200 | `DungeonLocations_WILL_RANDOMIZE` |
| S4b dungeon boss | inline in Rando_generate :569-~830 | ~260 | `DungeonBoss_WILL_RANDOMIZE` (chains on S4a's `_Dungeon_Rando<name>A` rows, val-defaulted so it runs standalone too, :600-608) |
| S5 town locations | Rando_randomize_town_locations | 553 | :358 (`TownLocations_WILL_RANDOMIZE`) |

**Confirmed GM NO-OPS** (re-verified this session): `DungeonRooms_WILL_
RANDOMIZE` = an EMPTY block (Rando_generate:360-362) and
`_Randomize_Skill_Locations` has no generator — both toggles exist in the
UI only. The port owes NOTHING for them (rows already recorded in
RANDOMIZER_PLAN R0).

**Output contracts** (what each writes; consumers read these):
- S1 -> `dm_save_data["_SceneRando_Scene_Randomized" + scene1] = scene2`
  (per authored `dm_scene_rando` group: list shuffled against itself,
  groups from `data_scene_rando.gml` `_Group_ID_Index<i>_Scene_List`) +
  `global.SceneRando_enabled`. Consumers: g_Room_Start / g_Room_Start_1a /
  p_Room_Start(+palette_rando) / go_spawn_priorities /
  scene_enter_add_tiles / set_pc_spawn_xy / TorchA_init2 /
  update_rm_brightness.
- S2 -> `dm_save_data["_Overworld_TSRC_Randomized"]` = a json tsrc->tsrc
  byte map (per-biome Primary/Secondary/Tertiary/Special TSRCs shuffled
  biome<->biome; biome census from OVERWORLD.Biome_dm, opt-in per
  `_Rando_Biome<val>` rows) + `global.can_rando_ow_tsrc`. Consumers:
  Overworld_Room_Start / Overworld_Step (+ the g_Create/file_load/
  game-pref plumbing and the OptionsMenu RandoOptions page rows).
- S3 -> the SEPARATE map `dm_save_data_dungeon_tileset` -> the
  `<prefix>_RandoDungeonTilesetData.txt` sidecar (file_save/file_load io;
  keys incl. `_Rando_Tileset_<bg name>` swaps + per-file `_Wall_Styles*`
  TSRC grids via ds_grid_write). This is the DEFERRED:546 sidecar whose
  consumer lane only lands with this slice (the port's Spawner_Drop-style
  `_Rando_Tileset_` reads in GM, e.g. Spawner_Drop_init2:60-63, and the
  dungeon room draw path).
- S4a -> palace<->OW-entrance shuffle over the 7 `_Palc[A-G]_` areas
  (PalcH/Dragmire cased but not in the shuffled list :378-384):
  `_Dungeon_Rando<name>A/B` pairs, per-room `<rm>_Dungeon_Name` /
  `_Dungeon_Entrance` / `_OWRC`, the OW exit rewires
  `hex(owrc)<bit>_Exit` (with the 4/8 bit-pair flip when `_val & 12`,
  :503-507), interior `_Entrance<j>` exits' `<exit>_goto_reen` ->
  `_OvrwA_<owrc>` (skipping `_Rando_Safe` exits :531), and the
  Great-Palace boss-exit special-case (:538-548).
- S4b -> boss-arena shuffle over the 6 non-GP palaces: `_Boss_Scene_Name
  <scene>_Randomized/_Normal`, boss-exit `_goto_reen` cross-wires, per
  boss scene `_Scene_Name`/`_Dungeon_Num`/`_Dungeon_Area`/`_Dungeon_
  Entrance`/`_OWRC`/`_Map_Area_Name`/`_Music`/`_Palette` (+
  `_Palette_Rando<scene>`), `_Dungeon<n>_Dungeon_Num` remaps, and
  `<scene>_Overworld_Dungeon_Name`.
- S5 -> town<->town shuffle: `_Town_Rando<name>A/B`, town-room `_OWRC` /
  `_Overworld_Town_Name`, entrance/exit `_goto_reen` cross-wires incl.
  the split-town multi-door cases (`_exit_name2a/b/c` chains), per-exit
  `_Open` flags, and a hardcoded `"TownA_028"` file-name row (the New
  Kasuto street special, mirror of the item-rando `_WestA_40` idiom).
- EVERY slice re-seeds `random_set_seed(Rando_SEED)` at entry (the
  phase-independence contract R0 established).

**Port surfaces affected** (why R5 is the high-risk campaign): the port
treats the scene graph (scenes.json exits/goto), the OW map + return
cells (ow_world.json), dungeon numbering (dungeon_maps.json), and the
tileset manifests as STATIC data. Each slice adds a RandoData overlay
lane in front of one of those reads: S1(dev) = a scene-name indirection at
SceneLoader; S2 = an OW tile-byte remap at OW draw + encounter typing;
S3 = a tileset-name indirection + wall-TSRC grids (own sidecar); S4/S5 =
exit-target (`goto_reen`) + OWRC + dungeon/town identity overlays at the
exit-resolution and room-identity reads. The generator side (RandoGen)
gains the corresponding phases (R3's envelope already runs the spine —
the WILL_RANDOMIZE flags exist and are read from the settings rows R6a
shipped).

**⚠ REACHABILITY FINDING (session 40, reorders the campaign)**: the
settings keys `_Randomize_Scene` and `_Randomize_Overworld_Biome` have
exactly ONE reference each in the whole GM codebase — the
Rando_randomize_file:51-52 flag reads. NO FileSelect/OptionsMenu row
writes them and no init seeds them -> **S1 scenes + S2 biomes are
DEV/CUT content in shipped GM 1.7.12** (MiniGameA-class; their
generators run from the spine but the flags are ALWAYS 0, and the consumers
gate on the prefs-persisted `SceneRando_enabled`/`can_rando_ow_tsrc`
globals). The LIVE player-facing structural four = dungeon tilesets
("SHUFFLE DUNGEON GRAPHICS" `_Randomize_Dungeon_Tileset_`), dungeon
locations, dungeon boss, town locations — all four already have PORT UI
rows (file_select_rando.gd) marked "GENERATION LANDS WITH R5".
Exposing scenes/biomes in the port UI would be NEW content (no GM row
exists) = a USER DECISION; the behavior-exact port keeps them
settings-key-gated (reachable via hand-written rando files) like the GM
dev lane.

**Shipping order (REVISED session 40 — live toggles first, each with its
own verify)**:
S3 dungeon tilesets -> S4 dungeon locations + boss (one slice; S4b
chains on S4a's rows) -> S5 town locations -> S6 = the dev-lane pair
(S1 scenes + S2 biomes, settings-key-gated; UI exposure = user-decision
DEFERRED row).

## S1 — Scene rando (Rando_randomize_scenes, 31 lines)

- [x] S1-READ (session 40): **Registration** — data_scene_rando(SCENE)
      is called PER SCENE from the rm_data_init area files (14 files).
      Eligibility (:3-83): encounter scenes excluded (`_Enc_Type` &&
      !_CAN_BE_ENCOUNTER=0); a PRIO/PRXM spawn that is a LockedDoor /
      Pushable / Kakusu(218-family? verify obj ids at code time) /
      boss(ancestor 25) DISQUALIFIES (exit); item-type spawns are ALLOWED
      (the item rando owns them; _CAN_HAVE_* are hard-coded locals, the
      script takes only SCENE_NAME). **Group id** (:84-206) = the exit
      signature ("_Exits:" + per exit `_Exit<num>_Type<t>_Open<o>` over
      dl_exit_dirs x16, break at first undefined) + "---" + the
      path-conditions signature ("_Paths:" + each `_Path<i>_Conditions_ID`;
      under SceneRando_ItemPositioning_METHOD == 2 a 1-condition _Item
      path gets its `_Conditions_Type` re-written and `_None` skipped).
      ⚠ QUIRK: `_BRIGHTNESS_ID` (:207-226) is computed and NEVER used —
      dead code; brightness does NOT partition groups. Registration
      (:227-261): dm_scene_rando gains scene->_Group_ID/_Group_ID_Index,
      _Scene_Count/_Scene<n>_Scene_Name, _Group_ID_List, _Group_Count,
      per-group `_Group_ID_Index<i>_Scene_List`. **Generation**
      (Rando_randomize_scenes): per group with >1 scenes, shuffle the
      list against a copy -> `_SceneRando_Scene_Randomized<s1> = s2`;
      sets global.SceneRando_enabled + save_game_pref. **Runtime** = NINE
      uniform reads `scene_used = f.dm_rando[..+rm_name] ?? rm_name`:
      g_Room_Start:116 (tile file), g_Room_Start_1a:81 (SPAWN DATA — the
      swapped scene's enemies come along, unlike the quest-2 tile lane),
      p_Room_Start:5 + p_Room_Start_palette_rando:4 (palettes),
      go_spawn_priorities:5, set_pc_spawn_xy:10, scene_enter_add_tiles:27
      (skip authored tile-adds when swapped), TorchA_init2:16 (under
      `SceneRando_scene_brightness_control == 1`) + update_rm_brightness:2
      (dark-class follows the swap). Port seam = the SceneLoader
      tile-file pick + populate's spawn-source scene + palette keying +
      pc-spawn + brightness/torch gating.
- [x] S1-CODE (SHIPPED session 40h — thread (2) below is SUPERSEDED by
      the ADDENDUM box's merge model; everything else shipped as
      specced. See the 40h SHIP NOTE at the end of S1-VERIFY.):
      **CENSUS SHIPPED**: scripts/extract_scene_rando.py -> godot/data/
      scene_rando.json. Line-scans the 14 rm_data_init files in the
      RoomData_Create:944-987 call order with PERSISTENT instance state
      (area/rm_num/locals survive the chained MazIs files);
      `exit_name_<d><n>` are set_rm_data:364-383 precomputed instance
      vars (d = m/r/l/d/u -> slot base 0/16/32/64/128, NOT data_exit
      captures); `_dk_spawn_item*` = data_spawn returns w/ the per-room
      item ordinal (data_spawn:151-154; item objects = the 35 dm_ITEM
      registrations, g_Create:1311+); conditions are single string
      literals (GM dialect: `+` = AND-chain inside one condition,
      `|` = OR — "_JUMP+_FAIRY" is REAL, not a parse bug); eligibility
      replays data_scene_rando:3-142 (item objects always pass — every
      _CAN_HAVE_* is 1; ancestors of 198/213/98/25 disqualify;
      "_Encounter<hex>" set_rm_data element = enc scenes out; ancestry
      from extracted/meta/objects.json, index == GM id); group id
      replays :143-206 (exit sig over dirs [0,16,32,64,128] x16 w/
      break-at-gap from spawns.json type/open; path sig in authoring
      order; METHOD==2 (g_Create:102 constant) drops an _Item path when
      its distinct-conds list == ["_None"]). RESULT: 584 registration
      calls -> 493 eligible -> 118 groups -> 40 shuffle groups (>1)
      covering 415 scenes (biggest: the 154-scene plain-corridor
      group). Cross-area groups are REAL (e.g. _WestA_8 + _PalcB_C +
      _PalcF_D share the _GLOVE-path signature).
      **REMAINING (the port threads, all anchors verified 40f)**:
      (1) generator `randomize_scenes()` (Rando_randomize_scenes, 31
      lines: reseed; per group >1 shuffle vs copy ->
      `_SceneRando_Scene_Randomized<s1> = s2`, self-rows kept) + RandoData
      `scene_swap(rm)` (= val(rd(row), rm)) + settings `_Randomize_Scene`
      (randomize_file:51) + spine at :279 (between biomes and tilesets).
      NOT in debug_lane_settings (scene swaps would destabilize every
      other soak) — add a `--rando-scenes` boot flag that merges the key
      into the --rando-gen session settings (main:945-956 lane).
      (2) main SPAWN/TILE source thread (g_Room_Start:116 +
      g_Room_Start_1a:81): in _populate_spawns:4063-4075 source `entry`
      from src = scene_swap(current_room): tiles[rooms[src].tile]
      overridden by rooms[src].spawns (tile-match guard vs src's tile);
      the GM spawn datakeys `s_dk` (:4187) + consumed/dead keys use src
      (GM keys them by scene_used); GameObj.dungeon_scene (:4079)
      follows src's tile (the palette lane).
      (3) the FOUR build sites (`_swap(SceneLoader.build_scene(
      scenes[idx], current_room))` :1125/:3196 + the OW-enter + continue
      sites): build src's TILE (palettes ride the file, p_Room_Start:5
      free); `idx`/scenes[idx] stays HOST (music/backdrop/view are NOT
      in the nine scene_used reads — GM keeps the host's); dark class
      :1141 follows the SWAP (update_rm_brightness:2 IS in the nine).
      (4) entry landing (set_pc_spawn_xy:10): _exit_landing takes the
      SAME-SLOT exit of src (group exit signatures guarantee it exists).
      (5) scene_enter_add_tiles:27 skip = N/A port-side (authored
      tile-adds are baked into the tile JSONs at extraction — record
      dialect). (6) TorchA_init2:16 brightness-control gate rides the
      dark-class thread. Evidence print `RANDO scene <host> uses <src>
      (<tile>)` at build.
- [x] S1-CODE-ADDENDUM (session 40h LEADER READ-PASS — **CORRECTS
      thread (2) of the 40f box above**; the "entry from src / s_dk +
      consumed keys use src" model was WRONG — GM's swapped-room spawn
      build is a HOST+SRC MERGE, g_Room_Start_1.gml:26-165 whole-file
      read + 1a/1b/1c/1d + set_rm_data_1a:224-262 + data_path_
      conditions:75-79):
      **(A) The swapped branch** (g_Room_Start_1:26-32): per spawn type
      (_PRIO then _PRXM) call `g_Room_Start_1c(grid, TYPE, HOST, SRC)`:
      - **Pass 1 over SRC's rows** (1c:12-25): a row whose object passes
        `g_Room_Start_1b` — NOT an ancestor of Item(151)/Torch(218) AND
        ancestor of one of {Spawner_Boggnipp 119, SpDrA 123,
        Spawner_FallingBlock 130, SpawnerStab 133, ElevA 196, LoDoA 198,
        ReFaA 199, BlckB 204, SpikeTrap 205, Switch 210, PushA 213,
        Blooby 223, Eyenocc 224, SmasherTrap 226, Bagin01 45,
        Balshot01 47, Boggnipp01 49, MagnA 74, Snaraa 86} — spawns
        AS-IS via 1a with the SRC datakey and _SCENE_IS_RANDOMIZED=1
        (1a:37: NO item override, NO enemy swap; persistence/defeated
        keys = SRC datakey). ELSE a row passing `g_Room_Start_1d`
        (ancestor of {Enemy 24, Spawner 117, FiRoA 217, SpikeTrap 205})
        donates its datakey to the avail-POSITION list. Items/Torches
        pass neither — src items and torches do NOT spawn.
      - **Pass 2 over HOST's rows** (1c:28-95), `i <
        min(host_type_count, avail_size)`, paired BY INDEX i↔avail[i]
        (a non-1d host row is skipped but still consumes its index —
        replicate exactly): host identity obj+ver WITH the HOST-datakey
        enemy-rando override (1c:40-64), placed at avail[i]'s SRC x/y
        (1c:67-68); permission/respawn/defeated all keyed by the HOST
        datakey (1c:69-93).
      **(B) The item relocation block** (g_Room_Start_1:33-164): for
      each HOST item registration i in 1.._Item_Count (rm_name-keyed,
      data_spawn:151-156): position = the SRC item whose spawn-datakey
      `_Path_Conditions_ID` EQUALS the host item's (:61-87; the row is
      the "-"-joined concat of every conditions-id targeting that item
      ordinal, data_path_conditions:75-79); else the SRC
      `_Safe_Item_Position` row j == i or j == COUNT (last) (:88-106) —
      safe rows come from the authored `_Item_Position_Options` /
      `ItemPositions01` tile LAYER (set_rm_data_1a:224-262: tsrc 238 ->
      cond `_None`, tsrc 14 -> `_JUMP`; XC=(col+1)<<3, YC=(row+1)<<3;
      the layer survives 1:1 in godot/data/rm_tile_data JSONs); else
      x/y stay 0. Identity = the host item WITH its HOST-keyed
      `_Item_ID_Randomized` override (:113-135 — item rando APPLIES in
      swapped rooms). Row appended to the PRIO grid with the HOST
      datakey (:143-160).
      **(C) Port data prerequisites** (extract_scene_rando.py
      extension; groups/eligible stay byte-identical): `class_b` +
      `class_d` object-id/name sets by ancestry replay; per-eligible-
      scene `items` = [{ord, cond}] (authoring order, the "-"-join
      dialect); per-scene `safe_pos` = [[x, y, cond]...] from the
      rm_tile_data layer scan (GM decode: (raw-1) & 0x3FFFFFFF, abs,
      & 255 in {238, 14}), scene-keyed via its tile file.
      **(D) Port runtime notes**: the settings gate lives INSIDE
      `RandoData.scene_swap` (GM global.SceneRando_enabled =
      `_Randomize_Scene`, g_Room_Start:114 + randomize_file:51; port =
      SaveGame.setting, the 40g idiom); the merge implements as STATIC
      PURE functions on main (probe-pinnable, the 40g
      warp_credit_token pattern) + thin populate wiring with per-row
      persistence keys (src|src-ordinal for pass-1 rows, host|host-
      ordinal for pass-2/item rows — s_dk ordinals stay AUTHORED
      per-source-scene, never merged-list positions);
      GameObj.dungeon_scene (main:4180) follows SRC's tile while
      Player.current_dungeon (:4197) stays HOST (GM dungeon_num is
      rm_name-derived, g_Room_Start:120); `_exit_landing` takes
      spawn_x/spawn_y from SRC's same-num exit (exit LIST + types stay
      HOST — GM Exit rows are rm_name-keyed; only set_pc_spawn_xy:10
      reads scene_used); dark class main:1146 keys by SRC's tile;
      music/backdrop/label/area_prefix stay HOST (verified: not in the
      nine scene_used reads); explored/pause-map stays HOST (update_
      explored_data is NOT one of the nine — the 40g `_Scene_Name`
      lane is a different system). Anchors re-verified 40h: build
      sites main:1130/:1804/:2462/:3285, spawn source :4164-4176,
      s_dk :4288, --rando-gen lane :950-961 (the flag scans
      OS.get_cmdline_args inside that branch = order-independent).
- [x] S1-VERIFY: pins (census counts 584/493/118/40, a known group
      membership pin, generator determinism + permutation-within-group,
      scene_swap identity when off, merge-function pins: 1b/1d
      classification, index pairing + min cap, item cond-match +
      safe-pos fallback, a LIVE build pin: host room built with src's
      tile source-ids + the merged spawn set); suite 7/7; soaks: a
      swapped pair under --rando-gen=<seed> --rando-scenes, a
      --rando-gen run WITHOUT the flag (zero RANDO scene lines — the
      dev-lane isolation), a vanilla regression; export;
      docs; CAMPAIGN WRAP (DEFERRED :518 umbrella + :546 OW-TSRC half
      close here + HANDOFF/memory/#207 + the standing USER-DECISION
      row: UI exposure of `_Randomize_Scene` /
      `_Randomize_Overworld_Biome`).

      **SHIP NOTE (session 40h, 2026-07-18)** — S6b SHIPPED end-to-end;
      2 sequential Opus implementation agents, every diff
      leader-reviewed vs the GML, suite re-run by the leader after each
      merge (7/7 zero SCRIPT ERROR x3 runs) + leader soaks + export.
      - Agent A: extract_scene_rando.py extension (class_b 27 ids /
        class_d 116 / items 125 scenes / safe_pos 487 scenes;
        groups+eligible BYTE-IDENTICAL diff-gate) + rando_gen
        `randomize_scenes()` + spine + `RandoData.scene_swap` +
        `--rando-scenes`; 10 r5s_ pins in probe_services.
      - Agent B: the four build sites via `_build_tile_for_room()`
        (evidence print), dark class via `_swapped_tile()`, the
        populate MERGE as static pure funcs (scene_annotate/
        scene_class/scene_merge_type/scene_merge_enemies/
        scene_merge_items + _item_entries) wired with per-row
        `_pr/_pi/_ovr/_sdk`, record_kill room override
        (GameObj.persist_room; Tyell + ShadowLonk call sites),
        `_prxm_alive` re-keyed `pr|pi`, dungeon_scene follows src /
        current_dungeon stays host, `_landing_exit()` same-num src
        landing; 14 r5s_ pins in probe_palace.
      - RECORDED DIALECTS/DEVIATIONS: the flag reads
        OS.get_cmdline_user_args (main's real arg loop — plan D's
        get_cmdline_args was wrong); GM's SceneRando_enabled global
        pref not persisted (the gate lives in scene_swap via
        SaveGame.setting, absent = OFF); items/safe_pos json omit
        zero-entry scenes; item detection = the baked 35-id
        SCENE_ITEM_IDS dm_ITEM set (name-prefix "Itm" is WRONG —
        ItmK0-5/ItmKA/ItmD8 aren't registered); agent B's report
        misfiled LoDoA(198)/PushA(213) as "neither-class" — they ARE
        class_b in json+GML, moot because eligibility (DISQ 198/213/
        98/25) keeps them out of every shuffle group.
      - Leader soak evidence: `RANDO scene _PalcA_10 uses _PalcG_8
        (PalcG_005)` under --rando-gen=777 --rando-scenes; 0 scene
        lines without the flag; 0 RANDO lines vanilla. Export 40h
        exit 0. Slot sidecars restored (0 scene rows).

## S2 — Overworld biomes (Rando_randomize_overworld_biomes, 60 lines)

- [x] S2-READ (session 40f — COMPLETE): **Census** — biomes register
      via Overworld_init_data_biome (38 lines; args = BIOME, TSRC_DATA
      members string, IS_RANDO, then Special/Primary/Secondary/Tertiary
      w/ -1 = skip) from Overworld_Create:274-288, page `_TS1` =
      TILESET1_TS_IDX << 8 (= the static OW sheet's dl_tileset index 4
      -> $0400; port ow_tsrc.json bakes the same [tile, tset] split).
      Eight biomes in order: _FIELD(mem 32-35; Sp 35, P 32),
      _DESER(36-38+213; Sp 37, P 36, S 38), _BEACH(64-67; Sp 67, P 65,
      S 64), _FORES(48-51; P 48), _SWAMP(56-59; Sp 57, P 56),
      _CEMET(44-47; Sp 45, P 44, S 46, T 47), _VOLCA(40; P 40),
      _PATH_(240+212; IS_RANDO 0 -> excluded). **Generation**
      (Rando_randomize_overworld_biomes, 60 lines): pref latch
      `can_rando_ow_tsrc = WILL` + save_game_pref (`_Rando_Overworld_
      TSRC`); reseed; A = opt-in biomes in Biome_dm order, B = shuffled
      copy; per pair a->b (descending, b must have a Primary): for each
      of a's P/S/T/Special rows -> map[hex_str(a_val)] = b's same tier
      ?? b's Primary; row `_Overworld_TSRC_Randomized` =
      json_encode(map) (hex-string keys -> int full values).
      **Runtime** — THREE remap sites, identical idiom (`if active &&
      map has hex_str(cell): cell = (val >> 2) << 2` — low-2 variant
      bits masked, page bits survive): Overworld_refresh_tiles:40-47
      (DRAW), enc_spawn_update:37-44 + enc_inst_update:159-166
      (encounter biome typing). RandoTSRC_active = pref && map
      non-empty (Overworld_Step:2); file_load:138-143 populates
      dm_Rando_TSRC; room-15 (title backdrop) clears it. ⚠ QUIRKS
      (GM-exact, keep): only TIER-row TSRCs remap — member variants
      (33/34, 49-51, 58/59, 66, 213) stay original-biome patchwork;
      walkability + swamp-slow read the RAW grid (a displaced swamp
      still slows; port `_swamp()`/ow_solid untouched ✓); the in-game
      OptionsMenu RandoOptions toggle (option_is_avail:134, avail when
      map non-empty) rides the port's PARKED "RANDO OPTIONS" page.
      **Port seams**: draw = SceneLoader._add_ow_tsrc_layer (the
      full-grid overlay covers main1 everywhere -> remapping it alone
      is visually complete); encounters = main._ow_biome (3 callers,
      all encounter lanes); row = a plain overlay string row (generic
      lane; no current port writer/reader — DEFERRED:546's OW half).
- [x] S2-CODE (SHIPPED session 40f): `OW_TS1`/`OW_BIOMES` consts +
      `randomize_overworld_biomes()` in rando_gen.gd (census verbatim;
      P/S/T/Special write order w/ b-Primary defaults; row =
      JSON.stringify of the hex->int map; evidence print `RANDO biome
      a -> b art`); `overworld_biome_on` + apply_settings
      `_Randomize_Overworld_Biome` + debug-lane row + spine call at the
      GM :278 position (before tilesets); RandoData `ow_tsrc_map()`
      (cached JSON parse of the overlay row) + `ow_tsrc_remap(full)`
      (the shared `(val >> 2) << 2` idiom, -1 = no remap) + cache reset
      in clear(); consumers: SceneLoader._add_ow_tsrc_layer per-cell
      remap (DRAW lane; `RANDO ow biomes: N tsrc remaps active` print)
      + main._ow_biome remap-before-classify (encounter typing).
      Recorded deviations: GM's `can_rando_ow_tsrc` global pref + its
      OptionsMenu toggle + the room-15 title clear ride the port's
      PARKED "RANDO OPTIONS" page (port gates by row presence); the
      title screen has no OW tsrc layer port-side.
- [x] S2-VERIFY (session 40f): 7 r5o_ pins (census shape, 16-key
      $C0FFEE map hand-verified vs the tier rules incl. b-Primary
      defaults + tier matching, determinism, remap mask math + the
      variant-stays quirk, LIVE loader pin: a FIELD-primary OW cell
      draws FORES art under the $C0FFEE row, off = identity); suite
      7/7 zero SCRIPT ERROR; soak `--rando-gen=777 --overworld --play`:
      generation prints both quests' pairings + `RANDO ow biomes: 16
      tsrc remaps active` on the live OW build. ⚠ pre-existing find:
      the `--overworld` debug boot OOBs in main._spawn_player:3482
      (fires WITHOUT rando too — side-scroll spawn runs against the OW
      grid; DEFERRED note, not S6's). Export + docs ride the S6 wrap.

## S3 — Dungeon tilesets (Rando_randomize_dungeon_tilesets, 735 lines)

- [x] S3-READ (session 40b — COMPLETE, full 735-line read + io + census):
      **Head (:1-54)**: dl_list1 = the 7 canonical bg ids {15..21} =
      ts_DungeonA01..G01; dl_list2 = copy + {23..30} (ts_DungeonAlt01..08)
      + {6} (ts_Cave01) = 16-entry pool. Custom hook (:24-46): g_Create
      :707-748 scans a user PNG folder into g.dm_tileset
      `_User_Custom_Dungeon_Tileset_<i>_Asset` rows (FILE-SYSTEM mod
      lane, no shipped assets/UI -> port SKIPS, DEFERRED row); when
      present: shuffle dl_list2, dl_list3 = customs + first (7-count)
      entries, replaces dl_list2. Then ds_list_shuffle(dl_list2) and,
      for i = 6..0 DESCENDING: sidecar[`_Rando_Tileset_` +
      background_get_name(dl_list1[i])] = dl_list2[i] (an INT bg id).
      :1-2 sets global.RandoDungeonTilesets_enabled =
      DungeonTileset_WILL_RANDOMIZE (settings row
      `_Randomize_Dungeon_Tileset_`, Rando_randomize_file:54) +
      save_game_pref (`_Rando_Dungeon_Tileset_` row, save_game_pref:29 /
      load_game_pref:131; g_Create:100 default 0). :3 reseeds
      random_set_seed(Rando_SEED) — ONE stream for the whole script
      (head + both wall passes, no re-reseed between).
      **Wall-style frame (:55-89)**: runs if WallStyle01Tiles_MAIN ||
      02 (BOTH constant 1, g_Create:106-107 — NOT prefs-persisted).
      _TEXTURE_IDX = irandom(4); _TS_OFFSET = 48*_TEXTURE_IDX
      (WallStyle01_dm `_Textures_Offset`); _TS_IDX = index of bg 36
      (ts_WallStyle01_01) in g.dl_tileset << 8; _TSRC_DEF = 8. Class
      lists (shared w/ runtime census, VERBATIM): CORNER_TL
      {0,4,76,78,96,100} TR {3,7,77,79,99,103} BL {48,52,112,116,124,
      126} BR {51,55,115,119,125,127}; SIDE_T {1,2,5,6,64,65,97,98,101,
      102,104,105} B {49,50,53,54,82,83,113,114,117,118,120,121} L {16,
      20,32,36,68,84,92,94,106,108,110,122} R {19,23,35,39,71,87,93,95,
      107,109,111,123}; FILL = 60 ids (:84-89). Wall-type codes: TL=10
      TR=9 BL=6 BR=5 T=8 B=4 L=2 R=1 FILL=16 (bitfield: 1=R 2=L 4=B
      8=T).
      **Style-01 pass (:90-360)**: fires when WallStyle01Tiles_MAIN &&
      irandom(16) < 7 (16 = pool size, 7 = canonical count -> 7/17
      chance); picks ONE random area from the 7 _Palc[A-G]_ (removed
      from the list so style-02 can't reuse it). Per file _i 0..255
      (`<Area>_NNN` zero-padded 3): wall grid from the
      dm_scene_wall_data `_Wall_Part_Data` cache if present, else PARSE
      the tile file `rm_tile_data/<Palc?>/<file>.json` from disk
      (missing file -> continue, NO RNG consumed): find the tileset
      whose "source" contains the area's canonical ts name, scan every
      layer whose name contains `FGWALL01_01`, classify matching-ts
      TSRCs into the wall-type grid + write marker
      `_WallStyle01<file><FULL layer name>` = 1 into the SIDECAR map
      (:250; inert at runtime — the consumer checks the RUNTIME census
      copy). Synthesis (:261-357) over the FGWALL bounds
      (`<file>_FGWALL_Clm_XL/_XR/_Row_YT/_YB` from dm_scene_wall_data;
      val defaults 0/w/0/h): per untaken wall cell: shape = "S" unless
      irandom(15) (15/16) tries "H" (irandom(1) coin + right-neighbour
      eligible) else "V" (down-neighbour eligible); base len 1 (S) / 2
      (H,V) + irandom(up-to-2 more eligible cells) -> pieces 1-4 long;
      per piece cell m: section "0"/"1"/"2" (first/mid/last), tsrc =
      WallStyle01_dm[`_TSRC_Shape<S|H|V>_Tile<sec>_Wall<hex(type)>`]
      (default 8) + _TS_OFFSET, grid cell = _TS_IDX | tsrc. Rows:
      sidecar[`_WallStyle01<file>`] = ds_grid_write(grid) (:357).
      **Style-02 pass (:361-710)**: same gate odds + pulls a SECOND
      area (from the remaining 6); same census; synthesis = RECTANGULAR
      blocks: dims irandom(3)+2 each (2-5), then measure two greedy
      candidate rects (cols-first vs rows-first, extension stops at
      grid edge / non-wall / taken / L-edge flag &2 (cols) / T-edge
      flag &8 (rows)) and keep the LARGER area; per cell part_num =
      edge mask (1=R 2=L 4=B 8=T, 0=single, 3/12=thin-mid, 16=interior,
      corners 5/6/9/10), key `_TSRC[_Thin]_Part<hex>_Wall<hex(type)>` ->
      WallStyle02_dm value (PRE-PACKED (dl_tileset idx << 8)|tsrc over
      bgs 12/13/14/35 = ts_Man_made_6a/7a/8a_WRB/HMS +
      ts_SolidColors01_8x8; tile_data_init:727-795, ~64 rows; missing
      key -> val 0 -> cell stays unstyled). Rows: `_WallStyle02<file>`
      grids. WallStyle01_dm table = tile_data_init:796-837 (~42 rows +
      `_Tileset_01` 36 + `_Textures_Offset` 48).
      **Sidecar io**: Rando_randomize_file:23 creates the map, :84-87
      writes json_encode(WHOLE map) to
      `<prefix>_RandoDungeonTilesetData.txt` — ⚠ NOT quest-merged: the
      file is REWRITTEN per generation run -> the LAST quest generated
      owns the tileset sidecar (q2 seed = q1^$FFFFFFFF -> its rows
      differ). file_save:23-29 blanks it on file-eliminate. file_load
      :79-95 loads it into **f.dm_rando_dungeon_tileset — a SEPARATE
      map, NOT merged into f.dm_rando** (⚠ CORRECTS the session-40
      note); :96-99 also ds_map_read's a `_Randomized_Tiles01` sub-map
      into global.dm_randomized_tiles01 — NO writer exists anywhere =
      a hand-edit/mod hook, AND its consumer lane is HARD-DISABLED
      (scene_enter_add_tiles:39 `_CAN_USE_RANDOMIZED_TILES = 0;`
      unconditional) -> dev/cut, port owes nothing (row below).
      **Consumer census (COMPLETE)**: (1) scene_enter_add_tiles:393 —
      THE tileset swap: only when g.dungeon_num && the bank name
      contains "_Dungeon": `_ts = val(f.dm_rando_dungeon_tileset
      ["_Rando_Tileset_"+name], _ts)` (bank-name-based -> the port can
      swap per-BANK, equivalent). Precedes it (:362-390): the
      _IS_RANDOMIZED_SCENE canonical-area remap (S1-dev + S4b's
      `_Boss_Scene_Name<rm>_Normal` read at :34 — S4 scope). (2)
      scene_enter_add_tiles:106-125 + :346-361 — wall grids:
      ds_grid_read from sidecar keys `_WallStyle01/02<Tile_File_Name>`;
      per painted tile in a layer whose marker
      `_WallStyle01<file><layer>` exists in the RUNTIME census
      (global.dm_scene_wall_data), a nonzero grid cell REPLACES the
      tile: ts = g.dl_tileset[(cell>>8)&255], tsrc = cell&255, scales
      forced 1. (3) :440-456 — the existing 72/168 brick-checker adjust
      + :457-460 ceiling-bottom list apply to the WHOLE pool incl. Alt
      ids + 6 (list :440). (4) :462-505 — DropSpawner_dm source-tile
      capture FOLLOWS the swapped ts (ts 8 lane + pool-ids 224-227
      lane; feeds the deferred drip-source overdraw). (5)
      Spawner_Drop_init2:60-63 — ⚠ GM DEAD READ: swaps its overdraw
      tileset via **f.dm_rando** where `_Rando_Tileset_` rows NEVER
      land -> always default = in GM the drip-source overdraw does NOT
      follow the swap (behavior-exact: keep dead; the overdraw itself
      is already a DEFERRED cosmetic row). (6) set_rm_data_1a:83-266 —
      the RUNTIME census (per room-data init, area files call it):
      same class lists, writes the wall grid cache
      (`<file>_Wall_Part_Data`, :266), the FGWALL bounds (:201-219)
      and the per-layer markers (:198-199) into
      global.dm_scene_wall_data (persisted in the GM room-data cache,
      RoomData_Create:30/:1125 — the GENERATOR also reads it as a
      cache, but at FileSelect-time generation the cache is empty ->
      always the disk parse; extractor pre-classification = exactly
      that parse). (7) prefs/UI: OptionsMenu RandoOptions toggle
      (dev page — port row = the existing DEFERRED:563 user decision);
      g_Game_End/f_Game_End teardown. **Port surfaces confirmed**: all
      16 pool PNGs + ts_WallStyle01_01 + the 3 Man_made sheets +
      ts_SolidColors01_8x8 ship in godot/assets/tilesets; TileDB
      resolves banks BY NAME (scene_loader _build_from_map banks ->
      TileDB.resolve) -> the swap = a bank-name indirection;
      RandoData.tileset already loads the sidecar (rando_data.gd:89-93);
      rando_gen.gd:1858 stubs the sidecar write ("{}").
- [x] S3-CODE — **SHIPPED session 40c (2026-07-18)**: (a)
      `scripts/extract_wall_data.py` -> `data/wall_data.json` (191
      files w/ wall data: PalcA 18 / B 21 / C 17 / D 18 / E 25 / F 30 /
      G 62; ~1.0 MB base64 grids; all 3,467 tileset refs verified
      256-aligned = GM's list-index gid shortcut is sound). (b)
      rando_gen.gd: `dungeon_tileset_on` field + apply_settings +
      debug_lane_settings row; `TS_POOL_*`/`BG_TS_NAME`/`WALL1_TSRC`
      (42 rows)/`WALL2_TSRC` (~64 rows, sheets re-keyed 0/1/2 =
      Man_made_6a/7a/8a; bg 35 SolidColors registered-but-unused in GM,
      dropped)/`wall_db()` loader; `randomize_dungeon_tilesets()` +
      `_wall_style1/_wall_style2/_ws2_part` (one RNG stream, GM-true);
      spine call after palettes (:280); `generate_for_slot` writes the
      REAL sidecar (last-quest-wins) replacing the R1 "{}" stub. (c)
      rando_data.gd: `dungeon_tilesets_active` (row presence),
      `dungeon_tileset_swap` (GM INT ids via BG_TS_NAME + port
      name-rows), `wall_style_grid` (port dict dialect only),
      `wall_style_marker`. (d) scene_loader.gd: `build_scene` threads
      the tile FILE name; `_build_from_map` bank-name swap ("Palc"
      dungeon proxy + "_Dungeon" name check, per-BANK == GM per-tile)
      + per-layer marker pick (style 1 before 2) + `_paint_layer`
      wall_override branch (cell = (sheet<<8)|tsrc, scales forced 1);
      evidence prints `RANDO tileset swap` / `RANDO wall-style`. (e)
      no new UI — the R6a "SHUFFLE DUNGEON GRAPHICS" row now feeds
      generation. Deviations -> DEFERRED "R5 S3 residue" (custom-PNG
      hook, `_Randomized_Tiles01` dead lane, GM grid-string dialect,
      the pre-existing 72/168 brick-checker gap) + the Spawner_Drop
      _init2 dead-read note on the overdraw row.
      palace tile file (the port keeps the SAME TMX JSONs under
      godot/data/<Palc?>/): wall-type grid (GM class lists verbatim),
      FGWALL bounds, the FGWALL01_01 layer names (full strings, marker
      keys need them), w/h — the set_rm_data_1a:83-266 parse done
      offline. (b) rando_gen.gd: `randomize_dungeon_tilesets()` phase —
      _srand once; pool shuffle -> `_Rando_Tileset_<name>` INT rows
      (GM shape); the two style passes over wall_data.json in file
      order 0..255 (missing = skip, no RNG), grids in a port dialect
      {"w","h","sheets":[names],"cells":[...]} (GM's ds_grid_write
      string dialect NOT parsed — port-local seeds ruling; recorded
      deviation) + marker rows; both WallStyle TSRC tables ported as
      consts (tile_data_init:727-837); generate_for_slot writes the
      REAL map (last-quest-wins, GM-true) replacing the "{}" stub.
      (c) RandoData: `dungeon_tileset_swap(ts_name) -> String`
      (INT-id GM rows accepted via a BG_ID->name table, port
      name-rows too), `wall_style_grid(style,file)`,
      `wall_style_marker(style,file,layer)`, enabled-gate mirroring
      the R1 row-presence idiom. (d) SceneLoader: bank-name swap
      (dungeon scenes only, name contains "_Dungeon") + the per-cell
      wall-grid override in the paint loop (marker-gated per layer,
      scales forced 1). (e) UI: no new rows — the R6a "SHUFFLE DUNGEON
      GRAPHICS" row now feeds generation.
- [x] S3-VERIFY — **session 40c**: 14 r5t_ pins appended to
      probe_services (swap/marker/grid/active API + GM-string-dialect
      refusal + clear() leak-free; _ws2_part full mask table; style-01
      fixture synthesis [12-cell wall block, all wall cells restyled
      into the 48-offset bank window, non-wall zero] + determinism;
      style-02 fixture [values from the WALL2 table only, sheets 0..2];
      head 7 DISTINCT picks from the 16-pool + phase determinism;
      generate_for_slot real-sidecar round-trip; LIVE loader pin:
      PalcA_016 rebuilt with A01->Cave01 = Cave source-id cells
      painted). Suite 7/7 zero SCRIPT ERROR (direct runner). Soaks:
      PalcA_016 under --rando-gen=777 (`RANDO tileset swap PalcA_016:
      ts_DungeonA01 -> ts_DungeonF01` + B01->Alt01); PalcF_000 (seed
      777's q2 fired the style-02 pass on PalcF, 30 grids + 30 markers
      in the sidecar — `RANDO wall-style 2 layer 'BG0201,
      STRUCTURE_FGWALL01_01' (PalcF_000)` live); vanilla PalcA_016 =
      ZERO rando lines (inert without an overlay). Soak sidecars
      cleaned. --headless --import run (wall_data.json registered);
      build re-exported 2026-07-18 02:20 (348,467,928 bytes). DEFERRED
      rows landed (see S3-CODE).

## S4 — Dungeon locations + boss (Rando_generate :363-~830)

- [x] S4-READ (session 40d, 2026-07-18 — full :363-838 + consumer
      census + port seams): **S4a locations (:363-568)**: reseed :376;
      dl_list1 = the 7 _Palc[A-G]_ areas (PalcH cased in the switches
      but NOT in the list), dl_list2 = shuffled copy; per pair
      (area1 canonical, area2 shuffled): rows `_Dungeon_Rando<name2>A
      = name1` + `_Dungeon_Rando<name1>B = name2` (into the MAIN
      overlay dm_save_data, not the tileset sidecar); when area1 !=
      area2: per area2 room (0..255 w/ `_Rm_Num_Game`):
      `<rm>_Dungeon_Name = name1` / `<rm>_Dungeon_Entrance` (= dm_rm
      [get_dk_dungeon_entrance(num2)] = "_Dungeon_Entrance"+hex(num2))
      / `<rm>_OWRC = owrc1`; the OW rewire (:495-509): per dir bit
      1<<j, if BOTH owrc1's and owrc2's cells author a
      `<hex owrc><hex bit>_Exit` row, write owrc1's row = owrc2's
      entrance exit — **at the ^12-FLIPPED bit when bit & 12**
      (vertical entry dirs swap); per `<area2>_Entrance<j>` exit
      (:510-537; the dm_rm census is BUILT by data_exit:106-112 — any
      exit of a dungeon area whose goto leaves the area, incl. goto-OW)
      write `<exit>_goto_reen = "_OvrwA_" + hex(owrc1)` +
      `<exit>_OWRC = owrc1` unless `_Rando_Safe` — ⚠ **`_Rando_Safe`
      is AUTHORED NOWHERE** (zero writers in the codebase) = the skip
      NEVER fires (a `_Luck`-class quirk; port drops the check,
      recorded).
      **SUPERSEDED 2026-12-24: `rm_data_init_Palc_G.gml:1412` sets it on `_PalcG_3600`, so
      the way out of the end game is never moved.**
      GP special (:538-548): when area1 holds the GP
      location, cross-wire area2's `_Boss_Dungeon_Exit_Name` exit
      with GP's boss-exit goto target (bidirectional goto_reen).
      **S4b boss (:569-838)**: reseed :582; b = the 6 non-GP names,
      a[i] = val(sd `_Dungeon_Rando<b>A`, b) (chains on S4a; identity
      standalone), c = shuffled b-copy; per i with c_scene != b_scene:
      the three boss-row families are authored UNIFORMLY per palace
      (boss scene = the crystal room — PalcA_0D / PalcB_14 / PalcC_0E
      / PalcD_0D / PalcE_06 / PalcF_16 [+ GP _PalcG_36, Dragmire
      _PalcH_1C]; `<x>_Boss_Scene_Entrance_Exit` = its EXL0 exit
      "<scene>20", `_Boss_Dungeon_Exit_Name<x>` = its EXR0 exit
      "<scene>10" — EXR0=16 / EXL0=32, RoomData_Create:357-373).
      Rows: identity for c_scene (`_Dungeon_Num`/`_Dungeon_Area`/
      `_Scene_Name`/`_Map_Area_Name`/`_Dungeon_Entrance` = b's,
      `_OWRC` = a's — overlay-beats-static via the val chain
      :664/:705/:746), the reverse-lookup pair `_Boss_Scene_Name<b>_
      Randomized = c` / `_Boss_Scene_Name<c>_Normal = b`,
      `_Dungeon<hex c_num>_Dungeon_Num = b_num`, the exit splices
      (`<c_ex1a>_goto_reen = a_ex1b` + reverse — with the _OvrwA_
      branch :771-776 writing `<c_ex1a>_OWRC` INSTEAD of the reverse
      when a's boss exit led to OW [authored goto 0 ->
      data_exit:96-104 derives `_OvrwA_<OWRC_NO_EXIT_DATA>` =
      North-Palace cell +16, Overworld_init_data:50];
      `<c_ex2a>_goto_reen = b_ex2b` + reverse), `<c>_Music =
      dm_rm[<b>_Music]`, `<c>_Palette` (b's file's authored BGR) and
      the `_Palette_Rando<b>` -> `<c>` re-key (TWO-PASS via a stash
      map :789-794/:819-827 so in-loop reads see pre-shuffle rows);
      `_dm_music` (:593) is created and NEVER used — dead.
      **CONSUMER CENSUS (complete; the f.dm_rando val idiom)**:
      LIVE = `hex(owrc)hex(dir)_Exit` (update_change_room_1a:26-28 —
      OW hole entry keyed by pc_dir), `<exit>_goto_reen`
      (Exit_construct:7 — every splice), `<exit>_OWRC`
      (update_change_room_1a:78-79 — the OW return cell),
      `<rm>_Dungeon_Num` (g_Room_Start:120, HUD_Step:40,
      PauseMenu_update:55 + PauseMenu_draw_map_dungeon:3,
      CrystalHolder_init2:3, Spawner_Drop_init2:32,
      update_explored_data:14), `<rm>_Dungeon_Entrance`
      (get_continue_reen:13), `<rm>_Scene_Name`
      (update_explored_data:12), `<rm>_Map_Area_Name`
      (PauseMenu_update:70), `<rm>_Music` (Audio_Room_Start:27),
      `<rm>_OWRC` (PauseMenu_udp:140 map cursor +
      Overworld_Room_Start:133/:187), `_Boss_Scene_Name<rm>_Normal`
      (scene_enter_add_tiles:34 -> the :362-390 canonical-area tile
      RESKIN — found by the S3 census), `_Palette_Rando<rm>`
      (p_Room_Start_palette_rando:12 — the port's
      apply_palette_rando consumes it FREE), `_Dungeon_Rando<name>A`
      (the SOLVER: Rando_is_qual_location + can_reach_CrystalHolder +
      can_get_inside_P7 — the port's generated rando_qual.gd already
      carries all 76 reads = generation-side reachability FREE).
      **WRITE-ONLY in GM 1.7.12 (zero runtime readers each)**:
      `_Overworld_Dungeon_Name`, the per-room `_Dungeon_Name` rows
      (only "reader" = the DEAD Rando_randomize_items_2),
      `_Boss_Scene_Name<b>_Randomized`, `<c>_Palette`,
      `_Dungeon<n>_Dungeon_Num`. **PORT SEAMS**: _travel_commit:3103
      (goto resolve; an "_OvrwA_"-valued overlay -> the OW branch),
      _travel_to_ow:2406-2440 (return-cell resolve -> the
      `<exit>_OWRC` read), _check_ow_exits:2317-2331 (ow_world
      access_rm/access_room per dir slot = GM's `_Exit` rows; overlay
      override + the exit->room lookup helper :3032),
      populate:4035-4037 (dungeon_num derived from the scene letter ->
      overlay override; HUD/pause/crystal all read
      Player.current_dungeon), the explored recorder + pause map +
      _room_theme + continue lanes, and SceneLoader (the reskin needs
      the ROOM name threaded into _build_from_map — S3 threaded only
      the tile-file name). **PORT DATA**: spawn_db rooms/exits carry
      GM-shape names (area+hex(rm)+hex(num); room keys are
      NON-PADDED hex, e.g. `_PalcA_D`), ow_world.json has the 8
      palace cells w/ per-slot access arrays (palace owrc = derived
      from the cell key col,row), and the boss table above bakes as a
      cited const. The port's boss-exit gotos were extracted as "OW"
      (the derived `_OvrwA_<sentinel>` collapsed) — the port lands
      those exits via its own return-cell lane = recorded dialect.
- [x] S4-CODE — **SHIPPED session 40d (2026-07-18)**: (a) rando_gen.gd `randomize_dungeon_locations()` +
      `randomize_dungeon_boss()` (GM row set incl. the write-only
      rows for GM shape EXCEPT `<c>_Palette` — needs the
      authored-palette table, write-only, skipped w/ record;
      `_Rando_Safe` check dropped, SUPERSEDED 2026-12-24, see above); a DUNGEONS const table
      (name/num/area/owrc-source/boss scene); spine calls in GM
      order; debug_lane_settings += the two toggles (the R6a UI rows
      already write them). (b) main.gd consumer threads: goto_reen
      override (+ the _OvrwA_ -> OW branch), `<exit>_OWRC`
      return-cell override, the OW-entry `_Exit` override (+
      exit->room), dungeon_num override at populate, `_Music` at
      _room_theme, `_Map_Area_Name`/`<rm>_OWRC`/explored
      (`_Scene_Name` + `_Dungeon_Num`) + continue `_Dungeon_Entrance`
      overlay reads at their port sites. (c) scene_loader.gd: thread
      the ROOM name; `_Boss_Scene_Name<room>_Normal` ->
      canonical-area bank remap BEFORE the S3 swap (:362-394 order).
- [x] S4-VERIFY — **session 40d**: 14 r5d_ pins in probe_services
      (hex_even; the 7 palace cells from ow_world [Parapa owrc $3C64];
      the 7-row A-permutation + determinism; a displaced pair's
      per-room `_OWRC`/`_Dungeon_Name` rows; the OW rewire bits incl.
      the ^12 vertical flip [bit 08 row = slot-2 exit]; the interior
      entrance `_OvrwA_` goto_reen + `_OWRC` rewrites; the boss a/b/c
      chain [`_Normal` reverse + b's num + `_Scene_Name`], the boss-exit
      _OvrwA_/OWRC splice branch, the bidirectional arena-entrance
      splice, the `_Music` row; LIVE loader pin: PalcA's arena rebuilt
      with ts_DungeonB01 cells under an injected `_Normal` row). Suite
      7/7 zero SCRIPT ERROR. Soaks: PalcB_016 under --rando-gen=777 =
      `RANDO boss reskin _PalcB_14: banks -> ts_DungeonD01 (host
      _PalcD_D)` live (and the S3 swap correctly no-ops there — that
      seed's q2 tileset map sends D01 to itself); overlay row count
      5602 -> 6147; vanilla boot = zero rando lines. Sidecars cleaned;
      build re-exported 2026-07-18 02:58 (348,480,344 bytes). The OW
      walk-through lane (enter a shuffled hole -> the right palace ->
      exit to the right cell) is print-instrumented (`RANDO ow-enter` /
      `RANDO exit` / `RANDO ow-return`) and rides the next BRIDGE
      session's seed walk (the #201/#203 pattern). RESIDUE (DEFERRED
      rows): pause-map `_Map_Area_Name`/`<rm>_OWRC` cursor + explored
      `_Scene_Name` threads not wired (menu-level; rows generate);
      `<c>_Palette` skipped (write-only in GM).

## S5 — Town locations (Rando_randomize_town_locations, 553 lines)

- [x] S5-READ (sessions 40d + 40e — COMPLETE): reseed :19; the 8-town
      list (NO _Bulblin); pairs -> `_Town_Rando<t2>A = t1` / `<t1>B = t2`
      (:48-49); owrc1/owrc2 = g.OWRC_TOWN_*1 (Overworld_init_data:25-34
      <- the OW data file's `_OWRC_<town>01` rows; the "02" variants
      unused by the generator); `_map_area_name1/2` (:124-125) dead
      locals. WIRING (all rows -> dm_save_data = the PORT overlay):
      (1) FASTTRAVEL (:126-186): reads t1's `_FastTravel_ExitB` (1b) +
      t2's `_ExitA` (2a). 2a defined & 1b defined -> `2a_goto_reen=1b`,
      `1b_goto_reen=2a`, `2a_Open=1`; 2a defined & 1b undefined ->
      `2a_Open=0` (New/Old-Kasuto have no B basement). (2) BACKSIDE
      (:187-361): needs ALL EIGHT rows (A-D both towns); shape
      `_val1 = !isVal(1d, 1b, 1c)` (isVal = membership: D distinct from
      B/C = the Ruto/Nabooru branched shape); `_val1 != _val2` -> street
      FILE swap on 2b's room: base = current `_FileName_Quest01`
      quest-overridden by `_FileName_Quest<NN>` (STATIC dm_rm reads);
      new file = _val1 ? "TownA_086" : "TownA_066" refined by the switch
      (064->065 when _val1 / 065->064 when !_val1 / 089->086 when _val1 /
      086->069 when !_val1 / 066->086, 069->086 when _val1); row =
      `<rm2b>_FileName_Quest<NN>`. If _val1: dir splice — `_dir1/2` =
      slot dir nibble (2nd-to-last char) of 1d/2c; `_dir1 & 3 &&
      _dir1 == _dir2` -> 4-way (2a<->2c + 2b<->1d) else 2c<->1d; either
      way `2a_Open=1`. (3) END-EXIT reads (:363-429): 1a/2a = Right,
      1c/2c = Left, 1b/1d/2b/2d = their STATIC `_goto_reen`s;
      NEW-KASUTO special: t2 == _New_Kasuto & 2a defined ->
      `<rm-of-2a>_FileName_Quest<NN> = "TownA_028"`. (4) OW CELL rewires
      (:462-490): `hex(owrc1)+hex(dir)+"_Exit"`, dirs 1/2/4/8 RAW (NO
      ^12 flip — GM's own palace/town asymmetry); dirs 1/4 prefer 2c
      when 1d is undef/_OvrwA_ else 2a when 1b is undef/_OvrwA_; dirs
      2/8 the mirror preference. (5) 2x2 GRID (:491-518): pairs
      (1d,2c) then (1b,2a): n2 defined & n1 defined -> `n2_goto_reen =
      n1` always + `n1_goto_reen = n2` unless n1 contains _OvrwA_;
      n1 undef-or-_OvrwA_ -> `n2_OWRC = owrc1`. (6) PER-ROOM (:519-531):
      TownA rooms with `_Town_Name == t2` && !`_Rando_LandLocked` ->
      `<rm>_OWRC = owrc1` + `<rm>_Overworld_Town_Name = t1`.
      **CENSUS DONE (40e)**: scripts/extract_town_rando.py (the S4
      boss-row line-scan: area/_town_name1/rm_num/_a-slot/_exit/_exit2
      simulation over rm_data_init_Town_A/B; exit slots RoomData_Create:
      334-410 EXM0=0/EXR0=16/EXL0=32/EXD0=64/EXU0=128) ->
      godot/data/town_rando.json {towns: {end_left/end_right/backside
      A-D/fasttravel A-B/owrc}, landlocked[13]}. D-row idioms: alias of
      B (`_exit2 = _exit`) for Rauru/Saria/Darunia/New-K/Old-K/Mido;
      val()-preserved earlier D for Ruto (_TownA_310 bridge :104) +
      Nabooru (_TownA_1910 desert :785). Cross-checks hard-fail: all
      exits resolve in spawns.json; the 8 FastTravel-A rows == the
      spawns.json `fast_travel`-stamped exits; town owrc derived from
      ow_world.json cells (LandLocked exclusion picks Saria01 row-128
      over the row-130 bridge cell) == the OW data file rows verbatim
      (Rauru 23894 / Ruto 19242 / Saria 32816 / Mido 29284 / Nabooru
      31889 / Darunia 24957 / NewK 38328 / OldK 41884 / Bulblin 54721).
      CONSUMER CENSUS (new finds 40e): quest_tile_file already
      overlay-aware (scene_loader.gd:62 rd()) -> street-file rows ride
      FREE; exit `_Open` overlay consumer = Exit_construct:44 (overlay
      beats static, BEFORE the quest latches) -> port seam =
      main._check_exits:2966; `_Overworld_Town_Name` consumer
      g_Room_Start:125-128 = the `_Warp_Qualified<town>` flute system —
      UNPORTED port-side (pre-existing gap) -> rows authored, thread
      DEFERRED; NPC_init2:80-88 sign consumer reads dm_rando
      `_Town_Sign_Dialogue_Datakey<town>` which is AUTHORED NOWHERE
      (a never-authored-key quirk — only the Old-Kasuto->B dialogue
      swap branch is live) -> DEFERRED note; g_Room_Start:821+ recolors
      the FastTravel-A door PI per hosting town (vanilla-side too) ->
      pre-existing cosmetic gap, DEFERRED note. WRITE-ONLY:
      `_Backside_Overworld_Exit` (:783, zero readers).
- [x] S5-CODE (SHIPPED session 40e): `randomize_town_locations(spawn_db)`
      + `town_db()` + `_goto_is_ow()` in rando_gen.gd (town_rando.json
      census + `_exit_goto` statics; all six GM blocks cited inline;
      evidence prints `RANDO town ... inhabits ...` / `RANDO town street`);
      spine call :356-359 order (towns BEFORE dungeon locations; each
      randomizer re-seeds so the order is row-only); debug-lane row
      `_Randomize_Town_Locations: 1`; the ONE new consumer thread =
      overlay `_Open` at main._check_exits (Exit_construct:43-44 order —
      overlay beats the authored flag, closed/opened_exits latches still
      apply around it); NEW evidence print `RANDO tile file` on the
      quest_tile_file rando override (scene_loader.gd); FileSelect
      DUNGEON/OTHER row descriptions restored to Create_Rando verbatim
      (the "(GENERATION LANDS WITH R5)" placeholders dropped — all four
      structural toggles now generate). Port dialects (recorded): street
      rows FILE-keyed (`<tile>_FileName_Quest<NN>`, the R3
      quest_tile_file lane) vs GM room-keyed :338; per-room + end-exit
      rows keyed by PORT room/exit names; t1-end OW gotos are "OW" in
      spawn_db -> the 2x2 grid writes `_OvrwA_<owrc1>` + the `_OWRC`
      row (same routing as GM's static `_OvrwA_` string).
- [x] S5-VERIFY (session 40e): 15 r5t_ pins in probe_services (db owrc
      vs the OW data file, backside D idioms, landlocked 13,
      permutation, $C0FFEE concrete pins for ft close/splice,
      NEW-KASUTO file, street table 089->086 + 086->069, RAW-bit OW
      rewires, 2x2 OWRC+_OvrwA_, 4-way dir splice, interior pair,
      per-room + landlocked skip, determinism, overlay `_Open` rd);
      suite 7/7 zero SCRIPT ERROR; soak `--rando-gen=777
      --scene=TownA_066 --play`: generation both quests (403 spoiler
      lines), overlay 6388 rows, live `RANDO tile file TownA_066 ->
      TownA_086` (Saria's street rebuilt swapped — seed 777 sends Saria
      to Ruto's slot); export 40e. Campaign wrap (DEFERRED :518
      umbrella + :546 OW-TSRC half) MOVED TO S6 — S6 is the slice that
      closes them (deviation from the earlier box text, recorded).
      Live OW-walk evidence rides the #203 bridge seed walk (extend it
      with a town hole entry).
