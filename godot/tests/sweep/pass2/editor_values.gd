extends "res://tests/sweep/pass2/editor_rooms.gd"
## The numbers of the game (data/balance.json, Balance) and the editor's page for them, with the menus at the top.
## The built-in table must say what the constants say, which come from the GML.

const B := "res://data/balance.json"
const C := "res://data/combat.json"
var page: ValuesPage


func run() -> void:
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	mod_dir = place + "/mods/testmod"
	built_in_numbers()
	await open_editor()
	page = ed.values
	await menus()
	await link()
	await enemies()
	await tables()
	await in_the_game()
	bad_numbers()
	await another()
	await by_hand()
	put_away(place)
	ModFiles.set_roots([])


func built_in_numbers() -> void:
	eq("VAL", "built in: experience as in f_init.gml", Balance.level_costs(Player.DG_XP_NEXT), Player.DG_XP_NEXT)
	var costs := []
	for n in StatTables.SPELL_COST_DEFAULT.size():
		costs.append(range(1, 10).map(func(l: int) -> int: return Balance.spell_cost(n, l, -1) if n in range(1, 9) else StatTables.SPELL_COST_DEFAULT[n][l - 1]))
	eq("VAL", "... magic as in init_data_spells_1a.gml", costs, StatTables.SPELL_COST_DEFAULT)
	eq("VAL", "... bags", range(1, 11).map(ItemPickup.pbag_xp), ItemPickup.PBAG_XP.values())
	eq("VAL", "... jars: all, 1, 1, all (get_jar_restore_dur.gml)", range(0, 6).map(ItemPickup.jar_restore_dur), [0, 48, 16, 16, 48, 0])
	eq("VAL", "... draining enemies", range(0, 3).map(func(i: int) -> int: return Balance.number(["drain", i], -1, 0, 9999)), Player.XP_DRAIN.slice(1))
	var d := SaveGame._new_file("LINK    ", 1, {}, {})
	eq("VAL", "... a new file: 3 hearts, 3 bottles, 3 lives, level 1, nothing else",
		[d.hp, d.mp, d.hp_max, d.mp_max, d.cont_pieces_hp, d.cont_pieces_mp, d.lives, d.xp, d.items, d.spells, d.skills, d.atk, d.mag, d.lif],
		[96, 96, 96, 96, 9, 9, 3, 0, 0, 0, 0, 1, 1, 1])
	eq("VAL", "... and nothing about any enemy", Balance._at(["enemies"]), {})


## The middle of a control, moved into sight if it is not
func at_mid(c: Control) -> Vector2:
	var n := c.get_parent()
	while n != null:
		if n is ScrollContainer:
			n.ensure_control_visible(c)
		n = n.get_parent()
	await frames()
	return c.get_global_rect().get_center()


## A number typed into a field, with Enter
func type(c: SpinBox, n: int) -> void:
	var l := c.get_line_edit()
	await click(await at_mid(l))
	l.select_all()
	for ch in str(n):
		var e := InputEventKey.new()
		e.unicode = ch.unicode_at(0)
		e.keycode = ch.unicode_at(0) as Key
		e.pressed = true
		get_root().push_input(e)
	await press(KEY_ENTER)
	await frames()


func cell(path: String, keys: Array) -> SpinBox:
	for e in page.cells:
		if e[1] == path and e[2] == keys:
			return e[0]
	return null


func choose(menu: String, text: String) -> void:
	var m: PopupMenu = ed.menu.menus[menu]
	m.about_to_popup.emit()
	for i in m.item_count:
		if m.get_item_text(i) == text:
			if m.is_item_disabled(i):
				note("%s is off" % text)
				return
			m.index_pressed.emit(i)
			await frames(3)
			return
	eq("VAL", "there is an entry " + text, false, true)


