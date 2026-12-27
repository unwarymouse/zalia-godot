extends "res://tests/sweep/pass2/editor_values.gd"
## What Link has when the game is started "From here" (editor/more/trial.gd, core/trial_start.gd), and that he goes on
## where he died.

const FROM := "--room=_WestA_3"
var m: Node


func run() -> void:
	words()
	await fresh()
	await window()
	await fields()
	strange_file()
	real_starts()
	start_room()
	start_place()
	nowhere()
	start_items()
	await done()
	ModInfo.edit = false
	gear()
	m = boot_main()
	Player.debug_invincible = true
	await on_the_spot()
	await water()
	await bad_ground()
	await shared_room()
	await no_ground()
	await boss()
	await lift()
	await last_life()
	await enemy_there()
	TrialStart.back = false
	Player.debug_invincible = false
	m.queue_free()
	await process_frame


# ------------------------------------------------------------------ the window and the options
func words() -> void:
	eq("TRIAL", "read", TrialStart.parse("attack:5,hearts:6"), {"attack": 5, "hearts": 6})
	eq("TRIAL", "too much, too little, nonsense", TrialStart.parse("attack:99,lives:0,wings:2,magic,life:x,:3"), {"attack": 9, "lives": 1})
	eq("TRIAL", "nothing", TrialStart.parse(""), {})


func added() -> Array:
	return Array(ed.trial([FROM])).slice(ed.trial([]).size() + 1)


func window() -> void:
	var part = ed.more.trial
	eq("TRIAL", "a test has its settings in its own folder, the editor in user://", [part.file, SaveGame.dir != "user://"], [SaveGame.dir + "editor_trial.json", true])
	eq("TRIAL", "nothing chosen: started as before, and nothing is written", [ed.trial([FROM])[-1], FileAccess.file_exists(part.file)], [FROM, false])
	var m_: PopupMenu = ed.menu.menus.Play
	var last := m_.item_count - 1
	m_.about_to_popup.emit()
	eq("TRIAL", "the entry in the menu, without its check mark", [m_.get_item_text(last), m_.is_item_checkable(last), m_.is_item_checked(last)], ["What Link has in a test...", true, false])
	await choose("Play", "What Link has in a test...")
	eq("TRIAL", "the window is open and fits", [part.window.visible, part.window.size.x < 1300, part.window.size.y < 760], [true, true, true])
	note("window %s" % part.window.size)
	part.now.merge({"on": true, "attack": 5, "hearts": 6, "keys": 2, "god": true, "back": true, "items": ["CANDLE"], "spells": ["JUMP"], "skills": ["DOWN"]}, true)
	part.keep()
	part.window.hide()
	eq("TRIAL", "everything goes along", added(),
		["--link=attack:5,magic:1,life:1,hearts:6,bottles:3,lives:3,spells:2,skills:1", "--items=1", "--keys=2", "--god", "--back"])
	eq("TRIAL", "a real new game does not get it", Array(ed.trial([])).filter(func(a: String) -> bool: return a.begins_with("--link") or a in ["--god", "--back", "--keys=2"]), [])
	ed._top.items.button_pressed = true
	eq("TRIAL", "With all items at the top: these and the chosen ones, the game takes the last --items=", added().filter(func(a: String) -> bool: return a.begins_with("--items="))[-1], "--items=65535")
	part.now.items = ["CANDLE", "FEATHER"]
	eq("TRIAL", "... also one that is not among them", added().filter(func(a: String) -> bool: return a.begins_with("--items="))[-1], "--items=%d" % (65535 | 134217728))
	ed._top.items.button_pressed = false
	part.now.items = ["CANDLE"]
	part.now.on = false
	eq("TRIAL", "switched off: nothing", added(), [])
	part.now = {}
	part.read()
	eq("TRIAL", "remembered", [part.now.on, part.now.attack, part.now.items], [true, 5, ["CANDLE"]])
	eq("TRIAL", "the adventure is not touched", ed.p.unsaved(), false)


