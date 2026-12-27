extends "res://tests/sweep/pass2/editor_values.gd"
## File, "Pack as a zip to share...": what is in the zip, that it is the same adventure once it is unpacked somewhere
## else, and that nothing is lost or left behind when it does not work.

const ENTRY := "Pack as a zip to share..."
const OW := "res://data/ow_tile_data/OvrwA_00.json"
const SOUND := "res://assets/music/mus_ZeldaII_FDS_GetItem2.ogg"
var zip: String
var there: String                              # where somebody else unpacks it


func run() -> void:
	there = ProjectSettings.globalize_path(SaveGame.dir) + "there"
	put_away(there)
	clean_up()
	await fresh()
	zip = place + "/mods/testmod.zip"
	await unchanged()
	await whole_adventure()
	private_paths()
	names()
	why_it_stays()
	await the_older_one()
	names_that_are_taken()
	await changed_outside()
	await faults()
	too_large()
	put_away(there)
	await done()


## What put_away cannot see or delete, should the last run have ended half way
func clean_up() -> void:
	var mods := ProjectSettings.globalize_path(SaveGame.dir) + "place/mods/"
	for f in ["testmod.zip", "testmod.zip.old", "testmod/assets/hidden.png"]:
		if FileAccess.file_exists(mods + f):
			FileAccess.set_read_only_attribute(mods + f, false)
			FileAccess.set_hidden_attribute(mods + f, false)


## The files in a zip, without its folders
func inside(z: ZIPReader) -> Array:
	var out := Array(z.get_files()).filter(func(f: String) -> bool: return not f.ends_with("/"))
	out.sort()
	return out


func content(of: String, f: String) -> PackedByteArray:
	var z := ZIPReader.new()
	z.open(of)
	var out := z.read_file(f)
	z.close()
	return out


func junk(f: String, text := "x") -> void:
	DirAccess.make_dir_recursive_absolute(mod_dir.path_join(f).get_base_dir())
	var h := FileAccess.open(mod_dir.path_join(f), FileAccess.WRITE)
	h.store_string(text)
	h.close()


## As an unpacker does it that knows nothing of the game
func unpack(of: String, to: String) -> void:
	var z := ZIPReader.new()
	z.open(of)
	for f in z.get_files():
		if f.ends_with("/"):
			DirAccess.make_dir_recursive_absolute(to.path_join(f))
			continue
		DirAccess.make_dir_recursive_absolute(to.path_join(f).get_base_dir())
		var h := FileAccess.open(to.path_join(f), FileAccess.WRITE)
		h.store_buffer(z.read_file(f))
		h.close()
	z.close()


func unchanged() -> void:
	junk("data/notes.json", "{}")
	await choose("File", ENTRY)
	var z := ZIPReader.new()
	eq("PACK", "an adventure without any change: a zip all the same", z.open(zip), OK)
	eq("PACK", "... with mod.json and a word for the player", inside(z), ["how to play testmod.txt", "testmod/mod.json"])
	z.close()
	eq("PACK", "the line at the bottom says where it is, and names a table that the game does not know", ed._status.text, "Packed: %s. Not in it: data/notes.json, which the game does not read." % zip)
	DirAccess.remove_absolute(mod_dir + "/data/notes.json")
	var long := "assets/%s.png" % "x".repeat(150)
	junk(long)
	await choose("File", ENTRY)
	ed._ask.confirmed.emit()
	ed._ask.hide()
	eq("PACK", "a name that is too long is no matter of what the game reads", ed._status.text, "Packed: %s. Not in it: %s, with a name of more than 150 letters or in too many folders." % [zip, long])
	DirAccess.remove_absolute(mod_dir + "/" + long)
	eq("PACK", "no half zip is left, and the zip is no adventure of its own", [files(place + "/mods").filter(func(f: String) -> bool: return not "/" in f), Array(ModInfo.all())], [["testmod.zip"], ["testmod"]])
	DirAccess.remove_absolute(zip)


