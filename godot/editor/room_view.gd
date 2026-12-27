class_name RoomView
extends Control
## The room in the middle of the editor, drawn by the game's own SceneLoader, and on it what the mouse does:
## tiles, entities and doors, as `mode` says.

signal picked_tile(code: Array)                # with the eyedropper
signal chosen                                  # another entity or door is selected
signal said(text: String)                      # for the line at the bottom
signal follow(exit_name: String)               # double click on a door
signal play_at(cell: Vector2i)
signal pointed(cell: Vector2i)

enum Mode { TILES, THINGS, DOORS, LOOK }
enum Tool { PAINT, ERASE, FILL, BOX, PICK, SELECT }
enum Wall { NONE, USUAL, WALL, PLATFORM }
const TILE := 8
const SCREEN := Vector2(480, 270)              # what the game shows at once
const ZOOMS := [0.5, 1.0, 2.0, 3.0, 4.0, 6.0, 8.0]
const WALL_COLORS := {1: Color(1, 0.25, 0.2, 0.45), 2: Color(1, 0.85, 0.2, 0.45)}
const FAR := 1000                              # _way_off: one of these weighs more than all smaller differences of a brush

var p: ModProject
var room := ""
var mode := Mode.TILES
var tool := Tool.PAINT
var layer := -1:                               # the one that is drawn on
	set(i):
		layer = i
		if i >= 0 and i < _ids.size():
			_wanted.erase(_ids[i])
			_wanted.append(_ids[i])
var off_layers := {}:                          # layer -> true
	set(those):
		off_layers = those
		_off_gone = []
var show_walls := false
var show_grid := true
var show_things := true
var show_view := false                         # the part of the room that fits on the screen
var brush := {}                                # {w, h, parts: {layer or -1 = the chosen one: [codes]}}
var wall_with := Wall.USUAL                    # what a tile behind Link brings along into the walls
var placing := ""                              # the kind of entity that a click brings
var sel: Array[int] = []                       # rows
var sel_exit := ""
var play_pick := false
## func(cell: Vector2i): gets the next click, counted as in play_at. It survives a change of room, so the function has to
## look at view.room.
var pick := Callable():
	set(then):
		pick = then
		pick_box = true
## Does the box in Link's size follow the mouse until then? Whoever asks for something else sets this after `pick`.
var pick_box := true
var overlays: Array[Callable] = []             # each func(view: RoomView), draws last on `over`

var zoom := 2.0
var pan := Vector2(20, 20)
var world := Node2D.new()
var over := Control.new()
var back := ColorRect.new()
var _root: Node2D
var _ghost := Node2D.new()                     # the brush as it would look here
var _ghost_of := []
var _drawn: Array[TileMapLayer] = []
var _layer_of: Array[int] = []                 # of each in _drawn
var _ids := []                                 # which layer each number means (_id_of), in the picture that is shown
var _wanted := []                              # the layers that were chosen in this room, the last one last
var _off_gone := []                            # hidden ones that are taken away: hidden again if they come back
var _banks := []
var _walls := PackedInt32Array()
var _size := Vector2i.ZERO                     # in tiles
var _drag := ""                                # what the held button does
var _from := Vector2.ZERO
var _now := Vector2.ZERO
var _work := {}                                # layer -> its tiles during a stroke
var _raws := {}                                # tile -> its number in this map, also during a stroke
var _last := Vector2i(-1, -1)
var _box := Rect2i()                           # selected tiles
var _shift := Vector2.ZERO                     # how far the selected ones are dragged
var _clip_tiles := {}                          # copied tiles, as `brush`
var _clip: Array = []                          # copied entities
var _clip_of := []                             # [the list they were copied out of, their places in it]
var _quiet := false
static var _usual := {}                        # data/tile_walls.json


func _init() -> void:
	clip_contents = true
	focus_mode = Control.FOCUS_CLICK
	mouse_default_cursor_shape = Control.CURSOR_CROSS
	add_child(world)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(back)
	_ghost.z_index = 1500
	_ghost.modulate.a = 0.6
	world.add_child(_ghost)
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.set_anchors_preset(Control.PRESET_FULL_RECT)
	over.draw.connect(_draw_over)
	over.z_index = 2000                        # the layers in front of Link have one as well
	add_child(over)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.13, 0.14, 0.17))


# ------------------------------------------------------------------ what is shown
func open(project: ModProject, new_room: String) -> void:
	if _drag != "" and p != null:
		_release()
	var other := new_room != room or p != project
	p = project
	room = new_room
	if other:
		sel.clear()
		sel_exit = ""
		off_layers.clear()
		_box = Rect2i()
		layer = -1
		_ids = []
		_wanted = []
		_off_gone = []
	rebuild()
	if other:
		fit()
	chosen.emit()


func map() -> Dictionary:
	return RoomBook.map(p, room) if p != null and room != "" else {}


func path() -> String:
	return RoomBook.map_path(RoomBook.tile(p, room))


func rebuild() -> void:
	if _root != null:
		_root.free()
		_root = null
	_drawn.clear()
	_layer_of.clear()
	var m := map()
	if m.is_empty():
		over.queue_redraw()
		return
	var tile := RoomBook.tile(p, room)
	_root = SceneLoader._build_from_map(m, tile, false, tile, room)
	world.add_child(_root)
	for i in m.layers.size():
		if RoomBook.is_drawn(m.layers[i]):
			_layer_of.append(i)
	for n in _root.get_children():
		if n is TileMapLayer:
			_drawn.append(n)
	_banks = RoomBook.banks(m)
	_walls = RoomBook.walls_of(m)
	_size = Vector2i(int(m.width), int(m.height))
	_box = _box.intersection(Rect2i(Vector2i.ZERO, _size))    # the room may have become smaller
	back.size = _size * TILE
	back.color = Color(str(p.at(RoomBook.SKY, [room], p.at(RoomBook.SKY, [tile], "#010101"))))
	_same_layers(m)
	if layer < 0 or layer >= m.layers.size():
		_fall_to(_layer_of[-1] if not _layer_of.is_empty() else -1)
	show_layers()
	_place_world()


## Another layer, without anybody having chosen it: if the one before it comes back, that one counts again.
func _fall_to(i: int) -> void:
	var wanted := _wanted
	_wanted = []
	layer = i
	_wanted = wanted


