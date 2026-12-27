class_name OWMapTables
## Everything the game knows of the overworld, read from its map for Tiled (ow_tile_data/OvrwA_00.json) by the
## rules of the original's own converter: ":n" = a line of Overworld_init_data_1.gml. The game uses it for a
## changed map only (OWMapFile). The built-in map gives the built-in tables, which come from the original's
## other files (scripts/extract_ow_*.py): tests/sweep/pass2/ow_map.gd.

const SIZE := 256
const PICTURES := {"ts_Overworld_1a": 4, "ts_OverworldAnim01": 5}  # tileset -> its place in dl_tileset
const MARKER := 0                              # a tile of ts_tile_marker_*
const OTHER := -1                              # a tile of any other tileset
const WATER := 0x580                           # TSRC_WATER01
## :227-260; the first is tile 160 of the markers in the layer AREA_NAMES
const AREA_NAMES := ["NORTH CASTLE FIELD", "NORTH CASTLE WOODS", "NORTH CASTLE LAKE", "RAURU WOODS",
	"TANTARI DESERT", "PARAPA DESERT", "RUTO MOUNTAINS", "SARIA FIELD", "SARIA WOODS", "SARIA BAY",
	"SARIA CEMETERY", "MORUGE SWAMP", "MIDORO FIELD", "MIDORO SWAMP", "ROYAL CEMETERY", "DEATH MOUNTAIN",
	"NABOORU FIELD", "NABOORU BAY", "DARUNIA FIELD", "DARUNIA FOREST", "DARUNIA MOUNTAINS", "KASUTO CEMETERY",
	"KASUTO FOREST", "KASUTO SWAMP", "SEASHORE", "VALLEY OF DEATH", "MAZE ISLAND", "WHALE ISLAND",
	"SARIA RIVER", "NABOORU WOODS", "MAKARRHA", "DRAGMIRE", "DRAGMIRE", "???"]
const FALLS := {"_Fall_01": 1, "_Fall_02": 2, "_Fall_04": 4, "_Fall_08": 8}   # get_fall_scene_type.gml

var tiles: PackedInt32Array = []               # dg_tsrc_def: tileset << 8 | tile, at column * 256 + row
var walls: PackedInt32Array = []               # dg_solid_def
var area_of: PackedInt32Array = []             # dg_AreaNames: number in AREA_NAMES, -1 = none
var boots := {}                                # dg_ChangeTiles_Boots: cell -> what SOLID_ in the layer's name says
var hidden: Array = []                         # HiddenExitIndicator_dg
var zones: Array = []
var cells := {}                                # cell -> the entrance there
var shuffled := {}                             # cells of entrances for the item shuffle only
var rooms := {}                                # "_EastA_01" -> its cell
var landings := {}                             # "_EastA_0120" -> [cell, direction] when he leaves by that door
var places := {}                               # "_Rauru01" -> cell
var docks := {}                                # 0x0101, 0x0102 -> cell
var boulders: Array = []                       # [cell, tile below]
var circle := {}                               # 1-8 -> cell
var hammer := {}                               # cell -> number of _Forest_Hammer_
var devils := {}                               # number -> [cell, tile below]
var rauru_pass = null
var faults: PackedStringArray = []

var _spawn_rooms: Dictionary                   # spawns.json
var _rooms := {}                               # "_EastA_01" -> its name in spawns.json
var _doors := {}                               # "_EastA_0120" -> [its name in spawns.json, that of its room]
var _landing := RegEx.create_from_string("^([0-9A-F]{2})([+-])([0-9A-F]{2})([+-])([0-9A-F]{2})_([0-9A-F])$")


## `own` = the built-in map: a layer that is missing in `map` comes from there
func _init(map: Dictionary, own: Dictionary, spawn_rooms: Dictionary) -> void:
	_spawn_rooms = spawn_rooms
	for r: String in spawn_rooms:
		_rooms[full(r)] = r
		for x in spawn_rooms[r].get("exits", []):
			_doors[full(str(x.name), 2)] = [str(x.name), r]
	tiles.resize(SIZE * SIZE)
	tiles.fill(WATER)
	walls.resize(SIZE * SIZE)
	area_of.resize(SIZE * SIZE)
	area_of.fill(-1)
	for l in _all_layers(map, own):
		if l[0].get("type") == "tilelayer":
			_tile_layer(str(l[0].get("name", "")), l[0].data, l[1])
		elif l[0].get("type") == "objectgroup":
			for o in l[0].objects:
				_object(str(l[0].get("name", "")), o, l[1])
	_check()


