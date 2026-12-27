extends "base.gd"
## Phase 5: one long session of the real main scene, on the engine's own frames, played with key events.
## Order: boot, title, a new file, play, a hit, a room change, the overworld, a field, saving at a save house,
## back to the title, the same file again, death and the next life, game over and CONTINUE, the raft, the options
## and the quit box (one time in a cutscene), SAVE & QUIT, and out of the game with Escape on the title.
## Long ways are cut short with the game's own functions; each such place prints a line `JUMP`.
const SPEED := 4                 # game steps per 1/60 s: only the clock on the wall is shorter
const RIGHT := KEY_RIGHT
const LEFT := KEY_LEFT
const JUMP := KEY_SPACE
const STAB := KEY_CTRL
const START := KEY_ENTER

var m: Node
var _down := {}
var _ended := false
var _steps := 0


func hold(k: Key, on := true) -> void:
	if bool(_down.get(k, false)) != on:
		_down[k] = on
		key(k, on)


func let_go() -> void:
	for k in _down:
		hold(k, false)


func frames(n: int) -> void:
	for i in n:
		await physics_frame
		_steps += 1


func press(k: Key, n := 4) -> void:
	hold(k)
	await frames(n)
	hold(k, false)
	await frames(4)


func wait(cond: Callable, most: int) -> bool:
	for i in most:
		if cond.call():
			return true
		await frames(1)
	return false


func jumped(what: String) -> void:
	print("JUMP ", what)


func section(what: String) -> void:
	print("STEP %s (after %d game steps)" % [what, _steps])


func menu() -> int:
	return m._menus.gui_state


func can_act() -> bool:
	return m.mode == m.Mode.SIDE_SCROLL and m.player != null and m._change_timer <= 0 and not m._room_spawn_due \
		and m.player.entry_walk == 0 and m.player.ogr == 0 and m.player.pc_lock_bits == 0 and menu() == MenuDirector.GuiState.NONE


## Ten steps in a row: the game puts off leaving the room for a new life or run by one step.
func ready_to_act(most := 900) -> bool:
	var row := 0
	for i in most:
		row = row + 1 if can_act() else 0
		if row == 10:
			return true
		await frames(1)
	return false


## Walks with the keys, jumping now and then, until `cond` holds.
func walk(k: Key, cond: Callable, most: int, hop := true) -> bool:
	hold(k)
	for i in most:
		if cond.call():
			let_go()
			return true
		if hop:
			hold(JUMP, i % 60 > 40)
		await frames(1)
	let_go()
	return false


func saved_state() -> Dictionary:
	return {"xp": Player.xp, "items": Player.items, "hp_max": Player.HP_MAX, "mp_max": Player.MP_MAX,
		"atk": Player.atk_level, "mag": Player.level_mag, "lif": Player.level_lif, "skills": Player.skills,
		"spells": Player.spells_learned, "keys": str(Player.keys_by_dungeon), "deaths": Player.death_count,
		"crystals": Player.crystals, "quest": SaveGame.quest_num, "name": SaveGame.save_name,
		"town": SaveGame.cont_town, "flag": SaveGame.has_quest("_Final_Run"), "dolls": SaveGame.dolls}


## Through the title and file select into the first file.
func start_file(id: String) -> void:
	eq(id, "the title stands", await wait(func(): return m.mode == m.Mode.TITLE and m._title != null, 900), true)
	await frames(120)
	for i in 10:
		if m.mode == m.Mode.FILE_SELECT:
			break
		await press(START)
		await frames(60)
	eq(id, "file select", m.mode == m.Mode.FILE_SELECT, true)


func fs_state(want: int) -> bool:
	return m._fsel != null and m._fsel.state == want and not m._fsel.covered


func play_file(id: String) -> void:
	eq(id, "its main page", await wait(func(): return fs_state(m._fsel.STATE_MAIN), 1200), true)
	for i in 6:
		if m._fsel.main_cursor == 0:
			break
		await press(KEY_T)
		await frames(10)
	eq(id, "the cursor is on file 1", m._fsel.main_cursor, 0)
	await press(START)
	eq(id, "a room comes", await wait(func(): return m.mode == m.Mode.SIDE_SCROLL and m.player != null, 1200), true)
	eq(id, "Link can act", await ready_to_act(), true)


