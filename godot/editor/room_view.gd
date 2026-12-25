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
const TILE := 8
const SCREEN := Vector2(480, 270)              # what the game shows at once
const ZOOMS := [0.5, 1.0, 2.0, 3.0, 4.0, 6.0, 8.0]
const WALL_COLORS := {1: Color(1, 0.25, 0.2, 0.45), 2: Color(1, 0.85, 0.2, 0.45)}

var p: ModProject
var room := ""
var mode := Mode.TILES
var tool := Tool.PAINT
var layer := -1                                # the one that is drawn on
var off_layers := {}                               # layer -> true
var show_walls := false
var show_grid := true
var show_things := true
var show_view := false                         # the part of the room that fits on the screen
var brush := {}                                # {w, h, parts: {layer or -1 = the chosen one: [codes]}}
var placing := ""                              # the kind of entity that a click brings
var sel: Array[int] = []                       # rows
var sel_exit := ""
var play_pick := false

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
var _banks := []
var _walls := PackedInt32Array()
var _size := Vector2i.ZERO                     # in tiles
var _drag := ""                                # what the held button does
var _from := Vector2.ZERO
var _now := Vector2.ZERO
var _work := {}                                # layer -> its tiles during a stroke
var _last := Vector2i(-1, -1)
var _box := Rect2i()                           # selected tiles
var _shift := Vector2.ZERO                     # how far the selected ones are dragged
var _clip: Array = []                          # copied entities
var _quiet := false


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
	back.size = _size * TILE
	back.color = Color(str(p.at(RoomBook.SKY, [room], p.at(RoomBook.SKY, [tile], "#010101"))))
	if layer < 0 or layer >= m.layers.size():
		layer = _layer_of[-1] if not _layer_of.is_empty() else -1
	show_layers()
	_place_world()


func show_layers() -> void:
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
			elif placing != "" and _drag == "" and not play_pick:
				_draw_row(EntityBook.new_row(placing, _snap(to_room(_now)), _step()), 0.6)
	if play_pick:
		over.draw_rect(_box_of(_link_at(_now)), Color(0.3, 1, 0.3, 0.7))


func _show_ghost() -> void:
	var c := cell(_now)
	_ghost.visible = mode == Mode.TILES and tool == Tool.PAINT and _drag == "" and not play_pick and _in_room(c) and not brush.is_empty()
	if not _ghost.visible:
		return
	_ghost.position = c * TILE
	var now := [brush.hash(), layer, room, map().layers.size()]
	if now == _ghost_of:
		return
	_ghost_of = now
	for n in _ghost.get_children():
		n.free()
	for part in brush.parts:
		var i := _target(part)
		if not i in _layer_of:
			continue
		var b := []
		var data := []
		for code: Array in brush.parts[part]:
			if code.is_empty():
				data.append(0)
				continue
			var at := b.find_custom(func(e: Array) -> bool: return e[1] == code[0])
			if at < 0:
				at = b.size()
				b.append([1 + 256 * at, code[0]])
			data.append((b[at][0] + int(code[1])) | int(code[2]))
		if b.is_empty():
			continue
		var l := SceneLoader._paint_layer({"data": data}, b, TileDB.scene_set, brush.w, brush.h, false, {"cells": 0, "skipped_cells": 0, "flips": 0})
		l.material = colors_of(i)
		_ghost.add_child(l)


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
		var a := RoomBook.exit_area(e)
		var b := RoomBook.arrival(e)
		var mine: bool = e.get("name", "") == sel_exit and sel_exit != "" and mode == Mode.DOORS
		if mine and _drag == "exit":
			a.position += _shift
		if mine and _drag in ["exit", "arrival"]:
			b.position += _shift
		var c := Color.YELLOW if mine else Color(0.35, 1, 0.45)
		var box := _box_of(a)
		over.draw_rect(box, Color(c, 0.18))
		over.draw_rect(box, c, false, 2.0 if mine else 1.0)
		over.draw_rect(_box_of(b), Color(c, 0.35))
		var to = e.get("goto")
		var t: String = "%s  →  %s" % [str(e.get("name", "")).right(2), "overworld" if str(to) == "OW" else ("?" if to == null else str(to))]
		var at := Vector2(clampf(box.position.x, 4, maxf(4, size.x - 170)), clampf(box.position.y - 4, pan.y + 14, size.y - 8))
		_text(at, t + ("" if RoomBook.number(e, "open", 1) else "  (shut)"), c)


