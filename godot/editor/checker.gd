class_name Checker
extends RefCounted
## Menu File, "Look for problems": what RoomBook.problems finds, and what only shows when the whole adventure is looked
## at: rooms nobody gets to, palaces with too few keys, and places where Link may get stuck. Every part gives [[room, what
## is wrong], ...], room "" = none; for a place in it also [.., .., place as JumpReach counts it].
## Whoever makes the adventure has to be able to trust the list: what the tables do not tell is not said.

const ROOMS := RoomBook.ROOMS
const WORLD := "res://data/ow_world.json"
const MEETINGS := "res://data/ow_encounters.json"
## Among the rooms that `ways` leads to: the overworld
const OW := "OW"
const START := "start"                         # as `ways` has rooms: where a new game begins ...
const ON := "continue"                         # ... and every place that mod.json names for after a game over
const BY := "by "                              # ... and before the name of a shut door: where he gets who comes in by it


static func all(p: ModProject) -> Array:
	var lost := unreached(p)
	return RoomBook.problems(p) + lost + keys(p, lost) + overworld(p) + stuck(p)


# ------------------------------------------------------------------ the overworld
## What is wrong with it: ["", what, what OWBook.problems says of the place]
static func overworld(p: ModProject) -> Array:
	return OWBook.problems(p).map(func(e: Dictionary) -> Array: return ["", e.text, e])


## Where one gets into rooms from the overworld, as ow_world.json has it: the game makes that file from the map, and what
## somebody wrote into it by hand goes over that (ModFiles.text). Not p.data(WORLD): that is made from the map as it was
## saved last. Nothing in the editor writes this file.
static func world(p: ModProject) -> Dictionary:
	var made := OWBook.tables(p).ow_world({})
	var by_hand = ModProject._parse(ModFiles.read(p.file_of(WORLD)))
	return ModFiles.with_missing(ModFiles.changes(by_hand, p.own(WORLD)), made) if by_hand is Dictionary else made


# ------------------------------------------------------------------ rooms nobody gets to
static func _doors(rooms: Dictionary, room: String) -> Array:
	return RoomBook.tables(rooms[room].get("exits")) if rooms.get(room) is Dictionary else []


static func _tiles(db: Dictionary) -> Dictionary:
	return db.tiles if db.get("tiles") is Dictionary else {}


## door -> its room (main.gd _dest_room)
static func _owners(rooms: Dictionary) -> Dictionary:
	var out := {}
	for r: String in rooms:
		for e: Dictionary in _doors(rooms, r):
			out[str(e.get("name", ""))] = r
	return out


## The room of a door. One that does not exist: the game goes by the name, and into the room by its first door.
static func _room_of(owners: Dictionary, door: Variant) -> String:
	return str(owners.get(str(door), str(door).left(-2)))


## The doors by which he can leave a room (main.gd _check_exits): not by a "Way in from above", and by a lift only while he
## stands on one. `tiles` as in ROOMS, for the lifts; a room whose entities are not known has one.
static func _doors_out(rooms: Dictionary, room: String, tiles: Dictionary) -> Array:
	return _doors(rooms, room).filter(func(e: Dictionary) -> bool:
		match RoomBook.way(e):
			RoomBook.Way.FROM_ABOVE:
				return false
			RoomBook.Way.LIFT_DOWN, RoomBook.Way.LIFT_UP:
				var info: Dictionary = rooms[room]
				return info.get("spawns") == null and not tiles.has(str(info.get("tile", ""))) \
					or _rows({"rooms": rooms, "tiles": tiles}, room).any(func(row: Dictionary) -> bool: return row.get("obj") == "ElevA")
		return true)


## door without a way of its own -> [room, name] of the first door that leads to it: the game leads him back there
## (main.gd _backlink_exits)
static func _back(rooms: Dictionary) -> Dictionary:
	var blind := {}
	for r: String in rooms:
		for e: Dictionary in _doors(rooms, r):
			blind[str(e.get("name", ""))] = e.get("goto") == null
	var out := {}
	for r: String in rooms:
		for e: Dictionary in _doors(rooms, r):
			var to := str(e.get("goto"))
			var from := str(e.get("name", ""))
			if blind.get(to, false) and not out.has(to) and from != to:
				out[to] = [r, from]
	return out


