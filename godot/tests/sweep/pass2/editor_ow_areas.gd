extends "res://tests/sweep/pass2/editor_ow_entrances.gd"
## The overworld page, tabs "Encounters" (OWPanels.Meetings) and "Names": areas and the names of the pause menu.

const MEET := "MEET"


func run() -> void:
	await open_page()
	await turn_to("Encounters")
	side = world.meetings
	which_counts()
	await areas()
	await the_wheel()
	await rooms_of_an_area()
	await painting_names()
	await done()


func zone(name: String, i := 0) -> Dictionary:
	return OWBook.zones(ed.p).filter(func(z: Dictionary) -> bool: return z.name == name)[i]


## The left button goes down at one place of the screen and moves to another one, without letting go
func pull(from: Vector2, by: Vector2) -> void:
	move(from)
	button(from, true)
	for i in 4:
		move(from + by * (i + 1) / 4.0)
	await frames()


## The colour that lies over a tile
func cover_at(c: Vector2i) -> Color:
	v.over.queue_redraw()
	await frames()
	return side._points.get_pixelv(c)


# ------------------------------------------------------------------ 1. areas
## Areas that lie on each other as nobody would lay them: on every tile the page names and paints the one that the game
## takes when Link is walking there.
func which_counts() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 15
	var m = load("res://scripts/main.gd").new()
	var one := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	var odd := []
	var both := 0
	for i in 60:
		var all := range(9).map(func(n: int) -> Dictionary: return {"id": n + 1, "name": "%s_%02d" % [["WestA", "EastA", "DthMt"][rng.randi() % 3], rng.randi_range(1, 4)],
			"rect": Rect2i(rng.randi_range(0, 30), rng.randi_range(0, 30), rng.randi_range(4, 20), rng.randi_range(4, 20))})
		m.ow_world = {"zones": all.map(func(z: Dictionary) -> Dictionary: return {"area": "_%s_" % z.name.left(5), "zone": z.name.right(2),
			"col": z.rect.position.x, "row": z.rect.position.y, "w": z.rect.size.x, "h": z.rect.size.y})}
		side._zones = all
		side._of = OWBook.tables(ed.p)
		side._paint(all.map(func(z: Dictionary) -> Array: return [z.name, z.rect]))
		for n in 100:
			var c := Vector2i(rng.randi_range(0, 50), rng.randi_range(0, 50))
			var its: String = m._ow_zone(m._ow_area(c.x, c.y), c).trim_prefix("_")
			one.fill(Color(side.colour(its), 0.33) if its != "" else Color.TRANSPARENT)
			if all.filter(func(z: Dictionary) -> bool: return z.rect.has_point(c)).size() > 1:
				both += 1
			if side.area_at(c) != its or side._points.get_pixelv(c) != one.get_pixel(0, 0):
				odd.append([i, c, its, side.area_at(c)])
	m.free()
	side._of = null
	side._drawn = []
	eq(MEET, "of areas on each other the page names and paints the one the game takes (%d such tiles)" % both, [both > 500, odd.size(), odd.slice(0, 3)], [true, 0, []])


func wheel(shift: bool) -> void:
	button(v.global_position + v._now, true, MOUSE_BUTTON_WHEEL_UP, false, shift)
	button(v.global_position + v._now, false, MOUSE_BUTTON_WHEEL_UP, false, shift)
	await frames()


## The wheel makes the map larger, or moves it, while an area is held: it goes with the hand, and the line says where to.
func the_wheel() -> void:
	v.zoom_to(1.0)
	var r: Rect2i = zone("DthMt_01").rect
	await push("Death Mountain 1")
	for shift: bool in [false, true]:
		v.look_at_cell(r.get_center())
		await frames()
		var from: Vector2 = v.global_position + v.px(Vector2(r.get_center()) + Vector2(0.5, 0.5))
		await pull(from, Vector2(10, -6) * 16)
		await wheel(shift)
		var by := v.cell(v._now) - r.get_center()
		eq(MEET, "the wheel%s: the area stays in the hand, and the line says so" % (" with Shift" if shift else ""),
			[by == Vector2i(10, -6), side._new.position - r.position, " from %d, %d to" % [r.position.x + by.x, r.position.y + by.y] in ed._status.text], [not shift, by, true])
		button(v.global_position + v._now, false)
		await frames()
		eq(MEET, "... let go: it is there", [zone("DthMt_01").rect.position - r.position, steps()], [by, 1])
		await undo_all()
		v.zoom_to(1.0)


