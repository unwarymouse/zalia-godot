extends "res://tests/sweep/pass2/editor_values.gd"
## File, "Look for problems": rooms nobody gets to, too few keys, places where Link may get stuck (editor/checker.gd)

const ROOMS := RoomBook.ROOMS
const B2 := preload("res://tests/sweep/pass2/base.gd")

var errs := B2.Errs.new()


func run() -> void:
	OS.add_logger(errs)
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	the_original()
	ways()
	rooms_nobody_gets_to()
	closed()
	too_few_keys()
	climbs()
	pits()
	not_known()
	in_deep_water()
	of_the_original()
	other_arrivals()
	in_steps()
	damaged()
	doors_that_do_nothing()
	doors_without_ground()
	what_opens_a_door()
	shut_by_the_maker()
	out_by_the_way_in()
	quests()
	lifts_and_pits()
	holes_closed_further_up()
	into_a_wall()
	doors_of_the_original()
	await in_the_window()


## An adventure without the window
func project(called: String) -> ModProject:
	var p := ModProject.new()
	p.open(called)
	return p


func said(list: Array) -> Array:
	return list.map(func(e: Array) -> String: return "%s: %s" % [e[0], e[1]])


func rooms_in(list: Array) -> Array:
	return list.map(func(e: Array) -> String: return e[0])


func connect_to(p: ModProject, a: String, b: String) -> void:
	RoomBook.connect_exits(p, a, b)


func the_original() -> void:
	var p := project("plain")
	eq("CHECK", "the original: no room is out of reach", Checker.unreached(p), [])
	eq("CHECK", "... and no map is read for it", p._now.keys().filter(func(k: String) -> bool: return "rm_tile_data" in k), [])


func ways() -> void:
	var rooms := {
		"_A_1": {"exits": [{"name": "_A_110", "goto": "_A_220"}, {"name": "_A_120", "goto": "OW"}]},
		"_A_2": {"exits": [{"name": "_A_220", "goto": null}, {"name": "_A_210", "goto": "_A_400"}]},
		"_A_3": {"exits": [{"name": "_A_300"}, {"name": "_A_301", "open": 0}]},
		"_A_4": "no room", "_A_5": {"exits": "no list"}, "_A_6": {"exits": [7, {"goto": 12}, {"name": "_A_600", "goto": "x"}]}}
	var w := Checker.ways(rooms)
	eq("CHECK", "a door leads where it says, one without a way of its own back", [w._A_1, w._A_2], [["_A_2", "OW"], ["_A_1", "_A_4"]])
	eq("CHECK", "one that leads nowhere brings him to the overworld, if it is not shut", w._A_3, ["OW"])
	eq("CHECK", "tables that are not whole lead nowhere", [w._A_4, w._A_5, w._A_6], [[], [], []])
	rooms = {
		"_A_1": {"exits": [{"name": "_A_140", "num": 64, "type": 0x40000, "goto": "_A_280"}]},
		"_A_2": {"exits": [{"name": "_A_280", "num": 128, "type": 0, "goto": "_A_140"}, {"name": "_A_281", "num": 129, "type": 0}]},
		"_A_3": {"tile": "a", "exits": [{"name": "_A_340", "num": 64, "type": 32, "goto": "_A_480"}]},
		"_A_4": {"tile": "a", "spawns": [], "exits": [{"name": "_A_480", "num": 128, "type": 32, "goto": "_A_340"}]},
		"_A_5": {"tile": "gone", "exits": [{"name": "_A_540", "num": 64, "type": 32, "goto": "_A_480"}]}}
	w = Checker.ways(rooms, {"a": {"spawns": [{"obj": "ElevA"}]}})
	eq("CHECK", "he falls out below, but never leaves by a door from above", [w._A_1, w._A_2], [["_A_2"], []])
	eq("CHECK", "a lift door is a way where a lift is, or where that is not known", [w._A_3, w._A_4, w._A_5], [["_A_4"], [], ["_A_4"]])
	var p := project("plain")
	w = Checker.ways(p.data(ROOMS).rooms)
	eq("CHECK", "the entrance hall of palace 1", [w._PalcA_00.has("OW"), w._PalcA_00.has("_PalcA_E"), w._PalcA_00.has("_PalcA_4")], [true, true, true])


func rooms_nobody_gets_to() -> void:
	var p := project("reach")
	var a := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var b := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	eq("CHECK", "two new rooms without a door from elsewhere", said(Checker.unreached(p)), [a + ": no way leads to this room", b + ": no way leads to this room"])
	connect_to(p, a + "10", b + "20")
	eq("CHECK", "connected with each other only: nobody gets there either", rooms_in(Checker.unreached(p)), [a, b])
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"goto": a + "20"})     # led to the overworld
	eq("CHECK", "connected with a room that he gets to", Checker.unreached(p), [])
	# the way into a palace room is taken away
	p = project("cut")
	var into := []
	for r: String in RoomBook.all(p):
		for e: Dictionary in RoomBook.exits(p, r):
			if str(e.get("goto")).left(-2) == "_PalcA_1" and r != "_PalcA_1":
				into.append([r, e.name])
	for d: Array in into:
		RoomBook.set_exit(p, d[0], d[1], {"goto": "OW"})
	var list := Checker.unreached(p)
	eq("CHECK", "a room of the original that has lost its way", [into.size() > 0, "_PalcA_1: no way leads to this room any more" in said(list), list.size() < 8], [true, true, true])
	for i in into.size():
		p.undo()
	eq("CHECK", "... and has it again", Checker.unreached(p), [])
	# a door that is shut, and that nothing in its room opens
	p = project("shut")
	a = RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	b = RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"goto": a + "20"})
	connect_to(p, a + "10", b + "20")
	eq("CHECK", "one new room behind the other", Checker.unreached(p), [])
	RoomBook.set_exit(p, a, a + "10", {"open": 0})
	eq("CHECK", "the door between them is shut for good", said(Checker.unreached(p)), [b + ": the only way to this room is a door that is shut, and nothing in its room opens it"])
	RoomBook.set_exit(p, a, a + "10", {"num": 0})
	RoomBook.put_rows(p, a, RoomBook.rows(p, a) + [{"obj": "Challenge_SwitchB", "ver": 3, "x": 80, "y": 80, "trigger": "PRIO"}, {"obj": "SwchB", "ver": 1, "x": 80, "y": 80, "trigger": "PRIO"}])
	eq("CHECK", "... or a floor switch opens it", Checker.unreached(p), [])
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"open": 0})
	var only := ": the only way to this room is a door that is shut, and nothing in its room opens it"
	eq("F-1", "an edge that the maker has shut: who comes in by it from the overworld goes on to where it leads", Checker.unreached(p), [])
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"open": 1})
	eq("E2", "... and open again", Checker.unreached(p), [])
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"goto": "_WestA_420"})
	RoomBook.set_exit(p, "_EastA_1D", "_EastA_1D00", {"goto": a + "20"})
	eq("E2", "led there by a door that is shut in the original, where Link only arrives", said(Checker.unreached(p)), [a + only, b + only])
	RoomBook.set_exit(p, "_EastA_1D", "_EastA_1D00", {"open": 1})
	eq("E2", "... the maker has opened that one", Checker.unreached(p), [])
	# a new room above one of the original: he falls out of it, but there is no way up
	p = project("above")
	a = RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var hole := RoomBook.new_exit(p, a, RoomBook.Way.FALL)
	RoomBook.put_exits(p, a, RoomBook.exits(p, a) + [hole])
	var above := RoomBook.new_exit(p, "_WestA_3", RoomBook.Way.FROM_ABOVE)
	RoomBook.put_exits(p, "_WestA_3", RoomBook.exits(p, "_WestA_3") + [above])
	connect_to(p, hole.name, above.name)
	eq("CHECK", "a new room out of which he falls, without a way into it", said(Checker.unreached(p)), [a + ": no way leads to this room"])
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"goto": a + "20"})
	eq("CHECK", "... with a door that leads into it", Checker.unreached(p), [])
	# a room that no door leads to in the original either: how he gets there cannot be known
	p = project("other")
	var n := RoomBook.new_room(p, "MazIs", "_MazIs_50", false, Vector2i(64, 32))
	RoomBook.set_exit(p, "_MazIs_50", RoomBook.exits(p, "_MazIs_50")[0].name, {"goto": n + "20"})
	eq("CHECK", "behind a room that the original brings him to without a door: nothing is said", n in rooms_in(Checker.unreached(p)), false)


