extends "res://tests/sweep/pass2/ow_map.gd"
## The overworld in the editor, without a screen (editor/ow_book.gd): what it reads off the map is what the game makes of
## it (OWMapTables), and what it writes is played. Moving things has a file of its own, as it takes the longest:
## editor_ow_moves.gd, which takes its helpers from here.

const B := "BOOK"
var p: ModProject
var project := 0


func run() -> void:
	parts([reading, noticing, tiles_and_walls, whose_wall, other_numbers, strokes, looking_changes_nothing, words, as_the_original, making,
		doors_of_houses, one_door_two_places, second_ends, places_of_the_story, areas, meetings, copies_of_rooms, ways_inside, names_in_use, problems, no_way_on, a_layer_without_name, back_and_forth, how_much_memory, in_the_game])


## Each of these begins with an adventure of its own.
func parts(list: Array[Callable]) -> void:
	folder = ProjectSettings.globalize_path(SaveGame.dir) + "mod"
	own_map = JSON.parse_string(ModFiles.read(OWMapFile.MAP))
	ModInfo.place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	wipe(ModInfo.place)
	for part in list:
		part.call()
	wipe(ModInfo.place)
	ModFiles.set_roots([])


## An adventure without anything in it
func new_project() -> void:
	project += 1
	p = ModProject.new()
	eq(B, "a new adventure", p.open("m%d" % project), "")


## What the game makes of the map as it is now, worked out from nothing
func anew(of := p) -> OWMapTables:
	return OWMapTables.new(of.data(OWBook.PATH), of.own(OWBook.PATH), of.data(RoomBook.ROOMS).rooms)


const SAID := ["tiles", "walls", "area_of", "boots", "hidden", "zones", "cells", "shuffled", "rooms", "landings", "places",
	"docks", "boulders", "circle", "hammer", "devils", "rauru_pass", "faults"]


## The names of what two of them say differently, the tables of the game made from them among it
func apart(a: OWMapTables, b: OWMapTables) -> Array:
	var out := SAID.filter(func(k: String) -> bool: return a.get(k) != b.get(k))
	for path: String in OWMapFile.TABLES:
		if JSON.stringify(a.call(OWMapFile.TABLES[path], own(path))) != JSON.stringify(b.call(OWMapFile.TABLES[path], own(path))):
			out.append(path.get_file())
	return out


func entrance(room: String, at := Vector2i(-1, -1)) -> Dictionary:
	for e: Dictionary in OWBook.entrances(p):
		if e.room == room and (at.x < 0 or e.cell == at):
			return e
	return {}


func thing(kind: String, c: Vector2i) -> Dictionary:
	for e: Dictionary in OWBook.things(p):
		if e.kind == kind and e.cell == c:
			return e
	return {}


func land(c: Vector2i) -> Array:
	return [OWBook.tables(p).tiles[c.x * 256 + c.y], OWBook.tables(p).walls[c.x * 256 + c.y]]


func tile(what: String, c: Vector2i) -> int:
	return int(OWBook.map(p).layers[OWBook.layer(p, what)].data[c.y * 256 + c.x])


## The places at which the map of the adventure has other tiles than the built-in one: {layer: [place, ...]}
func painted() -> Dictionary:
	var out := {}
	for i in own_map.layers.size():
		if own_map.layers[i].type == "tilelayer":
			var off := OWBook.unlike(own_map.layers[i].data, OWBook.map(p).layers[i].data)
			if not off.is_empty():
				out[own_map.layers[i].name] = Array(off).map(func(at: int) -> Vector2i: return Vector2i(at % 256, at / 256))
	return out


func field(e: Dictionary, name: String) -> Variant:
	for q in p.at(OWBook.PATH, ["layers", e.layer, "objects", e.at, "properties"]):
		if q.name == name:
			return q.value
	return null


func zone(name: String, i := 0) -> Dictionary:
	return OWBook.zones(p).filter(func(z: Dictionary) -> bool: return z.name == name)[i]


## A map as Tiled writes it after somebody has added a picture before the others: every number is another one
func renumbered(m: Dictionary) -> Dictionary:
	var out := m.duplicate(true)
	for s in out.tilesets:
		s.firstgid += 512
	out.tilesets.append({"firstgid": 1, "source": "../tiled/mine.tsx"})
	for l in out.layers:
		if l.type == "tilelayer":
			l.data = l.data.map(func(g: float) -> float: return g + 512 if g != 0 else 0.0)
		for o in l.get("objects", []):
			if o.has("gid"):
				o.gid += 512
	return out


func usec(f: Callable) -> int:
	var from := Time.get_ticks_usec()
	f.call()
	return Time.get_ticks_usec() - from


func middle(list: Array) -> float:
	list.sort()
	return list[list.size() / 2] / 1000.0


# ------------------------------------------------------------------ 1. reading
func reading() -> void:
	new_project()
	eq(B, "every name of a layer in OWBook is one in the map", [OWBook.GROUND, OWBook.WALLS, OWBook.NAMES, OWBook.BOOTS, OWBook.SPARKLES, "x"].map(
		func(n: String) -> bool: return OWBook.layer(p, n) >= 0), [true, true, true, true, true, false])
	var said := SAID.duplicate()
	for v: Dictionary in anew().get_property_list():
		if v.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not v.name.begins_with("_"):
			said.erase(v.name)
	eq(B, "this test looks at everything that OWMapTables says", [said, anew().get_property_list().filter(func(v: Dictionary) -> bool:
		return v.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not v.name.begins_with("_")).size()], [[], SAID.size()])
	var t := OWBook.tables(p)
	eq(B, "the tables of the map in the editor are those of the game", apart(t, anew()), [])
	var all := OWBook.things(p)
	var count := {}
	for e: Dictionary in all:
		count[e.kind] = count.get(e.kind, 0) + 1
	eq(B, "everything that stands on the map, by kind", count, {"entrance": 268, "scene": 56, "boulder": 18, "dock": 14, "monster": 1})
	var list := OWBook.entrances(p)
	eq(B, "the entrances are those among the things", list, all.filter(func(e: Dictionary) -> bool: return e.kind == "entrance"))
	eq(B, "each says where it stands in the map", all.filter(func(e: Dictionary) -> bool:
		return p.at(OWBook.PATH, ["layers", e.layer, "objects", e.at, "id"]) != float(e.id)), [])
	like_the_game(list, t)
	var dock: Dictionary = all.filter(func(e: Dictionary) -> bool: return e.kind == "dock")[1]
	eq(B, "a dock knows its route", [dock.cell, dock.route, t.docks[dock.route.hex_to_int()]], [Vector2i(129, 116), "0102", Vector2i(129, 116)])
	var many: Dictionary = all.filter(func(e: Dictionary) -> bool: return e.kind == "scene" and e.rooms.size() == 5)[0]
	eq(B, "a place for the pause map knows its rooms as spawns.json names them", [many.cell, many.rooms],
		[Vector2i(59, 91), ["_WestA_19", "_WestA_48", "_WestA_49", "_WestA_3D", "_WestA_3E"]])
	eq(B, "every rectangle of the areas", [OWBook.zones(p).map(func(z: Dictionary) -> Dictionary:
		return {"area": "_%s_" % z.name.left(5), "zone": z.name.right(2), "col": z.rect.position.x, "row": z.rect.position.y, "w": z.rect.size.x, "h": z.rect.size.y}) == t.zones,
		t.zones.size()], [true, 21])
	eq(B, "nothing is changed by looking", [p.can_undo(), p.unsaved()], [false, false])


## All entrances, as OWBook takes them apart, against what the game does with them
func like_the_game(list: Array, t: OWMapTables) -> void:
	var ways := {}                             # cell -> the four doors, one entrance after the other
	var rooms := {}
	var open := {}
	var lands := {}
	for e: Dictionary in list:
		for l: Dictionary in e.lands:
			lands[OWMapTables.full(l.door, 2)] = [e.cell + l.by, l.dir]
		if p.at(OWBook.PATH, ["layers", e.layer, "objects", e.at, "properties", 1, "value"]) == "0":
			eq(B, "%s at %s: he only comes out there" % [e.room, e.cell], e.doors, ["", "", "", ""])
			continue
		var w: Array = ways.get_or_add(e.cell, ["", "", "", ""])
		for i in 4:
			if e.doors[i] != "":
				w[i] = e.doors[i]
		rooms[e.cell] = e.room
		open[e.cell] = [e.open, e.falls]
	var off := []
	for c: Vector2i in t.cells:
		var g: Dictionary = t.cells[c]
		if ways.get(c) != g.access_rm.map(func(d: Variant) -> String: return "" if d == null else d) or rooms.get(c) != g.room \
				or open.get(c) != [g.open == 1, g.fall]:
			off.append([c, ways.get(c), g])
	eq(B, "room, doors, open or shut and falls of each cell are what the game has there", [off, ways.size()], [[], t.cells.size()])
	eq(B, "... and the place outside of each door", [lands == t.landings, lands.size()], [true, t.landings.size()])


