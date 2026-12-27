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
const VIEW := "res://data/scene_view.json"
const SCENERY := "res://data/niao.json"        # room -> its clouds, stars, fires and falling water (main.gd _populate_spawns)
const AREAS := {"WestA": "Western Hyrule", "EastA": "Eastern Hyrule", "DthMt": "Death Mountain", "MazIs": "Maze Island",
	"TownA": "Towns", "TownB": "Town of the Bulblins", "PalcA": "Palace 1", "PalcB": "Palace 2", "PalcC": "Palace 3",
	"PalcD": "Palace 4", "PalcE": "Palace 5", "PalcF": "Palace 6", "PalcG": "Great Palace", "PalcH": "Palace 8"}
## Rooms with a scene of their own in the program
const SPECIAL := {"_PalcG_36": "the fight with the shadow", "_WestA_00": "the start and the ending", "_WestA_3B": "Zelda asleep",
	"_WestA_49": "the stone head and its reward", "_TownA_54": "the stone head in the chimney room", "_TownA_57": "a chimney",
	"_TownA_6E": "a chimney", "_EastA_59": "the fountain of Nabooru"}
const MARKER := "ts_tile_marker_1a_8x8"
const TILE := 8
const PAGE := 32                               # the game measures rooms in pages of so many tiles
## Why a door did not go where it was put, or does not work there (held_back)
const AT_THE_EDGE := "A door at the right edge always stands beside the room: Link leaves by it when he walks out. \"New door...\", \"Door\" makes one inside."
const LAST_PAGE := "By a door at the right edge Link always comes in on the last %d columns of the room."
const NOT_SO_FAR := "The picture of this room does not go so far: Link arrives at its edge."
const TOO_FAR_IN := "By a door at the left edge Link leaves only when he walks out of the room: here, inside, it does nothing."

## The kinds of exits: [name, number of the first one, type]
enum Way { LEFT, RIGHT, DOOR, LIFT_DOWN, LIFT_UP, FALL, FROM_ABOVE }
const WAYS := ["Left edge", "Right edge", "Door", "Lift down", "Lift up", "Way out below", "Way in from above"]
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


## The column that the game makes of the number "x" or "spawn_x" (`key`) of a door in a room `wide` columns wide (main.gd
## _exit_clm). At the right edge only the place on its page counts: the door stands on the page beside the room, and Link
## comes in on the last page of the room. In a room of two pages both edges are two columns further in. `wide` 0 = not known:
## then as it is written.
static func column(e: Dictionary, key: String, wide: int) -> int:
	var c := number(e, key)
	if wide <= 0:
		return c
	if number(e, "num") & 16:
		c = (c & (PAGE - 1)) + _page_of(key, wide)
	return c + _further_in(e, wide)


static func _page_of(key: String, wide: int) -> int:
	return (maxi(wide / PAGE, 1) - (1 if key == "spawn_x" else 0)) * PAGE


static func _further_in(e: Dictionary, wide: int) -> int:
	var num := number(e, "num")
	return 0 if wide / PAGE != 2 or num & 48 == 0 else (-2 if num & 16 else 2)


## What has to be written for the column `c`, or for the nearest one that this door can have: one at the right edge stays
## on its page.
static func number_for(e: Dictionary, key: String, c: int, wide: int) -> int:
	if wide <= 0:
		return c
	c -= _further_in(e, wide)
	return clampi(c, _page_of(key, wide), _page_of(key, wide) + PAGE - 1) if number(e, "num") & 16 else c


## The new numbers of a door that is moved by `by` tiles in a room `wide` columns wide, together with the place where Link
## arrives, or (not `whole`) only of that place. If the door goes less far, the place goes along with it.
static func moved_exit(e: Dictionary, by: Vector2i, wide: int, whole := true) -> Dictionary:
	var out := {"spawn_x": number(e, "spawn_x"), "spawn_y": number(e, "spawn_y") + by.y}
	if whole:
		out.merge({"x": number(e, "x"), "y": number(e, "y") + by.y})
		if by.x != 0:
			var was := column(e, "x", wide)
			out.x = number_for(e, "x", was + by.x, wide)
			by.x = column(e.merged(out, true), "x", wide) - was
	if by.x != 0:                              # a door that stays where it is keeps the number that it has
		out.spawn_x = number_for(e, "spawn_x", column(e, "spawn_x", wide) + by.x, wide)
	return out