## An adventure that begins in a room of its own, without a way to the overworld
func closed() -> void:
	var p := project("closed")
	var a := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var b := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var c := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	connect_to(p, a + "10", b + "20")
	connect_to(p, b + "10", a + "20")
	p.put(ModProject.MOD, ["start"], a + "20")
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"goto": c + "20"})
	RoomBook.set_exit(p, c, c + "10", {"goto": c + "20"})
	eq("CHECK", "from the start only two rooms are to be reached: the third is named, those of the original are not", said(Checker.unreached(p)), [c + ": no way leads to this room"])
	RoomBook.set_exit(p, b, b + "10", {"goto": "OW"})
	eq("CHECK", "... with a door to the overworld he gets to the third as well", Checker.unreached(p), [])
	RoomBook.set_exit(p, b, b + "10", {"goto": a + "20"})
	p.put(ModProject.MOD, ["continue"], {"_Rauru": c + "20"})
	eq("CHECK", "going on after a game over in a town: he is in no town", rooms_in(Checker.unreached(p)), [c])
	p.put(ModProject.MOD, ["start"], "_TownA_120")
	eq("CHECK", "... he begins in one: to that room, but to the first two no more", rooms_in(Checker.unreached(p)), [a, b])
	p.put(ModProject.MOD, ["start"], "_Nowhere_10")
	eq("CHECK", "a start that does not exist: the game takes the original's", rooms_in(Checker.unreached(p)), [a, b])
	for wrong: Variant in [5, ["x"], {"_Rauru": 7}, null]:
		p.put(ModProject.MOD, ["continue"], wrong)
		p.put(ModProject.MOD, ["start"], wrong)
		eq("CHECK", "mod.json with %s in it" % [wrong], rooms_in(Checker.unreached(p)), [a, b])


# ------------------------------------------------------------------ keys
func add_thing(p: ModProject, room: String, obj: String, ver := 1) -> void:
	RoomBook.put_rows(p, room, RoomBook.rows(p, room) + [{"obj": obj, "id": EntityBook.kinds[obj].id, "ver": ver, "x": 200, "y": 150, "trigger": "PRIO"}])


## The first room of the original with this in it
func room_with(p: ModProject, area: String, obj: String) -> String:
	for r: String in RoomBook.all(p):
		if RoomBook.area_of(r) == area and RoomBook.rows(p, r).any(func(e: Dictionary) -> bool: return e.obj == obj):
			return r
	return ""


func take_away(p: ModProject, room: String, obj: String) -> void:
	var list := RoomBook.rows(p, room).duplicate(true)
	for i in list.size():
		if list[i].obj == obj:
			list.remove_at(i)
			break
	RoomBook.put_rows(p, room, list)


func too_few_keys() -> void:
	EntityBook.load_all()
	var p := project("keys")
	var n := Checker._locks(p.data(ROOMS), {})
	eq("KEYS", "locked doors and keys of the original", ["PalcA", "PalcB", "PalcC", "PalcD", "PalcE", "PalcF", "PalcG", ""].map(func(a: String) -> Array: return [n[a].doors, n[a].keys, n[a].skull]),
		[[3, 3, 0], [4, 4, 0], [4, 4, 0], [6, 6, 0], [5, 5, 0], [6, 6, 0], [5, 0, 1], [0, 0, 0]])
	eq("KEYS", "... so nothing is said", Checker.keys(p), [])
	add_thing(p, "_PalcA_1", "LoDoA", 2)
	eq("KEYS", "a door that a switch opens needs no key", Checker.keys(p), [])
	add_thing(p, "_PalcA_3", "LoDoA")
	eq("KEYS", "a locked door too many", Checker.keys(p), [["_PalcA_3", "4 locked doors in Palace 1, only 3 keys"]])
	add_thing(p, "_PalcB_1", "ItmD0")
	eq("KEYS", "... a key in another palace does not help", Checker.keys(p).size(), 1)
	add_thing(p, "_PalcA_00", "ItmD0")
	eq("KEYS", "... with one more in this one nothing is missing", Checker.keys(p), [])
	p.undo()
	var a := RoomBook.new_room(p, "PalcA", "_PalcA_3", false, Vector2i(64, 32))
	add_thing(p, a, "ItmD0")
	eq("KEYS", "... in a room that nobody gets to it does not count", Checker.keys(p), [["_PalcA_3", "4 locked doors in Palace 1, only 3 keys (1 more where nobody gets to)"]])
	p = project("fewer")
	var r := room_with(p, "PalcC", "ItmD0")
	take_away(p, r, "ItmD0")
	eq("KEYS", "a key too few: the room it was in", Checker.keys(p), [[r, "4 locked doors in Palace 3, only 3 keys"]])
	add_thing(p, "_PalcC_1", "ItmK6")
	eq("KEYS", "... unless he may have the skull key", Checker.keys(p), [])
	p = project("great")
	r = room_with(p, "PalcG", "ItmK6")
	take_away(p, r, "ItmK6")
	eq("KEYS", "the Great Palace without its skull key", Checker.keys(p), [[r, "5 locked doors in the Great Palace, no key"]])
	add_thing(p, "_TownA_1", "ItmK6")
	eq("KEYS", "... he may bring it from elsewhere", Checker.keys(p), [])
	p = project("outside")
	add_thing(p, "_WestA_3", "LoDoA")
	eq("KEYS", "a locked door outside the palaces", Checker.keys(p), [["_WestA_3", "1 locked door outside the palaces, no key"]])
	add_thing(p, "_TownA_1", "ItmD0")
	eq("KEYS", "... a key found outside opens it", Checker.keys(p), [])
	Player.current_dungeon = 0
	Player.keys_by_dungeon = {1: 3}
	var shut := Player.use_key()
	Player.add_key()
	eq("KEYS", "... in the game too: with keys of a palace it stays shut", [shut, Player.use_key(), Player.use_key()], [false, true, false])


# ------------------------------------------------------------------ places where he may get stuck
const W := 64
const H := 64
const TOP := 20                                # row of the ground in the rooms made here; below it is a pit
const LEFT := 28                               # its columns
const RIGHT := 37

var climb := 0                                 # so many rows he gets up with JUMP


## A room as wide as the screen, in which he begins and which leads to itself: `at.call(column, row)` = 0 free, 1 wall,
## 2 platform. Other layers with tiles where `more` has them: {name: Rect2i}
func made(p: ModProject, at: Callable, more := {}) -> String:
	var r := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(W, H))
	p.begin("Ground")
	var path := RoomBook.map_path(RoomBook.tile(p, r))
	var kinds := [0, RoomBook.raw(p, path, [RoomBook.MARKER, 1, 0]), RoomBook.raw(p, path, [RoomBook.MARKER, 2, 0])]
	var m := RoomBook.map(p, r).duplicate(true)
	var walls := []
	for y in H:
		for x in W:
			walls.append(kinds[at.call(x, y)])
	m.layers[RoomBook.walls_layer(m)].data = walls
	for n: String in more:
		var l := RoomBook.new_layer(m, n)
		for y in range(more[n].position.y, more[n].end.y):
			for x in range(more[n].position.x, more[n].end.x):
				l.data[y * W + x] = 1
		m.layers.append(l)
	p.put(path, [], m)
	p.put("res://data/scene_view.json", [RoomBook.tile(p, r)], 0)      # the view goes up to where he comes in
	RoomBook.set_exit(p, r, r + "20", {"goto": r + "10", "spawn_y": TOP - 4})
	RoomBook.set_exit(p, r, r + "10", {"goto": r + "20", "spawn_y": TOP - 4})
	p.commit()
	if str(p.at(ModProject.MOD, ["start"], "")) == "":
		p.put(ModProject.MOD, ["start"], r + "20")
	return r