## A room or, with door = 2, an exit under the name it has in the map: the room's number has two digits there
static func full(name: String, door := 0) -> String:
	name = name.strip_edges()
	var num := name.substr(7, name.length() - 7 - door)
	return name.left(7) + "%02X" % num.hex_to_int() + name.substr(name.length() - door).to_upper() \
		if num.is_valid_hex_number() else name


static func owrc(c: Vector2i) -> int:
	return c.y << 8 | c.x


## [layer, its tilesets] in the order of the map
func _all_layers(map: Dictionary, own: Dictionary) -> Array:
	var sets := _tilesets(map)
	var out: Array = map.layers.map(func(l: Dictionary) -> Array: return [l, sets])
	var names: Array = map.layers.map(func(l: Dictionary) -> String: return str(l.get("name", "")))
	for l in map.layers:
		if l.get("type") == "group":
			faults.append("layer %s is a group, what is in it is not read" % l.get("name", ""))
	var last := -1
	for l in own.get("layers", []):
		var at := names.find(str(l.name))
		if at < 0:
			faults.append("layer %s is missing, the built-in one is used" % l.name)
			at = last + 1
			out.insert(at, [l, _tilesets(own)])
			names.insert(at, l.name)
		last = at
	return out


## [first number, place in dl_tileset, MARKER or OTHER], the highest number first
static func _tilesets(map: Dictionary) -> Array:
	var out: Array = []
	for s in map.tilesets:
		var n := str(s.get("source", s.get("name", ""))).get_file().get_basename()
		out.append([int(s.get("firstgid", 1)), PICTURES.get(n, MARKER if "tile_marker" in n else OTHER)])
	out.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	return out


## (tile, tileset) of a number in the map
static func _tile(g: Variant, sets: Array) -> Vector2i:
	var id := int(g) & SceneLoader.GID_MASK
	for s in sets:
		if id >= s[0] and id > 0:
			return Vector2i(id - s[0], s[1])
	return Vector2i(255, OTHER)


func _tile_layer(n: String, data: Array, sets: Array) -> void:
	var is_boots := "CHANGE" in n and "BOOTS01" in n                      # :757-772
	var is_hidden := "_Hidden_Exits_Help" in n                            # :700
	var is_names := "AREA_NAMES" in n                                     # :710
	var seen := {}
	var strange := false
	for i in data.size():
		var g = data[i]
		if g == 0:
			continue
		if not seen.has(g):
			seen[g] = _tile(g, sets)
		var t: Vector2i = seen[g]
		@warning_ignore("integer_division")
		var c := Vector2i(i % SIZE, i / SIZE)
		var at := c.x * SIZE + c.y
		if is_boots:
			var p := n.find("SOLID_")
			boots[c] = n.substr(p + 6, 2).hex_to_int() if p >= 0 else 0
		elif t.x == 255:
			pass
		elif is_hidden:
			hidden.append([c.x, c.y])
		elif is_names:
			area_of[at] = t.x - 160 if t.x >= 160 and t.x < 160 + AREA_NAMES.size() else -1
		elif t.y == MARKER and t.x & 128:                                 # :777
			pass
		elif n == "_Solid":                                               # :718
			walls[at] = t.x
		elif t.y <= MARKER:
			strange = true
		elif "_BG" in n:                                                  # :724
			tiles.fill(t.y << 8 | t.x)
			break
		else:
			tiles[at] = t.y << 8 | t.x
	if strange:
		faults.append("layer %s: tiles that are not from ts_Overworld_1a or ts_OverworldAnim01 are left out" % n)


