class_name OWPanels
## The tabs of the overworld page (more/overworld.gd) beside "Ground": what stands on the map and what lies over it. It is
## read and written by OWBook. While one of the first two is in front the left button takes hold of things on the map
## (OWView.hand) and draws nothing.

const NOWHERE := OWView.NOWHERE
const GREY := Color(1, 1, 1, 0.6)              # for what explains something


## A tab that has the left button while it is in front
class Hand extends VBoxContainer:
	var ed: Editor
	var view: OWView

	func _init(editor: Editor, map: OWView, title: String) -> void:
		ed = editor
		view = map
		name = title

	func refresh() -> void:
		pass

	## The left button went down, at view._now. True = it has hold of something: over(), let_go() or give_up() follow.
	func press(_twice: bool) -> bool:
		return false

	## The mouse has moved with it
	func over() -> void:
		pass

	## It was let go. `moved`: else it was a click
	func let_go(_moved: bool) -> void:
		give_up()

	## Something came in between, or Esc: nothing is changed
	func give_up() -> void:
		pass

	## On view.over, above everything else
	func draw_on() -> void:
		pass

	## What stands beside the mouse, "" = what the map has to say of this tile (OWView)
	func tip(_c: Vector2i) -> String:
		return ""

	## The tab as it is now, but not before a button or a list in it that has just been used is done with its signal
	func _anew() -> void:
		refresh.call_deferred()
		view.over.queue_redraw()

	## Is this key for what is chosen?
	func key(_ev: InputEventKey) -> bool:
		return false

	## Text that explains, over as many lines as it needs
	func _words(t: String, c := Color.WHITE) -> Label:
		var l := ed.label(t)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", c)
		return l


