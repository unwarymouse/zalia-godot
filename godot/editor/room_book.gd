class_name RoomBook
## Rooms, their maps and their doors, as the tables of the game have them, read and changed through a ModProject.
##
## A room (spawns.json rooms) has a name like _WestA_3B, the map file it shows ("tile"), its exits and, if it is
## not the owner of that map, its own list of entities; the owner's list stands under tiles. Several rooms can
## show one map.

const ROOMS := "res://data/spawns.json"
const MUSIC := "res://data/music.json"
const SKY := "res://data/scene_backdrop.json"
const NAMES := "res://data/room_area_names.json"
const AREAS := {"WestA": "Western Hyrule", "EastA": "Eastern Hyrule", "DthMt": "Death Mountain", "MazIs": "Maze Island",
	"TownA": "Towns", "TownB": "Town of the Bulblins", "PalcA": "Palace 1", "PalcB": "Palace 2", "PalcC": "Palace 3",
	"PalcD": "Palace 4", "PalcE": "Palace 5", "PalcF": "Palace 6", "PalcG": "Great Palace", "PalcH": "Palace 8"}
## Rooms with a scene of their own in the program
const SPECIAL := {"_PalcG_36": "the fight with the shadow", "_WestA_00": "the start and the ending", "_WestA_3B": "Zelda asleep",
	"_WestA_49": "the stone head and its reward", "_TownA_54": "the stone head in the chimney room", "_TownA_57": "a chimney",
	"_TownA_6E": "a chimney", "_EastA_59": "the fountain of Nabooru"}
const MARKER := "ts_tile_marker_1a_8x8"
const TILE := 8

## The kinds of exits: [name, number of the first one, type]
enum Way { LEFT, RIGHT, DOOR, LIFT_DOWN, LIFT_UP, FALL, FROM_ABOVE }
const WAYS := ["Left edge", "Right edge", "Door", "Lift down", "Lift up", "Falls out below", "Comes from above"]
const FIRST := [32, 16, 0, 64, 128, 64, 128]
const TYPE := [0, 0, 16, 32, 32, 0x40000, 0]


static func area_of(room: String) -> String:
	return room.substr(1, 5)


## A whole number out of a room, a door or an entity. One that a person wrote may lack it: then what the game takes
static func number(of: Dictionary, key: String, otherwise := 0) -> int:
	var v = of.get(key)
	return int(v) if v is float or v is int else otherwise


## What is written as a table in a list, and nothing else that may stand there
static func tables(list: Variant) -> Array:
	if not list is Array:
		return []
	var good := func(e: Variant) -> bool: return e is Dictionary
	return list if list.all(good) else list.filter(good)


static func all(p: ModProject) -> Array:
	var out: Array = p.data(ROOMS).rooms.keys()
	out.sort_custom(func(a: String, b: String) -> bool:
		return a.substr(7).hex_to_int() < b.substr(7).hex_to_int() if a.left(7) == b.left(7) else a < b)
	return out


static func exists(p: ModProject, room: String) -> bool:
	return p.data(ROOMS).rooms.has(room)


static func is_new(p: ModProject, room: String) -> bool:
	return not p.own(ROOMS).rooms.has(room)


static func is_mine(p: ModProject, room: String) -> bool:
	if is_new(p, room) or p.at(ROOMS, ["rooms", room]) != p.own_at(ROOMS, ["rooms", room]):
		return true
	var t := tile(p, room)
	if p.at(ROOMS, ["tiles", t]) != p.own_at(ROOMS, ["tiles", t]):
		return true
	return p.is_mine(map_path(t))


static func tile(p: ModProject, room: String) -> String:
	return str(p.at(ROOMS, ["rooms", room, "tile"], ""))


## Key of its name in the table for the pause menu
static func name_key(room: String) -> String:
	return "_%s_:%d" % [area_of(room), room.substr(7).hex_to_int()]


static func map_path(t: String) -> String:
	return SceneLoader.scene_json_path(t)


