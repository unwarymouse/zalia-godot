extends "res://tests/sweep/pass2/editor_values.gd"
## Tiles kept as a piece and put down in another room

var part: Object


func run() -> void:
	eq("PIECE", "this run has a save folder of its own", "_ud/" in OS.get_user_data_dir().replace("\\", "/"), true)
	eq("PIECE", "for all adventures, beside the saves", PieceBook.file, "user://editor_pieces.json")
	PieceBook.file = SaveGame.dir + "pieces.json"
	await fresh()
	part = ed.more.get("pieces")
	await keeping()
	await using()
	await names()
	await what_is_missing()
	await other_rooms()
	await two_editors()
	await large()
	await files_gone_wrong()
	await done()


func answer(d: AcceptDialog, yes := true) -> void:
	(d.get_ok_button() if yes else (d as ConfirmationDialog).get_cancel_button()).pressed.emit()
	await frames(3)


func select(a: Vector2i, b: Vector2i) -> void:
	await tab(0)
	await press(KEY_S)
	await drag(on(a), on(b))


func keep_as(n: String) -> void:
	await choose("Edit", "Keep these tiles as a piece...")
	part.name_field.text = n
	await answer(part.ask)


## Opens the window and chooses a line, as a click does
func window(i: int) -> void:
	await choose("Edit", "Pieces...")
	part.list.select(i)
	part.list.item_selected.emit(i)


func kept_names() -> Array:
	return PieceBook.all().map(func(e: Dictionary) -> String: return e.name)


func one(code: Array, layer := "") -> Dictionary:
	return {"w": 1, "h": 1, "parts": {layer if layer != "" else str(ed.view.map().layers[ed.view._layer_of[0]].name): [code]}}


func keeping() -> void:
	eq("PIECE", "none at first", [PieceBook.all(), PieceBook.fault], [[], ""])
	await choose("Edit", "Pieces...")
	eq("PIECE", "... which is said, and no empty window opens", [part.window.visible, "no pieces" in ed._status.text], [false, true])
	await choose("Edit", "Keep these tiles as a piece...")
	eq("PIECE", "without a selection it only says what is missing", [part.ask.visible, "Select" in ed._status.text], [false, true])
	ed.open_room("_PalcA_3")
	await select(Vector2i(4, 20), Vector2i(11, 27))
	var taken := ed.view._taken(Rect2i(4, 20, 8, 8))
	await choose("Edit", "Keep these tiles as a piece...")
	eq("PIECE", "a name is asked for, and nothing goes without one", [part.ask.visible, part.ask.get_ok_button().disabled], [true, true])
	part.name_field.text = "   "
	await answer(part.ask)
	eq("PIECE", "... nor with an empty one", PieceBook.all(), [])
	await keep_as(" Corner ")
	var kept: Dictionary = PieceBook.all()[0]
	eq("PIECE", "kept with its name and size", [kept.name, kept.w, kept.h], ["Corner", 8, 8])
	eq("PIECE", "all of the layers, in their order", [kept.parts == taken.parts, kept.parts.keys(), kept.parts.size() > 1], [true, taken.parts.keys(), true])
	eq("PIECE", "numbers are whole after reading", [kept.w is int, kept.parts.values()[0].all(func(c: Array) -> bool: return c.is_empty() or c[1] is int and c[2] is int)], [true, true])
	eq("PIECE", "it is not a change to the adventure", [ed.p.can_undo(), ed.p.unsaved()], [false, false])


