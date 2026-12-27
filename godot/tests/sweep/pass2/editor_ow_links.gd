extends "res://tests/sweep/pass2/editor_ow_entrances.gd"
## The overworld and the rest of the editor: "Look for problems", "Go there" at a door to the overworld; and all of it once
## more by mouse alone, saved and played in the game.

const LINK := "LINK"


func run() -> void:
	in_words()
	pockets()
	walls_that_go()
	await open_page()
	side = world.entrances
	await a_cave_counts()
	await the_list()
	await go_there()
	await saved_in_every_tab()
	await a_wall_drawn()
	await into_another_room()
	await undo_behind_the_page()
	await played()
	await pockets_in_the_game()
	await walls_that_go_in_the_game()
	await done()


# ------------------------------------------------------------------ "Look for problems"
## Everything that OWMapTables and OWBook have to say
func in_words() -> void:
	var p := ModProject.new()
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	p.open("words")
	eq(LINK, "the original has none", OWBook.problems(p), [])
	for f: Array in [["_ExitA_1 at 80,91: there is no room _WestA_F1", "There is no room _WestA_F1, to which the entrance at 80, 91 leads", NEW],
			["_Exit_WestA at 80,91: room _WestA_7 has no door 30", "The entrance at 80, 91 leads to a door of _WestA_7 that does not exist", NEW],
			["_Exit_WestA at 80,91: it needs _AccessRm", "The entrance at 80, 91 is not complete: the game leaves it out", NEW],
			["_Exit_WestA at 80,91: _AccessRm needs four doors, for right, left, down, up: 20 10 20 10. FF = none", "The doors of the entrance at 80, 91 cannot be read. Choose them anew", NEW],
			["_Exit_WestA at 80,91: _AccessOw has to look like 10+00+01_1 (door, rows, columns, direction)", "Where Link comes out at the entrance at 80, 91 cannot be read. Choose it anew", NEW],
			["_Raft at 80,91: there is another dock 0102", "The dock at 80, 91 is there twice: this one counts", NEW],
			["_Exit_WestA at 80,91: there is another 0101_Town01, this one counts", "The story has two places for what stands at 80, 91: this one counts", NEW],
			["_Raft 0102: a route needs two docks, 0102 and 0101, in one row or column", "The raft does not go: its docks at 101, 116 and 129, 116 are not in one row or column", Vector2i(101, 116)],
			["Link cannot walk away from the dock at 105,116: there are walls on all sides", "Link cannot walk away from the dock at 105, 116: there are walls on all sides", Vector2i(105, 116)],
			["_Boulder at 300,4: outside the map", "Something stands at 300, 4, outside the map: the game leaves it out", null],
			["the areas DthMt_01 and WestA_02 overlap at 0,140: there it is WestA_02", "The areas Death Mountain 1 and Western Hyrule 2 overlap at 0, 140: there it is Western Hyrule 2", Vector2i(0, 140)],
			["encounters in WestA_01 on field lead to the room _WestA_F1, which does not exist", "There is no room _WestA_F1, to which encounters in Western Hyrule 1 on field lead", null],
			["no entrance says where Link comes out by the door _WestA_710, so it is near the North Castle", "No entrance says where Link comes out by the right edge of _WestA_7, so it is near the North Castle", null],
			["ow_world.json was written by hand. What stands in it counts, whatever the map says.", "ow_world.json was written by hand. What stands in it counts, whatever the map says.", null]]:
		var e := OWBook._plainly(f[0], p)
		eq(LINK, "in plain words: " + f[1].left(50), [e.text, e.get("cell")], [f[1], f[2]])
	eq(LINK, "... each in its tab", [OWBook._plainly("the areas DthMt_01 and WestA_02 overlap at 0,140: there it is WestA_02", p).tab, OWBook._plainly("_Raft at 80,91: there is another dock 0102", p).tab], ["Encounters", "Entrances"])


# ------------------------------------------------------------------ places that lead nowhere
## An adventure without a page of the editor
func an_adventure(named: String) -> ModProject:
	var p := ModProject.new()
	p.open(named)
	return p


## The thing of this kind on this tile, or the entrance to this room
func the(p: ModProject, kind: String, what: Variant) -> Dictionary:
	for e: Dictionary in OWBook.things(p):
		if e.kind == kind and (e.cell == what if what is Vector2i else e.get("room") == what):
			return e
	return {}


## A road in the sea: he can walk there.
func road(p: ModProject, cells: Array) -> void:
	var ground := {}
	var walls := {}
	for c: Vector2i in cells:
		ground[c] = OWBook.number(p, OWBook.PICTURE, 0xF0)
		walls[c] = 0
	OWBook.put_tiles(p, OWBook.GROUND, ground)
	OWBook.put_tiles(p, OWBook.WALLS, walls)


