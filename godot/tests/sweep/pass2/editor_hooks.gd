extends "res://tests/sweep/pass2/editor_values.gd"
## The places where the parts in editor/more/ hook in.

class Page extends VBoxContainer:
	var times := 0
	func refresh() -> void:
		times += 1


## Has its fields made anew each time
class Rebuilt extends VBoxContainer:
	func refresh() -> void:
		for c in get_children():
			remove_child(c)
			c.queue_free()
		for c: Control in [LineEdit.new(), TextEdit.new(), TextEdit.new()]:
			c.custom_minimum_size = Vector2(200, 60)
			add_child(c)


class Sheet extends Control:
	var did := []
	func key(ev: InputEventKey) -> bool:
		did.append(ev.keycode)
		return true
	func zoom_step(d: int) -> void:
		did.append(d)
	func fit() -> void:
		did.append("all")


## Stands for the overworld
class World extends Page:
	var view := Sheet.new()
	var plays := 0
	var asked: Array[String] = []
	func play_here() -> void:
		plays += 1
	func show_door(n: String) -> bool:
		asked.append(n)
		return n != "_DthMt_110"


func run() -> void:
	await fresh()
	await entries()
	await whole_pages()
	await typing()
	await built_anew()
	await clicks()
	await controller()
	await pictures()
	options()
	await done()


## The game that is tried out has the controller; the editor behind it gets its buttons too (a window without the focus does).
func controller() -> void:
	ed.open_room("_PalcA_3")
	await tab(2)
	ed.view.sel_exit = str(RoomBook.exits(ed.p, "_PalcA_3")[0].name)
	ed.view.chosen.emit()
	await frames()
	ed.play_here()
	await frames()
	eq("HOOK", "Play from here: the room has the focus", get_root().gui_get_focus_owner(), ed.view)
	for b in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN]:
		for down in [true, false]:
			var e := InputEventJoypadButton.new()
			e.button_index = b
			e.pressed = down
			get_root().push_input(e)
		await frames(2)
	eq("HOOK", "a controller does not move the focus of the editor", get_root().gui_get_focus_owner(), ed.view)
	await press(KEY_ESCAPE)
	eq("HOOK", "... the keys still do", InputMap.action_get_events("ui_right").any(func(e: InputEvent) -> bool: return e is InputEventKey), true)


func entries() -> void:
	var n := [0]
	var m: PopupMenu = ed.menu.menus.View
	var before := m.item_count
	ed.menu.add("View", [[], ["Count", func() -> void: n[0] += 1, "", {"on": func() -> bool: return n[0] > 0}]])
	eq("HOOK", "a line and an entry more", [m.item_count, m.is_item_separator(before)], [before + 2, true])
	m.about_to_popup.emit()
	eq("HOOK", "... without its check mark yet", [m.is_item_checkable(before + 1), m.is_item_checked(before + 1)], [true, false])
	await choose("View", "Count")
	m.about_to_popup.emit()
	eq("HOOK", "it does its work and has its check mark", [n[0], m.is_item_checked(before + 1)], [1, true])
	await choose("View", "Grid")
	eq("HOOK", "the entries before still do theirs", ed.view.show_grid, false)
	await choose("View", "Grid")
	var f: PopupMenu = ed.menu.menus.File
	eq("HOOK", "Quit is the last of File, below a line", [f.get_item_text(f.item_count - 1), f.is_item_separator(f.item_count - 2), f.is_item_separator(f.item_count - 3)], ["Quit", true, false])
	eq("HOOK", "every part that is there is loaded, no other", ed.more.keys(), Editor.MORE.filter(func(p: String) -> bool: return ResourceLoader.exists("res://editor/more/%s.gd" % p)))


