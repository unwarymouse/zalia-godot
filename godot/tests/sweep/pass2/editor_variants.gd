extends "res://tests/sweep/pass2/editor_values.gd"
## Variants of enemies in the editor: the page (VariantsPage), the choice in a room, what is written, with mouse and keys.
## What is expected comes from EnemyVariant.WHEN and BLOCKS, from data/variants.json and from data/entity_values.json.

const V := EnemyVariant.FILE
const ROOM := "_PalcA_3"
const B2 := preload("res://tests/sweep/pass2/base.gd")

var errs := B2.Errs.new()
var vp: VariantsPage
var knight := ""                               # the one that is made here
var real := false                              # clicks as a mouse makes them: only then the engine knows that a button is held


func run() -> void:
	OS.add_logger(errs)
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	mod_dir = place + "/mods/testmod"
	await opened("testmod")
	await only_looked_at()
	await make_one()
	await in_a_room()
	await opened("testmod")
	await as_saved()
	await every_setting()
	await no_sense()
	await versions_follow()
	await what_the_game_has()
	await copies()
	await problems()
	await by_hand()
	await typed_and_chosen()
	await who_is_brought()
	await colours_come_back()
	await never()
	await deleted()
	await fits_in_the_window()
	await played()
	eq("VAR", "no error of the engine", [errs.script_errors, errs.other], [[], []])
	put_away(place)
	ModFiles.set_roots([])


# ------------------------------------------------------------------ parts
func opened(n: String) -> void:
	if is_instance_valid(ed):
		ed.queue_free()
		await frames(3)
	mod_dir = place + "/mods/" + n
	ModInfo.edit = true
	ModInfo.edit_name = n
	ed = load("res://editor/editor.tscn").instantiate()
	get_root().add_child(ed)
	get_root().size = Vector2i(1280, 720)
	await frames(6)
	page = ed.values
	vp = page.variants


func part(n: String) -> Control:
	return vp.find_child(n, true, false)


func button(at: Vector2, down: bool, which := MOUSE_BUTTON_LEFT, twice := false, shift := false) -> void:
	if not real:
		super(at, down, which, twice, shift)
		return
	var e := InputEventMouseButton.new()
	e.position = at
	e.global_position = at
	e.button_index = which
	e.pressed = down
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func move(at: Vector2) -> void:
	if not real:
		super(at)
		return
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## A number typed into a field, without Enter
func digits(c: SpinBox, n: int) -> void:
	var l := c.get_line_edit()
	await click(await at_mid(l))
	l.select_all()
	for ch in str(n):
		var e := InputEventKey.new()
		e.unicode = ch.unicode_at(0)
		e.keycode = ch.unicode_at(0) as Key
		e.pressed = true
		get_root().push_input(e)
	await frames(2)


func hit(c: Control) -> void:
	await at_mid(c)                            # a page that was just opened moves once more
	await click(await at_mid(c))
	await frames(3)


## An entry of a list, with the mouse
func pick(o: OptionButton, value: Variant) -> void:
	var at := range(o.item_count).filter(func(i: int) -> bool: return typeof(o.get_item_metadata(i)) == typeof(value) and o.get_item_metadata(i) == value)
	if at.is_empty():
		eq("VAR", "%s has %s in its list" % [o.name, value], false, true)
		return
	await at_mid(o)
	var c := await at_mid(o)
	if o.get_global_rect().end.y + o.get_popup().get_contents_minimum_size().y < get_root().size.y:
		await click(c)
	else:                                      # it opens over the mouse: the engine keeps the first click off its entries only with a real mouse
		o.show_popup()
	await frames(3)
	var list := o.get_popup()
	if not list.visible:
		eq("VAR", "the list %s opens" % o.name, false, true)
		return
	await click(Vector2(list.position) + Vector2(20, list.size.y * (at[0] + 0.5) / list.item_count))
	await frames(3)


func write(t: String) -> void:
	for ch in t:
		var e := InputEventKey.new()
		e.unicode = ch.unicode_at(0)
		e.keycode = ch.to_upper().unicode_at(0) as Key
		e.pressed = true
		get_root().push_input(e)
	await frames(2)
	await press(KEY_ENTER)
	await frames(3)


## The window with a list: the words, then Enter
func ask(words: String) -> void:
	eq("VAR", "the window with the list is open", ed.chooser.visible, true)
	await write(words)


func now(id := vp.id) -> Dictionary:
	return VariantBook.entry(ed.p, id)


func whole(v: Variant) -> Variant:
	return ModProject._whole(v)


func undo_all() -> void:
	while ed.p.can_undo():
		ed.p.undo()
	await frames(3)


func stalfos_at() -> int:
	var rows := RoomBook.rows(ed.p, ROOM)
	return range(rows.size()).filter(func(i: int) -> bool: return rows[i].obj == "StalA")[0]


# ------------------------------------------------------------------ the page
func only_looked_at() -> void:
	await choose("Values", "Enemy variants")
	eq("VAR", "the page is open in place of the room", [page.visible, ed._split.visible, vp.is_visible_in_tree()], [true, false, true])
	var there: Dictionary = built_in(V)
	var ids: Array = vp.ids.duplicate()
	var sorted_ids := ids.duplicate()
	var keys := there.keys()
	sorted_ids.sort()
	keys.sort()
	eq("VAR", "all of the game's own are in the list, none is green, none can be deleted", [sorted_ids, ids.any(vp.mine), vp._delete.disabled], [keys, false, true])
	for i in ids.size():
		vp._list.item_selected.emit(i)
		await frames(3)
		if vp.id != ids[i] or (part("name") as LineEdit).text != there[ids[i]].name or vp._cards.get_child_count() != there[ids[i]].get("abilities", []).size():
			eq("VAR", "%s is shown" % ids[i], [vp.id, (part("name") as LineEdit).text], [ids[i], there[ids[i]].name])
	ed.close_values()
	await press(KEY_S, true)
	eq("VAR", "looked at and saved: nothing is written", [files(mod_dir), ed.p.can_undo(), ed.p.unsaved()], [["mod.json"], false, false])


