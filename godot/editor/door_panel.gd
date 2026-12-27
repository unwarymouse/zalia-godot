class_name DoorPanel
extends VBoxContainer
## Tab "Doors": the ways out of the room, where they lead and where Link comes in.

## What is said about a new door that does not work where it is, and how to mend it
const NEW := {RoomBook.LIFT_FLOOR: "The lift stops at the ground: cut a hole into it over the whole way down (tab Tiles).",
	RoomBook.LIFT_CEILING: "The lift stops at the ceiling: cut a hole into it over the whole way up (tab Tiles).",
	RoomBook.NO_HOLE: "Link does not fall out here yet: cut a hole into the ground above the new door (tab Tiles).",
	RoomBook.HOLE_SHUT: "Link does not get into the hole yet: cut it through all of the ground above the new door (tab Tiles)."}

var ed: Editor
var view: RoomView
var _list := ItemList.new()
var _names: Array = []
var _what := Label.new()
var _box := GridContainer.new()
var _add_kind := MenuButton.new()
var _shown := []


func _init(editor: Editor, room_view: RoomView) -> void:
	ed = editor
	view = room_view
	name = "Doors"
	var row := HFlowContainer.new()
	add_child(row)
	_add_kind.text = "New door..."
	_add_kind.flat = false
	for w in RoomBook.WAYS:
		_add_kind.get_popup().add_item(w)
	_add_kind.get_popup().id_pressed.connect(add)
	row.add_child(_add_kind)
	row.add_child(ed.button("Delete", func() -> void: view.delete_selected()))
	row.add_child(ed.button("Go there", func() -> void: ed.follow(view.sel_exit), "Or double click on the door"))
	_list.custom_minimum_size.y = 180
	_list.focus_mode = FOCUS_NONE
	_list.item_selected.connect(func(i: int) -> void: view.sel_exit = _names[i]; view.over.queue_redraw(); refresh())
	_list.item_activated.connect(func(i: int) -> void: ed.follow(_names[i]))
	add_child(_list)
	_what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_what)
	_box.columns = 2
	add_child(_box)


## Puts a new exit of this kind into the middle of what is seen
func add(kind: int) -> void:
	var p := view.p
	if view.map().is_empty():
		ed.say("The map %s of this room is missing, so there is no place for a door." % RoomBook.tile(p, view.room))
		return
	var at := Vector2i(-1, -1)
	if kind >= RoomBook.Way.DOOR:
		var m := view.map()
		at.x = clampi(view.cell(view.size / 2).x, 4, int(m.width) - 5)
	var e := RoomBook.new_exit(p, view.room, kind, at)
	p.begin("New door")
	RoomBook.put_exits(p, view.room, RoomBook.exits(p, view.room) + [e])
	if kind in [RoomBook.Way.LIFT_DOWN, RoomBook.Way.LIFT_UP]:
		RoomBook.put_rows(p, view.room, RoomBook.rows(p, view.room) + [RoomBook.lift_for(view.map(), e)])
	p.commit()
	view.sel_exit = e.name
	refresh()
	for fault: String in RoomBook.door_faults(e, view.map(), RoomBook.rows(p, view.room), RoomBook.view_of(p, view.room), RoomBook.exits(p, view.room)):
		if fault in NEW:
			ed.say(NEW[fault])


func refresh() -> void:
	_list.clear()
	_names.clear()
	if view.room == "":
		return
	var list := RoomBook.exits(view.p, view.room)
	for e: Dictionary in list:
		var n := str(e.get("name", ""))
		_names.append(n)
		_list.add_item("%s  %s  →  %s%s" % [n.right(2), RoomBook.WAYS[RoomBook.way(e)], leads(e), "" if RoomBook.number(e, "open", 1) else "  (shut)"])
		if n == view.sel_exit and n != "":
			_list.select(_list.item_count - 1)
	var found := RoomBook.find_exit(view.p, view.sel_exit) if view.sel_exit != "" else []
	var e: Dictionary = found[1] if not found.is_empty() else {}
	if ed.connecting != "":
		_what.text = "Go to the other room and click the door that belongs to %s. Esc stops." % ed.connecting
	elif e.is_empty():
		_what.text = "%d doors. Click one to change it. Dragged with Shift, only the place where Link arrives moves." % list.size()
	else:
		_what.text = "%s: %s" % [e.name, RoomBook.WAYS[RoomBook.way(e)]]
		if RoomMap.only_in(e):
			_what.text += ". Link only arrives here, he never leaves by it."
		elif RoomBook.stays_shut(view.p, view.room, e):
			_what.text += ". It is shut: " + RoomBook.shut_words(view.p, view.room, e, "here")
		elif e.get("goto") == null and RoomBook.way_back(view.p, e.name) != "":
			_what.text += ". The game leads it %s, because that door leads here." % leads(e)
		if RoomBook.number(e, "type") & 4:     # main.gd EXIT_VERT1: not where it is written and drawn
			_what.text += "%s He comes in as far across as he was in the other room, within the width of this door." % ("" if _what.text.ends_with(".") else ".")
	var key := [view.room, e.duplicate(true), ed.connecting]
	if key == _shown:
		return
	_shown = key
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	if not e.is_empty():
		_settings(e)