func using() -> void:
	var brush := {"w": 8, "h": 8, "parts": PieceBook.all()[0].parts}
	ed.open_room("_PalcA_4")
	await tab(1)
	var v := ed.view
	await window(0)
	eq("PIECE", "the window with its picture: the ground, and each layer in the colours of this room",
		[part.window.visible, part._pic.get_children().slice(1).map(func(l: TileMapLayer) -> Material: return l.material), (part._pic.get_child(0) as ColorRect).color],
		[true, v.pictures_of(brush).map(func(l: TileMapLayer) -> Material:
			var m := l.material
			l.free()
			return m), v.back.color])
	eq("PIECE", "... as large as it can be in whole steps", part._pic.scale, Vector2(4, 4))
	v.play_pick = true
	v._box = Rect2i(1, 1, 2, 2)
	await answer(part.window)
	eq("PIECE", "Use: it is the brush now", [part.window.visible, v.brush == brush, v.tool, ed._tabs.current_tab], [false, true, RoomView.Tool.PAINT, 0])
	eq("PIECE", "... for the next click, whatever was asked for or selected before", [v.play_pick, v._box], [false, Rect2i()])
	var before: Dictionary = v.map().duplicate(true)
	await click(on(Vector2i(12, 8)))
	var layer: String = brush.parts.keys()[0]
	var i: int = v.targets(brush.parts)[layer]
	eq("PIECE", "a click puts it down", [v.map() == before, ed.p.can_undo()], [false, true])
	eq("PIECE", "... tile for tile", range(64).filter(func(n: int) -> bool:
		var want: Array = brush.parts[layer][n]
		return not want.is_empty() and RoomBook.code(RoomBook.banks(v.map()), int(v.map().layers[i].data[(8 + n / 8) * v._size.x + 12 + n % 8])) != want), [])
	await press(KEY_Z, true)
	eq("PIECE", "one step back", v.map() == before, true)
	await press(KEY_X)
	eq("PIECE", "turned over it is another brush, the piece stays", [v.brush.parts == brush.parts, PieceBook.all()[0].parts == brush.parts], [false, true])
	await window(0)
	part.list.item_activated.emit(0)
	eq("PIECE", "a double click uses it as well", [part.window.visible, v.brush == brush], [false, true])


## Another name, and away with it. The window must not stand in the way of the question, or the question of the window.
func names() -> void:
	await window(0)
	part.window.custom_action.emit("rename")
	eq("PIECE", "Rename asks, with the name it has", [part.window.visible, part.ask.visible, part.name_field.text], [false, true, "Corner"])
	await answer(part.ask, false)
	eq("PIECE", "Cancel: the window is back, nothing is renamed", [part.window.visible, part.ask.visible, kept_names()], [true, false, ["Corner"]])
	part.window.custom_action.emit("rename")
	part.name_field.text = "Edge"
	await answer(part.ask)
	eq("PIECE", "renamed, in the list as well", [part.window.visible, kept_names(), part.list.get_item_text(0)], [true, ["Edge"], "Edge   (8 x 8)"])
	part.window.hide()
	await select(Vector2i(4, 20), Vector2i(5, 21))
	await keep_as("Edge")
	eq("PIECE", "two may have the same name", PieceBook.all().map(func(e: Dictionary) -> Array: return [e.name, e.w]), [["Edge", 8], ["Edge", 2]])
	await window(1)
	part.window.custom_action.emit("delete")
	eq("PIECE", "Delete asks first, and says that it is for good", [part.window.visible, ed._ask.visible, "cannot be undone" in ed._ask.dialog_text, PieceBook.all().size()], [false, true, true, 2])
	await answer(ed._ask, false)
	eq("PIECE", "... No: it stays", [part.window.visible, PieceBook.all().size()], [true, 2])
	part.window.custom_action.emit("delete")
	await answer(ed._ask)
	eq("PIECE", "... Yes: the chosen one of the two is gone", [part.window.visible, PieceBook.all().map(func(e: Dictionary) -> int: return e.w), part.list.item_count], [true, [8], 1])
	part.window.custom_action.emit("delete")
	await answer(ed._ask)
	eq("PIECE", "the last one too: no window without a piece", [part.window.visible, PieceBook.all()], [false, []])


