extends "res://tests/sweep/pass2/editor_values.gd"
## View, "Jump reach of Link"

const OFF := Vector2i(-1, -1)
var part                                       # editor/more/reach.gd


func run() -> void:
	await fresh()
	ed.open_room("_PalcA_3")
	await frames()
	part = ed.more.get("reach")
	eq("REACH", "the part is there, and off", [part != null, part.at if part != null else null], [true, OFF])
	if part != null:
		await as_ordered()
		await in_walls()
		await without_ground()
		await at_the_edge()
		await ground_changes()
		await other_sizes()
		await when_it_works()
		await deep_water()
	await done()


func as_ordered() -> void:
	await choose("View", "Jump reach of Link...")
	eq("REACH", "it waits for a click", ed.view.pick.is_valid(), true)
	await click(on(Vector2i(10, 10)))
	var m := ed.view.map()
	var walls := RoomBook.walls_of(m)
	eq("REACH", "he stands on the ground below the click", [walls[part.at.y * int(m.width) + part.at.x] != 0, walls[(part.at.y - 1) * int(m.width) + part.at.x]], [true, 0])
	await frames(3)
	var plain: int = part.one.size()
	eq("REACH", "places are found", plain > 2, true)
	eq("REACH", "... the ones of one jump", same(part.one, JumpReach.next(walls, ed.view._size, part.at)), true)
	var arcs: Array = part.paths.map(func(e: Array) -> Array: return [e[0][0], e[0][20] - e[0][0], e[1]])
	var foot := Vector2(part.at.x * 8 + 4, part.at.y * 8)
	eq("REACH", "a line to each side with a run-up and without", arcs, [[foot, JumpReach.arc(true, -1, 60, false)[19], true], [foot, JumpReach.arc(false, -1, 60, false)[19], false],
		[foot, JumpReach.arc(true, 1, 60, false)[19], true], [foot, JumpReach.arc(false, 1, 60, false)[19], false]])
	var top := highest()
	await choose("View", "... with the spell JUMP")
	await frames(3)
	eq("REACH", "with the spell not fewer", part.one.size() >= plain, true)
	eq("REACH", "... and the lines are higher", highest() < top, true)
	await choose("View", "... with the spell JUMP")
	await frames(3)
	eq("REACH", "without it as before", [part.one.size(), highest()], [plain, top])
	var before: Array = part.one.duplicate()
	ed.open_room("_WestA_3")
	await frames(3)
	eq("REACH", "another room: nothing is drawn, nothing is changed", [part.room, ed.p.unsaved()], ["_PalcA_3", false])
	eq("REACH", "... and nothing is worked out for it", same(part.one, before), true)
	var view_menu: PopupMenu = ed.menu.menus.View
	var entry := range(view_menu.item_count).filter(func(i: int) -> bool: return view_menu.get_item_text(i) == "Jump reach of Link...")[0] as int
	view_menu.about_to_popup.emit()
	eq("REACH", "... so the entry has no check mark there", view_menu.is_item_checked(entry), false)
	ed.open_room("_PalcA_3")
	await frames(3)
	view_menu.about_to_popup.emit()
	eq("REACH", "back in the first room it is there again", view_menu.is_item_checked(entry), true)
	ed.open_room("_WestA_3")
	await frames(3)
	await choose("View", "Jump reach of Link...")
	eq("REACH", "in the other room the entry asks for a place there", [ed.view.pick.is_valid(), part.at], [true, OFF])
	ed.view.pick = Callable()
	ed.open_room("_PalcA_3")
	await put(on(Vector2i(10, 10)))
	eq("REACH", "a place again", part.at != OFF, true)
	await choose("View", "Jump reach of Link...")
	eq("REACH", "the same entry takes it away", part.at, OFF)


