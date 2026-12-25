extends "base.gd"
## Q06. Quit box YES or death while the room changes. Both leave with room_goto_(), and g_Room_End.gml:49-54 then drops
## the exit (exit_leave = exit_leave_pending = noone): Link is not taken through it later, and the run starts where
## get_continue_reen.gml says for the room he was still in. The CONTINUE screen steps by its own event
## (ContinueSaveScreen_Step_1), outside g_Step's test for a room change: it takes keys after its two frames (READY_CUE).
## Its music does wait for the rest of the change's timer (Audio_Room_Start.gml:152-157, update_change_room.gml:130-138).
func into_pipe(room: String, ex: String) -> bool:
	await go(room)
	var r: Rect2i = m.exit_rect(m._find_exit(room, ex))
	var pc: Player = m.player
	pc.xl = r.position.x + (r.size.x >> 1) - 8
	pc.yt = r.position.y - pc.hh() - 24
	pc.position = Vector2(pc.xl, pc.yt)
	await frames(60)
	hold(KEY_DOWN)
	var ok: bool = await wait(func(): return m.player != null and m.player.pipe_sink_timer > 0, 120)
	hold(KEY_DOWN, false)
	await frames(8)
	return ok


## The CONTINUE screen from its first frame: frames until it takes keys, and until its music plays.
func screen_times() -> Array:
	var d = m._menus.death_screen
	var keys := -1
	var music := -1
	for i in 200:
		if keys < 0 and d.phase == d.Phase.CONTINUE_SAVE and d._cs_state == d.CsState.IDLE:
			keys = i
		if music < 0 and m._music_theme == "_ContinueSave" and not m._music_held and m.music_player.playing:
			music = i
		if keys >= 0 and music >= 0:
			break
		await frames(1)
	return [keys, music]


func after_continue(what: String, want: String) -> void:
	eq("Q06", "%s: nothing builds a room under the screen" % what, m._menus.gui_state == MenuDirector.GuiState.DEATH, true)
	await answer(0)
	await wait(func(): return menu() == 0 and m.mode == m.Mode.SIDE_SCROLL and m.player != null and m._pending_exit == "" and m._change_timer > 0, 900)
	eq("Q06", "%s: the run starts in" % what, m.current_room, want)
	await frames(260)
	eq("Q06", "%s: and stays there" % what, m.current_room, want)
	eq("Q06", "%s: he can act" % what, await ready_to_act(), true)


func run() -> void:
	await boot()
	make_file(1)
	await title_to_select()
	eq("Q06", "setup: the file plays", await play_slot(1), true)
	Player.debug_invincible = true
	for p in [["_TownA_C", "_TownA_C01"], ["_TownA_10", "_TownA_1000"]]:
		eq("Q06", "setup: he sinks into the pipe of " + p[0], await into_pipe(p[0], p[1]), true)
		eq("Q06", "%s: YES in the pipe opens the CONTINUE screen" % p[0], await quit_box_yes(), true)
		await after_continue("quit in the pipe of " + p[0], "_WestA_00")
	# death in the pipe: not the last life, so the same room again by the exit he came in by
	await into_pipe("_TownA_C", "_TownA_C01")
	Player.lives = 3
	m.player.is_dead = true
	m.player.stun_timer = 0
	eq("Q06", "setup: the death screen", await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 60), true)
	await wait(func(): return menu() == 0, 2500)
	eq("Q06", "death in the pipe: his next life stands in", m.current_room, "_TownA_C")
	await frames(260)
	eq("Q06", "death in the pipe: and stays there", m.current_room, "_TownA_C")
	await ready_to_act()
	# the change itself: 9 frames before, 34 after, 109 of the fall scene
	for c in [["_WestA_00", "_WestA_0010", 4, "_WestA_00", "_WestA_00", 40], ["_PalcF_9", "_PalcF_940", 3, "_PalcF_9", "_PalcF_00", 12],
			["_PalcF_9", "_PalcF_940", 40, "_PalcF_9", "_PalcF_00", 110], ["_PalcH_6", "_PalcH_600", 40, "_PalcH_6", "_PalcH_00", 110],
			["_EastA_65", "_EastA_6500", 40, "_EastA_65", "_WestA_00", 110]]:
		var what := "quit %d frames into %s" % [c[2], c[1]]
		await go(c[0])
		m._travel(m._find_exit(c[0], c[1]))
		await frames(c[2])
		eq("Q06", what + ": the CONTINUE screen", await quit_box_yes(), true)
		var t := await screen_times()
		note("%s: keys after %d frames, music after %d" % [what, t[0], t[1]])
		eq("Q06", what + ": the screen takes keys within 5 frames", t[0] >= 0 and t[0] <= 5, true)
		eq("Q06", what + ": its music comes with the end of the change's timer", t[1] >= 0 and t[1] <= int(c[5]), true)
		eq("Q06", what + ": he has not left the room", m.current_room, c[3])
		await after_continue(what, c[4])