func make_one() -> void:
	await choose("Values", "Enemy variants")
	await hit(vp.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "New...")[0])
	await ask("stalfos 1")
	knight = vp.id
	eq("VAR", "a new one from Stalfos, version 1", whole(now()), {"name": "My Stalfos", "kind": "StalA", "ver": 1})
	eq("VAR", "... its name waits for the keys", get_root().gui_get_focus_owner() == part("name"), true)
	await write("Orange Knight")
	eq("VAR", "... and is typed", [now().name, vp._list.get_item_text(vp.ids.find(knight)), vp.ids.has(knight)], ["Orange Knight", "Orange Knight", true])
	eq("VAR", "without a number of its own it shows those of its kind (entity_values.json)", ["hp", "xp", "attack"].map(func(f: String) -> int: return int((part(f) as SpinBox).value)), [8, 30, 2])
	eq("VAR", "speed is only there for kinds that have it", part("speed") == null, true)
	await type(part("hp"), 12)
	await type(part("xp"), 50)
	await type(part("attack"), 2)
	eq("VAR", "numbers; the one that its kind has anyway is not written", [now().get("hp"), now().get("xp"), now().has("attack")], [12.0, 50.0, false])
	eq("VAR", "... what is its own is green", [(part("hp") as SpinBox).get_line_edit().get_theme_color("font_color") == Editor.MINE, (part("attack") as SpinBox).get_line_edit().get_theme_color("font_color") == Editor.MINE], [true, false])
	await pick(part("pal"), "ORG")
	await hit(part("add_shoot"))
	await pick(part("0_when"), "after_attack")
	await pick(part("0_shot"), "fireball1")
	await pick(part("0_height"), "knee")
	await type(part("0_strength"), 2)
	await type(part("0_far"), 48)
	await type(part("0_flash"), 24)
	await type(part("0_rest"), 100)
	var want := {"name": "Orange Knight", "kind": "StalA", "ver": 1, "hp": 12, "xp": 50, "pal": "ORG",
		"abilities": [{"do": "shoot", "when": "after_attack", "flash": 24, "rest": 100, "shot": "fireball1", "height": "knee", "strength": 2, "far": 48}]}
	eq("VAR", "an ability with its settings", whole(now()), want)
	await press(KEY_Z, true)
	eq("VAR", "undo takes the last one back, the page shows it", [now().abilities[0].has("rest"), (part("0_rest") as SpinBox).value], [false, float(EnemyVariant.REST[0])])
	await press(KEY_Y, true)
	eq("VAR", "redo", [whole(now()), (part("0_rest") as SpinBox).value], [want, 100.0])
	await hit(part("add_mend"))
	eq("VAR", "a second ability", now().abilities.map(func(a: Dictionary) -> String: return a.do), ["shoot", "mend"])
	await hit(part("1_remove"))
	eq("VAR", "... and it is removed", whole(now()), want)
	await press(KEY_S, true)
	eq("VAR", "saved: only this one stands in the table of the adventure", [files(mod_dir), whole(saved("data/variants.json"))], [["mod.json", "data/variants.json"], {knight: want}])
	eq("VAR", "... with whole numbers", ".0" in ModFiles.read(mod_dir + "/data/variants.json"), false)


func in_a_room() -> void:
	ed.close_values()
	ed.open_room(ROOM)
	await tab(1)
	var before: Array = RoomBook.rows(ed.p, ROOM).duplicate(true)
	var at := stalfos_at()
	await click(px(EntityBook.area(before[at]).get_center()))
	eq("VAR", "a Stalfos of the palace is selected", ed.view.sel, [at] as Array[int])
	var o: OptionButton = part_of_room("variant")
	var offered := range(o.item_count).map(func(i: int) -> Variant: return o.get_item_metadata(i))
	eq("VAR", "none, and those of its kind", [offered[0], offered.slice(1).all(func(i: String) -> bool: return now(i).kind == "StalA"), knight in offered, offered.size() - 1], [null, true, true, VariantBook.all(ed.p).values().filter(func(e: Dictionary) -> bool: return e.kind == "StalA").size()])
	var wide := ed._tabs.size.x
	await pick(o, knight)
	eq("VAR", "the tab does not get wider by it", ed._tabs.size.x, wide)
	var want: Dictionary = before[at].duplicate(true)
	want.variant = knight
	var rows := RoomBook.rows(ed.p, ROOM)
	eq("VAR", "chosen: its row has the variant, its version, and nothing else new", [rows[at], rows.size()], [want, before.size()])
	eq("VAR", "the room shows its name", ed.view.name_of(rows[at]), "Orange Knight")
	var shown := EntityBook.in_colour(rows[at], "ORG").get_image()
	var plain := EntityBook.sheet().get_image().get_region(EntityBook.picture(rows[at])[0])
	eq("VAR", "... and its colour (PAL_MOB_SET1, p_init.gml:767-797: red D82800, black 010101 become FC9838, D82800)", colours(shown), {"FCFCFC": colours(plain).FCFCFC, "FC9838": colours(plain).D82800, "D82800": colours(plain)["010101"]})
	await press(KEY_Z, true)
	eq("VAR", "undo", RoomBook.rows(ed.p, ROOM), before)
	await press(KEY_Y, true)
	eq("VAR", "redo", RoomBook.rows(ed.p, ROOM)[at], want)
	# moved, copied, in another room
	var middle := EntityBook.area(want).get_center()
	await drag(px(middle), px(middle + Vector2(16, 0)))
	eq("VAR", "dragged, it keeps it", [RoomBook.rows(ed.p, ROOM)[at].variant, RoomBook.rows(ed.p, ROOM)[at].x], [knight, want.x + 16])
	await press(KEY_C, true)
	ed.open_room("_PalcA_8")
	await tab(1)
	var n := RoomBook.rows(ed.p, "_PalcA_8").size()
	move(px(Vector2(200, 100)))
	await press(KEY_V, true)
	eq("VAR", "copied into another room as well", [RoomBook.rows(ed.p, "_PalcA_8").size(), RoomBook.rows(ed.p, "_PalcA_8")[-1].get("variant")], [n + 1, knight])
	await press(KEY_S, true)
	eq("VAR", "both rooms are written with it", [ModFiles.read(mod_dir + "/data/spawns.json").count("\"variant\": \"%s\"" % knight), files(mod_dir).size()], [2, 3 + files(mod_dir).filter(func(f: String) -> bool: return f.ends_with(".bak")).size()])


func part_of_room(n: String) -> Control:
	return ed._panels[1].find_child(n, true, false)


## colour -> how many pixels of it
func colours(img: Image) -> Dictionary:
	var out := {}
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0:
				var c := img.get_pixel(x, y).to_html(false).to_upper()
				out[c] = out.get(c, 0) + 1
	return out


## The adventure opened once more
func as_saved() -> void:
	var at := stalfos_at()
	eq("VAR", "opened again: it is there, in both rooms, and nothing waits to be saved",
		[now(knight).name, RoomBook.rows(ed.p, ROOM)[at].variant, RoomBook.rows(ed.p, "_PalcA_8")[-1].variant, ed.p.unsaved(), ed.p.news()], ["Orange Knight", knight, knight, false, ""])
	eq("VAR", "... and nothing is wrong with it", RoomBook.problems(ed.p).filter(func(e: Array) -> bool: return "ariant" in e[1]), [])
	ed.open_room(ROOM)
	await tab(1)
	await click(px(EntityBook.area(RoomBook.rows(ed.p, ROOM)[at]).get_center()))
	var o: OptionButton = part_of_room("variant")
	eq("VAR", "... the tab shows it", o.get_selected_metadata(), knight)
	await hit(o.get_parent().get_child(1))
	eq("VAR", "... and the button beside it leads to its page", [page.visible, page.tabs.current_tab, vp.id], [true, 5, knight])


