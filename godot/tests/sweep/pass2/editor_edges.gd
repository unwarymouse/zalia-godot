extends "res://tests/sweep/pass2/editor_rooms.gd"
## The editor (editor/) where it is used otherwise than intended: two buttons at once, keys while something is
## dragged, copies that do not fit, rooms made lower, things that keep their place in a text, rooms and doors
## written by hand. At the end the game plays what came out.
## V numbers: DELTA_VERIFIED_BUGS.md.

const B2 := preload("res://tests/sweep/pass2/base.gd")
const HAND := """{"rooms": {
	"_WestA_F0": {"tile": "WestA_100"},
	"_WestA_F1": {"tile": "WestA_999", "exits": []},
	"_WestA_F2": {"tile": "WestA_100", "exits": [{"num": 32, "type": 0, "x": -2, "y": -32, "w": 2, "h": 96, "spawn_x": 2, "spawn_y": 22, "goto": "OW"},
		{"name": "_WestA_F210", "num": 16, "goto": "OW"}], "spawns": []},
	"_WestA_E3": {"exits": []}}}"""

var errs := B2.Errs.new()


func run() -> void:
	OS.add_logger(errs)
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	mod_dir = place + "/mods/testmod"
	EntityBook.load_all()
	platforms()
	smashers()
	lifts()
	by_hand()
	await open_editor()
	await two_buttons()
	await keys_in_a_drag()
	await cutting()
	await into_the_walls()
	await same_names()
	await lower_rooms()
	higher_and_lower_again()
	await along_with_the_ground()
	await narrower_rooms()
	await no_map()
	await hand_written_room()
	layer_without_a_name()
	await always_there()
	await played()
	ed.queue_free()
	await process_frame
	put_away(place)
	ModFiles.set_roots([])


## The first entity of this kind in the list of a map
func row_of(tile: String, obj: String) -> Dictionary:
	for s: Dictionary in built_in(RoomBook.ROOMS).tiles[tile].spawns:
		if s.obj == obj:
			return s
	return {}


## A lift inside one room: it has no exits
func bare_lift() -> Dictionary:
	return built_in(RoomBook.ROOMS).tiles["MazIs_131"].spawns.filter(func(r: Dictionary) -> bool: return r.obj == "ElevA" and not r.has("exit_data"))[0]


func text_in(row: Dictionary, mark: String) -> String:
	for e in row.get("extras", []):
		if e is String and e.begins_with(mark):
			return e.trim_prefix(mark)
	return ""


func undo_all() -> void:
	while ed.p.can_undo() and ed.p._depth == 0:
		ed.p.undo()


# ------------------------------------------------------------------ entities, without the window
## PlatformA_init_2.gml:45-75: it starts at point `start` of its path, eight hex digits (y, x) for each; x and y of
## the row do not count.
func platforms() -> void:
	var up_down := {}
	for s: Dictionary in built_in(RoomBook.ROOMS).tiles["MazIs_159"].spawns:
		if s.obj == "PlatformA" and s.x == 100:
			up_down = s
	var m := EntityBook.moved(up_down, EntityBook.place(up_down) + Vector2(8, -16))
	eq("V18", "a platform dragged: all points of its path go with it", [m.path, int(m.x), int(m.y)], ["0170006C02B0006C", 108, 368])
	var one := row_of("MazIs_129", "PlatformA")
	m = EntityBook.moved(one, EntityBook.place(one) + Vector2(-5000, 0))
	eq("V18", "... but not out of the four digits: it stops at the edge as it is", [m.path, int(m.x)], ["00B0000000B00090", 0])
	m = EntityBook.with(one, "path", "009000C000900160")
	eq("V18", "another path from the list begins where the platform is", [m.path, int(m.x), int(m.y)], ["00B001A800B00248", 424, 176])
	for at: Vector2 in [Vector2(160, 176), Vector2(480, 128)]:
		var n := EntityBook.new_row("PlatformA", at)
		var a := EntityBook.area(n)
		eq("V18", "a new platform at %s starts there" % at,
			[Vector2(a.get_center().x, a.end.y).distance_to(at) <= 6.0, int(n.start), n.path.left(8)], [true, 0, "%04X%04X" % [int(n.y), int(n.x)]])


## SmasherTrap01_init2.gml:151-179: size, start and end of the way across, start and end of the way up or down
func smashers() -> void:
	var one := row_of("MazIs_154", "SmasherTrap01")
	eq("V18", "a smasher is where the game puts it: its front at the start of its way, all of it behind", EntityBook.area(one), Rect2(128, 416, 32, 32))
	var m := EntityBook.moved(one, EntityBook.place(one) + Vector2(16, -32))
	eq("V18", "dragged: the place that sets it off and its way go with it, the way it does not go stays zero",
		[text_in(m, "_Trigger_Position"), text_in(m, "_Trap_Data")], ["011001A0", "00000000" + "00B0019001100190" + "0000000000000000"])
	var down := row_of("MazIs_164", "SmasherTrap01")
	m = EntityBook.moved(down, EntityBook.place(down) + Vector2(-8, 8))
	eq("V18", "... the same for one that goes down",
		[text_in(m, "_Trigger_Position"), text_in(m, "_Trap_Data")], ["035801C8", "01000100" + "0000000000000000" + "02F8016802F801C8"])
	var n := EntityBook.new_row("SmasherTrap01", Vector2(320, 176))
	var a := EntityBook.area(n)
	eq("V18", "a new one stands at the mouse and has all that the original's have",
		[Vector2(a.get_center().x, a.end.y).distance_to(Vector2(320, 176)) <= 6.0, ["_PI", "_Trigger_Position", "_Speed", "_Delay", "_Trap_Data"].map(func(k: String) -> bool: return text_in(n, k) != "")],
		[true, [true, true, true, true, true]])