## With the mouse and the keys, as a person does it
func fields() -> void:
	var part = ed.more.trial
	await choose("Play", "What Link has in a test...")
	var boxes: Array = part.window.find_children("*", "CheckBox", true, false)
	var named := func(t: String) -> CheckBox:
		for b in boxes:
			if b.text == t:
				return b
		return null
	eq("TRIAL", "everything has a name", boxes.filter(func(b: CheckBox) -> bool: return b.text == "").size(), 0)
	eq("TRIAL", "what is chosen has its check mark", boxes.filter(func(b: CheckBox) -> bool: return b.button_pressed).map(func(b: CheckBox) -> String: return b.text).size(), 6)
	named.call("Upward stab").button_pressed = true
	named.call("Jump").button_pressed = false
	var lives: SpinBox = part.window.find_children("*", "SpinBox", true, false)[5]
	lives.get_line_edit().text = "42"          # typed, without Enter
	part.window.hide()
	await frames()
	eq("TRIAL", "a check mark, one taken away, a number that was only typed", [part.now.skills, part.now.spells, part.now.lives], [["DOWN", "UP"], [], 42])
	part.now = {}
	part.read()
	eq("TRIAL", "... all of it is in the file", [part.now.skills, part.now.spells, part.now.lives], [["DOWN", "UP"], [], 42])


func strange_file() -> void:
	var part = ed.more.trial
	for t in ["", "[1]", "{", '{"on": 1, "attack": "x", "hearts": 99, "items": 5, "spells": ["JUMP", 7, "WINGS"], "god": null}']:
		var f := FileAccess.open(part.file, FileAccess.WRITE)
		f.store_string(t)
		f.close()
		part.read()
		eq("TRIAL", "a file with %s in it" % t.left(12), [part.now.on, part.now.attack, part.now.hearts, part.now.items, part.now.spells, part.now.god],
			[false, 1, 9 if "99" in t else 3, [], ["JUMP"] if "JUMP" in t else [], false])


## The game itself, started with these options. Only a test counts: it has saves of its own.
func real_starts() -> void:
	ed.save()
	var gear_ := ["--link=attack:5,hearts:6,lives:9", "--back"]
	var from := ["--room=_WestA_3", "--play", "--spawncell=20,20", "--frames=5"]
	var args := Array(ed.trial(from)) + gear_
	eq("TRIAL", "a test: Link has it", says(args), ["TRIAL --link=attack:5,hearts:6,lives:9: levels 5 1 1, life 192, magic 96, lives 9", "TRIAL --back"])
	args.erase("--trial")
	eq("TRIAL", "a player who writes it behind the adventure: nothing", says(args), ["--link counts only with --mod NAME --trial", "--back counts only with --mod NAME --trial"])
	args = Array(ed.trial(from)) + gear_
	args.remove_at(args.find("--mod") + 1)
	args.erase("--mod")
	eq("TRIAL", "... nor behind the original, whose saves a test would use", says(args), ["--link counts only with --mod NAME --trial", "--back counts only with --mod NAME --trial"])


func says(args: Array, what: Array = ["TRIAL ", "--link counts", "--back counts"]) -> Array:
	var out := []
	OS.execute(OS.get_executable_path(), PackedStringArray(["--headless"]) + PackedStringArray(args), out, true)
	return Array(str(out[0]).replace("\r", "").split("\n")).filter(func(l: String) -> bool: return what.any(func(w: String) -> bool: return l.begins_with(w)))


## 155 of the 793 rooms show the map of another one. "From here" must start in the room that is open.
func start_room() -> void:
	for r in [["_MazIs_C0", "_WestA_00"], ["_EastA_C", "_EastA_A"], ["_WestA_41", "_TownA_78"]]:
		var args := Array(ed.trial(["--room=" + r[0], "--play", "--spawncell=20,20", "--frames=5"]))
		eq("TRIAL", "From here in %s, on the map of %s" % r, " final_room=%s " % r[0] in says(args, ["QUIT"])[0], true)
		args.erase("--trial")
		eq("TRIAL", "... no test: --room= as it was", " final_room=%s " % r[1] in says(args, ["QUIT"])[0], true)


