class_name VariantsPage
extends HSplitContainer
## Enemies made from others: another name, colour and numbers, and abilities. They go into data/variants.json of the
## mod. What an ability can have comes from EnemyVariant.WHEN and BLOCKS, so a new setting there is shown here as well.

const NUMBERS := {"hp": "Health", "xp": "Experience", "attack": "Strength", "speed": "Speed"}
const IN_TABLE := {"hp": "hp_idx", "xp": "xp_idx", "attack": "atk_lvl", "pal": "pal"}      # their names in combat.json
const TIMES := ["hp", "xp"]                    # these can also be so many times what its kind has: "hp_times"
## What the settings are called: "block.setting" or "moment.setting" -> [name, more about it]
const SAY := {
	"flash": ["Warning before it", "It flashes for so many frames first. 0 = no warning"],
	"rest": ["Rest after it", "So many frames before it can do this again"],
	"every.frames": ["Every ... frames", ""],
	"blocked.times": ["Blows it has to stop", "One after the other"],
	"link_jumps.within": ["Link nearer than", "In pixels: a tile has 8, the screen 480"],
	"link_between.from": ["Link farther than", "In pixels: a tile has 8, the screen 480"],
	"link_between.to": ["Link nearer than", "In pixels: a tile has 8, the screen 480"],
	"shoot.shot": ["Shot", "The plain shield does not stop fireballs, flames, axes, bolos and maces"],
	"shoot.count": ["How many", ""],
	"shoot.gap": ["Frames between them", ""],
	"shoot.height": ["Height", ""],
	"shoot.dir": ["Direction", ""],
	"shoot.strength": ["Strength", "0 = the shot's own. The page Damage says how much it takes"],
	"shoot.most": ["At most in the air", "It waits until one of its shots is gone"],
	"shoot.far": ["Link farther than", "In pixels: a tile has 8, the screen 480. 0 = always"],
	"burst.hspd": ["Speed sideways", "16 = 1 pixel a frame"],
	"burst.vspd": ["Speed upwards", "16 = 1 pixel a frame. 0 = it stays on the floor"],
	"burst.frames": ["Frames it takes", ""],
	"burst.dir": ["Direction", ""],
	"burst.strike": ["Then it strikes", "With its own attack"],
	"bring.what": ["Enemy", "Who comes"],
	"bring.ver": ["Version", ""],
	"bring.count": ["How many", ""],
	"bring.hp": ["Health", "0 = its own"],
	"bring.flame": ["A fire, for frames", "With a number here a fire comes instead of an enemy, and burns for so long"],
	"bring.strength": ["Strength of the fire", "0 = its own. The page Damage says how much it takes"],
	"armour.stand": ["Stab, standing", ""],
	"armour.crouch": ["Stab, ducking", ""],
	"armour.down": ["Stab downwards", ""],
	"armour.up": ["Stab upwards", ""],
	"mend.hp": ["Health for each", "Not above what it had at first"],
	"mend.within": ["Nearer than", "In pixels: a tile has 8, the screen 480"]}
const WORDS := {
	"shoot.height own": "As its own shots", "shoot.height head": "High", "shoot.height knee": "Low",
	"shoot.dir face": "Where it looks", "shoot.dir link": "Towards Link", "shoot.dir both": "To both sides", "shoot.dir down": "Down",
	"burst.dir link": "Towards Link", "burst.dir away": "Away from Link", "burst.dir over": "Over Link"}
const YES := {"armour": ["Hurts it", "Clanks"]}      # what is said beside a check mark
const LONGEST := 40                            # letters of a name that is typed here
const ABOUT := {"armour": "It holds always. The sword does nothing where there is a check mark, and hurts where there is none, past a shield too.", "bring": "They come where it stands."}

var ed: Editor
var values: ValuesPage
var id := ""                                   # the one that is shown
var ids: Array = []                            # those in the list
var _find := LineEdit.new()
var _list := ItemList.new()
var _delete: Button
var _copy: Button
var _head := VBoxContainer.new()
var _cards := VBoxContainer.new()
var _shown = null
var _listed = null


