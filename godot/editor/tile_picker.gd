class_name TilePicker
extends VBoxContainer
## Tab "Tiles": tools, layers, and the tiles of one picture in the colours of the chosen layer.

const SCALE := 2
const WALLS := [[1, "Wall", "Nothing gets through."], [2, "Platform", "Can be jumped through from below."]]
const WITH := [[RoomView.Wall.USUAL, "as the original has it"], [RoomView.Wall.WALL, "always a wall"],
	[RoomView.Wall.PLATFORM, "always a platform"], [RoomView.Wall.NONE, "nothing, only the picture"]]
## What the name of a layer can say besides place and colours: [name, mark, for layers behind Link too]
const MEANINGS := [["Nothing special", ""], ["Water, deep (Link drowns)", "LIQUID_01 DIR_01 SPEED_04"], ["Water, shallow", "LIQUID_02 DIR_01 SPEED_04"],
	["Liquid without effect", "LIQUID_03 DIR_01 SPEED_02"], ["Spikes", "SPIKE01_01"], ["Breaks under the sword (with the glove)", "BREAK__01"],
	["Crumbles when Link stands on it", "BREAK__02"], ["Not seen in the dark (room without light)", "HIDDEN_01"], ["Bushes that burn", "BURNABLE_01"]]

var ed: Editor
var view: RoomView
var _tools := {}
var _layers := ItemList.new()
var _of: Array[int] = []                       # layer of each line
var _set := OptionButton.new()
var _sheet := TextureRect.new()
var _mark := Control.new()
var _walls := HBoxContainer.new()
var _with: OptionButton
var _scroll := ScrollContainer.new()
var _a := Vector2i(-1, -1)
var _b := Vector2i(-1, -1)
var _of_mark := ""                             # the picture in which these two are
var _names := []
var _dialog := ConfirmationDialog.new()
var _new := {}


func _init(editor: Editor, room_view: RoomView) -> void:
	ed = editor
	view = room_view
	name = "Tiles"
	var row := HFlowContainer.new()
	add_child(row)
	for t in [[RoomView.Tool.PAINT, "Draw", "B"], [RoomView.Tool.ERASE, "Erase", "E"], [RoomView.Tool.FILL, "Fill", "G"], [RoomView.Tool.BOX, "Box", "R"],
			[RoomView.Tool.PICK, "Pick", "I"], [RoomView.Tool.SELECT, "Select", "S"]]:
		var b := ed.choice(t[1], func() -> void: _tool(t[0]), "Key %s" % t[2])
		_tools[t[0]] = b
		row.add_child(b)
	row.add_child(ed.button("Flip ↔", func() -> void: view.flip(true), "Key X"))
	row.add_child(ed.button("Flip ↕", func() -> void: view.flip(false), "Key Y"))
	add_child(ed.heading("Layers (the uppermost is nearest)"))
	_layers.custom_minimum_size.y = 170
	_layers.focus_mode = FOCUS_NONE
	_layers.item_selected.connect(func(i: int) -> void: _choose_layer(_of[i]))
	_layers.item_activated.connect(func(i: int) -> void: _hide(_of[i]))
	_layers.tooltip_text = "Double click hides or shows a layer."
	add_child(_layers)
	row = HFlowContainer.new()
	add_child(row)
	row.add_child(ed.button("Show / hide", func() -> void: _hide(view.layer)))
	row.add_child(ed.button("Only this one", _only))
	row.add_child(ed.button("New...", _ask_layer))
	row.add_child(ed.button("Change...", _ask_layer.bind(true)))
	row.add_child(ed.button("Delete", _delete))
	add_child(ed.heading("Tiles"))
	_set.item_selected.connect(func(_i: int) -> void: _show_set())
	_set.fit_to_longest_item = false
	_set.focus_mode = FOCUS_NONE
	add_child(_set)
	var with := HBoxContainer.new()
	with.add_child(ed.label("Into the walls goes"))
	_with = ed.options(WITH, view.wall_with, func(kind: Variant) -> void: view.wall_with = kind as RoomView.Wall)
	_with.tooltip_text = "Ground behind Link brings its wall along. Erased or drawn over, it takes it away.\nOther tiles leave the walls alone. All this also while the walls are hidden."
	_with.size_flags_horizontal = SIZE_EXPAND_FILL
	with.add_child(_with)
	add_child(with)
	for w in WALLS:
		var b := ed.choice(w[1], func() -> void: _wall(w[0]), w[2])
		b.add_theme_color_override("font_color", Color(RoomView.WALL_COLORS[w[0]], 1).lightened(0.3))
		_walls.add_child(b)
	add_child(_walls)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_scroll)
	_sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sheet.stretch_mode = TextureRect.STRETCH_SCALE
	_sheet.gui_input.connect(_sheet_input)
	_scroll.add_child(_sheet)
	_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mark.draw.connect(_draw_mark)
	_sheet.add_child(_mark)
	_layer_dialog()
	view.picked_tile.connect(_picked)


