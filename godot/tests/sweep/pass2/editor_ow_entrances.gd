extends "res://tests/sweep/pass2/editor_ow_view.gd"
## The overworld page, tab "Entrances" (OWPanels.Entrances): entrances, boulders, docks and the River Devil, chosen, moved
## and changed with the mouse. The other tabs: editor_ow_areas.gd, the links and the game: editor_ow_links.gd.

const WAYS := "WAYS"
const RAURU_BOULDER := Vector2i(87, 96)
const CAVES := Vector2i(95, 85)                # one to _WestA_7
const NEW := Vector2i(80, 91)                  # forest, with forest around it
var side                                       # the one in front


func run() -> void:
	await open_page()
	await turn_to("Entrances")
	side = world.entrances
	await choosing_one()
	await no_drawing()
	await dragging()
	await let_go_in_between()
	await settings()
	await a_town()
	await a_new_one()
	await not_seen()
	await other_things()
	await lines_and_clicks()
	await whose_tile()
	await of_the_story()
	await no_way_on()
	await no_way_on_from_three()
	await blue_stays()
	await middle_button()
	await done()


# ------------------------------------------------------------------ helpers
func open_page() -> void:
	await fresh()
	world = ed.pages.get("overworld")
	v = world.view
	await press(KEY_O)
	await frames(3)


## A click on a tab of the page
func turn_to(title: String) -> void:
	var bar: TabBar = world.tabs.get_tab_bar()
	for i in bar.tab_count:
		if bar.get_tab_title(i) == title:
			await click(bar.global_position + bar.get_tab_rect(i).get_center())
			eq(WAYS, "the tab %s is in front" % title, str(world.tabs.get_current_tab_control().name), title)
			return
	eq(WAYS, "there is a tab " + title, false, true)


## All that can be read in the tab in front
func reads() -> String:
	var out := PackedStringArray()
	for c: Control in world.tabs.get_current_tab_control().find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and (c is Label or c is Button):
			out.append(c.text)
	return "\n".join(out)


func here(c: Vector2i) -> Array:
	return OWBook.entrances(ed.p).filter(func(e: Dictionary) -> bool: return e.cell == c)


func rooms_at(c: Vector2i) -> Array:
	return here(c).map(func(e: Dictionary) -> String: return e.room)


## The left button goes down on a tile and moves to another one, without letting go
func hold(from: Vector2i, to: Vector2i) -> void:
	v.look_at_cell((from + to) / 2)
	move(there(from))
	button(there(from), true)
	for i in 4:
		move(v.global_position + v.px(Vector2(from).lerp(to, (i + 1) / 4.0) + Vector2(0.5, 0.5)))
	await frames()


func release(at: Vector2i) -> void:
	button(there(at), false)
	await frames()


func undo_all() -> void:
	while ed.p.can_undo():
		await press(KEY_Z, true)
	ed.p._redo.clear()


# ------------------------------------------------------------------ 1. choosing and moving
func choosing_one() -> void:
	eq(WAYS, "the entrance to the room that was open is chosen", side.chosen().get("room"), "_WestA_00")
	await click(there(NEW))
	eq(WAYS, "a click beside it: nothing is chosen, and it says what one can do", ["Click an entrance" in reads(), side.chosen()], [true, {}])
	await click(there(CAVES))
	eq(WAYS, "a click chooses an entrance, its room is named", [side.chosen().get("room"), ed.room_title("_WestA_7") in reads()], ["_WestA_7", true])
	await click(there(RAURU))
	eq(WAYS, "a town has two on its tile, both are named", [ed.room_title("_TownA_1") in reads(), ed.room_title("_TownA_2") in reads()], [true, true])
	eq(WAYS, "... with the ways by which he gets in, and which one is chosen is blue", blue()[0], ed.room_title("_TownA_1") + "  → ↓")
	var there_yet := []
	var other: Button = side.fields["thing%d" % one("_TownA_2").id]
	other.pressed.connect(func() -> void: there_yet.append(other.is_inside_tree()))
	await push(ed.room_title("_TownA_2") + "  ← ↑")
	eq(WAYS, "... a button is built anew only when it is done with its signal", [there_yet, is_instance_valid(other)], [[true], false])
	eq(WAYS, "... the other one by its button", [side.chosen().room, blue()[0]], ["_TownA_2", ed.room_title("_TownA_2") + "  ← ↑"])
	await click(there(RAURU))
	eq(WAYS, "a second click on the tile leaves it", side.chosen().room, "_TownA_2")
	for t: Array in [[RAURU_BOULDER, "boulder", "Boulder"], [Vector2i(141, 138), "monster", "River Devil"], [Vector2i(101, 116), "dock", "Dock of the raft"]]:
		await click(there(t[0]))
		eq(WAYS, "a click chooses %s" % t[2], [side.chosen().get("kind"), t[2] in reads()], [t[1], true])
	await click(there(CAVES))
	eq(WAYS, "nothing of all this is a change", steps(), 0)
	button(there(CAVES), true)
	button(there(CAVES), false)
	button(there(CAVES), true, MOUSE_BUTTON_LEFT, true)
	button(there(CAVES), false)
	await frames()
	eq(WAYS, "a double click opens the room", [world.visible, ed.view.room], [false, "_WestA_7"])
	await press(KEY_O)
	eq(WAYS, "... and O comes back, with its entrance chosen", [world.visible, side.chosen().get("room")], [true, "_WestA_7"])