func _init(editor: Editor, page: ValuesPage) -> void:
	ed = editor
	values = page
	size_flags_vertical = SIZE_EXPAND_FILL
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 280
	add_child(left)
	_find.placeholder_text = "Search"
	_find.clear_button_enabled = true
	_find.text_changed.connect(func(_t: String) -> void: _fill())
	left.add_child(_find)
	_list.size_flags_vertical = SIZE_EXPAND_FILL
	_list.focus_mode = FOCUS_NONE
	_list.fixed_icon_size = Vector2i(32, 32)
	_list.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_list.resized.connect(_list.ensure_current_is_visible)
	_list.item_selected.connect(func(i: int) -> void: show_id(ids[i]))
	left.add_child(_list)
	var row := HBoxContainer.new()
	left.add_child(row)
	row.add_child(ed.button("New...", ask_new, "From an enemy of the game"))
	_copy = ed.button("Copy", copy, "One more like this, to change")
	_delete = ed.button("Delete", delete)
	row.add_child(_copy)
	row.add_child(_delete)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	add_child(right)
	_head.add_theme_constant_override("separation", 8)
	right.add_child(_head)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_cards.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(_cards)
	right.add_child(scroll)
	values._note(right, "60 frames are a second. An enemy does nothing of this while Link cannot see it.")


# ------------------------------------------------------------------ the list
func _fill() -> void:
	_list.clear()
	ids.clear()
	var words := Array(_find.text.to_lower().split(" ", false))
	for i: String in VariantBook.sorted(ed.p):
		var e := VariantBook.entry(ed.p, i)
		var kind := VariantBook.kind_of(e)
		var t := "%s %s %s" % [VariantBook.title(ed.p, i), i, EntityBook.title(kind)]
		if not words.all(func(w: String) -> bool: return w in t.to_lower()):
			continue
		ids.append(i)
		var look: Texture2D = null
		if EntityBook.kinds.has(kind):
			look = EntityBook.in_colour({"obj": kind, "ver": e.get("ver")}, str(e.get("pal", "")))
			look = look if look != null else EntityBook.icon(kind)
		_list.add_item(VariantBook.title(ed.p, i), look)
		_list.set_item_tooltip(-1, "%s, made from: %s" % [i, EntityBook.title(kind)])
		if mine(i):
			_list.set_item_custom_fg_color(-1, Editor.MINE)
		if i == id:
			_list.select(_list.item_count - 1)
			_list.ensure_current_is_visible.call_deferred()


## Is it the adventure's own, or changed by it?
func mine(i: String) -> bool:
	return VariantBook.entry(ed.p, i) != VariantBook.built_in(ed.p, i)


func show_id(i: String) -> void:
	if not VariantBook.entry(ed.p, i).is_empty():
		id = i
	if not i in ids:                           # the search line hides it
		_find.text = ""
		_fill()
	refresh()


func refresh() -> void:
	var all := VariantBook.all(ed.p)
	if not all.has(id):
		id = ids[0] if not ids.is_empty() and all.has(ids[0]) else (VariantBook.sorted(ed.p)[0] if not all.is_empty() else "")
	if _listed != all:
		_listed = all.duplicate(true)
		_fill()
	elif ids.has(id):
		_list.select(ids.find(id))
	var had := VariantBook.built_in(ed.p, id)
	_copy.disabled = id == ""
	_delete.disabled = id == "" or not had.is_empty() and not mine(id)
	_delete.text = "Delete" if had.is_empty() else "As it was"
	_delete.tooltip_text = "" if had.is_empty() else ("Back to what the game has" if mine(id) else "It belongs to the game: you can change it, but not delete it")
	var key := [id, all.get(id, {}), VariantBook.placed(ed.p, id), ed.p.at(Balance.FILE, ["enemies"])]
	if _shown != key:
		_shown = key.duplicate(true)
		_build()


