extends "base.gd"
## C003, C081. g_Step.gml:56: the quit box and the options open in a cutscene too, and YES ->
## room_goto_(7) leaves it: the CONTINUE / SAVE screen must take keys (ContinueSaveScreen_step.gml).
func run() -> void:
	for way in ["options", "quit box"]:
		var m := boot_main()
		enter(m, "_WestA_00")
		settle(m)
		Player.lives = 3
		m.cutscene_active = true          # as cutscene_chimney.gd:26 sets it for its length
		if way == "options":
			await tap(m, KEY_O)
			step(m, 40)
			var o = m._menus.options_menu
			eq("C081", "the options open in a cutscene", m._menus.gui_state == MenuDirector.GuiState.OPTIONS, true)
			var rows: Array = o._rows()
			for i in rows.size():
				if str(rows[i].id) == "gameover":
					o.cursor = i
			await tap(m, KEY_ENTER)
		else:
			await tap(m, KEY_ESCAPE)
		step(m, 40)
		eq("C081", "%s: the box asks" % way, m._quit_menu.box_open, true)
		QuitAppMenu.test_toggle = true
		step(m)
		QuitAppMenu.test_toggle = false
		await tap(m, KEY_ENTER)
		step(m, 200)
		eq("C081", "%s: the CONTINUE screen owns the game" % way, m._menus.gui_state == MenuDirector.GuiState.DEATH, true)
		var d = m._menus.death_screen
		var at: int = d._cs_idx
		await tap(m, KEY_DOWN)
		step(m, 20)
		eq("C081", "%s: DOWN moves the CONTINUE screen's cursor" % way, d._cs_idx, at + 1)
		await tap(m, KEY_UP)
		step(m, 20)
		await tap(m, KEY_ENTER)
		step(m, 400)
		eq("C081", "%s: CONTINUE starts a new run" % way, m._menus.gui_state == MenuDirector.GuiState.NONE, true)
		eq("C081", "%s: the cutscene is over" % way, m.cutscene_active, false)
		m.free()
