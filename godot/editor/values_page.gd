class_name ValuesPage
extends VBoxContainer
## The numbers of the game, in place of the room: Link's levels and what he starts with, enemies, damage, magic,
## items. Everything goes into data/balance.json and data/combat.json of the mod. Green = not as in the original.
## The last page is VariantsPage, with a table of its own.

const BALANCE := Balance.FILE
const COMBAT := "res://data/combat.json"
const VALUES := "res://data/entity_values.json"
const LEVELS := {"attack": "Attack", "magic": "Magic", "life": "Life"}
const START := [["attack", "Attack level", 1, 9], ["magic", "Magic level", 1, 9], ["life", "Life level", 1, 9],
	["hearts", "Heart containers", 1, 9], ["bottles", "Magic containers", 1, 9], ["lives", "Lives", 1, 99], ["xp", "Experience", 0, 9999]]
const SKILLS := {"DOWN": "Downward stab", "UP": "Upward stab"}
const DRAINS := ["weak", "middle", "strong"]
const THUNDER := ["Nothing", "Kills it", "Takes 50", "Takes 2"]
const DROPS := ["Nothing", "Something small", "Something large"]
## What is not placed by hand but comes from others
const MORE := {"Bago01": "Bago Bago", "Balshot01": "Ball of a cannon", "Rebonack01B": "Rebonack without his horse", "HelmetheadHead01": "Head of Helmethead",
	"FaBlA": "Falling block", "Axe": "Axe", "Bolo": "Bolo", "Boomerang": "Boomerang", "Bullet1": "Small bullet", "Bullet2": "Large bullet", "Drop": "Drop of water", "Fireball1": "Fireball",
	"Fireball2": "Large fireball", "Flame1": "Flame", "Flame2": "Large flame", "Mace1": "Mace", "Mace2": "Small mace", "RisingBubble": "Rising bubble", "Rock1": "Rock from above",
	"Rock2": "Spat rock", "Rock3": "Dropped rock", "SoundWave": "Wave of a wizard", "Spear": "Spear", "SpikeBall1": "Ball of energy", "SwordBeam": "Beam of a sword"}
const ALWAYS := "As usual"

var ed: Editor
var tabs := TabContainer.new()
var variants: VariantsPage
var cells := []                                # [control, path, keys]: numbers of the tables
var checks := []                               # [check box, list in "start", name]
var orig := {}                                 # entity_values.json
var objs: Array = []                           # shown in the list of enemies
var obj := ""
var _find := LineEdit.new()
var _list := ItemList.new()
var _what := Label.new()
var _table := GridContainer.new()
var _shown = null


func _init(editor: Editor) -> void:
	ed = editor
	orig = JSON.parse_string(ModFiles.read(VALUES))
	size_flags_vertical = SIZE_EXPAND_FILL
	var top := HBoxContainer.new()
	add_child(top)
	top.add_child(ed.button("Back to the room", ed.close_values, "Esc"))
	top.add_child(ed.button("All on this page as in the original", _reset))
	var hint := ed.label("Green: changed by you. The original's number appears when the mouse rests on a field.")
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	top.add_child(hint)
	tabs.size_flags_vertical = SIZE_EXPAND_FILL
	tabs.tab_focus_mode = FOCUS_NONE
	add_child(tabs)
	_link(_page("Link"))
	_enemies(_page("Enemies", false))
	_damage(_page("Damage"))
	_magic(_page("Magic"))
	_items(_page("Items"))
	variants = VariantsPage.new(ed, self)
	_page("Enemy variants", false).add_child(variants)


func _page(title: String, scrolls := true) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = SIZE_EXPAND_FILL
	box.size_flags_vertical = SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	var outer: Control = box
	if scrolls:
		outer = ScrollContainer.new()
		outer.add_child(box)
	outer.name = title
	tabs.add_child(outer)
	return box


func _note(box: Control, text: String) -> void:
	var l := ed.label(text)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	box.add_child(l)


func _grid(box: Control, head: Array) -> GridContainer:
	var g := GridContainer.new()
	g.columns = head.size()
	g.add_theme_constant_override("h_separation", 10)
	box.add_child(g)
	if head.any(func(h: String) -> bool: return h != ""):
		for h: String in head:
			g.add_child(ed.label(h))
	return g