## Elevator_init2.gml:4-5 and scripts/main.gd: tiles without exits, pixels with them
func lifts() -> void:
	var bare := bare_lift()
	var with := EntityBook.with(bare, "exit_data", "80")
	eq("V31", "a lift that is given exits stays where it is", [EntityBook.place(with), int(with.x), int(with.y)], [EntityBook.place(bare), int(bare.x) * 8, int(bare.y) * 8])
	eq("V31", "... and when they are taken away again", ModProject.as_json(EntityBook.with(with, "exit_data", null)), bare)


# ------------------------------------------------------------------ tables, without the window
func put_file(mod: String, rel: String, t: String) -> void:
	var f := place + "/mods/" + mod + "/" + rel
	DirAccess.make_dir_recursive_absolute(f.get_base_dir())
	var h := FileAccess.open(f, FileAccess.WRITE)
	h.store_string(t)
	h.close()


func maps_read(p: ModProject) -> int:
	return p._now.keys().filter(func(k: String) -> bool: return "rm_tile_data" in k).size()


func by_hand() -> void:
	var p := ModProject.new()
	p.open("plain")
	eq("V25", "looking for problems in an adventure without changes reads no map", [RoomBook.problems(p), maps_read(p)], [[], 0])
	put_file("plain", "rm_tile_data/WestA/WestA_256.json", ModFiles.read("res://data/rm_tile_data/WestA/WestA_003.json"))
	eq("V25", "a free name for a map is found without reading those that are there", [RoomBook.free_tile(p, "WestA"), maps_read(p)], ["WestA_257", 0])
	var r := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	p.put(RoomBook.SKY, [r], "#112233")
	RoomBook.delete_room(p, r)
	eq("V25", "a deleted room takes the colour with it that stands under its own name", p.at(RoomBook.SKY, [r]), null)
	eq("V38", "a tileset that is inside the map counts by its name, as in the game", RoomBook.banks({"tilesets": [{"firstgid": 257, "source": "../x/ts_B.tsx"}, {"name": "ts_A"}]}), [[1, "ts_A"], [257, "ts_B"]])
	eq("V17", "a door with nothing written has the place that the game gives it", [RoomBook.exit_area({}), RoomBook.arrival({})], [Rect2(0, 0, 16, 16), Rect2(0, 0, 16, 32)])
	put_file("hand", "mod.json", "{\"title\": \"Mine\"}")
	put_file("hand", "data/spawns.json", HAND)
	p = ModProject.new()
	p.open("hand")
	errs.take()
	var said := {}
	for w: Array in RoomBook.problems(p):
		said[w[0]] = str(said.get(w[0], "")) + w[1] + "; "
	note("written by hand: %s" % said)
	eq("V17", "rooms and doors written by hand: each fault is named, the others are looked at all the same",
		[said.keys(), "exits" in said.get("_WestA_F0", ""), "WestA_999" in said.get("_WestA_F1", ""), "_WestA_F210" in said.get("_WestA_F2", "") and "spawn_x" in said.get("_WestA_F2", "")],
		[["_WestA_F0", "_WestA_F1", "_WestA_F2"], true, true, true])
	# the panel lists these before the others (mod_panel.gd problems)
	var left_out: String = p.damaged.get(RoomBook.ROOMS, "")
	eq("V17", "... what ModFiles leaves out is in the list of damaged files: a door without a name, a room without a map",
		["_WestA_F2 > exits > 0 > name" in left_out, "_WestA_E3" in left_out], [true, true])
	eq("V17", "... without a script error", errs.take(), [])
	var before: int = p.data(RoomBook.ROOMS).rooms.size()
	eq("V29", "a new room after one whose map is missing: nothing is made",
		[RoomBook.new_room(p, "WestA", "_WestA_F1", false, Vector2i(64, 32)), RoomBook.new_room(p, "WestA", "_WestA_F1", true), p.data(RoomBook.ROOMS).rooms.size() - before, p.can_undo(), p._depth],
		["", "", 0, false, 0])
	eq("V29", "... without a script error", errs.take(), [])


# ------------------------------------------------------------------ the mouse
## Tile (`x`, 1) of the picture shown is the brush, on this layer
func take_tile(layer: int, x: int) -> void:
	var picker: TilePicker = ed._panels[0]
	picker._choose_layer(layer)
	picker._a = Vector2i(x, 1)
	picker._b = picker._a
	picker._take()
	ed.view.tool = RoomView.Tool.PAINT


func code_at(layer: int, c: Vector2i) -> Array:
	var m := ed.view.map()
	return RoomBook.code(RoomBook.banks(m), int(m.layers[layer].data[c.y * int(m.width) + c.x]))


