class_name Packer
## An adventure as one zip, to give to others.
##
## THE FORMAT, for whoever unpacks it. In the zip of the adventure NAME stand
##
##   how to play NAME.txt      a word for the player (UTF-8, Windows line ends). The game does not need it.
##   NAME/mod.json             everything else is under NAME/, so that it can be unpacked into the folder mods
##   NAME/data/spawns.json     ... with the same places as in mods/NAME: PARTS says which folders and kinds there are
##   NAME/, NAME/data/ ...     folders have entries of their own, which end in "/". Not every folder has to have one.
##
## Names have "/" between their parts and are written in UTF-8, with the flag that says so. NAME is a ModInfo.good_name.
## At most MOST_FILES files with MOST_BYTES bytes in all and MOST_FILE bytes each, unpacked, the word for the player and the
## folders not counted. No place inside of NAME/ has more than MOST_LETTERS letters or MOST_PARTS parts.
## Every file is there byte for byte, except maps that name folders of this computer (_plain).
## Capital letters stand as on the disk of the maker, where `Data/Enemies.json` may do as well. A phone does not find that:
## whoever unpacks the zip there has to write the names as the game asks for them (as_asked).
##
## Only what the game reads goes in; of the tables in data/ and ow_tile_data/ those that it has itself (_is_table). So the
## copies that the editor keeps (.bak, .outside, .damaged), the log, hidden files and whatever else lies in the folder stay here.

const PARTS := {"rm_tile_data": ["json"], "ow_tile_data": ["json"], "data": ["json"], "assets": ["png", "ogg", "wav"],
	"custom_playercharacter_graphics": ["png", "jpg", "jpeg"], "custom_dungeon_graphics": ["png"]}
const WORDS := ["readme.txt", "credits.txt", "license.txt", "licence.txt"]     # beside mod.json, from its maker to the players
const MOST_FILES := 5000
const MOST_BYTES := 500 * 1024 * 1024
const MOST_FILE := 100 * 1024 * 1024           # of one file: it is held in memory as a whole, on a phone too
const MOST_LETTERS := 150                      # of a file's place in the folder of the adventure: Windows ends at 260 with all before it
const MOST_PARTS := 10                         # ... and so many folders and the name
const BIT := 1024 * 1024                       # so much of a file is read at a time
const HOW := """{title}
An adventure for the game ZALiA.

1. Unpack this zip into the folder "mods" of the game. Then there is a file mods\\{name}\\mod.json.
   Windows: the folder "mods" is beside ZALiA.exe.
   Mac: in the Finder, Go > Go to Folder:  {mac}
   If there is no folder "mods", make one.

2. Start the game and choose REGISTER YOUR NAME. Press Select (T on the keyboard) until the fairy stands at ADVENTURE, then
   Start (Enter), and choose the adventure. The game starts again with it.
   With three saved games REGISTER YOUR NAME cannot be chosen: press B (Backspace) on the page SELECT instead.

If you have another adventure already, the game can also unpack this zip for you: the last line of the page on which you
choose is "ADD AN ADVENTURE (ZIP)". On a phone this is the way to do it.

The adventure has saves of its own. Those of the original game stay as they are.
Once you have chosen the adventure, the game starts with it every time. To play the original again, choose ZALIA in the same place.

Without that page:
   Windows, in a command window in the folder of the game:  .\\ZALiA.exe --mod {typed}
   Mac, in the Terminal in the folder of the game:  open -n ZALiA.app --args --mod {typed}
"""
const MAC := "~/Library/Application Support/Godot/app_userdata/zalia-godot/game/mods"     # ModInfo.beside there


## Does the game read this file of an adventure, and can it go into a zip? `f` = its place in the folder of the adventure
static func belongs(f: String) -> bool:
	if too_long(f):
		return false                           # the zip of somebody who means ill: thousands of folders in each other
	if ":" in f:
		return false                           # a Mac can have such a name, Windows cannot
	var at := f.to_lower()
	if not "/" in at:
		return at == ModInfo.FILE or at in WORDS
	if at.get_slice("/", 0) in ["data", "ow_tile_data"]:
		return at.ends_with(".json") and _is_table(f) or at == "ow_tile_data/overworlddata01.txt"
	return at.get_extension() in PARTS.get(at.get_slice("/", 0), [])


static func too_long(f: String) -> bool:
	return f.length() > MOST_LETTERS or f.count("/") >= MOST_PARTS


