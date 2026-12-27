extends "base.gd"
## Q02. The file screen marks a file nobody can read (decided on 2026-12-24): DAMAGED in place of the name. The slot
## is taken, cannot be played, can be erased, and its bytes stay in some other file. Driven by keys in the real game.
func names() -> Array:
	return m._fsel.names.duplicate()


## The rows the cursor stops at in one round, from where it stands.
func stops(cursor: String) -> Array:
	var o: Array = []
	for i in 6:
		var at: int = m._fsel.get(cursor)
		if at in o:
			break
		o.append(at)
		await press(KEY_T)
		await frames(10)
	o.sort()
	return o


func page(st: int) -> bool:
	return await wait(func(): return m._fsel.state == st and not m._fsel.covered, 900)


func move_to(cursor: String, n: int) -> void:
	for i in 6:
		if m._fsel.get(cursor) == n:
			return
		await press(KEY_T)
		await frames(10)


func run() -> void:
	var rnd := {"_Randomize_Item_Locations": 1}
	var bad := played_file(1, 5001, rnd).left(-1)
	played_file(2, 5001, rnd)
	SaveGame.quest_num = 2                         # the card with the quest icon
	SaveGame.save("WestA_000")
	empty_folder_of(1)
	write_text(SaveGame.slot_path(1), bad)
	write_text(SaveGame.slot_path(3), "")
	await boot(4)
	eq("Q02", "the file screen comes up", await title_to_select(), true)
	eq("Q02", "the names", names(), ["DAMAGED ", "HERO2   ", "DAMAGED "])
	eq("Q02", "one of the empty file as well", m._fsel.cards[2].created, false)
	eq("Q02", "no REGISTER, no damaged slot to play", await stops("main_cursor"), [1, 4])
	eq("Q02", "looking at it does not change it", read_text(SaveGame.slot_path(1)) == bad, true)
	await move_to("main_cursor", 4)
	await press(KEY_ENTER)
	eq("Q02", "ELIMINATE comes up", await page(m._fsel.STATE_ELIMINATE), true)
	eq("Q02", "every slot can be erased", await stops("eliminate_cursor"), [0, 1, 2, 3])
	await move_to("eliminate_cursor", 0)
	await press(KEY_ENTER)
	await frames(20)
	eq("Q02", "erased", names(), ["        ", "HERO2   ", "DAMAGED "])
	eq("Q02", "the old bytes are kept", bad in folder().values(), true)
	await move_to("eliminate_cursor", 3)
	await press(KEY_ENTER)
	eq("Q02", "DONE leads to REGISTER", await page(m._fsel.STATE_REGISTER), true)
	eq("Q02", "for the slot that is empty now", m._fsel.register_file_num, 1)
	await move_to("register_cursor", FileSelect.ROW_RANDO)
	await press(KEY_ENTER)
	eq("Q02", "the RANDO pages cope with it", await page(m._fsel.STATE_RANDO), true)
	await frames(60)
	eq("Q02", "script errors", errs.take(), [])


## The files of slot n are gone, its spare copies too.
func empty_folder_of(n: int) -> void:
	for f in DirAccess.get_files_at(SaveGame.dir):
		if f.begins_with("save_%d" % n) or "_%d" % n in f:
			DirAccess.remove_absolute(SaveGame.dir + f)
