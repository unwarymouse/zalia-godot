class_name Editor
extends Control
## ZALiA.exe --edit NAME: the editor for the adventure in mods/NAME (ModInfo, docs/MODDING.txt).
##
##   ModProject   what the mod says, undo, saving        RoomBook    rooms, maps, doors in the tables
##   RoomView     the picture in the middle              EntityBook  the kinds of entities
##   TilePicker, EntityPanel, DoorPanel, RoomPanel, ModPanel: the tabs at the right
##   EditorMenu   the menus at the top                 ValuesPage  numbers of the game, in place of the room
##   VariantBook  the variants of enemies              VariantsPage  the page for them, one of ValuesPage

const FIRST_ROOM := "_WestA_00"
const MINE := Color(0.55, 1, 0.6)              # what the mod has otherwise than the original
const PLAIN := Color()                         # for a list: the usual colour

var p: ModProject
var view: RoomView
var chooser := EditorChooser.new()
var connecting := ""                           # the door whose other side is looked for
var _tabs := TabContainer.new()
var _panels: Array[Control] = []
var _modes: Array[int] = []
var _find := LineEdit.new()
var _area := OptionButton.new()
var _mine := CheckBox.new()
var _rooms := ItemList.new()
var _room_names: Array = []
var _status := Label.new()
var _where := Label.new()
var _top := {}
var _new := {}
var _past: Array = []                          # rooms that were open before this one
var _ask := ConfirmationDialog.new()
var _then := Callable()
var _titles := {}
var menu: EditorMenu
var values: ValuesPage
var _split := HSplitContainer.new()
var _wait := false                             # what the tab and the values page show is older than the adventure
var _busy := false                             # they are being built
var _enter := false                            # the last thing that was pressed was Enter
var _focused := false                          # the window has the focus again: were files changed meanwhile?


func _ready() -> void:
	var w := get_window()
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	w.min_size = Vector2i(1000, 600)
	if DisplayServer.get_name() != "headless":
		w.content_scale_factor = clampf(snappedf(DisplayServer.screen_get_dpi(w.current_screen) / 96.0, 0.25), 1.0, 2.0)
		w.mode = Window.MODE_MAXIMIZED
	OS.low_processor_usage_mode = true
	get_tree().auto_accept_quit = false
	Engine.max_fps = 60
	set_anchors_preset(PRESET_FULL_RECT)
	theme = _look()
	var back := ColorRect.new()
	back.color = Color(0.17, 0.18, 0.21)
	back.set_anchors_preset(PRESET_FULL_RECT)
	add_child(back)
	add_child(chooser)
	add_child(_ask)
	_ask.confirmed.connect(func() -> void:
		if _then.is_valid():
			_then.call())
	_ask.canceled.connect(func() -> void: _then = Callable())
	if ModInfo.edit_name == "":
		_start_page()
	else:
		open_mod(ModInfo.edit_name)


static func _look() -> Theme:
	var t := Theme.new()
	t.default_font_size = 14
	# an empty check box is nearly the colour of the background otherwise
	var box := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	box.fill(Color(1, 1, 1, 0.55))
	box.fill_rect(Rect2i(1, 1, 14, 14), Color(0.1, 0.1, 0.12))
	t.set_icon("unchecked", "CheckBox", ImageTexture.create_from_image(box))
	return t


# ------------------------------------------------------------------ parts for the panels
func button(text: String, then: Callable, tip := "") -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.focus_mode = FOCUS_NONE
	b.pressed.connect(then)
	return b


func label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	return l


func heading(text: String) -> Label:
	var l := label(text)
	l.add_theme_color_override("font_color", Color(0.65, 0.8, 1))
	return l


func number(least: float, most: float, now: float, then := Callable()) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = least
	s.max_value = most
	s.value = now
	s.select_all_on_focus = true
	if then.is_valid():
		s.value_changed.connect(then)
	return s