func whole_adventure() -> void:
	var room := RoomBook.map_path("PalcA_013")
	ed.p.put(room, ["layers", 0, "data", 5], 77)
	ed.p.put(RoomBook.ROOMS, ["rooms", "_WestA_6", "dark"], 1)
	ed.p.put(OW, ["layers", 0, "data", 300], 5)
	ed.p.put(ModProject.MOD, ["title"], "100 % Hyrule")
	ed.p.put(ModProject.MOD, ["author"], "Jürgen")
	var pic := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	pic.fill(Color.RED)
	DirAccess.make_dir_recursive_absolute(mod_dir + "/assets/tilesets")
	pic.save_png(mod_dir + "/assets/tilesets/Höhle ß.png")
	DirAccess.copy_absolute(ProjectSettings.globalize_path(SOUND), mod_dir + "/assets/New.OGG")
	var noise := FileAccess.open(mod_dir + "/assets/Noise.wav", FileAccess.WRITE)     # more than is read at a time
	noise.store_buffer(Crypto.new().generate_random_bytes(3000000))
	noise.close()
	var skin := "custom_playercharacter_graphics/Zoe_Me.jpg"
	junk(skin)
	junk("custom_dungeon_graphics/Moss_Me.png")
	junk("ow_tile_data/OverworldData01.txt")
	junk("assets/Empty.png", "")
	for f in ["data/empty.json", "data/spawns - copy.json", "data/ow_tile_data/ow_area_names.json", "ow_tile_data/OvrwA_00 - Copy.json"]:
		junk(f, "{}")
	junk("Credits.txt", "Music by somebody")
	for f in ["mod_log.txt", "data/spawns.json.bak", "data/x.json.damaged", "data/x.json.damaged2", "data/x.json.outside", "data/x.json.outside12", "data/x.json.tmp",
			"mod.json.bak", ".hidden", ".git/config.json", "assets/.DS_Store", "data/.x.json", "data/.old/x.json", "assets/hidden.png", "old.zip", "testmod/save.json", "notes.txt", "assets/tilesets/cave.xcf"]:
		junk(f)
	FileAccess.set_hidden_attribute(mod_dir + "/assets/hidden.png", true)            # as Windows hides one
	eq("PACK", "before: not saved", ed.p.unsaved(), true)
	await choose("File", ENTRY)
	eq("PACK", "it saves first, then the zip stands beside the folder", [ed.p.unsaved(), FileAccess.file_exists(zip)], [false, true])
	var z := ZIPReader.new()
	eq("PACK", "the zip can be read", z.open(zip), OK)
	var want := ["Credits.txt", "assets/Empty.png", "assets/New.OGG", "assets/Noise.wav", "assets/tilesets/Höhle ß.png", "custom_dungeon_graphics/Moss_Me.png", skin,
		"data/spawns.json", "mod.json", "ow_tile_data/OverworldData01.txt", "ow_tile_data/OvrwA_00.json", "rm_tile_data/PalcA/PalcA_013.json"]
	eq("PACK", "only what the game reads, credits, and a word for the player", inside(z), ["how to play testmod.txt"] + want.map(func(f: String) -> String: return "testmod/" + f))
	eq("PACK", "byte for byte", want.filter(func(f: String) -> bool: return z.read_file("testmod/" + f) != FileAccess.get_file_as_bytes(mod_dir.path_join(f))), [])
	z.close()
	eq("PACK", "what the game does not read is named, but not what the editor keeps; the one problem is that OverworldData01.txt is there", ed._status.text,
		"Packed: %s. File, Look for problems still lists at least 1. Not in it: notes.txt and 7 more, which the game does not read." % zip)
	FileAccess.set_hidden_attribute(mod_dir + "/assets/hidden.png", false)
	DirAccess.remove_absolute(mod_dir + "/assets/hidden.png")
	var how := content(zip, "how to play testmod.txt").get_string_from_utf8()
	eq("PACK", "... the easy way first: the row ADVENTURE", [how.find("stands at ADVENTURE") > how.find("Unpack this zip"), how.find("--mod") > how.find(AdventureSelect.ADD)], [true, true])
	eq("G2-09", "... and that the game remembers it: how one gets back to the original, whose name on the page is that",
		["the game starts with it every time. To play the original again, choose %s in the same place.\r\n" % AdventureSelect.plain("ZALiA") in how, how.find("every time") > how.find("The adventure has saves of its own.")], [true, true])
	eq("PACK", "the word for the player: which adventure, where it goes, how it starts, on Windows and on a Mac",
		[how.begins_with("100 % Hyrule, by Jürgen\r\n"), "mods\\testmod\\mod.json" in how, "ZALiA.exe --mod testmod\r\n" in how, "open -n ZALiA.app --args --mod testmod\r\n" in how],
		[true, true, true, true])
	await somewhere_else(room)


