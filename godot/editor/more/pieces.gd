extends RefCounted
## Edit, "Keep these tiles as a piece..." and "Pieces...": the question for a name, and the window of the kept pieces.
## Two dialogs at once would block each other: the window goes away for a question and comes back after it.

const PIC := Vector2(320, 280)

var ed: Editor
var ask := ConfirmationDialog.new()            # the name of a new piece, or a new name
var name_field := LineEdit.new()
var window := AcceptDialog.new()
var list := ItemList.new()
var _shown := []                               # the pieces in the list, as they were when it was filled
var _pic := Node2D.new()                       # the chosen one as it would look in the room that is open
var _text := Label.new()                       # what the picture does not show
var _then := Callable()                        # gets the name


func _init(editor: Editor) -> void:
	ed = editor
	name_field.max_length = 60
	name_field.placeholder_text = "Name of the piece"
	name_field.custom_minimum_size.x = 320
	name_field.text_changed.connect(func(t: String) -> void: ask.get_ok_button().disabled = t.strip_edges() == "")
	ask.add_child(name_field)
	ask.register_text_enter(name_field)
	ask.confirmed.connect(_named)
	ed.add_child(ask)
	window.title = "Pieces"
	window.ok_button_text = "Use"
	window.confirmed.connect(use)
	window.add_button("Rename...", true, "rename")
	window.add_button("Delete", true, "delete")
	window.add_cancel_button("Close")
	window.custom_action.connect(_action)
	var row := HBoxContainer.new()
	window.add_child(row)
	list.custom_minimum_size = Vector2(240, PIC.y)
	list.item_selected.connect(_show.unbind(1))
	list.item_activated.connect(func(_i: int) -> void:
		window.hide()
		use())
	row.add_child(list)
	var right := VBoxContainer.new()
	row.add_child(right)
	var frame := SubViewportContainer.new()
	frame.custom_minimum_size = PIC
	frame.stretch = true
	right.add_child(frame)
	var port := SubViewport.new()
	port.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	frame.add_child(port)
	port.add_child(_pic)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(PIC.x, 64)
	right.add_child(_text)
	ed.add_child(window)
	ed.menu.add("Edit", [[],
		["Keep these tiles as a piece...", keep, "", {"off": ed.values_open}],
		["Pieces...", open, "", {"off": ed.values_open}]])


# ------------------------------------------------------------------ a new one
func keep() -> void:
	var v := ed.view
	# the room may have been made smaller since they were selected
	var r := v._box.intersection(Rect2i(Vector2i.ZERO, v._size))
	if v.mode != RoomView.Mode.TILES or not r.has_area() or v.map().is_empty():
		ed.say("Select tiles first (tab Tiles, tool Select, key S).")
		return
	var taken := v._taken(r)
	if taken.parts.is_empty():
		ed.say("There is nothing in the selected tiles of the layers that are shown.")
		return
	_question("Keep as", "", _keep.bind(taken))


func _keep(n: String, taken: Dictionary) -> void:
	var done := "Kept as %s. " % n if PieceBook.keep(n, taken) else ""
	ed.say(done + (PieceBook.fault if PieceBook.fault != "" else "All layers that are shown are in it. Edit, Pieces... brings it back in any room."))


func _question(what: String, now: String, then: Callable) -> void:
	_then = then
	ask.title = what
	name_field.text = now
	ask.get_ok_button().disabled = now == ""
	ask.popup_centered()
	name_field.grab_focus()
	name_field.select_all()


func _named() -> void:
	var n := name_field.text.strip_edges()
	if n != "":
		_then.call(n)


# ------------------------------------------------------------------ the window
func open() -> void:
	fill()
	if PieceBook.fault != "":
		ed.say(PieceBook.fault)
	elif _shown.is_empty():
		ed.say("There are no pieces. Select tiles, then Edit, Keep these tiles as a piece...")
	if not _shown.is_empty():
		window.popup_centered()
		list.grab_focus()


func fill() -> void:
	var was := _at()
	_shown = PieceBook.all()
	list.clear()
	for e: Dictionary in _shown:
		list.add_item("%s   (%d x %d)" % [e.name, e.w, e.h])
	if not _shown.is_empty():
		list.select(clampi(was, 0, _shown.size() - 1))
		list.ensure_current_is_visible()
	_show()


func _at() -> int:
	return list.get_selected_items()[0] if not list.get_selected_items().is_empty() else -1


