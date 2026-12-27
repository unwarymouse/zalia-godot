class_name SceneLoader
## Loads ZALiA's Tiled JSON maps (shipped verbatim in res://data/) into nodes,
## mirroring the GM engine's runtime loading (rm_get_file_data +
## scene_enter_add_tiles). Layer NAMES carry semantics (the dev's DSL):
##   BG*/FG*/BGWALL*/FGWALL*  -> drawn tile layers (array order = draw order)
##   SOLIDS <depth>           -> collision grid
##   BREAK__*/HIDDEN_*/LIQUID_* extra tags on drawn layers (recorded as meta)
##   palette / tile_data_system* / _Item_Position_Options -> data-only layers

const FLIP_H := 0x80000000
const FLIP_V := 0x40000000
const FLIP_D := 0x20000000
const GID_MASK := 0x1FFFFFFF

const SCENE_DATA_DIR := "res://data/rm_tile_data"
const OW_DATA_DIR := "res://data/ow_tile_data"


static func load_json(path: String) -> Dictionary:
	var f := ModFiles.open(path)
	if f == null:
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


static func scene_json_path(scene_name: String) -> String:
	return "%s/%s/%s.json" % [SCENE_DATA_DIR, scene_name.substr(0, 5), scene_name]


## QUEST 2 alternate tile files (g_Room_Start.gml:257-265: an _ROOM_A room
## with a `<room>_FileName_Quest02` key loads THAT file when f.quest_num > 1;
## resolver = get_scene_tile_file_name.gml). data/quest2_files.json maps
## quest-1 file -> quest-2 file (7 rows, scripts/extract_quest2_files.py).
## Palettes ride the file automatically: GM keys dm_scene_palette by the
## RESOLVED file (p_Room_Start.gml:83-91) and the port reads the palette
## table out of the loaded JSON itself.
static var _q2_files := {}
static var _q2_loaded := false


## The map of the second quest for this one; itself if it has none. An adventure that has changed the first map and left the
## second as it is means the room as it was drawn, in both quests; but not if its own quest2_files.json names another second map.
static func second_map(scene_name: String) -> String:
	const LIST := "res://data/quest2_files.json"
	if not _q2_loaded:
		_q2_loaded = true
		_q2_files = load_json(LIST)
	var second := str(_q2_files.get(scene_name, scene_name))
	if second == scene_name or not _is_changed(scene_name) or _is_changed(second):
		return second
	return scene_name if JSON.parse_string(ModFiles.read(LIST)).get(scene_name) == second else second


static func _is_changed(scene_name: String) -> bool:
	var path := scene_json_path(scene_name)
	return ModFiles.outside(path) != "" and ModFiles.text(path) != ModFiles.read(path)


## `room`: whose rows count (GM's _scene_used).
static func quest_tile_file(scene_name: String, room := "") -> String:
	# RANDO override first (g_Room_Start:344-345: `val(f.dm_rando[dk],
	# val(dm_rm[dk]))` — the overlay outranks the static table; :258-265
	# also counts an overlay-only Quest02 row as quest-2 data). GM keys these
	# rows by room; files made before 2026-12-24 have them by tile file.
	if RandoData.active():
		var fq := 1
		var key := scene_name
		if SaveGame.quest_num > 1:
			if room != "" and RandoData.rd(room + "_FileName_Quest02") != null:
				key = room
			if second_map(scene_name) != scene_name or RandoData.rd(key + "_FileName_Quest02") != null:
				fq = 2
		if room != "" and RandoData.rd(room + "_FileName_Quest%02X" % fq) != null:
			key = room
		var rando = RandoData.rd(key + "_FileName_Quest%02X" % fq)
		if rando != null:
			if str(rando) != scene_name:               # evidence print (R5 S5
				print("RANDO tile file %s -> %s" % [scene_name, rando])  # streets)
			return str(rando)
	return scene_name if SaveGame.quest_num <= 1 else second_map(scene_name)