## Ground with a pit so many rows deep
func pit(deep: int) -> Callable:
	return func(x: int, y: int) -> int: return 0 if y < TOP or x >= LEFT and x <= RIGHT and y < TOP + deep else 1


func with_step(deep: int, step: int) -> Callable:
	return func(x: int, y: int) -> int: return 1 if x <= LEFT + 2 and y >= TOP + step else pit(deep).call(x, y)


func climbs() -> void:
	var high := 0.0
	for by in JumpReach.arc(true, 1, 60, true):
		high = minf(high, by.y)
	climb = int(-high / 8)
	note("with JUMP he gets %.1f rows up" % (-high / 8))


func pits() -> void:
	var p := project("pits")
	var a := made(p, pit(climb - 2))
	eq("STUCK", "a pit that he can jump out of", Checker.stuck(p), [])
	p = project("deep")
	a = made(p, pit(climb + 4))
	var c := Vector2i(32, TOP + climb + 4)
	eq("STUCK", "a pit four rows deeper than he can jump, with its place", Checker.stuck(p), [[a, "Link may get stuck around column 32, row %d" % c.y, c]])
	eq("STUCK", "... it is the only thing in the whole list", Checker.all(p), Checker.stuck(p))
	p = project("step")
	made(p, with_step(climb + 4, (climb + 4) / 2))
	eq("STUCK", "... with a step in it", Checker.stuck(p), [])
	p = project("two")
	a = made(p, func(x: int, y: int) -> int: return 0 if y < TOP or x in range(10, 20) and y < TOP + climb + 4 or x in range(40, 50) and y < TOP + climb + 6 else 1)
	eq("STUCK", "two pits are two entries", Checker.stuck(p).map(func(e: Array) -> Vector2i: return e[2]), [Vector2i(14, TOP + climb + 4), Vector2i(44, TOP + climb + 6)])
	p = project("ledges")
	made(p, func(x: int, y: int) -> int: return 1 if x in [LEFT, LEFT + 1] and y >= TOP + climb + 2 else pit(climb + 5).call(x, y))
	eq("STUCK", "a pit with ground of two heights is one entry", Checker.stuck(p).size(), 1)
	p = project("platform")
	made(p, func(x: int, y: int) -> int: return 2 if y == TOP + 5 and x in range(LEFT, RIGHT + 1) else pit(climb + 4).call(x, y))
	eq("STUCK", "a platform across it: he does not fall in", Checker.stuck(p), [])
	p = project("door")
	a = made(p, pit(climb + 4))
	var door := RoomBook.new_exit(p, a, RoomBook.Way.DOOR, Vector2i(33, TOP + climb + 4))
	RoomBook.put_exits(p, a, RoomBook.exits(p, a) + [door])
	RoomBook.set_exit(p, a, door.name, {"goto": a + "20"})
	eq("STUCK", "a door at the bottom", Checker.stuck(p), [])
	RoomBook.set_exit(p, a, door.name, {"open": 0})
	eq("G4-03", "... one that is shut for good is no way out", Checker.stuck(p).size(), 1)
	RoomBook.set_exit(p, a, door.name, {"open": 1, "y": int(door.y) - 3})
	eq("G4-03", "... nor one that does not end on the ground", Checker.stuck(p).size(), 1)
	p = project("out")
	made(p, func(x: int, y: int) -> int: return 0 if x >= LEFT and x <= RIGHT else pit(0).call(x, y))
	eq("STUCK", "a pit without a bottom: he dies, but is not stuck", Checker.stuck(p), [])


func looked_at(p: ModProject) -> Array:
	var c := Checker.new(p)
	while not c.done():
		c.go_on(1000)
	return [c.found, c.left_out]


## What cannot be known is not said
func not_known() -> void:
	var p := project("lift")
	var a := made(p, pit(climb + 4))
	add_thing(p, a, "ElevA")
	eq("STUCK", "a room with a lift is left out", looked_at(p), [[], [a]])
	p = project("moved")
	RoomBook.set_exit(p, "_PalcA_00", "_PalcA_0040", {"goto": "_PalcA_110"})
	eq("STUCK", "... but not named for it when its ground is as it was", looked_at(p), [[], []])
	add_thing(p, "_PalcA_3", "PushA")
	eq("STUCK", "... and a room of the original that has something new that moves", looked_at(p), [[], ["_PalcA_3"]])
	p = project("wall")
	a = made(p, pit(climb + 4))
	for d: String in ["20", "10"]:
		RoomBook.set_exit(p, a, a + d, {"spawn_y": TOP + 10})
	eq("STUCK", "a room where he has no place to stand at any door", looked_at(p), [[], [a]])
	var bottom := Rect2i(LEFT, TOP + climb, RIGHT - LEFT + 1, 4)
	p = project("water")
	made(p, pit(climb + 4), {"BG0704 , LIQUID_01 DIR_01": bottom})
	eq("STUCK", "deep water in the pit: he drowns", Checker.stuck(p), [])
	p = project("shallow")
	made(p, pit(climb + 4), {"BG0704 , LIQUID_02": bottom})
	eq("STUCK", "... shallow water does not help him", Checker.stuck(p).size(), 1)
	p = project("break")
	made(p, pit(climb + 4), {"BG0704 , BREAK__01": Rect2i(RIGHT + 1, TOP + climb, 4, 4)})
	eq("STUCK", "blocks that break beside him", Checker.stuck(p), [])
	p = project("bush")
	made(p, pit(climb + 4), {"BG0704 , BURNABLE_01": Rect2i(2, 2, 2, 2)})
	eq("STUCK", "bushes that burn", Checker.stuck(p), [])


## PC_update_1c.gml: he drowns when the middle of his feet comes into deep water, not when his head touches it.
func in_deep_water() -> void:
	const DEEP := "BG0704 , LIQUID_01 DIR_01"
	var bottom := TOP + climb + 4
	var p := project("over_his_head")
	var a := made(p, pit(climb + 4), {DEEP: Rect2i(LEFT, bottom - climb - 3, 4, 1)})
	eq("E4", "water that only his head reaches, with JUMP: he does not drown, and is stuck", Checker.stuck(p), [[a, "Link may get stuck around column 32, row %d" % bottom, Vector2i(32, bottom)]])
	p = project("narrow_water")
	made(p, pit(climb + 4), {DEEP: Rect2i(32, bottom - 3, 1, 3)})
	eq("E4", "water one tile wide in the pit: he can drown in it", Checker.stuck(p), [])
	p = project("water_in_the_ground")
	made(p, pit(climb + 4), {DEEP: Rect2i(LEFT, bottom, RIGHT - LEFT + 1, 2)})
	eq("E4", "water drawn on the ground that he stands on: he is stuck", Checker.stuck(p).size(), 1)


## The search goes place by place: it has to find what JumpReach.places finds.
func in_steps() -> void:
	var p := project("steps")
	var a := made(p, with_step(climb + 4, (climb + 4) / 2))
	var c := Checker.new(p)
	var n := 0
	while c._todo.is_empty():
		c.go_on(1)
	var from: Array = c._todo.duplicate()
	var room: Dictionary = c._set
	while not c._todo.is_empty():
		c.go_on(1)
		n += 1
	eq("STUCK", "piece by piece the same places as in one go", [n > 20, c._seen == JumpReach.places(room.walls, room.size, from, true, room.doors, room.up)], [true, true])


