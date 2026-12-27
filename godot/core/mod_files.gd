class_name ModFiles
## Files next to the program that take the place of the built-in ones, as in Doom: one by one, and whatever
## is not there comes from the program itself. For players: docs/MODDING.txt.
##
##   rm_tile_data/  ow_tile_data/   the original's folders, its files and format
##   data/                          the port's tables (res://data)
##   assets/                        pictures, sounds, music (res://assets), through ModLoader
##
## A folder with these in it is a root. The program's own folder is the first, every --mods=FOLDER after it
## goes over the earlier ones. In the editor and the tests there is no root without --mods.
## With --mod NAME (ModInfo) the folder mods/NAME is the root and the program's own folder is none, so that an
## adventure is the same for everybody.
## Nothing here runs code from a mod: tables, maps, pictures and sounds only.

const DIRS := [["res://data/rm_tile_data/", "rm_tile_data/"], ["res://data/ow_tile_data/", "ow_tile_data/"],
	["res://data/", "data/"], ["res://assets/", "assets/"]]
const LOG_NAME := "mod_log.txt"
## Letters with a sign, by the sign: the Finder of a Mac writes both one after the other. All that AdventureSelect.LIKE has
const SIGNS := {"\u0300": "AÀEÈIÌOÒUÙ", "\u0301": "AÁCĆEÉIÍNŃOÓRŔSŚUÚYÝZŹ", "\u0302": "AÂEÊIÎOÔUÛ", "\u0303": "AÃNÑOÕ", "\u0304": "AĀEĒIĪOŌUŪ",
	"\u0306": "AĂGĞ", "\u0307": "EĖIİZŻ", "\u0308": "AÄEËIÏOÖUÜYŸ", "\u030A": "AÅUŮ", "\u030B": "OŐUŰ", "\u030C": "CČDĎEĚLĽNŇRŘSŠTŤZŽ",
	"\u0326": "SȘTȚ", "\u0327": "CÇGĢLĻNŅSŞTŢ", "\u0328": "AĄEĘIĮUŲ"}

static var roots: PackedStringArray = []
static var _known := {}        # res:// path -> [its files and their times, the text; "" = the built-in one counts]
static var _assets := {}       # res:// path in small letters -> file
static var refused := {}       # file of a mod -> why it, or a part of it, is not used
static var _said := {}
static var _loader: ResourceFormatLoader


## The text of a table or map, for the places that had a FileAccess
class Text:
	var _text: String
	func _init(t: String) -> void:
		_text = t
	func get_as_text() -> String:
		return _text


