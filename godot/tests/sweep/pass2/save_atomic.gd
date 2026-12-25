extends "base.gd"
## Q01. At every moment of a save the folder has to hold one whole file of the game that is being saved: the old one or
## the new one, under whatever name. A second thread reads the folder all the time while the game saves.
## The right values come from the request ("atomic write"), not from GML: file_save.gml writes straight, too.
var stop := false
var looks := 0
var bad := 0
var worst := ""
var want := ""                 # "" = json of a slot with this save_name; else a key that must be there
var stem := ""


func whole(t: String) -> bool:
	if t == "":
		return false
	var j := JSON.new()
	return j.parse(t) == OK and j.data is Dictionary and j.data.has(want)


func watch(dir: String) -> void:
	while not stop:
		var broken := []
		var ok := false
		for i in 20:                                 # nothing there at all: it is getting its new name, look again
			broken.clear()
			for f in DirAccess.get_files_at(dir):
				if not f.begins_with(stem):
					continue
				var h := FileAccess.open(dir + f, FileAccess.READ)
				if h == null:
					continue
				var t := h.get_as_text()
				h.close()
				if whole(t):
					ok = true
					break
				broken.append("%s %d bytes" % [f, t.length()])
			if ok or not broken.is_empty():
				break
		looks += 1
		if not ok:
			bad += 1
			worst = str(broken)


func watched(what: String, file_stem: String, key_: String, job: Callable, n: int) -> void:
	stem = file_stem
	want = key_
	stop = false
	looks = 0
	bad = 0
	var t := Thread.new()
	t.start(watch.bind(SaveGame.dir))
	while looks < 3:
		OS.delay_msec(1)
	var until := Time.get_ticks_msec() + 2500
	var i := 0
	while i < n and Time.get_ticks_msec() < until and bad < 5:
		job.call(i)
		i += 1
	stop = true
	t.wait_to_finish()
	note("%s: %d times written, %d looks, %d without a whole file %s" % [what, i, looks, bad, worst if bad else ""])
	eq("Q01", "%s: always a whole file there" % what, bad, 0)


func run() -> void:
	played_file(1)
	RandoGen.generate_for_slot(1, 777, [1], {}, false)
	for i in 400:                                    # a file as big as that of a long game
		SaveGame.consumed["_Room_%d" % i] = [1, 2, 3]
	SaveGame.save("WestA_000")
	watched("save()", "save_1.", "save_name", func(i): Player.xp = i; SaveGame.save("WestA_000"), 100000)
	watched("an option of the file", "save_1.", "save_name",
		func(i): SaveGame.set_file_setting("_Crystal_Required_Count", i % 7), 100000)
	SaveGame.load_save()
	SaveGame.file_settings = {"_Randomize_Item_Locations": 1}
	RandoData.hints_recorder = {"_Hint01_Dialogue": "X"}
	watched("the randomizer world with a found hint", "save_1_Rando_Data", "_Quest01_Rando_Data",
		func(_i): SaveGame.save("WestA_000"), 100000)
	RandoData.hints_recorder = {}
	OptionsMenu.save_prefs()
	watched("the preferences", "prefs", "_volume_music", func(i): OptionsMenu.mus_vol = i % 10; OptionsMenu.save_prefs(), 100000)
	# and the values that were written last are the ones that come back
	Player.xp = 4321
	SaveGame.save("WestA_000")
	Player.xp = 0
	SaveGame.load_save()
	eq("Q01", "the last save is the one that loads", Player.xp, 4321)