func damaged() -> void:
	errs.take()
	var p := project("damaged")
	var a := made(p, pit(climb + 4))
	var b := made(p, pit(climb + 4))
	p.put(ROOMS, ["rooms", "_WestA_F1"], "no room")
	p.put(ROOMS, ["rooms", "_WestA_F2"], {"tile": 5, "exits": "none", "spawns": 7})
	p.put(ROOMS, ["rooms", "_WestA_F3"], {"exits": [3, {"goto": 4}, {}]})
	p.put(ROOMS, ["rooms", "_WestA_F4"], {"tile": "WestA_999", "exits": [{"name": "_WestA_F420", "goto": "_WestA_F110"}], "exit_sequence": 3})
	p.put(ROOMS, ["rooms", a, "exits"], [{"name": a + "10"}, {"name": 7, "num": "x"}, null])
	p.put(ROOMS, ["rooms", "_PalcA_3", "spawns"], [{"obj": 5}, {}, "LoDoA", {"obj": "LoDoA", "ver": "1"}])
	p.put(RoomBook.map_path(RoomBook.tile(p, b)), ["width"], 0)
	ModProject.write(p.file_of(Checker.WORLD), JSON.stringify({"cells": {"1,1": {"access_rm": [null, 5, "x"], "access_room": ["_WestA_3"]}, "1,2": [1]}}))
	p.put(Checker.MEETINGS, ["rooms"], ["x"])
	var list := Checker.all(p)
	note("damaged: %s" % [said(list)])
	eq("CHECK", "tables that are not whole: the list is made all the same", [list.size() > 5, list.all(func(e: Array) -> bool: return e[0] is String and e[1] is String)], [true, true])
	ModProject.write(p.file_of(Checker.WORLD), "{\"cells\": null}")
	p.put(Checker.MEETINGS, [], [])
	eq("CHECK", "... and without the overworld", Checker.all(p).size() > 5, true)
	eq("CHECK", "... without a script error", errs.take(), [])


## An adventure in which this room has another ground in the original already, in memory
func other_original(r: String, at: Callable) -> ModProject:
	var p := project("same")
	var like := made(p, at)
	var m: Dictionary = RoomBook.map(p, like).duplicate(true)
	p = project("again")
	var path := RoomBook.map_path(RoomBook.tile(p, r))
	p.data(path)
	p._own[path] = m
	p._now[path] = m.duplicate(true)
	const VIEW := "res://data/scene_view.json"
	p.data(VIEW)
	p._own[VIEW][RoomBook.tile(p, r)] = 0
	p._now[VIEW][RoomBook.tile(p, r)] = 0
	var list := RoomBook.exits(p, r).filter(func(e: Dictionary) -> bool: return e.name.right(2) in ["10", "20"]).duplicate(true)
	for e: Dictionary in list:
		var left: bool = e.name.right(2) == "20"
		e.merge({"y": -32.0, "h": 200.0, "spawn_x": 1.0 if left else W - 4.0, "spawn_y": TOP - 4.0, "x": -2.0 if left else W + 1.0}, true)
	p._own[ROOMS].rooms[r].exits = list
	p._now[ROOMS].rooms[r].exits = list.duplicate(true)
	return p


## Another place where he comes in can bring him into a part of the room that he never got to.
func other_arrivals() -> void:
	var cave := func(x: int, y: int) -> int: return 0 if y < TOP or x >= LEFT and x <= RIGHT and y >= TOP + 6 and y < TOP + climb + 12 else 1
	var r := "_WestA_3"
	var in_it := Vector2i(32, TOP + climb + 12)
	var p := other_original(r, cave)
	eq("STUCK", "an original with a cave that is shut", [RoomBook.is_mine(p, r), looked_at(p)], [false, [[], []]])
	RoomBook.set_exit(p, r, r + "20", {"goto": "_PalcA_110"})
	eq("STUCK", "... only the goal of a door is changed", [RoomBook.is_mine(p, r), looked_at(p)], [true, [[], []]])
	RoomBook.set_exit(p, r, r + "20", {"spawn_x": 32, "spawn_y": in_it.y - 4})
	eq("STUCK", "... he comes in inside the cave", Checker.stuck(p).map(func(e: Array) -> Array: return [e[0], e[2]]), [[r, in_it]])
	p = other_original(r, cave)
	var above := RoomBook.new_exit(p, r, RoomBook.Way.FROM_ABOVE)
	above.merge({"spawn_x": 32, "spawn_y": in_it.y - 4}, true)
	RoomBook.put_exits(p, r, RoomBook.exits(p, r) + [above])
	RoomBook.set_exit(p, "_PalcA_1", RoomBook.exits(p, "_PalcA_1")[0].name, {"goto": above.name})
	eq("STUCK", "... or falls into it from a room above", Checker.stuck(p).map(func(e: Array) -> Array: return [e[0], e[2]]), [[r, in_it]])


## What is so in the original as well is no news.
func of_the_original() -> void:
	var r := "_WestA_3"
	var p := other_original(r, pit(climb + 4))
	var path := RoomBook.map_path(RoomBook.tile(p, r))
	var m: Dictionary = RoomBook.map(p, r).duplicate(true)
	var l := RoomBook.walls_layer(m)
	m.layers[l].data[2 * W + 2] = m.layers[l].data[60 * W + 2]
	p.put(path, [], m)
	eq("STUCK", "a pit of the original in a room that was changed elsewhere", [RoomBook.is_mine(p, r), Checker.stuck(p)], [true, []])
	p.put(path, [], RoomBook.resized(m, W, H + 8))
	RoomBook.put_exits(p, r, RoomBook.exits(p, r).map(func(e: Dictionary) -> Dictionary: return e.merged({"spawn_y": TOP + 4}, true)))
	eq("STUCK", "... and made higher, so that its rows have other numbers", Checker.stuck(p), [])
	m = m.duplicate(true)
	for y in range(TOP, TOP + climb + 5):
		for x in range(45, 55):
			m.layers[l].data[y * W + x] = 0
	p.put(path, [], RoomBook.resized(m, W, H + 8))
	eq("STUCK", "... with a second pit: only that one is named", Checker.stuck(p).map(func(e: Array) -> Vector2i: return e[2]), [Vector2i(49, TOP + climb + 13)])


# ------------------------------------------------------------------ doors that do nothing
## A new room on the ground of _WestA_3 (row 27), with a door of this kind to the overworld -> [room, name of the door]
func with_door(p: ModProject, way: RoomBook.Way, high := 32) -> Array:
	var r := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, high))
	var e := RoomBook.new_exit(p, r, way)
	e.goto = "OW"
	RoomBook.put_exits(p, r, [e])
	if way in [RoomBook.Way.LIFT_DOWN, RoomBook.Way.LIFT_UP]:
		RoomBook.put_rows(p, r, [RoomBook.lift_for(RoomBook.map(p, r), e)])
	return [r, str(e.name)]


## What the list says about the doors of this room
func about(p: ModProject, room: String) -> Array:
	return RoomBook.problems(p).filter(func(w: Array) -> bool: return w[0] == room).map(func(w: Array) -> String: return w[1])


## Fills these cells of the walls, or empties them
func fill(p: ModProject, room: String, cells: Rect2i, solid := true) -> void:
	var path := RoomBook.map_path(RoomBook.tile(p, room))
	var m: Dictionary = RoomBook.map(p, room).duplicate(true)
	var wall := RoomBook.raw(p, path, [RoomBook.MARKER, 1, 0])
	for y in range(cells.position.y, cells.end.y):
		for x in range(cells.position.x, cells.end.x):
			m.layers[RoomBook.walls_layer(m)].data[y * int(m.width) + x] = wall if solid else 0
	p.put(path, [], m)


## A layer of this name with tiles in these cells
func cover(p: ModProject, room: String, layer: String, cells: Rect2i) -> void:
	var path := RoomBook.map_path(RoomBook.tile(p, room))
	var m: Dictionary = RoomBook.map(p, room).duplicate(true)
	var l := RoomBook.new_layer(m, layer)
	for y in range(cells.position.y, cells.end.y):
		for x in range(cells.position.x, cells.end.x):
			l.data[y * int(m.width) + x] = 1
	m.layers.append(l)
	p.put(path, [], m)


