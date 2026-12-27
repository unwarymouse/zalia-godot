class_name RoomMap
## Where the rooms of an area stand on the map of the adventure (more/map.gd), in tiles. Nothing of it is saved: it is
## worked out from the doors, and the same adventure always gives the same map.

const GAP := Vector2i(40, 28)                  # between two rooms: the names, and where the doors at the edges lead
const WIDE := 2700                             # so wide are the rows of blocks, if none of them is wider: a whole area on one screen
const OUTSIDE := 4                             # so far from the room ends the line of a door that leads out of the area
## In which direction the room behind a door of each kind stands (RoomBook.Way). What lies behind a door in the middle
## goes below, as what a lift goes down to.
const STEPS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.DOWN, Vector2i.UP, Vector2i.DOWN, Vector2i.UP]


## The areas that there are: those of the game, then others that a person has made
static func areas(p: ModProject) -> Array:
	var out: Array = RoomBook.AREAS.keys()
	for r: String in RoomBook.all(p):
		if not RoomBook.area_of(r) in out:
			out.append(RoomBook.area_of(r))
	return out


static func rooms_of(p: ModProject, area: String) -> Array:
	return RoomBook.all(p).filter(func(r: String) -> bool: return RoomBook.area_of(r) == area)


## The map of a room without keeping it. ModProject keeps what it has read, twice: for the 150 rooms of the largest
## area that would be 200 MB. Not to be changed.
static func map_of(p: ModProject, room: String) -> Dictionary:
	var path := RoomBook.map_path(RoomBook.tile(p, room))
	var m = p._now[path] if p._now.has(path) else ModProject._parse(ModFiles.text(path))
	return m if m is Dictionary else {}


## The size of a room in tiles. The built-in files have it at both ends, and to read all of an area whole takes a second.
static func size_of(p: ModProject, room: String) -> Vector2i:
	var path := RoomBook.map_path(RoomBook.tile(p, room))
	if not p._now.has(path) and ModFiles.outside(path) == "":
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			var head := f.get_buffer(200).get_string_from_ascii().get_slice("\"layers\"", 0)
			f.seek(maxi(0, f.get_length() - 60))
			var foot := f.get_buffer(60).get_string_from_ascii()
			var out := Vector2i(_number_after(foot, "\"width\":"), _number_after(head, "\"height\":"))
			if out.x > 0 and out.y > 0:
				return out
	var m := map_of(p, room)
	return Vector2i(int(m.get("width", 64)), int(m.get("height", 32))).max(Vector2i.ONE)


static func _number_after(text: String, word: String) -> int:
	var at := text.rfind(word)
	return text.substr(at + word.length()).get_slice(",", 0).to_int() if at >= 0 else 0


## Every door that has a name -> {room, exit, to: the name of the door that it leads to, "OW" = the overworld,
## "" = nowhere}. One without a way of its own leads back to the first one that leads to it, as RoomBook.way_back says;
## here all of them are looked at once. Nobody leaves by a way in from above (main.gd _check_exits), whatever it names:
## its `to` is the door from which one arrives there.
static func doors(p: ModProject) -> Dictionary:
	var out := {}
	var back := {}
	for r: String in p.data(RoomBook.ROOMS).rooms:
		for e: Dictionary in RoomBook.exits(p, r):
			var n := str(e.get("name", ""))
			if n == "":
				continue
			var to: String = e.goto if e.get("goto") is String else ""
			if to != "" and to != n and not back.has(to):
				back[to] = n
			if not out.has(n) or n.left(-2) == r:      # a name that is there twice: as RoomBook.find_exit
				out[n] = {"room": r, "exit": e, "to": "OW" if to.begins_with("_OvrwA_") else to}
	var above := out.keys().filter(func(n: String) -> bool: return only_in(out[n].exit))
	var into := {}                             # way in from above -> the doors that lead to it
	for n: String in out:
		if out[n].exit.get("goto") == null:
			out[n].to = back.get(n, "")
		if out[n].to in above and not n in above:
			into.get_or_add(out[n].to, []).append(n)
	for n: String in above:
		var from: Array = into.get(n, [])
		if out[n].to != "OW" and not out[n].to in from:
			out[n].to = "" if from.is_empty() else from[0]
	return out