func menus() -> void:
	eq("VAL", "the menus", ed.menu.menus.keys(), ["File", "Edit", "View", "Room", "Values", "Play", "Help"])
	var bar := ed.menu.get_global_rect()
	eq("VAL", "... stand at the top over the whole of the window", [bar.position.y < 10, bar.size.x > get_root().size.x - 40, bar.size.y > 15], [true, true, true])
	var v := ed.view
	for t in [["Walls", "show_walls"], ["Grid", "show_grid"], ["Entities", "show_things"], ["Size of the screen", "show_view"]]:
		var was: bool = v.get(t[1])
		await choose("View", t[0])
		var m: PopupMenu = ed.menu.menus.View
		m.about_to_popup.emit()
		var i := range(m.item_count).filter(func(n: int) -> bool: return m.get_item_text(n) == t[0])[0] as int
		eq("VAL", "View, %s: the room, the button and the check mark agree" % t[0], [v.get(t[1]), ed._top[t[1]].button_pressed, m.is_item_checked(i)], [not was, not was, not was])
		await choose("View", t[0])
	var z := v.zoom
	await choose("View", "Larger")
	var large := v.zoom
	await choose("View", "Smaller")
	eq("VAL", "larger and smaller again", [large > z, v.zoom], [true, z])
	for i in 4:
		await choose("Room", ["Tiles", "Entities", "Doors", "Name, size, music, light"][i])
		eq("VAL", "Room, tab %d" % i, ed._tabs.current_tab, i)
	var n := RoomBook.all(ed.p).size()
	await choose("Room", "Copy this room")
	eq("VAL", "a copy of the room, and Undo takes it back", RoomBook.all(ed.p).size(), n + 1)
	await choose("Edit", "Undo")
	eq("VAL", "... by the menu", [RoomBook.all(ed.p).size(), ed.p.can_undo()], [n, false])
	await choose("Room", "Entities")
	await choose("Edit", "Select everything")
	eq("VAL", "everything in the room is selected", v.sel.size(), RoomBook.rows(ed.p, v.room).size())
	await choose("File", "Look for problems")
	eq("VAL", "problems are looked for", [ed._tabs.current_tab, ed._panels[4]._list.item_count > 0], [4, true])
	await press(KEY_Z, true)
	eq("VAL", "a key of a menu counts once and not twice", ed.p.can_redo(), true)
	for i in 5:
		await choose("Values", ["Link: levels, experience, start", "Enemies, traps, shots", "Damage", "Magic", "Items"][i])
		eq("VAL", "Values, page %d is open in place of the room" % i, [page.visible, ed._split.visible, page.tabs.current_tab], [true, false, i])
	await press(KEY_ESCAPE)
	eq("VAL", "Esc brings the room back", [page.visible, ed._split.visible], [false, true])


func link() -> void:
	await choose("Values", "Link: levels, experience, start")
	await type(cell(B, ["levels", "attack", 0]), 40)
	await type(cell(B, ["levels", "life", 7]), 777)
	await type(cell(C, ["attack_damage", 1]), 11)
	eq("VAL", "typed numbers are in the tables", [ed.p.at(B, ["levels", "attack", 0]), ed.p.at(B, ["levels", "life", 7]), ed.p.at(C, ["attack_damage", 1])], [40, 777, 11].map(func(x: int) -> float: return float(x)))
	eq("VAL", "... green, with the original's number beside the mouse",
		[cell(B, ["levels", "attack", 0]).get_line_edit().get_theme_color("font_color"), cell(B, ["levels", "attack", 0]).tooltip_text, cell(B, ["levels", "attack", 1]).get_line_edit().get_theme_color("font_color") == Editor.MINE],
		[Editor.MINE, "Original: 200", false])
	await press(KEY_Z, true)
	eq("VAL", "undo", [ed.p.at(C, ["attack_damage", 1]), cell(C, ["attack_damage", 1]).value], [2.0, 2.0])
	await press(KEY_Y, true)
	eq("VAL", "redo", [ed.p.at(C, ["attack_damage", 1]), cell(C, ["attack_damage", 1]).value], [11.0, 11.0])
	for e in [["attack", 3], ["magic", 2], ["life", 4], ["hearts", 5], ["bottles", 1], ["lives", 7], ["xp", 25]]:
		await type(cell(B, ["start", e[0]]), e[1])
	for e in page.checks:
		if e[2] in ["CANDLE", "FEATHER", "JUMP", "UP"]:
			await click(await at_mid(e[0]))
	eq("VAL", "what Link starts with", ed.p.at(B, ["start"]), {"attack": 3.0, "magic": 2.0, "life": 4.0, "hearts": 5.0, "bottles": 1.0, "lives": 7.0, "xp": 25.0,
		"items": ["CANDLE", "FEATHER"], "spells": ["JUMP"], "skills": ["UP"]})