func _tool(t: int) -> void:
	view.tool = t
	refresh()


## Everything as the view has it
func refresh() -> void:
	for t in _tools:
		_tools[t].set_pressed_no_signal(t == view.tool)
	for i in WALLS.size():
		_walls.get_child(i).set_pressed_no_signal(_is_wall_brush() and view.brush.parts[-1][0][1] == WALLS[i][0])
	_layers.clear()
	_of.clear()
	var m := view.map()
	if m.is_empty():
		return
	var walls := RoomBook.walls_layer(m)
	var order: Array = range(m.layers.size())
	order.reverse()
	if walls >= 0:
		order.erase(walls)
		order.push_front(walls)
	for i: int in order:
		if i != walls and not RoomBook.is_drawn(m.layers[i]):
			continue
		var off: bool = view.off_layers.has(i) or i == walls and not view.show_walls
		_of.append(i)
		_layers.add_item(("Walls" if i == walls else describe(str(m.layers[i].name))) + ("   (hidden)" if off else ""))
		_layers.set_item_tooltip(-1, str(m.layers[i].name))
		if off:
			_layers.set_item_custom_fg_color(-1, Color(1, 1, 1, 0.4))
		if i == view.layer:
			_layers.select(_layers.item_count - 1)
	_layers.ensure_current_is_visible()
	_with.select(WITH.find_custom(func(e: Array) -> bool: return e[0] == view.wall_with))
	_with.disabled = walls < 0 or view.layer < 0 or view.layer >= m.layers.size() or not str(m.layers[view.layer].name).begins_with("BG")
	_fill_sets(m)


## BG0704 LIQUID_01 ... in words
static func describe(n: String) -> String:
	var out := "%s Link, depth %d, colours %d" % ["In front of" if n.begins_with("FG") else "Behind", n.substr(2, 2).to_int(), posmod(n.substr(4, 2).hex_to_int() - 1, 4) + 1]
	for w in [["LIQUID_01", "deep water"], ["LIQUID_02", "shallow water"], ["LIQUID_03", "liquid"], ["SPIKE", "spikes"], ["BREAK__01", "breaks"],
			["BREAK__02", "crumbles"], ["BREAK__03", "breaks and comes back"], ["BREAK__04", "crumbles and comes back"], ["HIDDEN", "not seen in the dark"],
			["BURNABLE", "burns"], ["BGWALL", "back wall"], ["FGWALL", "wall"], ["PILLAR", "pillars"], ["STATUE", "statues"], ["WINDOW", "windows"], ["GRASS", "grass"], ["GROUND", "ground"],
			["CURTAIN", "curtains"], ["TREE", "trees"], ["DOOR", "door"], ["CHAIN", "chain"], ["BRIDGE", "bridge"], ["FENCE", "fence"], ["BUSH", "bushes"]]:
		if w[0] in n:
			out += ", " + w[1]
	return out


func _choose_layer(i: int) -> void:
	view.layer = i
	var walls := i == RoomBook.walls_layer(view.map())
	if walls and not _is_wall_brush():
		_wall(1)
	elif not walls and _is_wall_brush():
		view.brush = {}
		if marked().has_area():
			_take()
	view.over.queue_redraw()
	refresh()


func _is_wall_brush() -> bool:
	var part = view.brush.get("parts", {}).get(-1)
	return part != null and not part[0].is_empty() and part[0][0] == RoomBook.MARKER