func _object(n: String, o: Dictionary, sets: Array) -> void:
	var c := Vector2i(roundi(float(o.x) / 16), roundi(float(o.y) / 16) - (1 if o.has("gid") else 0))
	var where := "%s at %d,%d" % [n, c.x, c.y]
	if not Rect2i(0, 0, SIZE, SIZE).has_point(c):
		faults.append(where + ": outside the map")
		return
	if "AREA_" in n:                                                      # :484-535
		var size := Vector2i(roundi(float(o.get("width", 0)) / 16), roundi(float(o.get("height", 0)) / 16))
		var zone := {"area": n.substr(4, 7), "zone": n.right(2), "col": c.x, "row": c.y, "w": size.x, "h": size.y}
		if size.x < 1 or size.y < 1 or not _rooms.keys().any(func(r: String) -> bool: return r.begins_with(zone.area)):
			faults.append(where + ": an area has to be a rectangle in a layer with a name like AREA_WestA_01")
		else:
			zones.append(zone)
		return
	var p := {}
	for q in o.get("properties", []):
		p[q.name] = q.value
	if "_Scene_OWRC" in n:                                                # :586-615
		for r in str(p.get("_RmName", "")).split(",", false):
			rooms[full(r)] = c
		return
	var info := str(p.get("_Info", ""))
	var at := c.x * SIZE + c.y
	var t := _tile(o.get("gid", 0), sets)
	var under := tiles[at]
	if t.x != 255 and t.y > MARKER:                                       # its own picture stands on the map
		if n == "_Boulder":
			boulders.append([c, under])
		tiles[at] = t.y << 8 | t.x
	if p.has("_Solid"):                                                   # :770
		walls[at] = _num(p._Solid)
	if n == "_Boulder":
		if "_Rauru_Boulder" in info:
			rauru_pass = c
	elif n == "_Monster":
		if "_River_Devil" in info:
			devils[info.substr(2, 2).hex_to_int()] = [c, under]
	elif "_Raft" in n:
		var id := str(p.get("_Raft", "")).hex_to_int()
		if docks.has(id):
			faults.append("%s: there is another dock %04X" % [where, id])
		docks[id] = c
	elif "_Exit" in n:
		_entrance(where, p, info, c)
	_place(where, info, c)


static func _num(v: Variant) -> int:
	return str(v).to_int() if v is String else int(v)


## :858-975
func _entrance(where: String, p: Dictionary, info: String, c: Vector2i) -> void:
	for k in ["_RmName", "_AccessRm", "_AccessOw"]:
		if not p.has(k):
			faults.append("%s: it needs %s" % [where, k])
			return
	var room := full(str(p._RmName))
	if not _rooms.has(room):
		faults.append("%s: there is no room %s" % [where, p._RmName])
		return
	var access := ""
	for ch in str(p._AccessRm).to_upper():
		if ch in "0123456789ABCDEF":
			access += ch
	if access != "0":                          # "0" = Link comes out here, but does not go in
		if access.length() != 8 and access != "":
			faults.append("%s: _AccessRm needs four doors, for right, left, down, up: 20 10 20 10. FF = none" % where)
		var e: Dictionary = cells.get(c, {"access_rm": [null, null, null, null],
			"access_room": [null, null, null, null], "special_enc": false, "no_enc": false})
		e.room = _rooms[room]
		e.id = str(p._RmName)
		e.open = _num(p.get("_Open", 0))
		e.fall = FALLS.get(str(p.get("_CutScene", "0")), 0)
		e.special_enc = e.special_enc or "_Special_Encounter" in info
		e.no_enc = e.no_enc or "NO_ENCOUNTER" in info
		@warning_ignore("integer_division")
		for k in mini(4, access.length() / 2):
			var door := access.substr(2 * k, 2)
			if door == "FF":
				continue
			var x: Array = _doors.get(room + door, [])
			if x.is_empty():
				faults.append("%s: room %s has no door %s" % [where, p._RmName, door])
				continue
			e.access_rm[k] = x[0]
			e.access_room[k] = x[1]
		cells[c] = e
	for g in str(p._AccessOw).to_upper().split(",", false):
		if g.strip_edges() == "":
			continue
		var m := _landing.search(g.strip_edges())
		if m == null:
			faults.append("%s: _AccessOw has to look like 10+00+01_1 (door, rows, columns, direction)" % where)
			continue
		var to := c + Vector2i(m.get_string(5).hex_to_int() * (1 if m.get_string(4) == "+" else -1),
			m.get_string(3).hex_to_int() * (1 if m.get_string(2) == "+" else -1))
		if not rooms.has(room):
			rooms[room] = c
		landings[room + m.get_string(1)] = [to, m.get_string(6).hex_to_int()]
	if "_Rando" in info:
		shuffled[c] = true