## What to say when the door was to go `by` columns to the right and got the numbers `new`, in a room with the map `m` and
## the view `view` (view_of); "" = it is where it was put, and works there
static func held_back(e: Dictionary, by: int, new: Dictionary, m: Dictionary, view: int) -> String:
	var now := e.merged(new, true)
	var wide := int(m.width)
	if new.has("x"):
		if column(now, "x", wide) != column(e, "x", wide) + by:
			return AT_THE_EDGE
		if by > 0 and way(e) == Way.LEFT and not can_leave(now, m, view):
			return TOO_FAR_IN
	elif new.has("spawn_x") and column(now, "spawn_x", wide) != column(e, "spawn_x", wide) + by:
		return LAST_PAGE % PAGE
	if number(e, "type") & (4 | 32) != 0:      # by these he comes in elsewhere, see arrival
		return ""
	var size := Vector2i(wide, int(m.height))
	var at := arrival(now, size).position
	var went := at - arrival(e, size).position
	var off := (arrival(now, size, view).position - at).abs()
	return NOT_SO_FAR if went.x != 0 and off.x >= TILE or went.y != 0 and off.y >= TILE else ""


## How the view of this room moves, as the game reads it: 1 = it stays at the bottom, 2 = in the middle of the width
static func view_of(p: ModProject, room: String) -> int:
	return view_number(p.at(VIEW, [tile(p, room)], 1))


static func view_number(v: Variant) -> int:
	return clampi(int(v), 0, 3) if v is float or v is int else 1


## Does it matter? A room of one page fits on the screen: its view stays where it is.
static func has_upper_page(m: Dictionary) -> bool:
	return int(m.height) >= 2 * PAGE


## Does the view go up with Link? If not, he is never seen above the lowest page. It counts for all rooms with these tiles.
static func follow_upwards(p: ModProject, room: String, on: bool) -> void:
	p.put(VIEW, [tile(p, room)], view_of(p, room) & ~1 if on else view_of(p, room) | 1)


## What can be seen of a room of this size, in pixels (GmView.cam_xl_min, cam_xr_max, cam_yt_min, cam_yb_max)
static func seen(size: Vector2i, view: int) -> Rect2i:
	var whole := (size / PAGE).max(Vector2i.ONE) * PAGE * TILE
	var out := Rect2i(0, GmView.VIEW_PAD_YT, whole.x, whole.y - GmView.VIEW_PAD_YT - GmView.VIEW_PAD_YB)
	if view & 2 or whole.x <= 2 * PAGE * TILE:
		out.position.x = (whole.x - GmView.VIEW_W) / 2
		out.size.x = GmView.VIEW_W
	if view & 1 or whole.y < GmView.VIEW_H:
		out.position.y = out.end.y - GmView.VIEW_H
		out.size.y = GmView.VIEW_H
	return out


## Its rectangle in pixels (main.gd exit_rect) in a room of `size` tiles. Without that it is where its numbers say, which at
## the edges is not where the game has it.
static func exit_area(e: Dictionary, size := Vector2i.ZERO) -> Rect2:
	return Rect2(column(e, "x", size.x) * TILE, number(e, "y") * TILE, number(e, "w", 2) * TILE, number(e, "h", 2) * TILE)