## With this tab in front nothing is drawn, whatever was in the hand in the tab "Ground".
func no_drawing() -> void:
	await turn_to("Ground")
	await push("Road")
	await press(KEY_S)
	await drag(there(Vector2i(70, 91)), there(Vector2i(72, 93)))
	await turn_to("Entrances")
	var was := layers_now()
	await click(there(NEW))
	for k: Array in [[KEY_DELETE, false], [KEY_A, true], [KEY_X, true], [KEY_C, true], [KEY_B, false], [KEY_E, false], [KEY_G, false], [KEY_R, false], [KEY_I, false], [KEY_S, false]]:
		await press(k[0], k[1])
		await click(there(NEW))
		await click(there(NEW), MOUSE_BUTTON_RIGHT)
	await choose("Edit", "Select everything")
	eq(WAYS, "a menu for tiles says where they are drawn", ed._status.text, "Tiles are chosen and copied in the tab Ground.")
	await choose("Edit", "Delete")
	eq(WAYS, "nothing is drawn, copied or emptied", [since(was), since(was, OWBook.WALLS), steps(), v._box, v.brush.tiles], [{}, {}, 0, Rect2i(), [[OWBook.PICTURE, 0xF0, 0]]])
	var pan := v.pan
	await drag(there(NEW), there(NEW + Vector2i(3, 0)))
	eq(WAYS, "the left button moves the map where nothing stands", v.pan - pan, Vector2(3 * 16 * v.zoom, 0))
	await turn_to("Ground")
	await push("Draw")
	await click(there(Vector2i(10, 10)))
	eq(WAYS, "in the tab Ground it draws again", [since(was), steps()], [{Vector2i(10, 10): 1 + 0xF0}, 1])
	await undo_all()
	await turn_to("Entrances")


func dragging() -> void:
	v.look_at_cell(CAVES)
	await click(there(CAVES))
	button(there(CAVES), true)
	move(there(CAVES) + Vector2(5, 3))
	button(there(CAVES) + Vector2(5, 3), false)
	await frames()
	eq(WAYS, "a shaking hand: a click", [steps(), rooms_at(CAVES)], [0, ["_WestA_7"]])
	await hold(CAVES, CAVES + Vector2i(3, 2))
	const IN_THE_MOUNTAINS := " Link cannot walk away from where he comes out: there are walls on all sides."
	eq(WAYS, "while it is held the line says what letting go would do", ed._status.text, "Let go: the entrance to %s goes to 98, 87." % ed.room_title("_WestA_7") + IN_THE_MOUNTAINS)
	eq(WAYS, "... and nothing has changed yet", steps(), 0)
	await release(CAVES + Vector2i(3, 2))
	eq(WAYS, "moved, in one step", [rooms_at(CAVES), rooms_at(CAVES + Vector2i(3, 2)), steps()], [[], ["_WestA_7"], 1])
	eq(WAYS, "... it is still the one that is chosen, the map shows it there, and it is said", [side.chosen().cell, off_screen(), ed._status.text],
		[CAVES + Vector2i(3, 2), [], "The entrance to %s is at 98, 87 now." % ed.room_title("_WestA_7") + IN_THE_MOUNTAINS])
	await press(KEY_Z, true)
	eq(WAYS, "taken back", [rooms_at(CAVES), side.chosen().get("cell")], [["_WestA_7"], CAVES])
	await press(KEY_Z, true)
	# a town, with its two ends
	await hold(RAURU, NEW)
	eq(WAYS, "a town: both ends", ed._status.text, "Let go: the entrances to %s and %s go to 80, 91." % [ed.room_title("_TownA_1"), ed.room_title("_TownA_2")])
	await release(NEW)
	eq(WAYS, "... are moved together", [rooms_at(RAURU), rooms_at(NEW), steps(), off_screen()], [[], ["_TownA_1", "_TownA_2"], 1, []])
	await press(KEY_Z, true)
	# one that is not seen lets the water for the boots be
	var dry := Vector2i(195, 95)
	var wet := Vector2i(196, 102)
	v.look_at_cell(dry)
	await click(there(dry))
	await hold(dry, wet)
	eq(WAYS, "onto water for the boots: that Link needs them is said while it is held", ed._status.text, "Let go: the entrance to %s goes to 196, 102. Link gets there only with the boots." % ed.room_title("_MazIs_3"))
	await release(wet)
	eq(WAYS, "... and afterwards", [OWBook.tables(ed.p).boots.has(wet), ed._status.text], [true, "The entrance to %s is at 196, 102 now. Link gets there only with the boots now." % ed.room_title("_MazIs_3")])
	var beside: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(d: Vector2i) -> bool: return OWBook.tables(ed.p).boots.has(wet + d))
	await hold(wet, wet + beside[0])
	eq(WAYS, "... from there within the water nothing is different", ["Let go: " in ed._status.text, "boots" in ed._status.text], [true, false])
	await press(KEY_ESCAPE)
	await release(wet)
	await undo_all()
	v.look_at_cell(CAVES)
	await click(there(CAVES))
	# not there
	await hold(CAVES, RAURU)
	eq(WAYS, "not on a town, and why", ed._status.text, "There is an entrance already, from all sides. Let go here and nothing is changed.")
	await release(RAURU)
	eq(WAYS, "... let go there: nothing is changed", [rooms_at(CAVES), rooms_at(RAURU), steps()], [["_WestA_7"], ["_TownA_1", "_TownA_2"], 0])
	await hold(CAVES, CAVES + Vector2i(2, 0))
	move(there(CAVES))
	await frames()
	eq(WAYS, "back on its own tile", ed._status.text, "Let go here and nothing is changed.")
	await release(CAVES)
	eq(WAYS, "... no step, and the line does not speak of letting go any more", [steps(), ed._status.text], [0, ""])