func enemies() -> void:
	await choose("Values", "Enemies, traps, shots")
	eq("VAL", "many are in the list, all with a name", [page.objs.size() > 90, page.objs.filter(func(o: String) -> bool: return ValuesPage.title(o) == o and not o in ["Tyell", "Eyenocc", "Blooby", "Snaraa", "Stallakk", "Wheep", "Axe", "Bolo", "Boomerang", "Spear"])], [true, []])
	page.show_obj("IrKnA")
	await frames(3)
	var f := func(n: String) -> Control: return page._table.find_child(n, true, false)
	await type(f.call("hp_2"), 90)
	await type(f.call("attack_2"), 7)
	await type(f.call("xp_2"), 1234)
	page.put("IrKnA", "2", "beam", true)
	page.put("IrKnA", "2", "colour", "PUR")
	page.put("IrKnA", "2", "drop", 1)
	eq("VAL", "a red Iron Knuckle", ed.p.at(B, ["enemies"]), {"IrKnA": {"2": {"hp": 90.0, "attack": 7.0, "xp": 1234.0, "beam": true, "colour": "PUR", "drop": 1.0}}})
	await type(f.call("attack_2"), 4)
	eq("VAL", "the original's number typed: nothing is written about it", ed.p.at(B, ["enemies", "IrKnA", "2"]).has("attack"), false)
	page.put("Bot_A", "1", "hp", 3)
	eq("VAL", "... but where it differs by area, it is", ed.p.at(B, ["enemies", "Bot_A"]), {"1": {"hp": 3.0}})
	page.put("Bot_A", "1", "hp", null)
	eq("VAL", "taken back: nothing is left of it", ed.p.at(B, ["enemies"]).keys(), ["IrKnA"])
	page.put("Fireball1", "1", "attack", 8)
	page.put("Barba01", "1", "hp", 50)
	var odd := []
	var n := 0
	for o: String in page.objs.duplicate():
		page.show_obj(o)
		for v in page.versions(o):
			for x in page.fields(o, v):
				n += 1
				if page._table.find_child("%s_%s" % [x, v], true, false) == null or page.original(o, v, x)[1] == "":
					odd.append([o, v, x])
	eq("VAL", "%d fields of all of them can be shown" % n, [odd, n > 600], [[], true])
	ed.close_values()
	await choose("Room", "Entities")
	ed.open_room("_PalcA_3")
	var rows := RoomBook.rows(ed.p, "_PalcA_3")
	var at := range(rows.size()).filter(func(i: int) -> bool: return not page.versions(rows[i].obj).is_empty())
	ed.view.sel.assign([at[0]])
	ed.view.chosen.emit()
	await frames(3)
	for b in ed._panels[1]._box.find_children("*", "Button", true, false):
		if b.text == "Values of all of this kind":
			b.pressed.emit()
	eq("VAL", "from an entity in the room to its values", [page.visible, page.obj], [true, rows[at[0]].obj])


func tables() -> void:
	await choose("Values", "Damage")
	await type(cell(C, ["enemy_damage", 3, 0]), 200)
	await choose("Values", "Magic")
	await type(cell(B, ["spells", "SHIELD", 0]), 5)
	await type(cell(B, ["spells", "FIRE", 8]), 99)
	page._reset()
	eq("VAL", "the whole page as in the original", ed.p.at(B, ["spells"]), ed.p.own_at(B, ["spells"]))
	await press(KEY_Z, true)
	eq("VAL", "... which is one step for undo", [ed.p.at(B, ["spells", "SHIELD", 0]), ed.p.at(B, ["spells", "FIRE", 8])], [5.0, 99.0])
	await choose("Values", "Items")
	await type(cell(B, ["bags", 0]), 75)
	await type(cell(B, ["jars", 1]), 3)
	await type(cell(B, ["drain", 0]), 1)
	await press(KEY_S, true)
	eq("VAL", "saved: only these two tables beside mod.json", files(mod_dir), ["mod.json", "data/balance.json", "data/combat.json"])
	var b: Dictionary = saved("data/balance.json")
	eq("VAL", "... with what differs", [b.keys(), b.levels.keys(), b.spells.keys(), b.enemies.keys(), saved("data/combat.json").keys()],
		[["levels", "spells", "start", "bags", "jars", "drain", "enemies"], ["attack", "life"], ["SHIELD", "FIRE"], ["IrKnA", "Fireball1", "Barba01"], ["attack_damage", "enemy_damage"]])


