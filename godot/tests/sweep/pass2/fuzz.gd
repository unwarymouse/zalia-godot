extends "base.gd"
## OWN_ERRORS
## FUZZ. Random keys with fixed seeds in 14 places; then the player with a cool head must get out of every menu, walk, open
## and close the pause screen, save and start again. Any error, wrong number or dead end is a BAD line and fails the test.
## Longer or elsewhere, arguments after `--`:
##   fz_seed=<n> fz_places=<a,b,c> fz_len=<frames> fz_dev=1 (dev keys on) fz_save=<every n-th place>
##   fz_poke=0 (no hp / xp pokes) fz_trace=1 (print every key) fz_stop=<frame> (key events end there)
##   fz_file=plain|quest2|rando|cucco|halloween (what is played)
## One case = one place + (seed + index). A line `CASE` starts it; `BAD` lines are failures.
const DIRS := [KEY_RIGHT, KEY_LEFT, KEY_UP, KEY_DOWN]
const ACTS := [KEY_SPACE, KEY_CTRL, KEY_T]
const MENU := [KEY_ENTER, KEY_ESCAPE, KEY_O, KEY_BACKSPACE, KEY_ENTER, KEY_ESCAPE]
const ODD := [KEY_A, KEY_D, KEY_W, KEY_S, KEY_F, KEY_G, KEY_N, KEY_M, KEY_F1, KEY_F2, KEY_F3, KEY_F4,
	KEY_F8, KEY_F10, KEY_SHIFT, KEY_ALT, KEY_1, KEY_2, KEY_9, KEY_X, KEY_Z, KEY_C, KEY_Q, KEY_KP_ENTER]
const DEV := [KEY_F5, KEY_F6, KEY_F7, KEY_F9, KEY_F11, KEY_H, KEY_B, KEY_L, KEY_K, KEY_I, KEY_TAB, KEY_P,
	KEY_DELETE, KEY_PAGEUP, KEY_PAGEDOWN, KEY_BRACKETLEFT, KEY_BRACKETRIGHT, KEY_0, KEY_KP_ADD, KEY_MINUS,
	KEY_BACKSLASH, KEY_EQUAL]

const PLACES := "_TownA_1,_WestA_44,_PalcA_D,OW:80:80,_PalcG_36,_TownB_2,_EastA_B3,_PalcH_1B,_DthMt_1F,_MazIs_B0,_PalcE_16,TITLE,_TownA_C,_PalcF_9"
var r := RandomNumberGenerator.new()
var ini := {}
var frame := 0
var opt := {"fz_seed": "1", "fz_file": "plain", "fz_places": PLACES, "fz_len": "900", "fz_dev": "0", "fz_save": "4", "fz_poke": "1", "fz_trace": "0", "fz_stop": "999999", "fz_style": "", "fz_mix": "0"}
var place := ""
var cs := 0
var seen_err := {}
var bads := 0
var oob := 0
var ended := false
var stage := ""
var cover := {}
var goal = null
var cover_rooms := {}


func hold(k: Key, on := true) -> void:
	if bool(_down.get(k, false)) != on:
		_down[k] = on
		if opt.fz_trace == "1":
			print("KEY %d %s %s" % [frame, OS.get_keycode_string(k), "down" if on else "up"])
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = on
		e.ctrl_pressed = bool(_down.get(KEY_CTRL, false))
		e.shift_pressed = bool(_down.get(KEY_SHIFT, false))
		e.alt_pressed = bool(_down.get(KEY_ALT, false))
		Input.parse_input_event(e)
		Input.flush_buffered_events()


func let_go() -> void:
	for k in _down:
		hold(k, false)


