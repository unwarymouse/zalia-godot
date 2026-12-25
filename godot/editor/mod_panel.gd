class_name ModPanel
extends VBoxContainer
## Tab "Adventure": mod.json, the pictures of the mod, and what does not work yet.

var ed: Editor
var view: RoomView
var _box := GridContainer.new()
var _list := ItemList.new()
var _rooms: Array = []
var _shown := []


func _init(editor: Editor, room_view: RoomView) -> void:
	ed = editor
	view = room_view
	name = "Adventure"
	_box.columns = 2
	add_child(_box)
	add_child(ed.button("Look for new tile pictures", _pictures, "PNG files with 128 x 128 pixels in assets\\tilesets of the mod"))
	add_child(ed.button("Open the folder of the mod", func() -> void: OS.shell_open(view.p.folder)))
	add_child(ed.button("Look for problems", problems))
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.auto_width = true
	_list.focus_mode = FOCUS_NONE
	_list.item_activated.connect(func(i: int) -> void:
		if _rooms[i] != "":
			ed.open_room(_rooms[i]))
	add_child(_list)


func refresh() -> void:
	var p := view.p
	var key := [p.data(ModProject.MOD).duplicate(true), view.sel_exit, view.room]
	if key == _shown:
		return
	_shown = key
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	for f in [["title", "Title"], ["author", "Author"]]:
		_box.add_child(ed.label(f[1]))
		var l: LineEdit = ed.line(str(p.at(ModProject.MOD, [f[0]], "")), func(t: String) -> void: p.put(ModProject.MOD, [f[0]], t))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_box.add_child(l)
	_box.add_child(ed.label("A new game starts"))
	var start := str(p.at(ModProject.MOD, ["start"], ""))
	var b: Button = ed.button("as in the original" if start == "" else "at the door " + start, _choose_start, "Choose the door by which Link comes in")
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_child(b)


func _choose_start() -> void:
	var all := [["", "As in the original"]]
	var mine := []
	for r: String in RoomBook.all(view.p):
		for e: Dictionary in RoomBook.exits(view.p, r):
			var line := [e.name, "%s, door %s" % [ed.room_title(r), str(e.name).right(2)]]
			if r == view.room or RoomBook.is_new(view.p, r):
				mine.append(line)
			else:
				all.append(line)
	ed.chooser.ask("Where does a new game start?", mine + all, func(to: String) -> void:
		view.p.put(ModProject.MOD, ["start"], to if to != "" else ModProject.GONE), str(view.p.at(ModProject.MOD, ["start"], "")))


func _pictures() -> void:
	var mine := ModFiles.pictures_in(TileDB.TILESET_DIR)
	ModFiles.set_roots([view.p.folder])
	mine.append_array(ModFiles.pictures_in(TileDB.TILESET_DIR))
	var names := Array(mine).map(func(s: String) -> String: return s.to_lower())
	for s: String in TileDB._scene_ids.keys() + TileDB._ow_ids.keys():
		var path := "%s/%s.png" % [TileDB.TILESET_DIR, s]
		# The room still holds the old picture, and the engine would hand it out again. Without its name it does not.
		# (ResourceLoader.CACHE_MODE_REPLACE keeps it where a built-in picture is replaced: another class.)
		if s.to_lower() in names and ResourceLoader.has_cached(path):
			load(path).resource_path = ""
	forget_tiles()
	view._ghost_of = []
	view.rebuild()
	var n := ModFiles.pictures_in(TileDB.TILESET_DIR)
	ed.say("%d tile pictures of this mod: %s" % [n.size(), ", ".join(n)] if not n.is_empty() else "No PNG files in %s" % view.p.folder.path_join("assets/tilesets"))


## The pictures and the colours that an adventure can have of its own
static func forget_tiles() -> void:
	TileDB.scene_set = null
	TileDB._scene_ids = {}
	TileDB._live = {}
	TileDB.build()
	Palette._cfg = {}                          # palettes.json and what was made of it ...
	Palette._mob_mats = {}
	Palette._dark_db = {}                      # ... dark_palettes.json
	Palette._dark_layer_mats = {}


func problems() -> void:
	_list.clear()
	_rooms.clear()
	for path: String in view.p.damaged:
		_rooms.append("")
		_list.add_item("%s is damaged: %s" % [view.p.file_of(path).trim_prefix(view.p.folder + "/"), view.p.damaged[path]])
	for w in RoomBook.problems(view.p):
		_rooms.append(w[0])
		_list.add_item("%s: %s" % [w[0], w[1]] if w[0] != "" else w[1])
	if _rooms.is_empty():
		_rooms.append("")
		_list.add_item("Nothing is wrong.")