## A number of a table: `keys` in the file `path`, whose built-in value is the original's
func _cell(path: String, keys: Array, least: int, most: int) -> SpinBox:
	var s: SpinBox = ed.number(least, most, least, func(v: float) -> void: _change(path, keys, int(v)))
	s.custom_minimum_size.x = 84
	s.size_flags_horizontal = SIZE_SHRINK_BEGIN
	cells.append([s, path, keys])
	return s


## A file written by hand can have a list that is too short, or something else where a number or a list belongs: for
## that the original's is shown, as the game takes it.
func _now(path: String, keys: Array) -> Variant:
	var was = ed.p.own_at(path, keys)
	var now = ed.p.at(path, keys)
	return now if typeof(now) == typeof(was) else was


## The new value, and what was missing or wrong on the way to it, as one step for undo
func _change(path: String, keys: Array, value: Variant) -> void:
	ed.p.begin("")
	for i in keys.size():
		var at := keys.slice(0, i)
		var part = _now(path, at)
		if part is Array:
			var was: Array = ed.p.own_at(path, at)
			part = part.duplicate()
			for n in was.size():
				if n >= part.size():
					part.append(was[n])
				elif typeof(part[n]) != typeof(was[n]):
					part[n] = was[n]
		ed.p.put(path, at, part)
	ed.p.put(path, keys, value)
	ed.p.commit()


# ------------------------------------------------------------------ Link
func _link(box: VBoxContainer) -> void:
	box.add_child(ed.heading("Experience for the next level"))
	var g := _grid(box, ["", "Attack", "Magic", "Life", "Damage of the sword at this level"])
	for i in 9:
		g.add_child(ed.label("At level %d" % (i + 1) if i < 8 else "At level 9 (gives a life)"))
		for s: String in LEVELS:
			g.add_child(_cell(BALANCE, ["levels", s, i], 1, 9999))
		g.add_child(_cell(COMBAT, ["attack_damage", i + 1], 0, 960))
	_note(box, "What the life level takes off the damage is on the page Damage, what the magic level takes off the spells on the page Magic.")
	box.add_child(ed.heading("What Link has when a new game begins"))
	g = _grid(box, ["", ""])
	for e: Array in START:
		g.add_child(ed.label(e[1]))
		g.add_child(_cell(BALANCE, ["start", e[0]], e[2], e[3]))
	var items := {}
	var all = ed.p.data("res://data/items.json")
	for i in all.values() if all is Dictionary else []:
		if i is Dictionary and i.get("bit") is float and int(i.bit) > 0 and int(i.bit) < 1 << 31:
			var t := str(i.get("type")).trim_prefix("_")
			items[t] = _item_name(t)
	var spells := {}
	for s: String in Balance.SPELLS:
		spells[s] = s.capitalize()
	for e: Array in [["skills", "Sword", SKILLS], ["spells", "Spells", spells], ["items", "Items", items]]:
		box.add_child(ed.label(e[1]))
		var flow := HFlowContainer.new()
		box.add_child(flow)
		for n: String in e[2]:
			var c := CheckBox.new()
			c.text = e[2][n]
			c.focus_mode = FOCUS_NONE
			c.toggled.connect(_start_with.bind(e[0], n))
			flow.add_child(c)
			checks.append([c, e[0], n])


## The name that the list of entities has for it
static func _item_name(type: String) -> String:
	var all: Dictionary = JSON.parse_string(ModFiles.read("res://data/items.json"))
	for o: String in all:
		if all[o].type == "_" + type and EntityBook.kinds.has(o):
			return EntityBook.kinds[o].name
	return type.capitalize()


func _names(what: String) -> Array:
	return _now(BALANCE, ["start", what]).filter(func(n: Variant) -> bool: return n is String)


func _start_with(on: bool, what: String, n: String) -> void:
	var list := _names(what)
	list.erase(n)
	if on:
		list.append(n)
	list.sort()
	_change(BALANCE, ["start", what], list)


# ------------------------------------------------------------------ damage, magic, items
func _damage(box: VBoxContainer) -> void:
	_note(box, "What Link loses when something of this strength hits him. A heart container holds 32. The shield spell or the ring takes off a half, both together leave a third. How strong an enemy is stands on the page Enemies.")
	var g := _grid(box, ["Strength"] + range(1, 10).map(func(l: int) -> String: return "Life level %d" % l))
	for a in range(1, 11):
		g.add_child(ed.label(str(a)))
		for l in 9:
			g.add_child(_cell(COMBAT, ["enemy_damage", a, l], 0, 288))