## Nothing is left half done when something comes in between
func let_go_in_between() -> void:
	var to := CAVES + Vector2i(3, 2)
	await hold(CAVES, to)
	await press(KEY_ESCAPE)
	eq(WAYS, "Esc: nothing is changed", [ed._status.text, world.visible], ["Nothing is changed.", true])
	await release(to)
	eq(WAYS, "... also when the button is let go then", [steps(), rooms_at(CAVES), v._drag], [0, ["_WestA_7"], ""])
	for k: Array in [[KEY_F5, false], [KEY_O, false], [KEY_M, false], [KEY_S, true]]:
		await hold(CAVES, to)
		await press(k[0], k[1])
		button(there(to), false)
		await frames()
		eq(WAYS, "%s in the middle of it: it stays where it was" % OS.get_keycode_string(k[0]), [steps(), rooms_at(CAVES), v._drag, ed.p._depth], [0, ["_WestA_7"], "", 0])
		v.no_pick()
		if not world.visible:
			await press(KEY_O)
	await hold(CAVES, to)
	await press(KEY_Z, true)
	await release(to)
	eq(WAYS, "Ctrl+Z waits until it is done", [steps(), rooms_at(to)], [1, ["_WestA_7"]])
	await press(KEY_Z, true)
	for way: String in ["focus", "lost"]:
		await hold(CAVES, to)
		if way == "focus":
			world.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		else:                                  # let go outside the window
			var e := InputEventMouseMotion.new()
			e.position = there(to)
			e.global_position = e.position
			get_root().push_input(e)
		button(there(to), false)
		await frames()
		eq(WAYS, "%s: it stays where it was" % way, [steps(), rooms_at(CAVES), v._drag], [0, ["_WestA_7"], ""])
	await hold(CAVES, to)
	await click(there(to), MOUSE_BUTTON_WHEEL_UP)
	eq(WAYS, "the wheel while it is held: larger, and it is still held", v._drag, "hand")
	await press(KEY_ESCAPE)
	button(there(to), false)
	# with Shift the map goes to the side: the tile under the mouse is another one
	for arrow: bool in [false, true]:
		v.zoom_to(1.0)
		v.look_at_cell(CAVES)
		await click(there(CAVES))
		var from: Vector2 = v.global_position + side.arrows()[0].at if arrow else there(CAVES)
		move(from)
		button(from, true)
		var off := v.on_map(v._now) - Vector2(CAVES)            # so far from its tile an arrow is grabbed
		for i in 4:
			move(from + Vector2(3, 2) * 16 * (i + 1) / 4.0)
		for shift: bool in [true, false]:
			button(v.global_position + v._now, true, MOUSE_BUTTON_WHEEL_UP, false, shift)
			button(v.global_position + v._now, false, MOUSE_BUTTON_WHEEL_UP, false, shift)
			await frames()
		var now := Vector2i((v.on_map(v._now) - off + Vector2(0.5, 0.5)).floor())
		eq(WAYS, "the wheel%s: what is said is where the mouse is" % (" with an arrow" if arrow else ""), [v.zoom, now == CAVES + Vector2i(3, 2), " %d, %d" % [now.x, now.y] in ed._status.text], [2.0, false, true])
		button(v.global_position + v._now, false)
		await frames()
		eq(WAYS, "... and where it is put", [one("_WestA_7").cell + one("_WestA_7").lands[0].by, steps()], [now, 1])
		await undo_all()
	v.zoom_to(2.0)
	ed.p.save()

# ------------------------------------------------------------------ 2. its settings
## Chooses an entry of a list, by its text
func pick_from(o: OptionButton, text: String) -> void:
	for i in o.item_count:
		if o.get_item_text(i) == text:
			o.select(i)
			o.item_selected.emit(i)
			await frames()
			return
	eq(WAYS, "the list has %s" % text, range(o.item_count).map(func(i: int) -> String: return o.get_item_text(i)), text)


## The same as a person does it: the list is opened, and closed by Enter
func open_and_pick(o: OptionButton, text: String) -> void:
	o.show_popup()
	await frames()
	for i in o.item_count:
		if o.get_item_text(i) == text:
			o.get_popup().set_focused_item(i)
	await press(KEY_ENTER)


func shown_in(o: OptionButton) -> String:
	return o.get_item_text(o.selected) if o.selected >= 0 else ""


func one(room: String) -> Dictionary:
	var all := OWBook.entrances(ed.p).filter(func(e: Dictionary) -> bool: return e.room == room)
	return all[0] if not all.is_empty() else {}


## No numbers of doors and no names of fields: nobody should have to know them.
func plain() -> bool:
	var codes := RegEx.create_from_string("_Access|_Info|_RmName|\\bFF\\b|0x|\\b[0-9A-F]{2}[+-][0-9A-F]{2}")
	return codes.search(reads()) == null