## Tiles from which he gets to no others: more of them than one. What gets him away is what the game has for it: an entrance
## that he walks into and the raft (main.gd _check_ow_exits), the boots, the hammer and the flute (ow_player.gd).
func pockets() -> void:
	var p := an_adventure("pockets")
	const SEA := Vector2i(105, 116)
	const E := Vector2i(1, 0)
	const S := Vector2i(0, 1)
	eq("E7", "the original, where many places have walls around them: nothing is said", OWBook.faults(p), PackedStringArray())
	var out_at := func(room: String, cells: Array) -> void:      # he comes out there by the doors of this room
		var e := the(p, "entrance", room)
		for i: int in e.lands.size():
			e.lands[i].by = cells[mini(i, cells.size() - 1)] - e.cell
		OWBook.put_entrance(p, e)
	var got := func(change: Callable) -> Array:
		p.begin("a mistake")
		change.call()
		p.commit()
		var out := Array(OWBook.faults(p))
		p.undo()
		return out
	var three := [SEA, SEA + E, SEA + E + S]
	var said := func(n: int) -> Array: return ["by the door _WestA_710 Link comes out at 105,116 and cannot walk away from there: there are only %d tiles he can walk on, with walls on all sides" % n]
	var island := func(more: Callable) -> Array: return got.call(func() -> void:
		road(p, three)
		out_at.call("_WestA_7", [SEA])
		more.call())
	eq("E7", "three tiles in the sea, by a door of a cave that is elsewhere", island.call(func() -> void: pass), said.call(3))
	eq("E7", "... with a way over to the shore", island.call(func() -> void: road(p, [SEA - E, SEA - E * 2, SEA - E * 3])), [])
	eq("E7", "... with a cave on them: that is meant", island.call(func() -> void: OWBook.new_entrance(p, SEA + E + S, "_WestA_29")), [])
	eq("E7", "... a cave that is shut", island.call(func() -> void:
		var e := OWBook.new_entrance(p, SEA + E + S, "_WestA_29")
		e.open = false
		OWBook.put_entrance(p, e)), said.call(3))
	for way: Array in [[2, []], [0, said.call(3)]]:              # he can come to it only from above, walking down
		eq("E7", "... a cave for whoever comes %s" % OWBook.SIDES[way[0]], island.call(func() -> void:
			var e := OWBook.new_entrance(p, SEA + E + S, "_WestA_29")
			e.doors = range(4).map(func(i: int) -> String: return e.doors[i] if i == way[0] else "")
			OWBook.put_entrance(p, e)), way[1])
	eq("E7", "the cave itself moved onto them: he steps off it and goes in again", got.call(func() -> void:
		road(p, three)
		OWBook.move_thing(p, the(p, "entrance", "_WestA_7"), SEA)), [])
	# what he can have with him
	var boulder := func(more: Array) -> void:
		road(p, more)
		OWBook.put_tiles(p, OWBook.GROUND, {SEA - E: OWBook.number(p, OWBook.PICTURE, 0x67)})
	eq("E7", "a boulder beside them: with the hammer that is a tile more, and one behind it", island.call(boulder.bind([SEA - E * 2])), said.call(5))
	eq("E7", "... behind which is the shore", island.call(boulder.bind([SEA - E * 2, SEA - E * 3])), [])
	eq("E7", "water for the boots, over to the shore", island.call(func() -> void:
		OWBook.put_tiles(p, OWBook.BOOTS, {SEA - E: OWBook.number(p, OWBook.MARKS, 1), SEA - E * 2: OWBook.number(p, OWBook.MARKS, 1), SEA - E * 3: OWBook.number(p, OWBook.MARKS, 1)})), [])
	eq("E7", "the River Devil on a bridge to the shore", island.call(func() -> void:
		road(p, [SEA - E * 2, SEA - E * 3])
		OWBook.move_thing(p, OWBook.things(p).filter(func(e: Dictionary) -> bool: return e.kind == "monster")[0], SEA - E)), [])
	eq("E7", "New Kasuto, which the hammer opens", island.call(func() -> void: OWBook.move_thing(p, the(p, "entrance", "_TownA_12"), SEA - E)), [])
	eq("E7", "the Three Eye Rock Palace, which the flute opens", island.call(func() -> void: OWBook.move_thing(p, the(p, "entrance", "_PalcF_00"), SEA + S)).filter(func(f: String) -> bool: return "walk away" in f), [])
	# the raft goes to the right from here. It does not start when he comes onto the dock from that side (main.gd _check_ow_exits)
	var dock := func(beside: Array) -> Array: return got.call(func() -> void:
		OWBook.move_thing(p, the(p, "dock", Vector2i(101, 116)), SEA)
		road(p, beside))
	eq("E7", "a dock with a tile below it: he steps back onto it, and the raft goes", dock.call([SEA + S]), [])
	eq("E7", "... with one where the raft comes from: from there it does not start", dock.call([SEA + E]),
		["Link cannot walk away from the dock at 105,116: there are only 2 tiles he can walk on, with walls on all sides"])
	eq("E7", "... with both", dock.call([SEA + E, SEA + E + S, SEA + S]), [])
	eq("E7", "a raft between two such places: four tiles in all, said once", got.call(func() -> void:
		OWBook.move_thing(p, the(p, "dock", Vector2i(101, 116)), SEA)
		OWBook.move_thing(p, the(p, "dock", Vector2i(129, 116)), SEA + E * 9)
		road(p, [SEA + S, SEA + E * 9 + S])), ["Link cannot walk away from the dock at 105,116: there are only 4 tiles he can walk on, with walls on all sides"])
	# monsters, files, and said once
	eq("E7", "two doors that lead to the same three tiles: said once", got.call(func() -> void:
		road(p, three)
		out_at.call("_MazIs_1", [SEA, SEA + E])).size(), 1)
	var meet := OWBook.encounters(p).values()[0].values()[0] as String
	eq("E7", "a room for encounters with a door into another room: a monster may bring him away", island.call(func() -> void:
		RoomBook.set_exit(p, meet, RoomBook.exits(p, meet)[1].name, {"goto": "_WestA_720"})).filter(func(f: String) -> bool: return "walk away" in f), [])
	eq("E7", "... but none comes where there is no ground for them", island.call(func() -> void:
		OWBook.put_tiles(p, OWBook.GROUND, {SEA: 0, SEA + E: 0, SEA + E + S: 0})
		RoomBook.set_exit(p, meet, RoomBook.exits(p, meet)[1].name, {"goto": "_WestA_720"})).filter(func(f: String) -> bool: return "walk away" in f), said.call(3))
	ModProject.write(p.folder.path_join("data/ow_world.json"), JSON.stringify({"cells": {"106,117": {"open": 1}}}))
	eq("E7", "a table written by hand counts more than the map: what it opens is not known here", island.call(func() -> void: pass).filter(func(f: String) -> bool: return "walk away" in f), [])
	DirAccess.remove_absolute(p.folder.path_join("data/ow_world.json"))
	var there := OWBook._plainly(said.call(3)[0], p)
	eq("E7", "for the list: in plain words, with the place", [there.text, there.cell, there.door],
		["By the right edge of _WestA_7 Link comes out at 105, 116 and cannot walk away from there: there are only 3 tiles he can walk on, with walls on all sides", SEA, "_WestA_710"])