## Build a side-scroll scene. Returns a Node2D (name "Scene") with:
##   - TileMapLayer children for drawn layers (in JSON array order)
##   - StaticBody2D "Solids" with merged rect collision from the SOLIDS layer
##   - metadata: {"stats": {...}, "tags": {...}}
## The node keeps the SCENE's name/keys (spawns, backdrop, view data stay
## scene-keyed, GM-true) — only the tile GEOMETRY comes from the quest file.
static func build_scene(scene_name: String, room_name := "") -> Node2D:
	RandoData.take_pc_palette()
	var tile_file := quest_tile_file(scene_name, RandoData.scene_swap(room_name))
	var j := load_json(scene_json_path(tile_file))
	if j.is_empty():
		return null
	# the wall-style grids are keyed by the tile FILE name (GM
	# `_Tile_File_Name`, scene_enter_add_tiles:22); the S4 reskin is keyed
	# by the ROOM name (g.rm_name, scene_enter_add_tiles:34)
	return _build_from_map(j, scene_name, false, tile_file, room_name)


static func build_overworld(map_name: String = "OvrwA_00") -> Node2D:
	RandoData.take_pc_palette()
	var j := load_json("%s/%s.json" % [OW_DATA_DIR, map_name])
	if j.is_empty():
		return null
	var root := _build_from_map(j, map_name, true)
	if root != null:
		_add_ow_tsrc_layer(root)
		_add_anarkhya_layers(root)
	return root


## The GM overworld renders from dg_tsrc (a full 256x256 tile grid), NOT the
## Tiled layers — whose `main1` layer leaves palace / moat / feature cells empty
## (they show as black holes in the port). Overlay the complete grid, baked from
## the GM's dg_tsrc_def into ow_tsrc.json, on top of main1 using ts_Overworld_1a.
## It matches main1 where they overlap and fills the holes (lakes, palaces...).
static func _add_ow_tsrc_layer(root: Node2D) -> void:
	var d := OWMapFile.terrain()
	if d.is_empty():
		return
	var w: int = d.w
	var h: int = d.h
	var cells: PackedByteArray = d.cells
	if cells.size() < w * h * 2:
		return
	# dl_tileset[4] = ts_Overworld_1 (static), [5] = ts_OverworldAnim01 (animated
	# water lives here). Rendering everything through the static sheet leaves the
	# animated-water slots magenta, so pick the sheet per cell by tileset index.
	var src := {
		4: TileDB.resolve("ts_Overworld_1", true),        # [source_id, cols]
		5: TileDB.resolve("ts_OverworldAnim01", true),
	}
	var tml := TileMapLayer.new()
	tml.tile_set = TileDB.ow_set
	tml.name = "L_OW_TSRC"
	tml.z_index = 5                     # above _BG/main1, below sprites (z 50)
	# R5 S6 biome remap (Overworld_refresh_tiles:40-47): the DRAW lane only —
	# walkability keeps reading the raw grid, GM-exact. As the last visit left it:
	# Overworld_Room_Start.gml:109 draws before the first Overworld_Step.
	var ow_rando := RandoData.ow_tsrc_active
	tml.set_meta("ow_tsrc", ow_rando)
	if ow_rando:
		print("RANDO ow biomes: %d tsrc remaps active"
			% RandoData.ow_tsrc_map().size())
	for c in w:
		for rr in h:
			var i := (c * h + rr) * 2    # column-major: cell (c, rr)
			var t := int(cells[i])
			var ts := int(cells[i + 1])
			if ow_rando:
				var rv := RandoData.ow_tsrc_remap((ts << 8) | t)
				if rv >= 0:
					t = rv & 255
					ts = rv >> 8
			var r: Array = src.get(ts, src[4])
			var sid := int(r[0])
			if sid < 0:
				continue
			var cols := int(r[1])
			tml.set_cell(Vector2i(c, rr), sid, Vector2i(t % cols, t / cols))
	root.add_child(tml)


