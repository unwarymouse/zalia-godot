extends "res://tests/sweep/pass2/editor_map.gd"
## The parts of the editor together: what the review of stage 2 as a whole found


func run() -> void:
	await fresh()
	map = ed.pages.get("map")
	await connected_on_the_map()
	await connecting_ends()
	await one_only_arrives()
	await nobody_leaves_by_it()
	await no_lift()
	await the_line_at_the_bottom()
	await numbers_stay_open()
	await done()


func to_of(n: String) -> String:
	return str(RoomBook.find_exit(ed.p, n)[1].get("goto"))


func doors_tab() -> DoorPanel:
	return ed._panels.filter(func(x: Control) -> bool: return x is DoorPanel)[0]


func press_button(text: String) -> void:
	for b: Button in doors_tab().find_children("*", "Button", true, false):
		if b.text == text and b.is_visible_in_tree():
			await click(await at_mid(b))
			return
	eq("TOGETHER", "there is a button " + text, false, true)


func small_room() -> String:
	return RoomBook.new_room(ed.p, "PalcH", "_PalcA_3", false, Vector2i(64, 32))


## "By clicking" is over when the door was connected on the map instead: the next click is only a look.
func connected_on_the_map() -> void:
	var a := small_room()
	var b := small_room()
	var door := a + "10"
	ed.open_room(a)
	await tab(ed._panels.find(doors_tab()))
	await click(px(RoomBook.arrival(RoomBook.find_exit(ed.p, door)[1], ed.view._size, RoomBook.view_of(ed.p, ed.view.room)).get_center()))
	await press_button("By clicking")
	eq("TOGETHER", "a door waits for its other side", ed.connecting, door)
	await press(KEY_M)
	eq("TOGETHER", "... also while the map is open, one may go to the other room by it", ed.connecting, door)
	map.zoom = 1.5
	map._middle((Vector2(map.places[a].get_center()) + Vector2(map.places[b].get_center())) / 2)
	await frames()
	await drag(map.sheet.global_position + map.px(map.marks[door]), map.sheet.global_position + map.px(map.marks[b + "20"]))
	eq("TOGETHER", "connected on the map: it waits no more", [to_of(door), to_of(b + "20"), ed.connecting], [b + "20", door, ""])
	var steps := ed.p._undo.size()
	await twice(mid(b))
	await click(px(RoomBook.arrival(RoomBook.find_exit(ed.p, b + "10")[1], ed.view._size, RoomBook.view_of(ed.p, ed.view.room)).get_center()))
	eq("TOGETHER", "... and a look at another door changes nothing", [ed.view.sel_exit, to_of(door), to_of(b + "20"), ed.p._undo.size()], [b + "10", b + "20", door, steps])


func connecting_ends() -> void:
	ed.open_room("_WestA_3")
	await tab(ed._panels.find(doors_tab()))
	doors_tab().add(RoomBook.Way.DOOR)
	await frames()
	ed.connecting = ed.view.sel_exit
	await press(KEY_Z, true)
	eq("TOGETHER", "the door was taken back: nothing waits for its other side", [RoomBook.find_exit(ed.p, "_WestA_300").is_empty(), ed.connecting], [true, ""])
	var door := str(RoomBook.exits(ed.p, "_WestA_3")[0].name)
	for text: String in ["Overworld", "Nowhere"]:
		ed.view.sel_exit = door
		doors_tab().refresh()
		await press_button("By clicking")
		eq("TOGETHER", "it waits", ed.connecting, door)
		await press_button(text)
		eq("TOGETHER", "\"%s\" ends it" % text, ed.connecting, "")
	RoomBook.set_exit(ed.p, "_WestA_3", door, {"goto": "OW"})
	await frames()
	await press_button("By clicking")
	await press_button("Overworld")
	await frames()
	eq("TOGETHER", "it led there already: the tab no longer asks for a click", ["Go to the other room" in doors_tab()._what.text, door in doors_tab()._what.text], [false, true])
	await press_button("By clicking")
	var open: CheckBox = doors_tab().find_children("*", "CheckBox", true, false)[0]
	open.button_pressed = not open.button_pressed
	eq("TOGETHER", "what has nothing to do with the way does not", ed.connecting, door)
	doors_tab()._choose()
	ed.chooser.hide()
	ed.chooser._then.call("_WestA_420")
	eq("TOGETHER", "one chosen from the list ends it", [to_of(door), ed.connecting], ["_WestA_420", ""])


