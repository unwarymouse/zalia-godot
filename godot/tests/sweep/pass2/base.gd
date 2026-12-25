extends SceneTree
## Shared part of the Pass 2 tests, grown out of pass1/base.gd. A test extends this file and overrides run().
## Nothing here names a path of the port: `res://` is whatever --path points at.
## A test whose first comment has the word OWN_ERRORS judges error lines itself (script errors are counted by
## `errs`); for all others any error line in the log makes the run count as failed.
const SB := preload("res://tests/service_boot.gd")

## Every error the engine reports while the test runs. type 2 = script error.
class Errs extends Logger:
	var script_errors: Array = []
	var other: Array = []
	func _log_error(function: String, file: String, line: int, code: String, why: String, _n: bool, type: int, bt: Array) -> void:
		var s := "%s:%d %s %s %s" % [file, line, function, code, why]
		if type == ERROR_TYPE_SCRIPT:
			for b in bt:
				if b.get_frame_count() > 0:
					s += " | " + str(b.get_frame_file(0)) + ":" + str(b.get_frame_line(0))
			script_errors.append(s)
		else:
			other.append(s)
	func take() -> Array:
		var o := script_errors.duplicate()
		script_errors.clear()
		other.clear()
		return o

var errs := Errs.new()
var _pass := 0
var _fail := 0
var _name := ""


func _init() -> void:
	_name = String((get_script() as Script).resource_path).get_file().get_basename()
	_start.call_deferred()


func _start() -> void:
	# saves and preferences of this run only (godot.ps1 also gives each run its own user://)
	SaveGame.dir = "user://sweep_%s/" % _name
	DirAccess.make_dir_recursive_absolute(SaveGame.dir)
	for f in DirAccess.get_files_at(SaveGame.dir):
		DirAccess.remove_absolute(SaveGame.dir + f)
	OptionsMenu.prefs_path = SaveGame.dir + "prefs.json"
	if not OptionsMenu.prefs_path.begins_with("user://sweep_"):
		quit(3)
	seed(1337)
	OS.add_logger(errs)
	SB.install(get_root())
	@warning_ignore("redundant_await")
	await run()
	# a script error above leaves run() early or late; the runner scans for it either way
	print("SWEEP_TESTS %s pass=%d fail=%d" % [_name, _pass, _fail])
	quit()


func run() -> void:
	pass


## One check: `got` must equal `want` (the value derived from the GML).
func eq(cid: String, what: String, got: Variant, want: Variant) -> bool:
	var ok: bool = typeof(got) == typeof(want) and got == want
	if not ok and (got is int or got is float) and (want is int or want is float):
		ok = float(got) == float(want)
	if ok:
		_pass += 1
		print("PASS %s %s" % [cid, what])
	else:
		_fail += 1
		print("FAIL %s %s expected=%s got=%s" % [cid, what, want, got])
	return ok


func note(s: String) -> void:
	print("NOTE ", s)


## The real main scene, with its own _physics_process switched off: the test calls step().
func boot_main() -> Node:
	var m: Node = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(m)
	current_scene = m
	m.set_physics_process(false)
	if m._title != null:
		m._title.queue_free()
		m._title = null
	return m


## Into `room` by its exit `exit_name` ("" = its first), as the game does it.
func enter(m: Node, room: String, exit_name := "", run_start := false) -> void:
	m._enter_room(room, exit_name, false, run_start)


func step(m: Node, n := 1, held := 0) -> void:
	for i in n:
		GameInput.force_held = held
		m._physics_process(1.0 / 60.0)
	GameInput.force_held = 0


## Steps until the room change is over and Link can act.
func settle(m: Node, most := 300) -> int:
	for i in most:
		step(m)
		if m.mode == m.Mode.SIDE_SCROLL and m.player != null and m._change_timer <= 0 \
				and not m._room_spawn_due and m.player.entry_walk == 0:
			return i
	return most


func rows_of(m: Node, room: String) -> Array:
	var r: Dictionary = m.spawn_db.rooms[room]
	if r.has("spawns"):
		return r.spawns
	return m.spawn_db.tiles.get(r.tile, {}).get("spawns", [])


func in_group(g: String) -> Array:
	var o: Array = []
	for n in get_nodes_in_group(g):
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			o.append(n)
	return o