func areas() -> void:
	eq(MEET, "nothing is chosen: it says what one can do", "Click an area on the map" in reads(), true)
	eq(MEET, "every area has a button, by its name in words", world.meetings._names.get_children().map(func(b: Button) -> String: return b.text),
		["Death Mountain 1", "Eastern Hyrule 1", "Eastern Hyrule 2", "Eastern Hyrule 3", "Eastern Hyrule 4", "Maze Island 1", "Western Hyrule 1", "Western Hyrule 2"])
	eq(MEET, "the room that is open in the editor has no name on the map here", v.from_room, "")
	v.zoom_to(1.0)
	var death := zone("DthMt_01")
	v.look_at_cell(death.rect.get_center())
	await click(there(death.rect.get_center()))
	eq(MEET, "a click on the map chooses one", [side.chosen().get("name"), blue()], ["DthMt_01", ["Death Mountain 1"]])
	eq(MEET, "the mouse says what happens on a tile", [v._get_tooltip(v.px(Vector2(1.5, 1.5))), v._get_tooltip(v.px(Vector2(70.5, 91.5)))],
		["%s" % side.tip(Vector2i(1, 1)), "Road in Western Hyrule 1: %s" % ed.room_title("_WestA_39")])
	# moved
	var r: Rect2i = death.rect
	await hold(r.get_center(), r.get_center() + Vector2i(4, 3))
	eq(MEET, "held: the line says where it would be", ed._status.text.begins_with("Let go: Death Mountain 1 reaches from %d, %d to %d, %d." % [r.position.x + 4, r.position.y + 3, r.end.x + 3, r.end.y + 2]), true)
	eq(MEET, "... and is seen there, but nothing has changed", [await cover_at(r.end + Vector2i(3, 2)) != Color.TRANSPARENT, steps()], [true, 0])
	await release(r.get_center() + Vector2i(4, 3))
	eq(MEET, "where it was no area is now, which the mouse says", [side.area_at(r.position), side.tip(r.position)], ["", "No area: nothing happens when a monster catches Link"])
	eq(MEET, "moved by four and three tiles, in one step", [zone("DthMt_01").rect, steps(), side.chosen().get("name")], [Rect2i(r.position + Vector2i(4, 3), r.size), 1, "DthMt_01"])
	await undo_all()
	eq(MEET, "taken back", zone("DthMt_01").rect, r)
	await hold(r.get_center(), r.get_center() + Vector2i(4, 0))
	move(v.global_position + v._from)
	button(v.global_position + v._from, false)
	await frames()
	eq(MEET, "let go where it was: no step, and nothing is said any more", [steps(), ed._status.text], [0, ""])
	# where two lie on each other: Western Hyrule is the last one in the map
	var other := ""
	var c := Vector2i.ZERO
	for x: Dictionary in OWBook.zones(ed.p):
		if x.name != "DthMt_01" and x.rect.intersects(Rect2i(r.position - Vector2i(0, 8), r.size)):
			other = x.name
			c = x.rect.intersection(Rect2i(r.position - Vector2i(0, 8), r.size)).get_center()
	v.look_at_cell(r.get_center())
	await hold(r.get_center(), r.get_center() - Vector2i(0, 8))
	eq(MEET, "over another one: which of them counts", ed._status.text.ends_with(" Where %s is as well, that one counts and Death Mountain 1 does nothing." % OWBook.zone_title(other)), true)
	await release(r.get_center() - Vector2i(0, 8))
	eq(MEET, "... is the one that is seen, and the one the game takes", [other.left(5), side.area_at(c), await cover_at(c) == await cover_at(r.get_center()), zone_of_the_game(c)], ["WestA", other, false, "_" + other])
	side.choose(0)
	await click(there(c))
	eq(MEET, "... and the one that a click chooses", side.chosen().get("name"), other)
	await undo_all()
	var maze: Dictionary = zone("MazIs_01")
	await push("Maze Island 1")
	eq(MEET, "Maze Island has road", side._there("MazIs_01").has("_PATH_"), true)
	maze.rect.position = Vector2i(60, 80)      # all of it is Western Hyrule
	OWBook.put_zone(ed.p, maze)
	await frames()
	eq(MEET, "wholly below another one all its grounds are grey", [side._there("MazIs_01"), "no such ground where this area counts" in reads()], [{}, true])
	maze.rect.position = r.position
	OWBook.put_zone(ed.p, maze)
	await push("Death Mountain 1")
	v.look_at_cell(r.get_center())
	await hold(r.get_center(), r.get_center() + Vector2i(2, 0))
	eq(MEET, "Death Mountain counts before Maze Island", ed._status.text.ends_with(" It counts before Maze Island 1."), true)
	await press(KEY_ESCAPE)
	await release(r.get_center())
	await undo_all()
	# edges
	v.look_at_cell(r.position)
	await frames()
	var corner: Vector2 = v.global_position + v.px(r.position)
	await pull(corner, Vector2(3, 5) * 16)
	button(corner + Vector2(3, 5) * 16, false)
	await frames()
	eq(MEET, "a corner makes it smaller", [zone("DthMt_01").rect, steps()], [Rect2i(r.position + Vector2i(3, 5), r.size - Vector2i(3, 5)), 1])
	await undo_all()
	v.look_at_cell(Vector2i(r.end.x, r.get_center().y))
	await frames()
	var edge: Vector2 = v.global_position + v.px(Vector2(r.end.x, r.get_center().y))
	await pull(edge, Vector2(5, 40) * 1.0 + Vector2(16 * 4, 0))
	eq(MEET, "an edge only to its side", side._new, Rect2i(r.position, r.size + Vector2i(4, 0)))
	await press(KEY_ESCAPE)
	button(edge, false)
	await frames()
	eq(MEET, "Esc: as it was", [zone("DthMt_01").rect, steps(), ed._status.text], [r, 0, "Nothing is changed."])
	await pull(edge, Vector2(-16 * 400, 0))
	eq(MEET, "one tile of it is always left", side._new.size.x, 1)
	await press(KEY_ESCAPE)
	button(edge, false)
	for k: Array in [[KEY_F5, false], [KEY_O, false], [KEY_S, true]]:
		await pull(edge, Vector2(64, 0))
		await press(k[0], k[1])
		button(edge + Vector2(64, 0), false)
		await frames()
		eq(MEET, "%s in the middle of it: as it was" % OS.get_keycode_string(k[0]), [zone("DthMt_01").rect, steps(), v._drag, ed.p._depth], [r, 0, "", 0])
		v.no_pick()
		if not world.visible:
			await press(KEY_O)
		v.look_at_cell(Vector2i(r.end.x, r.get_center().y))
		await frames()
	await press(KEY_DELETE)
	eq(MEET, "Del says that areas stay", [steps(), "not taken away" in ed._status.text], [0, true])
	await push("Maze Island 1")
	eq(MEET, "chosen by its button: moved into sight", [side.chosen().name, Rect2(Vector2.ZERO, v.size).intersects(v.box_of(side.chosen().rect))], ["MazIs_01", true])
	# as fast as the mouse
	var t := []
	for i in 40:
		var from := Time.get_ticks_usec()
		side._paint(OWBook.zones(ed.p).map(func(z: Dictionary) -> Array: return [z.name, z.rect]))
		t.append(Time.get_ticks_usec() - from)
	t.sort()
	note("an area that is dragged, for each step: %.1f ms" % (t[20] / 1000.0))