# ------------------------------------------------------------------ every setting
## Each block at the first moment, each moment with a block whose settings have the same names, and the rest with one
func every_setting() -> void:
	await choose("Values", "Enemy variants")
	vp.show_id(knight)
	await frames(3)
	var pairs := []
	for b: String in EnemyVariant.BLOCKS:
		pairs.append([b, "every"])
	for w: String in EnemyVariant.WHEN:
		pairs.append(["mend" if w == "link_jumps" else "shoot", w])
	var n := 0
	for e: Array in pairs:
		await pick(part("0_do"), e[0])
		if e[0] == "armour":
			eq("VAR", "armour has no moment, no warning, no rest", ["0_when", "0_flash", "0_rest"].map(func(n: String) -> bool: return part(n) == null), [true, true, true])
		else:
			await pick(part("0_when"), e[1])
			for f: Array in [["flash", 32], ["rest", 1024]]:
				if e[1] == "every" and f[0] == "rest":
					eq("VAR", "%s, every so often: no rest beside it" % e[0], part("0_rest") == null, true)
					continue
				await type(part("0_" + f[0]), 5000)
				eq("VAR", "%s, %s: %s keeps to its limit" % [e[0], e[1], f[0]], int(now().abilities[0][f[0]]), f[1])
				await type(part("0_" + f[0]), 0)
				eq("VAR", "... and can be none", int(now().abilities[0][f[0]]), 0)
		n += await block_settings(e[0], EnemyVariant.BLOCKS[e[0]], "")
		if e[0] != "armour":
			n += await block_settings(e[1], EnemyVariant.WHEN[e[1]], "when_", EnemyVariant.BLOCKS[e[0]])
	eq("VAR", "%d settings were reached" % n, n >= 40, true)
	await opened("testmod")                    # more steps than undo keeps; none of it was saved


## The settings of one block or moment: each value of a list, for numbers the least, the most and one beyond each
func block_settings(what: String, list: Dictionary, before: String, beside := {}) -> int:
	var n := 0
	for k: String in list:
		if k == "label":
			continue
		n += 1
		var key: String = before + k if beside.has(k) else k
		var can_be = list[k]
		var of := func(otherwise: Variant) -> Variant: return whole(now().abilities[0].get(key, otherwise))
		var c := part("0_" + key)
		if c == null:
			eq("VAR", "%s: %s can be set" % [what, key], false, true)
		elif can_be is String:
			await hit(c)
			await ask("bot")
			eq("VAR", "%s: %s is an enemy" % [what, key], EntityBook.title(of.call("")).to_lower().contains("bot"), true)
			await hit(part("0_" + key))
			await ask("moblin")
		elif can_be[0] is String:
			var got := []
			for v: String in can_be:
				await pick(part("0_" + key), v)
				got.append(of.call(can_be[0]))
			eq("VAR", "%s: %s, every one of its list" % [what, key], got, Array(can_be))
		elif c is CheckBox:
			await hit(c)
			var one: int = of.call(can_be[0])
			await hit(part("0_" + key))
			eq("VAR", "%s: %s, on and off" % [what, key], [one, of.call(can_be[0])], [1 - can_be[0], can_be[0]])
		elif key == "ver":
			var got := []
			for v: String in EntityBook.kinds.MoblA.vers:
				await pick(part("0_ver"), int(v))
				got.append(of.call(can_be[0]))
			eq("VAR", "%s: the versions of a Moblin" % what, got, [1, 2, 3])
		else:
			await type(part("0_" + key), can_be[2] + 50)
			var most: int = of.call(can_be[0])
			await type(part("0_" + key), can_be[2] - 1)
			var inner: int = of.call(can_be[0])
			if what == "link_between" and k == "to":
				await type(part("0_from"), 0)  # it cannot come nearer than the other end
			await type(part("0_" + key), can_be[1] - 1 if can_be[1] > 0 else 0)
			eq("VAR", "%s: %s from %d to %d" % [what, key, can_be[1], can_be[2]], [of.call(can_be[0]), inner, most], [can_be[1], can_be[2] - 1, can_be[2]])
	return n


# ------------------------------------------------------------------ rules
## ideas.md section 5: a dash for what does not walk, armour for what the sword does nothing to anyway
func no_sense() -> void:
	await choose("Values", "Enemy variants")
	eq("VAR", "Blooby and Eyenocc are no enemies", ["Blooby", "Eyenocc", "StalA"].map(func(o: String) -> bool: return o in VariantBook.kinds()), [false, false, true])
	vp.make("StalA", 2)
	await frames(3)
	await hit(part("add_shoot"))
	await pick(part("0_shot"), "rock2")
	await pick(part("0_dir"), "down")
	eq("VAR", "a rock that is spat cannot fall: the page says so", (part("0_hint") as Label).text, "This shot cannot fall, it flies level")
	await pick(part("0_do"), "bring")
	eq("VAR", "who brings others brings those of its kind at first", whole(now().abilities[0]), {"do": "bring", "when": "every", "what": "StalA", "ver": 2})
	eq("VAR", "... and nothing is wrong with that", [(part("0_hint") as Label).text, VariantBook.faults(ed.p)], ["They come where it stands.", []])
	vp.make("LowdA", 1)
	await frames(3)
	await hit(part("add_burst"))
	eq("VAR", "a Lowder can dash", (part("0_hint") as Label).text, "")
	eq("VAR", "... but not jump: that is not offered", (part("0_vspd") as SpinBox).editable, false)
	vp.set_value(0, "vspd", EnemyVariant.BLOCKS.burst.vspd, 40)
	await frames(3)
	eq("VAR", "... and where the file says it, the page says what is wrong", [(part("0_hint") as Label).text, (part("0_vspd") as SpinBox).editable], ["Lowder cannot jump, only dash", true])
	# the two numbers of one name reach the game as two: every 200 frames, 20 long
	await type(part("0_vspd"), 0)
	await type(part("0_when_frames"), 200)
	await type(part("0_frames"), 20)
	eq("VAR", "a dash: how often and how long are two numbers", [whole(now().abilities[0]), EnemyVariant._checked_ability("x", "LowdA", now().abilities[0])],
		[{"do": "burst", "when": "every", "when_frames": 200, "frames": 20}, {"do": "burst", "hspd": 24, "vspd": 0, "frames": 20, "dir": "link", "strike": 0, "when": "every", "when_frames": 200, "flash": 16, "rest": 64}])
	vp.make("StalA", 2)
	await frames(3)
	await hit(part("add_bring"))
	await pick(part("0_do"), "armour")
	eq("VAR", "armour against all blows at first, by a click not against one from above", [whole(now().abilities[0]), (part("0_down") as CheckBox).text], [{"do": "armour"}, "Clanks"])
	await hit(part("0_down"))
	eq("VAR", "...", [whole(now().abilities[0]), (part("0_down") as CheckBox).text], [{"do": "armour", "down": 0}, "Hurts it"])
	vp.make("BubbA", 1)
	await frames(3)
	eq("VAR", "a Bubble: no dash, no armour, the rest is offered", EnemyVariant.BLOCKS.keys().map(func(b: String) -> bool: return (part("add_" + b) as Button).disabled), [false, true, false, true, false])
	await hit(part("add_burst"))
	eq("VAR", "... and a click on it adds nothing", now().has("abilities"), false)
	await hit(part("add_shoot"))
	var o: OptionButton = part("0_do")
	eq("VAR", "... nor can one be turned into it", range(o.item_count).map(func(i: int) -> bool: return o.is_item_disabled(i)), [false, true, false, true, false])
	await hit(part("kind"))
	await ask("iron")
	eq("VAR", "made from another kind: its numbers are shown", [now().kind, int((part("hp") as SpinBox).value), (part("add_burst") as Button).disabled], ["IrKnA", 16, false])
	vp.make("LowdA", 1)
	await frames(3)
	await type(part("speed"), 200)
	eq("VAR", "speed for a Lowder, as fast as the page of enemies allows", whole(now().speed), Balance.MOST.speed)
	await hit(part("name"))
	(part("name") as LineEdit).select_all()
	await press(KEY_DELETE)
	await press(KEY_ENTER)
	await frames(3)
	eq("VAR", "without a name it keeps the one it had", [now().name, (part("name") as LineEdit).text], ["My Lowder", "My Lowder"])
	await undo_all()


