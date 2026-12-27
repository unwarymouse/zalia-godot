extends "res://tests/sweep/pass2/editor_values.gd"
## Room, "Map of the adventure" (key M): where the rooms stand (RoomMap), the page with them, connecting doors on it.

var map                                        # the page (more/map.gd)


func run() -> void:
	await fresh()
	sizes_of_rooms()
	every_area()
	behind_the_edges()
	odd_rooms()
	joined()
	pits()
	odd_doors()
	shut_doors()
	map = ed.pages.get("map")
	eq("MAP", "the page is there", map != null, true)
	if map != null:
		await opening()
		await keys()
		await moving()
		await choosing()
		await labels()
		eq("MAP", "nothing is unsaved after looking", [ed.p.can_undo(), ed.p.unsaved()], [false, false])
		await dragging()
		await shaky_clicks()
		await cut_ways()
		await changed_while_held()
		await undone_while_open()
		await how_they_look()
		await changed_outside()
	await done()


# ------------------------------------------------------------------ RoomMap.layout
## The size is read off the two ends of a file; it has to be what the whole map says.
func sizes_of_rooms() -> void:
	var p := ed.p
	var off := []
	var seen := {}
	for r: String in RoomBook.all(p):
		var path := RoomBook.map_path(RoomBook.tile(p, r))
		if seen.has(path):
			continue
		seen[path] = true
		var m = JSON.parse_string(ModFiles.read(path))
		if RoomMap.size_of(p, r) != Vector2i(int(m.width), int(m.height)):
			off.append(r)
	eq("MAP", "the size of %d maps without reading them whole" % seen.size(), [off, seen.size() > 600], [[], true])
	var room := "_PalcA_3"
	var path := RoomBook.map_path(RoomBook.tile(p, room))
	var was := RoomMap.size_of(p, room)
	p.put(path, [], RoomBook.resized(p.data(path), was.x + 32, was.y))
	eq("MAP", "a room that was made wider", RoomMap.size_of(p, room), was + Vector2i(32, 0))
	p.undo()
	eq("MAP", "... and not any more", RoomMap.size_of(p, room), was)


func every_area() -> void:
	var p := ed.p
	var slowest := 0
	for a: String in RoomBook.AREAS:
		var begin := Time.get_ticks_usec()
		var places := RoomMap.layout(p, a)
		var took := Time.get_ticks_usec() - begin
		for i in 5:                            # a full computer lets it wait in between: the quickest time counts
			if took < 1000000:
				break
			begin = Time.get_ticks_usec()
			RoomMap.layout(p, a)
			took = mini(took, Time.get_ticks_usec() - begin)
		slowest = maxi(slowest, took)
		var rooms := RoomBook.all(p).filter(func(r: String) -> bool: return RoomBook.area_of(r) == a)
		var there := places.keys()
		there.sort()
		rooms.sort()
		eq("MAP", "%s: every room has a place, in its size" % a, [there == rooms, rooms.all(func(r: String) -> bool: return places[r].size == RoomMap.size_of(p, r))], [true, true])
		eq("MAP", "... no two overlap or touch", touching(places), [])
		eq("MAP", "... the same again", same_map(RoomMap.layout(p, a), places), true)
		var whole := bounds(places)
		var alone := there.filter(func(r: String) -> bool: return neighbours(a, r).is_empty())
		var low := -1
		for r: String in there:
			if not r in alone:
				low = maxi(low, places[r].end.y)
		eq("MAP", "... those without a connection stand below all others", alone.filter(func(r: String) -> bool: return places[r].position.y <= low), [])
		note("%s: %d rooms, %d alone, %d x %d tiles, %.1f ms, right edges %s" % [a, rooms.size(), alone.size(), whole.size.x, whole.size.y, took / 1000.0, right_edges(a, places)])
	eq("MAP", "the slowest area takes less than a second", slowest < 1000000, true)
	eq("MAP", "nothing is changed by that", [p.can_undo(), p.unsaved()], [false, false])


func behind_the_edges() -> void:
	var n := right_edges("PalcA", RoomMap.layout(ed.p, "PalcA"))
	eq("MAP", "Palace 1: at least 9 of 10 rooms behind a right edge stand to the right of it", [n[1] > 10, n[0] * 10 >= n[1] * 9], [true, true])
	var places := RoomMap.layout(ed.p, "PalcA")
	var level := 0
	var all := 0
	for l: Array in behind("PalcA", RoomBook.Way.RIGHT):
		all += 1
		var y := func(r: String, e: Dictionary) -> int: return places[r].position.y + RoomBook.number(e, "spawn_y")
		level += int(y.call(l[0], l[1]) == y.call(l[2], l[3]))
	note("Palace 1: %d of %d on one level with the door" % [level, all])
	eq("MAP", "... most of them level with the door", level * 10 >= all * 7, true)
	var down := behind("PalcA", RoomBook.Way.LIFT_DOWN)
	var below := down.filter(func(l: Array) -> bool: return places[l[2]].position.y >= places[l[0]].end.y)
	note("Palace 1: %d of %d lifts go down on the map as well" % [below.size(), down.size()])
	eq("MAP", "... and so does what a lift goes down to, below it", below.size() * 10 >= down.size() * 7, true)


## What a person can write by hand: no list of doors, a door without a name, a map that is missing, an area of its own
func odd_rooms() -> void:
	var p := ed.p
	p.begin("odd")
	p.put(RoomBook.ROOMS, ["rooms", "_PalcA_90"], {"tile": "PalcA_999"})
	p.put(RoomBook.ROOMS, ["rooms", "_PalcA_91"], {"tile": "PalcA_001", "exits": [{"num": 16}, {"name": "_PalcA_9120", "goto": "_PalcA_9120"}, {"name": "_PalcA_9110", "goto": "_PalcA_0F0F"}]})
	p.put(RoomBook.ROOMS, ["rooms", "_Other_1"], {"tile": "PalcA_001", "exits": [{"name": "_Other_110", "num": 16, "goto": "_Other_220"}]})
	p.put(RoomBook.ROOMS, ["rooms", "_Other_2"], {"tile": "PalcA_001", "exits": [{"name": "_Other_220", "num": 32}]})
	p.commit()
	var places := RoomMap.layout(p, "PalcA")
	eq("MAP", "odd rooms have a place too", [places.has("_PalcA_90"), places.has("_PalcA_91"), touching(places)], [true, true, []])
	var other := RoomMap.layout(p, "Other")
	eq("MAP", "an area of its own", [other.size(), other["_Other_2"].position.x > other["_Other_1"].end.x], [2, true])
	eq("MAP", "... stands in the list of areas behind the others", RoomMap.areas(p), RoomBook.AREAS.keys() + ["Other"])
	p.undo()
	eq("MAP", "... and is gone with its rooms", [RoomMap.areas(p), RoomMap.layout(p, "Other")], [RoomBook.AREAS.keys(), {}])


