extends "res://tests/sweep/pass2/editor_ow_book.gd"
## The second half of it: whatever stands on the overworld, moved


func run() -> void:
	parts([moving, what_stays_behind, there_and_back, where_he_stands, the_pass_at_rauru, water_for_the_boots, only_out])


## Can Link stand there, with or without the boots?
func stands(t: OWMapTables, c: Vector2i) -> bool:
	return OWBook.inside(c) and (t.walls[c.x * 256 + c.y] == 0 or t.boots.has(c))


## Has it walls on all four sides?
func walls_around(t: OWMapTables, c: Vector2i) -> bool:
	return [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].all(func(d: Vector2i) -> bool: return not stands(t, c + d))


## An entrance by which he only comes out has no side of its own, so it would fit onto any other, and nobody could part them.
func only_out() -> void:
	new_project()
	var room := RoomBook.new_room(p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	var c := Vector2i(80, 91)
	var e := OWBook.new_entrance(p, c, room)
	e.doors = OWBook.NONE
	OWBook.put_entrance(p, e)
	var cave := entrance("_WestA_7")
	const ALONE := "There is an entrance already. One by which Link only comes out stays alone when it is moved."
	eq(B, "only out: not moved onto another entrance", [OWBook.move_thing(p, entrance(room), cave.cell), entrance(room).cell], [ALONE, c])
	eq(B, "... nor another one onto it", [OWBook.move_thing(p, cave, c), entrance("_WestA_7").cell], [ALONE, cave.cell])
	eq(B, "... but to where nothing is", [OWBook.move_thing(p, entrance(room), c + Vector2i(2, 0)), entrance(room).cell], ["", c + Vector2i(2, 0)])
	var back := entrance("_PalcA_D")
	var palace := entrance("_PalcA_00")
	eq(B, "the back of a palace, only out, moves with its front", [back.doors, OWBook.move_thing(p, palace, palace.cell + Vector2i(0, 1)), entrance("_PalcA_D").cell - palace.cell], [OWBook.NONE, "", Vector2i(0, 1)])
	eq(B, "... and home again", [OWBook.move_thing(p, entrance("_PalcA_D"), palace.cell), entrance("_PalcA_00").cell], ["", palace.cell])


## What the tables have to say when everything about the tile `from` is on `to`
func shifted(t: OWMapTables, from: Vector2i, to: Vector2i, doors: Array) -> Dictionary:
	var out := {}
	for k: String in SAID:
		out[k] = t.get(k).duplicate(true) if t.get(k) is Dictionary or t.get(k) is Array else t.get(k)
	for k: String in ["cells", "shuffled", "hammer"]:
		if out[k].has(from):
			out[k][to] = out[k][from]
			out[k].erase(from)
	for k: String in ["places", "circle"]:
		for i in out[k]:
			if out[k][i] == from:
				out[k][i] = to
	for d: String in doors:
		out.landings[OWMapTables.full(d, 2)][0] += to - from
	out.hidden = out.hidden.map(func(c: Array) -> Array: return [to.x, to.y] if c == [from.x, from.y] else c)
	out.erase("rooms")                         # looked at by itself
	out.erase("tiles")
	out.erase("walls")
	return out


## Entrances of every kind, one tile away
func moving() -> void:
	new_project()
	var all := OWBook.entrances(p)
	var t := OWBook.original(p)
	var off := []
	var some := {}                             # tiles
	for i in all.size():
		if i % 9 == 0 or OWBook.on_its_tile(p, all[i]).size() > 1:
			some[all[i].cell] = all[i]
	var took := []
	for c: Vector2i in some:
		var to := c + Vector2i(1, 0)
		for d in [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if OWBook.why_not(p, some[c], to) != "":
				to = c + d
		var doors := []
		for e: Dictionary in OWBook.on_its_tile(p, some[c]):
			doors.append_array(e.lands.map(func(l: Dictionary) -> String: return l.door))
		var why := []
		took.append(usec(func() -> void: why.append(OWBook.move_thing(p, some[c], to))))
		var now := OWBook.tables(p)
		var want := shifted(t, c, to, doors)
		for d: String in doors:                # one that does not fit there gets another
			var n := OWMapTables.full(d, 2)
			if not stands(now, want.landings[n][0]):
				want.landings[n] = now.landings[n]
				if not stands(now, now.landings[n][0]) and stands(t, t.landings[n][0]):
					off.append([some[c].room, d, "comes out in a wall"])
		for k: String in want:
			if k == "hidden":
				want[k].sort()
				now.hidden.sort()
			if want[k] != now.get(k):
				off.append([some[c].room, k])
		var elsewhere := func(a: PackedInt32Array, b: PackedInt32Array) -> Array:
			return Array(OWBook.unlike(a, b)).filter(func(at: int) -> bool: return not at in [c.x * 256 + c.y, to.x * 256 + to.y])
		if elsewhere.call(t.tiles, now.tiles) + elsewhere.call(t.walls, now.walls) != []:
			off.append([some[c].room, "tiles of others"])
		if t.walls[c.x * 256 + c.y] == 0 and now.walls[to.x * 256 + to.y] != 0 and not now.boulders.any(func(b: Array) -> bool: return b[0] == to):
			off.append([some[c].room, "in a wall"])
		for r: String in t.rooms:
			if t.rooms[r] != now.rooms[r] and not (t.rooms[r] == c and now.rooms[r] == to):
				off.append([some[c].room, "place of " + r])
		if why != [""] or p._undo.size() != 1 or p.undo() != "Move":
			off.append([some[c].room, why])
	eq(B, "%d places with entrances moved by one tile: everything else is as it was, one step each" % some.size(), [off, some.size() > 40], [[], true])
	eq(B, "... and undone", [painted(), apart(OWBook.tables(p), t)], [{}, []])
	note("moving an entrance: %.0f ms" % middle(took))
	var town := entrance("_TownA_1")
	eq(B, "both ends of Rauru go together", [OWBook.move_thing(p, town, Vector2i(82, 93)), OWBook.on_its_tile(p, {"cell": Vector2i(82, 93)}).size(), entrance("_TownA_1").cell, OWBook.tables(p).places["_Rauru01"]],
		["", 2, Vector2i(82, 93), Vector2i(82, 93)])
	eq(B, "where it cannot go", [OWBook.move_thing(p, town, Vector2i(256, 3)), OWBook.move_thing(p, town, Vector2i(100, 60)), OWBook.move_thing(p, town, Vector2i(93, 101)), OWBook.move_thing(p, town, Vector2i(101, 116)),
		OWBook.move_thing(p, town, Vector2i(82, 93)), p._undo.size()],
		["This is outside the map.", "There is an entrance already, from all sides.", "There is a boulder already.", "There is a dock already.", "", 1])


func what_stays_behind() -> void:
	new_project()
	OWBook.move_thing(p, entrance("_TownA_1"), Vector2i(82, 93))
	eq(B, "where Rauru was there is the grass that lies below it", land(Vector2i(86, 93)), [0x420, 0])
	OWBook.move_thing(p, thing("dock", Vector2i(129, 116)), Vector2i(120, 116))
	eq(B, "a dock is moved: its old place is not sea that he can walk on", [land(Vector2i(129, 116))[1] != 0 or land(Vector2i(129, 116))[0] != OWMapTables.WATER, OWBook.tables(p).faults, land(Vector2i(120, 116))], [true, PackedStringArray(), [0x4B0, 0]])
	OWBook.move_thing(p, thing("dock", Vector2i(120, 116)), Vector2i(120, 118))
	eq(B, "... out of line with its other end: that is a problem", OWBook.tables(p).faults.size(), 2)
	OWBook.move_thing(p, thing("boulder", Vector2i(62, 190)), Vector2i(62, 189))
	eq(B, "below a boulder of the circle there is no wall any more when it is gone", [land(Vector2i(62, 190)), land(Vector2i(62, 189)), OWBook.tables(p).circle[1]], [[0x584, 0], [0x465, 1], Vector2i(62, 189)])
	OWBook.move_thing(p, thing("monster", Vector2i(141, 138)), Vector2i(141, 139))
	eq(B, "the River Devil", [OWBook.tables(p).devils[1][0], land(Vector2i(141, 138))], [Vector2i(141, 139), [0x4B3, 0]])
	OWBook.move_thing(p, thing("scene", Vector2i(63, 91)), Vector2i(60, 91))
	eq(B, "a mark for the pause map goes alone", [OWBook.tables(p).rooms["_WestA_3C"], OWBook.tables(p).places["_North_Palace01"], OWBook.tables(p).tiles == anew().tiles], [Vector2i(60, 91), Vector2i(63, 91), true])
	new_project()
	OWBook.move_thing(p, entrance("_EastA_64"), Vector2i(178, 222))
	eq(B, "a cave takes the mark of the room behind it along", [OWBook.tables(p).rooms["_EastA_65"], land(Vector2i(179, 222))], [Vector2i(178, 222), [0x4C0, 1]])
	OWBook.move_thing(p, entrance("_WestA_29"), Vector2i(62, 86))
	eq(B, "a hidden one takes its sparkle along", [[62, 86] in OWBook.tables(p).hidden, [63, 86] in OWBook.tables(p).hidden, OWBook.tables(p).hidden.size()], [true, false, 29])
	var c := entrance("_WestA_29")
	OWBook.move_thing(p, c, Vector2i(0, 0))
	eq(B, "... and into a wall, where it can be entered all the same", [land(Vector2i(0, 0)), field(entrance("_WestA_29"), "_Solid")], [[OWMapTables.WATER, 0], 0.0])
	OWBook.move_thing(p, c, Vector2i(86, 116))
	eq(B, "... below a boulder, which is still in the way", [entrance("_WestA_29").cell, land(Vector2i(86, 116)), field(entrance("_WestA_29"), "_Solid")], [Vector2i(86, 116), [0x461, 1], null])
	var cave := OWBook.new_entrance(p, Vector2i(200, 5), "_WestA_7")
	eq(B, "a boulder cannot stand on a cave that is to be seen", OWBook.move_thing(p, thing("boulder", Vector2i(86, 116)), cave.cell), "There is an entrance already.")
	OWBook.drop_entrance(p, cave)
	eq(B, "taken away again over the sea: sea, with its wall", land(Vector2i(200, 5)), [OWMapTables.WATER, 1])


## Everything that stands on the map, moved by a tile and back by hand, leaves nothing behind. For as long the adventure
## has only what a move looks at, the tiles around the things and the rooms they belong to: so the tables are there in half
## the time. In the end the rest is put back, and the whole map compared.
func there_and_back() -> void:
	new_project()
	for c: Vector2i in [Vector2i(68, 90), Vector2i(47, 48)]:
		OWBook.drop_entrance(p, OWBook.new_entrance(p, c, "_WestA_7"))
		eq(B, "sea at the coast, after a cave there was made and taken away", [land(c), painted(), p.is_mine(OWBook.PATH)], [[OWMapTables.WATER, 1], {}, false])
	var places := {}
	for e: Dictionary in OWBook.things(p):
		if e.kind != "scene" or not places.has(e.cell):
			places[e.cell] = e if not places.has(e.cell) or places[e.cell].kind != "boulder" else places[e.cell]
	var near := {}                             # places in a layer
	for c: Vector2i in places:
		for x in range(-5, 6):
			for y in range(-5, 6):
				near[(c.y + y) * 256 + c.x + x] = true
	var few := own_map.duplicate(true)
	layer(few, OWBook.NAMES).data.fill(0.0)
	for n: String in [OWBook.GROUND, OWBook.WALLS]:
		var data: Array = layer(few, n).data
		for at in 65536:
			if not near.has(at):
				data[at] = 0.0
	var rooms: Dictionary = p.data(RoomBook.ROOMS).rooms
	var theirs := {}
	for e: Dictionary in OWBook.things(p):
		for r: String in e.get("rooms", [e.get("room", "")]):
			if rooms.has(r):
				theirs[r] = rooms[r]
	p.put(OWBook.PATH, [], few)
	p.put(RoomBook.ROOMS, ["rooms"], theirs)
	var off := []
	var wet := 0
	for c: Vector2i in places:
		var e: Dictionary = places[c]
		var to := c
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(2, 0), Vector2i(0, 2)]:
			if OWBook.why_not(p, e, c + d) == "" and not OWBook.tables(p).boots.has(c + d):
				to = c + d
				break
		if to == c:
			wet += 1
			continue
		OWBook.move_thing(p, e, to)
		OWBook.move_thing(p, e, c)
		if OWBook.map(p).layers.slice(12, 22) != own_map.layers.slice(12, 22) or [OWBook.GROUND, OWBook.WALLS, OWBook.SPARKLES, OWBook.BOOTS].any(
				func(n: String) -> bool: return [c, to].any(func(x: Vector2i) -> bool: return tile(n, x) != int(layer(own_map, n).data[x.y * 256 + x.x]))):
			off.append([e.kind, e.get("room", ""), c, to])
			p.put(OWBook.PATH, [], few)
	p.put(RoomBook.ROOMS, ["rooms"], rooms)
	p.put(OWBook.PATH, ["layers", OWBook.layer(p, OWBook.NAMES), "data"], layer(own_map, OWBook.NAMES).data)
	for n: String in [OWBook.GROUND, OWBook.WALLS]:      # what is near stays as the moves left it
		var data: Array = OWBook.map(p).layers[OWBook.layer(p, n)].data.duplicate()
		for at in 65536:
			if not near.has(at):
				data[at] = layer(own_map, n).data[at]
		p.put(OWBook.PATH, ["layers", OWBook.layer(p, n), "data"], data)
	eq(B, "%d things there and back: the map is as it was" % (places.size() - wet), [off, wet < 5, OWBook.map(p) == own_map, p.is_mine(OWBook.PATH)], [[], true, true, false])
	OWBook.move_thing(p, thing("boulder", Vector2i(51, 164)) if not thing("boulder", Vector2i(51, 164)).is_empty() else thing("boulder", Vector2i(50, 174)), Vector2i(70, 91))
	OWBook.move_thing(p, entrance("_WestA_29"), Vector2i(0, 0))
	OWBook.move_thing(p, thing("boulder", Vector2i(70, 91)), Vector2i(0, 0))
	OWBook.move_thing(p, thing("boulder", Vector2i(0, 0)), Vector2i(70, 91))
	eq(B, "a boulder on a hidden entrance in the sea and off again: one can get in as before", [land(Vector2i(0, 0)), OWBook.faults(p)], [[OWMapTables.WATER, 0],
		PackedStringArray(["by the door _WestA_2920 Link comes out at 0,0 and cannot walk away from there: there are walls on all sides"])])


## The places outside after a move
func where_he_stands() -> void:
	new_project()
	var c := Vector2i(80, 91)
	OWBook.put_tiles(p, OWBook.WALLS, {c + Vector2i(-1, 0): 258, c + Vector2i(1, 0): 258})
	OWBook.move_thing(p, entrance("_MazIs_1"), c)
	eq(B, "a tunnel across, moved into a passage that leads down", [outside(entrance("_MazIs_1")), OWBook.faults(p), p._undo.size()], [{"20": [0, -1, 8], "10": [0, 1, 4]}, PackedStringArray(), 2])
	new_project()
	var off := []
	var n := 0
	var alone := 0
	for e: Dictionary in OWBook.entrances(p):
		n += int(e.lands.any(func(l: Dictionary) -> bool: return l.by != Vector2i.ZERO))
		if n % 2 == 0 or not e.lands.any(func(l: Dictionary) -> bool: return l.by != Vector2i.ZERO):
			continue
		var to: Vector2i = [Vector2i(0, 91), Vector2i(255, 100), c, Vector2i(100, 0), Vector2i(0, 255)][n % 5]
		OWBook.move_thing(p, e, to)
		var now := entrance(e.room, to)
		for l: Dictionary in now.lands:
			if not stands(OWBook.tables(p), to + l.by) and thing("boulder", to + l.by).is_empty():
				off.append([l, to])
		var shut: Array = now.lands.filter(func(l: Dictionary) -> bool: return walls_around(OWBook.tables(p), to + l.by))
		var said := Array(OWBook.faults(p))
		alone += int(not shut.is_empty())
		if now.lands.size() != e.lands.size() or p._undo.size() != 1 or said.size() != int(not shut.is_empty()) or not said.all(func(f: String) -> bool: return "cannot walk away" in f):
			off.append([e.room, to, now.lands, OWBook.faults(p)])
		p.undo()
	eq(B, "every second of the %d entrances beside which he comes out, at the edges of the map and elsewhere: he stands on ground" % n, [off, n > 30], [[], true])
	eq("G5-03", "... and where there are walls on all sides of it, and only there, that is what is said", [alone > 0, alone < n / 2], [true, true])


## Without the shuffle of items an entrance that is only for it is a mountain, unless Rauru's boulder lies on it.
func the_pass_at_rauru() -> void:
	new_project()
	eq(B, "entrances for the shuffle are marked", OWBook.entrances(p).filter(func(e: Dictionary) -> bool: return e.shuffle).map(func(e: Dictionary) -> String: return e.room), ["_WestA_5C", "_WestA_5B"])
	OWBook.move_thing(p, thing("boulder", Vector2i(87, 96)), Vector2i(87, 98))
	eq(B, "the boulder takes the one below it along", [entrance("_WestA_5B").cell, OWBook.tables(p).rauru_pass, land(Vector2i(87, 96)), OWBook.faults(p), p._undo.size()], [Vector2i(87, 98), Vector2i(87, 98), [0x4D5, 0], PackedStringArray(), 1])
	OWBook.move_thing(p, entrance("_WestA_5B"), Vector2i(87, 96))
	eq(B, "... and the other way round; back again nothing is left", [thing("boulder", Vector2i(87, 96)).info, OWBook.tables(p).rauru_pass, p.is_mine(OWBook.PATH)], ["_Rauru_Boulder", Vector2i(87, 96), false])
	OWBook.move_thing(p, thing("boulder", Vector2i(50, 174)), Vector2i(51, 174))
	eq(B, "another boulder goes alone", [entrance("_DthMt_1A").cell, thing("boulder", Vector2i(51, 174)).kind], [Vector2i(50, 174), "boulder"])
	var e := entrance("_WestA_5C")
	e.gid = OWBook.number(p, OWBook.MARKS, 176)
	OWBook.put_entrance(p, e)
	eq(B, "another boulder on one for the shuffle: there the game has a mountain", OWBook.why_not(p, thing("boulder", Vector2i(51, 174)), Vector2i(101, 105)), "There is an entrance already.")


func water_for_the_boots() -> void:
	new_project()
	var c := Vector2i(48, 48)
	eq(B, "water for the boots", [OWBook.tables(p).boots.has(c), land(c)], [true, [OWMapTables.WATER, 1]])
	OWBook.new_entrance(p, c, "_WestA_7")
	eq(B, "a cave there: the water does not go over it any more", [OWBook.tables(p).boots.has(c), land(c), p._undo.size()], [false, [0x4C0, 0], 1])
	p.undo()
	OWBook.move_thing(p, entrance("_EastA_64"), c)
	eq(B, "... one that is moved there", [OWBook.tables(p).boots.has(c), land(c), p._undo.size()], [false, [0x4C0, 0], 1])
	p.undo()
	OWBook.move_thing(p, entrance("_WestA_29"), c)
	eq(B, "a hidden one: the water stays, and needs the boots", [OWBook.tables(p).boots.has(c), land(c), field(entrance("_WestA_29"), "_Solid"), OWBook.faults(p)], [true, [OWMapTables.WATER, 1], null, PackedStringArray()])
	var e := entrance("_WestA_29")
	e.gid = OWBook.number(p, OWBook.PICTURE, 0xC0)
	OWBook.put_entrance(p, e)
	eq(B, "... until it gets a picture", [OWBook.tables(p).boots.has(c), land(c), p._undo.size()], [false, [0x4C0, 0], 2])
	p.undo()
	p.undo()
	e = OWBook.new_entrance(p, c, "_WestA_7", "", OWBook.number(p, OWBook.MARKS, 176))
	eq(B, "a new hidden one", [OWBook.tables(p).boots.has(c), land(c), field(e, "_Solid")], [true, [OWMapTables.WATER, 1], null])