func _magic(box: VBoxContainer) -> void:
	_note(box, "What a spell costs. A magic container holds 32, so Link can have 288 at most.")
	var g := _grid(box, ["Spell"] + range(1, 10).map(func(l: int) -> String: return "Magic level %d" % l))
	for s: String in Balance.SPELLS:
		g.add_child(ed.label(s.capitalize()))
		for l in 9:
			g.add_child(_cell(BALANCE, ["spells", s, l], 0, 288))


func _items(box: VBoxContainer) -> void:
	box.add_child(ed.heading("Experience in a bag"))
	var g := _grid(box, ["", ""])
	for i in 10:
		g.add_child(ed.label("Bag, version %d" % (i + 1)))
		g.add_child(_cell(BALANCE, ["bags", i], 0, 9999))
	box.add_child(ed.heading("Magic containers that a jar fills (0 = all)"))
	g = _grid(box, ["", ""])
	for i in 4:
		g.add_child(ed.label("Jar, version %d" % (i + 1)))
		g.add_child(_cell(BALANCE, ["jars", i], 0, 9))
	box.add_child(ed.heading("Experience lost by the touch of an enemy that drains it"))
	g = _grid(box, ["", ""])
	for i in 3:
		g.add_child(ed.label("A %s one" % DRAINS[i]))
		g.add_child(_cell(BALANCE, ["drain", i], 0, 9999))


# ------------------------------------------------------------------ enemies, traps, shots
func _enemies(box: VBoxContainer) -> void:
	var split := HSplitContainer.new()
	split.size_flags_vertical = SIZE_EXPAND_FILL
	box.add_child(split)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 280
	split.add_child(left)
	_find.placeholder_text = "Search"
	_find.clear_button_enabled = true
	_find.text_changed.connect(func(_t: String) -> void: _fill())
	left.add_child(_find)
	_list.size_flags_vertical = SIZE_EXPAND_FILL
	_list.focus_mode = FOCUS_NONE
	_list.fixed_icon_size = Vector2i(32, 32)
	_list.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_list.resized.connect(_list.ensure_current_is_visible)
	_list.item_selected.connect(func(i: int) -> void: show_obj(objs[i]))
	left.add_child(_list)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	split.add_child(right)
	right.add_child(_what)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_table.add_theme_constant_override("h_separation", 16)
	_table.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_table)
	right.add_child(scroll)
	_note(right, "These numbers count for every one of its kind in the whole adventure. Strength: the page Damage says how much it takes. Where the original has different numbers in different areas, yours count in all of them.")
	_fill()


static func title(o: String) -> String:
	return EntityBook.kinds[o].name if EntityBook.kinds.has(o) else MORE.get(o, o)


## Those of its versions for which something can be set
func versions(o: String) -> Array:
	var out := orig.keys().filter(func(k: String) -> bool: return k.get_slice(":", 0) == o and not fields_of(o, orig[k]).is_empty()) \
		.map(func(k: String) -> String: return k.get_slice(":", 1))
	out.sort_custom(func(a: String, b: String) -> bool: return int(a) < int(b))
	return out


## What can be set for it, in the order of the rows
func fields(o: String, ver: String) -> Array:
	return fields_of(o, orig["%s:%s" % [o, ver]])


static func fields_of(o: String, v: Dictionary) -> Array:
	return _fields_of(o, v).filter(func(f: String) -> bool: return not f in Balance.NO_EFFECT.get(o, []))


static func _fields_of(o: String, v: Dictionary) -> Array:
	if v.get("shot", false):
		return ["attack"]
	var group: String = EntityBook.kinds.get(o, {}).get("group", "Enemies")
	if not group in ["Enemies", "Bosses", "Enemy sources"] and not o.begins_with("Kakusu"):
		return ["attack"]
	if o == "Tyell":
		return ["attack"]
	var out := ["hp", "xp", "attack"]
	if o == "Ganon1":                          # he is not beaten by taking his health
		out.erase("hp")
	if o == "Ganon2" or v.attack.is_empty():   # what he does is not in the table of damage
		out.erase("attack")
	if v.get("boss", false):
		if v.xp == [0.0]:                      # nobody is paid for these: the story goes on
			out.erase("xp")
	elif not o.begins_with("Kakusu"):
		out.append_array(["drop", "sword", "beam", "fire", "thunder"])
		if v.colour != "":
			out.append("colour")
		if v.has("speed"):
			out.append("speed")
	return out