## Found by walking to it in the game: by a door at the left edge he leaves only when he is out of the picture, so not
## when it stands in the room (main.gd _check_exits).
func doors_that_do_nothing() -> void:
	var p := project("left")
	var a := with_door(p, RoomBook.Way.LEFT)
	eq("G4-01", "a new door at the left edge", about(p, a[0]), [])
	RoomBook.set_exit(p, a[0], a[1], {"x": 4})
	eq("G4-01", "... in the room Link never leaves by it", about(p, a[0]), ["Link never leaves by the door %s: at the left edge it has to stand at the edge of the room" % a[1]])
	RoomBook.set_exit(p, a[0], a[1], {"open": 0})
	eq("G4-01", "... if it is shut, he only arrives there anyway", about(p, a[0]), [])
	p = project("right")
	a = with_door(p, RoomBook.Way.RIGHT)
	eq("G4-01", "a new door at the right edge", about(p, a[0]), [])
	RoomBook.set_exit(p, a[0], a[1], {"x": 28})
	eq("G4-01", "... written into the room: the game puts it 28 columns to the right of it (main.gd _exit_clm)", about(p, a[0]), ["the door %s lies outside the room" % a[1]])
	p = project("size")
	a = with_door(p, RoomBook.Way.DOOR)
	for of: String in ["w", "h"]:
		RoomBook.set_exit(p, a[0], a[1], {of: 0})
		eq("G6-02", "a door whose %s is 0" % of, about(p, a[0]), ["the door %s has no size: width and height have to be 1 or more" % a[1]])
		p.undo()


## main.gd _check_exits: Up takes him in only while his feet are in the row where the door ends
func doors_without_ground() -> void:
	var p := project("ground")
	var a := with_door(p, RoomBook.Way.DOOR)
	var e: Dictionary = RoomBook.find_exit(p, a[1])[1]
	var line := "Link cannot get in at the door %s: it does not end on the ground" % a[1]
	eq("G4-02", "a new door in the middle", about(p, a[0]), [])
	for by: int in [-3, 1, 2]:
		RoomBook.set_exit(p, a[0], a[1], {"y": int(e.y) + by})
		eq("G4-02", "... moved by %d rows" % by, about(p, a[0]), [line])
	RoomBook.set_exit(p, a[0], a[1], {"open": 0})
	eq("G4-02", "... if it is shut, nobody goes in anyway", about(p, a[0]), [])
	RoomBook.set_exit(p, a[0], a[1], {"open": 1})
	RoomBook.put_rows(p, a[0], [{"obj": "PlatformA", "ver": 1, "x": 80, "y": 80, "trigger": "PRIO"}])
	eq("G4-02", "... with something in the room that carries him, it is not known", about(p, a[0]), [])
	p = project("hidden")
	a = with_door(p, RoomBook.Way.DOOR)
	line = line.replace(e.name, a[1])
	var before := Rect2i(int(e.x) - 4, int(e.y), int(e.w) + 8, int(e.h))
	fill(p, a[0], before)
	eq("E1", "a wall before the whole door", about(p, a[0]), [line])
	cover(p, a[0], "BG0304, BREAK__01", before)
	eq("E1", "... of blocks that break: he makes his way to it", about(p, a[0]), [])
	p = project("touched")
	RoomBook.set_exit(p, "_MazIs_BA", "_MazIs_BA00", {"goto": "OW"})
	eq("G4-02", "a door of the original that is so there as well", about(p, "_MazIs_BA"), [])


## main.gd (Challenge_SwitchB), npc.gd _open_tower_door and _toggle_exit
func what_opens_a_door() -> void:
	var p := project("opens")
	var r := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var list := []
	for n in 2:
		var e := RoomBook.new_exit(p, r, RoomBook.Way.DOOR, Vector2i(20 + 20 * n, -1))
		RoomBook.put_exits(p, r, RoomBook.exits(p, r) + [e.merged({"open": 0, "goto": "OW"}, true)])
		list.append(e)
	var shut := func(rows: Array) -> Array:
		RoomBook.put_rows(p, r, rows)
		return RoomBook.exits(p, r).filter(func(e: Dictionary) -> bool: return RoomBook.stays_shut(p, r, e)).map(func(e: Dictionary) -> String: return e.name.right(2))
	var thing := func(obj: String, ver: int, x := 80, y := 80, more := {}) -> Dictionary: return {"obj": obj, "ver": ver, "x": x, "y": y, "trigger": "PRIO"}.merged(more)
	var pressed: Dictionary = thing.call("SwchB", 1)
	eq("G4-06", "two shut doors, and nothing that opens one", shut.call([]), ["00", "01"])
	eq("G4-06", "floor switches open the door 00 only", shut.call([pressed, thing.call("Challenge_SwitchB", 3)]), ["01"])
	eq("G4-06", "... not without a floor switch, nor for another kind", [shut.call([thing.call("Challenge_SwitchB", 3)]), shut.call([pressed, thing.call("Challenge_SwitchB", 1)])], [["00", "01"], ["00", "01"]])
	eq("G4-06", "the Bot in the tower: the door 00 only", [shut.call([thing.call("NPC_9", 8)]), shut.call([thing.call("NPC_9", 1)])], [["01"], ["00", "01"]])
	var second := int(list[1].x) * 8
	var y := (int(list[1].y) + 4) * 8 - 32
	var quest := {"quest_id": "_Rauru_Spell"}
	eq("G4-06", "a woman with a quest: the door that she stands at", shut.call([thing.call("NPC_5", 1, second, y, quest)]), ["00"])
	eq("G4-06", "... none if she stands elsewhere, or has no quest", [shut.call([thing.call("NPC_5", 1, 80, y, quest)]), shut.call([thing.call("NPC_5", 1, second, y)])], [["00", "01"], ["00", "01"]])