## As main.gd has it
func zone_of_the_game(c: Vector2i) -> String:
	var m = load("res://scripts/main.gd").new()
	m.ow_world = {"zones": OWBook.tables(ed.p).zones}
	var out: String = m._ow_zone(m._ow_area(c.x, c.y), c)
	m.free()
	return out


# ------------------------------------------------------------------ 2. the table
func rooms_of_an_area() -> void:
	await push("Western Hyrule 1")
	eq(MEET, "a row for each kind of ground, with the room", side.fields.values().map(func(b: Button) -> String: return b.text),
		["_WestA_22", "_WestA_1D", "_WestA_46", "_WestA_27", "_WestA_30", "_WestA_35", "_EastA_3C", "_WestA_39"].map(ed.room_title))
	eq(MEET, "it is said where monsters appear, and where nothing happens", ["\nOn a road none appear." in reads(), "On water, mountains and bridges none appear" in reads(), "no area" in reads(), "obody" in reads()], [true, true, true, false])

	eq(MEET, "... one with an entrance of its own for that names its room", [side.tip(Vector2i(163, 99)), side.tip(Vector2i(72, 213))],
		["_EastA_23", "_EastA_48"].map(func(r: String) -> String: return "A monster that catches Link here leads him into the entrance on this tile: %s" % ed.room_title(r)))
	await click(await at_mid(side.fields["_DESER"]))
	var shown: Array = ed.chooser._shown
	eq(MEET, "a list: as it is, a copy, no room, the rooms for encounters, all others", [ed.chooser.visible, shown[0], shown[1], shown[2], shown.slice(3, 34).all(func(r: String) -> bool: return RoomBook.number(ed.p.at(RoomBook.ROOMS, ["rooms", r]), "encounter") != 0), shown.size()],
		[true, "_WestA_1D", "+", "", true, RoomBook.all(ed.p).size() + 2])
	eq(MEET, "... no room is called that", ed.chooser.list.get_item_text(2), "No room")
	eq(MEET, "... at the one that is there, and from its first line on", [ed.chooser.list.get_selected_items()[0], ed.chooser.list.get_v_scroll_bar().value], [0, 0.0])
	ed.chooser.list.select(shown.find("_EastA_22"))
	ed.chooser._done()
	await frames()
	eq(MEET, "another room, in one step", [OWBook.encounters(ed.p)["WestA_01"]["_DESER"], steps(), side.fields["_DESER"].text], ["_EastA_22", 1, ed.room_title("_EastA_22")])
	await undo_all()
	eq(MEET, "taken back: the table shows it", side.fields["_DESER"].text, ed.room_title("_WestA_1D"))
	side.put("+", "WestA_01", "_DESER")
	await frames()
	var copy: String = OWBook.encounters(ed.p)["WestA_01"]["_DESER"]
	eq(MEET, "a copy of its room, for here alone, in one step", [RoomBook.is_new(ed.p, copy), RoomBook.rows(ed.p, copy) == RoomBook.rows(ed.p, "_WestA_1D"), steps(), OWBook.problems(ed.p) + RoomBook.problems(ed.p)], [true, true, 1, []])
	await undo_all()
	side.put("", "WestA_01", "_DESER")
	await frames()
	eq(MEET, "no room", [OWBook.encounters(ed.p)["WestA_01"].has("_DESER"), side.fields["_DESER"].text, steps(), ed._status.text],
		[false, "no room", 1, "Desert in Western Hyrule 1: no room now. Monsters appear all the same, but nothing happens when they catch Link."])
	side.put("", "WestA_01", "_PATH_")
	eq(MEET, "... on a road", ed._status.text, "Road in Western Hyrule 1: no room now. On a road no monsters appear, and nothing happens when one from beside it catches Link.")
	await undo_all()
	var broken := RoomBook.new_room(ed.p, "WestA", "_WestA_1D", true)
	side.put(broken, "WestA_01", "_DESER")
	ed.p.put(RoomBook.map_path(RoomBook.tile(ed.p, broken)), [], {})
	var n := steps()
	side.put("+", "WestA_01", "_DESER")
	eq(MEET, "a copy of a room whose map cannot be read: none is made, and the room stays", [OWBook.encounters(ed.p)["WestA_01"].get("_DESER"), steps() - n, ed._status.text],
		[broken, 0, "No room is made: the map of %s cannot be read." % broken])
	await undo_all()
	# a button is there as long as it speaks
	var there_yet := []
	var button_of: Button = world.meetings._names.get_children().filter(func(b: Button) -> bool: return b.text == "Eastern Hyrule 1")[0]
	button_of.pressed.connect(func() -> void: there_yet.append(button_of.is_inside_tree()))
	await click(await at_mid(button_of))
	eq(MEET, "a button for an area is built anew only when it has done with its signal", [there_yet, is_instance_valid(button_of), blue()], [[true], false, ["Eastern Hyrule 1"]])
	await push("Western Hyrule 1")
	side.put("_WestA_7", "WestA_01", "_DESER")
	eq(MEET, "a room with an entrance: what comes of that is said", "It has an entrance on the map too" in ed._status.text, true)
	await undo_all()