## The game with these files
func in_the_game() -> void:
	ed.close_values()
	ModFiles.set_roots([mod_dir])
	CombatData._d = {}
	Player.reset_xp_table()
	eq("VAL", "experience for the next level", [Player.dg_xp_next[0].slice(1, 4), Player.dg_xp_next[2][8]], [[40, 500, 1000], 777])
	Player.level_mag = 1
	Player.items = 0
	eq("VAL", "the shield spell costs 5 at level 1 and 48 at level 2", [StatTables.spell_cost_for(1, 1), StatTables.spell_cost_for(1, 2), StatTables.spell_cost_for(16, 9)], [5, 48, 99])
	StatTables.ensure_live_spell_cost()
	eq("VAL", "... also as the start of a randomized file", [StatTables.spell_cost[1][0], StatTables.spell_cost[5][8], StatTables.spell_cost[9][0]], [5, 99, 96])
	StatTables.reset()
	eq("VAL", "bags and jars", [ItemPickup.pbag_xp(1), ItemPickup.pbag_xp(2), ItemPickup.jar_restore_dur(2)], [75, 100, 48])
	SaveGame.current_slot = 1
	SaveGame.register_slot(1, "HERO    ", 1, {}, {})
	SaveGame.load_save()
	eq("VAL", "a new game: levels, containers, lives, experience, things",
		[Player.atk_level, Player.level_mag, Player.level_lif, Player.HP_MAX, Player.hp, Player.MP_MAX, Player.lives, Player.xp, Player.items, Player.spells_learned, Player.skills],
		[3, 2, 4, 160, 160, 32, 7, 25, 1 | 134217728, 2, 2])
	Player.xp = 30
	SaveGame.save("WestA_000")
	Player.cont_pieces_mp = 9
	SaveGame.load_save()
	eq("VAL", "... and one magic container is still one after loading", [Player.MP_MAX, Player.xp], [32, 30])
	Player.atk_level = 1
	Player.level_lif = 1
	eq("VAL", "the sword takes 11 at level 1", Player.sword_power(), 11)
	Player.atk_level = 5
	Player.level_mag = 6
	Player.hp = 1
	Player.lives = 1
	ModInfo.edit = false
	var main := boot_main()
	eq("VAL", "a trial without a file has it as well", [Player.atk_level, Player.HP_MAX, Player.hp, Player.lives, Player.items], [3, 160, 160, 7, 134217729])
	Player.atk_level = 1
	Player.xp = 40
	Player.recompute_xp_next_on_load()
	Player.xp = 45
	Player.xp_next = 40
	Player.apply_level(0)
	eq("VAL", "the attack level for 40 points", [Player.atk_level, Player.xp], [2, 5])
	enter(main, "_PalcA_3")
	settle(main)
	Player.level_lif = 1
	Player.hp = 160
	Player.items = 0
	Player.spells_active = 0
	main.player.iframes_timer = 0
	Player.xp_drain = 0
	main.player.take_damage_from(main.player.xl, false, 3)
	eq("VAL", "a hit of strength 3 takes 200: he is dead of it", Player.hp <= 0, true)
	var k := EnemyWalker.make("IrKnA", 2)
	k.set_combat("IrKnA", 2)
	eq("VAL", "the red Iron Knuckle", [k.max_hp, k.cur_hp, k.xp_award, k.attack_level, k.react_proj & 0x101, k._mob_idx, CombatData.drop_class("IrKnA", 2)], [90, 90, 1234, 4, 1, "PUR", 1])
	k.free()
	k = EnemyWalker.make("IrKnA", 1)
	k.set_combat("IrKnA", 1)
	eq("VAL", "... the orange one is as ever", [k.max_hp, k.xp_award, k.attack_level, k.react_proj, k._mob_idx, CombatData.drop_class("IrKnA", 1)], [16, 50, 3, 65280, "ORG", 2])
	k.free()
	var boss := BossBarba.new()
	eq("VAL", "Barba has 50", [boss.max_hp, boss.cur_hp], [50, 50])
	boss.free()
	main.queue_free()
	await process_frame