## A click where he cannot be: the nearest place where he can
func in_walls() -> void:
	ed.open_room("_PalcA_3")
	await put(px(Vector2(88, 17 * 8)))
	eq("REACH", "a click into the ground means its top", part.at, Vector2i(10, 15))
	await put(px(Vector2(88, 7 * 8)))
	eq("REACH", "a click into the ceiling: the ground below it", part.at, Vector2i(10, 15))
	await put(px(Vector2(64 * 8, 22 * 8)))     # columns 63 and 64, the wall begins at 64
	eq("REACH", "half in a wall: he stands beside it", part.at, Vector2i(62, 27))
	await put(px(Vector2(36 * 8, 16 * 8)))     # columns 35 and 36, the ground ends with 35
	eq("REACH", "half in the ground, one tile deep: he stands on it", part.at, Vector2i(35, 15))
	var foot := Vector2(35 * 8 + 4, 15 * 8)
	eq("REACH", "... at the edge: the lines to the right begin on its last pixel, the one to the left where he stands",
		part.paths.map(func(e: Array) -> Array: return [e[0][0] - foot, e[0][1] - foot, e[0][2] - e[0][1], e[1]]),
		[[Vector2.ZERO, JumpReach.arc(false, -1, 60, false)[0], JumpReach.arc(false, -1, 60, false)[1] - JumpReach.arc(false, -1, 60, false)[0], false],
		[Vector2.ZERO, Vector2(7, 0), JumpReach.arc(true, 1, 60, false)[0], true], [Vector2.ZERO, Vector2(7, 0), JumpReach.arc(false, 1, 60, false)[0], false]])
	await put(px(Vector2(37 * 8, 14 * 8)))     # columns 36 and 37: beside the edge
	eq("REACH", "beside the edge he falls", part.at, Vector2i(36, 19))
	eq("REACH", "one foot is enough", JumpReach.ground_at(ed.view._walls, ed.view._size, Vector2i(45, 20)), Vector2i(45, 22))


func without_ground() -> void:
	await tab(0)
	ed.open_room("_WestA_3")
	var v := ed.view
	v.layer = RoomBook.walls_layer(v.map())
	v.brush = {"w": 1, "h": 1, "parts": {-1: [[RoomBook.MARKER, 1, 0]]}}
	await take_away()
	await choose("View", "Jump reach of Link...")
	await click(on(Vector2i(80, 28)))
	await frames(3)
	eq("REACH", "no ground below the click: he is nowhere", [part.at, ed._status.text.begins_with("There is no ground")], [OFF, true])
	eq("REACH", "... and the next click is his as well, it draws nothing", v.pick.is_valid(), true)
	await click(on(Vector2i(80, 12)))
	eq("REACH", "... which finds some", [part.at, v.pick.is_valid(), ed.p.unsaved()], [Vector2i(80, 24), false, false])
	await take_away()
	await choose("View", "Jump reach of Link...")
	await press(KEY_ESCAPE)
	eq("REACH", "Esc: no question, no place", [v.pick.is_valid(), part.at], [false, OFF])
	await choose("View", "Jump reach of Link...")
	ed.open_room("_PalcA_3")
	await click(on(Vector2i(10, 10)))
	eq("REACH", "asked in one room, answered in another: that one counts", [part.room, part.at], ["_PalcA_3", Vector2i(10, 15)])


func at_the_edge() -> void:
	ed.open_room("_WestA_3")
	await put(px(Vector2(0, 15 * 8)))
	eq("REACH", "at the left edge of the room", [part.at, part.one.has(Vector2i(1, 20))], [Vector2i(0, 20), true])
	await put(px(Vector2(128 * 8, 20 * 8)))
	eq("REACH", "... and at the right one", [part.at, part.one.has(Vector2i(126, 24))], [Vector2i(127, 24), true])
	await put(px(Vector2(81 * 8, 0)) - Vector2(0, 4) * ed.view.zoom)
	eq("REACH", "a click above the room: the ground below", part.at, Vector2i(80, 24))