## Where Link stands when he comes in by it: his 16 x 32 pixels (main.gd _set_pc_spawn_xy). `size` as above. The game does not
## let him begin far from what can be seen: that counts if the `view` of the room is given (view_of). On a lift he
## comes in with it, and by some doors of the original from above on the column where he left the other room.
static func arrival(e: Dictionary, size := Vector2i.ZERO, view := -1) -> Rect2:
	var at := Vector2i(column(e, "spawn_x", size.x), number(e, "spawn_y")) * TILE
	if size.x > 0 and view >= 0:
		var far := seen(size, view)
		at = at.clamp(far.position - Vector2i(40, 24), far.end + Vector2i(24, -24))
	return Rect2(at, Vector2(16, 32))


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
	var size := Vector2i(int(m.width), int(m.height))
	var whole := Rect2(Vector2.ZERO, size * TILE).grow(2 * TILE)
	if not whole.intersects(exit_area(e, size).abs()):
		return "the door %s lies outside the room"
	return "" if whole.intersects(arrival(e, size)) else "Link arrives outside the room at the door %s"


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
			e.spawn_y = floor_at(m, column(e, "spawn_x", w)) - 4
		Way.RIGHT:
			e.merge({"x": w + 1, "spawn_x": w - 4}, true)
			e.spawn_y = floor_at(m, column(e, "spawn_x", w)) - 4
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
		if str(m.layers[i].get("name", "")).begins_with("SOLIDS"):      # one written by hand may have none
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


## The same for one tile, without looking at all of them; 0 beside the room. `l` = walls_layer(m)
static func wall_at(m: Dictionary, l: int, c: int, r: int) -> int:
	if l < 0 or c < 0 or r < 0 or c >= int(m.width) or r >= int(m.height):
		return 0
	var data: Array = m.layers[l].data
	var i := r * int(m.width) + c
	return ((int(data[i]) - 1) & SceneLoader.GID_MASK) & 255 if i < data.size() and int(data[i]) != 0 else 0


static func is_drawn(layer: Dictionary) -> bool:
	return layer.get("type") == "tilelayer" and SceneLoader._classify(str(layer.get("name", "")).split(",")[0].strip_edges(), false) == "draw"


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
		var plain := is_drawn(l) or str(l.get("name", "")).begins_with("SOLIDS")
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
		if is_drawn(l) or str(l.get("name", "")).begins_with("SOLIDS"):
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
## A name that no room has and nothing leads to: an entrance or a door that is left over from a deleted room would lead into
## the new one.
static func free_room(p: ModProject, area: String) -> String:
	var used := _names_in_use(p)
	var n := 1
	while exists(p, "_%s_%X" % [area, n]) or used.has(OWMapTables.full("_%s_%X" % [area, n])):
		n += 1
	return "_%s_%X" % [area, n]


## The rooms that entrances, encounters, doors and the beginning of a game lead to, whether they exist or not, as the
## map of the overworld writes them
static func _names_in_use(p: ModProject) -> Dictionary:
	var all := []
	for r: String in p.data(ROOMS).rooms:
		for e: Dictionary in exits(p, r):
			all.append(str(e.get("goto")).left(-2))
	for g: Dictionary in OWBook.encounters(p).values():
		all.append_array(g.values())
	all.append(str(p.at(ModProject.MOD, ["start"], "")).left(-2))
	if p.is_mine(OWBook.PATH):                 # the original leads to its own rooms only, and the map takes long to read
		all.append_array(OWBook.entrances(p).map(func(e: Dictionary) -> String: return e.room))
	var out := {}
	for r: String in all:
		out[OWMapTables.full(r)] = true
	return out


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
	if whole and p.at(SCENERY, [like]) != null:
		p.put(SCENERY, [room], p.at(SCENERY, [like]).duplicate(true))
	var view = p.at(VIEW, [from])
	if view != null:
		p.put(VIEW, [t], view)
	if not whole and has_upper_page(m):        # a floor for something new: all of it is to be seen
		follow_upwards(p, room, true)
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
	var view = p.at(VIEW, [from])
	if view != null:
		p.put(VIEW, [t], view)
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
	p.put(SCENERY, [room], ModProject.GONE)
	if users(p, t).is_empty() and p.own(map_path(t)) == null:
		p.put(ROOMS, ["tiles", t], ModProject.GONE)
		p.put(SKY, [t], ModProject.GONE)
		p.put(VIEW, [t], ModProject.GONE)
		p.put(map_path(t), [], ModProject.GONE)
	p.commit()


