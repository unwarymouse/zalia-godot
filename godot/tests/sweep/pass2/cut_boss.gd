extends "base.gd"
## OWN_ERRORS (script errors are checked at the end)
## CUT. A boss room left in the middle of the sealing, the fight or the explosion, by the quit box or by a death: no gate, view
## hold, lock, shake or boss music is left for the next start (g_Room_End / g_Room_Start build everything anew).
const ROOMS := ["_PalcA_D", "_PalcF_8", "_PalcF_16", "_PalcG_35", "_PalcG_3A", "_EastA_51", "_PalcH_1C", "_PalcH_21"]
const NO_SEAL := ["_PalcH_1C", "_PalcH_21"]             # Ganon1_update.gml, Ganon3: no Boss_update_start; the room stays open


func the_boss() -> Node:
	for b in in_group("boss"):
		if b.get("director") != null:
			return b
	return null


## Over the middle of the arena on foot, from the side of the way in, as the view has to pass it.
func seal(side: int) -> bool:
	hold(KEY_RIGHT, m.player.xl < GmView.rm_w >> 1)      # Thunderbird and others appear only when the view comes near
	hold(KEY_LEFT, m.player.xl > GmView.rm_w >> 1)
	await wait(func(): return the_boss() != null, 200)
	let_go()
	var b := the_boss()
	if b == null:
		return false
	var ax: int = b.director.arena_x
	if ax <= 0:
		ax = GmView.rm_w >> 1
	m.player.xl = ax - 8 + 72 * side
	if m.player.yt < int(b.yt) - 40 or m.player.yt > int(b.yt) + 120:      # else the floor he came in on
		m.player.yt = int(b.yt) - 8
	m.player.position = Vector2(m.player.xl, m.player.yt)
	GmView.snap(m.player.xl + 8, m.player.yt + 16)
	for i in 400:
		if m.player == null or menu() != 0:
			break
		if is_instance_valid(b) and b.director.st != 0:
			let_go()
			return true
		hold(KEY_LEFT, side > 0)
		hold(KEY_RIGHT, side < 0)
		hold(KEY_SPACE, i % 60 > 40)
		await frames(1)
	let_go()
	return false


func run() -> void:
	await boot()
	make_file(1)
	await title_to_select()
	await play_slot(1)
	var a := OS.get_cmdline_user_args()
	for r in (a[0].split(",") if a.size() else ROOMS):
		for c in [[6, "quit", false], [90, "death", false], [40, "quit", true], [200, "death", true]]:
			Player.debug_invincible = true
			SaveGame.quests.clear()
			Player.items = 4095
			Player.crystals = 127                             # Thunderbird stands behind the barrier
			Player.xp = 0
			Player.xp_pending = 0
			Player.lives = 1
			await go(r)
			var ok := await seal(1)
			if r in NO_SEAL and the_boss() != null and menu() == 0:
				ok = true
			if not ok:
				await go(r)
				ok = await seal(-1)
			var tag := "%s %s+%d %s" % [r, "explodes" if c[2] else "sealed", c[0], c[1]]
			if not ok:
				note("NOT SEALED %s" % tag)
				break
			if c[2]:
				var b := the_boss()
				await wait(func(): return not is_instance_valid(b) or b.director.st == 3, 300)
				if is_instance_valid(b):
					b.director.start_death()
			await frames(c[0])
			if m.player == null or menu() != 0:
				note("he left by himself %s gui %d" % [tag, menu()])
				m._menus.drop_menu()
				continue
			var out := false
			if c[1] == "quit":
				out = await quit_box_yes()
			else:
				Player.debug_invincible = false
				m.player.is_dead = true
				m.player.stun_timer = 0
				out = await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 600)
			if not eq("CUT", tag + ": leaves", out, true):
				continue
			Player.xp_pending = 0
			Player.xp = 0
			await answer(0)
			await wait(func(): return menu() == 0, 900)
			eq("CUT", tag + ": he acts", await ready_to_act(700), true)
			eq("CUT", tag + ": music", [m._music_theme, m.music_player.playing, m._music_held], [m._room_theme(), true, false])
			eq("CUT", tag + ": the view is free", [m._vlb_x, m._vlb_gated, m._vlb_catchup, m.cutscene_cam_x, m.cutscene_active, GmView.view_lock & ~GmView.view_lock_rm],
				[-1, false, false, -1.0, false, 0])
			eq("CUT", tag + ": Link is to be seen", m.player.visible, true)
	eq("CUT", "script errors", errs.take(), [])
