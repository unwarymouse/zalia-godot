class_name VariantBook
## What the editor knows about the variants of enemies: data/variants.json of the game with what the adventure has of
## its own there. How an entry looks, and which abilities, moments and limits there are, EnemyVariant says.

const FILE := EnemyVariant.FILE
const ARMOUR := "armour"                       # the block without a moment, a warning and a rest
const NEVER := {"after_attack": "This never comes: %s has no attack that ends", "landing": "This never comes: %s never lands"}
const FOR_HARD := ["hard", "for", "not_low", "areas"]      # what Hard goes by when it looks for something stronger


# ------------------------------------------------------------------ the table
## id -> entry
static func all(p: ModProject) -> Dictionary:
	var d = p.data(FILE)
	var out := {}
	for id: String in d if d is Dictionary else {}:
		if d[id] is Dictionary:
			out[id] = d[id]
	return out


## {} = there is none of this name
static func entry(p: ModProject, id: Variant) -> Dictionary:
	var e = p.at(FILE, [id]) if id is String else null
	return e if e is Dictionary else {}


## As the game has it, {} = it is the adventure's own
static func built_in(p: ModProject, id: String) -> Dictionary:
	var e = p.own_at(FILE, [id])
	return e if e is Dictionary else {}


static func title(p: ModProject, id: String) -> String:
	var t := str(entry(p, id).get("name", "")).strip_edges()
	return t if t != "" else id


## A person may have written anything into the file, so that words are made of it before they are compared
static func kind_of(e: Dictionary) -> String:
	return str(e.get("kind", ""))


static func version(e: Dictionary) -> int:
	return maxi(1, RoomBook.number(e, "ver", 1))


static func sorted(p: ModProject) -> Array:
	var ids := all(p).keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return title(p, a).naturalnocasecmp_to(title(p, b)) < 0)
	return ids


static func of_kind(p: ModProject, obj: String) -> Array:
	return sorted(p).filter(func(id: String) -> bool: return kind_of(entry(p, id)) == obj)


## A name for the file: small letters, digits and _
static func new_id(p: ModProject, name: String) -> String:
	var t := ""
	for c in name.to_lower():
		t += c if c >= "a" and c <= "z" or c >= "0" and c <= "9" else "_"
	t = "_".join(t.split("_", false))
	if t == "":
		t = "variant"
	var out := t
	var n := 1
	while p.at(FILE, [out]) != null or not built_in(p, out).is_empty():
		n += 1
		out = "%s_%d" % [t, n]
	return out


# ------------------------------------------------------------------ kinds
static func can(obj: String) -> bool:
	return EntityBook.kinds.get(obj, {}).get("group") == "Enemies" and not obj in EnemyVariant.NO_KIND


static func kinds() -> Array:
	var out := EntityBook.kinds.keys().filter(can)
	out.sort_custom(func(a: String, b: String) -> bool: return EntityBook.title(a).naturalnocasecmp_to(EntityBook.title(b)) < 0)
	return out


## Those that stand in the rooms of the game, those with numbers of their own in entity_values.json, and those that a
## variant is made from: a few are in the program and stand nowhere
static func versions(p: ModProject, obj: String, values: Dictionary) -> Array:
	var found := {}
	for v: String in EntityBook.kinds.get(obj, {}).get("vers", []):
		found[int(v)] = true
	for k: String in values:
		if k.get_slice(":", 0) == obj:
			found[int(k.get_slice(":", 1))] = true
	for e: Dictionary in all(p).values():
		if kind_of(e) == obj:
			found[version(e)] = true
	var out := found.keys()
	out.sort()
	return out


# ------------------------------------------------------------------ an ability
## The settings of an ability: [its name in the ability, "shoot.count" or "every.frames", what it can be], those of the
## moment first
static func settings(a: Dictionary) -> Array:
	var block := str(a.get("do", ""))
	var moment := str(a.get("when", ""))
	var out := []
	if block != ARMOUR:
		for k: String in EnemyVariant.WHEN.get(moment, {}):
			if k != "label":
				out.append([EnemyVariant.when_key(block, k), "%s.%s" % [moment, k], EnemyVariant.WHEN[moment][k]])
		out.append(["flash", "flash", EnemyVariant.FLASH])
		if moment != "every":                  # that one goes by its own frames
			out.append(["rest", "rest", EnemyVariant.REST])
	for k: String in EnemyVariant.BLOCKS.get(block, {}):
		if k != "label":
			out.append([k, "%s.%s" % [block, k], EnemyVariant.BLOCKS[block][k]])
	return out


