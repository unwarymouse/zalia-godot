class_name EntityPanel
extends VBoxContainer
## Tab "Entities": the kinds with their pictures, and the settings of what is selected in the room.

const COLORS := {"ORG": "Orange", "RED": "Red", "BLU": "Blue", "PUR": "Purple"}
const WAYS := {1: "Right", 2: "Left", 4: "Down", 8: "Up"}
const WHEN := {"PRIO": "Always there", "PRXM": "Comes when it gets near", "CHALLENGE": "Comes with a fight"}
const STRONG := "strong"

var ed: Editor
var view: RoomView
var _find := LineEdit.new()
var _group := OptionButton.new()
var _list := ItemList.new()
var _objs: Array = []
var _what := Label.new()
var _box := GridContainer.new()
var _belongs := Label.new()                    # what belongs to it, and what it lacks (Partners)
var _choose: Button                            # ... and the way to choose it in the room
var _shown := []                               # what the settings were last built for


func _init(editor: Editor, room_view: RoomView) -> void:
	ed = editor
	view = room_view
	name = "Entities"
	EntityBook.load_all()
	var row := HBoxContainer.new()
	add_child(row)
	_find.placeholder_text = "Search"
	_find.clear_button_enabled = true
	_find.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_find.text_changed.connect(func(_t: String) -> void: _fill())
	row.add_child(_find)
	_group.focus_mode = FOCUS_NONE
	_group.add_item("All")
	for g in EntityBook.groups():
		_group.add_item(g)
	_group.item_selected.connect(func(_i: int) -> void: _fill())
	row.add_child(_group)
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.size_flags_stretch_ratio = 1.2
	_list.focus_mode = FOCUS_NONE
	_list.fixed_icon_size = Vector2i(40, 40)
	_list.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_list.item_selected.connect(_place)
	_list.tooltip_text = "Click a kind, then click in the room. With Shift you can put down several."
	add_child(_list)
	_what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_what)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_box.columns = 2
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_box)
	_belongs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_belongs)
	_choose = ed.button("", func() -> void: ed.more.partners.choose())
	add_child(_choose)
	_fill()


func _fill() -> void:
	_list.clear()
	_objs.clear()
	var words := Array(_find.text.to_lower().split(" ", false))
	var g := _group.get_item_text(_group.selected) if _group.selected > 0 else ""
	for o: String in EntityBook.kinds:
		var k: Dictionary = EntityBook.kinds[o]
		var t := ("%s %s %s" % [k.name, o, k.group]).to_lower()
		if (g == "" or k.group == g) and words.all(func(w: String) -> bool: return w in t):
			_objs.append(o)
			_list.add_item(k.name, EntityBook.icon(o))
			_list.set_item_tooltip(-1, "%s (%s)" % [k.group, o])


func _place(i: int) -> void:
	view.placing = _objs[i]
	view.sel.clear()
	view.grab_focus()
	refresh()


# ------------------------------------------------------------------ settings
static func _always(obj: String) -> String:
	return "\n" + EntityBook.ALWAYS[obj] if EntityBook.ALWAYS.has(obj) else ""


func refresh() -> void:
	view.over.queue_redraw()                   # what is said here is drawn there
	if view.placing == "":
		_list.deselect_all()
	var rows := RoomBook.rows(view.p, view.room) if view.room != "" else []
	var one: Dictionary = rows[view.sel[0]] if view.sel.size() == 1 and view.sel[0] < rows.size() else {}
	if view.placing != "":
		_what.text = "Click in the room to put down: %s. Esc stops." % EntityBook.title(view.placing) + _always(view.placing)
	elif view.sel.size() > 1:
		_what.text = "%d selected" % view.sel.size()
	elif one.is_empty():
		_what.text = "%d entities in this room. Click one to change it." % rows.size()
	else:
		_what.text = EntityBook.title(str(one.get("obj", ""))) + _always(str(one.get("obj", "")))
	_partners(one)
	var key := [view.room, view.sel.duplicate(), one.duplicate(true), view.placing, VariantBook.all(view.p).duplicate(true) if not one.is_empty() else {},
		[TextBook.entry(view.p, one.get("dialogue")).duplicate(), TextBook.row_fault(view.p, view.room, one)] if one.has("dialogue") else [], _can_be_strong()]
	if key == _shown:
		return
	_shown = key
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	if one.is_empty() or view.placing != "":
		return
	_settings(one)