## [the tiles he gets to from `c` in the game, true = he gets into a room]. He has all things, and from each tile he uses the
## hammer and walks into all four directions.
func ways_from(m: Node, c: Vector2i) -> Array:
	var out := [c]
	overworld(m, c)
	for at: Vector2i in out:
		for d: Array in [[GameInput.R, 1], [GameInput.L, 2], [GameInput.D, 4], [GameInput.U, 8]]:
			m.ow_player.place_cell(at)
			m.ow_player.move_dir = d[1]
			m.ow_player._hammer()
			step(m, 1, d[0])
			for i in 200:                      # one step, or the raft
				if m.ow_player == null or not m.ow_player.stepping():
					break
				step(m)
			if m.mode != m.Mode.OVERWORLD or m._leaving.is_valid():
				settle(m)
				return [[], true]
			if not m.ow_player.cell() in out:
				out.append(m.ow_player.cell())
	out.sort()
	return [out, false]


## The game with this adventure, a program of its own as in played(). He has every item.
func the_game(p: ModProject) -> Node:
	ModFiles.set_roots([p.folder])
	ModPanel.forget_tiles()
	OWMapFile.forget()
	OWPlayer._latched.clear()
	OWPlayer._opened_world.clear()
	OWPlayer._hammer_loaded = false
	OWPlayer._fh_by_owrc = {}
	OWPlayer._boulder_by_owrc = {}
	OWPlayer._flute_loaded = false
	OWPlayer._flute_db = {}
	OWPlayer._flute_rd = {}
	OWPlayer._rd_state = {}
	ModInfo.edit = false
	var m := boot_main()
	enter(m, "_WestA_00", "", true)
	settle(m)
	Player.items = 0xFF
	return m


## Where the game lets him go from such places, with everything he can have
func pockets_in_the_game() -> void:
	var p := an_adventure("pockets_played")
	const E := Vector2i(1, 0)
	const S := Vector2i(0, 1)
	var from := {}                             # what is there -> where he stands
	var place := func(what: String, c: Vector2i, more := []) -> Vector2i:
		from[what] = c
		road(p, [c] + more)
		return c
	var cave := func(c: Vector2i, side: int) -> void:
		var e := OWBook.new_entrance(p, c, "_WestA_29")
		e.doors = range(4).map(func(i: int) -> String: return e.doors[i] if i == side else "")
		OWBook.put_entrance(p, e)
	p.begin("places in the sea")
	var c: Vector2i = place.call("one tile", Vector2i(5, 3))
	c = place.call("three tiles", Vector2i(5, 6), [Vector2i(6, 6), Vector2i(6, 7)])
	c = place.call("a boulder", Vector2i(5, 10), [Vector2i(6, 10), Vector2i(7, 10)])
	OWBook.put_tiles(p, OWBook.GROUND, {c + E: OWBook.number(p, OWBook.PICTURE, 0x67)})
	OWBook.put_tiles(p, OWBook.WALLS, {c + E: OWBook.number(p, OWBook.MARKS, 1)})
	c = place.call("a cave from above", Vector2i(5, 14))
	cave.call(c + S, 2)
	c = place.call("a cave from the left, and he comes from above", Vector2i(5, 18))
	cave.call(c + S, 0)
	c = place.call("New Kasuto", Vector2i(5, 22))
	OWBook.move_thing(p, the(p, "entrance", "_TownA_12"), c + E)
	c = place.call("water for the boots", Vector2i(5, 26))
	OWBook.put_tiles(p, OWBook.BOOTS, {c + E: OWBook.number(p, OWBook.MARKS, 1)})
	# two routes, each from the left to the right. The first ends at its left side on a tile towards the other dock
	for r: Array in [[Vector2i(101, 116), Vector2i(129, 116), 3, E], [Vector2i(118, 50), Vector2i(135, 50), 8, S]]:
		var a: Vector2i = place.call("the left dock in row %d" % r[2], Vector2i(20, r[2]), [Vector2i(20, r[2]) + r[3]])
		var b: Vector2i = place.call("the right dock in row %d" % r[2], Vector2i(28, r[2]), [Vector2i(28, r[2]) + S])
		OWBook.move_thing(p, the(p, "dock", r[0]), a)
		OWBook.move_thing(p, the(p, "dock", r[1]), b)
	p.commit()
	eq("E7", "places in the sea, saved", p.save(), "")
	var m := the_game(p)
	for what: String in from:
		var tiles := OWBook.shut_in(p, from[what]).keys()
		tiles.sort()
		eq("E7", "in the game: from %s he gets to these tiles, or into a room" % what, [tiles, tiles.is_empty()], ways_from(m, from[what]))
	m.queue_free()
	await frames()
	ModInfo.edit = true


## The three entrances that the game opens, and takes the wall away from (ow_player.gd _ow_change_tile): the flute for the
## first, the hammer for the others
const OPENED := {"the Three Eye Rock Palace": Vector2i(172, 171), "New Kasuto": Vector2i(184, 149), "the house in the forest": Vector2i(135, 133)}


func wall_of_its_own(p: ModProject, c: Vector2i) -> void:
	for e: Dictionary in OWBook.on_its_tile(p, {"cell": c}):
		OWBook._put_wall(p, [e.layer, e.at], 1)