## Unpacked into an empty folder of adventures it is the same one, for the editor and for the game.
func somewhere_else(room: String) -> void:
	var tables := [room, RoomBook.ROOMS, OW, "res://data/ow_exit_table.json"]
	var read := func() -> Array: return tables.map(func(p: String) -> String: return ModFiles.text(p)) + [ModInfo.text("title"), ModInfo.text("author")]
	ModFiles.set_roots([])
	var plain: Array = read.call()
	ModFiles.set_roots([mod_dir])
	var before: Array = read.call()
	DirAccess.make_dir_recursive_absolute(there + "/mods")
	unpack(zip, there + "/mods")
	ModInfo.place = there
	var root := ModInfo.take(ModInfo.wanted(["--mod", "testmod"]))
	eq("PACK", "unpacked into mods it is an adventure", [Array(root), ModInfo.fault], [[there + "/mods/testmod"], ""])
	ModFiles.set_roots(root)
	eq("PACK", "... its tables and maps are the same as before", read.call(), before)
	eq("PACK", "... and not those of the game", [0, 1, 2].filter(func(i: int) -> bool: return before[i] == plain[i]), [])
	var pic := "res://assets/tilesets/Höhle ß.png"
	eq("PACK", "... its picture and its sound are there", [ModFiles.asset(pic), (load(pic) as Texture2D).get_image().get_pixel(3, 3), (load("res://assets/New.ogg") as AudioStream).get_length()],
		[there + "/mods/testmod/assets/tilesets/Höhle ß.png", Color.RED, (load(SOUND) as AudioStream).get_length()])
	var p := ModProject.new()
	var fault := p.open("testmod")
	eq("PACK", "... and the editor opens it with what was changed", [fault, p.folder, p.at(room, ["layers", 0, "data", 5]), p.at(RoomBook.ROOMS, ["rooms", "_WestA_6", "dark"]), p.at(OW, ["layers", 0, "data", 300])],
		["", there + "/mods/testmod", 77.0, 1.0, 5.0])
	var out := []
	var rc := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--mod", "testmod", "--", "--home=" + there, "--frames=60", "--room=_PalcA_3", "--play"], out, true)
	var told := ModFiles.read(there + "/mods/testmod/mod_log.txt")
	eq("PACK", "the game itself plays it, with its map", [rc, "final_room=_PalcA_3" in out[0], "PalcA_013.json is used" in told, "SCRIPT ERROR" in out[0]], [0, true, true, false])
	ModInfo.names = []
	ModInfo.place = place
	ModFiles.set_roots([mod_dir])