## Doors of the original. As they are nothing is said of them; what the maker changes is judged by who opens a door in the game.
func shut_by_the_maker() -> void:
	var p := project("maker")
	var shut := func(door: String) -> bool: return RoomBook.stays_shut(p, door.left(-2), RoomBook.find_exit(p, door)[1])
	var closed := {}
	for r: String in RoomBook.all(p):
		for e: Dictionary in RoomBook.exits(p, r):
			if RoomBook.number(e, "open", 1) == 0:
				closed[e.name] = shut.call(e.name)
	eq("E2", "of the %d doors that the original has shut nothing is said" % closed.size(), [closed.size() > 100, closed.values().has(true)], [true, false])
	# who opens a door in the game (Main.opened_exits): if another script does so one day, RoomBook has to know of it
	var openers := Array(DirAccess.get_files_at("res://scripts")).filter(func(f: String) -> bool:
		return f.ends_with(".gd") and "opened_exits[" in FileAccess.get_file_as_string("res://scripts/" + f))
	eq("E2", "the scripts that open one", openers, ["challenge_switch.gd", "cutscene_moai2.gd", "main.gd", "moai_reward.gd", "npc.gd"])
	var game: GDScript = load("res://scripts/main.gd")
	var story: Array = game.LATCH_EXITS.keys() + [game.MKH_EXIT, CutsceneMoai2.EXIT, MoaiReward.EXIT_MID]
	eq("E2", "every door that they open by its name is shut in the original", story.filter(func(n: String) -> bool: return not closed.has(n)), [])
	eq("E2", "... and the editor knows them all, and the two of the scenes", RoomBook.STORY, story + ["_WestA_0001", "_PalcG_3600"])
	# npc.gd _toggle_exit and _open_tower_door work the name out: here is what they opened in the game, one after the other
	const WOMEN := ["_TownA_102", "_TownA_1200", "_TownA_401", "_TownA_701", "_TownA_901", "_TownA_D00", "_TownA_F00", "_TownB_200"]
	const BOT := ["_TownB_4100"]
	var opened := func(who: String) -> Array:
		var out := []
		for r: String in RoomBook.all(p):
			var list := RoomBook.rows(p, r)
			for s: Dictionary in list.filter(func(x: Dictionary) -> bool: return x.get("obj") == who):
				out.append_array(RoomBook.exits(p, r).filter(func(e: Dictionary) -> bool: return RoomBook._opens(p, r, e, s, list)).map(func(e: Dictionary) -> String: return e.name))
		out.sort()
		return out
	eq("E2", "the doors that a woman with a quest opens in the original (npc.gd _toggle_exit)", opened.call("NPC_5"), WOMEN)
	eq("E2", "the one that the Bot in the tower opens (npc.gd _open_tower_door)", opened.call("NPC_9"), BOT)
	eq("E2", "all of them are shut in the original: none can be one that the maker has shut", (WOMEN + BOT).filter(func(n: String) -> bool: return not closed.has(n)), [])
	# led somewhere else: that he gets there depends on who opens it
	for n: String in story + WOMEN + BOT + ["_WestA_0001", "_PalcG_3600", "_MazIs_B500", "_EastA_1D00", "_WestA_1400", "_TownA_1003"]:
		RoomBook.set_exit(p, n.left(-2), n, {"goto": "_PalcA_110"})
	eq("E2", "led elsewhere: those that the story opens by name are ways out", story.filter(shut), [])
	eq("E2", "... those by which a scene takes him (cutscene_gameend_1a.gd, cutscene_shadowboss2.gd)", ["_WestA_0001", "_PalcG_3600"].filter(shut), [])
	eq("E2", "... those of the women with a quest", WOMEN.filter(shut), [])
	eq("E2", "... that of the Bot in the tower, and one of the floor switches", (BOT + ["_MazIs_B500"]).filter(shut), [])
	eq("E2", "... those that nothing opens are not", ["_EastA_1D00", "_WestA_1400", "_TownA_1003"].filter(shut).size(), 3)
	RoomBook.set_exit(p, "_EastA_1E", "_EastA_1E00", {"x": 20})
	eq("E2", "only moved: as in the original nothing is said", shut.call("_EastA_1E00"), false)
	RoomBook.set_exit(p, "_PalcA_3", "_PalcA_310", {"open": 0})
	eq("E2", "shut by the maker", shut.call("_PalcA_310"), true)
	# two that are open in the original, and one of these people whom the maker puts there (tried in the game as well)
	var q := project("maker_and_people")
	var both := ["_TownA_100", "_TownA_101"]
	var still := func() -> Array:
		return both.filter(func(n: String) -> bool: return RoomBook.stays_shut(q, "_TownA_1", RoomBook.find_exit(q, n)[1]))
	for n: String in both:
		RoomBook.set_exit(q, "_TownA_1", n, {"open": 0})
	var there := RoomBook.rows(q, "_TownA_1").duplicate(true)
	var with := func(who: Dictionary) -> Array:
		RoomBook.put_rows(q, "_TownA_1", there + [who.merged({"x": 24 * 8, "y": 23 * 8, "trigger": "PRIO"})])
		return still.call()
	eq("E2", "two doors that the maker has shut", still.call(), both)
	eq("E2", "... a woman with a quest at the first: she opens it", with.call({"obj": "NPC_5", "ver": 1, "quest_id": "_Rauru_Spell"}), ["_TownA_101"])
	eq("E2", "... a woman without a quest: she does not", with.call({"obj": "NPC_5", "ver": 1}), both)
	eq("E2", "... the Bot of the tower: he opens the door 00", with.call({"obj": "NPC_9", "ver": 8}), ["_TownA_101"])


## Elevator.ride: the cage stops at a ceiling, and Link's feet at the ground
func lifts_and_pits() -> void:
	const HOLE := Rect2i(28, 27, 8, 5)
	for k: Array in [[RoomBook.Way.LIFT_DOWN, "the lift of the door %s stops at the ground: it needs a hole over its whole way down"],
			[RoomBook.Way.FALL, "Link cannot fall out by the door %s: the ground there has no hole"]]:
		var p := project("down%d" % k[0])
		var a := with_door(p, k[0])
		eq("G4-04", "\"%s\" over closed ground" % RoomBook.WAYS[k[0]], about(p, a[0]), [k[1] % a[1]])
		fill(p, a[0], HOLE, false)
		eq("G4-04", "... with a hole in it", about(p, a[0]), [])
		fill(p, a[0], Rect2i(28, 30, 8, 2))
		eq("G4-04", "... that is not open to the lower edge", about(p, a[0]), [k[1] % a[1]])
	var p := project("up")
	var a := with_door(p, RoomBook.Way.LIFT_UP)
	eq("G4-04", "\"Lift up\" under the open sky", about(p, a[0]), [])
	fill(p, a[0], Rect2i(28, 0, 8, 2))
	eq("G4-04", "... under a ceiling", about(p, a[0]), ["the lift of the door %s stops at the ceiling: it needs a hole over its whole way up" % a[1]])
	# tried in the game: he leaves when he touches the door (down to row 0) and is above the picture
	for k: Array in [[0, 0, true], [1, 0, false], [2, 0, true], [3, 0, false], [1, 1, true], [0, 1, true]]:
		var b := with_door(p, RoomBook.Way.LIFT_UP, 64)
		p.put(RoomBook.VIEW, [RoomBook.tile(p, b[0])], k[0])
		fill(p, b[0], Rect2i(28, k[1], 8, 1))
		eq("E7", "... 64 rows high, the view %d, a wall in row %d" % [k[0], k[1]], about(p, b[0]).size() == 1, k[2])
	RoomBook.put_rows(p, a[0], [RoomBook.rows(p, a[0])[0].merged({"exit_data": "81"}, true)])
	eq("G4-09", "a lift that leads to another door is not the one of this door", about(p, a[0]), ["the door %s belongs to a lift, but no lift of the room leads to it" % a[1]])
	RoomBook.put_rows(p, a[0], [])
	eq("G4-09", "... and without a lift", about(p, a[0]), ["the door %s belongs to a lift, but there is no lift in the room" % a[1]])


## Whoever gets out of the room leaves by the door he came in by, open or not (rm_restart.gml; main.gd _out_of_bounds_fail_safe).
## All of this was tried in the game.
func out_by_the_way_in() -> void:
	var only := ": the only way to this room is a door that is shut, and nothing in its room opens it"
	var p := project("edges")
	var a := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var b := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	RoomBook.set_exit(p, "_WestA_5", "_WestA_520", {"goto": a + "20"})
	RoomBook.set_exit(p, a, a + "20", {"goto": b + "20"})
	eq("F-1", "one comes in by the left edge of _WestA_5, and that leads on to a new room and to another behind it", Checker.unreached(p), [])
	RoomBook.set_exit(p, "_WestA_5", "_WestA_520", {"open": 0})
	eq("F-1", "... shut: he walks out by it again, so he gets there", Checker.unreached(p), [])
	eq("F-1", "... and the keys there count", Checker.locks(p).cut, {})
	RoomBook.set_exit(p, a, a + "20", {"open": 0})
	eq("F-1", "... the edge by which he comes into the new room is shut too: he goes on in the same way", Checker.unreached(p), [])
	# only _PalcA_420 leads in by this edge
	p = project("edge_of_a_palace")
	a = RoomBook.new_room(p, "PalcA", "_PalcA_3", false, Vector2i(64, 32))
	RoomBook.set_exit(p, "_PalcA_3", "_PalcA_310", {"goto": a + "20", "open": 0})
	eq("F-1", "a shut edge by which he comes in from another room", new_ones(p), [])
	RoomBook.set_exit(p, "_PalcA_4", "_PalcA_420", {"goto": "_PalcA_320"})
	eq("F-1", "... he comes into that room by its other edge only: it stays shut", new_ones(p), [a + only])
	# only the new room itself leads in by it
	p = project("both_edges")
	a = RoomBook.new_room(p, "PalcA", "_PalcA_3", false, Vector2i(64, 32))
	connect_to(p, "_PalcA_310", a + "20")
	RoomBook.set_exit(p, "_PalcA_4", "_PalcA_420", {"goto": "_PalcA_320"})
	eq("F-1", "a new room beside _PalcA_3", new_ones(p), [])
	RoomBook.set_exit(p, "_PalcA_3", "_PalcA_310", {"open": 0})
	eq("F-1", "... the edge is shut: only who was there already would get there", new_ones(p), [a + only])
	RoomBook.set_exit(p, a, a + "20", {"open": 0})
	eq("F-1", "... shut on both sides", new_ones(p), [a + only])
	# lifts: he falls out below, but not above
	for k: Array in [["down", "_PalcA_1", "_PalcA_140", false], ["up", "_PalcA_1", "_PalcA_180", true]]:
		p = project("lift_" + k[0])
		a = RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
		RoomBook.set_exit(p, k[1], k[2], {"goto": a + "20", "open": 0})
		eq("F-1", "a shut lift that goes %s, by which he comes in" % k[0], a + only in said(Checker.unreached(p)), k[3])
	# where it leads counts again
	p = project("nowhere")
	a = RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var nowhere := func(door: String) -> bool: return "the door %s leads nowhere" % door in about(p, door.left(-2))
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"open": 0, "goto": null})
	eq("F-1", "a shut edge by which he comes in from the overworld leads nowhere", nowhere.call("_WestA_310"), true)
	RoomBook.set_exit(p, a, a + "10", {"open": 0})
	eq("F-1", "... one by which nobody comes in: nothing is said", nowhere.call(a + "10"), false)
	# he is not stuck between a wall and the shut edge
	p = project("wall")
	a = RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	connect_to(p, "_WestA_410", a + "20")
	fill(p, a, Rect2i(30, 0, 2, 32))
	RoomBook.set_exit(p, a, a + "20", {"open": 0})
	eq("F-1", "a wall in the room, and the edge by which he comes in is shut: he is not stuck", looked_at(p), [[], []])