## Tab "Entrances": the rooms Link gets to from the overworld, and the boulders, docks and the River Devil
class Entrances extends Hand:
	const WALKS := ["right →", "left ←", "down ↓", "up ↑"]
	const LOOKS := [[OWBook.RIGHT, "looks right"], [OWBook.LEFT, "looks left"], [OWBook.DOWN, "looks down"], [OWBook.UP, "looks up"],
		[OWBook.AS_HE_CAME, "looks as he came"]]
	const NEARLY := 11.0                       # so far from its middle an arrow is still grabbed
	const STUCK := " Link cannot walk away from %s: %s."

	var fields := {}                           # what the settings of an entrance are changed with, by a name
	var _id := 0                               # of what is chosen, 0 = nothing
	var _land := -1                            # the mouse has hold of the arrow for this one of its places outside
	var _to := NOWHERE                         # where what it has hold of would go, NOWHERE = not moved yet
	var _why := ""                             # ... why it cannot go there
	var _with := []                            # ... and all that goes along
	var _shown := []
	var _inside := {}                          # its doors that lead to another one -> that one: OWBook.leads_in
	var _box := VBoxContainer.new()

	func _init(editor: Editor, map: OWView) -> void:
		super(editor, map, "Entrances")
		var row := HFlowContainer.new()
		add_child(row)
		row.add_child(ed.button("New entrance", make, "Then click its tile on the map and choose the room."))
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scroll)
		_box.size_flags_horizontal = SIZE_EXPAND_FILL
		scroll.add_child(_box)

	## What is chosen, as OWBook.things has it now. {} = nothing
	func chosen() -> Dictionary:
		return view.thing(_id) if _id != 0 else {}

	func choose(id: int) -> void:
		_id = id
		_anew()

	## The entrance to this room, if there is one. Else what is chosen stays.
	func choose_room(room: String) -> void:
		for e: Dictionary in OWBook.entrances(ed.p):
			if e.room == room:
				choose(e.id)
				return

	## Several things may be changed by one action: the map and the tab are as it is after that, and the line says `words`.
	func _done(words: String) -> void:
		view.refresh()
		_anew()
		view._tell(words)

	# -------------------------------------------------------------- the mouse
	func press(twice: bool) -> bool:
		_land = arrow_at(view._now)
		if _land >= 0:
			return true
		var here := view.things_at(view._first)
		if here.is_empty():
			choose(0)
			return false
		if not here.any(func(e: Dictionary) -> bool: return e.id == _id):
			var on_top := here.filter(func(e: Dictionary) -> bool: return e.kind != "entrance")      # a boulder lies on it
			choose((on_top + here)[0].id)
		var e := chosen()
		if twice and e.kind == "entrance" and RoomBook.exists(ed.p, e.room):
			ed.open_room(e.room)
			return false
		_with = OWBook.goes_along(ed.p, e)
		return true

	## The line at the bottom says what letting go would do.
	func over() -> void:
		var e := chosen()
		if e.is_empty() or _land >= e.get("lands", []).size():
			return
		var from: Vector2i = e.cell + (e.lands[_land].by if _land >= 0 else Vector2i.ZERO)
		var c := view.cell(view._now)
		if _land >= 0:                         # the arrow is beside its tile: as far as the mouse came on the map
			c = Vector2i((Vector2(from) + Vector2(0.5, 0.5) + view.on_map(view._now) - view._held).floor())
		if c == _to:
			return
		_to = c
		if c == from:
			_why = ""
		elif _land >= 0:
			_why = "" if OWBook.inside(c) else "This is outside the map."
		else:
			_why = OWBook.why_not(ed.p, e, c)
		if _why != "" or c == from:
			view._tell((_why + " Let go here and nothing is changed.").strip_edges())
		elif _land >= 0:
			view._tell("Let go: he stands at %d, %d when he leaves by the %s.%s" % [c.x, c.y, _door(e.room, e.lands[_land].door).to_lower(),
				" That is in a wall." if not OWBook._stands(view._shown, c) else _stuck(c)])
		else:
			view._tell("Let go: %s %s to %d, %d.%s%s%s" % [view.words_of(_with), "go" if _several() else "goes", c.x, c.y, _raft(e, c),
				" Link gets there only with the boots." if OWBook.is_hidden(ed.p, e.gid) and _needs_boots(e, view._shown, view._shown, c) else "", _no_way_on(_with, c, e.cell)])

	func _several() -> bool:
		return " and " in view.words_of(_with)

	func let_go(moved: bool) -> void:
		var e := chosen()
		var to := _to
		var why := _why
		var land := _land
		var words := "%s %s" % [OWView._sentence(view.words_of(_with)), "are" if _several() else "is"]
		var with := _with
		give_up()
		if not moved or to == NOWHERE or e.is_empty():
			return
		if why != "":
			view._tell(why + " Nothing is changed.")
		elif to == e.cell + (e.lands[land].by if land >= 0 else Vector2i.ZERO):
			view._tell("")
		elif land >= 0:
			_put_land(e, land, to)
		else:
			var was := OWBook.tables(ed.p)
			var fault := OWBook.move_thing(ed.p, e, to)
			if fault == "":
				words += " at %d, %d now.%s%s%s%s%s" % [to.x, to.y, _raft(e, to), _dried(was, to),
					" Link gets there only with the boots now." if _needs_boots(e, was, OWBook.tables(ed.p), to) else "", _elsewhere(with, to), _no_way_on(OWBook.goes_along(ed.p, view.thing(e.id)), to)]
			_done(fault if fault != "" else words)

	func give_up() -> void:
		_to = NOWHERE
		_why = ""
		_with = []
		_land = -1
		view.over.queue_redraw()

	## Another place outside: he stands on this tile then.
	func _put_land(e: Dictionary, i: int, c: Vector2i) -> void:
		var new := e.duplicate(true)
		new.lands[i].by = c - e.cell
		OWBook.put_entrance(ed.p, new)
		_done("Link stands at %d, %d now when he leaves by the %s.%s" % [c.x, c.y, _door(e.room, e.lands[i].door).to_lower(),
			" That is in a wall: he cannot walk there." if not OWBook._stands(OWBook.tables(ed.p), c) else _stuck(c)])

	## What to say of a place from which Link does not get on, "" = he does. `from` as in _no_way_on: the thing that would come to
	## stand there may be what gets him on, so then only walls on all sides count.
	func _stuck(c: Vector2i, where := "there", from := NOWHERE) -> String:
		var tiles := OWBook.shut_in(ed.p, c) if from == NOWHERE else {c: true} if OWBook.walled_in(OWBook.tables(ed.p), c, from) else {}
		return STUCK % [where, OWBook.how_small(tiles)] if not tiles.is_empty() else ""

	## A dock on `c`: does the raft still go?
	func _raft(e: Dictionary, c: Vector2i) -> String:
		if e.kind != "dock":
			return ""
		var other := _other_dock(e)
		if other.is_empty() or other.cell.x == c.x or other.cell.y == c.y:
			return ""
		return " The raft does not go then: the other dock, at %d, %d, is not in the same row or column." % [other.cell.x, other.cell.y]

	## Things on `c` with which Link does not get on there: what the list of problems says of them (OWBook._closed_ways).
	## `from`: they are still there and would leave it. What becomes of that tile is not known yet, so it is not counted, nor
	## are the places outside that would be as in the original again.
	func _no_way_on(those: Array, c: Vector2i, from := NOWHERE) -> String:
		var t := OWBook.tables(ed.p)
		var out := ""
		for e: Dictionary in those:
			if e.kind == "dock" and _raft(e, c) == "" and not _other_dock(e).is_empty():
				out = _stuck(c, "there", from)
			elif e.kind == "entrance":
				if "_Three_Eye_Rock_Palace" in e.info and OWBook.no_flute(t, c, from) and not "flute" in out:
					out += " The flute cannot open it there: Link cannot stand two tiles above it."
				for l: Dictionary in _places_of(e) if not (from != NOWHERE and OWBook._was_so(ed.p, e, c)) else []:
					if not "walk away" in out and (l.by == Vector2i.ZERO or from == NOWHERE and OWBook._stands(t, c + l.by)):
						out += _stuck(c + l.by, "where he comes out", from)
		return out

	func _other_dock(e: Dictionary) -> Dictionary:
		for x: Dictionary in OWBook.things(ed.p):
			if x.kind == "dock" and x.route.hex_to_int() == e.route.hex_to_int() ^ 3:
				return x
		return {}

	## Does Link need the boots for this entrance on `c`, and did not where it `was`? A picture takes the water away, so that
	## is only so with one that is not seen in the game.
	func _needs_boots(e: Dictionary, was: OWMapTables, now: OWMapTables, c: Vector2i) -> bool:
		return e.kind == "entrance" and now.boots.has(c) and not was.boots.has(e.cell)

	## What can be seen takes the water for the boots away.
	func _dried(was: OWMapTables, c: Vector2i) -> String:
		return " The water for the boots on this tile is gone, also when you move it away again." 			if was.boots.has(c) and not OWBook.tables(ed.p).boots.has(c) else ""

	## Places outside that are others now, because they would have been in a wall on `to`, or because this is where the
	## original has the entrance and they are its own again
	func _elsewhere(before: Array, to: Vector2i) -> String:
		var t := OWBook.tables(ed.p)
		var home := OWBook._home(ed.p, to)
		var words := ""
		for x: Dictionary in OWBook.on_its_tile(ed.p, {"cell": to}):
			if before.any(func(e: Dictionary) -> bool: return e.id == x.id and _places_of(e) != _places_of(x)):
				if not home.has(x.id) or OWBook._lands(t, OWBook._fields(home[x.id])) != x.lands:
					return " Where he comes out has changed as well: there is a wall."
				words = " Where he comes out is as in the original again."
		return words

	## Del: the entrance goes
	func key(ev: InputEventKey) -> bool:
		if not ev.keycode in [KEY_DELETE, KEY_BACKSPACE] or chosen().is_empty():
			return false
		if chosen().kind == "entrance":
			take_away()
		else:
			view._tell("Boulders, docks and the River Devil can be moved, but not taken away.")
		return true

	## The places outside where he really comes out. The map keeps the one of a door that was connected to another room: it
	## counts again as soon as the door leads out.
	func _places_of(e: Dictionary) -> Array:
		return e.lands.filter(func(l: Dictionary) -> bool: return OWBook.leads_in(ed.p, l.door) == "")

	# -------------------------------------------------------------- on the map
	## The arrows for the places where he comes out: [{at (its middle, on the screen), way, tile, door, land (which of its
	## places)}, ...]
	func arrows() -> Array:
		var e := chosen()
		var out := []
		var many := {}
		for i: int in e.get("lands", []).size():
			var l: Dictionary = e.lands[i]
			if _inside.has(l.door):
				continue
			var tile: Vector2i = _to if i == _land and _to != NOWHERE else e.cell + l.by
			var n: int = many.get([tile, l.dir], 0)          # below each other if they are for the same tile
			many[[tile, l.dir]] = n + 1
			var way: Vector2 = {OWBook.RIGHT: Vector2.RIGHT, OWBook.LEFT: Vector2.LEFT, OWBook.DOWN: Vector2.DOWN, OWBook.UP: Vector2.UP}.get(l.dir, Vector2.ZERO)
			var by := way if way != Vector2.ZERO else Vector2(1, 1)
			out.append({"tile": tile, "way": way, "door": l.door, "land": i, "at": view.px(Vector2(tile) + Vector2(0.5, 0.5))
				+ by * (view.TILE * view.zoom / 2 + 16) + Vector2(0, (-17 if l.dir == OWBook.UP else 17) * n)})
		return out

	## For which of its places is there an arrow here? -1 = there is none
	func arrow_at(at: Vector2) -> int:
		for a: Dictionary in arrows():
			if a.at.distance_to(at) <= NEARLY:
				return a.land
		return -1

	func draw_on() -> void:
		var e := chosen()
		if e.is_empty():
			return
		var o := view.over
		_frame(view.box_of(Rect2i(e.cell, Vector2i.ONE)).grow(3), Color.WHITE)
		if _to != NOWHERE and _land < 0 and _to != e.cell:
			var box := view.box_of(Rect2i(_to, Vector2i.ONE))
			var colour := Color(0.3, 1, 0.3) if _why == "" else Color(1, 0.3, 0.25)
			o.draw_line(view.px(Vector2(e.cell) + Vector2(0.5, 0.5)), box.get_center(), colour, 2.0)
			if _why == "":
				for x: Dictionary in _with:
					view.draw_picture(int(x.gid), box)
			_frame(box.grow(3), colour)
			return
		for a: Dictionary in arrows():
			var from := view.px(Vector2(e.cell) + Vector2(0.5, 0.5))
			if a.tile != e.cell:               # he stands beside it
				var box := view.box_of(Rect2i(a.tile, Vector2i.ONE))
				o.draw_line(from, box.get_center(), Color.YELLOW, 1.0)
				_frame(box, Color.YELLOW)
			var points: PackedVector2Array = [Vector2(0, -8), Vector2(8, 0), Vector2(0, 8), Vector2(-8, 0)]
			if a.way != Vector2.ZERO:
				points = [a.way * 9, a.way * -6 + a.way.orthogonal() * 9, a.way * -6 - a.way.orthogonal() * 9]
			o.draw_colored_polygon(Transform2D(0, Vector2(1.45, 1.45), 0, a.at) * points, Color.BLACK)
			o.draw_colored_polygon(Transform2D(0, a.at) * points, Color.YELLOW)
			var t := _door(e.room, a.door)
			view._text(a.at + (Vector2(14, 4) if a.way != Vector2.LEFT else Vector2(-16 - view.width_of(t), 4)), t, Color.YELLOW)

	func _frame(box: Rect2, colour: Color) -> void:
		view.over.draw_rect(box, Color.BLACK, false, 5.0)
		view.over.draw_rect(box, colour, false, 3.0)

	# -------------------------------------------------------------- doors in words
	## The doors of a room, by which one can tell them apart: [[name, "Left edge"], [name, "Door, the 2nd from the left"], ...]
	func _doors(room: String) -> Array:
		var kinds := {}
		for e: Dictionary in RoomBook.exits(ed.p, room):
			kinds.get_or_add(RoomBook.way(e), []).append(e)
		var out := []
		for e: Dictionary in RoomBook.exits(ed.p, room):
			var way := RoomBook.way(e)
			var across := not way in [RoomBook.Way.LEFT, RoomBook.Way.RIGHT]
			var before: int = kinds[way].filter(func(x: Dictionary) -> bool:
				return RoomBook.number(x, "x" if across else "y") < RoomBook.number(e, "x" if across else "y")).size()
			var t: String = RoomBook.WAYS[way]
			if kinds[way].size() > 1:
				t += ", the %s from %s" % [["1st", "2nd", "3rd"][before] if before < 3 else "%dth" % (before + 1), "the left" if across else "above"]
			out.append([str(e.get("name", "")), t + ("" if RoomBook.number(e, "open", 1) else " (shut)")])
		return out

	func _door(room: String, name: String) -> String:
		for d: Array in _doors(room):
			if d[0] == name:
				return d[1]
		return "Door that is not there any more"

	# -------------------------------------------------------------- what is chosen, in words
	func refresh() -> void:
		var e := chosen()
		if e.is_empty():
			_id = 0
		var room := str(e.get("room", ""))
		_inside.clear()
		for x: Dictionary in RoomBook.exits(ed.p, room):
			var to := OWBook.leads_in(ed.p, str(x.get("name", "")))
			if to != "":
				_inside[str(x.name)] = to
		var key := [e, _inside.duplicate(), view.things_at(e.cell) if not e.is_empty() else [], ed.room_title(room), OWBook.comes_out(ed.p, room), OWBook.missing(ed.p),
			RoomBook.exits(ed.p, room).duplicate(true), _other_dock(e) if e.get("kind") == "dock" else {}, _pit()]
		if key == _shown:
			if fields.has("thing%d" % _id):    # clicked although it was chosen: the button has turned itself off
				fields["thing%d" % _id].set_pressed_no_signal(true)
			return
		_shown = key
		fields.clear()
		for c in _box.get_children():
			_box.remove_child(c)
			c.queue_free()
		if e.is_empty():
			_box.add_child(_words("Click an entrance (green), a boulder, a dock or the River Devil (yellow). Drag it to move it. A double click opens the room.\n\nOnly corners instead of a frame: nothing is seen of it in the game."))
			return
		_on_tile(e)
		match e.kind:
			"entrance":
				_settings(e)
			"boulder":
				_box.add_child(ed.heading("Boulder"))
				_box.add_child(_words(_boulder(e)))
			"dock":
				_box.add_child(ed.heading("Dock of the raft"))
				var other := _other_dock(e)
				_box.add_child(_words("From here the raft goes to the dock at %d, %d and back. Both have to be in the same row or column.%s" % [other.cell.x, other.cell.y, _raft(e, e.cell)]
					if not other.is_empty() else "The dock on the other side is missing: the raft does not go."))
			"monster":
				_box.add_child(ed.heading("River Devil"))
				_box.add_child(_words("The story needs it: it stands in the way until Link plays the flute."))

	static func _boulder(e: Dictionary) -> String:
		var at: int = e.info.find("_Boulder_Circle_")
		if at >= 0:
			return "Boulder %d of the circle, which the story needs. Broken with the hammer in the right order they open the pit, three tiles below boulder 1%s." \
				% [e.info.substr(at + 16, 2).to_int(), " (this one). Move the pit along when you move it, it does not go by itself" if e.info.substr(at + 16, 2) == "01" else ""]
		if "_Rauru_Boulder" in e.info:
			return "The boulder near Rauru, which the story needs. Link breaks it with the hammer. The entrance below it is for the shuffle of items and goes along."
		return "Link breaks it with the hammer. An entrance that is not seen can lie below it."

	## Several things on one tile: which of them is chosen, and the others to be chosen
	func _on_tile(e: Dictionary) -> void:
		var here := view.things_at(e.cell)
		if here.size() < 2:
			return
		_box.add_child(ed.heading("On this tile"))
		for x: Dictionary in here:
			var id: int = x.id
			var t := OWView._sentence(view.words_of([x]))
			if x.kind == "entrance":
				var ways := range(4).filter(func(i: int) -> bool: return x.doors[i] != "" and _who(x.cell, i).id == x.id)
				t = "%s  %s" % [ed.room_title(x.room), " ".join(ways.map(func(i: int) -> String: return WALKS[i].right(1))) if not ways.is_empty() else "only out"]
			var b := ed.choice(t, func() -> void: choose(id), "The arrows: he comes in here when he walks this way" if x.kind == "entrance" else "")
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.clip_text = true
			b.set_pressed_no_signal(x.id == e.id)
			fields["thing%d" % id] = b
			_box.add_child(b)

	## Which entrance on this tile takes him in when he walks this way (OWBook.WALKS)? The last one that has a door for it
	func _who(c: Vector2i, i: int) -> Dictionary:
		var out := {}
		for x: Dictionary in view.things_at(c):
			if x.kind == "entrance" and x.doors[i] != "":
				out = x
		return out

	func _settings(e: Dictionary) -> void:
		_box.add_child(ed.heading("Entrance to"))
		_box.add_child(_words(ed.room_title(e.room)))
		var there := RoomBook.exists(ed.p, e.room)
		var row := HFlowContainer.new()
		_box.add_child(row)
		if there:
			row.add_child(ed.button("Open the room", func() -> void: ed.open_room(e.room), "Or double click on the map"))
		row.add_child(ed.button("Another room...", _other_room))
		row.add_child(ed.button("Take away", take_away, "Key Del"))
		if not there:
			_box.add_child(_words("There is no such room. Choose another one, or take the entrance away.", Color(1, 0.6, 0.5)))
		_about(e)
		if there:
			_in_and_out(e)
		_look(e)

	## Where the boulders of the circle open the way in, null = the circle is not whole. That is what counts, not the entrance
	func _pit() -> Variant:
		return OWBook._circle_opens(OWBook.tables(ed.p))

	## What has to go before he gets in by an entrance on this tile
	func _in_the_way(c: Vector2i) -> String:
		var kinds := view.things_at(c).map(func(x: Dictionary) -> String: return x.kind)
		return "It lies below a boulder: he gets in when that is broken." if "boulder" in kinds \
			else "The River Devil stands on it: he gets in when the flute has driven it away." if "monster" in kinds else ""

	## What the story, the shuffle of items and boulders have to do with it
	func _about(e: Dictionary) -> void:
		var name := OWBook.story_name(e.info)
		if name != "":
			_box.add_child(_words("This is %s for the story%s. The name goes along when you move it." % [name, _needs(e.info)], Color(1, 0.9, 0.5)))
		elif "_Special_Encounter" in e.info:
			_box.add_child(_words("The story needs it: a monster that catches Link here leads him into this room.", Color(1, 0.9, 0.5)))
		elif e.cell == _pit():
			_box.add_child(_words("This is the pit of the boulder circle, which the story needs. The boulders open the tile three tiles below boulder 1: when you move the pit, move that boulder along, and the other way round.", Color(1, 0.9, 0.5)))
		elif not OWBook.missing(ed.p).is_empty():
			_box.add_child(_words("The story misses a place. If it is this one, say so:"))
			var list := [["", "no place of the story"]]
			for m: Dictionary in OWBook.missing(ed.p):
				if not list.any(func(x: Array) -> bool: return x[0] == m.name):
					list.append([m.name, "this is " + m.name])
			fields.story = ed.options(list, "", _name_it)
			_box.add_child(fields.story)
		if OWBook.tables(ed.p).shuffled.has(e.cell):         # that is for all entrances on the tile
			_box.add_child(_words("%s In an ordinary game %s." % ["Only for the shuffle of items (menu RANDO)." if e.shuffle
				else "The other entrance on this tile is for the shuffle of items (menu RANDO), and shuts this one as well.",
				"a mountain stands here" if view._is_shuffled(e.cell) else "he does not get in"], Color(1, 0.9, 0.5)))
		elif _in_the_way(e.cell) != "":
			_box.add_child(_words(_in_the_way(e.cell), GREY))

	## What it is needed for
	static func _needs(info: String) -> String:
		if "_New_Kasuto" in info:
			return " (warp flute, houses; the hammer opens it)"
		if "_Forest_Hammer" in info:
			return " (the hammer opens it)"
		if "_Three_Eye_Rock" in info:
			return " (the pause map; the flute opens it, played two tiles above it)"
		if "_North_Palace" in info:
			return " (whoever has no other place comes out here)"
		return " (warp flute, houses)" if "_Town_" in info else " (the pause map)"

	func _name_it(name: String) -> void:
		if name != "":
			OWBook.name_place(ed.p, chosen(), name)
			_done("This is %s for the story now." % name)

	# -------------------------------------------------------------- its settings
	func _grid() -> GridContainer:
		var g := GridContainer.new()
		g.columns = 2
		_box.add_child(g)
		return g

	func _row(g: GridContainer, t: String, c: Control) -> void:
		var l := ed.label(t)
		l.custom_minimum_size.x = 118
		l.clip_text = true
		l.tooltip_text = t
		l.mouse_filter = MOUSE_FILTER_STOP
		g.add_child(l)
		c.size_flags_horizontal = SIZE_EXPAND_FILL
		if c is Button or c is Label:
			c.clip_text = true
		g.add_child(c)

	func _in_and_out(e: Dictionary) -> void:
		var doors := _doors(e.room)
		if doors.is_empty():
			_box.add_child(_words("This room has no door. Make one in its tab Doors first.", Color(1, 0.6, 0.5)))
			return
		_box.add_child(ed.heading("Link comes in, when he walks"))
		var g := _grid()
		for i in 4:
			var who := _who(e.cell, i)
			if not who.is_empty() and who.id != e.id:
				var l := ed.label("in to " + ed.room_title(who.room))
				l.add_theme_color_override("font_color", GREY)
				l.tooltip_text = "The other entrance on this tile is for this way."
				l.mouse_filter = MOUSE_FILTER_STOP
				_row(g, WALKS[i], l)
				continue
			fields["in%d" % i] = ed.options(doors.map(func(d: Array) -> Array: return [d[0], "by the " + d[1].to_lower()]) + [["", "not from there"]], e.doors[i],
				func(door: String) -> void: _put(func(new: Dictionary) -> void: new.doors[i] = door))
			_row(g, WALKS[i], fields["in%d" % i])
		_box.add_child(ed.heading("Link stands on the map, when he leaves by"))
		g = _grid()
		var out := OWBook.comes_out(ed.p, e.room)
		var some := false
		for d: Array in doors:
			var x: Dictionary = RoomBook.find_exit(ed.p, d[0])[1]
			var l: Array = e.lands.filter(func(y: Dictionary) -> bool: return y.door == d[0])
			if l.is_empty() and (not OWBook._is_free(ed.p, x) or RoomMap.only_in(x)):
				continue
			if _inside.has(d[0]):
				var to := "leads to " + ed.room_title(_inside[d[0]].left(-2)) + ("" if not RoomBook.find_exit(ed.p, _inside[d[0]]).is_empty() else ", which does not exist")
				var t := ed.label(to)
				t.add_theme_color_override("font_color", GREY)
				t.tooltip_text = to + ". The map keeps the place here for when the door leads to the overworld again (room, tab Doors)."
				t.mouse_filter = MOUSE_FILTER_STOP
				_row(g, d[1], t)
				continue
			some = true
			var no: String = "not here" if not l.is_empty() else "at %d, %d" % [out[d[0]].x, out[d[0]].y] if out.has(d[0]) \
				else "near the North Castle" if str(x.get("goto")) == "OW" else "leads nowhere"
			var place := "here" if l.is_empty() or l[0].by == Vector2i.ZERO else "at %d, %d" % [e.cell.x + l[0].by.x, e.cell.y + l[0].by.y]
			fields["out" + d[0]] = ed.options([[0, no]] + LOOKS.map(func(k: Array) -> Array: return [k[0], "%s, %s" % [place, k[1]]]), l[0].dir if not l.is_empty() else 0,
				func(dir: int) -> void: look_out(d[0], dir))
			_row(g, d[1], fields["out" + d[0]])
		if _places_of(e).is_empty():
			_box.add_child(_words("Link does not come out here." if some else "Link does not come out here: all doors of this room lead to other rooms.", GREY))
		else:
			_box.add_child(_words("Drag a yellow arrow on the map to move the place.", GREY))

	## `change` gets a copy of what is chosen; one step
	func _put(change: Callable) -> void:
		var new := chosen().duplicate(true)
		if new.is_empty():
			return
		change.call(new)
		_done(OWBook.put_entrance(ed.p, new))

	## When he leaves by this door he stands here and looks there; 0 = not here. For each door there is one place, so another
	## entrance that had it lets go of it.
	func look_out(door: String, dir: int) -> void:
		var new := chosen().duplicate(true)
		var i: int = new.lands.find_custom(func(l: Dictionary) -> bool: return l.door == door)
		ed.p.begin("Entrance")
		if dir == 0:
			if i >= 0:
				new.lands.remove_at(i)
		elif i >= 0:
			new.lands[i].dir = dir
		else:
			for x: Dictionary in OWBook.entrances(ed.p):
				if x.lands.any(func(l: Dictionary) -> bool: return l.door == door):
					x.lands = x.lands.filter(func(l: Dictionary) -> bool: return l.door != door)
					OWBook.put_entrance(ed.p, x)
			new.lands.append({"door": door, "dir": dir, "by": Vector2i.ZERO})
		OWBook.put_entrance(ed.p, new)
		ed.p.commit()
		_done("")

	func _look(e: Dictionary) -> void:
		var open := CheckBox.new()
		open.text = "Open"
		open.focus_mode = FOCUS_NONE
		open.button_pressed = e.open
		open.toggled.connect(func(on: bool) -> void: _put(func(new: Dictionary) -> void: new.open = on))
		fields.open = open
		_box.add_child(open)
		var opened := view.things_at(e.cell).any(func(x: Dictionary) -> bool:    # the hammer and the flute open the tile, for all on it
			return ["_Forest_Hammer", "_New_Kasuto", "_Three_Eye_Rock"].any(func(w: String) -> bool: return w in x.info))
		if not e.open and not opened and not OWBook.tables(ed.p).shuffled.has(e.cell):
			_box.add_child(_words("Shut: nothing in the game opens it.", GREY))
		var falls := CheckBox.new()
		falls.text = "Link falls in, as into a pit"
		falls.focus_mode = FOCUS_NONE
		falls.button_pressed = e.falls != 0
		falls.toggled.connect(func(on: bool) -> void: _put(func(new: Dictionary) -> void: new.falls = OWBook.DOWN if on else 0))
		fields.falls = falls
		_box.add_child(falls)
		_box.add_child(ed.heading("Its picture in the game"))
		var row := HFlowContainer.new()
		_box.add_child(row)
		var on := _seen(e)
		var now := OWBook._tile(ed.p, on.gid)
		var hidden := OWBook.is_hidden(ed.p, on.gid)
		fields.hidden = ed.choice("Not seen", _picture.bind(OWBook.number(ed.p, OWBook.MARKS, 176)), "There is only the ground, as at most entrances of the original beside roads.")
		fields.hidden.set_pressed_no_signal(hidden)
		row.add_child(fields.hidden)
		for g: int in OWBook.pictures(ed.p):
			if OWBook.is_hidden(ed.p, g):
				continue
			var t := OWBook._tile(ed.p, g)
			var b := ed.choice("", _picture.bind(g))
			b.icon = view.icon([OWMapTables.PICTURES.find_key(t.y), t.x, 0])
			b.set_pressed_no_signal(t == now)
			fields["picture%d" % g] = b
			row.add_child(b)

	## Of several entrances on a tile one has the picture that is seen.
	func _seen(e: Dictionary) -> Dictionary:
		for x: Dictionary in view.things_at(e.cell):
			if x.kind == "entrance" and not OWBook.is_hidden(ed.p, x.gid):
				return x
		return e

	func _picture(g: int) -> void:
		var new := _seen(chosen()).duplicate(true)
		if new.gid == g or OWBook.is_hidden(ed.p, g) and OWBook.is_hidden(ed.p, new.gid):
			_shown = []                        # the button has turned itself off
			_done("")
			return
		var was := OWBook.tables(ed.p)
		new.gid = g
		var fault := OWBook.put_entrance(ed.p, new)
		if fault != "":
			_shown = []                        # what is blue is the old one
			_done(fault + " So its picture cannot be seen.")
		else:
			_done(_dried(was, new.cell).strip_edges())

	func _other_room() -> void:
		var e := chosen()
		ed.chooser.ask("Where does it lead?", RoomBook.all(ed.p).map(func(r: String) -> Array: return [r, ed.room_title(r)]), change_room, e.room)

	## It leads to another room, from the same sides, with the doors one would expect there.
	func change_room(room: String) -> void:
		var e := chosen()
		if e.is_empty() or e.room == room:
			return
		var new := e.duplicate(true)
		var ways := OWBook.usual_ways(ed.p, e.cell, room)
		new.room = room
		new.lands = ways.lands
		new.falls = ways.falls
		new.doors = range(4).map(func(i: int) -> String: return ways.doors[i] if e.doors[i] != "" or e.doors == OWBook.NONE and _who(e.cell, i).is_empty() else "")
		_done(OWBook.put_entrance(ed.p, new))

	func take_away() -> void:
		var e := chosen()
		var go := func() -> void:
			var next := view.things_at(e.cell).filter(func(x: Dictionary) -> bool: return x.id != e.id)
			OWBook.drop_entrance(ed.p, e, true)
			_id = next[0].id if not next.is_empty() else 0
			_done("The entrance to %s is taken away." % ed.room_title(e.room))
		var name := OWBook.story_name(e.info) if e.cell != _pit() else "the pit of the boulder circle"
		if name != "" or "_Special_Encounter" in e.info or e.shuffle:
			ed.sure("%s Take it away all the same?" % ("The story needs this place: it is %s." % name if name != "" else
				"The shuffle of items needs this place." if e.shuffle else "The story needs this place."), go)
		else:
			go.call()

	# -------------------------------------------------------------- a new one
	func _cave() -> int:
		return OWBook.number(ed.p, OWBook.PICTURE, 0xC0)

	## Waits for its tile. `door`: he comes out there by this one
	func make(door := "") -> void:
		view.pick = _on(door)
		view._tell("Click the tile for the new entrance. Esc stops.")

	func _on(door: String) -> Callable:
		return func(c: Vector2i) -> void: _tile(c, door)

	func _tile(c: Vector2i, door: String) -> void:
		var here := OWBook.on_its_tile(ed.p, {"cell": c})
		var gid: int = here[0].gid if not here.is_empty() else _cave()
		var why := OWBook.why_not(ed.p, {"kind": "entrance", "gid": gid}, c)
		if why != "" and OWBook.why_not(ed.p, {"kind": "entrance", "gid": OWBook.number(ed.p, OWBook.MARKS, 176)}, c) == "":
			gid = OWBook.number(ed.p, OWBook.MARKS, 176)    # below a boulder
			why = ""
		var shared: bool = not here.is_empty() and not OWBook.tables(ed.p).shuffled.has(c)
		if door != "" and (why == "" or shared or here.any(func(e: Dictionary) -> bool: return e.room == door.left(-2))):
			_make_for(c, door, gid)
		elif why == "":
			_ask_room(c, gid, false)
		elif here.size() == 1 and shared:
			ed.sure("The entrance to %s is here already, from all sides. Shall the new one be for whoever comes from the right and from below?" % ed.room_title(here[0].room),
				func() -> void: _ask_room(c, gid, true))
		else:
			view.pick = _on(door)
			view._tell(why + " Click another tile.")

	func _ask_room(c: Vector2i, gid: int, share: bool) -> void:
		var like := _like(c)
		ed.chooser.ask("Where does it lead?", [["", "A new room, empty but for a floor, like %s" % ed.room_title(like)]]
			+ RoomBook.all(ed.p).map(func(r: String) -> Array: return [r, ed.room_title(r)]), func(room: String) -> void: _make(c, room, gid, share, like))

	## The room of the nearest cave: a new one gets its music and its tiles
	func _like(c: Vector2i) -> String:
		var best := ""
		var far := INF
		for e: Dictionary in OWBook.entrances(ed.p):
			var d := Vector2(e.cell - c).length()
			if d < far and e.info == "0" and RoomBook.exists(ed.p, e.room) and not RoomBook.is_new(ed.p, e.room) and OWBook._tile(ed.p, e.gid) == OWBook._tile(ed.p, _cave()):
				best = e.room
				far = d
		return best if best != "" else ed.view.room

	## `share`: the entrance that is there keeps two sides. `room` "" = a new one
	func _make(c: Vector2i, room: String, gid: int, share := false, like := "") -> void:
		var p := ed.p
		var was := OWBook.tables(p)
		if room == "" and RoomBook.map(p, like).is_empty():
			view._tell("No room is made: the map of %s cannot be read." % like)
			return
		if room != "" and RoomBook.exits(p, room).is_empty() and not OWBook.on_its_tile(p, {"cell": c}).is_empty():     # before the other one gives two sides away
			view._tell("Nothing is made: %s has no door yet. Make one in its tab Doors first." % ed.room_title(room))
			return
		p.begin("New entrance")
		var words := ""
		if room == "":
			room = RoomBook.new_room(p, RoomBook.area_of(like), like, false, Vector2i(64, 32))
			words = "The room %s is made. " % room
		if share:
			var old: Dictionary = OWBook.on_its_tile(p, {"cell": c})[0]
			old.doors[1] = ""
			old.doors[3] = ""
			OWBook.put_entrance(p, old)
		var e := OWBook.new_entrance(p, c, room, "", gid)
		p.commit()
		_made(e, was, words)

	## He comes out here by this door: of an entrance that is here, or a new one
	func _make_for(c: Vector2i, door: String, gid: int) -> void:
		if RoomBook.find_exit(ed.p, door).is_empty():
			view._tell("This door is not there any more.")
			return
		var room: String = RoomBook.find_exit(ed.p, door)[0]
		var was := OWBook.tables(ed.p)
		for e: Dictionary in OWBook.on_its_tile(ed.p, {"cell": c}):
			if e.room == room:
				_id = e.id
				view.refresh()
				look_out(door, OWBook._usual_land(ed.p, c, room, door).dir)
				view._tell("Link comes out here by the %s now." % _door(room, door).to_lower())
				return
		var usual: bool = OWBook.usual_ways(ed.p, c, room).lands.any(func(l: Dictionary) -> bool: return l.door == door) and OWBook.on_its_tile(ed.p, {"cell": c}).is_empty()
		_made(OWBook.new_entrance(ed.p, c, room, "" if usual else door, gid), was, "")

	func _made(e: Dictionary, was: OWMapTables, words: String) -> void:
		if e.is_empty():
			_done("Nothing is made: there is no way left for this room here.")
			return
		_id = e.id
		var ways: Array = e.lands.map(func(l: Dictionary) -> String: return "the " + _door(e.room, l.door).to_lower())
		words += "The entrance to %s is made. " % e.room
		if RoomBook.exits(ed.p, e.room).is_empty():
			words += "The room has no door yet."
		elif ways.is_empty():
			words += "Link gets in, but comes out somewhere else: all its doors lead there already."
		else:
			words += "Link comes out here by %s%s." % [" and ".join(ways), "" if e.doors != OWBook.NONE else ", and does not get in"]
		view.refresh()                         # it is among the things on the map now
		_done((words + _dried(was, e.cell) + " " + _in_the_way(e.cell)).strip_edges() + _no_way_on([e], e.cell))