## What somebody writes by hand
func bad_numbers() -> void:
	ModProject.write(mod_dir + "/data/balance.json", JSON.stringify({"levels": {"attack": [0, 700, 99999], "magic": ["x", 700]}, "spells": 5, "start": {"hearts": 40, "lives": -1, "items": "SWORD", "spells": ["NONE", 7]}, "bags": {},
		"enemies": {"IrKnA": {"1": {"hp": 0, "xp": -4, "attack": 99, "sword": 1, "colour": "GREEN", "what": 1}, "2": 7}, "Bot_A": []}}))
	ModFiles.set_roots([mod_dir])
	eq("VAL", "numbers out of range are brought into it, the rest is the original's", [Balance.level_costs(Player.DG_XP_NEXT)[0].slice(0, 5), Balance.level_costs(Player.DG_XP_NEXT)[1][1], Balance.spell_cost(1, 1, 64), ItemPickup.pbag_xp(1)],
		[[100, 1, 700, 9999, 2000], 100, 64, 50])
	var d := SaveGame._new_file("LINK    ", 1, {}, {})
	eq("VAL", "... for a new game", [d.hp_max, d.lives, d.items, d.spells], [288, 1, 0, 0])
	eq("VAL", "... and for enemies", [Balance.of("IrKnA", 1), Balance.of("IrKnA", 2), Balance.of("Bot_A", 1), Balance.of("Nobody", 1)], [{"hp": 1, "xp": 0, "attack": 15}, {}, {}, {}])


## File, Another adventure
func another() -> void:
	ModInfo.edit = true
	ModFiles.set_roots([mod_dir])
	var old := ed
	await choose("File", "Another adventure...")
	await frames(3)
	var now: Editor = null
	for c in get_root().get_children():
		if c is Editor and c != old:
			now = c
	eq("VAL", "the list of adventures is there again", [is_instance_valid(old), now != null and now.has_node("Start")], [false, true])
	if now == null:
		return
	# "Extract all" of Windows puts the folder of a zip into another one of that name
	ModProject.write(place + "/mods/deep/deep/mod.json", "{}")
	now._open_from_start("deep")
	eq("VG-1", "an adventure one folder too deep: said, not opened as an empty one", [now.has_node("Start"), "put what is in deep/deep into deep" in now._status.text, FileAccess.file_exists(place + "/mods/deep/mod.json")],
		[true, true, false])
	ModInfo.edit_name = "deep"
	var by_name: Editor = load("res://editor/editor.tscn").instantiate()
	get_root().add_child(by_name)
	eq("VG-1", "... also with --edit deep", [by_name.has_node("Start"), "one folder too deep" in by_name._status.text, FileAccess.file_exists(place + "/mods/deep/mod.json")], [true, true, false])
	by_name._open_from_start("second")         # from there one that works can be opened
	await frames(3)
	eq("VG-1", "... and the list is there to choose another one", by_name.p.name, "second")
	by_name.queue_free()
	await process_frame
	ModInfo.edit_name = ""
	now._open_from_start("second")
	await frames(3)
	eq("VAL", "... and another one opens, without the numbers of the first", [now.p.name, now.p.at(B, ["enemies"]), now.p.at(C, ["attack_damage", 1])], ["second", {}, 2.0])
	now.queue_free()
	await process_frame