## What Checker.unreached says of the new rooms
func new_ones(p: ModProject) -> Array:
	return said(Checker.unreached(p).filter(func(e: Array) -> bool: return RoomBook.is_new(p, e[0])))


## The woman opens her door only when her quest is done, and the game knows those by name (npc.gd _quest_complete).
func quests() -> void:
	# what the game has: the names in the text, and what it says of each when Link has everything
	var text := FileAccess.get_file_as_string("res://scripts/npc.gd").get_slice("func _quest_complete()", 1).get_slice("\nfunc ", 0)
	var names := []
	for l: String in text.split("\n"):
		if l.begins_with("\t\t\"") and l.strip_edges().ends_with(":"):
			names.append_array(Array(l.strip_edges().trim_suffix(":").split(", ")).map(func(n: String) -> String: return n.trim_prefix("\"").trim_suffix("\"")))
	var known := RoomBook.QUESTS.duplicate()
	names.sort()
	known.sort()
	eq("R-6", "the quests that the game knows", known, names)
	var had := Player.items
	var quest_had = SaveGame.quests.get("_Nabooru_Quest_Complete")
	Player.items = -1
	SaveGame.set_quest("_Nabooru_Quest_Complete")
	var her := NPC.new()
	var done := func(q: String) -> bool:
		her.quest_id = q
		return her._quest_complete()
	eq("R-6", "... each of them can be done, a mistyped one never", [known.all(done), done.call("_Raru_Spell"), done.call("")], [true, false, false])
	her.free()
	Player.items = had
	SaveGame.quests.erase("_Nabooru_Quest_Complete")
	if quest_had != null:
		SaveGame.quests["_Nabooru_Quest_Complete"] = quest_had
	# in the list
	var p := project("quests")
	for r: String in ["_TownA_1", "_TownA_4", "_TownA_7", "_TownA_9", "_TownA_D", "_TownA_F", "_TownA_12", "_TownB_2"]:
		RoomBook.put_rows(p, r, RoomBook.rows(p, r) + [{"obj": "NPC_0", "ver": 1, "x": 80, "y": 80, "trigger": "PRIO"}])
	eq("R-6", "the women of the original, in rooms that the maker has changed", RoomBook.problems(p).filter(func(e: Array) -> bool: return "quest" in e[1]), [])
	RoomBook.set_exit(p, "_TownA_1", "_TownA_100", {"open": 0})
	var there := RoomBook.rows(p, "_TownA_1").duplicate(true)
	var with := func(quest: Dictionary) -> Array:
		RoomBook.put_rows(p, "_TownA_1", there + [{"obj": "NPC_5", "ver": 1, "x": 24 * 8, "y": 23 * 8, "trigger": "PRIO"}.merged(quest)])
		return [about(p, "_TownA_1"), RoomBook.stays_shut(p, "_TownA_1", RoomBook.find_exit(p, "_TownA_100")[1])]
	eq("R-6", "a new one with a quest of the game", with.call({"quest_id": "_Rauru_Spell"}), [[], false])
	eq("R-6", "... with a mistyped one: it is named, and her door stays shut", with.call({"quest_id": "_Raru_Spell"}), [["Woman with a quest: the game has no quest called _Raru_Spell, so she never opens her door"], true])
	eq("R-6", "... with none", with.call({}), [["Woman with a quest: she has no quest, so she never opens her door"], true])


## The hole has to be open all the way up to where Link can be, not only in the lowest row.
func holes_closed_further_up() -> void:
	const HOLE := Rect2i(28, 27, 8, 5)
	var p := project("shaft")
	var r := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var pit := RoomBook.new_exit(p, r, RoomBook.Way.FALL)
	RoomBook.put_exits(p, r, (RoomBook.exits(p, r) + [pit]).map(func(e: Dictionary) -> Dictionary: return e.merged({"goto": "OW"}, true)))
	var line := "Link cannot fall out by the door %s: the hole there is closed further up" % pit.name
	# each on a room with the whole hole in it: [what, [[cells, kind], ...], what is said]
	for k: Array in [["a hole through all of the ground", [], []],
			["one row of it is closed again", [[Rect2i(28, 28, 8, 1), 1]], [line]],
			["... the uppermost", [[Rect2i(28, 27, 8, 1), 1]], [line]],
			["... but for one column: as the chicken of FAIRY he falls through (tried in the game)", [[Rect2i(28, 28, 7, 1), 1]], []],
			["a platform over all of it: he stands on it", [[Rect2i(28, 27, 8, 1), 2]], [line]],
			["closed, with a way round it one row high: as the chicken he ducks through (tried in the game)", [[Rect2i(28, 27, 8, 1), 1], [Rect2i(36, 28, 8, 1), 0], [Rect2i(42, 27, 2, 1), 0]], []],
			["... that ends one column before it", [[Rect2i(28, 27, 8, 1), 1], [Rect2i(37, 28, 7, 1), 0], [Rect2i(42, 27, 2, 1), 0]], [line]],
			["the lowest rows open from side to side: he does not come in there from beside the room", [[Rect2i(28, 27, 8, 3), 1], [Rect2i(0, 30, 64, 2), 0]], [line]],
			["a wall on both sides, up to the top of the room: above it nothing is closed (GameObj.collide_solid_grid)", [[Rect2i(24, 0, 4, 27), 1], [Rect2i(36, 0, 4, 27), 1]], []]]:
		p.begin(k[0])
		fill(p, r, HOLE, false)
		for c: Array in k[1]:
			fill(p, r, c[0], c[1] == 1)
			if c[1] == 2:
				platform(p, r, c[0])
		p.commit()
		eq("E1", k[0], about(p, r), k[2])
		p.undo()
	fill(p, r, HOLE, false)
	fill(p, r, Rect2i(28, 28, 8, 1))
	cover(p, r, "BG0304, BREAK__01", Rect2i(28, 28, 8, 1))
	eq("E1", "one row is closed by blocks that break", about(p, r), [])
	p.undo()
	RoomBook.set_exit(p, r, pit.name, {"open": 0})
	eq("E1", "closed, and the door is shut: he only arrives there anyway", about(p, r), [])
	p.undo()
	eq("E1", "closed", about(p, r), [line])
	RoomBook.put_exits(p, r, [RoomBook.find_exit(p, pit.name)[1]])
	eq("E1", "... in a room without another door: how he comes in is not known", about(p, r), [])
	p.undo()
	# a cave in a block of rock, and a door inside it
	fill(p, r, Rect2i(20, 10, 24, 17))
	fill(p, r, Rect2i(28, 20, 8, 12), false)
	eq("E1", "a hole at the bottom of a cave that is closed", about(p, r), [line])
	var door := RoomBook.new_exit(p, r, RoomBook.Way.DOOR, Vector2i(31, 27))
	door.merge({"open": 0, "goto": "OW"}, true)
	RoomBook.put_exits(p, r, RoomBook.exits(p, r) + [door])
	eq("E1", "... and a door by which he arrives in the cave", about(p, r), [])


