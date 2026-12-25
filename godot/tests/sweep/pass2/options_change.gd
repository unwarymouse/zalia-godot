extends "base.gd"
## Q12, Q13. g_Step.gml:56-94: `if (!update_QuitAppMenu() && !update_OptionsMenu()) { if (!update_change_room()) ...`.
## Q12: while the options are open the entry spawns' timer (:82-89) stands. The frame they open on still counts, because
## update_OptionsMenu.gml:54 returns 0 there. Q13: they open in a room change, too, and the change waits.
func due_rooms() -> void:
	enter(m, "_TownA_2")
	eq("Q12", "setup: the entry spawns are due", [m._room_spawn_due, m._room_spawn_wait], [true, 2])
	while m._change_timer > 0:                       # the spawn timer starts when the change is over
		step(m)
	eq("Q12", "setup: two frames to go", [m._room_spawn_due, m._room_spawn_wait], [true, 2])
	key(KEY_O, true)
	step(m)                                          # opens; this frame counts
	key(KEY_O, false)
	eq("Q12", "the options are open", menu(), MenuDirector.GuiState.OPTIONS)
	eq("Q12", "one frame to go", [m._room_spawn_due, m._room_spawn_wait], [true, 1])
	step(m, 40)
	eq("Q12", "still one frame to go under the menu", [m._room_spawn_due, m._room_spawn_wait], [true, 1])
	key(KEY_O, true)
	step(m)
	key(KEY_O, false)
	var n := 0
	while menu() == MenuDirector.GuiState.OPTIONS and n < 100:
		step(m)
		n += 1
	step(m, 2)
	eq("Q12", "after it they come", m._room_spawn_due, false)
	settle(m)


func in_change(room: String, ex: String, at: int, what: String) -> void:
	enter(m, room)
	settle(m)
	step(m, 5)
	m._travel(m._find_exit(room, ex))
	step(m, at)
	var where: String = m.current_room
	key(KEY_O, true)
	step(m)
	key(KEY_O, false)
	eq("Q13", "%s: O opens the options" % what, menu(), MenuDirector.GuiState.OPTIONS)
	var t: int = m._change_timer
	step(m, 40)
	if menu() == MenuDirector.GuiState.OPTIONS:
		eq("Q13", "%s: the change waits under the menu" % what, [m._change_timer, m.current_room], [t, where])
	key(KEY_O, true)
	step(m)
	key(KEY_O, false)
	step(m, 40)
	settle(m)
	eq("Q13", "%s: the change goes on after it" % what, [menu(), m._change_timer, m._leaving.is_valid()], [0, 0, false])


func run() -> void:
	m = boot_main()
	Player.debug_invincible = true
	due_rooms()
	in_change("_WestA_00", "_WestA_0010", 3, "the empty frames before")
	in_change("_WestA_00", "_WestA_0010", 20, "the empty frames after")
	in_change("_PalcF_9", "_PalcF_940", 40, "the fall scene")
	m.free()
