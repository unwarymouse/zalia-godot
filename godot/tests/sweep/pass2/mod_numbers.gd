extends "res://tests/sweep/pass2/base.gd"
## An adventure's numbers in the running game: costs that fall, speeds, numbers without effect, the Boss Bot and his
## Bots, Stallakk's health, drops in towns, doors into nothing, and pictures that are loaded too early.
## Without an adventure all of it has to be what the GML says.

const ROOM := "_WestA_3"
const ALL_ON := {"hp": 1, "xp": 50, "attack": 9, "drop": 2, "sword": true, "beam": true, "fire": true, "thunder": 1, "speed": 40, "colour": "PUR"}
var place: String
var mods := 0
var main: Node
var proj: ModProject


func run() -> void:
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	early_pictures()
	proj = ModProject.new()
	proj.open("numbers")
	EntityBook.load_all()
	main = boot_main()
	speeds()
	sources()
	no_effect()
	boss_bot()
	giant_bubble()
	stallakk()
	town_drops()
	doors()
	main.queue_free()
	await process_frame
	await level_up()
	ModFiles.set_roots([])
	put_away(place)


func put_away(dir: String) -> void:
	if DirAccess.dir_exists_absolute(dir):
		for f in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(f))
		for d in DirAccess.get_directories_at(dir):
			put_away(dir.path_join(d))
		DirAccess.remove_absolute(dir)


## A new adventure with these files; its folder comes back
func use(what: Dictionary) -> String:
	mods += 1
	var d := place + "/mods/mod_%d" % mods
	for f: String in what:
		DirAccess.make_dir_recursive_absolute((d + "/" + f).get_base_dir())
		write_text(d + "/" + f, JSON.stringify(what[f]))
	ModFiles.set_roots([d])
	return d


func enemies(all: Dictionary) -> void:
	use({"data/balance.json": {"enemies": all}})


## Only this one in the room, as the original makes it; Link cannot be hurt and gains no level
func put(o: String, ver: int, x := 200, up := 0) -> GameObj:
	var home: Dictionary = main.spawn_db.rooms[ROOM]
	var tile: Dictionary = main.spawn_db.tiles[home.tile]
	home.erase("spawns")
	var ground := RoomBook.floor_at(RoomBook.map(proj, ROOM), x / 8) * 8
	var row := EntityBook.new_row(o, Vector2(x, ground - up))
	row.ver = ver
	row.erase("pal")
	row.trigger = "PRIO"
	tile.spawns = [ModProject.as_json(row)]
	Player.hp = Player.HP_MAX
	Player.xp = 0
	Player.xp_pending = 0
	Player.xp_next = 9999
	main._area_dead.clear()
	enter(main, ROOM)
	settle(main)
	main.player.debug_invincible = true
	for c in main.find_children("*", "Node2D", true, false):
		if c is GameObj and not c.is_queued_for_deletion() and c.own_of == "%s:%d" % [o, ver]:
			return c
	return null


func here(e) -> bool:
	return is_instance_valid(e) and not e.is_queued_for_deletion()


func alive(e) -> bool:
	return here(e) and e.dstate == GameObj.DState.NORMAL


