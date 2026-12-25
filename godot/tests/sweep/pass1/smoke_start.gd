extends "base.gd"
## The way a player goes: main scene, title, file select, the file's first room, walking, a room change,
## the overworld and back. Everything runs on the engine's own frames and keys; the log is scanned by the runner.
## This one passes on the code as it is and has to go on passing.
func frames(n: int) -> void:
	for i in n:
		await physics_frame


func press(k: Key, n := 3) -> void:
	key(k, true)
	await frames(n)
	key(k, false)
	await frames(3)


func wait(cond: Callable, most: int) -> bool:
	for i in most:
		if cond.call():
			return true
		await physics_frame
	return false


func run() -> void:
	SaveGame.register_slot(1, "SMOKE   ")
	var m: Node = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(m)
	current_scene = m
	await frames(2)
	eq("SMOKE", "the first frame stands", m.is_inside_tree() and m.is_physics_processing(), true)
	eq("SMOKE", "title", await wait(func(): return m.mode == m.Mode.TITLE and m._title != null, 60), true)
	await frames(90)
	for i in 10:
		if m.mode == m.Mode.FILE_SELECT:
			break
		await press(KEY_ENTER)
		await frames(20)
	eq("SMOKE", "file select", m.mode == m.Mode.FILE_SELECT, true)
	for i in 20:
		await frames(40)
		if m.mode == m.Mode.SIDE_SCROLL:
			break
		await press(KEY_ENTER)
	eq("SMOKE", "a room", await wait(func(): return m.mode == m.Mode.SIDE_SCROLL and m.player != null, 900), true)
	if m.player == null:
		return
	eq("SMOKE", "it is the North Palace", m.current_room, "_WestA_00")
	Player.debug_invincible = true
	eq("SMOKE", "Link can act", await wait(func(): return m._change_timer <= 0 and not m._pc_spawn_due \
		and m.player.entry_walk == 0 and m.player.ogr == 0, 600), true)
	var x0: int = m.player.xl
	GameInput.force_held = GameInput.R
	await frames(40)
	eq("SMOKE", "he walks right", m.player.xl > x0, true)
	GameInput.force_held = GameInput.R | GameInput.A
	await frames(10)
	eq("SMOKE", "he jumps", m.player.ogr != 0, true)
	GameInput.force_held = GameInput.B
	await frames(30)
	var was: String = m.current_room
	var left := false
	for i in 40:                                       # to the right, jumping over what stands there
		GameInput.force_held = GameInput.R | (GameInput.A if i % 2 else 0)
		left = await wait(func(): return m.current_room != was or m.mode == m.Mode.OVERWORLD, 25)
		if left:
			break
	GameInput.force_held = 0
	eq("SMOKE", "he leaves the room by its edge", left, true)
	await frames(60)
	eq("SMOKE", "into the next one", m.current_room, "_WestA_3")     # data_exit: _WestA_0010 -> _WestA_321
	m._travel_to_ow({})
	eq("SMOKE", "the overworld", await wait(func(): return m.mode == m.Mode.OVERWORLD, 120), true)
	await frames(60)
	m._travel_from_ow("_WestA_44", "_WestA_4410")
	eq("SMOKE", "into a field", await wait(func(): return m.mode == m.Mode.SIDE_SCROLL and m.current_room == "_WestA_44" \
		and m._change_timer <= 0 and m.player != null and m.player.entry_walk == 0, 600), true)
	await frames(60)
