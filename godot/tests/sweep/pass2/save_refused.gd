extends "base.gd"
## OWN_ERRORS (the game may report the refused write)
## Q03, Q04. A file that cannot be written: marked read-only, its folder missing, a folder of the same name in its place.
## No call on a null file (the release program closes there), the old file stays whole, save() says whether it worked
## and the save house plays no jingle for a save that was not made.
var played: Array = []


class Spy extends AudioService:
	var log: Array = []
	func _init() -> void:
		pass
	func play(theme: String) -> void:
		log.append(theme)


## Through the door of the save house of _TownA_2 and to the end of what he says, where npc.gd _service_if_entered lets
## the jingle come (like_the_original.gd). [the text was read to its end, what was played as jingles]
func save_house(m2: Node) -> Array:
	enter(m2, "_TownA_2")
	settle(m2)
	var npc: NPC = null
	for c in m2.find_children("*", "Node2D", true, false):
		if c is NPC and c.is_service and c.house_effect == "save":
			npc = c
	if npc == null:
		return [false, []]
	var box: DialogueBox = get_first_node_in_group("dialogue_ui")
	var spy := Spy.new()
	var real := Svc.audio
	Svc.audio = spy
	m2.player.xl = npc.door_xc - 7
	m2.player.ogr = 0
	npc.entry_open = true
	GameInput.held = GameInput.U
	npc._service_if_entered(m2.player)
	GameInput.held = 0
	var read := false
	for i in 900:
		step(m2)
		await process_frame
		if box._state == DialogueBox.St.ACTN2 or not DialogueBox.is_open:
			read = box.is_fully_shown()
			break
	Svc.audio = real
	box.close()
	step(m2, 60)
	var log := spy.log.filter(func(t: String) -> bool: return t == "_SaveGame")
	spy.free()
	return [read, log]


func save_result() -> Variant:
	return (load("res://scripts/save_game.gd") as Script).call("save", "WestA_000")


func all_writers(what: String) -> void:
	for w in [["save()", func(): SaveGame.save("WestA_000")],
			["an option of the file", func(): SaveGame.set_file_setting("_Crystal_Required_Count", 3)],
			["a new file", func(): SaveGame.register_slot(1, "NEW     ", 1, {}, {1: 5, 2: 7})],
			["the start items", func(): SaveGame.apply_start_handicaps(1, {"_File_Start_Items": 1})],
			["the start of quest 2", func(): SaveGame.apply_quest2_start(1, {"_File_Start_Items": 1})],
			["the randomizer's files", func(): RandoGen.generate_for_slot(1, 5, [1], {}, false)],
			["the preferences", func(): OptionsMenu.save_prefs()],
			["erasing", func(): SaveGame.eliminate_slot(1)]]:
		errs.take()
		w[1].call()
		eq("Q03", "%s: %s: script errors" % [what, w[0]], errs.take(), [])


func run() -> void:
	# a game with everything, so that every writer has a file to write
	var good := played_file(1, 100, {"_Randomize_Item_Locations": 1})
	eq("Q04", "save() says that it worked", save_result(), true)
	good = read_text(SaveGame.slot_path(1))
	var m2 := boot_main()
	enter(m2, "_WestA_00")
	settle(m2)

	# read-only
	for f in DirAccess.get_files_at(SaveGame.dir):
		FileAccess.set_read_only_attribute(SaveGame.dir + f, true)
	Player.xp = 200
	eq("Q04", "read-only: save() says that it did not work", save_result(), false)
	eq("Q04", "read-only: the save house knows", m2.house_service("save"), false)
	eq("V41", "read-only: he says his text to the end, without the jingle", await save_house(m2), [true, []])
	eq("Q01", "read-only: the old file is whole", read_text(SaveGame.slot_path(1)) == good, true)
	all_writers("read-only")
	empty_folder()

	# written again, the jingle comes
	played_file(1, 100)
	eq("Q04", "a good save: the save house knows", m2.house_service("save"), true)
	eq("V41", "a good save: the jingle comes, once", await save_house(m2), [true, ["_SaveGame"]])

	# the folder is gone
	var home := SaveGame.dir
	var pp := OptionsMenu.prefs_path
	SaveGame.dir = "user://not_there/"
	OptionsMenu.prefs_path = "user://not_there/prefs.json"
	eq("Q04", "no folder: save() says that it did not work", save_result(), false)
	all_writers("no folder")
	SaveGame.dir = home
	OptionsMenu.prefs_path = pp

	# a folder stands where the files belong
	empty_folder()
	for n in ["save_1.json", "save_1_Rando_Data.txt", "save_1_Rando_Tileset.txt", "save_1_Rando_Spoiler.txt", "prefs.json",
			RandoData.tileset_path(1).get_file(), RandoData.sidecar_path(1).get_file()]:
		DirAccess.make_dir_absolute(SaveGame.dir + n)
	eq("Q04", "a folder in its place: save() says that it did not work", save_result(), false)
	all_writers("a folder in its place")
	for d in DirAccess.get_directories_at(SaveGame.dir):
		DirAccess.remove_absolute(SaveGame.dir + d)
	m2.free()
