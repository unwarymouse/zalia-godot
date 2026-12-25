extends "base.gd"
## OWN_ERRORS (a warning of the headless picture server in _TownA_90 and _TownA_91; script errors are checked at the end)
## CUT. Scenes that lock Link, cut off in the middle by the quit box, a death or the overworld's way out: the next start
## has to be a clean one. Link acts and walks, the room's music plays, no lock, no camera hold, no menu and no warp are left.
## Rules from the GML: room_goto_ builds everything anew; g.pc_lock, cutscene and the timers are set in g_Room_Start.
const WANT_MUSIC := true


func left(tag: String) -> void:
	var ok := await ready_to_act(700)
	eq("CUT", tag + ": he can act again", ok, true)
	if not ok:
		note("%s mode %s gui %d lock %x timer %d dlg %s cut %s" % [m.current_room, m.mode, menu(), m.player.pc_lock_bits if m.player else -1,
			m._change_timer, DialogueBox.is_open, m.cutscene_active])
		return
	eq("CUT", tag + ": music", [m._music_theme, m.music_player.playing, m._music_held, m.jingle_active], [m._room_theme(), true, false, false])
	eq("CUT", tag + ": locks", [m.cutscene_active, m.cutscene_cam_x, DialogueBox.is_open, m.player.visible, m.player.walk_to_active,
		Player.restore_timer_hp, Player.restore_timer_mp, Player.xp_drain], [false, -1.0, false, true, false, 0, 0, 0])
	var x0: int = m.player.xl
	hold(KEY_LEFT)
	await frames(12)
	hold(KEY_LEFT, false)
	var x1: int = m.player.xl
	hold(KEY_RIGHT)
	await frames(24)
	hold(KEY_RIGHT, false)
	eq("CUT", tag + ": he walks", x1 != x0 or m.player.xl != x1, true)


func leave(how: String) -> bool:
	if how == "quit":
		return await quit_box_yes()
	Player.debug_invincible = false
	Player.lives = 1
	m.player.is_dead = true
	m.player.stun_timer = 0
	return await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 600)


func cut(tag: String, how: String) -> void:
	var at := "lock %x dlg %s crystals %d" % [m.player.pc_lock_bits if m.player else -1, DialogueBox.is_open, Player.crystals]
	if DialogueBox.is_open and how == "quit":         # the original opens no quit box over a talk; Escape must do nothing bad
		await press(KEY_ESCAPE)
		await frames(20)
		for i in 60:
			if not DialogueBox.is_open:
				break
			await press(KEY_CTRL)
			await frames(14)
			if i > 20:
				await press(KEY_ENTER)
	if not eq("CUT", tag + ": leaves (%s)" % at, await leave(how), true):
		note("gui %d box %s dlg %s" % [menu(), QuitAppMenu.box_open, DialogueBox.is_open])
		return
	await answer(0)
	await wait(func(): return menu() == 0, 900)
	await left(tag)
	Player.debug_invincible = true


## Beside the first of a kind of object, and what it says.
func at_npc(want: String) -> Node:
	for e in in_group("enemies"):
		if e is NPC and e.obj_name == want:
			m.player.xl = e.xl - 14
			m.player.yt = e.yt + 16 - m.player.hh() + (e.HH - 16 if "HH" in e else 0)
			m.player.position = Vector2(m.player.xl, m.player.yt)
			return e
	return null


func talk(want: String) -> Node:
	var npc := at_npc(want)
	if npc == null:
		return null
	for i in 40:
		if DialogueBox.is_open:
			break
		hold(KEY_RIGHT, npc.xl > m.player.xl + 4)
		hold(KEY_LEFT, npc.xl < m.player.xl - 4)
		await press(KEY_CTRL)
		await frames(6)
	let_go()
	return npc


func yes() -> void:
	for i in 60:
		if not DialogueBox.is_open:
			return
		await press(KEY_LEFT)
		await press(KEY_CTRL)
		await press(KEY_ENTER)
		await frames(10)


func soft_out() -> bool:
	await press(KEY_ENTER)
	if not m.overworld_paused:
		return false
	hold(KEY_CTRL)
	hold(KEY_BACKSPACE)
	var ok := await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 260)
	let_go()
	return ok