## A layer or a picture that is not here: it is said, and what is here is put down
func what_is_missing() -> void:
	var v := ed.view
	var good: Array = RoomBook.code(v._banks, int(v._banks[0][0]) + 5)
	var layer: String = one(good).parts.keys()[0]
	PieceBook.keep("Two layers", {"w": 1, "h": 1, "parts": {layer: [good], "XX99": [good]}})
	PieceBook.keep("Foreign", {"w": 2, "h": 1, "parts": {layer: [["ts_Nowhere", 5, 0], good]}})
	PieceBook.keep("All foreign", one(["ts_Nowhere", 5, 0]))
	await window(0)
	eq("PIECE", "a layer that this room does not have: the window says it", "1 of its 2 layers" in part._text.text, true)
	await answer(part.window)
	eq("PIECE", "... so does Use, and the rest is the brush", ["1 of its 2 layers" in ed._status.text, v.brush.parts.has(layer)], [true, true])
	await click(on(Vector2i(12, 8)))
	eq("PIECE", "... and the click", ["1 layer of the copy" in ed._status.text, ed.p.can_undo()], [true, true])
	await press(KEY_Z, true)
	await window(1)
	eq("PIECE", "a picture that this adventure does not have: the window says which", "ts_Nowhere" in part._text.text, true)
	await answer(part.window)
	eq("PIECE", "... so does Use, and only the other tile is in the brush", ["ts_Nowhere" in ed._status.text, v.brush.parts[layer]], [true, [[], good]])
	await click(on(Vector2i(12, 8)))
	eq("PIECE", "... the map does not get the picture", RoomBook.banks(v.map()).any(func(b: Array) -> bool: return b[1] == "ts_Nowhere"), false)
	await press(KEY_Z, true)
	var was := v.brush.duplicate(true)
	await window(2)
	await answer(part.window)
	eq("PIECE", "nothing of it is here: the brush stays as it was", ["Nothing of All foreign" in ed._status.text, v.brush == was], [true, true])
	eq("PIECE", "the walls cannot be seen in the picture: the window says whether there are any", part._text.text.begins_with("Without walls."), true)
	PieceBook.keep("Wall", one([RoomBook.MARKER, 1, 0], "SOLIDS"))
	var go: int = ed.view.wall_with
	ed.view.wall_with = RoomView.Wall.USUAL
	await window(3)
	eq("PIECE", "... here there are", [part._text.text, part._pic.get_child_count()], ["With walls.", 1])
	part.window.hide()
	ed.view.wall_with = RoomView.Wall.NONE
	await window(3)
	eq("PIECE", "... and that they are left out, if the tab Tiles says so", part._text.text.begins_with("Its walls are left out"), true)
	ed.view.wall_with = go
	part.window.hide()
	for i in 4:
		PieceBook.drop(0)


## The map of the room is not to be read, or smaller than before.
func other_rooms() -> void:
	ed.open_room("_PalcA_3")
	await select(Vector2i(4, 20), Vector2i(11, 27))
	await keep_as("Corner")
	ed.open_room("_WestA_3")
	var v := ed.view
	await select(Vector2i(1, 1), Vector2i(3, 3))
	ed.p.put(v.path(), [], ModProject.GONE)
	await choose("Edit", "Keep these tiles as a piece...")
	eq("PIECE", "a room without a map: nothing to keep", [v.map(), part.ask.visible], [{}, false])
	await window(0)
	await answer(part.window)
	eq("PIECE", "... and nowhere to put it", "cannot be read" in ed._status.text, true)
	ed.p.undo()
	v._box = Rect2i(v._size - Vector2i(2, 2), Vector2i(4, 4))
	await keep_as("End")
	eq("PIECE", "a selection from before the room was made smaller: what is left of it", [PieceBook.all()[1].w, PieceBook.all()[1].h], [2, 2])
	PieceBook.drop(1)
	PieceBook.drop(0)


## Another editor has the same file: a line of the list may stand for another piece by now, or for none.
func two_editors() -> void:
	var code: Array = RoomBook.code(ed.view._banks, int(ed.view._banks[0][0]) + 5)
	for n in ["A", "B", "C"]:
		PieceBook.keep(n, one(code))
	await window(1)
	PieceBook.drop(0)
	part.window.custom_action.emit("delete")
	await answer(ed._ask)
	eq("PIECE", "the piece that was chosen goes, not the one that has its place now", kept_names(), ["C"])
	PieceBook.keep("D", one(code))
	await window(0)
	PieceBook.drop(0)
	part.window.custom_action.emit("rename")
	part.name_field.text = "X"
	await answer(part.ask)
	eq("PIECE", "it is gone meanwhile: said, and no other is renamed", [kept_names(), "C is not there any more" in ed._status.text, part.list.item_count], [["D"], true, 1])
	part.window.hide()
	PieceBook.drop(0)