# ------------------------------------------------------------------ new, copy, delete
func ask_new() -> void:
	var list := []
	for o: String in VariantBook.kinds():
		var vers := VariantBook.versions(ed.p, o, values.orig)
		for v: int in vers:
			list.append([[o, v], EntityBook.title(o) if vers.size() == 1 else "%s: %s" % [EntityBook.title(o), EntityBook.ver_title(o, str(v))]])
	ed.chooser.ask("From which enemy?", list, func(from: Array) -> void: make(from[0], from[1]))


func make(kind: String, ver: int) -> void:
	_add_new("My " + EntityBook.title(kind), {"kind": kind, "ver": ver})


func copy() -> void:
	var e := VariantBook.entry(ed.p, id).duplicate(true)
	for k: String in VariantBook.FOR_HARD:
		e.erase(k)
	var names := VariantBook.all(ed.p).keys().map(func(i: String) -> String: return VariantBook.title(ed.p, i))
	var n := 2
	var number := " 2"
	while VariantBook.title(ed.p, id).left(LONGEST - number.length()) + number in names:
		n += 1
		number = " %d" % n
	_add_new(VariantBook.title(ed.p, id).left(LONGEST - number.length()) + number, e)


func _add_new(name_of_it: String, e: Dictionary) -> void:
	var i := VariantBook.new_id(ed.p, name_of_it)
	var out := {"name": name_of_it}            # it stands first in the file
	out.merge(e)
	ed.p.put(VariantBook.FILE, [i], out)
	show_id(i)
	var n: LineEdit = _head.find_child("name", true, false)
	n.grab_focus()
	n.select_all()


## An own one goes away, also from the rooms: there its enemies are ordinary ones again. One of the game's is what it was.
func delete() -> void:
	if id == "":
		return
	if not VariantBook.built_in(ed.p, id).is_empty():
		as_built_in()
		return
	var there := VariantBook.placed(ed.p, id)
	var t := VariantBook.title(ed.p, id)
	ed.p.begin("Delete a variant")
	for at: Array in there:
		ed.p.put(RoomBook.ROOMS, at[1], VariantBook.with(ed.p, ed.p.at(RoomBook.ROOMS, at[1]), null))
	ed.p.put(VariantBook.FILE, [id], ModProject.GONE)
	ed.p.commit()
	ed.say("%s is deleted.%s" % [t, " In the rooms there are ordinary ones in its place: %d." % there.size() if not there.is_empty() else ""])


func as_built_in() -> void:
	var had := VariantBook.built_in(ed.p, id)
	if had.is_empty():
		if id != "":
			ed.say("%s is your own, the game has no other." % VariantBook.title(ed.p, id))
		return
	_write(had)


# ------------------------------------------------------------------ changes
func _entry() -> Dictionary:
	return VariantBook.entry(ed.p, id)


## The entry as it shall be. Abilities that do the same as the game's own are written as those are: then nothing differs.
## What the page does not understand stays as somebody wrote it.
func _write(e: Dictionary) -> void:
	e = ModProject.as_json(e)
	var had := VariantBook.built_in(ed.p, id)
	var same := func(a: Variant) -> Variant: return ModProject.as_json(VariantBook.whole(a)) if a is Dictionary else a
	if had.has("abilities") and VariantBook.listed(e).map(same) == VariantBook.listed(had).map(same):
		e.abilities = had.abilities
	elif VariantBook.listed(e).is_empty() and not had.has("abilities"):
		e.erase("abilities")
	ed.p.begin("Variant")
	ed.p.put(VariantBook.FILE, [id], e)
	for at: Array in VariantBook.placed(ed.p, id):
		if str(ed.p.at(RoomBook.ROOMS, at[1]).get("obj")) == VariantBook.kind_of(e):
			ed.p.put(RoomBook.ROOMS, at[1], VariantBook.with(ed.p, ed.p.at(RoomBook.ROOMS, at[1]), id))
	ed.p.commit()