## `list` = [[value, text], ...]
func options(list: Array, now: Variant, then: Callable) -> OptionButton:
	var o := OptionButton.new()
	o.fit_to_longest_item = false
	o.focus_mode = FOCUS_NONE
	for e in list:
		o.add_item(e[1])
		o.set_item_metadata(-1, e[0])
		if typeof(e[0]) == typeof(now) and e[0] == now:
			o.select(o.item_count - 1)
	if not list.any(func(e: Array) -> bool: return typeof(e[0]) == typeof(now) and e[0] == now):
		o.select(-1)
	o.item_selected.connect(func(i: int) -> void: then.call(o.get_item_metadata(i)))
	return o


func line(now: String, then: Callable) -> LineEdit:
	var l := LineEdit.new()
	l.text = now
	l.text_submitted.connect(then)
	l.focus_exited.connect(func() -> void:
		if l.text != now and l.is_inside_tree() and not l.is_queued_for_deletion():
			then.call(l.text))
	return l


func say(text: String) -> void:
	_status.text = text


func sure(question: String, then: Callable) -> void:
	_ask.dialog_text = question
	_then = then
	_ask.popup_centered()


# ------------------------------------------------------------------ list of mods
func _start_page() -> void:
	get_window().title = "ZALiA editor"
	var middle := CenterContainer.new()
	middle.name = "Start"
	middle.set_anchors_preset(PRESET_FULL_RECT)
	add_child(middle)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(460, 0)
	middle.add_child(box)
	box.add_child(heading("Your adventures in %s" % ModInfo.home()))
	var list := ItemList.new()
	list.custom_minimum_size.y = 260
	for n in ModInfo.all():
		if ModInfo.good_name(n):                # another one could not be played
			list.add_item(n)
	list.item_activated.connect(func(i: int) -> void: _open_from_start(list.get_item_text(i)))
	box.add_child(list)
	box.add_child(button("Open", func() -> void:
		if not list.get_selected_items().is_empty():
			_open_from_start(list.get_item_text(list.get_selected_items()[0]))))
	box.add_child(heading("New adventure"))
	var row := HBoxContainer.new()
	box.add_child(row)
	var n := LineEdit.new()
	n.placeholder_text = "Name of the folder, for example testmod"
	n.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(n)
	box.add_child(_status)
	var make := func(_t := "") -> void:
		if not ModInfo.good_name(n.text):
			say("This cannot be the name of a folder.")
		else:
			_open_from_start(n.text)
	n.text_submitted.connect(make)
	row.add_child(button("Make", make))


func _open_from_start(n: String) -> void:
	var page := get_node("Start")
	_status.get_parent().remove_child(_status)
	page.queue_free()
	open_mod(ModInfo._as_written(n, ModInfo.all()))


# ------------------------------------------------------------------ the editor itself
func open_mod(n: String) -> void:
	p = ModProject.new()
	var fault := p.open(n)
	EntityBook.load_all()
	ModPanel.forget_tiles()                    # another adventure may have been open
	view = RoomView.new()
	_build()
	p.changed.connect(_changed)
	p.state.connect(refresh_top)
	_fill_rooms()
	var start := str(p.at(ModProject.MOD, ["start"], ""))
	var at := RoomBook.find_exit(p, start) if start != "" else []
	open_room(at[0] if not at.is_empty() else FIRST_ROOM)
	refresh_top()
	var news := p.news()
	say(" ".join([fault, news]).strip_edges() if fault + news != "" else "The wheel zooms, the middle button or Space moves the picture. F5 plays from here.")