## He stands where the green box was: on a bridge and on a platform over a floor too (the game itself looks for a wall below)
func start_place() -> void:
	for r in [["_WestA_3", Vector2i(94, 20)], ["_DthMt_5", Vector2i(30, 24)], ["_PalcA_3", Vector2i(46, 22)]]:
		ed.open_room(r[0])
		eq("G3-01", "%s: there is ground at %s" % r, JumpReach.ground_at(ed.view._walls, ed.view._size, r[1]), r[1])
		var out := says(ed.trial(["--room=" + r[0], "--play", "--spawncell=%d,%d" % [r[1].x, r[1].y], "--frames=40"]), ["QUIT"])
		eq("G3-01", "%s: he stands there" % r[0], out[0].get_slice("pc=", 1), "(%d,%d)" % [r[1].x * 8, r[1].y * 8 - 32])


## A click where there is no ground below: it says so and waits for the next one. Nothing is started.
func nowhere() -> void:
	ed.view._walls.fill(0)
	var ground := JumpReach.ground_at(ed.view._walls, ed.view._size, Vector2i(10, 10))
	eq("G3-01", "without walls there is no ground", ground, JumpReach.OFF)
	if ground != JumpReach.OFF:
		return                                 # else the game would start here
	ed._play_at(Vector2i(10, 10))
	eq("G3-01", "no ground: asked again", [ed.view.play_pick, "no ground" in ed._status.text], [true, true])
	ed.view.play_pick = false


func gear() -> void:
	m = boot_main()
	Player.items = 7                           # what the adventure gives at the start
	TrialStart.apply(TrialStart.parse("attack:5,magic:3,life:2,hearts:6,bottles:4,lives:9,spells:2,skills:1"))
	eq("TRIAL", "Link has it", [Player.atk_level, Player.level_mag, Player.level_lif, Player.HP_MAX, Player.hp, Player.MP_MAX, Player.mp, Player.lives, Player.spells_learned, Player.skills],
		[5, 3, 2, 192, 192, 128, 128, 9, 2, 1])
	eq("TRIAL", "... and nothing that was not chosen", Player.items, 0)
	eq("TRIAL", "... and the experience for his next level belongs to it", Player.xp_next, [Player.xp_next_for(0), Player.xp_next_for(1), Player.xp_next_for(2)].min())
	m.queue_free()


# ------------------------------------------------------------------ dying
## Into `room` by `exit_name`, as by a door; `middle`: as a start from the middle of the room, by none
func into(room: String, exit_name := "", middle := false) -> void:
	Player.lives = 9
	Player.hp = Player.HP_MAX
	enter(m, room, exit_name)
	await process_frame                        # what was in the last room is gone, as in the game
	settle(m)
	if middle:
		m._exit_enter = {}
		m.player.spawn_cell = Vector2i((m.player.xl + 4) >> 3, (m.player.yt + 32) >> 3)


## He is dead, and the screens go by until he can act again. Those of a drowned man come by themselves.
func dies(drowned := false) -> void:
	var was: Player = m.player
	if not drowned:
		was.is_dead = true
		was.stun_timer = 0
	for i in 1500:
		step(m)
		if m.player != was:
			await process_frame
			if m.player != null and m._menus.gui_state == MenuDirector.GuiState.NONE:
				break
	settle(m)
	step(m, 40)                                # on his feet, and in from the door


func feet() -> Vector2i:
	return Vector2i(m.player.xl, m.player.yt + m.player.hh())


## He stands still on solid ground, on both feet, and goes on doing so (while no enemy pushes him).
func stands() -> bool:
	for n in in_group("enemies"):
		if not (n.is_in_group("boss") or n is Elevator):
			n.free()
	var at := feet()
	step(m, 60)
	var ok: bool = m.player.state == Player.PC_state.NORMAL and m.player.ogr == 0 and feet() == at
	for x in [at.x + 4, at.x + 12]:
		ok = ok and m.player.collide_solid_grid(x, at.y) != 0
	if not ok:
		note("he does not stand: %s -> %s, state %d, in the air %d" % [at, feet(), m.player.state, m.player.ogr])
	return ok


