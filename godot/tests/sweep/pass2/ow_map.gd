extends "res://tests/sweep/pass2/mod_files.gd"
## The overworld from its map for Tiled (scripts/ow_map_tables.gd): the built-in map gives the built-in tables,
## which come from the original's other files, and a changed map moves what was moved in it and nothing else.

const FIRST := 1                               # number of tile 0 of ts_Overworld_1a in the map
var own_map: Dictionary


func run() -> void:
	folder = ProjectSettings.globalize_path(SaveGame.dir) + "mod"
	own_map = JSON.parse_string(ModFiles.read(OWMapFile.MAP))
	built_in()
	moved()
	in_the_moved_world()
	overlap()
	randomizer()
	with_tables()
	mistakes()
	wipe()


func own(path: String) -> Variant:
	return JSON.parse_string(ModFiles.read(path))


func built_in() -> void:
	ModFiles.set_roots([])
	var t := OWMapTables.new(own_map, own_map, own("res://data/spawns.json").rooms)
	eq("MAP", "the built-in map has no mistakes", t.faults, PackedStringArray())
	for p: String in OWMapFile.TABLES:
		var made = JSON.parse_string(JSON.stringify(t.call(OWMapFile.TABLES[p], own(p)), "", false))
		var want = own(p)
		if not eq("MAP", "%s comes out of the built-in map as it is" % p.get_file(), made == want, true):
			for k in want:
				if made.get(k) != want[k]:
					note("%s: %s / %s" % [k, str(made.get(k)).left(300), str(want[k]).left(300)])
	var land := OWMapFile.terrain()
	var other := 0
	for i in 65536:
		var wall := 0 if t.walls[i] == 0 else (2 if t.boots.has(Vector2i(i / 256, i % 256)) else 1)
		if t.tiles[i] != (land.cells[2 * i + 1] << 8 | land.cells[2 * i]) or wall != land.solid[i]:
			other += 1
	eq("MAP", "every tile and wall too", other, 0)


func layer(m: Dictionary, name: String) -> Dictionary:
	for l in m.layers:
		if l.name == name:
			return l
	return {}


## The things of a layer that stand on (x, y)
func at(m: Dictionary, name: String, x: int, y: int) -> Array:
	return layer(m, name).objects.filter(func(o: Dictionary) -> bool: return o.x == x * 16 and o.y == (y + 1) * 16)


func set_prop(o: Dictionary, name: String, v: Variant) -> void:
	for p in o.properties:
		if p.name == name:
			p.value = v


## Rauru four columns to the left, a cave with a room of its own, and a shorter raft route
func moved_map() -> Dictionary:
	var m: Dictionary = own_map.duplicate(true)
	for o in at(m, "_Exit_Town", 86, 93):
		o.x -= 4 * 16
	layer(m, "main1").data[93 * 256 + 86] = FIRST + 0x30          # a wood where the town was
	var cave: Dictionary = at(m, "_Exit_WestA", 101, 105)[0].duplicate(true)
	cave.x = 80 * 16
	cave.y = 91 * 16
	cave.gid = FIRST + 0xC0
	for p in [["_RmName", "_WestA_F0"], ["_AccessRm", "20 FF FF FF"], ["_AccessOw", "20+00-01_2"], ["_Open", 1],
			["_Info", "0"], ["_CutScene", "0"]]:
		set_prop(cave, p[0], p[1])
	layer(m, "_Exit_WestA").objects.append(cave)
	at(m, "_Raft", 129, 116)[0].x = 120 * 16
	return m


const NEW_ROOM := {"rooms": {"_WestA_F0": {"tile": "WestA_100", "exits": [{"name": "_WestA_F020", "num": 32, "type": 0,
	"x": -2, "y": -32, "w": 2, "h": 96, "spawn_x": 2, "spawn_y": 22, "goto": "OW", "open": 1}]}}}