## ANARKHYA "ALTERNATE OVERWORLD GRAPHICS" (OPTIONS -> OTHER; artwork by
## Anarkhya + Wyng). GM loads ow_tile_data/anarkhya_OvrwA_00.json into the
## dg_anarkhya_* grids (Overworld_init_data_anarkhya.gml) and, while enabled,
## Overworld_refresh_tiles:1-25 draws ONLY these two layers, at Tile_DEPTH1-8
## (base) / -9 (detail) — both in FRONT of the normal OW layer; the MAIN layer
## covers every cell so the ground art is fully replaced. Gid pages resolve per
## Overworld_tile_change_3.gml:29-43: 1-256 ts_Overworld_anark02, 257-512
## ts_Overworld_anark01, 513-768 ts_OverworldAnim01 (== the JSON's firstgids,
## so _paint_layer's bank walk lands on the same sheets). A BOOTS layer branch
## exists in the GM loader (init_data_anarkhya:51-57) but no BOOTS layer ships.
## Boulder stamps + runtime event mirrors are applied by OWPlayer at OW entry.
static func _add_anarkhya_layers(root: Node2D) -> void:
	var j := load_json("%s/anarkhya_OvrwA_00.json" % OW_DATA_DIR)
	if j.is_empty():
		return
	var w := int(j.get("width", 256))
	var h := int(j.get("height", 256))
	var banks: Array = []
	for ts in j.get("tilesets", []):
		banks.append([int(ts.get("firstgid", 1)), _tileset_name(ts)])
	banks.sort()
	var stats := {"cells": 0, "skipped_cells": 0, "flips": 0}
	for L in j.get("layers", []):
		if str(L.get("type", "")) != "tilelayer":
			continue
		var lname := str(L.get("name", ""))
		if lname.contains("BOOTS"):
			continue
		var detail := lname.contains("DETAIL")
		var tml := _paint_layer(L, banks, TileDB.ow_set, w, h, true, stats)
		tml.name = "L_OW_ANARK2" if detail else "L_OW_ANARK1"
		tml.z_index = 7 if detail else 6
		tml.visible = OWPlayer.anarkhya_enabled
		root.add_child(tml)


## Tiled can also put a tileset into the map itself: then it has a name and no file
static func _tileset_name(ts: Dictionary) -> String:
	return str(ts.get("source", ts.get("name", ""))).get_file().get_basename()


## The 7 canonical dungeon tilesets by area prefix (scene_enter_add_tiles
## :366-389 — the S4-boss/S1-scene reskin collapses EVERY "_Dungeon" bank
## to the host area's canonical set).
const CANON_DUNGEON_TS := {
	"_PalcA_": "ts_DungeonA01", "_PalcB_": "ts_DungeonB01",
	"_PalcC_": "ts_DungeonC01", "_PalcD_": "ts_DungeonD01",
	"_PalcE_": "ts_DungeonE01", "_PalcF_": "ts_DungeonF01",
	"_PalcG_": "ts_DungeonG01"}