## The version of a variant is that of its enemies in the rooms
func versions_follow() -> void:
	vp.show_id(knight)
	await frames(3)
	await pick(part("ver"), 2)
	eq("VAR", "another version: those in the rooms have it too", [whole(now().ver), RoomBook.rows(ed.p, ROOM)[stalfos_at()].ver, RoomBook.rows(ed.p, "_PalcA_8")[-1].ver], [2, 2.0, 2.0])
	await press(KEY_Z, true)
	eq("VAR", "... in one step", [whole(now().ver), RoomBook.rows(ed.p, ROOM)[stalfos_at()].ver, ed.p.can_undo()], [1, 1.0, false])


func what_the_game_has() -> void:
	vp.show_id("fire_stalfos")
	await frames(3)
	var had: Dictionary = built_in(V).fire_stalfos
	eq("VAR", "the game's own cannot be deleted as long as it is as it was", [vp._delete.disabled, vp._delete.text], [true, "As it was"])
	await type(part("hp"), int(had.hp) + 9)
	eq("VAR", "changed: green in the list", [whole(now().hp), vp.mine("fire_stalfos"), vp._list.get_item_custom_fg_color(vp.ids.find("fire_stalfos"))], [int(had.hp) + 9, true, Editor.MINE])
	await press(KEY_S, true)
	eq("VAR", "... and only what is different is written about it", whole(saved("data/variants.json").fire_stalfos), {"hp": int(had.hp) + 9})
	var i: int = 0
	var rest := int((part("0_rest") as SpinBox).value)
	await type(part("0_rest"), rest + 1)
	eq("VAR", "an ability changed", whole(now().abilities[i].rest), rest + 1)
	await type(part("0_rest"), rest)
	eq("VAR", "... and changed back: it is the game's own list again", now().abilities, had.abilities)
	await hit(vp._delete)
	eq("VAR", "\"As it was\": the game's own", [now(), vp.mine("fire_stalfos")], [had, false])
	await press(KEY_S, true)
	eq("VAR", "... and nothing about it is written any more", saved("data/variants.json").keys(), [knight])
	await type(part("hp"), 77)
	page._reset()
	await frames(3)
	eq("VAR", "\"All on this page as in the original\" does the same", now(), had)
	# what the page does not show stays: those as in balance.json, and those for Hard
	vp.show_id("twin_octorok")
	await frames(3)
	var octo: Dictionary = built_in(V).twin_octorok
	await type(part("hp"), 21)
	eq("VAR", "a number is changed, what the page does not show stays", now(), octo.merged({"hp": 21.0}, true))
	await hit(vp._delete)
	eq("VAR", "...", now(), octo)
	# versions that stand nowhere in the game: their numbers are in combat.json
	var table: Dictionary = built_in("res://data/combat.json").objects
	eq("VAR", "the second Mau differs from the first", [table.Mau_A["01"].xp_idx, table.Mau_A["02"].xp_idx], [5.0, 7.0])
	vp.make("Mau_A", 2)
	await frames(3)
	eq("VAR", "... the page shows what the second has", (part("xp") as SpinBox).value, 7.0)
	await type(part("xp"), 5)
	eq("VAR", "... and writes what only the first has", now().get("xp"), 5.0)
	vp.make("LowdA", 2)
	await frames(3)
	eq("VAR", "the second Lowder is red", vp.usual("pal")[0], table.LowdA["02"].pal)
	vp.make("MagnA", 1)
	await frames(3)
	eq("VAR", "one that was seen nowhere", [(part("hp") as SpinBox).value, (part("xp") as SpinBox).value, (part("attack") as SpinBox).value], [1.0, 10.0, 3.0])
	for _n in 4:
		await press(KEY_Z, true)
	# twice what a Bot has in this place, in place of a number
	vp.show_id("split_bot")
	await frames(3)
	var bot: Dictionary = built_in(V).split_bot
	eq("VAR", "the Split Bot has so many times the health of its kind", [(part("hp") as SpinBox).value, (part("hp_times") as OptionButton).get_selected_metadata()], [bot.hp_times, true])
	await type(part("hp"), 100)
	eq("VAR", "... at most eight times", whole(now().hp_times), 8)
	await pick(part("hp_times"), false)
	await type(part("hp"), 10)
	eq("VAR", "... or a number", [now().has("hp_times"), whole(now().hp)], [false, 10])
	await pick(part("hp_times"), true)
	eq("VAR", "... and times again", [now().get("hp_times"), now().has("hp")], [2.0, false])
	if vp.mine("split_bot"):
		await hit(vp._delete)
	eq("VAR", "... as it was", now(), bot)


func copies() -> void:
	vp.show_id("fire_stalfos")
	await frames(3)
	await hit(vp._copy)
	var had: Dictionary = built_in(V).fire_stalfos.duplicate(true)
	had.name = had.name + " 2"
	for k in ["hard", "for", "not_low", "areas"]:
		had.erase(k)
	eq("VAR", "a copy: another name, and Hard does not use it by itself", [vp.id, now()], ["fire_stalfos_2", had])
	await hit(vp._copy)
	eq("VAR", "... and a copy of that", [vp.id, now().name], ["fire_stalfos_2_2", "Fire Stalfos 2 2"])
	await undo_all()
	eq("VAR", "taken back: something is shown all the same", [vp.id in vp.ids, now().is_empty()], [true, false])


