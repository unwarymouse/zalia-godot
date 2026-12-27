extends "res://tests/sweep/pass2/editor_values.gd"
## Small faults found in the review of stage 1 and in the third sweep

var v: RoomView
var picker: TilePicker


func run() -> void:
	await fresh()
	ed.open_room("_WestA_3")
	await tab(0)
	eq("SMALL", "a piece of ground is known", RoomView.usual(["ts_Natural_1a_WRB", range(256).filter(func(n: int) -> bool: return RoomView.usual(["ts_Natural_1a_WRB", n, 0]) == 1)[0], 0]), 1)
	eq("SMALL", "the table of the walls was read", RoomView._usual.is_empty(), false)
	RoomView.forget_walls()
	eq("SMALL", "another adventure reads its own", RoomView._usual.is_empty(), true)
	var panel: RoomPanel = ed._panels.filter(func(x: Control) -> bool: return x is RoomPanel)[0]
	await tab(ed._panels.find(panel))
	ed.open_room("_TownA_1")
	await frames()
	panel.play_music()
	eq("SMALL", "music plays", panel.hear.playing, true)
	panel.silence()
	eq("SMALL", "and is silent before a test", [panel.hear.playing, panel._hear_button.text], [false, "Play"])
	eq("SMALL", "all items", Array(ed.trial(["--room=_WestA_3"])).any(func(a: String) -> bool: return a.begins_with("--items=")), ed._top.items.button_pressed)
	ed.open_room("_WestA_3")
	ed.open_page("texts")
	var r := RoomBook.new_room(ed.p, "WestA", "_WestA_3", true)
	ed.open_room(r)
	ed.open_page("texts")
	await frames()
	ed.undo()
	await frames()
	eq("SMALL", "a new room taken back: the room before it", [RoomBook.exists(ed.p, r), ed.view.room], [false, "_WestA_3"])
	eq("SMALL", "and the page that was open", ed.pages.find_key(ed.page_now()), "texts")
	ed.close_values()
	v = ed.view
	picker = ed._panels[0]
	await what_del_empties()
	await what_is_copied()
	await words_of_layers()
	await the_mark()
	await right_button()
	await sky()
	await strong_encounters()
	await done()


# ------------------------------------------------------------------ the third sweep
const NOT_SHOWN := "This layer is not shown. Show it first to draw on it."
const NO_LAYER := "Choose a layer first."


func undo_all() -> void:
	while ed.p.can_undo():
		ed.p.undo()
	ed.p._redo.clear()
	await frames()


## How many tiles each layer has in a rectangle
func filled(r: Rect2i) -> Dictionary:
	var out := {}
	for i: int in v._layer_of:
		var data: Array = v.map().layers[i].data
		out[i] = 0
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				out[i] += int(int(data[y * v._size.x + x]) != 0)
	return out


## Del draws nothing where drawing would draw nothing, and says why in the same words.
func what_del_empties() -> void:
	ed.open_room("_PalcA_3")
	await tab(0)
	var all := Rect2i(Vector2i.ZERO, v._size)
	var before := filled(all)
	var two: Array = before.keys().filter(func(i: int) -> bool: return before[i] > 0)
	picker._choose_layer(two[0])
	await press(KEY_S)
	await drag(on(Vector2i(24, 19)), on(Vector2i(27, 21)))
	eq("G3-09", "tiles are selected: the line says of which layers each key takes them", ed._status.text, "4 x 3 tiles selected. Ctrl+C copies them of all layers that are shown, Del empties them in the chosen one.")
	await press(KEY_A, true)
	picker._hide(two[0])
	await press(KEY_DELETE)
	eq("G3-02", "Del on a layer that is not shown: nothing goes away, and it says why", [filled(all) == before, ed.p.can_undo(), ed._status.text], [true, false, NOT_SHOWN])
	eq("G3-02", "... the tiles are still selected", v._box, all)
	await press(KEY_B)
	picker._a = Vector2i(1, 1)
	picker._b = picker._a
	picker._take()
	ed.say("")
	await click(on(Vector2i(25, 20)))
	eq("G3-02", "... as drawing says it", [filled(all) == before, ed._status.text], [true, NOT_SHOWN])
	await press(KEY_S)
	await press(KEY_A, true)
	picker._hide(two[0])
	await press(KEY_DELETE)
	var after := before.duplicate()
	after[two[0]] = 0
	eq("G3-02", "shown again: it is empty, the others are as before", [filled(all) == after, two.size() > 1], [true, true])
	await undo_all()
	while not v._layer_of.is_empty():
		picker._choose_layer(v._layer_of[0])
		picker._delete()
	await frames()
	var bare := JSON.stringify(v.map())
	var had: int = ed.p._undo.size()
	await press(KEY_S)
	await drag(on(Vector2i(24, 19)), on(Vector2i(27, 21)))
	v.layer = -1
	ed.say("")
	await press(KEY_DELETE)
	eq("G3-05", "no layer is left: Del does nothing, and it says why", [JSON.stringify(v.map()) == bare, ed.p._undo.size() - had, ed._status.text], [true, 0, NO_LAYER])
	await press(KEY_Z, true)
	eq("G3-05", "... and after Ctrl+Z the map can still be read", ModFiles.map_fault(v.map()), "")
	await undo_all()


