class_name OWMapFile
## The overworld's terrain: res://data/ow_tile_data/ow_tsrc.json (scripts/extract_ow_tsrc.py), and over it
## what a mod changes. Cells stand column after column: at = column * 256 + row.
##   ow_tile_data/OverworldData01.txt   the file the original plays on: its tiles and its walls
##   ow_tile_data/OvrwA_00.json         the map for Tiled it was made from: all of it counts, the entrances and
##                                      whatever else stands there too (OWMapTables)

const DIR := "res://data/ow_tile_data/"
const MAP := DIR + "OvrwA_00.json"
## The tables that come from the map -> what makes them in OWMapTables
const TABLES := {"res://data/ow_world.json": "ow_world", "res://data/ow_exit_table.json": "ow_exit_table",
	"res://data/ow_map.json": "ow_map", "res://data/ow_hammer.json": "ow_hammer",
	"res://data/ow_flute.json": "ow_flute", "res://data/ow_hidden_exits.json": "ow_hidden_exits",
	"res://data/ow_boots.json": "ow_boots", DIR + "ow_area_names.json": "ow_area_names",
	"res://data/town_rando.json": "town_rando"}

static var _map := {}
static var _changed: OWMapTables               # null = the built-in map counts
static var _looked := false
static var _tables := {}


static func forget() -> void:
	_map = {}
	_changed = null
	_looked = false
	_tables = {}


static func changed() -> OWMapTables:
	if not _looked:
		_looked = true
		if ModFiles.outside(MAP) != "":
			var t := ModFiles.text(MAP)
			var own := ModFiles.read(MAP)
			if t != own:
				_changed = OWMapTables.new(JSON.parse_string(t), JSON.parse_string(own),
					JSON.parse_string(ModFiles.text("res://data/spawns.json")).rooms)
				for f in _changed.faults:
					ModFiles.say("%s: %s" % [ModFiles.outside(MAP), f])
	return _changed


## The table at `path` made from a changed map, "" = the built-in one counts
static func table(path: String) -> String:
	if not TABLES.has(path) or changed() == null:
		return ""
	if not _tables.has(path):
		_tables[path] = JSON.stringify(_changed.call(TABLES[path], JSON.parse_string(ModFiles.read(path))), "", false)
	return _tables[path]


## {w, h, cells: [tile, tileset] for each cell, solid: 0 free, 1 wall, 2 water for the boots}. {} = no file.
static func terrain() -> Dictionary:
	if _map.is_empty():
		var f := ModFiles.open(DIR + "ow_tsrc.json")
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		if not d is Dictionary:
			return {}
		var m := {"w": int(d.get("w", 256)), "h": int(d.get("h", 256)),
			"cells": Marshalls.base64_to_raw(str(d.get("cells", ""))),
			"solid": Marshalls.base64_to_raw(str(d.get("solid", "")))}
		_take_original(m)
		_take_tiled(m)
		_map = m
	return {"w": _map.w, "h": _map.h, "cells": _map.cells.duplicate(), "solid": _map.solid.duplicate()}


static func _take_original(m: Dictionary) -> void:
	var file := ModFiles.outside(DIR + "OverworldData01.txt")
	if file == "":
		return
	var d = JSON.parse_string(ModFiles.read(file))
	var n: int = m.w * m.h
	var tiles := grid(d.get("dg_tsrc_def", "")) if d is Dictionary else PackedInt32Array()
	var walls := grid(d.get("dg_solid_def", "")) if d is Dictionary else PackedInt32Array()
	if tiles.size() != n or walls.size() != n:
		ModFiles.say("%s is damaged, the built-in one is used" % file)
		return
	var boots := {}                            # dg_ChangeTiles_Boots: rows of 8, the first is the cell
	var b := grid(d.get("dg_ChangeTiles_Boots", ""))
	for i in range(0, b.size(), 8):
		boots[(b[i] & 255) * m.h + (b[i] >> 8)] = true
	var before := [m.cells.duplicate(), m.solid.duplicate()]
	for i in n:
		m.cells[2 * i] = tiles[i] & 255
		m.cells[2 * i + 1] = (tiles[i] >> 8) & 255
		m.solid[i] = 0 if walls[i] == 0 else (2 if boots.has(i) else 1)
	if before != [m.cells, m.solid]:
		ModFiles.say("%s is used" % file)


## A grid as ds_grid_write leaves it: three numbers (a mark, columns, rows), then 12 bytes for each cell,
## its kind (0 = a real) and its value. Empty = it is something else.
static func grid(hex) -> PackedInt32Array:
	var out: PackedInt32Array = []
	if not hex is String or hex.length() < 24 or not hex.is_valid_hex_number():
		return out
	var raw: PackedByteArray = hex.hex_decode()
	var n := raw.decode_u32(4) * raw.decode_u32(8)
	if raw.size() != 12 + n * 12:
		return out
	out.resize(n)
	for i in n:
		var at := 12 + i * 12
		out[i] = roundi(raw.decode_double(at + 4)) if raw.decode_u32(at) == 0 else raw.decode_s64(at + 4)
	return out


static func _take_tiled(m: Dictionary) -> void:
	var new := changed()
	if new == null:
		return
	var own: Dictionary = JSON.parse_string(ModFiles.read(DIR + "ow_tsrc.json"))
	var cells := Marshalls.base64_to_raw(own.cells)
	var solid := Marshalls.base64_to_raw(own.solid)
	var boots := {}
	for c: Vector2i in new.boots:
		boots[c.x * int(m.h) + c.y] = true
	for i in m.w * m.h:
		if new.tiles[i] != (cells[2 * i + 1] << 8 | cells[2 * i]):
			m.cells[2 * i] = new.tiles[i] & 255
			m.cells[2 * i + 1] = new.tiles[i] >> 8
		var wall := 0 if new.walls[i] == 0 else (2 if boots.has(i) else 1)
		if wall != solid[i]:
			m.solid[i] = wall