# ------------------------------------------------------------------ RoomMap.lines
func joined() -> void:
	var p := ed.p
	for a: String in RoomBook.AREAS:
		var places := RoomMap.layout(p, a)
		var lines := RoomMap.lines(p, a, places)
		var off := []
		var count := {}
		for l: Dictionary in lines:
			for n: String in ([l.a, l.b] if l.b != l.a and places.has(l.b.left(-2)) and leads_to(l.b) == l.a else [l.a]):
				count[n] = count.get(n, 0) + 1
			var here := RoomBook.find_exit(p, l.a)
			var box: Rect2i = places[here[0]]
			var to = here[1].get("goto")
			if to == null:
				to = RoomBook.way_back(p, l.a)
			var there := RoomBook.find_exit(p, str(to))
			var above := RoomBook.way(there[1]) == RoomBook.Way.FROM_ABOVE if not there.is_empty() else false
			if l.both != (leads_to(l.b) == l.a and not above and RoomBook.way(here[1]) != RoomBook.Way.FROM_ABOVE):
				off.append([l.a, "both ways is %s" % l.both])
			if not Rect2(box).grow(0.1).has_point(l.from):
				off.append([l.a, "does not begin at its room"])
			if l.b != (str(to) if str(to) == "OW" or not there.is_empty() else ""):
				off.append([l.a, "leads to %s and not to %s" % [to, l.b]])
			if not there.is_empty() and places.has(there[0]):
				if not Rect2(places[there[0]]).grow(0.1).has_point(l.to):
					off.append([l.a, "does not end at the other room"])
			elif Rect2(box).has_point(l.to) or not Rect2(box).grow(10).has_point(l.to):
				off.append([l.a, "does not end beside its room"])
		eq("MAP", "%s: %d lines, from room to room or a little out of the room" % [a, lines.size()], off, [])
		var doors := []
		for r: String in places:
			doors.append_array(RoomBook.exits(p, r).map(func(e: Dictionary) -> String: return e.name))
		eq("MAP", "... every one of the %d doors has one, and only one" % doors.size(), [doors.filter(func(n: String) -> bool: return count.get(n, 0) != 1), count.size() == doors.size()], [[], true])


## Where a door leads, as RoomBook says it for one door; "" = nowhere
func leads_to(door: String) -> String:
	var at := RoomBook.find_exit(ed.p, door)
	if at.is_empty():
		return ""
	return str(at[1].goto) if at[1].get("goto") != null else RoomBook.way_back(ed.p, door)


## Nobody leaves by a way in from above (main.gd _check_exits), though it names the pit that leads to it.
func pits() -> void:
	var p := ed.p
	var high := RoomBook.AREAS.keys().filter(func(a: String) -> bool:
		var whole := RoomMap.bounds(RoomMap.layout(p, a)).size
		return whole.y > whole.x)
	eq("MAP", "every area is wider than high, as the screen is", high, [])
	var backwards := []
	var falls := 0
	for a: String in RoomBook.AREAS:
		var places := RoomMap.layout(p, a)
		for l: Dictionary in RoomMap.lines(p, a, places):
			var from := RoomBook.way(RoomBook.find_exit(p, l.a)[1])
			var to := RoomBook.find_exit(p, l.b)
			if from == RoomBook.Way.FROM_ABOVE and not to.is_empty() and places.has(to[0]):
				backwards.append(l.a)
			falls += int(from == RoomBook.Way.FALL and not l.both)
	eq("MAP", "no line begins at a way in from above, and ways down a pit are one way", [backwards, falls > 25], [[], true])
	var lines := RoomMap.lines(p, "EastA", RoomMap.layout(p, "EastA")).filter(func(l: Dictionary) -> bool: return "_EastA_5080" in [l.a, l.b])
	eq("MAP", "... one line for the pit, away from it", lines.map(func(l: Dictionary) -> Array: return [l.a, l.b, l.both]), [["_EastA_2A40", "_EastA_5080", false]])
	# whatever such a door names itself: what counts is the door that leads to it
	RoomBook.set_exit(p, "_EastA_50", "_EastA_5080", {"goto": "_EastA_5640"})
	var there := func() -> Array: return RoomMap.lines(p, "EastA", RoomMap.layout(p, "EastA")).filter(func(l: Dictionary) -> bool: return "_EastA_5080" in [l.a, l.b]).map(func(l: Dictionary) -> Array: return [l.a, l.b, l.both])
	eq("MAP", "it names another door: still from the pit", [RoomMap.doors(p)["_EastA_5080"].to, there.call()], ["_EastA_2A40", [["_EastA_2A40", "_EastA_5080", false]]])
	RoomBook.set_exit(p, "_EastA_2A", "_EastA_2A40", {"goto": "_EastA_5640"})
	eq("MAP", "the pit leads somewhere else: nobody arrives", [RoomMap.doors(p)["_EastA_5080"].to, there.call()], ["", [["_EastA_5080", "", false]]])
	p.undo()
	p.undo()
	p._redo.clear()


func line_of(lines: Array, door: String) -> Dictionary:
	for l: Dictionary in lines:
		if door == l.a or l.both and door == l.b:
			return l
	return {}