func walls_that_go() -> void:
	var p := an_adventure("walls_that_go")
	const EYE: Vector2i = OPENED["the Three Eye Rock Palace"]
	const IN_A_WALL := "the entrance to _PalcF_00 at 172,171 stands in a wall, Link cannot walk there"
	var got := func(change: Callable) -> Array:
		p.begin("a wall")
		change.call()
		p.commit()
		var out := Array(OWBook.faults(p))
		p.undo()
		return out
	for what: String in OPENED:
		eq("E8", "%s with a wall of its own: the game takes it away, nothing is said" % what, got.call(wall_of_its_own.bind(p, OPENED[what])), [])
	eq("E8", "a wall drawn over the house in the forest: the same", got.call(func() -> void:
		OWBook.put_tiles(p, OWBook.WALLS, {OPENED["the house in the forest"]: OWBook.number(p, OWBook.MARKS, 1)})), [])
	eq("E8", "the palace, where the flute cannot be played: it is said", got.call(func() -> void:
		wall_of_its_own(p, EYE)
		OWBook.put_tiles(p, OWBook.WALLS, {EYE + Vector2i(0, -2): OWBook.number(p, OWBook.MARKS, 1)})),
		[IN_A_WALL, "the flute cannot open the Three Eye Rock Palace at 172,171: Link cannot stand two tiles above it"])
	eq("E8", "the palace, open from the start: the flute does nothing then, and the wall stays", got.call(func() -> void:
		wall_of_its_own(p, EYE)
		for e: Dictionary in OWBook.on_its_tile(p, {"cell": EYE}):
			OWBook._put_field(p, [e.layer, e.at], "_Open", 1)), [IN_A_WALL])
	eq("E8", "a cave by which he comes out on the palace, before it is open: in a wall", got.call(func() -> void:
		wall_of_its_own(p, EYE)
		var e := the(p, "entrance", "_WestA_7")
		e.lands[0].by = EYE - e.cell
		OWBook.put_entrance(p, e)), ["by the door _WestA_710 Link comes out at 172,171, in a wall"])


## ... and in the game, with the buttons: he walks at the wall, plays or strikes, walks in, comes out and walks away.
func walls_that_go_in_the_game() -> void:
	var p := an_adventure("walls_played")
	p.begin("walls")
	for c: Vector2i in OPENED.values():
		wall_of_its_own(p, c)
	p.commit()
	eq("E8", "walls of their own, saved", [p.save(), Array(OWBook.faults(p))], ["", []])
	var m := the_game(p)
	var out := func() -> bool: return m.mode == m.Mode.OVERWORLD and m.ow_player != null and m._change_timer <= 0
	for what: String in OPENED:
		var c: Vector2i = OPENED[what]
		var flute := what == "the Three Eye Rock Palace"
		var by := Vector2i(0, 1) if flute else Vector2i(1, 0)
		var key_there: int = GameInput.D if flute else GameInput.R
		var from := c - by * (2 if flute else 1)                 # the hammer strikes the tile before him
		overworld(m, from)
		until(m, key_there, func() -> bool: return m.mode != m.Mode.OVERWORLD, 60)
		eq("E8", "in the game: %s is shut, he stands before the wall" % what, [m.mode == m.Mode.OVERWORLD, m.ow_player.cell()], [true, c - by])
		m.ow_player.place_cell(from)
		step(m, 1, GameInput.B if flute else GameInput.A)
		until(m, 0, func() -> bool: return m.ow_player.flute_timer == 0)
		var room: String = the(p, "entrance", c).room
		eq("E8", "... opened, he walks in", [until(m, key_there, func() -> bool: return m.mode == m.Mode.SIDE_SCROLL and m.current_room == room, 120), m.current_room], [true, room])
		settle(m)
		eq("E8", "... comes out by the same edge, on its tile", [until(m, GameInput.L, out), m.ow_player.cell()], [true, c])
		eq("E8", "... and walks away from there", until(m, GameInput.R, func() -> bool: return m.ow_player.cell() == c + Vector2i(1, 0), 60), true)
	enter(m, "_PalcF_16", "_PalcF_1610")
	settle(m)
	eq("E8", "the other end of the palace: he comes out on its tile too", [until(m, GameInput.R, out), m.ow_player.cell()], [true, OPENED["the Three Eye Rock Palace"]])
	eq("E8", "... and walks away from there", until(m, GameInput.L, func() -> bool: return m.ow_player.cell() == OPENED["the Three Eye Rock Palace"] - Vector2i(1, 0), 60), true)
	m.queue_free()
	await frames()
	ModInfo.edit = true


## A room behind a new cave is within reach, and one whose entrance was moved into nothing is not.
func a_cave_counts() -> void:
	await turn_to("Entrances")
	await push("New entrance")
	v.look_at_cell(NEW)
	await click(there(NEW))
	await answer("")
	var room: String = rooms_at(NEW)[0]
	eq(LINK, "a new room behind a new cave: a way leads there, nothing is wrong", Checker.all(ed.p), [])
	eq(LINK, "... Link is known to stand at its doors", [Checker._led_to(ed.p).has(room + "10"), Checker._led_to(ed.p).has(room + "20")], [true, true])
	var by_hand := mod_dir + "/data/ow_world.json"
	var write := func(cell: String, what: Dictionary) -> void: ModProject.write(by_hand, JSON.stringify({"cells": {cell: what}}))
	write.call("80,91", {"access_rm": [null, null, null, null], "access_room": [null, null, null, null]})
	eq(LINK, "a table written by hand goes over the map", [Checker.world(ed.p).cells["80,91"].open, Checker.unreached(ed.p).map(func(e: Array) -> String: return e[0])], [1, [room]])
	# saved, opened anew, and the cave taken away again
	DirAccess.remove_absolute(by_hand)
	ed.p.save()
	for written: bool in [false, true]:
		if written:
			write.call("100,60", {"open": 0})
		OWMapFile.forget()                     # as when the editor is started
		var again := ModProject.new()
		again.open("testmod")
		eq(LINK, "opened again%s: the room is within reach" % (", with a table by hand" if written else ""), Checker.unreached(again), [])
		OWBook.drop_entrance(again, OWBook.entrances(again).filter(func(e: Dictionary) -> bool: return e.room == room)[0])
		eq(LINK, "... without its cave it is not", [Checker.unreached(again).map(func(e: Array) -> String: return e[0]), Checker.world(again).cells.has("80,91")], [[room], false])
	DirAccess.remove_absolute(by_hand)
	await undo_all()
	ed.p.save()
	OWMapFile.forget()
	var lonely := Vector2i(217, 90)            # the only way to _MazIs_A
	v.look_at_cell(lonely)
	await click(there(lonely))
	await press(KEY_DELETE)
	eq(LINK, "a cave is taken away: its room is out of reach", ["_MazIs_A" in Checker.unreached(ed.p).map(func(e: Array) -> String: return e[0]), here(lonely)], [true, []])
	await undo_all()