## The tab Doors, the list of problems and the map say the same of a way in from above.
func one_only_arrives() -> void:
	var a := small_room()
	var b := small_room()
	var p := ed.p
	var pit := RoomBook.new_exit(p, a, RoomBook.Way.FALL)
	RoomBook.put_exits(p, a, RoomBook.exits(p, a) + [pit])
	var above := RoomBook.new_exit(p, b, RoomBook.Way.FROM_ABOVE)
	RoomBook.put_exits(p, b, RoomBook.exits(p, b) + [above])
	eq("TOGETHER", "nobody arrives: that is no fault of a door by which nobody leaves",
		RoomBook.problems(p).filter(func(e: Array) -> bool: return above.name in e[1]), [])
	RoomBook.set_exit(p, a, pit.name, {"goto": above.name})
	ed.open_room(b)
	await tab(ed._panels.find(doors_tab()))
	ed.view.sel_exit = above.name
	doors_tab().refresh()
	eq("TOGETHER", "the tab does not say that it leads back", ["back" in doors_tab()._what.text, "only arrives here" in doors_tab()._what.text, "only arrives here" in doors_tab().leads(above)], [false, true, true])
	ed.follow(above.name)
	eq("TOGETHER", "\"Go there\" goes to where one comes from", [ed.view.room, ed.view.sel_exit], [a, pit.name])


## ... and of a door that is shut for good, such as the one in the middle of a copied room for encounters
func nobody_leaves_by_it() -> void:
	var p := ed.p
	var a := RoomBook.new_room(p, "WestA", "_WestA_27", true)
	var middle := a + "00"
	var said := func(door: String) -> Array: return RoomBook.problems(p).filter(func(e: Array) -> bool: return door in e[1])
	ed.open_room(a)
	await tab(ed._panels.find(doors_tab()))
	var say_all := func(door: String) -> Array:
		ed.view.sel_exit = door
		doors_tab().refresh()
		var at: int = doors_tab()._names.find(door)
		return [doors_tab()._list.get_item_text(at).get_slice("→", 1).strip_edges(), doors_tab()._what.text]
	eq("TOGETHER", "the tab: nobody leaves by it", say_all.call(middle), ["nowhere  (shut)", "%s: Door. It is shut: nobody leaves by it, Link can only arrive here." % middle])
	eq("TOGETHER", "... it is no problem", said.call(middle), [])
	await press(KEY_M)
	await frames()
	var label := func(door: String) -> Array: return map._place_labels().filter(func(w: Dictionary) -> bool: return w.door == door).map(func(w: Dictionary) -> String: return w.text)
	map.zoom = 1.5
	eq("TOGETHER", "the map: the same words, and not marked as a mistake", [map.leads(middle), label.call(middle)], ["The door of %s is shut: nobody leaves by it, Link can only arrive there." % a, ["shut"]])
	eq("TOGETHER", "... an edge that is open leads nowhere, everywhere", [map.leads(a + "10"), label.call(a + "10"), said.call(a + "10").size()], ["The right edge of %s leads nowhere." % a, ["nowhere"], 1])
	RoomBook.set_exit(p, a, middle, {"goto": "_WestA_310"})
	await frames()
	eq("TOGETHER", "one that would lead somewhere says both", [map.leads(middle), said.call(middle)], ["The door of %s would lead to the right edge of _WestA_3, but it is shut: nobody leaves by it, Link can only arrive there." % a, []])
	RoomBook.set_exit(p, a, middle, {"goto": "OW"})
	await frames()
	eq("TOGETHER", "... to the overworld too", map.leads(middle), "The door of %s would lead to the overworld, but it is shut: nobody leaves by it, Link can only arrive there." % a)
	p.undo()
	p.undo()
	RoomBook.set_exit(p, a, middle, {"open": 1})
	await frames()
	eq("TOGETHER", "opened: it leads nowhere, everywhere", [map.leads(middle), label.call(middle), said.call(middle).size()], ["The door of %s leads nowhere." % a, ["nowhere"], 1])
	await press(KEY_M)
	eq("TOGETHER", "... in the tab too", say_all.call(middle), ["nowhere", "%s: Door" % middle])