## Which music sets have more than one track for the overworld is said in the tab, in the words of the options.
func in_which_sets() -> void:
	var main: Script = load("res://scripts/main.gd")
	var usual := "_Overworld_Standard"
	var own := func(set_key: String) -> Array: return OWPanels.Names.MUSIC.filter(func(n: String) -> bool:
		return AudioSets.entry_fixed(main.ow_theme_for_area(n), set_key).file != AudioSets.entry_fixed(usual, set_key).file)
	var some := []                             # sets in which a name with a note sign has a track of its own
	var none := []
	for s: Dictionary in AudioSets.sets():
		if not AudioSets.is_random(s.key):     # there every theme gets one by chance
			(none if own.call(s.key).is_empty() else some).append(s.name)
	var said: Array = OWPanels.Names.SETS
	var is_said := func(set_name: String) -> bool: return said.any(func(t: String) -> bool: return set_name.begins_with(t))
	eq(NAMES, "every set with music for some names is named, and no other", [some.size(), some.all(is_said), none.any(is_said)], [7, true, false])
	eq(NAMES, "... each is there", said.all(func(t: String) -> bool: return some.any(func(set_name: String) -> bool: return set_name.begins_with(t))), true)
	var themes: Dictionary = JSON.parse_string(ModFiles.read("res://data/music.json")).themes
	eq(NAMES, "the set of a new player has one for all", OWPanels.Names.MUSIC.all(func(n: String) -> bool: return themes[main.ow_theme_for_area(n)].file == themes[usual].file), true)
	var text := reads()
	eq(NAMES, "the tab says so, with the name of the option", [said.all(func(t: String) -> bool: return t in text), "AUDIO SET" in text, AudioSets.set_display("_Default") in text], [true, true, true])