static func map(p: ModProject, room: String) -> Dictionary:
	var m = p.data(map_path(tile(p, room)))
	return m if m is Dictionary else {}


## The rooms that show the map `t`
static func users(p: ModProject, t: String) -> Array:
	var out := []
	for r in p.data(ROOMS).rooms:
		if tile(p, r) == t:
			out.append(r)
	return out


# ------------------------------------------------------------------ entities
## Where the list of entities of this room stands
static func rows_keys(p: ModProject, room: String) -> Array:
	var t := tile(p, room)
	if p.at(ROOMS, ["rooms", room, "spawns"]) != null or p.at(ROOMS, ["tiles", t, "room"]) != room:
		return ["rooms", room, "spawns"]
	return ["tiles", t, "spawns"]


static func rows(p: ModProject, room: String) -> Array:
	var r = p.at(ROOMS, rows_keys(p, room))
	if r == null:                              # it shows those of the owner of its map
		r = p.at(ROOMS, ["tiles", tile(p, room), "spawns"], [])
	return tables(r)


static func put_rows(p: ModProject, room: String, list: Array) -> void:
	p.put(ROOMS, rows_keys(p, room), list)


## Does it stand wholly outside the room with the map `m`?
static func row_beyond(row: Dictionary, m: Dictionary) -> bool:
	var whole := Rect2(0, 0, int(m.width) * TILE, int(m.height) * TILE)
	return not whole.has_point(EntityBook.place(row)) and not whole.intersects(EntityBook.area(row))


# ------------------------------------------------------------------ exits
static func exits(p: ModProject, room: String) -> Array:
	return tables(p.at(ROOMS, ["rooms", room, "exits"]))


static func put_exits(p: ModProject, room: String, list: Array) -> void:
	p.put(ROOMS, ["rooms", room, "exits"], list)


static func way(e: Dictionary) -> int:
	var num := number(e, "num")
	var type := number(e, "type")
	if num & 16:
		return Way.RIGHT
	if num & 32:
		return Way.LEFT
	if num & 64:
		return Way.LIFT_DOWN if type & 32 else Way.FALL
	if num & 128:
		return Way.LIFT_UP if type & 32 else Way.FROM_ABOVE
	return Way.DOOR


## Its rectangle in pixels (main.gd exit_rect)
static func exit_area(e: Dictionary) -> Rect2:
	return Rect2(number(e, "x") * TILE, number(e, "y") * TILE, number(e, "w", 2) * TILE, number(e, "h", 2) * TILE)


## Where Link stands when he comes in by it: his 16 x 32 pixels (main.gd _set_pc_spawn_xy)
static func arrival(e: Dictionary) -> Rect2:
	return Rect2((number(e, "spawn_x") - 1) * TILE, number(e, "spawn_y") * TILE, 16, 32)


## [room, exit] with this name, [] = nowhere
static func find_exit(p: ModProject, exit_name: String) -> Array:
	var rooms: Dictionary = p.data(ROOMS).rooms
	var guess := exit_name.left(-2)
	for r: String in [guess] + (rooms.keys() if not rooms.has(guess) else []):
		for e: Dictionary in exits(p, r):
			if e.get("name") == exit_name:
				return [r, e]
	return []


## What to say of a door (%s) that lies wholly outside the room with the map `m`, or whose place where Link arrives
## does; "" = nothing. The doors at the sides stand beside the room, in the original up to one tile away from it.
static func exit_beyond(e: Dictionary, m: Dictionary) -> String:
	var whole := Rect2(0, 0, int(m.width) * TILE, int(m.height) * TILE).grow(2 * TILE)
	if not whole.intersects(exit_area(e).abs()):
		return "the door %s lies outside the room"
	return "" if whole.intersects(arrival(e)) else "Link arrives outside the room at the door %s"