var panel: ModPanel


func look() -> void:
	await choose("File", "Look for problems")
	for i in 20000:
		if panel._check == null:
			return
		await process_frame


func lines(g := 3) -> Array:
	return range(panel._lists[g].item_count).map(func(i: int) -> String: return panel._lists[g].get_item_text(i)) if panel._lists[g].visible else []


func click_line(i: int) -> void:
	var l := panel._lists[3]
	var scroll := l.get_parent().get_parent() as ScrollContainer
	scroll.ensure_control_visible(l)
	await frames()
	var r := l.get_item_rect(i)                # a line can be longer than the panel is wide
	await click(Vector2(scroll.global_position.x + 20, l.global_position.y + r.get_center().y))


func the_list() -> void:
	panel = ed._panels[4]
	await push("New entrance")
	v.look_at_cell(NEW)
	await click(there(NEW))
	await answer("")
	var room: String = rooms_at(NEW)[0]
	RoomBook.delete_room(ed.p, room)
	OWBook.put_encounter(ed.p, "EastA_02", "_FIELD", "_WestA_FE1")
	var z: Dictionary = OWBook.zones(ed.p).filter(func(x: Dictionary) -> bool: return x.name == "DthMt_01")[0]
	z.rect.position.y -= 8
	OWBook.put_zone(ed.p, z)
	await frames()
	await look()
	eq(LINK, "an entrance whose room was deleted is in the list, in words", [panel._heads[3].visible, panel._heads[3].text, lines()[0]], [true, "Overworld", "There is no room %s, to which the entrance at 80, 91 leads" % room])
	eq(LINK, "... with areas and encounters", [lines().size(), "Death Mountain 1" in lines()[1], "Eastern Hyrule 2" in lines()[2]], [3, true, true])
	await click_line(0)
	eq(LINK, "a click opens the overworld at the place, with the entrance chosen", [world.visible, middle(), world.tabs.get_current_tab_control(), side.chosen().get("cell"), ed._status.text], [true, NEW, side, NEW, lines_said(0)])
	await press(KEY_DELETE)
	eq(LINK, "... Del takes it away", here(NEW), [])
	await press(KEY_ESCAPE)
	if world.visible:
		await press(KEY_ESCAPE)
	eq(LINK, "back in the room the line at the right does not speak of the map any more", [world.visible, ed._where.text], [false, ""])
	await look()
	eq(LINK, "one less", lines().size(), 2)
	await click_line(1)
	eq(LINK, "one about an area opens the tab Encounters, with the area chosen", [world.visible, world.tabs.get_current_tab_control(), world.meetings.chosen().get("name"), "_WestA_FE1" in reads()], [true, world.meetings, "EastA_02", true])
	await undo_all()
	# a door by which Link comes out in a wall
	OWBook.put_tiles(ed.p, OWBook.WALLS, {CAVES + Vector2i(0, -1): 258})
	var e: Dictionary = here(CAVES)[0].duplicate(true)
	for l: Dictionary in e.lands:
		l.by = Vector2i(0, -1)
	OWBook.put_entrance(ed.p, e)
	await press(KEY_O)
	if world.visible:
		await press(KEY_O)
	await look()
	eq(LINK, "a door that leads into a wall", [lines().size(), lines()[0]], [1, "By the right edge of _WestA_7 Link comes out at 95, 84, in a wall"])
	await click_line(0)
	eq(LINK, "... a click chooses its entrance, marks the place, and says it again", [side.chosen().get("cell"), v.marked.get("cell"), ed._status.text], [CAVES, CAVES + Vector2i(0, -1), lines_said(0)])
	await undo_all()
	await more_lines()


## What a click on a line chooses
func more_lines() -> void:
	var town: Dictionary = here(RAURU)[1].duplicate(true)
	town.room = "_TownA_FE"
	OWBook.put_entrance(ed.p, town)
	var dock: Dictionary = OWBook.things(ed.p).filter(func(x: Dictionary) -> bool: return x.kind == "dock" and x.cell == Vector2i(129, 116))[0]
	OWBook.move_thing(ed.p, dock, Vector2i(129, 118))
	OWBook.move_thing(ed.p, here(Vector2i(62, 193))[0], NEW)
	if world.visible:
		await press(KEY_O)
	await look()
	var all := lines()
	var find := func(part: String) -> int: return all.find_custom(func(t: String) -> bool: return part in t)
	eq(LINK, "a dock out of its row: one line, with both places", all.filter(func(t: String) -> bool: return "raft" in t), ["The raft does not go: its docks at 101, 116 and 129, 118 are not in one row or column"])
	await click_line(find.call("raft"))
	eq(LINK, "... a click goes to a dock", [side.chosen().get("kind"), middle()], ["dock", Vector2i(101, 116)])
	await press(KEY_O)
	await click_line(find.call("_TownA_FE"))
	eq(LINK, "of two entrances on a tile the one that the line is about is chosen", [side.chosen().get("room"), "There is no such room." in reads()], ["_TownA_FE", true])
	await press(KEY_O)
	await click_line(find.call("The boulder circle opens"))
	eq(LINK, "a line about a place without an entrance: nothing else is shown as if it were about that", [middle(), side.chosen(), "Click an entrance" in reads()], [Vector2i(62, 193), {}, true])
	var list := panel._lists[3]
	eq(LINK, "a line that is cut has all of its text beside the mouse", range(list.item_count).all(func(i: int) -> bool: return list.get_tooltip(list.get_item_rect(i).get_center()) == list.get_item_text(i)), true)
	await undo_all()


