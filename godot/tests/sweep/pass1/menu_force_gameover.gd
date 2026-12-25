extends "base.gd"
## C003. update_QuitAppMenu.gml:148-161: YES -> room_goto_(7), rmB_ContinueSave: the CONTINUE / SAVE
## screen is the whole game until an answer is given.
func run() -> void:
	var m := boot_main()
	enter(m, "_WestA_00")
	settle(m)
	Player.lives = 3
	await tap(m, KEY_O)
	step(m, 40)
	var o = m._menus.options_menu
	eq("C003", "setup: the options menu is open", m._menus.gui_state == MenuDirector.GuiState.OPTIONS, true)
	var rows: Array = o._rows()
	for i in rows.size():
		if str(rows[i].id) == "gameover":
			o.cursor = i
	await tap(m, KEY_ENTER)
	step(m, 40)
	eq("C003", "setup: the box asks", m._quit_menu.box_open, true)
	QuitAppMenu.test_toggle = true
	step(m)
	QuitAppMenu.test_toggle = false
	await tap(m, KEY_ENTER)
	step(m, 60)
	eq("C003", "setup: the box is closed", m._quit_menu.box_open, false)
	eq("C003", "the CONTINUE screen owns the game", m._menus.gui_state == MenuDirector.GuiState.DEATH, true)
	eq("C003", "the game under it stands still", MenuDirector.sim_frozen(), true)
	var x0: int = m.player.xl
	step(m, 40, GameInput.R)
	eq("C003", "Link does not walk under it", m.player.xl, x0)
	var c0: int = m._menus.death_screen.cursor if "cursor" in m._menus.death_screen else -1
	note("death_screen cursor %d" % c0)