static func _build_from_map(j: Dictionary, map_name: String, overworld: bool,
		tile_file := "", room_name := "") -> Node2D:
	var root := Node2D.new()
	root.name = "Scene"
	var w := int(j.get("width", 0))
	var h := int(j.get("height", 0))
	var tile_px := int(j.get("tilewidth", 8))
	var tset := TileDB.ow_set if overworld else TileDB.scene_set
	if tile_file == "":
		tile_file = map_name

	# firstgid -> tsx basename, sorted ascending for bisect
	var banks: Array = []  # [firstgid, tsx_name]
	for ts in j.get("tilesets", []):
		banks.append([int(ts.get("firstgid", 1)), _tileset_name(ts)])
	banks.sort()

	# R5 S3 (task #207): the dungeon-tileset rando. GM gates on g.dungeon_num
	# && the bank name containing "_Dungeon" (scene_enter_add_tiles:362/:391-
	# 394); the "Palc" prefix is the port's established dungeon proxy
	# (main.gd populate). The swap is name-based, so per-BANK == GM's per-tile.
	var is_dungeon := not overworld and map_name.begins_with("Palc")
	# R5 S4b: a swapped boss arena is RESKINNED to the host palace's
	# canonical tileset first (scene_enter_add_tiles:34 reads
	# `_Boss_Scene_Name<rm>_Normal`; :362-390 collapses every "_Dungeon"
	# bank to the host area's canonical set — the S3 swap then applies on
	# top, :391-394 order)
	if is_dungeon and room_name != "":
		var normal = RandoData.rd("_Boss_Scene_Name" + room_name + "_Normal")
		if normal != null and str(normal) != room_name:
			var canon: String = CANON_DUNGEON_TS.get(str(normal).substr(0, 7), "")
			if canon != "":
				for b in banks:
					if str(b[1]).contains("_Dungeon"):
						b[1] = canon
				print("RANDO boss reskin %s: banks -> %s (host %s)"
					% [room_name, canon, str(normal)])
	if is_dungeon and RandoData.dungeon_tilesets_active():
		for b in banks:
			var bn := str(b[1])
			if bn.contains("_Dungeon"):
				b[1] = RandoData.dungeon_tileset_swap(bn)
				if str(b[1]) != bn:
					print("RANDO tileset swap %s: %s -> %s" % [map_name, bn, b[1]])
	# wall-style restyle grids (scene_enter_add_tiles:106-125): resolve each
	# style's grid + sheet sources once; layers pick theirs via the marker.
	var wall_srcs := {}          # style -> {"cells", "sources"}
	if is_dungeon and RandoData.dungeon_tilesets_active():
		for st in [1, 2]:
			var gd := RandoData.wall_style_grid(st, tile_file)
			if gd.is_empty():
				continue
			var srcs: Array = []
			for sn in gd.get("sheets", []):
				srcs.append(TileDB.resolve(str(sn), false) if str(sn) != "" else [-1, 16])
			wall_srcs[st] = {"cells": gd.get("cells", []), "sources": srcs}

	var stats := {"map": map_name, "cells": 0, "skipped_cells": 0, "layers_drawn": 0,
		"layers_data": 0, "solids": 0, "flips": 0}
	var tags := {}

	# Palette table for this scene (scenes only; overworld art is direct-color).
	var pal_table: Array = []
	var ver := 3
	if not overworld:
		pal_table = Palette.scene_table(j)
		# R4f: the rando palette splice (p_Room_Start_palette_rando.gml)
		# mutates the columns BEFORE any material is built off them
		RandoData.apply_palette_rando(pal_table, map_name, j,
			RandoData.scene_swap(room_name), tile_file,
			(room_name if room_name != "" else "_" + map_name).begins_with("_Palc"))
		ver = Palette.data_system_ver(j)

	# hazard grids (scene_enter_add_tiles: layer tags -> marker codes, low byte)
	var liquid_grid := PackedInt32Array()
	var spike_grid := PackedInt32Array()
	var break_grid := PackedInt32Array()
	var burn_grid := PackedInt32Array()
	var chain := {}
	var liquids: Array = []
	# SecretJokes (scene_enter_add_tiles.gml:312-323): odd rooms have their tiles mirrored,
	# palaces have them mixed up
	var joke := 0
	if SecretJokes.text_on and not overworld:
		joke = 1 if room_name.get_slice("_", 2).hex_to_int() & 1 else (2 if is_dungeon else 0)
	var burn_layer_nodes: Array = []
	if not overworld:
		liquid_grid.resize(w * h)
		spike_grid.resize(w * h)
		break_grid.resize(w * h)
		burn_grid.resize(w * h)

	# BURNABLE rooms splice a FIXED palette over the burnable layer's palette
	# column BEFORE any layer material is built (p_Room_Start.gml:277 patches
	# pal_rm_def at get_pal_pos(Burnable_pi) — every consumer of that column,
	# the clouds included, shows the burnable ramp, GM-verbatim). Colors =
	# BurnableMgr_Create.gml:21-29 build_pal(W,R,B,G, Y=W,M=R,K=B,C=G); the pi
	# = the LAST burnable layer's pal idx (scene_enter_add_tiles.gml:584,
	# default PI_BGR4) — the same name digits Palette.layer_palette parses.
	if not overworld and not pal_table.is_empty():
		var burn_pi := -1
		for LB in j.get("layers", []):
			if str(LB.get("type", "")) != "tilelayer":
				continue
			var bn := str(LB.get("name", ""))
			var bp := bn.find("BURNABLE")
			if bp >= 0 and bn.substr(bp + 9, 2) in ["01", "02"]:
				burn_pi = Palette.layer_palette(bn, ver).pi
		if burn_pi >= 0 and burn_pi < pal_table.size():
			pal_table[burn_pi] = [
				Color("#70BC3C"), Color("#9F271F"), Color("#676633"), Color("#010101"),
				Color("#70BC3C"), Color("#9F271F"), Color("#676633"), Color("#010101"),
			]

	var layer_i := 0
	var graphic_layers := 0            # _graphic_layer_count (scene_enter_add_tiles.gml:164-252)
	for L in j.get("layers", []):
		layer_i += 1
		if str(L.get("type", "")) == "objectgroup":
			tags[str(L.get("name", ""))] = "objectgroup:%d" % [(L.get("objects", []) as Array).size()]
			continue
		if str(L.get("type", "")) != "tilelayer":
			continue
		var lname := str(L.get("name", ""))
		if not overworld and ("BG0" in lname or "FG0" in lname):
			graphic_layers += 1
		var first_tag := lname.split(",")[0].strip_edges()
		var role := _classify(first_tag, overworld)
		tags[lname] = role
		match role:
			"draw":
				var is_burn := false
				if not overworld:
					_mark_hazards(L, lname, w, h, liquid_grid, spike_grid, break_grid)
					var bpos := lname.find("BURNABLE")
					if bpos >= 0 and lname.substr(bpos + 9, 2) in ["01", "02"]:
						is_burn = true
						_mark_burnables(L, banks, w, h, burn_grid)
					if "CHAIN01" in lname or "CHAIN02" in lname:      # global.dg_chain, :552-574
						var chd: Array = L.get("data", [])
						for ci in chd.size():
							if int(chd[ci]) != 0:
								chain[Vector2i(ci % w, ci / w)] = true
				# R5 S3: a layer whose `_WallStyle0<n><file><layer>` marker row
				# exists paints nonzero wall-grid cells restyled (:346-361;
				# style 01 checked before 02, GM's else-if order)
				var wo := {}
				for st in [1, 2]:
					if wall_srcs.has(st) \
							and RandoData.wall_style_marker(st, tile_file, lname):
						wo = wall_srcs[st]
						print("RANDO wall-style %d layer '%s' (%s)"
							% [st, lname, tile_file])
						break
				var falls := "LIQUID_03" in lname
				var tml := _paint_layer(L, banks, tset, w, h, overworld, stats, wo,
					int("DIR_04" in lname) if falls else joke)
				tml.name = _safe_node_name(lname, layer_i)
				if not overworld:
					_add_liquid(liquids, tml, lname, w, h)
				# GM dl_TILE_DEPTHS: BG slots (+128..+272) sit BEHIND sprites,
				# FG slots (-128..-272) draw OVER them (sprites live at z 45-50).
				tml.z_index = (60 + layer_i) if first_tag.begins_with("FG") else layer_i
				if "LIQUID_01" in lname:
					root.set_meta("liquid_z", tml.z_index)   # DrownLiquid_depth
				if "VISIBLE_00" in lname:
					tml.visible = false                      # scene_enter_add_tiles:507-516
				if not overworld and not pal_table.is_empty():
					var lp := Palette.layer_palette(lname, ver)
					tml.material = Palette.layer_material(pal_table, lp.pi, lp.order)
					# dark-room support: Main swaps materials per rm_brightness
					tml.set_meta("pal_pi", lp.pi)
					tml.set_meta("pal_order", lp.order)
					tml.set_meta("lit_material", tml.material)
				# light-gated tiles (scene_enter_add_tiles:425-435): a "HIDDEN"
				# tag carries a 2-hex hide mask right after "HIDDEN_" (str_hex;
				# _PREFIX_LEN = 6). bit1 = hidden while the room is dark, bit2 =
				# hidden while lit (tile_visibility.gml). TileWorld flips the
				# layer's visibility on rm_brightness changes (Phase 2).
				if not overworld:
					var hp := lname.find("HIDDEN")
					if hp >= 0:
						tml.set_meta("hide_val", str_hex2(lname.substr(hp + 7, 2)))
				root.add_child(tml)
				if is_burn:
					burn_layer_nodes.append(tml)
				stats.layers_drawn += 1
			"solid":
				root.add_child(_build_solids(L, w, h, tile_px, stats))
				stats.layers_data += 1
			_:
				stats.layers_data += 1

	root.set_meta("stats", stats)
	root.set_meta("tags", tags)
	root.set_meta("map_size_px", Vector2i(w * tile_px, h * tile_px))
	root.set_meta("graphic_layers", graphic_layers)
	# the scene's BGR1 palette material (GM PI_BGR1 = palette column 0) for
	# room-palette entities (TorchA base draws under PIe = PI_BGR1)
	if not overworld and not pal_table.is_empty():
		root.set_meta("bgr1_material",
			Palette.layer_material(pal_table, 0, "WRBGYMKC"))
		# PI_BGR2 (column 1) for authored-_PI spawns (the EastA_022 Tyell
		# disguise bricks, rm_data_init_East_A.gml:1500 PI_BGR2; the L4.1
		# scene-class NPC rows)
		root.set_meta("bgr2_material",
			Palette.layer_material(pal_table, 1, "WRBGYMKC"))
		# PI_BGR3 (column 2) for the PushMatch door blocks (Blocks_PI)
		root.set_meta("bgr3_material",
			Palette.layer_material(pal_table, 2, "WRBGYMKC"))
		# PI_BGR4 (column 3) for the dormant Ganon1 Moai statue (W5:
		# Ganon_init_1.gml:18 PALIDX1 = global.PI_BGR4)
		root.set_meta("bgr4_material",
			Palette.layer_material(pal_table, 3, "WRBGYMKC"))
	if not overworld:
		root.set_meta("liquid_grid", liquid_grid)
		root.set_meta("spike_grid", spike_grid)
		root.set_meta("break_grid", break_grid)
		# TileWorld owns the grids + all tile mutation (migration step 3);
		# the meta above stays for legacy readers until they migrate.
		var tw := TileWorld.new()
		tw.name = "TileWorld"
		tw.w = w
		tw.h = h
		tw.break_tiles = break_grid
		tw.liquid = liquid_grid
		tw.spike = spike_grid
		tw.chain = chain
		tw.liquids = liquids
		for bank in banks:
			if TileDB.LIVE.has(bank[1]):
				tw.scene_anims.append(bank[1])
		var sol := root.get_node_or_null("Solids")
		if sol != null:
			tw.solid = sol.get_meta("solid_grid")
		# burnable solid post-pass (scene_enter_add_tiles.gml:822-855): a core
		# bush cell (val 1) over air ADDS collision; over an authored solid it
		# downgrades to val 2 (burning removes the ART, never that collision)
		if not burn_layer_nodes.is_empty():
			tw.burn = burn_grid
			tw.burn_layers = burn_layer_nodes
			if not tw.solid.is_empty():
				for bi in burn_grid.size():
					if burn_grid[bi] == 1:
						if tw.solid[bi] == 0:
							tw.solid[bi] = 1
						else:
							burn_grid[bi] = 2
		root.add_child(tw)
	return root


