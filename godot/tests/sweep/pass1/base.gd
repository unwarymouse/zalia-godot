extends SceneTree
## Shared part of the bug-sweep tests. A test extends this file and overrides run().
## Nothing here names a path of the port: `res://` is whatever --path points at.
const SB := preload("res://tests/service_boot.gd")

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
	seed(1337)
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