func lines_said(i: int) -> String:
	return panel._found[3][i][1] + "."


# ------------------------------------------------------------------ "Go there"
func go_there() -> void:
	if world.visible:
		await press(KEY_O)
	ed.open_room("_WestA_7")
	ed.follow("_WestA_710")
	await frames()
	eq(LINK, "Go there: the entrance that has the door is chosen, the place is marked", [world.visible, world.tabs.get_current_tab_control(), side.chosen().get("cell"), v.marked.get("cell"), "Link comes out here by the right edge of" in ed._status.text], [true, side, CAVES, CAVES, true])
	await press(KEY_O)
	# a new room, whose door nobody has put on the map
	ed.open_room("_WestA_1")
	var room := RoomBook.new_room(ed.p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	RoomBook.put_exits(ed.p, room, RoomBook.exits(ed.p, room).map(func(e: Dictionary) -> Dictionary: return e.merged({"goto": "OW"}, true)))
	ed.open_room(room)
	await frames()
	var n := steps()
	ed.follow(room + "20")
	await frames()
	eq(LINK, "a door without a place: it asks for one", [world.visible, world.tabs.get_current_tab_control(), ed._ask.visible, "by the left edge of %s" % room in ed._ask.dialog_text], [true, side, true, true])
	ed._ask.hide()
	ed._ask.confirmed.emit()
	await frames()
	eq(LINK, "... yes: the next click is the place", [v.pick.is_valid(), ed._status.text], [true, "Click the tile for the new entrance. Esc stops."])
	v.look_at_cell(NEW)
	await click(there(NEW))
	eq(LINK, "... and he comes out there, in one step", [rooms_at(NEW), here(NEW)[0].lands.any(func(l: Dictionary) -> bool: return l.door == room + "20"), steps() - n], [[room], true, 1])
	eq(LINK, "... nothing is wrong", Array(OWBook.faults(ed.p)), [])
	await press(KEY_ESCAPE)
	ed.follow(room + "20")
	await frames()
	eq(LINK, "now the door leads there", [ed._ask.visible, side.chosen().get("cell"), v.marked.is_empty()], [false, NEW, false])
	var meet := ""
	for r: String in RoomBook.all(ed.p):
		if meet == "" and RoomBook.number(ed.p.at(RoomBook.ROOMS, ["rooms", r]), "encounter") != 0:
			meet = r + "10"
	eq(LINK, "a door of an encounter has no place to show", world.show_door(meet), false)
	await undo_all()


# ------------------------------------------------------------------ between the parts
## The keys of the editor go through, whatever tab is in front.
func saved_in_every_tab() -> void:
	if not world.visible:
		await press(KEY_O)
	for t: String in ["Ground", "Entrances", "Encounters", "Names"]:
		await turn_to(t)
		ed.p.put(ModProject.MOD, ["author"], t)
		await frames()
		ed.say("")
		await press(KEY_S, true)
		eq(LINK, "Ctrl+S saves with the tab %s in front" % t, [ed.p.unsaved(), saved("mod.json").get("author"), ed._status.text], [false, t, "Saved in " + mod_dir])
		await press(KEY_Z, true)
		eq(LINK, "... Ctrl+Z takes back", [ed.p.at(ModProject.MOD, ["author"], "") != t, str(world.tabs.get_current_tab_control().name)], [true, t])
	await undo_all()
	ed.p.save()


## The line at the bottom, after a wall was drawn over the house in the forest: the hammer gets him there all the same.
func a_wall_drawn() -> void:
	const HOUSE: Vector2i = OPENED["the house in the forest"]
	await turn_to("Ground")
	await push("Walls only")
	await press(KEY_B)
	v.look_at_cell(HOUSE)
	await click(there(HOUSE))
	eq("E8", "a wall drawn over the house in the forest: it is not said that he cannot get there", [seen([HOUSE]), "cannot get to" in ed._status.text], [["wall"], false])
	await press(KEY_E)
	await click(there(HOUSE))
	eq("E8", "... taken away again: that is said", [seen([HOUSE]), ed._status.text], [[""], "There is no wall at %s any more." % v.words_at(HOUSE)])
	await press(KEY_B)
	await push("The ground")
	await undo_all()


func arrow_doors() -> Array:
	return side.arrows().map(func(a: Dictionary) -> String: return a.door)


## By a door that was connected to another room he does not come out here any more, though the map keeps the place.
func into_another_room() -> void:
	await turn_to("Entrances")
	await push("New entrance")
	v.look_at_cell(NEW)
	await click(there(NEW))
	await answer("")
	var room: String = rooms_at(NEW)[0]
	var second := RoomBook.new_room(ed.p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	await frames()
	eq(LINK, "a new cave: an arrow and a choice for each edge", [arrow_doors(), side.fields.has("out" + room + "10"), side.fields.has("out" + room + "20")], [[room + "20", room + "10"], true, true])
	var spot: Vector2 = side.arrows()[1].at
	RoomBook.connect_exits(ed.p, room + "10", second + "20")
	await frames()
	eq(LINK, "one edge leads to another room now: that is said in place of the choice", [side.fields.has("out" + room + "10"), side.fields.has("out" + room + "20"), "leads to " + ed.room_title(second) in reads()], [false, true, true])
	eq(LINK, "... it has no arrow", arrow_doors(), [room + "20"])
	var n := steps()
	await drag(v.global_position + spot, v.global_position + spot + Vector2(96, 0))
	await click(there(NEW))
	eq(LINK, "... nothing can be dragged there, and the map keeps the place", [steps() - n, here(NEW)[0].lands.map(func(l: Dictionary) -> String: return l.door)], [0, [room + "20", room + "10"]])
	button(v.global_position + side.arrows()[0].at, true)
	eq(LINK, "... the other arrow is still the one for its door", side._land, 0)
	await press(KEY_ESCAPE)
	button(v.global_position + side.arrows()[0].at, false)
	RoomBook.connect_exits(ed.p, room + "20", second + "10")
	await frames()
	eq(LINK, "both edges: he does not come out here", [arrow_doors(), "all doors of this room lead to other rooms" in reads(), "Drag a yellow arrow" in reads()], [[], true, false])
	RoomBook.set_exit(ed.p, room, room + "10", {"goto": null})
	await frames()
	eq(LINK, "a door without a way of its own leads back to the one that leads to it", [arrow_doors(), "leads to " + ed.room_title(second) in reads()], [[], true])
	RoomBook.set_exit(ed.p, second, second + "20", {"goto": null})
	RoomBook.set_exit(ed.p, room, room + "10", {"goto": "OW"})
	await frames()
	eq(LINK, "out to the overworld again: the place is there as before", [arrow_doors(), shown_in(side.fields["out" + room + "10"])], [[room + "10"], "here, looks right"])
	await undo_all()
	await click(there(NORTH))
	eq(LINK, "the door of the North Castle leads to itself: he comes out there", [side.chosen().room, arrow_doors(), side.fields.has("out_WestA_0000")], ["_WestA_00", ["_WestA_0000"], true])


## The room that is open behind the page is taken back: the page stays where it is.
func undo_behind_the_page() -> void:
	ed.open_room("_WestA_7")
	await press(KEY_O)
	for some_thing: bool in [true, false]:
		await push("New entrance")
		v.look_at_cell(NEW)
		await click(there(NEW))
		await answer("")
		var room: String = rooms_at(NEW)[0]
		ed.open_room(room)
		await press(KEY_O)
		eq(LINK, "the new room is open behind the page", [ed.view.room, side.chosen().get("room"), v.from_room], [room, room, room])
		v.zoom_to(1.0)
		if some_thing:
			await click(there(Vector2i(101, 116)))
		v.look_at_cell(Vector2i(103, 114))
		var was := [v.pan, v.zoom, side.chosen().get("kind") if some_thing else null]
		await press(KEY_Z, true)
		eq(LINK, "taken back: the room before is open, the page stays", [RoomBook.exists(ed.p, room), ed.view.room, world.visible, ed._split.visible], [false, "_WestA_7", true, false])
		eq(LINK, "... where it was, and what is chosen is still chosen" if some_thing else "... where it was; what was chosen is gone, and nothing else is chosen", [v.pan, v.zoom, side.chosen().get("kind")], was)
		eq(LINK, "... the name beside the entrance is that of the room before", v.from_room, "_WestA_7")
		if not some_thing:
			await press(KEY_Y, true)
			eq(LINK, "... done again: nor does it jump then", [v.pan, v.zoom, ed.view.room], [was[0], was[1], "_WestA_7"])
			await press(KEY_Z, true)
	await press(KEY_O)
	await press(KEY_O)
	eq(LINK, "opened anew it begins at the room that is open", [middle(), side.chosen().get("room")], [CAVES, "_WestA_7"])
	await undo_all()


# ------------------------------------------------------------------ played
func until(m: Node, held: int, there_now: Callable, most := 900) -> bool:
	for i in most:
		if there_now.call():
			return true
		step(m, 1, held)
	return there_now.call()


## By mouse alone: a cave with a new room, and an area that reaches over another one with a room of its own for encounters
func played() -> void:
	if not world.visible:
		await press(KEY_O)
	await turn_to("Entrances")
	await push("New entrance")
	v.look_at_cell(NEW)
	await click(there(NEW))
	await answer("")
	var room: String = rooms_at(NEW)[0]
	await turn_to("Encounters")
	var zones := func(c: Vector2i) -> String: return world.meetings.area_at(c)
	var free := func(c: Vector2i) -> bool: return world.meetings.ground_at(c) == "_FORES" and OWBook.tables(ed.p).walls[c.x * 256 + c.y] == 0 and here(c).is_empty()
	var wood := OWView.NOWHERE                 # two tiles of forest beside each other
	for c: Vector2i in cells_in(Rect2i(140, 20, 60, 60)):
		if wood == OWView.NOWHERE and free.call(c) and free.call(c + Vector2i(1, 0)):
			wood = c
	var area: String = zones.call(wood)
	eq(LINK, "the place of the encounter: a forest in the east", area.left(5), "EastA")
	await push("Western Hyrule 2")
	v.zoom_to(0.25)
	var r: Rect2i = world.meetings.chosen().rect
	await hold(r.get_center(), wood)
	await release(wood)
	eq(LINK, "Western Hyrule 2 drawn over it counts there", [zones.call(wood), steps()], ["WestA_02", 2])
	await click(await at_mid(world.meetings.fields["_FORES"]))
	ed.chooser.list.select(ed.chooser._shown.find("_EastA_22"))
	ed.chooser._done()
	await frames()
	await push("Western Hyrule 1")
	await click(await at_mid(world.meetings.fields["_FIELD"]))
	ed.chooser.list.select(ed.chooser._shown.find(""))
	ed.chooser._done()
	await frames()
	await press(KEY_S, true)
	eq(LINK, "saved", [ed.p.unsaved(), files(mod_dir).filter(func(f: String) -> bool: return "ow_" in f and not f.ends_with(".bak"))], [false, ["data/ow_encounters.json", "ow_tile_data/OvrwA_00.json"]])
	var faults := OWBook.problems(ed.p).map(func(e: Dictionary) -> String: return e.text)
	eq(LINK, "only that areas lie on each other is said", faults.all(func(t: String) -> bool: return " overlap at " in t), true)
	ModInfo.edit = false
	OWMapFile.forget()                         # the game is a program of its own and knows nothing of what was looked at here
	var m := boot_main()
	enter(m, "_WestA_00", "", true)
	settle(m)
	var out := func() -> bool: return m.mode == m.Mode.OVERWORLD and m.ow_player != null and m._change_timer <= 0
	for way: Array in [["left", GameInput.R, Vector2i(-1, 0), "20", GameInput.L, OWBook.LEFT], ["right", GameInput.L, Vector2i(1, 0), "10", GameInput.R, OWBook.RIGHT]]:
		overworld(m, NEW + way[2])
		eq(LINK, "in the game: from the %s into the new cave" % way[0], [until(m, way[1], func() -> bool: return m.mode == m.Mode.SIDE_SCROLL and m.current_room == room), m._exit_enter.name], [true, room + way[3]])
		settle(m)
		eq(LINK, "... back out by the same edge: he stands at it, and looks away from it", [until(m, way[4], out), m.ow_player.cell(), m.ow_pc_dir], [true, NEW, way[5]])
	overworld(m, wood + Vector2i(1, 0))        # the game asks for the area on the tile that he leaves
	until(m, GameInput.L, func() -> bool: return m.ow_player.cell() == wood)
	until(m, 0, func() -> bool: return false, 20)
	var target: Dictionary = m._encounter_target()
	eq(LINK, "an encounter in the area that was moved leads to the room that was chosen", target.get("room"), "_EastA_22")
	if target.get("room") == "_EastA_22":
		m._enter_encounter(target)
		eq(LINK, "... he is in it", until(m, 0, func() -> bool: return m.mode == m.Mode.SIDE_SCROLL and m.current_room == "_EastA_22"), true)
		settle(m)
		eq(LINK, "... and back where he was", [until(m, GameInput.L, out), m.ow_player.cell()], [true, wood])
	where_monsters_are(m)
	m.queue_free()
	await frames()
	ModInfo.edit = true
	await undo_all()
	eq(LINK, "everything can be undone", [here(NEW), RoomBook.exists(ed.p, room), zones.call(wood), OWBook.encounters(ed.p) == encounters_of_the_original()], [[], false, area, true])
	ed.p.save()


func encounters_of_the_original() -> Dictionary:
	var p := ModProject.new()
	p.open("words")
	return OWBook.encounters(p)


## The sentences of the tab "Encounters", in the game. "Field" has no room now in Western Hyrule 1. Link stands still.
func where_monsters_are(m: Node) -> void:
	var t := OWBook.tables(ed.p)
	var a_tile := func(ok: Callable) -> Vector2i:
		for x in 118:
			for y in 97:
				var c := Vector2i(x, y)
				if t.walls[x * 256 + y] == 0 and not t.boots.has(c) and here(c).is_empty() and ok.call(c):
					return c
		return OWView.NOWHERE
	var ground := func(g: String) -> Vector2i: return a_tile.call(func(c: Vector2i) -> bool: return world.meetings.ground_at(c) == g and world.meetings.area_at(c) == "WestA_01")
	var bridge: Vector2i = a_tile.call(func(c: Vector2i) -> bool: return t.tiles[c.x * 256 + c.y] in [4 << 8 | 0xB2, 4 << 8 | 0xB3])
	var field: Vector2i = ground.call("_FIELD")
	eq(LINK, "where there is no room monsters appear all the same, but nothing happens when they catch Link", monsters(m, field), [true, false])
	m.ow_enc.rooms["_Rm_FIELD_WestA_01"] = "_WestA_22"
	eq(LINK, "... with a room they lead him into it", monsters(m, field)[1], true)
	eq(LINK, "on a road none appear, and one that comes from beside it leads him into the room", monsters(m, ground.call("_PATH_")), [false, true])
	eq(LINK, "on a bridge none appear, and nothing happens", [bridge != OWView.NOWHERE, monsters(m, bridge)], [true, [false, false]])
	var areas: Array = m.ow_world.zones
	m.ow_world.zones = []
	eq(LINK, "without an area they appear, and nothing happens", monsters(m, field), [true, false])
	m.ow_world.zones = areas


## [do monsters appear while Link stands here, does he get into a room when one is on him]
func monsters(m: Node, c: Vector2i) -> Array:
	overworld(m, c)
	m._ow_spawn_timer = 0                      # overworld() holds them back
	var some := false
	for i in 300:
		if not in_group("ow_monsters").is_empty():
			some = true
			break
		step(m)
	var one := OWMonster.make(false)
	one.slot = 5
	one.life = 100
	one.add_to_group("ow_monsters")
	m.add_child(one)
	for i in 40:
		if m.mode == m.Mode.OVERWORLD and is_instance_valid(one):
			one.pos = m.ow_player.pos + Vector2(8, 8)
		step(m)
	var caught: bool = m.ow_encounter_type != 0 or m.mode != m.Mode.OVERWORLD
	for x in in_group("ow_monsters"):
		x.queue_free()
	return [some, caught]
