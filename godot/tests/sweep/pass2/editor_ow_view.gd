extends "res://tests/sweep/pass2/editor_values.gd"
## Room, "Overworld" (key O): the page with the map of the overworld (more/overworld.gd, OWView), looked at and drawn on
## with mouse and keys; what was drawn is walked on in the game.

const OW := "OW"
const NORTH := Vector2i(63, 91)                # the North Castle
var world                                      # the page
var v: OWView


func run() -> void:
	await fresh()
	world = ed.pages.get("overworld")
	eq(OW, "the page is there", world != null, true)
	if world != null:
		v = world.view
		await opening()
		await where_it_opens()
		await moving()
		await keys()
		eq(OW, "nothing is changed by looking", [ed.p.can_undo(), ed.p.unsaved()], [false, false])
		await choosing()
		world.ground.with_wall.button_pressed = false       # the pictures alone first
		await strokes()
		await boxes_and_fills()
		await copies()
		await held()
		await held_boxes()
		await menus_of_it()
		await walls()
		await walls_only()
		await boots()
		await things()
		await reach()
		await three_states()
		await lines_that_go()
		await docks()
		await starting()
		await own_pictures()
		await walked_on()
	await done()


# ------------------------------------------------------------------ helpers
## The middle of a tile of the map on the screen; the map is moved if it is not to be seen
func there(c: Vector2i) -> Vector2:
	var at := v.px(Vector2(c) + Vector2(0.5, 0.5))
	if not Rect2(Vector2.ZERO, v.size).grow(-40).has_point(at):
		v.look_at_cell(c)
		at = v.px(Vector2(c) + Vector2(0.5, 0.5))
	return v.global_position + at


## The tiles on the screen that are not those of the game: [place, on the screen, in the game]
func off_screen() -> Array:
	var t := OWMapTables.new(ed.p.data(OWBook.PATH), ed.p.own(OWBook.PATH), ed.p.data(RoomBook.ROOMS).rooms)
	var out := []
	for x in 256:
		for y in 256:
			var c := Vector2i(x, y)
			var a := v.ground.get_cell_atlas_coords(c)
			var shown := v.ground.get_cell_source_id(c) << 8 | a.y * 16 + a.x
			if shown != t.tiles[x * 256 + y] and out.size() < 5:
				out.append([c, shown, t.tiles[x * 256 + y]])
	return out


## The layers that are drawn on, as they are now
func layers_now() -> Dictionary:
	var out := {}
	for n: String in [OWBook.GROUND, OWBook.WALLS, OWBook.BOOTS]:
		out[n] = OWBook.map(ed.p).layers[OWBook.layer(ed.p, n)].data.duplicate()
	return out


## What is different in one of them: place -> number
func since(was: Dictionary, what := OWBook.GROUND) -> Dictionary:
	var out := {}
	var now: Array = layers_now()[what]
	for at in OWBook.unlike(was[what], now):
		out[Vector2i(at % 256, at / 256)] = int(now[at])
	return out


## The same number for each of these places
func all_of(cells: Array, number: int) -> Dictionary:
	var out := {}
	for c: Vector2i in cells:
		out[c] = number
	return out


func cells_in(r: Rect2i) -> Array:
	var out := []
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			out.append(Vector2i(x, y))
	return out


func steps() -> int:
	return ed.p._undo.size()


## A button of the tab at the right, by what stands on it
func push(text: String) -> void:
	for b: Button in world.tabs.find_children("*", "Button", true, false):
		if b.text == text and b.is_visible_in_tree():
			await click(await at_mid(b))
			return
	eq(OW, "there is a button " + text, false, true)


## What is blue among the buttons at the right
func blue() -> Array:
	return world.tabs.find_children("*", "Button", true, false).filter(func(b: Button) -> bool:
		return b.toggle_mode and b.button_pressed and b.is_visible_in_tree() and b.theme_type_variation == Editor.IN_USE).map(func(b: Button) -> String: return b.text)


func middle() -> Vector2i:
	return v.cell(v.size / 2)


# ------------------------------------------------------------------ 1. the page
func opening() -> void:
	eq(OW, "the editor begins in the room of the North Castle", ed.view.room, "_WestA_00")
	await choose("Room", "Overworld")
	eq(OW, "the menu opens it in place of the rooms", [world.visible, ed._split.visible, ed.page_now() == world], [true, false, true])
	await frames(3)
	eq(OW, "it has the place of the window", [world.size.x > get_root().size.x - 40, v.size.x > 1000, v.size.y > 600, Rect2(Vector2.ZERO, get_root().size).encloses(world.get_global_rect())], [true, true, true, true])
	eq(OW, "every tile on the screen is the one that the game shows", off_screen(), [])
	eq(OW, "the North Castle is in the middle", middle(), NORTH)
	var m: PopupMenu = ed.menu.menus.Room
	m.about_to_popup.emit()
	var i := range(m.item_count).filter(func(n: int) -> bool: return m.get_item_text(n) == "Overworld")[0] as int
	eq(OW, "the entry has a check mark now", m.is_item_checked(i), true)
	await press(KEY_ESCAPE)
	eq(OW, "Esc brings the room back, the same one", [world.visible, ed._split.visible, ed.view.room], [false, true, "_WestA_00"])


func where_it_opens() -> void:
	ed.open_room("_TownA_1")
	await press(KEY_O)
	eq(OW, "O opens it, at the entrance of the room that is open", [world.visible, middle()], [true, Vector2i(86, 93)])
	v.look_at_cell(Vector2i(150, 100))
	await press(KEY_O)
	eq(OW, "O again: the rooms", [world.visible, ed._split.visible], [false, true])
	ed.open_room("_WestA_22")                  # it has no place on the map
	eq(OW, "a room without a place on the map", OWBook.tables(ed.p).rooms.has("_WestA_22"), false)
	await press(KEY_O)
	eq(OW, "... then where it was the last time", middle(), Vector2i(150, 100))
	# "Go there" at a door to the overworld
	await press(KEY_O)
	ed.open_room("_WestA_4")
	ed.follow("_WestA_420")
	await frames()
	eq(OW, "a door to the overworld: open where Link comes out", [world.visible, middle(), v.marked.get("cell"), v.marked.get("dir")], [true, Vector2i(65, 136), Vector2i(65, 136), OWBook.LEFT])
	eq(OW, "... and it is said", "comes out" in ed._status.text, true)
	eq(OW, "... in the tab with the entrances", str(world.tabs.get_current_tab_control().name), "Entrances")
	world.tabs.current_tab = 0
	await press(KEY_ESCAPE)
	eq(OW, "... Esc goes back", world.visible, false)
	var meet := ""
	for r: String in RoomBook.all(ed.p):
		if meet == "" and RoomBook.number(ed.p.at(RoomBook.ROOMS, ["rooms", r]), "encounter") != 0:
			for e: Dictionary in RoomBook.exits(ed.p, r):
				if str(e.get("goto")) == "OW":
					meet = e.name
	eq(OW, "a door of an encounter has no place of its own", [meet != "", world.show_door(meet), world.visible], [true, false, false])


func moving() -> void:
	await press(KEY_O)
	v.look_at_cell(NORTH)
	v.zoom_to(2.0)
	var spot := Vector2(300, 200)
	var under := v.cell(spot)
	await click(v.global_position + spot, MOUSE_BUTTON_WHEEL_UP)
	eq(OW, "the wheel: larger, around the mouse", [v.zoom, v.cell(spot)], [3.0, under])
	await click(v.global_position + spot, MOUSE_BUTTON_WHEEL_DOWN)
	eq(OW, "... and smaller", v.zoom, 2.0)
	var pan := v.pan
	await click(v.global_position + spot, MOUSE_BUTTON_WHEEL_DOWN, true)
	eq(OW, "... with Shift to the side", v.pan - pan, Vector2(-80, 0))
	pan = v.pan
	move(v.global_position + spot)
	button(v.global_position + spot, true, MOUSE_BUTTON_MIDDLE)
	move(v.global_position + spot + Vector2(30, 40))
	button(v.global_position + spot + Vector2(30, 40), false, MOUSE_BUTTON_MIDDLE)
	move(v.global_position + spot + Vector2(90, 90))
	await frames()
	eq(OW, "the middle button moves it, as long as it is held", v.pan - pan, Vector2(30, 40))
	pan = v.pan
	key(KEY_SPACE, true)
	await drag(v.global_position + spot, v.global_position + spot + Vector2(-20, 10))
	key(KEY_SPACE, false)
	eq(OW, "so does the left one with Space", v.pan - pan, Vector2(-20, 10))
	pan = v.pan
	await press(KEY_RIGHT)
	eq(OW, "... and so do the arrows", v.pan - pan, Vector2(-64, 0))
	await click(await at_mid(world.find_child("All", true, false)))
	eq(OW, "\"Show all of it\": the whole map is in sight", Rect2(Vector2.ZERO, v.size).encloses(Rect2(v.px(Vector2.ZERO), Vector2(256, 256) * 16 * v.zoom)), true)
	for i in 12:
		await click(v.global_position + spot, MOUSE_BUTTON_WHEEL_DOWN)
	eq(OW, "no smaller than the smallest", v.zoom, v.ZOOMS[0])
	eq(OW, "the place of the mouse and the size are said at the bottom", ed._where.text.ends_with("   13 %"), true)
	v.zoom_to(2.0)
	v.look_at_cell(NORTH)
	move(there(Vector2i(70, 91)))
	eq(OW, "... with the name of the area", ed._where.text, "North Castle Field   70, 91   200 %")
	get_root().size = Vector2i(1200, 700)
	await frames(3)
	eq(OW, "a smaller window: what was in the middle stays there", middle(), NORTH)
	get_root().size = Vector2i(1440, 810)
	await frames(3)
	eq(OW, "... and in a larger one", middle(), NORTH)