## The door that leads to the one with this name, "" = none. The game leads a door without a way of its own back
## to it (main.gd _backlink_exits; the first one counts).
static func way_back(p: ModProject, exit_name: String) -> String:
	for r: String in p.data(ROOMS).rooms:
		for e: Dictionary in exits(p, r):
			if e.get("goto") is String and e.goto == exit_name and e.get("name", "") != exit_name:
				return str(e.get("name", ""))
	return ""


## The floor under the column `c` (in tiles): the row of the lowest ground with room for Link above it
static func floor_at(m: Dictionary, c: int) -> int:
	var walls := walls_of(m)
	var w := int(m.width)
	var h := int(m.height)
	c = clampi(c, 0, w - 1)
	for r in range(h - 1, 4, -1):
		if walls[r * w + c] != 0 and range(1, 5).all(func(i: int) -> bool: return walls[(r - i) * w + c] == 0):
			return r
	return mini(h, 27)


static func new_exit(p: ModProject, room: String, kind: int, at := Vector2i(-1, -1)) -> Dictionary:
	var m := map(p, room)
	var w := int(m.get("width", 64))
	var h := int(m.get("height", 32))
	var used := exits(p, room).map(func(e: Dictionary) -> int: return number(e, "num"))
	var num: int = FIRST[kind]
	while used.has(num):
		num += 1
	var e := {"name": "%s%02X" % [room, num], "num": num, "type": TYPE[kind], "x": -2, "y": -32, "w": 2, "h": h + 64,
		"spawn_x": 2, "spawn_y": 0, "goto": null, "open": 1}
	var c := at.x if at.x >= 0 else w / 2
	match kind:
		Way.LEFT:
			e.spawn_y = floor_at(m, 2) - 4
		Way.RIGHT:
			e.merge({"x": w + 1, "spawn_x": w - 4, "spawn_y": floor_at(m, w - 4) - 4}, true)
		Way.DOOR:
			var ground := at.y if at.y >= 0 else floor_at(m, c)
			e.merge({"x": c, "y": ground - 4, "h": 4, "spawn_x": c + 1, "spawn_y": ground - 4}, true)
		Way.LIFT_DOWN, Way.FALL:
			e.merge({"x": clampi(c - 4, 0, w - 8), "y": h - 1, "w": 8, "h": 16, "spawn_x": c - 1, "spawn_y": h - 5}, true)
		Way.LIFT_UP, Way.FROM_ABOVE:
			e.merge({"x": clampi(c - 4, 0, w - 8), "y": -15, "w": 8, "h": 16, "spawn_x": c - 1, "spawn_y": 5}, true)
	return e


## The lift that belongs to an exit of the kind Way.LIFT_*
static func lift_for(m: Dictionary, e: Dictionary) -> Dictionary:
	var x := (int(e.x) + 4) * TILE
	var down := int(e.num) & 64 != 0
	var y := (int(m.height) - 1) * TILE - 96 if down else floor_at(m, int(e.x) + 4) * TILE - 48
	return {"obj": "ElevA", "id": 196, "ver": 1, "x": x, "y": y, "trigger": "PRIO", "exit_data": "%02X" % int(e.num)}


static func connect_exits(p: ModProject, a: String, b: String) -> void:
	p.begin("Connect doors")
	for pair: Array in [[a, b], [b, a]]:
		var at := find_exit(p, pair[0])
		if not at.is_empty():
			set_exit(p, at[0], pair[0], {"goto": pair[1]})
	p.commit()


static func set_exit(p: ModProject, room: String, exit_name: String, new: Dictionary) -> void:
	var list := exits(p, room).duplicate(true)
	for e in list:
		if e.get("name") == exit_name:
			e.merge(new, true)
	put_exits(p, room, list)