## Escape, YES, and the CONTINUE screen: `answer` 0 CONTINUE, 1 SAVE, 2 QUIT.
func end_run(id: String, answer: int) -> void:
	await press(KEY_ESCAPE)
	eq(id, "Escape opens the quit box", await wait(func(): return QuitAppMenu.box_open and m._quit_menu.sub == QuitAppMenu.Sub.OPEN1, 200), true)
	await press(KEY_DOWN)
	eq(id, "DOWN goes to YES", m._quit_menu.cursor_option, 1)
	await press(START)
	eq(id, "the CONTINUE screen", await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 300), true)
	await answer_continue(id, answer)


func answer_continue(id: String, answer: int) -> void:
	var d = m._menus.death_screen
	eq(id, "it takes keys", await wait(func(): return d.phase == d.Phase.CONTINUE_SAVE and d._cs_state == d.CsState.IDLE, 600), true)
	for i in answer:
		await press(KEY_DOWN)
		await frames(10)
	eq(id, "its cursor is on answer %d" % answer, d._cs_idx, answer)
	await press(START)


func enemy_near() -> bool:
	return in_group("enemies").any(func(n): return n is GameObj and "max_hp" in n and n.max_hp > 0)


## Stands still, or goes to and fro, until something hurts him.
func take_hit(most: int) -> bool:
	var hp0: int = Player.hp
	for i in most:
		if Player.hp < hp0 or menu() == MenuDirector.GuiState.DEATH:
			let_go()
			return true
		var best: Node = null
		for n in in_group("enemies"):
			if n is GameObj and "max_hp" in n and n.max_hp > 0 and (best == null or absi(n.xl - m.player.xl) < absi(best.xl - m.player.xl)):
				best = n
		hold(RIGHT, best != null and best.xl > m.player.xl + 4)
		hold(LEFT, best != null and best.xl < m.player.xl - 4)
		hold(JUMP, i % 90 > 80)
		await frames(1)
	let_go()
	return false


func _finalize() -> void:
	if _ended:
		return
	_ended = true
	eq("QUIT", "Escape on the title ends the program", true, true)
	print("STEP done after %d game steps" % _steps)
	print("SWEEP_TESTS %s pass=%d fail=%d" % [_name, _pass, _fail])