func where() -> String:
	var p = m.player
	var s := "mode=%s room=%s gui=%s box=%s dlg=%s chg=%d cut=%s" % [m._MODE_NAMES[m.mode], m.current_room, m._menus.gui_state,
		QuitAppMenu.box_open, DialogueBox.is_open, m._change_timer, m.cutscene_active]
	if p != null and is_instance_valid(p):
		s += " pc=(%d,%d) ogr=%d lock=%d entry=%d stun=%d dead=%s" % [p.xl, p.yt, p.ogr, p.pc_lock_bits, p.entry_walk, p.stun_timer, p.is_dead]
	if m.ow_player != null:
		s += " ow=%s raft=%s paused=%s flute=%d" % [m.ow_player.cell(), m.ow_player.rafting, m.overworld_paused, m.ow_player.flute_timer]
	s += " hp=%d mp=%d xp=%d lives=%d" % [Player.hp, Player.mp, Player.xp, Player.lives]
	if m._fsel != null:
		s += " fs=%d cov=%s cur=%d" % [m._fsel.state, m._fsel.covered, m._fsel.main_cursor]
	if m._menus.gui_state == 3:
		s += " death=%d cs=%d" % [m._menus.death_screen.phase, m._menus.death_screen._cs_state]
	return s


func bad(what: String) -> void:
	bads += 1
	print("BAD %s place=%s seed=%d frame=%d stage=%s | %s" % [what, place, cs, frame, stage, where()])


var hp_seen := 1
func check() -> void:
	if opt.fz_trace == "1" and Player.hp != hp_seen:
		print("HP %d -> %d f=%d %s" % [hp_seen, Player.hp, frame, where()])
		hp_seen = Player.hp
	for h: String in errs.take():
		var key := h.substr(0, 160)
		seen_err[key] = int(seen_err.get(key, 0)) + 1
		if seen_err[key] <= 2:
			bad("ERROR " + h)
	if Player.hp < 0 or Player.hp > Player.HP_MAX or Player.mp < 0 or Player.mp > Player.MP_MAX \
			or Player.xp < 0 or Player.xp > 9999 or Player.lives < 0 or Player.xp_pending < 0 or Player.xp_drain < 0:
		if not seen_err.has("num%s" % cs):
			seen_err["num%s" % cs] = 1
			bad("NUMBERS max %d/%d pend=%d drain=%d" % [Player.HP_MAX, Player.MP_MAX, Player.xp_pending, Player.xp_drain])
	for d in Player.keys_by_dungeon:
		if Player.keys_by_dungeon[d] < 0 and not seen_err.has("keys%s" % cs):
			seen_err["keys%s" % cs] = 1
			bad("KEYS %s" % Player.keys_by_dungeon)
	var p = m.player
	if p != null and is_instance_valid(p) and m.mode == m.Mode.SIDE_SCROLL and m._change_timer <= 0 and m.current != null \
			and m._menus.gui_state == 0 and not QuitAppMenu.box_open:
		var sz: Vector2i = m.current.get_meta("map_size_px", Vector2i(512, 1024))
		if p.xl < -48 or p.xl > sz.x + 48 or p.yt < -400 or p.yt > sz.y + 80:
			oob += 1
			if oob == 400:
				bad("OUTSIDE size=%s" % sz)
		else:
			oob = 0


func frames(n: int) -> void:
	for i in n:
		await physics_frame
		frame += 1
		check()


func tap_(k: Key) -> void:
	hold(k)
	await frames(3)
	hold(k, false)
	await frames(3)


func can_act() -> bool:
	return m.mode == m.Mode.SIDE_SCROLL and m.player != null and m._change_timer <= 0 and not m._room_spawn_due \
		and not m._leaving.is_valid() and m.player.entry_walk == 0 and m.player.pc_lock_bits == 0 and m.player.stun_timer == 0 \
		and m._menus.gui_state == 0 and not QuitAppMenu.box_open and not DialogueBox.is_open and not m.cutscene_active \
		and not m.player.is_dead and not GameObj.engine_paused