func keys() -> void:
	await press(KEY_M)
	eq(OW, "M: the map of the adventure takes its place", [world.visible, ed.pages.map.visible], [false, true])
	await press(KEY_O)
	eq(OW, "O: the other way round", [world.visible, ed.pages.map.visible], [true, false])
	await press(KEY_O, true)
	eq(OW, "with Ctrl it does nothing", world.visible, true)
	await press(KEY_O)
	ed.find_room()
	await frames()
	var e := InputEventKey.new()
	e.keycode = KEY_O
	e.unicode = 111
	e.pressed = true
	get_root().push_input(e)
	await frames()
	eq(OW, "in a field that is being typed in it is a letter", [world.visible, ed._find.text], [false, "o"])
	ed._find.clear()
	ed._find.release_focus()
	ed._fill_rooms()
	ed.view._drag = "stroke"                   # as in the middle of drawing
	await press(KEY_O)
	eq(OW, "nothing while the mouse has hold of something in the room", world.visible, false)
	ed.view._drag = ""
	await press(KEY_O)
	for t: Array in [["show_walls", "Walls"], ["show_grid", "Grid"], ["show_things", "Entities"], ["show_view", "Size of the screen"]]:
		await click(ed._top[t[0]].get_global_rect().get_center())
		eq(OW, "\"%s\" at the top counts here as well" % t[1], v.shows(t[0]), ed._top[t[0]].button_pressed)
		await click(ed._top[t[0]].get_global_rect().get_center())


# ------------------------------------------------------------------ 2. tools and tiles
const FIRST := 1                               # the number of tile 0 of the ground in the map
const MOUNTAIN := FIRST + 0x10
const FIELD := FIRST + 0x20
const FOREST := FIRST + 0x30
const ROAD := FIRST + 0xF0


func choosing() -> void:
	var text: String = "\n".join(world.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text) + world.ground.ON.map(func(o: Array) -> String: return o[2]))
	eq(OW, "one name for one thing: Water and Shallow water", ["deep water" in text.to_lower(), "deep water" in world.ground.with_wall.tooltip_text.to_lower()], [false, false])
	eq(OW, "it says that a town from the picture with all tiles is only a picture", "are only pictures. Entrances are made in the tab Entrances." in text, true)
	eq("G5-05", "a boulder from there is none: the hammer breaks it, and it cuts Forest (ow_player.gd _hammer)", ["boulders from here are only pictures" in text, "The hammer breaks boulders and cuts Forest." in text], [false, true])
	eq(OW, "the tab for drawing is in front", [world.tabs.current_tab, world.tabs.get_tab_title(0)], [0, "Ground"])
	var was := layers_now()
	await push("Draw")
	await click(there(Vector2i(10, 10)))
	eq(OW, "nothing to draw with yet: it says so and draws nothing", [ed._status.text, steps(), since(was)], ["Choose a ground first.", 0, {}])
	await push("Road")
	eq(OW, "a ground by its name is in use: blue, beside the tool", blue(), ["Draw", "The ground", "Road"])
	for t: Array in [[KEY_E, "Erase"], [KEY_G, "Fill"], [KEY_R, "Box"], [KEY_I, "Pick"], [KEY_S, "Select"], [KEY_B, "Draw"]]:
		await press(t[0])
		eq(OW, "%s, by its key" % t[1], blue().filter(func(n: String) -> bool: return not n in ["The ground", "Road"]), [t[1]])
	await press(KEY_E)
	await push("Forest")
	eq(OW, "who chooses a ground wants to draw it", blue(), ["Draw", "The ground", "Forest"])
	eq(OW, "every ground has a picture, and all of them fit into the tab", world.ground._grounds.get_children().filter(func(b: Button) -> bool:
		return b.icon == null or b.get_global_rect().end.x > world.tabs.get_global_rect().end.x or b.get_minimum_size().x > b.size.x), [])
	eq(OW, "each kind of ground of which encounters know has a button", OWBook.GROUNDS.values().filter(func(n: String) -> bool:
		return not world.ground._grounds.get_children().any(func(b: Button) -> bool: return b.text == n)), [])
	var says := func(t: String) -> String:
		var all: Array = world.ground._grounds.get_children()
		return all[all.find_custom(func(b: Button) -> bool: return b.text == t)].tooltip_text
	eq(OW, "it says which encounters there are", [says.call("Field"), says.call("Stony desert"), says.call("Bridge ↕"), says.call("Mountain")],
		["Encounters as in \"Field\"", "Encounters as in \"Desert\"", "No encounters", "No encounters"])
	# the right button and Pick
	await click(there(Vector2i(100, 10)), MOUSE_BUTTON_RIGHT)
	eq(OW, "the right button takes the ground that is there", blue(), ["Draw", "The ground", "Water"])
	await press(KEY_I)
	await click(there(Vector2i(70, 91)))
	eq(OW, "so does Pick, and then one draws with it", blue(), ["Draw", "The ground", "Road"])
	eq(OW, "nothing is changed by that", steps(), 0)
	# the picture with all tiles
	var sheet: Control = world.ground._sheet
	var corner := sheet.global_position
	await at_mid(sheet)
	corner = sheet.global_position
	await drag(corner + Vector2(4 * 16 + 8, 13 * 16 + 8), corner + Vector2(5 * 16 + 8, 13 * 16 + 8))
	eq(OW, "two tiles from the picture with all of them", [v.brush.w, v.brush.h, v.brush.tiles], [2, 1, [[OWBook.PICTURE, 0xD4, 0], [OWBook.PICTURE, 0xD5, 0]]])
	eq(OW, "... no ground by its name is blue now", blue(), ["Draw", "The ground"])
	var blank: int = v._blank.keys().filter(func(i: int) -> bool: return i >> 4 == 13)[0]
	var mark := [world.ground._a, world.ground._b]
	eq(OW, "two tiles are marked in it", mark, [Vector2i(4, 13), Vector2i(5, 13)])
	await click(corner + Vector2((blank & 15) * 16 + 8, 13 * 16 + 8))
	eq(OW, "... and still are after a click where there is none", [world.ground._a, world.ground._b], mark)
	eq(OW, "where the picture has none it says so, and the brush stays", [ed._status.text, v.brush.w], ["There is no tile here.", 2])


