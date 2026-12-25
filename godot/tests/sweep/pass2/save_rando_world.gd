extends "base.gd"
## OWN_ERRORS (the game may report the missing world)
## Q05. A randomizer game whose world file is missing or damaged: it must not be played on as the normal world. The seed and
## the settings stand in the slot file and one seed always builds one world, so the same world has to be there again.
const SETTS := {"_Randomize_Item_Locations": 1, "_Randomize_Spell_Locations": 1, "_Randomize_Enemy_Method": 1,
	"_Randomize_Dungeon_Tileset_": 1, "_Item_Location_Hint": 1}


func run() -> void:
	played_file(1, 100, SETTS, 1234)
	SaveGame.load_save()
	var world := RandoData.overlay.duplicate(true)
	var tiles := RandoData.tileset.duplicate(true)
	eq("Q05", "setup: the world is shuffled", world.size() > 1000 and RandoData.spawn_item_override.size() > 20, true)
	var p := RandoData.sidecar_path(1)
	var text := read_text(p)
	for t in [["missing", null], ["empty", ""], ["cut in half", text.left(text.length() / 2)], ["an array", "[1]"],
			["damaged inside", JSON.stringify({"_Quest01_Rando_Data": "{\"a\":"})], ["a number inside", "{\"_Quest01_Rando_Data\":5}"]]:
		for f in DirAccess.get_files_at(SaveGame.dir):          # no spare copy left either
			if f.begins_with(p.get_file()):
				DirAccess.remove_absolute(SaveGame.dir + f)
		if t[1] != null:
			write_text(p, t[1])
		errs.take()
		SaveGame.load_save()
		eq("Q05", "world file %s: the same world again" % t[0], RandoData.overlay.size() == world.size() and RandoData.overlay == world, true)
		eq("Q05", "world file %s: script errors" % t[0], errs.take(), [])
		write_text(p, text)
	if not tiles.is_empty():
		for f in DirAccess.get_files_at(SaveGame.dir):
			if f.begins_with(p.get_file()):
				DirAccess.remove_absolute(SaveGame.dir + f)
		DirAccess.remove_absolute(RandoData.tileset_path(1))
		SaveGame.load_save()
		eq("Q05", "world and tile file missing: the same tiles again", RandoData.tileset == tiles, true)
	# a plain game needs no world file and must not get shuffled
	played_file(2, 100)
	DirAccess.remove_absolute(RandoData.sidecar_path(2))
	SaveGame.load_save()
	eq("Q05", "a plain game stays plain", RandoData.spawn_item_override.size(), 0)
	# a new randomizer game: when its slot counts as made, its world is there
	empty_folder()
	var fs := FileSelect.new()
	var src := (load("res://ui/file_select.gd") as Script).source_code
	var at := src.find("\nfunc _register_file(")
	var body := src.substr(at, src.find("\nfunc ", at + 10) - at)
	var order := body.find("generate_for_slot") < body.find("register_slot") and body.find("generate_for_slot") > 0
	note("the world is written before the slot: %s" % order)
	fs.free()