static func usual(can_be: Variant) -> Variant:
	return can_be[0] if can_be is Array else ""


## What an ability says of one of its settings, within its limits
static func value(a: Dictionary, key: String, can_be: Variant) -> Variant:
	var v = a.get(key)
	if can_be is String:
		return v if v is String else ""
	if can_be[0] is String:
		return v if v in can_be else can_be[0]
	return clampi(int(v), can_be[1], can_be[2]) if v is float or v is int else int(can_be[0])


## With everything that it does not say, to see whether two of them do the same. What a person wrote into it stays as
## it is, so an ability with something in it that the page does not know is never the same as one without.
static func whole(a: Dictionary) -> Dictionary:
	var out := a.duplicate()
	for s: Array in settings(a):
		if not out.has(s[0]):
			out[s[0]] = value(a, s[0], s[2])
	return out


## What stands under "abilities", also what is no ability. One that a person wrote without the brackets is a list of one
static func listed(e: Dictionary) -> Array:
	var l = e.get("abilities")
	if l is Array:
		return l
	return [] if l == null or l is Dictionary and l.is_empty() else [l]


static func abilities(e: Dictionary) -> Array:
	return RoomBook.tables(listed(e))


## The entry with `a` as its ability `i` (behind the last one: one more), null = without that one. What else stands in the
## list stays there: a person wrote it.
static func with_ability(e: Dictionary, i: int, a: Variant) -> Dictionary:
	var out := e.duplicate(true)
	var list := listed(out)
	var at := range(list.size()).filter(func(n: int) -> bool: return list[n] is Dictionary)
	if a == null:
		list.remove_at(at[i])
	elif i < at.size():
		list[at[i]] = a
	else:
		list.append(a)
	out.abilities = list
	return out


## For the variant `e`: what it brings is another of its own kind at first
static func new_ability(block: String, e: Dictionary) -> Dictionary:
	var out := {"do": block}
	if block != ARMOUR:
		out.when = EnemyVariant.WHEN.keys()[0]
	if block == "bring":
		out.what = kind_of(e)
		if version(e) <= EnemyVariant.BLOCKS.bring.ver[2]:
			out.ver = version(e)
	return out


## The same ability with another block (key "do") or at another moment ("when"): what both have stays, and so does what
## the page does not know
static func changed(a: Dictionary, key: String, to: String, e: Dictionary) -> Dictionary:
	var out := new_ability(to if key == "do" else str(a.get("do", "")), e)
	if out.has("when"):
		out.when = to if key == "when" else a.get("when", out.when)
	if out.do == a.get("do"):                  # the same block: who is brought is only chosen for it when it is new
		for k: String in ["what", "ver"]:
			if not a.has(k):
				out.erase(k)
	var had := {}
	var known := ["do", "when"]
	for s: Array in settings(a):
		known.append(s[0])
		if a.has(s[0]):
			had[s[1]] = a[s[0]]
	for s: Array in settings(out):
		if had.has(s[1]):
			out[s[0]] = had[s[1]]
	for k: String in a:
		if not k in known:
			out[k] = a[k]
	return out


## Why the moment of an ability never comes for this kind of enemy, "" = it can come
static func never(kind: String, a: Dictionary) -> String:
	var moment := str(a.get("when", ""))
	if str(a.get("do", "")) == ARMOUR or not kind in EnemyVariant.NEVER.get(moment, []):
		return ""
	return NEVER[moment] % EntityBook.title(kind)