func large() -> void:
	ed.open_room("_WestA_62")
	await tab(0)
	await press(KEY_A, true)
	var t := Time.get_ticks_msec()
	await keep_as("All")
	var t2 := Time.get_ticks_msec()
	await window(0)
	note("%d x %d tiles, %d layers: %d ms to keep, %d ms to open" % [ed.view._size.x, ed.view._size.y, PieceBook.all()[0].parts.size(), t2 - t, Time.get_ticks_msec() - t2])
	var size: Vector2 = Vector2(ed.view._size * 8) * part._pic.scale
	eq("PIECE", "a whole room fits into the picture", [size.x > 300, size.x <= 320, size.y <= 280, ed.view._size.x >= 128], [true, true, true, true])
	part.window.hide()
	PieceBook.drop(0)


func files_gone_wrong() -> void:
	var file := PieceBook.file
	var code: Array = RoomBook.code(ed.view._banks, int(ed.view._banks[0][0]) + 5)
	ModProject.write(file, "{ not a table")
	eq("PIECE", "a damaged file counts as empty and is kept aside", [PieceBook.all(), ModFiles.read(file + ".damaged"), "damaged" in PieceBook.fault], [[], "{ not a table", true])
	await choose("Edit", "Pieces...")
	eq("PIECE", "... and the person is told", "pieces.json.damaged" in ed._status.text, true)
	await select(Vector2i(4, 20), Vector2i(5, 21))
	await keep_as("New")
	eq("PIECE", "... also if a piece is kept first, which is there then", [kept_names(), "Kept as New" in ed._status.text, "pieces.json.damaged" in ed._status.text], [["New"], true, true])
	eq("PIECE", "the file is whole again", PieceBook.fault, "")
	var good: Dictionary = JSON.parse_string(ModFiles.read(file)).pieces[0]
	var odd := [7, {}, good.merged({"w": 0.0, "h": 0.0, "parts": {"BG01": []}}, true), good.merged({"w": 9.0}, true), good.merged({"parts": {}}, true),
		good.merged({"w": 1.0, "h": 1.0, "parts": {"BG01": [["ts_Nowhere", null, 0.0]]}}, true), good.merged({"w": 1.0, "h": 1.0, "parts": {"BG01": [7.0]}}, true)]
	ModProject.write(file, JSON.stringify({"pieces": odd + [good]}))
	eq("PIECE", "pieces that somebody has spoiled by hand are left out, the good one stays", [kept_names(), "pieces.json.damaged2" in PieceBook.fault], [["New"], true])
	PieceBook.rename(0, "Good")
	eq("PIECE", "... they are still in the file that was kept, and the one from before is too",
		[kept_names(), JSON.parse_string(ModFiles.read(file + ".damaged2")).pieces.size(), ModFiles.read(file + ".damaged")], [["Good"], odd.size() + 1, "{ not a table"])
	# a folder where the new text has to go: nothing can be written
	DirAccess.make_dir_absolute(file + ".tmp")
	var there := ModFiles.read(file)
	await select(Vector2i(4, 20), Vector2i(5, 21))
	await keep_as("Lost")
	eq("PIECE", "the disk takes nothing: it is said, and the file is as it was", ["could not be written" in ed._status.text, "Kept" in ed._status.text, ModFiles.read(file) == there], [true, false, true])
	await window(0)
	part.window.custom_action.emit("delete")
	await answer(ed._ask)
	eq("PIECE", "... the same for Delete", ["could not be written" in ed._status.text, kept_names()], [true, ["Good"]])
	part.window.hide()
	DirAccess.remove_absolute(file + ".tmp")
	# a damaged file that cannot be copied: nothing may be written over it
	put_away(ProjectSettings.globalize_path(SaveGame.dir) + "other")
	PieceBook.file = SaveGame.dir + "other/pieces.json"
	ModProject.write(PieceBook.file, "[")
	DirAccess.make_dir_absolute(PieceBook.file + ".damaged")
	Engine.print_error_messages = false        # the engine reports the copy, which is to fail here
	await keep_as("Lost")
	Engine.print_error_messages = true
	eq("PIECE", "damaged, and no copy can be made: it is not written over", ["could not be copied" in ed._status.text, "Kept" in ed._status.text, ModFiles.read(PieceBook.file)], [true, false, "["])
	put_away(ProjectSettings.globalize_path(SaveGame.dir) + "other")
	PieceBook.file = file
	await cut_short()
	newer_version()
	eq("PIECE", "for each what became of it", [PieceBook.keep("One", one(code)), PieceBook.rename(1, "Two"), PieceBook.drop(0), kept_names()], [true, true, true, ["Two"]])
	eq("PIECE", "nothing of all this stands in the adventure", files(mod_dir), ["mod.json"])