func space(down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_SPACE
	e.physical_keycode = KEY_SPACE
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## One letter for each thing the hand does: L M R down, l m r let go, w W the wheel, . the mouse goes on, _ and - Space
func hand(what: String, from: Vector2i) -> void:
	var c := from
	move(on(c))
	for k in what:
		var at := on(c)
		match k:
			"L", "l": button(at, k == "L")
			"M", "m": button(at, k == "M", MOUSE_BUTTON_MIDDLE)
			"R", "r": button(at, k == "R", MOUSE_BUTTON_RIGHT)
			"w": button(at, true, MOUSE_BUTTON_WHEEL_DOWN)
			"W": button(at, true, MOUSE_BUTTON_WHEEL_UP)
			"_", "-": space(k == "_")
			".":
				c.x += 1
				move(on(c))
	await frames()


func two_buttons() -> void:
	ed.open_room("_PalcA_5")
	await tab(0)
	take_tile(0, 2)
	var p := ed.p
	var v := ed.view
	await press(KEY_S, true)
	var before: Dictionary = v.map().duplicate(true)
	var bad := []
	for how: String in ["L.M.l.m", "L.M.m.l", "M.L.l.m", "M.L.m.l", "L.lM.m", "M.mL.l", "L.Rr.l", "L.w.W.l", "L.M.w.lm", "MLRlmr", "L._.L.l-", "L.M.L.ml", "LMlmLl"]:
		var at := Vector2i(20, 12)
		await hand(how, at)
		var state := [p._depth, v._drag, p.unsaved(), v.map().layers[0].data != before.layers[0].data]
		var steps := 0
		while p.can_undo() and steps < 5:
			p.undo()
			steps += 1
		state.append(v.map() == before)
		if state != [0, "", true, true, true]:
			bad.append([how, state])
			while p._depth > 0:
				p.commit()
			v._drag = ""
			undo_all()
	eq("V01", "whatever the buttons do: no step stays open, what was drawn is in the map, counts as not saved and can be undone", bad, [])
	# a box, larger or smaller seen on the way
	v.zoom = 4.0
	v.tool = RoomView.Tool.BOX
	var a := Vector2i(20, 10)
	var b := Vector2i(26, 13)
	move(on(a))
	button(on(a), true)
	move(on(b))
	button(on(b), true, MOUSE_BUTTON_WHEEL_DOWN)
	var end := v.global_position + v.pan + (Vector2(b) + Vector2(0.5, 0.5)) * 8 * v.zoom
	move(end)
	button(end, false)
	await frames()
	var drawn := []
	for y in int(before.height):
		for x in int(before.width):
			var i := y * int(before.width) + x
			if v.map().layers[0].data[i] != before.layers[0].data[i]:
				drawn.append(Vector2i(x, y))
	eq("V01", "the wheel during a box: it begins where it was begun", [drawn.min(), drawn.max()], [a, b])
	undo_all()
	v.fit()


func ctrl_or_not(k: Key, ctrl: bool) -> void:
	await press(k, ctrl)


func keys_in_a_drag() -> void:
	var p := ed.p
	var v := ed.view
	const KEYS := [[KEY_DELETE, false], [KEY_ESCAPE, false], [KEY_X, true], [KEY_V, true], [KEY_A, true], [KEY_C, true], [KEY_E, false], [KEY_S, false], [KEY_RIGHT, false]]
	ed.open_room("_WestA_3")
	await tab(2)
	(ed._panels[2] as DoorPanel).add(RoomBook.Way.DOOR)
	await frames()
	var door: Dictionary = RoomBook.exits(p, "_WestA_3")[-1].duplicate(true)
	var n := RoomBook.exits(p, "_WestA_3").size()
	var bad := []
	errs.take()
	for k: Array in KEYS:
		var at := px(RoomBook.exit_area(door).get_center())
		move(at)
		button(at, true)
		move(at + Vector2(24, 0) * v.zoom)
		await ctrl_or_not(k[0], k[1])
		button(at + Vector2(24, 0) * v.zoom, false)
		await frames()
		var now: Array = RoomBook.exits(p, "_WestA_3")
		var state := [now.size(), v._shift, v._drag, p._depth, errs.take().size(), int(now[-1].x) - int(door.x) in [0, 3]]
		if state != [n, Vector2.ZERO, "", 0, 0, true]:
			bad.append([OS.get_keycode_string(k[0]), state])
		while RoomBook.exits(p, "_WestA_3")[-1] != door and p.can_undo():
			p.undo()
		v.sel_exit = door.name
	eq("V27", "a key while a door is dragged: the door is not lost, nothing of the drag is left", bad, [])
	undo_all()
	ed.open_room("_PalcA_5")
	await tab(0)
	take_tile(0, 2)
	var before: Dictionary = v.map().duplicate(true)
	bad = []
	for k: Array in KEYS:
		v.tool = RoomView.Tool.PAINT
		move(on(Vector2i(20, 12)))
		button(on(Vector2i(20, 12)), true)
		move(on(Vector2i(22, 12)))
		await ctrl_or_not(k[0], k[1])
		move(on(Vector2i(24, 12)))
		button(on(Vector2i(24, 12)), false)
		await frames()
		var state := [v._drag, p._depth, errs.take().size(), range(20, 25).all(func(x: int) -> bool: return not code_at(0, Vector2i(x, 12)).is_empty() and code_at(0, Vector2i(x, 12))[1] == 18)]
		p.undo()
		if state != ["", 0, 0, true] or v.map() != before:
			bad.append([OS.get_keycode_string(k[0]), state])
		undo_all()
	eq("V27", "... while a stroke is drawn: it is drawn to its end and is one step", bad, [])


# ------------------------------------------------------------------ copies
func cutting() -> void:
	ed.open_room("_WestA_3")
	await tab(0)
	var v := ed.view
	for i in 2:
		take_tile(i, 2 + i)
		await click(on(Vector2i(10 + i, 3)))
	var before: Dictionary = v.map().duplicate(true)
	var had := [code_at(0, Vector2i(10, 3)), code_at(1, Vector2i(11, 3))]
	await press(KEY_S)
	await drag(on(Vector2i(10, 3)), on(Vector2i(11, 3)))
	await press(KEY_X, true)
	eq("V12", "Ctrl+X empties what it has copied, on every layer that is shown, and says so",
		[had.all(func(c: Array) -> bool: return not c.is_empty()), code_at(0, Vector2i(10, 3)), code_at(1, Vector2i(11, 3)), "cut" in ed._status.text.to_lower()], [true, [], [], true])
	await click(on(Vector2i(20, 3)))
	eq("V12", "... and a click puts it down", [code_at(0, Vector2i(20, 3)), code_at(1, Vector2i(21, 3))], had)
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	eq("V12", "... two steps back: as before", v.map() == before, true)
	undo_all()
	await tab(2)
	var n := RoomBook.exits(ed.p, "_WestA_3").size()
	v.sel_exit = RoomBook.exits(ed.p, "_WestA_3")[0].name
	await press(KEY_X, true)
	eq("V12", "Ctrl+X on a door does not delete it, and says that this does not go", [RoomBook.exits(ed.p, "_WestA_3").size(), ed.p.can_undo(), "door" in ed._status.text.to_lower() and "cut" in ed._status.text.to_lower()], [n, false, true])
	undo_all()


## Pictures among the walls, counted
func pictures_in_walls() -> int:
	var m := ed.view.map()
	var b := RoomBook.banks(m)
	return m.layers[RoomBook.walls_layer(m)].data.filter(func(g: float) -> bool: return g != 0 and RoomBook.code(b, int(g))[0] != RoomBook.MARKER).size()


func into_the_walls() -> void:
	var v := ed.view
	var picker: TilePicker = ed._panels[0]
	ed.open_room("_TownA_1")
	await tab(0)
	var s := RoomBook.walls_layer(v.map())
	var first: Dictionary = v.map().duplicate(true)
	# where there are pictures and no walls
	var free := Vector2i(-1, -1)
	for y in range(4, 24):
		for x in range(4, 40):
			if free.x < 0 and v._walls[y * v._size.x + x] == 0 and v._layer_of.any(func(i: int) -> bool: return not code_at(i, Vector2i(x, y)).is_empty()):
				free = Vector2i(x, y)
	for k: Key in [KEY_G, KEY_R]:
		picker._choose_layer(s)
		await press(KEY_S)
		await click(on(free))
		await press(KEY_C, true)
		await press(k)
		ed.say("")
		await click(on(Vector2i(10, 12)))
		eq("V16", "a copied picture %s while the walls are chosen: nothing is drawn, the line at the bottom says why" % ("filled in" if k == KEY_G else "drawn as a box"),
			[pictures_in_walls(), v.map() == first, ed._status.text != "", ed.p._depth], [0, true, true, 0])
		undo_all()
	v.brush = {"w": 1, "h": 1, "parts": {-1: [[RoomBook.banks(first)[0][1], 18, 0]]}}
	for t in [RoomView.Tool.PAINT, RoomView.Tool.BOX, RoomView.Tool.FILL]:
		v.tool = t
		v.layer = s
		await click(on(Vector2i(10, 12)))
	eq("V16", "nor does a tile from the list get into the walls, with any tool", pictures_in_walls(), 0)
	undo_all()
	# a copy of two layers: box and fill take the part of the chosen one
	ed.open_room("_WestA_3")
	await tab(0)
	for i in 2:
		take_tile(i, 2 + i)
		await click(on(Vector2i(10, 3)))
	var want := code_at(1, Vector2i(10, 3))
	for k: Key in [KEY_R, KEY_G]:
		picker._choose_layer(1)
		await press(KEY_S)
		await click(on(Vector2i(10, 3)))
		await press(KEY_C, true)
		await press(k)
		await click(on(Vector2i(20, 3)))
		eq("V16", "%s with a copy of two layers: the part of the chosen layer" % ("Box" if k == KEY_R else "Fill"), [code_at(1, Vector2i(20, 3)), code_at(0, Vector2i(20, 3))], [want, code_at(0, Vector2i(22, 3))])
		await press(KEY_Z, true)
	# the walls belong to a copy if they are to be seen
	v.show_walls = true
	picker._choose_layer(RoomBook.walls_layer(v.map()))
	picker._wall(2)
	await click(on(Vector2i(10, 3)))
	await press(KEY_S)
	await click(on(Vector2i(10, 3)))
	await press(KEY_C, true)
	await press(KEY_R)
	await drag(on(Vector2i(20, 3)), on(Vector2i(22, 3)))
	eq("V16", "a copy with walls as a box in the walls", [range(20, 23).map(func(x: int) -> int: return v._walls[3 * v._size.x + x]), pictures_in_walls()], [[2, 2, 2], 0])
	v.show_walls = false
	undo_all()


func two_layers(room: String) -> Array:
	ed.open_room(room)
	await tab(0)
	var picker: TilePicker = ed._panels[0]
	for i in 2:
		picker._new.old = false
		picker._new.place.select(0)
		picker._new.depth.value = 1
		picker._new.colors.value = 1
		picker._new.what.select(0)
		picker._make_layer()
		await frames()
	var m := ed.view.map()
	return range(m.layers.size()).filter(func(i: int) -> bool: return m.layers[i].name == "BG0101")


func same_names() -> void:
	var other: Array = await two_layers("_WestA_4")
	var same: Array = await two_layers("_WestA_3")
	for i in 2:
		take_tile(same[i], 2 + i)
		await click(on(Vector2i(10 + i, 3)))
	var had := [code_at(same[0], Vector2i(10, 3)), code_at(same[1], Vector2i(11, 3))]
	await press(KEY_S)
	await drag(on(Vector2i(10, 3)), on(Vector2i(11, 3)))
	await press(KEY_C, true)
	await click(on(Vector2i(20, 3)))
	eq("V28", "a copy of two layers with one name keeps both tiles, each on its own", [had.any(func(c: Array) -> bool: return c.is_empty()), code_at(same[0], Vector2i(20, 3)), code_at(same[1], Vector2i(21, 3))], [false] + had)
	ed.open_room("_WestA_4")
	await tab(0)
	await click(on(Vector2i(20, 3)))
	eq("V28", "... in another room as well", [code_at(other[0], Vector2i(20, 3)), code_at(other[1], Vector2i(21, 3))], had)
	undo_all()


# ------------------------------------------------------------------ rooms in another size
func rows_of_doors(room: String) -> Dictionary:
	var out := {}
	for e: Dictionary in RoomBook.exits(ed.p, room):
		out[e.name.right(2)] = [int(e.y), int(e.y) + int(e.h)]
	return out


func resize(room: String, more: int, wider := 0) -> void:
	ed.open_room(room)
	await tab(3)
	var m := ed.view.map()
	ed.say("")
	(ed._panels[3] as RoomPanel)._resize(int(m.width) + wider, int(m.height) + more)
	await frames()


## Rows count from the ground. Two doors to the left and two to the right, one above the other.
func lower_rooms() -> void:
	const ROOM := "_EastA_54"
	eq("V15", "the doors of %s as the original has them" % ROOM, rows_of_doors(ROOM), {"80": [-15, 1], "20": [64, 96], "21": [96, 160], "10": [32, 96], "11": [96, 160]})
	await resize(ROOM, -32)
	eq("V15", "32 rows lower: they come down with the ground", rows_of_doors(ROOM), {"80": [-15, 1], "20": [32, 64], "21": [64, 128], "10": [0, 64], "11": [64, 128]})
	eq("V15", "... none had to be cut, none is named", "_EastA_54" in ed._status.text, false)
	undo_all()
	await resize(ROOM, -64)
	eq("V15", "64 rows lower: one of them is cut at the upper edge", rows_of_doors(ROOM), {"80": [-15, 1], "20": [0, 32], "21": [32, 96], "10": [0, 32], "11": [32, 96]})
	eq("V15", "... and named", ["_EastA_5410" in ed._status.text, "_EastA_5420" in ed._status.text], [true, false])
	undo_all()
	await resize(ROOM, -96)
	eq("V15", "96 rows lower: one row stays of what would lie above", rows_of_doors(ROOM), {"80": [-15, 1], "20": [0, 1], "21": [0, 64], "10": [0, 1], "11": [0, 64]})
	undo_all()
	await resize(ROOM, 32)
	eq("V15", "32 rows higher", rows_of_doors(ROOM), {"80": [-15, 1], "20": [96, 128], "21": [128, 192], "10": [64, 128], "11": [128, 192]})
	undo_all()
	var bad := []
	for r in ["_EastA_54", "_EastA_5F", "_EastA_82", "_EastA_A7", "_MazIs_9C", "_WestA_FA", "_WestA_FE", "_WestA_3"]:
		var h0 := int(RoomBook.map(ed.p, r).height)
		for h: int in [32, 64, 96, 128, 160]:
			if h == h0:
				continue
			await resize(r, h - h0)
			for side: int in [16, 32]:
				var list := RoomBook.exits(ed.p, r).filter(func(e: Dictionary) -> bool: return int(e.num) & 48 == side)
				list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.y < b.y)
				for i in list.size():
					var e: Dictionary = list[i]
					if int(e.h) < 1 or int(e.y) >= h or int(e.y) + int(e.h) <= 0:
						bad.append([r, h, e.name, "no row in the room"])
					if h > h0 and i > 0 and int(list[i - 1].y) + int(list[i - 1].h) > int(e.y):
						bad.append([r, h, e.name, "over another"])
			undo_all()
	eq("V15", "every size of the rooms with doors one above the other: each has a row in the room, higher ones do not overlap", bad, [])