func _build() -> void:
	var all := VBoxContainer.new()
	all.set_anchors_preset(PRESET_FULL_RECT)
	all.offset_left = 6
	all.offset_top = 6
	all.offset_right = -6
	all.offset_bottom = -4
	add_child(all)
	menu = EditorMenu.new(self)
	all.add_child(menu)
	var bar := HBoxContainer.new()
	all.add_child(bar)
	_top.save = button("Save", save, "Ctrl+S")
	_top.undo = button("Undo", undo, "Ctrl+Z")
	_top.redo = button("Redo", redo, "Ctrl+Y")
	_top.back = button("Last room", back, "Alt+Left")
	for b in ["save", "undo", "redo", "back"]:
		bar.add_child(_top[b])
	bar.add_child(VSeparator.new())
	for t in [["show_walls", "Walls"], ["show_grid", "Grid"], ["show_things", "Entities"], ["show_view", "Size of the screen"]]:
		var c := CheckBox.new()
		c.text = t[1]
		c.focus_mode = FOCUS_NONE
		c.button_pressed = view.get(t[0])
		c.toggled.connect(func(on: bool) -> void: show_what(t[0], on))
		_top[t[0]] = c
		bar.add_child(c)
	bar.add_child(VSeparator.new())
	_top.items = CheckBox.new()
	_top.items.text = "With all items"
	_top.items.focus_mode = FOCUS_NONE
	_top.play = button("Play from here", play_here, "F5, then click the place in the room")
	_top.start = button("Play from the start", play, "F6")
	for b in ["play", "start", "items"]:
		bar.add_child(_top[b])
	var split := _split
	split.size_flags_vertical = SIZE_EXPAND_FILL
	all.add_child(split)
	values = ValuesPage.new(self)
	values.visible = false
	all.add_child(values)
	split.add_child(_room_list())
	var right := HSplitContainer.new()
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	split.add_child(right)
	view.size_flags_horizontal = SIZE_EXPAND_FILL
	view.custom_minimum_size.x = 300
	right.add_child(view)
	_tabs.custom_minimum_size.x = 356
	_tabs.tab_focus_mode = FOCUS_NONE
	right.add_child(_tabs)
	for t: Array in [[TilePicker.new(self, view), RoomView.Mode.TILES], [EntityPanel.new(self, view), RoomView.Mode.THINGS], [DoorPanel.new(self, view), RoomView.Mode.DOORS],
			[RoomPanel.new(self, view), RoomView.Mode.LOOK], [ModPanel.new(self, view), RoomView.Mode.LOOK]]:
		_panels.append(t[0])
		_modes.append(t[1])
		_tabs.add_child(t[0])
	_tabs.tab_changed.connect(func(_i: int) -> void: _tab())
	var foot := HBoxContainer.new()
	all.add_child(foot)
	_status.size_flags_horizontal = SIZE_EXPAND_FILL
	_status.clip_text = true
	foot.add_child(_status)
	foot.add_child(_where)
	view.said.connect(say)
	view.chosen.connect(_chosen)
	view.follow.connect(follow)
	view.play_at.connect(_play_at)
	view.pointed.connect(func(c: Vector2i) -> void: _where.text = "%s   %d, %d   %d %%" % [view.room, c.x, c.y, int(view.zoom * 100)])


func _room_list() -> Control:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 250
	_find.placeholder_text = "Search for a room"
	_find.clear_button_enabled = true
	_find.text_changed.connect(func(_t: String) -> void: _fill_rooms())
	box.add_child(_find)
	_area.add_item("All areas")
	for a in RoomBook.AREAS:
		_area.add_item(RoomBook.AREAS[a])
		_area.set_item_metadata(-1, a)
	_area.item_selected.connect(func(_i: int) -> void: _fill_rooms())
	box.add_child(_area)
	_mine.text = "Only what I changed"
	_mine.toggled.connect(func(_on: bool) -> void: _fill_rooms())
	box.add_child(_mine)
	_rooms.size_flags_vertical = SIZE_EXPAND_FILL
	_rooms.focus_mode = FOCUS_NONE              # the keys belong to the room
	_rooms.resized.connect(_rooms.ensure_current_is_visible)
	_rooms.item_selected.connect(func(i: int) -> void: open_room(_room_names[i]))
	box.add_child(_rooms)
	box.add_child(button("New room...", _ask_room))
	return box


## "Saria: _TownA_8" or only the name of the room, if the game has none for its place
func room_title(room: String) -> String:
	if _titles.is_empty():
		var names = p.data(RoomBook.NAMES)
		for r in p.data(RoomBook.ROOMS).rooms:
			var n = names.get(RoomBook.name_key(r)) if names is Dictionary else null
			_titles[r] = str(n).strip_edges().capitalize() if n is String and n.strip_edges() != "" else ""
	var t: String = _titles.get(room, "")
	return "%s (%s)" % [room, t] if t != "" else room


