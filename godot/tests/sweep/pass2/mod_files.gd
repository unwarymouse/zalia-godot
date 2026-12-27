extends "res://tests/sweep/pass1/base.gd"
## OWN_ERRORS: damaged pictures and tables make the engine complain, which is what is tested here.
## Files next to the program (core/mod_files.gd, docs/MODDING.txt): each takes the place of its built-in one, and
## what is missing or damaged comes from the program itself.

const ROOM := "res://data/rm_tile_data/TownA/TownA_000.json"
const SPAWNS := "res://data/spawns.json"
const BASE := preload("res://tests/sweep/pass2/base.gd")
var folder: String                             # the mod folder of this test
var errs := BASE.Errs.new()


func run() -> void:
	folder = ProjectSettings.globalize_path(SaveGame.dir) + "mod"
	OS.add_logger(errs)
	nothing_changed()
	sources()
	tables()
	other_kinds()
	rooms()
	the_log()
	maps()
	maps_by_hand()
	things_by_hand()
	terrain()
	assets()
	new_things()
	dungeons()
	skins()
	in_the_game()
	eq("G7-04", "script errors so far", errs.take(), [])
	wrong_in_the_game()
	says_in_the_game()
	eq("G7-04", "script errors after that", errs.take(), [])
	wipe()


## An empty mod folder, then `files`: path in it -> text, a table or bytes
func mod(files: Dictionary) -> void:
	wipe()
	for f: String in files:
		var p := folder.path_join(f)
		DirAccess.make_dir_recursive_absolute(p.get_base_dir())
		var v = files[f]
		var o := FileAccess.open(p, FileAccess.WRITE)
		if v is PackedByteArray:
			o.store_buffer(v)
		else:
			o.store_string(v if v is String else JSON.stringify(v, "", false, true))
		o.close()
	ModFiles.set_roots([folder])


func wipe(dir := folder) -> void:
	for f in DirAccess.get_files_at(dir) if DirAccess.dir_exists_absolute(dir) else PackedStringArray():
		DirAccess.remove_absolute(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir) if DirAccess.dir_exists_absolute(dir) else PackedStringArray():
		wipe(dir.path_join(d))
	DirAccess.remove_absolute(dir)


func log_text() -> String:
	return ModFiles.read(folder.path_join(ModFiles.LOG_NAME))


func json(path: String) -> Variant:
	return JSON.parse_string(ModFiles.text(path))