## A map that was made in Tiled can name folders of this computer.
func private_paths() -> void:
	var folder := there + "/tiled"
	var map := func(sources: Array, target: String) -> String:
		return JSON.stringify({"editorsettings": {"export": {"format": "json", "target": target}}, "layers": [{"data": [1, 2], "opacity": 0.1}],
			"tilesets": sources.map(func(s: String) -> Dictionary: return {"firstgid": 1, "source": s})})
	var put_in := func(f: String, text: String) -> void:
		DirAccess.make_dir_recursive_absolute(folder.path_join(f).get_base_dir())
		var h := FileAccess.open(folder.path_join(f), FileAccess.WRITE)
		h.store_string(text)
		h.close()
	put_in.call("mod.json", "{}")
	put_in.call("rm_tile_data/WestA/WestA_1.json", map.call(["C:\\Users\\somebody\\tiled\\ts_A.tsx", "/home/somebody/ts B.tsx", "../../../somebody/ts_C.tsx", "ts_D.tsx"], "D:/somebody/out.json"))
	put_in.call("ow_tile_data/OvrwA_00.json", map.call(["C:/somebody/ts_A.tsx"], "x.json"))
	put_in.call("data/dialogue.json", '{"source": "a/b"}')
	put_in.call("rm_tile_data/WestA/WestA_2.json", map.call(["C:\\Müller\\ts_Höhle.tsx", "../Müller/ts_Höhle.tsx", "ts_Höhle.tsx", "D:\\ur\\u00f6.tsx"], "x").replace("ö", "\\u00f6").replace("ü", "\\u00fc"))
	eq("PACK", "a map from another program can be packed", Packer.pack("m", folder, there + "/m.zip"), "")
	var m = JSON.parse_string(content(there + "/m.zip", "m/rm_tile_data/WestA/WestA_1.json").get_string_from_utf8())
	eq("PACK", "... the folders of this computer are not in it, its pictures are in tiled/ of the program", [m.tilesets.map(func(s: Dictionary) -> String: return s.source), m.editorsettings.export.target],
		[["../../../../tiled/ts_A.tsx", "../../../../tiled/ts B.tsx", "../../../../tiled/ts_C.tsx", "../../../../tiled/ts_D.tsx"], "out.json"])
	eq("PACK", "... the rest is as it was", m.layers, [{"data": [1.0, 2.0], "opacity": 0.1}])
	m = JSON.parse_string(content(there + "/m.zip", "m/rm_tile_data/WestA/WestA_2.json").get_string_from_utf8())
	eq("PACK", "... names of pictures that a script has written with \\u00f6 stay whole", m.tilesets.map(func(s: Dictionary) -> String: return s.source),
		["ts_Höhle", "ts_Höhle", "ts_Höhle", "u00f6"].map(func(n: String) -> String: return "../../../../tiled/%s.tsx" % n))
	eq("PACK", "... the same for the overworld", JSON.parse_string(content(there + "/m.zip", "m/ow_tile_data/OvrwA_00.json").get_string_from_utf8()).tilesets[0].source, "../../../tiled/ts_A.tsx")
	put_in.call("rm_tile_data/WestA/WestA_2.json", '{"tilesets":[{"source":"C:\\\\x\\\\\\u00dcbung.tsx"}],"properties":[{"name":"a","type":"file","value":"C:/Users/x/p.png"},{"name":"b","type":"string","value":"a/b"}]}')
	Packer.pack("m", folder, there + "/m.zip")
	m = JSON.parse_string(content(there + "/m.zip", "m/rm_tile_data/WestA/WestA_2.json").get_string_from_utf8())
	eq("PACK", "... also one that begins with such a letter, and a property that names a file loses its folder", [m.tilesets[0].source, m.properties[0].value, m.properties[1].value],
		["../../../../tiled/Übung.tsx", "p.png", "a/b"])
	eq("PACK", "... but a table is left alone", content(there + "/m.zip", "m/data/dialogue.json").get_string_from_utf8(), '{"source": "a/b"}')
	eq("PACK", "no file has the place of this adventure in it", Array(Packer.files(mod_dir)).filter(func(f: String) -> bool: return place in content(zip, "testmod/" + f).get_string_from_ascii()) + ([1] if place in content(zip, "how to play testmod.txt").get_string_from_utf8() else []), [])


func names() -> void:
	var other := there + "/Über.zip"
	eq("PACK", "a name with a space and an umlaut", Packer.pack("Über 2", mod_dir, other), "")
	var z := ZIPReader.new()
	z.open(other)
	eq("PACK", "... stands in the zip as it is", [z.file_exists("Über 2/mod.json"), z.file_exists("how to play Über 2.txt")], [true, true])
	z.close()
	eq("PACK", "... and in quotes where the player has to type it", 'ZALiA.exe --mod "Über 2"\r\n' in content(other, "how to play Über 2.txt").get_string_from_utf8(), true)
	eq("PACK", "the kinds of files are those that the game reads", [Packer.PARTS.keys().slice(0, 4), Packer.PARTS.assets],
		[["rm_tile_data", "ow_tile_data", "data", "assets"], ModLoader.TYPES.keys()])
	eq("PACK", "... the folders too", [Packer.PARTS.has(PCSkins.CUSTOM_DIR_NAME), Packer.PARTS.has(TileDB.CUSTOM_DUNGEON_DIR), ModFiles.DIRS.map(func(d: Array) -> String: return d[1].trim_suffix("/"))], [true, true, Packer.PARTS.keys().slice(0, 4)])


