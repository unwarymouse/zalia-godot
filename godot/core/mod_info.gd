class_name ModInfo
## ZALiA.exe --mod NAME: an adventure of its own in the folder mods/NAME next to the program, made of the same
## files as ModFiles takes anywhere, and mod.json, which says what the files themselves do not:
##
##   {"title": "My Quest", "author": "Me",
##    "start": "_WestA_F020",                        the door at which a new game starts
##    "continue": {"_Rauru": "_TownA_201"}}          where he goes on after a game over, by town (_Rauru ...) or
##                                                   palace (_PalcA ... _PalcH)
## --edit NAME opens the same folder in the editor (editor/editor.gd).

const FOLDER := "mods"
const FILE := "mod.json"

static var names: PackedStringArray = []       # of --mod, in order; a later one goes over the earlier ones
static var edit := false                       # the editor is wanted instead of the game ...
static var edit_name := ""                     # ... with this mod, "" = the list of them
static var fault := ""                         # why the program cannot start, for the player
static var place := ""                         # another place for the folder mods (tests)
static var _info := {}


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


static func all() -> PackedStringArray:
	return DirAccess.get_directories_at(home()) if DirAccess.dir_exists_absolute(home()) else PackedStringArray()


## A name that is one folder and nothing else, and not a start option (`--mod -x`)
static func good_name(n: String) -> bool:
	return n.is_valid_filename() and not n[0] in ".-" and not n.ends_with(".") and n.length() <= 60 \
		and not n.to_upper().get_slice(".", 0) in ["CON", "PRN", "AUX", "NUL", "COM1", "COM2", "COM3", "COM4", "LPT1", "LPT2"]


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
		if not names.has(real):
			names.append(real)
			out.append(home().path_join(real))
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