## A copy of nothing is none: the last one stays.
func what_is_copied() -> void:
	ed.open_room("_WestA_3")
	ed.open_room("_PalcA_3")
	await tab(0)
	await press(KEY_S)
	await drag(on(Vector2i(24, 19)), on(Vector2i(27, 21)))
	await press(KEY_C, true)
	var copied: Dictionary = v._clip_tiles.duplicate(true)
	eq("G3-08", "(something is copied)", [copied.w, copied.h, copied.parts.is_empty()], [4, 3, false])
	for i: int in v._layer_of:
		v.off_layers[i] = true
	v.show_layers()
	for cut: bool in [false, true]:
		await press(KEY_S)
		await drag(on(Vector2i(30, 19)), on(Vector2i(31, 20)))
		await press(KEY_X if cut else KEY_C, true)
		eq("G3-08", "%s where nothing is to be seen: it says so" % ("Ctrl+X" if cut else "Ctrl+C"), [ed._status.text, ed.p.can_undo()], ["There is nothing in these tiles of the layers that are shown.", false])
		eq("G3-08", "... what is in the hand and what was copied stay", [v.brush == copied, v._clip_tiles == copied, v.tool], [true, true, RoomView.Tool.SELECT])
	v.off_layers.clear()
	v.show_layers()
	# entities
	ed.open_room("_WestA_3")
	await tab(1)
	v.sel.assign([0])
	await press(KEY_C, true)
	var one: Array = v._clip.duplicate(true)
	v.sel.clear()
	for k: Key in [KEY_C, KEY_X]:
		await press(k, true)
		eq("G3-08", "no entity is selected: it says so, and the copy from before stays (%s)" % OS.get_keycode_string(k), [ed._status.text, v._clip == one, one.size(), ed.p.can_undo()],
			["Select entities first: click one, or drag a box around several.", true, 1, false])


## What the game does with a layer (scene_loader.gd, tile_world.gd, tile_visibility.gml), and what the editor says of it
func words_of_layers() -> void:
	var says := func(mark: String) -> String: return TilePicker.describe("BG0304, " + mark).get_slice(", colours 4", 1).trim_prefix(", ")
	eq("G3-06", "the sword breaks 01 and 03, 03 comes back; 02 and 04 crumble under Link, 04 comes back", ["BREAK__01", "BREAK__03", "BREAK__02", "BREAK__04"].map(says),
		["breaks", "breaks and comes back", "crumbles", "crumbles and comes back"])
	eq("G3-04", "HIDDEN_01 is left out in a dark room without light, wherever Link is", says.call("HIDDEN_01"), "not seen in the dark")
	var in_list := func(mark: String) -> String: return TilePicker.MEANINGS.filter(func(w: Array) -> bool: return w[1] == mark)[0][0]
	eq("G3-04", "... so in the list for a new layer", in_list.call("HIDDEN_01"), "Not seen in the dark (room without light)")
	eq("G3-06", "... where the sword needs the glove", in_list.call("BREAK__01"), "Breaks under the sword (with the glove)")
	await frames()


## The yellow mark is on the tile that was taken, and on no other one.
func the_mark() -> void:
	ed.open_room("_PalcA_3")
	await tab(0)
	picker._choose_layer(v._layer_of[0])
	await frames()
	var first: int = picker._set.selected
	var other: int = 1 if first == 0 else 0
	var choose_picture := func(i: int) -> void:
		picker._set.select(i)
		picker._set.item_selected.emit(i)
	await click(picker._sheet.global_position + Vector2(3 * 16 + 8, 16 + 8))
	var tile: Array = v.brush.parts[-1][0]
	eq("G3-11", "a tile is taken, the mark is on it", [tile[0], int(tile[1]) % 16, picker.marked()], [picker.set_name_now(), 3, Rect2i(3, 1, 1, 1)])
	choose_picture.call(other)
	await frames()
	eq("G3-11", "another picture: the tile in the hand is still the old one, and nothing is marked here", [v.brush.parts[-1][0], picker.marked()], [tile, Rect2i()])
	choose_picture.call(first)
	await frames()
	eq("G3-11", "back again: there it is", picker.marked(), Rect2i(3, 1, 1, 1))
	choose_picture.call(other)
	picker._choose_layer(RoomBook.walls_layer(v.map()))
	picker._choose_layer(v._layer_of[0])
	await frames()
	eq("G3-11", "from the walls to a layer: no tile is taken that is not marked", [v.brush.is_empty(), picker.marked()], [true, Rect2i()])
	picker._picked([picker._names[first], 18, 0])
	eq("G3-11", "a tile picked in the room: its picture, and the mark on it", [picker._set.selected, picker.marked()], [first, Rect2i(18 % (picker._sheet.texture.get_width() / 8), 18 / (picker._sheet.texture.get_width() / 8), 1, 1)])


