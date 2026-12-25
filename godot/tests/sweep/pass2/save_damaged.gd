extends "base.gd"
## OWN_ERRORS (a damaged file may be reported)
## Q02. A save file that is there but cannot be read is somebody's game: before the slot gets a new game or is erased,
## its bytes have to stay in some other file, and an older such copy must not be lost for a newer one.
## A readable earlier copy may be loaded instead of it; that counts as well.
func kept(old: String) -> bool:
	for t in folder().values():
		if t == old or (old.length() > 40 and old.left(200) in t and t != ""):
			return true
	return false


func damage(kind: String, t: String) -> String:
	match kind:
		"last byte missing": return t.left(-1)
		"half": return t.left(t.length() / 2)
		"an array": return "[" + t + "]"
		"twice": return t + t
		_: return "\u0001garbage " + t.substr(30)
	

func run() -> void:
	for kind in ["last byte missing", "half", "an array", "twice", "garbage"]:
		for way in ["new game", "erase"]:
			empty_folder()
			var good := played_file(1)
			empty_folder()                         # no earlier copy is left: the hard case
			var t := damage(kind, good)
			write_text(SaveGame.slot_path(1), t)
			errs.take()
			SaveGame.read_slot_card(1)
			SaveGame.slot_seeds(1)
			RandoInfo.settings_of(1)
			eq("Q02", "%s: looking at it does not change it" % kind, read_text(SaveGame.slot_path(1)) == t, true)
			if way == "new game":
				SaveGame.register_slot(1, "NEWGAME ", 1, {}, {1: 5, 2: 7})
				eq("Q02", "%s, %s: the slot holds the new game" % [kind, way], SaveGame.read_slot_card(1).name, "NEWGAME ")
			else:
				SaveGame.eliminate_slot(1)
				eq("Q02", "%s, %s: the slot is empty" % [kind, way], SaveGame.read_slot_card(1).created, false)
			eq("Q02", "%s, %s: the old bytes are kept" % [kind, way], kept(t), true)
	# two damaged games in the same slot, one after the other
	empty_folder()
	var a := played_file(1, 1111).left(-1)
	empty_folder()
	write_text(SaveGame.slot_path(1), a)
	SaveGame.register_slot(1, "SECOND  ", 1, {}, {1: 5, 2: 7})
	SaveGame.current_slot = 1
	SaveGame.load_save()
	Player.xp = 2222
	SaveGame.save("WestA_000")
	var b := read_text(SaveGame.slot_path(1)).left(-1)
	for f in DirAccess.get_files_at(SaveGame.dir):       # the spare copy of the second one goes, too
		if FileAccess.get_file_as_string(SaveGame.dir + f).contains("SECOND"):
			DirAccess.remove_absolute(SaveGame.dir + f)
	write_text(SaveGame.slot_path(1), b)
	SaveGame.register_slot(1, "THIRD   ", 1, {}, {1: 5, 2: 7})
	eq("Q02", "the first damaged game is still kept after a second one", kept(a), true)
	eq("Q02", "and the second as well", kept(b), true)
	# an erased slot is no damaged one: erasing leaves nothing of the game that could come back
	empty_folder()
	played_file(2)
	SaveGame.save("WestA_000")
	SaveGame.eliminate_slot(2)
	eq("Q01", "an erased slot reads as empty", SaveGame.read_slot_card(2).created, false)
	write_text(SaveGame.slot_path(2), "")                  # and even when its file is lost afterwards
	eq("Q01", "an erased game does not come back from a copy", SaveGame.read_slot_card(2).created, false)
	eq("Q02", "script errors", errs.take(), [])
