extends "base.gd"
## N10. Game over chosen while a real scene runs (Shadow Link's opening, Cutscene_ShadowBoss_1): after
## CONTINUE, and after SAVE & QUIT with a new start, nothing of the scene is left on Link or the view
## (g_Room_Start.gml:204-231, 1016: pc_lock, view_lock and cutscene go back to 0).
func run() -> void:
	for answer in ["CONTINUE", "SAVE"]:
		var m := boot_main()
		enter(m, "_PalcG_36")
		settle(m)
		Player.lives = 3
		var way := GameInput.L if m.player.xl > 256 else GameInput.R
		for i in 900:
			if m.cutscene_active:
				break
			step(m, 1, way)
		eq("N10", "setup: the scene runs (%s)" % answer, m.cutscene_active, true)
		step(m, 30)
		await tap(m, KEY_ESCAPE)
		step(m, 40)
		QuitAppMenu.test_toggle = true
		step(m)
		QuitAppMenu.test_toggle = false
		await tap(m, KEY_ENTER)
		step(m, 200)
		eq("N10", "setup: the CONTINUE screen (%s)" % answer, m._menus.gui_state == MenuDirector.GuiState.DEATH, true)
		if answer == "SAVE":
			await tap(m, KEY_DOWN)
			step(m, 20)
		await tap(m, KEY_ENTER)
		step(m, 500)
		eq("N10", "the cutscene is over (%s)" % answer, m.cutscene_active, false)
		if answer == "SAVE":
			eq("N10", "the title or file select stands", m.mode in [m.Mode.TITLE, m.Mode.FILE_SELECT], true)
			enter(m, "_WestA_00", "", true)
		settle(m)
		note("%s: room %s mode %s" % [answer, m._room_key(), m.mode])
		var p = m.player
		eq("N10", "Link is not locked (%s)" % answer, p.pc_lock_bits, 0)
		eq("N10", "Link is seen (%s)" % answer, p.visible, true)
		var x0: int = p.xl
		step(m, 60, GameInput.R)
		eq("N10", "Link walks (%s)" % answer, p.xl > x0 + 16, true)
		eq("N10", "nothing of the scene is left (%s)" % answer,
			in_group("enemies").filter(func(n): return n is CutsceneShadowBoss1 or n is CutsceneShadowBoss2).size(), 0)
		m.free()