## Below the settings: what belongs to it. Orange when something is missing
func _partners(one: Dictionary) -> void:
	var found := {}
	if ed.more.has("partners"):
		found = ed.more.partners.belongs()
	elif not one.is_empty() and view.placing == "":
		found = Partners.of(view.p, view.room, view.sel[0])
	_belongs.text = found.get("text", "")
	_belongs.visible = _belongs.text != ""
	if found.get("lacks", false):
		_belongs.add_theme_color_override("font_color", Color(1, 0.7, 0.4))
	else:
		_belongs.remove_theme_color_override("font_color")
	var obj := str(one.get("obj", "")) if view.placing == "" else ""
	_choose.visible = ed.more.has("partners") and obj in [Partners.REFRESHER, EntityBook.SMASHER]
	_choose.text = "Choose the block..." if obj == Partners.REFRESHER else "Choose the place..."
	_choose.disabled = obj == Partners.REFRESHER and Partners.all(RoomBook.rows(view.p, view.room), Partners.BLOCK).is_empty()


func _add(label: String, c: Control) -> void:
	_box.add_child(ed.label(label))
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_child(c)


func _put(row: Dictionary) -> void:
	if view.sel.size() != 1:
		return
	var rows := RoomBook.rows(view.p, view.room).duplicate()
	if rows[view.sel[0]] == row:
		return
	rows[view.sel[0]] = row
	view._put_rows("Setting", rows)


func _now() -> Dictionary:
	return RoomBook.rows(view.p, view.room)[view.sel[0]]


## Only a room for encounters is ever entered in a strong one, and there the game asks every entity, whatever its kind
## (main.gd _populate_spawns).
func _can_be_strong() -> bool:
	return RoomBook.number(view.p.at(RoomBook.ROOMS, ["rooms", view.room], {}), "encounter") != 0


func _settings(row: Dictionary) -> void:
	var obj := str(row.get("obj", ""))
	var k: Dictionary = EntityBook.kinds.get(obj, {})
	var ver := str(RoomBook.number(row, "ver", 1))
	var vers: Array = k.get("vers", [ver])
	var other := VariantBook.entry(view.p, row.get("variant"))
	if not other.is_empty():                   # a variant is one of a certain version
		_add("Version", ed.label("%s, as the variant has it" % EntityBook.ver_title(obj, ver)))
	elif vers.size() > 1 or not ver in vers:
		var list := vers.map(func(v: String) -> Array: return [v, EntityBook.ver_title(obj, v)])
		_add("Version", ed.options(list, ver, func(v: Variant) -> void:
			var r := _now().duplicate(true)
			r.ver = int(v)
			_put(r)))
	if VariantBook.can(obj) or row.has("variant"):
		_variant(row, obj)
	for axis in ["x", "y"]:
		_add("Left edge" if axis == "x" else "Upper edge", ed.number(-512, 4096, int(EntityBook.place(row)[axis]), func(v: float) -> void:
			var to := EntityBook.place(_now())
			to[axis] = v
			_put(EntityBook.moved(_now(), to))))
	var when: String = row.get("trigger", "PRIO")
	_add("When", ed.options(WHEN.keys().map(func(t: String) -> Array: return [t, WHEN[t]]), when, func(v: Variant) -> void:
		var r := _now().duplicate(true)
		r.trigger = v
		_put(r)))
	var fields: Array = k.get("sets", {}).keys()
	if _can_be_strong() and not STRONG in fields:
		fields.append(STRONG)
	elif not _can_be_strong():
		fields.erase(STRONG)
	for f in row:                              # what is set can always be taken away
		if EntityBook.fields.has(f) and not f in fields:
			fields.append(f)
	for f: String in fields:
		if f == Partners.TARGET and ed.more.has("partners"):
			continue                           # a place in the list says nothing: the button below is for that
		if not f in k.get("hide", []) and not (f == "pal" and other.has("pal")):
			_field(row, k, f)
	for m: String in k.get("marks", []):
		_extra(row, m)
	if not ed.values.versions(obj).is_empty():
		_add("Health, damage ...", ed.button("Values of all of this kind", ed.open_values.bind(1, obj)))


## Which variant of its kind it is, and the way to the page where they are made
func _variant(row: Dictionary, obj: String) -> void:
	var now = row.get("variant")
	var list := [[null, "None"]]
	for id: String in VariantBook.of_kind(view.p, obj):
		list.append([id, VariantBook.title(view.p, id)])
	if now != null and not list.any(func(e: Array) -> bool: return typeof(e[0]) == typeof(now) and e[0] == now):
		list.append([now, "%s (does not fit)" % [now]])
	var line := HBoxContainer.new()
	var o: OptionButton = ed.options(list, now, func(v: Variant) -> void: _put(VariantBook.with(view.p, _now(), v)))
	o.name = "variant"
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.clip_text = true
	line.add_child(o)
	line.add_child(ed.button("...", ed.open_values.bind(5, now if now is String else ""), "The page \"Enemy variants\""))
	_add("Variant", line)