func settings() -> void:
	await click(there(CAVES))
	eq(WAYS, "by which door he comes in, from each side", range(4).map(func(i: int) -> String: return shown_in(side.fields["in%d" % i])), ["by the right edge", "by the right edge", "by the right edge", "by the right edge"])
	eq(WAYS, "... to choose from: the doors of this room", range(3).map(func(i: int) -> String: return side.fields.in0.get_item_text(i)), ["by the left edge", "by the right edge", "not from there"])
	eq(WAYS, "where he stands when he leaves", shown_in(side.fields["out_WestA_710"]), "here, looks down")
	eq(WAYS, "nothing of all this is a number of a door", plain(), true)
	await pick_from(side.fields.in0, "not from there")
	eq(WAYS, "not from the left: one step", [one("_WestA_7").doors, steps()], [["", "_WestA_710", "_WestA_710", "_WestA_710"], 1])
	eq(WAYS, "... and the list shows it", shown_in(side.fields.in0), "not from there")
	await pick_from(side.fields.in1, "by the left edge")
	eq(WAYS, "another door", one("_WestA_7").doors, ["", "_WestA_720", "_WestA_710", "_WestA_710"])
	await undo_all()
	eq(WAYS, "taken back: the lists show that", shown_in(side.fields.in0), "by the right edge")
	await open_and_pick(side.fields.in0, "not from there")
	eq(WAYS, "the same with the list open and the key Enter", [one("_WestA_7").doors[0], steps(), shown_in(side.fields.in0)], ["", 1, "not from there"])
	await undo_all()
	# where he comes out
	var other := OWBook.comes_out(ed.p, "_WestA_7").get("_WestA_720", NEW) as Vector2i
	eq(WAYS, "a door that has its place at another entrance says where", shown_in(side.fields["out_WestA_720"]), "at %d, %d" % [other.x, other.y])
	await pick_from(side.fields["out_WestA_720"], "here, looks up")
	eq(WAYS, "now it is here, in one step, and nowhere else", [OWBook.comes_out(ed.p, "_WestA_7")["_WestA_720"], steps(), Array(OWBook.faults(ed.p))], [CAVES, 1, []])
	await pick_from(side.fields["out_WestA_720"], "here, looks right")
	eq(WAYS, "he looks somewhere else", one("_WestA_7").lands.map(func(l: Dictionary) -> int: return l.dir), [4, 1])
	await pick_from(side.fields["out_WestA_720"], "not here")
	eq(WAYS, "not here: then he would be near the North Castle, which is said", shown_in(side.fields["out_WestA_720"]), "near the North Castle")
	await undo_all()
	# the arrow
	v.look_at_cell(CAVES)
	await click(there(CAVES))
	var arrow: Dictionary = side.arrows()[0]
	eq(WAYS, "an arrow on the map for it, below the cave", [side.arrows().size(), arrow.way, v.cell(arrow.at)], [1, Vector2.DOWN, CAVES + Vector2i(0, 1)])
	var from: Vector2 = v.global_position + arrow.at
	var by := Vector2(0, 2 * 16 * v.zoom)
	move(from)
	button(from, true)
	for i in 4:
		move(from + by * (i + 1) / 4.0)
	await frames()
	eq(WAYS, "held: the line says where he would stand", ed._status.text, "Let go: he stands at 95, 87 when he leaves by the right edge." + ("" if OWBook._stands(OWBook.tables(ed.p), CAVES + Vector2i(0, 2)) else " That is in a wall."))
	await press(KEY_ESCAPE)
	button(from + by, false)
	await frames()
	eq(WAYS, "Esc: as it was", [steps(), one("_WestA_7").lands[0].by], [0, Vector2i.ZERO])
	await drag(from, from + by)
	eq(WAYS, "let go: he comes out two tiles below it, one step", [one("_WestA_7").lands[0], steps(), one("_WestA_7").cell], [{"door": "_WestA_710", "dir": 4, "by": Vector2i(0, 2)}, 1, CAVES])
	eq(WAYS, "... the arrow is there", v.cell(side.arrows()[0].at), CAVES + Vector2i(0, 3))
	eq(WAYS, "... and the list says that it is not here", [shown_in(side.fields["out_WestA_710"]), side.fields["out_WestA_720"].get_item_text(1)], ["at 95, 87, looks down", "here, looks right"])
	await undo_all()
	# open, falls, picture
	await click(await at_mid(side.fields.open))
	eq(WAYS, "shut", [one("_WestA_7").open, steps(), "nothing in the game opens it" in reads()], [false, 1, true])
	await click(await at_mid(side.fields.falls))
	eq(WAYS, "a pit", [one("_WestA_7").falls, steps()], [OWBook.DOWN, 2])
	eq(WAYS, "its picture is a cave", v._is_covered(CAVES), true)
	await click(await at_mid(side.fields.hidden))
	eq(WAYS, "not seen", [OWBook.is_hidden(ed.p, one("_WestA_7").gid), steps(), side.fields.hidden.button_pressed, off_screen()], [true, 3, true, []])
	await undo_all()
	eq(WAYS, "all taken back", [one("_WestA_7").open, one("_WestA_7").falls, side.fields.open.button_pressed], [true, 0, true])
	# another room
	await push("Another room...")
	eq(WAYS, "a list with all rooms, at this one", [ed.chooser.visible, ed.chooser._shown[ed.chooser.list.get_selected_items()[0]]], [true, "_WestA_7"])
	ed.chooser.list.select(ed.chooser._shown.find("_WestA_29"))
	ed.chooser._done()
	await frames()
	eq(WAYS, "it leads there now, with the doors of that room", [here(CAVES)[0].room, here(CAVES)[0].doors.all(func(d: String) -> bool: return d.begins_with("_WestA_29")), steps()], ["_WestA_29", true, 1])
	await undo_all()
	await push("Open the room")
	eq(WAYS, "the room itself", [world.visible, ed.view.room], [false, "_WestA_7"])
	await press(KEY_O)
	await click(there(CAVES))
	await press(KEY_DELETE)
	eq(WAYS, "Del takes it away", [here(CAVES), steps(), "taken away" in ed._status.text, side.chosen(), off_screen()], [[], 1, true, {}, []])
	await undo_all()
	await click(there(Vector2i(101, 116)))
	await press(KEY_DELETE)
	eq(WAYS, "a dock is not taken away, which is said", [steps(), "not taken away" in ed._status.text], [0, true])


## A town: two entrances on one tile, and a name for the story
func a_town() -> void:
	v.look_at_cell(RAURU)
	await click(there(RAURU))
	eq(WAYS, "it says that the story needs it", "This is Rauru for the story" in reads(), true)
	eq(WAYS, "the sides of the other end are not to be had here", [side.fields.has("in0"), side.fields.has("in1"), "in to " + ed.room_title("_TownA_2") in reads()], [true, false, true])
	await push("Take away")
	eq(WAYS, "taken away only after a question", [ed._ask.visible, "Rauru" in ed._ask.dialog_text, steps()], [true, true, 0])
	ed._ask.hide()
	await click(there(NORTH))
	eq(WAYS, "of two that say the same the last one counts, the others are only out", reads().count("only out"), 1)
	# a new Rauru
	OWBook.drop_entrance(ed.p, one("_TownA_1"))
	await frames()
	await click(there(CAVES))
	eq(WAYS, "the story misses it: it can be said of another one", range(side.fields.story.item_count).map(func(i: int) -> String: return side.fields.story.get_item_text(i)), ["no place of the story", "this is Rauru"])
	await pick_from(side.fields.story, "this is Rauru")
	eq(WAYS, "it is Rauru now", [OWBook.tables(ed.p).places.get("_Rauru01"), steps(), "This is Rauru for the story" in reads()], [CAVES, 2, true])
	await undo_all()

# ------------------------------------------------------------------ 3. a new one
## Chooses a room in the window that asks for one, "" = a new room
func answer(room: String) -> void:
	eq(WAYS, "it asks where the entrance leads", [ed.chooser.visible, ed.chooser.title], [true, "Where does it lead?"])
	ed.chooser.list.select(ed.chooser._shown.find(room))
	ed.chooser._done()
	await frames()