func moved() -> void:
	mod({"ow_tile_data/OvrwA_00.json": moved_map(), "data/spawns.json": NEW_ROOM})
	var world: Dictionary = own("res://data/ow_world.json")
	world.cells["82,93"] = world.cells["86,93"]
	world.cells.erase("86,93")
	world.cells["80,90"] = {"room": "_WestA_F0", "open": 1.0, "access_rm": ["_WestA_F020", null, null, null],
		"access_room": ["_WestA_F0", null, null, null], "special_enc": false, "no_enc": false}
	eq("MAP", "ow_world: the town at its new place, the new cave, the rest as it was", json("res://data/ow_world.json") == world, true)
	var x: Dictionary = own("res://data/ow_exit_table.json")
	var town: Array = x.rooms.keys().filter(func(r: String) -> bool: return x.rooms[r] == [86.0, 93.0])
	eq("MAP", "Rauru's streets and houses belong to the town's cell", ["_TownA_1" in town, "_TownA_41" in town, town.size() > 5], [true, true, true])
	for r in town:
		x.rooms[r] = [82.0, 93.0]
	x.rooms["_WestA_F0"] = [80.0, 90.0]
	x.exits["_TownA_120"] = [82.0, 93.0, 2.0]
	x.exits["_TownA_210"] = [82.0, 93.0, 1.0]
	x.exits["_WestA_F020"] = [79.0, 90.0, 2.0]
	eq("MAP", "ow_exit_table: he comes out at the new places", json("res://data/ow_exit_table.json") == x, true)
	var warp: Dictionary = own("res://data/town_rando.json")
	warp.towns["_Rauru"].owrc = float(93 << 8 | 82)
	eq("MAP", "town_rando: the warp flute goes to the new place", json("res://data/town_rando.json") == warp, true)
	var sea: Dictionary = own("res://data/ow_map.json")
	sea.rafts[0].b = [120.0, 116.0]
	eq("MAP", "ow_map: the raft route ends earlier", json("res://data/ow_map.json") == sea, true)
	for p in ["ow_hammer.json", "ow_flute.json", "ow_hidden_exits.json", "ow_boots.json", "ow_tile_data/ow_area_names.json"]:
		eq("MAP", "%s: nothing moved" % p, json("res://data/" + p) == own("res://data/" + p), true)
	ModFiles.set_roots([])
	var before := OWMapFile.terrain()
	ModFiles.set_roots([folder])
	var after := OWMapFile.terrain()
	var other := {}
	for i in 65536:
		if after.cells[2 * i] != before.cells[2 * i] or after.solid[i] != before.solid[i]:
			other["%d,%d" % [i / 256, i % 256]] = [after.cells[2 * i], after.cells[2 * i + 1], after.solid[i]]
	eq("MAP", "the picture of the town, the cave and the pier moved with them; the pier's old place is what lies under it",
		[other.keys(), other["82,93"], other["86,93"], other["80,90"], other["120,116"]],
		[["80,90", "82,93", "86,93", "120,116", "129,116"], [0xE9, 4, 0], [0x30, 4, 0], [0xC0, 4, 0], [0xB0, 4, 0]])
	eq("MAP", "the log names the two files and no mistake", log_text().split("\n", false).size(), 2)


func walk(m: Node, held: int, most := 200) -> void:
	for i in most:
		step(m, 1, held)
		if m.ow_player == null or m.mode != m.Mode.OVERWORLD:
			break
	settle(m)