# ------------------------------------------------------------------ V07
## A program of its own: this one has loaded far too much already
func early_pictures() -> void:
	var script := ProjectSettings.globalize_path(SaveGame.dir) + "early.gd"
	write_text(script, """extends SceneTree
var n := 0
func walk(d: String, out: Array) -> void:
	for f in DirAccess.get_files_at(d):
		if f.ends_with(".import"):
			out.append(d.path_join(f.trim_suffix(".import")))
	for s in DirAccess.get_directories_at(d):
		walk(d.path_join(s), out)
func _process(_d: float) -> bool:
	n += 1
	if n < 3:
		return false
	var all := []
	walk("res://assets", all)
	print("EARLY ", all.size() > 5000, " ", all.filter(func(p: String) -> bool: return ResourceLoader.has_cached(p)))
	var db = load("res://scripts/tile_db.gd")
	db.build()
	var t: Texture2D = db.scene_set.get_source(db._scene_ids["ts_Man_made_4a_WRB"]).texture
	print("PICTURE ", t.get_size(), " ", t.get_image().get_pixel(5, 5).to_html(false))
	quit()
	return false
""")
	var d := use({"mod.json": {}})
	var wall := "assets/tilesets/ts_Man_made_4a_WRB.png"
	var pic := (load("res://" + wall) as Texture2D).get_image()
	pic.fill(Color.MAGENTA)
	DirAccess.make_dir_recursive_absolute((d + "/" + wall).get_base_dir())
	pic.save_png(d + "/" + wall)
	var out := []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", script, "--", "--mods=" + d], out, true)
	var lines := Array(str(out[0]).split("\n")).map(func(l: String) -> String: return l.strip_edges())
	eq("V07", "after the start of the program alone no picture and no sound is loaded",
		lines.filter(func(l: String) -> bool: return l.begins_with("EARLY")), ["EARLY true []"])
	eq("V07", "... so the picture of the smashers' wall can be a mod's like all others",
		lines.filter(func(l: String) -> bool: return l.begins_with("PICTURE")), ["PICTURE %s ff00ff" % Vector2(pic.get_size())])


# ------------------------------------------------------------------ V08
## [greatest speed while it paces, while Stallakk charges: a hit wakes him]
func fastest(e: GameObj, steps := 300) -> Array:
	var out := [0, 0]
	for i in steps:
		if i == 200 and e.kind == EnemyGround.Kind.STALLAKK:
			e.cur_hp -= 1
		step(main, 1)
		if not alive(e):
			break
		var charge := 1 if e.kind == EnemyGround.Kind.STALLAKK and e.sub_state == 4 else 0
		out[charge] = maxi(out[charge], e.hspd if e.hspd < 128 else 256 - e.hspd)
	return out


func speeds() -> void:
	ModFiles.set_roots([])
	# Megmat_update.gml, Lowder_update.gml: 8 * facing_dir; Wosu_init2.gml: HSPD1 16; Stallakk_init2.gml: 8 and 8 + 4
	for t in [["MegmA", [8, 0]], ["LowdA", [8, 0]], ["WosuA", [16, 0]], ["Stallakk", [8, 12]]]:
		var e := put(t[0], 1, 260)
		eq("V08", "%s without an adventure: as in the GML" % t[0], fastest(e), t[1])
		if t[0] == "MegmA":
			eq("V08", "... and his number is the one he walks with", e.walk_hspd if here(e) else -1, 8)
	var fast := {}
	for o in ["MegmA", "LowdA", "WosuA", "Stallakk", "Wheep"]:
		fast[o] = {"1": {"speed": 40}}
	enemies(fast)
	for t in [["MegmA", [40, 0]], ["LowdA", [40, 0]], ["WosuA", [40, 0]], ["Stallakk", [26, 40]]]:
		eq("V08", "%s with speed 40" % t[0], fastest(put(t[0], 1, 260)), t[1])
	eq("V08", "Wheep hovers: no speed for him", Balance.of("Wheep", 1), {})
	# he doubles it towards Link (Lowder_update.gml), and 2 * 64 would be a step back in signed bytes
	enemies({"LowdA": {"1": {"speed": 64}}})
	for side in [-1, 1]:
		var l := put("LowdA", 1, 260)
		main.player.xl = l.xl + 100 * side
		for i in 40:                             # until he goes that way, here after a turn at the wall
			step(main, 1)
			if l.facing == side:
				break
		var x: int = l.xl
		step(main, 5)
		eq("V08", "Lowder with the greatest speed runs towards Link on his %s and not away" % ("left" if side < 0 else "right"), signi(l.xl - x), side)