# ------------------------------------------------------------------ 3. names
const NAMES := "NAMES"
const FIRST_NAME := 257 + 160                  # the number of the first name in the map


func painting_names() -> void:
	await turn_to("Ground")
	await push("Walls only")
	await press(KEY_S)
	await turn_to("Names")
	var was := {OWBook.NAMES: OWBook.map(ed.p).layers[OWBook.layer(ed.p, OWBook.NAMES)].data.duplicate()}
	var changed := func() -> Dictionary:
		var out := {}
		var now: Array = OWBook.map(ed.p).layers[OWBook.layer(ed.p, OWBook.NAMES)].data
		for at in OWBook.unlike(was[OWBook.NAMES], now):
			out[Vector2i(at % 256, at / 256)] = int(now[at])
		return out
	eq(NAMES, "it draws, and says so", blue(), ["Draw"])
	eq(NAMES, "it is said when the pause menu writes these names, and where a room has its own", ["In an encounter on the map the pause menu writes" in reads(), "tab Room, \"Name in the pause menu\"" in reads(),
		"The pause menu writes ??? there then." in world.names.tools._all[OWView.Tool.ERASE].tooltip_text], [true, true, true])
	eq(NAMES, "all names, each once", world.names._all.size(), 32)
	eq(NAMES, "every button says its whole name", world.names._all.values().filter(func(b: Button) -> bool:
		return b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x + 14 + 20 > b.size.x).map(func(b: Button) -> String: return b.text), [])
	v.zoom_to(2.0)
	v.look_at_cell(Vector2i(20, 12))
	await click(there(Vector2i(20, 12)))
	eq(NAMES, "no name yet: it says so and draws nothing", [ed._status.text, steps()], ["Choose a name first.", 0])
	await push("Maze Island ♪")
	await drag(there(Vector2i(20, 12)), there(Vector2i(24, 12)))
	eq(NAMES, "a stroke of a name, one step", [changed.call(), steps(), ed._status.text], [all_of(cells_in(Rect2i(20, 12, 5, 1)), FIRST_NAME + 26), 1, ""])
	eq(NAMES, "... it has its colour, and is said below at the right", [v._names.get_pixel(22, 12).is_equal_approx(v._names.get_pixel(24, 12)), v._names.get_pixel(22, 12).a > 0, ed._where.text.begins_with("Maze Island")], [true, true, true])
	eq(NAMES, "... the game takes it for the menu and the music", OWBook.tables(ed.p).area_of[22 * 256 + 12], 26)
	await press(KEY_E)
	await click(there(Vector2i(22, 12)))
	eq(NAMES, "erased: no name", [changed.call().has(Vector2i(22, 12)), v._names.get_pixel(22, 12).a, OWBook.tables(ed.p).area_of[22 * 256 + 12]], [was[OWBook.NAMES][12 * 256 + 22] != 0, 0.0, -1])
	await undo_all()
	eq(NAMES, "taken back, on the screen too", [changed.call(), v._names.get_pixel(22, 12)], [{}, v.colour_of(OWBook.tables(ed.p).area_of[22 * 256 + 12])])
	# let go in between
	for k: Array in [[KEY_ESCAPE, false], [KEY_Z, true], [KEY_F5, false], [KEY_M, false]]:
		await hold(Vector2i(20, 12), Vector2i(24, 12))
		eq(NAMES, "while it is drawn it is seen", v._names.get_pixel(22, 12), v._names.get_pixel(24, 12))
		await press(k[0], k[1])
		await release(Vector2i(24, 12))
		await undo_all()
		eq(NAMES, "%s in the middle of a stroke: nothing half done" % OS.get_keycode_string(k[0]), [changed.call(), v._names.get_pixel(22, 12), v._drag, ed.p._depth], [{}, v.colour_of(OWBook.tables(ed.p).area_of[22 * 256 + 12]), "", 0])
		v.no_pick()
		if not world.visible:
			await press(KEY_O)
	# a whole patch, and the name that is there
	await click(there(NORTH), MOUSE_BUTTON_RIGHT)
	eq(NAMES, "where no name is the right button says so", ed._status.text, "There is no name here. Choose one.")
	var c := NORTH + Vector2i(8, 0)
	var there_now := OWBook.tables(ed.p).area_of[c.x * 256 + c.y]
	await click(there(c), MOUSE_BUTTON_RIGHT)
	eq(NAMES, "the right button takes the name that is there", [v.area_name, blue(), steps()], [there_now, ["Draw", OWMapTables.AREA_NAMES[there_now].capitalize()], 0])
	await push("Dragmire ♪")
	await press(KEY_G)
	var all := Array(OWBook.tables(ed.p).area_of).count(there_now)
	await click(there(c))
	eq(NAMES, "Fill: all of this name that hangs together", [changed.call().size() > 100, changed.call().size() <= all, changed.call().values().all(func(n: int) -> bool: return n == FIRST_NAME + 31), steps()], [true, true, true, 1])
	await undo_all()
	await press(KEY_R)
	await drag(there(NORTH), there(NORTH + Vector2i(3, 2)))
	eq(NAMES, "Box", [changed.call(), steps()], [all_of(cells_in(Rect2i(NORTH, Vector2i(4, 3))), FIRST_NAME + 31), 1])
	await undo_all()
	for k: Array in [[KEY_S, false], [KEY_A, true], [KEY_C, true], [KEY_X, true], [KEY_V, true], [KEY_DELETE, false]]:
		ed.say("")
		await press(k[0], k[1])
		eq(NAMES, "%s is for the ground, and says so" % OS.get_keycode_string(k[0]), [steps(), v._box, v.tool, ed._status.text], [0, Rect2i(), OWView.Tool.BOX, "Tiles are chosen and copied in the tab Ground."])
	ed.say("")
	await choose("Edit", "Paste")
	eq(NAMES, "so does the menu", ed._status.text, "Tiles are chosen and copied in the tab Ground.")
	# the names on the map
	await press(KEY_G)
	v.look_at_cell(Vector2i(20, 12))
	await frames()
	var from := Time.get_ticks_usec()
	await click(there(Vector2i(20, 12)))
	note("names: %d tiles filled in %.1f ms, the frames for the click among them" % [changed.call().size(), (Time.get_ticks_usec() - from) / 1000.0])
	await undo_all()
	await press(KEY_R)
	v.fit()
	await frames()
	eq(NAMES, "the largest names are written on the map", [v._labels.size() > 8, v._labels.all(func(l: Array) -> bool: return Rect2(Vector2.ZERO, v.size).has_point(l[1]))], [true, true])
	var t := Time.get_ticks_usec()
	v._find_patches()
	var t2 := Time.get_ticks_usec()
	v._place_labels()
	note("names: what hangs together %.1f ms (once for each change), where to write them %.1f ms (while the map moves)" % [(t2 - t) / 1000.0, (Time.get_ticks_usec() - t2) / 1000.0])
	# the music, as the game has it
	var main: Script = load("res://scripts/main.gd")
	eq(NAMES, "those with ♪ are the ones with music of their own", OWMapTables.AREA_NAMES.filter(func(n: String) -> bool: return main.ow_theme_for_area(n) != "_Overworld_Standard").all(func(n: String) -> bool: return n in OWPanels.Names.MUSIC)
		and OWPanels.Names.MUSIC.all(func(n: String) -> bool: return main.ow_theme_for_area(n) != "_Overworld_Standard"), true)
	in_which_sets()
	await turn_to("Ground")
	eq(NAMES, "back in the tab Ground everything is as before", [v.what, blue()], [OWBook.WALLS, ["Box", "Walls only"]])
	ed.p.save()