func problems() -> void:
	var at := stalfos_at()
	var keys := RoomBook.rows_keys(ed.p, ROOM)
	ed.p.put(RoomBook.ROOMS, keys + [at, "variant"], "nobody_knows")
	var found := RoomBook.problems(ed.p).filter(func(e: Array) -> bool: return e[0] == ROOM)
	eq("VAR", "a name that does not exist is among the problems", found, [[ROOM, "Stalfos: there is no variant \"nobody_knows\""]])
	ed.close_values()
	ed.open_room(ROOM)
	await tab(1)
	await click(px(EntityBook.area(RoomBook.rows(ed.p, ROOM)[at]).get_center()))
	eq("VAR", "... the tab says so too", (part_of_room("variant") as OptionButton).text, "nobody_knows (does not fit)")
	eq("VAR", "... and the room shows it", ed.view.name_of(RoomBook.rows(ed.p, ROOM)[at]), "nobody_knows")
	var other: String = built_in(V).keys().filter(func(i: String) -> bool: return built_in(V)[i].kind != "StalA")[0]
	ed.p.put(RoomBook.ROOMS, keys + [at, "variant"], other)
	eq("VAR", "nor does a variant of another kind fit", RoomBook.problems(ed.p).filter(func(e: Array) -> bool: return e[0] == ROOM and "is one of" in e[1]).size(), 1)
	ed.p.put(V, ["odd"], {"name": "Odd", "kind": "Nothing", "abilities": [{"do": "sing"}, {"do": "shoot", "when": "never"}, 5]})
	ed.p.put(V, ["worse"], 7)
	eq("V11", "what is wrong in the table itself: each entry, each ability", faults(), [
		"the variant \"Odd\": there is no enemy Nothing in version 1",
		"the variant \"Odd\": there is no ability sing",
		"the variant \"Odd\": there is no moment never",
		"the variant \"Odd\": there is no ability 5.0",
		"the variant \"worse\": it has to be a table { }"])
	await choose("Values", "Enemy variants")
	vp.show_id("odd")
	await frames(3)
	eq("VAR", "... and the page can still show it", [vp.id, vp._cards.get_child_count()], ["odd", 2])
	# nothing in it is what it should be
	ed.p.put(V, ["wild"], {"name": 5, "kind": 7, "ver": "x", "hp": "y", "pal": 3, "abilities": [{"do": 5}, {"do": "shoot", "when": 7, "count": "x", "shot": 3, "dir": []}, {"do": "bring", "when": "dies", "what": 4}]})
	ed.p.put(V, ["wilder"], {"kind": "StalA", "hp": [], "xp_times": "x", "abilities": {}})
	ed.p.put(RoomBook.ROOMS, keys + [at, "variant"], 5)
	var shots := ", ".join(EnemyVariant.BLOCKS.shoot.shot)
	eq("V11", "words, numbers and lists in the wrong places: all that the game leaves out is among the problems", faults().slice(5), [
		"the variant \"5.0\": ver has to be a number from 1 to 255",
		"the variant \"5.0\": there is no enemy 7.0 in version 1",
		"the variant \"5.0\": there is no ability 5.0",
		"the variant \"5.0\": shot has to be one of %s" % shots,
		"the variant \"5.0\": count has to be a number from 1 to 5",
		"the variant \"5.0\": dir has to be one of face, link, both, down",
		"the variant \"5.0\": there is no moment 7.0",
		"the variant \"5.0\": there is no enemy 4.0 in version 1 to bring",
		"the variant \"wilder\": hp has to be a number from 1 to 960",
		"the variant \"wilder\": xp_times has to be a number from 1 to 8",
		"the variant \"wilder\": abilities has to be a list [ ]"])
	eq("VAR", "... and the row whose variant is a number", RoomBook.problems(ed.p).filter(func(e: Array) -> bool: return e[0] == ROOM and "\"5" in e[1]).size(), 1)
	vp.show_id("wild")
	await frames(3)
	vp.show_id("wilder")
	await frames(3)
	await type(part("hp"), 14)
	await hit(part("add_shoot"))
	eq("VAR", "... the page shows them and changes them", [whole(now().hp), whole(now().abilities)], [14, [{"do": "shoot", "when": "every"}]])
	ed.close_values()
	ed.view.chosen.emit()
	await frames(3)
	eq("VAR", "... the tab as well", (part_of_room("variant") as OptionButton).text, "5 (does not fit)" if ed.p.at(RoomBook.ROOMS, keys + [at, "variant"]) is int else "5.0 (does not fit)")
	await undo_all()


func faults() -> Array:
	return RoomBook.problems(ed.p).filter(func(e: Array) -> bool: return e[0] == "").map(func(e: Array) -> String: return e[1])


func ability(i: int) -> Variant:
	var list = now().get("abilities")
	return whole(list[i]) if list is Array and i < list.size() else null