## Layer-name tags -> per-cell hazard marker codes (low byte matches GM's
## dg_RmTile_* grids): SPIKE01/02=208/209, BREAK_01..04=160/163/168/171,
## LIQUID_01..03=172/173/174. Applied to every nonzero cell of the layer.
static func _mark_hazards(L: Dictionary, lname: String, w: int, h: int,
		liquid: PackedInt32Array, spike: PackedInt32Array, brk: PackedInt32Array) -> void:
	var spike_v := 0
	var liquid_v := 0
	var break_v := 0
	var pos := lname.find("SPIKE")
	if pos >= 0:
		match lname.substr(pos + 5, 2):
			"01": spike_v = 208
			"02": spike_v = 209
	pos = lname.find("BREAK_")
	if pos >= 0:
		match lname.substr(pos + 7, 2):
			"01": break_v = 160
			"02": break_v = 163
			"03": break_v = 168
			"04": break_v = 171
	pos = lname.find("LIQUID")
	if pos >= 0:
		match lname.substr(pos + 7, 2):
			"01": liquid_v = 172
			"02": liquid_v = 173
			"03": liquid_v = 174
	if spike_v == 0 and liquid_v == 0 and break_v == 0:
		return
	var data: Array = L.get("data", [])
	var n := mini(data.size(), w * h)
	for i in n:
		if int(data[i]) == 0:
			continue
		if spike_v:
			spike[i] = spike_v
		if liquid_v:
			liquid[i] = liquid_v
		if break_v:
			brk[i] = break_v