## Takes out of a table of a mod what is of another kind than its place in the built-in table; the rest counts.
class Fit:
	const WORD := "a word in \" \""
	const NUMBER := "a number"
	const KINDS := {TYPE_DICTIONARY: "a table { }", TYPE_ARRAY: "a list [ ]", TYPE_STRING: WORD, TYPE_BOOL: "true or false",
		TYPE_NIL: "null"}
	const ALIKE := {"a table { }": "tables { }", "a list [ ]": "lists [ ]", NUMBER: "numbers"}
	## What the game reads of each exit and entity in spawns.json, and what it cannot do without
	const FIELDS := {"exits": {"name": WORD, "goto": WORD, "num": NUMBER, "x": NUMBER, "y": NUMBER, "w": NUMBER, "h": NUMBER, "open": NUMBER},
		"spawns": {"obj": WORD, "trigger": WORD, "ver": NUMBER, "x": NUMBER, "y": NUMBER}}
	const NEEDED := {"exits": ["name"], "spawns": ["obj", "ver", "x", "y"]}
	var wrong: PackedStringArray = []          # what was taken out, and why
	var _own: Dictionary                       # the built-in table
	var _seen := {}                            # "place kind" of everything in it, see _usual

	func _init(own: Dictionary) -> void:
		_own = own

	static func kind(v: Variant) -> String:
		return KINDS.get(typeof(v), NUMBER)

	## A table of rooms, enemies, items: every entry is a table
	static func _of_tables(b: Dictionary) -> bool:
		return not b.is_empty() and b.values().all(func(x: Variant) -> bool: return x is Dictionary)

	## A list counts as a whole, so nothing is taken out of it. "" = it fits
	static func list_fault(l: Array, b: Array) -> String:
		var one := kind(b[0]) if not b.is_empty() else ""
		var same := func(x: Variant) -> bool: return kind(x) == one
		return "may only have %s in it" % ALIKE[one] if ALIKE.has(one) and b.all(same) and not l.all(same) else ""

	## `d` is to go over `b`, the part of the built-in table at `way`. null takes an entry away and fits
	## everywhere, and where the built-in table has null everything fits.
	func table(d: Dictionary, b := _own, way := "", place := "") -> void:
		var like := _of_tables(b)
		for k: String in d.keys():
			var v = d[k]
			var at := place + ("/" if like else "/" + k)
			if v == null or b.has(k) and b[k] == null:
				continue
			var fault := ""
			if not b.has(k):
				fault = "has to be a table { }" if like and not v is Dictionary else ""
			elif v is Dictionary and b[k] is Dictionary:
				table(v, b[k], way + k + " > ", at)
			elif kind(v) != kind(b[k]):
				fault = "has to be " + kind(b[k]) if not _usual(at, v) else ""
			elif v is Array:
				fault = list_fault(v, b[k])
			if fault != "":
				_take_out(d, k, way, fault)

	func _take_out(d: Dictionary, k: String, way: String, why: String) -> void:
		wrong.append("%s%s %s" % [way, k, why])
		d.erase(k)

	## Does the original have this kind at the same kind of place, such as the colour of another enemy? In a
	## table of tables the names do not make a place of their own.
	func _usual(place: String, v: Variant) -> bool:
		if _seen.is_empty():
			_look(_own, "")
		return _seen.has(place + " " + kind(v))

	func _look(v: Variant, place: String) -> void:
		_seen[place + " " + kind(v)] = true
		if v is Dictionary:
			var like := _of_tables(v)
			for k: String in v:
				_look(v[k], place + ("/" if like else "/" + k))

	## spawns.json: the game goes through the exits and entities one by one, so only the wrong ones are taken
	## out of these lists. A room needs its tiles; they can also come from `so_far`, a mod before this one.
	func rooms(d: Dictionary, so_far: Dictionary) -> void:
		for part in ["tiles", "rooms"]:
			var there: Dictionary = so_far.get(part, {})
			for r: String in d[part].keys() if d.get(part) is Dictionary else []:
				var room = d[part][r]
				if not room is Dictionary:
					continue                   # null, or table() takes it out
				var way := "%s > %s > " % [part, r]
				for list: String in FIELDS:
					var rows = room.get(list)
					if rows is Array:
						room[list] = _rows(rows, list, way + list + " > ")
					elif rows != null:
						_take_out(room, list, way, "has to be a list [ ]")
				if part == "rooms" and not room.get("tile", there.get(r, {}).get("tile")) is String:
					_take_out(room, "tile", way, "has to be " + WORD)
					if not there.has(r):
						d[part].erase(r)

	func _rows(rows: Array, list: String, way: String) -> Array:
		var out := []
		for i in rows.size():
			var fault := " has to be a table { }"
			if rows[i] is Dictionary:
				fault = _row_fault(rows[i], list)
			if fault == "":
				out.append(rows[i])
			else:
				wrong.append("%s%d%s" % [way, i, fault])
		return out

	## ow_exit_table.json: a place is [column, row], that of an exit has the way he faces behind it
	func places(d: Dictionary) -> void:
		if d.get("north_palace") is Array and d.north_palace.size() < 2:
			_take_out(d, "north_palace", "", "has to have 2 numbers")
		for part: String in ["rooms", "exits"]:
			var most := 2 if part == "rooms" else 3
			for k: String in d[part].keys() if d.get(part) is Dictionary else []:
				var v = d[part][k]
				if v != null and not (v is Array and v.size() >= most and v.all(func(x: Variant) -> bool: return kind(x) == NUMBER)):
					_take_out(d[part], k, part + " > ", "has to have %d numbers" % most)

	static func _row_fault(row: Dictionary, list: String) -> String:
		for k: String in FIELDS[list]:
			var v = row.get(k)
			var fits := v is String
			if not row.has(k) or v == null and FIELDS[list][k] == WORD:
				fits = not k in NEEDED[list]
			elif FIELDS[list][k] == NUMBER:                      # "5" and true can be read as one
				fits = not kind(v) in ["null", "a table { }", "a list [ ]"]
			if not fits:
				return " > %s has to be %s" % [k, FIELDS[list][k]]
		return ""