## The program ended while it wrote (ModProject.write): the file is missing, its text is beside it.
func cut_short() -> void:
	var file := PieceBook.file
	var code: Array = RoomBook.code(ed.view._banks, int(ed.view._banks[0][0]) + 5)
	var text := func(n: String) -> String: return JSON.stringify({"pieces": [{"name": n}.merged(one(code))]})
	var state := func(new: String, old: String) -> void:
		for e in [["", ""], [".tmp", new], [".bak", old]]:
			DirAccess.remove_absolute(file + e[0])
			if e[1] != "":
				var f := FileAccess.open(file + e[0], FileAccess.WRITE)
				f.store_string(e[1])
				f.close()
	state.call(text.call("New"), text.call("Old"))
	eq("PIECE", "the file is missing, the new text is there: that one counts", [kept_names(), PieceBook.fault], [["New"], ""])
	PieceBook.keep("More", one(code))
	eq("PIECE", "... and the next piece comes to it, not in its place", [kept_names(), ModFiles.read(file + ".bak") == text.call("New")], [["New", "More"], true])
	state.call(text.call("New").left(40), text.call("Old"))
	eq("PIECE", "the new text is not whole: the one from before", [kept_names(), "pieces.json.bak" in PieceBook.fault], [["Old"], true])
	state.call("", text.call("Old"))
	await choose("Edit", "Pieces...")
	eq("PIECE", "only the one from before is left: the person is told", [kept_names(), "pieces.json.bak" in ed._status.text], [["Old"], true])
	part.window.hide()
	state.call(text.call("New").left(40), "")
	eq("PIECE", "nothing whole is left: it is kept and told", [kept_names(), ModFiles.read(file + ".tmp.damaged") == text.call("New").left(40), "damaged" in PieceBook.fault], [[], true, true])
	state.call("", "")
	eq("PIECE", "nothing was ever there: nothing to tell", [PieceBook.all(), PieceBook.fault], [[], ""])
	ModProject.write(file, text.call("Good"))


## The file may come from a newer editor: all versions have it in common.
func newer_version() -> void:
	var file := PieceBook.file
	var before := ModFiles.read(file)
	var code: Array = RoomBook.code(ed.view._banks, int(ed.view._banks[0][0]) + 5)
	var a := {"name": "A", "group": {"nr": 3}}.merged(one(code))
	var b := {"name": "B", "tags": ["x", 1.5]}.merged(one(code))
	ModProject.write(file, JSON.stringify({"version": 2, "pieces": [a, b], "groups": [{"nr": 3}]}, "", false))
	PieceBook.rename(1, "C")
	PieceBook.keep("D", one(code).merged({"mark": true}))
	PieceBook.drop(0)
	var want := {"version": 2, "pieces": [b.merged({"name": "C"}, true), {"name": "D"}.merged(one(code)).merged({"mark": true})], "groups": [{"nr": 3}]}
	eq("PIECE", "what this version does not know stays, whatever is done with the pieces", ModFiles.read(file), JSON.stringify(want, "", false))
	ModProject.write(file, before)
