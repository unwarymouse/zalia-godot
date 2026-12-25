extends "base.gd"
## The rules of DIFFICULTY: HARD, played with keys from the REGISTER page to the game over. Expected values are the
## user's order: kills pay half; one death is a game over; a doll gives full health, magic and 1000 xp and no life;
## a crystal gives no xp. Each is compared with the same thing in Normal.


func page(st: int) -> bool:
	return await wait(func(): return m._fsel.state == st and not m._fsel.covered, 900)


func move_to(who: Callable, n: int) -> void:
	for i in 14:
		if who.call() == n:
			return
		await press(KEY_T)
		await frames(10)


## What a kill pays: an enemy of the room dies as if struck.
func kill_pays(kind: String) -> int:
	Player.xp = 0
	Player.xp_next = 9000
	Player.xp_pending = 0
	var e: GameObj = m._make_regular_enemy(kind, 1, m.player.xl + 96, m.player.yt)
	e.drop_class = 0
	e.add_to_group("spawned")
	m.add_child(e)
	e.die_start()
	for i in 120:
		if not is_instance_valid(e):
			break
		await frames(1)
	var got := Player.xp + Player.xp_pending
	Player.xp_pending = 0
	return got


func doll() -> Array:
	var was := [Player.lives, SaveGame.dolls]
	Player.hp = 16
	Player.mp = 0
	Player.xp = 0
	Player.xp_next = 9000
	Player.xp_pending = 0
	var it := ItemPickup.make("ItmG0", 1)
	it.pay_out()
	it.free()
	for i in 400:
		if Player.restore_timer_hp + Player.restore_timer_mp + Player.xp_pending == 0:
			break
		await frames(1)
	return [Player.lives - was[0], SaveGame.dolls - was[1], Player.hp == Player.HP_MAX, Player.mp == Player.MP_MAX, Player.xp]


## All three at 9, and one more
func tenth_level() -> Array:
	var was := [Player.atk_level, Player.level_mag, Player.level_lif, Player.xp, Player.xp_next]
	var lives := Player.lives
	Player.atk_level = 9
	Player.level_mag = 9
	Player.level_lif = 9
	Player.xp = 9999
	Player.hp = 16
	Player.mp = 0
	Player.apply_level(0)
	Player.xp = 0
	await frames(400)
	var got := [Player.lives - lives, Player.hp == Player.HP_MAX, Player.mp == Player.MP_MAX]
	Player.atk_level = was[0]
	Player.level_mag = was[1]
	Player.level_lif = was[2]
	Player.xp = was[3]
	Player.xp_next = was[4]
	return got


func crystal() -> Array:
	var h := CrystalHolder.new()
	h.dungeon = 1
	h.state = CrystalHolder.St.REFILL
	Player.xp = 100
	Player.xp_next = 500
	Player.xp_pending = 0
	Player.restore_timer_hp = 0
	Player.restore_timer_mp = 0
	h.tick(m.player)
	h.free()
	var got := Player.xp_pending
	Player.xp_pending = 0
	return [got]


func die() -> void:
	m.player._apply_damage_raw(9999)
	m.player.stun_timer = 0


func words() -> Array:
	return m._fsel.register_difficulty_row().slice(0, 2).map(func(e): return e.get("s", e.get("text", "")))


