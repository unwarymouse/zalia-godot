class_name EntityBook
## What the editor knows about the kinds of entities: data/entity_kinds.json (scripts/extract_entity_kinds.py)
## and their pictures (tools/entity_pictures.gd). A row is one entry of the "spawns" of a room.

const PICTURE := "res://assets/editor/entities.png"
## Kinds that do not stand where they are put
const ALWAYS := {
	"Kakusu001": "It always stands in the same place of a room, on the third of its five ledges, wherever you put it.",
	"Kakusu009": "It always goes round the same places of a room, wherever you put it.",
	"Challenge_IntermittentPlatformSequence": "Its platforms are always in the same places of a room, wherever you put it.",
	"Challenge_PushableMatching1": "Its marks and its door are always in the same columns, only its height counts.",
	"Backwall01": "It always goes over the whole width of the screen, only its height counts.",
	"NPC_D": "A locked door comes with this person, always in the same columns. It opens when Link has paid. All shops but the two of the original share one payment: when Link has paid in one, he has paid in all.",
	"NPC_B": "The prizes come with this person, always in the same places of a room. Version 1 takes an item that lies in the columns 5 to 10 as its first prize, version 3 brings one only if the room has no item."}
## What a new one has besides the settings that the list of kinds knows. The smasher: the first one of _MazIs_9A
const NEW := {"PlatformA": {"start": 0},
	"SmasherTrap01": {"pal": "BGR2", "speed": 1, "extras": ["_PIBGR2", "_Trigger_Position010001C0", "_Speed01", "_Delay0080",
		"_Trap_Data0000000000A001B0010001B00000000000000000"]}}

static var kinds := {}
static var fields := {}                        # setting -> [name, its mark in the extras, how it is written there]
static var marks := {}                         # mark that is only in the extras -> [name, how it is written]
static var _pictures := {}
static var _sheet: Texture2D
static var _icons := {}
static var _colours := {}                      # part of the sheet and colour -> its picture in that colour


static func load_all() -> void:
	if not kinds.is_empty():
		return
	var d: Dictionary = JSON.parse_string(ModFiles.text("res://data/entity_kinds.json"))
	kinds = d.kinds
	fields = d.fields
	marks = d.marks
	_pictures = JSON.parse_string(ModFiles.text("res://data/entity_pictures.json"))
	_sheet = load(PICTURE)


static func sheet() -> Texture2D:
	return _sheet


## Its picture in a list, null = there is none
static func icon(obj: String) -> Texture2D:
	if not _icons.has(obj):
		var k: Dictionary = kinds[obj]
		var row := {"obj": obj, "ver": k.vers[0]}
		if k.get("sets", {}).has("sprite"):
			row.sprite = k.sets.sprite[0]
		var p := picture(row)
		var t: AtlasTexture = null
		if not p.is_empty():
			t = AtlasTexture.new()
			t.atlas = _sheet
			t.region = p[0]
		_icons[obj] = t
	return _icons[obj]


static func title(obj: String) -> String:
	return kinds.get(obj, {}).get("name", obj)


static func groups() -> Array:
	var out := {}
	for o in kinds:
		out[kinds[o].group] = true
	return out.keys()


static func ver_title(obj: String, ver: String) -> String:
	return kinds.get(obj, {}).get("ver_names", {}).get(ver, "Version " + ver)


## [part of the sheet, from the place of the row to its upper left corner], [] = no picture
static func picture(row: Dictionary) -> Array:
	var obj := str(row.get("obj", ""))
	var ver := RoomBook.number(row, "ver", 1)
	var tries: Array = ["%s:%d" % [obj, ver], obj + ":1"]
	for v: String in kinds.get(obj, {}).get("vers", []):
		tries.append("%s:%s" % [obj, v])
	if row.has("sprite"):
		var pal := str(row.get("pal", ""))
		tries.push_front("NPC_1:1:%s:%s" % [row.sprite, pal if pal in ["ORG", "RED", "BLU", "PUR"] else "RED"])
	for k: String in tries:
		if _pictures.has(k):
			var p: Array = _pictures[k]
			if obj == SMASHER:                 # its picture is its body, another size has none
				return [Rect2(p[0], p[1], p[2], p[3]), Vector2.ZERO] if _smasher(row).size == Vector2(p[2], p[3]) else []
			return [Rect2(p[0], p[1], p[2], p[3]), Vector2(p[4], p[5])]
	return []


