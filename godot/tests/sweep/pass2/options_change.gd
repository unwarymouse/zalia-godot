extends "base.gd"
## Q12, Q13. g_Step.gml:56-94: `if (!update_QuitAppMenu() && !update_OptionsMenu()) { if (!update_change_room()) ...`.
## Q12: while the options are open the entry spawns' timer (:82-89) stands. The frame they open on still counts, because
## update_OptionsMenu.gml:54 returns 0 there. Q13: they open in a room change, too, and the change waits.
## S1, H-04, H-05: the row PLAYER SKIN in an adventure.
func due_rooms() -> void:
	enter(m, "_TownA_2")
	eq("Q12", "setup: the entry spawns are due", [m._room_spawn_due, m._room_spawn_wait], [true, 2])
	while m._change_timer > 0:                       # the spawn timer starts when the change is over
		step(m)
	eq("Q12", "setup: two frames to go", [m._room_spawn_due, m._room_spawn_wait], [true, 2])
	key(KEY_O, true)
	step(m)                                          # opens; this frame counts
	key(KEY_O, false)
	eq("Q12", "the options are open", menu(), MenuDirector.GuiState.OPTIONS)
	eq("Q12", "one frame to go", [m._room_spawn_due, m._room_spawn_wait], [true, 1])
	step(m, 40)
	eq("Q12", "still one frame to go under the menu", [m._room_spawn_due, m._room_spawn_wait], [true, 1])
	key(KEY_O, true)
	step(m)
	key(KEY_O, false)
	var n := 0
	while menu() == MenuDirector.GuiState.OPTIONS and n < 100:
		step(m)
		n += 1
	step(m, 2)
	eq("Q12", "after it they come", m._room_spawn_due, false)
	settle(m)


func in_change(room: String, ex: String, at: int, what: String) -> void:
	enter(m, room)
	settle(m)
	step(m, 5)
	m._travel(m._find_exit(room, ex))
	step(m, at)
	var where: String = m.current_room
	key(KEY_O, true)
	step(m)
	key(KEY_O, false)
	eq("Q13", "%s: O opens the options" % what, menu(), MenuDirector.GuiState.OPTIONS)
	var t: int = m._change_timer
	step(m, 40)
	if menu() == MenuDirector.GuiState.OPTIONS:
		eq("Q13", "%s: the change waits under the menu" % what, [m._change_timer, m.current_room], [t, where])
	key(KEY_O, true)
	step(m)
	key(KEY_O, false)
	step(m, 40)
	settle(m)
	eq("Q13", "%s: the change goes on after it" % what, [menu(), m._change_timer, m._leaving.is_valid()], [0, 0, false])


## The program starts: with an adventure of the folder mods, with two ("Quest+Other"), or "" = the original
func start(adventure: String) -> void:
	SaveGame.dir = _saves
	PCSkins._reg = []
	PCSkins._custom_scanned = false
	PCSkins._tex = {}
	PCSkins._pals = {}
	PCSkins.current = 0
	var args := PackedStringArray([] if adventure != "" else ["-s", "a test"])
	for a in adventure.split("+", false):
		args.append_array(["--mod", a])
	ModFiles.boot(args)
	OptionsMenu.load_prefs()


## The row PLAYER SKIN, until it shows `skin`
func choose(skin: String) -> void:
	var om := OptionsMenu.new()
	for i in PCSkins.count():
		if worn() != skin:
			om._adjust({"id": "skin"}, 1)
	om.free()


func worn() -> String:
	return PCSkins.skin_name(PCSkins.current)


## H-04: two adventures at once, each with a picture Zoe_Me.png of its own. H-05: one that has no skins at all.
func skins_of_two_and_of_none() -> void:
	var zoe := ["Quest", "Other"].map(func(n: String) -> String: return "%s/%s/%s/Zoe_Me.png" % [ModInfo.home(), n, PCSkins.CUSTOM_DIR_NAME])
	DirAccess.make_dir_recursive_absolute(zoe[1].get_base_dir())
	DirAccess.copy_absolute(zoe[0], zoe[1])
	var om := OptionsMenu.new()
	for want: String in [zoe[1], zoe[0]]:
		start("Quest+Other")
		for i in PCSkins.count():
			if PCSkins._registry()[PCSkins.current].get("path") != want:
				om._adjust({"id": "skin"}, 1)
		start("Quest+Other")
		eq("H-04", "two adventures with a picture of the same name, that of %s was chosen: it is worn after a new start" % want.get_slice("/mods/", 1).get_slice("/", 0),
			PCSkins._registry()[PCSkins.current].get("path"), want)
	write_text("user://mods/Quest+Other/skin.json", '{"skin":"Zoe_Me.png"}')
	start("Quest+Other")
	eq("H-04", "a file of before, which does not say whose picture it is: the first one of that name", PCSkins._registry()[PCSkins.current].get("path"), zoe[0])
	DirAccess.remove_absolute(zoe[1])
	var none := ModInfo.home() + "/Other/data/pc_skins.json"
	write_text(none, '{"skins": []}')
	start("Other")
	errs.take()
	om._adjust({"id": "skin"}, 1)
	eq("H-05", "an adventure without any skins: the row does nothing, and there is no script error", [PCSkins.count(), PCSkins.current, errs.take(), FileAccess.file_exists("user://mods/Other/skin.json")], [0, 0, [], false])
	DirAccess.remove_absolute(none)
	om.free()