func strokes() -> void:
	var was := layers_now()
	var row := func(from: int, to: int, y: int) -> Array: return cells_in(Rect2i(from, y, to - from + 1, 1))
	await push("Road")
	await click(there(Vector2i(20, 10)))
	eq(OW, "a click draws one tile", since(was), {Vector2i(20, 10): ROAD})
	eq(OW, "... which is on the screen as the game shows it", off_screen(), [])
	eq(OW, "... and is one step", steps(), 1)
	await press(KEY_Z, true)
	eq(OW, "Ctrl+Z takes it back, also on the screen", [since(was), off_screen()], [{}, []])
	v.zoom_to(1.0)
	v.look_at_cell(Vector2i(20, 12))
	await drag(there(Vector2i(5, 12)), there(Vector2i(44, 12)))
	eq(OW, "a stroke over 40 tiles, without gaps", since(was), all_of(row.call(5, 44, 12), ROAD))
	eq(OW, "... in one step", [steps(), off_screen()], [1, []])
	await press(KEY_Z, true)
	await press(KEY_Y, true)
	eq(OW, "back and forth", since(was), all_of(row.call(5, 44, 12), ROAD))
	await press(KEY_E)
	await drag(there(Vector2i(10, 12)), there(Vector2i(12, 12)))
	eq(OW, "erased: water again", [since(was), off_screen()], [all_of(row.call(5, 9, 12) + row.call(13, 44, 12), ROAD), []])
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	eq(OW, "all of it taken back", [since(was), ed.p.unsaved()], [{}, false])
	# a hand that shakes
	await press(KEY_B)
	var at := there(Vector2i(20, 12)) + Vector2(6, 0)
	await drag(at, at + Vector2(5, 0))
	eq(OW, "a click with a shaking hand is a click", since(was), {Vector2i(20, 12): ROAD})
	await press(KEY_Z, true)
	# a pattern
	v.brush = {"w": 2, "h": 1, "tiles": [[OWBook.PICTURE, 0xD4, 0], [OWBook.PICTURE, 0xD5, 0]]}
	await drag(there(Vector2i(20, 12)), there(Vector2i(25, 12)))
	eq(OW, "a brush of two tiles is put side by side", since(was).values(), [0xD5, 0xD6, 0xD5, 0xD6, 0xD5, 0xD6])
	await press(KEY_Z, true)
	# at the edge of the map, and beside it
	v.look_at_cell(Vector2i(0, 0))
	var out := v.global_position + v.px(Vector2(-1.5, 1.5))
	await push("Road")
	await drag(out, there(Vector2i(1, 1)))
	eq(OW, "what is drawn beside the map is left out", since(was), {Vector2i(0, 1): ROAD, Vector2i(1, 1): ROAD})
	await press(KEY_Z, true)
	await click(out)
	eq(OW, "a click beside the map is nothing", [since(was), ed.p.can_undo()], [{}, false])


func boxes_and_fills() -> void:
	var was := layers_now()
	v.look_at_cell(Vector2i(20, 20))
	await push("Field")
	await press(KEY_R)
	await drag(there(Vector2i(25, 24)), there(Vector2i(20, 20)))
	eq(OW, "a box, from any corner", since(was), all_of(cells_in(Rect2i(20, 20, 6, 5)), FIELD))
	eq(OW, "... is one step", [steps(), off_screen()], [1, []])
	await push("Forest")
	await press(KEY_R)
	var at := there(Vector2i(22, 22)) + Vector2(6, 0)
	await drag(at, at + Vector2(5, 3))
	eq(OW, "... with a shaking hand one tile", since(was), all_of(cells_in(Rect2i(20, 20, 6, 5)), FIELD).merged({Vector2i(22, 22): FOREST}, true))
	await press(KEY_G)
	await click(there(Vector2i(20, 24)))
	eq(OW, "filled up to where another ground begins", since(was), all_of(cells_in(Rect2i(20, 20, 6, 5)), FOREST))
	eq(OW, "... in one step", [steps(), off_screen()], [3, []])
	await press(KEY_G)
	await click(there(Vector2i(20, 24)))
	eq(OW, "filled with what is there already: no step", steps(), 3)
	for i in 3:
		await press(KEY_Z, true)
	eq(OW, "three times back", [since(was), off_screen()], [{}, []])


func copies() -> void:
	var was := layers_now()
	var from := Rect2i(68, 88, 4, 3)
	await press(KEY_S)
	await press(KEY_C, true)
	eq(OW, "nothing selected: it says what to do", "Select" in ed._status.text, true)
	for by_key: bool in [true, false]:
		ed.say("")
		if by_key:
			await press(KEY_V, true)
		else:
			await choose("Edit", "Paste")
		eq(OW, "Paste without a copy says what comes first", ed._status.text, "Copy tiles first: tool Select (key S), then Ctrl+C.")
	await drag(there(from.position), there(from.end - Vector2i.ONE))
	eq(OW, "tiles are selected", v._box, from)
	await press(KEY_C, true)
	eq(OW, "nothing is selected after that, as in a room", v._box.has_area(), false)
	eq(OW, "copied: the next click puts them down", [blue(), v.brush.w, v.brush.h, "4 x 3" in ed._status.text], [["Draw", "The ground"], 4, 3, true])
	await choose("Edit", "Paste")
	eq(OW, "Paste says so too, and does nothing by itself", [ed._status.text, steps()], ["Copied tiles go down with the next click.", 0])
	await press(KEY_E)
	await press(KEY_V, true)
	eq(OW, "... after another tool it takes them into the hand again", [ed._status.text, blue(), v.brush.w], ["Copied tiles go down with the next click.", ["Draw", "The ground"], 4])
	await push("Forest")
	await press(KEY_I)
	await click(there(Vector2i(20, 24)))
	eq(OW, "another tile is chosen, then picked", [v.brush.w, steps()], [1, 0])
	await press(KEY_V, true)
	eq(OW, "... Paste still has the copy", [ed._status.text, blue(), v.brush.w, v.brush.h], ["Copied tiles go down with the next click.", ["Draw", "The ground"], 4, 3])
	await click(there(Vector2i(20, 20)))
	var want := {}
	for c: Vector2i in cells_in(from):
		if int(was[OWBook.GROUND][c.y * 256 + c.x]) != 0:
			want[c - from.position + Vector2i(20, 20)] = int(was[OWBook.GROUND][c.y * 256 + c.x])
	eq(OW, "... in the sea", [since(was), steps(), off_screen()], [want, 1, []])
	await press(KEY_DELETE)
	eq(OW, "Del after that does nothing where it was copied from", [since(was), steps()], [want, 1])
	await press(KEY_Z, true)
	await press(KEY_S)
	await drag(there(from.position), there(from.end - Vector2i.ONE))
	await press(KEY_X, true)
	eq(OW, "cut: water is left", [since(was).size(), since(was).values().all(func(n: int) -> bool: return n == 0), steps(), v.brush.w], [want.size(), true, 1, 4])
	await press(KEY_Z, true)
	await press(KEY_S)
	await drag(there(from.position), there(from.end - Vector2i.ONE))
	await press(KEY_DELETE)
	eq(OW, "Del does the same without a copy", [since(was).size(), steps()], [want.size(), 1])
	await press(KEY_Z, true)
	await press(KEY_S)
	await drag(there(from.position), there(from.end - Vector2i.ONE))
	await press(KEY_O)
	await press(KEY_O)
	await press(KEY_B)
	await press(KEY_DELETE)
	eq(OW, "nor after the page was closed", [v._box.has_area(), since(was), steps()], [false, {}, 0])
	await press(KEY_A, true)
	eq(OW, "Ctrl+A: all of the map", v._box, Rect2i(0, 0, 256, 256))
	await press(KEY_ESCAPE)
	eq(OW, "Esc: nothing is selected, the page stays", [v._box.has_area(), world.visible], [false, true])
	eq(OW, "nothing is left of all this", [since(was), ed.p.can_undo()], [{}, false])


## The menus are about this map while it is open.
func menus_of_it() -> void:
	v.zoom_to(1.0)
	v.look_at_cell(Vector2i(63, 91))
	await choose("View", "Larger")
	eq(OW, "View, Larger: one step, around the middle", [v.zoom, middle()], [2.0, Vector2i(63, 91)])
	await choose("View", "Smaller")
	await choose("View", "Smaller")
	eq(OW, "Smaller", [v.zoom, middle()], [0.5, Vector2i(63, 91)])
	await choose("View", "All of it")
	eq(OW, "All of it", [v.zoom < 0.2, Rect2(Vector2.ZERO, v.size).encloses(v.box_of(Rect2i(0, 0, 256, 256)))], [true, true])
	await choose("Edit", "Select everything")
	eq(OW, "Edit, Select everything", [v._box, v.tool], [Rect2i(0, 0, 256, 256), OWView.Tool.SELECT])
	await press(KEY_ESCAPE)
	v.zoom_to(1.0)