static func boot(args := OS.get_cmdline_args() + OS.get_cmdline_user_args()) -> void:
	var w := ModInfo.wanted(args)
	ModInfo.take_choice(w, args)
	var r := ModInfo.take(w)
	if not OS.has_feature("editor"):
		var here := ModInfo.beside()
		if r.is_empty() and not ModInfo.edit:
			r.append(here)
		DirAccess.make_dir_recursive_absolute(here.path_join(TileDB.CUSTOM_DUNGEON_DIR))   # g_Create.gml:712
	if ModInfo.save_dir() != "":
		SaveGame.dir = ModInfo.save_dir(w.test)
		DirAccess.make_dir_recursive_absolute(SaveGame.dir)
	for f: String in w.folders:
		if f != "" and DirAccess.dir_exists_absolute(f + "/"):
			r.append(f)
		elif ModInfo.fault == "":
			ModInfo.fault = "There is no folder '%s' (--mods=FOLDER)." % f
	if not r.is_empty() and FileAccess.file_exists(r[0].path_join(LOG_NAME)):
		DirAccess.remove_absolute(r[0].path_join(LOG_NAME))        # that of the last start
	set_roots(r)


static func set_roots(r: PackedStringArray) -> void:
	roots = r
	_known.clear()
	refused.clear()
	_said.clear()
	_assets.clear()
	OWMapFile.forget()
	Balance.forget()
	EnemyVariant.forget()
	ModInfo.read(roots)
	for root in roots:
		_find_assets(root.path_join("assets"), "res://assets")
	if _loader != null:
		ResourceLoader.remove_resource_format_loader(_loader)
		_loader = null
	if not _assets.is_empty():
		_loader = ModLoader.new()
		ResourceLoader.add_resource_format_loader(_loader, true)