var _saves := ""


## load_game_pref.gml:133-156, PC_init.gml:156: the preferences keep a skin by its number, and all adventures share them. Each adventure
## remembers its own beside its saves, by the name of the picture; the original keeps the one that was chosen in it.
func skins_of_an_adventure() -> void:
	_saves = SaveGame.dir
	ModInfo.place = ProjectSettings.globalize_path(_saves) + "place"
	var pictures := ModInfo.home() + "/Quest/" + PCSkins.CUSTOM_DIR_NAME
	DirAccess.make_dir_recursive_absolute(pictures)
	DirAccess.make_dir_recursive_absolute(ModInfo.home() + "/Other/data")
	for f in DirAccess.get_files_at(pictures):
		DirAccess.remove_absolute(pictures + "/" + f)
	for f in ["/Other/data/pc_skins.json", "/Other/%s/Zoe_Me.png" % PCSkins.CUSTOM_DIR_NAME]:      # of a run that was ended
		DirAccess.remove_absolute(ModInfo.home() + f)
	for n in ["Quest", "Other", "Quest+Other"]:
		for f in DirAccess.get_files_at("user://mods/%s/" % n) if DirAccess.dir_exists_absolute("user://mods/" + n) else PackedStringArray():
			DirAccess.remove_absolute("user://mods/%s/%s" % [n, f])
	var zoe := Image.create(1024, 1024, false, Image.FORMAT_RGBA8).save_png_to_buffer()
	var put := func(n: String) -> void:
		var f := FileAccess.open(pictures + "/" + n, FileAccess.WRITE)
		f.store_buffer(zoe)
		f.close()
	put.call("Zoe_Me.png")
	var names: Array = SceneLoader.load_json(PCSkins.REGISTRY_PATH).skins.map(func(r: Dictionary) -> String: return r.name)
	start("")
	choose(names[7])
	start("")                                        # reading them for the first time fills the list of the random music
	OptionsMenu.save_prefs()
	var before := read_text(OptionsMenu.prefs_path)
	eq("S1", "the original: the number of the skin is in the preferences, and there is no other file for it", [int(JSON.parse_string(before)._PC_Sprite_Set), DirAccess.get_files_at(_saves).has("skin.json")], [7, false])
	start("Quest")
	eq("S1", "an adventure in which none was chosen: the skin of the original", worn(), names[7])
	OptionsMenu.save_prefs()
	choose("ZOE")
	eq("S1", "its own skin is chosen: the preferences are as they were, byte for byte", [worn(), read_text(OptionsMenu.prefs_path) == before], ["ZOE", true])
	start("")
	eq("S1", "the original after that: the skin that was chosen in it", worn(), names[7])
	OptionsMenu.save_prefs()
	eq("S1", "... and its preferences are as they were", read_text(OptionsMenu.prefs_path) == before, true)
	choose(names[3])
	start("Other")
	eq("S1", "another adventure: that of the original too", worn(), names[3])
	start("Quest")
	eq("S1", "the first adventure again: its own", worn(), "ZOE")
	put.call("Abe_Me.png")
	start("Quest")
	eq("S1", "another picture comes in front of it in the folder: still its own", [worn(), PCSkins.current, PCSkins.count()], ["ZOE", names.size() + 1, names.size() + 2])
	DirAccess.remove_absolute(pictures + "/Zoe_Me.png")
	start("Quest")
	eq("S1", "its picture is gone: the skin of the original", worn(), names[3])
	OptionsMenu.save_prefs()
	put.call("Zoe_Me.png")
	start("Quest")
	eq("S1", "... and there again", worn(), "ZOE")
	DirAccess.remove_absolute(OptionsMenu.prefs_path)
	DirAccess.remove_absolute(OptionsMenu.prefs_path + ".bak")
	start("Quest")
	eq("S1", "no preferences: still its own", worn(), "ZOE")
	write_text(OptionsMenu.prefs_path, before)
	start("Quest")
	choose(names[5])
	start("Quest")
	eq("S1", "a skin that comes with the game, chosen in the adventure", worn(), names[5])
	start("")
	eq("S1", "... and the original keeps its own", worn(), names[7])
	write_text(OptionsMenu.prefs_path, '{"_PC_Sprite_Set": 44}')
	start("")
	eq("S1", "old preferences with the number of an adventure's skin: the last one, as in the original", worn(), names[-1])
	skins_of_two_and_of_none()
	SaveGame.dir = _saves
	ModFiles.boot(PackedStringArray(["-s", "a test"]))
	ModInfo.place = ""
	PCSkins._reg = []
	PCSkins._custom_scanned = false
	PCSkins._tex = {}
	PCSkins._pals = {}
	PCSkins.current = 0


func run() -> void:
	skins_of_an_adventure()
	m = boot_main()
	Player.debug_invincible = true
	due_rooms()
	in_change("_WestA_00", "_WestA_0010", 3, "the empty frames before")
	in_change("_WestA_00", "_WestA_0010", 20, "the empty frames after")
	in_change("_PalcF_9", "_PalcF_940", 40, "the fall scene")
	m.free()