## room -> the rooms its doors lead to, with OW among them if one leads to the overworld. A shut door counts as well:
## much in the game opens one. `shut` = func(room, door): is this one never opened? So does one that leads nowhere, as
## the game puts him on the overworld then. By a shut door of the kinds RoomBook.LETS_BACK goes on who came in by it, and
## nobody else: what leads in by it leads to BY + its name, and that to its room and to where the door leads.
static func ways(rooms: Dictionary, tiles := {}, shut := Callable()) -> Dictionary:
	var owners := _owners(rooms)
	var back := _back(rooms)
	var out := {}
	var exits := {}
	for r: String in rooms:
		exits[r] = _doors_out(rooms, r, tiles)
		for e: Dictionary in exits[r] if shut.is_valid() else []:
			if RoomBook.way(e) in RoomBook.LETS_BACK and shut.call(r, e):
				owners[str(e.get("name", ""))] = BY + str(e.get("name", ""))
	for r: String in rooms:
		var list := []
		for e: Dictionary in exits[r]:
			var name := str(e.get("name", ""))
			var stays_shut: bool = shut.is_valid() and shut.call(r, e)
			if stays_shut and not RoomBook.way(e) in RoomBook.LETS_BACK:
				continue
			var to := ""
			if e.get("goto") == null:
				to = _room_of(owners, back[name][1]) if back.has(name) else OW if stays_shut or RoomBook.number(e, "open", 1) != 0 else ""
			elif str(e.goto) == OW or str(e.goto).begins_with("_OvrwA_"):
				to = OW
			else:
				to = _room_of(owners, e.goto)
			if stays_shut:
				out[BY + name] = [r, to]
			elif (to == OW or rooms.has(to) or to.begins_with(BY)) and not to in list:
				list.append(to)
		var steps = rooms[r].get("exit_sequence") if rooms[r] is Dictionary else null
		if steps is Dictionary and steps.has("goto"):      # left by its doors in the right order (main.gd _travel_commit)
			list.append(_room_of(owners, steps.goto))
		out[r] = list
	return out


## `doors` = ways(rooms), with what else brings him into a room: START, ON, the places on the overworld, and going on after a game over
static func _graph(rooms: Dictionary, doors: Dictionary, mod: Dictionary, world: Variant, meetings: Variant) -> Dictionary:
	var out := doors.duplicate(true)
	var owners := _owners(rooms)
	for k: String in doors:
		if k.begins_with(BY):
			owners[k.trim_prefix(BY)] = k
	var start = mod.get("start")
	out[START] = [_room_of(owners, start if owners.has(start) else MenuDirector.EXIT_NAME_GAME_START)]
	var on: Dictionary = mod.continue if mod.get("continue") is Dictionary else {}
	out[ON] = on.values().map(func(door: Variant) -> String: return _room_of(owners, door))
	out[OW] = _entrances(world, meetings).map(func(e: Array) -> String: return e[1] if e[1] != "" and not doors.has(BY + e[0]) else _room_of(owners, e[0]))
	var towns := []
	for i in MenuDirector.TOWNS.size():
		towns.append(_room_of(owners, on.get(MenuDirector.TOWNS[i], MenuDirector.TOWN_EXITS[i])))
	for r: String in rooms:
		var palace := "ABCDEFGH".find(r.substr(5, 1)) if r.begins_with("_Palc") else -1
		if palace >= 0:
			out[r].append(_room_of(owners, on.get(r.left(6), MenuDirector.PALACE_EXITS[palace])))
		elif r.begins_with("_Town"):
			out[r].append_array(towns)
	return out