func on_the_spot() -> void:
	for middle in [true, false]:
		for back in [false, true]:
			TrialStart.back = back
			await into("_PalcA_3", "", middle)
			var first := feet()
			var began: Vector2i = m.player.spawn_cell
			step(m, 90, GameInput.R)
			step(m, 60)
			var there := feet()
			eq("TRIAL", "he has walked", absi(there.x - first.x) > 40, true)
			await dies()
			var what := "%s, %s" % ["from the middle of a room" if middle else "in by a door", "where he stood" if back else "where he began"]
			eq("TRIAL", "after his death, %s" % what, [m.current_room, absi(feet().x - (there if back else first).x) <= 8, feet().y == (there if back else first).y, Player.lives, Player.hp],
				["_PalcA_3", true, true, 8, Player.HP_MAX])
			eq("TRIAL", "... in the picture", [m.player.visible, m.player.xl > GmView.xl and m.player.xl < GmView.xr()], [true, true])
			if back:
				step(m, 40, GameInput.R)
				eq("TRIAL", "... goes on", feet().x > there.x + 30, true)
				await dies()
				eq("TRIAL", "... and dead again soon after: the same place", absi(feet().x - there.x) <= 8, true)
				eq("TRIAL", "... and where he came in is still known", [m._exit_enter.is_empty(), m.player.spawn_cell == began], [middle, true])
			eq("TRIAL", "... he stands", stands(), true)


## Walking into it, he must not come back on its edge.
func water() -> void:
	TrialStart.back = true
	for e in [["_DthMt_720", GameInput.R], ["_DthMt_710", GameInput.L]]:
		await into("_DthMt_7", e[0])
		var first := feet()
		var edge := first
		for i in 400:
			if m.player.ogr == 0:
				edge = feet()
			step(m, 1, e[1])
			if m.player.state == Player.PC_state.DROWN:
				break
		var fell := feet()
		eq("TRIAL", "%s: he is in the water, although nothing hurts him" % e[0], [m.player.state, absi(fell.x - first.x) > 60], [Player.PC_state.DROWN, true])
		await dies(true)
		var far := absi(feet().x - edge.x)
		eq("TRIAL", "... and goes on before it, not on the edge and not at the door", [m.current_room, far >= 16, far <= 60, stands(), Player.lives], ["_DthMt_7", true, true, true, 8])


func crumbles() -> bool:
	var p: Player = m.player
	var at: int = (feet().y >> 3) * p.solid_w
	return [p.xl + 4, p.xl + 12].any(func(x: int) -> bool: return p.break_def[at + (x >> 3)] & 255 in [163, 171])


## Ground that is not there any more in a new life
func bad_ground() -> void:
	TrialStart.back = true
	await into("_PalcA_FC", "_PalcA_FC10")
	step(m, 5)
	for i in 100:
		step(m, 1, GameInput.L)
		if crumbles() and m.player.ogr == 0:
			break
	eq("TRIAL", "he walks on ground that crumbles", [crumbles(), m.player.ogr], [true, 0])
	for i in 60:
		if m.player.state == Player.PC_state.NORMAL:
			step(m, 1, GameInput.L)
	await dies(m.player.state == Player.PC_state.DROWN)
	eq("TRIAL", "... and does not come back on it", [m.current_room, crumbles(), stands()], ["_PalcA_FC", false, true])
	await into("_PalcA_3")
	step(m, 60, GameInput.R)
	step(m, 60)
	var there := feet()
	var row := (there.y >> 3) - 2              # a block that was not there when he came in
	for i in 8:
		m.world.set_solid_cell((there.x >> 3) + 2 + i, row, true)
	m.player.xl += 40
	m.player.yt = (row << 3) - 32
	step(m, 40)
	eq("TRIAL", "he stands on something that came later", [m.player.ogr, feet().y], [0, row << 3])
	await dies()
	eq("TRIAL", "... and comes back on the ground before it", [absi(feet().x - there.x) <= 8, feet().y, stands()], [true, there.y, true])


## What a room asks for while it is filled counts already in the one where the test starts. The raft is only there for one
## who has it.
func start_items() -> void:
	var part = ed.more.trial
	for has in ["nothing", "the raft", "all items, by the check mark at the top"]:
		part.now.merge({"on": true, "god": false, "back": false, "items": ["RAFT"] if has == "the raft" else []}, true)
		ed._top.items.button_pressed = has.begins_with("all")
		var out := says(ed.trial(["--room=_EastA_75", "--play", "--spawncell=20,20", "--frames=5"]), ["SPAWNED"])
		eq("TRIAL", "a start in _EastA_75 with %s: %s" % [has, "no raft" if has == "nothing" else "it is there"], out[0].get_slice(" ", 1), "enemies=%d" % (0 if has == "nothing" else 1))
	ed._top.items.button_pressed = false
	part.now.on = false