## The Wosu of a source: Spawner_Wosu_update.gml:20-27 gives 20 or 12, enemy_spawn_1.gml Wosu_init2's 16
func sources() -> void:
	for own in [0, 40]:
		ModFiles.set_roots([])
		if own:
			enemies({"WosuA": {"1": {"speed": own}}, "Mau_A": {"1": {"speed": own}}})
		enter(main, "_MazIs_93")
		settle(main)
		main.player.debug_invincible = true
		var s := Spawner.new()
		s.kind = "edge_stream"
		s.emit_name = "WosuA"
		s.solid = main.player.solid
		s.solid_w = main.player.solid_w
		s.solid_h = main.player.solid_h
		main.add_child(s)
		var got := {}
		for i in 24:
			var rnd: int = GmView.view_at_rm_edge
			GmView.view_at_rm_edge = 0
			GameObj.gcounter1 = 128
			s._tick_edge_stream(main.player)
			GmView.view_at_rm_edge = rnd
			for c in s._children:
				if here(c):
					got[c.hspd if c.hspd < 128 else 256 - c.hspd] = true
					c.free()
			s._children.clear()
			step(main, 7)
		var speeds_seen := got.keys()
		speeds_seen.sort()
		eq("V08", "a source of Wosu, speed %s" % (str(own) if own else "as ever"), speeds_seen, [own] if own else [12, 20])
		var w := s.enemy_spawn_1(main, main.player, "WosuA", Spawner.WOSU_HSPD1)
		eq("V08", "... and one that comes in by enemy_spawn_1", w.hspd if w.hspd < 128 else 256 - w.hspd, own if own else 16)
		w.free()
		w = s.enemy_spawn_1(main, main.player, "Mau_A", Spawner.MAU_HSPD1)
		eq("V08", "... a Mau keeps its own", w.hspd if w.hspd < 128 else 256 - w.hspd, 8)
		w.free()
		s.free()


# ------------------------------------------------------------------ V09
func no_effect() -> void:
	var all := {}
	for o in ["Blooby", "Eyenocc", "WizaA", "GlzmA", "GeruB", "Balshot01", "SmasherTrap01", "SwchB", "PushableRefresher", "BoBoA", "Wheep", "FaBlA"]:
		all[o] = {"1": ALL_ON, "2": ALL_ON}
	enemies(all)
	# what is left is what their scripts read: see Balance.NO_EFFECT
	var left := {}
	for o: String in all:
		left[o] = Balance.of(o, 1).keys()
		left[o].sort()
	eq("V09", "a file written by hand cannot switch on what has no effect", left, {
		"Blooby": [], "Eyenocc": ["colour"],
		"WizaA": ["attack", "colour", "drop", "hp", "speed", "thunder", "xp"],
		"GlzmA": ["attack", "colour", "drop", "speed", "thunder", "xp"],
		"GeruB": ["attack", "colour", "drop", "hp", "speed", "thunder", "xp"],
		"Balshot01": ["colour", "drop", "hp", "speed", "sword", "thunder", "xp"],
		"SmasherTrap01": ["beam", "colour", "drop", "fire", "hp", "speed", "sword", "thunder", "xp"],
		"SwchB": ["beam", "colour", "drop", "fire", "hp", "speed", "sword", "thunder", "xp"],
		"PushableRefresher": ["beam", "colour", "drop", "fire", "hp", "speed", "sword", "thunder", "xp"],
		"BoBoA": ["attack", "beam", "colour", "fire", "speed", "sword", "thunder"],
		"Wheep": ["attack", "beam", "colour", "drop", "fire", "hp", "sword", "thunder", "xp"],
		"FaBlA": ["attack", "colour", "speed", "sword"]})
	for o in ["Blooby", "Eyenocc"]:
		var e := put(o, 1)
		var lived := []
		for how in ["thunder", "beam", "fire", "sword"]:
			if not alive(e):
				break
			match how:
				"thunder":
					main._thunder_strike()
				"sword":
					e.damage_gob(960, null, 0)
				_:
					var c: Vector2i = Vector2i(e.xl, e.yt) + GameObj.gm_dims(e) / 2
					for i in 20:
						if not alive(e):
							break
						var shot := Projectile.make("sword_beam" if how == "beam" else "pc_fire", c.x - 4, c.y - 4, 1, 512)
						main.add_child(shot)
						step(main, 1)
			step(main, 30)
			lived.append(how if alive(e) else how + " killed it")
		eq("V09", "%s with everything switched on by hand does not die" % o, [lived.slice(0, 3), Player.xp + Player.xp_pending], [["thunder", "beam", "fire"], 0])


