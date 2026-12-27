extends "res://tests/sweep/pass2/editor_values.gd"
## Nothing that a person does in the editor, or beside it, is lost: numbers that are still being typed, clicks that
## follow them, files with a mistake in them, files that another program changed while the editor was open.
## The mouse goes through Input here, as a real one does, so that the editor knows which buttons are held.

const SP := "res://data/spawns.json"


## Every error of the engine and of a script
class Errors extends Logger:
	var all: Array = []
	func _log_error(function: String, file: String, at: int, code: String, why: String, _n: bool, _type: int, _bt: Array) -> void:
		all.append("%s:%d %s %s %s" % [file.get_file(), at, function, code, why])


## The editor, but F5 and F6 only save and count
class Quiet extends Editor:
	var starts := 0
	func play(_more: Array = []) -> void:
		save()
		starts += 1


var errors := Errors.new()


func run() -> void:
	OS.add_logger(errors)
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	steps()
	read_only()
	for_tiled()
	half_saved()
	await open_quiet("testmod")
	var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	await typed_and_saved()
	await typed_and_clicked()
	await clicked_after_typing()
	await number_keys()
	await repeated_keys()
	await frames(3)
	eq("V05", "no error of the engine, and nothing left behind by the panels", [errors.all, int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) - orphans], [[], 0])
	await changed_outside()
	await let_go()
	await damaged()
	await pictures()
	await colours()
	eq("V02", "no error of the engine in the rest", errors.all, [])
	await leaving()
	put_away(place)
	ModFiles.set_roots([])


# ------------------------------------------------------------------ parts
func open_quiet(n: String) -> void:
	if is_instance_valid(ed):
		ed.queue_free()
		await frames(2)
	mod_dir = place + "/mods/" + n
	ModInfo.edit = true
	ModInfo.edit_name = n
	get_root().size = Vector2i(1440, 810)
	ed = Quiet.new()
	get_root().add_child(ed)
	ed.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)      # as in editor.tscn
	await frames(4)
	get_root().size = Vector2i(1440, 810)
	await frames(4)
	page = ed.values


func real(e: InputEvent) -> void:
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func button(at: Vector2, down: bool, which := MOUSE_BUTTON_LEFT, twice := false, shift := false) -> void:
	var e := InputEventMouseButton.new()
	e.position = at
	e.global_position = at
	e.button_index = which
	e.pressed = down
	e.double_click = twice
	e.shift_pressed = shift
	real(e)