# ------------------------------------------------------------------ what does not work
## [[room, what is wrong], ...] of everything that is not already so in the original
static func problems(p: ModProject) -> Array:
	var out := []
	var used := {}                             # Checker._led_to, asked for when it is needed
	var back := {}                             # so is this: lets_back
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
		for w: String in _door_problems(p, r, names, back):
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
		var own := _own_rows(p, r) if was.has("tile") else []
		var out0 := {}                         # door -> what is wrong with it in the original as well
		for e: Dictionary in was.get("exits", []):
			out0[e.name] = door_faults(e, m0, own, view_number(p.own_at(VIEW, [was.tile], 1)), was.exits)
		for e: Dictionary in exits(p, r):
			var name := str(e.get("name", ""))
			for fault: String in door_faults(e, m, list, view_of(p, r), exits(p, r)) if name != "" else []:
				if fault in out0.get(name, []) or fault in NO_WAY_OUT and stays_shut(p, r, e):
					continue
				if fault == IN_A_WALL:
					if used.is_empty():
						used = Checker._led_to(p)
					if not used.has(name):
						continue               # nobody comes in there
				out.append([r, fault % name])
		for s: Dictionary in list:
			var obj := str(s.get("obj", ""))
			if not EntityBook.kinds.has(obj):
				out.append([r, "%s is not a kind of entity" % obj if obj != "" else "one of its entities has no kind (obj)"])
			elif row_beyond(s, m) and not (s in old and row_beyond(s, m0)):
				out.append([r, "%s stands outside the room" % EntityBook.title(obj)])
			if obj == "NPC_5" and not str(s.get("quest_id", "")) in QUESTS:
				out.append([r, "%s: %s, so she never opens her door" % [EntityBook.title(obj),
					"the game has no quest called %s" % s.quest_id if str(s.get("quest_id", "")) != "" else "she has no quest"]])
			var fault := VariantBook.row_fault(p, s)
			if fault != "":
				out.append([r, fault])
	for t: String in VariantBook.faults(p):
		out.append(["", t])
	var start := str(p.at(ModProject.MOD, ["start"], ""))
	if start != "" and not names.has(start):
		out.append(["", "a new game starts at the door %s, which does not exist" % start])
	return out


## The entities of a room in the original, which may have had another map there
static func _own_rows(p: ModProject, room: String) -> Array:
	var list = p.own_at(ROOMS, ["rooms", room, "spawns"])
	if list == null:
		list = p.own_at(ROOMS, ["tiles", p.own_at(ROOMS, ["rooms", room, "tile"], ""), "spawns"])
	return list if list is Array else []


## The quests that a "Woman with a quest" can have: npc.gd _quest_complete knows no others, and an adventure cannot make one.
## editor_checker.gd compares them.
const QUESTS := ["_Rauru_Spell", "_NewKasuto_Spell", "_OldKasuto_Spell", "_Bulblin_Spell", "_Ruto_Spell", "_Saria_Spell", "_Mido_Spell",
	"_Darunia_Spell", "_Saria_Bridge", "_Nabooru_Spell", "_NewKasuto_Container"]


## Does this person or switch, one of the entities `list` of the room, open its shut door `e`? The floor switches open the
## door 00 (main.gd: Challenge_SwitchB) if there are any (ChallengeSwitch._all_pressed), the Bot in the tower the one that is
## called so (npc.gd _open_tower_door). The woman with a quest opens the first door that she touches (main.gd: NPC_5): of
## the room that owns the map, and only if the game knows her quest.
static func _opens(p: ModProject, room: String, e: Dictionary, s: Dictionary, list: Array) -> bool:
	match s.get("obj"):
		"Challenge_SwitchB":
			return number(s, "ver", 1) == 3 and number(e, "num") == 0 and list.any(func(x: Dictionary) -> bool: return x.get("obj") == "SwchB")
		"NPC_9":
			return number(s, "ver", 1) == 8 and str(e.get("name", "")) == room + "00"
		"NPC_5" when str(s.get("quest_id", "")) in QUESTS and p.at(ROOMS, ["tiles", tile(p, room), "room"]) == room:
			var body := CombatData.body_hb(int(CombatData.obj("NPC_5", number(s, "ver", 1)).get("body_hb", 0)))
			var her := Rect2(number(s, "x") + int(body[0]), number(s, "y") + int(body[1]), int(body[2]), int(body[3]))
			var to := exits(p, room).filter(func(x: Dictionary) -> bool: return exit_area(x).abs().intersects(her))
			return not to.is_empty() and to[0].get("name") == e.get("name")
	return false