## One of its own values, null = as its kind has it
func put(field: String, v: Variant) -> void:
	var e := _entry().duplicate(true)
	var f := field.trim_suffix("_times")
	v = ModProject.as_json(v)
	if f in TIMES:                             # one of the two says it
		e.erase(f)
		e.erase(f + "_times")
	var sure := _of_kind(e) == "%s:%d" % [VariantBook.kind_of(e), VariantBook.version(e)]      # what this version has was seen in the game
	if v == null or field in NUMBERS and sure and v == float(usual(field)[0]) and not "," in usual(field)[1] and VariantBook.built_in(ed.p, id).get(field) != v:
		e.erase(field)
	else:
		e[field] = v
	_write(e)


func _name(t: String) -> void:
	if t.strip_edges() == "":
		ed.say("A variant needs a name.")
		_shown = null                          # the field is to show the old one again
		ed._wait = true
	else:
		put("name", t.strip_edges())


func _kind(kind: String) -> void:
	var e := _entry().duplicate(true)
	if VariantBook.kind_of(e) == kind:
		return
	var there := VariantBook.placed(ed.p, id).size()
	var before := EntityBook.title(VariantBook.kind_of(e))
	e.kind = kind
	e.ver = VariantBook.versions(ed.p, kind, values.orig)[0]
	for f: String in NUMBERS:
		if not f in _fields(e):
			e.erase(f)
			e.erase(f + "_times")
	_write(e)
	if there > 0:
		ed.say("In the rooms it stands %d times as %s, which does not fit any more: File, Look for problems." % [there, before])


func put_ability(i: int, a: Dictionary) -> void:
	_write(VariantBook.with_ability(_entry(), i, a))


## Another block or another moment for the ability as it is now: a number that was typed last may be younger than its card
func _change(i: int, key: String, to: String) -> void:
	put_ability(i, VariantBook.changed(VariantBook.abilities(_entry())[i], key, to, _entry()))


func add_ability(block: String) -> void:
	put_ability(VariantBook.abilities(_entry()).size(), VariantBook.new_ability(block, _entry()))
	var scroll: ScrollContainer = _cards.get_parent()
	await get_tree().process_frame             # until then the new card has no place
	await get_tree().process_frame
	if _cards.get_child_count() > 0:
		scroll.ensure_control_visible(_cards.get_child(-1))


func remove_ability(i: int) -> void:
	_write(VariantBook.with_ability(_entry(), i, null))


## A setting of an ability. What it has anyway need not be written down.
func set_value(i: int, key: String, can_be: Variant, v: Variant) -> void:
	var a: Dictionary = VariantBook.abilities(_entry())[i].duplicate(true)
	if v == VariantBook.usual(can_be):
		a.erase(key)
	else:
		a[key] = v
	if key == "what":                          # the first version that this one has
		a.erase("ver")
		var vers := _brought(v, EnemyVariant.BLOCKS.bring.ver)
		if not vers.is_empty() and vers[0] != 1:
			a.ver = vers[0]
	if str(a.get("when")) == "link_between" and key in ["from", "to"]:      # the nearer end never lies behind the farther one
		var ends: Dictionary = EnemyVariant.WHEN.link_between
		var near: int = VariantBook.value(a, "from", ends.from)
		var far: int = VariantBook.value(a, "to", ends.to)
		if near > far:
			a["to" if key == "from" else "from"] = near if key == "from" else far
	put_ability(i, a)


func _brought(kind: String, can_be: Array) -> Array:
	return VariantBook.versions(ed.p, kind, values.orig).filter(func(v: int) -> bool: return v >= can_be[1] and v <= can_be[2])


# ------------------------------------------------------------------ what is shown
## The kind's entry in entity_values.json; a version that stands nowhere in the game may have none
func _of_kind(e: Dictionary) -> String:
	var k := VariantBook.kind_of(e)
	var at := "%s:%d" % [k, VariantBook.version(e)]
	if values.orig.has(at):
		return at
	for v: int in VariantBook.versions(ed.p, k, values.orig):
		if values.orig.has("%s:%d" % [k, v]):
			return "%s:%d" % [k, v]
	return ""