## Six doors of the original let Link in above the upper edge
func higher_and_lower_again() -> void:
	var bad := []
	var n := 0
	for r: Dictionary in JSON.parse_string(ModFiles.read(RoomBook.ROOMS)).rooms.values():
		for e: Dictionary in r.get("exits", []):
			if int(e.get("spawn_y", 0)) < 0:
				n += 1
				var now := e.duplicate()
				RoomBook.raise_exit(now, 32)
				RoomBook.raise_exit(now, -32)
				if now.spawn_y != e.spawn_y:
					bad.append([e.name, e.spawn_y, now.spawn_y])
	eq("V15", "32 rows higher and lower again: Link comes in where he did", [n, bad], [6, []])


## What keeps heights in a text goes along with the ground: [room, map, kind, what, before, 32 rows higher]
func along_with_the_ground() -> void:
	for t: Array in [
			["_MazIs_81", "MazIs_129", "PlatformA", func(r: Dictionary) -> Variant: return [r.path, r.y], ["00B001A800B00238", 176.0], ["01B001A801B00238", 432.0]],
			["_MazIs_9A", "MazIs_154", "SmasherTrap01", func(r: Dictionary) -> Variant: return [text_in(r, "_Trigger_Position"), text_in(r, "_Trap_Data")],
				["010001C0", "0000000000A001B0010001B00000000000000000"], ["010002C0", "0000000000A002B0010002B00000000000000000"]],
			["_MazIs_83", "MazIs_131", "ElevA", func(r: Dictionary) -> Variant: return [r.y, r.exit_rows], [96.0, {"128": 63.0, "64": 96.0}], [128.0, {"128": 95.0, "64": 128.0}]],
			["_MazIs_BA", "PalcZ_011", "Backwall01", func(r: Dictionary) -> Variant: return [r.y, text_in(r, "_Min_Y").hex_to_int()], [976.0, 0x68], [1232.0, 0x168]],
			["_MazIs_8F", "MazIs_143", "Eyenocc", func(r: Dictionary) -> Variant: return [r.y, r.sequence, text_in(r, "Eyenocc_Sequence")],
				[288.0, "200A201B261B_201B202C302C30342E34_", "200A201B261B_201B202C302C30342E34_"], [544.0, "400A401B461B_401B402C502C50344E34_", "400A401B461B_401B402C502C50344E34_"]]]:
		var get_it: Callable = t[3]
		var now := func() -> Variant: return get_it.call(ed.p.at(RoomBook.ROOMS, ["tiles", t[1], "spawns"]).filter(func(r: Dictionary) -> bool: return r.obj == t[2] and (r.obj != "ElevA" or r.has("exit_rows")))[0])
		var was = now.call()
		await resize(t[0], 32)
		eq("V15", "%s 32 rows higher: %s" % [t[0], t[2]], [was, now.call()], [t[4], t[5]])
		await press(KEY_Z, true)
		eq("V15", "... one step back", now.call(), t[4])
		undo_all()