## Its picture in another colour of enemies (ORG, RED, BLU, PUR); null = it has none, or no other is asked for
static func in_colour(row: Dictionary, pal: String) -> Texture2D:
	var p := picture(row)
	if p.is_empty() or not Palette.MOB_SET1.has(pal):
		return null
	var key := "%s %s" % [p[0], pal]
	if not _colours.has(key):
		var img := _sheet.get_image().get_region(p[0])
		img.convert(Image.FORMAT_RGBA8)
		var from := _colours_of(img)
		for y in img.get_height() if not from.is_empty() else 0:
			for x in img.get_width():
				var i: int = from[0][from[1]].find("#" + img.get_pixel(x, y).to_html(false).to_upper())
				if i >= 0 and img.get_pixel(x, y).a > 0:
					img.set_pixel(x, y, Color(from[0][pal][i]))
		_colours[key] = ImageTexture.create_from_image(img)
	return _colours[key]


## The colours that a picture of the sheet was taken in: [a set of Palette, the row in it], [] = none of them.
## Some rows are part of others, so one whose second colour is there goes first.
static func _colours_of(img: Image) -> Array:
	var seen := {}
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0:
				seen["#" + img.get_pixel(x, y).to_html(false).to_upper()] = true
	for second in [true, false]:
		for mobs: Dictionary in [Palette.MOB_SET1, Palette.MOB_SET2, Palette.MOB_SET3, Palette.MOB_SET5]:
			for pal: String in ["RED", "PUR", "BLU", "ORG"]:
				if seen.keys().all(func(c: String) -> bool: return c in mobs[pal]) and (seen.has(mobs[pal][1]) or not second):
					return [mobs, pal]
	return []


# ------------------------------------------------------------------ where it is
const SMASHER := "SmasherTrap01"
const PLATFORM := "PlatformA"
const TRIGGER := "_Trigger_Position"           # x and y of the place that sets a smasher off
## Of a smasher: its size, start and end of its way across (x, y each), start and end of its way up or down; a way
## that it does not go is all zero
const TRAP := "_Trap_Data"
const HEIGHTS := ["_Min_Y", "_Reset_y"]        # marks that say how high it goes, in pixels


## Numbers of four hex digits each, as the game writes places
static func _numbers(t: String) -> Array[int]:
	var out: Array[int] = []
	if t.is_valid_hex_number():
		for i in t.length() / 4:
			out.append(t.substr(i * 4, 4).hex_to_int())
	return out


static func _text_of(row: Dictionary, mark: String) -> String:
	for e in row.get("extras", []):
		if _is(e, mark):
			return e.trim_prefix(mark)
	return ""


## The body of a smasher before it goes (smasher_trap.gd make): its front is at the start of its way
static func _smasher(row: Dictionary) -> Rect2:
	var n := _numbers(_text_of(row, TRAP))
	if n.size() < 10:
		return Rect2(0, 0, 32, 32)
	var size := Vector2i(n[0] if n[0] != 0 else 32, n[1] if n[1] != 0 else 32)
	var at := Vector2i(n[2] - size.x / 2 * signi(n[4] - n[2]), n[3])
	if n[4] == n[2]:
		at = Vector2i(n[6], n[7] - size.y / 2 * signi(n[9] - n[7]))
	return Rect2(at - size / 2, size)


## The place in the room in pixels. A lift without exits has its place in tiles, a platform on its path, a smasher
## among its extras.
static func place(row: Dictionary) -> Vector2:
	var at := Vector2(RoomBook.number(row, "x"), RoomBook.number(row, "y"))
	match str(row.get("obj", "")):
		"ElevA":
			return at if row.has("exit_data") else at * 8
		SMASHER:
			return _smasher(row).position
		PLATFORM:
			var n := _numbers(str(row.get("path", "")))
			return Vector2(n[1], n[0]) if n.size() > 1 else at
	return at