## Undo, redo and a new order of the layers give them other numbers: the chosen one and the hidden ones stay the same
## layers. If the chosen one is gone, it is the one that was chosen before it, -1 = none of those is left.
func _same_layers(m: Dictionary) -> void:
	var ids := range(m.layers.size()).map(_id_of.bind(m))
	if ids == _ids:
		return
	if not _ids.is_empty():
		var off := _off_gone + off_layers.keys().filter(func(i: int) -> bool: return i < _ids.size()).map(func(i: int) -> Array: return _ids[i])
		off_layers.clear()
		for id: Array in off:
			if id in ids:
				off_layers[ids.find(id)] = true
		_off_gone = off.filter(func(id: Array) -> bool: return not id in ids)
		var now := [_ids[layer]] if layer >= 0 and layer < _ids.size() else []
		var left := (now + _wanted).filter(func(id: Array) -> bool: return id in ids)
		_fall_to(ids.find(left[-1]) if not left.is_empty() else -1)
	_ids = ids


## What tells the layer `i` from the others whatever its name and place: its number in the file, and which one of that
## number it is; without one its name. As text: a map written by hand may have words among the numbers, and the two cannot
## be compared. 5, the word "5" and the name "5" are three.
static func _id_of(i: int, m: Dictionary) -> Array:
	var what := func(l: Dictionary) -> String: return var_to_str(l.get("id", [l.get("name")]))
	return [what.call(m.layers[i]), range(i).filter(func(k: int) -> bool: return what.call(m.layers[k]) == what.call(m.layers[i])).size()]


func show_layers() -> void:
	_ghost_of = []                             # the brush may go to other layers now, or these have other colours
	for i in _drawn.size():
		_drawn[i].visible = not off_layers.has(_layer_of[i])
	over.queue_redraw()


## The material that gives a layer its colours
func colors_of(i: int) -> Material:
	var at := _layer_of.find(i)
	return _drawn[at].material if at >= 0 else null


func changed_here(paths: Array) -> void:
	if room == "" or p == null:
		return
	if not RoomBook.exists(p, room):
		return
	var rows := RoomBook.rows(p, room).size()
	sel.assign(sel.filter(func(i: int) -> bool: return i < rows))
	if not _quiet and (path() in paths or RoomBook.ROOMS in paths or RoomBook.SKY in paths):
		rebuild()
	over.queue_redraw()


func fit() -> void:
	zoom = 2.0
	for z in ZOOMS:
		if _size.y * TILE * z <= size.y - 20:
			zoom = z
	zoom = maxf(1.0, zoom)
	pan = Vector2(maxf(10, (size.x - _size.x * TILE * zoom) / 2), maxf(10, (size.y - _size.y * TILE * zoom) / 2))
	_place_world()


func look_at_px(at: Vector2) -> void:
	pan = (size / 2 - at * zoom).round()
	_place_world()


## One step larger (1) or smaller (-1), around the middle
func zoom_step(d: int, around := size / 2) -> void:
	set_zoom(ZOOMS[clampi(ZOOMS.find(zoom) + d, 0, ZOOMS.size() - 1)], around)


func set_zoom(z: float, around: Vector2) -> void:
	var at := to_room(around)
	zoom = z
	pan = (around - at * zoom).round()
	_place_world()


func _place_world() -> void:
	world.position = pan
	world.scale = Vector2(zoom, zoom)
	over.queue_redraw()


func to_room(at: Vector2) -> Vector2:
	return (at - pan) / zoom


func cell(at: Vector2) -> Vector2i:
	return Vector2i((to_room(at) / TILE).floor())


func _in_room(c: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, _size).has_point(c)


# ------------------------------------------------------------------ drawing on top
func _box_of(r: Rect2) -> Rect2:
	return Rect2(pan + r.position * zoom, r.size * zoom)


func _text(at: Vector2, t: String, c := Color.WHITE) -> void:
	var f := get_theme_default_font()
	over.draw_string_outline(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color.BLACK)
	over.draw_string(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, c)


func _draw_over() -> void:
	if p == null or map().is_empty():
		_ghost.visible = false
		return
	_show_ghost()
	var whole := _box_of(Rect2(Vector2.ZERO, _size * TILE))
	if show_walls or mode == Mode.TILES and layer == RoomBook.walls_layer(map()):
		_draw_walls()
	if show_grid and zoom >= 2:
		_draw_grid(whole)
	over.draw_rect(whole.grow(1), Color(1, 1, 1, 0.6), false, 1.0)
	if show_things or mode == Mode.THINGS:
		_draw_things()
	if show_things or mode == Mode.DOORS:
		_draw_exits()
	if show_view:
		over.draw_rect(_box_of(Rect2(to_room(_now) - SCREEN / 2, SCREEN)), Color(0.5, 1, 1, 0.8), false, 1.0)
	match mode:
		Mode.TILES:
			_draw_brush()
		Mode.THINGS:
			if _drag == "band":
				over.draw_rect(Rect2(_from, _now - _from).abs(), Color(1, 1, 0, 0.8), false, 1.0)
			elif placing != "" and _drag == "" and not _asked():
				_draw_row(EntityBook.new_row(placing, _snap(to_room(_now)), _step()), 0.6)
	if _asked() and pick_box:
		over.draw_rect(_box_of(_link_at(_now)), Color(0.3, 1, 0.3, 0.7))
	for f in overlays:
		f.call(self)


## The next click says a place and does nothing to the room.
func _asked() -> bool:
	return play_pick or pick.is_valid()


func _show_ghost() -> void:
	var c := cell(_now)
	_ghost.visible = mode == Mode.TILES and tool == Tool.PAINT and _drag == "" and not _asked() and _in_room(c) and not brush.is_empty()
	if not _ghost.visible:
		return
	_ghost.position = c * TILE
	var now := [brush.hash(), layer, room, map().layers.size()]
	if now == _ghost_of:
		return
	_ghost_of = now
	for n in _ghost.get_children():
		n.free()
	for l in pictures_of(brush):
		_ghost.add_child(l)


