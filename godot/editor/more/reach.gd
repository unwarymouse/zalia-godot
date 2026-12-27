extends RefCounted
## View, "Jump reach of Link": from a place in the room, his widest jumps as lines and every place where one step, one
## fall or one jump ends (JumpReach). It follows while the ground is drawn.

const OFF := Vector2i(-1, -1)

var ed: Editor
var at := OFF                                  # the place that was chosen, as JumpReach counts it
var room := ""
var spell := false
var stands := OFF                              # where he is now: at `at`, lower if its ground is gone, OFF = nowhere, or drowned
var one: Array[Vector2i] = []                  # where one jump leads
var paths := []                                # [his way in pixels of the room, with a run-up?]
var _key := []                                 # what the three above belong to
var _size := Vector2i.ZERO                     # of the room, when `at` was right
var _again := 0                                # in the middle of a stroke not before this time


func _init(editor: Editor) -> void:
	ed = editor
	ed.view.overlays.append(_draw)
	ed.menu.add("View", [[],
		["Jump reach of Link...", ask, "", {"on": is_on}],
		["... with the spell JUMP", _turn_spell, "", {"on": func() -> bool: return spell}]])


## Only the room of the place shows it: in another one the entry asks for a new place.
func is_on() -> bool:
	return at != OFF and room == ed.view.room


func ask() -> void:
	var was := is_on()
	at = OFF
	if was:
		ed.view.over.queue_redraw()
		ed.say("")
		return
	ed.close_values()
	ed.view.pick = _put
	ed.view.grab_focus()
	ed.view.over.queue_redraw()
	ed.say("Click the place where Link stands.")


func _turn_spell() -> void:
	spell = not spell
	ed.view.over.queue_redraw()


func _put(cell: Vector2i) -> void:
	var view := ed.view
	var c := JumpReach.ground_at(view._walls, view._size, cell)
	var drowns := c != OFF and _drowns(cell, c, _deep(view._size, _water(view)), view._size)
	if c == OFF or drowns:
		view.pick = _put                       # else the next try would draw a tile
		ed.say(("Link drowns there." if drowns else "There is no ground below this place.") + " Click another one, or press Esc.")
		return
	at = c
	room = view.room
	_size = view._size
	view.over.queue_redraw()
	ed.say("Green: where a step, a fall or a jump can end. Lines: his widest jumps, the bright ones with a run-up.")


## The tiles of each layer of deep water, during a stroke as they are by now
static func _water(view: RoomView) -> Array:
	var layers: Array = view.map().get("layers", [])
	return range(layers.size()).filter(func(i: int) -> bool: return RoomBook.is_drawn(layers[i]) and "LIQUID_01" in str(layers[i].name)) \
		.map(func(i: int) -> Array: return view._work.get(i, layers[i].data))


## The same as JumpReach.next wants it, empty = there is none
static func _deep(size: Vector2i, water: Array) -> PackedByteArray:
	var out := PackedByteArray()
	if not water.is_empty():
		out.resize(size.x * size.y)
	for data: Array in water:
		for i in out.size():
			if int(data[i]) != 0:
				out[i] = 1
	return out


## Does he come through deep water when he is let go at `from` and falls to `to`?
static func _drowns(from: Vector2i, to: Vector2i, deep: PackedByteArray, size: Vector2i) -> bool:
	return range(from.y, to.y).any(func(y: int) -> bool: return JumpReach._drowns(deep, size, JumpReach.body(Vector2i(to.x, y))))


func _work_out(view: RoomView, water: Array) -> void:
	var begin := Time.get_ticks_usec()
	at.y += view._size.y - _size.y             # a room gets higher and lower at its top (RoomBook.resized)
	_size = view._size
	_key = [at, spell, _size, view._walls.duplicate(), water.duplicate(true)]
	stands = JumpReach.ground_at(view._walls, _size, at) if at.x < _size.x and at.y > 0 else OFF
	var deep := _deep(_size, water)
	if stands != OFF and _drowns(at, stands, deep, _size):
		stands = OFF
	one = []
	paths = []
	if stands != OFF:
		one = JumpReach.next(view._walls, _size, stands, spell, [], [], deep)
		var body := JumpReach.body(stands)
		var foot := Vector2(body + Vector2i(8, 32))
		for dir: int in [-1, 1] if not JumpReach._drowns(deep, _size, body - Vector2i(0, 1)) else []:       # else no jump at all
			var from := JumpReach.last_pixel(view._walls, _size, stands, dir)
			var ahead := Vector2(from - body)
			for run: bool in [true, false]:
				if run and not JumpReach.can_run(view._walls, _size, from, dir):
					continue
				var path := PackedVector2Array([foot])
				if from != body:               # first along the ground to the edge
					path.append(foot + ahead)
				for by in JumpReach.arc(run, dir, 60, spell):
					if by.y > 64:
						break
					path.append(foot + ahead + by)
					if JumpReach._drowns(deep, _size, from + Vector2i(by)):
						break
				paths.append([path, run])
	_again = Time.get_ticks_usec() + 10 * (Time.get_ticks_usec() - begin)


func _draw(view: RoomView) -> void:
	if at == OFF or view.room != room:
		return
	# It takes 2 to 5 ms, at worst 12, more on a slow machine. Drawing with the mouse comes first: while the button is
	# held, at most a tenth of the time goes into this.
	var water := _water(view)
	if _key != [at, spell, view._size, view._walls, water] and (view._drag == "" or Time.get_ticks_usec() >= _again):
		_work_out(view, water)
	var to := Transform2D(0, Vector2(view.zoom, view.zoom), 0, view.pan)
	for e: Array in paths:
		# 2 wide: of a line of 1 only pieces are to be seen
		view.over.draw_polyline(to * (e[0] as PackedVector2Array), Color(1, 1, 1, 0.9 if e[1] else 0.45), 2.0)
	for c in one:
		var green := view._box_of(Rect2(c.x * 8 - 4, c.y * 8, 16, 2))
		green.size.y = maxf(green.size.y, 2)   # also to be seen from far away
		view.over.draw_rect(green, Color(0.4, 1, 0.5))
	var link := Rect2(JumpReach.body(stands if stands != OFF else at), Vector2(16, 32))
	view.over.draw_rect(view._box_of(link), Color(1, 0.9, 0.3, 1.0 if stands != OFF else 0.4), false, 1.0)