## A box and a selection that something else comes across; the wheel, F5 and O in a stroke
func held_boxes() -> void:
	var was := layers_now()
	var from := Vector2i(10, 12)
	var to := Vector2i(14, 14)
	for t: Array in [[KEY_R, "a box"], [KEY_S, "a selection"]]:
		for k: Array in [[KEY_ESCAPE, false], [KEY_Z, true], [KEY_F5, false], [KEY_O, false], [KEY_S, true]]:
			v.zoom_to(1.0)
			v.look_at_cell(Vector2i(20, 12))
			await push("Road")
			await press(t[0])
			move(there(from))
			button(there(from), true)
			move(there(to))
			await frames()
			await press(k[0], k[1])
			var up := there(to)
			button(up, false)
			await frames()
			var cells := {} if t[0] == KEY_S or k[0] == KEY_ESCAPE else all_of(cells_in(Rect2i(from, Vector2i(5, 3))), ROAD)
			eq(OW, "%s and %s: all of it or nothing, in one step" % [t[1], OS.get_keycode_string(k[0])], [since(was), steps(), ed.p._depth, v._drag], [cells, 0 if cells.is_empty() else 1, 0, ""])
			v.no_pick()
			if not world.visible:
				await press(KEY_O)
			if v._box.has_area():
				await press(KEY_ESCAPE)
			if ed.p.can_undo():
				await press(KEY_Z, true)
	for k: int in [KEY_F5, KEY_O]:
		v.zoom_to(1.0)
		v.look_at_cell(Vector2i(20, 12))
		await press(KEY_B)
		move(there(from))
		button(there(from), true)
		move(there(Vector2i(12, 12)))
		await click(there(Vector2i(12, 12)), MOUSE_BUTTON_WHEEL_UP)
		move(there(Vector2i(14, 12)))
		await press(k)
		button(there(Vector2i(14, 12)), false)
		await frames()
		eq(OW, "the wheel and %s in a stroke: one step, without gaps" % OS.get_keycode_string(k), [since(was), steps(), ed.p._depth], [all_of(cells_in(Rect2i(10, 12, 5, 1)), ROAD), 1, 0])
		v.no_pick()
		if not world.visible:
			await press(KEY_O)
		await press(KEY_Z, true)
	v.zoom_to(1.0)
	ed.p.save()


## Something else happens while the button is held
func held() -> void:
	var was := layers_now()
	var row := all_of(cells_in(Rect2i(10, 12, 6, 1)), ROAD)
	v.look_at_cell(Vector2i(20, 12))
	await push("Road")
	var begin := func() -> void:
		move(there(Vector2i(10, 12)))
		button(there(Vector2i(10, 12)), true)
		move(there(Vector2i(15, 12)))
		await frames()
	var end := func() -> void:
		move(there(Vector2i(18, 12)))
		button(there(Vector2i(18, 12)), false)
		await frames()
	await begin.call()
	eq(OW, "in the middle of a stroke it is on the screen", range(10, 16).map(func(x: int) -> Vector2i: return v.ground.get_cell_atlas_coords(Vector2i(x, 12))), range(6).map(func(_i: int) -> Vector2i: return Vector2i(0, 15)))
	await press(KEY_ESCAPE)
	await end.call()
	eq(OW, "Esc gives the stroke up", [since(was), steps(), off_screen(), world.visible], [{}, 0, [], true])
	await begin.call()
	await press(KEY_Z, true)
	await end.call()
	eq(OW, "Ctrl+Z waits until it is done", [since(was), steps()], [all_of(cells_in(Rect2i(10, 12, 9, 1)), ROAD), 1])
	await press(KEY_Z, true)
	await begin.call()
	await press(KEY_S, true)
	eq(OW, "Ctrl+S: what is drawn so far is saved", [since(was), steps(), ed.p.unsaved(), files(mod_dir)], [row, 1, false, ["mod.json", "ow_tile_data/OvrwA_00.json"]])
	await end.call()
	eq(OW, "... and nothing more is drawn", [since(was), steps()], [row, 1])
	await press(KEY_Z, true)
	for way: String in ["M", "focus", "lost"]:
		await begin.call()
		match way:
			"M":
				await press(KEY_M)
				eq(OW, "M in the middle of it", [world.visible, ed.pages.map.visible], [false, true])
			"focus":
				world.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			"lost":                            # let go outside the window
				var e := InputEventMouseMotion.new()
				e.position = there(Vector2i(30, 30))
				e.global_position = e.position
				get_root().push_input(e)
		await frames()
		eq(OW, "%s: the stroke is done with what was drawn" % way, [since(was), steps(), ed.p._depth], [row, 1, 0])
		button(there(Vector2i(18, 12)), false)
		if way == "M":
			await press(KEY_O)
		await press(KEY_Z, true)
		v.look_at_cell(Vector2i(20, 12))
	eq(OW, "nothing is left of all this", [since(was), off_screen()], [{}, []])
	ed.p.save()


# ------------------------------------------------------------------ 3. walls and water for the boots
const WALL := 257 + 1
const MARK := 1537 + 0x80                      # on water for the boots


## What the map shows of the walls: "wall", "boots" or "" on each of these tiles
func seen(cells: Array) -> Array:
	return cells.map(func(c: Vector2i) -> String:
		if v._boots.get_pixelv(c).a > 0:
			return "boots"
		return "wall" if v._walls.get_pixelv(c).a > 0 else "")


## Are walls and marks on the screen those of the game?
func walls_as_in_the_game() -> bool:
	var t := OWBook.tables(ed.p)
	var all := cells_in(Rect2i(0, 0, 256, 256))
	return seen(all) == all.map(func(c: Vector2i) -> String:
		return "boots" if t.boots.has(c) else ("wall" if t.walls[c.x * 256 + c.y] != 0 else ""))


func walls() -> void:
	var was := layers_now()
	eq(OW, "every wall that is shown is one of the game", walls_as_in_the_game(), true)
	await frames()
	var lines := func() -> Array: return [v._wall_lines.visible, v._boots_lines.visible]
	eq(OW, "no stripes as long as one draws the ground", lines.call(), [false, false])
	ed._top.show_walls.button_pressed = true
	await frames()
	eq(OW, "\"Walls\" at the top: both kinds, over all of the map", [lines.call(), v._wall_lines.get_rect() == v.box_of(Rect2i(0, 0, 256, 256))], [[true, true], true])
	ed._top.show_walls.button_pressed = false
	await push("Walls only")
	eq(OW, "walls by hand: both", lines.call(), [true, true])
	await push("Water for the boots")
	eq(OW, "water for the boots: only that", lines.call(), [false, true])
	await push("The ground")
	world.ground.with_wall.button_pressed = true
	v.look_at_cell(Vector2i(20, 12))
	await push("Road")
	await drag(there(Vector2i(10, 12)), there(Vector2i(15, 12)))
	var row := cells_in(Rect2i(10, 12, 6, 1))
	eq(OW, "a road through the sea takes its wall away", [since(was), since(was, OWBook.WALLS), steps()], [all_of(row, ROAD), all_of(row, 0), 1])
	eq(OW, "... in what is shown as well", [seen(row), walls_as_in_the_game()], [["", "", "", "", "", ""], true])
	await push("Mountain")
	await press(KEY_R)
	await drag(there(Vector2i(12, 11)), there(Vector2i(13, 13)))
	eq(OW, "a box of mountains across it brings one", [since(was).size(), since(was, OWBook.WALLS), steps()],
		[6 + 4, all_of([Vector2i(10, 12), Vector2i(11, 12), Vector2i(14, 12), Vector2i(15, 12)], 0), 2])
	await push("Field")
	await press(KEY_G)
	await click(there(Vector2i(12, 12)))
	eq(OW, "filled with a field: no walls", since(was, OWBook.WALLS), all_of(row + cells_in(Rect2i(12, 11, 2, 1)) + cells_in(Rect2i(12, 13, 2, 1)), 0))
	await press(KEY_E)
	await click(there(Vector2i(12, 12)))
	eq(OW, "erased: water, with its wall", [since(was).has(Vector2i(12, 12)), since(was, OWBook.WALLS).has(Vector2i(12, 12))], [false, false])
	eq(OW, "all of it is shown as it is in the game", [off_screen(), walls_as_in_the_game()], [[], true])
	# a copy has its walls with it
	var from := Rect2i(40, 82, 5, 3)
	await press(KEY_S)
	await drag(there(from.position), there(from.end - Vector2i.ONE))
	await press(KEY_C, true)
	eq(OW, "a copy with its walls says so", "with their walls" in ed._status.text, true)
	var before := layers_now()
	await click(there(Vector2i(20, 20)))
	eq(OW, "... and has them", since(before, OWBook.WALLS), all_of(cells_in(from).filter(func(c: Vector2i) -> bool: return was[OWBook.WALLS][c.y * 256 + c.x] == 0).map(
		func(c: Vector2i) -> Vector2i: return c - from.position + Vector2i(20, 20)), 0))
	await press(KEY_Z, true)
	world.ground.with_wall.button_pressed = false
	await click(there(Vector2i(20, 20)))
	eq(OW, "\"With wall\" off: only the picture", [since(before, OWBook.WALLS), since(before).is_empty()], [{}, false])
	while ed.p.can_undo():
		await press(KEY_Z, true)
	# "With wall" off: only the picture, whatever the key
	var land := Rect2i(70, 87, 5, 3)
	v.look_at_cell(Vector2i(72, 88))
	for k: Array in [[KEY_DELETE, false], [KEY_X, true]]:
		await press(KEY_S)
		await drag(there(land.position), there(land.end - Vector2i.ONE))
		eq(OW, "selected, the switch off", ed._status.text, "5 x 3 tiles selected. Ctrl+C copies, Ctrl+X cuts, Del makes them Water. Their walls stay (\"With wall\" is off).")
		await press(k[0], k[1])
		eq(OW, "%s without walls changes the ground alone" % OS.get_keycode_string(k[0]), [since(was), since(was, OWBook.WALLS)], [all_of(cells_in(land), 0), {}])
		if k[1]:
			eq(OW, "... and says so", ed._status.text, "Cut: 5 x 3 tiles, without their walls (\"With wall\" is off). A click puts them down.")
			await click(there(land.position))
			eq(OW, "put back in the same place: as before", [since(was), since(was, OWBook.WALLS)], [{}, {}])
			await press(KEY_Z, true)
		await press(KEY_Z, true)
	world.ground.with_wall.button_pressed = true
	# on: with their walls and marks
	var marked: Vector2i = OWBook.tables(ed.p).boots.keys()[0]
	v.look_at_cell(marked)
	await press(KEY_S)
	await drag(there(marked), there(marked))
	eq(OW, "selected, the switch on", ed._status.text, "1 x 1 tiles selected. Ctrl+C copies, Ctrl+X cuts, Del makes them Water.")
	await press(KEY_X, true)
	eq(OW, "a cut takes the mark along", [seen([marked]), v.brush.walls, v.brush.boots], [["wall"], [true], [true]])
	await click(there(marked))
	eq(OW, "... and puts it down", [since(was, OWBook.WALLS), since(was, OWBook.BOOTS)], [{}, {}])
	while ed.p.can_undo():
		await press(KEY_Z, true)
	eq(OW, "all taken back", [since(was), since(was, OWBook.WALLS), walls_as_in_the_game()], [{}, {}, true])