## As _ready starts a test "From here" in the middle of `room`
func from_here(room: String, cell: Vector2i) -> void:
	Player.lives = 9
	m._change_reset()
	m.trial_room = room
	m.spawn_cell_override = cell
	m._show_scene(m.scenes.find(m.spawn_db.rooms[room].tile), m.trial_room)
	m._spawn_player()
	await process_frame
	settle(m)


## The entities of the room, those too that wait until he comes near
func rows_here() -> Array:
	var out := {}
	for n in get_root().find_children("*", "", true, false):
		if n.has_meta("dbg_spawn") and not n.is_queued_for_deletion():
			out[n.get_meta("dbg_spawn").i] = n.get_meta("dbg_spawn").obj
	for e in m._prxm_pending:
		out[e.i] = e.s.obj
	var who := out.values()
	who.sort()
	return who


## Two rooms with one map: their entities, light, music and doors are not the same.
func shared_room() -> void:
	for r in [["_MazIs_C0", ["TorchA", "TorchA"], "_Basement"], ["_EastA_C", ["Aruroda01", "ItmF0"], ""], ["_WestA_41", [], "_Battle1"]]:
		var room: String = r[0]
		var seen := []
		for start in ["door", "back", "again"]:
			TrialStart.back = start == "back"
			if start == "door":
				m.trial_room = ""
				await into(room)
			else:
				await from_here(room, Vector2i(20, 20))
				eq("TRIAL", "%s, a start in the middle: the room and its entities" % room, [m.current_room, rows_here()], [room, r[1]])
			step(m, 60)
			await dies()
			seen.append([m.current_room, rows_here(), m.scenes[m.idx], m._music_theme, m._dark_class, m.backdrop_color, m.current_town, GameObj.area_prefix])
		eq("TRIAL", "%s after a death: that room, not the other one on its map" % room, seen[0].slice(0, 2), [room, r[1]])
		eq("TRIAL", "... the same, where he died", seen[1], seen[0])
		eq("TRIAL", "... the same, where the test began", seen[2], seen[0])
		if r[2] != "":
			eq("TRIAL", "... with its own music", seen[1][3], r[2])
	await from_here("_EastA_C", Vector2i(5, 21))
	SaveGame.explored = {}
	step(m, 10)
	eq("TRIAL", "a test keeps what he has seen under the name of that room", SaveGame.explored.keys(), ["_EastA_C_p0"])
	for i in 200:
		step(m, 1, GameInput.L)
		if m.current_room != "_EastA_C":
			break
	eq("TRIAL", "... and its door leads where it should (that of _EastA_A to _EastA_9)", m.current_room, "_EastA_B")
	m.trial_room = ""


## He falls into the water with the first step: the place in the room before does not count, nor one from an earlier visit.
func no_ground() -> void:
	TrialStart.back = true
	await into("_PalcA_3")
	step(m, 30)
	enter(m, "_EastA_75", "_EastA_7520")
	await process_frame
	for i in 200:
		step(m)
		if m.player != null and m.player.state == Player.PC_state.DROWN:
			break
	eq("TRIAL", "a room that begins in the water", [m.current_room, m.player.state], ["_EastA_75", Player.PC_state.DROWN])
	var was: Player = m.player
	var door := was.spawn_xl
	for i in 1500:
		step(m)
		if m.player != null and m.player != was:
			break
	await process_frame
	eq("TRIAL", "... in by the same door again, as always", [m.current_room, m._exit_enter.name, m.player.spawn_xl == door], ["_EastA_75", "_EastA_7520", true])
	await into("_PalcA_3", "_PalcA_320")
	step(m, 90, GameInput.R)
	step(m, 30)
	await into("_PalcA_3", "_PalcA_320")
	var first := feet()
	await dies()
	eq("TRIAL", "the same room once more, dead at once: the place of the last visit does not count", absi(feet().x - first.x) <= 8, true)


