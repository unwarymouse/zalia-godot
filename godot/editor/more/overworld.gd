extends RefCounted
## Room, "Overworld" (key O): the map of the overworld in the place of the rooms. The map itself is OWView, what is read
## and written OWBook.

var page: Page


func _init(editor: Editor) -> void:
	page = Page.new(editor)
	editor.add_page("overworld", page)
	editor.menu.add("Room", [["Overworld", page.turn, "O", {"on": func() -> bool: return page.visible}]])


## Tab "Ground": the tools, the ground by its name, and the picture with all of its tiles
class Ground extends VBoxContainer:
	const TOOLS := [[OWView.Tool.PAINT, "Draw", "B"], [OWView.Tool.ERASE, "Erase", "E"], [OWView.Tool.FILL, "Fill", "G"], [OWView.Tool.BOX, "Box", "R"],
		[OWView.Tool.PICK, "Pick", "I"], [OWView.Tool.SELECT, "Select", "S"]]
	## What nearly all of the original's map is made of: [name, or that in OWBook.GROUNDS, picture, tile]. Of several tiles
	## for one ground (32 to 35 are a field) it is the one that the original has most. It strews the others in without a
	## rule; those that make whole places of their own have a button too.
	const KINDS := [["Water"], ["Shallow water", OWBook.WATER, 0x84], ["_FIELD", OWBook.PICTURE, 0x20], ["_FORES", OWBook.PICTURE, 0x30],
		["Dark forest", OWBook.PICTURE, 0x33], ["Mountain", OWBook.PICTURE, 0x10], ["_PATH_", OWBook.PICTURE, 0xF0], ["Road with stones", OWBook.PICTURE, 0xD4],
		["_DESER", OWBook.PICTURE, 0x24], ["Stony desert", OWBook.PICTURE, 0xD5], ["_BEACH", OWBook.PICTURE, 0x40], ["_SWAMP", OWBook.PICTURE, 0x38],
		["_CEMET", OWBook.PICTURE, 0x2C], ["_VOLCA", OWBook.PICTURE, 0x28], ["Bridge ↔", OWBook.PICTURE, 0xB2], ["Bridge ↕", OWBook.PICTURE, 0xB3],
		["Rocks in water", OWBook.PICTURE, 0x08], ["Rocks in shallows", OWBook.PICTURE, 0x0A]]

	## What is drawn on: [layer, its button, what to say of it in the place of the ground]
	const ON := [[OWBook.GROUND, "The ground", ""],
		[OWBook.WALLS, "Walls only", "Draw: Link cannot walk there (red stripes).\nErase: he can.\nThe ground stays as it is."],
		[OWBook.BOOTS, "Water for the boots", "Draw: Water, not Shallow water, that Link crosses as soon as he has the boots (white stripes).\nErase: he does not cross it."]]

	var ed: Editor
	var view: OWView
	var with_wall := CheckBox.new()
	var _on := {}
	var _about := Label.new()
	var _of_ground: Array[Control] = []        # what is seen only when that is drawn
	var tools: OWPanels.Tools
	var _grounds := GridContainer.new()
	var _sheet := Control.new()
	var _a := OWView.NOWHERE                   # the tiles that are marked in the picture, from here
	var _b := OWView.NOWHERE                   # ... to here
	var _taken := {}                           # the brush that was made of them,
	var _taken_at := []                        # ... and where they are: [_a, _b]
	var _made_of: TileSet

	func _init(editor: Editor, map: OWView) -> void:
		ed = editor
		view = map
		name = "Ground"
		tools = OWPanels.Tools.new(ed, view, TOOLS, "What is erased is Water again.")
		add_child(tools)
		add_child(ed.heading("Draw on"))
		var row := HFlowContainer.new()
		add_child(row)
		for w: Array in ON:
			_on[w[0]] = ed.choice(w[1], func() -> void: _draw_on(w[0]))
			row.add_child(_on[w[0]])
		_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(_about)
		with_wall.text = "With wall"
		with_wall.tooltip_text = "Mountain and Water (not Shallow water) bring their wall along, other ground takes it away: Link cannot walk there, or he can.\nOff: only the picture changes. The walls are shown by \"Walls\" at the top."
		with_wall.focus_mode = FOCUS_NONE
		with_wall.button_pressed = view.with_wall
		with_wall.toggled.connect(func(on: bool) -> void:
			view.with_wall = on
			view.chosen.emit())
		add_child(with_wall)
		var scroll := ScrollContainer.new()    # one for both: in a small window neither pushes the other out
		scroll.size_flags_vertical = SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scroll)
		var tiles := VBoxContainer.new()
		tiles.size_flags_horizontal = SIZE_EXPAND_FILL
		scroll.add_child(tiles)
		_grounds.columns = 2
		tiles.add_child(_grounds)
		for k: Array in KINDS:
			var b := ed.choice(OWBook.GROUNDS.get(k[0], k[0]), func() -> void: view.take({"w": 1, "h": 1, "tiles": [_code(k)]}))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			_grounds.add_child(b)
		tiles.add_child(ed.heading("All tiles"))
		var only := ed.label("Towns and caves from here are only pictures. Entrances are made in the tab Entrances. The hammer breaks boulders and cuts Forest.")
		only.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
		only.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tiles.add_child(only)
		_sheet.custom_minimum_size = Vector2(16, 16) * OWView.TILE
		_sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sheet.draw.connect(_draw_sheet)
		_sheet.gui_input.connect(_sheet_input)
		tiles.add_child(_sheet)
		_of_ground.assign([with_wall, scroll])
		view.chosen.connect(refresh)

	func _draw_on(layer: String) -> void:
		view.what = layer
		if view.tool in [OWView.Tool.PICK, OWView.Tool.SELECT]:
			view.tool = OWView.Tool.PAINT
		view.over.queue_redraw()
		view.chosen.emit()

	static func _code(kind: Array) -> Array:
		return [kind[1], kind[2], 0] if kind.size() > 1 else []

	func refresh() -> void:
		tools.refresh()
		for w: Array in ON:
			_on[w[0]].set_pressed_no_signal(w[0] == view.what)
			if w[0] == view.what:
				_about.text = w[2]
				_about.visible = w[2] != ""
		for c in _of_ground:
			c.visible = view.what == OWBook.GROUND
		if _made_of != view._made_of:          # the pictures are there only when the page was opened
			_made_of = view._made_of
			for i in KINDS.size():
				_grounds.get_child(i).icon = view.icon(_code(KINDS[i]))
				_grounds.get_child(i).tooltip_text = _meets(_code(KINDS[i]))
		var one: Array = view.brush.tiles if view.brush.get("tiles", []).size() == 1 else []
		for i in KINDS.size():
			_grounds.get_child(i).set_pressed_no_signal(not one.is_empty() and _is_kind(one[0], KINDS[i]))
		if not is_same(view.brush, _taken):
			_a = OWView.NOWHERE
			if not one.is_empty() and not one[0].is_empty() and one[0][0] == OWBook.PICTURE:
				_a = Vector2i(int(one[0][1]) & 15, int(one[0][1]) >> 4)
			_b = _a
		_sheet.queue_redraw()

	## Which encounters Link has on this ground (main.gd, _ow_biome)
	func _meets(code: Array) -> String:
		var all = ed.p.data(OWBook.MEETINGS)
		var tiles = all.get("biome_tiles") if all is Dictionary and not code.is_empty() and code[0] == OWBook.PICTURE else null
		for g in tiles if tiles is Dictionary else {}:
			if tiles[g] is Array and tiles[g].any(func(t: Variant) -> bool: return t is float and int(t) == code[1]):
				return "Encounters as in \"%s\"" % OWBook.GROUNDS.get(g, g)
		return "No encounters"

	## Deep water stands in the map as nothing, or as its tile.
	static func _is_kind(code: Array, kind: Array) -> bool:
		return code == _code(kind) or kind.size() == 1 and code == [OWBook.WATER, OWMapTables.WATER & 255, 0]

	func _draw_sheet() -> void:
		if _made_of == null:
			return
		for i in 256:
			var box := Rect2(OWView._place_in(i))
			if view._blank.has(i):
				_sheet.draw_rect(box, Color(0, 0, 0, 0.25))
			else:
				_sheet.draw_texture_rect_region(view.texture_of([OWBook.PICTURE, i, 0]), box, box)
		if _a != OWView.NOWHERE:
			_sheet.draw_rect(Rect2(OWView._area(_a, _b).position * OWView.TILE, OWView._area(_a, _b).size * OWView.TILE), Color.YELLOW, false, 2.0)

	func _sheet_input(ev: InputEvent) -> void:
		var at := Vector2i(((ev.position if ev is InputEventMouse else Vector2.ZERO) / OWView.TILE).floor()).clamp(Vector2i.ZERO, Vector2i(15, 15))
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_a = at
			_b = at
			if not ev.pressed:
				_take()
		elif ev is InputEventMouseMotion and ev.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_b = at
		_sheet.queue_redraw()

	## The marked tiles become the brush.
	func _take() -> void:
		var r := OWView._area(_a, _b)
		var tiles := OWView._cells(r).map(func(c: Vector2i) -> Array: return [OWBook.PICTURE, c.y * 16 + c.x, 0])
		if tiles.any(func(t: Array) -> bool: return view._blank.has(t[1])):
			view._tell("There is no tile here.", true)
			if is_same(view.brush, _taken) and not _taken.is_empty():        # still in use
				_a = _taken_at[0]
				_b = _taken_at[1]
			refresh()
			return
		_taken_at = [_a, _b]
		_taken = {"w": r.size.x, "h": r.size.y, "tiles": tiles}
		view.take(_taken)


