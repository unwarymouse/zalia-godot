extends RefCounted
## Play, "What Link has in a test...": what he has when the game is started "From here", and what becomes of him when he
## dies. For all adventures; no part of any, so it cannot be undone and is not saved with one. The game's side of it is
## core/trial_start.gd.

const NUMBERS := [["attack", "Attack level", 1, 9, 1], ["magic", "Magic level", 1, 9, 1], ["life", "Life level", 1, 9, 1],
	["hearts", "Heart containers", 1, 9, 3], ["bottles", "Magic containers", 1, 9, 3], ["lives", "Lives", 1, 99, 3],
	["keys", "Keys of the palace", 0, 9, 0]]

var ed: Editor
var file := SaveGame.dir + "editor_trial.json" # user:// in the editor; a test has a folder of its own
var now := {}                                  # on, god, back; the NUMBERS; items, spells, skills: lists of names
var window := AcceptDialog.new()
var _box := VBoxContainer.new()
var _bits := {}                                # name of an item -> its bit


func _init(editor: Editor) -> void:
	ed = editor
	window.title = "What Link has in a test"
	window.add_child(_box)
	window.visibility_changed.connect(func() -> void:
		if not window.visible:
			for s: SpinBox in _box.find_children("*", "SpinBox", true, false):
				s.apply())                     # typed, but without Enter
	ed.add_child(window)
	var all = ed.p.data("res://data/items.json")
	for i in all.values() if all is Dictionary else []:
		if i is Dictionary and i.get("bit") is float and int(i.bit) > 0 and int(i.bit) < 1 << 31:
			_bits[str(i.get("type")).trim_prefix("_")] = int(i.bit)
	read()
	ed.trial_args.append(args)
	ed.menu.add("Play", [["What Link has in a test...", open, "", {"on": func() -> bool: return now.on}]])


# ------------------------------------------------------------------ the file
func read() -> void:
	var json := JSON.new()                     # says nothing of a broken file, unlike JSON.parse_string
	var d := {}
	if FileAccess.file_exists(file) and json.parse(FileAccess.get_file_as_string(file)) == OK and json.data is Dictionary:
		d = json.data
	now = {}
	for k in ["on", "god", "back"]:
		now[k] = d.get(k) is bool and d[k]
	for e: Array in NUMBERS:
		now[e[0]] = clampi(int(d[e[0]]), e[2], e[3]) if d.get(e[0]) is float else e[4]
	for e: Array in [["items", _bits.keys()], ["spells", Balance.SPELLS], ["skills", Balance.SKILLS]]:
		now[e[0]] = d[e[0]].filter(func(n: Variant) -> bool: return n in e[1]) if d.get(e[0]) is Array else []


func keep() -> void:
	if not ModProject.write(ProjectSettings.globalize_path(file), JSON.stringify(now, " ")):
		ed.say("What Link has in a test could not be written to %s." % file)


func _set_to(v: Variant, k: String) -> void:
	now[k] = v
	keep()


# ------------------------------------------------------------------ the start
func args() -> PackedStringArray:
	if not now.on:
		return []
	var words: PackedStringArray = []
	for e: Array in NUMBERS:
		if e[0] != "keys":
			words.append("%s:%d" % [e[0], now[e[0]]])
	for e: Array in [["spells", Balance.SPELLS], ["skills", Balance.SKILLS]]:
		var bits := 0
		for i in e[1].size():
			if e[1][i] in now[e[0]]:
				bits |= 1 << i
		words.append("%s:%d" % [e[0], bits])
	var out: PackedStringArray = ["--link=" + ",".join(words)]
	if not now.items.is_empty():
		# the game takes the last --items=, and that of "With all items" stands before this one
		var items: int = Editor.ALL_ITEMS if ed._top.items.button_pressed else 0
		for n: String in now.items:
			items |= _bits[n]
		out.append("--items=%d" % items)
	if now.keys > 0:
		out.append("--keys=%d" % now.keys)
	for k in ["god", "back"]:
		if now[k]:
			out.append("--" + k)
	return out


# ------------------------------------------------------------------ the window
func open() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	_check(_box, "Use this for \"From here\" (off: Link has what a new game of the adventure gives him)", now.on, _set_to.bind("on"))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 12)
	_box.add_child(g)
	for e: Array in NUMBERS:
		g.add_child(ed.label(e[1]))
		g.add_child(ed.number(e[2], e[3], now[e[0]], func(v: float) -> void: _set_to(int(v), e[0])))
	_check(_box, "Cannot be hurt (but he still dies in water and lava)", now.god, _set_to.bind("god"))
	_check(_box, "Goes on where he died, as long as he has lives", now.back, _set_to.bind("back"))
	for e: Array in [["skills", "Sword", Balance.SKILLS], ["spells", "Spells", Balance.SPELLS], ["items", "Items", _bits.keys()]]:
		_box.add_child(ed.heading(e[1]))
		var flow := HFlowContainer.new()
		flow.custom_minimum_size.x = 720
		_box.add_child(flow)
		for n: String in e[2]:
			var title: String = ValuesPage._item_name(n) if e[0] == "items" else ValuesPage.SKILLS.get(n, n.capitalize())
			_check(flow, title, n in now[e[0]], _with.bind(e[0], n))
	window.reset_size()
	window.popup_centered()


func _with(on: bool, what: String, n: String) -> void:
	now[what].erase(n)
	if on:
		now[what].append(n)
	keep()


func _check(box: Control, text: String, on: bool, then: Callable) -> void:
	var c := CheckBox.new()
	c.text = text
	c.button_pressed = on
	c.toggled.connect(then)
	box.add_child(c)
