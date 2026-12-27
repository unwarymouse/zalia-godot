extends "base.gd"
## G5-02, G5-04, S2: the shuffle of the palaces on a map that an adventure has changed.
## Q18, Q19. A room with an authored empty spawn list has no spawns (main.gd:6724 room_spawns, extracted from
## rm_data_init_*.gml); the randomizer's two readers have to say the same. The worlds of a seed must stay what they are:
## they were matched with the original game's.
func world(db: Dictionary, sd: int) -> String:
	var g := RandoGen.new()
	g.apply_settings(RandoGen.debug_lane_settings())
	g.generate(1, sd, db)
	return JSON.stringify(g.sd_map).md5_text()


## Where each palace is found after the shuffle of an adventure's map: {palace: {the places with a side that leads into it}},
## and the sides that lead to nothing right: into another palace than the one that stands there, or away from a cave.
func shuffled(cells: Dictionary, db: Dictionary, sd: int) -> Array:
	RandoGen._ow_world_cache = {"cells": cells}
	var g := RandoGen.new()
	g.seed_val = sd
	g.randomize_dungeon_locations(db)
	var found := {}
	var wrong := []
	for k: String in cells:
		var c := k.split(",")
		for i in 4:
			var door := str(cells[k].access_rm[i])
			var row = g.sd_map.get("%s%02X_Exit" % [RandoGen.hex_even(int(c[1]) << 8 | int(c[0])), 1 << i])
			var to := str(row if row != null else door)
			var should := door.left(7)
			for d in RandoGen.DUNGEONS:
				if k == PLACE[d.name] and door.begins_with(d.area):
					should = str(RandoGen.DUNGEONS.filter(func(x: Dictionary) -> bool: return x.name == g.sd_map["_Dungeon_Rando%sB" % d.name])[0].area)
			if to.left(7) != should or (row != null and cells[k].access_rm[i] == null):
				wrong.append([sd, k, 1 << i, to])
			elif to.begins_with("_Palc"):
				found.get_or_add(to.left(7), {})[k] = true
	RandoGen._ow_world_cache = {}
	return [found, wrong]


## The tiles of the palaces on the original map (OverworldData01.txt, _OWRC_<name>01)
const PLACE := {"_Parapa_Palace": "100,60", "_Midoro_Palace": "52,103", "_Island_Palace": "97,137", "_Maze_Island_Palace": "214,95",
	"_Palace_On_The_Sea": "184,124", "_Three_Eye_Rock_Palace": "172,171", "_Great_Palace": "126,137"}


## Palaces that an adventure has opened from one side only, or that share their tile, or have a second way in
func palaces_of_an_adventure(db: Dictionary) -> void:
	var own: Dictionary = SceneLoader.load_json("res://data/ow_world.json").cells
	var lost := []
	var wrong := []
	for place: String in PLACE.values():
		for side in 4:
			var cells := own.duplicate(true)
			for i in 4:
				if i != side:
					cells[place].access_rm[i] = null
			for sd in range(1, 11):
				var r := shuffled(cells, db, sd)
				wrong.append_array(r[1])
				if r[0].size() != 8:                       # with that of Dragmire, who is not shuffled
					lost.append([place, 1 << side, sd, r[0].size()])
	eq("G5-02", "a palace with one side open: every open side leads into the palace that is there now", wrong.slice(0, 5), [])
	eq("G5-02", "... and none of the palaces is lost", lost.slice(0, 5), [])
	wrong = []
	for side in 4:
		var cells := own.duplicate(true)
		cells[PLACE._Midoro_Palace].access_rm[side] = "_WestA_120"
		for sd in range(1, 11):
			wrong.append_array(shuffled(cells, db, sd)[1])
	eq("G5-02", "a cave on the tile of a palace, by one side: that side stays the cave's", wrong.slice(0, 5), [])
	var more := own.duplicate(true)
	more["80,91"] = {"room": "_PalcA_1", "open": 1, "access_rm": ["_PalcA_110", "_PalcA_110", "_PalcA_110", "_PalcA_110"], "access_room": ["_PalcA_1", "_PalcA_1", "_PalcA_1", "_PalcA_1"]}
	for sd in [77, 0x1234ABCD]:
		var a := shuffled(own, db, sd)
		var b := shuffled(more, db, sd)
		a[0]["_PalcA_"]["80,91"] = true
		eq("G5-04", "seed %d, a new cave into a room of a palace: the cave stays what it is, the palaces are where they are without it" % sd, b, a)