## Written by hand, and then something else is changed on the page: nothing of it gets lost
func by_hand() -> void:
	await choose("Values", "Enemy variants")
	var rock := {"do": "shoot", "when": "every", "shot": "rock1"}
	ed.p.put(V, ["dict"], {"name": "Dict", "kind": "StalA", "abilities": rock})
	vp.show_id("dict")
	await frames(3)
	eq("V08", "an ability without the brackets of a list is shown", vp._cards.get_child_count(), 1)
	eq("V08", "... and among the problems", faults(), ["the variant \"Dict\": abilities has to be a list [ ]"])
	await type(part("hp"), 20)
	eq("V08", "... another number is changed: it stays as it is written", whole(now()), {"name": "Dict", "kind": "StalA", "abilities": rock, "hp": 20})
	await type(part("0_flash"), 9)
	eq("V08", "... it is changed: now it has the brackets", whole(now().get("abilities")), [rock.merged({"flash": 9})])
	eq("V08", "... and nothing is wrong any more", faults(), [])
	var odd := {"do": "shoot", "when": "every", "count": "x", "note": "mine"}
	ed.p.put(V, ["list"], {"name": "List", "kind": "StalA", "note": [1], "speed": "x", "abilities": [5, odd, "word", {"do": "mend", "when": "landing"}]})
	vp.show_id("list")
	await frames(3)
	await type(part("hp"), 20)
	eq("V08", "what is no ability stays in the list", whole(now()), {"name": "List", "kind": "StalA", "note": [1], "speed": "x", "hp": 20, "abilities": [5, odd, "word", {"do": "mend", "when": "landing"}]})
	await type(part("0_gap"), 20)
	eq("V08", "... also when an ability is changed", whole(now().get("abilities")), [5, odd.merged({"gap": 20}), "word", {"do": "mend", "when": "landing"}])
	await type(part("1_hp"), 6)
	eq("V08", "... or the one after it", whole(now().get("abilities")), [5, odd.merged({"gap": 20}), "word", {"do": "mend", "when": "landing", "hp": 6}])
	await pick(part("0_when"), "wounded")
	eq("V08", "another moment: a word that the page does not know, and a wrong number, stay in the ability", ability(1), odd.merged({"gap": 20, "when": "wounded"}, true))
	await pick(part("0_do"), "burst")
	eq("V08", "another ability: the unknown word stays, what belongs to shots goes", ability(1), {"do": "burst", "when": "wounded", "note": "mine"})
	await hit(part("1_remove"))
	await hit(part("add_armour"))
	await hit(part("0_remove"))
	eq("V08", "removed and added: the rest stays", whole(now().get("abilities")), [5, "word", {"do": "armour"}])
	await hit(part("0_remove"))
	eq("V08", "... with no ability left too", whole(now().get("abilities")), [5, "word"])
	ed.p.put(V, ["text"], {"name": "Text", "kind": "StalA", "abilities": "shoot"})
	vp.show_id("text")
	await frames(3)
	await type(part("hp"), 20)
	eq("V08", "a word in place of the list stays", now().get("abilities"), "shoot")
	await hit(part("add_mend"))
	eq("V08", "... with an ability beside it as well", whole(now().get("abilities")), ["shoot", {"do": "mend", "when": "every"}])
	await undo_all()
	# one of the game's own, with a word of a person in its ability
	var fire: Array = built_in(V).fire_stalfos.abilities
	var noted := fire.duplicate(true)
	noted[0].note = "slower"
	ed.p.put(V, ["fire_stalfos", "abilities"], noted)
	vp.show_id("fire_stalfos")
	await frames(3)
	await type(part("hp"), 20)
	eq("V08", "one of the game's own: what a person wrote into its abilities stays", now().get("abilities"), noted)
	noted = fire.duplicate(true)
	noted[1].flash = -5
	ed.p.put(V, ["fire_stalfos", "abilities"], noted)
	await type(part("hp"), 21)
	eq("V08", "... a number outside its limits too", now().get("abilities"), ModProject.as_json(noted))
	# from is farther than to
	ed.p.put(V, ["ends"], {"name": "Ends", "kind": "StalA", "abilities": [{"do": "shoot", "when": "link_between", "from": 200, "to": 100}]})
	vp.show_id("ends")
	await frames(3)
	await type(part("0_count"), 3)
	eq("V08", "a change beside it does not move the two ends", ability(0), {"do": "shoot", "when": "link_between", "from": 200, "to": 100, "count": 3})
	await type(part("0_to"), 90)
	eq("V08", "... a change of one of them does", ability(0), {"do": "shoot", "when": "link_between", "from": 90, "to": 90, "count": 3})
	await undo_all()
	# numbers, words and names of an entry
	ed.p.put(V, ["wrong"], {"name": "Wrong", "kind": "StalA", "hp": "x", "xp": 100000, "speed": 9, "pal": "GREEN", "hard": "true", "for": 3, "areas": [1],
		"abilities": [{"do": "burst", "when": "blocked", "times": 9, "hspd": 90}, {"do": "shoot", "when": "every", "shot": "rock2", "dir": "down"}]})
	ed.p.put(V, ["bubble"], {"name": "Bubble", "kind": "BubbA", "abilities": [{"do": "armour"}]})
	eq("V11", "everything that the game leaves out", faults(), [
		"the variant \"Wrong\": hp has to be a number from 1 to 960",
		"the variant \"Wrong\": xp has to be a number from 0 to 9999",
		"the variant \"Wrong\": speed does nothing for this enemy",
		"the variant \"Wrong\": hard has to be true or false",
		"the variant \"Wrong\": the colour has to be one of ORG, RED, BLU, PUR",
		"the variant \"Wrong\": for has to be a list of versions",
		"the variant \"Wrong\": areas has to be a list of words",
		"the variant \"Wrong\": hspd has to be a number from 0 to 48",
		"the variant \"Wrong\": times has to be a number from 1 to 5",
		"the variant \"Wrong\": rock2 cannot fall",
		"the variant \"Bubble\": BubbA cannot have armour"])
	await undo_all()
	# as many times the health, and then a kind that has none
	vp.show_id("split_bot")
	await frames(3)
	await hit(vp._copy)
	vp._kind("BoBoA")
	await frames(3)
	eq("V11", "made from a kind without health and experience: nothing is left that the page cannot take off", [part("hp") == null, now().has("hp_times"), now().has("xp_times"), faults()], [true, false, false, []])
	await undo_all()
	# names
	var long := "A very long name that somebody wrote by hand, and it goes on for a while here"
	ed.p.put(V, ["long"], {"name": long, "kind": "StalA"})
	vp.show_id("long")
	await frames(3)
	await hit(part("name"))
	await click(vp.get_global_rect().end - Vector2(20, 40))
	await frames(3)
	eq("V13", "a long name is shown, and stays when its field is left", [(part("name") as LineEdit).text, now().name], [long, long])
	var forty := "A name with exactly forty letters in it."
	ed.p.put(V, ["forty"], {"name": forty, "kind": "StalA"})
	var names := [forty]
	for of: String in ["forty", "forty", "", "long", "long"]:      # "" = the copy that was made last
		if of != "":
			vp.show_id(of)
		await frames(3)
		await hit(vp._copy)
		eq("V13", "a copy has a name that no other has, not longer than the field takes", [now().name in names, now().name.length() <= 40, (part("name") as LineEdit).text == now().name], [false, true, true])
		names.append(now().name)
	await undo_all()
	# a name for the table that is empty
	var rooms: Dictionary = ed.p.data(RoomBook.ROOMS).duplicate(true)
	ed.p.put(V, [""], {"name": "Nameless", "kind": "StalA", "ver": 1})
	eq("V15", "the variant \"\" stands in no room", VariantBook.placed(ed.p, "").size(), 0)
	vp.id = ""
	vp.put("hp", 20)
	await frames(3)
	eq("V15", "... and a change of it changes none", [whole(now("").hp), ed.p.data(RoomBook.ROOMS) == rooms], [20, true])
	var keys := RoomBook.rows_keys(ed.p, ROOM)
	var at := stalfos_at()
	ed.p.put(RoomBook.ROOMS, keys + [at, "variant"], "")
	eq("V15", "... only where a row names it", VariantBook.placed(ed.p, ""), [[ROOM, keys + [at]]])
	# a list in place of the name in a row
	ed.p.put(RoomBook.ROOMS, keys + [at, "variant"], ["a", "b"])
	ed.close_values()
	ed.open_room(ROOM)
	await tab(1)
	await click(px(EntityBook.area(RoomBook.rows(ed.p, ROOM)[at]).get_center()))
	var o: OptionButton = part_of_room("variant")
	eq("V16", "a list as the variant of a row: the tab says that it does not fit", o.text if o != null else "", "[\"a\", \"b\"] (does not fit)")
	if o != null:
		await pick(o, null)
	eq("V16", "... and it can be taken off", RoomBook.rows(ed.p, ROOM)[at].has("variant"), false)
	await undo_all()


## A number is typed, and without Enter the mouse goes to something else on the page. Between press and release the page
## still shows what was there before the number.
func typed_and_chosen() -> void:
	await choose("Values", "Enemy variants")
	real = true
	for which: Array in [["0_count", "0_when", "after_attack"], ["0_flash", "0_do", "burst"], ["0_count", "0_shot", "fireball1"], ["hp", "0_when", "after_attack"],
			["0_count", "ver", 2], ["0_count", "pal", "BLU"], ["hp", "xp_times", true]]:
		vp.make("StalA", 1)
		await frames(4)
		await press(KEY_ENTER)
		await hit(part("add_shoot"))
		await frames(4)
		await digits(part(which[0]), 4)
		await pick(part(which[1]), which[2])
		var e := now()
		var of: Dictionary = e if which[0] == "hp" else e.abilities[0]
		var to: Variant = {"0_when": e.abilities[0].get("when"), "0_do": e.abilities[0].get("do"), "0_shot": e.abilities[0].get("shot"), "ver": whole(e.ver), "pal": e.get("pal"), "xp_times": e.has("xp_times")}[which[1]]
		eq("V09", "a number typed into %s, then %s is chosen: both count" % [which[0], which[1]], [whole(of.get(which[0].trim_prefix("0_"))), to], [4, which[2]])
		await undo_all()
	vp.make("StalA", 1)
	await frames(4)
	await press(KEY_ENTER)
	await hit(part("add_shoot"))
	await hit(part("add_mend"))
	await frames(4)
	await digits(part("0_count"), 4)
	await hit(part("1_remove"))
	eq("V09", "... then another ability is removed", whole(now().get("abilities")), [{"do": "shoot", "when": "every", "count": 4}])
	await digits(part("0_count"), 5)
	await hit(part("add_mend"))
	eq("V09", "... or added", whole(now().abilities), [{"do": "shoot", "when": "every", "count": 5}, {"do": "mend", "when": "every"}])
	real = false
	await undo_all()