func ow_act() -> bool:
	return m.mode == m.Mode.OVERWORLD and m.ow_player != null and m._change_timer <= 0 and not m._leaving.is_valid() \
		and not m.overworld_paused and not m.ow_player.rafting and m.ow_player.flute_timer == 0 \
		and m.ow_player.warp_state == 0 and m._menus.gui_state == 0


## What a player with a cool head does: out of every menu and talk, until Link stands and takes keys.
func calm(most := 7000) -> bool:
	stage = "calm"
	let_go()
	var t0 := frame
	var row := 0
	while frame - t0 < most:
		if can_act() or ow_act():
			row += 1
			if row >= 12:
				return true
			await frames(1)
			continue
		row = 0
		var g: int = m._menus.gui_state
		if m.mode == m.Mode.TITLE:
			await tap_(KEY_ENTER)
			await frames(30)
		elif m.mode == m.Mode.FILE_SELECT:
			await file_select()
		elif GameObj.engine_paused:
			await tap_(KEY_ESCAPE if m._app_paused else KEY_DELETE)
			await frames(10)
		elif QuitAppMenu.box_open:
			await frames(20)
			if QuitAppMenu.box_open and m._quit_menu.sub == QuitAppMenu.Sub.OPEN1:
				await tap_(KEY_ESCAPE)
			await frames(20)
		elif m._change_timer > 0 and g != MenuDirector.GuiState.OPTIONS:      # the options hold the room change
			await frames(1)
		elif g == MenuDirector.GuiState.DEATH:
			var d = m._menus.death_screen
			if d.phase == d.Phase.CONTINUE_SAVE and d._cs_state == d.CsState.IDLE:
				await tap_(KEY_ENTER)
			await frames(10)
		elif g == MenuDirector.GuiState.PAUSE or g == MenuDirector.GuiState.LEVEL_UP:
			await tap_(KEY_ENTER)
			await frames(45)
		elif g == MenuDirector.GuiState.OPTIONS:
			await tap_(KEY_ESCAPE)
			await frames(45)
		elif g == MenuDirector.GuiState.GEE:
			await tap_(KEY_ESCAPE)
			await frames(45)
		elif DialogueBox.is_open:
			await tap_(KEY_CTRL)
			await frames(14)
			if (frame - t0) % 200 > 100 and DialogueBox.is_open:      # a yes / no question takes Pause
				await tap_(KEY_ENTER)
		elif m.mode == m.Mode.OVERWORLD and m.overworld_paused:
			await tap_(KEY_ENTER)
		else:
			await frames(1)
			if (frame - t0) % 400 == 399:                             # the end scenes ask for it
				await tap_(KEY_ENTER)
	return false


func file_select() -> void:
	var f = m._fsel
	if f == null or f.covered:
		await frames(5)
		return
	var st: int = f.state
	if st == f.STATE_MAIN:
		if f.nl_active:
			await frames(10)
		elif f.main_cursor <= 3:
			await tap_(KEY_ENTER)
			await frames(40)
		else:
			await tap_(KEY_T)
			await frames(6)
	elif st == f.STATE_REGISTER:
		if f.register_cursor == FileSelect.ROW_DONE:
			await tap_(KEY_ENTER)
			await frames(40)
		else:
			await tap_(KEY_T)
			await frames(6)
	elif st == f.STATE_ELIMINATE:
		if f.eliminate_cursor == 3:
			await tap_(KEY_ENTER)
			await frames(40)
		else:
			await tap_(KEY_T)
			await frames(6)
	elif st == f.STATE_RANDO:
		await tap_(KEY_ESCAPE if r.randf() < 0.0 else [KEY_BACKSPACE, KEY_ENTER, KEY_DOWN, KEY_UP][r.randi() % 4])
		await frames(10)
	else:
		await frames(5)