func whole_pages() -> void:
	var a := Page.new()
	ed.add_page("a", a)
	eq("HOOK", "a new page is not shown", [a.visible, ed.page_now(), ed.values_open()], [false, null, false])
	ed.view.play_pick = true
	ed.view.pick = func(_c: Vector2i) -> void: pass
	ed.open_page("a")
	eq("HOOK", "open, in place of the rooms", [a.visible, ed._split.visible, ed.values_open(), ed.page_now() == a, a.times], [true, false, true, true, 1])
	eq("HOOK", "... and no click in the room is waited for", [ed.view.play_pick, ed.view.pick.is_valid()], [false, false])
	await frames()
	eq("HOOK", "... in all of their place", a.size.y > 600 and a.size.x > get_root().size.x - 40, true)
	ed.p.put(ModProject.MOD, ["author"], "x")
	await frames()
	eq("HOOK", "a change to the adventure: the page is told", a.times, 2)
	await press(KEY_Z, true)
	eq("HOOK", "... taken back: again", [a.times, ed.p.can_undo()], [3, false])
	var list := PopupMenu.new()
	a.add_child(list)
	list.popup()
	ed.p.put(ModProject.MOD, ["author"], "x")
	await frames()
	var held := a.times
	list.hide()
	await frames()
	eq("HOOK", "... but not while a list on it is open", [held, a.times], [3, 4])
	ed.p.undo()
	ed.view.pick = func(_c: Vector2i) -> void: pass
	ed.open_values(0)
	eq("HOOK", "the values take its place", [a.visible, ed.values.visible, ed.page_now() == ed.values, ed._split.visible, ed.view.pick.is_valid()], [false, true, true, false, false])
	ed.open_page("a")
	eq("HOOK", "... and the other way round", [a.visible, ed.values.visible, ed._split.visible], [true, false, false])
	var had = ed.pages.get("overworld")
	var world := World.new()
	ed.add_page("overworld", world)
	ed.open_page("overworld")
	await press(KEY_F5)
	eq("HOOK", "a page with places of its own starts the game itself", [world.plays, world.visible, ed.view.play_pick], [1, true, false])
	var zoom := ed.view.zoom
	for e: Array in [["Edit", "Select everything"], ["View", "Larger"], ["View", "Smaller"], ["View", "All of it"]]:
		await choose(e[0], e[1])
	eq("HOOK", "the menus are about what one sees, not about the hidden room", [world.view.did, ed.view.zoom], [[KEY_A, 1, -1, "all"], zoom])
	var grey := func(menu: String, entry: String) -> bool:
		var m: PopupMenu = ed.menu.menus[menu]
		m.about_to_popup.emit()
		return m.is_item_disabled(range(m.item_count).filter(func(i: int) -> bool: return m.get_item_text(i) == entry)[0])
	var shows := ["Walls", "Grid", "Entities", "Size of the screen"]
	var boxes := ["show_walls", "show_grid", "show_things", "show_view"].map(func(t: String) -> CheckBox: return ed._top[t])
	eq("HOOK", "... and can be chosen there", [grey.call("Edit", "Copy"), grey.call("View", "Larger"), shows.any(func(t: String) -> bool: return grey.call("View", t)), boxes.any(func(b: CheckBox) -> bool: return b.disabled)], [false, false, false, false])
	ed.open_page("a")
	eq("HOOK", "a page in which nobody draws: grey", [grey.call("Edit", "Copy"), grey.call("View", "Larger"), shows.all(func(t: String) -> bool: return grey.call("View", t))], [true, true, true])
	eq("HOOK", "... the check marks at the top as well, and they say why", [boxes.all(func(b: CheckBox) -> bool: return b.disabled), boxes.all(func(b: CheckBox) -> bool: return "overworld" in b.tooltip_text)], [true, true])
	ed.open_values(0)
	eq("HOOK", "... so with the values", [shows.all(func(t: String) -> bool: return grey.call("View", t)), boxes.all(func(b: CheckBox) -> bool: return b.disabled)], [true, true])
	ed.close_values()
	eq("HOOK", "... not in a room", [shows.any(func(t: String) -> bool: return grey.call("View", t)), boxes.any(func(b: CheckBox) -> bool: return b.disabled or b.tooltip_text != "")], [false, false])
	ed.open_page("a")
	await press(KEY_F5)
	eq("HOOK", "... for another one it is a place in the room", [world.plays, a.visible, ed.view.play_pick], [1, false, true])
	await press(KEY_ESCAPE)
	ed.follow("_DthMt_120")
	ed.say("")
	ed.follow("_DthMt_110")
	eq("HOOK", "a door to the overworld is asked for there", [world.asked, ed._status.text], [["_DthMt_120", "_DthMt_110"], "This door leads to the overworld."])
	if had == null:
		ed.pages.erase("overworld")
	else:
		ed.pages.overworld = had
	world.view.free()
	world.queue_free()
	ed.open_page("a")
	await press(KEY_ESCAPE)
	eq("HOOK", "Esc brings the room back", [a.visible, ed._split.visible, ed.values_open()], [false, true, false])
	ed.open_page("a")
	ed.open_room("_PalcA_3")
	eq("HOOK", "so does a room that is opened", [a.visible, ed._split.visible], [false, true])
	ed.open_page("not there")
	eq("HOOK", "a page that is missing: the rooms stay", [ed.page_now(), ed._split.visible], [null, true])
	ed.open_page("a")
	ed.open_page("not there")
	eq("HOOK", "... or the page that is open", [a.visible, ed._split.visible], [true, false])
	ed.close_values()


## A text of several lines counts as soon as something else is done, as that of a field does.
func typing() -> void:
	var a: Control = ed.pages.a
	var t := TextEdit.new()
	t.custom_minimum_size = Vector2(200, 100)
	a.add_child(t)
	var got := []
	t.focus_exited.connect(func() -> void: got.append(t.text))
	ed.open_page("a")
	await frames()
	for how in 2:
		await click(t.get_global_rect().get_center())
		var e := InputEventKey.new()
		e.unicode = 97 + how
		e.keycode = (KEY_A + how) as Key
		e.pressed = true
		get_root().push_input(e)
		eq("HOOK", "a letter is typed", [t.has_focus(), t.text.length(), got.size()], [true, how + 1, how])
		if how == 0:
			ed.save()
		else:
			await click(t.get_global_rect().end + Vector2(100, 100))
		eq("HOOK", "%s: it counts" % ["Save", "A click beside the text"][how], [t.has_focus(), got.size(), got[-1] == t.text if not got.is_empty() else false], [false, how + 1, true])
	ed.close_values()