# ------------------------------------------------------------------ V10
func boss_bot() -> void:
	for own in [0, 20, 960]:
		ModFiles.set_roots([])
		if own:
			enemies({"BoBoA": {"1": {"hp": own}}, "Bot_A": {"1": {"hp": 9, "xp": 77, "attack": 6, "colour": "PUR"}}})
		var e := put("BoBoA", 1, 360)
		if not eq("V10", "Boss Bot, own health %d: he is there and stays" % own, alive(e), true):
			continue
		step(main, 10)
		# BossBot_update.gml:1: hp < dl_HP[HP_IDX] - 8; dl_HP[18] = 56 (GameObjectData_Create.gml:1038)
		eq("V10", "... with the original's 56, whatever is written", [e.max_hp, e.hp_max], [56, 56])
		e.cur_hp = e.max_hp - 8
		step(main, 2)
		var after_8 := alive(e)
		e.cur_hp = e.max_hp - 9 if here(e) else 0
		step(main, 2)
		eq("V10", "... 8 lost: nothing, 9 lost: he bursts", [after_8, here(e)], [true, false])
		var bots := main.find_children("*", "Node2D", true, false).filter(func(c: Node) -> bool: return c is EnemyBot and here(c))
		# BossBot_update_2.gml:39 HP_IDX 28 = 216 (init_data_hp.gml:29); GameObjectData_Create.gml:1043: xp row 2 = 2, strength 2, Bot_init2 1 in the west
		eq("V10", "... into five Bots (health, experience, strength)", bots.map(func(b: GameObj) -> Array: return [b.max_hp, b.cur_hp, b.xp_award, b.attack_level]),
			[0, 1, 2, 3, 4].map(func(_i: int) -> Array: return [9, 9, 77, 6] if own else [216, 216, 2, 1]))
		if own:
			eq("V10", "... in the adventure's colour", bots.map(func(b: GameObj) -> String: return b._mob_idx), ["PUR", "PUR", "PUR", "PUR", "PUR"])


# ------------------------------------------------------------------ V45
## Bubble_update.gml:66: hp < dl_HP[27] = 192 (init_data_hp.gml:28) of its 255 (HP_IDX 31): the same share of an
## adventure's health, 77 * 192 / 255 = 57
func giant_bubble() -> void:
	for own in [0, 77, 960]:
		ModFiles.set_roots([])
		if own:
			enemies({"BubbA": {"8": {"hp": own}}})
		var full: int = own if own else 255
		var limit: int = {0: 192, 77: 57, 960: 722}[own]
		var e := put("BubbA", 8, 200, 40)
		step(main, 60)
		if not eq("V45", "giant bubble with health %d: whole after 60 steps" % full, [alive(e), e.cur_hp if here(e) else 0], [true, full]):
			continue
		e.hurt(full - limit)
		step(main, 20)                             # past the time in which a second hit does not count
		eq("V45", "... a hit down to %d leaves it whole" % limit, [alive(e), e.cur_hp if here(e) else 0], [true, limit])
		if here(e):
			e.hurt(1)
			step(main, 2)
		eq("V45", "... one below makes two small ones of it", [here(e), main.find_children("*", "Node2D", true, false).filter(
			func(c: Node) -> bool: return c is EnemyBubble and here(c) and c.own_of == "BubbA:2").size()], [false, 2])
	ModFiles.set_roots([])
	StatTables.dl_hp = StatTables.DL_HP_DEFAULT.duplicate()
	StatTables.dl_hp[27] = 144
	eq("V45", "a table of the randomizer: its row 27 is the limit", put("BubbA", 8, 200, 40)._split_hp(), 144)
	StatTables.dl_hp = []


# ------------------------------------------------------------------ V33, V32
func stallakk() -> void:
	for own in [0, 5]:
		ModFiles.set_roots([])
		if own:
			enemies({"Stallakk": {"1": {"hp": own}}})
		var e := put("Stallakk", 1, 460)
		step(main, 3)
		eq("V33", "Stallakk with health %s begins standing still" % (str(own) if own else "as ever"), [e.cur_hp, e.sub_state], [own if own else 10, 1])
		e.cur_hp -= 1
		step(main, 1)
		eq("V33", "... and a hit wakes him", e.sub_state, 3)


