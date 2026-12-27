class_name ModInfo
## ZALiA.exe --mod NAME: an adventure of its own in the folder mods/NAME next to the program, made of the same
## files as ModFiles takes anywhere, and mod.json, which says what the files themselves do not:
##
##   {"title": "My Quest", "author": "Me",
##    "start": "_WestA_F020",                        the door at which a new game starts
##    "continue": {"_Rauru": "_TownA_201"}}          where he goes on after a game over, by town (_Rauru ...) or
##                                                   palace (_PalcA ... _PalcH)
## --edit NAME opens the same folder in the editor (editor/editor.gd).
##
## Players choose an adventure on a page of the file select (ui/adventure_select.gd): its name goes into a file, the program starts
## again, takes the file away and goes on as with --mod NAME. The starts after that play the same one until another is chosen.

const FOLDER := "mods"
const FILE := "mod.json"
const NEXT := "user://next_adventure.txt"      # the name of the folder that was chosen for the next start, or ORIGINAL
const ORIGINAL := "<the original>"             # stands in there for it: no folder can be called so
const LAST := "user://last_adventure.txt"      # the folder of the adventure that the player chose last, for the starts after that
const SURE := 30                               # so many frames of its title or file select until it is written down
const LINE := 200                              # so many letters of a title are read

static var names: PackedStringArray = []       # of --mod, in order; a later one goes over the earlier ones
static var edit := false                       # the editor is wanted instead of the game ...
static var edit_name := ""                     # ... with this mod, "" = the list of them
static var chosen := false                     # this start follows a choice on the page of adventures, also one of the original
static var fixed := false                      # the start options say what is played: no page of adventures. Not so with --mod
static var fault := ""                         # why the program cannot start, for the player
static var place := ""                         # another place for the folder mods (tests)
static var _info := {}
static var _again := ""                        # what it_runs() writes into LAST, "" = nothing
static var _ran := 0


## What the start options say: {mods: names, folders: of --mods=, edit: true = the editor, name: its mod, test: a
## trial from the editor}. Both `--mod NAME` and `--mod=NAME` count.
static func wanted(args: PackedStringArray) -> Dictionary:
	var out := {"mods": PackedStringArray(), "folders": [], "edit": false, "name": "", "test": false}
	for i in args.size():
		var next := args[i + 1] if i + 1 < args.size() and not args[i + 1].begins_with("-") else ""
		if args[i] == "--mod":
			out.mods.append(next)
		elif args[i].begins_with("--mod="):
			out.mods.append(args[i].trim_prefix("--mod="))
		elif args[i].begins_with("--mods="):
			var f := args[i].trim_prefix("--mods=").replace("\\", "/").trim_suffix("/")
			out.folders.erase(f)               # given twice it counts once, where it stands last
			out.folders.append(f)
		elif args[i] == "--edit" or args[i].begins_with("--edit="):
			out.edit = true
			out.name = args[i].trim_prefix("--edit=") if args[i] != "--edit" else next
		elif args[i] == "--trial":
			out.test = true
	return out


## The folder the player's own files are looked for in: that of the program. On a phone the program has none that can be
## written to, and on a Mac it lies inside the app, so there it is a folder of its own beside the saves.
static func beside() -> String:
	if OS.has_feature("mobile") or OS.has_feature("macos"):
		return OS.get_user_data_dir().path_join("game")
	return OS.get_executable_path().get_base_dir()


## The folder with the mods in it: next to the program; in a run of the project next to it, or --home=FOLDER
static func home() -> String:
	if place != "":
		return place.path_join(FOLDER)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--home="):
			return a.trim_prefix("--home=").replace("\\", "/").trim_suffix("/").path_join(FOLDER)
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join(FOLDER)
	return beside().path_join(FOLDER)