## Does one only arrive by this door?
static func only_in(e: Dictionary) -> bool:
	return RoomBook.way(e) == RoomBook.Way.FROM_ABOVE


## Where a door is in a room of this size: at the edges on the level where Link stands, for lifts and falls in the
## middle of their width, for others in their own middle
static func spot(e: Dictionary, size: Vector2i) -> Vector2:
	var level := clampf(RoomBook.number(e, "spawn_y") + 2, 0, size.y)
	var middle := clampf(RoomBook.number(e, "x") + RoomBook.number(e, "w", 2) / 2.0, 0, size.x)
	match RoomBook.way(e):
		RoomBook.Way.LEFT:
			return Vector2(0, level)
		RoomBook.Way.RIGHT:
			return Vector2(size.x, level)
		RoomBook.Way.LIFT_DOWN, RoomBook.Way.FALL:
			return Vector2(middle, size.y)
		RoomBook.Way.LIFT_UP, RoomBook.Way.FROM_ABOVE:
			return Vector2(middle, 0)
	return Vector2(middle, clampf(RoomBook.number(e, "y") + RoomBook.number(e, "h", 2) / 2.0, 0, size.y))


## Room -> its place. From the room with the most doors outwards; rooms that cannot be reached from there begin a new
## block. The blocks stand in rows, and those of a single room without any connection in rows of their own at the bottom.
static func layout(p: ModProject, area: String, all := doors(p)) -> Dictionary:
	var rooms := rooms_of(p, area)
	var ways := {}                             # room -> [[its door, the door on the other side], ...]
	var size := {}
	for r: String in rooms:
		ways[r] = []
		size[r] = size_of(p, r)
	for r: String in rooms:                    # in this order and not in that of the table, which Undo can change
		for e: Dictionary in RoomBook.exits(p, r):
			var n := str(e.get("name", ""))
			var to: String = all[n].to if all.has(n) and all[n].room == r else ""
			if all.has(to) and all[to].room != r and ways.has(all[to].room):
				ways[r].append([n, to])
				ways[all[to].room].append([to, n])     # a door that leads one way only joins them just as well
	var order := rooms.duplicate()
	var many := func(r: String) -> int: return RoomBook.exits(p, r).size()
	order.sort_custom(func(a: String, b: String) -> bool:
		return many.call(a) > many.call(b) if many.call(a) != many.call(b) else rooms.find(a) < rooms.find(b))
	var blocks := []
	var known := {}
	var wide := WIDE
	for r: String in order:
		if not known.has(r) and not ways[r].is_empty():
			blocks.append(_block(r, all, ways, size))
			known.merge(blocks[-1])
			wide = maxi(wide, bounds(blocks[-1]).size.x)
	var joined := blocks.size()
	for r: String in rooms:
		if ways[r].is_empty():
			blocks.append({r: Rect2i(Vector2i.ZERO, size[r])})
	var out := {}
	var at := Vector2i.ZERO
	var high := 0
	for i in blocks.size():
		var whole := bounds(blocks[i])
		if at.x > 0 and (at.x + whole.size.x > wide or i == joined):
			at = Vector2i(0, at.y + high + GAP.y * (2 if i <= joined else 1))
			high = 0
		for r: String in blocks[i]:
			out[r] = Rect2i(blocks[i][r].position - whole.position + at, size[r])
		at.x += whole.size.x + 2 * GAP.x       # the edges on both sides can lead somewhere else
		high = maxi(high, whole.size.y)
	return out


## Everything that hangs together with the room `start`, which stands at 0, 0
static func _block(start: String, all: Dictionary, ways: Dictionary, size: Dictionary) -> Dictionary:
	var out := {start: Rect2i(Vector2i.ZERO, size[start])}
	var todo: Array = ways[start].duplicate()
	var next := 0
	while next < todo.size():                  # near rooms before far ones, so that the ways stay short
		var w: Array = todo[next]
		var to: String = all[w[1]].room
		next += 1
		if not out.has(to):
			out[to] = _beside(out, all[w[0]], all[w[1]], size[to])
			todo.append_array(ways[to])
	return out