## What "Look for problems" says about places outside a room
func outside_lines() -> Array:
	return RoomBook.problems(ed.p).filter(func(w: Array) -> bool: return "outside" in w[1]).map(func(w: Array) -> String: return "%s: %s" % w)


## Nothing but the doors of the right side goes along with the right edge (spawns.json, PalcD_004: lift door 40 at
## column 108, a torch at 868, the lift at 896), so what is left behind has to be said.
func narrower_rooms() -> void:
	const ROOM := "_PalcD_4"
	var p := ed.p
	await resize(ROOM, 0, -32)
	var t := ed._status.text
	eq("V15", "32 columns narrower: the line at the bottom names the door that is outside now, and how many entities are",
		["_PalcD_440" in t, "_PalcD_410" in t, "2 entities" in t], [true, false, true])
	var lines := outside_lines()
	eq("V15", "... and so does \"Look for problems\"", [lines.size(), ["_PalcD_440", EntityBook.title("TorchA"), EntityBook.title("ElevA")].map(func(n: String) -> bool: return lines.any(func(l: String) -> bool: return l.begins_with(ROOM + ":") and n in l))], [3, [true, true, true]])
	undo_all()
	await resize(ROOM, 0, 32)
	eq("V15", "32 columns wider: nothing is outside", [outside_lines(), "outside" in ed._status.text.to_lower()], [[], false])
	undo_all()
	RoomBook.set_exit(p, ROOM, "_PalcD_440", {"spawn_x": 140})
	lines = outside_lines()
	eq("V15", "a door in its place, but Link would arrive outside the room", [lines.size(), "_PalcD_440" in "".join(lines)], [1, true])
	undo_all()
	# at _MazIs_7440, _MazIs_B140 and _MazIs_B640 Link arrives outside in the original, and two torches stand there
	p.begin("All")
	for r: String in RoomBook.all(p):
		p.put(RoomBook.ROOMS, ["rooms", r, "exits", 0, "goto"], "none")
	p.commit()
	eq("V15", "what is outside in the original already is not reported when the room is changed", [outside_lines(), RoomBook.problems(p).size() >= RoomBook.all(p).size()], [[], true])
	undo_all()


