class_name HardExtras
## Hard: more enemies in palaces, caves and encounters, of the kinds the room has anyway, some of them stronger.
##
## Half as many again as would appear, at least one, at most MOST. None in towns and open side areas, with a boss or
## an item guard, in puzzle rooms and where something holds Link still for long. Which kind, how strong and where
## comes from the room's name and the file's seed alone, so that a room is the same on every visit; the game's own
## random numbers are not touched.
## The lists of rooms and kinds are data/hard_extras.json (scripts/make_hard_extras.py).

const TABLE := "res://data/hard_extras.json"
const MOST := 4                      # added to a room
const MOST_IN_ROOM := 24             # with them and all that its sources may let in; the game has 32 places
const FIRST_ORDINAL := 900           # `_pi` of the first one: no room has so many rows of its own
const FROM_ENTRY := 128              # px between it and every place where Link can come in
const FROM_DANGER := 48              # and between it and a pit, deep liquid and spikes
const LOW := 64                      # px of free height a variant with "not_low" needs
const DROP := 96                     # px of free air under a hanger
const SPACING := [64, 32, 8]         # px to the next enemy: as far as the room allows
## In percent, by the beginning of the room's name: how often an added one is to be a stronger one. Not every room has a
## kind that can be stronger; with this, one in six of all is in the west and palace 1, one in five in palace 2 and
## the mountain, one in four in palaces 3 and 4, the east and the maze, and one in three from palace 5 on (a bit
## less in the Great Palace, where many rooms have none). A palace the randomizer moved counts by its number.
const UPGRADED := {"WestA": 19, "DthMt": 24, "MazIs": 40, "EastA": 33,
	"PalcA": 22, "PalcB": 25, "PalcC": 37, "PalcD": 33, "PalcE": 40, "PalcF": 44, "PalcG": 60, "PalcH": 60}

const SOLID := 1
const FLOORS := 3                    # solid or one-way
const DEEP := 172                    # LIQUID_01: Link drowns. 173 is a swamp he wades, 174 a waterfall

## The settings of an entry in the table, each with a value of its sort ("last" can be a list as well), and those that
## the game's own entries cannot do without; in a new entry these two are of no use without the other
const SETTINGS := {"kinds": {"stand": "floor", "h": 16, "room": 64, "vers": [1], "roams": true, "last": true},
	"sources": {"kind": "MoblB", "most": 6, "copy": true}}
const NEEDED := ["h", "kind", "most"]
const WITH := {"stand": "h", "copy": "kind"}
const TALL := [8, 128]               # px an enemy can be high

## Who knows the upgraded variants: upgrades(kind, ver), entry(id) and row(id, x, y)
static var variants: Variant = EnemyVariant
static var _table := {}


static func table() -> Dictionary:
	if _table.is_empty():
		_table = _checked(SceneLoader.load_json(TABLE), JSON.parse_string(ModFiles.read(TABLE)))
	return _table


## What an adventure can have wrong here and ModFiles.Fit lets through: null, and the settings of an entry which the
## game's own does not have. It costs that one thing: the game's own counts, and where it has none, nothing.
static func _checked(t: Dictionary, own: Dictionary) -> Dictionary:
	for part: String in own:
		_check(t, part, own[part], own, "")
	for id: String in t.next.keys():
		_check(t.next, id, 2, own.next, "next > ")
	for part: String in SETTINGS:
		for id: String in t[part].keys():
			var e: Dictionary = t[part][id]
			var mine: Dictionary = own[part].get(id, {})
			var way := "%s > %s > " % [part, id]
			for k: String in SETTINGS[part]:
				if e.has(k) or mine.has(k) and k in NEEDED:
					_check(e, k, [1] if k == "last" and e.get(k) is Array else SETTINGS[part][k], mine, way)
			for k: String in WITH:
				if e.has(k) and not e.has(WITH[k]):
					e.erase(k)
					ModFiles.say("hard_extras.json: %s%s needs %s; it is left out" % [way, k, WITH[k]])
	return t


## `d[k]` has to be of the same sort as `like`
static func _check(d: Dictionary, k: String, like: Variant, own: Dictionary, way: String) -> void:
	var sort := ModFiles.Fit.kind(like)
	var fault := ""
	if ModFiles.Fit.kind(d.get(k)) != sort:
		fault = "has to be " + sort
	elif like is Array and not d[k].all(func(v: Variant) -> bool: return ModFiles.Fit.kind(v) == ModFiles.Fit.kind(like[0])):
		fault = "has to be a list of " + ("words" if like[0] is String else "numbers")
	elif k == "h" and (d.h < TALL[0] or d.h > TALL[1]):
		fault = "has to be a number from %d to %d" % TALL
	if fault == "":
		return
	if own.has(k):
		d[k] = own[k]
	else:
		d.erase(k)
	ModFiles.say("hard_extras.json: %s%s %s; %s" % [way, k, fault, "the game's own is used" if own.has(k) else "it is left out"])