func walls_only() -> void:
	var was := layers_now()
	await push("Walls only")
	eq(OW, "walls by hand: blue, and no ground to choose from", [blue(), world.ground._grounds.is_visible_in_tree()], [["Draw", "Walls only"], false])
	v.look_at_cell(Vector2i(68, 91))
	await drag(there(Vector2i(66, 91)), there(Vector2i(69, 91)))
	var row := cells_in(Rect2i(66, 91, 4, 1))
	eq(OW, "a wall across the road: the ground stays", [since(was), since(was, OWBook.WALLS), seen(row), steps()], [{}, all_of(row, WALL), ["wall", "wall", "wall", "wall"], 1])
	await press(KEY_E)
	await drag(there(Vector2i(67, 91)), there(Vector2i(68, 91)))
	eq(OW, "... with a gap in it", [since(was, OWBook.WALLS), seen(row)], [all_of([row[0], row[3]], WALL), ["wall", "", "", "wall"]])
	# the keys for a selection keep to what is drawn on: the ground stays as it is
	await press(KEY_S)
	await drag(there(row[0]), there(row[3]))
	eq(OW, "selected: it says what they do here", ed._status.text, "4 x 1 tiles selected. Ctrl+C copies, Ctrl+X cuts the walls, Del takes the walls away.")
	await press(KEY_DELETE)
	eq(OW, "Del takes the walls away, not the ground", [since(was), since(was, OWBook.WALLS), v.what, blue()], [{}, {}, OWBook.WALLS, ["Select", "Walls only"]])
	await press(KEY_Z, true)
	await drag(there(row[0]), there(row[3]))
	await press(KEY_X, true)
	eq(OW, "Ctrl+X cuts the walls, not the ground", [since(was), since(was, OWBook.WALLS), v.what, ed._status.text], [{}, {}, OWBook.WALLS, "Cut: the walls of 4 x 1 tiles. A click puts them down."])
	await press(KEY_V, true)
	eq(OW, "... they stay in the hand", [ed._status.text, v.what, v.piece.w, blue()], ["What was cut goes down with the next click.", OWBook.WALLS, 4, ["Draw", "Walls only"]])
	await click(there(row[0] + Vector2i(0, -3)))
	var up := [row[0] + Vector2i(0, -3), row[3] + Vector2i(0, -3)]
	eq(OW, "... and puts them down, with the gap", [since(was), since(was, OWBook.WALLS)], [{}, all_of(up.filter(func(c: Vector2i) -> bool: return was[OWBook.WALLS][c.y * 256 + c.x] == 0), WALL)])
	await press(KEY_Z, true)
	await press(KEY_B)
	await click(there(row[1]))
	eq(OW, "Draw: one wall again", since(was, OWBook.WALLS), {row[1]: WALL})
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	await press(KEY_S)
	await drag(there(Vector2i(70, 88)), there(Vector2i(72, 89)))
	await press(KEY_X, true)
	eq(OW, "no walls there: nothing is cut, and that is said", [steps(), ed._status.text], [2, "There are no walls in it."])
	await drag(there(row[0]), there(row[3]))
	await press(KEY_C, true)
	eq(OW, "a copy has the ground, here too, and its walls", [v.brush.tiles.size(), v.brush.walls, v.what, "with their walls" in ed._status.text], [4, [true, false, false, true], OWBook.GROUND, true])
	await push("Walls only")
	await press(KEY_B)
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	await press(KEY_G)
	await click(there(Vector2i(70, 91)))
	var filled := since(was, OWBook.WALLS)
	eq(OW, "filled: as far as the same ground goes", [filled.size(), filled.values().all(func(n: int) -> bool: return n == WALL), filled.keys().filter(func(c: Vector2i) -> bool: return was[OWBook.GROUND][c.y * 256 + c.x] != ROAD)], [6, true, []])
	while ed.p.can_undo():
		await press(KEY_Z, true)
	await click(there(Vector2i(70, 91)), MOUSE_BUTTON_RIGHT)
	eq(OW, "who takes a ground wants to draw the ground", [blue(), world.ground._grounds.is_visible_in_tree()], [["Draw", "The ground", "Road"], true])


const ONLY_WATER := "Water for the boots goes only on Water: not on Shallow water, land or docks. "