## Two adventures, a room that comes and goes, changes in the middle of a step
func noticing() -> void:
	new_project()
	var first := p
	var t := OWBook.tables(p)
	eq(B, "asked twice, worked out once", is_same(OWBook.tables(p), t), true)
	var at := OWBook.layer(p, OWBook.GROUND)
	p.put(OWBook.PATH, ["layers", at, "data", 91 * 256 + 70], 49)
	eq(B, "a tile that is changed", [t.tiles[70 * 256 + 91] == 0x430, OWBook.tables(p).tiles[70 * 256 + 91]], [false, 0x430])
	new_project()
	eq(B, "another adventure has its own map", [OWBook.tables(p).tiles == t.tiles, apart(OWBook.tables(p), anew())], [true, []])
	eq(B, "... and the first one still its own", OWBook.tables(first).tiles[70 * 256 + 91], 0x430)
	p.begin("a step that is not over")
	p.put(RoomBook.ROOMS, ["rooms", "_EastA_1"], ModProject.GONE)
	eq(B, "a room is gone: the tables know it at once", ["there is no room _EastA_01" in " ".join(OWBook.tables(p).faults), apart(OWBook.tables(p), anew())], [true, []])
	p.commit()
	p.undo()
	eq(B, "... and again when it is back", [OWBook.tables(p).faults.size(), apart(OWBook.tables(p), anew())], [0, []])
	p.put(RoomBook.ROOMS, ["rooms", "_EastA_1", "exits", 0, "goto"], "_EastA_210")
	eq(B, "a door that leads somewhere else", apart(OWBook.tables(p), anew()), [])
	p.put(RoomBook.ROOMS, [], p.data(RoomBook.ROOMS).duplicate(true))
	var rooms: Dictionary = p.data(RoomBook.ROOMS).duplicate(true)
	rooms.rooms["_EastA_1"].exits[0].goto = "OW"
	p.put(RoomBook.ROOMS, [], rooms)
	eq(B, "all rooms put anew", apart(OWBook.tables(p), anew()), [])
	new_project()
	var seen := []
	for c: Vector2i in [Vector2i(70, 91), Vector2i(71, 91)]:   # nobody asks after the undo between these two
		p.begin("the same as the step that was taken back, but elsewhere")
		OWBook.put_tiles(p, OWBook.GROUND, {c: 49})
		seen.append(apart(OWBook.tables(p), anew()))
		p.commit()
		p.undo()
	eq(B, "a step is not taken for the one that was undone before it", seen, [[], []])


# ------------------------------------------------------------------ 2. tiles and walls
func tiles_and_walls() -> void:
	new_project()
	var a := Vector2i(70, 91)
	var wood := OWBook.number(p, OWBook.PICTURE, 0x30)
	var wall := OWBook.number(p, OWBook.MARKS, 1)
	eq(B, "numbers of tiles", [wood, wall, p.can_undo()], [49, 258, false])
	OWBook.put_tiles(p, OWBook.GROUND, {a: wood, a + Vector2i(1, 0): wood, Vector2i(-1, 5): wood, Vector2i(256, 5): wood, Vector2i(5, 256): wood})
	eq(B, "two tiles, and three that are not on the map", painted(), {"main1": [a, a + Vector2i(1, 0)]})
	OWBook.put_tiles(p, OWBook.GROUND, {a: wood})
	OWBook.put_tiles(p, OWBook.GROUND, {})
	eq(B, "the same again is no step", [p.undo(), p.can_undo(), painted()], ["Overworld", false, {}])
	p.begin("a stroke")
	OWBook.put_tiles(p, OWBook.GROUND, {a: OWBook.number(p, OWBook.PICTURE, 0x10)})
	OWBook.put_tiles(p, OWBook.WALLS, {a: wall})
	eq(B, "seen while the step is still under way", [OWBook.tables(p).walls[a.x * 256 + a.y], OWBook.tables(p).tiles[a.x * 256 + a.y]], [1, 0x410])
	p.commit()
	eq(B, "ground and wall are one step", [painted(), p.undo(), painted(), p.can_undo()], [{"main1": [a], "_Solid": [a]}, "a stroke", {}, false])
	var many := {}
	for i in 3000:
		many[Vector2i(i % 256, i / 256)] = wood
	OWBook.put_tiles(p, OWBook.GROUND, many)
	eq(B, "3000 tiles are put as one layer", [p._undo[-1].sets.size(), painted()["main1"].size()], [1, 3000])
	eq(B, "... and the tables know them", apart(OWBook.tables(p), anew()), [])
	p.undo()
	eq(B, "... all of them gone by one undo", [painted(), apart(OWBook.tables(p), OWBook.original(p))], [{}, []])


func whose_wall() -> void:
	new_project()
	var wall := OWBook.number(p, OWBook.MARKS, 1)
	var wrong := {}
	var ground: Array = layer(own_map, "main1").data
	var walls: Array = layer(own_map, "_Solid").data
	for at in 65536:
		if OWBook.usual_wall(p, int(ground[at])) != int(walls[at]):
			wrong[Vector2i(at % 256, at / 256)] = int(ground[at])
	var under := wrong.keys().filter(func(c: Vector2i) -> bool: return not OWBook.things(p).any(func(e: Dictionary) -> bool: return e.cell == c))
	eq(B, "walls by the ground: 22 of 65536 are otherwise in the original, 20 of them under docks and boulders", [wrong.size(), under], [22, [Vector2i(50, 141), Vector2i(48, 142)]])
	var by := func(n: int) -> bool: return OWBook.usual_wall(p, OWBook.number(p, OWBook.PICTURE, n)) == wall
	eq(B, "sea, mountains and rocks in front of nothing; grass, wood, swamp and road", [OWBook.usual_wall(p, 0) == wall, by.call(0x10), by.call(0x20), by.call(0x30), by.call(0x38), by.call(0xF0)],
		[true, true, false, false, false, false])
	eq(B, "pictures of things: boulders stand in the way, towns, palaces and docks do not", [97, 101, 232, 145, 174].map(by), [true, true, false, false, false])
	eq(B, "tiles the original does not use: boulders on other ground, other grass and woods, a town", [96, 102, 103, 33, 50, 114].map(by), [true, true, true, false, false, false])
	eq(B, "no map is changed by asking", p.can_undo(), false)


func other_numbers() -> void:
	new_project()
	p.put(OWBook.PATH, [], renumbered(own_map))
	eq(B, "a map with other numbers says the same", apart(OWBook.tables(p), OWBook.original(p)), [])
	eq(B, "... its numbers for a wood and a wall", [OWBook.number(p, OWBook.PICTURE, 0x30), OWBook.usual_wall(p, 0), OWBook.usual_wall(p, 512 + 0x11), OWBook.usual_wall(p, 512 + 0x31)], [561, 770, 770, 0])
	var list: Array = OWBook.map(p).layers.filter(func(l: Dictionary) -> bool: return not l.name in ["_Solid", "_Raft"])
	p.put(OWBook.PATH, ["layers"], list)
	eq(B, "two layers are missing: the built-in ones count", [OWBook.layer(p, "_Solid"), OWBook.tables(p).walls == OWBook.original(p).walls, OWBook.tables(p).docks.size(), OWBook.tables(p).faults.size()], [-1, true, 14, 2])
	OWBook.put_tiles(p, OWBook.WALLS, {Vector2i(70, 91): OWBook.usual_wall(p, 0)})
	var want := renumbered(own_map)
	want.layers = want.layers.filter(func(l: Dictionary) -> bool: return l.name != "_Raft")
	want.layers[2].data[91 * 256 + 70] = 770.0
	eq(B, "a wall in a layer that was missing: it is there again, at its place, with this one wall more", OWBook.map(p).layers == want.layers, true)
	p.undo()
	eq(B, "... and undone in one step", OWBook.layer(p, "_Solid"), -1)


## 200 changes at random, some of them under towns, boulders, the River Devil and docks, some taken back: each time what
## is brought up to date has to be what comes out from nothing.
func strokes() -> void:
	seed(13)                                   # the same every time
	new_project()
	var sets := {OWBook.GROUND: [], OWBook.WALLS: [0, 258], OWBook.NAMES: [0], OWBook.BOOTS: [0, 1665]}
	for g in layer(own_map, "main1").data:
		if not int(g) in sets[OWBook.GROUND]:
			sets[OWBook.GROUND].append(int(g))
	for i in 34:
		sets[OWBook.NAMES].append(OWBook.number(p, OWBook.MARKS, 160 + i))
	var stand := OWBook.things(p).map(func(e: Dictionary) -> Vector2i: return e.cell)
	var off := []
	var quick := []
	var whole := []
	for i in 200:
		OWBook.tables(p)
		if i % 7 == 6:
			p.undo()
		elif i % 7 == 3 and p.can_redo():
			p.redo()
		else:
			var what: String = sets.keys().pick_random()
			var cells := {}
			var c := Vector2i(randi() % 256, randi() % 256) if i % 3 else stand.pick_random() as Vector2i
			for j in randi_range(1, 20):
				cells[c + Vector2i(j % 5, j / 5)] = sets[what].pick_random()
			OWBook.put_tiles(p, what, cells)
		var got := []
		quick.append(usec(func() -> void: got.append(OWBook.tables(p))))
		var want := []
		whole.append(usec(func() -> void: want.append(anew())))
		var differ := apart(got[0], want[0]) if i % 20 == 19 else SAID.filter(func(k: String) -> bool: return got[0].get(k) != want[0].get(k))
		if not differ.is_empty():
			off.append([i, differ])
	eq(B, "200 strokes: the tables brought up to date are those worked out from nothing", off, [])
	note("the tables from nothing %.1f ms, after a stroke %.1f ms (the middle ones of 200)" % [middle(whole), middle(quick)])
	eq(B, "... and that is quicker", middle(quick) * 3 < middle(whole), true)
	for g: int in [514, 0]:                    # a tile of ts_Numbers_1a, and it is gone again
		OWBook.put_tiles(p, OWBook.GROUND, {Vector2i(5, 5): g})
		eq(B, "a tile that does not belong on the map: %d" % g, [OWBook.tables(p).faults.size(), apart(OWBook.tables(p), anew())], [1 if g > 0 else 0, []])
	OWBook.put_tiles(p, OWBook.SPARKLES, {Vector2i(5, 5): OWBook.number(p, OWBook.MARKS, 225)})
	eq(B, "a sparkle", [OWBook.tables(p).hidden.size(), apart(OWBook.tables(p), anew())], [30, []])
	outside_the_editor()