## `rows` as _populate_spawns has them; the added ones come at the end, so that no other row changes its number.
static func add_rows(main: Node, rows: Array) -> Array:
	var room := str(main.current_room)
	if main.ow_encounter_type == 4 or not wanted_in(main, room):       # 4: the fairy, nobody else
		return rows
	var here := appearing(main, room, rows)
	var t := table()
	var enemies := 0
	var places := 0                      # taken by what the sources let in
	var models: Array[Dictionary] = []
	var last: Array[Dictionary] = []     # copied when there is nothing else
	var emitted: Array[Dictionary] = []  # and what comes out of a source when there is not even that
	var strong: Array[Dictionary] = []   # the strong list of this encounter, which is not the one to appear
	for s in here:
		var o := str(s.obj)
		if s.has("guard") or o in t.bosses or o in t.puzzles:
			return rows
		if s.get("_other_list", false):
			if _copyable(s) and not _is_last(s) and bool(s.get("strong", false)):
				strong.append(s)
		elif t.kinds.has(o):
			enemies += 1
			if _copyable(s):
				(last if _is_last(s) else models).append(s)
		elif t.sources.has(o):
			places += int(t.sources[o].get("most", 0))
			if t.sources[o].has("copy"):
				var e := s.duplicate()
				e["obj"] = t.sources[o].kind
				e["trigger"] = "PRXM"
				emitted.append(e)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s|%d|%d" % [room, int(SaveGame.file_seeds.get(SaveGame.quest_num, 0)), main.ow_encounter_type])
	var more := clampi((enemies + 1) >> 1, 1, MOST)
	if models.is_empty():
		models = last
	if models.is_empty() and not emitted.is_empty():
		models = emitted
		more = rng.randi_range(1, 2)
	more = mini(more, MOST_IN_ROOM - enemies - places)
	if models.is_empty() or more <= 0:
		return rows
	var ground := Ground.new(main, here)
	var out := rows.duplicate()
	_shuffle(models, rng)
	for i in more:
		var row := _one_more(room, models, strong, ground, rng, i)
		if row.is_empty():
			break                        # no good place is left
		row["_sdk"] = "%s_HARD%02X" % [room, i]
		row["_pr"] = room
		row["_pi"] = FIRST_ORDINAL + i
		row["_ovr"] = false              # neither shuffled nor an item's place
		out.append(row)
	return out


## Palaces, caves, encounters. With the randomizer's scenes a cave is what Link sees; the rest goes by the room's name.
static func wanted_in(main: Node, room: String) -> bool:
	if room.begins_with("_Town") or main.spawn_db.get("towns", {}).has(room):
		return false
	var all: Dictionary = main.spawn_db.get("rooms", {})
	if room.begins_with("_Palc") or int(all.get(room, {}).get("encounter", 0)) != 0:
		return true
	var shown := RandoData.scene_swap(room)
	return shown in table().caves or shown in table().roads or all.get(shown, {}).has("dark")


