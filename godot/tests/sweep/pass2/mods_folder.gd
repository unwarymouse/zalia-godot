extends "res://tests/sweep/pass1/base.gd"
## The folder mods/ next to the program (core/mod_info.gd): --mod NAME starts an adventure of its own, with its
## own saves and its own first room.

var home: String


func run() -> void:
	home = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	words()
	names()
	folders()
	info()
	starting()
	await whole_program()
	put_away(home)


func file(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(home.path_join(path).get_base_dir())
	var f := FileAccess.open(home.path_join(path), FileAccess.WRITE)
	f.store_string(text)
	f.close()


func put_away(dir: String) -> void:
	if DirAccess.dir_exists_absolute(dir):
		for f in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(f))
		for d in DirAccess.get_directories_at(dir):
			put_away(dir.path_join(d))
		DirAccess.remove_absolute(dir)


func words() -> void:
	var w := func(a: Array) -> Array:
		var o := ModInfo.wanted(PackedStringArray(a))
		return [Array(o.mods), o.edit, o.name, o.test]
	eq("MODS", "no option: nothing", w.call(["--room=_WestA_3", "--play"]), [[], false, "", false])
	eq("MODS", "--mod testmod", w.call(["--mod", "testmod"]), [["testmod"], false, "", false])
	eq("MODS", "--mod=testmod", w.call(["--mod=testmod", "--trial"]), [["testmod"], false, "", true])
	eq("MODS", "two mods, in order", w.call(["--mod", "a", "--mod=b"]), [["a", "b"], false, "", false])
	eq("MODS", "--mod without a name is a mistake, not no mod", w.call(["--mod", "--play"]), [[""], false, "", false])
	eq("MODS", "--mods=FOLDER is another option", w.call(["--mods=C:/x"]), [[], false, "", false])
	var f := func(a: Array) -> Variant: return ModInfo.wanted(PackedStringArray(a)).get("folders")
	eq("V36", "folders of --mods=, in order", [f.call([]), f.call(["--mods=C:\\x\\", "--mod", "a", "--mods=D:/y z"])], [[], ["C:/x", "D:/y z"]])
	eq("V36", "... one given twice counts once, and still goes over what it went over", [f.call(["--mods=C:/x", "--mods=C:/x"]), f.call(["--mods=C:/x", "--mods=C:/y", "--mods=C:/x/"])],
		[["C:/x"], ["C:/y", "C:/x"]])
	eq("MODS", "--edit alone", w.call(["--edit"]), [[], true, "", false])
	eq("MODS", "--edit testmod and --edit=testmod", [w.call(["--edit", "testmod"]), w.call(["--edit=testmod"])],
		[[[], true, "testmod", false], [[], true, "testmod", false]])


func names() -> void:
	for n in ["testmod", "My Quest 2", "a.b", "über", "a-b", "x-"]:
		eq("MODS", "'%s' can be a mod" % n, ModInfo.good_name(n), true)
	for n in ["", ".", "..", "../x", "a/b", "a\\b", "C:", "C:/x", ".git", "x.", "nul", "CON.x", "a*", "a?", "x".repeat(61), "-foo", "-", "--mod"]:
		eq("MODS", "'%s' cannot" % n.left(12), ModInfo.good_name(n), false)


## `ModInfo.home()` of this run is where the test is; the parts that look there are given their folder.
func folders() -> void:
	eq("MODS", "the mods stand next to the program (here: next to godot/)", ModInfo.home(),
		ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir() + "/mods")
	eq("MODS", "a mod that is not there: no folder, and a message with the place",
		[ModInfo.take(ModInfo.wanted(["--mod", "no such mod"])).size(), "no such mod" in ModInfo.fault, ModInfo.home() in ModInfo.fault], [0, true, true])
	eq("MODS", "a path is no name", [ModInfo.take(ModInfo.wanted(["--mod", ".."])).size(), ModInfo.fault != ""], [0, true])
	eq("MODS", "capital letters do not matter, the folder's own count", ModInfo._as_written("TESTmod", PackedStringArray(["other", "TestMod"])), "TestMod")
	file("mods/-foo/mod.json", "{}")
	ModInfo.place = home
	eq("V37", "a folder with a name that no mod can have: no mod, and a message that says so",
		[ModInfo.take(ModInfo.wanted(["--mod=-foo"])).size(), "'-foo' cannot be the name of a mod" in ModInfo.fault], [0, true])
	ModInfo.place = ""
	ModInfo.names = ["one"]
	eq("MODS", "saves of a mod, and those of a trial", [ModInfo.save_dir(), ModInfo.save_dir(true)], ["user://mods/one/", "user://mods/one/trial/"])
	ModInfo.names = ["one", "two"]
	eq("MODS", "saves of two mods together", ModInfo.save_dir(), "user://mods/one+two/")
	ModInfo.names = []
	eq("MODS", "no mod: the usual saves", ModInfo.save_dir(), "")
	ModInfo.fault = ""