## Maps of rooms, pictures and sounds can have names of their own, but nothing asks for a table that is not built in.
## Windows opens `ovrwa_00.json` for the game as well; the program's own files are only found by their exact names.
static func _is_table(f: String) -> bool:
	if _tables.is_empty():
		for d: String in ["data", "ow_tile_data"]:
			for n in DirAccess.get_files_at("res://data" if d == "data" else "res://data/ow_tile_data"):
				_tables[d + "/" + n.to_lower()] = d + "/" + n
	return _tables.has(f.to_lower())


static var _tables := {}                       # place in small letters -> as it is
static var _maps := {}                         # the same for the maps of rooms: name in small letters -> name


## The place of a file that belongs, with the capital letters that the game asks for it with; nothing else is changed. `own`: names of
## maps as the tables of the adventure have them, by their small letters. The game looks for a map by its name, and for its folder by
## the first letters of that; where neither those tables nor the game know the name it stays as it is. What lies in assets/ and in the
## custom_ folders may be called anything.
static func as_asked(f: String, own := {}) -> String:
	var at := f.to_lower()
	if at == ModInfo.FILE:
		return at
	if not "/" in f:
		return f
	if _is_table(f):
		return _tables[at]
	if at == "ow_tile_data/overworlddata01.txt":
		return "ow_tile_data/OverworldData01.txt"
	f = at.get_slice("/", 0) + f.substr(f.find("/"))
	if at.begins_with("rm_tile_data/"):
		if _maps.is_empty():
			for d in DirAccess.get_directories_at(SceneLoader.SCENE_DATA_DIR):
				for n in DirAccess.get_files_at(SceneLoader.SCENE_DATA_DIR.path_join(d)):
					_maps[n.get_basename().to_lower()] = n.get_basename()
		var n := f.get_file().get_basename()
		var asked := SceneLoader.scene_json_path(own.get(n.to_lower(), _maps.get(n.to_lower(), n))).trim_prefix("res://data/")
		if asked.to_lower() == at:
			return asked
	return f


## The files that go into the zip, by their places in the folder of the adventure
static func files(folder: String, at := "") -> PackedStringArray:
	return PackedStringArray(Array(_all(folder, at)).filter(belongs))


## The files that stay here although the editor did not put them there: their maker may miss them.
static func others(folder: String) -> PackedStringArray:
	var kept := RegEx.create_from_string("\\.(bak|tmp|(damaged|outside)\\d*)$")       # ModProject
	return PackedStringArray(Array(_all(folder)).filter(func(f: String) -> bool: return not belongs(f) and f != ModFiles.LOG_NAME and kept.search(f) == null))


## get_files_at leaves out what Windows hides; on the other systems, and where these files come from there, it is a dot.
static func _all(folder: String, at := "") -> PackedStringArray:
	var out: PackedStringArray = []
	for f in DirAccess.get_files_at(folder.path_join(at)):
		if not f.begins_with("."):
			out.append(at + f)
	for d in DirAccess.get_directories_at(folder.path_join(at)):
		if not d.begins_with("."):
			out.append_array(_all(folder, at + d + "/"))
	return out


## Packs the adventure `n` in `folder`. "" = `zip` is there and whole, else what went wrong; then an older `zip` is still
## what it was. One file at a time is held in memory.
static func pack(n: String, folder: String, zip: String) -> String:
	var list := files(folder) if DirAccess.dir_exists_absolute(folder) else PackedStringArray()
	if list.is_empty():
		return "There is no adventure in %s." % folder
	var size := 0
	for f in list:
		size += FileAccess.get_size(folder.path_join(f))
	if list.size() > MOST_FILES or size > MOST_BYTES:
		return "Too large for a zip: %d files with %d MB. It can have %d files and %d MB." % [list.size(), ceili(size / 1048576.0), MOST_FILES, MOST_BYTES / 1048576]
	for f in list:
		if FileAccess.get_size(folder.path_join(f)) > MOST_FILE:
			return "%s is too large for a zip: %d MB. One file can have %d MB." % [f, ceili(FileAccess.get_size(folder.path_join(f)) / 1048576.0), MOST_FILE / 1048576]
	var half := _free(zip + ".new")            # an older zip stays until this one is whole
	var fault := _write(n, folder, list, zip, half)
	if fault == "":
		fault = _put_in_place(half, zip)
	if fault != "" and FileAccess.file_exists(half):
		DirAccess.remove_absolute(half)
	return fault


## `file`, or file2, file3 ...: a file that is there can be the person's own, whatever it is called.
static func _free(file: String) -> String:
	var out := file
	var n := 1
	while FileAccess.file_exists(out) or DirAccess.dir_exists_absolute(out):
		n += 1
		out = "%s%d" % [file, n]
	return out