func _fill() -> void:
	_list.clear()
	objs.clear()
	var words := Array(_find.text.to_lower().split(" ", false))
	var all := {}
	for k: String in orig:
		var o := k.get_slice(":", 0)
		if versions(o).any(func(v: String) -> bool: return orig["%s:%s" % [o, v]].get("attack", []) != [0.0] or "hp" in fields(o, v)):
			all[o] = title(o)
	var names := all.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return all[a].naturalnocasecmp_to(all[b]) < 0)
	for o: String in names:
		if words.all(func(w: String) -> bool: return w in (all[o] + " " + o).to_lower()):
			objs.append(o)
			_list.add_item(all[o], EntityBook.icon(o) if EntityBook.kinds.has(o) else null)
			_list.set_item_tooltip(-1, o)
			if o == obj:
				_list.select(_list.item_count - 1)
	_marks()


func _marks() -> void:
	for i in objs.size():
		_list.set_item_custom_fg_color(i, Editor.MINE if not _of(objs[i]).is_empty() else Editor.PLAIN)


func show_obj(o: String) -> void:
	obj = o
	_shown = null
	var i := objs.find(o)
	if i >= 0:
		_list.select(i)
		_list.ensure_current_is_visible.call_deferred()
	refresh()


## The original's: [the number to begin with, how it is told]
func original(o: String, ver: String, f: String) -> Array:
	var v: Dictionary = orig["%s:%s" % [o, ver]]
	match f:
		"hp", "xp", "attack":
			var l: Array = v.get(f, [0.0])
			return [int(l[0]), "%d" % l[0] if l.size() == 1 else " or ".join(l.map(func(n: float) -> String: return str(int(n)))) + ", by area"]
		"sword":
			var s := int(v.sword)
			return [s & 255 != 0, "yes" if s & 255 != 0 else ("only with the better sword" if s >> 8 & 255 != 0 else "no")]
		"beam", "fire":
			var on := int(v.proj) & (1 if f == "beam" else 2) != 0
			return [on, "yes" if on else "no"]
		"thunder":
			return [int(v.thunder), THUNDER[int(v.thunder)].to_lower()]
		"drop":
			return [int(v.drop), DROPS[int(v.drop)].to_lower()]
		"colour":
			return [v.colour, EntityPanel.COLORS[v.colour].to_lower()]
	return [int(v.get(f, 0)), str(int(v.get(f, 0)))]


const TITLES := {"hp": "Health", "xp": "Experience for it", "attack": "Strength", "drop": "Leaves behind", "sword": "The sword hurts it",
	"beam": "The beam hurts it", "fire": "Fire hurts it", "thunder": "Thunder", "colour": "Colour", "speed": "Speed (16 = 1 pixel a frame)"}


## What the adventure says about it by version
func _of(o: String) -> Dictionary:
	var all = ed.p.at(BALANCE, ["enemies", o])
	return all if all is Dictionary else {}


## One of its numbers in the adventure; null = nothing, or nothing that Balance.of can use
func _mine(o: String, ver: String, f: String) -> Variant:
	var d = _of(o).get(ver)
	var v = d.get(f) if d is Dictionary else null
	if f in ["sword", "beam", "fire"]:
		return v if v is bool else null
	if f == "colour":
		return v if v in Balance.COLOURS else null
	return v if v is float else null


func put(o: String, ver: String, f: String, v: Variant) -> void:
	var all := _of(o).duplicate(true)
	if not all.get(ver) is Dictionary:
		all[ver] = {}
	var was := original(o, ver, f)
	if v == null or not "," in was[1] and typeof(v) == typeof(was[0]) and v == was[0] and was[1] != "only with the better sword":
		all[ver].erase(f)
	else:
		all[ver][f] = v
	if all[ver].is_empty():
		all.erase(ver)
	_change(BALANCE, ["enemies", o], all if not all.is_empty() else ModProject.GONE)