## The folders in there. One that begins with a dot is none: .git, and .unpacking of the Unpacker, in which a half adventure lies.
## Nor is __MACOSX, which is left of a zip from a Mac that was unpacked on another computer.
static func all() -> PackedStringArray:
	var there := DirAccess.get_directories_at(home()) if DirAccess.dir_exists_absolute(home()) else PackedStringArray()
	return PackedStringArray(Array(there).filter(func(n: String) -> bool: return not n.begins_with(".") and n != "__MACOSX"))


## A name that is one folder and nothing else, and not a start option (`--mod -x`)
static func good_name(n: String) -> bool:
	return n.is_valid_filename() and not n[0] in ".-" and not n.ends_with(".") and n.length() <= 60 \
		and not n.to_upper().get_slice(".", 0) in ["CON", "PRN", "AUX", "NUL", "COM1", "COM2", "COM3", "COM4", "LPT1", "LPT2"]


## Is there an adventure in this folder: does something lie right in it that the game reads? If not, the game would start with it all
## the same and be the original, on saves that are not those of the original.
static func is_adventure(folder: String) -> bool:
	return FileAccess.file_exists(folder.path_join(FILE)) or Packer.PARTS.keys().any(func(d: String) -> bool:
		return DirAccess.dir_exists_absolute(folder.path_join(d)))


## The folder in this one that has the adventure, "" = none: "Extract all" of Windows puts the folder of a zip into another one.
static func one_deeper(folder: String) -> String:
	for d in DirAccess.get_directories_at(folder):
		if is_adventure(folder.path_join(d)):
			return d
	return ""


## The next start plays `n`, "" = the original. False = that cannot be written down.
## Read once more, as a full disk shows itself only then.
static func choose(n: String) -> bool:
	return _write_down(NEXT, n if n != "" else ORIGINAL)


static func _write_down(file: String, words: String) -> bool:
	var f := FileAccess.open(file, FileAccess.WRITE)
	if f != null:
		f.store_string(words)
		f.close()
		if FileAccess.get_file_as_string(file) == words:
			return true
		_forget(file)                          # half a name can be that of another one
	return false


static func _forget(file: String) -> void:
	if FileAccess.file_exists(file):
		DirAccess.remove_absolute(file)


static func forget_choice() -> void:
	_forget(NEXT)


## Puts what is played at this start into `w` (wanted), as if --mod had said it: what was chosen on the page for it, else the
## adventure that was chosen last. A start whose options say what to play neither takes the choice nor throws it away: it can be
## a trial from the editor while the player's own game starts again. A program that runs a script in place of the game (-s, all tests)
## is such a start too. An adventure that is not there any more, or not right in its folder: the original, as if nothing had been chosen.
static func take_choice(w: Dictionary, args: PackedStringArray) -> void:
	chosen = false
	_again = ""
	_ran = 0
	fixed = not w.folders.is_empty() or w.edit or w.test or not MenuDirector.wants_title(args) or "-s" in args or "--script" in args
	if fixed or not w.mods.is_empty():
		return
	var n := _taken(NEXT)
	if n != "":                                # also the same one: a newer zip of it can be what ends the program
		_forget(LAST)
	chosen = n != ""
	if n == "":
		n = _taken(LAST)
	if n != "" and n != ORIGINAL:
		w.mods.append(n)
		_again = n


## The name in there, "" = none that can be played. The file goes first, so that an adventure that ends the program does so once.
static func _taken(file: String) -> String:
	if not FileAccess.file_exists(file):
		return ""
	var n := FileAccess.get_file_as_string(file)
	if DirAccess.remove_absolute(file) != OK:
		return ""                              # it would be so at every start
	var real := _as_written(n, all())
	return n if n == ORIGINAL and file == NEXT or good_name(n) and all().has(real) and is_adventure(home().path_join(real)) else ""


## Every frame of the title and the file select: the adventure of this start has come that far, so the next start may play it too.
static func it_runs() -> void:
	if _again == "":
		return
	_ran += 1
	if _ran >= SURE:
		_write_down(LAST, _again)
		_again = ""