func _fields(e: Dictionary) -> Array:
	var at := _of_kind(e)
	return ValuesPage.fields_of(str(e.kind), values.orig[at]) if at != "" else ["hp", "xp", "attack"]


## What its kind has, with what the adventure says on the page of enemies: [number or colour, how it is told]
func usual(f: String) -> Array:
	var at := _of_kind(_entry())
	var o := VariantBook.kind_of(_entry())
	var v := str(VariantBook.version(_entry()))
	var what := "colour" if f == "pal" else f
	if f == "pal" and at != "" and values.orig[at].get("colour", "") == "":
		return ["", "its own"]
	var now = values._mine(o, v, what)
	if now == null and at != "%s:%s" % [o, v]:      # seen nowhere in the game: another version is asked where the table has the same for both
		var row := _in_table(o, v)
		var key: String = IN_TABLE.get(f, "")
		if at == "" or row.has(key) and row[key] != _in_table(o, at.get_slice(":", 1)).get(key):
			now = row.get(key)
			if now == null:
				return ["" if f == "pal" else 0, "?"]
	if now != null:
		return [now, EntityPanel.COLORS[now].to_lower() if f == "pal" else str(int(now))]
	return values.original(o, at.get_slice(":", 1), what)


func _in_table(kind: String, ver: String) -> Dictionary:
	var row = ed.p.at(ValuesPage.COMBAT, ["objects", kind, "%02X" % int(ver)])
	return row if row is Dictionary else {}


func _pair(box: Control, text: String, c: Control, least := 0.0) -> HBoxContainer:
	var pair := HBoxContainer.new()
	var l: Label = ed.label(text)
	l.custom_minimum_size.x = least
	pair.add_child(l)
	pair.add_child(c)
	box.add_child(pair)
	return pair


func _build() -> void:
	for box: Control in [_head, _cards]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
	if id == "":
		_head.add_child(ed.label("There are no variants yet. New... makes one from an enemy of the game."))
		return
	var e := _entry()
	var had := VariantBook.built_in(ed.p, id)
	var kind := VariantBook.kind_of(e)
	var top := HFlowContainer.new()
	top.add_theme_constant_override("h_separation", 20)
	_head.add_child(top)
	var n: LineEdit = ed.line(VariantBook.title(ed.p, id), _name)
	n.name = "name"
	n.max_length = maxi(LONGEST, n.text.length())      # a longer one that stands in the file is not cut
	n.custom_minimum_size.x = 220
	_pair(top, "Name", n)
	var k := _kind_button(kind, _kind)
	k.name = "kind"
	_pair(top, "Made from", k)
	var vers := VariantBook.versions(ed.p, kind, values.orig)
	var v: OptionButton = ed.options(vers.map(func(x: int) -> Array: return [x, EntityBook.ver_title(kind, str(x))]), VariantBook.version(e), func(x: Variant) -> void: put("ver", x))
	v.name = "ver"
	v.disabled = vers.size() < 2
	_pair(top, "Version", v)
	var c: OptionButton = ed.options([[null, "%s: %s" % [ValuesPage.ALWAYS, usual("pal")[1]]]] + EntityPanel.COLORS.keys().map(func(x: String) -> Array: return [x, EntityPanel.COLORS[x]]),
		e.get("pal") if e.get("pal") in Balance.COLOURS else null, func(x: Variant) -> void: put("pal", x))
	c.name = "pal"
	c.custom_minimum_size.x = 150
	_pair(top, "Colour", c)
	for x: Array in [[n, "name"], [k, "kind"], [v, "ver"], [c, "pal"]]:
		ValuesPage._color(x[0], e.get(x[1]) != had.get(x[1]))
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 20)
	_head.add_child(row)
	var fields := _fields(e)
	for f: String in NUMBERS:
		if f in fields:
			_number(row, f, e, had)
	var where := {}
	for at: Array in VariantBook.placed(ed.p, id):
		where[at[0]] = true
	var rooms := where.keys()
	values._note(_head, "Stands in %s%s." % [", ".join(rooms.slice(0, 5)), " and %d more rooms" % (rooms.size() - 5) if rooms.size() > 5 else ""] if not rooms.is_empty()
		else "It stands in no room yet. Put this enemy into a room: %s. Click it there, and choose the variant in the tab Entities." % EntityBook.title(kind))
	var add := HFlowContainer.new()
	_head.add_child(add)
	add.add_child(ed.heading("Abilities"))
	add.add_child(ed.label("  Add:"))
	for b: String in EnemyVariant.BLOCKS:
		var button: Button = ed.button(EnemyVariant.BLOCKS[b].label, add_ability.bind(b))
		button.name = "add_" + b
		button.disabled = not EnemyVariant.allowed(kind, b)
		button.tooltip_text = VariantBook.hint(kind, {"do": b}) if button.disabled else ""
		add.add_child(button)
	var list := VariantBook.abilities(e)
	for i in list.size():
		_card(i, list[i], VariantBook.abilities(had), kind)