func boots() -> void:
	var was := layers_now()
	await push("Water for the boots")
	v.look_at_cell(Vector2i(20, 12))
	await drag(there(Vector2i(10, 12)), there(Vector2i(15, 12)))
	var row := cells_in(Rect2i(10, 12, 6, 1))
	eq(OW, "deep water that he crosses with the boots", [since(was), since(was, OWBook.WALLS), since(was, OWBook.BOOTS)], [{}, {}, all_of(row, MARK)])
	eq(OW, "... is a mark of its own on the map", [seen(row), walls_as_in_the_game()], [["boots", "boots", "boots", "boots", "boots", "boots"], true])
	await press(KEY_R)
	v.look_at_cell(Vector2i(68, 91))
	var before := layers_now()
	await drag(there(Vector2i(69, 90)), there(Vector2i(71, 92)))
	eq(OW, "nothing but deep water takes it, and that is said", [since(before, OWBook.BOOTS), steps(), ed._status.text], [{}, 1, ONLY_WATER + "9 tiles are left out."])
	await press(KEY_B)
	move(there(Vector2i(67, 91)))
	button(there(Vector2i(67, 91)), true)
	for x: int in [71, 67, 71]:
		move(there(Vector2i(x, 91)))
	button(there(Vector2i(71, 91)), false)
	await frames()
	eq(OW, "to and fro over the same five tiles: five", ed._status.text, ONLY_WATER + "5 tiles are left out.")
	await push("The ground")
	await push("Shallow water")
	await press(KEY_B)
	v.look_at_cell(Vector2i(20, 12))
	await click(there(Vector2i(10, 12)))
	eq(OW, "that line goes with the next thing that is drawn", ed._status.text, "")
	eq(OW, "other ground over it: the mark goes, or it would be water again with the boots", [since(was).size(), since(was, OWBook.BOOTS), since(was, OWBook.WALLS)], [1, all_of(row.slice(1), MARK), {row[0]: 0}])
	eq(OW, "... in one step", steps(), 2)
	await push("Water")
	await click(there(Vector2i(11, 12)))
	eq(OW, "deep water over it: it stays", since(was, OWBook.BOOTS), all_of(row.slice(1), MARK))
	await push("Walls only")
	await click(there(Vector2i(12, 12)))
	eq(OW, "a wall by hand: not even with the boots", [since(was, OWBook.BOOTS), seen([Vector2i(12, 12)])], [all_of([row[1], row[3], row[4], row[5]], MARK), ["wall"]])
	await push("Water for the boots")
	await press(KEY_E)
	await click(there(Vector2i(13, 12)))
	eq(OW, "Water for the boots, erased: he does not cross it", [since(was, OWBook.BOOTS).has(Vector2i(13, 12)), seen([Vector2i(13, 12)])], [false, ["wall"]])
	# a selection
	before = layers_now()
	var pair := [Vector2i(14, 12), Vector2i(15, 12)]
	for k: Array in [[KEY_DELETE, false, ""], [KEY_X, true, "Cut: the Water for the boots of 2 x 1 tiles. A click puts it down."]]:
		await press(KEY_S)
		await drag(there(pair[0]), there(pair[1]))
		eq(OW, "selected: what the keys do to water for the boots", ed._status.text, "2 x 1 tiles selected. Ctrl+C copies, Ctrl+X cuts the Water for the boots, Del makes it plain Water.")
		await press(k[0], k[1])
		eq(OW, "%s takes the marks and nothing else" % OS.get_keycode_string(k[0]), [since(before), since(before, OWBook.WALLS), since(before, OWBook.BOOTS), ed._status.text], [{}, {}, all_of(pair, 0), k[2]])
		if k[1]:
			await click(there(Vector2i(20, 12)))
			eq(OW, "... and puts them down", since(before, OWBook.BOOTS), all_of(pair, 0).merged(all_of(cells_in(Rect2i(20, 12, 2, 1)), MARK)))
			await press(KEY_Z, true)
		await press(KEY_Z, true)
	await push("Walls only")
	await press(KEY_S)
	await drag(there(pair[0]), there(pair[1]))
	await press(KEY_X, true)
	eq(OW, "a cut of the walls: without one there is nothing for the boots", [since(before), since(before, OWBook.WALLS), since(before, OWBook.BOOTS)], [{}, all_of(pair, 0), all_of(pair, 0)])
	await click(there(pair[0]))
	eq(OW, "put back in the same place: as before, here too", [since(before), since(before, OWBook.WALLS), since(before, OWBook.BOOTS)], [{}, {}, {}])
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	await push("Water for the boots")
	# a lake at once
	await press(KEY_G)
	var lake := Vector2i(60, 88)
	eq(OW, "the lake of the North Castle is deep water", was[OWBook.GROUND][lake.y * 256 + lake.x], 0.0)
	before = layers_now()
	await click(there(lake))
	var filled := since(before, OWBook.BOOTS)
	eq(OW, "filled: the whole lake", [filled.size() > 30, filled.keys().all(func(c: Vector2i) -> bool: return was[OWBook.GROUND][c.y * 256 + c.x] == 0)], [true, true])
	while ed.p.can_undo():
		await press(KEY_Z, true)
	eq(OW, "all taken back", [since(was), since(was, OWBook.WALLS), since(was, OWBook.BOOTS), walls_as_in_the_game()], [{}, {}, {}, true])
	await push("The ground")


# ------------------------------------------------------------------ 4. what stands on the map
const RAURU := Vector2i(86, 93)
const CAVE := Vector2i(45, 149)                # with its own picture
const HIDDEN := Vector2i(195, 95)              # an entrance that is not seen


func things() -> void:
	var was := layers_now()
	eq(OW, "what stands on a tile", v.things_at(RAURU).map(func(e: Dictionary) -> String: return e.room), ["_TownA_1", "_TownA_2"])
	eq(OW, "... in words", [v.words_at(RAURU), v.words_at(Vector2i(141, 138)), v.words_at(Vector2i(101, 116)), v.words_at(Vector2i(1, 1))],
		["the entrances to %s and %s" % [ed.room_title("_TownA_1"), ed.room_title("_TownA_2")], "the River Devil", "a dock of the raft", ""])
	eq(OW, "... with a boulder", v.words_at(Vector2i(87, 96)), "a boulder and the entrance to %s" % ed.room_title("_WestA_5B"))
	v.zoom_to(2.0)
	v.look_at_cell(RAURU)
	await frames()
	eq(OW, "it is said under the mouse", v._get_tooltip(v.px(Vector2(RAURU) + Vector2(0.5, 0.5))), "The entrances to %s and %s" % [ed.room_title("_TownA_1"), ed.room_title("_TownA_2")])
	eq(OW, "... and nothing where nothing stands", v._get_tooltip(v.px(Vector2(RAURU) + Vector2(0.5, 5.5))), "")
	# drawing below it
	await press(KEY_B)
	await push("Mountain")
	var town := v.ground.get_cell_atlas_coords(RAURU)
	move(there(RAURU))
	button(there(RAURU), true)
	await frames()
	eq(OW, "a town stays on the screen while one draws over it", v.ground.get_cell_atlas_coords(RAURU), town)
	button(there(RAURU), false)
	await frames()
	eq(OW, "... and after that: the ground below it has changed", [v.ground.get_cell_atlas_coords(RAURU), since(was), off_screen()], [town, {RAURU: MOUNTAIN}, []])
	eq(OW, "... which is said", ed._status.text, "%s stand here. Only the ground below has changed." % _big(v.words_at(RAURU)))
	eq(OW, "Link still gets into the town", seen([RAURU]), [""])
	await click(there(RAURU))
	eq(OW, "the same ground once more changes nothing, and nothing is said", [since(was), ed._status.text], [{RAURU: MOUNTAIN}, ""])
	await press(KEY_Z, true)
	await click(there(RAURU))
	eq(OW, "it is said again", ed._status.text != "", true)
	await press(KEY_Z, true)
	eq(OW, "taken back: the line does not go on saying it", [since(was), "changed" in ed._status.text], [{}, false])
	await click(there(RAURU + Vector2i(0, 8)))
	eq(OW, "the next tile, with nothing on it: nothing more is said of it", ed._status.text, "")
	await press(KEY_R)
	await drag(there(Vector2i(84, 91)), there(Vector2i(88, 97)))
	eq(OW, "several at once", ed._status.text, "2 places with something on them. Only the ground below has changed.")
	while ed.p.can_undo():
		await press(KEY_Z, true)
	# the ground below a cave
	v.look_at_cell(CAVE)
	await click(there(CAVE), MOUSE_BUTTON_RIGHT)
	eq(OW, "the right button takes what is below a cave, and says so", [v.brush.tiles, ed._status.text], [[[OWBook.PICTURE, 0x10, 0]], "This is the ground below %s." % v.words_at(CAVE)])
	await click(there(CAVE + Vector2i(-1, 0)))
	eq(OW, "... until the next click, also if that changes nothing", [since(was), ed._status.text], [{}, ""])
	await press(KEY_S)
	await drag(there(CAVE - Vector2i.ONE), there(CAVE + Vector2i.ONE))
	await press(KEY_C, true)
	eq(OW, "a copy says that the cave is not in it", "without what stands on them" in ed._status.text, true)
	# a wall by hand
	await press(KEY_B)
	await push("Walls only")
	await click(there(RAURU))
	eq(OW, "a wall below a town does not count, and that is said", [seen([RAURU]), ed._status.text], [[""], "%s stand here. The wall below does not count." % _big(v.words_at(RAURU))])
	v.look_at_cell(HIDDEN)
	await click(there(HIDDEN))
	eq(OW, "but it shuts an entrance that is not seen", [seen([HIDDEN]), ed._status.text], [["wall"], "Link cannot get to %s now." % v.words_at(HIDDEN)])
	await press(KEY_E)
	await click(there(HIDDEN))
	eq(OW, "... and opens it", [seen([HIDDEN]), ed._status.text], [[""], "There is no wall at %s any more." % v.words_at(HIDDEN)])
	await push("The ground")
	while ed.p.can_undo():
		await press(KEY_Z, true)
	eq(OW, "all taken back", [since(was), since(was, OWBook.WALLS), off_screen(), walls_as_in_the_game()], [{}, {}, [], true])