func all_files(dir: String, type: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(type):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(all_files(dir.path_join(d), type))
	return out


func nothing_changed() -> void:
	var files := all_files("res://data", ".json")
	var same := func() -> int:
		return Array(files).filter(func(p: String) -> bool: return ModFiles.text(p) == ModFiles.read(p)).size()
	eq("MOD", "no mod folder: every one of the %d tables and maps is the built-in one" % files.size(),
		[same.call(), files.size() > 700, ModFiles._loader], [files.size(), true, null])
	# the zip has the tables and maps next to the program, the tables written out line by line
	var copies := {}
	for p in files:
		var rel: String = ModFiles.DIRS.filter(func(d: Array) -> bool: return p.begins_with(d[0]))[0][1]
		var t := ModFiles.read(p)
		copies[rel + p.trim_prefix("res://data/").trim_prefix(rel)] = \
			t if ModFiles.is_map(p) else JSON.stringify(JSON.parse_string(t), "  ", false, true)
	var moved: Dictionary = JSON.parse_string(ModFiles.read(ROOM))
	for s in moved.tilesets:
		s.source = "../../tiled/" + str(s.source).get_file()
	copies["rm_tile_data/TownA/TownA_000.json"] = moved
	mod(copies)
	eq("MOD", "the same files next to the program, written in another way: still the built-in ones, and no log",
		[same.call(), ModFiles.outside(ROOM) != "", log_text()], [files.size(), true, ""])


func tables() -> void:
	var own: Dictionary = JSON.parse_string(ModFiles.read("res://data/enemies.json"))
	var name: String = own.keys()[3]
	mod({"data/enemies.json": {name: {"hp": 99}, "Mine": {"hp": 1}}})
	var d: Dictionary = json("res://data/enemies.json")
	var want: Dictionary = own.duplicate(true)
	want[name].hp = 99.0
	want["Mine"] = {"hp": 1.0}
	eq("MOD", "a table with one enemy's hp: only that changes, a new entry is added", d == want, true)
	eq("MOD", "... in the order of the built-in table", d.keys().slice(0, own.size()), own.keys())
	eq("MOD", "... the log names it", "enemies.json is used" in log_text(), true)
	eq("MOD", "... other tables are the built-in ones", ModFiles.text("res://data/items.json"), ModFiles.read("res://data/items.json"))
	eq("MOD", "null takes an entry away, a list counts as a whole",
		ModFiles.with_missing({"a": null, "l": [1], "t": {"x": null}, "n": null}, {"a": 1, "l": [1, 2], "t": {"x": 1, "y": 2}, "n": null, "b": 3}),
		{"l": [1], "t": {"y": 2}, "n": null, "b": 3})
	for bad in ["{ \"x\": ", "[1, 2]", "not a table"]:
		mod({"data/enemies.json": bad})
		eq("MOD", "damaged table %s: the built-in one, and the log says so" % bad.left(8),
			[ModFiles.text("res://data/enemies.json") == ModFiles.read("res://data/enemies.json"), "damaged" in log_text()], [true, true])
	mod({"data/enemies.json": "\uFEFF" + JSON.stringify({name: {"hp": 98}})})
	eq("MOD", "a table saved by Notepad with its mark at the start", json("res://data/enemies.json")[name].hp, 98)


	var two := folder + "/two"
	mod({"data/enemies.json": {name: {"hp": 5, "xp": 6}}, "two/data/enemies.json": {name: {"hp": 7}}})
	ModFiles.set_roots([folder, two])
	eq("MOD", "two mod folders: the second goes over the first", [json("res://data/enemies.json")[name].hp, json("res://data/enemies.json")[name].xp], [7.0, 6.0])


## `path` with `changes` over it has to be the built-in table after `right`, and the log names `places`
func part(what: String, path: String, changes: Dictionary, right: Callable, places: Array) -> void:
	var want: Dictionary = JSON.parse_string(ModFiles.read(path))
	right.call(want)
	mod({path.trim_prefix("res://"): changes})
	var got = json(path)
	var said := log_text()
	var file := folder.path_join(path.trim_prefix("res://"))
	eq("V11", what, [got == want, places.filter(func(p: String) -> bool: return not p in said),
		places.filter(func(p: String) -> bool: return not p in ModFiles.refused.get(file, "")), ModFiles.refused.has(file)],
		[true, [], [], not places.is_empty()])


## What is of another kind than the built-in entry is left out, everything else in the file counts
func other_kinds() -> void:
	part("a number, a word and a list where the game has a table, a number where it has a word", "res://data/enemies.json",
		{"MegmA": 5, "Ache01": {"hp": "x", "xp": 7}, "GeldA": "x", "Bagin01": []},
		func(t: Dictionary) -> void: t["Ache01"].xp = 7.0,
		["MegmA has to be a table { }", "Ache01 > hp has to be a number", "GeldA has to be a table { }", "Bagin01 has to be a table { }"])
	part("G5-08: places of doors with too few numbers, or none", "res://data/ow_exit_table.json",
		{"north_palace": [1], "rooms": {"_WestA_3": [5], "_WestA_1": [7, 8], "_WestA_ZZ": "x"}, "exits": {"_WestA_120": [5], "_WestA_110": [1, 2, 3], "_WestA_ZZ00": [1, 2], "_WestA_220": null}},
		func(t: Dictionary) -> void:
			t.rooms["_WestA_1"] = [7.0, 8.0]
			t.exits["_WestA_110"] = [1.0, 2.0, 3.0]
			t.exits.erase("_WestA_220"),
		["north_palace has to have 2 numbers", "rooms > _WestA_3 has to have 2 numbers", "rooms > _WestA_ZZ has to have 2 numbers", "exits > _WestA_120 has to have 3 numbers", "exits > _WestA_ZZ00 has to have 3 numbers"])
	part("a new entry among tables has to be a table", "res://data/items.json", {"Mine": 5, "Other": {"bit": 1}},
		func(t: Dictionary) -> void: t["Other"] = {"bit": 1.0}, ["Mine has to be a table { }"])
	part("lists: of numbers, of lists", "res://data/combat.json",
		{"attack_damage": [1, null, 3], "enemy_damage": [[1], 2], "consts": {"Mine": 1}, "cs_off": {"0": "x"}},
		func(t: Dictionary) -> void: t.consts["Mine"] = 1.0,
		["attack_damage may only have numbers in it", "enemy_damage may only have lists [ ] in it", "cs_off > 0 has to be a list [ ]"])
	part("... a word and a table for them", "res://data/combat.json", {"attack_damage": "x", "enemy_damage": {}, "objects": []},
		func(_t: Dictionary) -> void: pass,
		["attack_damage has to be a list [ ]", "enemy_damage has to be a list [ ]", "objects has to be a table { }"])
	part("a right list counts as a whole", "res://data/combat.json", {"attack_damage": [9, 8], "enemy_damage": [[1]]},
		func(t: Dictionary) -> void:
			t.attack_damage = [9.0, 8.0]
			t.enemy_damage = [[1.0]], [])
	part("music without its rooms and themes", "res://data/music.json", {"rooms": 5, "themes": [], "town_kinds": 1},
		func(_t: Dictionary) -> void: pass, ["rooms has to be a table { }", "themes has to be a table { }", "town_kinds has to be a "])
	part("null takes away, and what is null in the built-in table can be anything", "res://data/music.json",
		{"themes": {"_Battle1": {"intro": "x.ogg"}, "_Boss01": null}, "rooms": {"_WestA_3": "_Boss01", "_WestA_4": null}},
		func(t: Dictionary) -> void:
			t.themes["_Battle1"].intro = "x.ogg"
			t.themes.erase("_Boss01")
			t.rooms["_WestA_3"] = "_Boss01"
			t.rooms.erase("_WestA_4"), [])
	# combat.json has a word as the colour of most kinds and a number, for none, at thirteen places
	part("a kind that the original has at the same place for another enemy fits", "res://data/combat.json",
		{"objects": {"SpGrA": {"01": {"pal": "RED"}}, "MegmA": {"01": {"pal": 0}}}},
		func(t: Dictionary) -> void:
			t.objects["SpGrA"]["01"].pal = "RED"
			t.objects["MegmA"]["01"].pal = 0.0, [])
	part("... but nothing else", "res://data/combat.json", {"objects": {"MegmA": {"01": {"pal": ["RED"], "atk_lvl": true}}}},
		func(_t: Dictionary) -> void: pass, ["objects > MegmA > 01 > pal has to be a word", "objects > MegmA > 01 > atk_lvl has to be a number"])
	part("the numbers of the values page", "res://data/balance.json", {"spells": 5, "start": 3, "bags": {}, "levels": {"attack": [null, {}, "x"], "magic": [1]}, "enemies": {"MegmA": {"1": {"hp": 9}}}},
		func(t: Dictionary) -> void:
			t.levels.magic = [1.0]
			t.enemies["MegmA"] = {"1": {"hp": 9.0}},
		["spells has to be a table { }", "start has to be a table { }", "bags has to be a list [ ]", "levels > attack may only have numbers in it"])
	var many := {}
	for k: String in JSON.parse_string(ModFiles.read("res://data/items.json")):
		many[k] = 5
	mod({"data/items.json": many})
	eq("V11", "a file with 35 mistakes: one line in the log, with the first ones and how many more there are",
		[ModFiles.text("res://data/items.json") == ModFiles.read("res://data/items.json"), log_text().count("\n"), "ItmA0 has to be" in log_text(), "and 30 more" in log_text()], [true, 1, true, true])
	# the file is put right while the program runs
	mod({"data/enemies.json": {"MegmA": 5}})
	ModFiles.text("res://data/enemies.json")
	var file := folder + "/data/enemies.json"
	var was: bool = ModFiles.refused.has(file)
	OS.delay_msec(1100)                        # times of files are in whole seconds
	var o := FileAccess.open(file, FileAccess.WRITE)
	o.store_string(JSON.stringify({"MegmA": {"hp": 5}}))
	o.close()
	eq("V11", "a file that was put right is not refused any more", [was, json("res://data/enemies.json")["MegmA"].hp, ModFiles.refused], [true, 5.0, {}])


## spawns.json: what the game goes through one by one
func rooms() -> void:
	var own: Dictionary = JSON.parse_string(ModFiles.read(SPAWNS))
	var door: Dictionary = own.rooms["_WestA_11"].exits[0]
	var row := {"obj": "MegmA", "ver": 1.0, "x": 200.0, "y": 100.0, "trigger": "PRIO"}
	part("rooms as a list: the built-in rooms, and the entities of the same file count", SPAWNS, {"rooms": [], "tiles": {"WestA_100": {"spawns": [row]}}},
		func(t: Dictionary) -> void: t.tiles["WestA_100"].spawns = [row], ["rooms has to be a table { }"])
	part("one room is a number", SPAWNS, {"rooms": {"_WestA_11": 5, "_WestA_4": {"dark": 1}}},
		func(t: Dictionary) -> void: t.rooms["_WestA_4"].dark = 1.0, ["rooms > _WestA_11 has to be a table { }"])
	part("an exit that is a number, one without a name: the others count", SPAWNS, {"rooms": {"_WestA_11": {"exits": [7, door, {"num": 16}, {"name": 5}]}}},
		func(t: Dictionary) -> void: t.rooms["_WestA_11"].exits = [door],
		["rooms > _WestA_11 > exits > 0 has to be a table { }", "exits > 2 > name has to be a word", "exits > 3 > name has to be a word"])
	part("the same among the entities", SPAWNS, {"tiles": {"WestA_100": {"spawns": [{"x": 5}, "MegmA", row]}}, "rooms": {"_WestA_11": {"spawns": [null, row]}}},
		func(t: Dictionary) -> void:
			t.tiles["WestA_100"].spawns = [row]
			t.rooms["_WestA_11"].spawns = [row],
		["tiles > WestA_100 > spawns > 0 > obj has to be a word", "tiles > WestA_100 > spawns > 1 has to be a table { }", "rooms > _WestA_11 > spawns > 0 has to be a table { }"])
	part("what the game needs of every entity, and what it can do without", SPAWNS, {"rooms": {"_WestA_11": {"spawns": [{"obj": "MegmA"},
			{"obj": "MegmA", "ver": 1, "x": 5}, {"obj": "MegmA", "ver": null, "x": 5, "y": 5}, {"obj": "MegmA", "ver": 1, "x": [5], "y": 5},
			{"obj": "MegmA", "ver": 1, "x": 5, "y": 5, "trigger": 7}, {"obj": "MegmA", "ver": "1", "x": 5, "y": 5, "trigger": null}],
			"exits": [{"name": "_WestA_1199"}, {"name": "_WestA_1198", "goto": null}]}}},
		func(t: Dictionary) -> void:
			t.rooms["_WestA_11"].spawns = [{"obj": "MegmA", "ver": "1", "x": 5.0, "y": 5.0, "trigger": null}]
			t.rooms["_WestA_11"].exits = [{"name": "_WestA_1199"}, {"name": "_WestA_1198", "goto": null}],
		["spawns > 0 > ver has to be a number", "spawns > 1 > y has to be a number", "spawns > 2 > ver has to be a number", "spawns > 3 > x has to be a number",
			"spawns > 4 > trigger has to be a word"])
	part("... and of every exit", SPAWNS, {"rooms": {"_WestA_11": {"exits": [{"name": "_WestA_1197", "x": null}, door, {"name": "_WestA_1196", "goto": 5}]}}},
		func(t: Dictionary) -> void: t.rooms["_WestA_11"].exits = [door], ["exits > 0 > x has to be a number", "exits > 2 > goto has to be a word"])
	part("words for the lists", SPAWNS, {"rooms": {"_WestA_11": {"exits": "x", "dark": 1}, "_WestA_F0": {"tile": "WestA_100", "exits": "x", "spawns": 5}}},
		func(t: Dictionary) -> void:
			t.rooms["_WestA_11"].dark = 1.0
			t.rooms["_WestA_F0"] = {"tile": "WestA_100"},
		["rooms > _WestA_11 > exits has to be a list [ ]", "rooms > _WestA_F0 > exits has to be a list [ ]", "rooms > _WestA_F0 > spawns has to be a list [ ]"])
	part("a new room without its tiles is none; an old one keeps its own", SPAWNS,
		{"rooms": {"_WestA_F0": {}, "_WestA_F1": {"tile": 5, "exits": []}, "_WestA_F2": {"tile": "WestA_100"}, "_WestA_11": {"tile": null, "dark": 1}, "_WestA_4": {"tile": 5}}},
		func(t: Dictionary) -> void:
			t.rooms["_WestA_F2"] = {"tile": "WestA_100"}
			t.rooms["_WestA_11"].dark = 1.0,
		["rooms > _WestA_F0 > tile has to be a word", "rooms > _WestA_F1 > tile has to be a word", "rooms > _WestA_11 > tile has to be a word", "rooms > _WestA_4 > tile has to be a word"])
	part("rooms taken away, given anew and empty lists are right", SPAWNS, {"rooms": {"_WestA_4": null, "_WestA_11": {"exits": [], "spawns": []}}, "tiles": {"WestA_300": {"room": "_WestA_F0", "spawns": []}}},
		func(t: Dictionary) -> void:
			t.rooms.erase("_WestA_4")
			t.rooms["_WestA_11"].exits = []
			t.rooms["_WestA_11"].spawns = []
			t.tiles["WestA_300"] = {"room": "_WestA_F0", "spawns": []}, [])
	var two := folder + "/two"
	mod({"data/spawns.json": {"rooms": {"_WestA_F0": {"tile": "WestA_100"}}}, "two/data/spawns.json": {"rooms": {"_WestA_F0": {"exits": [door]}}}})
	ModFiles.set_roots([folder, two])
	eq("V11", "a second mod changes the new room of the first, without saying its tiles again",
		[json(SPAWNS).rooms.get("_WestA_F0"), ModFiles.refused], [{"tile": "WestA_100", "exits": [door]}, {}])


## The log goes along when somebody passes his folder on: nothing of the disk above it stands in it
func the_log() -> void:
	var change := {"data/enemies.json": {"MegmA": {"hp": 5}}, "data/items.json": "{ x"}
	var lines := func(files: Dictionary, roots: Array, at := "") -> Array:
		mod(files)
		ModFiles.set_roots(roots)
		ModFiles.text("res://data/enemies.json")
		ModFiles.text("res://data/items.json")
		return Array(ModFiles.read(str(roots[0]).path_join(at + ModFiles.LOG_NAME)).strip_edges().split("\n")).map(
			func(l: String) -> String: return l.get_slice(".json", 0))
	var top := folder.get_base_dir()
	eq("V40", "a folder anywhere: its own name", lines.call(change, [folder]), ["mod/data/enemies", "mod/data/items"])
	ModInfo.place = top
	eq("V40", "a folder next to the program", lines.call(change, [folder]), ["mod/data/enemies", "mod/data/items"])
	ModInfo.place = folder
	eq("V40", "the folder of the program itself", lines.call(change, [folder]), ["data/enemies", "data/items"])
	var mine := {}
	for f: String in change:
		mine["mods/testmod/" + f] = change[f]
	eq("V40", "an adventure in the folder mods", lines.call(mine, [folder + "/mods/testmod"]), ["mods/testmod/data/enemies", "mods/testmod/data/items"])
	ModInfo.place = ""
	change["two/data/enemies.json"] = {"MegmA": {"hp": 6}}
	eq("V40", "two folders, one in the other", lines.call(change, [folder, folder + "/two"]), ["mod/data/enemies", "mod/two/data/enemies", "mod/data/items"])
	mod({"mod.json": "{ x", "assets/items/spr_Item_Candle_0.png": "x".to_utf8_buffer()})
	ResourceLoader.load("res://assets/items/spr_Item_Candle_0.png", "", ResourceLoader.CACHE_MODE_IGNORE)
	eq("V40", "pictures and mod.json too", ["mod/mod.json is damaged" in log_text(), "mod/assets/items/spr_Item_Candle_0.png is damaged" in log_text(), top in log_text()], [true, true, false])


## Everything in res://data and res://assets has to go through ModFiles and load()
func sources() -> void:
	var past: Array = []
	for dir in ["scripts", "ui", "core", "services", "world"]:
		for p in all_files("res://" + dir, ".gd"):
			var s := FileAccess.get_file_as_string(p)
			for way in ["FileAccess.open(\"res://", "get_file_as_string(\"res://", "preload(\"res://assets", "load_from_file(\"res://"]:
				if way in s:
					past.append(p.get_file() + " " + way)
	eq("MOD", "no table or picture is read past the mod folder", past, [])


func maps() -> void:
	var own: Dictionary = JSON.parse_string(ModFiles.read(ROOM))
	var before := SceneLoader.build_scene("TownA_000", "_TownA_00")
	var d: Dictionary = own.duplicate(true)
	var at := -1
	for i in d.layers.size():
		if at < 0 and str(d.layers[i].name).begins_with("SOLIDS"):
			at = i
	d.layers[at].data.fill(0.0)
	mod({"rm_tile_data/TownA/TownA_000.json": d})
	var after := SceneLoader.build_scene("TownA_000", "_TownA_00")
	eq("MOD", "a room without its solid tiles: nothing solid in the game either",
		[before.get_meta("stats").solids > 0, after.get_meta("stats").solids], [true, 0])
	before.free()
	after.free()
	eq("MOD", "... another room is the built-in one", ModFiles.outside(ROOM.replace("TownA_000", "TownA_001")), "")
	d = own.duplicate(true)
	d.layers[at].data = "eJztwTEBAAAAwqD1T20ND6AAAAAAAAAAAAAA"
	d.layers[at].encoding = "base64"
	var endless: Dictionary = own.duplicate(true)
	endless.infinite = true
	for bad in [d, endless, {"layers": 1}]:
		mod({"rm_tile_data/TownA/TownA_000.json": bad})
		eq("MOD", "a map the game cannot read: the built-in one, and the log says why",
			[ModFiles.text(ROOM) == ModFiles.read(ROOM), "damaged" in log_text()], [true, true])


## [stats, layer -> cells] of a built room
func drawn(s: Node2D) -> Array:
	var cells := {}
	for l in s.get_children():
		if l is TileMapLayer:
			cells[l.name] = l.get_used_cells().map(func(c: Vector2i) -> Array: return [c, l.get_cell_source_id(c), l.get_cell_atlas_coords(c), l.get_cell_alternative_tile(c)])
	var out := [s.get_meta("stats"), cells]
	s.free()
	return out


## Mistakes in a map written by hand, and a tileset that Tiled puts into the map
func maps_by_hand() -> void:
	var own: Dictionary = JSON.parse_string(ModFiles.read(ROOM))
	var at: int = own.layers.find_custom(func(l: Dictionary) -> bool: return l.type == "tilelayer")
	var layer: String = own.layers[at].name
	for bad in [["no tilesets", "tileset"], ["a tileset that is a number", "tileset"], ["a tile that is nothing", layer], ["a tile that is a word", layer],
			["a tile that is true", layer], ["only words", layer], ["a tile that is a list", layer]]:
		var d: Dictionary = own.duplicate(true)
		match bad[0]:
			"no tilesets": d.tilesets = []
			"a tileset that is a number": d.tilesets[0] = 5
			"a tile that is nothing": d.layers[at].data[3] = null
			"a tile that is a word": d.layers[at].data[3] = "7"
			"a tile that is true": d.layers[at].data[-1] = true
			"a tile that is a list": d.layers[at].data[0] = [1]
			"only words": d.layers[at].data = d.layers[at].data.map(func(_x: Variant) -> String: return "7")
		mod({"rm_tile_data/TownA/TownA_000.json": d})
		eq("V38", "a map with %s: the built-in one, and the log says where" % bad[0],
			[ModFiles.text(ROOM) == ModFiles.read(ROOM), "damaged" in log_text(), bad[1] in log_text(), ModFiles.refused.size()], [true, true, true, 1])
	ModFiles.set_roots([])
	fresh_tiles()
	var before := drawn(SceneLoader.build_scene("TownA_000", "_TownA_00"))
	var inside: Dictionary = own.duplicate(true)
	for s in inside.tilesets:
		s.name = str(s.source).get_file().get_basename()
		s.erase("source")
	mod({"rm_tile_data/TownA/TownA_000.json": inside})
	eq("V38", "tilesets inside the map: the same tiles are drawn", [ModFiles.refused, before[0].cells > 0, drawn(SceneLoader.build_scene("TownA_000", "_TownA_00")) == before], [{}, true, true])


## The things on the overworld: a layer without them, or with something else in it, is no map from Tiled either.
func things_by_hand() -> void:
	var path := OWMapFile.DIR + "OvrwA_00.json"
	var own: Dictionary = JSON.parse_string(ModFiles.read(path))
	var at: int = own.layers.find_custom(func(l: Dictionary) -> bool: return l.name == "_Exit_WestA")
	for bad in ["no things", "a list of things that is a word", "a thing that is a number", "a thing without a place", "a place that is a word", "a picture that is a word", "a size that is nothing",
			"fields that are a table", "a field that is a number", "a field without a name", "a field without a value", "a field that says nothing", "a wall that is a list"]:
		var d: Dictionary = own.duplicate(true)
		var l: Dictionary = d.layers[at]
		match bad:
			"no things": l.erase("objects")
			"a list of things that is a word": l.objects = "none"
			"a thing that is a number": l.objects[2] = 5
			"a thing without a place": l.objects[2].erase("x")
			"a place that is a word": l.objects[2].y = "16"
			"a picture that is a word": l.objects[2].gid = "7"
			"a size that is nothing": l.objects[2].width = null
			"fields that are a table": l.objects[2].properties = {"_Solid": 1}
			"a field that is a number": l.objects[2].properties[0] = 1
			"a field without a name": l.objects[2].properties[0].erase("name")
			"a field without a value": l.objects[2].properties[0].erase("value")
			"a field that says nothing": l.objects[2].properties[0].value = null
			"a wall that is a list": l.objects[2].properties = [{"name": "_Solid", "type": "int", "value": [1]}]
		mod({"ow_tile_data/OvrwA_00.json": d})
		OWMapFile.forget()
		eq("V38", "the overworld with %s: the built-in one, and the log says where" % bad,
			[ModFiles.text(path) == ModFiles.read(path), "damaged" in log_text(), "layer '_Exit_WestA'" in log_text(), ModFiles.refused.size()], [true, true, true, 1])
	# what Tiled itself writes stays
	var good: Dictionary = own.duplicate(true)
	good.layers[at].objects[2].merge({"properties": [{"name": "mine", "type": "class", "value": {"a": 1}}, {"name": "_mine", "type": "class", "value": {"a": 1}}, {"name": "of", "type": "object", "value": 7}, {"name": "_Solid", "type": "bool", "value": true}], "rotation": 0.5, "text": {"wrap": true}}, true)
	good.layers.append({"name": "notes", "type": "objectgroup", "objects": []})
	good.layers.append({"name": "a picture", "type": "imagelayer", "image": "x.png"})
	good.layers.append({"type": "objectgroup", "objects": [good.layers[at].objects[2]]})
	eq("V38", "... and read", [OWMapTables.new(good, own, JSON.parse_string(ModFiles.read("res://data/spawns.json")).rooms).tiles, own.layers.size()], [OWMapTables.new(own, own, JSON.parse_string(ModFiles.read("res://data/spawns.json")).rooms).tiles, 24])
	mod({"ow_tile_data/OvrwA_00.json": good})
	OWMapFile.forget()
	eq("V38", "a map with fields and layers of one's own is taken", [ModFiles.text(path) == ModFiles.read(path), ModFiles.refused], [false, {}])
	OWMapFile.forget()


## ds_grid_write: a mark, columns, rows, then each cell's kind and value, column after column
func hex_grid(w: int, h: int, cells: PackedInt32Array) -> String:
	var b: PackedByteArray = []
	b.resize(12 + cells.size() * 12)
	b.encode_u32(0, 602)
	b.encode_u32(4, w)
	b.encode_u32(8, h)
	for i in cells.size():
		b.encode_u32(12 + i * 12, i % 2 * 10)     # both kinds, as in the original's file
		if i % 2 == 0:
			b.encode_double(16 + i * 12, cells[i])
		else:
			b.encode_s64(16 + i * 12, cells[i])
	return b.hex_encode().to_upper()


func terrain() -> void:
	ModFiles.set_roots([])
	var own := OWMapFile.terrain()
	var tiles: PackedInt32Array = []
	var walls: PackedInt32Array = []
	var boots: PackedInt32Array = []
	for i in own.w * own.h:
		tiles.append(own.cells[2 * i] | own.cells[2 * i + 1] << 8)
		walls.append(mini(1, own.solid[i]))
		if own.solid[i] == 2:
			boots.append_array([(i % 256) << 8 | i / 256, 0, 0x580, 0, 0, 0, 0, 0])
	var file := {"dg_ChangeTiles_Boots": hex_grid(boots.size() / 8, 8, boots)}
	for n in 2:
		file.dg_tsrc_def = hex_grid(256, 256, tiles)
		file.dg_solid_def = hex_grid(256, 256, walls)
		mod({"ow_tile_data/OverworldData01.txt": file})
		var t := OWMapFile.terrain()
		if n == 0:
			eq("MOD", "OverworldData01.txt of the original, unchanged", [t == own, log_text()], [true, ""])
			tiles[88 * 256 + 91] = 0x430           # column 88, row 91
			walls[88 * 256 + 91] = 1 - walls[88 * 256 + 91]
			continue
		var want: Dictionary = own.duplicate(true)
		want.cells[2 * (88 * 256 + 91)] = 0x30
		want.cells[2 * (88 * 256 + 91) + 1] = 4
		want.solid[88 * 256 + 91] = walls[88 * 256 + 91]
		eq("MOD", "... with one other tile and wall: this cell and no other", t == want, true)
	mod({"ow_tile_data/OverworldData01.txt": {"dg_tsrc_def": "00"}})
	eq("MOD", "... damaged: the built-in map", [OWMapFile.terrain() == own, "damaged" in log_text()], [true, true])

	var map: Dictionary = JSON.parse_string(ModFiles.read(OWMapFile.DIR + "OvrwA_00.json"))
	var first := {}
	for s in map.tilesets:
		first[str(s.source).get_file().get_basename()] = int(s.firstgid)
	var cell := 91 * 256 + 88                      # row after row in Tiled
	for l in map.layers:
		if l.name == "main1":
			l.data[cell] = first["ts_Overworld_1a"] + 0x31
			l.data[cell + 1] = first["ts_OverworldAnim01"] + 0x84
			l.data[cell + 2] = 0
		elif l.name == "_Solid":
			l.data[cell] = first["ts_tile_marker_1a_16x16"] + 1
			l.data[cell + 1] = 0
	mod({"ow_tile_data/OvrwA_00.json": map})
	var w: Dictionary = own.duplicate(true)
	for c in [[88, 0x31, 4], [89, 0x84, 5], [90, 0x80, 5]]:
		w.cells[2 * (c[0] * 256 + 91)] = c[1]
		w.cells[2 * (c[0] * 256 + 91) + 1] = c[2]
	w.solid[88 * 256 + 91] = maxi(1, own.solid[88 * 256 + 91])
	w.solid[89 * 256 + 91] = 0
	eq("MOD", "three tiles and two walls changed in Tiled: these cells and no other", OWMapFile.terrain() == w, true)
	OWMapFile.terrain().cells.fill(0)
	eq("MOD", "what the game does to its map stays out of the next one", OWMapFile.terrain() == w, true)


func assets() -> void:
	ModFiles.set_roots([])
	# the same picture from outside gives the same pixels as from the program. Every eighth here, to save
	# time; all 6645 were the same on 2026-12-24
	var other: Array = []
	var pics := all_files("res://assets", ".png")
	for p in Array(pics).slice(0, pics.size(), 8):
		var a := (ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_IGNORE) as Texture2D).get_image()
		a.convert(Image.FORMAT_RGBA8)
		var b := ModLoader.picture(ProjectSettings.globalize_path(p))
		if a.get_size() != b.get_size() or a.get_data() != b.get_data():
			other.append(p)
	eq("MOD", "pictures look the same from outside as from the program", [other.slice(0, 5), pics.size() > 6000], [[], true])

	var red := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	red.fill(Color.RED)
	var item := "res://assets/items/%s"
	var names: Array = Array(DirAccess.get_files_at("res://assets/items")).filter(func(f: String) -> bool: return f.ends_with(".png"))
	var ogg: String = Array(DirAccess.get_files_at("res://assets/sounds")).filter(func(f: String) -> bool: return f.ends_with(".ogg"))[0]
	var wavs: Array = Array(DirAccess.get_files_at("res://assets/sounds")).filter(func(f: String) -> bool: return f.ends_with(".wav"))
	var len_of := func(f: String) -> float: return snappedf((ResourceLoader.load("res://assets/sounds/" + f, "", ResourceLoader.CACHE_MODE_IGNORE) as AudioStream).get_length(), 0.01)
	var own_len: Array = [len_of.call(ogg), len_of.call(wavs[0]), len_of.call(wavs[1])]
	var bytes := func(f: String) -> PackedByteArray: return FileAccess.get_file_as_bytes("res://assets/sounds/" + f)
	mod({"assets/items/" + names[0]: red.save_png_to_buffer(), "assets/items/" + names[1]: "no picture".to_utf8_buffer(),
		"assets/sounds/" + ogg: bytes.call(ogg), "assets/sounds/" + wavs[0]: bytes.call(wavs[1]),
		"assets/sounds/" + wavs[1]: "no sound".to_utf8_buffer(), "assets/music/mine.ogg": bytes.call(ogg)})
	var tex := func(f: String) -> Texture2D: return ResourceLoader.load(item % f, "", ResourceLoader.CACHE_MODE_IGNORE)
	eq("MOD", "a picture from outside", [tex.call(names[0]).get_class(), tex.call(names[0]).get_image().get_pixel(3, 3)], ["ImageTexture", Color.RED])
	eq("MOD", "... it keeps its name in the game", (load(item % names[0]) as Texture2D).resource_path, item % names[0])
	eq("MOD", "... damaged or missing: the built-in one", [tex.call(names[1]).get_class(), tex.call(names[2]).get_class()], ["CompressedTexture2D", "CompressedTexture2D"])
	eq("MOD", "sounds: another one, a damaged one", [len_of.call(ogg), len_of.call(wavs[0]), len_of.call(wavs[1])], [own_len[0], own_len[2], own_len[2]])
	eq("MOD", "... a new one can be found by its name", [ResourceLoader.exists("res://assets/music/mine.ogg"), ResourceLoader.exists("res://assets/music/none.ogg")], [true, false])
	eq("MOD", "... the log", [names[0] + " is used" in log_text(), names[1] + " is damaged" in log_text(), wavs[1] + " is damaged" in log_text()], [true, true, true])
	ModFiles.set_roots([])
	eq("MOD", "without the folder: the built-in picture", tex.call(names[0]).get_class(), "CompressedTexture2D")