## ZIPPacker says OK also when the disk is full or a stick was pulled out, so the zip is read once more and compared.
static func _write(n: String, folder: String, list: PackedStringArray, zip: String, half: String) -> String:
	var z := ZIPPacker.new()
	if z.open(half) != OK:
		return "%s cannot be written." % zip
	var sums := {}                             # name in the zip -> sum of what has to be in it
	for f in list:
		var sum := _add(z, "%s/%s" % [n, f], folder.path_join(f), f)
		if sum == "":
			z.close()
			return "%s cannot be read. Does another program have it open?" % f
		sums["%s/%s" % [n, f]] = sum
	var how := _how(n, folder).to_utf8_buffer()
	z.start_file("how to play %s.txt" % n)
	z.write_file(how)
	z.close_file()
	sums["how to play %s.txt" % n] = _sum(how)
	z.close()
	return "" if _is_whole(half, sums) else "%s could not be written. Is the disk full?" % zip


## One file into the zip, bit by bit. Returns the sum of what went in, "" = the file cannot be read.
static func _add(z: ZIPPacker, inside: String, file: String, f: String) -> String:
	var from := FileAccess.open(file, FileAccess.READ)
	if from == null:
		return ""
	z.start_file(inside)
	var h := HashingContext.new()
	h.start(HashingContext.HASH_MD5)
	var left := from.get_length()
	var map := f.to_lower().get_slice("/", 0) in ["rm_tile_data", "ow_tile_data"] and f.to_lower().ends_with(".json")
	while left > 0:
		var b := from.get_buffer(left if map else mini(left, BIT))
		if b.is_empty():
			return ""
		left -= b.size()
		if map:
			b = _plain(b, f)
		h.update(b)
		z.write_file(b)
	z.close_file()
	return h.finish().hex_encode()


static func _sum(b: PackedByteArray) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_MD5)
	if not b.is_empty():
		h.update(b)
	return h.finish().hex_encode()


## ZIPReader looks for each file from the first one on: half a second for 500 files, two for 1000, 47 for 5000.
static func _is_whole(half: String, sums: Dictionary) -> bool:
	var z := ZIPReader.new()
	if z.open(half) != OK:
		return false
	var whole := true
	for f: String in sums:
		var b := z.read_file(f)
		if _sum(b) != sums[f] or b.is_empty() and not z.file_exists(f):
			whole = false
			break
	z.close()
	return whole


## The older zip keeps another name until the new one has its place.
static func _put_in_place(half: String, zip: String) -> String:
	var old := _free(zip + ".old")
	var had := FileAccess.file_exists(zip)
	if had and DirAccess.rename_absolute(zip, old) != OK:
		return "%s cannot be replaced. Does another program have it open?" % zip
	if DirAccess.rename_absolute(half, zip) != OK:
		if had:
			DirAccess.rename_absolute(old, zip)
		return "%s cannot be written." % zip
	if had:
		FileAccess.set_read_only_attribute(old, false)       # else it cannot be deleted
		DirAccess.remove_absolute(old)
	return ""


## A map that Tiled saved names its pictures, and the file it was exported to, by where they were on this computer. The game
## takes only the name of a picture; here it gets the folder in which Tiled finds it at everybody's (ModProject._for_tiled).
## In JSON a backslash between folders is written twice; one alone belongs to a letter in the name, as in \u00f6.
static func _plain(map: PackedByteArray, f: String) -> PackedByteArray:
	var t := map.get_string_from_utf8()
	var path := "(\"%s\"\\s*:\\s*\")(?:(?:[^\"\\\\]|\\\\.)*(?:\\\\?/|\\\\\\\\))?((?:[^\"/\\\\]|\\\\[^/\\\\])*\")"
	var out := RegEx.create_from_string(path % "source").sub(t, "$1%stiled/$2" % "../".repeat(f.count("/") + 2), true)
	out = RegEx.create_from_string(path % "(?:target|image|template|type\"\\s*:\\s*\"file\"\\s*,\\s*\"value)").sub(out, "$1$2", true)
	return out.to_utf8_buffer() if out != t and out != "" else map      # "" = the search failed: rather as it is than empty


static func _how(n: String, folder: String) -> String:
	var about := ModInfo.about(folder)
	return HOW.format({"name": n, "typed": n if n.is_valid_ascii_identifier() else "\"%s\"" % n, "mac": MAC,
		"title": (about.title if about.title != "" else n) + (", by " + about.author if about.author != "" else "")}).replace("\r", "").replace("\n", "\r\n")       # HOW has the line ends of this file