func _wall(kind: int) -> void:
	view.brush = {"w": 1, "h": 1, "parts": {-1: [[RoomBook.MARKER, kind, 0]]}}
	if view.tool in [RoomView.Tool.ERASE, RoomView.Tool.PICK, RoomView.Tool.SELECT]:
		view.tool = RoomView.Tool.PAINT
	refresh()


func _hide(i: int) -> void:
	if i == RoomBook.walls_layer(view.map()):
		view.show_walls = not view.show_walls
		ed.refresh_top()
	elif view.off_layers.has(i):
		view.off_layers.erase(i)
	else:
		view.off_layers[i] = true
	view.show_layers()
	refresh()


func _only() -> void:
	var others := _of.filter(func(i: int) -> bool: return i != view.layer and i != RoomBook.walls_layer(view.map()))
	var all_off := others.all(func(i: int) -> bool: return view.off_layers.has(i))
	view.off_layers.clear()
	if not all_off:
		for i in others:
			view.off_layers[i] = true
	view.show_layers()
	refresh()


# ------------------------------------------------------------------ layers
func _layer_dialog() -> void:
	add_child(_dialog)
	var g := GridContainer.new()
	g.columns = 2
	_dialog.add_child(g)
	_new.place = OptionButton.new()
	_new.place.add_item("Behind Link")
	_new.place.add_item("In front of Link")
	_new.depth = ed.number(1, 9, 1)
	_new.colors = ed.number(1, 4, 1)
	_new.what = OptionButton.new()
	for w in MEANINGS:
		_new.what.add_item(w[0])
	for r in [["Place", _new.place], ["Depth (small = near to him)", _new.depth], ["Colours", _new.colors], ["What it is", _new.what]]:
		g.add_child(ed.label(r[0]))
		g.add_child(r[1])
	_dialog.confirmed.connect(_make_layer)


func _ask_layer(old := false) -> void:
	var m := view.map()
	if m.is_empty() or old and not view.layer in view._layer_of:
		return
	_new.old = old
	_dialog.title = "Change layer" if old else "New layer"
	if old:
		var n := str(m.layers[view.layer].name)
		_new.place.select(1 if n.begins_with("FG") else 0)
		_new.depth.value = n.substr(2, 2).to_int()
		_new.colors.value = posmod(n.substr(4, 2).hex_to_int() - 1, 4) + 1
		_new.what.select(maxi(0, MEANINGS.find_custom(func(w: Array) -> bool: return w[1] != "" and w[1].get_slice(" ", 0) in n)))
	_dialog.popup_centered()


## The marks that `n` has besides those the dialog knows
static func _kept(n: String) -> String:
	var out: PackedStringArray = []
	for t in n.substr(6).replace(",", " ").split(" ", false):
		var known := t.begins_with("DIR_") or t.begins_with("SPEED_")
		for w in MEANINGS:
			known = known or w[1] != "" and t == w[1].get_slice(" ", 0)
		if not known:
			out.append(t)
	return " ".join(out)


func _make_layer() -> void:
	var m := view.map()
	var n := "%s%02d%02X" % ["FG" if _new.place.selected == 1 else "BG", int(_new.depth.value), int(_new.colors.value)]
	var what: String = MEANINGS[_new.what.selected][1]
	var was := str(m.layers[view.layer].name) if _new.old else ""
	if what != "" and what.get_slice(" ", 0) in was:   # keep its own direction and speed
		n += was.substr(6)
	else:
		for more in [what, _kept(was) if _new.old else ""]:
			if more != "":
				n += ",  " + more
	var list: Array = m.layers.duplicate()
	var l: Dictionary
	var p := view.p
	p.begin("Layer")
	if _new.old:
		l = m.layers[view.layer].duplicate(true)
		list.remove_at(view.layer)
		l.name = n
	else:
		l = RoomBook.new_layer(m, n)
		p.put(view.path(), ["nextlayerid"], int(m.get("nextlayerid", 200)) + 1)
	var at := RoomBook.layer_place({"layers": list}, n)
	list.insert(at, l)
	p.put(view.path(), ["layers"], list)
	p.commit()
	view.layer = at                            # now its number is right
	view.off_layers.erase(at)
	view.show_layers()
	refresh()