# ------------------------------------------------------------------ rooms and doors that a person wrote
func no_map() -> void:
	var p := ed.p
	p.put(RoomBook.ROOMS, ["rooms", "_WestA_F1"], {"tile": "WestA_999", "exits": []})
	errs.take()
	ed.open_room("_WestA_F1")
	await frames()
	for i in 5:
		await tab(i)
	eq("V29", "a room without a map can be opened, in every tab, without a script error", [ed.view.room, errs.take()], ["_WestA_F1", []])
	(ed._panels[2] as DoorPanel).add(RoomBook.Way.DOOR)
	await frames()
	eq("V29", "... a door cannot be made there, which is said", [errs.take(), RoomBook.exits(p, "_WestA_F1"), "map" in ed._status.text], [[], [], true])
	var n: int = p.data(RoomBook.ROOMS).rooms.size()
	ed.make_room("WestA", "_WestA_F1", true, Vector2i.ZERO)
	eq("V29", "... nor a room after it (editor.gd make_room)", [errs.take(), p.data(RoomBook.ROOMS).rooms.size() - n, ed.view.room, "WestA_999" in ed._status.text], [[], 0, "_WestA_F1", true])
	undo_all()


func hand_written_room() -> void:
	var p := ed.p
	p.put(RoomBook.ROOMS, ["rooms", "_WestA_E3"], {"exits": []})
	p.put(RoomBook.ROOMS, ["rooms", "_WestA_F2"], {"tile": "WestA_100", "spawns": [{"obj": "Bot_A"}, {"x": 5}],
		"exits": [{"num": 32, "goto": "OW"}, {"name": "_WestA_F210", "num": 16, "goto": "OW"}, {"name": "_WestA_F200", "goto": null}]})
	errs.take()
	var said := RoomBook.problems(p).map(func(w: Array) -> String: return ": ".join(w))
	eq("V17", "a room with half of everything, before it is in a file: each fault once",
		[said.size(), ["_WestA_F2: one of its doors has no name", "_WestA_F200 leads nowhere", "has no kind", "_WestA_E3: no map", "_WestA_E3: it has no door"].map(func(t: String) -> bool: return said.any(func(l: String) -> bool: return t in l))],
		[7, [true, true, true, true, true]])
	note("half of everything: %s" % [said])
	ed.open_room("_WestA_F2")
	await frames()
	for i in [1, 2, 3]:
		await tab(i)
	await tab(2)
	await click(px(RoomBook.arrival({}).get_center() + Vector2(8, 0)))
	ed.view.sel_exit = "_WestA_F210"
	ed._panels[2].refresh()
	await resize("_WestA_F2", 32)
	await tab(2)
	await drag(px(Vector2(4, 4)), px(Vector2(44, 28)))
	eq("V17", "doors of which half is missing can be looked at, moved and go along with the size, without a script error", errs.take(), [])
	undo_all()