## Changes the door for a room that has `more` rows more (less than 0: fewer). Rows count from the ground, only a side
## door that reaches the upper edge still does so. What would lie above that edge is cut off, but one row stays in
## the room. True = it had to be cut
static func raise_exit(e: Dictionary, more: int) -> bool:
	if way(e) in [Way.LIFT_UP, Way.FROM_ABOVE]:
		return false                           # these belong to the upper edge
	var was := number(e, "y")
	var top := was if way(e) in [Way.LEFT, Way.RIGHT] and was <= 0 else was + more
	var end := was + number(e, "h", 2) + more
	var least := mini(was, 0)
	var cut := top < least or end < 1
	e.y = maxi(top, least)
	e.h = maxi(end, 1) - int(e.y)
	var foot := number(e, "spawn_y")
	e.spawn_y = maxi(foot + more, -4)              # the highest in the original
	return cut


# ------------------------------------------------------------------ maps
static func walls_layer(m: Dictionary) -> int:
	for i in m.layers.size():
		if str(m.layers[i].name).begins_with("SOLIDS"):
			return i
	return -1


## 0 = free, 1 = wall, 2 = ground that can be jumped through from below
static func walls_of(m: Dictionary) -> PackedInt32Array:
	var out := PackedInt32Array()
	out.resize(int(m.width) * int(m.height))
	var l := walls_layer(m)
	if l >= 0:
		var data: Array = m.layers[l].data
		for i in mini(data.size(), out.size()):
			if int(data[i]) != 0:
				out[i] = ((int(data[i]) - 1) & SceneLoader.GID_MASK) & 255
	return out


static func is_drawn(layer: Dictionary) -> bool:
	return layer.get("type") == "tilelayer" and SceneLoader._classify(str(layer.name).split(",")[0].strip_edges(), false) == "draw"


## [firstgid, name of the picture] of the map, in order
static func banks(m: Dictionary) -> Array:
	var out := []
	for s in m.tilesets:
		out.append([int(s.get("firstgid", 1)), SceneLoader._tileset_name(s)])
	out.sort()
	return out


## A tile without the numbers of this one map: [picture, its number in it, flips], [] = no tile
static func code(m_banks: Array, raw: int) -> Array:
	if raw == 0:
		return []
	var gid := raw & SceneLoader.GID_MASK
	var i := m_banks.size() - 1
	while i > 0 and m_banks[i][0] > gid:
		i -= 1
	return [m_banks[i][1], gid - m_banks[i][0], raw & ~SceneLoader.GID_MASK]


## The number for a tile in this map. The picture is added to the map if it does not have it.
static func raw(p: ModProject, path: String, c: Array) -> int:
	if c.is_empty():
		return 0
	var m: Dictionary = p.data(path)
	for b in banks(m):
		if b[1] == c[0]:
			return (b[0] + int(c[1])) | int(c[2])
	var first := 1
	for b in banks(m):
		first = maxi(first, b[0] + 256)
	var list: Array = m.tilesets.duplicate(true)
	list.append({"firstgid": first, "source": "../tiled/%s.tsx" % c[0]})
	p.put(path, ["tilesets"], list)
	return (first + int(c[1])) | int(c[2])


static func empty_data(m: Dictionary) -> Array:
	var out := []
	out.resize(int(m.width) * int(m.height))
	out.fill(0)
	return out


static func new_layer(m: Dictionary, layer_name: String) -> Dictionary:
	return {"data": empty_data(m), "height": int(m.height), "id": int(m.get("nextlayerid", 200)), "name": layer_name, "opacity": 1,
		"type": "tilelayer", "visible": true, "width": int(m.width), "x": 0, "y": 0}


## Where a layer with this name belongs: those behind Link from far to near, then those in front of him
static func layer_place(m: Dictionary, layer_name: String) -> int:
	var rank := func(n: String) -> int:
		var depth := n.substr(2, 2).to_int()
		return depth + 100 if n.begins_with("FG") else -depth
	var out := 0
	for i in m.layers.size():
		if is_drawn(m.layers[i]) and rank.call(str(m.layers[i].name)) <= rank.call(layer_name):
			out = i + 1
	return out