## Where the places of the overworld lead to (main.gd _enter_ow_cell), the hidden ones too, and the enemies on it:
## [[door, room], ...], room "" = that of the door
static func _entrances(world: Variant, meetings: Variant) -> Array:
	var out := []
	var cells = world.get("cells") if world is Dictionary else null
	for cell: Dictionary in RoomBook.tables(cells.values() if cells is Dictionary else null):
		var doors: Array = cell.access_rm if cell.get("access_rm") is Array else []
		var into: Array = cell.access_room if cell.get("access_room") is Array else []
		for i in doors.size():
			if doors[i] != null:
				out.append([str(doors[i]), str(into[i]) if i < into.size() and into[i] != null else str(cell.get("room", ""))])
	var fights = meetings.get("rooms") if meetings is Dictionary else null
	for r: Variant in fights.values() if fights is Dictionary else []:
		out.append([str(r) + "00", str(r)])
	return out


static func _reach(graph: Dictionary, from: Array) -> Dictionary:
	var seen := {}
	var todo := from.duplicate()
	while not todo.is_empty():
		var r: String = todo.pop_back()
		if graph.has(r) and not seen.has(r):
			seen[r] = true
			todo.append_array(graph[r])
	return seen


## ways() of the adventure as it is
static func _ways_now(p: ModProject) -> Dictionary:
	return ways(p.data(ROOMS).rooms, _tiles(p.data(ROOMS)), func(r: String, e: Dictionary) -> bool: return RoomBook.stays_shut(p, r, e))


## The shut doors out of which he gets again as something leads in by them (RoomBook.lets_back): name -> true
static func let_back(p: ModProject) -> Dictionary:
	var graph := _graph(p.data(ROOMS).rooms, _ways_now(p), p.data(ModProject.MOD), world(p), p.data(MEETINGS))
	var out := {}
	for k: String in _reach(graph, graph.keys().filter(func(from: String) -> bool: return not from.begins_with(BY))):
		if k.begins_with(BY):
			out[k.trim_prefix(BY)] = true
	return out


## New rooms that he never gets to, and rooms of the original that he got to there and does not any more.
static func unreached(p: ModProject) -> Array:
	var rooms: Dictionary = p.data(ROOMS).rooms
	var before: Dictionary = p.own(ROOMS).rooms
	var graph := func(doors: Dictionary) -> Dictionary: return _graph(rooms, doors, p.data(ModProject.MOD), world(p), p.data(MEETINGS))
	var doors := _ways_now(p)
	var now: Dictionary = graph.call(doors)
	var then := _reach(_graph(before, ways(before, _tiles(p.own(ROOMS))), {}, p.own(WORLD), p.own(MEETINGS)), [START, OW])
	# An adventure may begin in a room of its own and never lead to the overworld. Then he gets to none of the original's
	# rooms: nobody wants to read that. So those count as if he were on the overworld, only the new ones as it is.
	var somehow := _reach(now, [START, OW, ON])
	var truly := _reach(now, [START])
	# To 145 rooms of the original no door leads either. What brings him there is not known, so nothing is said of new
	# rooms behind them.
	var beyond := {}
	for r: String in doors:
		beyond[r] = doors[r].filter(func(to: String) -> bool: return to.begins_with(BY) or rooms.has(to) and not before.has(to))
	var perhaps := _reach(beyond, before.keys().filter(func(r: String) -> bool: return not then.has(r)))
	var lost := RoomBook.all(p).filter(func(r: String) -> bool:
		return then.has(r) and not somehow.has(r) if before.has(r) else not truly.has(r) and not perhaps.has(r))
	if lost.is_empty():
		return []
	# Where would he get to if every shut door were opened some time? The rest has no way at all.
	var all_open: Dictionary = graph.call(ways(rooms, _tiles(p.data(ROOMS))))
	var opened := _reach(all_open, [START])
	var opened_somehow := _reach(all_open, [START, OW, ON])
	return lost.map(func(r: String) -> Array:
		if (opened_somehow if before.has(r) else opened).has(r):
			return [r, "the only way to this room is a door that is shut, and nothing in its room opens it"]
		return [r, "no way leads to this room" + (" any more" if before.has(r) else "")])