## BURNABLE layer -> per-cell burn codes (GM dg_RmTile_Burnable low byte,
## scene_enter_add_tiles.gml:587-603): the tile's atlas cell index (tsrc =
## tile_data & 255; 16-col sheets so gid - firstgid == tsrc) picks val 1 for
## the 9 core bush-block cells, else 3 (decoration that burns away with a
## neighbouring core). Val 1 -> 2 downgrades happen in the solid post-pass.
const _BURN_CORE := [80, 81, 82, 83, 152, 153, 168, 169, 177]
static func _mark_burnables(L: Dictionary, banks: Array, w: int, h: int,
		burn: PackedInt32Array) -> void:
	var data: Array = L.get("data", [])
	var n := mini(data.size(), w * h)
	for i in n:
		var raw := int(data[i])
		if raw == 0:
			continue
		var gid := raw & GID_MASK
		var bi := banks.size() - 1
		while bi > 0 and banks[bi][0] > gid:
			bi -= 1
		var local: int = gid - banks[bi][0]
		burn[i] = 1 if local in _BURN_CORE else 3


static func _classify(first_tag: String, overworld: bool) -> String:
	if overworld:
		if first_tag == "_BG" or first_tag == "main1":
			return "draw"
		if first_tag == "_Solid":
			return "solid"
		return "data"
	if first_tag.begins_with("SOLIDS"):
		return "solid"
	if first_tag.begins_with("BG") or first_tag.begins_with("FG"):
		return "draw"
	return "data"