## The place for a room of this size that lies behind the door `here` and is entered by the door `there`: both on one
## level, or one below the other. If it is taken, the next free one in the same direction
static func _beside(places: Dictionary, here: Dictionary, there: Dictionary, size: Vector2i) -> Rect2i:
	var step: Vector2i = STEPS[RoomBook.way(here.exit)]
	var from: Rect2i = places[here.room]
	var out := Rect2i(from.position + Vector2i(spot(here.exit, from.size)) - Vector2i(spot(there.exit, size)), size)
	var past := from
	while past.has_area():
		match step:
			Vector2i.LEFT:
				out.position.x = past.position.x - GAP.x - size.x
			Vector2i.RIGHT:
				out.position.x = past.end.x + GAP.x
			Vector2i.UP:
				out.position.y = past.position.y - GAP.y - size.y
			_:
				out.position.y = past.end.y + GAP.y
		past = Rect2i()
		for r: Rect2i in places.values():
			if r.intersects(out.grow_individual(GAP.x, GAP.y, GAP.x, GAP.y)):
				past = r.merge(past) if past.has_area() else r
	return out


## The smallest rectangle around all places
static func bounds(places: Dictionary) -> Rect2i:
	var out := Rect2i()
	for r: Rect2i in places.values():
		out = out.merge(r) if out.has_area() else r
	return out


## What joins the doors: {a, b: names of the two doors, from, to: where they are on the map, in tiles, both: does it lead
## back as well, into: does one only arrive at a}. A connection that leads both ways is there once, and one that only leads one
## way begins where one leaves; one also leaves by a shut door that lets back who came in by it. `back` as in RoomBook.lets_back.
## Where a door leads out of the area, b is the door there or "OW", where it leads nowhere or to a door that is not there
## "", and `to` lies a little outside of the room.
static func lines(p: ModProject, _area: String, places: Dictionary, all := doors(p), back := {}) -> Array:
	var out := []
	var done := {}
	for r: String in places:
		for e: Dictionary in RoomBook.exits(p, r):
			var a := str(e.get("name", ""))
			if not all.has(a) or not is_same(all[a].exit, e):
				continue
			var b: String = all[a].to
			var shut := RoomBook.stays_shut(p, r, e)
			if shut and not (all.has(b) and b != a and all[b].to == a and _is_way_out(p, all[b])):
				if RoomBook.lets_back(p, e, back):
					shut = false                   # who came in by it goes on there
				else:
					b = ""                         # nobody leaves by it, and nobody comes from there
			var from := Vector2(places[r].position) + spot(e, places[r].size)
			var l := {"a": a, "b": b, "from": from, "to": _outside(from, places[r], STEPS[RoomBook.way(e)]), "both": false, "into": shut or only_in(e)}
			if all.has(b):
				var there: String = all[b].room
				if l.into and places.has(there):   # the line begins there
					continue
				l.both = all[b].to == a and not l.into and _is_way_out(p, all[b])
				if l.both and done.has(b):
					continue
				if places.has(there):
					l.to = Vector2(places[there].position) + spot(all[b].exit, places[there].size)
			elif b != "OW":
				l.b = ""
			done[a] = true
			out.append(l)
	return out


## Can Link ever leave by this door, one of doors()?
static func _is_way_out(p: ModProject, door: Dictionary) -> bool:
	return not only_in(door.exit) and not RoomBook.stays_shut(p, door.room, door.exit)


static func _outside(from: Vector2, room: Rect2i, step: Vector2i) -> Vector2:
	match step:
		Vector2i.LEFT:
			return Vector2(room.position.x - OUTSIDE, from.y)
		Vector2i.RIGHT:
			return Vector2(room.end.x + OUTSIDE, from.y)
		Vector2i.UP:
			return Vector2(from.x, room.position.y - OUTSIDE)
	return Vector2(from.x, room.end.y + OUTSIDE)