func _fill_rooms() -> void:
	_rooms.clear()
	_room_names.clear()
	var words := Array(_find.text.to_lower().split(" ", false))
	var a = _area.get_item_metadata(_area.selected) if _area.selected > 0 else null
	for r: String in RoomBook.all(p):
		if a != null and RoomBook.area_of(r) != a:
			continue
		var t := room_title(r)
		var all: String = "{0} {1} {2}".format([t, RoomBook.tile(p, r), RoomBook.AREAS.get(RoomBook.area_of(r), "")]).to_lower()
		if not words.all(func(w: String) -> bool: return w in all):
			continue
		var mine := RoomBook.is_mine(p, r)
		if _mine.button_pressed and not mine:
			continue
		_room_names.append(r)
		_rooms.add_item(t)
		if mine:
			_rooms.set_item_custom_fg_color(-1, MINE)
		if view != null and r == view.room:
			_rooms.select(_rooms.item_count - 1)
	_rooms.ensure_current_is_visible.call_deferred()


func _mark(i: int) -> void:
	if i >= 0:
		_rooms.set_item_custom_fg_color(i, MINE if RoomBook.is_mine(p, _room_names[i]) else PLAIN)


func open_room(room: String) -> void:
	_commit_line()
	close_values()
	if not RoomBook.exists(p, room):
		say("There is no room %s." % room)
		return
	if view.room != "" and view.room != room:
		_past.append(view.room)
	view.open(p, room)
	var at := _room_names.find(room)
	if at >= 0:
		_rooms.select(at)
		_rooms.ensure_current_is_visible.call_deferred()
	else:
		_rooms.deselect_all()
	if view.map().is_empty():
		say("The map %s of this room cannot be read." % RoomBook.tile(p, room))
	refresh_top()


func back() -> void:
	while not _past.is_empty():
		var r: String = _past.pop_back()
		if RoomBook.exists(p, r):
			open_room(r)
			_past.pop_back()
			break
	refresh_top()


## To the other side of a door
func follow(exit_name: String) -> void:
	var from := RoomBook.find_exit(p, exit_name) if exit_name != "" else []
	var to = from[1].get("goto") if not from.is_empty() else null
	if to == null:                             # the way back is not written down everywhere
		for r in p.data(RoomBook.ROOMS).rooms:
			for e in RoomBook.exits(p, r):
				if e.get("goto") == exit_name and exit_name != "":
					to = e.name
	var at := RoomBook.find_exit(p, str(to)) if to != null else []
	if at.is_empty():
		say("This door leads to the overworld." if to == "OW" else "This door leads nowhere.")
		return
	open_room(at[0])
	view.sel_exit = at[1].name
	view.look_at_px(RoomBook.exit_area(at[1]).get_center().clamp(Vector2.ZERO, Vector2(view._size * 8)))
	_tabs.current_tab = _modes.find(RoomView.Mode.DOORS)
	_chosen()


func _tab() -> void:
	_commit_line()
	view.mode = _modes[_tabs.current_tab] as RoomView.Mode
	view.placing = ""
	view.over.queue_redraw()
	_panels[_tabs.current_tab].refresh()


func _chosen() -> void:
	if connecting != "" and view.mode == RoomView.Mode.DOORS and view.sel_exit != "" and view.sel_exit != connecting and view._drag != "":
		var a := connecting
		connecting = ""
		view._drag = ""
		RoomBook.connect_exits(p, a, view.sel_exit)
		say("%s and %s are connected." % [a, view.sel_exit])
	if not _wait:
		_refresh()


func _changed(paths: Array) -> void:
	if not RoomBook.exists(p, view.room):
		open_room(RoomBook.all(p)[0])
	view.changed_here(paths)
	_titles.clear()
	if RoomBook.ROOMS in paths or _mine.button_pressed:
		_fill_rooms.call_deferred()
	else:
		_mark(_room_names.find(view.room))
	_wait = true
	if not _in_use():
		_refresh()


## A button of the mouse is held, or a list of the tab or of the values page is open: to build them anew now would take
## away what is just being used. _process does it as soon as that is over.
func _in_use() -> bool:
	return Input.get_mouse_button_mask() != 0 or _has_open(_panels[_tabs.current_tab]) or values.visible and _has_open(values)