## Moa_init2.gml, Bot_init2.gml, Ache_init2.gml: `case "_TownA_": DROP_BITS = 0`
func town_drops() -> void:
	for own in [false, true]:
		ModFiles.set_roots([])
		if own:
			enemies({"Moa_A": {"2": {"drop": 2}}, "Bot_A": {"1": {"drop": 2}}, "Ache01": {"1": {"drop": 2}}})
		enter(main, "_TownA_15")
		settle(main)
		var got := []
		for t in [["Moa_A", 2], ["Bot_A", 1], ["Ache01", 1]]:
			var e: GameObj = main._make_regular_enemy(t[0], t[1], main.player.xl + 60, main.player.yt - 40)
			main.add_child(e)
			step(main, 3)
			got.append(e.drop_class if here(e) else -1)
			if here(e):
				e.queue_free()
		eq("V32", "Moa, Bot and Ache in a town %s" % ("leave what the adventure says" if own else "leave nothing"), got, [2, 2, 2] if own else [0, 0, 0])


# ------------------------------------------------------------------ V34
func doors() -> void:
	for t in [["_WestA_ZZ00", "a start that is not there"], ["", "no start"], ["_TownA_201", "a good start"]]:
		var d := use({"mod.json": {"start": t[0]} if t[0] != "" else {"title": "x"}})
		enter(main, "_MazIs_B6", "_MazIs_B620")
		settle(main)
		main._travel_commit({"name": "_MazIs_B610", "goto": "_WestA_YY00"})
		settle(main, 600)
		# g_Room_Start.gml:686-709: no such Exit -> the room of the start; without one the North Palace
		eq("V34", "a door into nothing, %s" % t[1], main.current_room, "_TownA_2" if t[0] == "_TownA_201" else "_WestA_00")
		var x: int = main.player.xl
		step(main, 40, GameInput.R)
		eq("V34", "... and Link can walk there", main.player.xl > x, true)
		main.start_run_at(ModInfo.start())
		settle(main, 600)
		eq("V34", "... a new game", main.current_room, "_TownA_2" if t[0] == "_TownA_201" else "_WestA_00")
		var said := read_text(d + "/" + ModFiles.LOG_NAME).split("\n")
		eq("V34", "... mod_log.txt %s" % ("says that the start is not there, once" if t[0] == "_WestA_ZZ00" else "has nothing to say about it"),
			Array(said).filter(func(l: String) -> bool: return "start" in l and "_WestA_ZZ00" in l).size(), 1 if t[0] == "_WestA_ZZ00" else 0)
	ModFiles.set_roots([])


# ------------------------------------------------------------------ V06
func level_up() -> void:
	for falling in [true, false]:
		ModFiles.set_roots([])
		if falling:
			var far := [5000, 5000, 5000, 5000, 5000, 5000, 5000, 5000, 5000]
			use({"data/balance.json": {"levels": {"attack": [200, 100, 300, 400, 500, 600, 700, 800, 900], "magic": far, "life": far}}})
		Player.reset_xp_table()
		Player.atk_level = 1
		Player.level_mag = 9 if not falling else 1
		Player.level_lif = 9 if not falling else 1
		Player.xp = 0
		main = boot_main()
		enter(main, ROOM)
		settle(main)
		Player.recompute_xp_next_on_load()
		Player.xp_pending = 200
		for i in 600:
			step(main, 1)
			if main._menus.gui_state != 0:
				break
		step(main, 60)
		await tap(main, KEY_ENTER)
		var shown := []
		var closed := false
		for i in 600:
			var n := int(main._menus.level_up_menu._xp_next_stat[0])
			if shown.is_empty() or shown[-1] != n:
				shown.append(n)
			step(main, 1)
			if main._menus.gui_state == 0:
				closed = true
				break
		eq("V06", "the level-up menu closes, next level for %d" % (100 if falling else 500), [closed, Player.atk_level], [true, 2])
		# update_LevelUp.gml:98-117: up by tens
		eq("V06", "... the cost it shows", shown, [200, 100] if falling else range(200, 501, 10))
		main.queue_free()
		await process_frame
		Player.atk_level = 1
		Player.level_mag = 1
		Player.level_lif = 1
	ModFiles.set_roots([])
	Player.reset_xp_table()
