class_name EditorChooser
extends ConfirmationDialog
## A window with a list and a search line; one entry is chosen with a double click, Enter or OK.

var _all := []                                 # [what comes back, text]
var _then := Callable()
var _shown := []
var find := LineEdit.new()
var list := ItemList.new()


func _init() -> void:
	min_size = Vector2i(560, 520)
	var box := VBoxContainer.new()
	add_child(box)
	find.placeholder_text = "Search"
	find.clear_button_enabled = true
	find.text_changed.connect(func(_t: String) -> void: _fill())
	find.text_submitted.connect(func(_t: String) -> void: _done())
	box.add_child(find)
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.item_activated.connect(func(_i: int) -> void: _done())
	box.add_child(list)
	confirmed.connect(_done)


## `entries` = [[what comes back, text], ...]; `then` gets the first of the chosen one
func ask(what: String, entries: Array, then: Callable, now = null) -> void:
	title = what
	_all = entries
	_then = then
	find.text = ""
	_fill(now)
	popup_centered()
	find.grab_focus()
	list.ensure_current_is_visible.call_deferred()        # the first time the list has no size before


func _fill(now = null) -> void:
	list.clear()
	_shown.clear()
	var words := find.text.to_lower().split(" ", false)
	for e in _all:
		var t := str(e[1]).to_lower()
		if Array(words).all(func(w: String) -> bool: return w in t):
			_shown.append(e[0])
			list.add_item(e[1])
			if now != null and typeof(now) == typeof(e[0]) and now == e[0]:
				list.select(list.item_count - 1)
	if list.get_selected_items().is_empty() and list.item_count > 0:
		list.select(0)
	list.ensure_current_is_visible()


func _done() -> void:
	var at := list.get_selected_items()
	if not at.is_empty() and _then.is_valid():
		var what = _shown[at[0]]
		var then := _then
		_then = Callable()
		hide()
		then.call(what)