## The ground under him goes and comes back
func ground_changes() -> void:
	ed.open_room("_PalcA_3")
	await put(px(Vector2(47 * 8, 22 * 8)))
	eq("REACH", "he stands on a platform", [part.at, part.stands], [Vector2i(46, 22), Vector2i(46, 22)])
	var before: Array = part.one
	await walls_to(Rect2i(46, 22, 2, 1), 0)
	eq("REACH", "it is taken away: he falls", [part.at, part.stands, part.one.is_empty()], [Vector2i(46, 22), Vector2i(46, 27), false])
	eq("REACH", "... and the places are those from there", same(part.one, JumpReach.next(RoomBook.walls_of(ed.view.map()), ed.view._size, Vector2i(46, 27))), true)
	await press(KEY_Z, true)
	eq("REACH", "it is there again: so is he", [part.stands, same(part.one, before)], [Vector2i(46, 22), true])
	await walls_to(Rect2i(0, 22, 128, 10), 0)
	eq("REACH", "no ground at all: no places, no lines, no fault", [part.at, part.stands, part.one.size(), part.paths.size()], [Vector2i(46, 22), OFF, 0, 0])
	await press(KEY_Z, true)
	eq("REACH", "... and back", [part.stands, same(part.one, before)], [Vector2i(46, 22), true])
	await walls_to(Rect2i(47, 22, 1, 1), 0)
	await walls_to(Rect2i(44, 22, 1, 1), 0)
	eq("REACH", "a post of one tile: no line for a run-up, he has no room for it", part.paths.map(func(e: Array) -> bool: return e[1]), [false, false])
	await press(KEY_Z, true)
	await press(KEY_Z, true)


func other_sizes() -> void:
	ed.open_room("_WestA_3")
	await put(px(Vector2(101 * 8, 20 * 8)))
	eq("REACH", "a place far to the right", part.at.x, 100)
	var at: Vector2i = part.at
	var before: Array = part.one
	await tab(3)
	var size := func(w: int, h: int) -> void: (ed._panels[3] as RoomPanel)._resize(w, h)
	size.call(128, 64)
	await frames(3)
	eq("REACH", "a higher room: he moves along with the ground", [part.at, part.stands, same(part.one, before.map(func(c: Vector2i) -> Vector2i: return c + Vector2i(0, 32)))], [at + Vector2i(0, 32), at + Vector2i(0, 32), true])
	await press(KEY_Z, true)
	await frames(3)
	eq("REACH", "... and back", [part.at, part.stands, same(part.one, before)], [at, at, true])
	size.call(64, 32)
	await frames(3)
	eq("REACH", "a room so narrow that his place is gone: nothing is shown", [part.stands, part.one.size(), part.paths.size()], [OFF, 0, 0])
	await press(KEY_Z, true)
	await frames(3)
	eq("REACH", "... and back", [part.stands, same(part.one, before)], [at, true])
	await tab(0)


## It is worked out again only when it has to be.
func when_it_works() -> void:
	var v := ed.view
	ed.open_room("_PalcA_3")
	await put(px(Vector2(88, 13 * 8)))
	var right: Array = part.one.duplicate()
	part.one.clear()                           # stays empty as long as nothing is worked out
	for z: float in RoomView.ZOOMS:
		v.set_zoom(z, v.size / 2)
		await frames(3)
	v.set_zoom(2.0, v.size / 2)
	move(on(Vector2i(12, 12)))
	ed.show_what("show_grid", not v.show_grid)
	await frames(3)
	eq("REACH", "larger, smaller, the mouse, the grid: nothing is worked out", part.one.size(), 0)
	ed.show_what("show_grid", not v.show_grid)
	v.layer = RoomBook.walls_layer(v.map())
	v.tool = RoomView.Tool.PAINT
	v.brush = {"w": 1, "h": 1, "parts": {-1: [[RoomBook.MARKER, 1, 0]]}}
	part._again = Time.get_ticks_usec() + 1000000000
	move(on(Vector2i(13, 14)))
	button(on(Vector2i(13, 14)), true)
	move(on(Vector2i(13, 11)))
	await frames(3)
	eq("REACH", "while a wall is drawn it does not get in the way", [v._drag, v._walls[11 * 128 + 13], part.one.size()], ["stroke", 1, 0])
	part._again = 0
	v.over.queue_redraw()
	await frames(3)
	var held: Array = part.one.duplicate()
	eq("REACH", "... but follows when there is time", [held.is_empty(), same(held, right)], [false, false])
	part.one.clear()
	part._again = Time.get_ticks_usec() + 1000000000
	move(on(Vector2i(13, 9)))
	button(on(Vector2i(13, 9)), false)
	await frames(3)
	eq("REACH", "let go: it is as the walls are now", [part.one.is_empty(), same(part.one, JumpReach.next(RoomBook.walls_of(v.map()), v._size, part.at))], [false, true])
	var beyond := func(c: Vector2i) -> bool: return c.x > 13
	eq("REACH", "... no place beyond the new wall, where there were some", [right.any(beyond), part.one.any(beyond)], [true, false])
	await press(KEY_Z, true)
	await frames(3)
	eq("REACH", "taken back: as before", [same(part.one, right), ed.p.can_undo()], [true, false])