func fresh_tiles() -> void:
	TileDB.scene_set = null
	TileDB._scene_ids.clear()
	TileDB._ow_ids.clear()
	TileDB._custom.clear()
	TileDB.build()


func new_things() -> void:
	var sheet := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var d: Dictionary = JSON.parse_string(ModFiles.read(ROOM))
	var count := SceneLoader.list_scenes().size()
	mod({"rm_tile_data/TownA/TownA_200.json": d, "assets/tilesets/ts_Mine.png": sheet.save_png_to_buffer()})
	fresh_tiles()
	var all := SceneLoader.list_scenes()
	eq("MOD", "a new room and a new tileset", [all.size(), "TownA_200" in all, TileDB.resolve("ts_Mine", false)[0] >= 0], [count + 1, true, true])
	var s := SceneLoader.build_scene("TownA_200")
	eq("MOD", "... the room can be built", s != null and s.get_meta("stats").solids > 0, true)
	s.free()


## Rando_randomize_dungeon_tilesets.gml:24-54: with n pictures of the user these n and 7 - n of the pool, each once
func dungeons() -> void:
	var sheet := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	sheet.fill(Color.WHITE)
	var rows := func() -> Array:
		var g := RandoGen.new()
		g.seed_val = 4711
		g.randomize_dungeon_tilesets()
		var out: Array = []
		for k: String in g.tileset_map:
			if k.begins_with("_Rando_Tileset_"):
				out.append(g.tileset_map[k])
		return out
	ModFiles.set_roots([])
	fresh_tiles()
	var none: Array = rows.call()
	eq("MOD", "no dungeon pictures: seven numbers of the pool", [none.size(), none.all(func(v: Variant) -> bool: return v is int)], [7, true])
	for n in [1, 4, 5]:
		var files := {}
		for i in n:
			files["custom_dungeon_graphics/Tiles%d_Me.png" % i] = sheet.save_png_to_buffer()
		mod(files)
		fresh_tiles()
		var r: Array = rows.call()
		var mine: Array = r.filter(func(v: Variant) -> bool: return v is String)
		mine.sort()
		var want: Array = []
		for i in mini(n, 4):                       # g_Create.gml:722 `_i < 4`
			want.append("Tiles%d_Me.png" % i)
		var once := {}
		for v in r:
			once[v] = true
		eq("MOD", "%d dungeon pictures: each in one palace, the rest from the pool" % n, [mine, r.size(), once.size()], [want, 7, 7])
	RandoData.tileset = {"_Rando_Tileset_ts_DungeonA01": "Tiles1_Me.png", "_Rando_Tileset_ts_DungeonB01": "Gone_Me.png"}
	eq("MOD", "a room gets the picture; when it is gone, its own tiles", [RandoData.dungeon_tileset_swap("ts_DungeonA01"),
		TileDB.resolve("Tiles1_Me.png", false)[0] >= 0, RandoData.dungeon_tileset_swap("ts_DungeonB01")], ["Tiles1_Me.png", true, "ts_DungeonB01"])
	RandoData.tileset = {}