## Tab "Encounters": the areas, and for each the room to which a monster leads that catches Link on this ground there
class Meetings extends Hand:
	const NEARLY := 7.0                        # so far from it an edge is still grabbed
	const ROAD := "_PATH_"
	const NOTHING := "Monsters appear all the same, but nothing happens when they catch Link."

	var fields := {}                           # kind of ground -> the button with its room
	var _id := 0                               # of the chosen rectangle
	var _hold := Vector2i.ZERO                 # which edge the mouse has hold of: -1, 0, 1 across and down. (0, 0) = all of it
	var _new := Rect2i()                       # what it would become, without an area = not moved yet
	var _zones := []                           # OWBook.zones, as the map was then:
	var _of: OWMapTables
	var _points := Image.create_empty(OWBook.SIZE, OWBook.SIZE, false, Image.FORMAT_RGBA8)     # for each tile the colour of the area that counts there
	var _cover := ImageTexture.create_from_image(_points)
	var _drawn := []                           # the rectangles in it
	var _shown := []
	var _names := GridContainer.new()
	var _box := VBoxContainer.new()

	func _init(editor: Editor, map: OWView) -> void:
		super(editor, map, "Encounters")
		add_child(_words("Which room a monster leads to depends on the area and on the ground. Drag an area to move it, or its edges to make it larger or smaller.", GREY))
		_names.columns = 2
		add_child(_names)
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scroll)
		_box.size_flags_horizontal = SIZE_EXPAND_FILL
		scroll.add_child(_box)

	func zones() -> Array:
		var t := OWBook.tables(ed.p)
		if not is_same(_of, t):
			_of = t
			_zones = OWBook.zones(ed.p)
		return _zones

	## The chosen rectangle, {} = none
	func chosen() -> Dictionary:
		for z: Dictionary in zones():
			if z.id == _id:
				return z
		return {}

	func choose(id: int) -> void:
		_id = id
		_anew()

	## The area that counts on this tile, "" = none
	func area_at(c: Vector2i) -> String:
		return OWBook.area_at(_pairs(zones()), c)

	static func _pairs(some: Array) -> Array:
		return some.map(func(z: Dictionary) -> Array: return [z.name, z.rect])

	## The kind of ground of a tile, "" = one on which there are no encounters
	func ground_at(c: Vector2i) -> String:
		var code := OWBook.tables(ed.p).tiles[c.x * OWBook.SIZE + c.y]
		for g: String in OWBook.GROUNDS:
			if code in _tiles(g):
				return g
		return ""

	## The tiles that are this kind of ground, as OWMapTables.tiles has them
	func _tiles(ground: String) -> Array:
		var all = ed.p.at(OWBook.MEETINGS, ["biome_tiles", ground])
		return all.filter(func(t: Variant) -> bool: return t is float).map(func(t: float) -> int: return OWMapTables.PICTURES[OWBook.PICTURE] << 8 | int(t)) if all is Array else []

	func tip(c: Vector2i) -> String:
		if not OWBook.inside(c):
			return ""
		var zone := area_at(c)
		var ground := ground_at(c)
		var its: Dictionary = OWBook.tables(ed.p).cells.get(c, {})
		var room: String = OWBook.encounters(ed.p).get(zone, {}).get(ground, "")
		if its.get("special_enc", false) or its.get("no_enc", false) and room != "":         # main.gd, _encounter_target
			return "A monster that catches Link here leads him into the entrance on this tile: %s" % ed.room_title(its.room)
		if zone == "":
			return "No area: nothing happens when a monster catches Link"
		if ground == "":
			return "%s: no encounters on this ground" % OWBook.zone_title(zone)
		return "%s in %s: %s" % [OWBook.GROUNDS[ground], OWBook.zone_title(zone), ed.room_title(room) if room != "" else "no room"]

	# -------------------------------------------------------------- the mouse
	func press(_twice: bool) -> bool:
		_hold = Vector2i.ZERO
		var z := chosen()
		if not z.is_empty():
			var box := view.box_of(z.rect)
			if box.grow(NEARLY).has_point(view._now) and not box.grow(-minf(NEARLY, box.size.x / 4)).has_point(view._now):
				_hold = Vector2i(_edge(view._now.x, box.position.x, box.end.x), _edge(view._now.y, box.position.y, box.end.y))
				return true
			if z.rect.has_point(view._first):
				return true
		var its := area_at(view._first)
		for x: Dictionary in zones():
			if x.name == its and x.rect.has_point(view._first):
				choose(x.id)
				return true
		choose(0)
		return false

	static func _edge(at: float, from: float, to: float) -> int:
		var near := minf(NEARLY, (to - from) / 4)
		return -1 if at < from + near else 1 if at > to - near else 0

	func over() -> void:
		var z := chosen()
		if z.is_empty():
			return
		var by := Vector2i((view.on_map(view._now) - view._held).round())
		var r: Rect2i = z.rect
		if _hold == Vector2i.ZERO:
			r.position = (r.position + by).clamp(Vector2i.ZERO, Vector2i(OWBook.SIZE, OWBook.SIZE) - r.size)
		else:
			for i in 2:                        # across and down; at least one tile stays
				if _hold[i] < 0:
					var to := clampi(r.position[i] + by[i], 0, r.end[i] - 1)
					r.size[i] = r.end[i] - to
					r.position[i] = to
				elif _hold[i] > 0:
					r.size[i] = clampi(r.end[i] + by[i], r.position[i] + 1, OWBook.SIZE) - r.position[i]
		if r == _new:
			return
		_new = r
		view._tell("Let go here and nothing is changed." if r == z.rect else "Let go: %s.%s" % [_where(z.name, r), _below(z, r)])
		view.over.queue_redraw()

	static func _where(zone: String, r: Rect2i) -> String:
		return "%s reaches from %d, %d to %d, %d" % [OWBook.zone_title(zone), r.position.x, r.position.y, r.end.x - 1, r.end.y - 1]

	## Which area counts where this one would lie on others or below them: asked of the two alone, as they are in the map
	func _below(z: Dictionary, r: Rect2i) -> String:
		var above := PackedStringArray()
		var under := PackedStringArray()
		var mine := false
		for x: Dictionary in zones():
			if x.id == z.id:
				mine = true
			elif x.name != z.name and x.rect.intersects(r):
				var two := [[x.name, x.rect], [z.name, r]]
				if mine:                       # as they are in the map
					two.reverse()
				var list := above if OWBook.area_at(two, x.rect.intersection(r).position) == x.name else under
				if not OWBook.zone_title(x.name) in list:
					list.append(OWBook.zone_title(x.name))
		return (" Where %s is as well, that one counts and %s does nothing." % [" or ".join(above), OWBook.zone_title(z.name)] if not above.is_empty() else "") \
			+ (" It counts before %s." % " and ".join(under) if not under.is_empty() else "")

	func let_go(moved: bool) -> void:
		var z := chosen().duplicate()
		var r := _new
		give_up()
		if not moved or z.is_empty() or not r.has_area():
			return
		if r == z.rect:
			view._tell("")
			return
		z.rect = r
		OWBook.put_zone(ed.p, z)
		view.refresh()
		_anew()
		view._tell("%s now.%s" % [_where(z.name, r), _below(z, r)])

	func give_up() -> void:
		_new = Rect2i()
		view.over.queue_redraw()

	func key(ev: InputEventKey) -> bool:
		if not ev.keycode in [KEY_DELETE, KEY_BACKSPACE] or chosen().is_empty():
			return false
		view._tell("An area can be moved and made larger or smaller, but not taken away.")
		return true

	# -------------------------------------------------------------- on the map
	static func colour(zone: String) -> Color:
		return Color.from_hsv(fposmod({"WestA": 0.02, "EastA": 0.37, "DthMt": 0.94, "MazIs": 0.74}.get(zone.left(5), 0.0) + zone.right(2).to_int() * 0.08, 1.0), 0.75, 1.0)

	func draw_on() -> void:
		var o := view.over
		var all := []
		for z: Dictionary in zones():
			all.append([z.name, _new if z.id == _id and _new.has_area() else z.rect])
		if all != _drawn:
			_paint(all)
		o.draw_texture_rect(_cover, view.box_of(Rect2i(0, 0, OWBook.SIZE, OWBook.SIZE)), false)
		var name := str(chosen().get("name", ""))
		for z: Array in all:
			o.draw_rect(view.box_of(z[1]), Color.WHITE if z[0] == name else colour(z[0]), false, 1.0)
		for z: Dictionary in zones():
			if z.id == _id:
				var box := view.box_of(_new if _new.has_area() else z.rect)
				o.draw_rect(box, Color.BLACK, false, 5.0)
				o.draw_rect(box, Color.WHITE, false, 3.0)
				for x: float in [0.0, 0.5, 1.0]:
					for y: float in [0.0, 0.5, 1.0]:
						if x != 0.5 or y != 0.5:
							o.draw_rect(Rect2(box.position + box.size * Vector2(x, y) - Vector2(4, 4), Vector2(8, 8)), Color.WHITE)
		for z: Array in all:                   # its name in the middle of what is seen of it
			var seen := view.box_of(z[1]).intersection(Rect2(Vector2.ZERO, view.size))
			var t := OWBook.zone_title(z[0])
			var wide := view.width_of(t)
			if seen.size.x > wide + 8 and seen.size.y > 18:
				view._text((seen.get_center() + Vector2(-wide / 2, 4)).round(), t)

	func _paint(all: Array) -> void:
		_drawn = all
		_points.fill(Color.TRANSPARENT)
		for a: Array in OWBook.counting(all):
			_points.fill_rect(a[1], Color(colour(a[0]), 0.33))
		_cover.update(_points)

	# -------------------------------------------------------------- the table
	func refresh() -> void:
		var z := chosen()
		if z.is_empty():
			_id = 0
		var rooms: Dictionary = OWBook.encounters(ed.p).get(z.get("name", ""), {})
		var there := _there(z.name) if not z.is_empty() else {}
		var names := []
		for x: Dictionary in zones():
			if not x.name in names:
				names.append(x.name)
		names.sort_custom(func(a: String, b: String) -> bool: return OWBook.zone_title(a) < OWBook.zone_title(b))
		var key := [z.get("name", ""), rooms, there, names, rooms.values().map(ed.room_title)]
		if key == _shown:
			return
		_shown = key
		for c in _names.get_children() + _box.get_children():
			c.get_parent().remove_child(c)
			c.queue_free()
		fields.clear()
		for n: String in names:
			var b := ed.choice(OWBook.zone_title(n), show_area.bind(n))
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.set_pressed_no_signal(n == z.get("name", ""))
			_names.add_child(b)
		if z.is_empty():
			_box.add_child(_words("Click an area on the map or above. Where two lie on each other, the one counts whose colour is seen."))
			return
		_box.add_child(ed.heading("Encounters in %s, on" % OWBook.zone_title(z.name)))
		var g := GridContainer.new()
		g.columns = 3
		_box.add_child(g)
		for ground: String in OWBook.GROUNDS:
			var room: String = rooms.get(ground, "")
			var l := ed.label(OWBook.GROUNDS[ground])
			if not there.has(ground):
				l.add_theme_color_override("font_color", GREY)
				l.tooltip_text = "There is no such ground where this area counts."
				l.mouse_filter = MOUSE_FILTER_STOP
			g.add_child(l)
			var b := ed.button(ed.room_title(room) if room != "" else "no room", _ask.bind(z.name, ground), "Choose another room" if room != "" else _no_room(ground))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.clip_text = true
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			fields[ground] = b
			g.add_child(b)
			var to := ed.button("→", func() -> void: ed.open_room(room), "Open this room")
			to.disabled = not RoomBook.exists(ed.p, room)
			g.add_child(to)
		_box.add_child(_words("Grey: there is no such ground where this area counts.\nWhere there is \"no room\", or no area at all: %s\nOn a road none appear. One that comes from beside it leads Link into the room for the road.\nOn water, mountains and bridges none appear either, and nothing happens when one from beside catches Link there." % (NOTHING.left(1).to_lower() + NOTHING.substr(1)), GREY))

	## What happens on this ground without a room (main.gd, _ow_spawn_pass asks only for the ground)
	static func _no_room(ground: String) -> String:
		return NOTHING if ground != ROAD else "On a road no monsters appear, and nothing happens when one from beside it catches Link."

	## Another area is wanted, by its name: its largest rectangle, moved into sight
	func show_area(name: String) -> void:
		var all := zones().filter(func(z: Dictionary) -> bool: return z.name == name)
		all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rect.get_area() > b.rect.get_area())
		if all.is_empty():
			return
		if chosen().get("name", "") != name:
			choose(all[0].id)
		if not Rect2(Vector2.ZERO, view.size).intersects(view.box_of(chosen().rect).grow(-40)):
			view.look_at_cell(chosen().rect.get_center())
		_shown = []                            # the button that was blue already is not blue now
		_anew()

	## Which kinds of ground are where it counts: column by column, as OWMapTables has them
	func _there(name: String) -> Dictionary:
		var out := {}
		var tiles := OWBook.tables(ed.p).tiles
		var all := OWBook.counting(_pairs(zones()))
		var codes := {}
		for ground: String in OWBook.GROUNDS:
			codes[ground] = _tiles(ground)
		for i in all.size():
			var r: Rect2i = all[i][1]
			var above := all.slice(i + 1).filter(func(a: Array) -> bool: return a[1].intersects(r)).map(func(a: Array) -> Rect2i: return a[1].intersection(r))
			for x in range(r.position.x, r.end.x) if all[i][0] == name else []:
				var column := tiles.slice(x * OWBook.SIZE + r.position.y, x * OWBook.SIZE + r.end.y)
				for a: Rect2i in above:        # there another one counts
					for y in range(a.position.y, a.end.y) if x >= a.position.x and x < a.end.x else []:
						column[y - r.position.y] = -1
				for ground: String in codes:
					if not out.has(ground) and codes[ground].any(func(c: int) -> bool: return column.has(c)):
						out[ground] = true
		return out

	## What it is now stands at the top, so that the two lines after it are seen as well; then the rooms for encounters, then
	## all others.
	func _ask(zone: String, ground: String) -> void:
		var now: String = OWBook.encounters(ed.p).get(zone, {}).get(ground, "")
		var meet := func(r: String) -> bool: return RoomBook.number(ed.p.at(RoomBook.ROOMS, ["rooms", r]), "encounter") != 0
		var all := RoomBook.all(ed.p)
		var list := []
		if RoomBook.exists(ed.p, now):
			list = [[now, ed.room_title(now) + "  -  as it is now"], ["+", "A copy of %s, to change it for here alone" % ed.room_title(now)]]
		list.append(["", "No room"])
		for r: String in all.filter(meet):
			if r != now:
				list.append([r, ed.room_title(r) + "  -  for encounters"])
		for r: String in all:
			if r != now and not meet.call(r):
				list.append([r, ed.room_title(r)])
		ed.chooser.ask("%s in %s: which room?" % [OWBook.GROUNDS[ground], OWBook.zone_title(zone)], list, put.bind(zone, ground), now)

	## `room` "+" = a copy of the one that is there
	func put(room: String, zone: String, ground: String) -> void:
		var now: String = OWBook.encounters(ed.p).get(zone, {}).get(ground, "")
		if room == "+" and RoomBook.map(ed.p, now).is_empty():
			view._tell("No room is made: the map of %s cannot be read." % now)
			return
		ed.p.begin("Encounter")
		if room == "+":
			room = RoomBook.new_room(ed.p, RoomBook.area_of(now), now, true)
		if room != "" or now != "":
			OWBook.put_encounter(ed.p, zone, ground, room)
		ed.p.commit()
		view.refresh()
		_anew()
		var words := "%s in %s: %s now." % [OWBook.GROUNDS[ground], OWBook.zone_title(zone), "no room" if room == "" else ed.room_title(room)]
		if room == "":
			words += " " + _no_room(ground)
		if OWBook.entrances(ed.p).any(func(e: Dictionary) -> bool: return e.room == room):
			words += " It has an entrance on the map too: whoever leaves it stands where he went in, whichever door he takes."
		view._tell(words)


