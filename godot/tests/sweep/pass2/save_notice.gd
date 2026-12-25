extends "base.gd"
## OWN_ERRORS (the game reports every refused write)
## Q03, Q04. The player is told when a save slot or a randomizer file could not be written (decided on 2026-12-24):
## one message for every place, on top of the picture, about 4 seconds, over a change of screen, without any part in
## the game. Nothing of it with a working disk, and nothing for the preferences.
func notices() -> Array:
	return get_root().get_children().filter(func(n): return n is SaveNotice and not n.is_queued_for_deletion())


func told(what: String, want := 1) -> void:
	await process_frame
	eq("Q04", what, notices().size(), want)


## Waits until the message is gone. Returns the seconds it took (this test runs with --fixed-fps 60).
func gone() -> float:
	for i in 900:
		if notices().is_empty():
			return i / 60.0
		await process_frame
	return -1.0


func protect(on: bool) -> void:
	for f in DirAccess.get_files_at(SaveGame.dir):
		FileAccess.set_read_only_attribute(SaveGame.dir + f, on)


func run() -> void:
	var rnd := {"_Randomize_Item_Locations": 1}
	make_file(1, rnd)
	await boot(4)
	await title_to_select()
	eq("Q04", "a file is played", await play_slot(1), true)
	m.house_service("save")
	await told("a good save says nothing", 0)

	# the save house; the slot and the found hints fail in the same save
	RandoData.hints_recorder["_Found_Hint_Num"] = "01"
	protect(true)
	OptionsMenu.save_prefs()
	await told("refused preferences say nothing", 0)
	SaveGame.save("WestA_000")
	await told("a refused save: one message for the slot and the randomizer file")
	var top := 0
	for c in get_root().find_children("*", "CanvasLayer", true, false):
		if c is not SaveNotice:
			top = maxi(top, c.layer)
	eq("Q04", "it is above every other layer", notices()[0].layer > top, true)
	var x: int = m.player.x if "x" in m.player else int(m.player.position.x)
	hold(KEY_RIGHT)
	await frames(60)
	hold(KEY_RIGHT, false)
	eq("Q04", "Link walks on under it", (m.player.x if "x" in m.player else int(m.player.position.x)) != x, true)
	SaveGame.save("WestA_000")
	await told("the next failure opens no second one")
	var secs := await gone()
	eq("Q04", "it goes after about 4 seconds (%.2f)" % secs, secs > 3.8 and secs < 4.3, true)

	for row in [["an option of the file", func(): SaveGame.set_file_setting("_Crystal_Required_Count", 3)],
			["the second quest", func(): SaveGame.quest2_rollover()],
			["a new file", func(): SaveGame.register_slot(1, "NEW     ", 1, rnd, {1: 5, 2: 7}, true)],
			["erasing", func(): SaveGame.eliminate_slot(1)]]:
		row[1].call()
		await told("refused: %s" % row[0])
		notices()[0].queue_free()

	# SAVE & QUIT: the screen stays, a second try, then QUIT ONLY
	m.force_continue_save()
	await answer(1)
	await told("refused: SAVE & QUIT")
	var d = m._menus.death_screen
	await frames(400)
	eq("Q04", "the CONTINUE screen stays", [m.mode == m.Mode.TITLE, d._cs_state == d.CsState.IDLE], [false, true])
	await gone()
	await press(KEY_ENTER)
	await told("and again")
	await press(KEY_DOWN)
	await press(KEY_ENTER)
	await wait(func(): return m.mode == m.Mode.TITLE, 300)
	eq("Q04", "QUIT ONLY leads to the title", m.mode == m.Mode.TITLE, true)
	await told("the message lives through the change of screen")
	await gone()

	# REGISTER with a folder in the place of the file
	DirAccess.make_dir_absolute(SaveGame.slot_path(2))
	await title_to_select()
	for i in 5:
		if m._fsel.main_cursor == 3:
			break
		await press(KEY_T)
		await frames(10)
	await press(KEY_ENTER)
	await wait(func(): return m._fsel.state == m._fsel.STATE_REGISTER and not m._fsel.covered, 900)
	eq("Q04", "REGISTER for slot 2", m._fsel.register_file_num, 2)
	for i in 5:
		if m._fsel.register_cursor == FileSelect.ROW_DONE:
			break
		await press(KEY_T)
		await frames(10)
	await press(KEY_ENTER)
	await told("refused: DONE on the REGISTER page")
	eq("Q04", "no card for it", m._fsel.cards[1].created, false)
	DirAccess.remove_absolute(SaveGame.slot_path(2))
	await gone()

	protect(false)
	SaveGame.current_slot = 1
	SaveGame.load_save()
	m.force_continue_save() if m.player != null else null
	eq("Q04", "a good save again", SaveGame.save("WestA_000"), true)
	await told("says nothing", 0)
	eq("Q04", "script errors", errs.take(), [])