## A brush as it looks in this room, a node for each of its layers that the room has. Who asks puts them somewhere or
## frees them.
func pictures_of(b: Dictionary) -> Array[TileMapLayer]:
	var out: Array[TileMapLayer] = []
	var to := targets(b.get("parts", {}))
	var parts := to.keys().filter(func(k: Variant) -> bool: return to[k] in _layer_of)
	parts.sort_custom(func(x: Variant, y: Variant) -> bool: return to[x] < to[y])
	for part in parts:
		var sets := []
		var data := []
		for code: Array in b.parts[part]:
			if code.is_empty():
				data.append(0)
				continue
			var at := sets.find_custom(func(e: Array) -> bool: return e[1] == code[0])
			if at < 0:
				at = sets.size()
				sets.append([1 + 256 * at, code[0]])
			data.append((sets[at][0] + int(code[1])) | int(code[2]))
		if sets.is_empty():
			continue
		var l := SceneLoader._paint_layer({"data": data}, sets, TileDB.scene_set, b.w, b.h, false, {"cells": 0, "skipped_cells": 0, "flips": 0})
		l.material = colors_of(to[part])
		out.append(l)
	return out


func _draw_walls() -> void:
	for r in _size.y:
		var c := 0
		while c < _size.x:
			var v := _walls[r * _size.x + c]
			var n := 1
			while c + n < _size.x and _walls[r * _size.x + c + n] == v:
				n += 1
			if v != 0:
				over.draw_rect(_box_of(Rect2(c * TILE, r * TILE, n * TILE, TILE if v != 2 else 3)), WALL_COLORS.get(v, Color(1, 0, 1, 0.45)))
			c += n


func _draw_grid(whole: Rect2) -> void:
	for c in range(1, _size.x):
		var strong := 0.45 if c % 32 == 0 else (0.16 if c % 2 == 0 else 0.06)
		var x := pan.x + c * TILE * zoom
		over.draw_line(Vector2(x, whole.position.y), Vector2(x, whole.end.y), Color(1, 1, 1, strong))
	for r in range(1, _size.y):
		var strong := 0.45 if r % 32 == 0 else (0.16 if r % 2 == 0 else 0.06)
		var y := pan.y + r * TILE * zoom
		over.draw_line(Vector2(whole.position.x, y), Vector2(whole.end.x, y), Color(1, 1, 1, strong))


func _draw_row(row: Dictionary, strong := 1.0) -> void:
	var obj := str(row.get("obj", ""))
	var pic := EntityBook.picture(row)
	var a := _box_of(EntityBook.area(row))
	if pic.is_empty():
		over.draw_rect(a, Color(0.2, 0.5, 1, 0.45 * strong))
		over.draw_rect(a, Color(0.6, 0.8, 1, strong), false, 1.0)
		_text(a.position + Vector2(0, -3), name_of(row))
		return
	var look := EntityBook.in_colour(row, str(VariantBook.entry(p, row.get("variant")).get("pal", "")))
	if look != null:
		over.draw_texture_rect(look, a, false, Color(1, 1, 1, strong))
	else:
		over.draw_texture_rect_region(EntityBook.sheet(), a, pic[0], Color(1, 1, 1, strong))
	if row.has("variant"):
		_text(a.position + Vector2(0, -5), name_of(row))
	if EntityBook.kinds.get(obj, {}).get("group") == "Enemy sources":
		over.draw_rect(a.grow(2), Color(0.6, 0.8, 1, strong), false, 1.0)
		_text(a.position + Vector2(0, -5), EntityBook.title(obj))


## What is written over an entity: a variant has a name of its own
func name_of(row: Dictionary) -> String:
	return VariantBook.title(p, str(row.variant)) if row.has("variant") else EntityBook.title(str(row.get("obj", "")))


func _draw_things() -> void:
	var rows := RoomBook.rows(p, room)
	for i in rows.size():
		var row: Dictionary = rows[i]
		if i in sel and _drag == "things":
			row = EntityBook.moved(row, EntityBook.place(row) + _shift)
		_draw_row(row, 1.0 if mode == Mode.THINGS else 0.75)
		if i in sel and mode == Mode.THINGS:
			over.draw_rect(_box_of(EntityBook.area(row)).grow(2), Color.YELLOW, false, 2.0)


func _draw_exits() -> void:
	for e: Dictionary in RoomBook.exits(p, room):
		var mine: bool = e.get("name", "") == sel_exit and sel_exit != "" and mode == Mode.DOORS
		if mine and _drag in ["exit", "arrival"]:
			e = e.merged(RoomBook.moved_exit(e, Vector2i(_shift / TILE), _size.x, _drag == "exit"), true)
		var a := RoomBook.exit_area(e, _size)
		var b := RoomBook.arrival(e, _size, RoomBook.view_of(p, room))
		var c := Color.YELLOW if mine else Color(0.35, 1, 0.45)
		var box := _box_of(a)
		over.draw_rect(box, Color(c, 0.18))
		over.draw_rect(box, c, false, 2.0 if mine else 1.0)
		over.draw_rect(_box_of(b), Color(c, 0.35))
		var to = e.get("goto")
		var t: String = str(e.get("name", "")).right(2) + "  (only in)" if RoomMap.only_in(e) else "%s  →  %s" % [str(e.get("name", "")).right(2), "overworld" if str(to) == "OW" else ("?" if to == null else str(to))]
		var at := Vector2(clampf(box.position.x, 4, maxf(4, size.x - 170)), clampf(box.position.y - 4, pan.y + 14, size.y - 8))
		_text(at, t + ("" if RoomBook.number(e, "open", 1) else "  (shut)"), c)


func _draw_brush() -> void:
	if _box.has_area():
		over.draw_rect(_box_of(Rect2(_box.position * TILE, _box.size * TILE)), Color(0.4, 0.9, 1), false, 2.0)
	if pick.is_valid():                        # the next click draws nothing
		return
	var c := cell(_now)
	match tool:
		Tool.BOX when _drag == "box":
			var r := _cells(_from, _now)
			over.draw_rect(_box_of(Rect2(r.position * TILE, r.size * TILE)), Color(1, 1, 0, 0.35))
		Tool.PAINT when not brush.is_empty() and _in_room(c):
			over.draw_rect(_box_of(Rect2(c * TILE, Vector2i(brush.w, brush.h) * TILE)), Color(1, 1, 0, 0.9), false, 1.0)
		_:
			if _in_room(c):
				over.draw_rect(_box_of(Rect2(c * TILE, Vector2(TILE, TILE))), Color(1, 1, 0, 0.9), false, 1.0)