## Tiled writes the map while it is open here
func outside_the_editor() -> void:
	eq(B, "saved", p.save(), "")
	var file := p.file_of(OWBook.PATH)
	var m: Dictionary = JSON.parse_string(ModFiles.read(file))
	m.layers[OWBook.layer(p, OWBook.GROUND)].data[91 * 256 + 70] = 17
	at(m, "_Raft", 129, 116)[0].x = 120 * 16
	OWBook.tables(p)
	OS.delay_msec(1100)
	ModProject.write(file, JSON.stringify(m))
	p.take_over()
	eq(B, "changed by another program and taken over", [OWBook.tables(p).tiles[70 * 256 + 91], OWBook.tables(p).docks[0x0102], apart(OWBook.tables(p), anew())], [0x410, Vector2i(120, 116), []])
	p.undo()
	eq(B, "... and undone", [OWBook.tables(p).docks[0x0102], apart(OWBook.tables(p), anew())], [Vector2i(129, 116), []])


## Asking for numbers is no change, also not where the map lacks the picture.
func looking_changes_nothing() -> void:
	new_project()
	var m := own_map.duplicate(true)
	m.tilesets = m.tilesets.filter(func(s: Dictionary) -> bool: return not "ts_tile_marker_1a_16x16" in s.source and not "ts_OverworldAnim01" in s.source)
	m.layers = m.layers.filter(func(l: Dictionary) -> bool: return l.type != "tilelayer" or l.name in ["_BG", "main1"])
	p.put(OWBook.PATH, [], m)
	var wall := OWBook.usual_wall(p, 0)
	var water := OWBook.number(p, OWBook.WATER, 0x80)
	var hidden := OWBook.pictures(p)[0] as int
	eq(B, "asked for a wall, water, the pictures", [p._undo.size(), OWBook.is_hidden(p, hidden), OWBook.is_hidden(p, OWBook.pictures(p)[1]), OWBook.usual_wall(p, water) == wall, water != wall], [1, true, false, true, true])
	OWBook.put_tiles(p, OWBook.WALLS, {Vector2i(70, 91): wall})
	OWBook.put_tiles(p, OWBook.GROUND, {Vector2i(71, 91): water})
	eq(B, "used: the pictures are there, and have the numbers that were said", [land(Vector2i(70, 91))[1], land(Vector2i(71, 91))[0], OWBook.usual_wall(p, 0), OWBook.number(p, OWBook.WATER, 0x80), p._undo.size()], [1, 0x580, wall, water, 3])


# ------------------------------------------------------------------ 3. the words of entrances
## Each of the 268 taken apart and put together again
func words() -> void:
	new_project()
	var odd := {}
	for e: Dictionary in OWBook.entrances(p):
		OWBook.put_entrance(p, e)
		if field(e, "_AccessRm") != OWBook.doors_words(e.doors):
			odd.get_or_add(str(field(e, "_AccessRm")) + " > " + OWBook.doors_words(e.doors), []).append(e.room)
		var lands: String = field(e, "_AccessOw")
		if lands != OWBook.lands_words(e.lands):
			odd.get_or_add("-00" if lands.replace("-00", "+00") == OWBook.lands_words(e.lands) else lands, []).append(e.room)
		if field(e, "_RmName") != OWMapTables.full(e.room):
			odd.get_or_add("room", []).append(e.room)
	eq(B, "put back as they were read: nothing is changed", [p.can_undo(), p.unsaved(), painted()], [false, false, {}])
	eq(B, "their words made anew: the same but for two that have nothing for \"no way in\", and four times -00",
		[odd.keys(), odd.values().map(func(l: Array) -> int: return l.size())], [["-00", " > 0"], [4, 2]])
	var e := entrance("_EastA_21")
	for change: Array in [["doors", ["_EastA_2120", "", "_EastA_2110", ""], "_AccessRm", "20 FF 10 FF"], ["open", false, "_Open", 0.0], ["falls", 4, "_CutScene", "_Fall_04"],
			["lands", [{"door": "_EastA_2110", "by": Vector2i(-1, 2), "dir": 8}], "_AccessOw", "10+02-01_8, "], ["info", "NO_ENCOUNTER", "_Info", "NO_ENCOUNTER"], ["gid", 193, "", 0]]:
		var new := e.duplicate(true)
		new[change[0]] = change[1]
		OWBook.put_entrance(p, new)
		var now := entrance("_EastA_21")
		eq(B, "one thing changed: %s" % change[0], [now == new, field(e, change[2]) if change[2] != "" else 0, OWBook.tables(p).faults.size(), p.undo(), entrance("_EastA_21") == e, p.can_undo()],
			[true, change[3], 0, "Entrance", true, false])
	var town := entrance("_TownA_1")
	town.open = false
	OWBook.put_entrance(p, town)
	eq(B, "a town is shut at both ends, by one step", [OWBook.tables(p).cells[town.cell].open, entrance("_TownA_1").open, entrance("_TownA_2").open], [0, false, false])
	p.undo()
	var back := entrance("_PalcA_D")
	var front := entrance("_PalcA_0") if not entrance("_PalcA_0").is_empty() else entrance("_PalcA_00")
	eq(B, "a palace has its front and its back on one tile", OWBook.on_its_tile(p, back).map(func(x: Dictionary) -> String: return x.room), [front.room, back.room])


## The doors and the places outside that a new entrance would get, against those of the original
func as_the_original() -> void:
	new_project()
	var same := {"doors": 0, "falls": 0, "lands": 0, "all": 0}
	var n := 0
	var tunnels := [0, 0]
	for e: Dictionary in OWBook.entrances(p):
		if e.doors.has(""):
			continue
		n += 1
		var one: bool = e.doors.count(e.doors[0]) == 4 and e.falls == 0 and RoomBook.way(RoomBook.find_exit(p, e.doors[0])[1]) != RoomBook.Way.DOOR
		var u := OWBook.usual_ways(p, e.cell, e.room, e.doors[0] if one else "")
		var lands := func(l: Array) -> Array:
			var out := l.map(func(x: Dictionary) -> String: return str([x.door, x.by, x.dir]))
			out.sort()
			return out
		var good := {"doors": u.doors == e.doors, "falls": u.falls == e.falls, "lands": lands.call(u.lands) == lands.call(e.lands)}
		for k: String in good:
			same[k] += int(good[k])
		same.all += int(good.values().all(func(x: bool) -> bool: return x))
		if not one and e.falls == 0 and e.lands.size() == 2 and e.lands.all(func(l: Dictionary) -> bool: return l.by.length() == 1.0) and e.doors[0] == e.doors[2] and e.doors[1] == e.doors[3]:
			tunnels[1] += 1
			tunnels[0] += int(good.lands)
	note("as the original has it, of %d entrances that can be entered from everywhere: %s; tunnels with one entrance %s" % [n, same, tunnels])
	eq(B, "usual ways: doors and falls nearly always, the place outside for most", [same.doors * 100 > n * 95, same.falls * 100 > n * 95, same.lands * 100 > n * 65], [true, true, true])
	eq(B, "... a tunnel with one entrance always, whether it leads across or down", tunnels, [24, 24])
	eq(B, "nothing is changed by asking", p.can_undo(), false)


# ------------------------------------------------------------------ 4. entrances made and taken away
## {door: [columns, rows, direction]} of an entrance
func outside(e: Dictionary) -> Dictionary:
	var out := {}
	for l: Dictionary in e.lands:
		out[l.door.right(2)] = [l.by.x, l.by.y, l.dir]
	return out


func goto_of(room: String) -> Dictionary:
	var out := {}
	for e: Dictionary in RoomBook.exits(p, room):
		out[e.name.right(2)] = e.goto
	return out