func move(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	e.button_mask = Input.get_mouse_button_mask()
	real(e)


## A click as slow as a person's
func slow_click(at: Vector2) -> void:
	move(at)
	button(at, true)
	await frames(5)
	button(at, false)
	await frames(3)


func keys(k: Key, n: int, ctrl := false, alt := false) -> void:
	for i in n:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.ctrl_pressed = ctrl
		e.alt_pressed = alt
		e.pressed = true
		e.echo = i > 0
		get_root().push_input(e)
	await frames()


## Text typed into a field, without Enter
func typing(c: Control, t: String) -> void:
	var l: LineEdit = c.get_line_edit() if c is SpinBox else c
	await at_mid(l)                            # a page that was just opened moves once more
	await click(await at_mid(l))
	l.select_all()
	for ch in t:
		var e := InputEventKey.new()
		e.unicode = ch.unicode_at(0)
		e.keycode = ch.to_upper().unicode_at(0) as Key
		e.pressed = true
		get_root().push_input(e)
	await frames(1)


## What stands behind this word in a panel
func field(panel: int, word: String) -> Control:
	var c: Array = ed._panels[panel]._box.get_children()
	for i in c.size():
		if c[i] is Label and c[i].text == word:
			return c[i + 1].get_child(0) if c[i + 1] is HBoxContainer else c[i + 1]    # the list, with a button beside it
	return null


func focus() -> Control:
	return get_root().gui_get_focus_owner()


func undo_all() -> void:
	while ed.p.can_undo():
		ed.p.undo()
	await frames()


func put_file(rel: String, t: String, dir := mod_dir) -> void:
	DirAccess.make_dir_recursive_absolute(dir.path_join(rel).get_base_dir())
	var f := FileAccess.open(dir.path_join(rel), FileAccess.WRITE)
	f.store_string(t)
	f.close()


func disk(rel: String) -> String:
	return ModFiles.read(mod_dir.path_join(rel))


## A value in a file of the mod, null = not there
func on_disk(rel: String, at: Array) -> Variant:
	var v = ModProject._parse(disk(rel))
	for k in at:
		v = v.get(k) if v is Dictionary else (v[k] if v is Array and k < v.size() else null)
	return v


# ------------------------------------------------------------------ without the window
func steps() -> void:
	var p := ModProject.new()
	p.open("steps")
	for i in ModProject.STEPS + 5:
		p.put(ModProject.MOD, ["title"], "t%d" % i)
	while p.can_undo():
		p.undo()
	eq("V24", "more steps than are kept, all of them taken back: what is left is not saved", [p.at(ModProject.MOD, ["title"]), p.unsaved()], ["t4", true])
	p.save()
	eq("V24", "... until it is", p.unsaved(), false)


func read_only() -> void:
	mod_dir = place + "/mods/steps"
	var p := ModProject.new()
	p.open("steps")
	p.put(SP, ["rooms", "_WestA_6", "dark"], 1)
	p.save()
	FileAccess.set_read_only_attribute(mod_dir + "/data/spawns.json", true)
	var said := []
	for i in 3:
		p.put(SP, ["rooms", "_WestA_6", "dark"], i % 2)
		said.append(p.save())
	eq("V26", "a file that is read-only can be saved more than once", [said, on_disk("data/spawns.json", ["rooms", "_WestA_6", "dark"])], [["", "", ""], 0.0])
	for f in ["spawns.json", "spawns.json.bak"]:
		FileAccess.set_read_only_attribute(mod_dir + "/data/" + f, false)


## Where Tiled looks for the tiles of a map: the folder tiled/ of the program, which mods/ stands beside
func for_tiled() -> void:
	mod_dir = place + "/mods/maps"
	var p := ModProject.new()
	p.open("maps")
	var room := RoomBook.map_path("WestA_004")
	var ow := "res://data/ow_tile_data/OvrwA_00.json"
	RoomBook.raw(p, room, ["ts_DungeonA01", 3, 0])
	p.put(ow, ["layers", 0, "opacity"], 0.5)
	p.save()
	for e in [["rm_tile_data/WestA/WestA_004.json", room], ["ow_tile_data/OvrwA_00.json", ow]]:
		var m = saved(e[0])
		var names: Array = p.data(e[1]).tilesets.map(func(s: Dictionary) -> String: return s.source.get_file())
		eq("V22", "%s: every picture is looked for in the folder tiled of the program" % e[0],
			m.tilesets.map(func(s: Dictionary) -> String: return mod_dir.path_join(e[0]).get_base_dir().path_join(s.source).simplify_path()),
			names.map(func(n: String) -> String: return place + "/tiled/" + n))
	eq("V22", "... as it stands in the guide of the program", [saved("rm_tile_data/WestA/WestA_004.json").tilesets[-1].source, saved("ow_tile_data/OvrwA_00.json").tilesets[0].source.get_base_dir()],
		["../../../../tiled/ts_DungeonA01.tsx", "../../../tiled"])
	var other := RoomBook.map_path("WestA_005")
	p.put(other, ["tilesets"], p.data(other).tilesets.map(func(s: Dictionary) -> Dictionary: return s.merged({"source": "x/" + s.source.get_file()}, true)))
	eq("V22", "a map with other folders of its pictures and nothing else is not a changed one", [p.text_of(other), p.is_mine(other)], ["", false])


## One file of two cannot be written: what is on the disk then is known.
func half_saved() -> void:
	mod_dir = place + "/mods/half"
	var p := ModProject.new()
	p.open("half")
	var music := RoomBook.MUSIC
	p.put(SP, ["rooms", "_WestA_6", "dark"], 1)
	p.put(music, ["rooms", "_WestA_6"], "_Rauru")
	p.save()
	p.put(SP, ["rooms", "_WestA_6", "dark"], 0)
	p.put(music, ["rooms", "_WestA_6"], "")
	var h := FileAccess.open(mod_dir + "/data/music.json", FileAccess.READ)      # another program has it
	var fault := p.save()
	eq("V03", "a file held by another program: said, the other one is written", [fault.contains("music.json"), p.unsaved(), on_disk("data/spawns.json", ["rooms", "_WestA_6", "dark"])], [true, true, 0.0])
	p.undo()
	p.undo()
	eq("V03", "... both taken back: it is known that the first one is on the disk", p.unsaved(), true)
	h.close()
	eq("V03", "... the next save writes it", [p.save(), p.unsaved(), on_disk("data/spawns.json", ["rooms", "_WestA_6", "dark"]), on_disk("data/music.json", ["rooms", "_WestA_6"])], ["", false, 1.0, "_Rauru"])
	p.put(SP, ["rooms", "_WestA_6", "dark"], 0)
	p.put(music, ["rooms", "_WestA_6"], "_Mido")
	h = FileAccess.open(mod_dir + "/data/spawns.json", FileAccess.READ)          # the first one of the two
	fault = p.save()
	eq("V03", "the first file is held: the others are written all the same", [fault.contains("spawns.json"), fault.contains("music.json"), p.unsaved(), on_disk("data/music.json", ["rooms", "_WestA_6"])], [true, false, true, "_Mido"])
	h.close()
	eq("V03", "... and that one with the next save", [p.save(), p.unsaved(), on_disk("data/spawns.json", ["rooms", "_WestA_6", "dark"])], ["", false, 0.0])
	DirAccess.make_dir_absolute(mod_dir + "/data/folder.json")
	eq("V03", "a folder has the file's name: refused, nothing is left behind", [ModProject.write(mod_dir + "/data/folder.json", "{}"), FileAccess.file_exists(mod_dir + "/data/folder.json.tmp")], [false, false])
	DirAccess.remove_absolute(mod_dir + "/data/folder.json")


# ------------------------------------------------------------------ numbers that are still being typed
func typed_and_saved() -> void:
	var p := ed.p
	ed.open_values(0)
	await frames(3)
	await typing(cell(B, ["start", "lives"]), "42")
	await press(KEY_S, true)
	eq("V04", "42 lives typed, Ctrl+S without Enter: in the file", [on_disk("data/balance.json", ["start", "lives"]), p.unsaved()], [42.0, false])
	await typing(cell(B, ["start", "lives"]), "43")
	await press(KEY_F6)
	eq("V04", "43 typed, F6: in the file before the game starts", [on_disk("data/balance.json", ["start", "lives"]), (ed as Quiet).starts], [43.0, 1])
	await typing(cell(B, ["start", "lives"]), "44")
	ed.undo()
	ed.redo()
	await typing(cell(B, ["start", "xp"]), "5")
	ed.redo()
	eq("V04", "a number is typed and Redo chosen: it counts", [p.at(B, ["start", "lives"]), p.at(B, ["start", "xp"])], [44.0, 5.0])
	await undo_all()
	ed.close_values()


func typed_and_clicked() -> void:
	var p := ed.p
	var rows := func(i: int) -> Array: return [RoomBook.rows(p, "_WestA_3")[i].x, RoomBook.rows(p, "_WestA_3")[i].y]
	ed.open_room("_WestA_3")
	await tab(1)
	var was: Array = RoomBook.rows(p, "_WestA_3").duplicate(true)
	for how in ["an empty place", "another entity", "a kind", "another room"]:
		ed.open_room("_WestA_3")
		ed.view.sel.assign([0])
		ed.view.chosen.emit()
		await frames(3)
		await typing(field(1, "Left edge"), "64")
		var at := px(Vector2(300, 60))
		if how == "another entity":
			at = px(EntityBook.area(was[1]).get_center())
		elif how == "a kind":
			var list: ItemList = ed._panels[1]._list
			at = list.global_position + list.get_item_rect(2).get_center()
		elif how == "another room":
			var i: int = range(ed._rooms.item_count).filter(func(n: int) -> bool: return ed._rooms.get_item_rect(n).position.y > ed._rooms.get_v_scroll_bar().value + 20 and ed._room_names[n] != "_WestA_3")[0]
			at = ed._rooms.global_position + ed._rooms.get_item_rect(i).get_center() - Vector2(0, ed._rooms.get_v_scroll_bar().value)
		await click(at)
		eq("V05", "64 typed as left edge, then %s clicked: it counts, and for this entity only" % how, [rows.call(0), rows.call(1)], [[64.0, was[0].y], [was[1].x, was[1].y]])
		var now := {"an empty place": ed.view.sel.is_empty(), "another entity": ed.view.sel == ([1] as Array[int]) and (field(1, "Left edge") as SpinBox).value == was[1].x,
			"a kind": ed.view.placing == ed._panels[1]._objs[2], "another room": ed.view.room != "_WestA_3"}
		eq("V05", "... and so does the click (%s)" % how, now[how], true)
		await press(KEY_ESCAPE)
		await undo_all()
	# what was typed last is taken back in another tab, or behind the values page
	ed.open_room("_WestA_3")
	ed.view.sel.assign([0])
	ed.view.chosen.emit()
	await frames(3)
	await typing(field(1, "Left edge"), "64")
	await tab(2)
	var got := [RoomBook.rows(p, "_WestA_3")[0].x]
	await undo_all()
	await tab(1)
	got.append((field(1, "Left edge") as SpinBox).value)
	await typing(field(1, "Left edge"), "64")
	await tab(2)
	eq("V05", "64 typed, another tab, undone there, back: the field shows what is, and 64 counts again", got + [RoomBook.rows(p, "_WestA_3")[0].x], [64.0, was[0].x, 64.0])
	await undo_all()
	ed.open_values(1, "IrKnA")
	await frames(3)
	var hp: float = page._table.find_child("hp_2", true, false).value
	await typing(page._table.find_child("hp_2", true, false), "90")
	ed.close_values()
	await frames(3)
	got = [p.at(B, ["enemies", "IrKnA", "2", "hp"])]
	await undo_all()
	ed.open_values(1, "IrKnA")
	await frames(3)
	eq("V05", "the same with health and Back to the room", got + [page._table.find_child("hp_2", true, false).value], [90.0, hp])
	ed.close_values()
	ed.open_room("_WestA_3")
	await tab(2)
	var doors: ItemList = ed._panels[2]._list
	await click(doors.global_position + doors.get_item_rect(0).get_center())
	var second: Dictionary = RoomBook.exits(p, "_WestA_3")[1].duplicate(true)
	await typing(field(2, "Left edge"), "7")
	await click(doors.global_position + doors.get_item_rect(1).get_center())
	eq("V05", "7 typed as left edge of a door, then another door clicked: both count", [RoomBook.exits(p, "_WestA_3")[0].x, RoomBook.exits(p, "_WestA_3")[1] == second, ed.view.sel_exit], [7.0, true, second.name])
	await undo_all()
	ed.open_values(1, "IrKnA")
	await frames(3)
	await typing(page._table.find_child("hp_1", true, false), "77")
	for i in page._list.item_count:
		var r := page._list.get_item_rect(i)
		r.position.y -= page._list.get_v_scroll_bar().value
		if r.position.y > 5 and r.end.y < page._list.size.y - 5 and page.objs[i] != "IrKnA":
			await click(page._list.global_position + r.get_center())
			break
	eq("V05", "77 typed as health, then another enemy clicked: both count", [p.at(B, ["enemies"]), page.obj != "IrKnA"], [{"IrKnA": {"1": {"hp": 77.0}}}, true])
	ed.close_values()
	await undo_all()


## The control that is clicked is not taken away under the mouse because the number before it was taken over.
func clicked_after_typing() -> void:
	var p := ed.p
	ed.open_room("_WestA_3")
	await tab(2)
	var doors: ItemList = ed._panels[2]._list
	await click(doors.global_position + doors.get_item_rect(0).get_center())
	await typing(field(2, "Width"), "7")
	await slow_click(await at_mid(field(2, "Open")))
	eq("V05", "width typed, then the box Open clicked: both count", [RoomBook.exits(p, "_WestA_3")[0].w, RoomBook.exits(p, "_WestA_3")[0].open], [7.0, 0.0])
	eq("V05", "... and are shown", [(field(2, "Width") as SpinBox).value, (field(2, "Open") as CheckBox).button_pressed], [7.0, false])
	await undo_all()
	# the arrows of a number
	var x: float = RoomBook.exits(p, "_WestA_3")[0].x
	var r := (field(2, "Left edge") as SpinBox).get_global_rect()
	await slow_click(Vector2(r.end.x - 5, r.position.y + 6))
	eq("V05", "the arrow of a number: one more", RoomBook.exits(p, "_WestA_3")[0].x, x + 1)
	move(Vector2(r.end.x - 5, r.position.y + 6))
	button(Vector2(r.end.x - 5, r.position.y + 6), true)
	await frames(90)
	button(Vector2(r.end.x - 5, r.position.y + 6), false)
	await frames(3)
	eq("V05", "... held down it goes on", [RoomBook.exits(p, "_WestA_3")[0].x > x + 5, (field(2, "Left edge") as SpinBox).value == RoomBook.exits(p, "_WestA_3")[0].x], [true, true])
	await undo_all()
	# a list, and the next number
	ed.open_values(1, "IrKnA")
	await frames(3)
	await typing(page._table.find_child("hp_2", true, false), "90")
	var o: OptionButton = page._table.find_child("drop_2", true, false)
	await slow_click(await at_mid(o))
	eq("V05", "health typed, then a list opened: it stays open", is_instance_valid(o) and o.is_inside_tree() and o.get_popup().visible, true)
	if is_instance_valid(o) and o.get_popup().visible:
		var list := o.get_popup()
		await slow_click(Vector2(list.position) + Vector2(20, list.size.y * 2.5 / list.item_count))
	eq("V05", "... and both count", p.at(B, ["enemies"]), {"IrKnA": {"2": {"hp": 90.0, "drop": 1.0}}})
	await typing(page._table.find_child("hp_2", true, false), "91")
	await slow_click(await at_mid((page._table.find_child("xp_2", true, false) as SpinBox).get_line_edit()))
	eq("V05", "health typed, then the number below clicked: that one has the keys", focus() != null and focus().get_parent() == page._table.find_child("xp_2", true, false), true)
	for ch in "55":
		var e := InputEventKey.new()
		e.unicode = ch.unicode_at(0)
		e.keycode = ch.unicode_at(0) as Key
		e.pressed = true
		get_root().push_input(e)
	await press(KEY_ENTER)
	eq("V05", "... and both count", [p.at(B, ["enemies", "IrKnA", "2", "hp"]), p.at(B, ["enemies", "IrKnA", "2", "xp"])], [91.0, 55.0])
	ed.close_values()
	await undo_all()
	# texts, and what is chosen without the mouse
	await tab(3)
	await typing(field(3, "Name in the pause menu"), "xyz")
	var music: OptionButton = field(3, "Music")
	music.select(2)
	music.item_selected.emit(2)
	await frames(3)
	eq("V05", "a name typed, then music chosen: both count", [p.at(RoomBook.NAMES, [RoomBook.name_key("_WestA_3")]), p.at(RoomBook.MUSIC, ["rooms", "_WestA_3"])], ["XYZ", field(3, "Music").get_item_metadata(2)])
	await undo_all()
	await tab(4)
	await typing(field(4, "Title"), "Mine")
	ed._panels[4]._choose_start()
	await frames(2)
	ed.chooser.list.select(ed.chooser._shown.find("_WestA_320"))
	ed.chooser._done()
	await frames(3)
	eq("V05", "a title typed, then the start chosen: both count", p.data(ModProject.MOD), {"title": "Mine", "start": "_WestA_320"})
	await undo_all()


func number_keys() -> void:
	var p := ed.p
	ed.open_room("_WestA_3")
	await tab(1)
	var n := RoomBook.rows(p, "_WestA_3").size()
	ed.view.sel.assign([0])
	ed.view.chosen.emit()
	await frames(3)
	await typing(field(1, "Left edge"), "12")
	await press(KEY_ENTER)
	await frames(3)
	eq("V05", "Enter in a number: the keys stay in the same number", [RoomBook.rows(p, "_WestA_3")[0].x, focus() != null and focus().get_parent() == field(1, "Left edge")], [12.0, true])
	await press(KEY_BACKSPACE)
	await press(KEY_DELETE)
	eq("V21", "Enter, then Backspace and Del: the entity is still there", RoomBook.rows(p, "_WestA_3").size(), n)
	for k in [KEY_BACKSPACE, KEY_DELETE]:
		ed.view.sel.assign([0])
		ed.view.chosen.emit()
		await frames(3)
		await typing(field(1, "Left edge"), "13")
		await press(KEY_ESCAPE)
		await press(k)
		eq("V21", "Esc, then %s: the entity is still there" % OS.get_keycode_string(k), RoomBook.rows(p, "_WestA_3").size(), n)
		await undo_all()
	await click(px(EntityBook.area(RoomBook.rows(p, "_WestA_3")[0]).get_center()))
	await press(KEY_DELETE)
	eq("V21", "after a click on the entity Del takes it away", RoomBook.rows(p, "_WestA_3").size(), n - 1)
	await undo_all()
	# Alt+Left
	ed.open_room("_TownA_8")
	ed.open_room("_WestA_3")
	ed.view.sel.assign([0])
	ed.view.chosen.emit()
	var x := EntityBook.place(RoomBook.rows(p, "_WestA_3")[0]).x
	await keys(KEY_LEFT, 1, false, true)
	eq("V13", "Alt+Left with an entity selected: it moves by a pixel", [ed.view.room, EntityBook.place(RoomBook.rows(p, "_WestA_3")[0]).x], ["_WestA_3", x - 1])
	await undo_all()
	ed.view.sel.clear()
	await keys(KEY_LEFT, 1, false, true)
	eq("V13", "... with none: the room before", ed.view.room, "_TownA_8")


func repeated_keys() -> void:
	var p := ed.p
	var started := (ed as Quiet).starts
	await keys(KEY_F6, 20)
	eq("V20", "F6 held down starts one game", (ed as Quiet).starts - started, 1)
	ed.open_room("_WestA_3")
	await tab(1)
	var n := RoomBook.rows(p, "_WestA_3").size()
	ed.view.sel.assign([0])
	await keys(KEY_C, 1, true)
	move(px(Vector2(200, 160)))
	await keys(KEY_V, 10, true)
	eq("V20", "Ctrl+V held down puts down one", RoomBook.rows(p, "_WestA_3").size(), n + 1)
	var x := EntityBook.place(RoomBook.rows(p, "_WestA_3")[n]).x
	await keys(KEY_RIGHT, 10)
	eq("V20", "... an arrow goes on, and stays with the entity", EntityBook.place(RoomBook.rows(p, "_WestA_3")[n]).x, x + 80)
	await keys(KEY_Z, 11, true)
	eq("V20", "... so does Ctrl+Z", RoomBook.rows(p, "_WestA_3").size(), n)
	await keys(KEY_Y, 11, true)
	eq("V20", "... and Ctrl+Y", EntityBook.place(RoomBook.rows(p, "_WestA_3")[n]).x, x + 80)
	await undo_all()


# ------------------------------------------------------------------ files that somebody else writes
func come_back() -> void:
	ed.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await frames(3)


func changed_outside() -> void:
	await open_quiet("outside")
	var p := ed.p
	var a := "rm_tile_data/WestA/WestA_003.json"
	var path := RoomBook.map_path("WestA_003")
	ed.open_room("_WestA_3")
	p.put(path, ["layers", 0, "data", 5], 77)
	p.put(RoomBook.MUSIC, ["rooms", "_WestA_3"], "_Rauru")
	p.save()
	# Tiled writes one of them, a text editor the other; here only something else is changed
	var m: Dictionary = saved(a)
	m.layers[0].data[6] = 99.0
	put_file(a, JSON.stringify(m, "  "))
	var by_hand := '{"rooms": {"_WestA_3": "_Saria"},   "by_hand": 1}'
	put_file("data/music.json", by_hand)
	p.put(RoomBook.map_path("WestA_004"), ["layers", 0, "data", 5], 77)
	eq("V03", "two files changed outside, a third one in the editor, saved: the two are as they were left", [ed.save(), on_disk(a, ["layers", 0, "data", 6]), disk("data/music.json")], [true, 99.0, by_hand])
	eq("V03", "... the editor has them as well, and says so", [p.at(path, ["layers", 0, "data", 6]), p.at(path, ["layers", 0, "data", 5]), p.at(RoomBook.MUSIC, ["rooms", "_WestA_3"]), p.unsaved(), "WestA_003.json" in ed._status.text, "music.json" in ed._status.text],
		[99.0, 77.0, "_Saria", false, true, true])
	# the window gets the focus again
	m.layers[0].data[7] = 98.0
	put_file(a, JSON.stringify(m, "    "))
	await come_back()
	eq("V03", "back in the window: the file is read again", [p.at(path, ["layers", 0, "data", 7]), p.unsaved(), "WestA_003.json" in ed._status.text], [98.0, false, true])
	var label: String = p.undo()
	eq("V03", "... which is one step for undo", [label, p.at(path, ["layers", 0, "data", 7]), p.unsaved()], ["Changed outside", p.own_at(path, ["layers", 0, "data", 7]), true])
	p.redo()
	eq("V03", "... and redo", [p.at(path, ["layers", 0, "data", 7]), p.unsaved()], [98.0, false])
	# something not saved yet, and a file from outside
	p.put(ModProject.MOD, ["author"], "Me")
	m.layers[0].data[8] = 97.0
	put_file(a, JSON.stringify(m))
	await come_back()
	eq("V03", "with something else not saved: taken over, and still not saved", [p.at(path, ["layers", 0, "data", 8]), p.unsaved()], [97.0, true])
	p.undo()
	p.undo()
	eq("V03", "... also after both steps are taken back", p.unsaved(), true)
	p.redo()
	p.redo()
	p.save()
	# only written anew, or with other folders of the pictures
	for s in m.tilesets:
		s.source = "../elsewhere/" + s.source.get_file()
	put_file(a, JSON.stringify(m, "\t"))
	var n := p._undo.size()
	await come_back()
	eq("V22", "written anew with other folders of its pictures: no step, nothing to save", [p._undo.size(), p.unsaved()], [n, false])
	# while the mouse is held
	move(on(Vector2i(4, 4)))
	button(on(Vector2i(4, 4)), true, MOUSE_BUTTON_MIDDLE)
	m.layers[0].data[9] = 96.0
	put_file(a, JSON.stringify(m))
	await come_back()
	var held = p.at(path, ["layers", 0, "data", 9])
	button(on(Vector2i(4, 4)), false, MOUSE_BUTTON_MIDDLE)
	await frames(3)
	eq("V03", "not while a button of the mouse is held, but then", [held == 96.0, p.at(path, ["layers", 0, "data", 9])], [false, 96.0])
	# the same file changed on both sides
	var theirs := []
	for i in 2:
		m.layers[0].data[10] = 95.0 - i
		theirs.append(JSON.stringify(m, " "))
		p.put(path, ["layers", 0, "data", 11], 50 + i)
		put_file(a, theirs[-1])
		await come_back()
		eq("V03", "changed on both sides: here it stays", p.at(path, ["layers", 0, "data", 11]), 50.0 + i)
		ed.save()
		eq("V03", "... the editor's is saved, the other one kept, and that is said", [on_disk(a, ["layers", 0, "data", 11]), disk(a + ".outside" + ["", "2"][i]) == theirs[i], "WestA_003.json.outside" + ["", "2"][i] in ed._status.text], [50.0 + i, true, true])
	eq("V03", "... both of them", [disk(a + ".outside") == theirs[0], disk(a + ".outside2") == theirs[1]], [true, true])
	# changed outside, with a mistake
	var bad := '{"rooms": {"_WestA_3": "_Mido"}  "x": 1}'
	put_file("data/music.json", bad)
	await come_back()
	eq("V03", "changed outside with a mistake in it: here all stays, and it is said", [p.at(RoomBook.MUSIC, ["rooms", "_WestA_3"]), p.unsaved(), "music.json" in ed._status.text, "damaged" in ed._status.text], ["_Saria", true, true, true])
	put_file("data/music.json", bad.replace('  "x"', ', "x"'))
	await come_back()
	eq("V03", "... put right, it is taken over", [p.at(RoomBook.MUSIC, ["rooms", "_WestA_3"]), p.unsaved(), p.damaged], ["_Mido", false, {}])
	put_file("data/music.json", bad)
	await come_back()
	eq("V03", "damaged again and saved without any other change: written anew, the damaged one is kept",
		[p.save(), p.unsaved(), p.damaged, on_disk("data/music.json", ["rooms", "_WestA_3"]), disk("data/music.json.damaged")], ["", false, {}, "_Mido", bad])
	DirAccess.remove_absolute(mod_dir.path_join("data/music.json"))
	await come_back()
	eq("V03", "a file taken away outside: as in the original", [p.at(RoomBook.MUSIC, ["rooms", "_WestA_3"]), p.unsaved()], [p.own_at(RoomBook.MUSIC, ["rooms", "_WestA_3"]), false])
	# a number that is being typed
	await tab(1)
	ed.view.sel.assign([0])
	ed.view.chosen.emit()
	await frames(3)
	await typing(field(1, "Left edge"), "64")
	m.layers[0].data[12] = 90.0
	put_file(a, JSON.stringify(m, "   "))
	await come_back()
	eq("V03", "a file is taken over while a number is being typed: both count", [p.at(path, ["layers", 0, "data", 12]), RoomBook.rows(p, "_WestA_3")[0].x], [90.0, 64.0])
	eq("V25", "whether a map is there is known without reading it", [p.there(RoomBook.map_path("WestA_010")), p.there(RoomBook.map_path("WestA_999")), p._now.has(RoomBook.map_path("WestA_010"))], [true, false, false])


# ------------------------------------------------------------------ maps that are not kept in memory (ModProject._forget)
func maps_kept() -> int:
	return ed.p._now.keys().filter(func(k: String) -> bool: return k.begins_with("res://data/rm_tile_data/")).size()


func let_go() -> void:
	await open_quiet("many")
	var a := "rm_tile_data/WestA/WestA_003.json"
	var path := RoomBook.map_path("WestA_003")     # of the room _WestA_3, not changed
	var mine := RoomBook.map_path("WestA_004")     # changed
	var maps := {}
	for r: String in RoomBook.all(ed.p):
		maps[map_file(r)] = true
	var others: Array = maps.keys().filter(func(k: String) -> bool: return not k in [path, mine]).slice(0, 160)
	var walk := func() -> void:
		for k: String in others:
			ed.p.data(k)
	ed.open_room("_WestA_3")
	ed.p.put(mine, ["layers", 0, "data", 5], 77)
	walk.call()
	eq("E6", "160 maps after the other: those that nobody has changed do not all stay in memory", [others.size(), maps_kept() < 110], [160, true])
	eq("E6", "... and asked for again each is what the program has", others.filter(func(k: String) -> bool:
		var want = built_in(k)
		return not (ed.p.data(k) == want and ed.p.own(k) == want and not ed.p.is_mine(k) and ed.p.text_of(k) == "" and ed.p.there(k))), [])
	eq("E6", "... the changed one is as it was left", [ed.p.at(mine, ["layers", 0, "data", 5]), ed.p.is_mine(mine), ed.p.unsaved()], [77.0, true, true])
	# steps
	ed.p.undo()
	walk.call()
	eq("E6", "... also when the change was taken back", [ed.p.data(mine) == built_in(mine), ed.p.unsaved()], [true, false])
	ed.p.redo()
	walk.call()
	eq("E6", "... and done again, and saved", [ed.p.save(), on_disk("rm_tile_data/WestA/WestA_004.json", ["layers", 0, "data", 5])], ["", 77.0])
	# in the middle of a step
	ed.p.begin("Many")
	var held: Dictionary = ed.p.data(path)
	walk.call()
	ed.p.put(path, ["layers", 0, "data", 5], 66)
	eq("E6", "in the middle of a step none is let go: what was asked for before is what is written to", [is_same(held, ed.p.data(path)), held.layers[0].data[5]], [true, 66.0])
	ed.p.commit()
	ed.p.undo()
	# drawn in the room that is open, after its map was let go
	await open_quiet("many2")
	ed.open_room("_WestA_3")
	await tab(0)
	var want: Dictionary = built_in(path)
	var picker: TilePicker = ed._panels[0]
	picker._choose_layer(0)
	ed.view.wall_with = RoomView.Wall.NONE
	picker._a = Vector2i(2, 1)
	picker._b = picker._a
	picker._take()
	var bank: Array = RoomBook.banks(want).filter(func(b: Array) -> bool: return b[1] == picker.set_name_now())[0]
	var at := on(Vector2i(6, 12))
	walk.call()
	eq("E6", "the map of the room that is open may be let go too", ed.p._now.has(path), false)
	await click(at)
	want.layers[0].data[12 * int(want.width) + 6] = float(bank[0] + 18)
	walk.call()
	eq("E6", "... drawn in it then: that one tile is another, and it stays", [ed.p.data(path) == want, ed.p.own(path) == built_in(path), ed.p.unsaved()], [true, true, true])
	ed.save()
	eq("E6", "... in its file as well", on_disk(a, ["layers"]) == want.layers, true)
	await open_quiet("many2")
	ed.p.data(path)
	walk.call()
	eq("E6", "opened again: what has a file in the adventure stays", [ed.p.data(path).layers == want.layers, ed.p.is_mine(path)], [true, true])
	# another program writes a file for a map that was let go
	await open_quiet("many3")
	ed.open_room("_WestA_3")
	await frames(3)
	walk.call()
	var gone: bool = not ed.p._now.has(path)
	want.layers[0].data[6] = 99.0
	put_file(a, JSON.stringify(want))
	eq("E6", "another program writes a map that was let go: until that is taken over it is as it was", [gone, ed.p.data(path) == built_in(path), ed.view.map() == built_in(path)], [true, true, true])
	walk.call()
	await come_back()
	eq("E6", "... then it is there, one step for undo, and it is said", [ed.p.data(path).layers == want.layers, ed.view.map().layers == want.layers, ed.p.is_mine(path), ed.p._undo.size(), "WestA_003.json" in ed._status.text, ed.p.unsaved()], [true, true, true, 1, true, false])
	ed.p.undo()
	eq("E6", "... which brings back the original", ed.p.data(path) == built_in(path), true)
	ed.p.redo()
	eq("E6", "... and the other one again", [ed.p.data(path).layers == want.layers, ed.p.unsaved()], [true, false])


func damaged() -> void:
	mod_dir = place + "/mods/hand"
	var map: Dictionary = built_in(RoomBook.map_path("WestA_003"))
	map.layers[0].data = "AAAA"                    # base64, as Tiled can write it
	var mine := {"mod.json": '{"title": "Hand made" "author": "Me"}  ', "data/spawns.json": '{"rooms": {"_WestA_4": {"dark": 1}},\n "tiles": {}  "x": 1}',
		"data/music.json": '{"rooms": {"_WestA_3": "_Saria"}', "rm_tile_data/WestA/WestA_003.json": JSON.stringify(map)}
	for f in mine:
		put_file(f, mine[f])
	await open_quiet("hand")
	var p := ed.p
	var said := ed._status.text
	eq("V02", "an adventure with damaged files is opened: the line at the bottom names them, and why", [mine.keys().filter(func(f: String) -> bool: return not f.get_file() in said), "line 2" in said, "kept" in said], [[], true, true])
	ed.problems()
	var list: ItemList = ed._panels[4]._list
	eq("V02", "Look for problems begins with them", range(mini(4, list.item_count)).filter(func(i: int) -> bool: return "damaged" in list.get_item_text(i)), [0, 1, 2, 3])
	for i in 3:
		p.put(ModProject.MOD, ["title"], "New title %d" % i)
		p.put(SP, ["rooms", "_WestA_5", "dark"], i % 2)
		p.put(RoomBook.map_path("WestA_003"), ["layers", 0, "data", 5], 70 + i)
		ed.save()
		if i == 0:
			eq("V02", "saved: the line at the bottom says where they are", "spawns.json.damaged" in ed._status.text, true)
	for f in ["mod.json", "data/spawns.json", "rm_tile_data/WestA/WestA_003.json"]:
		eq("V02", "%s, three saves later: what the person wrote is kept" % f, disk(f + ".damaged"), mine[f])
	eq("V02", "... and the new ones are written", [on_disk("mod.json", ["title"]), on_disk("data/spawns.json", ["rooms", "_WestA_5", "dark"]), on_disk("rm_tile_data/WestA/WestA_003.json", ["layers", 0, "data", 5])], ["New title 2", 0.0, 72.0])
	eq("V02", "... the one that nobody changed is as it was", [disk("data/music.json"), FileAccess.file_exists(mod_dir + "/data/music.json.damaged")], [mine["data/music.json"], false])
	put_file("data/spawns.json", "{ again")
	put_file("mod.json", "[1, 2]")
	await open_quiet("hand")
	ed.p.put(SP, ["rooms", "_WestA_5", "dark"], 1)
	ed.p.put(ModProject.MOD, ["title"], "T")
	ed.p.save()
	eq("V02", "damaged once more: kept beside the first one", [disk("data/spawns.json.damaged"), disk("data/spawns.json.damaged2"), disk("mod.json.damaged2"), on_disk("mod.json", ["title"])], [mine["data/spawns.json"], "{ again", "[1, 2]", "T"])
	mod_dir = place + "/mods/part"
	var part := '{"rooms": {"_WestA_4": {"dark": 1}, "_WestA_5": 7}}'      # a room is a table
	put_file("mod.json", '{"title": "Part"}')
	put_file("data/spawns.json", part)
	await open_quiet("part")
	eq("V02", "damaged only in part: said as well, and the rest is there", ["spawns.json" in ed._status.text, ed.p.at(SP, ["rooms", "_WestA_4", "dark"])], [true, 1.0])
	ed.p.put(ModProject.MOD, ["title"], "Part 2")
	ed.p.save()
	eq("V02", "... saved without a change in it: it is as it was", disk("data/spawns.json"), part)
	ed.p.put(SP, ["rooms", "_WestA_3", "dark"], 1)
	ed.p.save()
	eq("V02", "... and with one: that and the rest are in the new file, the old one is kept", [on_disk("data/spawns.json", ["rooms", "_WestA_3", "dark"]), on_disk("data/spawns.json", ["rooms", "_WestA_4", "dark"]), disk("data/spawns.json.damaged")], [1.0, 1.0, part])


# ------------------------------------------------------------------ pictures and colours
func sheet(n: String, c: Color) -> void:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(c)
	DirAccess.make_dir_recursive_absolute(mod_dir + "/assets/tilesets")
	img.save_png(mod_dir + "/assets/tilesets/%s.png" % n)


func shown(n: String) -> Color:
	var r: Array = TileDB.resolve(n, false)
	return (TileDB.scene_set.get_source(r[0]) as TileSetAtlasSource).texture.get_image().get_pixel(5, 5) if r[0] >= 0 else Color(0, 0, 0, 0)


func pictures() -> void:
	await open_quiet("pictures")
	var grass := "ts_Natural_1a_WRB"
	var first := shown(grass)
	var picker: TilePicker = ed._panels[0]
	sheet("ts_mine", Color.RED)
	ed.new_pictures()
	await tab(0)
	picker._set.select(picker._names.find("ts_mine"))
	picker._show_set()
	var got := [shown("ts_mine")]
	sheet("ts_mine", Color.GREEN)
	ed.new_pictures()
	got.append(shown("ts_mine"))
	await tab(0)
	got.append(picker._sheet.texture.get_image().get_pixel(5, 5))
	eq("V19", "a picture of the adventure painted anew, and looked for: it is shown", got, [Color.RED, Color.GREEN, Color.GREEN])
	got = []
	for c in [Color.MAGENTA, Color.BLUE]:
		sheet(grass, c)
		ed.new_pictures()
		got.append(shown(grass))
	eq("V19", "one in place of a built-in one, and that one painted anew", got, [Color.MAGENTA, Color.BLUE])
	eq("V19", "... the room is drawn with it", ed.view._drawn.all(func(l: TileMapLayer) -> bool: return l.tile_set == TileDB.scene_set), true)
	DirAccess.remove_absolute(mod_dir + "/assets/tilesets/%s.png" % grass)
	DirAccess.remove_absolute(mod_dir + "/assets/tilesets/ts_mine.png")
	ed.new_pictures()
	eq("V19", "both taken away: the built-in one is back, the other one gone", [shown(grass), TileDB.resolve("ts_mine", false)[0]], [first, -1])


func colours() -> void:
	mod_dir = place + "/mods/colours"
	var tables := ["palettes", "dark_palettes"]
	var own := tables.map(func(t: String) -> Variant: return built_in("res://data/%s.json" % t))
	put_file("mod.json", "{}")
	put_file("data/palettes.json", JSON.stringify({"mob_field": {"ORG": ["#123456", "#123456", "#123456", "#123456"]}}))
	put_file("data/dark_palettes.json", JSON.stringify({"mob_dark_b0": {"ORG": ["#123456", "#123456", "#123456", "#123456"]}}))
	await open_quiet("colours")
	var there := [Palette._config().mob_field.ORG[0], Palette.dark_db().mob_dark_b0.ORG[0], Palette.mob_material("ORG").get_shader_parameter("c_to")[0]]
	await open_quiet("pictures")
	eq("V35", "an adventure with colours of its own, then another one: that has the original's",
		[there, Palette._config() == own[0], Palette.dark_db() == own[1], Palette.mob_material("ORG").get_shader_parameter("c_to")[0]],
		[["#123456", "#123456", Color("#123456")], true, true, Color(str(own[0].mob_field.ORG[0]))])


# ------------------------------------------------------------------ leaving. Last, because the program ends if this is wrong
func leaving() -> void:
	await open_quiet("testmod")
	for how in ["Another adventure", "the X of the window"]:
		for what in ["a number", "a title"]:
			if what == "a number":
				ed.open_values(0)
				await frames(3)
				await typing(cell(B, ["start", "lives"]), "44")
			else:
				ed.show_tab(4)
				await frames(3)
				await typing(field(4, "Title"), "Other")
			if how == "Another adventure":
				await choose("File", "Another adventure...")
			else:
				ed.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			var asked: bool = is_instance_valid(ed) and not ed.is_queued_for_deletion() and ed._ask.visible
			eq("V04", "%s typed, then %s: the editor asks" % [what, how], asked, true)
			if not asked:
				return
			ed._ask.hide()
			await frames(2)
			await undo_all()
	ed.queue_free()
	await frames(2)