## In the colours of the room that is open, in whole steps if it is not too large for that
func _show() -> void:
	for n in _pic.get_children():
		n.free()
	_text.text = ""
	if _at() < 0 or ed.view.map().is_empty():
		return
	var e: Dictionary = _shown[_at()]
	var px := Vector2(e.w, e.h) * RoomView.TILE
	var big := minf(PIC.x / px.x, PIC.y / px.y)
	if big > 1:
		big = minf(floorf(big), RoomView.ZOOMS[-1])
	_pic.scale = Vector2(big, big)
	_pic.position = ((PIC - px * big) / 2).floor()
	var back := ColorRect.new()
	back.color = ed.view.back.color
	back.size = px
	_pic.add_child(back)
	var here := _here(e)                       # what a click puts down, and nothing else
	for l in ed.view.pictures_of({"w": e.w, "h": e.h, "parts": here.parts}):
		_pic.add_child(l)
	var walls := "Without walls. "
	if e.parts.has("SOLIDS"):
		walls = "With walls. " if ed.view.wall_with != RoomView.Wall.NONE else "Its walls are left out: \"Into the walls goes\" says nothing, only the picture. "
	_text.text = walls + here.lacks
	_text.text = _text.text.strip_edges()


## A piece without the tiles whose picture this adventure does not have: a map must not get those. `lacks` = what of it
## cannot be put down in this room, or not as it was, in words
func _here(e: Dictionary) -> Dictionary:
	var parts := {}
	var unknown := {}
	for k: String in e.parts:
		var codes: Array = e.parts[k].duplicate()
		for i in codes.size():
			if not codes[i].is_empty() and not _known(codes[i][0]):
				unknown[codes[i][0]] = true
				codes[i] = []
		if codes.any(func(c: Array) -> bool: return not c.is_empty()):
			parts[k] = codes
	var to := ed.view.targets(parts)
	var lost := to.values().count(-1)
	var lacks: PackedStringArray = []
	if lost > 0:
		lacks.append("This room has no place for %d of its %d layers." % [lost, e.parts.size()])
	if not unknown.is_empty():
		lacks.append("The tiles of %s are left out: this adventure does not have that picture." % ", ".join(unknown.keys()))
	if ed.view.remarks(to) != "":
		lacks.append(ed.view.remarks(to))
	return {"parts": parts, "lacks": " ".join(lacks)}


static func _known(pic: String) -> bool:
	return TileDB.SKIP.has(pic) or TileDB._scene_ids.has(TileDB.ALIASES.get(pic, pic))


func use() -> void:
	if _at() < 0:
		return
	var v := ed.view
	var e: Dictionary = _shown[_at()]
	if v.map().is_empty():
		ed.say("The map of this room cannot be read.")
		return
	var here := _here(e)
	if here.parts.is_empty():
		ed.say("Nothing of %s can be put down. %s" % [e.name, here.lacks])
		return
	ed.show_tab(0)
	v.play_pick = false                        # the next click is for the piece
	v.pick = Callable()
	v._box = Rect2i()
	v.brush = {"w": e.w, "h": e.h, "parts": here.parts}
	v.tool = RoomView.Tool.PAINT
	v.chosen.emit()
	v.over.queue_redraw()
	v.grab_focus()
	ed.say(("A click puts %s down. %s" % [e.name, here.lacks]).strip_edges())


func _action(what: StringName) -> void:
	if _at() < 0:
		return
	var e: Dictionary = _shown[_at()]
	var question: Window = ask if what == &"rename" else ed._ask
	window.hide()
	if what == &"rename":
		_question("New name", e.name, _rename.bind(e))
	else:
		ed.sure("Delete the piece %s? This cannot be undone." % e.name, func() -> void: _do(e, PieceBook.drop))
	# deferred: it is hidden before it says that the answer was yes
	question.visibility_changed.connect(open, CONNECT_ONE_SHOT | CONNECT_DEFERRED)


func _rename(n: String, e: Dictionary) -> void:
	_do(e, PieceBook.rename.bind(n))


## `what`(its number) with a piece of the list. Another editor may have changed the file since: then it has another
## number, or none.
func _do(e: Dictionary, what: Callable) -> void:
	var i := PieceBook.all().find(e)
	if i >= 0:
		what.call(i)
	if PieceBook.fault != "":
		ed.say(PieceBook.fault)
	elif i < 0:
		ed.say("%s is not there any more." % e.name)