# ------------------------------------------------------------------ keys
## Palaces with more locked doors than keys, if the original's is not so. A key counts in the palace where it is found
## (Player.add_key), those outside the palaces for all doors outside (Player.current_dungeon 0). The skull key opens
## every door, so where he may have it nothing is missing. In which order he finds them is not looked at.
## `lost` = what unreached() says, if it is known already
static func keys(p: ModProject, lost = null) -> Array:
	var l := locks(p, lost)
	var out := []
	for area: String in l.few:
		var n: Dictionary = l.now[area]
		var room := ""                         # where to look: the first with a door more or a key less
		for r: String in RoomBook.all(p):
			var a: Array = n.rooms.get(r, [0, 0, 0])
			var b: Array = l.then.get(area, {}).get("rooms", {}).get(r, [0, 0, 0])
			if room == "" and (a[0] > b[0] or a[1] < b[1] or a[2] < b[2]):
				room = r
		var where: String = RoomBook.AREAS.get(area, area)
		var text := "%d locked door%s %s, %s" % [n.doors, "" if n.doors == 1 else "s", "outside the palaces" if area == "" else ("in the " if where.begins_with("Great") else "in ") + where,
			"no key" if n.keys == 0 else "only %d key%s" % [n.keys, "" if n.keys == 1 else "s"]]
		if n.lost > 0:
			text += " (%d more where nobody gets to)" % n.lost
		out.append([room, text])
	return out


## What keys() goes by, also for the sentence in the tab Entities (Partners), so that both say the same: {now, then = the
## _locks of the adventure and of the original, few = the areas with too few keys, cut = rooms that nobody gets to}
static func locks(p: ModProject, lost = null) -> Dictionary:
	var out := {"now": {}, "then": _locks(p.own(ROOMS), {}), "few": [], "cut": {}}
	for e: Array in lost if lost != null else unreached(p):
		out.cut[e[0]] = true
	out.now = _locks(p.data(ROOMS), out.cut)
	for area: String in out.now:
		if out.now[area].skull > 0 and out.then.get(area, {}).get("skull", 0) == 0:
			out.few.clear()                    # one that he can fetch elsewhere than in the original
			break
		if _few(out.now[area]) > _few(out.then.get(area, {})):
			out.few.append(area)
	return out


## The palace where a key of this room counts, "" = outside
static func palace(room: String) -> String:
	return RoomBook.area_of(room) if room.begins_with("_Palc") else ""


## How many keys are missing
static func _few(n: Dictionary) -> int:
	return maxi(0, n.doors - n.keys) if not n.is_empty() and n.skull == 0 else 0


## area of a palace, "" = outside -> {doors, keys, skull: how many, lost: keys in the rooms `cut`, rooms: {room: the first
## three there}}. What stands in the rooms `cut` does not count: nobody gets there.
static func _locks(db: Dictionary, cut: Dictionary) -> Dictionary:
	var out := {}
	for r: String in db.rooms:
		var area := palace(r)
		var n: Dictionary = out.get_or_add(area, {"doors": 0, "keys": 0, "skull": 0, "lost": 0, "rooms": {}})
		var here := [0, 0, 0]
		for row: Dictionary in _rows(db, r):
			match row.get("obj"):
				"LoDoA":
					here[0] += 1 if RoomBook.number(row, "ver", 1) == 1 else 0
				"ItmD0":
					here[1] += 1
				"ItmK6":
					here[2] += 1
		if cut.has(r):
			n.lost += here[1]
			continue
		n.doors += here[0]
		n.keys += here[1]
		n.skull += here[2]
		n.rooms[r] = here
	return out