func _build_table() -> void:
	for c in _table.get_children():
		_table.remove_child(c)
		c.queue_free()
	if obj == "":
		_what.text = "Choose an enemy, a trap or a shot."
		return
	_what.text = title(obj)
	var vers := versions(obj)
	_table.columns = vers.size() + 1
	_table.add_child(ed.label(""))
	for v: String in vers:
		_table.add_child(ed.heading(EntityBook.ver_title(obj, v) if vers.size() > 1 else ""))
	for f: String in TITLES:
		if not vers.any(func(v: String) -> bool: return f in fields(obj, v)):
			continue
		_table.add_child(ed.label(TITLES[f]))
		for v: String in vers:
			_table.add_child(_field(v, f) if f in fields(obj, v) else ed.label("-"))


func _field(ver: String, f: String) -> Control:
	var o := obj
	var now = _mine(o, ver, f)
	var was := original(o, ver, f)
	var box := HBoxContainer.new()
	var c: Control
	if f in ["hp", "xp", "attack", "speed"]:
		c = ed.number(Balance.LEAST.get(f, 0), Balance.MOST[f] if f != "attack" else 10, int(now) if now != null else was[0], func(v: float) -> void: put(o, ver, f, int(v)))
		c.custom_minimum_size.x = 84
	else:
		var list := [[null, ALWAYS + ": " + was[1]]]
		if f == "colour":
			for k: String in EntityPanel.COLORS:
				list.append([k, EntityPanel.COLORS[k]])
		elif f in ["thunder", "drop"]:
			var t: Array = THUNDER if f == "thunder" else DROPS
			for i in t.size():
				list.append([i, t[i]])
		else:
			list.append_array([[true, "Yes"], [false, "No"]])
		c = ed.options(list, int(now) if now is float else now, func(v: Variant) -> void: put(o, ver, f, v))
		c.custom_minimum_size.x = 150
	c.name = "%s_%s" % [f, ver]
	c.tooltip_text = "Original: " + was[1]
	box.add_child(c)
	if f in ["hp", "xp", "attack", "speed"]:
		var t := ed.label("(%s)" % was[1])
		t.add_theme_color_override("font_color", Color(1, 1, 1, 0.45))
		box.add_child(t)
	if now != null:
		_color(c, true)
		box.add_child(ed.button("x", func() -> void: put(o, ver, f, null), "As in the original"))
	return box


# ------------------------------------------------------------------ all pages
static func _color(c: Control, mine: bool) -> void:
	var at: Control = c.get_line_edit() if c is SpinBox else c
	for n in ["font_color", "font_uneditable_color", "font_pressed_color", "font_hover_color"]:
		if mine:
			at.add_theme_color_override(n, Editor.MINE)
		else:
			at.remove_theme_color_override(n)


func refresh() -> void:
	for e: Array in cells:
		var now := int(_now(e[1], e[2]))
		var was := int(ed.p.own_at(e[1], e[2], 0))
		e[0].set_value_no_signal(now)
		if not e[0].get_line_edit().has_focus():
			e[0].get_line_edit().text = str(now)
		e[0].tooltip_text = "Original: %d" % was
		e[0].get_line_edit().tooltip_text = e[0].tooltip_text
		_color(e[0], now != was)
	for e: Array in checks:
		var on: bool = e[2] in _names(e[1])
		e[0].set_pressed_no_signal(on)
		_color(e[0], on)
	var key = [obj, _of(obj).duplicate(true)]
	if _shown != key:
		_shown = key
		_build_table()
	_marks()
	variants.refresh()


## What is on the page that is open, back to the original: one step for undo
func _reset() -> void:
	ed._commit_line()
	ed.p.begin("As in the original")
	if tabs.current_tab == 5:
		variants.as_built_in()
	elif tabs.current_tab == 1:
		if obj != "":
			_change(BALANCE, ["enemies", obj], ModProject.GONE)
	else:
		var page := tabs.get_current_tab_control()
		for e: Array in cells:
			if page.is_ancestor_of(e[0]):
				_change(e[1], e[2], ed.p.own_at(e[1], e[2]))
		for e: Array in checks:
			if page.is_ancestor_of(e[0]):
				_change(BALANCE, ["start", e[1]], ed.p.own_at(BALANCE, ["start", e[1]]))
	ed.p.commit()
	refresh()