## Windows cannot have a ":" in a name, so the list is given here.
func why_it_stays() -> void:
	var pack: GDScript = load("res://editor/more/pack.gd")
	var long := "assets/%s.png" % "x".repeat(150)
	var why := func(f: Array) -> Array: return Array(pack._not_in_it(f))
	eq("Z3", "a file that the game would read, but with a \":\" in its name", why.call(["assets/a:b.png"]), ["Not in it: assets/a:b.png, with a \":\" in the name, which not every computer can have."])
	eq("Z3", "... or in that of a folder, a map, a word from the maker; several", [why.call(["assets/1:2/a.png", "rm_tile_data/WestA/WestA_1:2.json"])], [["Not in it: assets/1:2/a.png and 1 more, with a \":\" in the name, which not every computer can have."]])
	eq("Z3", "one that the game would not read under another name either", why.call(["notes 1:2.txt", "assets/a:b.xcf", "data/ene:mies.json", "data/ow:exit_table.json"]), ["Not in it: notes 1:2.txt and 3 more, which the game does not read."])
	eq("Z3", "too long, with a \":\" as well: without it, it would still be too long", why.call([long.replace("xxx.", "x:x.")]), ["Not in it: %s, with a name of more than 150 letters or in too many folders." % long.replace("xxx.", "x:x.")])
	eq("Z3", "each has its own word", why.call(["notes.txt", "assets/a:b.png", long]), ["Not in it: %s, with a name of more than 150 letters or in too many folders." % long,
		"Not in it: assets/a:b.png, with a \":\" in the name, which not every computer can have.", "Not in it: notes.txt, which the game does not read."])
	eq("Z3", "nothing stays here: no word", why.call([]), [])
	eq("Z3", "none of them is packed", ["assets/a:b.png", "assets/1:2/a.png", "notes 1:2.txt", long].any(Packer.belongs), false)


func the_older_one() -> void:
	var first := FileAccess.get_md5(zip)
	ed.p.put(ModProject.MOD, ["title"], "Another title")
	await choose("File", ENTRY)
	eq("PACK", "over an older zip only after a question", [ed._ask.visible, "testmod.zip" in ed._ask.dialog_text, FileAccess.get_md5(zip) == first], [true, true, true])
	ed._ask.canceled.emit()
	ed._ask.hide()
	eq("PACK", "... no: it stays", FileAccess.get_md5(zip), first)
	await choose("File", ENTRY)
	var h := FileAccess.open(zip, FileAccess.READ)                               # another program has it
	ed._ask.confirmed.emit()
	ed._ask.hide()
	eq("PACK", "... yes, but another program has it: said, and it stays", ["testmod.zip" in ed._status.text, "Packed" in ed._status.text, FileAccess.get_md5(zip) == first, left_over()], [true, false, true, []])
	h.close()
	await choose("File", ENTRY)
	ed._ask.confirmed.emit()
	ed._ask.hide()
	eq("PACK", "... yes: it is the new one", [FileAccess.get_md5(zip) == first, "Another title" in content(zip, "testmod/mod.json").get_string_from_utf8(), left_over()], [false, true, []])
	FileAccess.set_read_only_attribute(zip, true)
	eq("PACK", "... also over one that is read-only", [Packer.pack("testmod", mod_dir, zip), left_over()], ["", []])