func walks() -> bool:
	stage = "walk"
	if m.mode == m.Mode.OVERWORLD:
		var c0: Vector2i = m.ow_player.cell()
		for k in DIRS:
			hold(k)
			for i in 40:
				await frames(1)
				if m.ow_player == null or m.ow_player.cell() != c0:
					let_go()
					return true
			let_go()
		return false
	for t in 6:
		var p = m.player
		if p == null:
			return true
		var x0: int = p.xl
		var rm: String = m.current_room
		var y0: int = p.yt
		hold(KEY_RIGHT if t % 2 == 0 else KEY_LEFT)
		for i in 60:
			if t >= 2:
				hold(KEY_SPACE, i % 30 < 20)
			await frames(1)
			if m.player == null or not is_instance_valid(m.player) or m.current_room != rm or absi(m.player.xl - x0) >= 12 \
					or absi(m.player.yt - y0) >= 24 or not can_act():
				let_go()
				return true
		let_go()
		await frames(10)
	return false


func gui_wait(cond: Callable, most: int) -> bool:
	for i in most:
		if cond.call():
			return true
		await frames(1)
	return false


func pause_and_save(save: bool) -> void:
	stage = "pause"
	if m.mode == m.Mode.SIDE_SCROLL:
		await tap_(KEY_ENTER)
		if not await gui_wait(func(): return m._menus.gui_state == MenuDirector.GuiState.PAUSE or DialogueBox.is_open or not can_act(), 20):
			bad("NOPAUSE")
		if not await calm():
			bad("STUCK after pause")
			return
	if not save or m.mode != m.Mode.SIDE_SCROLL:
		return
	stage = "save"
	Player.xp = clampi(Player.xp, 0, Player.xp_next - 1)
	var it := Player.items
	if OptionsMenu.fullscreen:                       # Escape leaves full screen first, as in the original
		await tap_(KEY_F)
	await tap_(KEY_ESCAPE)
	if not await gui_wait(func(): return QuitAppMenu.box_open and m._quit_menu.sub == QuitAppMenu.Sub.OPEN1, 60):
		if m.mode == m.Mode.SIDE_SCROLL and can_act():
			bad("NOQUITBOX")
		return
	await tap_(KEY_DOWN)
	await tap_(KEY_ENTER)
	var d = m._menus.death_screen
	if not await gui_wait(func(): return m._menus.gui_state == 3 and d.phase == d.Phase.CONTINUE_SAVE and d._cs_state == d.CsState.IDLE, 300):
		bad("NOCONTINUE")
		return
	await frames(5)
	await tap_(KEY_DOWN)
	await frames(5)
	await tap_(KEY_ENTER)
	if not await gui_wait(func(): return m.mode == m.Mode.TITLE, 300):
		bad("NOTITLE")
		return
	var j = JSON.parse_string(FileAccess.get_file_as_string(SaveGame.slot_path(SaveGame.current_slot)))
	if not (j is Dictionary) or int(j.get("items", -1)) != it:
		bad("SAVEFILE")
	if not await calm():
		bad("STUCK after save")
	elif not can_act() and not ow_act():
		bad("NORUN after save")


func sig() -> String:
	var p = m.player
	return "%s|%s|%s|%s|%s|%s|%s|%s|%s" % [m.mode, m._menus.gui_state, DialogueBox.is_open, m._change_timer > 0, m._leaving.is_valid(),
		m.cutscene_active, p != null and is_instance_valid(p) and p.is_dead, m._fall != null, m.ow_player != null and m.ow_player.rafting]


func banned(k: Key) -> bool:
	return k == KEY_ESCAPE and (m.mode == m.Mode.TITLE or m.mode == m.Mode.FILE_SELECT)