## The entities of a room in this table: its own, else those of the owner of its map (RoomBook.rows)
static func _rows(db: Dictionary, room: String) -> Array:
	var info = db.rooms.get(room)
	if not info is Dictionary:
		return []
	if info.get("spawns") != null:
		return RoomBook.tables(info.spawns)
	var t = _tiles(db).get(str(info.get("tile", "")))
	return RoomBook.tables(t.get("spawns")) if t is Dictionary else []


# ------------------------------------------------------------------ places where Link may get stuck
## In a room with one of these it cannot be known: they carry him, or put ground into the room or take it away
const MOVERS := ["ElevA", "PlatformA", "PlatformRaft", "PushA", "SpShA", "FaBlA", "BlckB", "Challenge_IntermittentPlatformSequence",
	"Challenge_PushableMatching1", "PushableRefresher", "Spawner_FallingBlock", "Balshot01", "Tyell", "TyellManager", "Eyenocc",
	"Kakusu005", "Kakusu009", "Kakusu014"]
const SWORD := 16                              # so far from a block that breaks he may strike it

var changed := []                              # the rooms that are not as in the original ...
var at := 0                                    # ... and how many of them are done
var found := []
var left_out := []                             # those of them that cannot be judged: not known (_ground_of), or he arrives nowhere
var _p: ModProject
var _used := {}                                # doors that lead somewhere from elsewhere: he comes in by them
var _now := {}                                 # the room that is looked at (_ground_of), {} = none
var _then := {}                                # the same room in the original, {} = there is none
var _set := {}                                 # which of the two it is just now
var _todo := []                                # places in it that are still to be looked at ...
var _seen := {}                                # ... and those that have been, as JumpReach.places gives them
var _pits := []                                # where he gets stuck in _now


func _init(project: ModProject) -> void:
	_p = project
	changed = RoomBook.all(_p).filter(func(r: String) -> bool: return RoomBook.is_mine(_p, r))
	if not changed.is_empty():
		_used = _led_to(_p)


static func stuck(p: ModProject) -> Array:
	var c := Checker.new(p)
	while not c.done():
		c.go_on(1000000)
	return c.found


func done() -> bool:
	return at >= changed.size()


## Goes on for about so many microseconds. One room can take seconds, so whoever has a window to keep alive calls this
## once a frame.
func go_on(usec: int) -> void:
	var end := Time.get_ticks_usec() + usec
	while not done() and Time.get_ticks_usec() < end:
		if _set.is_empty():
			_next_room()
		elif not _todo.is_empty():             # one place, as in JumpReach.places
			var c: Vector2i = _todo.pop_back()
			if c != JumpReach.OUT and not _seen.has(c):
				_seen[c] = JumpReach.next(_set.walls, _set.size, c, true, _set.doors, _set.up, _set.water, true)
				_todo.append_array(_seen[c])
		else:
			_all_seen()


func _next_room() -> void:
	var r: String = changed[at]
	_now = _ground_of(RoomBook.map(_p, r), RoomBook.exits(_p, r), RoomBook.rows(_p, r), _used, RoomBook.view_of(_p, r),
		func(e: Dictionary) -> bool: return RoomBook.stays_shut(_p, r, e))
	_then = {}
	if not RoomBook.is_new(_p, r):
		var db: Dictionary = _p.own(ROOMS)
		var tile := str(db.rooms[r].tile)
		var m = _p.own(RoomBook.map_path(tile))
		_then = _ground_of(m if m is Dictionary else {}, _doors(db.rooms, r), _rows(db, r), {}, RoomBook.view_number(_p.own_at(RoomBook.VIEW, [tile], 1)))
	# With the ground, the doors and the arrivals of the original there is nothing to be found that is not so there as well.
	var there: Array = _then.get("from", [])
	if _now.is_empty() or ["walls", "size", "water", "doors", "up", "known"].all(func(k: String) -> bool: return _now[k] == _then.get(k)) \
			and _now.from.all(func(c: Vector2i) -> bool: return c in there) and _now.from.is_empty() == there.is_empty():
		at += 1
	elif not _now.known or _now.from.is_empty():
		left_out.append(r)
		at += 1
	else:
		_look_at(_now)