## An adventure with these files in it: {map: its text}
func adventure(maps: Dictionary) -> void:
	var at := ProjectSettings.globalize_path(SaveGame.dir) + "mod"
	for f in DirAccess.get_files_at(at + "/rm_tile_data/PalcD") if DirAccess.dir_exists_absolute(at) else PackedStringArray():
		DirAccess.remove_absolute(at + "/rm_tile_data/PalcD/" + f)
	DirAccess.make_dir_recursive_absolute(at + "/rm_tile_data/PalcD")
	for n: String in maps:
		write_text("%s/rm_tile_data/PalcD/%s.json" % [at, n], maps[n])
	ModFiles.set_roots([at])


## A map with a block in the air, at column 20, row `row`
func with_block(map: String, row: int) -> String:
	var j: Dictionary = JSON.parse_string(ModFiles.read(SceneLoader.scene_json_path(map)))
	for l in j.layers:
		if str(l.name).begins_with("SOLIDS"):
			l.data[row * int(l.width) + 20] = l.data.filter(func(g: float) -> bool: return g != 0)[0]
	return JSON.stringify(j)


## Seven rooms have another map in the second quest (quest2_files.json). An adventure that has changed the first one only
## means the room in both quests; one that has changed the second as well has two rooms. RANDO's own rows count more.
func maps_of_the_second_quest(db: Dictionary) -> void:
	const FIRST := "PalcD_025"
	const SECOND := "PalcD_026"
	var one := with_block(FIRST, 19)
	var two := with_block(SECOND, 21)
	var own := func(n: String) -> String: return ModFiles.read(SceneLoader.scene_json_path(n))
	m = boot_main()
	for a: Array in [["nothing", {}, SECOND, [0, 0]], ["the first map", {FIRST: one}, FIRST, [1, 0]], ["the second map", {SECOND: two}, SECOND, [0, 1]],
			["both maps", {FIRST: one, SECOND: two}, SECOND, [0, 1]], ["the first map, with a copy of the second beside it", {FIRST: one, SECOND: own.call(SECOND)}, FIRST, [1, 0]],
			["a copy of the first map", {FIRST: own.call(FIRST)}, SECOND, [0, 0]], ["a first map that is damaged", {FIRST: one.left(500)}, SECOND, [0, 0]]]:
		adventure(a[1])
		for quest in [1, 2]:
			SaveGame.quest_num = quest
			var tag := "an adventure changes %s, quest %d: " % [a[0], quest]
			var want: String = FIRST if quest == 1 else a[2]
			enter(m, "_PalcD_D", "", true)
			settle(m)
			eq("G6-01", tag + "the blocks in the room", [m.world.solid_at(160, 152) & 1, m.world.solid_at(160, 168) & 1], [int(FIRST in a[1] and a[0] != "a copy of the first map" and not "damaged" in a[0]), 0] if quest == 1 else a[3])
			var got := []
			for overlay in [{}, {"_PalcD_C_FileName_Quest%02X" % quest: "PalcA_002"}, {"_PalcD_D_FileName_Quest%02X" % quest: "PalcA_002"}]:
				RandoData.overlay = overlay
				got.append(SceneLoader.quest_tile_file(FIRST, "_PalcD_D"))
			RandoData.clear()
			eq("G6-01", tag + "without RANDO, with it, and with a row of its own for the room", got, [want, want, "PalcA_002"])
			eq("G6-01", tag + "RANDO takes the colours of the same map", RandoGen.room_file(db, "_PalcD_D", quest), want)
	# an adventure with a list of its own says itself which map is the second one. FIRST is changed, WestA_300 is new
	const NEW := "WestA_300"
	adventure({FIRST: one})
	var at := ProjectSettings.globalize_path(SaveGame.dir) + "mod"
	DirAccess.make_dir_recursive_absolute(at + "/rm_tile_data/WestA")
	DirAccess.make_dir_recursive_absolute(at + "/data")
	write_text("%s/rm_tile_data/WestA/%s.json" % [at, NEW], one)
	for a: Array in [["another second map, and one for a new map", {FIRST: "PalcD_010", NEW: "WestA_005"}, "PalcD_010", "WestA_005"],
			["the original's pair, and one for a new map", {FIRST: SECOND, NEW: "WestA_005"}, FIRST, "WestA_005"]]:
		write_text(at + "/data/quest2_files.json", JSON.stringify(a[1]))
		ModFiles.set_roots([at])                       # both lists are written within one second: forget the first one
		SceneLoader._q2_loaded = false
		for quest in [1, 2]:
			SaveGame.quest_num = quest
			eq("VG-2", "an adventure's own list has %s, quest %d" % [a[0], quest], [SceneLoader.quest_tile_file(FIRST, "_PalcD_D"), SceneLoader.quest_tile_file(NEW), RandoGen.room_file(db, "_PalcD_D", quest)],
				[FIRST, NEW, FIRST] if quest == 1 else [a[2], a[3], a[2]])
	DirAccess.remove_absolute(at + "/data/quest2_files.json")
	DirAccess.remove_absolute("%s/rm_tile_data/WestA/%s.json" % [at, NEW])
	SceneLoader._q2_loaded = false
	SaveGame.quest_num = 1
	ModFiles.set_roots([])
	m.free()
	for first: String in SceneLoader.load_json("res://data/quest2_files.json"):
		SaveGame.quest_num = 2
		eq("G6-01", first + " without an adventure: the original's second map", SceneLoader.quest_tile_file(first), SceneLoader.load_json("res://data/quest2_files.json")[first])
	SaveGame.quest_num = 1