# ------------------------------------------------------------------ mouse and keys
func _gui_input(ev: InputEvent) -> void:
	if p == null or map().is_empty():
		return
	if ev is InputEventMouse:
		_now = ev.position
	if ev is InputEventMouseButton:
		_button(ev)
		accept_event()
	elif ev is InputEventMouseMotion:
		pointed.emit(cell(_now))
		if _drag == "pan" and not ev.button_mask & (MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_MIDDLE):      # a window got the letting go
			_drag = ""
		if _drag == "pan":
			pan += ev.relative
			_place_world()
		elif _drag != "":
			_move(ev)
		over.queue_redraw()


func _button(ev: InputEventMouseButton) -> void:
	match ev.button_index:
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			if ev.pressed:
				var up := ev.button_index == MOUSE_BUTTON_WHEEL_UP
				var from := to_room(_from)
				if ev.shift_pressed or ev.is_command_or_control_pressed():
					pan += (Vector2(80, 0) if ev.shift_pressed else Vector2(0, 80)) * (1 if up else -1)
					_place_world()
				else:
					zoom_step(1 if up else -1, ev.position)
				_from = pan + from * zoom      # what is being dragged was taken there
		MOUSE_BUTTON_MIDDLE:                   # does nothing while the left one has hold of something
			if ev.pressed and _drag == "":
				_drag = "pan"
			elif not ev.pressed and _drag == "pan":
				_drag = ""
		MOUSE_BUTTON_RIGHT:
			if ev.pressed and _drag == "":
				if _asked() or placing != "":
					if _asked():
						said.emit("Nothing was chosen.")
					play_pick = false
					pick = Callable()
					placing = ""
					chosen.emit()
				elif mode == Mode.TILES:
					_pick(cell(ev.position))
		MOUSE_BUTTON_LEFT:
			if ev.pressed:
				grab_focus()
				if _drag != "":                # let go outside the window, or the middle one is still held
					_release()
				if Input.is_key_pressed(KEY_SPACE):
					_drag = "pan"
				else:
					_press(ev)
			else:
				_release()
	over.queue_redraw()


func _press(ev: InputEventMouseButton) -> void:
	_from = ev.position
	_shift = Vector2.ZERO
	if _asked():
		var foot := _link_at(ev.position)
		var there := Vector2i(foot.position.x / TILE, foot.end.y / TILE)
		var then := pick
		pick = Callable()                      # before the call: it may ask for the next place
		play_pick = false
		if then.is_valid():
			then.call(there)
		else:
			play_at.emit(there)
		return
	match mode:
		Mode.TILES:
			_press_tiles(ev)
		Mode.THINGS:
			_press_things(ev)
		Mode.DOORS:
			_press_doors(ev)
		Mode.LOOK:
			_drag = "pan"


func _move(_ev: InputEventMouseMotion) -> void:
	match _drag:
		"stroke":
			_stroke_to(cell(_now))
		"things":
			_shift = _snapped(to_room(_now) - to_room(_from), _step())
		"exit", "arrival":
			_shift = _snapped(to_room(_now) - to_room(_from), TILE)


func _release() -> void:
	var was := _drag
	_drag = ""
	match was:
		"stroke":
			_end_stroke("Draw" if tool == Tool.PAINT else "Erase")
		"box":
			_fill_box(_cells(_from, _now))
		"select":
			_box = _cells(_from, _now).intersection(Rect2i(Vector2i.ZERO, _size))
			said.emit("%d x %d tiles selected. Ctrl+C copies them of all layers that are shown, Del empties them in the chosen one." % [_box.size.x, _box.size.y])
		"things":
			if _shift != Vector2.ZERO:
				var rows := RoomBook.rows(p, room).duplicate()
				for i in sel:
					rows[i] = EntityBook.moved(rows[i], EntityBook.place(rows[i]) + _shift)
				_put_rows("Move", rows)
		"band":
			var r := Rect2(to_room(_from), to_room(_now) - to_room(_from)).abs()
			var rows := RoomBook.rows(p, room)
			for i in rows.size():
				if r.intersects(EntityBook.area(rows[i])) and not i in sel:
					sel.append(i)
			chosen.emit()
		"exit", "arrival":
			if _shift != Vector2.ZERO:
				var d := Vector2i(_shift / TILE)
				var e: Dictionary = RoomBook.find_exit(p, sel_exit)[1]
				var new := RoomBook.moved_exit(e, d, _size.x, was == "exit")
				var why := RoomBook.held_back(e, d.x, new, map(), RoomBook.view_of(p, room))
				RoomBook.set_exit(p, room, sel_exit, new)
				chosen.emit()
				if why != "":
					said.emit(why)
	_shift = Vector2.ZERO


static func _snapped(v: Vector2, step: int) -> Vector2:
	return (v / step).round() * step


func _snap(at: Vector2) -> Vector2:
	return _snapped(at, _step())


## Whole tiles, with Alt single pixels
func _step() -> int:
	return 1 if Input.is_key_pressed(KEY_ALT) else TILE


## Link's 16 x 32 pixels with his feet at the mouse
func _link_at(at: Vector2) -> Rect2:
	var foot := _snapped(to_room(at), TILE)
	return Rect2(foot - Vector2(8, 32), Vector2(16, 32))