static func _find_assets(dir: String, res: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f in DirAccess.get_files_at(dir):
		if f.get_extension().to_lower() in ModLoader.TYPES:
			_assets[_key(res.path_join(f))] = dir.path_join(f)
	for d in DirAccess.get_directories_at(dir):
		_find_assets(dir.path_join(d), res.path_join(d))


## The files next to the program for `path`, the one that counts most at the end
static func _files(path: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for d in DIRS:
		if path.begins_with(d[0]):
			for root in roots:
				var f := root.path_join(d[1] + path.trim_prefix(d[0]))
				if FileAccess.file_exists(f):
					out.append(f)
				elif not ModInfo.names.is_empty() and joined(path) != path:      # as it is after a zip
					f = root.path_join(d[1] + joined(path).trim_prefix(d[0]))
					if FileAccess.file_exists(f):
						out.append(f)
			break
	return out


## The file that takes the place of `path`, "" = none
static func outside(path: String) -> String:
	var f := _files(path)
	return f[-1] if not f.is_empty() else ""


## A letter and a sign of its own behind it become the one letter that they are, as everybody else writes it.
static func joined(t: String) -> String:
	for sign: String in SIGNS:
		if sign in t:
			var pairs: String = SIGNS[sign]
			for i in range(0, pairs.length(), 2):
				t = t.replace(pairs[i] + sign, pairs[i + 1])
				if pairs[i + 1] != "İ":        # its small letter is the one that has a dot anyway
					t = t.replace(pairs[i].to_lower() + sign, pairs[i + 1].to_lower())
	return t


## A map or a table can write a name in one way and the disk in the other: they meet here.
static func _key(path: String) -> String:
	return joined(path).to_lower()


static func asset(path: String) -> String:
	return _assets.get(_key(path), "") if not _assets.is_empty() else ""


## A damaged picture or sound: from now on the built-in one
static func drop_asset(path: String) -> void:
	say("%s is damaged, the built-in one is used" % asset(path))
	_assets.erase(_key(path))


## The names, without .png, of the pictures next to the program for this folder of res://assets, as the maps have them (_over)
static func pictures_in(folder: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for p: String in _assets:
		if p.get_base_dir() == _key(folder) and p.ends_with(".png"):
			out.append(joined(_assets[p].get_file().get_basename()))
	return out


## Files of the original's two custom_ folders, at most `most` (PC_init.gml:129, g_Create.gml:722)
static func custom_files(folder: String, types: Array, most: int) -> PackedStringArray:
	var out: PackedStringArray = []
	for root in roots:
		var dir := root.path_join(folder)
		if not DirAccess.dir_exists_absolute(dir):
			continue
		for f in DirAccess.get_files_at(dir):
			if out.size() < most and f.get_extension().to_lower() in types:
				out.append(dir.path_join(f))
	return out


## FileAccess.open(path, READ) for everything in res://data. Null = neither here nor there.
static func open(path: String) -> Text:
	var t := text(path)
	return Text.new(t) if t != "" else null


static func text(path: String) -> String:
	var made := OWMapFile.table(path)          # by a changed overworld map
	var files := _files(path)
	if files.is_empty():
		return made if made != "" else read(path)
	var stamp := ""
	for f in files:
		stamp += "%s %d|" % [f, FileAccess.get_modified_time(f)]
	var k: Array = _known.get(path, [])
	if k.is_empty() or k[0] != stamp:
		var own := read(path)
		var t := made if made != "" else own
		for f in files:
			t = _over(path, f, t, own)
		k = [stamp, t if t != own else ""]
		_known[path] = k
	return k[1] if k[1] != "" else read(path)


static func read(path: String) -> String:
	return FileAccess.get_file_as_string(path).trim_prefix("\uFEFF") if FileAccess.file_exists(path) else ""


## `so_far`, the text for `path`, with the file `f` over it. What `f` has in common with `own`, the built-in
## text, does not count, so that a whole copy with one change in it does not undo what another file or the
## overworld map says. `so_far` itself when nothing is left or `f` is damaged.
static func _over(path: String, f: String, so_far: String, own: String) -> String:
	refused.erase(f)                           # it may have been put right since
	var t := read(f)
	if t == own:
		return so_far
	var j := JSON.new()
	if j.parse(t) != OK:
		return _refuse(f, "line %d: %s" % [j.get_error_line() + 1, j.get_error_message()], so_far)
	var d = j.data
	var s = JSON.parse_string(so_far) if so_far != "" else null
	var b = s if so_far == own else (JSON.parse_string(own) if own != "" else null)
	if s != null and typeof(d) != typeof(s):
		return _refuse(f, "it has to be a %s" % ("list [ ]" if s is Array else "table { }"), so_far)
	if d == b or d == s:
		return so_far
	if is_map(path):
		var fault := map_fault(d)
		if fault == "" and b != null and "OvrwA_" in path and [d.get("width"), d.get("height")] != [b.width, b.height]:
			fault = "the overworld has to stay %d x %d tiles" % [b.width, b.height]
		if fault != "":
			return _refuse(f, fault, so_far)
		if b != null and _bare(d) == _bare(b):
			return so_far
		t = joined(t)                          # its tilesets, as pictures_in has them
	elif d is Dictionary and s != null:
		if b != null:
			d = changes(d, b)
			var fit := Fit.new(b)
			if path == "res://data/spawns.json":
				fit.rooms(d, s)
			if path == "res://data/ow_exit_table.json":
				fit.places(d)
			fit.table(d)
			if not fit.wrong.is_empty():
				refused[f] = "; ".join(fit.wrong.slice(0, 5)) + ("; and %d more" % (fit.wrong.size() - 5) if fit.wrong.size() > 5 else "")
				say("%s: this does not fit and is left out: %s" % [f, refused[f]])
		d = with_missing(d, s)
		t = JSON.stringify(d, "", false, true)
		if d == s:
			return so_far
	say("%s is used" % f)
	return t


## What `d` says otherwise than `b`, table in table
static func changes(d: Dictionary, b: Dictionary) -> Dictionary:
	var out := {}
	for k in d:
		if b.has(k) and typeof(d[k]) == typeof(b[k]):
			if d[k] == b[k]:
				continue
			if d[k] is Dictionary:
				out[k] = changes(d[k], b[k])
				continue
		out[k] = d[k]
	return out


static func _refuse(f: String, why: String, so_far: String) -> String:
	refused[f] = why
	say("%s is damaged, the built-in one is used. %s" % [f, why])
	return so_far


## A map without the folders of its tilesets: only their names count, and the maps next to the program have
## them in tiled/ (scripts/make_release.py)
static func _bare(d: Dictionary) -> Dictionary:
	var out := d.duplicate()
	out.tilesets = d.tilesets.map(func(s: Variant) -> Variant:
		return s.merged({"source": str(s.get("source", "")).get_file()}, true) if s is Dictionary else s)
	return out


static func is_map(path: String) -> bool:
	return path.begins_with(DIRS[0][0]) or path.get_file().contains("OvrwA_")


## What keeps the room loader from reading a map saved by Tiled, "" = nothing
static func map_fault(d) -> String:
	if not (d is Dictionary and d.get("layers") is Array and d.get("tilesets") is Array):
		return "it is not a map from Tiled"
	if d.get("infinite", false):
		return "the map must not be infinite (Tiled: Map Properties)"
	if d.tilesets.is_empty() or not d.tilesets.all(func(s: Variant) -> bool:
			return s is Dictionary and Fit.kind(s.get("firstgid", 1)) == "a number"):
		return "its tilesets are missing or damaged"
	for l in d.layers:
		if not l is Dictionary:
			return "it is not a map from Tiled"
		if l.get("type") == "tilelayer" and not (l.get("data") is Array
				and l.data.size() == int(l.get("width", 0)) * int(l.get("height", 0))):
			return "layer '%s': the Tile Layer Format has to be CSV (Tiled: Map Properties)" % l.get("name", "")
		# max() is null as soon as two entries cannot be compared: much quicker than a look at each of them
		if l.get("type") == "tilelayer" and not l.data.is_empty() and Fit.kind(l.data.max()) != "a number":
			return "layer '%s': there is something else than numbers in data" % l.get("name", "")
		if l.get("type") == "objectgroup" and not (l.get("objects") is Array and l.objects.all(_is_thing)):
			return "layer '%s': its list of objects is missing or damaged" % l.get("name", "")
	return ""


## The fields that the game reads of a thing on the overworld (scripts/ow_map_tables.gd _object)
const THING_FIELDS := ["_RmName", "_AccessRm", "_AccessOw", "_Open", "_CutScene", "_Info", "_Raft", "_Solid"]


## Is this an object as Tiled writes it? The fields of the game are words, numbers, yes or no. What somebody has added of
## his own may be anything.
static func _is_thing(o: Variant) -> bool:
	if not (o is Dictionary and o.has("x") and o.has("y") and o.get("properties", []) is Array):
		return false
	for k in ["x", "y", "width", "height", "gid"]:
		if o.has(k) and Fit.kind(o[k]) != "a number":
			return false
	var good := func(q: Variant) -> bool:
		if not (q is Dictionary and q.get("name") is String and q.has("value")):
			return false
		return not q.name in THING_FIELDS or Fit.kind(q.value) in [Fit.WORD, Fit.NUMBER, Fit.KINDS[TYPE_BOOL]]
	return o.get("properties", []).all(good)


## A table from outside with everything it does not have from the built-in one, table in table. A list counts
## as a whole. null takes an entry of the built-in one away.
static func with_missing(d: Dictionary, b: Dictionary) -> Dictionary:
	var out := {}
	for k in b:
		if not d.has(k):
			out[k] = b[k]
		elif d[k] is Dictionary and b[k] is Dictionary:
			out[k] = with_missing(d[k], b[k])
		elif d[k] != null or b[k] == null:
			out[k] = d[k]
	for k in d:
		if not b.has(k) and d[k] != null:
			out[k] = d[k]
	return out


## `what` with the files of a mod named from the folder of the program or of the mod on: the log goes along when
## somebody passes his mod on, and where it was on his disk is nobody's business.
static func _for_log(what: String) -> String:
	var program := ModInfo.home().get_base_dir().trim_suffix("/") + "/"
	for root in roots:
		var r := root + "/"
		what = what.replace(r, r.trim_prefix(program) if r.begins_with(program) else root.get_file() + "/")
	return what


## Once each: to the log of the engine and to mod_log.txt next to the program
static func say(what: String) -> void:
	if _said.has(what):
		return
	print("MOD " + what)
	if not roots.is_empty():
		var path := roots[0].path_join(LOG_NAME)
		var f := FileAccess.open(path, FileAccess.WRITE if _said.is_empty() else FileAccess.READ_WRITE)
		if f != null:                          # a folder that cannot be written to: no log
			f.seek_end()
			f.store_line(_for_log(what))
	_said[what] = true