## The tools for drawing, a button for each. `list`: [tool, its name, its key]
class Tools extends HFlowContainer:
	var view: OWView
	var _all := {}

	func _init(ed: Editor, map: OWView, list: Array, erased: String) -> void:
		view = map
		for t: Array in list:
			_all[t[0]] = ed.choice(t[1], func() -> void:
				view.tool = t[0]
				view.chosen.emit(), "Key %s%s" % [t[2], ". " + erased if t[0] == OWView.Tool.ERASE else ""])
			add_child(_all[t[0]])

	func refresh() -> void:
		for t: int in _all:
			_all[t].set_pressed_no_signal(t == view.tool)


## Tab "Names": what the pause menu writes above its map in an encounter, drawn like the ground (OWBook.NAMES)
class Names extends VBoxContainer:
	const TOOLS := [[OWView.Tool.PAINT, "Draw", "B"], [OWView.Tool.ERASE, "Erase", "E"], [OWView.Tool.FILL, "Fill", "G"], [OWView.Tool.BOX, "Box", "R"],
		[OWView.Tool.PICK, "Pick", "I"]]
	## Names with music of their own: main.gd ow_theme_for_area
	const MUSIC := ["DEATH MOUNTAIN", "MAZE ISLAND", "VALLEY OF DEATH", "DRAGMIRE", "MAKARRHA"]
	## ... and how the names of the sets begin that have it (data/audio_sets.json); of Nomaph there are five
	const SETS := ["ISABELLE CHIMING", "Nomaph", "WYNG"]

	var ed: Editor
	var view: OWView
	var tools: Tools
	var _all := {}                             # number of a name -> its button

	func _init(editor: Editor, map: OWView) -> void:
		ed = editor
		view = map
		name = "Names"
		tools = Tools.new(ed, view, TOOLS, "The pause menu writes ??? there then.")
		add_child(tools)
		var l := ed.label("In an encounter on the map the pause menu writes the name that is painted there. It also chooses the music that begins when Link comes out onto the map.\n♪ = music of its own, if %s or %s is chosen in the options (AUDIO SET). In %s, the set of a new player, all of the overworld sounds the same.\nA room has its own name: tab Room, \"Name in the pause menu\"." % [
			", ".join(SETS.slice(0, -1)), SETS[-1], AudioSets.set_display("_Default")])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", GREY)
		add_child(l)
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scroll)
		var g := GridContainer.new()
		g.columns = 2
		g.size_flags_horizontal = SIZE_EXPAND_FILL
		scroll.add_child(g)
		for i in OWMapTables.AREA_NAMES.size():
			var n: String = OWMapTables.AREA_NAMES[i]
			if n == "???" or OWMapTables.AREA_NAMES.find(n) != i:
				continue
			var b := ed.choice(n.capitalize() + (" ♪" if n in MUSIC else ""), func() -> void:
				view.area_name = i
				if view.tool in [OWView.Tool.ERASE, OWView.Tool.PICK]:
					view.tool = OWView.Tool.PAINT
				view.chosen.emit())
			var img := Image.create_empty(14, 14, false, Image.FORMAT_RGBA8)
			img.fill(Color(OWView.colour_of(i), 1))
			b.icon = ImageTexture.create_from_image(img)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.clip_text = true
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			b.add_theme_font_size_override("font_size", 13)
			_all[i] = b
			g.add_child(b)
		view.chosen.connect(refresh)

	func refresh() -> void:
		tools.refresh()
		for i: int in _all:
			_all[i].set_pressed_no_signal(view.area_name >= 0 and OWMapTables.AREA_NAMES[i] == OWMapTables.AREA_NAMES[view.area_name])