## The same entity in another place, with all that it keeps in the room: its path, what sets it off, its heights
static func moved(row: Dictionary, to: Vector2) -> Dictionary:
	var out := row.duplicate(true)
	var by := Vector2i((to - place(row)).round())
	if by == Vector2i.ZERO:
		return out
	match str(row.get("obj", "")):
		SMASHER:
			_move_smasher(out, by)
			return out
		PLATFORM:
			var n := _numbers(str(row.get("path", "")))
			if n.size() > 1:                   # y and x of each point
				var points := range(n.size() / 2 * 2)
				by = _within(points.map(func(i: int) -> Vector2i: return Vector2i(n[i | 1], n[i & ~1])), by)
				out.path = "".join(points.map(func(i: int) -> String: return "%04X" % (n[i] + (by.x if i & 1 else by.y)))) + row.path.substr(points.size() * 4)
				to = place(out)
		"ElevA" when not row.has("exit_data"):
			to = (to / 8).round()
			var down := int(to.y) - RoomBook.number(row, "y")
			for k in out.get("exit_rows", {}):
				out.exit_rows[k] = int(out.exit_rows[k]) + down
	out.x = int(to.x)
	out.y = int(to.y)
	for mark: String in HEIGHTS:
		var v = extra(out, mark)
		if v is int:
			out = with_extra(out, mark, maxi(0, v + by.y))
	return out


## How far all these points can go by `by`, so that none leaves the four hex digits it is written with
static func _within(points: Array, by: Vector2i) -> Vector2i:
	for at: Vector2i in points:
		by = by.clamp(-at, Vector2i(0xFFFF, 0xFFFF) - at)
	return by


static func _move_smasher(row: Dictionary, by: Vector2i) -> void:
	var parts := {}                            # mark -> [its numbers, the place of each x that moves]
	for mark: String in [TRIGGER, TRAP]:
		var n := _numbers(_text_of(row, mark))
		var xs := []
		if mark == TRIGGER and n.size() == 2:
			xs = [0]
		elif mark == TRAP and n.size() == 10:
			for way: int in [2, 6]:
				if n.slice(way, way + 4).any(func(v: int) -> bool: return v != 0):
					xs.append_array([way, way + 2])
		parts[mark] = [n, xs]
	for p: Array in parts.values():
		by = _within(p[1].map(func(i: int) -> Vector2i: return Vector2i(p[0][i], p[0][i + 1])), by)
	var extras: Array = row.get("extras", [])
	for i in extras.size():
		for mark: String in parts:
			if _is(extras[i], mark) and not parts[mark][1].is_empty():
				var n: Array[int] = parts[mark][0].duplicate()
				for x: int in parts[mark][1]:
					n[x] += by.x
					n[x + 1] += by.y
				extras[i] = mark + "".join(n.map(func(v: int) -> String: return "%04X" % v))


## The same entity in a room that has `more` rows more (less than 0: fewer), counted from the ground. In the original
## 0, 0 is written for all that have no place.
static func raised(row: Dictionary, more: int) -> Dictionary:
	var out := row.duplicate(true) if place(row) == Vector2.ZERO else moved(row, place(row) + Vector2(0, more * 8))
	if row.get("obj") == "Eyenocc" and row.get("sequence") is String:
		out = with(out, "sequence", _lower(row.sequence, more))
	var goes := _text_of(row, "_Locations")    # Kakusu009
	if goes != "":
		out.extras[out.extras.find("_Locations" + goes)] = "_Locations" + _lower(goes, more)
	return out


## Places in tiles, two hex digits each for row and column, `more` rows further down
static func _lower(t: String, more: int) -> String:
	var out := t
	var at := 0
	for part in t.split("_"):
		if part.is_valid_hex_number():
			for i in range(at, at + part.length() - 3, 4):
				out = out.left(i) + "%02X" % clampi(t.substr(i, 2).hex_to_int() + more, 0, 255) + out.substr(i + 2)
		at += part.length() + 1
	return out


## What it covers in the room: its picture, else its box
static func area(row: Dictionary) -> Rect2:
	var at := place(row)
	var p := picture(row)
	if not p.is_empty():
		return Rect2(at + p[1], p[0].size)
	if str(row.get("obj", "")) == SMASHER:
		return _smasher(row)
	var k: Dictionary = kinds.get(row.get("obj", ""), {})
	return Rect2(at, Vector2(mini(int(k.get("w", 16)), 32), mini(int(k.get("h", 16)), 48)))