## The doors that the game opens by their names: three when he comes in by them (main.gd LATCH_EXITS), the one of the house that
## ENIGMA builds (MKH_EXIT), and two when a stone head opens its mouth (cutscene_moai2.gd, moai_reward.gd). Through the last two
## here a scene takes him though they are shut (cutscene_gameend_1a.gd, cutscene_shadowboss2.gd). Written down here
## because to read main.gd takes a second; editor_checker.gd compares them.
const STORY := ["_TownA_A01", "_TownA_1900", "_WestA_4000", "_TownA_1400", "_TownA_5401", "_WestA_4900", "_WestA_0001", "_PalcG_3600"]


## Does this door stay shut? It is, and neither something in the room nor the story opens it. Link may still arrive there:
## that is how he gets into the middle of a room for encounters. By some he gets out again even so (lets_back). Nothing is
## said of a door that is shut in the original as well and leads where it does there.
static func stays_shut(p: ModProject, room: String, e: Dictionary) -> bool:
	if number(e, "open", 1) != 0 or tables(p.own_at(ROOMS, ["rooms", room, "exits"])).any(func(x: Dictionary) -> bool:
			return x.get("name") == e.get("name") and number(x, "open", 1) == 0 and x.get("goto") == e.get("goto")):
		return false
	if e.get("name") in STORY:
		return false
	var list := rows(p, room)
	return not list.any(func(s: Dictionary) -> bool: return _opens(p, room, e, s, list))


## The kinds of doors beyond which he is out of the room: at the sides, and below. The game then takes him out by the door he
## came in by and does not ask whether it is open (main.gd _out_of_bounds_fail_safe).
const LETS_BACK := [Way.LEFT, Way.RIGHT, Way.LIFT_DOWN]


## Does this door stay shut, but let him out again, as something leads in by it? `known` = a table that is empty at first, for
## whoever asks for several doors: to find it out takes 30 ms.
static func lets_back(p: ModProject, e: Dictionary, known := {}) -> bool:
	if not way(e) in LETS_BACK or number(e, "open", 1) != 0:
		return false
	if known.is_empty():
		known.merge(Checker.let_back(p))
		known[""] = true                       # not empty any more
	return e.get("name", "") != "" and known.has(e.name)


## What is said of a door that stays shut; `here` = "here" or "there". In a safe encounter he leaves by the first edge of the
## room, open or not (main.gd _safe_encounter_exit).
static func shut_words(p: ModProject, room: String, e: Dictionary, here: String, known := {}) -> String:
	if lets_back(p, e, known):
		return "only who came in by it gets out by it."
	var edges := exits(p, room).filter(func(x: Dictionary) -> bool: return number(x, "num") & 48 != 0)
	if number(p.at(ROOMS, ["rooms", room]), "encounter") != 0 and not edges.is_empty() and edges[0].get("name") == e.get("name"):
		return "Link gets out by it only in a safe encounter."
	return "nobody leaves by it, Link can only arrive %s." % here


## The lifts among these entities that lead to the door with this number (Elevator.serves)
static func _lifts(list: Array, num: int) -> Array:
	return list.filter(func(s: Variant) -> bool:
		if not s is Dictionary or s.get("obj") != "ElevA":
			return false
		var t := str(s.get("exit_data", ""))
		return range(t.length() / 2).any(func(i: int) -> bool: return t.substr(i * 2, 2).hex_to_int() == num))