## Another moment changes nobody who is brought: a version that is not written down is the first one
func who_is_brought() -> void:
	vp.make("StalA", 2)
	await frames(4)
	await press(KEY_ENTER)
	vp.add_ability("bring")
	await frames(4)
	vp.set_value(0, "what", "kind", "DoomA")
	await frames(4)
	eq("F1", "a Doomknocker is brought, and there is only one version of him", ability(0), {"do": "bring", "when": "every", "what": "DoomA"})
	await pick(part("0_when"), "dies")
	eq("F1", "... at another moment: still the same one", ability(0), {"do": "bring", "when": "dies", "what": "DoomA"})
	eq("F1", "... and the game can use it", faults(), [])
	await pick(part("0_do"), "shoot")
	await pick(part("0_do"), "bring")
	eq("F1", "chosen anew it is another of its own kind at first", ability(0), {"do": "bring", "when": "dies", "what": "StalA", "ver": 2})
	await undo_all()
	vp.show_id("ember_wosu")
	await frames(3)
	var fire: Array = whole(now().abilities)
	await pick(part("0_when"), "wounded")
	eq("F1", "a fire that somebody leaves names nobody at another moment", [ability(0).has("what"), ability(0).has("ver")], [false, false])
	await pick(part("0_when"), "dies")
	eq("F1", "... and set back it is the game's own again", whole(now().abilities), fire)
	await undo_all()


## A row with a version and a colour of its own goes from one variant to the next, in every order of three
func colours_come_back() -> void:
	var ids := {}
	for v: Array in [["plain", 1, null], ["blue", 1, "BLU"], ["second", 2, null], ["red", 2, "RED"]]:
		var e := {"name": v[0], "kind": "StalA", "ver": v[1]}
		if v[2] != null:
			e.pal = v[2]
		ed.p.put(V, ["c_" + v[0]], e)
		ids["c_" + v[0]] = v
	var at := stalfos_at()
	var first: Dictionary = RoomBook.rows(ed.p, ROOM)[at].duplicate(true)
	first.erase("variant")
	var with_colour := EntityBook.with(first, "pal", "PUR")
	var rows := []
	for ver: int in [1, 2]:
		for r: Dictionary in [first, with_colour]:
			rows.append(r.merged({"ver": ver}, true))
	var lost := []
	var other := []
	var names := ids.keys() + [null]
	for r: Dictionary in rows:
		for a in names:
			for b in names:
				for c in names:
					var out := r
					for i in [a, b, c]:
						out = VariantBook.with(ed.p, out, i)
						if i != null and [out.ver, out.get("pal")] != [ids[i][1], r.get("pal") if ids[i][2] == null else null]:
							other.append([r, a, b, c])
					out = VariantBook.with(ed.p, out, null)
					if whole(out) != whole(r):
						lost.append([r.ver, r.get("pal"), a, b, c])
	eq("V10", "three variants in any order, then None: the row is what it was", lost.slice(0, 3), [])
	eq("V10", "... and under each it has that one's version, and its own colour where that one has none", other.slice(0, 3), [])
	# in the tab, with a step back in between
	var keys := RoomBook.rows_keys(ed.p, ROOM)
	var own: Dictionary = ModProject.as_json(rows[3])
	ed.p.put(RoomBook.ROOMS, keys + [at], own)
	ed.close_values()
	ed.open_room(ROOM)
	await tab(1)
	ed.view.sel.assign([at])
	ed.view.chosen.emit()
	await frames(3)
	await pick(part_of_room("variant"), "c_plain")
	await pick(part_of_room("variant"), "c_blue")
	await press(KEY_Z, true)
	await pick(part_of_room("variant"), "c_blue")
	eq("V10", "in the tab: the colour of the row waits in \"was\"", [RoomBook.rows(ed.p, ROOM)[at].has("pal"), whole(RoomBook.rows(ed.p, ROOM)[at].get("was"))], [false, {"ver": 2, "pal": "PUR"}])
	await pick(part_of_room("variant"), null)
	eq("V10", "... None: the row is what it was", RoomBook.rows(ed.p, ROOM)[at], own)
	# a colour that is given to the row under a variant without one is the row's own
	await pick(part_of_room("variant"), "c_plain")
	var chosen := EntityBook.with(RoomBook.rows(ed.p, ROOM)[at], "pal", "ORG")
	ed.p.put(RoomBook.ROOMS, keys + [at], chosen)
	await frames(3)
	await pick(part_of_room("variant"), "c_red")
	await pick(part_of_room("variant"), null)
	eq("V10", "a colour chosen meanwhile counts", RoomBook.rows(ed.p, ROOM)[at].get("pal"), "ORG")
	eq("V10", "... also beside a \"was\" that has another one", VariantBook.with(ed.p, chosen.merged({"was": {"ver": 2.0, "pal": "PUR"}}, true), null).get("pal"), "ORG")
	# the variant itself gets a colour, and loses it
	ed.p.put(RoomBook.ROOMS, keys + [at], own)
	await frames(3)
	await pick(part_of_room("variant"), "c_plain")
	await choose("Values", "Enemy variants")
	vp.show_id("c_plain")
	await frames(3)
	await pick(part("pal"), "RED")
	eq("V10", "the variant gets a colour: its rows give theirs away", RoomBook.rows(ed.p, ROOM)[at].has("pal"), false)
	await type(part("hp"), 20)
	await pick(part("pal"), null)
	eq("V10", "... it has none any more: they have theirs again", [RoomBook.rows(ed.p, ROOM)[at].get("pal"), RoomBook.rows(ed.p, ROOM)[at].get("extras")], ["PUR", own.extras])
	await hit(vp._delete)
	eq("V10", "... and deleted: the row is what it was", RoomBook.rows(ed.p, ROOM)[at], own)
	# what a person wrote as version or as "was"
	var text := own.merged({"ver": "2"}, true)
	eq("V08", "a version written as a word comes back as that", VariantBook.with(ed.p, VariantBook.with(ed.p, text, "c_red"), null).get("ver"), "2")
	eq("F2", "... also after a variant of version 1", [VariantBook.version(VariantBook.entry(ed.p, "c_plain")), VariantBook.with(ed.p, VariantBook.with(ed.p, text, "c_plain"), null).get("ver")], [1, "2"])
	eq("V08", "\"was\" that is no table is left alone", VariantBook.with(ed.p, own.merged({"was": "blue once"}), null).get("was"), "blue once")
	await undo_all()