static func _has_open(c: Node) -> bool:
	for n in c.get_children(true):
		if n is Window and n.visible and n.theme_type_variation != &"TooltipPanel" or not n is Window and _has_open(n):
			return true
	return false


## The tab that is open and the values page as the adventure is now. A field with the focus that is built anew has it
## again afterwards.
func _refresh() -> void:
	if _busy:                                  # a text that counts because its field is taken away
		return
	_busy = true
	_wait = false
	var f := get_viewport().gui_get_focus_owner()
	var part: Control = null
	var at := -1
	for c: Control in [_panels[_tabs.current_tab], values]:
		if f is LineEdit and c.is_ancestor_of(f):
			part = c
			at = _fields(c).find(f)
	if values.visible:
		values.refresh()
	# The tab before as well: the number that was typed there last may count only now, and a tab that does not know of
	# it goes on showing it after it was taken back.
	if _tabs.get_previous_tab() >= 0:
		_panels[_tabs.get_previous_tab()].refresh()
	_panels[_tabs.current_tab].refresh()
	if at >= 0 and not f.is_inside_tree():
		var now := _fields(part)
		if at < now.size():
			now[at].grab_focus()
			if _enter:                         # done with typing: Ctrl+Z is for the adventure, not for this text
				now[at].unedit()
	_busy = false


## The fields for text and numbers in `c`, in order
static func _fields(c: Node) -> Array:
	var out := []
	for n in c.get_children(true):
		if n is LineEdit:
			out.append(n)
		elif not n is Window:
			out.append_array(_fields(n))
	return out


func _process(_delta: float) -> void:
	if p == null:
		return
	if _wait and not _in_use():
		_refresh()
	if _focused and p._depth == 0 and Input.get_mouse_button_mask() == 0:
		_focused = false
		if not p.changed_outside().is_empty():
			_commit_line()
			p.take_over()
			var news := p.news()
			if news != "":
				say(news)


func refresh_top() -> void:
	if p == null or _top.is_empty():
		return
	_top.undo.disabled = not p.can_undo()
	_top.redo.disabled = not p.can_redo()
	_top.save.disabled = not p.unsaved()
	_top.back.disabled = _past.is_empty()
	for t in ["show_walls", "show_grid", "show_things", "show_view"]:
		_top[t].set_pressed_no_signal(view.get(t))
	get_window().title = "%s%s - ZALiA editor" % ["* " if p.unsaved() else "", p.name]


## One of the check marks at the top
func show_what(what: String, on: bool) -> void:
	view.set(what, on)
	view.over.queue_redraw()
	_panels[_tabs.current_tab].refresh()
	refresh_top()


func show_tab(i: int) -> void:
	close_values()
	_tabs.current_tab = i


func find_room() -> void:
	close_values()
	_find.grab_focus()


func toggle_items() -> void:
	_top.items.button_pressed = not _top.items.button_pressed


func problems() -> void:
	show_tab(4)
	_panels[4].problems()


func new_pictures() -> void:
	show_tab(4)
	_panels[4]._pictures()


func guide() -> void:
	var file := OS.get_executable_path().get_base_dir().path_join("MODDING.txt")
	if OS.has_feature("editor"):
		file = ProjectSettings.globalize_path("res://").path_join("../docs/MODDING.txt").simplify_path()
	if OS.has_feature("macos") and not FileAccess.file_exists(file):      # the app holds no files of that kind
		file = "https://github.com/unwarymouse/zalia-godot/blob/main/docs/MODDING.txt"
	if FileAccess.file_exists(file) or file.begins_with("https:"):
		OS.shell_open(file)
	else:
		say("%s is not there." % file)


const KEYS := """The wheel zooms. The middle button, or Space with the left one, moves the picture.

Ctrl+Z, Ctrl+Y   undo, redo                Ctrl+S   save
F5   play from a place that you click      F6   play from the start
Ctrl+F   search for a room                 Alt+Left   the room before, if no entity is selected

Tiles:   B draw, E erase, G fill, R box, I pick, S select, X and Y flip
Copy tiles:   S, then Ctrl+C: the next click puts the copy down, also in another room
Entities:   arrows move by a tile, with Alt by a pixel; Ctrl+C, Ctrl+V, Del"""