## The way to a list of all kinds of enemies that can be searched
func _kind_button(kind: String, then: Callable) -> Button:
	var list := VariantBook.kinds().map(func(o: String) -> Array: return [o, EntityBook.title(o)])
	var b: Button = ed.button(EntityBook.title(kind) if kind != "" else "(choose)", func() -> void: ed.chooser.ask("Which enemy?", list, then, kind))
	b.custom_minimum_size.x = 130
	return b


func _number(box: Control, f: String, e: Dictionary, had: Dictionary) -> void:
	var was := usual(f)
	var times: bool = f in TIMES and e.has(f + "_times") and not e.has(f)
	var field := f + "_times" if times else f
	var now = e.get(field)
	var known: bool = now is float or now is int
	var limits: Array = EnemyVariant.NUMBERS[field]
	var s: SpinBox = ed.number(limits[0], limits[1] if f != "attack" else 10, int(now) if known else int(was[0]), func(v: float) -> void: put(field, int(v)))
	s.name = f
	s.custom_minimum_size.x = 84
	s.tooltip_text = "Its kind has: %s%s" % [was[1], ". 16 = 1 pixel a frame" if f == "speed" else ""]
	s.get_line_edit().tooltip_text = s.tooltip_text
	var pair := _pair(box, NUMBERS[f], s)
	if f in TIMES:
		var o: OptionButton = ed.options([[false, "points"], [true, "times its own"]], times, func(v: Variant) -> void: put(f + "_times" if v else f, 2 if v else null))
		o.name = f + "_times"
		o.tooltip_text = "A number, or so many times what its kind has. That can differ from room to room"
		pair.add_child(o)
	var t: Label = ed.label("(%s)" % was[1])
	t.add_theme_color_override("font_color", Color(1, 1, 1, 0.45))
	pair.add_child(t)
	if [e.get(f), e.get(f + "_times")] != [had.get(f), had.get(f + "_times")]:
		ValuesPage._color(s, true)
		var back := f + "_times" if had.has(f + "_times") else f
		pair.add_child(ed.button("x", func() -> void: put(back, had.get(back)), "As its kind has it" if had.is_empty() else "As it was"))