## A Bot only hops, a Mago appears and fades in the air (Bot_update.gml, Mago_update.gml): some moments never come for them
func never() -> void:
	await choose("Values", "Enemy variants")
	for t: Array in [["Bot_A", "after_attack", "This never comes: Bot has no attack that ends"], ["MagoA", "landing", "This never comes: Mago never lands"],
			["MagoA", "after_attack", ""], ["TektA", "landing", ""], ["Bot_A", "every", ""]]:
		vp.make(t[0], 1)
		await frames(3)
		await hit(part("add_shoot"))
		await pick(part("0_when"), t[1])
		eq("V17", "%s, %s: is it said that this never comes" % [t[0], t[1]], [(part("0_hint") as Label).text, (part("0_hint") as Label).visible], [t[2], t[2] != ""])
		eq("V17", "... the problems too", faults(), ["the variant \"%s\", ability \"Shoot\": %s" % [now().name, t[2]]] if t[2] != "" else [])
		await undo_all()


func deleted() -> void:
	var original: Array = built_in(RoomBook.ROOMS).tiles[RoomBook.tile(ed.p, ROOM)].spawns
	await choose("Values", "Enemy variants")
	vp.show_id(knight)
	await frames(3)
	await hit(vp._delete)
	eq("VAR", "deleted: it is gone, and those in the rooms are ordinary ones", [now(knight), RoomBook.rows(ed.p, ROOM)[stalfos_at()].has("variant"), RoomBook.rows(ed.p, "_PalcA_8")[-1].has("variant")], [{}, false, false])
	await press(KEY_Z, true)
	eq("VAR", "undo brings all of it back", [now(knight).name, RoomBook.rows(ed.p, ROOM)[stalfos_at()].variant, RoomBook.rows(ed.p, "_PalcA_8")[-1].variant], ["Orange Knight", knight, knight])
	await press(KEY_Y, true)
	await press(KEY_S, true)
	eq("VAR", "saved: no table of variants is left", files(mod_dir).has("data/variants.json"), false)
	# None in the tab: the row is the original's again
	ed.close_values()
	ed.open_room("_PalcA_8")
	await tab(1)
	var first: Array = RoomBook.rows(ed.p, "_PalcA_8").duplicate(true)
	ed.view.sel.assign([first.size() - 1])
	ed.view.chosen.emit()
	await frames(3)
	await pick(part_of_room("variant"), "fire_stalfos")
	eq("VAR", "one of the game's own in a room", RoomBook.rows(ed.p, "_PalcA_8")[-1].get("variant"), "fire_stalfos")
	await pick(part_of_room("variant"), null)
	eq("VAR", "None: it is as before", RoomBook.rows(ed.p, "_PalcA_8"), first)
	# a second version with a colour of its own takes the variant's, and has both back afterwards
	var blue: Dictionary = first.filter(func(x: Dictionary) -> bool: return x.obj == "StalA")[0].duplicate(true)
	blue.ver = 2
	blue = EntityBook.with(blue, "pal", "PUR")
	var fire := VariantBook.with(ed.p, blue, "fire_stalfos")
	eq("VAR", "version and colour are the variant's", [fire.ver, fire.has("pal"), fire.was], [1, false, {"ver": 2, "pal": "PUR"}])
	var hollow := VariantBook.with(ed.p, fire, "hollow_stalfos")
	eq("VAR", "another one: it still knows the first", [hollow.ver, hollow.was], [2, {"ver": 2, "pal": "PUR"}])
	eq("VAR", "None: its own version and colour are back", whole(VariantBook.with(ed.p, hollow, null)), whole(blue))
	eq("VAR", "nobody else in the palace was touched", RoomBook.rows(ed.p, ROOM).size(), original.size())


# ------------------------------------------------------------------ the window
func fits_in_the_window() -> void:
	await choose("Values", "Enemy variants")
	vp.make("LowdA", 1)                        # all numbers, and one card of each kind
	vp.put("name", "A name with exactly forty letters in it.")
	for b: String in EnemyVariant.BLOCKS:
		vp.put_ability(VariantBook.abilities(now()).size(), VariantBook.new_ability(b, now()))
	vp.put_ability(0, VariantBook.changed(now().abilities[0], "when", "link_between", now()))
	for s: Vector2i in [Vector2i(1280, 720), Vector2i(1000, 600)]:
		get_root().size = s
		await frames(6)
		var cut := []
		var scroll: ScrollContainer = vp._cards.get_parent()
		for c: Control in vp.find_children("*", "Control", true, false):
			if not c.is_visible_in_tree() or c is ScrollBar or c.get_parent() is ScrollBar:
				continue
			var r := c.get_global_rect()
			var least := c.get_combined_minimum_size()
			var low := r.end.y > s.y - 20 and not scroll.is_ancestor_of(c)
			if r.position.x < 0 or r.end.x > s.x or low or c.size.x + 0.5 < least.x or c.size.y + 0.5 < least.y:
				cut.append([c.name, c.get_class(), c.get("text"), r])
		eq("VAR", "%d x %d: nothing is cut off" % [s.x, s.y], cut.slice(0, 5), [])
		var last: Control = vp._cards.get_child(-1)
		await at_mid(last)
		eq("VAR", "... the last ability can be reached, with room to see one", [scroll.get_global_rect().grow(1).has_point(last.get_global_rect().get_center()), scroll.size.y >= 120], [true, true])
	get_root().size = Vector2i(1280, 720)
	await undo_all()


# ------------------------------------------------------------------ the game
## A room with a variant is played. What it does there, hard_variants.gd looks at; here only that the row arrives.
func played() -> void:
	ed.close_values()
	vp.make("StalA", 1)
	var id := vp.id
	vp.put("hp", 21)
	vp.put("pal", "BLU")
	var at := stalfos_at()
	var keys := RoomBook.rows_keys(ed.p, ROOM)
	ed.p.put(RoomBook.ROOMS, keys + [at], VariantBook.with(ed.p, RoomBook.rows(ed.p, ROOM)[at], id))
	ed.p.put(RoomBook.ROOMS, keys + [at, "trigger"], "PRIO")
	eq("VAR", "saved", ed.p.save(), "")
	ed.queue_free()
	await frames(3)
	ModInfo.edit = false
	ModFiles.set_roots([mod_dir])
	var main := boot_main()
	enter(main, ROOM)
	settle(main)
	var all := main.find_children("*", "", true, false).filter(func(c: Node) -> bool: return c is GameObj and c.own_of == "StalA:1")
	var mine := all.filter(func(c: GameObj) -> bool: return c.max_hp == 21)
	eq("VAR", "the game makes it: 21 health, blue; the others are as ever", [mine.size(), mine[0]._mob_idx if not mine.is_empty() else "", all.filter(func(c: GameObj) -> bool: return c.max_hp == 8 and c._mob_idx == "RED").size()], [1, "BLU", all.size() - 1])
	main.queue_free()
	await process_frame