const LEFT_INSIDE := "Link never leaves by the door %s: at the left edge it has to stand at the edge of the room"
const NO_GROUND := "Link cannot get in at the door %s: it does not end on the ground"
const LIFT_FLOOR := "the lift of the door %s stops at the ground: it needs a hole over its whole way down"
const LIFT_CEILING := "the lift of the door %s stops at the ceiling: it needs a hole over its whole way up"
const NO_HOLE := "Link cannot fall out by the door %s: the ground there has no hole"
const HOLE_SHUT := "Link cannot fall out by the door %s: the hole there is closed further up"
const IN_A_WALL := "Link arrives in a wall at the door %s"
const NO_WAY_OUT := [LEFT_INSIDE, NO_GROUND, LIFT_FLOOR, LIFT_CEILING, NO_HOLE, HOLE_SHUT]      # what counts only if he can leave by it


## Why this door does not work in a room with the map `m` and the entities `list`, whose view moves like `view` (view_of):
## lines with %s for its name. Whether something leads to it, and whether it is shut, is not looked at. `doors` = all of the
## room: without them it is not known where Link comes from.
static func door_faults(e: Dictionary, m: Dictionary, list: Array, view: int, doors := []) -> Array:
	var beyond := exit_beyond(e, m)
	var out := [beyond] if beyond != "" else []
	if number(e, "w", 2) < 1 or number(e, "h", 2) < 1:
		return out                             # _door_problems says so
	var size := Vector2i(int(m.width), int(m.height))
	var l := walls_layer(m)
	match way(e):
		Way.LEFT:
			if not can_leave(e, m, view):
				out.append(LEFT_INSIDE)
		Way.DOOR:
			if not can_leave(e, m, view) and not list.any(func(s: Dictionary) -> bool: return s.get("obj") in Checker.MOVERS):
				out.append(NO_GROUND)
		Way.LIFT_DOWN:
			var lifts := _lifts(list, number(e, "num"))
			if not lifts.is_empty() and lifts.all(func(s: Dictionary) -> bool: return _lift_stops(s, m, l, true)):
				out.append(LIFT_FLOOR)
		Way.LIFT_UP:
			var lifts := _lifts(list, number(e, "num"))
			# he leaves when he touches the door and his feet are above what can be seen: the cage need not get further
			var top := maxi(mini(int(exit_area(e).end.y), seen(size, view).position.y - 32) / TILE, 0)
			if not lifts.is_empty() and lifts.all(func(s: Dictionary) -> bool: return _lift_stops(s, m, l, false, top)):
				out.append(LIFT_CEILING)
		Way.FALL:
			# He is two columns wide. It is enough that his side touches the door: at its right end also from beside it.
			var clms := range(maxi(number(e, "x") - 1, 0), mini(number(e, "x") + number(e, "w", 2) + 1, size.x - 1))
			var holes := clms.filter(func(c: int) -> bool: return _is_open(m, l, c, size.y - 1) and _is_open(m, l, c + 1, size.y - 1))
			if holes.is_empty():
				if not clms.is_empty():
					out.append(NO_HOLE)
			elif _is_cut_off(holes, doors, m, size, view):
				out.append(HOLE_SHUT)
	if beyond == "" and _in_a_wall(e, m, l, size, view):
		out.append(IN_A_WALL)
	return out


## Is this door where the game lets him leave by it (main.gd _check_exits)? At the left edge he has to be out of the picture
## when he touches it. In the middle Up takes him in: with his feet at its lower edge, the middle of his body in it.
static func can_leave(e: Dictionary, m: Dictionary, view: int) -> bool:
	if way(e) == Way.LEFT:
		var size := Vector2i(int(m.width), int(m.height))
		return exit_area(e, size).position.x < maxi(seen(size, view).position.x, -1) + TILE
	if way(e) != Way.DOOR or number(e, "type") & 240 != 16:
		return true
	var l := walls_layer(m)
	var a := Rect2i(exit_area(e))
	var row := a.end.y / TILE
	return range(a.position.x + 3, a.end.x - 2).any(func(x: int) -> bool:
		var feet := [(x - 4) >> 3, (x + 4) >> 3]
		return feet.any(func(c: int) -> bool: return wall_at(m, l, c, row) != 0) \
			and feet.all(func(c: int) -> bool: return wall_at(m, l, c, row - 1) != 1 or _is_open(m, l, c, row - 1)))