## The rows that count now, as the loop in _populate_spawns makes them: this quest's, and with what the randomizer puts
## there. Those of the encounter's other list are marked "_other_list".
static func appearing(main: Node, room: String, rows: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ord := {}
	for r in rows:
		var s: Dictionary = r
		var trig := RandoData.spawn_class(s)
		var dk := str(s.get("_sdk", ""))
		if dk == "":
			dk = "%s_%s%02X" % [room, trig, int(ord.get(trig, 0))]
			ord[trig] = int(ord.get(trig, 0)) + 1
		if not main.spawn_quest_ok(s):
			continue
		s = s.duplicate()
		if RandoData.active() and (not s.has("_pr") or bool(s.get("_ovr", true))):
			if RandoData.spawn_item_override.has(dk):
				continue
			s = _swapped(main, s, dk)
		if main.ow_encounter_type != 0 and bool(s.get("strong", false)) != (main.ow_encounter_type == 2):
			s["_other_list"] = true
		out.append(s)
	return out


## The enemy shuffle on one row: other kind and version, the settings of the row it is paired with, feet in the same place.
static func _swapped(main: Node, s: Dictionary, dk: String) -> Dictionary:
	var pair := RandoData.split_objver(RandoData.enemy_swap_objver(dk, "%s%02X" % [s.obj, int(s.get("ver", 1))]))
	if pair.size() != 2 or not main._rando_swap_ok(str(pair[0])):
		return s
	var was := RandoData.go_prop_size(str(s.obj))
	var now := RandoData.go_prop_size(str(pair[0]))
	var paired: Dictionary = main._rando_spawn_row(
		str(RandoData.rd("_Randomize_Enemy_Spawn" + dk + "_Spawn_Datakey_Randomized", dk)))
	var o := s if paired.is_empty() else paired.duplicate()
	var x := int(s.x) + (was.x >> 1) - (now.x >> 1)
	var y := int(s.y) + was.y - now.y
	if s.has("guard"):
		o["guard"] = s.guard
	if s.has("strong") or o.has("strong"):
		o["strong"] = bool(o.get("strong", false))
	o["obj"] = pair[0]
	o["ver"] = pair[1]
	o["x"] = x
	o["y"] = y
	return o


static func _copyable(s: Dictionary) -> bool:
	var k: Dictionary = table().kinds.get(str(s.obj), {})
	return k.has("stand") and (not k.has("vers") or _in(k.vers, int(s.get("ver", 1))))


static func _is_last(s: Dictionary) -> bool:
	var l: Variant = table().kinds[str(s.obj)].get("last", false)
	return _in(l, int(s.get("ver", 1))) if l is Array else bool(l)


## JSON's numbers are floats, which `in` does not find with an int
static func _in(list: Array, n: int) -> bool:
	return list.any(func(v: Variant) -> bool: return int(v) == n)


static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t


# ------------------------------------------------------------------ one of them

## A row for the extra number `i`: the models by turns, the next one when there is no place for the first. {} = none.
static func _one_more(room: String, models: Array[Dictionary], strong: Array[Dictionary], ground: Ground,
		rng: RandomNumberGenerator, i: int) -> Dictionary:
	var up := rng.randi_range(1, 100) <= chance_of_better(room)
	var order: Array[Dictionary] = []
	for j in models.size():
		order.append(models[(i + j) % models.size()])
	if up:                               # those first that have something to become
		var able := order.filter(func(s: Dictionary) -> bool: return _can_rise(room, s))
		order.assign(able + order.filter(func(s: Dictionary) -> bool: return not _can_rise(room, s)))
	for s in order:
		var row := s.duplicate()
		var at := ground.place(row, rng)
		if at.x < 0:
			continue
		row["x"] = at.x
		row["y"] = at.y
		if up:
			var better := _risen(room, row, strong, ground, rng)
			if not better.is_empty():
				row = better
				row["_up"] = true        # only to count them
		row.erase("_other_list")
		ground.take(row)
		return row
	return {}


static func chance_of_better(room: String) -> int:
	var key := room.substr(1, 5)
	var num: Variant = RandoData.rd(room + "_Dungeon_Num")
	if num != null and int(num) >= 1 and int(num) <= 8:
		key = "Palc" + "ABCDEFGH"[int(num) - 1]
	return UPGRADED.get(key, 40)


static func _can_rise(room: String, s: Dictionary) -> bool:
	return not _variants_for(room, s, 1 << 16).is_empty() or table().next.has(_key(s))


static func _key(s: Dictionary) -> String:
	return "%s:%d" % [s.obj, int(s.get("ver", 1))]


## The upgraded one for the plain `row`, which has its place: a variant, else its next version, else one of the strong
## list of a weak encounter. {} = there is none.
static func _risen(room: String, row: Dictionary, strong: Array[Dictionary], ground: Ground,
		rng: RandomNumberGenerator) -> Dictionary:
	var out := row.duplicate()
	var ids := _variants_for(room, row, ground.height_at(row))
	if not ids.is_empty():
		var v: Dictionary = variants.row(ids[rng.randi_range(0, ids.size() - 1)], int(row.x), int(row.y))
		if v.has("variant"):
			out.erase("pal")             # the variant brings its own
			out.merge(v, true)
			return out
	var next: Dictionary = table().next
	if next.has(_key(row)):
		out["ver"] = int(next[_key(row)])
		out.erase("pal")                 # that of the version tells it from the plain one
		return out
	if not strong.is_empty():
		out = strong[rng.randi_range(0, strong.size() - 1)].duplicate()
		var at := ground.place(out, rng)
		if at.x >= 0:
			out["x"] = at.x
			out["y"] = at.y
			out["strong"] = false        # it comes with the weak ones
			return out
	return {}


## The variants of this kind and version that may come here, where `height` px are free over the floor.
static func _variants_for(room: String, s: Dictionary, height: int) -> Array[String]:
	var out: Array[String] = []
	if s.has("variant"):
		return out                       # an adventure's own: it stays what it is
	var ids: Array = variants.upgrades(str(s.obj), int(s.get("ver", 1)))
	for id in ids:
		var e: Dictionary = variants.entry(id)
		var areas: Array = e.get("areas", [])
		if height < LOW and bool(e.get("not_low", false)) or not areas.is_empty() \
				and not areas.any(func(a: Variant) -> bool: return room.trim_prefix("_").begins_with(str(a))):
			continue
		out.append(str(id))
	return out


# ------------------------------------------------------------------ where they can stand

## The room in cells of 8 px, as Link's grids have it when the room's things are made.
class Ground:
	var w: int
	var h: int
	var solid: PackedInt32Array
	var liquid: PackedInt32Array
	var broken: PackedInt32Array         # cells that break or crumble
	var left: int                        # what the camera can show, in cells
	var right: int
	var top: int
	var bottom: int
	var open := PackedByteArray()        # cells Link can get to: 1
	var pit := false                     # he can fall to his death here
	var entries: Array[Rect2i] = []      # where he can come in, down to the floor there
	var taken: Array[Rect2i] = []        # by enemies: SPACING
	var kept: Array[Rect2i] = []         # by other things, with their distance in it: never
	var _danger := PackedInt32Array()    # deep liquid and spikes above and left of the cell (w + 1 a row)
	var _found := {}

	func _init(main: Node, rows: Array[Dictionary]) -> void:
		var pc: Player = main.player
		w = pc.solid_w
		h = pc.solid_h
		solid = pc.solid
		liquid = _whole(pc.liquid)
		broken = _whole(pc.break_tiles)
		left = maxi(0, GmView.cam_xl_min() >> 3)
		right = mini(w, GmView.cam_xr_max() >> 3)
		top = maxi(0, GmView.cam_yt_min() >> 3)
		bottom = mini(h, GmView.cam_yb_max() >> 3)
		_sum_danger(_whole(pc.spike))
		var seeds: Array[Vector2i] = []
		var ways_down: Array[Rect2i] = []
		for e in main.spawn_db.get("rooms", {}).get(main.current_room, {}).get("exits", []):
			_entry(main, e, seeds)
			if int(e.get("num", 0)) & 64:
				ways_down.append(main.exit_rect(e))
		for s in rows:
			_row(s, seeds)
		_fill(seeds)
		_find_pits(ways_down)

	func _whole(a: PackedInt32Array) -> PackedInt32Array:
		if a.size() == w * h:
			return a
		var o := PackedInt32Array()
		o.resize(w * h)
		return o

	func _sum_danger(spike: PackedInt32Array) -> void:
		_danger.resize((w + 1) * (h + 1))
		for r in h:
			var line := 0
			for c in w:
				line += int(liquid[r * w + c] == DEEP or spike[r * w + c] != 0)
				_danger[(r + 1) * (w + 1) + c + 1] = _danger[r * (w + 1) + c + 1] + line

	func _entry(main: Node, e: Dictionary, seeds: Array[Vector2i]) -> void:
		var land: Dictionary = main._landing_exit(e)
		var x := GameObj.gm_clamp(main._exit_clm(land, "spawn_x", -1) << 3, left << 3, (right << 3) - 16)
		var y := GameObj.gm_clamp(int(land.get("spawn_y", 0)) << 3, top << 3, (bottom << 3) - 32)
		var r := Rect2i(x, y, 16, 32)
		if main._exit_type(e) & main.EXIT_VERT1:      # he comes in as far along as he left the other room
			var ex: Rect2i = main.exit_rect(e)
			r.position.x = maxi(ex.position.x, left << 3)
			r.end.x = mini(ex.end.x, right << 3)
		for c in range(r.position.x >> 3, (r.end.x + 7) >> 3):
			var row := y >> 3
			while row < bottom and cell(c, row) & SOLID:
				row += 1
			seeds.append(Vector2i(c, row))
			while row < bottom and not cell(c, row) & FLOORS:
				row += 1
			r.end.y = maxi(r.end.y, row << 3)
		entries.append(r)

	func _row(s: Dictionary, seeds: Array[Vector2i]) -> void:
		var o := str(s.obj)
		var x := int(s.x)
		var y := int(s.y)
		var t := HardExtras.table()
		if o == "TorchA" or t.sources.has(o) or s.get("_other_list", false):
			return
		if o == "ElevA":                              # its whole shaft
			if not s.has("exit_data"):
				x <<= 3                               # these few rows count in cells (main, "ElevA")
			kept.append(Rect2i(x - 24, 0, 80, h << 3))
		elif t.kinds.has(o) and not o in t.traps:
			take(s)
			seeds.append(Vector2i((x + 8) >> 3, (y + 8) >> 3))
		elif x != 0 or y != 0:
			kept.append(Rect2i(x, y, 16, 32).grow(FROM_DANGER if o in t.traps else 8))

	func take(s: Dictionary) -> void:
		var k: Dictionary = HardExtras.table().kinds.get(str(s.obj), {})
		taken.append(Rect2i(int(s.x), int(s.y), 16, int(k.get("h", 16))))

	func cell(c: int, r: int) -> int:
		return solid[r * w + c] if c >= 0 and r >= 0 and c < w and r < h else 0

	func can_reach(c: int, r: int) -> bool:
		return c >= left and c < right and r >= top and r < bottom and open[r * w + c] != 0

	## Everything that hangs together with where he comes in and where the room's own enemies are. A block that breaks is
	## no wall.
	func _fill(seeds: Array[Vector2i]) -> void:
		open.resize(w * h)
		var todo := PackedInt32Array()
		for s in seeds:
			todo.append(s.y * w + s.x if s.x >= left and s.x < right and s.y >= top and s.y < bottom else -1)
		while not todo.is_empty():
			var i := todo[-1]
			todo.resize(todo.size() - 1)
			if i < 0 or open[i] or solid[i] & SOLID and not broken[i]:
				continue
			open[i] = 1
			var c := i % w
			var r := i / w
			todo.append(i - 1 if c > left else -1)
			todo.append(i + 1 if c < right - 1 else -1)
			todo.append(i - w if r > top else -1)
			todo.append(i + w if r < bottom - 1 else -1)

	func _find_pits(ways_down: Array[Rect2i]) -> void:
		for c in range(left, right):
			if can_reach(c, bottom - 1) and not ways_down.any(func(e: Rect2i) -> bool:
					return (c << 3) >= e.position.x and (c << 3) < e.end.x):
				pit = true
		for i in open.size():
			if open[i] and liquid[i] == DEEP:
				pit = true

	## The row of the floor under the open cell, -1 = what falls here falls into a pit, a liquid or a floor that breaks.
	func floor_under(c: int, r: int) -> int:
		while r < bottom:
			var i := r * w + c
			if solid[i] & FLOORS and not broken[i]:
				return r
			if liquid[i] == DEEP:
				return -1
			r += 1
		return -1

	## Free cells over the row `f` in both columns of a body at `c`.
	func free_over(c: int, f: int, bits := FLOORS) -> int:
		var r := f - 1
		while r >= top and not cell(c, r) & bits and not cell(c + 1, r) & bits:
			r -= 1
		return f - 1 - r

	func height_at(s: Dictionary) -> int:
		var c := int(s.x) >> 3
		var f := floor_under(c, (int(s.y) + 8) >> 3)
		return free_over(c, f) << 3 if f >= 0 else 0

	## No pit, deep liquid or spikes near the body `b`, and with a floor under it (`f`) none to walk into.
	func _is_safe(b: Rect2i, f := -1) -> bool:
		var c0 := clampi((b.position.x - FROM_DANGER) >> 3, 0, w)
		var c1 := clampi((b.end.x + FROM_DANGER + 7) >> 3, 0, w)
		var r0 := clampi((b.position.y - FROM_DANGER) >> 3, 0, h)
		var r1 := clampi((b.end.y + FROM_DANGER + 7) >> 3, 0, h)
		var n := w + 1
		if _danger[r1 * n + c1] - _danger[r0 * n + c1] - _danger[r1 * n + c0] + _danger[r0 * n + c0] != 0:
			return false
		if f >= 0:
			for c in range(maxi(c0, left), mini(c1, right)):
				if not cell(c, f - 1) & SOLID and floor_under(c, f - 1) < 0:
					return false
		for e in entries:
			if e.grow(FROM_ENTRY).intersects(b):
				return false
		return not kept.any(func(k: Rect2i) -> bool: return k.intersects(b))

	## The body's cells and one column beside it free, `rows` high from `r` on, and Link can get there.
	func _is_free(c: int, r: int, rows: int) -> bool:
		if c - 1 < left or c + 2 >= right or r < top:
			return false
		for y in range(r, r + rows):
			for x in range(c - 1, c + 3):
				if cell(x, y) != 0:
					return false
		return can_reach(c, r) and can_reach(c + 1, r + rows - 1)

	## A place for the enemy of this row, left and top as a row has them. (-1, -1) = none.
	func place(s: Dictionary, rng: RandomNumberGenerator) -> Vector2i:
		var k: Dictionary = HardExtras.table().kinds.get(str(s.obj), {})
		if not k.has("stand") or pit and k.get("roams", false):
			return Vector2i(-1, -1)
		var key := "%s %d %d" % [s.obj, int(s.x) if k.stand != "air" else 0, int(s.y)]
		if not _found.has(key):
			_found[key] = _places(s, k)
		for apart in SPACING:
			var good: Array = _found[key].filter(func(p: Vector2i) -> bool:
				var b := Rect2i(p, Vector2i(16, int(k.h))).grow(apart)
				return not taken.any(func(o: Rect2i) -> bool: return o.intersects(b)))
			if not good.is_empty():
				return good[rng.randi_range(0, good.size() - 1)]
		return Vector2i(-1, -1)

	func _places(s: Dictionary, k: Dictionary) -> Array[Vector2i]:
		var out: Array[Vector2i] = []
		var x := int(s.x)
		var y := int(s.y)
		var rows := int(k.h) >> 3
		if k.stand == "air":                          # where the room's own flies, further along
			for c in range(left, right):
				var b := Rect2i(c << 3, y, 16, int(k.h))
				if _is_free(c, y >> 3, rows + int(y & 7 != 0)) and _is_safe(b):
					out.append(b.position)
			return out
		var mc := (x + 8) >> 3
		if k.stand == "ceiling" and not cell(mc, (y >> 3) - 1) & SOLID and not cell(mc, y >> 3) & SOLID:
			for c in range(left, right):              # under leaves, which are only drawn: at the same height
				if _is_free(c, y >> 3, (DROP + 7) >> 3):
					_hanging(out, c, y >> 3, y)
			return out
		var bits := FLOORS                            # a one-way floor only if the room's own stands on one
		var mf := floor_under(mc, (y + 8) >> 3) if mc >= 0 and mc < w and y >= -8 else -1
		if mf < 0 or cell(mc, mf) & SOLID:
			bits = SOLID
		for c in range(left, right - 1):
			for f in range(top + 1, bottom):
				if k.stand == "ceiling":
					if cell(c, f - 1) & SOLID and cell(c + 1, f - 1) & SOLID and _is_free(c, f, DROP >> 3):
						_hanging(out, c, f, f << 3)
					continue
				if not cell(c, f) & bits or not cell(c + 1, f) & bits or broken[f * w + c] or broken[f * w + c + 1] \
						or not _is_free(c, f - rows, rows):
					continue
				if s.obj == "Myu_A" and liquid[(f - 1) * w + c] != 0:
					continue                          # too short to be seen there: Myu_init2.gml:38-61
				var b := Rect2i(c << 3, (f << 3) - int(k.h), 16, int(k.h))
				if k.has("room") and free_over(c, f) << 3 < int(k.room):
					continue
				if k.stand == "chain":
					b = _chained(c, f, x, y)
				if b.has_area() and _is_safe(b, f):
					out.append(b.position)
		return out

	func _hanging(out: Array[Vector2i], c: int, r: int, y: int) -> void:
		var f := floor_under(c, r)
		if f >= 0 and _is_safe(Rect2i(c << 3, y, 16, (f << 3) - y), f):
			out.append(Vector2i(c << 3, y))

	## A Stalfos hangs from the ceiling until Link is near (EnemyJumper._setup_chain): as far under it as the room's own,
	## with its way down to the floor `f` free.
	func _chained(c: int, f: int, x: int, y: int) -> Rect2i:
		var r := f - free_over(c, f)                  # the first free row
		if r <= top or (f - r) << 3 < 48:
			return Rect2i()
		var mc := clampi((x + 8) >> 3, 0, w - 1)
		var own := y >> 3
		while own >= top and not cell(mc, own) & FLOORS:
			own -= 1
		var under := y - ((own + 1) << 3) if own >= top else 16
		var at := mini((r << 3) + clampi(under, 16, 48), (f << 3) - 32)
		return Rect2i(c << 3, at, 16, (f << 3) - at)