## The program ends in good order (services/mods.gd), after `steps` steps of the game. Somebody who closes it before it_runs() is
## sure has not been locked out, and gets his adventure the next time as well. But if the title should have been there for long
## and never came, he has closed a black window: that one is not played again by itself.
static func it_ends(steps := Engine.get_physics_frames()) -> void:
	if _again != "" and (_ran > 0 or steps < SURE):
		_write_down(LAST, _again)
	_again = ""


## Takes the mods of `w` (wanted). Returns their folders; `fault` is set if one is not there.
static func take(w: Dictionary) -> PackedStringArray:
	names = []
	fault = ""
	edit = w.edit
	edit_name = ""
	var there := all()
	var out: PackedStringArray = []
	if edit:
		if w.name != "" and not good_name(w.name):
			fault = "'%s' cannot be the name of a mod." % w.name
		edit_name = _as_written(w.name, there)
		return out
	for n: String in w.mods:
		var real := _as_written(n, there)
		if there.has(real) and not good_name(n):
			fault = "'%s' cannot be the name of a mod. Give its folder in %s another name." % [n, home()]
			return []
		if not good_name(n) or not there.has(real):
			fault = "There is no mod '%s' in %s." % [n, home()]
			fault += "\n\nThere is: " + ", ".join(there) if not there.is_empty() else "\n\nThe folder has no mods in it."
			return []
		var folder := home().path_join(real)
		if not is_adventure(folder):
			names = []
			fault = "There is no adventure in %s: no mod.json, and no folder such as data or assets." % folder
			if one_deeper(folder) != "":
				fault += "\n\nIt lies one folder too deep. Put what is in %s into %s." % [folder.path_join(one_deeper(folder)), folder]
			return []
		if not names.has(real):
			names.append(real)
			out.append(folder)
	return out


## Windows does not mind capital letters, but the folder for the saves should always be the same.
static func _as_written(n: String, there: PackedStringArray) -> String:
	for t in there:
		if t.nocasecmp_to(n) == 0:
			return t
	return n


## user:// folder for the saves of these mods, "" = no mod
static func save_dir(test := false) -> String:
	return "" if names.is_empty() else "user://mods/%s/%s" % ["+".join(names), "trial/" if test else ""]


## mod.json of every root, a later one over the earlier ones
static func read(roots: PackedStringArray) -> void:
	_info = {}
	for root in roots:
		var file := root.path_join(FILE)
		if FileAccess.file_exists(file):
			var j := JSON.new()
			if j.parse(ModFiles.read(file)) != OK:
				ModFiles.say("%s is damaged and not used. line %d: %s" % [file, j.get_error_line() + 1, j.get_error_message()])
			elif j.data is Dictionary:
				_info.merge(j.data, true)


## The words of an adventure that is not running, "" = it has none
static func about(folder: String) -> Dictionary:
	var file := folder.path_join(FILE)
	var j := JSON.new()
	var there := FileAccess.file_exists(file) and FileAccess.get_size(file) < 1 << 20
	var info: Dictionary = j.data if there and j.parse(ModFiles.read(file)) == OK and j.data is Dictionary else {}
	return {"title": one_line(info.get("title")), "author": one_line(info.get("author"))}


## A word from mod.json as one line. Anybody can have written it: "" if it is none.
static func one_line(v: Variant) -> String:
	var out := ""
	if v is String:
		for c: String in v.strip_edges().left(LINE):
			out += c if c.unicode_at(0) > 31 and c.unicode_at(0) != 127 else " "
	return out.strip_edges()


static func text(key: String, otherwise := "") -> String:
	var v = _info.get(key)
	return v if v is String and v != "" else otherwise


## The door at which a new game starts
static func start() -> String:
	return text("start", MenuDirector.EXIT_NAME_GAME_START)


## Where he goes on after a game over in the town or palace `place`
static func door(place: String, original: String) -> String:
	var c = _info.get("continue")
	var v = c.get(place) if c is Dictionary else null
	return v if v is String and v != "" else original