func in_the_moved_world() -> void:
	mod({"ow_tile_data/OvrwA_00.json": moved_map(), "data/spawns.json": NEW_ROOM})
	fresh_tiles()
	OWPlayer._warp_dests = []
	var m := boot_main()
	enter(m, "_WestA_00", "", true)
	settle(m)
	overworld(m, Vector2i(81, 93))
	walk(m, GameInput.R)
	eq("MAP", "walking right into the moved town", m.current_room, "_TownA_1")
	m._travel_to_ow({"name": "_TownA_120", "goto": "OW"})
	eq("MAP", "... and out of it again", [m.ow_player.cell(), m.ow_pc_dir], [Vector2i(82, 93), 2])
	overworld(m, Vector2i(79, 90))
	walk(m, GameInput.R)
	eq("MAP", "walking right into the new cave", m.current_room, "_WestA_F0")
	m._travel_to_ow({"name": "_WestA_F020", "goto": "OW"})
	eq("MAP", "... and out of it again", [m.ow_player.cell(), m.ow_pc_dir], [Vector2i(79, 90), 2])
	OWPlayer._warp_load_dests()
	eq("MAP", "the warp flute's first town", OWPlayer._warp_dests[0].slice(0, 2), ["_Rauru", 93 << 8 | 82])
	var items := Player.items
	Player.items = 4
	overworld(m, Vector2i(100, 116))
	var sailed := false
	for i in 900:
		step(m, 1, 0 if sailed else GameInput.R)
		sailed = sailed or m.ow_player.rafting
		if sailed and not m.ow_player.rafting:
			break
	eq("MAP", "the raft lands at the new pier", [sailed, m.ow_player.cell()], [true, Vector2i(120, 116)])
	Player.items = items
	m.queue_free()
	OWPlayer._warp_dests = []


## The same seed on a map with a town and a palace moved: the same world, with these two places moved in it.
## (A new room would change it: each room draws its own colours.)
func randomizer() -> void:
	var worlds: Array = []
	for changed in [false, true]:
		if changed:
			var m := moved_map()
			for o in at(m, "_Exit_Palace", 100, 60):
				o.x -= 2 * 16
			mod({"ow_tile_data/OvrwA_00.json": m})
		else:
			ModFiles.set_roots([])
		RandoGen._ow_world_cache = {}
		RandoGen._town_db_cache = {}
		worlds.append(JSON.stringify(RandoGen.build_world(3, 0x1234ABCD, [1, 2], RandoGen.debug_lane_settings()).full))
	RandoGen._ow_world_cache = {}
	RandoGen._town_db_cache = {}
	var town := RegEx.create_from_string("(?<![0-9A-F])5D56")
	var want: String = town.sub(worlds[0], "5D52", true).replace("3C64", "3C62")
	want = want.replace(str(93 << 8 | 86), str(93 << 8 | 82)).replace(str(60 << 8 | 100), str(60 << 8 | 98))
	eq("MAP", "the randomizer: both places are in the seed", [want != worlds[0], worlds[0].length() > 100000], [true, true])
	eq("MAP", "... and it differs from that of the built-in map in these two cells only", worlds[1] == want, true)


## Tables in data/ go over the map, but only with what is changed in them
## Two areas on the same tile, as only an adventure has them. Overworld_init_data_1.gml:535 writes them one over the other,
## so the last of the map gives the name; Overworld_enc_inst_update.gml:175-195 goes through the parts of that one in the
## order of their numbers.
func overlap() -> void:
	var m: Node = load("res://scripts/main.gd").new()
	var zone := func(area: String, number: String, x: int) -> Dictionary:
		return {"area": area, "zone": number, "col": x, "row": 0, "w": 10, "h": 10}
	m.ow_world = {"zones": [zone.call("_EastA_", "03", 0), zone.call("_WestA_", "02", 5), zone.call("_WestA_", "01", 8)]}
	eq("MAP", "one area alone gives its name", m._ow_zone_name(2, 2), "_EastA_03")
	eq("MAP", "of two areas the last of the map", m._ow_zone_name(6, 2), "_WestA_02")
	eq("MAP", "of three as well", m._ow_zone_name(9, 2), "_WestA_01")
	eq("MAP", "outside there is none", m._ow_zone_name(30, 2), "")
	m.ow_world.zones.reverse()
	eq("MAP", "in the other order the other one", m._ow_zone_name(9, 2), "_EastA_03")
	eq("MAP", "the rooms are those of the lowest number", m._ow_zone("_WestA_", Vector2i(9, 2)), "_WestA_01")
	m.ow_world.zones.reverse()
	eq("MAP", "in every order of the map", m._ow_zone("_WestA_", Vector2i(9, 2)), "_WestA_01")
	m.free()