func show_keys() -> void:
	var d := AcceptDialog.new()
	d.title = "Keys"
	d.dialog_text = KEYS
	add_child(d)
	d.visibility_changed.connect(func() -> void:
		if not d.visible:
			d.queue_free())
	d.popup_centered()


# ------------------------------------------------------------------ numbers of the game
func values_open() -> bool:
	return values != null and values.visible


## `page`: 0 Link, 1 enemies, 2 damage, 3 magic, 4 items, 5 variants; `obj`: the kind of enemy, or the variant, to show
func open_values(page: int, obj := "") -> void:
	_commit_line()
	view.play_pick = false
	_split.visible = false
	values.visible = true
	values.tabs.current_tab = page
	if page == 5 and obj != "":
		values.variants.show_id(obj)
	elif obj != "":
		values._find.text = ""
		values._fill()
		values.show_obj(obj)
	values.refresh()


func close_values() -> void:
	if values_open():
		_commit_line()
		values.visible = false
		_split.visible = true


# ------------------------------------------------------------------ leaving
func leave() -> void:
	_commit_line()
	var go := func() -> void:
		ModInfo.edit_name = ""
		ModFiles.set_roots([])
		var tree := get_tree()
		var e: Node = load("res://editor/editor.tscn").instantiate()
		get_parent().add_child(e)
		if tree.current_scene == self:
			tree.current_scene = e
		queue_free()
	if p.unsaved():
		sure("There are changes that are not saved. Leave them?", go)
	else:
		go.call()


func quit() -> void:
	_notification(NOTIFICATION_WM_CLOSE_REQUEST)


func undo() -> void:
	_commit_line()
	if view._drag == "":
		p.undo()


func redo() -> void:
	_commit_line()
	if view._drag == "":
		p.redo()


func save() -> bool:
	_commit_line()
	var fault := p.save()
	var news := p.news()
	if fault != "":
		say(" ".join([fault, news]).strip_edges())
	else:
		say("Saved in %s" % p.folder if news == "" else "Saved. " + news)
	return fault == ""


## What is still being typed counts.
func _commit_line() -> void:
	var f := get_viewport().gui_get_focus_owner()
	if f is LineEdit and f.get_parent() is SpinBox:
		f.get_parent().apply()                 # by itself it takes its text over only in the next frame
		f = get_viewport().gui_get_focus_owner()    # the field may have been built anew
	if f is LineEdit:
		f.release_focus()


## A click beside the field that is being typed in: the number counts before anything else happens, so that it goes to
## the entity, door or enemy that was selected when it was typed.
func _input(ev: InputEvent) -> void:
	if ev.is_pressed():
		_enter = ev is InputEventKey and ev.keycode in [KEY_ENTER, KEY_KP_ENTER]
	if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		var f := get_viewport().gui_get_focus_owner()
		if f is LineEdit and not f.get_global_rect().has_point(ev.position):
			_commit_line()
	elif ev is InputEventKey and ev.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN] and get_viewport().gui_get_focus_owner() in [null, view]:
		_unhandled_key_input(ev)               # else the engine takes an arrow to go from the room to the next field


# ------------------------------------------------------------------ new rooms
func _ask_room() -> void:
	if _new.is_empty():
		var d := ConfirmationDialog.new()
		d.title = "New room"
		add_child(d)
		var g := GridContainer.new()
		g.columns = 2
		d.add_child(g)
		_new.dialog = d
		_new.area = OptionButton.new()
		for a in RoomBook.AREAS:
			_new.area.add_item(RoomBook.AREAS[a])
			_new.area.set_item_metadata(-1, a)
		_new.how = OptionButton.new()
		_new.how.add_item("Empty, with the tiles of the room that is open")
		_new.how.add_item("Copy of the room that is open")
		_new.w = options([[32, "32"], [64, "64"], [96, "96"], [128, "128"]], 64, func(_v: Variant) -> void: pass)
		_new.h = options([[32, "32"], [64, "64"], [96, "96"], [128, "128"]], 32, func(_v: Variant) -> void: pass)
		for r in [["Belongs to", _new.area], ["Begin with", _new.how], ["Width in tiles (60 fit on the screen)", _new.w], ["Height in tiles (34 fit on the screen)", _new.h]]:
			g.add_child(label(r[0]))
			g.add_child(r[1])
		d.confirmed.connect(func() -> void:
			make_room(_new.area.get_selected_metadata(), view.room, _new.how.selected == 1, Vector2i(_new.w.get_selected_metadata(), _new.h.get_selected_metadata())))
	_new.area.select(maxi(0, RoomBook.AREAS.keys().find(RoomBook.area_of(view.room))))
	_new.dialog.popup_centered()