func _delete() -> void:
	if not view.layer in view._layer_of:
		ed.say("The walls cannot be deleted.")
		return
	var list: Array = view.map().layers.duplicate()
	list.remove_at(view.layer)
	view.p.put(view.path(), ["layers"], list)
	refresh()


# ------------------------------------------------------------------ the picture with the tiles
func _fill_sets(m: Dictionary) -> void:
	var now := set_name_now()
	var walls := view.layer == RoomBook.walls_layer(m)
	_walls.visible = walls
	_set.visible = not walls
	_scroll.visible = not walls
	var mine := []
	for b in RoomBook.banks(m):
		var real: String = TileDB.ALIASES.get(b[1], b[1])
		if TileDB._scene_ids.has(real) and not TileDB.SKIP.has(real) and not mine.has(b[1]):
			mine.append(b[1])
	var others: Array = TileDB._scene_ids.keys().filter(func(n: String) -> bool:
		return n.begins_with("ts_") and not "Overworld" in n and not TileDB.SKIP.has(n) and not mine.has(n) \
			or ModFiles.asset(TileDB.TILESET_DIR + "/" + n + ".png") != "" and not mine.has(n))
	others.sort()
	var names := mine + others
	if names != _names or _set.item_count == 0:
		_names = names
		_set.clear()
		for i in names.size():
			_set.add_item(names[i].trim_prefix("ts_") + ("" if i < mine.size() else "   (not in this room yet)"))
		_set.select(maxi(0, names.find(now)))
	_show_set()


func set_name_now() -> String:
	return _names[_set.selected] if _set.selected >= 0 and _set.selected < _names.size() else ""


func _show_set() -> void:
	var r := TileDB.resolve(set_name_now(), false)
	if r[0] < 0:
		_sheet.texture = null
		return
	_sheet.texture = (TileDB.scene_set.get_source(r[0]) as TileSetAtlasSource).texture
	_sheet.custom_minimum_size = _sheet.texture.get_size() * SCALE
	_sheet.size = _sheet.custom_minimum_size
	_sheet.material = view.colors_of(view.layer)
	_mark.queue_redraw()


func _cell(at: Vector2) -> Vector2i:
	var n := Vector2i(_sheet.texture.get_size()) / 8
	return Vector2i((at / (8 * SCALE)).floor()).clamp(Vector2i.ZERO, n - Vector2i.ONE)


func _sheet_input(ev: InputEvent) -> void:
	if _sheet.texture == null:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			_a = _cell(ev.position)
			_of_mark = set_name_now()
		_b = _cell(ev.position)
		if not ev.pressed:
			_take()
			if view.tool in [RoomView.Tool.ERASE, RoomView.Tool.PICK, RoomView.Tool.SELECT]:
				_tool(RoomView.Tool.PAINT)
		_mark.queue_redraw()
	elif ev is InputEventMouseMotion and ev.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_b = _cell(ev.position)
		_mark.queue_redraw()


## The marked tiles become the brush.
func _take() -> void:
	if _a.x < 0 or _sheet.texture == null:
		return
	var r := Rect2i(_a.min(_b), (_a - _b).abs() + Vector2i.ONE)
	var cols := _sheet.texture.get_width() / 8
	var codes := []
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			codes.append([set_name_now(), y * cols + x, 0])
	view.brush = {"w": r.size.x, "h": r.size.y, "parts": {-1: codes}}
	_of_mark = set_name_now()


func _picked(code: Array) -> void:
	if code[0] == RoomBook.MARKER:
		return
	refresh()
	var at := _names.find(code[0])
	if at >= 0:
		_set.select(at)
		_show_set()
		var cols := _sheet.texture.get_width() / 8 if _sheet.texture != null else 16
		_a = Vector2i(int(code[1]) % cols, int(code[1]) / cols)
		_b = _a
		_of_mark = code[0]
		_mark.queue_redraw()


## The tiles that the yellow mark is around, empty = none in the picture that is shown
func marked() -> Rect2i:
	return Rect2i(_a.min(_b), (_a - _b).abs() + Vector2i.ONE) if _a.x >= 0 and _of_mark == set_name_now() else Rect2i()


func _draw_mark() -> void:
	var r := marked()
	if r.has_area():
		_mark.draw_rect(Rect2(r.position * 8 * SCALE, r.size * 8 * SCALE), Color.YELLOW, false, 2.0)