func _look_at(ground: Dictionary) -> void:
	_set = ground
	_todo = ground.from.duplicate()
	_seen = {}


func _all_seen() -> void:
	var places := JumpReach.stuck(_seen)
	if is_same(_set, _now):
		_pits = _together(places, _seen)
		if not _pits.is_empty() and _then.get("known", false):
			_look_at(_then)                    # is it so in the original as well?
			return
	else:
		var down := Vector2i(0, _now.size.y - _then.size.y)      # a room gets higher and lower at its top
		var old := {}
		for c: Vector2i in places:
			old[c + down] = true
		_pits = _pits.filter(func(pit: Array) -> bool: return not pit.any(func(c: Vector2i) -> bool: return old.has(c)))
	var spots := _pits.map(_middle)
	spots.sort()                               # from left to right
	for c: Vector2i in spots:
		found.append([changed[at], "Link may get stuck around column %d, row %d" % [c.x, c.y], c])
	_set = {}
	at += 1


## Places beside each other, or with a way from one to the other, belong together.
static func _together(places: Array, all_of_them: Dictionary) -> Array:
	var near := {}
	for c: Vector2i in places:
		near[c] = []
	for c: Vector2i in places:
		var others: Array = all_of_them[c].duplicate()
		for dx: int in [-1, 0, 1]:
			for dy: int in [-1, 0, 1]:
				others.append(c + Vector2i(dx, dy))
		for to: Vector2i in others:
			if near.has(to) and to != c:
				near[c].append(to)
				near[to].append(c)
	var out := []
	var had := {}
	for c: Vector2i in places:
		if had.has(c):
			continue
		var one := []
		var todo := [c]
		while not todo.is_empty():
			var to: Vector2i = todo.pop_back()
			if not had.has(to):
				had[to] = true
				one.append(to)
				todo.append_array(near[to])
		out.append(one)
	return out


## The one of these places that lies nearest to the middle of them all
static func _middle(pit: Array) -> Vector2i:
	var mid := Vector2.ZERO
	for c: Vector2i in pit:
		mid += Vector2(c) / pit.size()
	var best: Vector2i = pit[0]
	for c: Vector2i in pit:
		if Vector2(c).distance_squared_to(mid) < Vector2(best).distance_squared_to(mid):
			best = c
	return best


## What JumpReach needs to know of a room: {walls, size, water, doors: that take him at once, up: that he can also pass, from:
## where he comes in, known: false = something in the room changes the ground or carries him, so it cannot be judged}, {} =
## the map cannot be read. `used` = the doors by which he comes in; if none of the room is among them, all count. `view` =
## RoomBook.view_of, `shut` = func(door): does it stay shut?
static func _ground_of(m: Dictionary, exits: Array, rows: Array, used: Dictionary, view := 1, shut := Callable()) -> Dictionary:
	if ModFiles.map_fault(m) != "" or RoomBook.number(m, "width") <= 0 or RoomBook.number(m, "height") <= 0:
		return {}
	var known := not rows.any(func(row: Dictionary) -> bool: return row.get("obj") in MOVERS)
	var walls := RoomBook.walls_of(m)
	var size := Vector2i(int(m.width), int(m.height))
	var water := PackedByteArray()             # deep: he drowns as soon as the middle of his feet is in it (JumpReach._drowns)
	var doors := _outside(size)
	var up := []
	for l: Dictionary in m.layers:
		var tags := str(l.get("name", ""))
		if not RoomBook.is_drawn(l) or l.data.size() != walls.size():
			continue
		if "BURNABLE" in tags and l.data.any(func(t: Variant) -> bool: return int(t) != 0):
			known = false                      # bushes that are walls until they are burnt (scene_loader.gd)
		if "BREAK_" in tags:                   # He may break it or fall through it: he passes, and is not stuck beside it.
			for a in _areas(l.data, size):
				up.append(a.grow_individual(SWORD, SWORD, SWORD, 0))
			for i in walls.size():
				if int(l.data[i]) != 0 and walls[i] == 1:
					walls[i] = 2
		if "LIQUID_01" in tags:
			water.resize(walls.size())
			for i in walls.size():
				if int(l.data[i]) != 0:
					water[i] = 1
	for e: Dictionary in exits:
		if shut.is_valid() and shut.call(e) or not RoomBook.can_leave(e, m, view):
			continue
		match RoomBook.way(e):
			RoomBook.Way.LEFT, RoomBook.Way.RIGHT, RoomBook.Way.FALL:
				doors.append(RoomBook.exit_area(e, size))
			RoomBook.Way.DOOR:
				up.append(RoomBook.exit_area(e, size))
			# A lift takes him only while he stands on one (main.gd _check_exits), and by a "Way in from above" he never leaves.
	var of_use := exits.filter(func(e: Dictionary) -> bool: return used.has(str(e.get("name", ""))))
	var from: Array[Vector2i] = []
	for e: Dictionary in of_use if not of_use.is_empty() else exits:
		var him := Vector2i(RoomBook.arrival(e, size, view).position)
		var c := Vector2i(him.x >> 3, (him.y >> 3) + 4)
		if not JumpReach.has_room(walls, size, c):
			continue
		if JumpReach._ground(walls, size, JumpReach.body(c)):
			from.append(c)
		else:                                  # he comes in in the air
			for steer: int in [-1, 0, 1]:
				JumpReach._fly(walls, size, him, Motion44.new(), steer, 0, from, doors, water, true)
	return {"walls": walls, "size": size, "water": water, "doors": doors, "up": up, "from": from, "known": known}