## A new entity of this kind whose picture has the middle of its lower edge at `foot`, or as near to that as its
## place goes into whole tiles (`step`), where nearly all of the original's stand
static func new_row(obj: String, foot: Vector2, step := 8) -> Dictionary:
	var k: Dictionary = kinds[obj]
	var row := {"obj": obj, "id": int(k.id), "ver": int(k.vers[0]), "x": 0, "y": 0, "trigger": k.trigger}
	if obj.begins_with("NPC_") and k.get("sets", {}).has("sprite"):
		row = with(row, "sprite", k.sets.sprite[0])
		row = with(row, "pal", "RED")
	for f in ["exit_data", "path", "sequence", "length", "angle", "duration", "dir", "pal", "speed", "hspd", "vspd", "width", "start"]:
		if not row.has(f) and k.get("sets", {}).has(f) and needs(obj, f):
			row = with(row, f, k.sets[f][0])
	row.merge(NEW.get(obj, {}).duplicate(true), true)
	var a := area(row)
	return moved(row, ((place(row) + foot - Vector2(a.size.x / 2, a.size.y) - a.position) / step).round() * step)


## Settings without which the kind does not work
static func needs(obj: String, field: String) -> bool:
	return field in {"SpTrA": ["dir"], "SpTrB": ["dir", "speed"], "SpTrC": ["pal", "length", "dir", "duration", "angle"],
		"FiRoA": ["length", "dir", "duration", "angle"], "PlatformA": ["pal", "dir", "start", "path", "hspd", "vspd", "width"],
		"PlatformRaft": ["pal"], "ElevA": ["exit_data"], "Eyenocc": ["sequence"], "PushA": ["pal"], "SwchB": ["pal"],
		"BlckB": ["pal"], "Tyell": ["pal"], "Balshot01": ["dir"], "PushableRefresher": ["pal"], "Stallakk": ["dir"]}.get(obj, [])


# ------------------------------------------------------------------ settings
## [the mark of this setting in the extras of this kind, how its value is written there]
static func _form(field: String, obj: String) -> Array:
	var own = kinds.get(obj, {}).get("written", {}).get(field)
	return own if own != null else [fields[field][1], fields[field][2]]


static func _written(value: Variant, how: String) -> String:
	match how:
		"h2":
			return "%02X" % int(value)
		"h4":
			return "%04X" % int(value)
		"d":
			return str(int(value))
		"s":
			return str(value)
	return ""


static func _is(extra: Variant, mark: String) -> bool:
	return extra is String and mark != "" and extra.begins_with(mark)


## A copy of the row with this setting; null = without it. The extras get the same value.
static func with(row: Dictionary, field: String, value: Variant) -> Dictionary:
	var out := row.duplicate(true)
	if value != null and row.get(field) == value:
		return out
	var form := _form(field, str(row.get("obj", "")))
	var mark: String = form[0]
	var extras: Array = out.get("extras", [])
	var at := extras.size()
	for i in range(extras.size() - 1, -1, -1):
		if _is(extras[i], mark):
			at = i
			extras.remove_at(i)
	if value == null or value is bool and not value:
		out.erase(field)
	else:
		out[field] = value
		if mark != "":
			extras.insert(at, mark + _written(value, form[1]))
	if extras.is_empty():
		out.erase("extras")
	else:
		out.extras = extras
	if field == "path" and value is String and row.get("obj") == PLATFORM:
		return moved(out, place(row))          # the new path begins where the platform is
	if field == "exit_data" and row.get("obj") == "ElevA" and row.has(field) != out.has(field):
		var here := place(row)                 # x and y are pixels with exits, tiles without
		here = here if out.has(field) else (here / 8).round()
		out.x = here.x
		out.y = here.y
	return out


## A mark that is only in the extras: true/false for a flag, else a number, null = not there
static func extra(row: Dictionary, mark: String) -> Variant:
	for e in row.get("extras", []):
		if e is String and e.begins_with(mark):
			var rest: String = e.trim_prefix(mark)
			if rest == "":
				return true
			if rest.is_valid_hex_number():
				return rest.hex_to_int()
	return null


static func with_extra(row: Dictionary, mark: String, value: Variant) -> Dictionary:
	var out := row.duplicate(true)
	var extras: Array = out.get("extras", [])
	var at := extras.size()
	var digits := 2
	for i in range(extras.size() - 1, -1, -1):
		if extras[i] is String and extras[i].begins_with(mark):
			var rest: String = extras[i].trim_prefix(mark)
			if rest == "" or rest.is_valid_hex_number():
				at = i
				digits = maxi(2, rest.length())
				extras.remove_at(i)
	if value != null and not (value is bool and not value):
		extras.insert(at, mark if value is bool else mark + "%0*X" % [digits, int(value)])
	if extras.is_empty():
		out.erase("extras")
	else:
		out.extras = extras
	return out
