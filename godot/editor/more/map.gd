extends RefCounted
## Room, "Map of the adventure" (key M): all rooms of an area with the ways between their doors. Where they stand and
## what joins them says RoomMap. A click chooses a room, a double click opens it, dragging from door to door connects two.

var page: Page


func _init(editor: Editor) -> void:
	page = Page.new(editor)
	editor.add_page("map", page)
	editor.menu.add("Room", [[], ["Map of the adventure", page.turn, "M", {"on": func() -> bool: return page.visible}]])


## The part of the page with the rooms on it
class Sheet extends Control:
	var tip := Callable()

	func _get_tooltip(at: Vector2) -> String:
		return tip.call(at) if tip.is_valid() else ""


class Page extends VBoxContainer:
	const ZOOMS := [0.125, 0.25, 0.5, 1.0, 1.5, 2.0, 3.0, 4.0]       # pixels of the screen for a tile
	const PICTURE := 0.5                           # of the size in the game: what the largest of ZOOMS shows
	const DOORS_FROM := 0.5                        # from this zoom on there are doors and names,
	const WORDS_FROM := 2.0                        # ... from this one on there is room for the words beside them
	const NEAR := 9.0                              # so far from the middle of a door a click still means it
	const HAND := 8.0                              # a click whose hand shakes less than this is still a click
	const BACK := Color(0.13, 0.14, 0.17)
	const WALL := Color(0.55, 0.6, 0.7)
	const PLATFORM := Color(0.85, 0.75, 0.4)
	const CHOSEN := Color.YELLOW
	const LIT := Color(0.3, 0.95, 1)
	const OPEN := Color(0.16, 0.42, 0.85)          # blue is what is in use (Editor.choice)

	var ed: Editor
	var sheet := Sheet.new()
	var area := ""
	var chosen := ""                               # a room
	var places := {}                               # room -> Rect2i in tiles
	var doors := {}                                # RoomMap.doors
	var lines := []                                # RoomMap.lines
	var back := {}                                 # RoomBook.lets_back
	var marks := {}                                # door -> where it is on the map, in tiles
	var mine := {}                                 # room -> true: changed
	## Map, its file and colour of the sky -> {walls, picture: Texture2D}: what the rooms on the screen look like. Kept as long as
	## this area is shown: the 148 maps of Maze Island take 60 MB.
	var looks := {}
	var look_of := {}                              # room -> its key in looks
	var zoom := 2.0
	var pan := Vector2.ZERO
	var _list := OptionButton.new()
	var _areas := []                               # in _list
	var _was_open := false
	var _size := Vector2.ZERO                      # of the sheet
	var _drag := ""                                # what the held button does: pan, hold (a door, not moved yet), door
	var _door := ""                                # is held or being dragged
	var _from := Vector2.ZERO                      # where it was pressed
	var _to := ""                                  # the door it would be connected to now
	var _word := {}                                # the label that was pressed
	var _labels := []                              # of this area at the zoom _labels_for, see labels()
	var _labels_for := 0.0
	var _pressed := ""                             # the room of the last click: only a second one on it opens it
	var _now := Vector2.ZERO
	var _taking := false                           # a picture is being made
	var _tiles: TileSet                            # with which they were made

	func _init(editor: Editor) -> void:
		ed = editor
		var top := HBoxContainer.new()
		add_child(top)
		top.add_child(ed.button("Back to the room", ed.close_values, "Esc or M"))
		_list.focus_mode = FOCUS_NONE
		_list.item_selected.connect(func(i: int) -> void: show_area(_areas[i]))
		top.add_child(_list)
		top.add_child(ed.button("Show all of it", fit))
		var hint := ed.label("Double click: open the room. Drag from door to door: connect them. Green: changed by you.")
		hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
		hint.clip_text = true                      # a narrow window
		hint.size_flags_horizontal = SIZE_EXPAND_FILL
		top.add_child(hint)
		sheet.size_flags_vertical = SIZE_EXPAND_FILL
		sheet.clip_contents = true
		sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS       # they are shown smaller than they are
		sheet.tip = tip
		sheet.draw.connect(_draw_map)
		sheet.gui_input.connect(_mouse)
		sheet.resized.connect(func() -> void:      # what is in the middle stays there, also when there was no size yet
			pan += (sheet.size - _size) / 2
			_size = sheet.size
			_look_again())
		add_child(sheet)
		visibility_changed.connect(func() -> void:
			if not visible:
				_was_open = false
				_let_go())
		ed.p.changed.connect(_changed)

	## The menu and the key
	func turn() -> void:
		if visible:
			ed.close_values()
		else:
			ed.open_page("map")

	# -------------------------------------------------------------- what is shown
	func refresh() -> void:
		var list := RoomMap.areas(ed.p)
		if list != _areas:
			_areas = list
			_list.clear()
			for a: String in list:
				_list.add_item(RoomBook.AREAS.get(a, a))
		if _tiles != TileDB.scene_set:             # File, "Look for new tile pictures"
			_tiles = TileDB.scene_set
			looks.clear()
		if not _was_open or not area in list:      # begins at the room that is open; the last room of an area can go
			_was_open = true
			area = RoomBook.area_of(ed.view.room)
			chosen = ed.view.room
			_work_out()
			look_at_room(chosen)
			return
		# rooms can go somewhere else by a new connection: the one that is looked at stays where it is on the screen
		var held := _held()
		var was := px(places[held].position) if held != "" else Vector2.ZERO
		_work_out()
		if places.has(held):
			pan += was - px(places[held].position)
		_look_again()

	func show_area(a: String, room := "") -> void:
		area = a
		chosen = room
		_work_out()
		if places.has(room):
			look_at_room(room)
		else:
			fit()

	func _work_out() -> void:
		_list.select(_areas.find(area))
		doors = RoomMap.doors(ed.p)
		places = RoomMap.layout(ed.p, area, doors)
		back = {}
		lines = RoomMap.lines(ed.p, area, places, doors, back)
		_labels_for = 0.0
		if not places.has(chosen):
			chosen = ""
		marks.clear()
		for n: String in doors:
			var place: Rect2i = places.get(doors[n].room, Rect2i())
			if place.has_area():
				marks[n] = Vector2(place.position) + RoomMap.spot(doors[n].exit, place.size)
		mine.clear()
		for r: String in places:
			if RoomBook.is_mine(ed.p, r):
				mine[r] = true
		look_of = _look_keys()
		var used := look_of.values()
		for k: Array in looks.keys():              # of another area, or as a room was before
			if not k in used:
				looks.erase(k)

	## Room -> what its picture depends on. ModProject watches only the files that it has read, so the others are told
	## apart by their time.
	func _look_keys() -> Dictionary:
		var out := {}
		for r: String in places:
			var t := RoomBook.tile(ed.p, r)
			var path := RoomBook.map_path(t)
			var file := "" if ed.p._now.has(path) else ModFiles.outside(path)
			out[r] = [t, ModProject._stamp(file) if file != "" else "", str(ed.p.at(RoomBook.SKY, [r], ed.p.at(RoomBook.SKY, [t], "#010101")))]
		return out

	## Back from another program, which can have written maps
	func _notification(what: int) -> void:
		if what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN] and visible and _was_open and _look_keys() != look_of:
			refresh()

	## Of the rooms to be seen the chosen one, else the one nearest to the middle, "" = there is none
	func _held() -> String:
		var seen := _seen()
		return chosen if chosen in seen else (seen[0] if not seen.is_empty() else "")

	func _changed(paths: Array) -> void:
		if _drag in ["hold", "door"]:              # Ctrl+Z meanwhile: what the line at the bottom says is not true any more
			_let_go()
			ed.say("The adventure has changed, the door is let go.")
		for k: Array in looks.keys():
			if RoomBook.map_path(k[0]) in paths:
				looks.erase(k)

	func fit() -> void:
		var whole := RoomMap.bounds(places)
		zoom = ZOOMS[0]
		for z: float in ZOOMS:
			if (Vector2(whole.size) * z + Vector2(40, 40)).max(sheet.size) == sheet.size:
				zoom = z
		_middle(Rect2(whole).get_center())

	func look_at_room(room: String) -> void:
		if places.has(room):
			_middle(Rect2(places[room]).get_center())

	func _middle(at: Vector2) -> void:
		pan = (sheet.size / 2 - at * zoom).round()
		_look_again()

	func _look_again() -> void:
		set_process(true)
		sheet.queue_redraw()

	func px(at: Vector2) -> Vector2:
		return pan + at * zoom

	func box_of(room: String) -> Rect2:
		return Rect2(px(places[room].position), places[room].size * zoom)

	## The rooms on the screen, those nearest to the middle first
	func _seen() -> Array:
		var whole := Rect2(Vector2.ZERO, sheet.size)
		var far := {}
		for r: String in places:
			var box := box_of(r)
			if box.intersects(whole):
				far[r] = box.get_center().distance_squared_to(whole.size / 2)
		var out := far.keys()
		out.sort_custom(func(a: String, b: String) -> bool: return far[a] < far[b])
		return out

	## What the rooms look like: their walls first, a few rooms in each frame, then one picture a frame. Not while the
	## mouse moves something: that comes first.
	func _process(_delta: float) -> void:
		if not visible:
			return
		var until := Time.get_ticks_usec() + 6000
		for r: String in _seen():
			if looks.has(look_of[r]):
				continue
			if Time.get_ticks_usec() > until:
				return
			looks[look_of[r]] = {"walls": _walls(r)}
			sheet.queue_redraw()
		if _taking or _drag != "":
			return
		for r: String in _seen():
			if not looks[look_of[r]].has("picture"):
				_take(r, looks[look_of[r]])
				return
		set_process(false)

	func _take(room: String, look: Dictionary) -> void:
		_taking = true
		look.picture = null                        # asked for: without a screen there is none
		var img := await Snapshot.take(self, ed.p, room, PICTURE)
		_taking = false
		if img != null:                            # if the room was changed meanwhile, `look` is not in looks any more
			img.generate_mipmaps()
			look.picture = ImageTexture.create_from_image(img)
			sheet.queue_redraw()

	## The walls, a point for each tile. null = its map is missing
	func _walls(room: String) -> Texture2D:
		var m := RoomMap.map_of(ed.p, room)
		if m.is_empty():
			return null
		var out := Image.create(int(m.width), int(m.height), false, Image.FORMAT_RGBA8)
		var walls := RoomBook.walls_of(m)
		for i in walls.size():
			if walls[i] != 0:
				out.set_pixel(i % int(m.width), i / int(m.width), PLATFORM if walls[i] == 2 else WALL)
		return ImageTexture.create_from_image(out)

	# -------------------------------------------------------------- drawing
	func _draw_map() -> void:
		sheet.draw_rect(Rect2(Vector2.ZERO, sheet.size), BACK)
		for bright: bool in [false, true]:         # under the rooms, those of the chosen one last
			for l: Dictionary in lines:
				if _of_chosen(l) == bright:
					_draw_line(l, bright)
		var seen := _seen()
		for r: String in seen:
			_draw_room(r)
		for l: Dictionary in lines:                # and again, faintly: from which door to which
			if _of_chosen(l):
				_draw_line(l, true, 0.35)
		if zoom >= DOORS_FROM:
			var words_at := []
			var beside := labels()
			for w: Dictionary in beside:           # from which door
				sheet.draw_line(px(marks[w.door]), px(marks[w.door]).clamp(w.box.position, w.box.end), Color(1, 1, 1, 0.6), 1.0)
			for r: String in seen:
				words_at.append(_draw_name(r))
			for w: Dictionary in beside:
				_draw_label(w)
				words_at.append(w.box)
			for l: Dictionary in lines:
				if not l.both and _joins(l):
					_draw_arrow(l, words_at)
			for n: String in marks:
				_draw_mark(n)
		if _drag == "door":
			sheet.draw_line(px(marks[_door]), px(marks[_to]) if _to != "" else _now, CHOSEN, 3.0)

	func _room(door: String) -> String:
		return doors[door].room if doors.has(door) else ""

	## Does it go from one room on this map to another?
	func _joins(l: Dictionary) -> bool:
		return marks.has(l.b) and _room(l.a) != _room(l.b)

	func _of_chosen(l: Dictionary) -> bool:
		return chosen != "" and chosen in [_room(l.a), _room(l.b)]

	func _draw_line(l: Dictionary, bright: bool, strong := 1.0) -> void:
		var from := px(l.from)
		var to := px(l.to)
		if not _joins(l) or not Rect2(from, to - from).abs().grow(3).intersects(Rect2(Vector2.ZERO, sheet.size)):
			return
		sheet.draw_line(from, to, Color(1, 1, 1, 0.95 * strong) if bright else Color(0.55, 0.68, 0.9, 0.75), 3.0 if bright else 1.5, true)

	func _draw_room(r: String) -> void:
		var box := box_of(r)
		var look: Dictionary = looks.get(look_of[r], {})
		sheet.draw_rect(box, Color(0.05, 0.06, 0.08))
		var pic: Texture2D = look.picture if look.get("picture") != null else look.get("walls")
		if pic != null:
			sheet.draw_texture_rect(pic, box, false)
		sheet.draw_rect(box, Editor.MINE if mine.has(r) else Color(1, 1, 1, 0.35), false, 2.0 if mine.has(r) else 1.0)
		if r == chosen:
			sheet.draw_rect(box.grow(3), CHOSEN, false, 3.0)

	## Above the room, where there is no room for all of it only the last part; the one that is open in the editor has it
	## in blue. Returns where it is.
	func _draw_name(r: String) -> Rect2:
		var f := sheet.get_theme_default_font()
		var points := 12 if zoom >= 1 else 10
		var box := box_of(r)
		var wide := box.size.x + (RoomMap.GAP.x - 4) * zoom        # not into the name of the next one
		var t := ed.room_title(r)
		for shorter: String in [r, r.trim_prefix("_%s_" % area)]:
			if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x > wide:
				t = shorter
		var at := box.position + Vector2(0, -6 if zoom >= 1 else -4)
		var long := minf(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x, wide)
		var out := Rect2(at + Vector2(-3, 3 - points - 3), Vector2(long + 6, points + 3))
		if r == ed.view.room:
			sheet.draw_rect(out, OPEN)
		sheet.draw_string_outline(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, wide, points, 4, Color.BLACK)
		sheet.draw_string(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, wide, points, Editor.MINE if mine.has(r) else Color.WHITE)
		return out

	func _draw_mark(n: String) -> void:
		var half := 2.0 if zoom < 1 else (3.0 if zoom < 1.5 else 4.0)
		var c := Color.WHITE
		if _drag == "door":
			if n in [_door, _to]:
				c = CHOSEN
				half += 3
			elif can_join(_door, n):
				c = LIT
				half += 2
			else:
				c = Color(1, 1, 1, 0.3)
		var box := Rect2(px(marks[n]), Vector2.ZERO).grow(half)
		sheet.draw_rect(box.grow(1), Color.BLACK)
		sheet.draw_rect(box, c)

	## Near the end of a way that does not lead back, before the words that stand there
	func _draw_arrow(l: Dictionary, words_at: Array) -> void:
		if not Rect2(Vector2.ZERO, sheet.size).grow(100).has_point(px(l.to)):
			return
		var way := (px(l.to) - px(l.from)).normalized()
		var long := 5 + 2 * zoom
		var tip := px(l.to) - way * 6
		var free := tip
		while free.distance_to(px(l.from)) > long + 1 and words_at.any(func(b: Rect2) -> bool: return b.intersects(Rect2(free, Vector2.ZERO).expand(free - way * long).grow(1))):
			free -= way
		if free.distance_to(px(l.from)) > long:
			tip = free
		var side := way.orthogonal() * long * 0.5
		sheet.draw_colored_polygon(PackedVector2Array([tip, tip - way * long + side, tip - way * long - side]), Color.WHITE if _of_chosen(l) else Color(0.65, 0.78, 1))

	## Where the line of a door ends that leads out of the map, and its label begins: above a room it is clear of the name
	func _outside(n: String) -> Vector2:
		var step: Vector2i = RoomMap.STEPS[RoomBook.way(doors[n].exit)]
		var out := px(RoomMap._outside(marks[n], places[doors[n].room], step))
		return Vector2(out.x, minf(out.y, px(marks[n]).y - 20)) if step == Vector2i.UP and zoom >= DOORS_FROM * 2 else out

	## The words beside the doors that do not lead to another room on this map: [{box: Rect2, text, door, to: room}]. Where
	## there is no room for words they are small squares.
	func labels() -> Array:
		if zoom != _labels_for:                    # they take 10 ms in the largest area, too long for each picture
			_labels_for = zoom
			_labels = _place_labels() if zoom >= DOORS_FROM * 2 else []
			for w: Dictionary in _labels:
				w.at = w.box.position - pan
		for w: Dictionary in _labels:
			w.box.position = w.at + pan
		return _labels

	func _place_labels() -> Array:
		var all := []
		var f := sheet.get_theme_default_font()
		for l: Dictionary in lines:
			if _joins(l):
				continue
			var ends := [l.a]
			if marks.has(l.b) and doors[l.b].to == l.a and l.b != l.a:       # two doors of one room that belong together
				ends.append(l.b)
			for n: String in ends:
				var d: Dictionary = doors[n]
				var shut := RoomBook.stays_shut(ed.p, d.room, d.exit)
				var t := "overworld"
				if l.b == "":
					t = "missing" if d.to != "" and d.to != "OW" and not doors.has(d.to) else "shut" if shut else "nowhere"
				elif l.b != "OW":
					t = "same room" if marks.has(l.b) else _room(l.b)
				if (RoomMap.only_in(d.exit) or l.into and l.b != "") and t != "same room":
					t = "from " + (t if l.b != "" else "nowhere")
				var step: Vector2i = RoomMap.STEPS[RoomBook.way(d.exit)]
				var size_of := Vector2(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 8, 16) if zoom >= WORDS_FROM else Vector2(7, 7)
				var corner := _outside(n) - size_of / 2 + Vector2(step) * size_of / 2
				all.append({"box": Rect2(corner, size_of), "text": t, "door": n, "to": _room(l.b) if not marks.has(l.b) else "", "step": step})
		var ways := {}                             # room -> the lines that end at its doors
		for l: Dictionary in lines:
			if _joins(l):
				ways.get_or_add(_room(l.a), []).append(l)
				ways.get_or_add(_room(l.b), []).append(l)
		var has_to := func(w: Dictionary) -> bool: return _crossed(w.box, ways.get(_room(w.door), []))
		var out := []
		for w: Dictionary in all.filter(has_to) + all.filter(func(w: Dictionary) -> bool: return not has_to.call(w)):
			w.box = _aside(w, out, ways.get(_room(w.door), []))      # those that have to move choose their place first
			out.append(w)
		return out

	## The label, moved along the edge of its room as little as needed: not on another one, and not on a way, which would
	## seem to lead to what the label says. If that takes it far from its door, only the ways of this door count.
	func _aside(w: Dictionary, others: Array, ways: Array) -> Rect2:
		var along := Vector2(absi(w.step.y), absi(w.step.x))
		for far: int in [60, 200]:
			for i in 2 * far:
				var out := Rect2(w.box.position + along * ((i + 1) / 2) * (-1 if i % 2 == 1 else 1), w.box.size)
				if not others.any(func(o: Dictionary) -> bool: return o.box.grow(2).intersects(out)) and not _crossed(out, ways):
					return out
			ways = ways.filter(func(l: Dictionary) -> bool: return w.door in [l.a, l.b])
		return w.box

	## Does one of these lines go through the box, or so close that its arrow would touch it?
	func _crossed(box: Rect2, ways: Array) -> bool:
		var b := box.grow(3 + zoom)
		var corners := PackedVector2Array([b.position, Vector2(b.end.x, b.position.y), b.end, Vector2(b.position.x, b.end.y)])
		return ways.any(func(l: Dictionary) -> bool: return not Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([px(l.from), px(l.to)]), corners).is_empty())

	func _draw_label(w: Dictionary) -> void:
		if not w.box.intersects(Rect2(Vector2.ZERO, sheet.size)):
			return
		var c := Color(0.75, 0.85, 1) if w.to != "" else Color(0.7, 0.7, 0.7)
		if w.text in ["nowhere", "missing", "from nowhere"]:
			c = Color(1, 0.6, 0.45)
		sheet.draw_rect(w.box, Color(0.08, 0.09, 0.12) if zoom >= WORDS_FROM else c)
		sheet.draw_rect(w.box, Color(c, 0.6), false, 1.0)
		if zoom >= WORDS_FROM:
			sheet.draw_string(sheet.get_theme_default_font(), w.box.position + Vector2(4, 12), w.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, c)

	# -------------------------------------------------------------- what is under the mouse
	func door_at(at: Vector2) -> String:
		var out := ""
		var far := NEAR
		for n: String in marks if zoom >= DOORS_FROM else {}:
			var d := px(marks[n]).distance_to(at)
			if d < far:
				far = d
				out = n
		return out

	func label_at(at: Vector2) -> Dictionary:
		for w: Dictionary in labels():
			if w.box.grow(2).has_point(at):
				return w
		return {}

	## Its name counts as well, but not where it reaches into the room above
	func room_at(at: Vector2) -> String:
		for name_too: float in [0, 16] if zoom >= DOORS_FROM else [0]:
			for r: String in places:
				if box_of(r).grow_individual(0, name_too, 0, 0).has_point(at):
					return r
		return ""

	func tip(at: Vector2) -> String:
		if _drag != "":
			return ""
		var n := door_at(at)
		if n == "":
			var w := label_at(at)
			if not w.is_empty():
				return leads(w.door) + (" A click goes there." if w.to != "" or _is_on_overworld(w.door) else "")
			var r := room_at(at)
			if r == "":
				return ""
			var gone: bool = looks.get(look_of[r], {"walls": self}).walls == null
			return ed.room_title(r) + (", changed by you" if mine.has(r) else "") + (". Its map is missing." if gone else "")
		return leads(n)

	## A door to the overworld with a place there. By the door of an encounter Link comes out where he was.
	func _is_on_overworld(n: String) -> bool:
		return doors[n].to == "OW" and RoomBook.number(ed.p.at(RoomBook.ROOMS, ["rooms", doors[n].room]), "encounter") == 0

	## "the right edge of _WestA_3"; the number of the door where a room has several of this kind
	func words(n: String) -> String:
		if not doors.has(n):
			return n
		var d: Dictionary = doors[n]
		var way := RoomBook.way(d.exit)
		var like := RoomBook.exits(ed.p, d.room).filter(func(e: Dictionary) -> bool: return RoomBook.way(e) == way)
		return "the %s%s of %s" % [RoomBook.WAYS[way].to_lower(), " " + n.right(2) if like.size() > 1 else "", d.room]

	## A whole sentence: where this door leads
	func leads(n: String) -> String:
		var to: String = doors[n].to
		if RoomMap.only_in(doors[n].exit):
			return "Nobody arrives at %s." % words(n) if to == "" else "Link only arrives at %s, from %s." % [words(n), _whereto(to)]
		if RoomBook.stays_shut(ed.p, doors[n].room, doors[n].exit) and (to == "" and doors[n].exit.get("goto") == null or to == "OW" or to != n and doors.has(to)):
			return _large(words(n)) + (" would lead to %s, but it" % _whereto(to) if to != "" else "") + " is shut: " + RoomBook.shut_words(ed.p, doors[n].room, doors[n].exit, "there", back)
		var out := _large(words(n)) + " leads "
		if to == "OW":
			return out + "to the overworld."
		if to == n:
			return out + "back to itself."
		if not doors.has(to):
			return out + ("to %s, which does not exist." % to if to != "" else "nowhere.")
		if doors[to].to == n and RoomBook.stays_shut(ed.p, doors[to].room, doors[to].exit) and RoomBook.lets_back(ed.p, doors[to].exit, back):
			return out + "to %s, which is shut: %s" % [words(to), RoomBook.shut_words(ed.p, doors[to].room, doors[to].exit, "there", back)]
		return out + "to %s%s." % [words(to), "" if doors[to].to == n and RoomMap._is_way_out(ed.p, doors[to]) else ", but not back"]

	func _whereto(to: String) -> String:
		return "the overworld" if to == "OW" else words(to)

	static func _large(t: String) -> String:
		return t.left(1).to_upper() + t.substr(1)

	# -------------------------------------------------------------- mouse and keys
	func _mouse(ev: InputEvent) -> void:
		if not ev is InputEventMouse:
			return
		var was := _now
		_now = ev.position
		if ev is InputEventMouseButton:
			match ev.button_index:
				MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
					if ev.pressed:
						_wheel(1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -1, ev)
				MOUSE_BUTTON_MIDDLE:               # does nothing while the left one has hold of a door
					if ev.pressed and _drag == "":
						_drag = "pan"
					elif not ev.pressed and _drag == "pan":
						_drag = ""
				MOUSE_BUTTON_LEFT:
					if ev.pressed:
						_press(ev.double_click)
					else:
						_release()
			sheet.accept_event()
		elif _drag == "pan":
			if ev.button_mask & (MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_MIDDLE):
				pan += _now - was
			else:                                  # a window got the letting go
				_drag = ""
			_look_again()
		elif _drag in ["hold", "door"]:
			if _now.distance_to(_from) > HAND:
				_drag = "door"
			if _drag == "door":
				_over()

	## As in the room (RoomView._button): larger and smaller around the mouse, with Shift or Ctrl to the side or up and down
	func _wheel(up: int, ev: InputEventMouseButton) -> void:
		if ev.shift_pressed or ev.is_command_or_control_pressed():
			pan += (Vector2(80, 0) if ev.shift_pressed else Vector2(0, 80)) * up
		else:
			var at := (_now - pan) / zoom
			zoom = ZOOMS[clampi(ZOOMS.find(zoom) + up, 0, ZOOMS.size() - 1)]
			pan = (_now - at * zoom).round()
		if _drag == "door":
			_over()
		_look_again()

	func _press(twice: bool) -> void:
		_word = {}
		_drag = "pan"
		if Input.is_key_pressed(KEY_SPACE):
			return
		var n := door_at(_now)
		var r := _room(n) if n != "" else room_at(_now)
		if twice and r != "" and r == _pressed:
			_drag = ""
			ed.open_room(r)
			return
		_pressed = r
		if n == "":
			_word = label_at(_now)
			if not _word.is_empty():
				_drag = ""
				_pressed = ""
				return
		if r != "":
			chosen = r
		if n != "":
			_drag = "hold"
			_door = n
			_from = _now
			ed.say(leads(n) + " Drag it to another door to connect them.")
		sheet.queue_redraw()

	func _release() -> void:
		var was := _drag
		var a := _door
		var b := _to
		_let_go()
		if was == "door" and b != "":
			join(a, b)
		elif not _word.is_empty() and label_at(_now).get("door") == _word.door:
			if _word.to != "":
				var to: String = _word.to
				_word = {}
				show_area(RoomBook.area_of(to), to)
			elif _is_on_overworld(_word.door):
				var out: String = _word.door
				_word = {}
				ed.follow(out)
			else:
				ed.say(leads(_word.door))

	func _let_go() -> void:
		_drag = ""
		_door = ""
		_to = ""
		sheet.queue_redraw()

	## Another door is under the mouse, or none: the line at the bottom says what letting go would do
	func _over() -> void:
		var n := door_at(_now)
		var to := n if n != "" and can_join(_door, n) else ""
		if to != _to:
			_to = to
			ed.say(would(_door, to) if to != "" else "Let go here and nothing is changed.")
		elif to == "" and n != "" and n != _door:
			ed.say("These two are connected already.")
		sheet.queue_redraw()

	func _unhandled_key_input(ev: InputEvent) -> void:
		if not ev.pressed or ev.ctrl_pressed or ev.alt_pressed or ev.meta_pressed or ev.shift_pressed:
			return
		if ev.keycode == KEY_M and not ev.echo:
			var f := get_viewport().gui_get_focus_owner()
			if f is LineEdit and f.is_editing() or f is TextEdit or ed.view._drag != "":
				return
			turn()
		elif not visible:
			return
		elif ev.keycode == KEY_ESCAPE and _drag in ["hold", "door"]:
			_let_go()
			ed.say("Nothing is changed.")
		elif ev.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			pan -= {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN}[ev.keycode] * 64
			_look_again()
		else:
			return
		get_viewport().set_input_as_handled()

	# -------------------------------------------------------------- connecting
	## Any two doors, but not one with itself, and not two that are connected already
	func can_join(a: String, b: String) -> bool:
		return a != b and not (doors[a].to == b and doors[b].to == a)

	## What it would do, and which ways it takes away. Short, because the line at the bottom is
	func would(a: String, b: String) -> String:
		var cut: PackedStringArray = []
		var lost := _lost(a, b)
		for n: String in [a, b] + lost:
			var to: String = n if n in lost else doors[n].to
			var where := _whereto(to) + (" (leads nowhere then)" if to in lost else "")
			if not to in ["", a, b] and not where in cut and not RoomMap.only_in(doors[n].exit):
				cut.append(where)
		return "Let go: connects %s with %s.%s" % [words(a), words(b),
			" Cut: the way%s to %s." % ["s" if cut.size() > 1 else "", " and to ".join(cut)] if not cut.is_empty() else ""]

	## Doors without a way of their own that lead back to one of these two, and that no other door leads to
	func _lost(a: String, b: String) -> Array:
		return doors.keys().filter(func(n: String) -> bool:
			return not n in [a, b] and doors[n].to in [a, b] and doors[n].exit.get("goto") == null and not RoomMap.only_in(doors[n].exit) \
				and not doors.keys().any(func(m: String) -> bool: return not m in [n, a, b] and doors[m].exit.get("goto") == n))

	func join(a: String, b: String) -> void:
		doors = RoomMap.doors(ed.p)
		if not (doors.has(a) and doors.has(b)):    # taken back with Ctrl+Z while the button was held
			ed.say("This door is not there any more. Nothing is changed.")
			return
		var before := []                           # doors that led here and back; they keep their own way
		for e: Array in [[a, b], [b, a]]:
			var to: String = doors[e[0]].to
			if doors.has(to) and not to in [a, b] and not RoomMap.only_in(doors[to].exit):
				before.append([to, e[0]])
		var lost := _lost(a, b).map(words)
		ed.connecting = ""                         # "By clicking" may have waited for just this
		RoomBook.connect_exits(ed.p, a, b)
		doors = RoomMap.doors(ed.p)
		var still := before.filter(func(e: Array) -> bool: return doors[e[0]].to == e[1]).map(func(e: Array) -> String: return words(e[0]))
		ed.say("%s and %s are connected.%s%s" % [_large(words(a)), words(b),
			" %s still lead%s there." % [_large(" and ".join(still)), "s" if still.size() == 1 else ""] if not still.is_empty() else "",
			" %s lead%s nowhere now." % [_large(" and ".join(lost)), "s" if lost.size() == 1 else ""] if not lost.is_empty() else ""])