## The keys that belong to the room. True = used
func key(ev: InputEventKey) -> bool:
	if p == null or map().is_empty():
		return false
	if _drag != "" and _drag != "pan":         # the mouse has hold of something: that comes first
		return true
	var ctrl := ev.is_command_or_control_pressed()
	match ev.keycode:
		KEY_ESCAPE:
			play_pick = false
			pick = Callable()
			placing = ""
			_box = Rect2i()
			sel.clear()
			sel_exit = ""
			chosen.emit()
		KEY_DELETE, KEY_BACKSPACE:
			delete_selected()
		KEY_C when ctrl:
			copy()
		KEY_X when ctrl:
			cut()
		KEY_V when ctrl:
			paste()
		KEY_A when ctrl:
			if mode == Mode.THINGS:
				sel.assign(range(RoomBook.rows(p, room).size()))
				chosen.emit()
			elif mode == Mode.TILES:
				tool = Tool.SELECT
				_box = Rect2i(Vector2i.ZERO, _size)
				chosen.emit()
		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
			var d: Vector2 = {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN}[ev.keycode]
			if mode == Mode.THINGS and not sel.is_empty():
				var rows := RoomBook.rows(p, room).duplicate()
				for i in sel:
					rows[i] = EntityBook.moved(rows[i], EntityBook.place(rows[i]) + d * (1 if ev.alt_pressed else TILE))
				_put_rows("Move", rows)
			else:
				pan -= d * 64
				_place_world()
		_:
			if ctrl or ev.alt_pressed or mode != Mode.TILES:
				return false
			match ev.keycode:
				KEY_B: tool = Tool.PAINT
				KEY_E: tool = Tool.ERASE
				KEY_G: tool = Tool.FILL
				KEY_R: tool = Tool.BOX
				KEY_I: tool = Tool.PICK
				KEY_S: tool = Tool.SELECT
				KEY_X: flip(true)
				KEY_Y: flip(false)
				_: return false
			chosen.emit()
	over.queue_redraw()
	return true


## False = there was nothing to copy: the copy from before stays
func copy() -> bool:
	match mode:
		Mode.TILES:
			if not _box.has_area():
				said.emit("Select tiles first (tool Select, key S).")
				return false
			var taken := _taken(_box)
			if taken.parts.is_empty():
				said.emit("There is nothing in these tiles of the layers that are shown.")
				return false
			brush = taken
			_clip_tiles = brush.duplicate(true)    # `flip` turns the brush itself
			tool = Tool.PAINT
			said.emit("Copied: " + _in_words(brush))
			_box = Rect2i()
			chosen.emit()
		Mode.THINGS:
			if sel.is_empty():
				said.emit("Select entities first: click one, or drag a box around several.")
				return false
			var rows := RoomBook.rows(p, room)
			_clip = sel.map(func(i: int) -> Dictionary: return rows[i].duplicate(true))
			_clip_of = [rows.duplicate(true), sel.duplicate()]
			said.emit("%d copied. Ctrl+V puts them down at the mouse." % _clip.size())
	return true


func cut() -> void:
	if mode == Mode.DOORS:
		said.emit("A door cannot be cut. Del takes it away.")
		return
	var r := _box
	if not copy():
		return
	if mode == Mode.THINGS:
		delete_selected()
	elif mode == Mode.TILES and r.has_area():
		_begin_work()
		var walls := RoomBook.walls_layer(map())
		for i: int in _seen():                 # what the copy has goes away, and no more
			var codes: Array = brush.parts.get(_key_of(map(), i), [])
			for n in codes.size():
				var c := r.position + Vector2i(n % r.size.x, n / r.size.x)
				if not codes[n].is_empty():    # ground that is hidden stays, so its wall does
					_set_cell(i, c, _mark(_ground_at(c)) if i == walls and layer != walls else [])
		_end_stroke("Cut")
		said.emit("Cut: " + _in_words(brush))


static func _in_words(b: Dictionary) -> String:
	return "%d x %d tiles of all layers that are shown%s. A click puts them down." % [b.w, b.h, ", with their walls" if b.parts.has("SOLIDS") else ""]


## Entities are put down at the mouse. Copied tiles are in the hand already, and come back into it if another tile was
## chosen since.
func paste() -> void:
	if mode == Mode.TILES:
		if _clip_tiles.is_empty():
			said.emit("Copy tiles first: tool Select (key S), then Ctrl+C.")
			return
		_box = Rect2i()
		brush = _clip_tiles.duplicate(true)
		tool = Tool.PAINT
		chosen.emit()
		said.emit("Copied tiles go down with the next click.")
	if mode != Mode.THINGS or _clip.is_empty():
		return
	var all := EntityBook.area(_clip[0])
	for row in _clip:
		all = all.merge(EntityBook.area(row))
	var by := _snapped(to_room(_now) - Vector2(all.position.x + all.size.x / 2, all.end.y), TILE)
	var rows := RoomBook.rows(p, room).duplicate()
	sel.clear()
	for row in _clip:
		sel.append(rows.size())
		rows.append(EntityBook.moved(row, EntityBook.place(row) + by))
	_put_rows("Paste", Partners.adopt(rows, sel, _clip_of[0], _clip_of[1]))


func delete_selected() -> void:
	match mode:
		Mode.TILES:
			if _box.has_area() and _can_draw():
				_begin_work()
				_put_cells(_box, func(_x: int, _y: int) -> Array: return [])
				_end_stroke("Empty")
		Mode.THINGS:
			if not sel.is_empty():
				var rows := Partners.renumber(RoomBook.rows(p, room), sel)
				sel.clear()
				_put_rows("Delete", rows)
		Mode.DOORS:
			if sel_exit != "":
				var gone := sel_exit
				sel_exit = ""
				RoomBook.put_exits(p, room, RoomBook.exits(p, room).filter(func(e: Dictionary) -> bool: return e.get("name") != gone))
	chosen.emit()


# ------------------------------------------------------------------ entities and doors
func _put_rows(label: String, rows: Array) -> void:
	p.begin(label)
	RoomBook.put_rows(p, room, rows)
	p.commit()
	chosen.emit()


func _press_things(ev: InputEventMouseButton) -> void:
	if placing != "":
		var rows := RoomBook.rows(p, room).duplicate()
		sel.assign([rows.size()])
		rows.append(EntityBook.new_row(placing, _snap(to_room(ev.position)), _step()))
		if not ev.shift_pressed:
			placing = ""
		_put_rows("Place", rows)
		return
	var hit := thing_at(to_room(ev.position))
	if hit < 0:
		if not ev.shift_pressed:
			sel.clear()
		_drag = "band"
	elif ev.shift_pressed:
		if hit in sel:
			sel.erase(hit)
		else:
			sel.append(hit)
	else:
		if not hit in sel:
			sel.assign([hit])
		_drag = "things"
	chosen.emit()


