extends RefCounted
## What belongs to the one thing that is selected in the room: a frame round each of them and a line to it. The words
## for it stand in the tab Entities (Partners.of), and below them the button for what is chosen with a click.

const COLOR := Color(0.85, 0.5, 1)             # nothing else in the room is drawn in it
const ENDED := "Nothing was chosen, because something else came in between."

var ed: Editor
var found := {}                                # of the selected thing (Partners.among), {} = nothing is drawn
var _key := []                                 # what it belongs to
var _for := []                                 # [room, place in the list, row] of the thing that the next click is for


func _init(editor: Editor) -> void:
	ed = editor
	ed.view.overlays.append(_draw)
	ed.p.changed.connect(func(_paths: Array) -> void: _key = [])


## What belongs to the selected thing, {} = nothing is selected, or several. Worked out once after each change, for the
## sentence and for the drawing. `by` = how far it is dragged
func belongs(by := Vector2.ZERO) -> Dictionary:
	var view := ed.view
	var rows := RoomBook.rows(view.p, view.room) if view.room != "" else []
	if view.mode != RoomView.Mode.THINGS or view.sel.size() != 1 or view.placing != "" or view.sel[0] >= rows.size():
		found = {}
		_key = []
		return found
	var i := view.sel[0]
	if rows[i].get("obj") == "LoDoA":          # wherever it stands it says the same, and to count the keys takes a while
		by = Vector2.ZERO
	if _key != [view.room, i, by]:
		_key = [view.room, i, by]
		if by != Vector2.ZERO:                 # while it is dragged, as it would be there
			rows = rows.duplicate()
			rows[i] = EntityBook.moved(rows[i], EntityBook.place(rows[i]) + by)
		found = Partners.among(view.p, view.room, rows, i)
	return found


func _draw(view: RoomView) -> void:
	if view.pick == _chosen and not _fits():
		_give_up.call_deferred()               # not in the middle of the drawing
	var by := view._shift if view._drag == "things" else Vector2.ZERO
	if belongs(by).is_empty():
		return
	var rows := RoomBook.rows(view.p, view.room)
	var own := EntityBook.area(EntityBook.moved(rows[view.sel[0]], EntityBook.place(rows[view.sel[0]]) + by))
	for n: int in found.rows:
		_frame(view, own, EntityBook.area(rows[n]).grow(1))
	for a: Rect2 in found.areas:
		_frame(view, own, a)


## A frame round `a`, and a line to it from the thing `own` unless one lies in the other
func _frame(view: RoomView, own: Rect2, a: Rect2) -> void:
	var from := a.get_center().clamp(own.position, own.end)
	var to := from.clamp(a.position, a.end)
	view.over.draw_rect(view._box_of(a), COLOR, false, 2.0)
	if from != to:
		view.over.draw_line(view.pan + from * view.zoom, view.pan + to * view.zoom, COLOR, 2.0)


# ------------------------------------------------------------------ choosing with a click
## The next click says which block is brought back, or where Link sets the smasher off.
func choose() -> void:
	var view := ed.view
	if view.sel.size() != 1:
		return
	_for = [view.room, view.sel[0], RoomBook.rows(view.p, view.room)[view.sel[0]].duplicate(true)]
	ed.close_values()
	view.play_pick = false                     # the next click is for this and starts no game
	_wait()
	view.grab_focus()
	view.over.queue_redraw()
	ed.say("Click the %s that it brings back. Esc stops." % Partners._title(Partners.BLOCK) if _for[2].obj == Partners.REFRESHER else "Click the place where Link sets it off. Esc stops.")


func _wait() -> void:
	ed.view.pick = _chosen
	ed.view.pick_box = _for[2].obj != Partners.REFRESHER      # a block is no place for Link


## Is it still the same thing, and can its button be seen? The click must not go to what the person no longer thinks of.
func _fits() -> bool:
	var view := ed.view
	var rows := RoomBook.rows(view.p, view.room)
	return view.mode == RoomView.Mode.THINGS and view.placing == "" and view.room == _for[0] and view.sel == [_for[1]] and _for[1] < rows.size() and rows[_for[1]] == _for[2]


func _give_up() -> void:
	if ed.view.pick != _chosen or _fits():
		return
	ed.view.pick = Callable()
	ed.view.over.queue_redraw()
	ed.say(ENDED)


func _chosen(cell: Vector2i) -> void:
	var view := ed.view
	if not _fits():
		ed.say(ENDED)
		return
	var rows := RoomBook.rows(view.p, view.room).duplicate()
	var i: int = _for[1]
	if _for[2].obj == Partners.REFRESHER:
		var block := _block_at(rows, view.to_room(view._now))
		if block < 0:
			_again("That is no %s. Click another one, or press Esc." % Partners._title(Partners.BLOCK))
			return
		rows[i] = Partners.with_block(rows[i], block)
		view._put_rows("Choose the block", rows)
	else:
		var c := JumpReach.ground_at(view._walls, view._size, cell)
		if c == JumpReach.OFF:
			_again("There is no ground below this place. Click another one, or press Esc.")
			return
		rows[i] = Partners.with_trigger(rows[i], c)
		view._put_rows("Choose the place", rows)
	ed.say("")


func _again(why: String) -> void:
	_wait()                                    # else the next try would select something
	ed.say(why)


## The block to push under this place, also when something else lies over it; -1 = none
static func _block_at(rows: Array, at: Vector2) -> int:
	for i: int in Partners.all(rows, Partners.BLOCK):
		if EntityBook.area(rows[i]).grow(1).has_point(at):
			return i
	return -1