func _field(row: Dictionary, k: Dictionary, f: String) -> void:
	var title: String = EntityBook.fields[f][0]
	var how: String = EntityBook.fields[f][2]
	var known: Array = k.get("sets", {}).get(f, [])
	var set_it := func(v: Variant) -> void: _put(EntityBook.with(_now(), f, v))
	var value = row.get(f)
	if how == "flag" or known.any(func(v: Variant) -> bool: return v is bool):
		var c := CheckBox.new()
		c.button_pressed = value != null and value is bool and value
		c.toggled.connect(func(on: bool) -> void: set_it.call(true if on else null))
		_add(title, c)
	elif f == "dialogue":
		var b := ed.button(_text(value), func() -> void:
			var all := []
			var d: Dictionary = view.p.data("res://data/dialogue.json")
			for id: String in d:
				all.append([id, "%s   %s" % [id, TextBook.words(d[id])]])
			ed.chooser.ask("What this person says", all, set_it, value))
		b.clip_text = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text = "Text %s" % str(value)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var line := HBoxContainer.new()
		line.add_child(b)
		if ed.more.has("texts") and not TextBook.entry(view.p, value).is_empty():
			line.add_child(ed.button("Edit...", func() -> void: ed.more.texts.open(str(value)), "The page \"Texts\""))
		_add(title, line)
		var fault := TextBook.row_fault(view.p, view.room, row)
		if fault != "":
			var l: Label = ed.label(fault)
			l.name = "text_fault"
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.add_theme_color_override("font_color", Color(1, 0.7, 0.4))
			_add("", l)
	elif f == "dir" and known.all(func(v: Variant) -> bool: return absi(int(v)) == 1):
		_add(title, ed.options([[null, "As usual"], [1, "Right"], [-1, "Left"]], int(value) if value != null else null, set_it))
	elif f == "dir":
		var list := []
		for w in WAYS:
			list.append([w, WAYS[w]])
		for v in known + ([value] if value != null else []):
			if not list.any(func(e: Array) -> bool: return e[0] == int(v)):
				list.append([int(v), " or ".join(WAYS.keys().filter(func(w: int) -> bool: return int(v) & w).map(func(w: int) -> String: return WAYS[w].to_lower()))])
		_add(title, ed.options(list, int(value) if value != null else null, set_it))
	elif f == "pal" or known.size() > 0 and known.all(func(v: Variant) -> bool: return v is String) and f in ["sprite", "exit_data", "sequence", "path"]:
		var list := [] if EntityBook.needs(str(row.get("obj", "")), f) or f == "sprite" else [[null, "As usual"]]
		var all := known.duplicate()
		if f == "path":                        # the same ways, but from where it is
			var ways := {}
			for v in known:
				ways[EntityBook.with(row, f, v).path] = true
			all = ways.keys()
		if f == "pal" and all.all(func(v: Variant) -> bool: return COLORS.has(v)):
			all = COLORS.keys()
		if value != null and not value in all:
			all.append(value)
		for v in all:
			list.append([v, COLORS.get(v, str(v) if str(v) != "" else "None")])
		_add(title, ed.options(list, value, set_it))
	elif value is Dictionary or known.any(func(v: Variant) -> bool: return v is Dictionary):
		_add(title, ed.line(JSON.stringify(ModProject._whole(value)) if value != null else "", func(t: String) -> void:
			var v = ModProject._parse(t)
			if t == "" or v is Dictionary:
				set_it.call(v)
			else:
				ed.say("Not understood: %s" % t)))
	elif how == "s" or value is String or known.any(func(v: Variant) -> bool: return v is String):
		_add(title, ed.line(str(value) if value != null else "", func(t: String) -> void: set_it.call(t if t != "" else null)))
	else:
		_number(title, value, set_it, EntityBook.needs(str(row.get("obj", "")), f))


func _extra(row: Dictionary, m: String) -> void:
	var set_it := func(v: Variant) -> void: _put(EntityBook.with_extra(_now(), m, v))
	var value = EntityBook.extra(row, m)
	if EntityBook.marks[m][1] == "flag":
		var c := CheckBox.new()
		c.button_pressed = value != null
		c.toggled.connect(func(on: bool) -> void: set_it.call(true if on else null))
		_add(EntityBook.marks[m][0], c)
	else:
		_number(EntityBook.marks[m][0], value, set_it)


## A number that can also be left out: then the game takes its own
func _number(title: String, value: Variant, set_it: Callable, always := false) -> void:
	var row := HBoxContainer.new()
	var n: SpinBox = ed.number(-32768, 65535, int(value) if value != null else 0, func(v: float) -> void: set_it.call(int(v)))
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.editable = value != null
	if not always:
		var c := CheckBox.new()
		c.button_pressed = value != null
		c.tooltip_text = "Off: as the game has it"
		c.toggled.connect(func(on: bool) -> void: set_it.call(int(n.value) if on else null))
		row.add_child(c)
	row.add_child(n)
	_add(title, row)


func _text(id: Variant) -> String:
	var e := TextBook.entry(view.p, id)
	return TextBook.words(e) if not e.is_empty() else ("(choose)" if id == null else "%s (not there)" % id)
