extends SceneTree
## Makes mods/example, the small adventure that comes with the game (scripts/make_release.py), with the same
## functions that the editor uses:
##   godot --headless --path godot -s tools/make_example_mod.gd
## Two new rooms; the second one leads into the world of the original.

const GRASS := "_TownA_2"                      # whose tiles the first room has
const CAVE := "_DthMt_2"                       # what the second one is a copy of


func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	var p := ModProject.new()
	EntityBook.load_all()
	if "example" in ModInfo.all():
		print("EXAMPLE is there already. Delete ", ModInfo.home(), "/example first.")
		quit(1)
		return
	var fault := p.open("example", "Example")
	p.put(ModProject.MOD, ["title"], "Example")
	p.put(ModProject.MOD, ["author"], "ZALiA")
	var a := RoomBook.new_room(p, "WestA", GRASS, false, Vector2i(64, 32))
	var b := RoomBook.new_room(p, "WestA", CAVE, true)
	p.put(ModProject.MOD, ["start"], a + "20")
	RoomBook.connect_exits(p, a + "10", b + "20")
	RoomBook.set_exit(p, b, b + "10", {"goto": "_WestA_0020"})      # into the North Castle, and out into the world from there
	RoomBook.put_exits(p, a, RoomBook.exits(p, a).map(func(e: Dictionary) -> Dictionary:
		return e.merged({"goto": a + "20"}, true) if e.num == 32 else e))
	var ground := RoomBook.floor_at(RoomBook.map(p, a), 20) * 8
	p.put("res://data/dialogue.json", ["01_F0_"], {"A": "THIS IS A<NEW LAND.<GO EAST."})
	var person := EntityBook.new_row("NPC_1", Vector2(200, ground))
	person = EntityBook.with(EntityBook.with(person, "dialogue", "01_F0_"), "sprite", "Bill")
	RoomBook.put_rows(p, a, [person, EntityBook.new_row("ItmA0", Vector2(360, ground))])
	p.put(RoomBook.MUSIC, ["rooms", a], "_Rauru")
	p.put(RoomBook.NAMES, [RoomBook.name_key(a)], "NEW LAND")
	p.put(RoomBook.NAMES, [RoomBook.name_key(b)], "NEW CAVE")
	if fault == "":
		fault = p.save()
	for path: String in p._touched:
		DirAccess.remove_absolute(p.file_of(path) + ".bak")
	print("EXAMPLE %s %s: %s" % [a, b, fault if fault != "" else "done"])
	for w in RoomBook.problems(p):
		print("  ", w)
	quit()