## A table written by hand on the page of values: too short, and with something else in the place of a number, a list
## or a table. The page shows the original's for it and takes new values.
func by_hand() -> void:
	mod_dir = place + "/mods/hand"
	ModProject.write(mod_dir + "/mod.json", "{}")
	ModProject.write(mod_dir + "/data/balance.json", JSON.stringify({"levels": {"attack": [300]}, "bags": [7, 8], "enemies": {"IrKnA": 7, "Bot_A": {"1": 5, "2": {"hp": "x", "xp": 44, "beam": 1, "colour": 3}}}}))
	ModInfo.edit_name = "hand"
	ed = load("res://editor/editor.tscn").instantiate()
	get_root().add_child(ed)
	await frames(8)
	page = ed.values
	await choose("Values", "Link: levels, experience, start")
	var shown := func(path: String, key: Array) -> Array: return [cell(path, key).value, cell(path, key).get_line_edit().text, cell(path, key).tooltip_text]
	eq("V30", "a list that is too short: what is missing is the original's", [shown.call(B, ["levels", "attack", 0]), shown.call(B, ["levels", "attack", 1]), shown.call(B, ["levels", "attack", 7])],
		[[300.0, "300", "Original: 200"], [500.0, "500", "Original: 500"], [9900.0, "9900", "Original: 9900"]])
	await type(cell(B, ["levels", "attack", 2]), 650)
	eq("V30", "... and a number behind its end can be set", ed.p.at(B, ["levels", "attack"]), [300.0, 500.0, 650.0] + ed.p.own_at(B, ["levels", "attack"]).slice(3))
	await press(KEY_Z, true)
	eq("V30", "... which is one step for undo", [ed.p.at(B, ["levels", "attack"]), ed.p.can_undo()], [[300.0], false])
	await press(KEY_Y, true)
	await choose("Values", "Items")
	await type(cell(B, ["bags", 9]), 5)
	page._reset()
	eq("V30", "... and the whole page be as in the original", ed.p.at(B, ["bags"]), ed.p.own_at(B, ["bags"]))
	await hand_enemies()
	# the rest is taken out by ModFiles before it gets here; the page must not need that
	ed.p.put(B, [], {"levels": 3, "spells": {"SHIELD": 5, "JUMP": [null, {}, "x"]}, "start": {"items": "SWORD", "skills": [1, {}, "UP"], "hearts": "many", "lives": []}, "bags": [1, "x"], "jars": {}, "enemies": 7})
	ed.p.put(C, ["attack_damage"], [0, "x"])
	ed.p.put(C, ["enemy_damage"], [[1], 2])
	await choose("Values", "Link: levels, experience, start")
	var odd := []
	for e in page.cells:
		var now := int(e[0].value)
		var want := int(ed.p.own_at(e[1], e[2]))
		if e[1] == B and e[2] == ["bags", 0]:
			want = 1
		if now != want and not e[2] == ["enemy_damage", 0, 0]:
			odd.append([e[2], now, want])
	eq("V11", "words, lists and tables where a number belongs: the original's are shown", odd, [])
	eq("V11", "... and of a list of names what is a name", page.checks.filter(func(e: Array) -> bool: return e[0].button_pressed).map(func(e: Array) -> String: return e[2]), ["UP"])
	await type(cell(B, ["levels", "magic", 1]), 77)
	await type(cell(B, ["start", "hearts"]), 6)
	await type(cell(C, ["attack_damage", 3]), 12)
	for e in page.checks:
		if e[2] in ["CANDLE", "JUMP"]:
			await click(await at_mid(e[0]))
	await choose("Values", "Damage")
	await type(cell(C, ["enemy_damage", 2, 4]), 9)
	await choose("Values", "Magic")
	await type(cell(B, ["spells", "SHIELD", 1]), 9)
	await type(cell(B, ["spells", "JUMP", 0]), 9)
	eq("V11", "... every one of them takes a new value", [ed.p.at(B, ["levels", "magic", 1]), ed.p.at(B, ["start", "hearts"]), ed.p.at(B, ["start", "items"]), ed.p.at(B, ["start", "spells"]),
		ed.p.at(C, ["attack_damage", 3]), ed.p.at(C, ["enemy_damage", 2, 4]), ed.p.at(B, ["spells", "SHIELD", 1]), ed.p.at(B, ["spells", "JUMP", 0])],
		[77.0, 6.0, ["CANDLE"], ["JUMP"], 12.0, 9.0, 9.0, 9.0])
	await hand_enemies()
	await press(KEY_S, true)
	ModFiles.set_roots([mod_dir])
	eq("V11", "... and the game has them", [Balance.level_costs(Player.DG_XP_NEXT)[1].slice(1, 4), Balance.spell_cost(2, 1, -1), Balance.of("IrKnA", 2)],
		[[100, 77, 700], 9, {"hp": 90}])
	ed.queue_free()
	await process_frame


func hand_enemies() -> void:
	await choose("Values", "Enemies, traps, shots")
	page.show_obj("IrKnA")
	await frames(3)
	var f := func(n: String) -> Control: return page._table.find_child(n, true, false)
	eq("V11", "a number in the place of an enemy: the original's are shown", [f.call("hp_1").value, f.call("hp_2").value, f.call("beam_2").selected], [16.0, 24.0, 0])
	await type(f.call("hp_2"), 90)
	eq("V11", "... and he gets a new value", ed.p.at(B, ["enemies", "IrKnA"]), {"2": {"hp": 90.0}})
	page.show_obj("Bot_A")
	await frames(3)
	var there: bool = ed.p.at(B, ["enemies", "Bot_A"]) != null
	eq("V11", "a version that is a number, and words in the place of numbers", [f.call("hp_1").value, f.call("hp_2").value, f.call("xp_2").value, f.call("beam_2").selected, f.call("colour_2").selected],
		[3.0, 3.0, 44.0 if there else 2.0, 0, 0])
	page.put("Bot_A", "1", "hp", 6)
	eq("V11", "... one of them set", ed.p.at(B, ["enemies", "Bot_A", "1"]), {"hp": 6.0})
	page._reset()
	eq("V11", "... and all of it taken back", ed.p.at(B, ["enemies"]), {"IrKnA": {"2": {"hp": 90.0}}})