func boss() -> void:
	TrialStart.back = true
	await into("_PalcA_D", "_PalcA_D20")
	var first := feet()
	for i in 600:
		step(m, 1, GameInput.R)
		if m.player.view_lock_boss != 0:
			break
	step(m, 200)
	var b: Node = in_group("boss")[0]
	eq("TRIAL", "the fight with the boss, behind closed gates", [m.player.view_lock_boss, in_group("gates").size(), b.director.st], [3, 2, BossDirector.St.DUEL])
	var middle: int = b.director.arena_x
	m.player.xl = middle + 80
	step(m, 40)
	eq("TRIAL", "... on the other side of him", m.player.xl > middle, true)
	await dies()
	b = in_group("boss")[0]
	eq("TRIAL", "he comes back before the arena, the gates are open and the boss waits", [m.player.xl > first.x + 40, m.player.xl < middle, in_group("gates").size(), b.director.st, m.player.pc_lock, stands()],
		[true, true, 0, BossDirector.St.WAITING, false, true])
	for i in 200:
		step(m, 1, GameInput.R)
	eq("TRIAL", "... and it begins again when he goes on", [b.director.st > BossDirector.St.WAITING, in_group("gates").size()], [true, 2])


## A lift waits outside for the one who comes in by it; for one who does not it must stand in the room.
func lift() -> void:
	TrialStart.back = true
	await into("_DthMt_10", "_DthMt_1040")
	for i in 40:
		step(m, 8, GameInput.U)
		step(m, 30, GameInput.L)
		if m.player.elevator == null and m.player.ogr == 0:
			break
	step(m, 60)
	var there := feet()
	eq("TRIAL", "in by a lift, and off it", [m.current_room, m._exit_enter.name, stands()], ["_DthMt_10", "_DthMt_1040", true])
	await dies()
	var l: Elevator = in_group("elevators")[0]
	eq("TRIAL", "... dead beside it", [absi(feet().x - there.x) <= 8, feet().y, stands()], [true, there.y, true])
	eq("TRIAL", "... the lift is in the room", [l.yt >= GmView.cam_yt_min(), l.yt + Elevator.HH <= GmView.cam_yb_max()], [true, true])


## No life left: the game goes on where it always does after CONTINUE.
func last_life() -> void:
	var at := []
	for back in [false, true]:
		TrialStart.back = back
		await into("_PalcA_3")
		step(m, 60, GameInput.R)
		step(m, 30)
		Player.lives = 1
		m.player.is_dead = true
		m.player.stun_timer = 0
		var d: DeathScreen = m._menus.death_screen
		for i in 1500:
			step(m)
			if d.phase == DeathScreen.Phase.CONTINUE_SAVE and d._cs_state == DeathScreen.CsState.IDLE:
				break
		eq("TRIAL", "no life left: game over", d.phase, DeathScreen.Phase.CONTINUE_SAVE)
		d._enter_nextlife(true)
		for i in 400:
			step(m)
			await process_frame
			if m._menus.gui_state == MenuDirector.GuiState.NONE:
				break
		settle(m)
		at.append([m.current_room, feet(), Player.lives])
	eq("TRIAL", "CONTINUE: at the entrance of the palace, with back as without", [at[1], at[0][0]], [at[0], "_PalcA_00"])


## Where he comes back an enemy may stand.
func enemy_there() -> void:
	TrialStart.back = true
	await into("_PalcA_3")
	step(m, 60, GameInput.R)
	step(m, 60)
	await dies()
	Player.debug_invincible = false
	var hp := Player.hp
	m.player.take_damage_from(m.player.xl, false, 8)
	eq("TRIAL", "the first blow after it does not count", [hp, Player.hp], [Player.HP_MAX, Player.HP_MAX])
	step(m, 21 * (Player.IFRAMES_HIT + 1))
	Player.hp = Player.HP_MAX
	m.player.iframes_timer = 0
	m.player.take_damage_from(m.player.xl, false, 1)
	eq("TRIAL", "... later ones do", Player.hp < Player.HP_MAX, true)
	Player.debug_invincible = true