func fuzz(n: int) -> void:
	stage = "fuzz"
	var style := ""
	var left := 0
	var dir := KEY_RIGHT
	var s0 := sig()
	var burst := 0
	var stop := int(opt.fz_stop)
	for i in n:
		if i >= stop:
			let_go()
			await frames(1)
			continue
		if left <= 0:
			style = opt.fz_style if opt.fz_style != "" else (["play", "play", "mash", "menu", "exit", "wild", "talk"] if opt.fz_mix == "0" else ["play", "exit", "talk", "talk", "near", "near", "play"])[r.randi() % 7]
			left = r.randi_range(60, 400)
			dir = DIRS[r.randi() % 2]
			let_go()
		left -= 1
		var s := sig()
		cover[s] = int(cover.get(s, 0)) + 1
		cover_rooms[m.current_room] = 1
		if s != s0:
			s0 = s
			if r.randf() < 0.5:
				burst = r.randi_range(1, 4)
		if burst > 0:                                  # on the very frames where something begins or ends
			burst -= 1
			for q in r.randi_range(1, 4):
				var k: Key = [KEY_ENTER, KEY_ESCAPE, KEY_O, KEY_T, KEY_CTRL, KEY_SPACE, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN][r.randi() % 10]
				if not banned(k):
					hold(k, r.randf() < 0.7)
		else:
			match style:
				"play":
					if r.randf() < 0.05:
						for k in DIRS:
							hold(k, r.randf() < 0.35)
					if r.randf() < 0.12: hold(KEY_SPACE, r.randf() < 0.6)
					if r.randf() < 0.15: hold(KEY_CTRL, r.randf() < 0.5)
					if r.randf() < 0.02: hold(KEY_T, r.randf() < 0.5)
				"exit":
					hold(dir)
					hold(KEY_SPACE, i % 50 > 25)
					if r.randf() < 0.1: hold(KEY_CTRL, r.randf() < 0.5)
					if r.randf() < 0.01: hold(KEY_UP, r.randf() < 0.5)
				"near":                                 # to and fro between the things of the room
					if i % 60 == 0 and m.player != null and is_instance_valid(m.player):
						var ns := in_group("enemies").filter(func(n): return "xl" in n)
						if not ns.is_empty():
							goal = ns[r.randi() % ns.size()]
					if m.player != null and is_instance_valid(m.player) and goal != null and is_instance_valid(goal):
						hold(KEY_RIGHT, goal.xl > m.player.xl + 6)
						hold(KEY_LEFT, goal.xl < m.player.xl - 6)
					hold(KEY_CTRL, i % 14 < 5)
					hold(KEY_UP, i % 70 < 10)
					hold(KEY_DOWN, i % 90 < 12)
					hold(KEY_SPACE, i % 50 > 32)
				"talk":
					if r.randf() < 0.06: hold(DIRS[r.randi() % 2], r.randf() < 0.5)
					hold(KEY_CTRL, i % 8 < 4)
					hold(KEY_UP, i % 40 < 12)
				"menu":
					var k: Key = (MENU + DIRS + ACTS)[r.randi() % 13]
					if r.randf() < 0.35 and not banned(k):
						hold(k, not bool(_down.get(k, false)))
				"mash":
					for k in DIRS + ACTS + MENU:
						if r.randf() < 0.12 and not banned(k):
							hold(k, r.randf() < 0.5)
				"wild":
					for k in DIRS + ACTS + MENU + ODD + (DEV if opt.fz_dev == "1" else []):
						if r.randf() < 0.05 and not banned(k):
							hold(k, r.randf() < 0.5)
		if opt.fz_file == "cucco" and i % 200 == 0:
			Player.spells_active |= 8
		if opt.fz_poke == "1" and m.mode == m.Mode.SIDE_SCROLL and Player.hp > 0 and m.player != null and not m.player.is_dead:
			if r.randf() < 0.0015:
				Player.hp = 1
				if opt.fz_trace == "1": print("POKE %d hp=1" % frame)
			if r.randf() < 0.0015:
				Player.xp_pending += [50, 200, 1000][r.randi() % 3]
				if opt.fz_trace == "1": print("POKE %d xp" % frame)
			if r.randf() < 0.001:
				Player.mp = Player.MP_MAX
			if r.randf() < 0.0008:
				Player.lives = 1
		await frames(1)
	let_go()