func no_lift() -> void:
	var a := small_room()
	var p := ed.p
	var down := RoomBook.new_exit(p, a, RoomBook.Way.LIFT_DOWN)
	RoomBook.put_exits(p, a, RoomBook.exits(p, a) + [down])
	var said := func(r: String) -> Array: return RoomBook.problems(p).filter(func(e: Array) -> bool: return e[0] == r and "belongs to a lift" in e[1]).map(func(e: Array) -> String: return e[1])
	eq("TOGETHER", "a lift door without a lift is named", said.call(a), ["the door %s belongs to a lift, but there is no lift in the room" % down.name])
	RoomBook.put_rows(p, a, RoomBook.rows(p, a) + [RoomBook.lift_for(RoomBook.map(p, a), down)])
	eq("TOGETHER", "... and not with one", said.call(a), [])
	RoomBook.put_rows(p, "_PalcA_4", RoomBook.rows(p, "_PalcA_4").filter(func(s: Dictionary) -> bool: return s.obj != "ElevA"))
	eq("TOGETHER", "the lift of a room of the original was taken away", said.call("_PalcA_4").size(), 1)
	p.undo()
	RoomBook.own_map(p, "_PalcA_4")
	RoomBook.put_rows(p, "_PalcA_4", RoomBook.rows(p, "_PalcA_4").filter(func(s: Dictionary) -> bool: return s.obj != "ElevA"))
	eq("TOGETHER", "... also when it has got a map of its own", [RoomBook.tile(p, "_PalcA_4") != p.own_at(RoomBook.ROOMS, ["rooms", "_PalcA_4", "tile"], ""), said.call("_PalcA_4").size()], [true, 1])
	eq("TOGETHER", "no other room is named", RoomBook.problems(p).filter(func(e: Array) -> bool: return "there is no lift" in e[1]).size(), 1)


func the_line_at_the_bottom() -> void:
	ed.open_room("_WestA_3")
	ed.play_here()
	await press(KEY_M)
	eq("TOGETHER", "the line no longer asks for a click", [ed.view.play_pick, ed._status.text], [false, "Nothing was chosen."])
	await press(KEY_M)
	ed.play_here()
	await press(KEY_ESCAPE)
	eq("TOGETHER", "... nor after Esc", [ed.view.play_pick, ed._status.text], [false, "Nothing was chosen."])
	ed.say("something else")
	await press(KEY_ESCAPE)
	eq("TOGETHER", "... which says nothing when nothing waited", ed._status.text, "something else")
	await press(KEY_M)
	await press(KEY_M)
	eq("TOGETHER", "... and other words stay", ed._status.text, "something else")


func numbers_stay_open() -> void:
	ed.open_room("_WestA_3")
	ed.open_room(small_room())
	ed.open_values(2)
	ed.undo()
	await frames()
	eq("TOGETHER", "a new room taken back: the numbers of the game stay open", [ed.view.room, ed.values.visible, ed.values.tabs.current_tab], ["_WestA_3", true, 2])
	# the map as well, at the place that is looked at
	ed.open_room(RoomBook.new_room(ed.p, "WestA", "_WestA_1", false, Vector2i(64, 32)))
	ed.open_page("map")
	map.zoom = 1.5
	map.look_at_room("_WestA_7")
	map.chosen = "_WestA_7"
	await frames()
	var was := [map.area, map.zoom, map.px(map.places["_WestA_7"].position), map.chosen]
	await press(KEY_Z, true)
	eq("TOGETHER", "... and the map, where it was", [ed.view.room, map.visible, [map.area, map.zoom, map.px(map.places["_WestA_7"].position), map.chosen]], ["_WestA_3", true, was])
	ed._past.clear()
	ed.back()
	eq("TOGETHER", "no room before: \"Last room\" leaves the page open", map.visible, true)
	ed._past.append("_WestA_7")
	ed.back()
	eq("TOGETHER", "with one it goes there", [map.visible, ed.view.room], [false, "_WestA_7"])