func making() -> void:
	new_project()
	eq(B, "which layer a room belongs to", OWBook.entrances(p).filter(func(e: Dictionary) -> bool: return OWBook.layer_for(e.room) != OWBook.map(p).layers[e.layer].name), [])
	var room := RoomBook.new_room(p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	var before := p._undo.size()
	eq(B, "a new room: its doors lead nowhere", RoomBook.exits(p, room).map(func(e: Dictionary) -> Variant: return e.goto), [null, null])
	var c := Vector2i(80, 91)
	eq(B, "a place on the open road", [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)].map(func(d: Vector2i) -> int: return land(c + d)[1]), [0, 0, 0, 0])
	var e := OWBook.new_entrance(p, c, room)
	eq(B, "a new cave with two edges is a tunnel", [e.cell, e.room, OWBook.doors_words(e.doors), outside(e), e.open, e.falls, e.info, e.gid, OWBook.map(p).layers[e.layer].name],
		[c, room, "20 10 20 10", {"20": [0, 0, 2], "10": [0, 0, 1]}, true, 0, "0", 193, "_Exit_WestA"])
	eq(B, "... its doors lead out now, and that is one step together with it", [RoomBook.exits(p, room).map(func(x: Dictionary) -> Variant: return x.goto), p._undo.size() - before], [["OW", "OW"], 1])
	var like: Array = OWBook.map(p).layers[e.layer].objects
	eq(B, "... and Tiled finds the same fields as at those of the original", [like[-1].keys(), like[-1].properties.map(func(q: Dictionary) -> Array: return [q.name, q.type])],
		[like[0].keys(), like[0].properties.map(func(q: Dictionary) -> Array: return [q.name, q.type])])
	eq(B, "... with a number of its own", [e.id, OWBook.map(p).nextobjectid, OWBook.tables(p).faults.size()], [1075, 1076.0, 0])
	eq(B, "a second one on the same tile, or into a room that is not there", [OWBook.new_entrance(p, c, "_EastA_1"), OWBook.new_entrance(p, c + Vector2i(1, 0), "_WestA_FE1"), p._undo.size() - before], [{}, {}, 1])
	OWBook.drop_entrance(p, e)
	eq(B, "taken away: the map is that of the program again, and has no file", [painted(), p.is_mine(OWBook.PATH), OWBook.map(p).nextobjectid, p.undo()], [{}, false, 1075.0, "Remove entrance"])
	p.undo()
	eq(B, "undone: the doors lead nowhere again", [RoomBook.exits(p, room).map(func(x: Dictionary) -> Variant: return x.goto), p.is_mine(OWBook.PATH)], [[null, null], false])
	var rows := []
	for x: Array in [["_EastA_21", ""], ["_DthMt_1A", ""], ["_WestA_2D", ""], ["_WestA_1", "_WestA_110"], ["_TownA_1", ""]]:
		for own_one: Dictionary in OWBook.entrances(p).filter(func(o: Dictionary) -> bool: return o.room == x[0]):
			OWBook.drop_entrance(p, own_one, true)      # its doors are free again
		e = OWBook.new_entrance(p, c, x[0], x[1])
		rows.append([x[0], OWBook.doors_words(e.doors), outside(e), e.falls, OWBook.map(p).layers[e.layer].name, OWBook.tables(p).faults.size()])
		while p._undo.size() > before:
			p.undo()
	eq(B, "a door in the middle", rows[0].slice(1, 4), ["00 00 00 00", {"00": [0, 0, 15], "20": [0, 0, 2], "10": [0, 0, 1]}, 0])
	eq(B, "a pit", rows[1].slice(1, 4), ["80 80 80 80", {"80": [0, 0, 2], "20": [0, 0, 2]}, 4])
	eq(B, "one door", rows[2].slice(1, 4), ["20 20 20 20", {"20": [0, 0, 2]}, 0])
	eq(B, "one mouth of a tunnel with two", rows[3].slice(1, 4), ["10 10 10 10", {"10": [0, 0, 1]}, 0])
	eq(B, "a town, of whose doors only one leads out", rows[4].slice(1), ["20 20 20 20", {"20": [0, 0, 2]}, 0, "_Exit_Town", 0])
	var wall := OWBook.usual_wall(p, 0)
	for x: Array in [["across", {c + Vector2i(0, -1): wall, c + Vector2i(0, 1): wall}, {"20": [-1, 0, 2], "10": [1, 0, 1]}], ["down", {c + Vector2i(-1, 0): wall, c + Vector2i(1, 0): wall}, {"20": [0, -1, 8], "10": [0, 1, 4]}],
			["with one way to it", {c + Vector2i(-1, 0): wall, c + Vector2i(1, 0): wall, c + Vector2i(0, -1): wall}, {"20": [0, 0, 4], "10": [0, 0, 4]}]]:
		OWBook.put_tiles(p, OWBook.WALLS, x[1])
		e = OWBook.new_entrance(p, c, room)
		eq(B, "a tunnel in a passage %s" % x[0], [OWBook.doors_words(e.doors), outside(e)], ["20 10 20 10", x[2]])
		p.undo()
		p.undo()
	p.put(RoomBook.ROOMS, ["rooms", "_WestA_1", "exits", 0, "goto"], room + "20")
	e = OWBook.new_entrance(p, c, room)
	eq(B, "an edge to which another room leads belongs to that one", [OWBook.doors_words(e.doors), outside(e), RoomBook.exits(p, room).map(func(x: Dictionary) -> Variant: return x.goto)],
		["10 10 10 10", {"10": [0, 0, 1]}, [null, "OW"]])
	p.undo()
	p.undo()
	taking_away(c)
	numbers_of_pictures()


func taking_away(c: Vector2i) -> void:
	new_project()
	var town := entrance("_TownA_1")
	OWBook.drop_entrance(p, town, true)
	eq(B, "one end of a town taken away", [OWBook.on_its_tile(p, town).map(func(x: Dictionary) -> String: return x.room), land(town.cell), p.undo()], [["_TownA_2"], [0x4E9, 0], "Remove entrance"])
	OWBook.drop_entrance(p, town)
	eq(B, "all of it", [OWBook.on_its_tile(p, town), land(town.cell), OWBook.tables(p).places.has("_Rauru01")], [[], [0x420, 0], false])
	OWBook.put_entrance(p, town)
	OWBook.drop_entrance(p, town)
	eq(B, "what is gone cannot be changed", [OWBook.move_thing(p, town, c), p.undo(), p.can_undo()], ["It is not there any more.", "Remove entrance", false])


func numbers_of_pictures() -> void:
	var list := OWBook.pictures(p)
	eq(B, "pictures of entrances, the most frequent first", [list.slice(0, 4), list.size(), list.slice(0, 4).map(func(g: int) -> bool: return OWBook.is_hidden(p, g))], [[433, 193, 437, 418], 19, [true, false, true, true]])
	new_project()
	p.put(OWBook.PATH, [], renumbered(own_map))
	eq(B, "... on a map with other numbers", [OWBook.pictures(p).slice(0, 4), OWBook.pictures(p).slice(0, 4).map(func(g: int) -> bool: return OWBook.is_hidden(p, g))], [[945, 705, 949, 930], [true, false, true, true]])
	var e := OWBook.new_entrance(p, Vector2i(80, 91), "_WestA_1")
	eq(B, "... a new cave there", [e.gid, land(e.cell)], [705, [0x4C0, 0]])