func make_room(area: String, like: String, whole: bool, size_in_tiles: Vector2i) -> void:
	var r := RoomBook.new_room(p, area, like, whole, size_in_tiles)
	if r == "":
		say("No room is made: the map %s of %s is missing or cannot be read." % [RoomBook.tile(p, like), like])
		return
	open_room(r)
	say("%s is made. Connect one of its doors (tab Doors), so that Link can get there." % r)


# ------------------------------------------------------------------ playing
func play_here() -> void:
	close_values()
	view.play_pick = true
	view.grab_focus()
	view.over.queue_redraw()
	say("Click the place where Link should stand.")


func _play_at(c: Vector2i) -> void:
	play(["--room=" + view.room, "--play", "--spawncell=%d,%d" % [c.x, c.y]])


## Saves, then starts the game once more with this mod. Its saves are apart from those of a player.
func play(more: Array = []) -> void:
	if not save():
		return
	var args := trial(more)
	if OS.create_process(OS.get_executable_path(), args) < 0:
		say("The game could not be started.")


func trial(more: Array) -> PackedStringArray:
	var args: PackedStringArray = []
	if OS.has_feature("editor"):
		args.append_array(["--path", ProjectSettings.globalize_path("res://")])
	args.append_array(["--mod", p.name, "--trial", "--", "--home=" + ModInfo.home().get_base_dir()])
	args.append_array(more)
	if not more.is_empty() and _top.items.button_pressed:
		args.append("--items=65535")
	return args


# ------------------------------------------------------------------ keys, end
func _unhandled_key_input(ev: InputEvent) -> void:
	if p == null or not ev.pressed:
		return
	# held down, a key goes on only where each time is one more step
	if ev.echo and not (ev.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN] or ev.is_command_or_control_pressed() and ev.keycode in [KEY_Z, KEY_Y]):
		return
	var used := true
	var moves := not values_open() and view.mode == RoomView.Mode.THINGS and not view.sel.is_empty()
	if ev.is_command_or_control_pressed() and ev.keycode == KEY_S:
		save()
	elif ev.is_command_or_control_pressed() and (ev.keycode == KEY_Y or ev.keycode == KEY_Z and ev.shift_pressed):
		redo()
	elif ev.is_command_or_control_pressed() and ev.keycode == KEY_Z:
		undo()
	elif ev.is_command_or_control_pressed() and ev.keycode == KEY_F:
		find_room()
	elif ev.alt_pressed and ev.keycode == KEY_LEFT and not moves:
		if not ev.echo:
			back()
	elif ev.keycode == KEY_F5:
		play_here()
	elif ev.keycode == KEY_F6:
		play()
	elif values_open():
		used = ev.keycode == KEY_ESCAPE
		if used:
			close_values()
	elif ev.keycode in [KEY_DELETE, KEY_BACKSPACE] and get_viewport().gui_get_focus_owner() is LineEdit:
		used = false                           # meant for the text, although it is not being typed any more
	else:
		if ev.keycode == KEY_ESCAPE:
			connecting = ""
		used = view.key(ev)
	if used:
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		_focused = true
	if what != NOTIFICATION_WM_CLOSE_REQUEST:
		return
	_commit_line()
	if p != null and p.unsaved():
		sure("There are changes that are not saved. Leave without saving?", func() -> void: get_tree().quit())
	else:
		get_tree().quit()