func info() -> void:
	file("a/mod.json", '{"title": "First", "author": "A", "start": "_TownA_201"}')
	file("b/mod.json", '{"title": "Second", "continue": {"_Rauru": "_WestA_320", "_PalcA": "_PalcA_0010"}}')
	ModFiles.set_roots([home + "/a", home + "/b"])
	eq("MODS", "mod.json: the later mod over the earlier one", [ModInfo.text("title"), ModInfo.text("author"), ModInfo.start()], ["Second", "A", "_TownA_201"])
	eq("MODS", "continue in a town", MenuDirector.continue_exit("", 1), "_WestA_320")
	eq("MODS", "continue in a town that mod.json does not name", MenuDirector.continue_exit("", 2), "_TownA_402")
	eq("MODS", "continue in a palace", MenuDirector.continue_exit("_PalcA_8", 0), "_PalcA_0010")
	eq("MODS", "continue in another palace", MenuDirector.continue_exit("_PalcC_8", 1), "_PalcC_0020")
	eq("MODS", "continue without a town: where the adventure starts", MenuDirector.continue_exit("", 0), "_TownA_201")
	file("a/mod.json", "{ damaged")
	ModFiles.set_roots([home + "/a"])
	eq("MODS", "a damaged mod.json: as without one, and the log says so",
		[ModInfo.text("title", "ZALiA"), ModInfo.start(), "mod.json is damaged" in ModFiles.read(home + "/a/mod_log.txt")], ["ZALiA", "_WestA_0000", true])
	ModFiles.set_roots([])
	eq("MODS", "without a mod everything is the original's", [ModInfo.start(), MenuDirector.continue_exit("", 0), MenuDirector.continue_exit("", 8), MenuDirector.continue_exit("_PalcG_30", 0)],
		["_WestA_0000", "_WestA_0000", "_WestA_0000", "_PalcG_0020"])


func starting() -> void:
	file("s/mod.json", '{"start": "_TownA_201"}')
	ModFiles.set_roots([home + "/s"])
	var m := boot_main()
	m.start_run_at(ModInfo.start())
	settle(m)
	eq("MODS", "a new game starts in the room of mod.json", m.current_room, "_TownA_2")
	m.start_run_at("_WestA_7777")
	settle(m)
	eq("MODS", "a door that does not exist: the start of the adventure", m.current_room, "_TownA_2")
	ModFiles.set_roots([])
	m.start_run_at("_WestA_7777")
	settle(m)
	eq("MODS", "... and without a mod the North Palace", m.current_room, "_WestA_00")
	m.queue_free()


## The program itself, started like a player starts it
func whole_program() -> void:
	file("mods/Quest/mod.json", '{"title": "My Quest", "start": "_TownA_201"}')
	file("mods/Quest/data/enemies.json", '{"MyOwn": {"hp": 1}}')
	file("data/enemies.json", '{"Loose": {"hp": 1}}')
	var go := func(args: Array, after := []) -> Array:
		var out := []
		var all := ["--headless", "--path", ProjectSettings.globalize_path("res://")] + args + ["--", "--home=" + home] + after
		var rc := OS.execute(OS.get_executable_path(), PackedStringArray(all + (["--frames=30", "--room=_TownA_2", "--play"] if not "--edit" in args else [])), out, true)
		return [rc, str(out[0])]
	var r: Array = go.call(["--mod", "quest"])
	eq("MODS", "started with --mod quest: it runs, the log names its table", [r[0], "enemies.json is used" in ModFiles.read(home + "/mods/Quest/mod_log.txt"), "final_room=_TownA_2" in r[1]], [0, true, true])
	r = go.call(["--mod", "nothing"])
	eq("MODS", "started with --mod nothing: it ends and says what there is", [r[0], "There is no mod 'nothing'" in r[1], "Quest" in r[1]], [1, true, true])
	file("mods/Deep/Quest/mod.json", "{}")
	r = go.call(["--mod", "Deep"])
	eq("G2-01", "started with an adventure that lies one folder too deep: it ends and says where it lies", [r[0], "There is no adventure in %s/mods/Deep" % home in r[1], "one folder too deep" in r[1], "final_room" in r[1]], [1, true, true, false])
	r = go.call(["--mod", "../mods/Quest"])
	eq("MODS", "started with a path: it ends", [r[0], "There is no mod" in r[1]], [1, true])
	file("a folder/data/enemies.json", '{"Another": {"hp": 1}}')
	r = go.call([], ["--mods=" + home.replace("/", "\\") + "\\a folder"])
	eq("V36", "--mods=FOLDER after --: its table counts",
		[r[0], "final_room=_TownA_2" in r[1], ModFiles.read(home + "/a folder/mod_log.txt").strip_edges()], [0, true, "a folder/data/enemies.json is used"])
	for way in [[["--mods=" + home + "/no such"], []], [[], ["--mods="]]]:
		r = go.call(way[0], way[1])
		eq("V36", "--mods= with a folder that is not there: the program ends and says so (%s)" % ("before --" if way[1].is_empty() else "after --"),
			[r[0], "There is no folder '%s'" % (way[0] + way[1])[0].trim_prefix("--mods=") in r[1], "final_room" in r[1]], [1, true, false])
	r = go.call(["--mod", "quest", "--mods=" + home + "/a folder"])
	eq("V36", "--mod and --mods= before --: both count", [r[0], ModFiles.read(home + "/mods/Quest/mod_log.txt").count("enemies.json is used"), "a folder/data/enemies.json is used" in ModFiles.read(home + "/mods/Quest/mod_log.txt")], [0, 2, true])
	await process_frame