## Nobody leaves by a door that stays shut (RoomBook.stays_shut), but Link can arrive there.
func shut_doors() -> void:
	var p := ed.p
	p.begin("shut")
	var a := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var b := RoomBook.new_room(p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	RoomBook.connect_exits(p, a + "10", b + "20")
	RoomBook.set_exit(p, b, b + "10", {"goto": "OW"})
	var there := func() -> Array:
		return RoomMap.lines(p, "WestA", RoomMap.layout(p, "WestA")).filter(func(l: Dictionary) -> bool: return a + "10" in [l.a, l.b] or b + "10" == l.a).map(func(l: Dictionary) -> Array: return [l.a, l.b, l.both])
	eq("G4-03", "two doors that lead to each other", there.call(), [[a + "10", b + "20", true], [b + "10", "OW", false]])
	RoomBook.set_exit(p, a, a + "10", {"open": 0})
	eq("G4-03", "... one is shut: an arrow, from the open one to it", there.call(), [[b + "20", a + "10", false], [b + "10", "OW", false]])
	RoomBook.set_exit(p, b, b + "20", {"open": 0})
	RoomBook.set_exit(p, b, b + "10", {"open": 0})
	eq("G4-03", "... both are, and the one to the overworld: no way at all", there.call(), [[a + "10", "", false], [b + "10", "", false]])
	p.commit()
	p.undo()
	# two of the original that lead to each other
	var pair := func() -> Array:
		return RoomMap.lines(p, "PalcA", RoomMap.layout(p, "PalcA")).filter(func(l: Dictionary) -> bool: return "_PalcA_310" in [l.a, l.b]).map(func(l: Dictionary) -> Array: return [l.a, l.b, l.both])
	var other := str(RoomBook.find_exit(p, "_PalcA_310")[1].goto)
	eq("E2", "two doors of the original: one line for both", [pair.call().size(), pair.call()[0][2]], [1, true])
	RoomBook.set_exit(p, "_PalcA_3", "_PalcA_310", {"open": 0})
	eq("E2", "... the maker has shut one: an arrow, from the open one to it", pair.call(), [[other, "_PalcA_310", false]])
	p.undo()
	RoomBook.set_exit(p, "_PalcA_3", "_PalcA_310", {"open": 0, "goto": "_PalcA_580"})
	eq("F-1", "... that one leads on to a third room: who comes in by it goes on there", pair.call(), [[other, "_PalcA_310", false], ["_PalcA_310", "_PalcA_580", false]])
	p.undo()
	RoomBook.set_exit(p, "_PalcA_3", "_PalcA_310", {"open": 0, "goto": "_PalcA_580"})
	RoomBook.set_exit(p, other.left(-2), other, {"goto": "OW"})
	eq("F-1", "... and nobody comes in by it: no way", pair.call(), [["_PalcA_310", "", false]])
	p.undo()
	p.undo()
	p._redo.clear()


func odd_doors() -> void:
	var p := ed.p
	var lines := RoomMap.lines(p, "PalcA", RoomMap.layout(p, "PalcA"))
	var twice: Dictionary = lines.filter(func(l: Dictionary) -> bool: return l.both and l.a != l.b)[0]
	p.begin("odd")
	RoomBook.set_exit(p, twice.b.left(-2), twice.b, {"goto": null})
	var l := line_of(RoomMap.lines(p, "PalcA", RoomMap.layout(p, "PalcA")), twice.a)
	eq("MAP", "a door without a way of its own leads back: still one line for both", [l.a in [twice.a, twice.b], l.b in [twice.a, twice.b], l.both], [true, true, true])
	RoomBook.set_exit(p, twice.b.left(-2), twice.b, {"goto": twice.b})
	lines = RoomMap.lines(p, "PalcA", RoomMap.layout(p, "PalcA"))
	eq("MAP", "a door that leads to itself", [line_of(lines, twice.b).b, line_of(lines, twice.b).from == line_of(lines, twice.b).to], [twice.b, true])
	eq("MAP", "... and the other one only there, not back", [line_of(lines, twice.a).b, line_of(lines, twice.a).both], [twice.b, false])
	RoomBook.set_exit(p, twice.a.left(-2), twice.a, {"goto": "_PalcA_0F0F"})
	eq("MAP", "a door to one that is not there", line_of(RoomMap.lines(p, "PalcA", RoomMap.layout(p, "PalcA")), twice.a).b, "")
	RoomBook.set_exit(p, twice.a.left(-2), twice.a, {"goto": "_OvrwA_12"})
	eq("MAP", "a door to a place of the overworld", line_of(RoomMap.lines(p, "PalcA", RoomMap.layout(p, "PalcA")), twice.a).b, "OW")
	p.commit()
	p.undo()


# ------------------------------------------------------------------ the page
## A place of the map, in tiles, on the screen; it is moved into sight if it is not
func at(tiles: Vector2) -> Vector2:
	if not Rect2(Vector2.ZERO, map.sheet.size).grow(-40).has_point(map.px(tiles)):
		map._middle(tiles)
	return map.sheet.global_position + map.px(tiles)


func mid(room: String) -> Vector2:
	return at(Rect2(map.places[room]).get_center())


func twice(where: Vector2) -> void:
	await click(where)
	button(where, true, MOUSE_BUTTON_LEFT, true)
	button(where, false)
	await frames()


func opening() -> void:
	ed.open_room("_PalcA_3")
	await frames()
	await choose("Room", "Map of the adventure")
	eq("MAP", "the menu opens it in place of the rooms", [map.visible, ed._split.visible, ed.page_now() == map], [true, false, true])
	eq("MAP", "... with the area of the room that is open, and this room chosen", [map.area, map._list.get_item_text(map._list.selected), map.chosen], ["PalcA", "Palace 1", "_PalcA_3"])
	await frames(3)
	var room: Rect2 = map.box_of("_PalcA_3")
	eq("MAP", "... in the middle", room.get_center().distance_to(map.sheet.size / 2) < 3, true)
	eq("MAP", "it has the place of the window", [map.size.x > get_root().size.x - 40, map.sheet.size.y > 600, Rect2(Vector2.ZERO, get_root().size).encloses(map.get_global_rect())], [true, true, true])
	var m: PopupMenu = ed.menu.menus.Room
	m.about_to_popup.emit()
	eq("MAP", "the entry has a check mark now", m.is_item_checked(range(m.item_count).filter(func(i: int) -> bool: return m.get_item_text(i) == "Map of the adventure")[0]), true)
	map._list.item_selected.emit(map._areas.find("TownA"))
	eq("MAP", "another area from the list, all of it in sight", [map.area, map.places.size(), map.sheet.size.x >= RoomMap.bounds(map.places).size.x * map.zoom], ["TownA", 88, true])
	await press(KEY_ESCAPE)
	eq("MAP", "Esc brings the room back, the same one", [map.visible, ed._split.visible, ed.view.room], [false, true, "_PalcA_3"])


func keys() -> void:
	await press(KEY_M)
	eq("MAP", "M opens it, again at the room that is open", [map.visible, map.area, map.chosen], [true, "PalcA", "_PalcA_3"])
	await press(KEY_M)
	eq("MAP", "M again: the rooms", [map.visible, ed._split.visible], [false, true])
	await press(KEY_M, true)
	eq("MAP", "with Ctrl it does nothing", map.visible, false)
	ed.find_room()
	await frames()
	var e := InputEventKey.new()
	e.keycode = KEY_M
	e.unicode = 109
	e.pressed = true
	get_root().push_input(e)
	await frames()
	eq("MAP", "in a field that is being typed in it is a letter", [map.visible, ed._find.text], [false, "m"])
	ed._find.clear()
	ed._find.release_focus()
	ed._fill_rooms()
	await tab(0)
	button(on(Vector2i(10, 6)), true)
	ed.view._drag = "stroke"                   # as in the middle of drawing
	await press(KEY_M)
	eq("MAP", "nothing while the mouse has hold of something in the room", map.visible, false)
	ed.view._drag = ""
	button(on(Vector2i(10, 6)), false)
	await frames()
	ed.p.undo()
	ed.p._redo.clear()
	ed.open_values(0)
	await press(KEY_M)
	eq("MAP", "from another page", [map.visible, ed.values.visible], [true, false])


func moving() -> void:
	map.look_at_room("_PalcA_3")
	map.zoom = 2.0
	var where: Vector2 = map.sheet.global_position + Vector2(300, 200)
	var under: Vector2 = (Vector2(300, 200) - map.pan) / map.zoom
	await click(where, MOUSE_BUTTON_WHEEL_UP)
	eq("MAP", "the wheel: larger, around the mouse", [map.zoom, (map.px(under) - Vector2(300, 200)).length() < 2], [3.0, true])
	await click(where, MOUSE_BUTTON_WHEEL_DOWN)
	eq("MAP", "... and smaller", map.zoom, 2.0)
	var pan: Vector2 = map.pan
	await click(where, MOUSE_BUTTON_WHEEL_DOWN, true)
	eq("MAP", "... with Shift to the side", map.pan - pan, Vector2(-80, 0))
	pan = map.pan
	move(where)
	button(where, true, MOUSE_BUTTON_MIDDLE)
	move(where + Vector2(30, 40))
	button(where + Vector2(30, 40), false, MOUSE_BUTTON_MIDDLE)
	move(where + Vector2(90, 90))
	await frames()
	eq("MAP", "the middle button moves it, as long as it is held", map.pan - pan, Vector2(30, 40))
	button(where, true, MOUSE_BUTTON_MIDDLE)
	ed.chooser.ask("", [["a", "b"]], func(_to: String) -> void: pass)      # a window opens and gets the letting go
	await frames()
	ed.chooser.hide()
	await frames()
	pan = map.pan
	move_held(where + Vector2(20, 0), 0)
	move_held(where + Vector2(50, 0), 0)
	eq("E3", "let go while a window was there: the map stays where it is", [map._drag, map.pan - pan], ["", Vector2.ZERO])
	pan = map.pan
	await press(KEY_RIGHT)
	eq("MAP", "so do the arrows", map.pan - pan, Vector2(-64, 0))
	for i in 12:
		await click(where, MOUSE_BUTTON_WHEEL_DOWN)
	eq("MAP", "no smaller than the smallest", map.zoom, map.ZOOMS[0])
	map.zoom = 2.0
	map.look_at_room("_PalcA_3")


func choosing() -> void:
	var l: Dictionary = map.lines.filter(func(e: Dictionary) -> bool: return map._joins(e) and "_PalcA_3" in [map._room(e.a), map._room(e.b)])[0]
	var other: String = map._room(l.b if map._room(l.a) == "_PalcA_3" else l.a)
	await click(mid(other))
	eq("MAP", "a click chooses a room and leaves the map open", [map.chosen, map.visible, ed.view.room], [other, true, "_PalcA_3"])
	await click(map.sheet.global_position + map.box_of("_PalcA_3").position + Vector2(20, -8))
	eq("MAP", "... also one on its name", map.chosen, "_PalcA_3")
	eq("MAP", "beside the mouse stands the whole name", map.tip(map.box_of(other).get_center()), ed.room_title(other))
	var start := mid(other)
	button(start, true)
	button(start, false)
	await frames()
	button(start, true, MOUSE_BUTTON_LEFT, true)
	button(start, false)
	await frames()
	eq("MAP", "a double click opens the room", [map.visible, ed._split.visible, ed.view.room], [false, true, other])
	ed.back()
	eq("MAP", "... and \"Last room\" goes back", ed.view.room, "_PalcA_3")
	await press(KEY_M)


func labels() -> void:
	# a door of the west that leads into another area
	var found := ""
	for r: String in RoomBook.all(ed.p):
		for e: Dictionary in RoomBook.exits(ed.p, r):
			var to := RoomBook.find_exit(ed.p, str(e.get("goto")))
			if found == "" and not to.is_empty() and RoomBook.area_of(to[0]) != RoomBook.area_of(r):
				found = e.name
	var room := found.left(-2)
	ed.open_room(room)
	await press(KEY_M)
	await frames(3)
	var to_room: String = map._room(map.doors[found].to)
	var words: Array = map.labels().filter(func(w: Dictionary) -> bool: return w.door == found)
	eq("MAP", "a door that leads out of the area ends in a label with the name of the room", words.map(func(w: Dictionary) -> Array: return [w.text, w.to]), [[to_room, to_room]])
	eq("MAP", "... beside the room", map.box_of(room).intersects(words[0].box), false)
	var tip: String = map.tip(words[0].box.get_center())
	eq("MAP", "... and says where to", to_room in tip and "leads to" in tip, true)
	map._middle((words[0].box.get_center() - map.pan) / map.zoom)      # so the other room comes to stand under the mouse
	var middle: Vector2 = map.sheet.size / 2
	eq("MAP", "... also when it stands elsewhere", map.label_at(middle).get("door"), found)
	await twice(map.sheet.global_position + middle)
	eq("MAP", "a click on it changes the area; the second one of a double click opens nothing", [map.visible, map.area, map.chosen, map.room_at(middle)], [true, RoomBook.area_of(to_room), to_room, to_room])
	map.show_area("WestA", "_WestA_3")
	await frames()
	var ow: Array = map.labels().filter(func(w: Dictionary) -> bool: return w.text == "overworld")
	eq("MAP", "doors to the overworld say so", [ow.size() > 20, ow[0].to], [true, ""])
	var first: Dictionary = ow[0]
	at((first.box.get_center() - map.pan) / map.zoom)
	first = map.labels().filter(func(w: Dictionary) -> bool: return w.door == first.door)[0]
	await click(map.sheet.global_position + first.box.get_center())
	var world = ed.pages.overworld
	eq("MAP", "... a click there opens the overworld where Link comes out by this door", [world.visible, map.visible, world.view.marked.get("cell"), world.entrances.chosen().get("room")],
		[true, false, OWBook.tables(ed.p).landings[first.door][0], first.door.left(-2)])
	ed.open_page("map")
	map.show_area("WestA", "_WestA_3")
	await frames()
	# in the original doors of one room lead to each other as well
	var self_made := 0
	var over := 0
	for a: String in RoomBook.AREAS:
		map.show_area(a)
		map.zoom = 2.0
		var all: Array = map.labels()
		self_made += all.filter(func(w: Dictionary) -> bool: return w.text == "same room").size()
		over += all.filter(func(w: Dictionary) -> bool: return map.places.values().any(func(r: Rect2i) -> bool: return Rect2(map.px(r.position), r.size * map.zoom).intersects(w.box))).size()
		var n: int = map.lines.filter(func(l: Dictionary) -> bool: return not map._joins(l)).size()
		if all.size() < n:
			note("%s: %d labels for %d lines" % [a, all.size(), n])
		var one_way: Array = map.lines.filter(func(l: Dictionary) -> bool: return map._joins(l) and not l.both)
		if not one_way.is_empty():             # its arrow is drawn
			map._middle(one_way[0].to)
			await frames()
	eq("MAP", "doors that lead back into their own room", self_made > 20, true)
	eq("MAP", "no label lies on a room", over, 0)
	map.show_area("EastA", "_EastA_50")
	map.zoom = 2.0
	eq("MAP", "the words for a pit", [map.leads("_EastA_2A40"), map.leads("_EastA_5080")], ["The way out below of _EastA_2A leads to the way in from above of _EastA_50, but not back.", "Link only arrives at the way in from above of _EastA_50, from the way out below of _EastA_2A."])
	var above: Array = map.labels().filter(func(w: Dictionary) -> bool: return w.door in ["_EastA_A180", "_EastA_5480"]).map(func(w: Dictionary) -> Array: return [w.door, w.text, w.to])
	above.sort()
	eq("MAP", "... for one from the overworld and one from another area", above, [["_EastA_5480", "from _TownA_19", "_TownA_19"], ["_EastA_A180", "from overworld", ""]])
	var on_name := []
	for w: Dictionary in map.labels():
		if RoomMap.STEPS[RoomBook.way(map.doors[w.door].exit)] == Vector2i.UP and w.box.end.y > map.box_of(map._room(w.door)).position.y - 18:
			on_name.append(w.door)
	eq("MAP", "... above the name of the room, not on it", on_name, [])
	eq("MAP", "... and beside the mouse", map.leads("_EastA_A180"), "Link only arrives at the way in from above of _EastA_A1, from the overworld.")
	RoomBook.set_exit(ed.p, "_EastA_2A", "_EastA_2A40", {"goto": "_EastA_5640"})
	await frames()
	eq("MAP", "a way in from above that nothing leads to", [map.leads("_EastA_5080"), map.labels().filter(func(w: Dictionary) -> bool: return w.door == "_EastA_5080").map(func(w: Dictionary) -> String: return w.text)], ["Nobody arrives at the way in from above of _EastA_50.", ["from nowhere"]])
	ed.p.undo()
	ed.p._redo.clear()
	await frames()
	# a door that stays shut
	ed.p.begin("shut")
	var west := RoomBook.new_room(ed.p, "WestA", "_WestA_3", false, Vector2i(64, 32))
	var east := RoomBook.new_room(ed.p, "EastA", "_WestA_3", false, Vector2i(64, 32))
	RoomBook.connect_exits(ed.p, west + "10", east + "20")
	RoomBook.set_exit(ed.p, west, west + "20", {"goto": "OW", "open": 0})
	RoomBook.set_exit(ed.p, west, west + "10", {"open": 0})
	ed.p.commit()
	map.show_area("WestA", west)
	map.zoom = 2.0
	var words_of := func() -> Array:
		var out: Array = map.labels().filter(func(w: Dictionary) -> bool: return w.door in [west + "20", west + "10"]).map(func(w: Dictionary) -> Array: return [w.door.right(2), w.text])
		out.sort()
		return out
	eq("G4-03", "shut doors: one that somebody arrives at from another area, one to the overworld", words_of.call(), [["10", "from " + east], ["20", "shut"]])
	map.show_area("EastA", east)
	eq("F-1", "... the words for the open one", map.leads(east + "20"), "The left edge of %s leads to the right edge of %s, which is shut: only who came in by it gets out by it." % [east, west])
	ed.p.undo()
	ed.p._redo.clear()
	await frames()
	var other := str(RoomBook.find_exit(ed.p, "_PalcA_310")[1].goto)
	RoomBook.set_exit(ed.p, "_PalcA_3", "_PalcA_310", {"open": 0})
	await frames()
	eq("E2", "a door of the original that the maker has shut: the words", [map.leads("_PalcA_310"), map.leads(other)], ["The right edge of _PalcA_3 would lead to %s, but it is shut: only who came in by it gets out by it." % map.words(other),
		map._large(map.words(other)) + " leads to the right edge of _PalcA_3, which is shut: only who came in by it gets out by it."])
	ed.p.undo()
	RoomBook.set_exit(ed.p, "_WestA_3", "_WestA_310", {"open": 0})
	map.show_area("WestA", "_WestA_3")
	eq("F-1", "a shut edge to the overworld, by which he comes in from there", [map.leads("_WestA_310"), map._place_labels().filter(func(w: Dictionary) -> bool: return w.door == "_WestA_310").map(func(w: Dictionary) -> String: return w.text)],
		["The right edge of _WestA_3 would lead to the overworld, but it is shut: only who came in by it gets out by it.", ["overworld"]])
	ed.p.undo()
	ed.p._redo.clear()
	await frames()
	map.show_area("EastA", "_EastA_50")
	# words on each other, and words on a way that ends at the same door: the way would seem to lead to what they say
	var on_words := []
	var on_way := []
	var beside := []
	for a: String in RoomBook.AREAS:
		map.show_area(a)
		for z: float in [1.0, 2.0]:
			map.zoom = z
			var there: Array = map.labels()
			for i in there.size():
				for j in i:
					if there[i].box.intersects(there[j].box):
						on_words.append([z, there[j].door, there[i].door])
				for l: Dictionary in map.lines:
					if map._joins(l) and map._room(there[i].door) in [map._room(l.a), map._room(l.b)] and range(0, 1001).any(func(k: int) -> bool: return there[i].box.has_point(map.px(l.from.lerp(l.to, k / 1000.0)))):
						(on_way if there[i].door in [l.a, l.b] else beside).append([z, l.a, there[i].door])
	eq("MAP", "no words lie on others", on_words, [])
	eq("MAP", "... nor on a way that ends at their door", on_way, [])
	# at two doors the next free place is too far away: a room with ways on all sides, and a door between others
	eq("MAP", "... nor on those of the doors beside it, but for two", beside, [[2.0, "_WestA_3B10", "_WestA_0000"], [2.0, "_TownA_1004", "_TownA_1005"]])
	# a room is a room to its last pixel; the name of the one below it reaches as far up when they are small
	var wrong := []
	for a: String in RoomBook.AREAS:
		map.show_area(a)
		map.zoom = 0.5
		for r: String in map.places:
			var box: Rect2 = map.box_of(r)
			for y: float in [box.position.y + 1, box.end.y - 1]:
				if map.room_at(Vector2(box.get_center().x, y)) != r:
					wrong.append(r)
	eq("MAP", "at a small zoom each room is the one that is clicked, from its first pixel to its last", wrong, [])
	map.show_area("PalcA", "_PalcA_3")
	map.zoom = 2.0
	map.look_at_room("_PalcA_3")
	await frames()


## Two doors that stand far enough from others, in rooms that are not connected to each other
func dragging() -> void:
	var p := ed.p
	map.zoom = 1.0
	map.fit()
	map.zoom = 1.0
	map._middle(Rect2(RoomMap.bounds(map.places)).get_center())
	await frames()
	var seen: Array = map.marks.keys().filter(func(n: String) -> bool: return Rect2(Vector2.ZERO, map.sheet.size).grow(-10).has_point(map.px(map.marks[n])) and map.door_at(map.px(map.marks[n])) == n)
	var a := ""
	var b := ""
	for n: String in seen:
		for m: String in seen:
			var both: bool = map.doors.has(map.doors[n].to) and map.doors.has(map.doors[m].to) and map.doors[map.doors[n].to].to == n
			if a == "" and both and map._room(n) != map._room(m) and map.can_join(n, m) and map.doors[n].to != n:
				a = n
				b = m
	eq("MAP", "two doors to connect", a != "" and b != "", true)
	var goto := func(n: String) -> Variant: return RoomBook.find_exit(p, n)[1].get("goto")
	var before := [goto.call(a), goto.call(b)]
	var from: Vector2 = map.sheet.global_position + map.px(map.marks[a])
	var to: Vector2 = map.sheet.global_position + map.px(map.marks[b])
	move(from)
	button(from, true)
	await frames()
	eq("MAP", "a press on a door says where it leads", ed._status.text.begins_with(map.leads(a)), true)
	eq("MAP", "all others can be connected with it, but not itself and not the one it is connected with", [map.can_join(a, b), map.can_join(a, a), map.can_join(a, map.doors[a].to)], [true, false, false])
	var free: Vector2 = from + Vector2(0, -30)
	move(free)
	move(to)
	await frames()
	eq("MAP", "over the other door: what letting go would do, and what it cuts", [map._to, ed._status.text == map.would(a, b), map.words(a) in ed._status.text, map.words(b) in ed._status.text, map.words(map.doors[a].to) in ed._status.text], [b, true, true, true, true])
	note(ed._status.text)
	eq("MAP", "... in one line of a window 1440 wide", ed._status.get_theme_default_font().get_string_size(ed._status.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x < ed._status.size.x, true)
	eq("MAP", "... and nothing is done yet", p.can_undo(), false)
	await press(KEY_ESCAPE)
	button(to, false)
	await frames()
	eq("MAP", "Esc lets go of it and leaves the map open", [map.visible, p.can_undo()], [true, false])
	var old: String = map.doors[a].to
	await drag(from, to)
	eq("MAP", "a drag from door to door connects both", [goto.call(a), goto.call(b)], [b, a])
	note(ed._status.text)
	eq("MAP", "... also in one line", ed._status.get_theme_default_font().get_string_size(ed._status.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x < ed._status.size.x, true)
	eq("MAP", "... the line at the bottom says so, and what still leads there", ["are connected" in ed._status.text, map.words(old).trim_prefix("the ") in ed._status.text and "still lead" in ed._status.text], [true, true])
	await frames(3)
	eq("MAP", "... there is one line for them on the map", line_of(map.lines, a).both and b in [line_of(map.lines, a).a, line_of(map.lines, a).b], true)
	eq("MAP", "... both rooms are green", [map.mine.has(map._room(a)), map.mine.has(map._room(b))], [true, true])
	await press(KEY_Z, true)
	eq("MAP", "one step of undo takes it back, and the map is still open", [[goto.call(a), goto.call(b)], p.can_undo(), map.visible, map.mine.size()], [before, false, true, 0])
	eq("MAP", "... with the lines as before", line_of(map.lines, a).both and old in [line_of(map.lines, a).a, line_of(map.lines, a).b], true)
	map.zoom = 2.0
	at(map.marks[a])
	from = at(map.marks[a])
	await drag(from, from + Vector2(25, 40))
	eq("MAP", "let go beside a door: nothing", p.can_undo(), false)
	var c: String = map.doors[a].to
	map.zoom = 1.0
	at(map.marks[a])
	await drag(map.sheet.global_position + map.px(map.marks[a]), map.sheet.global_position + map.px(map.marks[c]))
	eq("MAP", "let go at the door it is connected with: nothing", p.can_undo(), false)
	map.zoom = 2.0


## A click whose hand shakes is still a click, also between two doors that are close together.
func shaky_clicks() -> void:
	var tried := 0
	var done := []
	var not_chosen := []
	for a: String in ["PalcA", "TownA", "PalcG"]:
		map.show_area(a)
		map.zoom = 0.5
		for n: String in map.marks:
			for m: String in map.marks:
				var apart: Vector2 = (map.marks[m] - map.marks[n]) * map.zoom
				if tried >= 12 or n >= m or not map.can_join(n, m) or apart.length() < 3 or apart.length() > 17:
					continue
				map._middle((map.marks[n] + map.marks[m]) / 2)
				var middle: Vector2 = map.sheet.global_position + (map.px(map.marks[n]) + map.px(map.marks[m])) / 2
				var step := apart.normalized()
				if [map.door_at(middle - step - map.sheet.global_position), map.door_at(middle + step * 3 - map.sheet.global_position)] != [n, m]:
					continue
				tried += 1
				map.chosen = ""
				move(middle - step)
				button(middle - step, true)
				move(middle + step)
				move(middle + step * 3)
				button(middle + step * 3, false)
				await frames()
				if ed.p.can_undo():
					done.append([n, m])
					ed.p.undo()
					await frames()
				if map.chosen != map._room(n):
					not_chosen.append(n)
	eq("MAP", "a click beside two doors that moves by 4 pixels connects nothing, it chooses the room (%d places)" % tried, [tried > 5, done, not_chosen], [true, [], []])
	ed.p._redo.clear()
	map.show_area("PalcA", "_PalcA_3")
	map.zoom = 2.0
	var at_door := at(map.marks[map.marks.keys()[0]])
	move(at_door)
	button(at_door, true)
	move(at_door + Vector2(5, 5))
	eq("MAP", "seven pixels: no drag yet", map._drag != "door", true)
	move(at_door + Vector2(6, 6))
	eq("MAP", "more than eight: now it is one", map._drag, "door")
	move(at_door + Vector2(2, 2))
	eq("MAP", "... and stays one", map._drag, "door")
	button(at_door + Vector2(2, 2), false)
	await frames()


## What the sentences say of a way to the overworld, and of a door that led back only because another one leads to it
func cut_ways() -> void:
	var p := ed.p
	map.show_area("PalcA", "_PalcA_3")
	var out: String = map.doors.keys().filter(func(n: String) -> bool: return map.marks.has(n) and map.doors[n].to == "OW")[0]
	var l: Dictionary = map.lines.filter(func(e: Dictionary) -> bool: return e.both and map._joins(e) and RoomBook.way(map.doors[e.a].exit) == RoomBook.Way.RIGHT)[0]
	eq("MAP", "a way to the overworld is cut: it says so", "the overworld" in map.would(out, l.a) and map.words(l.b) in map.would(out, l.a), true)
	map.join(out, l.a)
	await frames()
	eq("MAP", "... and it is", [leads_to(out), leads_to(l.a), map.words(l.b).trim_prefix("the ") + " still leads there" in ed._status.text, "nowhere" in ed._status.text], [l.a, out, true, false])
	p.undo()
	RoomBook.set_exit(p, l.b.left(-2), l.b, {"goto": null})
	await frames()
	eq("MAP", "a door without a way of its own leads back", map.doors[l.b].to, l.a)
	eq("MAP", "... before letting go it is said that it will not any more", map.words(l.b) + " (leads nowhere then)" in map.would(out, l.a), true)
	map.join(out, l.a)
	await frames()
	eq("MAP", "... and afterwards that it does not", [map.doors[l.b].to, map._large(map.words(l.b)) + " leads nowhere now." in ed._status.text, "still" in ed._status.text], ["", true, false])
	p.undo()
	p.undo()
	p._redo.clear()
	await frames()
	# the longest sentences: both ways are cut, and one of them was the only one of a door
	var font: Font = ed._status.get_theme_default_font()
	var longest := ["", 0.0]
	for a: String in ["EastA", "PalcH"]:
		map.show_area(a)
		for n: String in map.marks:
			if map.doors[n].exit.get("goto") == null and map.doors.has(map.doors[n].to):
				for m: String in map.marks:
					if map.can_join(map.doors[n].to, m) and m != n:
						var t: String = map.would(map.doors[n].to, m)
						var long := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, ed._status.get_theme_font_size("font_size")).x
						longest = [t, long] if long > longest[1] else longest
	eq("MAP", "the longest of them fits the line at the bottom: %s" % longest[0], ["nowhere" in longest[0], longest[1] <= ed._status.size.x], [true, true])
	map.show_area("PalcA", "_PalcA_3")
	# the pit goes somewhere else: nobody left by the way in from above, so it is not said to lead anywhere
	var pit := "_PalcA_E40"
	eq("MAP", "from a way in from above no way is cut", map.words(pit) in map.would(out, "_PalcA_580"), false)
	map.join(out, pit)
	await frames()
	eq("MAP", "... and none is left", "still" in ed._status.text, false)
	p.undo()
	p._redo.clear()
	await frames()


## Ctrl+Z, or a file from outside, while a door is held: what was said is not true any more.
func changed_while_held() -> void:
	map.show_area("PalcA", "_PalcA_3")
	map.zoom = 1.0
	map._middle(Rect2(RoomMap.bounds(map.places)).get_center())
	await frames()
	var l: Dictionary = map.lines.filter(func(e: Dictionary) -> bool: return e.both and map._joins(e))[0]
	var other: String = map.marks.keys().filter(func(n: String) -> bool: return map.can_join(l.a, n) and map.marks[n].distance_to(map.marks[l.a]) > 60 and map.door_at(map.px(map.marks[n])) == n)[0]
	var from: Vector2 = map.sheet.global_position + map.px(map.marks[l.a])
	var to: Vector2 = map.sheet.global_position + map.px(map.marks[other])
	move(from)
	button(from, true)
	move(from + Vector2(0, 20))
	move(to)
	await frames()
	var held := [map._door, map._to]
	ed.p.put(ModProject.MOD, ["author"], "x")
	await frames()
	button(to, false)
	await frames()
	eq("MAP", "the adventure changes while a door is held: it is let go, and nothing is connected", [held, map._door, leads_to(l.a)], [[l.a, other], "", l.b])
	ed.p.undo()
	eq("MAP", "... there is no step for it", ed.p.can_undo(), false)
	ed.p._redo.clear()


## A new connection moves rooms; the one that is looked at stays under the eyes.
func undone_while_open() -> void:
	map.show_area("PalcA", "_PalcA_3")
	await frames()
	var was: Vector2 = map.box_of("_PalcA_3").position
	var before: Vector2i = map.places["_PalcA_3"].position
	for other: String in map.places.keys():    # the first room without whose doors it stands somewhere else
		ed.p.begin("cut")
		for e: Dictionary in RoomBook.exits(ed.p, other):
			RoomBook.set_exit(ed.p, other, e.name, {"goto": "OW"})
		ed.p.commit()
		if RoomMap.layout(ed.p, "PalcA")["_PalcA_3"].position != before:
			break
		ed.p.undo()
	await frames(3)
	eq("MAP", "the rooms stand otherwise, on the screen the chosen one is where it was", [map.places == RoomMap.layout(ed.p, "PalcA"), map.places["_PalcA_3"].position != before, map.box_of("_PalcA_3").position.distance_to(was) < 2], [true, true, true])
	ed.p.undo()
	await frames(3)
	eq("MAP", "... also when it is taken back", [map.places == RoomMap.layout(ed.p, "PalcA"), map.box_of("_PalcA_3").position.distance_to(was) < 2], [true, true])
	var n := RoomBook.new_room(ed.p, "PalcA", "_PalcA_3", true)
	await frames(3)
	eq("MAP", "a new room is on it", map.places.has(n), true)
	await click(mid(n))
	ed.p.undo()
	await frames(3)
	eq("MAP", "... and gone again, though it was chosen", [map.places.has(n), map.chosen], [false, ""])
	ed.p.put(RoomBook.ROOMS, ["rooms", "_Other_1"], {"tile": "PalcA_001", "exits": []})
	await frames(3)
	map.show_area("Other")
	await frames()
	eq("MAP", "an area made by hand", [map.area, map.places.keys()], ["Other", ["_Other_1"]])
	ed.p.undo()
	await frames(3)
	eq("MAP", "... taken back while it is shown: the area of the open room", [map.area, map._list.get_item_text(map._list.selected), map.chosen, map.box_of(ed.view.room).get_center().distance_to(map.sheet.size / 2) < 3], [RoomBook.area_of(ed.view.room), RoomBook.AREAS[RoomBook.area_of(ed.view.room)], ed.view.room, true])


func how_they_look() -> void:
	map.show_area("PalcA", "_PalcA_3")
	map.zoom = 2.0
	map.looks.clear()
	map.look_at_room("_PalcA_3")
	await frames(40)
	var seen: Array = map._seen()
	eq("MAP", "the rooms on the screen are drawn, those off it are not", [seen.size() > 3, seen.all(func(r: String) -> bool: return map.looks.has(map.look_of[r])), map.looks.size() < map.places.size()], [true, true, true])
	var pic: Image = map.looks[map.look_of["_PalcA_3"]].walls.get_image()
	var m := RoomBook.map(ed.p, "_PalcA_3")
	var walls := RoomBook.walls_of(m)
	var off := 0
	for i in walls.size():
		if (pic.get_pixel(i % int(m.width), i / int(m.width)).a > 0) != (walls[i] != 0):
			off += 1
	eq("MAP", "... with their walls, a point for a tile", [pic.get_size(), off], [Vector2i(int(m.width), int(m.height)), 0])
	eq("MAP", "without a screen there is no picture, and it is asked for once", [await Snapshot.take(map, ed.p, "_PalcA_3", 0.5), seen.all(func(r: String) -> bool: return map.looks[map.look_of[r]].get("picture", 1) == null), map.is_processing()], [null, true, false])
	eq("MAP", "to look at them reads no map into the adventure", ed.p._now.keys().filter(func(k: String) -> bool: return ModFiles.is_map(k)).size() < 25, true)
	var path := RoomBook.map_path(RoomBook.tile(ed.p, "_PalcA_3"))
	var old: Dictionary = map.looks[map.look_of["_PalcA_3"]]
	var layer := RoomBook.walls_layer(m)
	ed.p.put(path, ["layers", layer, "data", 5 * int(m.width) + 9], 0 if walls[5 * int(m.width) + 9] != 0 else int(m.tilesets[0].firstgid) + 1)
	await frames(6)
	eq("MAP", "a room that is changed is drawn anew", [is_same(map.looks[map.look_of["_PalcA_3"]], old), map.mine.keys()], [false, ["_PalcA_3"]])
	ed.p.undo()
	map.show_area("PalcB")
	await frames(20)
	eq("MAP", "another area: nothing of the first one is kept", map.looks.keys().filter(func(k: Array) -> bool: return not k in map.look_of.values()), [])
	ed.p.put(RoomBook.ROOMS, ["rooms", "_PalcB_1", "tile"], "PalcB_999")
	map.show_area("PalcB", "_PalcB_1")
	await frames(6)
	eq("MAP", "a room without its map is there all the same, and says so", "missing" in map.tip(map.box_of("_PalcB_1").get_center()), true)
	ed.p.undo()


## Tiled writes a map that was not opened in the editor: ModProject does not watch that file.
func changed_outside() -> void:
	map.show_area("PalcA", "_PalcA_6")
	map.zoom = 2.0
	map.look_at_room("_PalcA_6")
	await frames(10)
	var path := RoomBook.map_path(RoomBook.tile(ed.p, "_PalcA_6"))
	eq("MAP", "a map that the editor has not opened", ed.p._now.has(path), false)
	var old: Dictionary = map.looks[map.look_of["_PalcA_6"]]
	var m: Dictionary = built_in(path)
	var file := ed.p.file_of(path)
	DirAccess.make_dir_recursive_absolute(file.get_base_dir())
	var f := FileAccess.open(file, FileAccess.WRITE)
	f.store_string(JSON.stringify(RoomBook.resized(m, int(m.width) + 32, int(m.height))))
	f.close()
	await frames(10)
	get_root().propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await frames(10)
	var pic: Texture2D = map.looks[map.look_of["_PalcA_6"]].walls
	eq("MAP", "written by another program: drawn anew when the window has the focus again, in its new size", [is_same(map.looks[map.look_of["_PalcA_6"]], old), pic.get_width(), map.places["_PalcA_6"].size.x], [false, int(m.width) + 32, int(m.width) + 32])
	DirAccess.remove_absolute(file)
	await press(KEY_M)
	await press(KEY_M)
	map.show_area("PalcA", "_PalcA_6")
	await frames(10)
	eq("MAP", "... also when the map was closed meanwhile", map.looks[map.look_of["_PalcA_6"]].walls.get_width(), int(m.width))


# ------------------------------------------------------------------ worked out a second time, for comparison
## [[room, door, room behind it, door there], ...] in this area for the doors of one kind
func behind(area: String, way: int) -> Array:
	var out := []
	for r: String in RoomBook.all(ed.p):
		if RoomBook.area_of(r) != area:
			continue
		for e: Dictionary in RoomBook.exits(ed.p, r):
			if RoomBook.way(e) != way:
				continue
			var to = e.get("goto")
			if to == null:
				to = RoomBook.way_back(ed.p, e.name)
			var at := RoomBook.find_exit(ed.p, str(to))
			if not at.is_empty() and at[0] != r and RoomBook.area_of(at[0]) == area:
				out.append([r, e, at[0], at[1]])
	return out


## [how many of them stand to the right, how many there are]
func right_edges(area: String, places: Dictionary) -> Array:
	var all := behind(area, RoomBook.Way.RIGHT)
	return [all.filter(func(l: Array) -> bool: return places[l[2]].position.x >= places[l[0]].end.x).size(), all.size()]


func neighbours(area: String, room: String) -> Array:
	var out := []
	for w: int in RoomBook.Way.values():
		for l: Array in _behind(area, w):
			if l[0] == room:
				out.append(l[2])
			elif l[2] == room:
				out.append(l[0])
	return out


var _known := {}


func _behind(area: String, way: int) -> Array:
	if not _known.has([area, way]):
		_known[[area, way]] = behind(area, way)
	return _known[[area, way]]


func touching(places: Dictionary) -> Array:
	var out := []
	var rooms := places.keys()
	for i in rooms.size():
		for j in i:
			if places[rooms[i]].grow(1).intersects(places[rooms[j]]):
				out.append([rooms[j], rooms[i]])
	return out


func same_map(a: Dictionary, b: Dictionary) -> bool:
	return a == b and a.keys() == b.keys()


func bounds(places: Dictionary) -> Rect2i:
	var out: Rect2i = places.values()[0]
	for r: Rect2i in places.values():
		out = out.merge(r)
	return out