## The focus goes to the field that stands in the same place afterwards.
func built_anew() -> void:
	var b := Rebuilt.new()
	ed.add_page("b", b)
	ed.open_page("b")
	await frames()
	for i in [2, 0]:
		var before: Control = b.get_child(i)
		await click(before.get_global_rect().get_center())
		await press(KEY_ENTER)                 # after it, a field for one line is not being typed in any more
		var had := before.has_focus()
		ed.p.put(ModProject.MOD, ["author"], "x")
		await frames()
		var now: Control = b.get_child(i)
		eq("HOOK", "%s built anew keeps the focus" % ["a field", "", "a text"][i], [had, now != before, now.has_focus()], [true, true, true])
		ed.p.undo()
		await frames()
	ed.close_values()


func clicks() -> void:
	ed.open_room("_PalcA_3")
	await tab(0)
	var v := ed.view
	var at := Vector2(90, 106)                 # his feet at 88, 104: columns 10 and 11, on the ground of row 13
	var got := []
	var asks := func(c: Vector2i) -> void: got.append(c)
	v.brush = {"w": 1, "h": 1, "parts": {-1: [RoomBook.code(v._banks, int(v._banks[0][0]) + 5)]}}
	move(px(at))
	await frames()
	eq("HOOK", "the brush is to be seen", v._ghost.visible, true)
	v.pick = asks
	v.over.queue_redraw()
	await frames()
	eq("HOOK", "... but not while a place is asked for", v._ghost.visible, false)
	await click(px(at))
	eq("HOOK", "a click goes to the one who asked, and draws nothing", [got, v.pick.is_valid(), ed.p.can_undo()], [[Vector2i(10, 13)], false, false])
	v.play_at.disconnect(ed._play_at)          # else the game would start
	v.play_at.connect(asks)
	await choose("Play", "From here")
	await click(px(at))
	eq("HOOK", "... at the place where the game would put Link", got, [Vector2i(10, 13), Vector2i(10, 13)])
	got.clear()
	var other := func(_c: Vector2i) -> void: got.append("other")
	v.pick = other
	await choose("Play", "From here")
	await click(px(at))
	eq("HOOK", "asked for something else meanwhile: only the last question counts", [got, v.pick.is_valid(), v.play_pick], [[Vector2i(10, 13)], false, false])
	await choose("Play", "From here")
	v.pick = other
	await click(px(at))
	eq("HOOK", "... whichever it was", [got, v.pick.is_valid(), v.play_pick], [[Vector2i(10, 13), "other"], false, false])
	v.play_at.disconnect(asks)
	v.play_at.connect(ed._play_at)
	v.pick = func(_c: Vector2i) -> void: v.pick = asks
	await click(px(at))
	eq("HOOK", "who is answered can ask again", v.pick.is_valid(), true)
	got.clear()
	await press(KEY_ESCAPE)
	eq("HOOK", "Esc takes the question back", [got, v.pick.is_valid()], [[], false])
	v.pick = asks
	var was := v.brush.duplicate(true)
	await click(px(at), MOUSE_BUTTON_RIGHT)
	eq("HOOK", "so does the right button, which takes no tile then", [got, v.pick.is_valid(), v.brush == was, ed.p.can_undo()], [[], false, true, false])


func pictures() -> void:
	var v := ed.view
	var drawn := []
	var f := func(who: RoomView) -> void: drawn.append(who)
	v.overlays.append(f)
	v.over.queue_redraw()
	await frames(3)
	eq("HOOK", "what is drawn over the room is asked for, with the view", not drawn.is_empty() and drawn[0] == v, true)
	v.overlays.erase(f)
	var i := v._layer_of[0]
	var code: Array = RoomBook.code(v._banks, int(v._banks[0][0]) + 5)
	var pics := v.pictures_of({"w": 2, "h": 1, "parts": {str(v.map().layers[i].name): [[], code], "NOWHERE": [code, code]}})
	eq("HOOK", "a brush as a picture: a node for the layer that this room has", pics.size(), 1)
	eq("HOOK", "... with its tile and the colours of the layer", [pics[0].get_used_cells(), pics[0].get_cell_source_id(Vector2i(1, 0)), pics[0].material == v.colors_of(i), pics[0].get_parent() == null],
		[[Vector2i(1, 0)] as Array[Vector2i], TileDB.resolve(code[0], false)[0], true, true])
	for p in pics:
		p.free()
	eq("HOOK", "no brush, no picture", v.pictures_of({}).size(), 0)


func options() -> void:
	var plain := Array(ed.trial(["--room=_WestA_3"]))
	ed.trial_args.append(func() -> PackedStringArray: return ["--god"])
	eq("HOOK", "a part adds options to a start from here", Array(ed.trial(["--room=_WestA_3"])), plain + ["--god"])
	eq("HOOK", "... but not to a start from the beginning", "--god" in ed.trial([]), false)
	ed.trial_args.clear()