## What drawing does to the entrances, which is seen nowhere in the game: 142 places have one that is not seen
func reach() -> void:
	var was := layers_now()
	await push("Mountain")
	await press(KEY_R)
	v.zoom_to(2.0)
	v.look_at_cell(Vector2i(60, 116))
	await frames()
	var box := Rect2i(56, 114, 9, 5)
	var shut := cells_in(box).filter(func(c: Vector2i) -> bool: return not v.things_at(c).is_empty())
	eq(OW, "six entrances in the woods, none in a wall", [shut.size(), seen(shut).all(func(t: String) -> bool: return t == "")], [6, true])
	await drag(there(box.position), there(box.end - Vector2i.ONE))
	eq(OW, "a box of mountains shuts them all", seen(shut).all(func(t: String) -> bool: return t == "wall"), true)
	eq(OW, "... which is said, with the names of some", [ed._status.text.begins_with("Link cannot get to 6 entrances now: "), ed._status.text.ends_with(" and 3 more."),
		shut.filter(func(c: Vector2i) -> bool: return ed.room_title(v.things_at(c)[0].room) in ed._status.text).size()], [true, true, 3])
	eq(OW, "... and fits on the line", ed._status.get_theme_font("font").get_string_size(ed._status.text, 0, -1, ed._status.get_theme_font_size("font_size")).x < ed._status.size.x, true)
	await press(KEY_Z, true)
	eq(OW, "taken back: nothing is said of it", ed._status.text, "")
	await push("Walls only")
	await press(KEY_R)
	await drag(there(box.position), there(box.end - Vector2i.ONE))
	eq(OW, "walls alone do the same, and say the same", ed._status.text.begins_with("Link cannot get to 6 entrances now: "), true)
	await press(KEY_Z, true)
	# an entrance in the lake of the North Castle, in a wall
	var lake := Vector2i(56, 91)
	await push("Water for the boots")
	await press(KEY_B)
	v.look_at_cell(lake)
	eq(OW, "the entrance in the lake is in a wall", seen([lake]), ["wall"])
	await click(there(lake))
	eq(OW, "water for the boots leads there, and that is said", [seen([lake]), ed._status.text], [["boots"], "With the boots Link gets to %s now." % v.words_at(lake)])
	await press(KEY_E)
	await click(there(lake))
	eq(OW, "... and without the mark he does not", [seen([lake]), ed._status.text], [["wall"], "Link cannot get to %s now." % v.words_at(lake)])
	await push("The ground")
	await press(KEY_B)
	while ed.p.can_undo():
		await press(KEY_Z, true)
	eq(OW, "all of it taken back", [since(was), since(was, OWBook.WALLS), since(was, OWBook.BOOTS), walls_as_in_the_game()], [{}, {}, {}, true])


## Link gets there, only with the boots, or not at all. By a copy with marks, and by drawing over water for the boots.
func three_states() -> void:
	var was := layers_now()
	var wood := Vector2i(60, 115)
	var by_boots: Vector2i = v._things.keys().filter(func(c: Vector2i) -> bool: return OWBook.tables(ed.p).boots.has(c))[0]
	var marked: Vector2i = OWBook.tables(ed.p).boots.keys().filter(func(c: Vector2i) -> bool: return v.things_at(c).is_empty())[0]
	await push("The ground")
	v.look_at_cell(marked)
	await press(KEY_S)
	await drag(there(marked), there(marked))
	await press(KEY_C, true)
	v.look_at_cell(wood)
	eq(OW, "an entrance in the woods, free", seen([wood]), [""])
	await click(there(wood))
	eq(OW, "a copied tile of water for the boots over it", [seen([wood]), ed._status.text], [["boots"], "Link gets to %s only with the boots now." % v.words_at(wood)])
	await push("Mountain")
	await click(there(wood))
	eq(OW, "a mountain over that", [seen([wood]), ed._status.text], [["wall"], "Link cannot get to %s now." % v.words_at(wood)])
	v.look_at_cell(by_boots)
	await push("Road")
	eq(OW, "an entrance in water for the boots", seen([by_boots]), ["boots"])
	await click(there(by_boots))
	eq(OW, "a road over it", [seen([by_boots]), ed._status.text], [[""], "There is no Water for the boots at %s any more." % v.words_at(by_boots)])
	while ed.p.can_undo():
		await press(KEY_Z, true)
	# two of them at once, one of each kind: the copy has a mark and dry land
	v.look_at_cell(wood)
	world.ground.with_wall.button_pressed = false
	await push("Water")
	await click(there(wood))
	eq(OW, "Water without its wall: he still gets there", seen([wood]), [""])
	await push("Water for the boots")
	await click(there(wood))
	eq(OW, "... and with the mark only with the boots", [seen([wood]), ed._status.text], [["boots"], "Link gets to %s only with the boots now." % v.words_at(wood)])
	world.ground.with_wall.button_pressed = true
	await push("The ground")
	while ed.p.can_undo():
		await press(KEY_Z, true)
	eq(OW, "all of these taken back", [since(was), since(was, OWBook.WALLS), since(was, OWBook.BOOTS)], [{}, {}, {}])


## What the line says is true only as long as it is so.
func lines_that_go() -> void:
	var a := Vector2i(70, 87)
	var b := Vector2i(74, 89)
	var select := func() -> void:
		await press(KEY_S)
		await drag(there(a), there(b))
	v.look_at_cell(Vector2i(72, 88))
	await select.call()
	await press(KEY_ESCAPE)
	eq(OW, "selected, Esc: nothing is", ed._status.text, "")
	await select.call()
	await press(KEY_A, true)
	eq(OW, "Ctrl+A: all of it is", ed._status.text.begins_with("256 x 256 tiles selected."), true)
	await press(KEY_ESCAPE)
	await select.call()
	await push("Walls only")
	eq(OW, "selected, then Walls only: the keys do something else", [v._box.has_area(), ed._status.text], [true, "5 x 3 tiles selected. Ctrl+C copies, Ctrl+X cuts the walls, Del takes the walls away."])
	await push("The ground")
	world.ground.with_wall.button_pressed = false
	eq(OW, "... or the switch", "(\"With wall\" is off)" in ed._status.text, true)
	world.ground.with_wall.button_pressed = true
	await press(KEY_C, true)
	await push("Road")
	eq(OW, "copied, then a road: a click puts that down", ed._status.text, "")
	var sheet: Control = world.ground._sheet
	await at_mid(sheet)
	var blank: int = v._blank.keys().filter(func(i: int) -> bool: return i >> 4 == 13)[0]
	await click(sheet.global_position + Vector2((blank & 15) * 16 + 8, 13 * 16 + 8))
	eq(OW, "no tile there", ed._status.text, "There is no tile here.")
	await click(there(a))
	eq(OW, "... until something is drawn", [steps(), ed._status.text], [1, ""])
	await press(KEY_Z, true)
	await press(KEY_F5)
	await press(KEY_Z, true)
	await push("Road")
	eq(OW, "as long as a place is asked for the line says so", [v.pick.is_valid(), ed._status.text], [true, "Click the place where Link should stand."])
	await press(KEY_ESCAPE)
	eq(OW, "nothing was chosen", ed._status.text, "Nothing was chosen.")
	await click(there(a))
	eq(OW, "... until something is drawn, too", [steps(), ed._status.text], [1, ""])
	await press(KEY_Z, true)
	await press(KEY_B)
	await push("Road")
	await click(there(a))
	await select.call()
	await press(KEY_Z, true)
	eq(OW, "Ctrl+Z: the tiles are still selected, and the line still says so", [v._box.has_area(), ed._status.text.begins_with("5 x 3 tiles selected.")], [true, true])
	await press(KEY_F5)
	await press(KEY_C, true)
	eq(OW, "F5, then a copy: the next click puts it down, no game starts", [v.pick.is_valid(), "A click puts them down." in ed._status.text], [false, true])
	v.mark(Vector2i(63, 87), OWBook.LEFT, "Link comes out here.")
	var said: String = ed._status.text
	await press(KEY_E)
	eq(OW, "where Link comes out stays said with another tool, as its mark on the map", [v.marked.is_empty(), ed._status.text == said, said != ""], [false, true, true])
	v.look_at_cell(HIDDEN)
	await press(KEY_B)
	await push("Mountain")
	await click(there(HIDDEN))
	said = ed._status.text
	await push("Road")
	eq(OW, "a warning is not taken away by another ground", ["Link cannot get to" in said, ed._status.text], [true, said])
	await press(KEY_Z, true)
	v.look_at_cell(Vector2i(72, 88))
	await select.call()
	await press(KEY_O)
	eq(OW, "back in the room it says nothing of the map", ed._status.text, "")
	await press(KEY_O)
	await press(KEY_B)