## :976-1060: the places the story knows by their name
func _place(where: String, info: String, c: Vector2i) -> void:
	if "_Fast_Travel" in info:
		return
	for w in ["_Town", "_Palace"]:
		var at := info.find(w)
		if at >= 0:
			var id := info.substr(at + w.length()) + info.substr(2, 2)
			if places.get(id, c) != c:
				faults.append("%s: there is another %s, this one counts" % [where, info])
			places[id] = c
			return
	if "_Forest_Hammer_" in info:
		hammer[c] = info.substr(info.find("_Forest_Hammer_") + 15, 4).hex_to_int()
	elif "_Boulder_Circle_" in info:
		circle[info.substr(info.find("_Boulder_Circle_") + 16, 2).hex_to_int()] = c


func _check() -> void:
	for id: int in docks:
		var other = docks.get(id ^ 3)          # Overworld_Step.gml:329
		if other == null or (other.x != docks[id].x and other.y != docks[id].y):
			faults.append("_Raft %04X: a route needs two docks, %04X and %04X, in one row or column"
				% [id, id, id ^ 3])
	if not range(1, 9).all(func(i: int) -> bool: return circle.has(i)):
		faults.append("the boulder circle needs its eight boulders, _Boulder_Circle_01 to _08")


# ------------------------------------------------------------- the tables of res://data

func ow_world(_own: Dictionary) -> Dictionary:
	var out := {}
	for c: Vector2i in cells:
		var e: Dictionary = cells[c]
		var row := {}
		for k in ["room", "open", "access_rm", "access_room", "special_enc", "no_enc"]:
			row[k] = e[k]
		if shuffled.has(c):
			row.rando = true
		out["%d,%d" % [c.x, c.y]] = row
	return {"cells": out, "zones": zones}


## What the map does not say stays: hide_pos, axis, and which town or palace a room belongs to
func ow_exit_table(own: Dictionary) -> Dictionary:
	var out := own.duplicate()
	var north: Vector2i = places.get("_North_Palace01", Vector2i(own.north_palace[0], own.north_palace[1]))
	var no_data := owrc(north) + 16            # Overworld_init_data.gml:50
	out.north_palace = [north.x, north.y]
	out.no_exit_data = [no_data & 255, no_data >> 8]
	out.rooms = {}
	out.exits = {}
	for r: String in _spawn_rooms:
		var c = rooms.get(full(r))
		if c == null and own.place.has(r):     # set_rm_data.gml:26-172
			c = places.get(own.place[r], north)
		if c != null:
			out.rooms[r] = [c.x, c.y]
		for x in _spawn_rooms[r].get("exits", []):
			if str(x.get("goto", "")) != "OW":
				continue
			var l = landings.get(full(str(x.name), 2)) if not _spawn_rooms[r].get("encounter", 0) else null
			out.exits[x.name] = out.no_exit_data + [1] if l == null else [l[0].x, l[0].y, l[1]]
	return out


func ow_map(own: Dictionary) -> Dictionary:
	var out := own.duplicate()
	out.rafts = []
	var ids: Array = docks.keys()
	ids.sort()
	for id: int in ids:
		var b = docks.get(id ^ 3)
		if id & 3 == 1 and b != null and (b.x == docks[id].x or b.y == docks[id].y):
			out.rafts.append({"a": [docks[id].x, docks[id].y], "b": [b.x, b.y]})
	return out


static func _cell(c: Vector2i) -> Dictionary:
	return {"owrc": owrc(c), "hex": "%04X" % owrc(c), "clm": c.x, "row": c.y}


static func _named(key: String, tsrc: int) -> Dictionary:
	return {key + "_tsrc": tsrc, key + "_tile": tsrc & 255, key + "_tset": tsrc >> 8}


static func _by_owrc(a: Dictionary, b: Dictionary) -> bool:
	return a.owrc < b.owrc