class Page extends VBoxContainer:
	const BOOTS := 8                           # Player.items

	var ed: Editor
	var view: OWView
	var tabs := TabContainer.new()             # each with a refresh(), as those of the rooms
	var ground: Ground
	var entrances: OWPanels.Entrances
	var meetings: OWPanels.Meetings
	var names: OWPanels.Names
	var note := Label.new()
	var hint: Label                            # at the top: what the mouse does with the tab in front
	var start := func(args: Array) -> void: ed.play(args)      # a test has its own
	var _was_open := false                     # since it was opened, refresh() only shows what has changed
	var _ever := false
	var _before := OWBook.GROUND               # what the tab "Ground" draws on, while the one for names is in front

	func _init(editor: Editor) -> void:
		ed = editor
		view = OWView.new(ed)
		var top := HBoxContainer.new()
		add_child(top)
		top.add_child(ed.button("Back to the room", ed.close_values, "Esc or O"))
		var all := ed.button("Show all of it", view.fit)
		all.name = "All"
		top.add_child(all)
		hint = ed.label("")
		hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
		hint.clip_text = true                  # a narrow window
		hint.size_flags_horizontal = SIZE_EXPAND_FILL
		top.add_child(hint)
		view.size_flags_horizontal = SIZE_EXPAND_FILL
		view.size_flags_vertical = SIZE_EXPAND_FILL
		view.custom_minimum_size.x = 300
		var split := HSplitContainer.new()
		split.size_flags_vertical = SIZE_EXPAND_FILL
		add_child(split)
		split.add_child(view)
		var side := VBoxContainer.new()
		split.add_child(side)
		tabs.custom_minimum_size.x = 356
		tabs.size_flags_vertical = SIZE_EXPAND_FILL
		tabs.tab_focus_mode = FOCUS_NONE
		side.add_child(tabs)
		note.text = "The option ALTERNATE OVERWORLD GRAPHICS shows the original map, not your changes."
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
		side.add_child(note)
		ground = Ground.new(ed, view)
		tabs.add_child(ground)
		entrances = OWPanels.Entrances.new(ed, view)
		tabs.add_child(entrances)
		meetings = OWPanels.Meetings.new(ed, view)
		tabs.add_child(meetings)
		names = OWPanels.Names.new(ed, view)
		tabs.add_child(names)
		tabs.tab_changed.connect(func(_i: int) -> void: _tab())
		_tab()
		visibility_changed.connect(func() -> void:
			if not visible:
				_was_open = false
				ed._where.text = ""            # it speaks of the overworld until the mouse is over the room
				view.leave())

	## Another tab is in front: nothing goes on of what the one before had begun, and the left button is for this one.
	func _tab() -> void:
		view.leave()
		var tab := tabs.get_current_tab_control()
		view.hand = tab as OWPanels.Hand
		if tab == names and view.what != OWBook.NAMES:
			_before = view.what
			view.what = OWBook.NAMES
			if view.tool == OWView.Tool.SELECT:
				view.tool = OWView.Tool.PAINT
		elif tab != names and view.what == OWBook.NAMES:
			view.what = _before
		hint.text = {ground: "The left button draws, the right one takes the ground that is there. The middle one or Space moves the map.",
			entrances: "Drag an entrance to move it. The middle button or Space moves the map, so does the left one where nothing stands.",
			meetings: "The left button takes hold of areas and their edges. The middle one or Space moves the map.",
			names: "The left button draws, the right one takes the name that is there. The middle one or Space moves the map."}[tab]
		if view._shown != null:
			_beside()
			tab.refresh()

	## The entrance of the room that is open has its name beside it, but not among the names of areas.
	func _beside() -> void:
		view.from_room = ed.view.room if tabs.get_current_tab_control() in [ground, entrances] else ""

	## The menu and the key
	func turn() -> void:
		if visible:
			ed.close_values()
		else:
			ed.open_page("overworld")

	func refresh() -> void:
		view.refresh()
		tabs.get_current_tab_control().refresh()
		note.visible = ed.p.is_mine(OWBook.PATH)
		_beside()                              # undo of a new room opens the one before it, behind this page
		if not _was_open:
			_was_open = true
			var c := place_of(ed.view.room)
			if c != OWView.NOWHERE or not _ever:
				view.look_at_cell(c if c != OWView.NOWHERE else OWBook.tables(ed.p).places.get("_North_Palace01", Vector2i(128, 128)))
			_ever = true
			entrances.choose_room(ed.view.room)

	## Where the entrance of this room is, or else where the pause map shows it. NOWHERE = it has no place
	func place_of(room: String) -> Vector2i:
		for e: Dictionary in OWBook.entrances(ed.p):
			if e.room == room:
				return e.cell
		return OWBook.tables(ed.p).rooms.get(OWMapTables.full(room), OWView.NOWHERE)

	func _to_front(tab: Control) -> void:
		ed.open_page("overworld")
		tabs.current_tab = tabs.get_tab_idx_from_control(tab)

	## "Go there" at a door to the overworld: the page with the place where Link comes out by it, and its entrance. If the
	## map does not say where that is, he is asked to show the place. false = there is none to show: by the door of an
	## encounter Link comes out where he was.
	func show_door(exit_name: String) -> bool:
		var at := RoomBook.find_exit(ed.p, exit_name)
		if at.is_empty() or RoomBook.number(ed.p.at(RoomBook.ROOMS, ["rooms", at[0]]), "encounter") != 0:
			return false
		_to_front(entrances)
		var door := "the %s of %s" % [RoomBook.WAYS[RoomBook.way(at[1])].to_lower(), ed.room_title(at[0])]
		var l = OWBook.tables(ed.p).landings.get(OWMapTables.full(exit_name, 2))
		if l == null:
			entrances.choose(0)
			entrances.choose_room(at[0])
			var c := place_of(at[0])
			if c != OWView.NOWHERE:
				view.look_at_cell(c)
			view._tell("The map does not say where Link comes out by %s: he stands near the North Castle then." % door)
			ed.sure("The map does not say where Link comes out by %s, so he stands near the North Castle then.\nWill you show the place? A click on an entrance of this room or on an empty tile is enough." % door,
				func() -> void: entrances.make(exit_name))
			return true
		for e: Dictionary in OWBook.entrances(ed.p):
			if e.lands.any(func(x: Dictionary) -> bool: return OWMapTables.full(x.door, 2) == OWMapTables.full(exit_name, 2) and e.cell + x.by == l[0]):
				entrances.choose(e.id)
		view.mark(l[0], l[1], "Link comes out here by %s." % door)
		return true

	## A click in the list of problems: `e` as OWBook.problems has it
	func show_problem(e: Dictionary) -> void:
		if e.has("door") and show_door(e.door):
			if not view.marked.is_empty():     # else it asks for the place
				view._tell(e.text + ".")
			return
		_to_front(meetings if e.tab == "Encounters" else entrances)
		if e.has("zone"):
			meetings.show_area(e.zone)
		if e.tab == "Entrances":
			entrances.choose(0)                # what was chosen before has nothing to do with it
		if e.has("cell"):
			view.look_at_cell(e.cell)
			var all: Array = view.things_at(e.cell)
			var words: PackedStringArray = e.text.replace(",", " ").split(" ")
			var its := all.filter(func(x: Dictionary) -> bool: return x.get("room", "") in words)     # of two the one it is about
			if e.tab == "Entrances" and not all.is_empty():
				entrances.choose((its + all)[0].id)
		view._tell(e.text if e.text.ends_with(".") else e.text + ".")

	# -------------------------------------------------------------- "Play from here"
	func play_here() -> void:
		view.pick = _start_at
		ed.say("Click the place where Link should stand.")

	func _start_at(c: Vector2i) -> void:
		var t := OWBook.tables(ed.p)
		var why := ""
		if t.boots.has(c):
			if not _has_boots():
				why = "Link has no boots to stand on this water."
		elif t.walls[c.x * OWBook.SIZE + c.y] != 0:
			why = "Link cannot stand here: a wall."
		if why != "":
			view.pick = _start_at
			ed.say(why + " Click another place.")
			return
		ed.say("")
		start.call(["--owcell=%d,%d" % [c.x, c.y]])

	## Will Link have the boots in this test? The last --items= counts, and what a new game of the adventure gives him,
	## unless "What Link has in a test" says all that he has.
	func _has_boots() -> bool:
		var has := 0
		var args := ed.trial(["-"])
		for a in args:
			if a.begins_with("--items="):
				has = int(a.get_slice("=", 1))
		var first = ed.p.data(Balance.FILE)
		var given = first.get("start", {}).get("items", []) if first is Dictionary and first.get("start") is Dictionary else []
		return has & BOOTS != 0 or given is Array and "BOOTS" in given and not Array(args).any(func(a: String) -> bool: return a.begins_with("--link="))

	# -------------------------------------------------------------- keys
	func _unhandled_key_input(ev: InputEvent) -> void:
		if not ev.pressed:
			return
		var plain: bool = not (ev.ctrl_pressed or ev.alt_pressed or ev.meta_pressed or ev.shift_pressed)
		if ev.keycode == KEY_O and plain:
			var f := get_viewport().gui_get_focus_owner()
			if ev.echo or f is LineEdit and f.is_editing() or f is TextEdit or ed.view._drag != "":
				return
			turn()
		elif not visible or ev.echo and not ev.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN] or not view.key(ev):
			return
		get_viewport().set_input_as_handled()