## With the boots the game puts water on every marked tile: a dock would be gone.
func docks() -> void:
	var was := layers_now()
	var all: Array = v._things.keys().filter(func(c: Vector2i) -> bool: return v.things_at(c)[0].kind == "dock")
	eq(OW, "the docks have nothing below them but water", [all.size(), all.all(func(c: Vector2i) -> bool: return was[OWBook.GROUND][c.y * 256 + c.x] == 0)], [14, true])
	var dock := Vector2i(101, 116)
	await push("Water for the boots")
	await press(KEY_B)
	v.look_at_cell(dock)
	await click(there(dock))
	eq(OW, "a dock takes no mark for the boots, and that is said", [since(was, OWBook.BOOTS), since(was, OWBook.WALLS), steps(), ed._status.text], [{}, {}, 0, ONLY_WATER + "1 tile is left out."])
	await press(KEY_G)
	v.look_at_cell(Vector2i(20, 12))
	await click(there(Vector2i(20, 12)))
	var boots := OWBook.tables(ed.p).boots
	eq(OW, "nor when all of the sea is filled", [boots.size() > 40000, all.filter(func(c: Vector2i) -> bool: return boots.has(c)), "tiles are left out." in ed._status.text], [true, [], true])
	# a copy with marks in it
	await push("The ground")
	await press(KEY_S)
	await drag(there(Vector2i(10, 10)), there(Vector2i(12, 12)))
	await press(KEY_C, true)
	await press(KEY_Z, true)
	v.look_at_cell(dock)
	await click(there(dock - Vector2i.ONE))
	boots = OWBook.tables(ed.p).boots
	eq(OW, "nor from a copy", [boots.has(dock), boots.has(dock + Vector2i.ONE)], [false, true])
	await press(KEY_B)
	while ed.p.can_undo():
		await press(KEY_Z, true)
	eq(OW, "all of it taken back again", [since(was), since(was, OWBook.WALLS), since(was, OWBook.BOOTS)], [{}, {}, {}])


static func _big(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)


# ------------------------------------------------------------------ 5. "Play from here"
func starting() -> void:
	var asked := []
	world.start = func(args: Array) -> void: asked.append(args)          # else the game would start
	var was := layers_now()
	v.look_at_cell(Vector2i(70, 91))
	await press(KEY_B)
	await push("Road")
	await press(KEY_F5)
	eq(OW, "F5 on the page asks for a place on the map", [world.visible, ed._status.text, asked], [true, "Click the place where Link should stand.", []])
	await click(there(Vector2i(67, 90)))
	eq(OW, "not in a wall: it says so and goes on waiting", [asked, ed._status.text, v.pick.is_valid()], [[], "Link cannot stand here: a wall. Click another place.", true])
	await click(there(Vector2i(70, 91)))
	eq(OW, "the game starts there, and nothing is drawn", [asked, since(was), v.pick.is_valid()], [[["--owcell=70,91"]], {}, false])
	asked.clear()
	await click(ed._top.play.get_global_rect().get_center())
	await press(KEY_ESCAPE)
	eq(OW, "Esc: no start, the page stays", [ed._status.text, v.pick.is_valid(), world.visible], ["Nothing was chosen.", false, true])
	await press(KEY_F5)
	await click(there(Vector2i(70, 91)), MOUSE_BUTTON_RIGHT)
	eq(OW, "so does the right button", [ed._status.text, v.pick.is_valid(), v.brush.tiles], ["Nothing was chosen.", false, [[OWBook.PICTURE, 0xF0, 0]]])
	await press(KEY_F5)
	await press(KEY_O)
	await press(KEY_O)
	eq(OW, "so does another page", [v.pick.is_valid(), world.visible, asked], [false, true, []])
	# water for the boots
	var boots: Vector2i = OWBook.tables(ed.p).boots.keys()[0]
	v.look_at_cell(boots)
	await press(KEY_F5)
	await click(there(boots))
	eq(OW, "in water for the boots only with them", [asked, ed._status.text], [[], "Link has no boots to stand on this water. Click another place."])
	ed._top.items.button_pressed = true
	await click(there(boots))
	eq(OW, "... with all items he has them", asked, [["--owcell=%d,%d" % [boots.x, boots.y]]])
	ed._top.items.button_pressed = false
	asked.clear()
	await press(KEY_ESCAPE)
	if not world.visible:
		await press(KEY_O)
	v.look_at_cell(Vector2i(20, 12))
	# the note on the other graphics
	eq(OW, "the map is the original's: nothing to say of the other graphics", world.note.visible, false)
	await push("Road")
	await click(there(Vector2i(20, 12)))
	eq(OW, "it is changed: they do not know it", [world.note.visible, "ALTERNATE OVERWORLD GRAPHICS" in world.note.text], [true, true])
	await press(KEY_Z, true)
	eq(OW, "taken back: no note", world.note.visible, false)


## An adventure with a picture of its own for the ground, half as high, and "Look for new tile pictures"
func own_pictures() -> void:
	var was := TileDB.ow_set
	var id: int = TileDB.resolve(OWBook.PICTURE, true)[0]
	var mine := Image.create_empty(256, 128, false, Image.FORMAT_RGBA8)
	mine.fill(Color.RED)
	TileDB.ow_set = TileSet.new()
	TileDB.ow_set.tile_size = Vector2i(16, 16)
	for i in was.get_source_count():
		var from := was.get_source(was.get_source_id(i)) as TileSetAtlasSource
		var to := TileSetAtlasSource.new()
		to.texture = ImageTexture.create_from_image(mine) if was.get_source_id(i) == id else from.texture
		to.texture_region_size = Vector2i(16, 16)
		TileDB.ow_set.add_source(to, was.get_source_id(i))
	var looks := func() -> Array: return [v.icon([OWBook.PICTURE, 0x20, 0]).get_image().get_pixel(4, 4) == Color.RED, v._blank.has(0x20), v._blank.has(0xF0)]
	eq(OW, "the ground has the built-in picture", looks.call(), [false, false, false])
	await press(KEY_O)
	await press(KEY_O)
	eq(OW, "the ground has the picture of the adventure, and none where that ends", [looks.call(), off_screen()], [[true, false, true], []])
	TileDB.ow_set = was
	await press(KEY_O)
	await press(KEY_O)
	eq(OW, "... and the built-in one again", [looks.call(), off_screen()], [[false, false, false], []])


## Holding `held` for a while; then where Link is
func walked(m: Node, from: Vector2i, held: int, n := 200) -> Vector2i:
	overworld(m, from)
	for i in n:
		step(m, 1, held)
	return m.ow_player.cell()


## A road through the sea with a mountain on it, and water for the boots behind, drawn by mouse, saved, and walked on
func walked_on() -> void:
	v.look_at_cell(Vector2i(20, 12))
	await press(KEY_B)
	await push("Road")
	await drag(there(Vector2i(10, 12)), there(Vector2i(20, 12)))
	await push("Mountain")
	await click(there(Vector2i(16, 12)))
	await push("Water for the boots")
	await drag(there(Vector2i(10, 13)), there(Vector2i(10, 15)))
	await push("The ground")
	await press(KEY_S, true)
	eq(OW, "saved: the map and nothing else", files(mod_dir).filter(func(f: String) -> bool: return not f.ends_with(".bak")), ["mod.json", "ow_tile_data/OvrwA_00.json"])
	ModInfo.edit = false
	var m := boot_main()
	enter(m, "_WestA_00", "", true)
	settle(m)
	eq(OW, "Link walks over the new road, up to the new mountain and not through it", walked(m, Vector2i(10, 12), GameInput.R), Vector2i(15, 12))
	eq(OW, "... nor from the other side", walked(m, Vector2i(20, 12), GameInput.L), Vector2i(17, 12))
	var items := Player.items
	Player.items = 0
	eq(OW, "without the boots he does not get into the water", walked(m, Vector2i(10, 12), GameInput.D), Vector2i(10, 12))
	Player.items = 8
	eq(OW, "with them he crosses what is marked, and no more", walked(m, Vector2i(10, 12), GameInput.D), Vector2i(10, 15))
	Player.items = items
	m.queue_free()
	await frames()
	ModInfo.edit = true
	while ed.p.can_undo():
		await press(KEY_Z, true)
	ed.p.save()