func run() -> void:
	await boot()
	make_file(1)
	await title_to_select()
	await play_slot(1)
	Player.debug_invincible = true

	# a crystal placed: rising, flash and fanfare, the refill
	for c in [[4, "quit"], [30, "death"], [120, "quit"], [500, "quit"]]:
		Player.crystals = 0
		Player.hp = 9
		Player.xp = 0
		var arena := ""
		for r in ["_PalcA_D", "_PalcB_14", "_PalcC_E"]:
			await go(r)
			var h: Node = null
			for e in in_group("enemies"):
				if e is CrystalHolder:
					h = e
			if h != null:
				arena = r
				m.player.xl = h.xl - 20
				m.player.yt = h.yt + 40
				m.player.position = Vector2(m.player.xl, m.player.yt)
				GmView.snap(h.xl, h.yt + 60)
				await frames(20)
				hold(KEY_RIGHT)
				await wait(func(): return Player.crystals != 0, 160)
				hold(KEY_RIGHT, false)
				break
		if not eq("CUT", "setup: a crystal goes in, %s" % arena, Player.crystals != 0, true):
			continue
		await frames(c[0])
		if m.mode == m.Mode.SIDE_SCROLL:
			var before := Player.crystals
			await cut("crystal +%d %s" % c, c[1])
			eq("CUT", "crystal +%d: it stays placed" % c[0], Player.crystals, before)

	# the map merchant: the offer, paid while the door opens
	for c in [["offer", 0, "quit"], ["paid", 6, "quit"], ["paid", 20, "death"]]:
		SaveGame.quests.erase("_Merchant0201_Paid")
		Player.level_lif = 8
		Player.atk_level = 8
		Player.level_mag = 8
		Player.recompute_xp_next_on_load()
		await go("_TownA_89")
		Player.xp = 3000
		await talk("NPC_D")
		if not eq("CUT", "setup: the merchant offers", DialogueBox.is_open, true):
			continue
		if c[0] == "paid":
			await yes()
			eq("CUT", "setup: paid", SaveGame.has_quest("_Merchant0201_Paid"), true)
			await frames(c[1])
		await cut("merchant %s +%d %s" % c, c[2])
		if c[0] == "paid":
			await go("_TownA_89")
			var doors := in_group("enemies").filter(func(e): return e is LockedDoor and not e.opened)
			eq("CUT", "merchant %s +%d: his door is gone the next time" % [c[0], c[1]], doors.size(), 0)

	# the games: gallery and climb
	for c in [["_TownA_90", 40, "quit"], ["_TownA_90", 300, "death"], ["_TownA_91", 40, "quit"], ["_TownA_91", 400, "quit"], ["_TownA_91", 200, "death"]]:
		Player.xp = 0
		await go(c[0])
		Player.xp = 500
		await talk("NPC_B")
		if not eq("CUT", "setup: %s offers his game" % c[0], DialogueBox.is_open, true):
			continue
		await yes()
		await frames(c[1])
		await cut("game %s +%d %s" % c, c[2])

	# the flute, and the flute's journey, on the overworld
	for c in [["flute", 5], ["flute", 100], ["warp", 1], ["warp", 2], ["warp", 3], ["warp", 4], ["warp", 5], ["warp", 6]]:
		Player.items = 16
		SaveGame.quests["_Warp_Qualified"] = 1
		for t in OWPlayer._WARP_DEST_LABELS:
			SaveGame.quests["_Warp_Qualified" + str(t[0])] = 1
		SaveGame.file_settings["_Randomize_Item_Locations"] = 1 if c[0] == "warp" else 0
		overworld(m, Vector2i(80, 80))
		await frames(90)
		hold(KEY_T, c[0] == "warp")
		await frames(2)
		await press(KEY_CTRL)
		hold(KEY_T, false)
		if c[0] == "warp":
			if not eq("CUT", "setup: the journey, state %d" % c[1], await wait(func(): return m.ow_player.warp_state == c[1], 1500), true):
				continue
		else:
			if not eq("CUT", "setup: the tune", m.ow_player.flute_timer > 0, true):
				continue
			await frames(c[1])
		var tag := "%s %d" % c
		var out := await soft_out()
		note("%s: way out while it runs: %s" % [tag, out])
		if out:
			await answer(0)
			await wait(func(): return menu() == 0, 900)
			await left(tag)
		else:
			await wait(func(): return m.ow_player.warp_state == 0 and m.ow_player.flute_timer == 0, 1500)
			if m.overworld_paused:
				await press(KEY_ENTER)
		overworld(m, Vector2i(80, 80))
		await frames(90)
		eq("CUT", tag + ": the next time on the overworld he is free", [m.ow_player.warp_state, m.ow_player.flute_timer, m.overworld_paused, m.ow_player.visible],
			[0, 0, false, true])
	SaveGame.file_settings.erase("_Randomize_Item_Locations")
	eq("CUT", "script errors", errs.take(), [])