## The entity under this place; the smallest of several, so that none hides behind a large one
func thing_at(at: Vector2) -> int:
	var best := -1
	var least := INF
	var rows := RoomBook.rows(p, room)
	for i in rows.size():
		var a := EntityBook.area(rows[i]).grow(1)
		if a.has_point(at) and a.get_area() <= least:
			best = i
			least = a.get_area()
	return best


func _press_doors(ev: InputEventMouseButton) -> void:
	var at := to_room(ev.position)
	var hit := ""
	var what := "exit"
	for e: Dictionary in RoomBook.exits(p, room):
		var there := RoomBook.exit_area(e, _size).grow(2).has_point(at) and not ev.shift_pressed
		var n := str(e.get("name", ""))
		if (there or RoomBook.arrival(e, _size, RoomBook.view_of(p, room)).has_point(at)) and n != "" and (hit == "" or n == sel_exit):
			hit = n
			what = "exit" if there else "arrival"
	if hit != "" and ev.double_click:
		follow.emit(hit)
		return
	sel_exit = hit
	_drag = what if hit != "" else "pan"
	chosen.emit()


# ------------------------------------------------------------------ tiles
func _cells(a: Vector2, b: Vector2) -> Rect2i:
	var c := cell(a)
	var d := cell(b)
	return Rect2i(mini(c.x, d.x), mini(c.y, d.y), absi(c.x - d.x) + 1, absi(c.y - d.y) + 1)


## Is a layer chosen that is shown? If not, it is said.
func _can_draw() -> bool:
	if layer < 0 or layer >= map().layers.size() or not (layer in _layer_of or layer == RoomBook.walls_layer(map())):
		said.emit("Choose a layer first.")
	elif off_layers.has(layer):
		said.emit("This layer is not shown. Show it first to draw on it.")
	else:
		return true
	return false


func _press_tiles(ev: InputEventMouseButton) -> void:
	var c := cell(ev.position)
	if tool == Tool.SELECT:
		_drag = "select"
	elif tool == Tool.PICK:
		_pick(c)
	elif not _can_draw():
		return
	elif tool != Tool.ERASE and brush.get("parts", {}).is_empty():
		said.emit("Choose a tile first.")
	elif (tool in [Tool.BOX, Tool.FILL] or tool == Tool.PAINT and brush.parts.has(-1)) and _part().is_empty():
		said.emit("Only walls and platforms go into the walls: choose one of the two." if layer == RoomBook.walls_layer(map())
			else "Nothing in the copy belongs to this layer.")
	elif tool == Tool.BOX:
		_drag = "box"
	elif tool == Tool.FILL:
		_fill(c)
	else:
		_begin_work()
		_last = c
		_drag = "stroke"
		_stamp(c)


## What the brush has for the chosen layer, [] = nothing. Into the walls go only the two marks for them.
func _part() -> Array:
	var to := targets(brush.get("parts", {}))
	for part in to:
		if to[part] == layer:
			var codes: Array = brush.parts[part]
			if layer != RoomBook.walls_layer(map()) or codes.all(_is_mark):
				return codes
	return []


static func _is_mark(code: Array) -> bool:
	return code.is_empty() or code[0] == RoomBook.MARKER


func _begin_work() -> void:
	p.begin("Tiles")
	_work = {}
	_raws = {}


func _data(i: int) -> Array:
	if not _work.has(i):
		_work[i] = (map().layers[i].data as Array).duplicate()
	return _work[i]


## A tile into the stroke and onto the screen
func _set_cell(i: int, c: Vector2i, code: Array) -> void:
	if not _in_room(c) or i == RoomBook.walls_layer(map()) and not _is_mark(code):
		return
	if not _raws.has(code):                    # asking the map takes longer than all the rest
		_raws[code] = RoomBook.raw(p, path(), code)
	var raw: int = _raws[code]
	_data(i)[c.y * _size.x + c.x] = raw
	if _banks.size() != map().tilesets.size():
		_banks = RoomBook.banks(map())
	if i == RoomBook.walls_layer(map()):
		_walls[c.y * _size.x + c.x] = code[1] & 255 if not code.is_empty() else 0
		return
	var node: TileMapLayer = _drawn[_layer_of.find(i)]
	if raw == 0:
		node.erase_cell(c)
		return
	var one := SceneLoader._paint_layer({"data": [raw]}, _banks, TileDB.scene_set, 1, 1, false, {"cells": 0, "skipped_cells": 0, "flips": 0})
	node.set_cell(c, one.get_cell_source_id(Vector2i.ZERO), one.get_cell_atlas_coords(Vector2i.ZERO), one.get_cell_alternative_tile(Vector2i.ZERO))
	one.free()


## Another adventure may have a table of its own.
static func forget_walls() -> void:
	_usual = {}


## What this tile is in the original: 1 wall, 2 platform, 0 neither, or it has it both ways (data/tile_walls.json)
static func usual(code: Array) -> int:
	if code.is_empty():
		return 0
	if _usual.is_empty():
		_usual = JSON.parse_string(ModFiles.read("res://data/tile_walls.json"))
	return int(_usual.get(TileDB.ALIASES.get(code[0], code[0]), {}).get(str(int(code[1])), 0))


func _is_behind(i: int) -> bool:
	return str(map().layers[i].name).begins_with("BG")


## The tile of a layer at `c`, as the stroke has it by now
func _code_at(i: int, c: Vector2i) -> Array:
	var data: Array = _work[i] if _work.has(i) else map().layers[i].data
	return RoomBook.code(_banks, int(data[c.y * _size.x + c.x]))


## The kind of the ground at `c`: that of the layer behind Link that is nearest to him, a hidden one as well; 0 = none
func _ground_at(c: Vector2i) -> int:
	var out := 0
	for i in _layer_of:
		var kind := usual(_code_at(i, c)) if _is_behind(i) else 0
		out = kind if kind != 0 else out
	return out


static func _mark(kind: int) -> Array:
	return [RoomBook.MARKER, kind, 0] if kind != 0 else []