## The map in another size. What is there keeps its place counted from the lower left corner, the colour table
## (it stands in the upper left corner) its own.
static func resized(m: Dictionary, w: int, h: int) -> Dictionary:
	var out := m.duplicate(true)
	var w0 := int(m.width)
	var h0 := int(m.height)
	out.width = w
	out.height = h
	for l in out.layers:
		if l.get("type") != "tilelayer":
			continue
		var from: Array = l.data
		var plain := is_drawn(l) or str(l.name).begins_with("SOLIDS")
		var down := h - h0 if plain else 0
		var to := []
		to.resize(w * h)
		to.fill(0)
		for r in h:
			var r0 := r - down
			if r0 < 0 or r0 >= h0:
				continue
			for c in mini(w, w0):
				to[r * w + c] = from[r0 * w0 + c]
		l.data = to
		l.width = w
		l.height = h
	return out


## The same map with nothing in it but a floor, which is made of the piece of ground that the map itself has
## most often: two tiles wide, up to five deep, in all its layers.
static func emptied(m: Dictionary) -> Dictionary:
	var out := m.duplicate(true)
	var w := int(m.width)
	var h := int(m.height)
	var ground := _ground(m)
	for l in out.layers:
		if is_drawn(l) or str(l.name).begins_with("SOLIDS"):
			l.data = empty_data(m)
	var s := walls_layer(out)
	var wall := 2
	for b in banks(m):
		if b[1] == MARKER:
			wall = b[0] + 1
	for r in range(h - 5, h):
		for c in w:
			if s >= 0:
				out.layers[s].data[r * w + c] = wall
			if not ground.is_empty():
				var d := r - (h - 5)
				var deep := int(ground.deep)
				var from: int = d if d < deep else deep - 2 + (d - deep) % 2
				for i: int in ground.tiles:
					out.layers[i].data[r * w + c] = ground.tiles[i][from * 2 + c % 2]
	return out


## {deep: rows, tiles: {layer: two tiles for each row}}, {} = no ground
static func _ground(m: Dictionary) -> Dictionary:
	var walls := walls_of(m)
	var w := int(m.width)
	var h := int(m.height)
	var drawn := range(m.layers.size()).filter(func(i: int) -> bool: return is_drawn(m.layers[i]))
	var found := {}
	var best := ""
	var most := 0
	for r in range(1, h - 1):
		for c in range(0, w - 1, 2):
			if walls[(r - 1) * w + c] != 0 or walls[(r - 1) * w + c + 1] != 0:
				continue
			var deep := 0
			while deep < 5 and r + deep < h and walls[(r + deep) * w + c] == 1 and walls[(r + deep) * w + c + 1] == 1:
				deep += 1
			if deep < 2:
				continue
			var tiles := {}
			for i: int in drawn:
				var one := []
				for d in deep:
					one.append_array([int(m.layers[i].data[(r + d) * w + c]), int(m.layers[i].data[(r + d) * w + c + 1])])
				if one.any(func(n: int) -> bool: return n != 0):
					tiles[i] = one
			if tiles.is_empty():
				continue
			var k := str(tiles)
			if not found.has(k):
				found[k] = {"deep": deep, "tiles": tiles, "n": 0}
			found[k].n += deep
			if found[k].n > most:
				most = found[k].n
				best = k
	return found.get(best, {})


# ------------------------------------------------------------------ new rooms
static func free_room(p: ModProject, area: String) -> String:
	var n := 1
	while exists(p, "_%s_%X" % [area, n]):
		n += 1
	return "_%s_%X" % [area, n]


## Behind all names of the original: no table knows it
static func free_tile(p: ModProject, area: String) -> String:
	var n := 256
	while p.there(map_path("%s_%03d" % [area, n])):
		n += 1
	return "%s_%03d" % [area, n]