func run() -> void:
	Engine.physics_ticks_per_second = 60 * SPEED
	Engine.max_physics_steps_per_frame = 16

	section("boot and title")
	m = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(m)
	current_scene = m
	await frames(2)
	eq("BOOT", "the first frame stands", m.is_inside_tree() and m.is_physics_processing(), true)
	eq("BOOT", "no file is there", FileAccess.file_exists(SaveGame.slot_path(1)), false)
	await start_file("TITLE")

	section("a new file")
	eq("NEW", "the main page", await wait(func(): return fs_state(m._fsel.STATE_MAIN), 1200), true)
	eq("NEW", "the cursor is on REGISTER", m._fsel.main_cursor, 3)
	await press(START)
	eq("NEW", "the register page", await wait(func(): return fs_state(m._fsel.STATE_REGISTER), 1200), true)
	for i in 3:
		await press(JUMP)
		await press(RIGHT)
	for i in 4:                                  # the port's ADVENTURE, RANDO, the port's DIFFICULTY, END
		await press(KEY_T)
	eq("NEW", "the cursor is on END", m._fsel.register_cursor, FileSelect.ROW_DONE)
	await press(START)
	eq("NEW", "the file is written", await wait(func(): return FileAccess.file_exists(SaveGame.slot_path(1)), 600), true)
	await play_file("NEW")
	note("name '%s', quest %d" % [SaveGame.save_name, SaveGame.quest_num])
	eq("NEW", "the name typed", SaveGame.save_name.strip_edges(), "ABC")
	eq("NEW", "North Palace", m.current_room, "_WestA_00")
	eq("NEW", "3 lives, full life, no XP", [Player.lives, Player.hp == Player.HP_MAX, Player.xp], [3, true, 0])

	section("play")
	var x0: int = m.player.xl
	await walk(RIGHT, func(): return false, 60, false)
	eq("PLAY", "he walks right", m.player.xl > x0 + 16, true)
	var yt0: int = m.player.yt
	hold(JUMP)
	var up: bool = await wait(func(): return m.player.yt < yt0 - 16, 60)
	hold(JUMP, false)
	eq("PLAY", "he jumps", up, true)
	eq("PLAY", "he lands", await wait(func(): return m.player.ogr == 0 and m.player.yt == yt0, 200), true)
	hold(STAB)
	eq("PLAY", "he stabs", await wait(func(): return m.player.attack_timer > 0, 20), true)
	hold(STAB, false)
	await frames(30)

	section("a room change")
	eq("ROOM", "out to the right", await walk(RIGHT, func(): return m.current_room != "_WestA_00", 2400), true)
	eq("ROOM", "the next room", m.current_room, "_WestA_3")
	eq("ROOM", "Link can act there", await ready_to_act(), true)

	section("the overworld")
	Player.debug_invincible = true
	eq("OW", "out to the overworld", await walk(RIGHT, func(): return m.mode == m.Mode.OVERWORLD, 4800), true)
	Player.debug_invincible = false
	await frames(60)
	var c0: Vector2i = m.ow_player.cell()
	note("cell %s" % c0)
	await walk(RIGHT, func(): return m.ow_player != null and m.ow_player.cell() != c0, 200, false)
	if m.ow_player != null and m.ow_player.cell() == c0:
		await walk(LEFT, func(): return m.ow_player.cell() != c0, 200, false)
	eq("OW", "Link walks", m.ow_player == null or m.ow_player.cell() != c0, true)
	section("a field, met on the way")
	var t := 0
	while m.mode == m.Mode.OVERWORLD and t < 9000:
		for k in [RIGHT, LEFT, KEY_DOWN, KEY_UP]:
			let_go()
			hold(k)
			await wait(func(): return m.mode != m.Mode.OVERWORLD, 32)
		t += 128
	let_go()
	if m.mode == m.Mode.OVERWORLD:
		jumped("no monster met; into the field _WestA_44 by its exit")
		m._travel_from_ow("_WestA_44", "_WestA_4410")
	eq("FIELD", "a side view room", await wait(func(): return m.mode == m.Mode.SIDE_SCROLL and m.player != null, 600), true)
	note("room %s" % m.current_room)

	section("a hit")
	eq("HIT", "Link can act", await ready_to_act(), true)
	if not enemy_near():
		jumped("no enemy in %s; to _WestA_44" % m.current_room)
		enter(m, "_WestA_44")
		await ready_to_act()
	var hp0: int = Player.hp
	eq("HIT", "something hurts him", await take_hit(6000), true)
	eq("HIT", "his life goes down", Player.hp < hp0, true)
	eq("HIT", "he lives and acts again", await ready_to_act(), true)

	section("save at the save house")
	jumped("to Rauru, _TownA_2")
	enter(m, "_TownA_2")
	eq("SAVE", "Link can act", await ready_to_act(), true)
	Player.xp = 30
	Player.xp_pending = 0
	Player.items |= 1
	SaveGame.set_quest("_Final_Run")
	var lady: NPC = null
	for n in m.find_children("*", "", true, false):
		if n is NPC and n.is_service and n.ver == 3:
			lady = n
	eq("SAVE", "the lady of the save house is there", lady != null, true)
	var stamp0: String = FileAccess.get_file_as_string(SaveGame.slot_path(1))
	if lady != null:
		jumped("next to her")
		m.player.xl = lady.xl - 24
		await frames(30)
		for i in 60:
			if lady.is_talking() if lady.has_method("is_talking") else DialogueBox.is_open:
				break
			hold(RIGHT, lady.xl > m.player.xl + 12)
			hold(LEFT, lady.xl < m.player.xl - 12)
			await frames(6)
			let_go()
			await press(STAB)
		eq("SAVE", "she talks", DialogueBox.is_open, true)
		for i in 60:
			if not DialogueBox.is_open:
				break
			await press(STAB)
			await frames(20)
		eq("SAVE", "the talk ends", DialogueBox.is_open, false)
		eq("SAVE", "her door opens", await wait(func(): return lady.entry_open, 1500), true)
		for i in 200:
			if DialogueBox.is_open or not lady.entry_open:
				break
			var dx: int = lady.door_xc - (m.player.xl + 8)
			hold(RIGHT, dx > 2)
			hold(LEFT, dx < -2)
			hold(KEY_UP, absi(dx) <= 4)
			await frames(2)
		let_go()
		eq("SAVE", "the file is written", await wait(func(): return FileAccess.get_file_as_string(SaveGame.slot_path(1)) != stamp0, 600), true)
		for i in 60:
			if not DialogueBox.is_open and m.player.visible and m.player.pc_lock_bits == 0:
				break
			await press(STAB)
			await frames(20)
		eq("SAVE", "Link comes out again", await ready_to_act(), true)
	var was := saved_state()
	note("saved: %s" % was)

	section("back to the title without saving, and the same file again")
	Player.xp = 47                                       # won after the save: must be gone
	await end_run("QUITBOX", 2)
	await start_file("LOAD")
	Player.items = 0                                     # nothing may come from what still stands in memory
	Player.xp = 0
	SaveGame.quests.clear()
	await play_file("LOAD")
	var now := saved_state()
	for k in was:
		eq("LOAD", "kept: " + k, str(now[k]), str(was[k]))
	eq("LOAD", "the run starts in the town of the save", m.current_room, "_TownA_2")
	eq("LOAD", "3 lives, full life", [Player.lives, Player.hp == Player.HP_MAX], [3, true])

	section("death and the next life")
	jumped("to _WestA_44, life 1")
	enter(m, "_WestA_44")
	eq("DEATH", "Link can act", await ready_to_act(), true)
	Player.hp = 1
	eq("DEATH", "a hit kills him", await take_hit(6000), true)
	eq("DEATH", "the death screen", await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 900), true)
	eq("DEATH", "a new life in the room", await wait(func(): return menu() == MenuDirector.GuiState.NONE, 1800), true)
	eq("DEATH", "he acts again", await ready_to_act(), true)
	eq("DEATH", "in the same room", m.current_room, "_WestA_44")
	eq("DEATH", "one life less, full life", [Player.lives, Player.hp == Player.HP_MAX, Player.death_count], [2, true, int(was.deaths) + 1])
	note("room %s" % m.current_room)
	x0 = m.player.xl
	await walk(RIGHT, func(): return absi(m.player.xl - x0) > 16, 200, false)
	eq("DEATH", "he walks", absi(m.player.xl - x0) > 16, true)
	eq("DEATH", "XP as before the death", Player.xp >= int(was.xp), true)

	section("game over and CONTINUE")
	jumped("last life, life 1")
	enter(m, "_WestA_44")
	await ready_to_act()
	Player.lives = 1
	Player.hp = 1
	eq("OVER", "a hit kills him", await take_hit(6000), true)
	var d = m._menus.death_screen
	eq("OVER", "GAME OVER", await wait(func(): return d.phase == d.Phase.GAMEOVER, 1800), true)
	eq("OVER", "the CONTINUE screen", await wait(func(): return d.phase == d.Phase.CONTINUE_SAVE, 1800), true)
	await answer_continue("OVER", 0)
	eq("OVER", "a new run", await wait(func(): return menu() == MenuDirector.GuiState.NONE, 1800), true)
	eq("OVER", "Link can act", await ready_to_act(), true)
	eq("OVER", "it starts in the town of the save", m.current_room, "_TownA_2")
	eq("OVER", "3 lives, full life", [Player.lives, Player.hp == Player.HP_MAX], [3, true])
	eq("OVER", "the items stay", Player.items, int(was.items))
	note("room %s, XP %d" % [m.current_room, Player.xp])

	section("the raft")
	jumped("with the RAFT onto the pier of Mido's harbour, cell 98,116")
	Player.items |= 4
	overworld(m, Vector2i(98, 116))
	hold(RIGHT)
	eq("RAFT", "he boards it", await wait(func(): return m.ow_player != null and m.ow_player.rafting, 600), true)
	eq("RAFT", "he lands", await wait(func(): return m.ow_player != null and not m.ow_player.rafting, 3000), true)
	let_go()
	note("cell %s" % m.ow_player.cell())
	eq("RAFT", "in the east", m.ow_player.cell().x >= 129, true)
	c0 = m.ow_player.cell()
	for k in [RIGHT, KEY_UP, KEY_DOWN]:
		if m.mode == m.Mode.OVERWORLD and m.ow_player.cell() == c0:
			await walk(k, func(): return m.mode != m.Mode.OVERWORLD or m.ow_player.cell() != c0, 100, false)
	eq("RAFT", "and walks on", m.mode != m.Mode.OVERWORLD or m.ow_player.cell() != c0, true)

	section("options and quit box, opened and closed")
	enter(m, "_WestA_00")
	eq("MENU", "Link can act in _WestA_00", [await ready_to_act(), m.current_room], [true, "_WestA_00"])
	await menus_round("MENU")
	x0 = m.player.xl
	await walk(RIGHT, func(): return m.player.xl > x0 + 16, 200, false)
	eq("MENU", "he walks after them", m.player.xl > x0 + 16, true)
	await press(START)
	eq("MENU", "the pause menu", menu() == MenuDirector.GuiState.PAUSE, true)
	await frames(60)
	await press(START)
	eq("MENU", "and out", await wait(func(): return menu() == MenuDirector.GuiState.NONE, 200), true)

	section("the same in a cutscene: Shadow Link's opening")
	jumped("to _PalcG_36")
	enter(m, "_PalcG_36")
	await ready_to_act()
	eq("SCENE", "the room stands", m.current_room, "_PalcG_36")
	eq("SCENE", "the scene runs", await walk(LEFT if m.player.xl > 256 else RIGHT, func(): return m.cutscene_active, 1500, false), true)
	await frames(30)
	await menus_round("SCENE")
	eq("SCENE", "it still runs", m.cutscene_active, true)
	eq("SCENE", "it ends and Link has control", await wait(func(): return not m.cutscene_active and m.player.pc_lock_bits == 0, 3600), true)

	section("SAVE & QUIT, and out of the game")
	var xp1: int = Player.xp
	await end_run("END", 1)
	eq("END", "the title stands", await wait(func(): return m.mode == m.Mode.TITLE and m._title != null, 900), true)
	var file = JSON.parse_string(FileAccess.get_file_as_string(SaveGame.slot_path(1)))
	eq("END", "the file can be read and holds the items", file is Dictionary and int(file.get("items", -1)) == Player.items, true)
	note("XP %d, in the file %s" % [xp1, file.get("xp")])
	await frames(120)
	hold(KEY_ESCAPE)
	await frames(240)
	_ended = true
	eq("QUIT", "Escape on the title ends the program", false, true)


## Options with O and back with Escape, then the quit box with Escape and NO.
func menus_round(id: String) -> void:
	await press(KEY_O)
	eq(id, "O opens the options", menu() == MenuDirector.GuiState.OPTIONS, true)
	await frames(60)
	await press(KEY_DOWN)
	await press(KEY_ESCAPE)
	eq(id, "Escape closes them", await wait(func(): return menu() == MenuDirector.GuiState.NONE, 300), true)
	eq(id, "and opens no quit box with it", QuitAppMenu.box_open, false)
	await frames(10)
	await press(KEY_ESCAPE)
	eq(id, "Escape opens the quit box", await wait(func(): return QuitAppMenu.box_open and m._quit_menu.sub == QuitAppMenu.Sub.OPEN1, 200), true)
	var x: int = m.player.xl
	hold(RIGHT)
	await frames(30)
	hold(RIGHT, false)
	eq(id, "Link stands under it", m.player.xl, x)
	await press(KEY_ESCAPE)
	eq(id, "Escape closes it", await wait(func(): return not QuitAppMenu.box_open, 200), true)
	eq(id, "no menu is left", menu() == MenuDirector.GuiState.NONE, true)