## A tile on this layer, with its wall. A copy has its walls with it, so its tiles bring none of their own.
func _paint(i: int, c: Vector2i, code: Array, copied := false) -> void:
	var walls := RoomBook.walls_layer(map())
	if wall_with == Wall.NONE or walls < 0 or not _is_behind(i) or not _in_room(c):
		_set_cell(i, c, code)
		return
	var was := _code_at(i, c)
	_set_cell(i, c, code)
	var kind := 0
	if not copied and not code.is_empty():
		kind = 1 if wall_with == Wall.WALL else (2 if wall_with == Wall.PLATFORM else usual(code))
	if kind == 0:
		if _walls[c.y * _size.x + c.x] == 0:   # no wall comes and none is here: ground may lack it on purpose, as a passage
			return
		# the old one goes if the tile before can have brought it, and that of the ground still here is left
		if usual(was) == 0 and (was.is_empty() or copied or wall_with == Wall.USUAL):
			return
		kind = _ground_at(c)
	_set_cell(walls, c, _mark(kind))


func _put_cells(r: Rect2i, code_at: Callable) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_paint(layer, Vector2i(x, y), code_at.call(x, y))


## The layer of this room for each part of a brush, -1 = none, never one for two. The walls go to the walls, and what was
## taken from the list to the chosen layer. A layer of the copy goes to the one with its name, else to one at the same
## place before or behind Link, else to the nearest on that side of him: rooms number their depths differently. Hidden ones
## come last, and one that is water or spikes takes only the same.
func targets(parts: Dictionary) -> Dictionary:
	var names: Array = map().layers.map(func(l: Dictionary) -> String: return str(l.name))
	var free: Array = _layer_of.duplicate()
	var to := {}
	var rest := []                             # the layers of a copy
	for part in parts:
		to[part] = layer if part is int else (RoomBook.walls_layer(map()) if part == "SOLIDS" else -1)
		free.erase(to[part])
		if part is String and part != "SOLIDS":
			rest.append(part)
	for whole: bool in [true, false]:
		for part: String in rest.filter(func(k: String) -> bool: return to[k] < 0):
			var what := part.get_slice("\n", 0) if whole else part.left(4)
			var like := range(names.size()).filter(func(i: int) -> bool:
				return names[i] == what if whole else names[i].left(4) == what and _suits(names[i], part) and not off_layers.has(i))
			var which := part.get_slice("\n", 1).to_int() if "\n" in part else 0
			if which < like.size() and like[which] in free:
				to[part] = like[which]
				free.erase(to[part])
	for side: String in ["BG", "FG"]:
		to.merge(_share_out(rest.filter(func(k: String) -> bool: return to[k] < 0 and k.begins_with(side)),
			free.filter(func(i: int) -> bool: return names[i].begins_with(side)), _way_off.bind(to)), true)
	return to


## How badly the layer `i` fits a part, -1 = not at all; `to` = the parts that have their place already. What counts
## first: that it is to be seen; then that it is not before what it was behind, or behind what it was before; then that it
## does what the other one did; then the depth; then the colours.
func _way_off(part: String, i: int, to: Dictionary) -> int:
	var n := str(map().layers[i].name)
	if not _suits(n, part):
		return -1
	var keys := to.keys()
	var crossed := 0
	for k in keys:
		if k is String and k.left(2) == part.left(2) and to[k] >= 0 and (keys.find(k) < keys.find(part)) != (to[k] < i):
			crossed += 1
	var out := 0
	for less: int in [int(off_layers.has(i)), crossed, int(_does(n) != _does(part)), absi(n.substr(2, 2).to_int() - part.substr(2, 2).to_int()), int(_colours(n) != _colours(part))]:
		out = out * FAR + less
	return out


## Can a layer with the name `n` take this part? One that does something only takes what did the same: Link would drown in
## a bush that lies in the water.
static func _suits(n: String, part: String) -> bool:
	return _does(n) == [] or _does(n) == _does(part)


## The words in the name of a layer, or of a part, that are more than a description: water, spikes ... (SceneLoader)
static func _does(n: String) -> Array:
	return Array(n.get_slice("\n", 0).replace(",", " ").split(" ", false)).filter(func(w: String) -> bool:
		return ["LIQUID", "SPIKE", "BREAK_", "HIDDEN", "BURNABLE", "VISIBLE_00", "CHAIN0"].any(func(k: String) -> bool: return w.begins_with(k)))


## Which of the four sets of colours a layer has, and in which order (Palette.layer_palette)
static func _colours(n: String) -> Array:
	n = n.get_slice("\n", 0)
	return [posmod(n.substr(4, 2).hex_to_int() - 1, 4), n.get_slice("PERMUT_", 1).get_slice(" ", 0).trim_suffix(",") if "PERMUT_" in n else ""]


## Shares out `free` to `parts`, both from back to front: to as many as can be, in the same order, and of all ways the one
## with the least off(part, layer) in all.
static func _share_out(parts: Array, free: Array, off: Callable) -> Dictionary:
	var lost := FAR ** 5                       # _way_off has five steps
	var next := []                             # [off in all, part -> layer] of the parts after this one, by the first layer left
	for b in free.size() + 1:
		next.append([0, {}])
	for a in range(parts.size() - 1, -1, -1):
		var now := next.duplicate()
		now[-1] = [next[-1][0] + lost, next[-1][1]]
		for b in range(free.size() - 1, -1, -1):
			var ways := [now[b + 1], [next[b][0] + lost, next[b][1]]]
			var o: int = off.call(parts[a], free[b])
			if o >= 0:
				ways.push_front([next[b + 1][0] + o, next[b + 1][1].merged({parts[a]: free[b]})])
			now[b] = ways.reduce(func(x: Array, y: Array) -> Array: return y if y[0] < x[0] else x)
		next = now
	return next[0][1]


## What to say of a brush that is shared out like this: layers that have another depth here than where they come from, and
## those that will not be seen
func remarks(to: Dictionary) -> String:
	var here := to.keys().filter(func(k: Variant) -> bool: return k is String and to[k] >= 0)
	var moved := here.filter(func(k: String) -> bool: return str(map().layers[to[k]].name).left(4) != k.left(4)).size()
	var unseen := here.filter(func(k: String) -> bool: return off_layers.has(to[k])).size()
	var out: PackedStringArray = []
	if moved > 0:
		out.append("1 layer lies at another depth here." if moved == 1 else "%d layers lie at another depth here." % moved)
	if unseen > 0:
		out.append("1 layer lands on a hidden one." if unseen == 1 else "%d layers land on hidden ones." % unseen)
	return " ".join(out)