## One ability with everything that can be set. `had` = the abilities that the game gives to this variant
func _card(i: int, a: Dictionary, had: Array, kind: String) -> void:
	var was: Dictionary = had[i] if i < had.size() else {}
	var block := str(a.get("do", ""))
	var card := PanelContainer.new()
	card.name = "ability_%d" % i
	_cards.add_child(card)
	var box := VBoxContainer.new()
	card.add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	head.add_child(ed.heading("%d." % (i + 1)))
	var blocks := EnemyVariant.BLOCKS.keys()
	var b: OptionButton = ed.options(blocks.map(func(x: String) -> Array: return [x, EnemyVariant.BLOCKS[x].label]), block,
		func(x: Variant) -> void: _change(i, "do", x))
	for x in blocks.size():
		if not EnemyVariant.allowed(kind, blocks[x]):
			b.set_item_disabled(x, true)
			b.set_item_tooltip(x, VariantBook.hint(kind, {"do": blocks[x]}))
	b.name = "%d_do" % i
	b.custom_minimum_size.x = 150
	head.add_child(b)
	ValuesPage._color(b, block != str(was.get("do")))
	if block != VariantBook.ARMOUR:
		var w: OptionButton = ed.options(EnemyVariant.WHEN.keys().map(func(x: String) -> Array: return [x, EnemyVariant.WHEN[x].label]), a.get("when"),
			func(x: Variant) -> void: _change(i, "when", x))
		w.name = "%d_when" % i
		w.custom_minimum_size.x = 260
		head.add_child(w)
		ValuesPage._color(w, str(a.get("when")) != str(was.get("when")))
	head.add_spacer(false)
	var gone: Button = ed.button("Remove", remove_ability.bind(i))
	gone.name = "%d_remove" % i
	head.add_child(gone)
	var why := VariantBook.hint(kind, a)
	var more: Label = ed.label(why if why != "" else ABOUT.get(block, ""))
	more.name = "%d_hint" % i
	more.visible = more.text != ""
	more.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	more.add_theme_color_override("font_color", Color(1, 0.7, 0.4) if why != "" else Color(1, 1, 1, 0.6))
	box.add_child(more)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 16)
	box.add_child(flow)
	for s: Array in VariantBook.settings(a):
		_setting(flow, i, a, was, s[0], s[2], s[1])


## `what` = "shoot.count" and the like; one that has no words here yet is shown by its name
func _setting(flow: Control, i: int, a: Dictionary, was: Dictionary, key: String, can_be: Variant, what: String) -> void:
	var say: Array = SAY.get(what, [key.capitalize(), ""])
	var now = VariantBook.value(a, key, can_be)
	var set_it := func(v: Variant) -> void: set_value(i, key, can_be, v)
	var c: Control
	var tip: String = say[1]
	if can_be is String:
		c = _kind_button(now, set_it)
	elif key == "ver":
		var kind := str(a.get("what", ""))
		var list := _brought(kind, can_be)
		c = ed.options(list.map(func(v: int) -> Array: return [v, EntityBook.ver_title(kind, str(v))]), now, set_it)
		c.disabled = list.size() < 2
	elif can_be[0] is String:
		c = ed.options(can_be.map(func(v: String) -> Array: return [v, WORDS.get("%s %s" % [what, v], _shot(v))]), now, set_it)
	elif can_be.slice(1) == [0, 1]:
		c = CheckBox.new()
		c.focus_mode = FOCUS_NONE
		c.button_pressed = now == 1
		c.text = YES.get(a.do, ["No", "Yes"])[now]
		if key == "strike" and not _entry().get("kind") in EnemyVariant.STRIKES:
			c.disabled = true
			tip = "It has no blow and no throw of its own"
		c.toggled.connect(func(on: bool) -> void: set_it.call(1 if on else 0))
	else:
		c = ed.number(can_be[1], can_be[2], now, func(v: float) -> void: set_it.call(int(v)))
		tip = "%s%sFrom %d to %d" % [tip, ". " if tip != "" else "", can_be[1], can_be[2]]
		if key == "vspd" and now == 0 and _entry().get("kind") in EnemyVariant.NO_JUMP:
			c.editable = false
			tip = "It cannot jump, only dash"
		c.get_line_edit().tooltip_text = tip
	c.name = "%d_%s" % [i, key]
	c.tooltip_text = tip
	c.custom_minimum_size.x = maxf(c.custom_minimum_size.x, 130 if not c is SpinBox else 84)
	ValuesPage._color(c, str(was.get("do")) != str(a.get("do")) or now != VariantBook.value(was, key, can_be))
	_pair(flow, say[0], c, 140).custom_minimum_size.x = 290


## The name that the page of enemies has for a shot
static func _shot(s: String) -> String:
	for k: String in ValuesPage.MORE:
		if k.to_lower() == s or k.to_lower() + "_e" == s:
			return ValuesPage.MORE[k]
	return s.capitalize()