## NAME.zip.old and NAME.zip.new can be files that the person has put there.
func names_that_are_taken() -> void:
	var mine := {".new": "new", ".new2": "new 2", ".old": "put aside", ".old2": "put aside too"}
	for f: String in mine:
		var h := FileAccess.open(zip + f, FileAccess.WRITE)
		h.store_string(mine[f])
		h.close()
	var there_now := func() -> Array: return [left_over()] + mine.keys().map(func(f: String) -> String: return ModFiles.read(zip + f))
	var want := [mine.keys().map(func(f: String) -> String: return "testmod.zip" + f)] + mine.values()
	ed.p.put(ModProject.MOD, ["title"], "A third title")
	ed.p.save()
	eq("PACK", "files of the person's own with the names that a half and an older zip get: packed all the same", Packer.pack("testmod", mod_dir, zip), "")
	eq("PACK", "... it is the new one, and they are all there as they were", ["A third title" in content(zip, "testmod/mod.json").get_string_from_utf8()] + there_now.call(), [true] + want)
	var h := FileAccess.open(zip, FileAccess.READ)
	eq("PACK", "... also when it does not work", [Packer.pack("testmod", mod_dir, zip) != ""] + there_now.call(), [true] + want)
	h.close()
	for f: String in mine:
		DirAccess.remove_absolute(zip + f)


## The same file is changed here and by another program: what became of the other one is told whatever happens to the zip.
func changed_outside() -> void:
	var both := func(n: int) -> void:
		ed.p.put(RoomBook.ROOMS, ["rooms", "_WestA_6", "dark"], n)
		junk("data/spawns.json", '{"rooms": {}, "by": %d}' % n)
		ed.say("")
	both.call(2)
	await choose("File", ENTRY)
	ed._ask.canceled.emit()
	ed._ask.hide()
	eq("PACK", "a file was changed outside too, and the answer is No: what became of it is said", ed._status.text, "What was changed outside is kept as spawns.json.outside.")
	both.call(3)
	await choose("File", ENTRY)
	var h := FileAccess.open(zip, FileAccess.READ)
	ed._ask.confirmed.emit()
	ed._ask.hide()
	h.close()
	eq("PACK", "... the zip cannot be replaced: both are said", ["cannot be replaced" in ed._status.text, ed._status.text.ends_with(" What was changed outside is kept as spawns.json.outside2.")], [true, true])
	both.call(4)
	await choose("File", ENTRY)
	ed._ask.confirmed.emit()
	ed._ask.hide()
	eq("PACK", "... packed: it stands first, as the end of the line can be cut off", ed._status.text.begins_with("What was changed outside is kept as spawns.json.outside3. Packed: %s." % zip), true)
	eq("PACK", "... and the editor's one is in the zip", '"dark": 4' in content(zip, "testmod/data/spawns.json").get_string_from_utf8(), true)


## What lies beside the zip and the folder of the adventure
func left_over() -> Array:
	return files(place + "/mods").filter(func(f: String) -> bool: return not "/" in f and f != "testmod.zip")


## Another program that has a file: nobody else may read it, or (`from` >= 0) write into a million bytes from this place on.
func held(file: String, from: int, then: Callable) -> void:
	var how := "$f=[IO.File]::Open('%s','OpenOrCreate','ReadWrite','%s');" % [file, "None" if from < 0 else "ReadWrite, Delete"]
	if from >= 0:
		how += "$f.Lock(%d,1000000);" % from
	var pipe := OS.execute_with_pipe("powershell", ["-NoProfile", "-Command", how + "'held';[Console]::In.ReadLine()"])
	var io: FileAccess = pipe.stdio
	eq("PACK", "(the other program has the file)", io.get_line().strip_edges(), "held")
	then.call()
	io.store_line("")
	io.close()
	while OS.is_process_running(pipe.pid):
		OS.delay_msec(20)


