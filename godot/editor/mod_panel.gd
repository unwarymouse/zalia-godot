class_name ModPanel
extends VBoxContainer
## Tab "Adventure": mod.json, the pictures of the mod, and what does not work yet (Checker).

## The first one also has the damaged files. In the list the last one is left out of each line, as it stands above them.
const GROUPS := ["Doors, maps, entities", "Rooms nobody gets to", "Keys", "Overworld", "Link may get stuck"]
const STUCK := 4                               # the group that is looked for bit by bit
const NAMED := 8                               # so many rooms that could not be judged are named
const SLICE := 25000                           # microseconds of a frame for the search; the window needs the rest

var ed: Editor
var view: RoomView
var _box := GridContainer.new()
var _news := Label.new()                       # how far the search is, and what there is to say about it
var _heads: Array[Label] = []
var _lists: Array[ItemList] = []
var _found: Array[Array] = [[], [], [], [], []]          # for each group what Checker says: [room, text] or [room, text, place]
var _list: ItemList                            # the first of them
var _check: Checker                            # while it is looking
var _spot := []                                # [room, place]: the one that was clicked last, shown in the room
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
	_news.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_news.visible = false
	add_child(_news)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(scroll)
	var all := VBoxContainer.new()
	all.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(all)
	for g in GROUPS.size():
		_heads.append(ed.heading(GROUPS[g]))
		_heads[g].visible = false
		all.add_child(_heads[g])
		var l := ItemList.new()
		l.auto_height = true
		l.auto_width = true
		l.allow_reselect = true
		l.focus_mode = FOCUS_NONE
		l.visible = false
		l.item_selected.connect(_open.bind(g))
		all.add_child(l)
		_lists.append(l)
	_list = _lists[0]
	view.overlays.append(_draw_spot)
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			_stop())
	set_process(false)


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


# ------------------------------------------------------------------ what does not work yet
## The list for the adventure as it is now. Whether Link may get stuck takes up to some seconds for a room, so that is
## looked at bit by bit (_process) while the rest of the list is there already.
func problems() -> void:
	var p := view.p
	_check = null
	_spot = []
	for g in GROUPS.size():
		_lists[g].clear()
		_lists[g].visible = false
		_heads[g].visible = false
		_found[g].clear()
	for path: String in p.damaged:
		_add(0, ["", "%s is damaged: %s" % [p.file_of(path).trim_prefix(p.folder + "/"), p.damaged[path]]])
	var lost := Checker.unreached(p)
	var parts := [RoomBook.problems(p), lost, Checker.keys(p, lost), Checker.overworld(p)]
	for g in parts.size():
		for e: Array in parts[g]:
			_add(g, e)
	if not p.changed.is_connected(_changed):
		p.changed.connect(_changed)
	_check = Checker.new(p)
	set_process(true)
	_go_on()


func _add(g: int, e: Array) -> void:
	_found[g].append(e)
	var text: String = e[1].trim_prefix(GROUPS[g] + " ")
	_lists[g].add_item("%s: %s" % [e[0], text] if e[0] != "" else text)
	_lists[g].visible = true
	_heads[g].visible = true


func _process(_delta: float) -> void:
	if _check == null:
		set_process(false)
	else:
		_go_on()


func _go_on() -> void:
	_check.go_on(SLICE)
	for i in range(_found[STUCK].size(), _check.found.size()):
		_add(STUCK, _check.found[i])
	if not _check.done():
		_say("Checking room %d of %d. Esc stops it." % [_check.at + 1, _check.changed.size()])
		return
	var n := 0
	for list: Array in _found:
		n += list.size()
	var said := "%d problem%s." % [n, "" if n == 1 else "s"] if n > 0 else ""
	if n == 0:
		for g in GROUPS.size():
			_lists[g].visible = g == 0
			_heads[g].visible = false
		_list.add_item("Nothing is wrong.")
	var out := _check.left_out
	if not out.is_empty():
		said += " Whether Link may get stuck is not known in %d changed room%s (lifts, things that move, bushes that burn, or no place to stand at its doors): %s%s." % [
			out.size(), "" if out.size() == 1 else "s", ", ".join(out.slice(0, NAMED)), "" if out.size() <= NAMED else " and %d more" % (out.size() - NAMED)]
	_say(said.strip_edges())
	_check = null


func _say(text: String) -> void:
	_news.text = text
	_news.visible = text != ""


## Another tab, a page in place of the rooms, or Esc: the list keeps what was found so far.
func _stop() -> void:
	if _check != null:
		_say("Stopped at room %d of %d: the others were not checked for places where Link may get stuck." % [_check.at + 1, _check.changed.size()])
		_check = null


func _changed(_paths: Array) -> void:
	if _check != null or _news.visible or _list.item_count > 0:
		_check = null
		_spot = []
		_say("The adventure has changed, so this list is out of date.")


func _unhandled_key_input(ev: InputEvent) -> void:
	if _check != null and ev.pressed and ev.keycode == KEY_ESCAPE:
		_stop()
		get_viewport().set_input_as_handled()


## A click on a line: its room, and the place in it if it is about one, or the overworld
func _open(i: int, g: int) -> void:
	for l in _lists:
		if l != _lists[g]:
			l.deselect_all()
	var e: Array = _found[g][i] if i < _found[g].size() else [""]
	_spot = []
	if e.size() > 2 and e[2] is Dictionary and ed.pages.has("overworld"):
		ed.pages.overworld.show_problem(e[2])
		return
	if e[0] == "":
		return
	ed.open_room(e[0])
	if e.size() > 2 and view.room == e[0]:
		_spot = [e[0], e[2]]
		view.look_at_px(_box_of(e[2]).get_center())
	view.over.queue_redraw()


## Link's body at a place
static func _box_of(place: Vector2i) -> Rect2:
	return Rect2(JumpReach.body(place), Vector2(16, 32))


func _draw_spot(_v: RoomView) -> void:
	if not _spot.is_empty() and view.room == _spot[0]:
		view.over.draw_rect(view._box_of(_box_of(_spot[1]).grow(4)), Color(1, 0.35, 0.3), false, 2.0)
