extends Node
## Part of pack_smoke.ps1: runs inside the pack or the release program as an autoload. A new file by keys, some rooms, a
## room change, the overworld, a save, the title.
var m: Node

func key(k: Key, on: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = on
	Input.parse_input_event(e)

func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func press(k: Key) -> void:
	key(k, true)
	await frames(4)
	key(k, false)
	await frames(8)

func wait(c: Callable, most: int) -> bool:
	for i in most:
		if c.call():
			return true
		await frames(1)
	return false

func _ready() -> void:
	_go.call_deferred()

func _go() -> void:
	print("SMOKE start editor=%s release=%s" % [OS.has_feature("editor"), not OS.is_debug_build()])
	Engine.physics_ticks_per_second = 480
	Engine.max_physics_steps_per_frame = 16
	await wait(func(): return get_tree().current_scene != null, 300)
	m = get_tree().current_scene
	var ok := await wait(func(): return m.mode == m.Mode.TITLE and m._title != null, 900)
	SaveGame.register_slot(1, "SMOKE   ", 1, {}, {1: 5, 2: 7})
	RandoGen.generate_for_slot(1, 5, [1], {}, false)
	await frames(60)
	for i in 20:
		if m.mode == m.Mode.FILE_SELECT:
			break
		await press(KEY_ENTER)
		await frames(30)
	ok = ok and await wait(func(): return m._fsel != null and m._fsel.state == m._fsel.STATE_MAIN and not m._fsel.covered, 1500)
	await press(KEY_ENTER)
	ok = ok and await wait(func(): return m.mode == m.Mode.SIDE_SCROLL and m.player != null, 1500)
	print("SMOKE file plays ", ok)
	Player.debug_invincible = true
	var n := 0
	for r in ["_WestA_44", "_TownA_1", "_PalcA_D", "_PalcG_36", "_DthMt_1F", "_MazIs_B0", "_EastA_B3", "_TownB_2"]:
		m._enter_room(r, "", false, false)
		var there := await wait(func(): return m.current_room == r and m._change_timer <= 0, 400)
		if there and m.player != null and m.current != null and m.current.get_child_count() > 0:
			n += 1
		else:
			print("SMOKE not in ", r, ": ", m.current_room, " timer ", m._change_timer)
		key(KEY_RIGHT, true)
		await frames(240)
		key(KEY_RIGHT, false)
		if m.mode != m.Mode.SIDE_SCROLL:
			await wait(func(): return m._change_timer <= 0, 400)
	print("SMOKE rooms ", n)
	m._travel_to_ow({"name": "_PalcA_0020"})
	print("SMOKE overworld ", await wait(func(): return m.mode == m.Mode.OVERWORLD and m._change_timer <= 0, 400))
	await frames(120)
	Player.xp = 321
	SaveGame.save("WestA_000")
	Player.xp = 0
	SaveGame.load_save()
	print("SMOKE saved ", Player.xp == 321)
	m.goto_title()
	print("SMOKE title ", await wait(func(): return m.mode == m.Mode.TITLE and m._title != null, 600))
	await frames(120)
	print("SWEEP_SMOKE done")
	get_tree().quit()