## He drowns in deep water as soon as the middle of his feet is in it (player.gd _update_1c), and the boots change nothing
## in a room. Ground below it carries him as long as he does not leave it.
func deep_water() -> void:
	const W := "G3-07"
	const MIDDLE := 4 + 3                      # of his feet, from the left edge of the tile left of the middle of a place
	var v := ed.view
	ed.open_room("_PalcA_3")
	await take_away()
	await put(px(Vector2(88, 13 * 8)))         # the ground is row 15, from column 1 to 35
	var dry: Array = part.one.duplicate()
	var line: String = ed._status.text
	var dry_lines: Array = part.paths.duplicate(true)
	var pond := Rect2i(14, 13, 8, 2)
	var in_it := func(c: Vector2i) -> bool: return pond.has_point(Vector2i((c.x * 8 - 4 + 7) / 8, c.y - 1))
	eq(W, "(without water he gets there)", [part.at, dry.any(in_it)], [Vector2i(10, 15), true])
	var pic: Array = [v._banks[0][1], 17, 0]
	var water := func(name: String, r: Rect2i) -> int:
		var m := v.map()
		var l := RoomBook.new_layer(m, name)
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				l.data[y * int(m.width) + x] = RoomBook.raw(ed.p, v.path(), pic)
		var list: Array = m.layers.duplicate()
		list.append(l)
		ed.p.put(v.path(), ["layers"], list)
		return list.size() - 1
	water.call("FG0403, LIQUID_02 DIR_01 SPEED_04", pond)
	await frames(3)
	eq(W, "shallow water does nothing to him", same(part.one, dry), true)
	await press(KEY_Z, true)
	water.call("FG0403, LIQUID_01 DIR_01 SPEED_04", pond)
	await frames(3)
	eq(W, "deep water: no place in it, he does not get over eight tiles of it from here, on this side all as before",
		[part.one.filter(in_it), same(part.one, dry.filter(func(c: Vector2i) -> bool: return c.x < pond.position.x)), part.one.has(JumpReach.OUT), part.stands], [[], true, false, Vector2i(10, 15)])
	# a point of a line is 8 pixels from his left edge, the middle of his feet 7
	var to_water := func(e: Array) -> Array:
		var wet := range(e[0].size()).filter(func(k: int) -> bool: return pond.has_point(Vector2i(int(e[0][k].x - 1) >> 3, int(e[0][k].y) >> 3)))
		return [e[0].slice(0, wet[0] + 1) if not wet.is_empty() else e[0], e[1]]
	eq("E2", "(the lines to the right led through it)", dry_lines.map(func(e: Array) -> bool: return to_water.call(e)[0].size() < e[0].size()), [false, false, true, true])
	eq("E2", "... they end where he drowns, those to the left are as before", part.paths, dry_lines.map(to_water))
	await press(KEY_Z, true)
	await frames(3)
	eq(W, "... taken back: as before", same(part.one, dry), true)
	eq("E2", "... the lines too", part.paths, dry_lines)
	# drawn with the mouse
	var i: int = water.call("FG0403, LIQUID_01 DIR_01 SPEED_04", Rect2i(40, 2, 2, 1))
	await tab(0)
	v.layer = i
	v.brush = {"w": 1, "h": 1, "parts": {-1: [pic]}}
	v.tool = RoomView.Tool.PAINT
	await frames(3)
	eq(W, "water somewhere else does nothing", same(part.one, dry), true)
	move(on(Vector2i(16, 14)))
	button(on(Vector2i(16, 14)), true)
	move(on(Vector2i(20, 14)))
	part._again = 0
	v.over.queue_redraw()
	await frames(3)
	eq(W, "it follows while the water is drawn", [v._drag, part.one.any(func(c: Vector2i) -> bool: return c.x >= 16 and c.x < 21), part.one.is_empty()], ["stroke", false, false])
	button(on(Vector2i(20, 14)), false)
	await frames(3)
	await press(KEY_Z, true)
	await frames(3)
	eq(W, "... and when that is taken back", same(part.one, dry), true)
	# he himself in it
	move(on(Vector2i(8, 14)))
	button(on(Vector2i(8, 14)), true)
	move(on(Vector2i(12, 14)))
	button(on(Vector2i(12, 14)), false)
	await frames(3)
	eq(W, "water around him, on the ground: he can walk, but not jump", [part.stands, part.one, part.paths.size()], [Vector2i(10, 15), [Vector2i(9, 15), Vector2i(11, 15)] as Array[Vector2i], 0])
	await choose("View", "Jump reach of Link...")
	await choose("View", "Jump reach of Link...")
	await click(on(Vector2i(10, 12)))
	eq(W, "a click above it: it says why not, and asks for another place", [part.at, ed._status.text, v.pick.is_valid()], [OFF, "Link drowns there. Click another one, or press Esc.", true])
	await click(on(Vector2i(20, 13)))
	eq(W, "... beside it he stands", [part.at.y, part.stands == part.at, ed._status.text, v.pick.is_valid()], [15, true, line, false])
	await take_away()
	while ed.p.can_undo():
		ed.p.undo()
	# the platform below him goes, and there is water between him and the ground
	await put(px(Vector2(47 * 8, 22 * 8)))
	water.call("FG0403, LIQUID_01 DIR_01 SPEED_04", Rect2i(40, 25, 14, 1))
	await frames(3)
	eq(W, "water far below him does not touch him", [part.stands, part.one.is_empty()], [Vector2i(46, 22), false])
	await walls_to(Rect2i(46, 22, 2, 1), 0)
	eq(W, "without his platform he falls into it: he is nowhere", [part.at, part.stands, part.one.size(), part.paths.size()], [Vector2i(46, 22), OFF, 0, 0])
	await take_away()
	while ed.p.can_undo():
		ed.p.undo()


# ------------------------------------------------------------------ helpers
func take_away() -> void:
	if part.at != OFF and part.room == ed.view.room:
		await choose("View", "Jump reach of Link...")


## He stands where this click says
func put(at: Vector2) -> void:
	await take_away()
	await choose("View", "Jump reach of Link...")
	await click(at)
	await frames(3)


func walls_to(r: Rect2i, v: int) -> void:
	var m := ed.view.map()
	var i := RoomBook.walls_layer(m)
	var data: Array = m.layers[i].data.duplicate()
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			data[y * int(m.width) + x] = RoomBook.raw(ed.p, ed.view.path(), [RoomBook.MARKER, v, 0] if v != 0 else [])
	ed.p.begin("Walls")
	ed.p.put(ed.view.path(), ["layers", i, "data"], data)
	ed.p.commit()
	await frames(3)


static func same(a: Array, b: Array) -> bool:
	return a.size() == b.size() and a.all(func(c: Vector2i) -> bool: return b.has(c))


func highest() -> float:
	var y := INF
	for e in part.paths:
		for v: Vector2 in e[0]:
			y = minf(y, v.y)
	return y