func a_new_one() -> void:
	await push("New entrance")
	eq(WAYS, "it asks for a tile", ed._status.text, "Click the tile for the new entrance. Esc stops.")
	await press(KEY_ESCAPE)
	eq(WAYS, "Esc: not now", [v.pick.is_valid(), world.visible, ed._status.text], [false, true, "Nothing was chosen."])
	await push("New entrance")
	await click(there(NEW))
	await answer("")
	var e: Dictionary = here(NEW)[0] if not here(NEW).is_empty() else {}
	var room := str(e.get("room"))
	eq(WAYS, "a cave with a room of its own, in one step", [here(NEW).size(), RoomBook.is_new(ed.p, room), steps()], [1, true, 1])
	eq(WAYS, "... for both directions, on its tile", [e.doors, e.lands.map(func(l: Dictionary) -> String: return l.door), e.open], [[room + "20", room + "10", room + "20", room + "10"], [room + "20", room + "10"], true])
	eq(WAYS, "... its doors lead back to the map", RoomBook.exits(ed.p, room).map(func(x: Dictionary) -> String: return str(x.goto)), ["OW", "OW"])
	eq(WAYS, "it is chosen, and seen on the map", [side.chosen().get("room"), v._is_covered(NEW), off_screen()], [room, true, []])
	eq(WAYS, "it is said by which doors he comes out", ed._status.text, "The room %s is made. The entrance to %s is made. Link comes out here by the left edge and the right edge." % [room, room])
	eq(WAYS, "nothing is wrong with it", Array(OWBook.faults(ed.p)), [])
	await press(KEY_Z, true)
	eq(WAYS, "one Ctrl+Z: neither cave nor room", [here(NEW), RoomBook.exists(ed.p, room), side.chosen(), ed.p.unsaved()], [[], false, {}, false])
	# one that is there already, all doors of which have their place elsewhere
	await push("New entrance")
	await click(there(NEW))
	await answer("_PalcA_1")
	eq(WAYS, "a room without a door to the map: he gets in", [here(NEW)[0].room, here(NEW)[0].lands, "comes out somewhere else" in ed._status.text, "Link does not come out here" in reads()], ["_PalcA_1", [], true, true])
	await undo_all()
	# where something stands
	await push("New entrance")
	await click(there(RAURU))
	eq(WAYS, "not onto a town: it says why and goes on asking", [ed._status.text, v.pick.is_valid(), ed.chooser.visible], ["There is an entrance already, from all sides. Click another tile.", true, false])
	v.look_at_cell(CAVES)
	await click(there(CAVES))
	eq(WAYS, "on a cave: an offer to share its sides", [ed._ask.visible, "comes from the right and from below" in ed._ask.dialog_text, steps()], [true, true, 0])
	ed._ask.hide()
	ed._ask.confirmed.emit()
	await frames()
	await answer("")
	eq(WAYS, "... each has two of them, in one step", [here(CAVES).map(func(x: Dictionary) -> Array: return x.doors.map(func(d: String) -> bool: return d != "")), steps()], [[[true, false, true, false], [false, true, false, true]], 1])
	eq(WAYS, "... both on the tile to be chosen, and nothing is wrong", [reads().count("→ ↓"), reads().count("← ↑"), Array(OWBook.faults(ed.p))], [1, 1, []])
	await undo_all()
	var boulder := Vector2i(0, 0)
	for x: Dictionary in OWBook.things(ed.p):
		if x.kind == "boulder" and x.info in ["", "0"] and v.things_at(x.cell).size() == 1:
			boulder = x.cell
	v.look_at_cell(boulder)
	await push("New entrance")
	await click(there(boulder))
	await answer("")
	eq(WAYS, "below a boulder: one that is not seen", [here(boulder).size(), OWBook.is_hidden(ed.p, here(boulder)[0].gid), "below a boulder" in reads()], [1, true, true])
	await click(await at_mid(side.fields.values().filter(func(b: Control) -> bool: return b is Button and b.icon != null)[0]))
	eq(WAYS, "... which cannot be seen: it says why, and \"Not seen\" stays blue", [steps(), "There is a boulder already." in ed._status.text, side.fields.hidden.button_pressed], [1, true, true])
	await undo_all()
	# on water for the boots
	var wet: Vector2i = OWBook.tables(ed.p).boots.keys()[0]
	v.look_at_cell(wet)
	await push("New entrance")
	await click(there(wet))
	await answer("")
	eq(WAYS, "a cave takes the water for the boots away, and that is said", [OWBook.tables(ed.p).boots.has(wet), "The water for the boots on this tile is gone" in ed._status.text], [false, true])
	await undo_all()


## What the shuffle of items needs is not there in an ordinary game, and most entrances are not seen in any.
func not_seen() -> void:
	v.look_at_cell(Vector2i(101, 105))
	await click(there(Vector2i(101, 105)))
	eq(WAYS, "for the shuffle only: a mountain else", "In an ordinary game a mountain stands here" in reads(), true)
	eq(WAYS, "... and under the mouse", v._get_tooltip(v.px(Vector2(101.5, 105.5))), "The entrance to %s, for the shuffle of items only" % ed.room_title("_WestA_5C"))
	v.look_at_cell(HIDDEN)
	await frames()
	eq(WAYS, "one that is not seen says so under the mouse", v._get_tooltip(v.px(Vector2(HIDDEN) + Vector2(0.5, 0.5))), v._sentence(v.words_at(HIDDEN)) + ". It is not seen in the game")
	eq(WAYS, "... a cave does not", "not seen" in v._get_tooltip(v.px(Vector2(CAVES) + Vector2(0.5, 0.5))), false)
	for z: float in [0.125, 1.0, 2.0]:         # all of it is drawn
		v.zoom_to(z)
		await frames()
	v.zoom_to(2.0)