func _room_at(c: Vector2i) -> Dictionary:
	var e: Dictionary = cells.get(c, {})
	return {"room": e.get("id", ""), "open_default": e.get("open", 0)}


func ow_hammer(own: Dictionary) -> Dictionary:
	var out := own.duplicate()
	var town = places.get("_New_Kasuto01")
	out.new_kasuto = {} if town == null else own.new_kasuto.merged(_cell(town).merged(_room_at(town)), true)
	out.forest_hammer = []
	for c: Vector2i in hammer:
		out.forest_hammer.append(own.forest_hammer[0].merged(
			_cell(c).merged({"value": hammer[c]}).merged(_room_at(c)), true))
	out.forest_hammer.sort_custom(_by_owrc)
	out.boulders = boulders.map(func(b: Array) -> Dictionary:
		return _cell(b[0]).merged({"state": 1}).merged(_named("under", b[1])))
	if range(1, 9).all(func(i: int) -> bool: return circle.has(i)):
		var mid := _cell(circle[1] + Vector2i(0, 3))                      # :1191
		out.circle = own.circle.merged({"owrcs": range(1, 9).map(func(i: int) -> int: return owrc(circle[i])),
			"center_owrc": mid.owrc, "center_hex": mid.hex, "center_clm": mid.clm, "center_row": mid.row}, true)
	else:
		out.circle = own.circle.merged({"owrcs": []}, true)
	out.fall_cells = []
	for c: Vector2i in cells:
		if cells[c].fall != 0:
			out.fall_cells.append(_cell(c).merged({"cutscene": "_Fall_%02X" % cells[c].fall,
				"dir": cells[c].fall, "room": cells[c].id}))
	out.fall_cells.sort_custom(_by_owrc)
	if rauru_pass == null:
		out.erase("rauru_pass")
	else:
		out.rauru_pass = [rauru_pass.x, rauru_pass.y]
	return out


func ow_flute(own: Dictionary) -> Dictionary:
	var out := own.duplicate()
	out.river_devils = []
	for i: int in devils:
		out.river_devils.append(own.river_devils[0].merged(_cell(devils[i][0]).merged(
			{"index": "%02X" % i, "rd_value": i}).merged(_named("banish", devils[i][1])), true))
	out.river_devils.sort_custom(_by_owrc)
	var c = places.get("_Three_Eye_Rock_Palace01")
	if c == null:
		out.three_eye = null
	else:
		var at := _room_at(c)
		out.three_eye = own.three_eye.merged(_cell(c).merged({"open": at.open_default, "room": at.room,
			"trigger_clm": c.x, "trigger_row": c.y - 2}), true)          # Overworld_Step.gml:549
	return out


func ow_hidden_exits(_own: Dictionary) -> Dictionary:
	return {"cells": hidden}


func ow_boots(own: Dictionary) -> Dictionary:
	var out := own.duplicate()
	out.cells = []
	for c: Vector2i in boots:
		var at := c.x * SIZE + c.y
		out.cells.append(_cell(c).merged({"solid": boots[c], "tsrc": WATER, "tile": WATER & 255,
			"tset": WATER >> 8, "def_solid": walls[at], "def_tsrc": tiles[at]}))
	out.count = out.cells.size()
	return out


func ow_area_names(own: Dictionary) -> Dictionary:
	var names: Array = own.names.duplicate()
	var at := PackedByteArray()
	at.resize(area_of.size())
	var number := {}
	for i in area_of.size():
		var n := area_of[i]
		if not number.has(n):
			var s: String = AREA_NAMES[n] if n >= 0 else "???"
			if not s in names:
				names.append(s)
			number[n] = names.find(s)
		at[i] = number[n]
	return {"w": SIZE, "h": SIZE, "names": names, "cells": Marshalls.raw_to_base64(at)}


## Where the warp flute goes and the towns the randomizer shuffles
func town_rando(own: Dictionary) -> Dictionary:
	var out := own.duplicate(true)
	for t: String in out.towns:
		var c: Vector2i = places.get(t + "01", places.get("_North_Palace01", Vector2i(63, 91)))
		out.towns[t].owrc = owrc(c)            # Overworld_init_data.gml:23-34
	return out
