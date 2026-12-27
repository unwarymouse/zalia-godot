class_name RoomPanel
extends VBoxContainer
## Tab "Room": what belongs to the room as a whole.

const SIZES := [32, 64, 96, 128]
const LIGHT := [[null, "Light"], [0, "Dark"], [1, "Dark, second kind of colours"]]

var ed: Editor
var view: RoomView
var _box := GridContainer.new()
var _note := Label.new()
var _more := HFlowContainer.new()
var _shown := []
var hear := MusicPreview.new()
var _hear_button: Button
var _heard := ""                               # the room whose music was started last


func _init(editor: Editor, room_view: RoomView) -> void:
	ed = editor
	view = room_view
	name = "Room"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_note)
	_box.columns = 2
	add_child(_box)
	add_child(_more)
	add_child(hear)
	hear.finished.connect(_music_state)
	visibility_changed.connect(func() -> void:     # another tab, or a page in the place of the rooms
		if not is_visible_in_tree():
			silence())


func _add(label: String, c: Control) -> void:
	_box.add_child(ed.label(label))
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_child(c)


func refresh() -> void:
	var p := view.p
	var room := view.room
	if room == "":
		return
	if hear.playing:                           # it goes along with what the adventure says now
		if room != _heard:
			silence()
		elif MusicPreview.track(p, _theme()) != hear.file:
			_start_music()
		else:
			hear.set_loudness(p, _theme())
	var tile := RoomBook.tile(p, room)
	var m := view.map()
	var others := RoomBook.users(p, tile).filter(func(r: String) -> bool: return r != room)
	var key := [room, tile, m.get("width"), m.get("height"), others, p.at(RoomBook.MUSIC, ["rooms", room]), p.at(RoomBook.ROOMS, ["rooms", room, "dark"]),
		view.back.color, p.at(RoomBook.NAMES, [RoomBook.name_key(room)]), p.at(ModProject.MOD, ["start"]), RoomBook.view_of(p, room)]
	if key == _shown:
		return
	_shown = key
	for box: Control in [_box, _more]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
	_note.text = "%s, map %s" % [ed.room_title(room), tile]
	if m.is_empty():
		silence()                             # there is no button for it now
		_note.text += "\nThis map is missing or cannot be read. The room can be used again when it is there."
		if RoomBook.is_new(p, room):
			_more.add_child(ed.button("Delete this room", _delete))
		return
	if RoomBook.SPECIAL.has(room):
		_note.text += "\nThis room has a scene of its own in the program: %s. It goes on whatever you change here." % RoomBook.SPECIAL[room]
	if not others.is_empty():
		_note.text += "\nIts tiles are also those of %s: a change shows there as well." % ", ".join(others)
		_more.add_child(ed.button("Give this room its own tiles", func() -> void: RoomBook.own_map(p, room)))
	_add("Name in the pause menu", ed.line(str(p.at(RoomBook.NAMES, [RoomBook.name_key(room)], "")), func(t: String) -> void:
		p.put(RoomBook.NAMES, [RoomBook.name_key(room)], t.to_upper() if t != "" else ModProject.GONE)))
	var sizes := HBoxContainer.new()
	var w: OptionButton = ed.options(_sizes(int(m.width)), int(m.width), func(_v: Variant) -> void: pass)
	var h: OptionButton = ed.options(_sizes(int(m.height)), int(m.height), func(_v: Variant) -> void: pass)
	sizes.add_child(w)
	sizes.add_child(ed.label("x"))
	sizes.add_child(h)
	sizes.add_child(ed.button("Set", func() -> void: _resize(int(w.get_selected_metadata()), int(h.get_selected_metadata()))))
	_add("Size in tiles", sizes)
	if RoomBook.has_upper_page(m):
		var up := CheckBox.new()
		up.button_pressed = RoomBook.view_of(p, room) & 1 == 0
		up.tooltip_text = "Off: it stays at the bottom of the room, and what is further up is never seen."
		up.toggled.connect(func(on: bool) -> void: RoomBook.follow_upwards(p, room, on))
		_add("The picture\nfollows Link upwards", up)      # in one line it would make the tab wider
	var music := [["", "None"]]
	for t in p.at(RoomBook.MUSIC, ["themes"], {}):
		music.append([t, str(t).trim_prefix("_").replace("_", " ")])
	var tune := HBoxContainer.new()
	var which: OptionButton = ed.options(music, _theme(), func(v: Variant) -> void: p.put(RoomBook.MUSIC, ["rooms", room], v))
	which.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tune.add_child(which)
	_hear_button = ed.button("Play", play_music, "Hear it. A second click stops it.")
	tune.add_child(_hear_button)
	_add("Music", tune)
	_music_state()
	var sky := ColorPickerButton.new()
	sky.color = view.back.color
	sky.edit_alpha = false
	sky.custom_minimum_size = Vector2(60, 28)
	sky.popup_closed.connect(func() -> void:
		var c := "#" + sky.color.to_html(false).to_upper()
		if c == "#" + view.back.color.to_html(false).to_upper():
			return                             # only looked at
		p.put(RoomBook.SKY, [room if p.at(RoomBook.SKY, [room]) != null or not others.is_empty() else tile], c))
	_add("Colour behind everything", sky)
	var dark = p.at(RoomBook.ROOMS, ["rooms", room, "dark"])
	_add("Light", ed.options(LIGHT, int(dark) if dark != null else null, func(v: Variant) -> void:
		p.put(RoomBook.ROOMS, ["rooms", room, "dark"], v if v != null else ModProject.GONE)))
	_more.add_child(ed.button("Copy this room", func() -> void: ed.make_room(RoomBook.area_of(room), room, true, Vector2i.ZERO)))
	if RoomBook.is_new(p, room):
		_more.add_child(ed.button("Delete this room", _delete))