## A way out: where Link comes out by it, as _travel_commit and _travel_to_ow of main.gd read the rows of a file and the map.
func comes_out(row: Dictionary, lands: Dictionary, x: Dictionary) -> String:
	var g := str(row.get(x.name + "_goto_reen", x.goto))
	if g != "OW" and not g.begins_with("_OvrwA_"):
		return g
	var c = row.get(x.name + "_OWRC")
	return "%d,%d" % ([int(c) & 255, int(c) >> 8] if c != null else [lands[x.name][0], lands[x.name][1]])


func way_out(name: String, num: int, to: String) -> Dictionary:
	return {"name": name, "num": num, "type": 0, "x": -2 if num & 32 else 129, "y": -32, "w": 2, "h": 96, "spawn_x": 2 if num & 32 else 124, "spawn_y": 22, "goto": to, "open": 1}


## An adventure with more ways out of the palaces than the original has: those belong to the place they lead to, wherever RANDO
## puts the palace. Its ways out in the original (Rando_generate.gml:510-537) lead to the palace, as ever.
func more_ways_out() -> void:
	var rooms := {}
	var own: Dictionary = JSON.parse_string(ModFiles.read("res://data/spawns.json")).rooms
	for w: Array in [["_PalcA_1", 32, "OW"], ["_PalcE_3", 33, "OW"], ["_PalcC_2", 33, "_WestA_F010"], ["_PalcB_2", 33, "_PalcE_221"], ["_PalcE_2", 33, "_PalcB_221"]]:
		rooms[w[0]] = {"exits": own[w[0]].exits + [way_out("%s%02X" % [w[0], w[1]], w[1], w[2])]}
	rooms["_WestA_F0"] = {"tile": "WestA_100", "exits": [way_out("_WestA_F010", 16, "_PalcC_221"), way_out("_WestA_F020", 32, "OW")]}
	var map: Dictionary = JSON.parse_string(ModFiles.read(OWMapFile.MAP))
	var palaces: Array = map.layers.filter(func(l: Dictionary) -> bool: return l.name == "_Exit_Palace")[0].objects
	# {room: [column, row, sides, where he comes out]}: three caves, one of them right beside the palace it leads into, a boss whose
	# door leads to a hill far away, and Link beside the palace instead of on it when he leaves that of Three Eye Rock by its first door
	for t: Array in [["_PalcA_01", 80, 91, "20 20 20 20", "20+00+00_4"], ["_WestA_F0", 83, 91, "20 20 20 20", "20+00+00_4"], ["_PalcE_03", 185, 125, "21 21 21 21", "21+00+00_4"],
			["_PalcD_0D", 86, 91, "0", "10+00+00_1"], ["_PalcF_00", 172, 171, "20 20 20 20", "20+00-01_8"]]:
		var there := palaces.filter(func(o: Dictionary) -> bool: return o.properties.any(func(q: Dictionary) -> bool: return q.name == "_RmName" and q.value == t[0]))
		var o: Dictionary = there[0] if there else palaces[0].duplicate(true)
		if there.is_empty():
			palaces.append(o)
		o.x = t[1] * 16
		o.y = (t[2] + 1) * 16
		for q in o.properties:
			q.value = {"_RmName": t[0], "_AccessRm": t[3], "_AccessOw": t[4], "_Info": q.value if there else "0"}.get(q.name, q.value)
	var at := ProjectSettings.globalize_path(SaveGame.dir) + "ways"
	for d in ["data", "ow_tile_data"]:
		DirAccess.make_dir_recursive_absolute(at.path_join(d))
	write_text(at + "/data/spawns.json", JSON.stringify({"rooms": rooms}))
	write_text(at + "/ow_tile_data/OvrwA_00.json", JSON.stringify(map))
	ModFiles.set_roots([at])
	RandoGen._ow_world_cache = {}
	var db: Dictionary = SceneLoader.load_json("res://data/spawns.json")
	var lands: Dictionary = SceneLoader.load_json("res://data/ow_exit_table.json").exits
	eq("S2", "setup: the adventure's five ways out to the map, and no mistake in it", [[lands["_PalcA_120"], lands["_PalcE_321"], lands["_WestA_F020"], lands["_PalcD_D10"], lands["_PalcF_0020"]], OWMapFile.changed().faults],
		[[[80.0, 91.0, 4.0], [185.0, 125.0, 4.0], [83.0, 91.0, 4.0], [86.0, 91.0, 1.0], [171.0, 171.0, 8.0]], PackedStringArray()])
	const STAY := {"_PalcA_120": "80,91", "_PalcE_321": "185,125", "_PalcC_221": "_WestA_F010", "_WestA_F010": "_PalcC_221", "_WestA_F020": "83,91",
		"_PalcB_221": "_PalcE_221", "_PalcE_221": "_PalcB_221", "_PalcD_D10": "86,91"}
	const HOME := {"_PalcA_0020": "_Parapa_Palace", "_PalcA_D10": "_Parapa_Palace", "_PalcB_0010": "_Midoro_Palace", "_PalcB_1410": "_Midoro_Palace", "_PalcC_0020": "_Island_Palace",
		"_PalcC_E10": "_Island_Palace", "_PalcD_0020": "_Maze_Island_Palace", "_PalcE_0020": "_Palace_On_The_Sea", "_PalcE_0010": "_Palace_On_The_Sea", "_PalcE_610": "_Palace_On_The_Sea",
		"_PalcF_0020": "_Three_Eye_Rock_Palace", "_PalcF_1610": "_Three_Eye_Rock_Palace", "_PalcG_0020": "_Great_Palace", "_PalcG_3C10": "_Great_Palace"}
	var exits := {}
	for r: String in db.rooms:
		for x: Dictionary in db.rooms[r].get("exits", []):
			exits[x.name] = x
	var away := []
	var home := []
	var moved := {}
	var played := {}
	for sd in range(1, 21):
		var g := RandoGen.new()
		g.seed_val = sd
		g.randomize_dungeon_locations(db)
		# :538-548: the way out behind the boss of the palace that stands at the Great Palace's place leads to the end of the game
		var last := str(g._dungeon_by_name(g.sd_map["_Dungeon_Rando_Great_PalaceB"]).boss) + "10"
		for n: String in STAY:
			var to := comes_out(g.sd_map, lands, exits[n])
			if to != (STAY[n] if n != last else "_EastA_C020"):
				away.append([sd, n, to])
		for n: String in HOME:
			var now: String = g.sd_map["_Dungeon_Rando%sA" % HOME[n]]
			var want: String = PLACE[now] if now != HOME[n] or n != "_PalcF_0020" else "171,171"
			var to := comes_out(g.sd_map, lands, exits[n])
			if now != HOME[n]:
				moved[HOME[n]] = true
			if to != (want if n != last else "_EastA_C020"):
				home.append([sd, n, to, want])
		if played.is_empty() and ["_Parapa_Palace", "_Island_Palace", "_Maze_Island_Palace"].all(func(p: String) -> bool: return g.sd_map["_Dungeon_Rando%sA" % p] != p) and last != "_PalcD_D10":
			played = g.sd_map
	eq("S2", "20 seeds of an adventure: its caves, its rooms, its doors between palaces and its hill are where they are without RANDO", away.slice(0, 6), [])
	eq("S2", "... and the palaces' own ways out lead to where the palace is", home.slice(0, 6), [])
	eq("S2", "... each of the seven was somewhere else at least once", moved.size(), 7)
	# the same in the game, by the keys: in by the cave and out again
	m = boot_main()
	Player.debug_invincible = true
	RandoData.overlay = played
	overworld(m, Vector2i(80, 90))
	step(m, 40, GameInput.D)
	settle(m)
	eq("S2", "in the game: the cave leads into the first palace", m.current_room, "_PalcA_1")
	var out := []
	for w: Array in [["_PalcA_1", "_PalcA_120"], ["_PalcD_D", "_PalcD_D10"], ["_PalcA_00", "_PalcA_0020"]]:
		enter(m, w[0], w[1])
		settle(m)
		m._travel(m._find_exit(w[0], w[1]))
		step(m, 120)
		out.append([m.mode, m.ow_player.cell() if m.ow_player != null else Vector2i.ZERO])
	var p: PackedStringArray = PLACE[played["_Dungeon_Rando_Parapa_PalaceA"]].split(",")
	eq("S2", "... and back to it; the boss's door to its hill; the first door to where the palace is now", out, [[m.Mode.OVERWORLD, Vector2i(80, 91)], [m.Mode.OVERWORLD, Vector2i(86, 91)],
		[m.Mode.OVERWORLD, Vector2i(int(p[0]), int(p[1]))]])
	m.free()
	RandoData.clear()
	ModFiles.set_roots([])
	RandoGen._ow_world_cache = {}