## A dock that leaves the row of the other one, the boulders of the circle
func other_things() -> void:
	var dock := Vector2i(101, 116)
	v.look_at_cell(dock)
	await click(there(dock))
	var other: Dictionary = side._other_dock(side.chosen())
	eq(WAYS, "a dock says where the raft goes", "goes to the dock at %d, %d and back" % [other.cell.x, other.cell.y] in reads(), true)
	await hold(dock, dock + Vector2i(0, 2))
	eq(WAYS, "moved out of its row: the line says that the raft would not go", "The raft does not go then" in ed._status.text, true)
	await release(dock + Vector2i(0, 2))
	eq(WAYS, "... it is moved, in one step", [side.chosen().cell, steps(), "The raft does not go then" in reads()], [dock + Vector2i(0, 2), 1, true])
	await undo_all()
	var one_of := Vector2i(62, 190)
	v.look_at_cell(one_of)
	await click(there(one_of))
	eq(WAYS, "a boulder of the circle", "Boulder 1 of the circle, which the story needs" in reads(), true)
	await hold(one_of, one_of + Vector2i(0, -2))
	await release(one_of + Vector2i(0, -2))
	eq(WAYS, "... is moved like all things", [side.chosen().cell, steps()], [one_of + Vector2i(0, -2), 1])
	await undo_all()
	await click(there(RAURU_BOULDER))
	await hold(RAURU_BOULDER, RAURU_BOULDER + Vector2i(1, -4))
	eq(WAYS, "the boulder near Rauru, with the entrance below it", "a boulder and the entrance to" in ed._status.text, true)
	await press(KEY_ESCAPE)
	button(there(RAURU_BOULDER), false)
	ed.p.save()