## A new room of `area`, made after the room `like`: with everything in it, or with a floor only. "" = the map of
## that one is not there, nothing is made
static func new_room(p: ModProject, area: String, like: String, whole: bool, size := Vector2i.ZERO) -> String:
	if map(p, like).is_empty():
		return ""
	var room := free_room(p, area)
	var t := free_tile(p, area)
	var from := tile(p, like)
	p.begin("New room " + room)
	var m := map(p, like).duplicate(true)
	if not whole:
		if size != Vector2i.ZERO:
			m = resized(m, size.x, size.y)
		m = emptied(m)
	p.put(map_path(t), [], m)
	var info := {"tile": t, "exits": []}
	if p.at(ROOMS, ["rooms", like, "dark"]) != null and whole:
		info.dark = p.at(ROOMS, ["rooms", like, "dark"])
	p.put(ROOMS, ["rooms", room], info)
	p.put(ROOMS, ["tiles", t], {"room": room, "spawns": []})
	if whole:
		put_rows(p, room, rows(p, like).duplicate(true))
		var list := []
		for e in exits(p, like):
			var n: Dictionary = e.duplicate(true)
			n.name = "%s%02X" % [room, number(e, "num")]
			n.goto = null
			list.append(n)
		put_exits(p, room, list)
	else:
		put_exits(p, room, [new_exit(p, room, Way.LEFT)])
		put_exits(p, room, exits(p, room) + [new_exit(p, room, Way.RIGHT)])
	p.put(SKY, [t], p.at(SKY, [like], p.at(SKY, [from], "#010101")))
	p.put(MUSIC, ["rooms", room], p.at(MUSIC, ["rooms", like], ""))
	if p.at(NAMES, [name_key(like)]) != null:
		p.put(NAMES, [name_key(room)], p.at(NAMES, [name_key(like)]))
	var view = p.at("res://data/scene_view.json", [from])
	if view != null:
		p.put("res://data/scene_view.json", [t], view)
	p.commit()
	return room


## A room that shares its map gets a copy of it for itself.
static func own_map(p: ModProject, room: String) -> void:
	var from := tile(p, room)
	var t := free_tile(p, area_of(room))
	p.begin("Own map for " + room)
	var list := rows(p, room).duplicate(true)
	var had: bool = p.at(ROOMS, ["tiles", from, "room"]) == room
	p.put(map_path(t), [], map(p, room).duplicate(true))
	p.put(ROOMS, ["tiles", t], {"room": room, "spawns": list})
	p.put(ROOMS, ["rooms", room, "tile"], t)
	p.put(ROOMS, ["rooms", room, "spawns"], ModProject.GONE)
	if had:                                    # the next one owns the old map; it has a list of its own
		var rest := users(p, from)
		if not rest.is_empty():
			p.put(ROOMS, ["tiles", from, "room"], rest[0])
			p.put(ROOMS, ["tiles", from, "spawns"], p.at(ROOMS, ["rooms", rest[0], "spawns"], list))
			p.put(ROOMS, ["rooms", rest[0], "spawns"], ModProject.GONE)
	p.put(SKY, [t], p.at(SKY, [room], p.at(SKY, [from], "#010101")))
	var view = p.at("res://data/scene_view.json", [from])
	if view != null:
		p.put("res://data/scene_view.json", [t], view)
	p.commit()


## Only a room that the original does not have
static func delete_room(p: ModProject, room: String) -> void:
	if not is_new(p, room):
		return
	var t := tile(p, room)
	p.begin("Delete " + room)
	p.put(ROOMS, ["rooms", room], ModProject.GONE)
	p.put(MUSIC, ["rooms", room], ModProject.GONE)
	p.put(NAMES, [name_key(room)], ModProject.GONE)
	p.put(SKY, [room], ModProject.GONE)
	if users(p, t).is_empty() and p.own(map_path(t)) == null:
		p.put(ROOMS, ["tiles", t], ModProject.GONE)
		p.put(SKY, [t], ModProject.GONE)
		p.put("res://data/scene_view.json", [t], ModProject.GONE)
		p.put(map_path(t), [], ModProject.GONE)
	p.commit()