## The theme of the room that is open, "" = none
func _theme() -> String:
	return str(view.p.at(RoomBook.MUSIC, ["rooms", view.room], ""))


func play_music() -> void:
	if hear.playing:
		silence()
	else:
		_start_music()


func _start_music() -> void:
	_heard = view.room
	if not hear.hear(view.p, _theme()):
		ed.say("This room has no music." if hear.file == "" else "The track %s is not there, or it is damaged." % hear.file)
	elif hear.damaged:
		ed.say("Your track %s is damaged. The game's own one of that name plays instead." % hear.file)
	elif MusicPreview.volume() == 0:
		ed.say("The music is turned off in the options of the game.")
	_music_state()


func silence() -> void:
	hear.stop()
	_music_state()


func _music_state() -> void:
	if is_instance_valid(_hear_button):
		_hear_button.text = "Stop" if hear.playing else "Play"


## Another window is in front, such as the game that is started from here: it has music of its own.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		silence()


static func _sizes(now: int) -> Array:
	var out := SIZES.duplicate()
	if not out.has(now):
		out.append(now)
	return out.map(func(n: int) -> Array: return [n, str(n)])


func _resize(w: int, h: int) -> void:
	var p := view.p
	var m := view.map()
	var dy := h - int(m.height)
	if w == int(m.width) and dy == 0:
		return
	p.begin("Size")
	var w0 := int(m.width)
	var cut := []
	var gone := []                             # doors that are outside the room now
	var things := 0                            # entities that are
	var new := RoomBook.resized(m, w, h)
	p.put(view.path(), [], new)
	if RoomBook.has_upper_page(new) and not RoomBook.has_upper_page(m):
		RoomBook.follow_upwards(p, view.room, true)
	for room: String in RoomBook.users(p, RoomBook.tile(p, view.room)):
		var list := RoomBook.exits(p, room).duplicate(true)
		for e: Dictionary in list:
			var was_out := RoomBook.exit_beyond(e, m) != ""
			if RoomBook.way(e) == RoomBook.Way.RIGHT:
				e.x = RoomBook.number(e, "x") + w - w0
				e.spawn_x = RoomBook.number(e, "spawn_x") + w - w0
			if RoomBook.raise_exit(e, dy):
				cut.append(str(e.get("name", "")))
			if not was_out and RoomBook.exit_beyond(e, new) != "":
				gone.append(str(e.get("name", "")))
		RoomBook.put_exits(p, room, list)
		if p.at(RoomBook.ROOMS, RoomBook.rows_keys(p, room)) != null:
			var rows := RoomBook.rows(p, room)
			var after := rows.map(EntityBook.raised.bind(dy))
			for i in rows.size():
				if RoomBook.row_beyond(after[i], new) and not RoomBook.row_beyond(rows[i], m):
					things += 1
			RoomBook.put_rows(p, room, after)
	p.commit()
	view.fit()
	var told: PackedStringArray = []
	if not cut.is_empty():
		told.append("The room is too low for %s: only what lies in the room is left of it." % ", ".join(cut))
	if things > 0:
		gone.append("1 entity" if things == 1 else "%d entities" % things)
	if not gone.is_empty():
		told.append("Outside the room now: %s." % ", ".join(gone))
	if not told.is_empty():
		ed.say(" ".join(told))


func _delete() -> void:
	var room := view.room
	ed.sure("Delete the room %s? Undo brings it back." % room, func() -> void:
		ed.open_room(RoomBook.all(view.p)[0])
		RoomBook.delete_room(view.p, room))