## What the part of a copy is called that comes from this layer: its name, and which one of that name it is
static func _key_of(m: Dictionary, i: int) -> String:
	if i == RoomBook.walls_layer(m):
		return "SOLIDS"
	var n := range(i).filter(func(k: int) -> bool: return m.layers[k].name == m.layers[i].name).size()
	return "%s\n%d" % [m.layers[i].name, n] if n > 0 else str(m.layers[i].name)


func _stamp(c: Vector2i) -> void:
	if tool == Tool.ERASE:
		_paint(layer, c, [])
		return
	var lost := 0
	var walls := RoomBook.walls_layer(map())
	var to := targets(brush.parts)
	for part in brush.parts:                   # the walls are the last one (_seen), so they count
		var i: int = to[part]
		if i < 0:
			lost += 1
			continue
		if wall_with == Wall.NONE and i == walls and layer != walls:
			continue                               # copied when the walls were wanted
		for y in brush.h:
			for x in brush.w:
				var code: Array = brush.parts[part][y * int(brush.w) + x]
				if not code.is_empty() or part is int and brush.w * brush.h == 1:
					_paint(i, c + Vector2i(x, y), code, part is String)
	var news := remarks(to)
	if lost > 0:
		news = ("1 layer of the copy does not exist in this room and is left out. " if lost == 1
			else "%d layers of the copy do not exist in this room and are left out. " % lost) + news
	if news != "":
		said.emit(news.strip_edges())


func _stroke_to(c: Vector2i) -> void:
	if c == _last:
		return
	var n := maxi(absi(c.x - _last.x), absi(c.y - _last.y))
	var step := Vector2i.ONE if tool == Tool.ERASE else Vector2i(brush.w, brush.h)
	for i in range(1, n + 1):
		var at := Vector2i((Vector2(_last).lerp(c, float(i) / n)).round())
		var from := cell(_from)
		if (at.x - from.x) % step.x == 0 and (at.y - from.y) % step.y == 0:
			_stamp(at)
	_last = c


func _end_stroke(label: String) -> void:
	p._step.label = label
	for i in _work:
		p.put(path(), ["layers", i, "data"], _work[i])
	_work = {}
	_quiet = true
	p.commit()
	_quiet = false
	_walls = RoomBook.walls_of(map())
	over.queue_redraw()


## `part` of the brush as a pattern that begins at `from`
func _pattern(part: Array, from: Vector2i, x: int, y: int) -> Array:
	return part[posmod(y - from.y, brush.h) * int(brush.w) + posmod(x - from.x, brush.w)]


func _fill_box(r: Rect2i) -> void:
	var part := _part()
	if part.is_empty():
		return
	_begin_work()
	_put_cells(r, func(x: int, y: int) -> Array: return _pattern(part, r.position, x, y))
	_end_stroke("Fill box")


func _fill(c: Vector2i) -> void:
	if not _in_room(c):
		return
	var part := _part()
	_begin_work()
	var data := _data(layer).duplicate()
	var was := int(data[c.y * _size.x + c.x])
	var todo: Array[Vector2i] = [c]
	var seen := {c: true}
	while not todo.is_empty():
		var at: Vector2i = todo.pop_back()
		_paint(layer, at, _pattern(part, c, at.x, at.y))
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n := at + d
			if _in_room(n) and not seen.has(n) and int(data[n.y * _size.x + n.x]) == was:
				seen[n] = true
				todo.append(n)
	_end_stroke("Fill")


## The uppermost tile here becomes the brush, and its layer the one that is drawn on
func _pick(c: Vector2i) -> void:
	if not _in_room(c):
		return
	var m := map()
	var at := c.y * _size.x + c.x
	var order: Array = _layer_of.duplicate()
	order.reverse()
	if layer == RoomBook.walls_layer(m):
		order = [layer]
	for i: int in order:
		if off_layers.has(i) or int(m.layers[i].data[at]) == 0:
			continue
		layer = i
		var code := RoomBook.code(_banks, int(m.layers[i].data[at]))
		brush = {"w": 1, "h": 1, "parts": {-1: [code]}}
		tool = Tool.PAINT
		picked_tile.emit(code)
		chosen.emit()
		return


## The layers that a copy is made of: those that are shown, and last the walls, unless only the picture is wanted
func _seen() -> Array:
	var walls := RoomBook.walls_layer(map())
	var out: Array = _layer_of.filter(func(i: int) -> bool: return not off_layers.has(i))
	if walls >= 0 and (layer == walls or wall_with != Wall.NONE):
		out.append(walls)
	return out


## Does the tile of this layer at `c` go into a copy? Always, but for a wall that is not shown: that of hidden ground
## stays where it is, else the copy would have a wall that nobody sees.
func _goes_along(i: int, c: Vector2i) -> bool:
	var walls := RoomBook.walls_layer(map())
	if i != walls or show_walls or layer == walls:
		return true
	var ground := _layer_of.filter(func(k: int) -> bool: return _is_behind(k) and usual(_code_at(k, c)) != 0)
	return ground.is_empty() or ground.any(func(k: int) -> bool: return not off_layers.has(k))


## The tiles in `r` of all layers that are shown
func _taken(r: Rect2i) -> Dictionary:
	var m := map()
	var parts := {}
	for i: int in _seen():
		var codes := []
		var some := false
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				codes.append(_code_at(i, Vector2i(x, y)) if _goes_along(i, Vector2i(x, y)) else [])
				some = some or not codes[-1].is_empty()
		if some:
			parts[_key_of(m, i)] = codes
	return {"w": r.size.x, "h": r.size.y, "parts": parts}


func flip(sideways: bool) -> void:
	if brush.is_empty():
		return
	var w: int = brush.w
	var h: int = brush.h
	var bit := SceneLoader.FLIP_H if sideways else SceneLoader.FLIP_V
	for part in brush.parts:
		var from: Array = brush.parts[part]
		var to := []
		for y in h:
			for x in w:
				var c: Array = from[y * w + (w - 1 - x)] if sideways else from[(h - 1 - y) * w + x]
				to.append([c[0], c[1], int(c[2]) ^ bit] if not c.is_empty() else [])
		brush.parts[part] = to
	over.queue_redraw()