## One key tap through the engine's input, as the player's keyboard does it.
func key(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func tap(m: Node, k: Key) -> void:
	key(k, true)
	m._physics_process(1.0 / 60.0)
	key(k, false)
	m._physics_process(1.0 / 60.0)
	await process_frame


## The overworld, Link standing on `c`.
func overworld(m: Node, c: Vector2i) -> void:
	GameInput.force_held = 0
	m._change_reset()
	m._exit_ow_mode()
	m._show_overworld()
	m._enter_ow_mode(c)
	m._ow_spawn_timer = 250


# ------------------------------------------------------------------ files
func read_text(p: String) -> String:
	return FileAccess.get_file_as_string(p) if FileAccess.file_exists(p) else ""


func write_text(p: String, t: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(t)
	f.close()


## Everything in the save folder of this run, name -> text.
func folder() -> Dictionary:
	var o := {}
	for f in DirAccess.get_files_at(SaveGame.dir):
		o[f] = FileAccess.get_file_as_string(SaveGame.dir + f)
	return o


func empty_folder() -> void:
	for f in DirAccess.get_files_at(SaveGame.dir):
		FileAccess.set_read_only_attribute(SaveGame.dir + f, false)
		DirAccess.remove_absolute(SaveGame.dir + f)


## A played file in slot n, as the game writes it. Returns its text.
func played_file(n: int, xp := 5001, setts := {}, sd := 777) -> String:
	SaveGame.current_slot = n
	SaveGame.register_slot(n, "HERO%d   " % n, 1, setts, {1: sd, 2: sd ^ 0xFFFFFFFF})
	if not setts.is_empty():
		SaveGame.apply_start_handicaps(n, setts)
		RandoGen.generate_for_slot(n, sd, [1], setts, false)
	SaveGame.load_save()
	Player.xp = xp
	Player.atk_level = 8
	Player.items = 4095
	SaveGame.save("WestA_000")
	return read_text(SaveGame.slot_path(n))


# ------------------------------------------------------------------ the running game, on the engine's own frames
var m: Node
var _down := {}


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


func menu() -> int:
	return m._menus.gui_state


func can_act() -> bool:
	return m.mode == m.Mode.SIDE_SCROLL and m.player != null and m._change_timer <= 0 and not m._room_spawn_due \
		and m.player.entry_walk == 0 and m.player.pc_lock_bits == 0 and menu() == 0 and not QuitAppMenu.box_open


## Ten steps in a row: the game puts off leaving the room for a new life or run by one step.
func ready_to_act(most := 900) -> bool:
	var row := 0
	for i in most:
		row = row + 1 if can_act() else 0
		if row == 10:
			return true
		await frames(1)
	return false


func go(room: String, ex := "") -> bool:
	enter(m, room, ex)
	return await ready_to_act()


## `speed` game steps per 1/60 s; the step itself is unchanged.
func boot(speed := 1) -> void:
	Engine.physics_ticks_per_second = 60 * speed
	Engine.max_physics_steps_per_frame = maxi(8, speed)
	m = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(m)
	current_scene = m
	await wait(func(): return m.mode == m.Mode.TITLE, 900)


## A file in slot n, made as FileSelect._register_file does it.
func make_file(n: int, setts := {}, sd := 777, quest := 1) -> void:
	SaveGame.register_slot(n, "TEST%d   " % n, quest, setts, {1: sd, 2: sd ^ 0xFFFFFFFF})
	if not setts.is_empty():
		SaveGame.apply_start_handicaps(n, setts)
	RandoGen.generate_for_slot(n, sd, [quest], setts, false)


func title_to_select() -> bool:
	await wait(func(): return m.mode == m.Mode.TITLE and m._title != null, 900)
	await frames(60)
	for i in 20:
		if m.mode == m.Mode.FILE_SELECT:
			break
		await press(KEY_ENTER)
		await frames(30)
	return await wait(func(): return m._fsel != null and m._fsel.state == m._fsel.STATE_MAIN and not m._fsel.covered, 1200)


func play_slot(n: int) -> bool:
	for i in 8:
		if m._fsel.main_cursor == n - 1:
			break
		await press(KEY_T)
		await frames(10)
	await press(KEY_ENTER)
	await wait(func(): return m.mode == m.Mode.SIDE_SCROLL and m.player != null, 1500)
	return await ready_to_act()


## Escape, YES. True = the CONTINUE screen is up.
func quit_box_yes() -> bool:
	await press(KEY_ESCAPE)
	if not await wait(func(): return QuitAppMenu.box_open and m._quit_menu.sub == QuitAppMenu.Sub.OPEN1, 200):
		return false
	await press(KEY_DOWN)
	hold(KEY_ENTER)
	await frames(3)
	hold(KEY_ENTER, false)
	return await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 300)


## On the CONTINUE screen: 0 CONTINUE, 1 SAVE & QUIT, 2 QUIT ONLY.
func answer(n: int) -> void:
	var d = m._menus.death_screen
	await wait(func(): return d.phase == d.Phase.CONTINUE_SAVE and d._cs_state == d.CsState.IDLE, 1800)
	for i in n:
		await press(KEY_DOWN)
		await frames(10)
	await press(KEY_ENTER)
