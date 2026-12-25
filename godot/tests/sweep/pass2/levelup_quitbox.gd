extends "base.gd"
## OWN_ERRORS
## Q30. The quit box over the level-up menu: NO, Escape again in the very next frame, YES. g_Room_End.gml:15 sets
## g.menu_state = 0, so the menu of the next run begins at its first step, for the new Link; choosing costs what
## get_xp_next asks and never more than he has. The same way out through the options (O in that frame, FORCE GAME OVER).
func run() -> void:
	await boot()
	make_file(1)
	await title_to_select()
	await play_slot(1)
	Player.debug_invincible = true
	for way in ["Escape", "O"]:
		await go("_WestA_00")
		Player.atk_level = 8
		Player.level_mag = 8
		Player.level_lif = 1
		Player.xp = 0
		Player.recompute_xp_next_on_load()
		Player.xp = Player.xp_next
		var lv: LevelUpMenu = m._menus.level_up_menu
		eq("Q30", "setup: the level-up menu", await wait(func(): return menu() == MenuDirector.GuiState.LEVEL_UP and lv.menu_state >= 4, 60), true)
		await press(KEY_ESCAPE)
		await wait(func(): return m._quit_menu.sub == QuitAppMenu.Sub.OPEN1, 60)
		hold(KEY_ENTER)                                  # NO
		await wait(func(): return not QuitAppMenu.box_open, 60)
		hold(KEY_ENTER, false)
		if way == "Escape":
			hold(KEY_ESCAPE)                             # the frame after it has closed
			await frames(3)
			hold(KEY_ESCAPE, false)
			if not eq("Q30", "setup: the box again", QuitAppMenu.box_open, true):
				continue
		else:
			hold(KEY_O)
			await frames(3)
			hold(KEY_O, false)
			if not eq("Q30", "setup: the options", menu(), MenuDirector.GuiState.OPTIONS):
				continue
			m._menus.options_menu._shut()                # its row FORCE GAMEOVER (options_menu.gd:297-303)
			m._quit_menu.force_trigger_open()
		await wait(func(): return m._quit_menu.sub == QuitAppMenu.Sub.OPEN1, 60)
		await press(KEY_DOWN)
		await press(KEY_ENTER)
		eq("Q30", "%s: the CONTINUE screen" % way, await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 200), true)
		await answer(0)
		await wait(func(): return menu() == 0, 900)
		eq("Q30", "%s: he acts" % way, await ready_to_act(), true)
		eq("Q30", "%s: no level-up menu is left over" % way, [lv.is_open(), lv.menu_state], [false, 0])
		Player.level_lif = 7                             # life was the cheapest before, now attack is
		Player.atk_level = 1
		Player.xp = 0
		Player.recompute_xp_next_on_load()
		Player.xp = Player.xp_next
		var cost := Player.xp_next
		errs.take()
		await wait(func(): return menu() == MenuDirector.GuiState.LEVEL_UP, 60)
		await wait(func(): return lv.menu_state == 5, 60)
		await frames(20)
		await press(KEY_ENTER)
		eq("Q30", "%s: the next menu closes" % way, await wait(func(): return menu() == 0, 600), true)
		eq("Q30", "%s: it costs %d" % [way, cost], [Player.xp, Player.atk_level, Player.level_lif], [0, 2, 7])
		eq("Q30", "%s: script errors" % way, errs.take().slice(0, 1), [])
		m._menus.drop_menu()