static func _paint_layer(L: Dictionary, banks: Array, tset: TileSet, w: int, h: int,
		overworld: bool, stats: Dictionary, wall_override := {}, mix := 0) -> TileMapLayer:
	var tml := TileMapLayer.new()
	tml.tile_set = tset
	var data: Array = L.get("data", [])
	var n := mini(data.size(), w * h)
	var wall_cells: Array = wall_override.get("cells", [])
	var wall_sources: Array = wall_override.get("sources", [])
	# resolve cache per layer: firstgid -> [source_id, cols]
	var resolved := {}
	for i in n:
		var raw := int(data[i])
		if raw == 0:
			continue
		if mix == 1:                     # mirrored at random (:305-318)
			raw = (raw & 0x3FFFFFFF) | int(GmEngineRng.choose([0, FLIP_V, FLIP_H, FLIP_H | FLIP_V]))
		elif mix == 2 and raw & 15 < 6:  # another row of the sheet (:319-322)
			raw = (raw & 0x3FFFFF0F) | (GmEngineRng.irandom(15) << 4)
			if raw == 0:
				continue
		# R5 S3 wall-style restyle: a nonzero grid cell replaces the authored
		# tile — cell = (sheet << 8) | tsrc, scales forced 1 (scene_enter_add_
		# tiles:346-361). Only where a tile exists (the GM loop skips gid 0).
		if i < wall_cells.size() and int(wall_cells[i]):
			var wc := int(wall_cells[i])
			var sx := (wc >> 8) & 255
			if sx < wall_sources.size() and int(wall_sources[sx][0]) >= 0:
				var wcols := int(wall_sources[sx][1])
				var wtsrc := wc & 255
				tml.set_cell(Vector2i(i % w, i / w), int(wall_sources[sx][0]),
					Vector2i(wtsrc % wcols, wtsrc / wcols), 0)
				stats.cells += 1
				continue
		var flags := raw & ~GID_MASK
		var gid := raw & GID_MASK
		# bisect banks (small array; linear from end is fine and simpler)
		var bi := banks.size() - 1
		while bi > 0 and banks[bi][0] > gid:
			bi -= 1
		var firstgid: int = banks[bi][0]
		if not resolved.has(firstgid):
			resolved[firstgid] = TileDB.resolve(banks[bi][1], overworld)
		var r: Array = resolved[firstgid]
		if r[0] < 0:
			stats.skipped_cells += 1
			continue
		var local := gid - firstgid
		var cols: int = r[1]
		var alt := 0
		if flags != 0:
			stats.flips += 1
			if flags & FLIP_H:
				alt |= TileSetAtlasSource.TRANSFORM_FLIP_H
			if flags & FLIP_V:
				alt |= TileSetAtlasSource.TRANSFORM_FLIP_V
			if flags & FLIP_D:
				alt |= TileSetAtlasSource.TRANSFORM_TRANSPOSE
		tml.set_cell(Vector2i(i % w, i / w), r[0], Vector2i(local % cols, local / cols), alt)
		stats.cells += 1
	return tml