func with_tables() -> void:
	var world: Dictionary = own("res://data/ow_world.json")
	mod({"ow_tile_data/OvrwA_00.json": moved_map(), "data/spawns.json": NEW_ROOM, "data/ow_world.json": JSON.stringify(world, "  ")})
	eq("MAP", "an unchanged table next to the changed map: the map counts",
		[json("res://data/ow_world.json").cells.has("82,93"), "ow_world.json" in log_text()], [true, false])
	world.cells["100,60"].open = 0
	mod({"ow_tile_data/OvrwA_00.json": moved_map(), "data/spawns.json": NEW_ROOM, "data/ow_world.json": JSON.stringify(world, "  ")})
	var got: Dictionary = json("res://data/ow_world.json").cells
	eq("MAP", "one entry changed in it: this entry counts, the rest comes from the map",
		[got["100,60"].open, got.has("82,93"), got.has("80,90"), got.has("86,93")], [0.0, true, true, false])
	mod({"ow_tile_data/OvrwA_00.json": moved_map(), "data/ow_world.json": {"cells": {"82,93": null, "1,1": null}}})
	got = json("res://data/ow_world.json").cells
	eq("MAP", "null takes an entrance of the map away", [got.has("82,93"), got.has("1,1")], [false, false])


func mistakes() -> void:
	var m: Dictionary = own_map.duplicate(true)
	m.layers.erase(layer(m, "_Boulder"))
	set_prop(at(m, "_Exit_EastA", 157, 157)[0], "_RmName", "_EastA_FE")
	set_prop(at(m, "_Exit_EastA", 159, 164)[0], "_AccessRm", "20 10")
	set_prop(at(m, "_Exit_EastA", 143, 140)[0], "_AccessRm", "33 10 20 10")
	set_prop(at(m, "_Exit_EastA", 143, 140)[0], "_AccessOw", "right")
	at(m, "_Raft", 129, 116)[0].x = 300 * 16
	layer(m, "main1").data[0] = 514                                # a tile of ts_Numbers_1a
	mod({"ow_tile_data/OvrwA_00.json": m})
	var own_world: Dictionary = own("res://data/ow_world.json")
	var got: Dictionary = json("res://data/ow_world.json")
	eq("MAP", "a cave to a room that is not there is left out, the others stay",
		[got.cells.has("157,157"), got.cells.size()], [false, own_world.cells.size() - 1])
	eq("MAP", "a door that is not there: only this way in is shut", got.cells["143,140"].access_rm,
		[null] + own_world.cells["143,140"].access_rm.slice(1))
	eq("MAP", "a layer that is missing comes from the program", json("res://data/ow_hammer.json") == own("res://data/ow_hammer.json"), true)
	eq("MAP", "a raft route with one dock is none", json("res://data/ow_map.json").rafts.size(), own("res://data/ow_map.json").rafts.size() - 1)
	var log := log_text()
	for s in ["layer _Boulder is missing", "_Exit_EastA at 157,157: there is no room _EastA_FE", "at 159,164: _AccessRm needs",
			"at 143,140: room _EastA_02 has no door 33", "at 143,140: _AccessOw has to look like", "_Raft at 300,116: outside the map",
			"_Raft 0101: a route needs two docks", "layer main1: tiles that are not from"]:
		eq("MAP", "the log says: %s" % s, s in log, true)
	eq("MAP", "... each once, and nothing else", log.split("\n", false).size(), 9)
	m = own_map.duplicate(true)
	m.width = 300
	mod({"ow_tile_data/OvrwA_00.json": m})
	eq("MAP", "a map of another size: the built-in one", [ModFiles.text(OWMapFile.MAP) == ModFiles.read(OWMapFile.MAP),
		"has to stay 256 x 256" in log_text()], [true, true])
