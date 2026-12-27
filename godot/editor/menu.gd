class_name EditorMenu
extends MenuBar
## The menus at the top. The keys written in them are the ones of Editor._unhandled_key_input and RoomView.key: written
## here, a key does nothing by itself.

var ed: Editor
var menus := {}                                # title -> its PopupMenu
var _do := {}                                  # title -> [what each entry does]
var _state := []                               # [menu, place in it, "on" or "off", what says so]


func _init(editor: Editor) -> void:
	ed = editor
	var view := ed.view
	flat = true
	set_disable_shortcuts(true)                # else every key would count twice
	_menu("File", [
		["Save", ed.save, "Ctrl+S", {"off": func() -> bool: return not ed.p.unsaved()}],
		["Another adventure...", ed.leave],
		[],
		["Open the folder of this adventure", func() -> void: OS.shell_open(ed.p.folder)],
		["Look for new tile pictures", ed.new_pictures],
		["Look for problems", ed.problems]])       # Quit: Editor._build
	var none := {"off": func() -> bool: return ed.view_now() == null}
	_menu("Edit", [
		["Undo", ed.undo, "Ctrl+Z", {"off": func() -> bool: return not ed.p.can_undo()}],
		["Redo", ed.redo, "Ctrl+Y", {"off": func() -> bool: return not ed.p.can_redo()}],
		[],
		["Cut", _key.bind(KEY_X, true), "Ctrl+X", none],
		["Copy", _key.bind(KEY_C, true), "Ctrl+C", none],
		["Paste", _key.bind(KEY_V, true), "Ctrl+V", none],
		["Delete", _key.bind(KEY_DELETE, false), "Del", none],
		["Select everything", _key.bind(KEY_A, true), "Ctrl+A", none]])
	var shown := func(what: String) -> Callable: return func() -> void: ed.show_what(what, not view.get(what))
	var is_on := func(what: String) -> Dictionary: return {"on": func() -> bool: return view.get(what), "off": none.off}
	_menu("View", [
		["Walls", shown.call("show_walls"), "", is_on.call("show_walls")],
		["Grid", shown.call("show_grid"), "", is_on.call("show_grid")],
		["Entities", shown.call("show_things"), "", is_on.call("show_things")],
		["Size of the screen", shown.call("show_view"), "", is_on.call("show_view")],
		[],
		["Larger", func() -> void: ed.view_now().zoom_step(1), "", none],
		["Smaller", func() -> void: ed.view_now().zoom_step(-1), "", none],
		["All of it", func() -> void: ed.view_now().fit(), "", none]])
	_menu("Room", [
		["New room...", ed._ask_room],
		["Copy this room", func() -> void: ed.make_room(RoomBook.area_of(view.room), view.room, true, Vector2i.ZERO)],
		["Search for a room", ed.find_room, "Ctrl+F"],
		["Last room", ed.back, "Alt+Left", {"off": func() -> bool: return ed._past.is_empty()}],
		[],
		["Tiles", ed.show_tab.bind(0)], ["Entities", ed.show_tab.bind(1)], ["Doors", ed.show_tab.bind(2)],
		["Name, size, music, light", ed.show_tab.bind(3)]])
	_menu("Values", [
		["Link: levels, experience, start", ed.open_values.bind(0)],
		["Enemies, traps, shots", ed.open_values.bind(1)],
		["Damage", ed.open_values.bind(2)],
		["Magic", ed.open_values.bind(3)],
		["Items", ed.open_values.bind(4)],
		["Enemy variants", ed.open_values.bind(5)]])
	_menu("Play", [
		["From here", ed.play_here, "F5"],
		["From the start", ed.play, "F6"],
		["With all items", ed.toggle_items, "", {"on": func() -> bool: return ed._top.items.button_pressed}],
		[],
		["Title, author, start of the adventure", ed.show_tab.bind(4)]])
	_menu("Help", [
		["Guide", ed.guide],
		["Keys", ed.show_keys]])


## `list`: [text, what it does, key, {"on" or "off": what says so}], [] = a line
func _menu(title: String, list: Array) -> void:
	var m := PopupMenu.new()
	m.name = title
	_do[title] = []
	m.index_pressed.connect(func(i: int) -> void:
		ed._commit_line()
		_do[title][i].call())
	m.about_to_popup.connect(refresh)
	menus[title] = m
	add_child(m)
	add(title, list)


## More entries at the end of a menu, `list` as for _menu
func add(title: String, list: Array) -> void:
	var m: PopupMenu = menus[title]
	for e: Array in list:
		if e.is_empty():
			m.add_separator()
			_do[title].append(Callable())
			continue
		var i := m.item_count
		if e.size() > 3 and e[3].has("on"):
			m.add_check_item(e[0])
		else:
			m.add_item(e[0])
		if e.size() > 2 and e[2] != "":
			m.set_item_accelerator(i, _accelerator(e[2]))
		if e.size() > 3:
			for k: String in e[3]:
				_state.append([m, i, k, e[3][k]])
		_do[title].append(e[1])


static func _accelerator(key: String) -> Key:
	var out := OS.find_keycode_from_string(key.get_slice("+", key.get_slice_count("+") - 1).replace("Del", "Delete")) as int
	if key.begins_with("Ctrl+"):
		out |= KEY_MASK_META if OS.has_feature("macos") else KEY_MASK_CTRL
	if key.begins_with("Alt+"):
		out |= KEY_MASK_ALT
	return out as Key


func refresh() -> void:
	for s: Array in _state:
		if s[2] == "on":
			s[0].set_item_checked(s[1], s[3].call())
		else:
			s[0].set_item_disabled(s[1], s[3].call())


func _key(k: Key, ctrl: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.ctrl_pressed = ctrl and not OS.has_feature("macos")
	ev.meta_pressed = ctrl and OS.has_feature("macos")
	ev.pressed = true
	ed.view_now().key(ev)