## Why an ability, or a part of it, does nothing for this kind of enemy, "" = it is good
static func hint(kind: String, a: Dictionary) -> String:
	var block := str(a.get("do", ""))
	if not EnemyVariant.allowed(kind, block):
		return "This does nothing for %s" % EntityBook.title(kind)
	if never(kind, a) != "":
		return never(kind, a)
	if block == "bring" and RoomBook.number(a, "flame") <= 0 and not EnemyVariant._is_kind(a.get("what"), RoomBook.number(a, "ver", 1)):
		return "Choose who comes, or a fire"
	if block == "shoot" and value(a, "dir", EnemyVariant.BLOCKS.shoot.dir) == "down" and value(a, "shot", EnemyVariant.BLOCKS.shoot.shot) in EnemyVariant.NO_FALL:
		return "This shot cannot fall, it flies level"
	if block == "burst" and kind in EnemyVariant.NO_JUMP and value(a, "vspd", EnemyVariant.BLOCKS.burst.vspd) > 0:
		return "%s cannot jump, only dash" % EntityBook.title(kind)
	return ""


# ------------------------------------------------------------------ in the rooms
## The row as this variant, null = as an ordinary enemy again. The version is that of the variant, and so is the colour
## if it has one: then the row must not say another. If that changes the row, what it was
## before stands in "was", which the game does not read. The row is always made from what it was before any variant, so
## that it does not matter which ones it had until now.
static func with(p: ModProject, row: Dictionary, id: Variant) -> Dictionary:
	var out := row.duplicate(true)
	var was = out.get("was")
	if was is Dictionary:
		out.erase("was")
		out.ver = was.ver if was.get("ver") is String else RoomBook.number(was, "ver", RoomBook.number(out, "ver", 1))
		if was.has("pal") and not out.has("pal"):       # one that it has was given to it since
			out = EntityBook.with(out, "pal", was.pal)
	if id == null:
		out.erase("variant")
		var vers: Array = EntityBook.kinds.get(row.get("obj"), {}).get("vers", [])
		if not vers.is_empty() and not str(RoomBook.number(out, "ver", 1)) in vers:
			out.ver = int(vers[0])             # one that only variants have
		return out
	var e := entry(p, id)
	var other_colour: bool = e.has("pal") and out.get("pal") in Balance.COLOURS
	if version(e) != RoomBook.number(out, "ver", 1) or out.get("ver") is String or other_colour:      # the game reads "2" as 2
		out.was = {"ver": out.get("ver", 1)}
		if other_colour:
			out.was.pal = out.pal
	out.variant = id
	out.ver = version(e)
	return EntityBook.with(out, "pal", null) if other_colour else out


## Every row of the rooms with this variant: [room, where it stands in the table]
static func placed(p: ModProject, id: String) -> Array:
	var out := []
	var db: Dictionary = p.data(RoomBook.ROOMS)
	for part: String in ["rooms", "tiles"]:
		for r: String in db.get(part, {}):
			var has = db[part][r]
			var rows = has.get("spawns") if has is Dictionary else null
			for i in rows.size() if rows is Array else 0:
				if rows[i] is Dictionary and rows[i].get("variant") is String and rows[i].variant == id:
					out.append([r if part == "rooms" else str(has.get("room", r)), [part, r, "spawns", i]])
	return out


## What is wrong with the variant of an entity, "" = nothing
static func row_fault(p: ModProject, row: Dictionary) -> String:
	if not row.has("variant"):
		return ""
	var obj := str(row.get("obj", ""))
	var who := EntityBook.title(obj)
	var e := entry(p, row.variant)
	if e.is_empty():
		return "%s: there is no variant \"%s\"" % [who, row.variant]
	if kind_of(e) != obj:
		return "%s: the variant \"%s\" is one of %s" % [who, title(p, row.variant), EntityBook.title(kind_of(e))]
	if version(e) != RoomBook.number(row, "ver", 1):
		return "%s: the variant \"%s\" is one of version %d, but it stands there as version %d" % [who, title(p, row.variant), version(e), RoomBook.number(row, "ver", 1)]
	return ""


## What the game leaves out of the table when it reads it, in its own words, and what never comes
static func faults(p: ModProject) -> Array:
	var out := []
	var d = p.data(FILE)
	for id: String in d if d is Dictionary else {}:
		var t := "the variant \"%s\"" % title(p, id)
		for what: String in EnemyVariant.faults(id, d[id]):
			out.append("%s: %s" % [t, what])
		for a: Dictionary in abilities(entry(p, id)):
			var why := never(kind_of(d[id]), a) if EnemyVariant.BLOCKS.has(a.get("do")) else ""
			if why != "":
				out.append("%s, ability \"%s\": %s" % [t, EnemyVariant.BLOCKS[a.do].label, why])
	return out