func faults() -> void:
	var before := FileAccess.get_md5(zip)
	eq("PACK", "a place that cannot be written: said, not hidden", Packer.pack("testmod", mod_dir, place + "/no/such/folder/x.zip") != "", true)
	eq("PACK", "a folder without an adventure", [Packer.pack("testmod", place + "/nothing", place + "/y.zip") != "", FileAccess.file_exists(place + "/y.zip")], [true, false])
	DirAccess.make_dir_absolute(place + "/folder.zip")
	eq("PACK", "a folder with the name of the zip stays", [Packer.pack("testmod", mod_dir, place + "/folder.zip") != "", DirAccess.dir_exists_absolute(place + "/folder.zip"), FileAccess.file_exists(place + "/folder.zip.new")], [true, true, false])
	held(mod_dir + "/ow_tile_data/OverworldData01.txt", -1, func() -> void:
		var fault := Packer.pack("testmod", mod_dir, zip)
		eq("PACK", "a file that another program has: named, and the older zip stays", ["ow_tile_data/OverworldData01.txt" in fault, FileAccess.get_md5(zip) == before, left_over()], [true, true, []]))
	# As when the disk is full or a stick is pulled out. The engine does not say it, and with only one large file the list at
	# the end of the zip is whole.
	var small := there + "/small"
	DirAccess.make_dir_recursive_absolute(small + "/assets")
	DirAccess.copy_absolute(mod_dir + "/mod.json", small + "/mod.json")
	DirAccess.copy_absolute(mod_dir + "/assets/Noise.wav", small + "/assets/Noise.wav")
	eq("PACK", "a small adventure with a large file", Packer.pack("small", small, there + "/small.zip"), "")
	held(there + "/half.zip", 1000000, func() -> void:             # pack() itself takes no name that another program has
		Engine.print_error_messages = false
		var fault := Packer._write("small", small, Packer.files(small), there + "/small.zip", there + "/half.zip")
		Engine.print_error_messages = true
		eq("PACK", "a zip that got only half on the disk: noticed", fault, "%s could not be written. Is the disk full?" % (there + "/small.zip")))
	ed.p.put(RoomBook.ROOMS, ["rooms", "_WestA_6", "dark"], 0)
	var h := FileAccess.open(mod_dir + "/data/spawns.json", FileAccess.READ)
	await choose("File", ENTRY)
	eq("PACK", "what cannot be saved is not packed", [ed.p.unsaved(), "spawns.json" in ed._status.text, ed._ask.visible, FileAccess.get_md5(zip) == before], [true, true, false, true])
	h.close()
	ed.p.put(RoomBook.ROOMS, ["rooms", "_WestA_6", "exits", 0, "goto"], "_Nowhere_00")
	ed.p.damaged["res://data/music.json"] = "line 1"
	await choose("File", "Look for problems")
	var n: int = ed._panels[4]._list.item_count + OWBook.problems(ed.p).size()
	DirAccess.remove_absolute(zip)
	await choose("File", ENTRY)
	eq("PACK", "what does not work yet is counted, as the tab Adventure lists it", [n > 1, "File, Look for problems still lists at least %d." % n in ed._status.text], [true, true])
	ed.p.damaged.clear()
	OWBook.put_encounter(ed.p, "EastA_02", "_FIELD", "_WestA_FE1")
	DirAccess.remove_absolute(zip)
	await choose("File", ENTRY)
	eq("PACK", "so is what is wrong with the overworld", "File, Look for problems still lists at least %d." % n in ed._status.text, true)
	ed.p.undo()


func too_large() -> void:
	var h := FileAccess.open(mod_dir + "/assets/long.wav", FileAccess.WRITE)
	h.resize(Packer.MOST_BYTES)
	h.close()
	var before := FileAccess.get_md5(zip)
	var fault := Packer.pack("testmod", mod_dir, zip)
	h = FileAccess.open(mod_dir + "/assets/long.wav", FileAccess.READ_WRITE)
	h.resize(Packer.MOST_FILE + 1)
	h.close()
	var one := Packer.pack("testmod", mod_dir, zip)
	eq("PACK", "one file that is too large for the memory of a phone: said, with its name and the limit", ["assets/long.wav" in one, "101 MB" in one, "100 MB" in one, FileAccess.get_md5(zip) == before, left_over()], [true, true, true, true, []])
	eq("PACK", "too large: said, with the limit", ["500 MB" in fault, FileAccess.get_md5(zip) == before, left_over()], [true, true, []])
	DirAccess.remove_absolute(mod_dir + "/assets/long.wav")
	DirAccess.make_dir_recursive_absolute(mod_dir + "/assets/many")
	for i in Packer.MOST_FILES:
		FileAccess.open(mod_dir + "/assets/many/%d.png" % i, FileAccess.WRITE).close()
	fault = Packer.pack("testmod", mod_dir, zip)
	eq("PACK", "too many files: said, with the limit", ["%d files" % Packer.MOST_FILES in fault, FileAccess.get_md5(zip) == before], [true, true])