func skins() -> void:
	var img := Image.create(1024, 1024, false, Image.FORMAT_RGBA8)
	mod({"custom_playercharacter_graphics/Hero_Me.png": img.save_png_to_buffer()})
	PCSkins._reg = []
	PCSkins._custom_scanned = false
	eq("MOD", "a skin in the mod folder", [PCSkins.count(), PCSkins.skin_name(PCSkins.count() - 1), PCSkins.creator(PCSkins.count() - 1)], [45, "HERO", "ME"])
	PCSkins._reg = []


## The real game with a mod: a table, a room and the overworld
func in_the_game() -> void:
	var own: Dictionary = JSON.parse_string(ModFiles.read("res://data/enemies.json"))
	var name: String = own.keys()[0]
	mod({"data/enemies.json": {name: {"hp": 77}}})
	fresh_tiles()
	var m := boot_main()
	eq("MOD", "the game runs on the changed table", [m.enemy_db[name].hp, m.enemy_db.size()], [77.0, own.size()])
	enter(m, "_TownA_2")
	settle(m)
	step(m, 60)
	eq("MOD", "... and plays", m.player != null, true)
	ModFiles.set_roots([])
	fresh_tiles()


## The same game with mistakes in four tables: it starts, the room can be entered, the rest of the files counts
func wrong_in_the_game() -> void:
	var own: Dictionary = JSON.parse_string(ModFiles.read(SPAWNS))
	var door: Dictionary = own.rooms["_WestA_11"].exits[0]
	var row := {"obj": "MegmA", "ver": 1, "x": 200, "y": 100, "trigger": "PRIO"}
	var sword := Player.sword_power()
	for rooms: Variant in [[], {"_WestA_4": 5, "_WestA_3": {"exits": "x"}, "_WestA_11": {"exits": own.rooms["_WestA_11"].exits + [7, {"num": 16}], "spawns": [{"x": 5}, "MegmA", {"obj": "MegmA"}, row]}}]:
		mod({"data/spawns.json": {"rooms": rooms}, "data/music.json": {"rooms": 5}, "data/enemies.json": {"MegmA": 5},
			"data/combat.json": {"attack_damage": "x", "enemy_damage": [1, 2]}})
		CombatData._d = {}
		fresh_tiles()
		errs.take()
		var m := boot_main()
		enter(m, "_WestA_11", door.name)
		settle(m)
		step(m, 60, GameInput.R)
		eq("V11", "the game with wrong %s in four tables: no script error, the room can be entered, the sword hits" % ("rooms" if rooms is Array else "exits and entities"),
			[errs.take(), m.current_room, m.player != null, Player.sword_power(), m.spawn_db.rooms.size()], [[], "_WestA_11", true, sword, own.rooms.size()])
		if rooms is Dictionary:
			eq("V11", "... its one right entity is there, the doors are the original's",
				[rows_of(m, "_WestA_11").size(), m.spawn_db.rooms["_WestA_11"].exits.size()], [1, own.rooms["_WestA_11"].exits.size()])
		m.queue_free()
	CombatData._d = {}
	ModFiles.set_roots([])
	fresh_tiles()