## A door that is open is one: only a shut one is the mark for where he begins in the middle.
func doors_of_houses() -> void:
	new_project()
	var c := Vector2i(80, 91)
	var room := RoomBook.new_room(p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	RoomBook.put_exits(p, room, RoomBook.exits(p, room) + [RoomBook.new_exit(p, room, RoomBook.Way.DOOR)])
	var e := OWBook.new_entrance(p, c, room)
	eq(B, "a room with a door in it: he comes in at its edges, and the door does not lead outside", [OWBook.doors_words(e.doors), outside(e).keys(), goto_of(room)], ["20 10 20 10", ["20", "10"], {"20": "OW", "10": "OW", "00": null}])
	var street := RoomBook.new_room(p, "WestA", "_TownA_1", true)
	e = OWBook.new_entrance(p, c + Vector2i(1, 0), street)
	eq(B, "a copy of a street: the houses stay houses", [OWBook.doors_words(e.doors), outside(e).keys(), goto_of(street)], ["20 10 20 10", ["20", "10"], {"00": null, "01": null, "02": null, "20": "OW", "10": "OW"}])
	var hall := RoomBook.new_room(p, "WestA", "_EastA_21", true)
	e = OWBook.new_entrance(p, c + Vector2i(0, 1), hall)
	eq(B, "a copy of a cave where he begins in the middle", [OWBook.doors_words(e.doors), outside(e).keys()], ["00 00 00 00", ["00", "20", "10"]])
	eq(B, "a room that has nothing but doors", OWBook.usual_ways(p, c, "_MazIs_F8").doors.count("_MazIs_F800"), 4)


## By each door he comes out at one place only.
func one_door_two_places() -> void:
	new_project()
	eq(B, "where the doors of a room come out already", OWBook.comes_out(p, "_WestA_7").get("_WestA_710"), Vector2i(95, 85))
	var was := OWBook.tables(p).landings
	var e := OWBook.new_entrance(p, Vector2i(72, 93), "_WestA_7")
	eq(B, "a second entrance to a cave: he gets in, and comes out where he did before", [e.doors.has(""), e.lands, OWBook.tables(p).landings == was, OWBook.faults(p)], [false, [], true, PackedStringArray()])
	var room := RoomBook.new_room(p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	eq(B, "a new room comes out nowhere", OWBook.comes_out(p, room), {})
	OWBook.new_entrance(p, Vector2i(80, 91), room, room + "20")
	e = OWBook.new_entrance(p, Vector2i(84, 91), room)
	eq(B, "one of its doors is taken: the next entrance gets the other", [OWBook.doors_words(e.doors), outside(e).keys(), OWBook.comes_out(p, room), OWBook.faults(p)], ["10 10 10 10", ["10"], {room + "20": Vector2i(80, 91), room + "10": Vector2i(84, 91)}, PackedStringArray()])


## Two ends of a town, the back door of a palace
func second_ends() -> void:
	new_project()
	var first := OWBook.original(p)
	var c := Vector2i(86, 93)
	var cave := {"kind": "entrance", "gid": 193}
	OWBook.drop_entrance(p, entrance("_TownA_2"), true)
	eq(B, "a town without its second end is open as before", [OWBook.tables(p).cells[c].open, OWBook.original(p).cells[c].open], [1, 1])
	eq(B, "half of a town: there is room for whoever comes from the other sides", [OWBook.why_not(p, cave, c), OWBook.why_not(p, cave.merged({"doors": ["x", "", "", ""]}), c), OWBook.why_not(p, cave.merged({"doors": ["", "x", "", "x"]}), c)],
		["", "There is an entrance already, from the left and from above.", ""])
	var e := OWBook.new_entrance(p, c, "_TownA_2")
	eq(B, "its second end, made anew", [OWBook.doors_words(e.doors), e.gid, outside(e), OWBook.tables(p).cells[c] == first.cells[c], OWBook.tables(p).landings == first.landings], ["FF 10 FF 10", entrance("_TownA_1").gid, {"10": [0, 0, 1]}, true, true])
	eq(B, "now it is full", [OWBook.why_not(p, cave, c), OWBook.new_entrance(p, c, "_WestA_7")], ["There is an entrance already, from all sides.", {}])
	c = Vector2i(100, 60)
	var back := entrance("_PalcA_D")
	OWBook.drop_entrance(p, back, true)
	eq(B, "a palace without its back door", OWBook.new_entrance(p, c, "_PalcA_D"), {})
	e = OWBook.new_entrance(p, c, "_PalcA_D", back.lands[0].door)
	eq(B, "... by which he only comes out, if this door is asked for", [field(e, "_AccessRm"), e.lands.map(func(l: Dictionary) -> Array: return [l.door, l.by]), OWBook.tables(p).cells[c] == first.cells[c]], ["0", [[back.lands[0].door, Vector2i.ZERO]], true])
	new_project()
	var pit := entrance("_DthMt_1A")
	pit.gid = 193
	eq(B, "a picture for the pit below a boulder: nobody could break the boulder", [OWBook.put_entrance(p, pit), p.can_undo()], ["There is a boulder already.", false])
	OWBook.move_thing(p, pit, Vector2i(5, 5))
	eq(B, "the pit moved out from below it into the sea: one can get in, but not away from there", [land(Vector2i(5, 5)), land(Vector2i(50, 174)), OWBook.faults(p)], [[OWMapTables.WATER, 0], [0x461, 1],
		PackedStringArray(["by the door _DthMt_1A20 Link comes out at 5,5 and cannot walk away from there: there are walls on all sides"])])


# ------------------------------------------------------------------ 5. areas and encounters
## A town that was taken away and made anew somewhere else is found by the story only by its name.
func places_of_the_story() -> void:
	new_project()
	eq(B, "their names in words", ["0001_Town_Rauru", "0001_Palace_North_Palace", "0001_Palace_Parapa_Palace", "0002_Palace_Palace_On_The_Sea", "_Forest_Hammer_0101", "0001_Town_New_Kasuto", "NO_ENCOUNTER", "0"].map(OWBook.story_name),
		["Rauru", "the North Castle", "the Parapa Palace", "the Palace on the Sea", "the house in the forest", "New Kasuto", "", ""])
	eq(B, "the original misses none", OWBook.missing(p), [])
	OWBook.drop_entrance(p, entrance("_TownA_1"))
	eq(B, "Rauru is gone, both ends", OWBook.missing(p), [{"info": "0001_Town_Rauru", "name": "Rauru", "room": "_TownA_2"}, {"info": "0002_Town_Rauru", "name": "Rauru", "room": "_TownA_1"}])
	var c := Vector2i(80, 91)
	OWBook.new_entrance(p, c, "_TownA_2")
	var e: Dictionary = OWBook.on_its_tile(p, {"cell": c})[0]
	e.doors = ["", e.doors[1], "", e.doors[3]]
	OWBook.put_entrance(p, e)
	OWBook.new_entrance(p, c, "_TownA_1")
	eq(B, "made anew without a name", [OWBook.on_its_tile(p, {"cell": c}).size(), OWBook.faults(p).has("Rauru is not on the map any more")], [2, true])
	var n := p._undo.size()
	OWBook.name_place(p, entrance("_TownA_1", c), "Rauru")
	eq(B, "named: each end has that of its room again, in one step", [entrance("_TownA_1", c).info, entrance("_TownA_2", c).info, p._undo.size() - n], ["0002_Town_Rauru", "0001_Town_Rauru", 1])
	eq(B, "... and the story finds it", [OWBook.missing(p), OWBook.tables(p).places["_Rauru01"], Array(OWBook.faults(p))], [[], c, []])
	new_project()
	OWBook.drop_entrance(p, entrance("_TownA_1"))
	OWBook.new_entrance(p, c, "_WestA_29")
	OWBook.name_place(p, OWBook.on_its_tile(p, {"cell": c})[0], "Rauru")
	eq(B, "one end only, to another room: the first name, for which the game looks", [OWBook.on_its_tile(p, {"cell": c})[0].info, OWBook.tables(p).places.get("_Rauru01")], ["0001_Town_Rauru", c])


func areas() -> void:
	new_project()
	for z: Dictionary in OWBook.zones(p):
		OWBook.put_zone(p, z)
	eq(B, "areas put back as they were read", p.can_undo(), false)
	var z := zone("DthMt_01")
	eq(B, "Death Mountain", [z.rect, OWBook.zones(p).size()], [Rect2i(0, 146, 73, 57), 21])
	z.rect = Rect2i(3, 140, 60, 50)
	OWBook.put_zone(p, z)
	var want := OWBook.original(p).zones.duplicate(true)
	want[1].merge({"col": 3, "row": 140, "w": 60, "h": 50}, true)
	eq(B, "moved and in another size, in one step", [OWBook.tables(p).zones, zone("DthMt_01").rect, p._undo.size(), OWBook.tables(p).tiles == OWBook.original(p).tiles], [want, Rect2i(3, 140, 60, 50), 1, true])
	z.rect = Rect2i(250, 250, 20, 20)
	OWBook.put_zone(p, z)
	eq(B, "... only as far as the map goes", zone("DthMt_01").rect, Rect2i(250, 250, 6, 6))
	z.rect = Rect2i(300, 5, 20, 20)
	OWBook.put_zone(p, z)
	eq(B, "... and not away from it", [zone("DthMt_01").rect, p._undo.size()], [Rect2i(250, 250, 6, 6), 2])
	p.undo()
	p.undo()
	eq(B, "undone", [apart(OWBook.tables(p), OWBook.original(p)), p.is_mine(OWBook.PATH)], [[], false])


func meetings() -> void:
	new_project()
	var all := OWBook.encounters(p)
	var names := {}
	for z: Dictionary in OWBook.zones(p):
		names[z.name] = true
	eq(B, "every area has its encounters for the eight kinds of ground", [all.size(), names.keys().all(func(n: String) -> bool: return all[n].size() == 8), all["WestA_01"]["_FIELD"], all["MazIs_01"]["_PATH_"]], [8, true, "_WestA_22", "_DthMt_39"])
	eq(B, "... which are those of the table", OWBook.GROUNDS.keys(), p.data(OWBook.MEETINGS).biome_tiles.keys())
	eq(B, "... and lead to rooms", all.values().all(func(g: Dictionary) -> bool: return g.values().all(func(r: String) -> bool: return RoomBook.exists(p, r))), true)
	var room := RoomBook.new_room(p, "WestA", "_WestA_22", false, Vector2i(64, 32))
	OWBook.put_encounter(p, "WestA_01", "_FIELD", "_WestA_22")
	eq(B, "the same room again is no step", p._undo.size(), 1)
	OWBook.put_encounter(p, "WestA_01", "_FIELD", room)
	eq(B, "another room for the field of an area: he comes back from it to where he was", [OWBook.encounters(p)["WestA_01"]["_FIELD"], OWBook.encounters(p)["WestA_02"]["_FIELD"], p.at(RoomBook.ROOMS, ["rooms", room, "encounter"]),
		RoomBook.exits(p, room).map(func(e: Dictionary) -> Variant: return e.goto), p._undo.size()], [room, "_WestA_23", 1.0, ["OW", "OW"], 2])
	eq(B, "... the one of the original stays a room for encounters", p.at(RoomBook.ROOMS, ["rooms", "_WestA_22", "encounter"]), 1.0)
	OWBook.put_encounter(p, "WestA_02", "_SWAMP", room)
	OWBook.put_encounter(p, "WestA_01", "_FIELD", "_WestA_22")
	eq(B, "one of its two encounters taken away", p.at(RoomBook.ROOMS, ["rooms", room, "encounter"]), 1.0)
	OWBook.put_encounter(p, "WestA_02", "_SWAMP", "")
	eq(B, "both: it is a room like others", [p.at(RoomBook.ROOMS, ["rooms", room, "encounter"]), OWBook.encounters(p)["WestA_02"].has("_SWAMP")], [null, false])
	OWBook.put_encounter(p, "WestA_02", "_SWAMP", "_WestA_30")
	eq(B, "all as before: no file", p.is_mine(OWBook.MEETINGS), false)
	new_project()
	room = RoomBook.new_room(p, "WestA", "_WestA_22", false, Vector2i(64, 32))
	var rooms: Dictionary = p.data(RoomBook.ROOMS).duplicate(true)
	OWBook.put_encounter(p, "WestA_01", "_FIELD", room)
	OWBook.put_encounter(p, "WestA_01", "_FIELD", "_WestA_22")
	eq(B, "taken back: the rooms are as before too, also the doors of the new one", [p.data(RoomBook.ROOMS) == rooms, RoomBook.exits(p, room).map(func(e: Dictionary) -> Variant: return e.goto), OWBook.faults(p)], [true, [null, null], PackedStringArray()])
	new_project()
	for r: String in ["_WestA_1", "_WestA_7", "_EastA_65", "_TownA_1", "_EastA_63", "_PalcA_00"]:
		OWBook.put_encounter(p, "WestA_01", "_FIELD", r)
	OWBook.put_encounter(p, "WestA_01", "_FIELD", "_WestA_22")
	eq(B, "... and rooms of the original", [p.is_mine(OWBook.MEETINGS), p.is_mine(RoomBook.ROOMS)], [false, false])


## A copy of a room has doors that lead nowhere yet. One that is shut for good is no fault: nobody leaves by it.
func copies_of_rooms() -> void:
	new_project()
	EntityBook.load_all()
	var said := func(room: String) -> Array: return RoomBook.problems(p).filter(func(e: Array) -> bool: return e[0] == room).map(func(e: Array) -> String: return e[1])
	p.begin("copy")
	var room := RoomBook.new_room(p, "WestA", "_WestA_27", true)
	OWBook.put_encounter(p, "WestA_01", "_FIELD", room)
	p.commit()
	eq(B, "a copy of a room for encounters: nothing is wrong", [RoomBook.problems(p), OWBook.problems(p)], [[], []])
	p.undo()
	room = RoomBook.new_room(p, "WestA", "_WestA_27", true)
	eq(B, "\"A copy of this room\": its edges lead nowhere, and the door in the middle is shut", said.call(room), ["the door %s20 leads nowhere" % room, "the door %s10 leads nowhere" % room])
	RoomBook.set_exit(p, room, room + "00", {"open": 1})
	eq(B, "... opened it leads nowhere as well", said.call(room).size(), 3)
	RoomBook.set_exit(p, room, room + "20", {"open": 0})
	eq(B, "... and an edge that is shut is no way out", said.call(room), ["the door %s00 leads nowhere" % room, "the door %s10 leads nowhere" % room])
	# number 0 is that of the first door in a room: most of them are open
	for like: Array in [["_EastA_F", "open"], ["_TownA_1", "open"], ["_TownA_D", "shut, but the person there opens it"], ["_MazIs_B5", "shut, but the floor switches open it"]]:
		var copy := RoomBook.new_room(p, RoomBook.area_of(like[0]), like[0], true)
		eq(B, "a door with number 0 that is %s: one leaves by it" % like[1], "the door %s00 leads nowhere" % copy in said.call(copy), true)
	var plain := RoomBook.new_room(p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	var door := RoomBook.new_exit(p, plain, RoomBook.Way.DOOR)
	RoomBook.put_exits(p, plain, RoomBook.exits(p, plain) + [door])
	eq(B, "so is the first one that is made here", [door.num, "the door %s leads nowhere" % door.name in said.call(plain)], [0, true])
	# doors of the original that are shut there, led nowhere
	var house: String = load("res://scripts/main.gd").MKH_EXIT
	RoomBook.set_exit(p, "_TownA_14", house, {"goto": null})
	RoomBook.set_exit(p, "_TownA_6A", "_TownA_6A20", {"goto": null})         # the way back would count for it
	eq("E2", "a shut door that the story opens, as that of the house in New Kasuto when it is built: Link leaves by it, so it is named",
		[RoomBook.find_exit(p, house)[1].open, said.call("_TownA_14")], [0.0, ["the door _TownA_1400 leads nowhere"]])
	RoomBook.set_exit(p, "_WestA_27", "_WestA_2700", {"goto": null})
	eq("E2", "a shut door that nobody opens, in the middle of a room for encounters: Link never leaves by it, so nothing is said",
		[RoomBook.find_exit(p, "_WestA_2700")[1].open, said.call("_WestA_27")], [0.0, []])


## In the original every door for which an entrance says where he comes out leads out, or to itself.
func ways_inside() -> void:
	new_project()
	eq(B, "no place of the original belongs to a door that leads to another one", OWBook.entrances(p).filter(func(e: Dictionary) -> bool:
		return e.lands.any(func(l: Dictionary) -> bool: return OWBook.leads_in(p, l.door) != "")), [])
	RoomBook.connect_exits(p, "_WestA_710", "_WestA_420")
	eq(B, "one that was connected leads there, from both sides", [OWBook.leads_in(p, "_WestA_710"), OWBook.leads_in(p, "_WestA_420"), OWBook.leads_in(p, "_WestA_720")], ["_WestA_420", "_WestA_710", ""])
	RoomBook.set_exit(p, "_WestA_4", "_WestA_420", {"goto": null})
	eq(B, "... also without a way of its own", OWBook.leads_in(p, "_WestA_420"), "_WestA_710")


## A new room takes no name that something still uses: it would get what belonged to a room that was deleted.
func names_in_use() -> void:
	new_project()
	var first := RoomBook.free_room(p, "WestA")
	var new := func() -> String: return RoomBook.new_room(p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	var after := func(use: Callable) -> Array:
		p.begin("all")
		var room: String = new.call()
		use.call(room)
		RoomBook.delete_room(p, room)
		var next: String = new.call()
		p.commit()
		var out := [room, next == room]
		p.undo()
		return out
	eq(B, "a room that nothing leads to is deleted: its name is free", after.call(func(_r: String) -> void: pass), [first, true])
	eq(B, "an entrance still leads there: another name", after.call(func(r: String) -> void: OWBook.new_entrance(p, Vector2i(80, 91), r)), [first, false])
	eq(B, "encounters", after.call(func(r: String) -> void: OWBook.put_encounter(p, "WestA_01", "_FIELD", r)), [first, false])
	eq(B, "a door of another room", after.call(func(r: String) -> void: RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"goto": r + "20"})), [first, false])
	eq(B, "a door of its own went with it", after.call(func(r: String) -> void: RoomBook.connect_exits(p, r + "10", r + "20")), [first, true])
	eq(B, "a new game that starts there", after.call(func(r: String) -> void: p.put(ModProject.MOD, ["start"], r + "20")), [first, false])
	eq(B, "all taken back: it is free", RoomBook.free_room(p, "WestA"), first)
	var low := RoomBook.new_room(p, "MazIs", "_WestA_1", false, Vector2i(64, 32))
	OWBook.new_entrance(p, Vector2i(80, 91), low)
	RoomBook.delete_room(p, low)
	eq(B, "a name with one digit, which has two on the map", [low.length(), RoomBook.free_room(p, "MazIs") == low], [8, false])
	note("a free name: %.1f ms" % (usec(func() -> void: RoomBook.free_room(p, "WestA")) / 1000.0))


# ------------------------------------------------------------------ 6. what does not work
func problems() -> void:
	new_project()
	eq(B, "nothing is wrong with the original", OWBook.faults(p), PackedStringArray())
	var said := func(text: String, change: Callable) -> void:
		p.begin("a mistake")
		change.call()
		p.commit()
		var got := Array(OWBook.faults(p))
		if not eq(B, "said: " + text, [got.filter(func(f: String) -> bool: return text in f).size(), got.size()], [1, 1]):
			note(str(got))
		p.undo()
	said.call("Rauru is not on the map any more", func() -> void:
		OWBook.drop_entrance(p, entrance("_TownA_1"))
		p.put(RoomBook.ROOMS, ["rooms", "_TownA_1", "exits", 3, "goto"], null)
		p.put(RoomBook.ROOMS, ["rooms", "_TownA_2", "exits"], RoomBook.exits(p, "_TownA_2").filter(func(e: Dictionary) -> bool: return e.goto != "OW")))
	said.call("the house in the forest", func() -> void:
		var e := entrance("_EastA_70")
		e.info = "0"
		OWBook.put_entrance(p, e))
	said.call("the entrance to _WestA_29 at 63,86 stands in a wall", func() -> void: OWBook.put_tiles(p, OWBook.WALLS, {Vector2i(63, 86): 258}))
	var room := RoomBook.new_room(p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	said.call("where Link comes out by the door %s10, so it is near" % room, func() -> void:
		RoomBook.set_exit(p, room, room + "10", {"goto": "OW"}))
	said.call("where Link comes out by the door _WestA_2920", func() -> void:
		var e := entrance("_WestA_29")
		e.lands = e.lands.filter(func(l: Dictionary) -> bool: return l.door != "_WestA_2920")
		OWBook.put_entrance(p, e))
	said.call("the areas DthMt_01 and WestA_02 overlap at 0,140: there it is WestA_02", func() -> void:
		var z := zone("DthMt_01")
		z.rect = Rect2i(0, 140, 73, 63)
		OWBook.put_zone(p, z))
	var mountain := zone("DthMt_01")
	mountain.rect.position = Vector2i(60, 60)  # over nine rectangles of three areas
	OWBook.put_zone(p, mountain)
	eq(B, "said once for each two areas", Array(OWBook.faults(p)).map(func(f: String) -> String: return f.get_slice(" overlap", 0).get_slice(" and ", 1)), ["EastA_01", "WestA_02", "WestA_01"])
	p.undo()
	said.call("encounters in WestA_01 on field lead to the room _WestA_FE1, which does not exist", func() -> void: OWBook.put_encounter(p, "WestA_01", "_FIELD", "_WestA_FE1"))
	said.call("lead to the room %s, but it is not marked" % room, func() -> void: p.put(OWBook.MEETINGS, ["rooms", "_Rm_FIELD_WestA_01"], room))
	said.call("the room _WestA_29 is for encounters and has an entrance at 63,86", func() -> void: OWBook.put_encounter(p, "WestA_01", "_FIELD", "_WestA_29"))
	said.call("_Raft 0101: a route needs two docks", func() -> void:
		OWBook.move_thing(p, thing("dock", Vector2i(129, 116)), Vector2i(129, 118))
		OWBook.move_thing(p, thing("dock", Vector2i(101, 116)), Vector2i(300, 116))
		p.put(OWBook.PATH, ["layers", OWBook.layer(p, "_Raft"), "objects"], OWBook.map(p).layers[OWBook.layer(p, "_Raft")].objects.slice(0, 1) + OWBook.map(p).layers[OWBook.layer(p, "_Raft")].objects.slice(2)))
	said.call("two entrances say where Link comes out by the door _WestA_710: at 95,85 and at 72,93. It is 72,93", func() -> void: OWBook.new_entrance(p, Vector2i(72, 93), "_WestA_7", "_WestA_710"))
	said.call("by the door _MazIs_110 Link comes out at", func() -> void:
		var l := entrance("_MazIs_1")
		OWBook.put_tiles(p, OWBook.WALLS, {l.cell + l.lands.filter(func(x: Dictionary) -> bool: return x.door == "_MazIs_110")[0].by: 258}))
	said.call("by the door _WestA_2920 Link comes out at 58,-4, outside the map", func() -> void:
		var e := entrance("_WestA_29")
		for l: Dictionary in e.lands:
			if l.door == "_WestA_2920":
				l.by = Vector2i(-5, -90)
		OWBook.put_entrance(p, e))
	said.call("the boulder circle opens at 62,193, three tiles below its boulder 01, but no entrance is there", func() -> void: OWBook.move_thing(p, entrance("_DthMt_31"), Vector2i(80, 91)))
	OWBook.new_entrance(p, Vector2i(80, 91), room)
	RoomBook.delete_room(p, room)
	eq(B, "an entrance whose room was deleted", OWBook.faults(p), PackedStringArray(["_Exit_WestA at 80,91: there is no room " + room]))
	eq(B, "... is still among the entrances", [entrance(room).cell, entrance(room).doors], [Vector2i(80, 91), [room + "20", room + "10", room + "20", room + "10"]])
	new_project()
	for f: Array in [["data/ow_world.json", {"cells": {"100,60": {"open": 0}}}], ["data/ow_map.json", own("res://data/ow_map.json")], ["ow_tile_data/OverworldData01.txt", "{}"]]:
		ModProject.write(p.folder.path_join(f[0]), f[1] if f[1] is String else JSON.stringify(f[1]))
	var by_hand := OWBook.faults(p)
	eq(B, "files that go over the map; one that says the same as the program is none", [by_hand.size(), by_hand[0].begins_with("ow_world.json was written by hand"), by_hand[1].begins_with("OverworldData01.txt")], [2, true, true])
	note("looking for problems: %.1f ms" % (usec(func() -> void: OWBook.faults(p)) / 1000.0))


## Places from which Link does not get on: the flute opens the Three Eye Rock Palace only two tiles above it
## (ow_player.gd:542, Overworld_Step.gml:549), the raft starts only when he steps onto a dock (main.gd), and he walks in four
## directions.
func no_way_on() -> void:
	new_project()
	const EYE := Vector2i(172, 171)
	const SEA := Vector2i(105, 116)
	const ABOVE := Vector2i(172, 169)
	var got := func(change: Callable) -> Array:
		p.begin("a mistake")
		change.call()
		p.commit()
		var out := Array(OWBook.faults(p))
		p.undo()
		return out
	var eye := entrance("_PalcF_00")
	var rows: Dictionary = OWBook.tables(p).ow_flute(own("res://data/ow_flute.json")).three_eye
	eq("G5-01", "(the game looks for him two tiles above the palace)", [eye.cell, Vector2i(int(rows.trigger_clm), int(rows.trigger_row))], [EYE, ABOVE])
	eq("G5-01", "the palace two tiles below a mountain", got.call(func() -> void: OWBook.move_thing(p, eye, Vector2i(170, 171))),
		["the flute cannot open the Three Eye Rock Palace at 170,171: Link cannot stand two tiles above it"])
	var wall := func() -> void: OWBook.put_tiles(p, OWBook.WALLS, {ABOVE: 258})
	eq("G5-01", "a wall drawn above it", got.call(wall).size(), 1)
	eq("G5-01", "... no matter if it is open from the start", got.call(func() -> void:
		wall.call()
		var e := entrance("_PalcF_00")
		e.open = true
		OWBook.put_entrance(p, e)), [])
	eq("G5-01", "... or if the hammer makes room: a tile with a boulder", got.call(func() -> void:
		wall.call()
		OWBook.put_tiles(p, OWBook.GROUND, {ABOVE: OWBook.number(p, OWBook.PICTURE, 0x60)})), [])
	eq("G5-01", "... or a boulder that is a thing", got.call(func() -> void:
		wall.call()
		OWBook.move_thing(p, thing("boulder", Vector2i(87, 96)), ABOVE)).filter(func(f: String) -> bool: return "flute" in f), [])
	eq("G5-01", "at the upper edge of the map", got.call(func() -> void: OWBook.move_thing(p, eye, Vector2i(100, 1))).filter(func(f: String) -> bool: return "flute" in f).size(), 1)
	# a dock in the sea, in the row of the other one
	eq("G5-03", "a dock in the sea: the raft brings him there, and nothing brings him away", got.call(func() -> void: OWBook.move_thing(p, thing("dock", Vector2i(101, 116)), SEA)),
		["Link cannot walk away from the dock at 105,116: there are walls on all sides"])
	eq("G5-03", "... out of its row the raft does not go, and that is what is said", got.call(func() -> void: OWBook.move_thing(p, thing("dock", Vector2i(101, 116)), SEA + Vector2i(0, 1))).filter(func(f: String) -> bool: return "walk away" in f), [])
	eq("G5-03", "... with one tile beside it that he can walk on", got.call(func() -> void:
		OWBook.move_thing(p, thing("dock", Vector2i(101, 116)), SEA)
		OWBook.put_tiles(p, OWBook.WALLS, {SEA + Vector2i(0, -1): 0})), [])
	eq("G5-03", "... or that the hammer opens", got.call(func() -> void:
		OWBook.move_thing(p, thing("dock", Vector2i(101, 116)), SEA)
		OWBook.put_tiles(p, OWBook.GROUND, {SEA + Vector2i(0, -1): OWBook.number(p, OWBook.PICTURE, 0x67)})), [])
	eq("G5-03", "a cave in the sea", got.call(func() -> void: OWBook.move_thing(p, entrance("_WestA_7"), SEA)),
		["by the door _WestA_710 Link comes out at 105,116 and cannot walk away from there: there are walls on all sides"])
	var first := OWBook.original(p)
	var walls_around := func(c: Vector2i) -> bool: return [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].all(
		func(d: Vector2i) -> bool: return first.walls[(c + d).x * 256 + (c + d).y] != 0 and not first.boots.has(c + d))
	eq("G5-03", "(two of the original have walls on all sides, of which one is a boulder: with the hammer he gets on, so nothing is said of them)",
		first.landings.keys().filter(func(k: String) -> bool: return walls_around.call(first.landings[k][0])), ["_WestA_0E20", "_WestA_1020"])
	eq("G5-03", "(22,116 has them as well: there is an entrance, but nobody comes out there)", walls_around.call(Vector2i(22, 116)), true)
	eq("G5-03", "... a door that leads out there", got.call(func() -> void:
		var e := entrance("_WestA_7")
		e.lands[0].by = Vector2i(22, 116) - e.cell
		OWBook.put_entrance(p, e)).size(), 1)
	var there := OWBook._plainly("the flute cannot open the Three Eye Rock Palace at 170,171: Link cannot stand two tiles above it", p)
	eq("G5-01", "for the list: in plain words, with the place", [there.text, there.cell, there.tab], ["The flute cannot open the Three Eye Rock Palace at 170, 171: Link cannot stand two tiles above it", Vector2i(170, 171), "Entrances"])
	there = OWBook._plainly("by the door _WestA_710 Link comes out at 105,116 and cannot walk away from there: there are walls on all sides", p)
	eq("G5-03", "... so these", [there.text, there.cell, there.door, OWBook._plainly("Link cannot walk away from the dock at 105,116: there are walls on all sides", p).cell],
		["By the right edge of _WestA_7 Link comes out at 105, 116 and cannot walk away from there: there are walls on all sides", SEA, "_WestA_710", SEA])


## Tiled always writes a name, a file changed by hand may lack it, or have a number for it. The game reads such a map.
func a_layer_without_name() -> void:
	for odd: Dictionary in [{"type": "objectgroup", "objects": []}, {"type": "objectgroup", "objects": [], "name": 7.0}]:
		new_project()
		p.put(OWBook.PATH, ["layers"], [odd] + OWBook.map(p).layers)
		var from := Vector2i(95, 85)
		var to := Vector2i(98, 87)
		eq("G5-09", "a layer with the name %s: an entrance is moved" % odd.get("name"), [OWBook.move_thing(p, entrance("_WestA_7"), to), entrance("_WestA_7").cell], ["", to])
		eq("G5-09", "... and home again, and nothing is left of it", [OWBook.move_thing(p, entrance("_WestA_7"), from), painted_beside(odd)], ["", {}])
		var wet: Vector2i = OWBook.tables(p).boots.keys()[0]
		OWBook.new_entrance(p, wet, "_WestA_7", "_WestA_710", OWBook.number(p, OWBook.PICTURE, 0xC0))
		eq("G5-09", "... a cave takes the water for the boots away", OWBook.tables(p).boots.has(wet), false)


## painted() of a map with one layer more at its beginning
func painted_beside(odd: Dictionary) -> Dictionary:
	p.begin("without it")
	p.put(OWBook.PATH, ["layers"], OWBook.map(p).layers.filter(func(l: Dictionary) -> bool: return str(l.get("name")) != str(odd.get("name"))))
	p.commit()
	var out := painted()
	p.undo()
	return out


# ------------------------------------------------------------------ 7. files, memory, the game
## Read and written back: not a byte of the map is different, and what was changed and changed back leaves no file.
func back_and_forth() -> void:
	new_project()
	for l: Dictionary in own_map.layers:
		if l.type == "tilelayer":
			var all := {}
			for at in 65536:
				if at % 7 == 0 or l.data[at] != 0:
					all[Vector2i(at % 256, at / 256)] = int(l.data[at])
			OWBook.put_tiles(p, l.name, all)
	for e: Dictionary in OWBook.entrances(p):
		OWBook.put_entrance(p, e)
		OWBook.move_thing(p, e, e.cell)
	for z: Dictionary in OWBook.zones(p):
		OWBook.put_zone(p, z)
	eq(B, "all of it read and written back: no change, the map as it was", [p.can_undo(), JSON.stringify(OWBook.map(p)) == JSON.stringify(own_map), p.save(), FileAccess.file_exists(p.file_of(OWBook.PATH))], [false, true, "", false])
	var a := Vector2i(70, 91)
	var was := tile(OWBook.GROUND, a)
	OWBook.put_tiles(p, OWBook.GROUND, {a: 17})
	OWBook.move_thing(p, entrance("_TownA_1"), Vector2i(82, 93))
	var e := OWBook.new_entrance(p, Vector2i(80, 91), "_WestA_7", "_WestA_720")
	p.save()
	var file := p.file_of(OWBook.PATH)
	var there: Dictionary = JSON.parse_string(ModFiles.read(file))
	eq(B, "a file for Tiled: its pictures are beside the adventures, its numbers whole", [there.tilesets.map(func(s: Dictionary) -> String: return s.source.get_base_dir()).all(func(s: String) -> bool: return s == "../../../tiled"), ".0" in ModFiles.read(file)], [true, false])
	eq(B, "... and the game takes it without a word", [ModFiles.map_fault(there), OWMapTables.new(there, own_map, p.data(RoomBook.ROOMS).rooms).faults], ["", PackedStringArray()])
	OWBook.drop_entrance(p, e)
	OWBook.move_thing(p, entrance("_TownA_1"), Vector2i(86, 93))
	OWBook.put_tiles(p, OWBook.GROUND, {a: was})
	eq(B, "changed back by hand: no file is left", [p.save(), FileAccess.file_exists(file)], ["", false])


func how_much_memory() -> void:
	new_project()
	OWBook.usual_wall(p, 0)
	OWBook.tables(p)
	var ground := [17, 33, 49, 57, 241, 37]
	var used := func() -> float: return OS.get_static_memory_usage() / 1048576.0
	var before: float = used.call()
	var took := []
	for i in 300:
		var cells := {}
		var walls := {}
		for j in 20:
			var c := Vector2i((i * 3 + j) % 256, (i * 7) % 256)
			cells[c] = ground[(i + j / 5) % ground.size()]
			walls[c] = OWBook.usual_wall(p, cells[c])
		took.append(usec(func() -> void:
			p.begin("Stroke")
			OWBook.put_tiles(p, OWBook.GROUND, cells)
			OWBook.put_tiles(p, OWBook.WALLS, walls)
			p.commit()
			OWBook.tables(p)))
		if i == 199:
			var mb: float = used.call() - before
			note("200 strokes of 20 tiles with their walls: %.1f MB" % mb)
			eq(B, "200 strokes of 20 tiles stay below 100 MB", [mb < 100, p._undo.size()], [true, 200])
	note("300 of them: %.1f MB; one stroke with the tables after it %.1f ms" % [used.call() - before, middle(took)])
	before = used.call()
	var all := {}
	for at in 65536:
		all[Vector2i(at % 256, at / 256)] = 33 + at % 3
	var time := usec(func() -> void: OWBook.put_tiles(p, OWBook.GROUND, all))
	var mb: float = used.call() - before
	note("65536 tiles in one step: %.1f MB, %.0f ms, undone in %.0f ms" % [mb, time / 1000.0, usec(func() -> void: p.undo()) / 1000.0])
	eq(B, "the whole map in one step stays below 10 MB", mb < 10, true)


## Holding `held` until Link is where `there` says
func go(m: Node, held: int, there: Callable, most := 900) -> bool:
	for i in most:
		if there.call():
			return true
		step(m, 1, held)
	return there.call()


## A new room and its cave in a passage, a road over the sea, a mountain in the road, and an encounter of its own in an
## area of another size; saved, and played by the game.
func in_the_game() -> void:
	new_project()
	var c := Vector2i(80, 91)
	var mountain := OWBook.number(p, OWBook.PICTURE, 0x10)
	var road := OWBook.number(p, OWBook.PICTURE, 0xF0)
	var paint := func(cells: Dictionary) -> void:
		var walls := {}
		for at: Vector2i in cells:
			walls[at] = OWBook.usual_wall(p, cells[at])
		OWBook.put_tiles(p, OWBook.GROUND, cells)
		OWBook.put_tiles(p, OWBook.WALLS, walls)
	paint.call({c + Vector2i(0, -1): mountain, c + Vector2i(0, 1): mountain, Vector2i(5, 5): road, Vector2i(6, 5): road, Vector2i(7, 5): road, Vector2i(8, 5): mountain})
	var room := RoomBook.new_room(p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	OWBook.new_entrance(p, c, room)
	var meet := RoomBook.new_room(p, "WestA", "_WestA_22", false, Vector2i(64, 32))
	OWBook.put_encounter(p, "DthMt_01", "_PATH_", meet)
	var z := zone("DthMt_01")
	z.rect = Rect2i(0, 0, 73, 57)
	OWBook.put_zone(p, z)
	OWBook.move_thing(p, thing("scene", Vector2i(42, 69)), Vector2i(5, 5))
	var first := zone("WestA_01", 1)           # the game asks for the area first: this one is not to be there any more
	first.rect = Rect2i(73, 0, 45, 97)
	OWBook.put_zone(p, first)
	OWBook.move_thing(p, thing("boulder", Vector2i(87, 96)), Vector2i(87, 98))
	eq(B, "an adventure with a place of its own, saved", [OWBook.faults(p), p.save()], [PackedStringArray(), ""])
	ModFiles.set_roots([p.folder])
	fresh_tiles()
	OWPlayer._warp_dests = []
	var m := boot_main()
	enter(m, "_WestA_00", "", true)
	settle(m)
	var out := func() -> bool: return m.mode == m.Mode.OVERWORLD and m.ow_player != null and m._change_timer <= 0
	for way: Array in [["left", GameInput.L, Vector2i(-1, 0), 2], ["right", GameInput.R, Vector2i(1, 0), 1]]:
		overworld(m, c + Vector2i(-1, 0))
		eq(B, "he walks right into the new cave", [go(m, GameInput.R, func() -> bool: return m.mode == m.Mode.SIDE_SCROLL and m.current_room == room), m._exit_enter.name], [true, room + "20"])
		settle(m)
		eq(B, "... through its %s edge and out again, and stands beside it" % way[0], [go(m, way[1], out), m.ow_player.cell(), m.ow_pc_dir], [true, c + way[2], way[3]])
	overworld(m, Vector2i(87, 95))
	eq(B, "the pass at Rauru, from which the boulder was moved, is no mountain", [m.ow_tiles[2 * (87 * 256 + 96)], m.ow_solid[87 * 256 + 96]], [0xD5, 0])
	overworld(m, Vector2i(5, 5))
	go(m, GameInput.R, func() -> bool: return false, 200)
	eq(B, "a road over the sea carries him, up to the mountain on it", m.ow_player.cell(), Vector2i(7, 5))
	go(m, GameInput.D, func() -> bool: return false, 60)
	eq(B, "... and beside it is the sea", m.ow_player.cell(), Vector2i(7, 5))
	overworld(m, Vector2i(6, 5))
	go(m, GameInput.R, func() -> bool: return m.ow_player.cell() == Vector2i(7, 5), 200)
	go(m, 0, func() -> bool: return false, 20)
	var target: Dictionary = m._encounter_target()
	eq(B, "an encounter there leads to the room that was chosen", target, {"cell": Vector2i(7, 5), "own": false, "room": meet})
	if target.get("room") == meet:
		m._enter_encounter(target)
		eq(B, "... he is in it", go(m, 0, func() -> bool: return m.mode == m.Mode.SIDE_SCROLL and m.current_room == meet), true)
		settle(m)
		eq(B, "... and back where he was", [go(m, GameInput.L, out), m.ow_player.cell()], [true, Vector2i(7, 5)])
	m.queue_free()
	OWPlayer._warp_dests = []