## scene_enter_add_tiles.gml:716-778 and :868-890: a liquid with a SPEED_ moves
static func _add_liquid(liquids: Array, tml: TileMapLayer, lname: String, w: int, h: int) -> void:
	var at := lname.find("LIQUID_0")
	if at < 0 or not lname.substr(at + 8, 1) in "123" or not "SPEED_" in lname:
		return
	var dir := 1
	if "DIR_" in lname:
		dir = str_hex2(lname.substr(lname.find("DIR_") + 4, 2)) & 15
	if dir & 3 == 3:
		dir = (dir & 12) | 1
	if dir & 12 == 12:
		dir = (dir & 3) | 4
	var speed := str_hex2(lname.substr(lname.find("SPEED_") + 6, 2))
	# one more column on the side it comes from; :767 tests bit_dir as a bool, -1 is false
	var from := 0 if dir & 5 else w - 1
	for y in h:
		var cell := Vector2i(from, y)
		if tml.get_cell_source_id(cell) >= 0:
			tml.set_cell(Vector2i(-1 if from == 0 else w, y), tml.get_cell_source_id(cell),
				tml.get_cell_atlas_coords(cell))
	if lname.substr(at + 8, 1) == "1" and dir & 12 == 0:
		tml.position.y += 1
	liquids.append([tml, maxi(0, (speed & -speed) - 1), dir, 0, 0])


## SOLIDS layer -> StaticBody2D with one RectangleShape2D per horizontal run.
## Also records the solid-TYPE grid (marker tile local index = solid_type:
## 1=solid, 2=one-way, ... — mirrors global.dg_solid) as PackedInt32Array meta.
static func _build_solids(L: Dictionary, w: int, h: int, tile_px: int, stats: Dictionary) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = "Solids"
	body.collision_layer = 1
	body.collision_mask = 0
	var data: Array = L.get("data", [])
	var n := mini(data.size(), w * h)
	var grid := PackedInt32Array()
	grid.resize(w * h)
	for i in n:
		var raw := int(data[i])
		if raw != 0:
			# solid_type = tile index within the marker bank (gid low bits)
			grid[i] = (absi((raw - 1) & 0x1FFFFFFF)) & 255
	body.set_meta("solid_grid", grid)
	for y in h:
		var run_start := -1
		for x in w + 1:
			var solid := false
			if x < w:
				var i := y * w + x
				solid = i < n and int(data[i]) != 0
			if solid and run_start < 0:
				run_start = x
			elif not solid and run_start >= 0:
				var run_len := x - run_start
				var shape := CollisionShape2D.new()
				var rect := RectangleShape2D.new()
				rect.size = Vector2(run_len * tile_px, tile_px)
				shape.shape = rect
				shape.position = Vector2((run_start + run_len / 2.0) * tile_px, (y + 0.5) * tile_px)
				body.add_child(shape)
				stats.solids += 1
				run_start = -1
	return body


## GM str_hex (gml_Script_str_hex.gml:26-31) on a 2-char slice: fold each char
## as a hex nibble; a NON-hex char contributes 0 (string_pos misses -> max(0,-1)).
## That quirk is authored data: MazIs_159's "HIDDEN01_01" layer parses as "1_"
## -> 0x10 = 16, whose bits 1|2 are clear — never hidden, in GM and here.
static func str_hex2(s: String) -> int:
	var r := 0
	for i in s.length():
		r = (r << 4) | maxi(0, "0123456789ABCDEF".find(s[i]))
	return r


static func _safe_node_name(lname: String, idx: int) -> String:
	var s := lname.replace(",", "_").replace(" ", "_").replace(".", "_")
	return "L%02d_%s" % [idx, s]


## All scene names available on disk, sorted (e.g. "EastA_014").
static func list_scenes() -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(SCENE_DATA_DIR)
	if dir == null:
		return out
	for sub in dir.get_directories():
		var d2 := DirAccess.open(SCENE_DATA_DIR + "/" + sub)
		if d2 == null:
			continue
		for f in d2.get_files():
			if f.ends_with(".json"):
				out.append(f.get_basename())
	for root in ModFiles.roots:                # rooms the program does not have
		var rooms := root.path_join("rm_tile_data")
		for sub in DirAccess.get_directories_at(rooms) if DirAccess.dir_exists_absolute(rooms) else PackedStringArray():
			for f in DirAccess.get_files_at(rooms.path_join(sub)):
				if f.ends_with(".json") and sub == f.substr(0, 5) and not f.get_basename() in out:
					out.append(f.get_basename())
	out.sort()
	return out