## ModFiles.map_fault lets such a map through, and the game leaves the layer out (scene_loader.gd)
func layer_without_a_name() -> void:
	var p := ed.p
	var m: Dictionary = RoomBook.map(p, "_WestA_3").duplicate(true)
	var walls := RoomBook.walls_of(m)
	m.layers[1].erase("name")
	p.put(RoomBook.map_path(RoomBook.tile(p, "_WestA_3")), [], m)
	errs.take()
	eq("E5", "a layer without a name: the walls are found behind it", [ModFiles.map_fault(m), RoomBook.walls_of(m) == walls, errs.take()], ["", true, []])
	eq("E5", "... it is none that is drawn, and gets no company", [RoomBook.is_drawn(m.layers[1]), RoomBook.layer_place(m, "BG0101") >= 0, errs.take()], [false, true, []])
	var higher := RoomBook.resized(m, int(m.width), int(m.height) + 8)
	eq("E5", "... the room gets another size", [RoomBook.walls_of(higher).slice(8 * int(m.width)) == walls, errs.take()], [true, []])
	var r := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	eq("E5", "... and lends its tiles to a new one", [RoomBook.walls_layer(RoomBook.map(p, r)) == RoomBook.walls_layer(m), errs.take()], [true, []])
	eq("E5", "... whose water is looked for", [Partners.waterfalls(p, "_WestA_3"), errs.take()], [[], []])
	undo_all()


# ------------------------------------------------------------------ what the panels say
func say_of(obj: String) -> String:
	var panel: EntityPanel = ed._panels[1]
	panel._place(panel._objs.find(obj))
	return panel._what.text


func always_there() -> void:
	ed.open_room("_WestA_3")
	await tab(1)
	var v := ed.view
	eq("V18", "kinds that the game puts into a place of their own: the panel says so when one is chosen",
		["Kakusu001", "Kakusu009", "Challenge_IntermittentPlatformSequence", "Bot_A"].map(func(o: String) -> bool: return "always" in say_of(o)), [true, true, true, false])
	v.placing = ""
	ed._panels[1].refresh()
	# the number fields of a smasher
	(ed._panels[1] as EntityPanel)._place((ed._panels[1] as EntityPanel)._objs.find("SmasherTrap01"))
	await click(px(Vector2(160, 176)))
	var row: Dictionary = RoomBook.rows(ed.p, "_WestA_3")[-1]
	var at := EntityBook.place(row)
	var box: SpinBox = ed._panels[1]._box.find_children("*", "SpinBox", true, false)[0]
	eq("V18", "a smasher's field \"Left edge\" shows where it is", box.value, at.x)
	box.value = at.x + 40
	await frames()
	eq("V18", "... and moves it", EntityBook.place(RoomBook.rows(ed.p, "_WestA_3")[-1]), at + Vector2(40, 0))
	undo_all()
	await way_back()


## main.gd _backlink_exits: a door that leads nowhere is given the way back to the one that leads to it.
func way_back() -> void:
	ed.open_room("_WestA_4")
	await tab(2)
	var panel: DoorPanel = ed._panels[2]
	var at := RoomBook.exits(ed.p, "_WestA_4").find_custom(func(e: Dictionary) -> bool: return e.name == "_WestA_410")
	panel._list.select(at)
	panel._list.item_selected.emit(at)
	await frames()
	for b: Button in panel._box.find_children("*", "Button", true, false):
		if b.text == "Nowhere":
			b.pressed.emit()
			break
	await frames()
	eq("V14", "\"Nowhere\" for a door that another one leads to: the line at the bottom says that this way counts, and what shuts it",
		[RoomBook.find_exit(ed.p, "_WestA_410")[1].goto, "_WestA_5" in ed._status.text and "20" in ed._status.text, "Open" in ed._status.text], [null, true, true])
	eq("V14", "... the list and the settings say where the game will lead it", ["back to _WestA_5" in panel._list.get_item_text(at), "back to _WestA_5" in panel._what.text], [true, true])
	eq("V14", "... it is no problem, and the other room is as it was", [RoomBook.problems(ed.p), RoomBook.find_exit(ed.p, "_WestA_520")[1] == built_in(RoomBook.ROOMS).rooms["_WestA_5"].exits.filter(func(e: Dictionary) -> bool: return e.name == "_WestA_520")[0]], [[], true])


# ------------------------------------------------------------------ the game
## The first thing of this script that the game makes in `room`, in the step in which it is there
func first(m: Node, room: String, what: Callable) -> Node:
	enter(m, room)
	for i in 300:
		step(m)
		for n in m.find_children("*", "", true, false):
			if what.call(n) and not n.is_queued_for_deletion():
				return n
	return null


