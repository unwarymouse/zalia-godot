extends "base.gd"
## The rows FASTER MOVEMENT SPEED and SELF-HEALING of the DEV TOOLS page, in the running game.
## Faster: Input_GameTesting.gml:8-14 (right trigger held, both switches on, Link on the ground), PC_update_1a.gml:103-110,
## PC_init.gml:338 (HSPD_MAX1 24 + 16). Healing is the port's own: 2 hp a second.


func trigger(amount: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = 0
	e.axis = JOY_AXIS_TRIGGER_RIGHT
	e.axis_value = amount
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## A second to the right from the same place: the highest speed, and the pixels of 16 frames after it (speed / 16 a frame)
func walk(m: Node, from: Vector2i) -> Array:
	m.player.xl = from.x
	m.player.yt = from.y
	m.player.hspd = 0
	step(m, 4)
	var top := 0
	for i in 60:
		step(m, 1, GameInput.R)
		top = maxi(top, m.player.hspd if m.player.hspd < 128 else 0)
	var x: int = m.player.xl
	step(m, 16, GameInput.R)
	return [top, m.player.xl - x]


func healed(m: Node, frames_: int, hp := 10) -> int:
	Player.hp = hp
	Player._self_heal_clock = 0
	step(m, frames_)
	return Player.hp - hp


func run() -> void:
	var m := boot_main()
	enter(m, "_WestA_11")
	settle(m)
	Player.items = 0
	GameInput.gamepad_slot = 0
	var from := Vector2i(m.player.xl, m.player.yt)
	DevFlags.state = true
	DevFlags.dash = 1
	var slow := walk(m, from)
	trigger(1.0)
	var fast := walk(m, from)
	eq("DEV", "FASTER MOVEMENT on, without and with the right trigger: top speed", [slow[0], fast[0]], [24, 40])
	eq("DEV", "... and the pixels in 16 frames", [slow[1], fast[1]], [24, 40])
	DevFlags.state = false
	eq("DEV", "... not without DEV TOOLS STATE", walk(m, from)[0], 24)
	DevFlags.state = true
	DevFlags.dash = 0
	eq("DEV", "... and not when it is off", walk(m, from)[0], 24)
	trigger(0.0)
	GameInput.gamepad_slot = -1

	Player.debug_invincible = true
	eq("DEV", "SELF-HEALING off: nothing in 10 seconds", healed(m, 600), 0)
	DevFlags.self_healing = true
	eq("DEV", "on: 2 hp in a second, 20 in ten", [healed(m, 60), healed(m, 600)], [2, 20])
	eq("DEV", "... up to the full bar", [healed(m, 300, Player.HP_MAX - 3), Player.hp], [3, Player.HP_MAX])
	DevFlags.state = false
	eq("DEV", "... not without DEV TOOLS STATE", healed(m, 120), 0)
	DevFlags.state = true
	Player.hp = 10
	Player._self_heal_clock = 0
	tap(m, KEY_ENTER)
	step(m, 120)
	eq("DEV", "... not in the pause menu", [MenuDirector.sim_frozen(), Player.hp], [true, 10])
	tap(m, KEY_ENTER)
	for i in 200:
		if not MenuDirector.sim_frozen():
			break
		step(m, 1)
	Player.hp = 0
	Player.self_heal()
	Player._self_heal_clock = 29
	Player.self_heal()
	eq("DEV", "... and nobody comes back from the dead", Player.hp, 0)
	Player.hp = 10
	m.queue_free()
	await process_frame
	m = boot_main()
	overworld(m, Vector2i(73, 79))
	DevFlags.skip_encounters = true
	eq("DEV", "... on the overworld too", healed(m, 120), 4)
	m._set_ow_paused(true)
	eq("DEV", "... but not while it is paused", healed(m, 120), 0)
	DevFlags.set_all_default()
	Player.debug_invincible = false
	m.queue_free()
	await process_frame