## What only shows when the game runs: an encounter without its room, a word where a torch has yes or no
func says_in_the_game() -> void:
	var torch := {"obj": "TorchA", "ver": 1, "x": 64, "y": 184, "trigger": "PRIO"}
	for lit: Variant in ["yes", true, false, 1, null]:
		mod({"data/ow_encounters.json": {"rooms": {"_Rm_FIELD_WestA_01": "_WestA_ZZ"}},
			"data/spawns.json": {"rooms": {"_WestA_11": {"spawns": [torch.merged({"lit": lit}), torch.merged({"x": 200})]}}}})
		fresh_tiles()
		errs.take()
		var m := boot_main()
		enter(m, "_WestA_11")
		settle(m)
		var torches := m.get_tree().get_nodes_in_group("enemies").filter(func(n: Node) -> bool: return n is Torch and not n.is_queued_for_deletion())
		eq("G1-04", "a torch with \"lit\": %s, and the one behind it" % [lit], [errs.take(), torches.map(func(t: Torch) -> bool: return t.pre_lit)], [[], [lit in [true, 1], false]])
		if lit is String:
			eq("G5-06", "an encounter without its room is named, once", log_text().count("_Rm_FIELD_WestA_01 leads to the room _WestA_ZZ, which does not exist"), 1)
		m.free()
	ModFiles.set_roots([])
	fresh_tiles()