## What the line says is what is waited for, and what is waited for is said.
func lines_and_clicks() -> void:
	const ASKED := "Click the tile for the new entrance. Esc stops."
	v.look_at_cell(CAVES)
	await push("New entrance")
	await click(there(NEW))
	ed.chooser.hide()
	await frames()
	eq(WAYS, "Cancel in the list of rooms: nobody waits any more, and it is not said", [v.pick.is_valid(), ed._status.text], [false, ""])
	await push("New entrance")
	await click(there(CAVES))
	ed._ask.hide()
	await frames()
	eq(WAYS, "... so with no to the question", [v.pick.is_valid(), ed._status.text], [false, ""])
	OWBook.move_thing(ed.p, one("_WestA_7"), NEW)
	await frames()
	await push("New entrance")
	eq(WAYS, "it waits for a click", [v.pick.is_valid(), ed._status.text], [true, ASKED])
	await press(KEY_Z, true)
	eq(WAYS, "Ctrl+Z ends that, and it is said", [steps(), v.pick.is_valid(), ed._status.text], [0, false, "Nothing was chosen."])
	await click(there(NEW))
	eq(WAYS, "... the next click makes nothing", [here(NEW), ed.chooser.visible], [[], false])
	# "Go there" at a door that is not there any more
	var room := RoomBook.new_room(ed.p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	await frames()
	side.make(room + "20")
	await press(KEY_Z, true)
	eq(WAYS, "the door that was to come out there is taken back: nothing waits for it", [RoomBook.exists(ed.p, room), v.pick.is_valid()], [false, false])
	side._make_for(NEW, room + "20", side._cave())
	eq(WAYS, "... and nothing is made for it", [here(NEW), steps(), ed._status.text], [[], 0, "This door is not there any more."])


## Tiles that two entrances cannot share, or not at once
func whose_tile() -> void:
	var shuffle := Vector2i(101, 105)
	for c: Vector2i in [shuffle, RAURU_BOULDER]:
		v.look_at_cell(c)
		await push("New entrance")
		await click(there(c))
		eq(WAYS, "a tile for the shuffle of items is not shared: it says why and goes on asking", [ed._ask.visible, v.pick.is_valid(), ed._status.text],
			[false, true, "This tile is for the shuffle of items: in an ordinary game nobody gets in here. Click another tile."])
		await press(KEY_ESCAPE)
	eq(WAYS, "... nor by moving one there", OWBook.why_not(ed.p, one("_MazIs_3"), shuffle), "This tile is for the shuffle of items: in an ordinary game nobody gets in here.")
	var guest := OWBook.why_not(ed.p, one("_WestA_5C"), CAVES)
	eq(WAYS, "... nor the other way round", guest, "An entrance for the shuffle of items shuts the tile for others in an ordinary game.")
	# a map that has it all the same
	var e := one("_WestA_7")
	ed.p.begin("By hand")
	ed.p.put(OWBook.PATH, ["layers", e.layer, "objects", e.at, "x"], shuffle.x * 16)
	ed.p.put(OWBook.PATH, ["layers", e.layer, "objects", e.at, "y"], (shuffle.y + 1) * 16)
	ed.p.commit()
	await frames()
	side.choose(one("_WestA_7").id)
	await frames()
	eq(WAYS, "a map in which somebody did it: the words, the mouse and the picture say that it is shut", ["shuts this one as well. In an ordinary game a mountain stands here." in reads(),
		v._is_shuffled(shuffle), "for the shuffle of items only" in v._get_tooltip(v.px(Vector2(shuffle) + Vector2(0.5, 0.5))) or not v.get_rect().has_point(v.px(shuffle))], [true, true, true])
	await undo_all()
	eq(WAYS, "at the boulder near Rauru no mountain is drawn", v._is_shuffled(RAURU_BOULDER), false)
	# a room without doors
	v.look_at_cell(CAVES)
	var room := RoomBook.new_room(ed.p, "WestA", "_WestA_1", false, Vector2i(64, 32))
	RoomBook.put_exits(ed.p, room, [])
	await frames()
	var n := steps()
	await push("New entrance")
	await click(there(CAVES))
	ed._ask.hide()
	ed._ask.confirmed.emit()
	await frames()
	await answer(room)
	eq(WAYS, "a tile is not shared with a room without doors: nothing at all is changed", [steps() - n, here(CAVES).size(), one("_WestA_7").doors.has(""), ed._status.text],
		[0, 1, false, "Nothing is made: %s has no door yet. Make one in its tab Doors first." % ed.room_title(room)])
	await undo_all()
	# below the River Devil
	var devil := Vector2i(141, 138)
	v.look_at_cell(devil)
	await push("New entrance")
	await click(there(devil))
	await answer("")
	eq(WAYS, "below the River Devil: that he stands in the way is said, in the line and beside it", [here(devil).size(), ed._status.text.ends_with("The River Devil stands on it: he gets in when the flute has driven it away."),
		"The River Devil stands on it" in reads()], [1, true, true])
	await undo_all()


func of_the_story() -> void:
	var pit := Vector2i(62, 193)
	v.look_at_cell(pit)
	await click(there(pit))
	eq(WAYS, "the pit of the boulder circle: the story needs it, and it goes with boulder 1 only by hand", ["This is the pit of the boulder circle, which the story needs." in reads(), "three tiles below boulder 1" in reads()], [true, true])
	await press(KEY_DELETE)
	eq(WAYS, "... Del asks", [ed._ask.visible, "the pit of the boulder circle" in ed._ask.dialog_text, steps()], [true, true, 0])
	ed._ask.hide()
	await click(there(Vector2i(62, 190)))
	eq(WAYS, "... boulder 1 says the same of the pit", "Move the pit along" in reads(), true)
	# New Kasuto is shut until the hammer opens the tile, with everything on it
	var town := Vector2i(184, 149)
	var e: Dictionary = here(town)[0].duplicate(true)
	e.doors[1] = ""
	e.doors[3] = ""
	OWBook.put_entrance(ed.p, e)
	OWBook.new_entrance(ed.p, town, "_WestA_7", "_WestA_710")
	await frames()
	var its: Array = here(town).filter(func(x: Dictionary) -> bool: return x.room == "_WestA_7")
	side.choose(its[0].id if not its.is_empty() else 0)
	await frames()
	eq(WAYS, "a second one on the tile of New Kasuto: the hammer opens it too", [side.chosen().get("room"), side.chosen().get("open"), "nothing in the game opens it" in reads()], ["_WestA_7", false, false])
	await undo_all()
	# a dock whose other end is taken back
	var docks := [Vector2i(101, 116), Vector2i(129, 116)]
	var dock := func(i: int) -> Dictionary: return OWBook.things(ed.p).filter(func(x: Dictionary) -> bool: return x.kind == "dock" and x.cell.x == docks[i].x and x.route.begins_with("01"))[0]
	OWBook.move_thing(ed.p, dock.call(1), docks[1] + Vector2i(0, 2))
	side.choose(dock.call(0).id)
	await frames()
	eq(WAYS, "a dock: the raft does not go", "goes to the dock at 129, 118" in reads() and "does not go then" in reads(), true)
	await press(KEY_Z, true)
	eq(WAYS, "... the other one is back in its row: it goes, and that is what stands there", ["goes to the dock at 129, 116" in reads(), "does not go then" in reads()], [true, false])
	# a tunnel that loses its places outside, and has them again at home
	var tunnel := {}
	var far := OWView.NOWHERE
	for x: Dictionary in OWBook.entrances(ed.p):
		if tunnel.is_empty() and x.info == "0" and x.lands.size() == 2 and x.lands.all(func(l: Dictionary) -> bool: return l.by != Vector2i.ZERO) and here(x.cell).size() == 1:
			for c: Vector2i in cells_in(Rect2i(x.cell - Vector2i(12, 12), Vector2i(24, 24))):
				if tunnel.is_empty() and OWBook._stands(OWBook.tables(ed.p), c) and OWBook.why_not(ed.p, x, c) == "" and x.lands.any(func(l: Dictionary) -> bool: return not OWBook._stands(OWBook.tables(ed.p), c + l.by)):
					tunnel = x
					far = c
	v.look_at_cell(tunnel.cell)
	await click(there(tunnel.cell))
	await hold(tunnel.cell, far)
	await release(far)
	eq(WAYS, "a tunnel moved to where a wall is beside it: other places, and why", [side.chosen().cell, "Where he comes out has changed as well: there is a wall." in ed._status.text], [far, true])
	await hold(far, tunnel.cell)
	await release(tunnel.cell)
	eq(WAYS, "... home again: its places too, and no wall is spoken of", [side.chosen().lands, "as in the original again" in ed._status.text, "wall" in ed._status.text], [tunnel.lands, true, false])
	await undo_all()


## What the list of problems says of a place is said when something is put there.
func no_way_on() -> void:
	const FLUTE := "The flute cannot open it there: Link cannot stand two tiles above it."
	const STUCK := "Link cannot walk away from there: there are walls on all sides."
	const COMES_OUT := "Link cannot walk away from where he comes out: there are walls on all sides."
	const EYE := Vector2i(172, 171)
	const SEA := Vector2i(105, 116)
	for c: Array in [["G5-01", EYE, Vector2i(170, 171), FLUTE, FLUTE], ["G5-03", Vector2i(101, 116), SEA, STUCK, STUCK], ["G5-03", Vector2i(95, 85), Vector2i(108, 100), COMES_OUT, COMES_OUT]]:
		v.look_at_cell(c[1])
		await click(there(c[1]))
		await hold(c[1], c[2])
		eq(c[0], "%s held over %s: what would be wrong there is said" % [c[1], c[2]], [ed._status.text.begins_with("Let go: "), ed._status.text.count(c[3])], [true, 1])
		await release(c[2])
		eq(c[0], "... and when it is there", [ed._status.text.count(c[4]), steps(), OWBook.problems(ed.p).size()], [1, 1, 1])
		await hold(c[2], c[1])
		eq(c[0], "... on the way home not", c[3] in ed._status.text, false)
		await release(c[1])
		eq(c[0], "... nor there", [c[4] in ed._status.text, OWBook.problems(ed.p)], [false, []])
		await undo_all()
	# two tiles down, and the tile that it leaves is a wall: the two ends of the palace, both on it, say so themselves
	const DOWN := EYE + Vector2i(0, 2)
	for e: Dictionary in v.things_at(EYE):
		OWBook._put_wall(ed.p, [e.layer, e.at], 1)
	await frames()
	v.look_at_cell(EYE)
	await click(there(EYE))
	await hold(EYE, DOWN)
	eq("G5-01", "(two tiles below is a place for it, and two above that is its own old tile, which is shut as long as it lies there)",
		[ed._status.text.begins_with("Let go: "), OWBook.no_flute(OWBook.tables(ed.p), DOWN)], [true, true])
	eq("G5-01", "... what becomes of that tile is not known yet: nothing is said that may be wrong", FLUTE in ed._status.text, false)
	await release(DOWN)
	eq("G5-01", "... let go: the line says the same as the list of problems", [one("_PalcF_00").cell, FLUTE in ed._status.text], [DOWN, OWBook.problems(ed.p).any(func(f: Dictionary) -> bool: return "flute" in f.text)])
	await undo_all()
	# one with walls on all sides, of which he comes out somewhere else
	var odd := Vector2i(22, 116)
	v.look_at_cell(odd)
	await click(there(odd))
	await hold(odd, odd + Vector2i(8, 8))
	await release(odd + Vector2i(8, 8))
	await hold(odd + Vector2i(8, 8), odd)
	eq("G5-03", "_WestA_53 back on its tile: he comes out beside it, nothing is said", COMES_OUT in ed._status.text, false)
	await release(odd)
	eq("G5-03", "... nor when it is there", [one("_WestA_53").cell, COMES_OUT in ed._status.text], [odd, false])
	await undo_all()
	# the arrow, and a new one
	v.look_at_cell(CAVES)
	await click(there(CAVES))
	side._put_land(one("_WestA_7"), 0, odd)
	eq("G5-03", "a place to come out, beside the entrance", ed._status.text.ends_with(" " + STUCK), true)
	await undo_all()
	v.look_at_cell(SEA)
	await push("New entrance")
	await click(there(SEA))
	await answer("")
	eq("G5-03", "a new entrance in the sea", [here(SEA).size(), ed._status.text.ends_with(COMES_OUT)], [1, true])
	await undo_all()


## More than one tile, with walls around them all: three in the mountains
func no_way_on_from_three() -> void:
	const P := Vector2i(108, 100)
	const ONLY := "Link cannot walk away from %s: there are only 3 tiles he can walk on, with walls on all sides."
	OWBook.put_tiles(ed.p, OWBook.WALLS, {P: 0, P + Vector2i(1, 0): 0, P + Vector2i(1, 1): 0})
	await frames()
	v.look_at_cell(CAVES)
	await click(there(CAVES))
	side._put_land(one("_WestA_7"), 0, P)
	eq("E7", "a place to come out is put there: it is said, with how many tiles there are", [ed._status.text.ends_with(" " + ONLY % "there"), OWBook.problems(ed.p).size()], [true, 1])
	await press(KEY_Z, true)
	for only_out: bool in [false, true]:
		if only_out:
			var e := one("_WestA_7")
			e.doors = OWBook.NONE
			OWBook.put_entrance(ed.p, e)
			await frames()
		v.look_at_cell(CAVES)
		await click(there(CAVES))
		await hold(CAVES, P)
		eq("E7", "the cave itself%s, held over it: not known yet, so nothing" % (", by which he only comes out" if only_out else ""), [ed._status.text.begins_with("Let go: "), "walk away" in ed._status.text], [true, false])
		await release(P)
		eq("E7", "... let go: %s" % ("it is said" if only_out else "he can go in again, nothing is said"), [one("_WestA_7").cell, ed._status.text.ends_with(" " + ONLY % "where he comes out"), OWBook.problems(ed.p).size()], [P, only_out, int(only_out)])
		await press(KEY_Z, true)
	await undo_all()


## A click on what is chosen already changes nothing, also not the look of the button.
func blue_stays() -> void:
	v.look_at_cell(RAURU)
	await click(there(RAURU))
	var was := blue()
	eq("G6-05", "(two on a tile, one is chosen)", was[0], ed.room_title("_TownA_1") + "  → ↓")
	await push(was[0])
	eq("G6-05", "a click on the one that is chosen: it stays blue", [side.chosen().room, blue()], ["_TownA_1", was])
	v.look_at_cell(CAVES)
	await click(there(CAVES))
	var b: Button = side.fields["picture%d" % side.chosen().gid]
	await click(await at_mid(b))
	eq("G6-05", "... so its picture", [side.fields["picture%d" % side.chosen().gid].button_pressed, side.fields.hidden.button_pressed, steps()], [true, false, 0])
	await click(await at_mid(side.fields.hidden))
	await click(await at_mid(side.fields.hidden))
	eq("G6-05", "... and \"Not seen\"", [side.fields.hidden.button_pressed, steps()], [true, 1])
	await undo_all()


## The mouse moves with these buttons held
func move_with(at: Vector2, held: int) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	e.relative = Vector2(10, 0)
	e.button_mask = held
	get_root().push_input(e)


## A question that opens while the middle button is held gets its letting go.
func middle_button() -> void:
	v.look_at_cell(RAURU)
	await click(there(RAURU))
	var at := v.global_position + v.size / 2
	button(at, true, MOUSE_BUTTON_MIDDLE)
	var from := v.pan
	move_with(at + Vector2(10, 0), MOUSE_BUTTON_MASK_MIDDLE)
	eq("G6-04", "the middle button moves the map", [v._drag, v.pan - from], ["pan", Vector2(10, 0)])
	await press(KEY_DELETE)
	eq("G6-04", "(a question)", ed._ask.visible, true)
	ed._ask.hide()
	await frames()
	from = v.pan
	move_with(at + Vector2(30, 0), 0)
	move_with(at + Vector2(50, 0), 0)
	eq("G6-04", "let go while the question was there: the map stays where it is", [v._drag, v.pan - from], ["", Vector2.ZERO])
	button(at, true, MOUSE_BUTTON_MIDDLE)
	from = v.pan
	move_with(at + Vector2(-20, 0), MOUSE_BUTTON_MASK_MIDDLE)
	button(at + Vector2(-20, 0), false, MOUSE_BUTTON_MIDDLE)
	eq("G6-04", "the next time it moves it again", [v._drag, v.pan != from], ["", true])
	eq("G6-04", "nothing is changed", steps(), 0)