func run() -> void:
	await boot(6)
	eq("HARD", "the file screen comes up", await title_to_select(), true)
	eq("HARD", "REGISTER with no file yet", await page(m._fsel.STATE_REGISTER) or m._fsel.state == m._fsel.STATE_MAIN, true)
	if m._fsel.state == m._fsel.STATE_MAIN:
		await move_to(func(): return m._fsel.main_cursor, 3)
		await press(KEY_ENTER)
		await page(m._fsel.STATE_REGISTER)
	# the user's words: "Under Rando and above Done, there should be DIFFICULTY with the setting of normal or hard"
	var f: FileSelect = m._fsel
	var r: FileSelectRando = f.rando
	await move_to(func(): return f.register_cursor, FileSelect.ROW_RANDO)
	await press(KEY_DOWN)
	eq("HARD", "the row under RANDO is DIFFICULTY, NORMAL at first", [f.register_cursor, words()], [FileSelect.ROW_DIFFICULTY, ["DIFFICULTY", "NORMAL"]])
	await press(KEY_ENTER)
	eq("HARD", "Start makes it HARD", [words(), r.get_settings()[HardMode.SETTING]], [["DIFFICULTY", "HARD"], 1])
	await press(KEY_LEFT)
	eq("HARD", "Left makes it NORMAL again", words(), ["DIFFICULTY", "NORMAL"])
	await press(KEY_RIGHT)
	eq("HARD", "and Right HARD", words(), ["DIFFICULTY", "HARD"])
	var low := 0
	var wide := 0
	for e in f.register_difficulty_row():
		if e.x < 130:
			low = maxi(low, e.y)
			wide = maxi(wide, e.x + str(e.get("s", e.get("text", ""))).length() * 6)
	eq("HARD", "its text is there and ends inside the picture (y %d), left of the page (x %d)" % [low, wide], low > 100 and low <= 256 and wide <= FileSelect.XL + 8, true)
	await press(KEY_DOWN)
	eq("HARD", "the row under it is DONE, and the text is gone", [f.register_cursor, f.register_difficulty_row().size()], [FileSelect.ROW_DONE, 2])
	eq("HARD", "RANDO above, DONE below, and the letters under that", [FileSelect.RANDO_TEXT_Y + 8 < FileSelect.DIFFICULTY_Y,
		FileSelect.DIFFICULTY_Y + 8 < FileSelect.DONE_Y_REGISTER, FileSelect.DONE_Y_REGISTER + 8 < FileSelect.CHAR_WIN_YT], [true, true, true])
	eq("HARD", "it does not make the file a rando file", [r.rando_on(), r.is_on()], [false, false])
	await move_to(func(): return f.register_cursor, FileSelect.ROW_RANDO)
	await press(KEY_ENTER)
	eq("HARD", "the RANDO page has the rows of the original", [await page(f.STATE_RANDO), r.row_count()], [true, 9])
	await press(KEY_BACKSPACE)
	eq("HARD", "back from there it is still HARD", [await page(f.STATE_REGISTER), words()], [true, ["DIFFICULTY", "HARD"]])
	m._fsel._register_file(1, "HERO    ")
	r.init_settings()
	m._fsel._register_file(2, "EASY    ")
	eq("HARD", "the slots remember it", [int(SaveGame.read_json(SaveGame.slot_path(1)).file_settings.get(HardMode.SETTING, -1)),
		int(SaveGame.read_json(SaveGame.slot_path(2)).file_settings.get(HardMode.SETTING, -1))], [1, 0])
	eq("HARD", "a file that is only Hard has a panel, a normal one none",
		[RandoInfo.settings_of(1).size(), RandoInfo.settings_of(2).size()], [1, 0])
	eq("HARD", "no world of its own is made for it", SaveGame.can_use_start_selections(
		SaveGame.read_json(SaveGame.slot_path(1)).file_settings), false)

	var got := {}
	for n in [2, 1]:
		SaveGame.current_slot = n
		SaveGame.load_save()
		m._fsel.save_num_selected = n
		m._fsel._begin_nextlife()
		m._fsel.nl_active = false
		got[n] = [HardMode.on(), Player.lives]
	eq("HARD", "Normal begins with 3 lives, Hard with 1", [got[2], got[1]], [[false, 3], [true, 1]])
	SaveGame.dolls = 4
	eq("HARD", "dolls found before add no lives", HardMode.run_lives(3 + SaveGame.dolls), 1)
	SaveGame.dolls = 0

	m._fsel.queue_free()
	for hard in [0, 1]:
		HardMode.forced = hard
		await go("_PalcA_8")
		m.player.debug_invincible = true
		var w := "Hard" if hard else "Normal"
		var table := int(CombatData.obj("StalA", 1).get("xp", 0))
		eq("HARD", w + ": a Stalfos pays", await kill_pays("StalA"), 15 if hard else 30)
		eq("HARD", w + ": a doll [lives, dolls, hp full, mp full, xp]", await doll(),
			[0, 1, true, true, 1000] if hard else [1, 1, false, false, 0])
		eq("HARD", w + ": a crystal gives xp", crystal(), [0] if hard else [400])
		eq("HARD", w + ": a level past the ninth [lives, hp full, mp full]", await tenth_level(), [0, true, true] if hard else [1, false, false])
		eq("HARD", w + ": START WITH 4 dolls", SaveGame._start_dolls({"_File_Start_Dolls": 4, HardMode.SETTING: hard}, 8), 0 if hard else 4)
	eq("HARD", "an odd number is rounded up, nothing stays nothing", [HardMode.award(5), HardMode.award(1), HardMode.award(0)], [3, 1, 0])

	# one death: no lives screen, GAME OVER; CONTINUE begins at the palace's door with the one life
	Player.lives = 5
	Player.xp = 400
	die()
	eq("HARD", "death: GAME OVER, however many lives there were",
		[await wait(func(): return m._menus.death_screen.phase == DeathScreen.Phase.GAMEOVER, 1200), Player.lives], [true, 0])
	await answer(0)
	eq("HARD", "CONTINUE goes on", await ready_to_act(3000), true)
	eq("HARD", "at the door of the palace, one life, a quarter of the xp as always",
		[m.current_room, Player.lives, Player.xp], [ModInfo.door("_PalcA", MenuDirector.PALACE_EXITS[0]).left(9), 1, 100])
	HardMode.forced = 0
	m.player.debug_invincible = false
	Player.lives = 3
	die()
	eq("HARD", "Normal: the next life", [await wait(func(): return m._menus.death_screen.phase == DeathScreen.Phase.NEXTLIFE, 1200),
		Player.lives], [true, 2])
	HardMode.forced = -1
	eq("HARD", "script errors", errs.take(), [])