func loadout() -> void:
	var rich := r.randf() < 0.65
	Player.items = r.randi() & 0x7FFFFFF if r.randf() < 0.3 else (0x7FFFFFF if rich else 0)
	Player.spells_learned = 0xFF & ~8 | (8 if r.randf() < 0.5 else 0) if rich else 0
	Player.skills = 3 if rich else 0
	if place == "_WestA_44":                  # a cave in the sea: nobody gets there without the boots
		Player.items |= 8
	Player.keys_by_dungeon = {}
	Player.lives = r.randi_range(1, 4)
	Player.atk_level = r.randi_range(1, 8)
	Player.level_mag = r.randi_range(1, 8)
	Player.level_lif = r.randi_range(1, 8)
	Player.recompute_xp_next_on_load()
	Player.xp = 0
	Player.xp_pending = 0
	Player.xp_drain = 0
	Player.hp = Player.HP_MAX
	Player.mp = Player.MP_MAX
	if opt.fz_file == "cucco":
		Player.spells_learned |= 8
		Player.spells_active |= 8
		Player.cucco_skills = 31 if rich else r.randi() & 31
		Player.cucco2_acquired = r.randf() < 0.5


func go(p: String, _ex := "") -> bool:
	if p == "TITLE":
		if m.mode != m.Mode.TITLE:
			m.goto_title()
	elif p.begins_with("OW:"):
		var a := p.substr(3).split(":")
		overworld(m, Vector2i(int(a[0]), int(a[1])))
	else:
		if m.mode == m.Mode.OVERWORLD:
			m._exit_ow_mode()
		enter(m, p)
	return true


func boot(_speed := 1) -> void:
	m = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(m)
	current_scene = m
	await frames(30)


func _finalize() -> void:
	if not ended:
		print("BAD QUIT the program ended place=%s seed=%d frame=%d stage=%s" % [place, cs, frame, stage])


func run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("fz_"):
			opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	Engine.max_physics_steps_per_frame = 1
	match opt.fz_file:
		"rando": make_file(1, RandoGen.debug_lane_settings(), int(opt.fz_seed) * 1000 + 7)
		"quest2":
			make_file(1, {}, 777, 2)
		_: make_file(1)
	await boot()
	DevFlags.state = opt.fz_dev == "1"
	Halloween.enabled = opt.fz_file == "halloween"
	var places: PackedStringArray = opt.fz_places.split(",")
	var i := 0
	for p in places:
		place = p
		cs = int(opt.fz_seed) + i
		i += 1
		r.seed = cs * 7919 + 13
		seed(cs)
		GmRandom.reset()
		oob = 0
		frame = 0
		stage = "enter"
		if m.mode != m.Mode.TITLE and p != "TITLE" or true:
			go(p)
		loadout()
		var t := Time.get_ticks_msec()
		print("CASE %s seed=%d" % [p, cs])
		await frames(r.randi_range(1, 60))
		await fuzz(int(opt.fz_len))
		Player.debug_invincible = true
		var ok := await calm()
		if not ok:
			bad("STUCK")
		elif not await walks():
			if not await calm() or not await walks():
				bad("NOWALK")
		if ok:
			ok = await calm()
			if not ok:
				bad("STUCK after walk")
		if ok:
			await pause_and_save(i % int(opt.fz_save) == 0)
		Player.debug_invincible = false
		note("%s frames=%d ms=%d nodes=%d orph=%d | %s" % [p, frame, Time.get_ticks_msec() - t,
			Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), where()])
		if not ok:
			ended = true
			m.free()
			ended = false
			QuitAppMenu.box_open = false
			DialogueBox.is_open = false
			GameObj.engine_paused = false
			await boot()
	eq("FUZZ", "%d cases, BAD lines" % places.size(), bads, 0)
	print("COVER rooms=%d states=%d" % [cover_rooms.size(), cover.size()])
	for e in seen_err:
		print("SEEN %d x %s" % [seen_err[e], e])
	ended = true