## Ground that can be jumped through from below
func platform(p: ModProject, room: String, cells: Rect2i) -> void:
	var path := RoomBook.map_path(RoomBook.tile(p, room))
	var m: Dictionary = RoomBook.map(p, room).duplicate(true)
	var kind := RoomBook.raw(p, path, [RoomBook.MARKER, 2, 0])
	for y in range(cells.position.y, cells.end.y):
		for x in range(cells.position.x, cells.end.x):
			m.layers[RoomBook.walls_layer(m)].data[y * int(m.width) + x] = kind
	p.put(path, [], m)


## Tried in the game with 300 arrivals over random walls: he stays where he is only if his head is in a wall that is closed on
## both sides of him, and there is air below. Out of thick rock he gets by jumping: the ground lifts him each time that he lands.
func into_a_wall() -> void:
	var p := project("wall_in")
	var r := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var e: Dictionary = RoomBook.find_exit(p, r + "20")[1]
	RoomBook.set_exit(p, r, r + "10", {"goto": "OW"})
	RoomBook.set_exit(p, r, r + "20", {"goto": "OW"})
	fill(p, r, Rect2i(0, int(e.spawn_y), 12, 2))
	eq("G4-05", "a wall where Link would come in, but nothing leads there", about(p, r), [])
	RoomBook.set_exit(p, "_WestA_3", "_WestA_310", {"goto": r + "20"})
	eq("G4-05", "... and now a door does", about(p, r), ["Link arrives in a wall at the door %s20" % r])
	fill(p, r, Rect2i(int(e.spawn_x) + 2, int(e.spawn_y), 10, 2), false)
	eq("G4-05", "... that ends beside him: he walks out of it", about(p, r), [])
	fill(p, r, Rect2i(0, 0, 12, 32))
	eq("G4-05", "... thick rock: he gets out by jumping", about(p, r), [])


## 1806 doors. What the list would name if they were new, and not as in the original: only these, and by none of them
## can Link leave or arrive as it is written (tried in the game).
func doors_of_the_original() -> void:
	var p := project("all")
	var named := {}
	var used := Checker._led_to(p)
	for r: String in RoomBook.all(p):
		for e: Dictionary in RoomBook.exits(p, r):
			for fault: String in RoomBook.door_faults(e, RoomBook.map(p, r), RoomBook.rows(p, r), RoomBook.view_of(p, r), RoomBook.exits(p, r)):
				named.get_or_add(fault, []).append(e.name)
	eq("G4-01", "doors of the original that the list would name", named, {
		"the door %s lies outside the room": ["_MazIs_A610"],
		"Link arrives outside the room at the door %s": ["_MazIs_7440", "_MazIs_B140", "_MazIs_B640"],
		RoomBook.LEFT_INSIDE: ["_MazIs_A620"], RoomBook.NO_GROUND: ["_MazIs_BA00", "_MazIs_C000"], RoomBook.NO_HOLE: ["_PalcH_1C40"]})
	eq("G4-05", "... the first four and the pit are doors at which nobody arrives", ["_MazIs_A610", "_MazIs_7440", "_MazIs_B140", "_MazIs_B640", "_PalcH_1C40"].filter(func(n: String) -> bool: return used.has(n)), [])


# ------------------------------------------------------------------ the list in the tab Adventure
var panel: ModPanel


func lines() -> Array:
	return panel._lists.map(func(l: ItemList) -> Array: return range(l.item_count).map(func(i: int) -> String: return l.get_item_text(i)) if l.visible else [])


func look() -> void:
	await choose("File", "Look for problems")


## Until the search is over
func looked() -> void:
	for i in 20000:
		if panel._check == null:
			return
		await process_frame
	note("the search does not come to its end")


func click_line(g: int, i: int) -> void:
	var l := panel._lists[g]
	(l.get_parent().get_parent() as ScrollContainer).ensure_control_visible(l)
	await frames()
	var r := l.get_item_rect(i)
	await click(l.global_position + r.position + Vector2(20, r.size.y / 2))


func in_the_window() -> void:
	await fresh()
	panel = ed._panels[4]
	var p := ed.p
	await look()
	await looked()
	eq("LIST", "as the original: nothing is wrong", [lines(), panel._news.visible], [[["Nothing is wrong."], [], [], [], []], false])
	var a := made(p, pit(climb + 4))
	var b := made(p, func(x: int, y: int) -> int: return 0 if y < TOP or x in range(10, 20) and y < TOP + climb + 4 or x in range(40, 50) and y < TOP + climb + 6 else 1)
	var c := made(p, pit(climb + 4))
	add_thing(p, "_PalcA_3", "LoDoA")
	await frames()
	eq("LIST", "after a change the list says that it is out of date", panel._news.text, "The adventure has changed, so this list is out of date.")
	await look()
	eq("LIST", "while it looks, it says how far it is", [panel._news.text.begins_with("Checking room "), panel._news.text.ends_with(" of 4. Esc stops it."), panel.is_processing()], [true, true, true])
	eq("LIST", "... and the quick parts are there already", lines().slice(0, 3), [[], [b + ": no way leads to this room", c + ": no way leads to this room"], ["_PalcA_3: 4 locked doors in Palace 1, only 3 keys"]])
	eq("LIST", "... under their headings", range(4).map(func(g: int) -> bool: return panel._heads[g].visible), [false, true, true, false])
	await looked()
	var r := TOP + climb + 4
	eq("LIST", "then the places as well", lines()[4], ["%s: around column 32, row %d" % [a, r], "%s: around column 14, row %d" % [b, r], "%s: around column 44, row %d" % [b, r + 2], "%s: around column 32, row %d" % [c, r]])
	eq("LIST", "... and how many problems there are", panel._news.text, "7 problems.")
	await click_line(4, 2)
	var box := ModPanel._box_of(Vector2i(44, r + 2))
	eq("LIST", "a click on a place opens its room and shows it in the middle", [ed.view.room, ed.view.to_room(ed.view.size / 2).distance_to(box.get_center()) < 8, panel._spot], [b, true, [b, Vector2i(44, r + 2)]])
	await click_line(2, 0)
	eq("LIST", "a click on another line opens that room, and the place is no longer shown", [ed.view.room, panel._spot, panel._lists[4].get_selected_items().size()], ["_PalcA_3", [], 0])
	eq("LIST", "... the list is still good", panel._news.text, "7 problems.")
	await look()
	await press(KEY_ESCAPE)
	eq("LIST", "Esc stops it", [panel._check, panel._news.text.begins_with("Stopped at room "), lines()[1].size()], [null, true, 2])
	await look()
	await click_line(1, 0)
	eq("LIST", "opening a room does not stop it", [ed.view.room, panel._check != null], [b, true])
	await tab(0)
	eq("LIST", "another tab does", panel._check, null)
	await look()
	await choose("Values", "Items")
	eq("LIST", "... and so does a page in place of the rooms", panel._check, null)
	await press(KEY_ESCAPE)
	await look()
	RoomBook.delete_room(p, c)
	await frames()
	eq("LIST", "... and a change of the adventure", [panel._check, panel._news.text], [null, "The adventure has changed, so this list is out of date."])
	await click_line(1, 1)
	eq("LIST", "a line about a room that is gone", [ed.view.room, "no room" in ed._status.text], [b, true])
	while p.can_undo():
		p.undo()
	a = made(p, pit(climb + 4))
	add_thing(p, a, "PushA")
	await look()
	await looked()
	eq("LIST", "a room with a block to push: it says that this was not looked at", [lines()[0], panel._news.text], [["Nothing is wrong."],
		"Whether Link may get stuck is not known in 1 changed room (lifts, things that move, bushes that burn, or no place to stand at its doors): %s." % a])
	for i in 9:
		add_thing(p, made(p, pit(0)), "PushA")
	await look()
	await looked()
	eq("LIST", "... in many: the first eight are named", [panel._news.text.count("_WestA_"), panel._news.text.ends_with(" and 2 more.")], [8, true])
	await done()