## Where the door leads in the game: one without a way of its own goes back to the door that leads to it
func leads(e: Dictionary) -> String:
	if RoomMap.only_in(e):
		return "only arrives here"
	var back := RoomBook.way_back(view.p, str(e.get("name", ""))) if e.get("goto") == null else ""
	return "back to " + where(back) if back != "" else where(e.get("goto"))


func where(to: Variant) -> String:
	if to == null:
		return "nowhere"
	if str(to) == "OW":
		return "overworld"
	return "%s, door %s" % [ed.room_title(str(to).left(-2)), str(to).right(2)]


func _change(new: Dictionary) -> void:
	if new.has("goto"):
		ed.connecting = ""
	RoomBook.set_exit(view.p, view.room, view.sel_exit, new)


func _add(label: String, c: Control) -> void:
	_box.add_child(ed.label(label))
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_child(c)


func _settings(e: Dictionary) -> void:
	var to := HFlowContainer.new()
	to.add_child(ed.button("By clicking", func() -> void:
		ed.connecting = view.sel_exit
		refresh(), "Then open the other room and click its door."))
	to.add_child(ed.button("From a list...", _choose))
	to.add_child(ed.button("Overworld", func() -> void: _change({"goto": "OW"})))
	to.add_child(ed.button("Nowhere", _nowhere))
	_add("Leads to", to)
	var open := CheckBox.new()
	open.button_pressed = RoomBook.number(e, "open", 1) != 0
	open.toggled.connect(func(on: bool) -> void: _change({"open": 1 if on else 0}))
	_add("Open", open)
	_across("x", "Left edge", e)
	_number("y", "Upper edge", e)
	_number("w", "Width", e, 1, 2)
	_number("h", "Height", e, 1, 2)
	_across("spawn_x", "Link arrives, across", e)
	_number("spawn_y", "Link arrives, down", e)


func _number(key: String, label: String, e: Dictionary, least := -64, otherwise := 0) -> void:
	_add(label, ed.number(least, 512, RoomBook.number(e, key, otherwise), func(v: float) -> void:
		var was := RoomBook.find_exit(view.p, view.sel_exit)
		var why := _held_back(was[1], 0, {key: int(v)}) if not was.is_empty() else ""
		_change({key: int(v)})
		if why != "":
			ed.say(why)))


func _held_back(was: Dictionary, by: int, new: Dictionary) -> String:
	return RoomBook.held_back(was, by, new, view.map(), RoomBook.view_of(view.p, view.room)) if not view.map().is_empty() else ""


## A column, as the game has it (RoomBook.column): at the edges that is not the number that is written.
func _across(key: String, label: String, e: Dictionary) -> void:
	var wide := RoomBook.number(view.map(), "width")
	var field := ed.number(-64, 512, RoomBook.column(e, key, wide))
	field.value_changed.connect(func(v: float) -> void:
		var found := RoomBook.find_exit(view.p, view.sel_exit)      # not `e`: the field stays while its arrow is held down
		if found.is_empty():
			return
		var was: Dictionary = found[1]
		var by := int(v) - RoomBook.column(was, key, wide)
		var new := {key: RoomBook.number_for(was, key, int(v), wide)}
		var now := RoomBook.column(was.merged(new, true), key, wide)
		field.set_value_no_signal(now)
		if now != RoomBook.column(was, key, wide):
			_change(new)
		var why := _held_back(was, by, new)
		if why != "":
			ed.say(why))
	_add(label, field)


func _nowhere() -> void:
	var door := view.sel_exit
	_change({"goto": null})
	var back := "" if RoomMap.only_in(RoomBook.find_exit(view.p, door)[1]) else RoomBook.way_back(view.p, door)
	if back != "":
		ed.say("%s still leads back to %s, because that door leads here. Take away the mark at \"Open\" to shut it." % [door, where(back)])


func _choose() -> void:
	var all := []
	for r: String in RoomBook.all(view.p):
		for e: Dictionary in RoomBook.exits(view.p, r):
			var n := str(e.get("name", ""))
			if n != view.sel_exit and n != "":
				all.append([n, "%s, door %s: %s" % [ed.room_title(r), n.right(2), RoomBook.WAYS[RoomBook.way(e)].to_lower()]])
	var from := view.sel_exit
	ed.chooser.ask("Where does %s lead?" % from, all, func(to: String) -> void:
		ed.connecting = ""
		RoomBook.connect_exits(view.p, from, to))