## Does this lift not get out of the room downwards or upwards (Elevator.ride)? Upwards the cage must not touch a wall. Downwards
## only the feet of Link stop it, two columns, and he can stand at either end of it. `top`: the last row that counts upwards.
static func _lift_stops(s: Dictionary, m: Dictionary, l: int, down: bool, top := 0) -> bool:
	var c := (number(s, "x") - Elevator.WW / 2 + 4) >> 3
	var closed := func(at: int, r: int) -> bool: return wall_at(m, l, at, r) == 1 and not _is_open(m, l, at, r)
	if down:
		var rows_down := range((number(s, "y") + Elevator.HH - 8) >> 3, int(m.height))
		return not range(c - 1, c + 3).any(func(at: int) -> bool:
			return rows_down.all(func(r: int) -> bool: return not closed.call(at, r) and not closed.call(at + 1, r)))
	return range(top, ((number(s, "y") + 8) >> 3) + 1).any(func(r: int) -> bool: return range(c, c + 3).any(closed.bind(r)))


## Does he fall through here, at once or when the tile breaks?
static func _is_open(m: Dictionary, l: int, c: int, r: int) -> bool:
	return wall_at(m, l, c, r) == 0 or m.layers.any(func(x: Dictionary) -> bool:
		var i := r * int(m.width) + c
		return "BREAK_" in str(x.get("name", "")) and is_drawn(x) and i < x.data.size() and int(x.data[i]) != 0)


## Is there no way for Link from any of these doors down to one of the columns `holes` of the lowest row? Every way that is one
## tile wide or high counts: what FAIRY makes of him ducks through it, and falls through it. How high he gets is not asked, and
## what breaks is open; a platform holds him. Nobody comes in by a way out below. If he comes in in a wall, or if there is
## no other door, it is not known.
static func _is_cut_off(holes: Array, doors: Array, m: Dictionary, size: Vector2i, view: int) -> bool:
	var walls := walls_of(m)
	for x: Dictionary in m.layers:
		if "BREAK_" in str(x.get("name", "")) and is_drawn(x):
			for i in mini(walls.size(), x.data.size()):
				if int(x.data[i]) != 0:
					walls[i] = 0
	var at := func(c: Vector2i) -> int: return JumpReach._at(walls, size, c * TILE)      # above the room is nothing
	var todo: Array[Vector2i] = []
	for e: Dictionary in doors:
		if way(e) == Way.FALL:
			continue
		var him := arrival(e, size, view)
		if number(e, "type") & (4 | 32) != 0:  # somewhere in the width of the door, or with a lift, which comes through it
			var a := exit_area(e, size)
			him = Rect2(a.position.x, him.position.y, a.size.x, him.size.y)
			if number(e, "type") & 32:
				him = him.merge(a)
		var known := false
		for c in range(maxi(floori(him.position.x / TILE), 0), mini(ceili(him.end.x / TILE), size.x)):
			for r in range(maxi(floori(him.position.y / TILE), -1), mini(ceili(him.end.y / TILE), size.y)):
				if at.call(Vector2i(c, r)) != 1:
					todo.append(Vector2i(c, r))
					known = true
		if not known:
			return false
	if todo.is_empty():
		return false
	var seen := {}
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if seen.has(c):
			continue
		seen[c] = true
		if c.y == size.y - 1 and (c.x in holes or c.x - 1 in holes):
			return false
		for step: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:      # down is tried first
			var to := c + step
			if to.x >= 0 and to.x < size.x and to.y >= -1 and to.y < size.y and not seen.has(to) \
					and at.call(to) != 1 and (step != Vector2i.DOWN or at.call(to) == 0):
				todo.append(to)
	return true