## (goes on from always_there: "Nowhere" is still set)
func played() -> void:
	const TALL := "_EastA_54"
	ed.open_room("_WestA_3")
	await tab(1)
	var panel: EntityPanel = ed._panels[1]
	var shown := {}
	for k: Array in [["PlatformA", Vector2(200, 120)], ["SmasherTrap01", Vector2(280, 120)]]:
		panel._place(panel._objs.find(k[0]))
		await click(px(k[1]))
		var a := EntityBook.area(RoomBook.rows(ed.p, "_WestA_3")[-1])
		await drag(px(a.get_center()), px(a.get_center() + Vector2(24, 16)))
		var b := EntityBook.area(RoomBook.rows(ed.p, "_WestA_3")[-1])
		eq("V18", "%s: taken where it is drawn and dragged" % k[0], b, Rect2(a.position + Vector2(24, 16), a.size))
		shown[k[0]] = b
	var doors := {}
	for e: Dictionary in RoomBook.exits(ed.p, TALL):
		doors[e.name] = e.goto
	await resize(TALL, -32)
	var high := []                             # two rooms of 64 rows, into which he falls from the top
	for on: bool in [true, false]:
		var r := RoomBook.new_room(ed.p, "WestA", "_WestA_3", false, Vector2i(64, 64))
		RoomBook.set_exit(ed.p, r, r + "20", {"goto": "OW", "spawn_x": 20, "spawn_y": 6})
		if not on:
			ed.p.put(RoomBook.VIEW, [RoomBook.tile(ed.p, r)], 1)
		high.append(r)
	await press(KEY_S, true)
	ModFiles.set_roots([mod_dir])
	ModInfo.edit = false
	var m := boot_main()
	var pl := first(m, "_WestA_3", func(n: Node) -> bool: return n is PlatformA) as PlatformA
	eq("V18", "in the game the platform is where the editor shows it", Rect2(pl.xl, pl.yt, pl.ww, PlatformA.HH) if pl != null else Rect2(), shown.PlatformA)
	settle(m)
	var sm: Array = m.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is SmasherTrap and not n.is_queued_for_deletion())
	eq("V18", "... and the smasher", sm.map(func(n: SmasherTrap) -> Rect2: return n.body_box()), [shown.SmasherTrap01])
	eq("V14", "in the game the door set to \"Nowhere\" leads where the editor says", m.spawn_db.rooms["_WestA_4"].exits.filter(func(e: Dictionary) -> bool: return e.name == "_WestA_410")[0].goto, "_WestA_520")
	var ways := {}
	for d: String in ["_EastA_5420", "_EastA_5421", "_EastA_5410", "_EastA_5411"]:
		enter(m, TALL, d)
		settle(m)
		var y: int = m.player.yt
		enter(m, TALL, "_EastA_5480")             # else the door he came by does not count
		settle(m)
		var left := d.ends_with("20") or d.ends_with("21")
		m.player.xl = 24 if left else GmView.rm_w - 40
		m.player.yt = y
		m.dbg_last_travel = ""
		for i in 300:
			m.player.hp = 128
			step(m, 1, GameInput.L if left else GameInput.R)
			if m.dbg_last_travel != "" or m.mode != m.Mode.SIDE_SCROLL:
				break
		ways[d] = m.dbg_last_travel.get_slice("entry ", 1)
	doors.erase("_EastA_5480")
	eq("V15", "%s 32 rows lower, played: every door of the sides leads where it led" % TALL, ways, doors)
	var seen := high.map(func(r: String) -> Array:
		enter(m, r, r + "20")
		step(m, 20)
		var first := GmView.yt
		step(m, 200)
		return [first < 100, m.player.yt > 300, GmView.yt])
	eq("E6", "a new room of 64 rows: the picture is up there with him and comes down with him; with the mark off it stays", seen, [[true, true, 234], [false, true, 234]])
	as_the_game_counts(m)
	m.queue_free()
	await frames()


## Where the doors stand and where Link comes in, for all of the original and for doors that are written and moved to
## any column: RoomBook against main.gd exit_rect and _set_pc_spawn_xy
func as_the_game_counts(m: Node) -> void:
	var p := ModProject.new()
	p.open("counts")
	var game := func(e: Dictionary, size: Vector2i, view: int) -> Array:
		GmView.room_start(size.x * 8, size.y * 8, view)
		m._exit_enter = e
		var box: Rect2i = m.exit_rect(e)
		m._set_pc_spawn_xy(false)
		GmView.snap(m.player.spawn_xl + 8, m.player.spawn_yt + 16)
		m._set_pc_spawn_xy(false)
		return [Rect2(box.position, Vector2(int(e.w), int(e.h)) * 8), Rect2(m.player.spawn_xl, m.player.spawn_yt, 16, 32)]
	var off := [[], []]
	var n := 0
	for r: String in RoomBook.all(p):
		var size := RoomMap.size_of(p, r)
		m.current_room = r
		for e: Dictionary in RoomBook.exits(p, r):
			if int(e.type) & 4:                # he comes in where he left the other room
				continue
			var there: Array = game.call(e, size, int(m.scene_view.get(RoomBook.tile(p, r), 1)))
			n += 1
			if RoomBook.exit_area(e, size) != there[0]:
				off[0].append([e.name, there[0]])
			if RoomBook.arrival(e, size, RoomBook.view_of(p, r)) != there[1]:
				off[1].append([e.name, there[1]])
	eq("G4-01", "%d doors of the original stand where the game has them" % n, off[0], [])
	eq("G4-08", "... and Link comes in there", off[1], [])
	off = [[], [], []]
	for wide: int in [32, 64, 96, 128]:
		var size := Vector2i(wide, 64)
		for way: int in [RoomBook.Way.LEFT, RoomBook.Way.RIGHT, RoomBook.Way.DOOR]:
			for view in 4:
				for x in range(-40, wide + 72, 5):
					var e := {"num": RoomBook.FIRST[way], "type": RoomBook.TYPE[way], "x": x, "y": 10, "w": 2, "h": 4, "spawn_x": x + 1, "spawn_y": x}
					var there: Array = game.call(e, size, view)
					if RoomBook.exit_area(e, size) != there[0]:
						off[0].append([wide, way, x, there[0]])
					if RoomBook.arrival(e, size, view) != there[1]:
						off[1].append([wide, way, view, x, there[1]])
					# moved by hand: it goes as far as the game lets it
					for by: int in [-7, 3]:
						var to: Rect2 = game.call(e.merged(RoomBook.moved_exit(e, Vector2i(by, 1), wide), true), size, view)[0]
						var beside := (wide - (2 if wide == 64 else 0)) * 8
						var want: float = there[0].position.x + by * 8
						if to.position != Vector2(clampf(want, beside, beside + 31 * 8) if way == RoomBook.Way.RIGHT else want, 88):
							off[2].append([wide, way, x, by, to])
	eq("G4-01", "doors written in any column, in rooms of 1 to 4 pages", off[0], [])
	eq("G4-08", "... and Link's places", off[1], [])
	eq("G4-01", "... moved: a right door stays on the page beside the room", off[2], [])