func _draw_brush() -> void:
	if _box.has_area():
		over.draw_rect(_box_of(Rect2(_box.position * TILE, _box.size * TILE)), Color(0.4, 0.9, 1), false, 2.0)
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
				if play_pick or placing != "":
					play_pick = false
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
	if play_pick:
		play_pick = false
		var at := _link_at(ev.position)
		play_at.emit(Vector2i(at.position.x / TILE, at.end.y / TILE))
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
			said.emit("%d x %d tiles selected. Ctrl+C copies, Del empties them." % [_box.size.x, _box.size.y])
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
				var new := {"spawn_x": RoomBook.number(e, "spawn_x") + d.x, "spawn_y": RoomBook.number(e, "spawn_y") + d.y}
				if was == "exit":
					new.merge({"x": RoomBook.number(e, "x") + d.x, "y": RoomBook.number(e, "y") + d.y})
				RoomBook.set_exit(p, room, sel_exit, new)
				chosen.emit()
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


func copy() -> void:
	match mode:
		Mode.TILES:
			if not _box.has_area():
				said.emit("Select tiles first (tool Select, key S).")
				return
			brush = _taken(_box)
			tool = Tool.PAINT
			said.emit("Copied: %d x %d tiles of all layers that are shown. A click puts them down." % [_box.size.x, _box.size.y])
			_box = Rect2i()
			chosen.emit()
		Mode.THINGS:
			var rows := RoomBook.rows(p, room)
			_clip = sel.map(func(i: int) -> Dictionary: return rows[i].duplicate(true))
			said.emit("%d copied. Ctrl+V puts them down at the mouse." % _clip.size())


func cut() -> void:
	if mode == Mode.DOORS:
		said.emit("A door cannot be cut. Del takes it away.")
		return
	var r := _box
	copy()
	if mode == Mode.THINGS:
		delete_selected()
	elif mode == Mode.TILES and r.has_area():
		_begin_work()
		for i: int in _seen():
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					_set_cell(i, Vector2i(x, y), [])
		_end_stroke("Cut")
		said.emit("Cut: %d x %d tiles of all layers that are shown. A click puts them down." % [r.size.x, r.size.y])


func paste() -> void:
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
	_put_rows("Paste", rows)


func delete_selected() -> void:
	match mode:
		Mode.TILES:
			if _box.has_area():
				_begin_work()
				_put_cells(_box, func(_x: int, _y: int) -> Array: return [])
				_end_stroke("Empty")
		Mode.THINGS:
			if not sel.is_empty():
				var rows := []
				var all := RoomBook.rows(p, room)
				for i in all.size():
					if not i in sel:
						rows.append(all[i])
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
		var there := RoomBook.exit_area(e).grow(2).has_point(at) and not ev.shift_pressed
		var n := str(e.get("name", ""))
		if (there or RoomBook.arrival(e).has_point(at)) and n != "" and (hit == "" or n == sel_exit):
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


func _press_tiles(ev: InputEventMouseButton) -> void:
	var c := cell(ev.position)
	if tool == Tool.SELECT:
		_drag = "select"
	elif tool == Tool.PICK:
		_pick(c)
	elif layer < 0 or layer >= map().layers.size() or not (layer in _layer_of or layer == RoomBook.walls_layer(map())):
		said.emit("Choose a layer first.")
	elif off_layers.has(layer):
		said.emit("This layer is not shown. Show it first to draw on it.")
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
	for part in brush.get("parts", {}):
		if _target(part) == layer:
			var codes: Array = brush.parts[part]
			if layer != RoomBook.walls_layer(map()) or codes.all(_is_mark):
				return codes
	return []