## Every way to end a question says that nothing was chosen.
func right_button() -> void:
	await choose("View", "Jump reach of Link...")
	eq("G6-03", "(it waits for a click)", [v.pick.is_valid(), ed._status.text], [true, "Click the place where Link stands."])
	await click(on(Vector2i(10, 10)), MOUSE_BUTTON_RIGHT)
	eq("G6-03", "the right button ends it: the line does not ask any more", [v.pick.is_valid(), ed._status.text], [false, "Nothing was chosen."])
	await tab(1)
	var panel: EntityPanel = ed._panels[1]
	panel._place(panel._objs.find("Bot_A"))
	ed.say("as before")
	await click(on(Vector2i(10, 10)), MOUSE_BUTTON_RIGHT)
	eq("G6-03", "an entity that is not put down: there was no question", [v.placing, ed._status.text], ["", "as before"])


func sky() -> void:
	await undo_all()
	var by_map := {}                           # a room whose map is that of another one as well, and which has no colour of its own
	for r: String in RoomBook.all(ed.p):
		by_map.get_or_add(RoomBook.tile(ed.p, r), []).append(r)
	var room: String = RoomBook.all(ed.p).filter(func(r: String) -> bool: return by_map[RoomBook.tile(ed.p, r)].size() > 1 and ed.p.at(RoomBook.SKY, [r]) == null)[0]
	ed.open_room(room)
	var panel: RoomPanel = ed._panels.filter(func(x: Control) -> bool: return x is RoomPanel)[0]
	await tab(ed._panels.find(panel))
	var button_of := func() -> ColorPickerButton: return panel.find_children("*", "ColorPickerButton", true, false)[0]
	button_of.call().popup_closed.emit()
	await frames()
	eq("G3-10", "the window for the colour closed again: no step, nothing to save", [ed.p.can_undo(), ed.p.unsaved(), ed.p.at(RoomBook.SKY, [room])], [false, false, null])
	button_of.call().color = Color("#204060")
	button_of.call().popup_closed.emit()
	await frames()
	eq("G3-10", "another colour: one step, and the room has it", [ed.p._undo.size(), v.back.color.to_html(false)], [1, "204060"])
	button_of.call().popup_closed.emit()
	await frames()
	eq("G3-10", "... and closed once more: no further one", ed.p._undo.size(), 1)
	await undo_all()


## main.gd _populate_spawns asks for it at every kind of entity, but only an encounter can be a strong one, and only a room
## with `encounter` gets one.
func strong_encounters() -> void:
	const TITLE := "Only in strong encounters"
	var panel: EntityPanel = ed._panels[1]
	var box := func() -> CheckBox:
		var at := panel._box.get_children().find_custom(func(c: Node) -> bool: return c is Label and c.text == TITLE)
		return panel._box.get_child(at + 1) as CheckBox if at >= 0 else null
	for room: Array in [["_EastA_22", true], ["_PalcA_3", false]]:
		ed.open_room(room[0])
		await tab(1)
		eq("G7-01", "(%s is a room for encounters: %s)" % room, RoomBook.number(ed.p.data(RoomBook.ROOMS).rooms[room[0]], "encounter") != 0, room[1])
		for kind: String in ["Bot_A", "StalA", "IrKnA", "WizaA"]:
			panel._place(panel._objs.find(kind))
			await click(px(Vector2(200, 184)))
			eq("G7-01", "%s in %s: that it is for strong encounters only can be %s" % [kind, room[0], "set" if room[1] else "set nowhere"], [v.sel.size(), box.call() != null], [1, room[1]])
			if box.call() != null:
				box.call().button_pressed = true
				await frames()
				var row: Dictionary = panel._now()
				eq("G7-01", "... set as at the original's", [row.get("strong"), "_Strong_Encounter" in row.extras], [true, true])
				box.call().button_pressed = false
				await frames()
				eq("G7-01", "... and taken away", panel._now().has("strong"), false)
	# a row that has it in a room that is for encounters no more
	ed.open_room("_EastA_22")
	await tab(1)
	var rows := RoomBook.rows(ed.p, "_EastA_22")
	v.sel.assign([range(rows.size()).filter(func(i: int) -> bool: return rows[i].get("strong", false))[0]])
	panel.refresh()
	eq("G7-01", "one of the original's has it", [box.call() != null and box.call().button_pressed], [true])
	ed.p.put(RoomBook.ROOMS, ["rooms", "_EastA_22", "encounter"], 0)
	await frames()
	eq("G7-01", "the room is not for encounters any more: it can still be taken away there", box.call() != null and box.call().button_pressed, true)
	v.sel.assign([range(rows.size()).filter(func(i: int) -> bool: return not rows[i].has("strong"))[0]])
	panel.refresh()
	eq("G7-01", "... and at the others not set", box.call(), null)
	await undo_all()
	await frames()
	eq("G7-01", "... which they show at once when the room is one again", box.call() != null, true)