## Whoever falls out of the room dies, or leaves by the door he came in by (main.gd _out_of_bounds_fail_safe). Either way
## he is not stuck.
static func _outside(size: Vector2i) -> Array:
	var far := 2000
	return [Rect2(-far, size.y * 8 + 8, size.x * 8 + 2 * far, far), Rect2(-far, -far, far - 8, size.y * 8 + 2 * far),
		Rect2(size.x * 8 + 8, -far, far, size.y * 8 + 2 * far)]


## Where a layer has tiles, as few rectangles in pixels
static func _areas(data: Array, size: Vector2i) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var open := {}                             # [first column, width] -> the rectangle that ends in the row above
	for y in size.y + 1:
		var now := {}
		var x := 0
		while y < size.y and x < size.x:
			var from := x
			while x < size.x and int(data[y * size.x + x]) != 0:
				x += 1
			if x > from:
				var k := [from, x - from]
				now[k] = open.get(k, Rect2(from * 8, y * 8, (x - from) * 8, 0)).grow_individual(0, 0, 0, 8)
				open.erase(k)
			x += 1
		out.append_array(open.values())
		open = now
	return out


## The doors by which he can come into a room: name -> true
static func _led_to(p: ModProject) -> Dictionary:
	var rooms: Dictionary = p.data(ROOMS).rooms
	var owners := _owners(rooms)
	var out := {}
	for r: String in rooms:
		for e: Dictionary in _doors_out(rooms, r, _tiles(p.data(ROOMS))):
			if e.get("goto") != null:
				out[str(e.goto)] = true
	for door: Array in _back(rooms).values():
		out[door[1]] = true
	var mod: Dictionary = p.data(ModProject.MOD)
	var on = mod.get("continue")
	for door: Variant in [mod.get("start"), MenuDirector.EXIT_NAME_GAME_START] + MenuDirector.PALACE_EXITS + MenuDirector.TOWN_EXITS + (on.values() if on is Dictionary else []):
		out[str(door)] = true
	for e: Array in _entrances(world(p), p.data(MEETINGS)):
		out[e[0]] = true
	for door: String in out.keys():            # one that is not there: he comes in by the first (main.gd _find_exit)
		if not owners.has(door):
			var first := _doors(rooms, door.left(-2))
			if not first.is_empty():
				out[str(first[0].get("name", ""))] = true
	return out