static func _is_mark(code: Array) -> bool:
	return code.is_empty() or code[0] == RoomBook.MARKER


func _begin_work() -> void:
	p.begin("Tiles")
	_work = {}


func _data(i: int) -> Array:
	if not _work.has(i):
		_work[i] = (map().layers[i].data as Array).duplicate()
	return _work[i]


## A tile into the stroke and onto the screen
func _set_cell(i: int, c: Vector2i, code: Array) -> void:
	if not _in_room(c) or i == RoomBook.walls_layer(map()) and not _is_mark(code):
		return
	var raw := RoomBook.raw(p, path(), code)
	_data(i)[c.y * _size.x + c.x] = raw
	if i == RoomBook.walls_layer(map()):
		_walls[c.y * _size.x + c.x] = code[1] & 255 if not code.is_empty() else 0
		return
	var node: TileMapLayer = _drawn[_layer_of.find(i)]
	if raw == 0:
		node.erase_cell(c)
		return
	if _banks.size() != map().tilesets.size():
		_banks = RoomBook.banks(map())
	var one := SceneLoader._paint_layer({"data": [raw]}, _banks, TileDB.scene_set, 1, 1, false, {"cells": 0, "skipped_cells": 0, "flips": 0})
	node.set_cell(c, one.get_cell_source_id(Vector2i.ZERO), one.get_cell_atlas_coords(Vector2i.ZERO), one.get_cell_alternative_tile(Vector2i.ZERO))
	one.free()


func _put_cells(r: Rect2i, code_at: Callable) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_set_cell(layer, Vector2i(x, y), code_at.call(x, y))


## The layer of this map that a part of the brush belongs to, -1 = none
func _target(part: Variant) -> int:
	if part is int:
		return layer
	var m := map()
	var what := str(part).get_slice("\n", 0)
	var which := str(part).get_slice("\n", 1).to_int() if "\n" in part else 0
	var n := which
	for i in m.layers.size():
		if m.layers[i].name == what or what == "SOLIDS" and i == RoomBook.walls_layer(m):
			if n == 0:
				return i
			n -= 1
	n = which
	for i in _layer_of:                        # another room calls it otherwise: the same place before or behind Link
		if str(m.layers[i].name).left(4) == what.left(4):
			if n == 0:
				return i
			n -= 1
	return -1


## What the part of a copy is called that comes from this layer: its name, and which one of that name it is
static func _key_of(m: Dictionary, i: int) -> String:
	if i == RoomBook.walls_layer(m):
		return "SOLIDS"
	var n := range(i).filter(func(k: int) -> bool: return m.layers[k].name == m.layers[i].name).size()
	return "%s\n%d" % [m.layers[i].name, n] if n > 0 else str(m.layers[i].name)


func _stamp(c: Vector2i) -> void:
	if tool == Tool.ERASE:
		_set_cell(layer, c, [])
		return
	var lost := 0
	for part in brush.parts:
		var i := _target(part)
		if i < 0:
			lost += 1
			continue
		for y in brush.h:
			for x in brush.w:
				var code: Array = brush.parts[part][y * int(brush.w) + x]
				if not code.is_empty() or part is int and brush.w * brush.h == 1:
					_set_cell(i, c + Vector2i(x, y), code)
	if lost > 0:
		said.emit("%d layers of the copy do not exist in this room and are left out." % lost)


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
		_set_cell(layer, at, _pattern(part, c, at.x, at.y))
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


## The layers that are to be seen, the walls as well if they are
func _seen() -> Array:
	var walls := RoomBook.walls_layer(map())
	return range(map().layers.size()).filter(func(i: int) -> bool:
		return show_walls or layer == walls if i == walls else i in _layer_of and not off_layers.has(i))


## The tiles in `r` of all layers that are shown
func _taken(r: Rect2i) -> Dictionary:
	var m := map()
	var parts := {}
	for i: int in _seen():
		var codes := []
		var some := false
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				codes.append(RoomBook.code(_banks, int(m.layers[i].data[y * _size.x + x])))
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