# ------------------------------------------------------------------ what does not work
## [[room, what is wrong], ...] of everything that is not already so in the original
static func problems(p: ModProject) -> Array:
	var out := []
	var rooms: Dictionary = p.data(ROOMS).rooms
	var before: Dictionary = p.own(ROOMS).rooms
	var names := {}
	for r in rooms:
		for e in exits(p, r):
			names[str(e.get("name", ""))] = r
	for r: String in rooms:
		if not rooms[r] is Dictionary:
			out.append([r, "it is not written as a room"])
			continue
		if not rooms[r].get("exits") is Array:
			out.append([r, "it has no list of doors (exits)"])
		elif rooms[r].exits.is_empty() and not before.has(r):
			out.append([r, "it has no door"])
		for w: String in _door_problems(p, r, names):
			out.append([r, w])
		if not p.there(map_path(tile(p, r))):
			out.append([r, "its map %s is missing" % tile(p, r) if tile(p, r) != "" else "no map is named for it (tile)"])
			continue
		var t := tile(p, r)
		var was: Dictionary = before.get(r, {})
		var list := rows(p, r)
		var old: Array = p.own_at(ROOMS, rows_keys(p, r), [])
		if list == old and exits(p, r) == was.get("exits", []) and t == was.get("tile") and not p.is_mine(map_path(t)):
			continue                           # as in the original, so its map need not be read
		var m := map(p, r)
		if m.is_empty():
			out.append([r, "its map %s cannot be read" % t])
			continue
		var m0: Dictionary = p.own(map_path(was.tile)) if was.has("tile") else {}
		var out0 := []                         # doors that are outside in the original as well
		for e: Dictionary in was.get("exits", []):
			if exit_beyond(e, m0) != "":
				out0.append(e.name)
		for e: Dictionary in exits(p, r):
			var name := str(e.get("name", ""))
			var fault := exit_beyond(e, m)
			if name != "" and fault != "" and not name in out0:
				out.append([r, fault % name])
		for s: Dictionary in list:
			var obj := str(s.get("obj", ""))
			if not EntityBook.kinds.has(obj):
				out.append([r, "%s is not a kind of entity" % obj if obj != "" else "one of its entities has no kind (obj)"])
			elif row_beyond(s, m) and not (s in old and row_beyond(s, m0)):
				out.append([r, "%s stands outside the room" % EntityBook.title(obj)])
			var fault := VariantBook.row_fault(p, s)
			if fault != "":
				out.append([r, fault])
	for t: String in VariantBook.faults(p):
		out.append(["", t])
	var start := str(p.at(ModProject.MOD, ["start"], ""))
	if start != "" and not names.has(start):
		out.append(["", "a new game starts at the door %s, which does not exist" % start])
	return out


## What is wrong with the doors of one room; `names` = those of all doors there are
static func _door_problems(p: ModProject, r: String, names: Dictionary) -> Array:
	var out := []
	var before: Dictionary = p.own(ROOMS).rooms
	for e: Dictionary in exits(p, r):
		var name := str(e.get("name", ""))
		if name == "":
			out.append("one of its doors has no name")
			continue
		var lacks := ["num", "x", "y", "w", "h", "spawn_x", "spawn_y"].filter(func(k: String) -> bool: return not (e.get(k) is float or e.get(k) is int))
		if not lacks.is_empty():
			out.append("the door %s has no %s" % [name, ", ".join(lacks)])
		var was = null
		var old := false
		for e0 in before.get(r, {}).get("exits", []):
			if e0.name == name:
				was = e0.goto
				old = true
		if e.get("goto") == null:
			if (not old or was != null) and way_back(p, name) == "":
				out.append("the door %s leads nowhere" % name)
			continue
		var to := str(e.goto)
		if to != "OW" and not to.begins_with("_OvrwA_") and not names.has(to):
			if was == null or str(was) != to or before.has(to.left(-2)) and not exists(p, to.left(-2)):
				out.append("the door %s leads to %s, which does not exist" % [name, to])
	return out