func run() -> void:
	var db: Dictionary = SceneLoader.load_json("res://data/spawns.json")
	palaces_of_an_adventure(db)
	more_ways_out()
	maps_of_the_second_quest(db)
	var bare := []
	for r in db.rooms:
		if db.rooms[r].has("spawns") and db.rooms[r].spawns.is_empty() and db.tiles.get(str(db.rooms[r].get("tile", "")), {}).get("spawns", []).size():
			bare.append(r)
	note("rooms without spawns on a tile that has some: %s" % [bare])
	var rows := RandoGen.room_rows(db)
	eq("Q18", "room_rows gives them rows", bare.filter(func(r): return rows[r].size() > 0), [])
	m = boot_main()
	eq("Q18", "_rando_spawn_row gives them rows",
		bare.filter(func(r): return not m._rando_spawn_row(r + "_PRIO00").is_empty() or not m._rando_spawn_row(r + "_PRXM00").is_empty()), [])
	m.free()
	var clean := db.duplicate(true)
	for r in bare:
		clean.rooms[r].spawns = [{"obj": "none", "ver": 1, "trigger": "PRXM"}]      # an own row that is nothing: the tile's stay out
	for sd in [1, 777, 123456789]:
		eq("Q18", "seed %d builds the same world with and without those rows" % sd, world(db, sd), world(clean, sd))
	# Q19: a custom skin's sword pixel one step beside a base colour is no base colour (the shader swaps below 0.0037 =
	# less than 1/255), so from_file has nothing to do there.
	var b: Color = Player.base_colors()[0]
	var near := Color8(b.r8, b.g8 - 1 if b.g8 > 0 else 1, b.b8)
	var img := Image.create(PCSkins.COLS * PCSkins.CELL, 16 * PCSkins.CELL, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(0, 8 * PCSkins.CELL, 4, 4), near)
	var out := PCSkins.from_file(img)
	eq("Q19", "a sword pixel 1/255 beside a base colour stays", out.get_pixel(1, 4 * PCSkins.CELL + 1).to_html(), near.to_html())