## Does he come in in a wall, so that he does not get out? By a lift he comes in on it, and by a door of the kind 4 where he
## left the other room (main.gd EXIT_VERT1): of those nothing is known.
static func _in_a_wall(e: Dictionary, m: Dictionary, l: int, size: Vector2i, view: int) -> bool:
	if number(e, "type") & (4 | 32) != 0:
		return false
	var him := Rect2i(arrival(e, size, view))
	var clms := [(him.position.x + 4) >> 3, (him.position.x + 12) >> 3]
	if way(e) == Way.FROM_ABOVE:               # the game takes him up out of the ceiling (main.gd _pc_spawn)
		var foot := him.end.y >> 3
		while foot > 0 and clms.any(func(c: int) -> bool: return wall_at(m, l, c, foot) != 0):
			foot -= 1
			him.position.y = (foot + 1) * TILE - him.size.y
	if not clms.any(func(c: int) -> bool: return range(him.position.y >> 3, ((him.end.y - 1) >> 3) + 1).any(func(r: int) -> bool: return wall_at(m, l, c, r) == 1)):
		return false
	him.position.x += 1 if way(e) == Way.LEFT else -1 if way(e) == Way.RIGHT else 0      # he comes in walking
	return not _gets_out(walls_of(m), size, him.position)


## Whoever stands in a wall gets out to a side that is free, or by jumps: with air over his head he rises, and under a wall each
## jump ends at once, but whenever he lands with his feet in the ground it lifts him up to two rows
## (GameObj.solid_clip_correction). So it goes on until he stands free or nothing changes any more.
static func _gets_out(walls: PackedInt32Array, size: Vector2i, from: Vector2i) -> bool:
	var seen := {}
	var todo := [from]
	while not todo.is_empty():
		var at: Vector2i = todo.pop_back()
		if seen.has(at):
			continue
		seen[at] = true
		if [-1, 1].any(func(dir: int) -> bool: return not JumpReach._side(walls, size, at, dir) and not JumpReach._side(walls, size, at + Vector2i(dir * TILE, 0), dir)):
			return true
		var to: Array[Vector2i] = []
		JumpReach._fly(walls, size, at, Motion44.new(), 0, 0, to)
		if to.is_empty():                      # he falls out of the room
			return true
		if JumpReach._at(walls, size, at + Vector2i(4, 0)) != 1 and JumpReach._at(walls, size, at + Vector2i(12, 0)) != 1:
			JumpReach._fly(walls, size, at, JumpReach._start(false, 0, false), 0, JumpReach.HELD[-1], to)
		for c: Vector2i in to:
			if JumpReach.has_room(walls, size, c):
				return true
			todo.append(Vector2i(at.x, c.y * TILE - 32))
	return false


## What is wrong with the doors of one room; `names` = those of all doors there are, `back` as in lets_back
static func _door_problems(p: ModProject, r: String, names: Dictionary, back: Dictionary) -> Array:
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
		elif number(e, "w") < 1 or number(e, "h") < 1:
			out.append("the door %s has no size: width and height have to be 1 or more" % name)
		var was = null
		var old := false
		for e0 in before.get(r, {}).get("exits", []):
			if e0.name == name:
				was = e0.goto
				old = true
		if way(e) in [Way.LIFT_DOWN, Way.LIFT_UP]:
			var num := number(e, "num")
			if _lifts(rows(p, r), num).is_empty() and (not old or not _lifts(_own_rows(p, r), num).is_empty()):
				out.append("the door %s belongs to a lift, but %s" % [name, "no lift of the room leads to it" if rows(p, r).any(func(s: Dictionary) -> bool: return s.get("obj") == "ElevA") else "there is no lift in the room"])
		if e.get("goto") == null:
			if (not old or was != null) and way(e) != Way.FROM_ABOVE and way_back(p, name) == "" and (not stays_shut(p, r, e) or lets_back(p, e, back)):
				out.append("the door %s leads nowhere" % name)
			continue
		var to := str(e.goto)
		if to != "OW" and not to.begins_with("_OvrwA_") and not names.has(to):
			if was == null or str(was) != to or before.has(to.left(-2)) and not exists(p, to.left(-2)):
				out.append("the door %s leads to %s, which does not exist" % [name, to])
	return out
