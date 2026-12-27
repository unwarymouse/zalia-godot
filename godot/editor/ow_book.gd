class_name OWBook
## The overworld: its map (ow_tile_data/OvrwA_00.json), read and changed through a ModProject. The editor changes this
## one file, and the game works out everything else from it (OWMapFile). What the map means says OWMapTables alone, here
## as in the game: tables(). In this file are the parts of it that a person takes hold of: tiles, entrances and the other
## things that stand on it, areas.
##
## A tile or a picture is the number that stands for it in the map, 0 = none: number() makes one, RoomBook.code takes it
## apart. Places are columns and rows of the map (256 x 256). Lists of things are read anew each time and may be changed;
## a thing is known by its id, so one that was read earlier still means the same one after others were taken away.

const PATH := OWMapFile.MAP
const SIZE := OWMapTables.SIZE
const TILE := 16                               # pixels
## Layers of tiles
const GROUND := "main1"
const WALLS := "_Solid"
const NAMES := "AREA_NAMES"                    # of the pause menu: tile 160 + number in OWMapTables.AREA_NAMES of MARKS
const BOOTS := "CHANGE_01, CONDITION_BOOTS01, SOLID_00"
const SPARKLES := "_Hidden_Exits_Help"
## Pictures the tiles come from
const PICTURE := "ts_Overworld_1a"
const WATER := "ts_OverworldAnim01"
const MARKS := "ts_tile_marker_1a_16x16"       # only for whoever edits the map: the game does not draw them
const SETS := [PICTURE, WATER, MARKS]
## He goes or looks there. The four doors of an entrance are for whoever comes walking right, left, down, up.
const RIGHT := 1
const LEFT := 2
const DOWN := 4
const UP := 8
const AS_HE_CAME := 15
const WALKS := [RIGHT, LEFT, DOWN, UP]
const STEPS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]      # the same as ways on the map
const SIDES := ["from the left", "from the right", "from above", "from below"]   # whoever walks right comes from the left
const NONE := ["", "", "", ""]                 # doors of an entrance by which he only comes out
## Which room an encounter leads to, by area and kind of ground
const MEETINGS := "res://data/ow_encounters.json"
const GROUNDS := {"_FIELD": "Field", "_DESER": "Desert", "_BEACH": "Beach", "_FORES": "Forest", "_SWAMP": "Swamp", "_CEMET": "Cemetery",
	"_VOLCA": "Volcanic ground", "_PATH_": "Road"}
## So many tiles at once are put as a whole layer: 3 MB for undo and 8 ms, as much time as they take one by one. One tile
## is 400 bytes, a stroke of twenty 8 KB.
const WHOLE := 2000
const FEW := 1000                              # so many changed tiles are quicker brought up to date than all worked out

static var _tables: OWMapTables                # of the project that was asked for last ...
static var _when := []                         # ... at this time,
static var _during := {}                       # ... in this step, if one was under way,
static var _seen := {}                         # ... when this stood in the map
static var _from := {}                         # ... and these were the rooms (spawns.json)
static var _things := []                       # things() at that time, [] = not asked for yet
static var _original: OWMapTables              # the same of the built-in map
static var _homes := {}                        # _home
static var _walked := {}                       # what _walk needs to know of these tables: {of, cleared, docks} ...
static var _gets_to := {}                      # ... tile -> where he gets to from there, as far as somebody has asked
static var _usual := {}                        # tile as in OWMapTables.tiles -> [how often it has a wall in the original, how often it is there]


static func map(p: ModProject) -> Dictionary:
	return p.data(PATH)


## Where the layer with this name is in the map, -1 = it is missing. Then the game takes the built-in one.
static func layer(p: ModProject, name: String) -> int:
	var list: Array = map(p).layers
	for i in list.size():
		if str(list[i].get("name", "")) == name:
			return i
	return -1


## The number that stands in the map for a tile of a picture of SETS. The map may lack the picture: it gets it as soon as
## the number is used, and asking changes nothing.
static func number(p: ModProject, picture: String, tile: int) -> int:
	for b: Array in RoomBook.banks({"tilesets": _pictures(p)}):
		if b[1] == picture:
			return b[0] + tile
	return RoomBook.raw(p, PATH, [picture, tile, 0])


## The pictures of the map, and after them those of SETS that it lacks, with the numbers they will have
static func _pictures(p: ModProject) -> Array:
	var out: Array = map(p).tilesets
	var there := RoomBook.banks(map(p))
	for s: String in SETS:
		if not there.any(func(b: Array) -> bool: return b[1] == s):
			var first: int = 1 if there.is_empty() else there[-1][0] + 256
			there.append([first, s])
			out = out + [{"firstgid": first, "source": "../tiled/%s.tsx" % s}]
	return out


## Before these numbers are written: the pictures they come from. All that are lacking, so that what number() said of the
## others stays true
static func _bring_pictures(p: ModProject, numbers: Array) -> void:
	var all := _pictures(p)
	var n: int = map(p).tilesets.size()
	if all.size() > n and numbers.any(func(g: Variant) -> bool: return int(g) & SceneLoader.GID_MASK >= int(all[n].firstgid)):
		p.put(PATH, ["tilesets"], all)


## (tile, picture) of a number, as OWMapTables has them
static func _tile(p: ModProject, gid: int) -> Vector2i:
	return OWMapTables._tile(gid, OWMapTables._tilesets({"tilesets": _pictures(p)}))


## A number of the built-in map as this one has it: Tiled counts anew when somebody adds or takes away a picture.
static func _here(p: ModProject, theirs: int) -> int:
	var c := RoomBook.code(RoomBook.banks(p.own(PATH)), theirs)
	return 0 if c.is_empty() else number(p, c[0], c[1]) | int(c[2])


## Where this layer is in the map. One that is missing comes from the built-in map, as in the game. -1 = that has none either
static func _layer_there(p: ModProject, name: String) -> int:
	var i := layer(p, name)
	if i >= 0:
		return i
	var own: Array = p.own(PATH).layers
	var from := own.find_custom(func(l: Dictionary) -> bool: return l.name == name)
	if from < 0:
		return -1
	var new: Dictionary = own[from].duplicate(true)
	var numbers := {}
	for at in new.get("data", []).size():
		new.data[at] = numbers.get_or_add(new.data[at], _here(p, int(new.data[at])))
	for o: Dictionary in new.get("objects", []):
		if o.has("gid"):
			o.gid = numbers.get_or_add(o.gid, _here(p, int(o.gid)))
	_bring_pictures(p, numbers.values())
	for j in range(from - 1, -1, -1):          # behind the one that is before it there (OWMapTables._all_layers)
		if i < 0:
			i = layer(p, own[j].name)
	var list: Array = map(p).layers.duplicate()
	list.insert(i + 1, new)
	p.put(PATH, ["layers"], list)
	return i + 1


# ------------------------------------------------------------------ tiles
static func inside(c: Vector2i) -> bool:
	return Rect2i(0, 0, SIZE, SIZE).has_point(c)


## `cells`: place -> number, in the layer `what`. One step for undo, or part of the one that is under way
static func put_tiles(p: ModProject, what: String, cells: Dictionary) -> void:
	p.begin("Overworld")
	var i := _layer_there(p, what) if not cells.is_empty() else -1
	var new := {}
	if i >= 0:
		for c: Vector2i in cells:
			if inside(c) and int(map(p).layers[i].data[c.y * SIZE + c.x]) != int(cells[c]):
				new[c.y * SIZE + c.x] = float(cells[c])
	_bring_pictures(p, new.values())
	if new.size() > WHOLE:
		var all: Array = map(p).layers[i].data.duplicate()
		for at: int in new:
			all[at] = new[at]
		p.put(PATH, ["layers", i, "data"], all)
	else:
		for at: int in new:
			p.put(PATH, ["layers", i, "data", at], new[at])
	p.commit()


## What belongs into WALLS under this tile of GROUND (0 = the sea): what the original mostly has there. That is clear: of
## its 34 kinds of ground 31 have always a wall or never one, the others but for one or two in a hundred, under boulders
## and docks. A tile that the original does not have as ground is taken for the picture of a thing, such as a town or a
## boulder, and one it does not have at all for a kind of those beside it in the picture.
static func usual_wall(p: ModProject, tile: int) -> int:
	if _usual.is_empty():
		_learn(p)
	var t := _tile(p, tile)
	var code := t.y << 8 | t.x if t.y > OWMapTables.MARKER else OWMapTables.WATER
	var n: Array = _usual.get(code, [0, 0])
	if n[1] == 0:
		for near: int in _usual:
			if near >> 3 == code >> 3:
				n = [n[0] + _usual[near][0], n[1] + _usual[near][1]]
	return number(p, MARKS, 1) if n[0] * 2 > n[1] else 0


static func _learn(p: ModProject) -> void:
	var own: Dictionary = p.own(PATH)
	var by_name := func(name: String) -> Array: return own.layers.filter(func(l: Dictionary) -> bool: return l.name == name)[0].data
	var ground: Array = by_name.call(GROUND)
	var walls: Array = by_name.call(WALLS)
	var sets := OWMapTables._tilesets(own)
	var codes := {0.0: OWMapTables.WATER}
	for at in ground.size():
		if not codes.has(ground[at]):
			var t := OWMapTables._tile(ground[at], sets)
			codes[ground[at]] = t.y << 8 | t.x
		var n: Array = _usual.get_or_add(codes[ground[at]], [0, 0])
		n[0] += int(walls[at] != 0)
		n[1] += 1
	var things := {}                           # their pictures, which are no ground
	var t := original(p)
	for l: Dictionary in own.layers:
		for o: Dictionary in l.get("objects", []):
			var c := _cell(o)
			if not _usual.has(t.tiles[c.x * SIZE + c.y]):
				var n: Array = things.get_or_add(t.tiles[c.x * SIZE + c.y], [0, 0])
				n[0] += int(t.walls[c.x * SIZE + c.y] != 0)
				n[1] += 1
	_usual.merge(things)


# ------------------------------------------------------------------ what the game makes of the map
## Everything the game knows of the overworld as it is in the editor, also in the middle of a step. Not to be changed.
## It is worked out only when something is different since the last time, and if that is a stroke of tiles, only for these:
## 7 ms, the whole takes 40. Each time it is another object, so one that was asked for earlier stays as it was.
static func tables(p: ModProject) -> OWMapTables:
	var now := [p.get_instance_id(), p._last(), p._step.get("sets", []).size()]
	if now != _when or now[2] > 0 and not is_same(_during, p._step):    # after undo the next step begins at the same time
		var known: bool = _tables != null and _when[0] == now[0] and is_same(_from, p.data(RoomBook.ROOMS).rooms)
		var was := _seen if known else {}
		var rooms := _rooms(p)
		_from = p.data(RoomBook.ROOMS).rooms
		_seen = _look(p, was, rooms)
		_when = now
		_during = p._step
		var places = _strokes(was, _seen) if known else null
		var new: OWMapTables = _with_strokes(p, places) if places != null else null
		if new == null:
			new = OWMapTables.new(map(p), p.own(PATH), rooms)
			_things = []
		_tables = new
	return _tables


## The same of the built-in map
static func original(p: ModProject) -> OWMapTables:
	if _original == null:
		_original = OWMapTables.new(p.own(PATH), p.own(PATH), p.own(RoomBook.ROOMS).rooms)
	return _original


## The rooms and doors that are written as such: with a file by hand anything can stand there.
static func _rooms(p: ModProject) -> Dictionary:
	var all: Dictionary = p.data(RoomBook.ROOMS).rooms
	var good := func(e: Variant) -> bool: return e is Dictionary and e.get("name") is String
	var bad := []
	for r: String in all:                      # it is asked after each stroke
		var list = all[r].get("exits", []) if all[r] is Dictionary else null
		var fine: bool = list is Array
		for e: Variant in list if fine else []:
			fine = fine and e is Dictionary and e.get("name") is String
		if not fine:
			bad.append(r)
	if bad.is_empty():
		return all
	var out := all.duplicate()
	for r: String in bad:
		if all[r] is Dictionary:
			out[r] = all[r].merged({"exits": RoomBook.tables(all[r].get("exits")).filter(good)}, true)
		else:
			out.erase(r)
	return out


## What OWMapTables goes by: [name, type, tiles or objects] of each layer, the pictures, the names of rooms and doors.
## What is still as it `was` is taken from there, so that is_same finds out at once. A list of tiles that nobody writes
## to is shared: such a copy costs nothing.
static func _look(p: ModProject, was: Dictionary, rooms: Dictionary) -> Dictionary:
	var layers := []
	for l: Dictionary in map(p).layers:
		var tiles: bool = l.get("type") == "tilelayer"
		var old: Array = was.layers[layers.size()] if was.has("layers") and was.layers.size() > layers.size() else ["", "", null]
		var new: Array = l.data if tiles else l.get("objects", [])
		layers.append([str(l.get("name", "")), l.get("type"), old[2] if new == old[2] else (new.duplicate() if tiles else new.duplicate(true))])
	var doors := []
	for r: String in rooms:
		doors.append(r)
		for e: Dictionary in rooms[r].get("exits", []):
			doors.append(e.get("name"))
	return {"layers": layers, "sets": map(p).tilesets.duplicate(true), "doors": doors}


## The places in two lists of the same length at which they are not the same: tiles of a layer of the map, or those of
## OWMapTables, to see what has to be drawn anew
static func unlike(a: Variant, b: Variant) -> PackedInt32Array:
	var out: PackedInt32Array = []
	for from in range(0, a.size(), SIZE):
		if a.slice(from, from + SIZE) != b.slice(from, from + SIZE):
			for at in range(from, mini(from + SIZE, a.size())):
				if a[at] != b[at]:
					out.append(at)
	return out


## The places at which the layers have other tiles now. null = there is more to it, or there are too many
static func _strokes(was: Dictionary, now: Dictionary) -> Variant:
	if was.sets != now.sets or was.doors != now.doors or was.layers.size() != now.layers.size():
		return null
	var out := {}
	for i in now.layers.size():
		var a: Array = was.layers[i]
		var b: Array = now.layers[i]
		if a[0] != b[0] or a[1] != b[1]:
			return null
		if is_same(a[2], b[2]):
			continue
		if b[1] != "tilelayer" or a[2].size() != b[2].size() or "_BG" in b[0] or SPARKLES in b[0]:
			return null
		for at in unlike(a[2], b[2]):
			out[at] = true
		if out.size() > FEW:
			return null
	return PackedInt32Array(out.keys())


## _tables after a stroke over these places, null = that has to be worked out from nothing. The rules are those of
## OWMapTables: it is given these few places, side by side in rows of their own, with whatever stands on them, and what it
## says of them goes over what is known of the rest.
static func _with_strokes(p: ModProject, places: PackedInt32Array) -> OWMapTables:
	if Array(_tables.faults).any(func(f: String) -> bool: return f.begins_with("layer ")):
		return null
	var few := OWMapTables.new({"layers": [], "tilesets": []}, {}, {})
	var row := {}                              # place on the map -> place in `few`
	@warning_ignore("integer_division")
	for i in places.size():
		row[Vector2i(places[i] % SIZE, places[i] / SIZE)] = Vector2i(i % SIZE, i / SIZE)
	for l: Array in few._all_layers(map(p), p.own(PATH)):
		if l[0].get("type") == "tilelayer":
			var data: Array = l[0].data
			var faults := few.faults.size()
			few._tile_layer(str(l[0].name), data if "_BG" in str(l[0].name) else Array(places).map(func(at: int) -> Variant: return data[at]), l[1])
			if few.faults.size() > faults:
				return null
		elif l[0].get("type") == "objectgroup":
			for o: Dictionary in l[0].objects:
				var to = row.get(_cell(o))
				if to != null:
					few._object(str(l[0].name), o.merged({"x": to.x * TILE, "y": (to.y + (1 if o.has("gid") else 0)) * TILE}, true), l[1])
	var out := OWMapTables.new({"layers": [], "tilesets": []}, {}, {})
	for v: Dictionary in out.get_property_list():
		if v.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			out.set(v.name, _tables.get(v.name))
	for k: String in ["tiles", "walls", "area_of", "boots"]:
		out.set(k, out.get(k).duplicate())
	for c: Vector2i in row:
		var at: Vector2i = row[c]
		for k: String in ["tiles", "walls", "area_of"]:
			out.get(k)[c.x * SIZE + c.y] = few.get(k)[at.x * SIZE + at.y]
		if few.boots.get(at) != out.boots.get(c):
			out.boots.erase(c)
			if few.boots.has(at):
				out.boots[c] = few.boots[at]
	if out.boots != _tables.boots:             # in the order in which the map has them
		var order: Array = out.boots.keys()
		order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y * SIZE + a.x < b.y * SIZE + b.x)
		var boots: Dictionary = out.boots
		out.boots = {}
		for c: Vector2i in order:
			out.boots[c] = boots[c]
	out.boulders = _tables.boulders.map(func(b: Array) -> Array:
		if row.has(b[0]):                      # the tile below them. Two on one tile: one after the other, as in the map
			var i := few.boulders.find_custom(func(x: Array) -> bool: return x[0] == row[b[0]])
			return [b[0], few.boulders.pop_at(i)[1]]
		return b)
	out.devils = _tables.devils.duplicate()
	for i: int in out.devils:
		var c: Vector2i = out.devils[i][0]
		if row.has(c) and few.devils.has(i):
			out.devils[i] = [c, few.devils[i][1]]
	return out


# ------------------------------------------------------------------ what stands on the map
## What the things of a layer are, as OWMapTables._object has it, "" = something the game does not know
static func _kind(layer_name: String) -> String:
	if "AREA_" in layer_name:
		return "area"
	for k: Array in [["_Scene_OWRC", "scene"], ["_Boulder", "boulder"], ["_Monster", "monster"], ["_Raft", "dock"], ["_Exit", "entrance"]]:
		if k[0] == layer_name or k[0] in layer_name and not k[1] in ["boulder", "monster"]:
			return k[1]
	return ""


## The tile an object stands on. Its y is its lower edge if it has a picture.
static func _cell(o: Dictionary) -> Vector2i:
	return Vector2i(roundi(float(o.x) / TILE), roundi(float(o.y) / TILE) - (1 if o.has("gid") else 0))


## Its fields for the game: _RmName and so on
static func _fields(o: Dictionary) -> Dictionary:
	var out := {}
	for q: Dictionary in o.get("properties", []):
		out[q.name] = q.value
	return out


## Everything that stands on the map, without the areas: [{kind, layer, at (its place in the layer), id, cell, gid (its
## picture), info}, ...]. The kinds:
##   entrance   also what entrances() says
##   scene      rooms: while Link is in one of these, the pause map shows him here
##   boulder    for the hammer
##   dock       route: "0101" and "0102" are the two ends of route 1
##   monster    the River Devil
static func things(p: ModProject) -> Array:
	var t := tables(p)
	if not _things.is_empty():
		return _things.duplicate(true)
	var out := []
	var layers: Array = map(p).layers
	for i in layers.size():
		var kind := _kind(str(layers[i].get("name", "")))
		if layers[i].get("type") != "objectgroup" or kind in ["area", ""]:
			continue
		for at: int in layers[i].objects.size():
			out.append(_thing(t, kind, i, at, layers[i].objects[at]))
	_things = out.duplicate(true)
	return out


static func _thing(t: OWMapTables, kind: String, i: int, at: int, o: Dictionary) -> Dictionary:
	var f := _fields(o)
	var e := {"kind": kind, "layer": i, "at": at, "id": int(o.get("id", 0)), "cell": _cell(o), "gid": int(o.get("gid", 0)), "info": str(f.get("_Info", ""))}
	match kind:
		"dock":
			e.route = str(f.get("_Raft", ""))
		"scene":
			e.rooms = Array(str(f.get("_RmName", "")).split(",", false)).map(func(r: String) -> String: return _room(t, r))
		"entrance":
			e.room = _room(t, str(f.get("_RmName", "")))
			e.doors = _doors(t, f)
			e.lands = _lands(t, f)
			e.open = OWMapTables._num(f.get("_Open", 0)) == 1
			e.falls = OWMapTables.FALLS.get(str(f.get("_CutScene", "0")), 0)
			e.shuffle = "_Rando" in e.info
			if t.cells.has(e.cell) and _goes_in(f):
				e.open = int(t.cells[e.cell].open) == 1
				e.falls = t.cells[e.cell].fall
	return e


## The entrances: of things() those of this kind, with
##   room    the room it belongs to. One that does not exist has its name as it stands in the map
##   doors   [when he comes walking right, left, down, up]: the door by which he comes in, "" = he cannot go in that way
##   lands   [{door, by, dir}, ...]: when he leaves the room by this door, he stands `by` columns and rows from the
##           entrance and looks to `dir`: RIGHT, LEFT, DOWN, UP or AS_HE_CAME
##   open    false = shut until something in the game opens it
##   falls   0 = he walks in, DOWN = he falls in
##   shuffle true = it is there for the shuffle of items only. In an ordinary game a mountain stands on it (ow_player.gd
##           shut_shuffle_exits), but not below the boulder near Rauru
## What stands on one tile the game takes as one entrance: with one `open` and `falls`, and for each direction the door
## that is said last. So a town has two of these on its tile, one for each end of the street.
static func entrances(p: ModProject) -> Array:
	return things(p).filter(func(e: Dictionary) -> bool: return e.kind == "entrance")


## The place of the story that an entrance stands for, as the game knows it (OWMapTables._place): "_Rauru01", "" = none
static func _story(info: String) -> String:
	if "_Fast_Travel" in info:
		return ""
	for w: String in ["_Town", "_Palace"]:
		var at := info.find(w)
		if at >= 0:
			return info.substr(at + w.length()) + info.substr(2, 2)
	return "_Forest_Hammer01" if "_Forest_Hammer_" in info else ""


## ... in words, "" = none
static func story_name(info: String) -> String:
	var id := _story(info).left(-2)
	if id in ["", "_Forest_Hammer", "_North_Palace"]:
		return {"": "", "_Forest_Hammer": "the house in the forest", "_North_Palace": "the North Castle"}[id]
	var t := id.trim_prefix("_").replace("_", " ").replace(" On The ", " on the ")
	return ("the " if "Palace" in t else "") + t


## The places of the story that no entrance stands for any more: [{info, name (in words), room (that was there)}, ...]. A
## town has two of the same name, one for each end.
static func missing(p: ModProject) -> Array:
	var there := {}
	for e: Dictionary in entrances(p):
		there[_story(e.info)] = true
	var out := []
	_home(p, Vector2i.ZERO)                    # has them read
	for c: Vector2i in _homes[false]:
		for o: Dictionary in _homes[false][c].values():
			var f := _fields(o)
			var info := str(f.get("_Info", ""))
			if _story(info) != "" and not there.has(_story(info)):
				out.append({"info": info, "name": story_name(info), "room": _room(tables(p), str(f.get("_RmName", "")))})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.name + a.info < b.name + b.info)
	return out


## This entrance stands for a missing place of the story from now on. If another one on its tile has no name and the
## place has a second one, as a town has for its other end, that gets it.
static func name_place(p: ModProject, e: Dictionary, name: String) -> void:
	var left := missing(p).filter(func(m: Dictionary) -> bool: return m.name == name)
	var unnamed := on_its_tile(p, e).filter(func(x: Dictionary) -> bool: return x.info == "0")
	unnamed.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id == e.id and b.id != e.id)
	if left.is_empty() or unnamed.is_empty() or unnamed[0].id != e.id:
		return
	if left.size() > unnamed.size():           # one end only: the game looks for the first
		left = left.slice(0, unnamed.size())
	p.begin("Place of the story")
	for x: Dictionary in unnamed.slice(0, left.size()):
		var i := left.find_custom(func(m: Dictionary) -> bool: return m.room == x.room)
		x.info = left.pop_at(maxi(i, 0)).info
		put_entrance(p, x)
	p.commit()


## Does the game take it as a way in, by its fields? At some he only comes out.
static func _goes_in(f: Dictionary) -> bool:
	return str(f.get("_AccessRm", "")).strip_edges() != "0"


## The name that a room of the map has in spawns.json
static func _room(t: OWMapTables, name: String) -> String:
	return t._rooms.get(OWMapTables.full(name), name.strip_edges())


## The name of a door, of which the map has only the last two digits
static func _door(t: OWMapTables, f: Dictionary, digits: String) -> String:
	var room := str(f.get("_RmName", ""))
	return t._doors.get(OWMapTables.full(room) + digits, [_room(t, room) + digits])[0]


static func _doors(t: OWMapTables, f: Dictionary) -> Array:
	var digits := ""
	for ch in str(f.get("_AccessRm", "")).to_upper():
		if ch in "0123456789ABCDEF":
			digits += ch
	return range(4).map(func(i: int) -> String:
		var d := digits.substr(2 * i, 2)
		return "" if d.length() < 2 or d == "FF" else _door(t, f, d))


static func _lands(t: OWMapTables, f: Dictionary) -> Array:
	var out := []
	for w in str(f.get("_AccessOw", "")).to_upper().split(",", false):
		var m := t._landing.search(w.strip_edges())
		if m != null:
			out.append({"door": _door(t, f, m.get_string(1)), "dir": m.get_string(6).hex_to_int(), "by": Vector2i(
				m.get_string(5).hex_to_int() * (1 if m.get_string(4) == "+" else -1),
				m.get_string(3).hex_to_int() * (1 if m.get_string(2) == "+" else -1))})
	return out


# ------------------------------------------------------------------ entrances and other things, changed
## Where a thing is in the map now: [layer, place in it], [] = it is gone. What was read earlier may have another place
## by now, as one before it was taken away.
static func _find(p: ModProject, e: Dictionary) -> Array:
	var layers: Array = map(p).layers
	var is_it := func(o: Dictionary) -> bool: return int(o.get("id", 0)) == int(e.id)
	if e.layer < layers.size() and e.at < layers[e.layer].get("objects", []).size() and is_it.call(layers[e.layer].objects[e.at]):
		return [e.layer, e.at]
	for i in layers.size():
		var at: int = layers[i].get("objects", []).find_custom(is_it)
		if at >= 0 and int(e.id) > 0:
			return [i, at]
	return []


static func _object(p: ModProject, w: Array) -> Dictionary:
	return map(p).layers[w[0]].objects[w[1]]


static func _put_field(p: ModProject, w: Array, name: String, value: Variant) -> void:
	var keys := ["layers", w[0], "objects", w[1], "properties"]
	var list: Array = _object(p, w).get("properties", [])
	for i in list.size():
		if list[i].name == name:
			p.put(PATH, keys + [i, "value"], str(value) if list[i].get("type") == "string" else value)
			return
	var new := list + [{"name": name, "type": "string" if value is String else "int", "value": value}]
	new.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.name < b.name)
	p.put(PATH, keys, new)


## The doors for [right, left, down, up] as _AccessRm has them: "20 10 20 10", "0" = here he only comes out
static func doors_words(doors: Array) -> String:
	return "0" if doors.all(func(d: String) -> bool: return d == "") else " ".join(doors.map(func(d: String) -> String: return "FF" if d == "" else d.right(2).to_upper()))


## `lands` as _AccessOw has them: "10+00+01_1, 20+00-01_2, "
static func lands_words(lands: Array) -> String:
	return "".join(lands.map(func(l: Dictionary) -> String: return "%s%s%02X%s%02X_%X, " % [l.door.right(2).to_upper(),
		"-" if l.by.y < 0 else "+", absi(l.by.y), "-" if l.by.x < 0 else "+", absi(l.by.x), l.dir]))


## The entrances that share the tile with this one, and itself: the two ends of a town, front and back of a palace
static func on_its_tile(p: ModProject, e: Dictionary) -> Array:
	return entrances(p).filter(func(x: Dictionary) -> bool: return x.cell == e.cell)


## Writes an entrance as entrances() gives it: whatever is different in it, except its place (move_thing). The doors
## by which he comes out here lead to the overworld from then on, if they led nowhere. "" = done, else why not: a picture
## that is to be seen does not go below a boulder.
static func put_entrance(p: ModProject, e: Dictionary) -> String:
	var w := _find(p, e)
	if w.is_empty():
		return "It is not there any more."
	var was := _thing(tables(p), "entrance", w[0], w[1], _object(p, w))
	if int(e.gid) != was.gid:
		var why := why_not(p, {"kind": "entrance", "gid": int(e.gid), "doors": NONE, "shuffle": was.shuffle, "stays": true}, was.cell)
		if why != "":
			return why
	p.begin("Entrance")
	if e.room != was.room:
		_put_field(p, w, "_RmName", OWMapTables.full(e.room))
	if e.doors != was.doors:
		_put_field(p, w, "_AccessRm", doors_words(e.doors))
	if e.lands != was.lands:
		_put_field(p, w, "_AccessOw", lands_words(e.lands))
		_lead_out(p, e.lands)
	if e.info != was.info:
		_put_field(p, w, "_Info", e.info)
	if int(e.gid) != was.gid:
		_bring_pictures(p, [e.gid])
		p.put(PATH, ["layers", w[0], "objects", w[1], "gid"], e.gid)
		if not is_hidden(p, int(e.gid)):
			_dry(p, was.cell)
		_let_in(p, was.cell)
	for x: Dictionary in on_its_tile(p, was):  # the game has one `open` and one `falls` for the tile
		var wx := _find(p, x)
		if x.id != was.id and not _goes_in(_fields(_object(p, wx))):
			continue
		if e.open != was.open:
			_put_field(p, wx, "_Open", int(e.open))
		if e.falls != was.falls:
			_put_field(p, wx, "_CutScene", "_Fall_%02X" % e.falls if e.falls else "0")
	p.commit()
	return ""


## Which doors of a room already lead to a place on the map, and to which: {door: tile where he stands then}. For each door
## there is one place. If two entrances say it, the last one counts.
static func comes_out(p: ModProject, room: String) -> Dictionary:
	var out := {}
	for e: Dictionary in RoomBook.exits(p, room):
		var l = tables(p).landings.get(OWMapTables.full(str(e.get("name", "")), 2))
		if l != null:
			out[str(e.name)] = l[0]
	return out


## Doors that lead nowhere yet lead to the overworld now.
static func _lead_out(p: ModProject, lands: Array) -> void:
	for l: Dictionary in lands:
		var at := RoomBook.find_exit(p, l.door)
		if not at.is_empty() and at[1].get("goto") == null and _is_free(p, at[1]):
			RoomBook.set_exit(p, at[0], l.door, {"goto": "OW"})


## Does this door lead to the overworld, or nowhere yet? One without a way of its own can still lead back to a door that
## leads to it.
static func _is_free(p: ModProject, e: Dictionary) -> bool:
	if e.get("goto") == null:
		return RoomBook.way_back(p, str(e.get("name", ""))) == ""
	return str(e.goto) == "OW" or str(e.goto).begins_with("_OvrwA_")


## Where Link is after leaving by this door: the door of another room, or another one of this room. "" = on the overworld, or
## nobody knows. A door that leads to itself as well: _WestA_0000 does, and he comes out by it.
static func leads_in(p: ModProject, door: String) -> String:
	var at := RoomBook.find_exit(p, door)
	if at.is_empty() or _is_free(p, at[1]):
		return ""
	var to: String = RoomBook.way_back(p, door) if at[1].get("goto") == null else str(at[1].goto)
	return "" if to == door else to


## The walls at the entrances on this tile. Nobody gets to one in a wall, so it takes the wall away, as those with a
## picture do in the original. But one below a boulder or under water for the boots has nothing to say: they would not be
## in the way any more.
static func _let_in(p: ModProject, c: Vector2i) -> void:
	if not inside(c):
		return
	var shut := tables(p).boots.has(c) or things(p).any(func(e: Dictionary) -> bool: return e.cell == c and e.kind in ["boulder", "monster"])
	var wall := tables(p).walls[c.x * SIZE + c.y] != 0
	for e: Dictionary in on_its_tile(p, {"cell": c}):
		if shut:
			_put_wall(p, _find(p, e), null)
		elif wall:
			_put_wall(p, _find(p, e), 0)


## The wall that a thing itself puts on its tile, null = it leaves the one of the map
static func _put_wall(p: ModProject, w: Array, wall: Variant) -> void:
	var list: Array = _object(p, w).get("properties", [])
	if wall != null:
		_put_field(p, w, "_Solid", wall)
	elif _fields(_object(p, w)).has("_Solid"):
		p.put(PATH, ["layers", w[0], "objects", w[1], "properties"], list.filter(func(q: Dictionary) -> bool: return q.name != "_Solid"))


## Takes the water for the boots away from this tile. With the boots the game paints it over whatever stands there.
static func _dry(p: ModProject, c: Vector2i) -> void:
	if not tables(p).boots.has(c):
		return
	var names := {BOOTS: true}
	for l: Dictionary in map(p).layers:
		if l.get("type") == "tilelayer" and "CHANGE" in str(l.get("name", "")) and "BOOTS01" in str(l.name):
			names[str(l.name)] = true
	for n: String in names:
		put_tiles(p, n, {c: 0})


## The pictures that the original has for its entrances, the most frequent first. Those of which is_hidden is true are
## seen here only: in the game there is the ground.
static func pictures(p: ModProject) -> Array:
	var count := {}
	for l: Dictionary in p.own(PATH).layers:
		if _kind(l.name) == "entrance":
			for o: Dictionary in l.get("objects", []):
				count[int(o.gid)] = count.get(int(o.gid), 0) + 1
	var out := count.keys()
	out.sort_custom(func(a: int, b: int) -> bool: return count[a] > count[b] if count[a] != count[b] else a < b)
	return out.map(func(g: int) -> int: return _here(p, g))


## Is this a picture that the game does not draw?
static func is_hidden(p: ModProject, gid: int) -> bool:
	return _tile(p, gid).y <= OWMapTables.MARKER


## Why a thing cannot stand on this tile, "" = it can. `e` may be {kind, gid, doors} of one that is not there yet; without
## `doors` one free side is enough for it. `stays`: it is there, and only gets another picture. A hidden entrance can be
## below a boulder, and two entrances can share a tile if they are for whoever comes from different sides, as in the
## original. One by which he only comes out has no side: it would fit anywhere, and as all on a tile move together nobody
## could part them again. So it is moved only to where nothing is.
## An entrance for the shuffle shuts its whole tile in an ordinary game, so it shares none, unless the original has it so.
static func why_not(p: ModProject, e: Dictionary, to: Vector2i) -> String:
	if not inside(to):
		return "This is outside the map."
	var all := things(p)
	var w := _find(p, e) if e.has("id") else []
	var here := [e] if w.is_empty() else _along(p, all, w)
	var there := all.filter(func(x: Dictionary) -> bool: return x.cell == to and x.kind != "scene" and not here.any(
		func(y: Dictionary) -> bool: return y.get("layer") == x.layer and y.get("at") == x.at))
	for x: Dictionary in there:
		if not here.all(func(y: Dictionary) -> bool: return y.kind == "scene" or _fit(p, x, y) or _fit(p, y, x)):
			return "There is %s already." % {"entrance": "an entrance", "dock": "a dock", "boulder": "a boulder", "monster": "the River Devil"}[x.kind]
	var ways := func(l: Array) -> Array: return l.filter(func(x: Dictionary) -> bool: return x.kind == "entrance")
	var both: bool = not ways.call(here).is_empty() and not ways.call(there).is_empty()
	if both and not e.has("stays") and not ways.call(here).any(func(x: Dictionary) -> bool: return _home(p, to).has(x.get("id"))):
		if ways.call(there).any(func(x: Dictionary) -> bool: return x.shuffle):
			return "This tile is for the shuffle of items: in an ordinary game nobody gets in here."
		if ways.call(here).any(func(x: Dictionary) -> bool: return x.get("shuffle", false)):
			return "An entrance for the shuffle of items shuts the tile for others in an ordinary game."
	if not w.is_empty() and there.any(func(x: Dictionary) -> bool: return x.kind == "entrance"):
		for l: Array in [ways.call(here), ways.call(there)]:
			if not l.is_empty() and l.all(func(x: Dictionary) -> bool: return x.doors == NONE) and not l.any(func(x: Dictionary) -> bool: return _home(p, to).has(x.id)):
				return "There is an entrance already. One by which Link only comes out stays alone when it is moved."
	var taken := range(4).filter(func(i: int) -> bool: return there.any(func(x: Dictionary) -> bool: return x.kind == "entrance" and x.doors[i] != ""))
	for y: Dictionary in here:
		if y.kind == "entrance" and (taken.any(func(i: int) -> bool: return y.doors[i] != "") if y.has("doors") else taken.size() == 4):
			return "There is an entrance already, %s." % ("from all sides" if taken.size() == 4 else " and ".join(taken.map(func(i: int) -> String: return SIDES[i])))
	return ""


## Can these two be on one tile, by what they are? On one for the shuffle stands a mountain if it is below another boulder
## than that near Rauru.
static func _fit(p: ModProject, e: Dictionary, on: Dictionary) -> bool:
	if e.kind != "entrance" or not on.kind in ["entrance", "boulder", "monster"]:
		return false
	return on.kind == "entrance" or is_hidden(p, e.gid) and (not e.get("shuffle", false) or "_Rauru_Boulder" in str(on.get("info", "")))


## What moves when this thing does, and itself, [] = it is gone
static func goes_along(p: ModProject, e: Dictionary) -> Array:
	var w := _find(p, e)
	return [] if w.is_empty() else _along(p, things(p), w)


## The things that move when the one at `w` does. With an entrance go the others on its tile, as the two ends of a town, and
## the marks for the pause map, but for one that has always been here while the entrance has not. The boulder near Rauru and
## the entrance for the shuffle below it go together: each without the other would be a mountain in the pass.
static func _along(p: ModProject, all: Array, w: Array) -> Array:
	var e: Dictionary = all.filter(func(x: Dictionary) -> bool: return x.layer == w[0] and x.at == w[1])[0]
	var here := all.filter(func(x: Dictionary) -> bool: return x.cell == e.cell)
	var both: bool = e.kind in ["entrance", "boulder"] and here.any(func(x: Dictionary) -> bool: return x.get("shuffle", false)) \
		and here.any(func(x: Dictionary) -> bool: return x.kind == "boulder")
	var guest := not here.any(func(x: Dictionary) -> bool: return x.kind == "entrance" and _home(p, e.cell).has(x.id))
	return here.filter(func(x: Dictionary) -> bool:
		match x.kind if x != e else "":
			"entrance":
				return e.kind == "entrance" or both
			"scene":
				return (e.kind == "entrance" or both) and not (guest and _home(p, e.cell, true).has(x.id))
			"boulder":
				return both
		return x == e)


## Moves a thing to another tile, "" = done, else why not. Whatever belongs to it goes with it (_along), and with an
## entrance the sparkle for hidden places. What can be seen takes the water for the boots away. A place outside that is in
## a wall now becomes the usual one. What stays behind: _leave.
static func move_thing(p: ModProject, e: Dictionary, to: Vector2i) -> String:
	var w := _find(p, e)
	if w.is_empty():
		return "It is not there any more."
	var from := _cell(_object(p, w))
	if from == to:
		return ""
	var why := why_not(p, e, to)
	if why != "":
		return why
	var all := things(p)
	var here := _along(p, all, w)
	var kinds := here.map(func(x: Dictionary) -> String: return x.kind)
	var covered := all.any(func(x: Dictionary) -> bool: return x.cell == from and x.kind in ["boulder", "monster"])
	var walked: bool = covered or inside(from) and tables(p).walls[from.x * SIZE + from.y] == 0
	var own_wall := here.any(func(x: Dictionary) -> bool: return _fields(_object(p, [x.layer, x.at])).has("_Solid"))
	var wet: bool = tables(p).boots.has(to)
	var bare := not all.any(func(x: Dictionary) -> bool: return x.cell == from and x.kind != "scene" and not x in here)
	var again := here.filter(func(x: Dictionary) -> bool: return x.kind == "entrance" and _was_so(p, x, to))
	p.begin("Move")
	for x: Dictionary in here:
		var keys := ["layers", x.layer, "objects", x.at]
		p.put(PATH, keys + ["x"], to.x * TILE)
		p.put(PATH, keys + ["y"], (to.y + (1 if _object(p, [x.layer, x.at]).has("gid") else 0)) * TILE)
		_come_home(p, x, to, x in again)
	if wet and here.any(func(x: Dictionary) -> bool: return x.kind != "scene" and not is_hidden(p, x.gid)):
		_dry(p, to)
	var ever: bool = original(p).walls[to.x * SIZE + to.y] != 0 and here.any(func(x: Dictionary) -> bool: return _home(p, to).has(x.id))
	if walked and not ever or not "entrance" in kinds:      # some are in a wall in the original: the middle of the circle
		_let_in(p, to)
	if "boulder" in kinds or "monster" in kinds:
		_let_in(p, from)
	var i := layer(p, SPARKLES)
	if "entrance" in kinds and i >= 0 and inside(from) and int(map(p).layers[i].data[from.y * SIZE + from.x]) != 0:
		put_tiles(p, SPARKLES, {from: 0, to: int(map(p).layers[i].data[from.y * SIZE + from.x])})
	if bare:
		_leave(p, from, own_wall)
	for x: Dictionary in here:
		if x.kind == "entrance":
			_beside(p, x, to)
	p.commit()
	return ""


## Can Link stand there, with or without the boots?
static func _stands(t: OWMapTables, c: Vector2i) -> bool:
	return inside(c) and (t.walls[c.x * SIZE + c.y] == 0 or t.boots.has(c))


## ... or can the hammer or the flute make room for him (ow_player.gd _hammer, _flute)? The hammer asks for the tile, not
## for the boulder: a painted one breaks as well. `cleared`: what _cleared says, for whoever asks for many tiles.
static func _gets_onto(t: OWMapTables, c: Vector2i, cleared := {}) -> bool:
	if _stands(t, c) or not inside(c):
		return inside(c)
	var tile := t.tiles[c.x * SIZE + c.y] & 255
	return tile == 0x30 or tile >= 0x60 and tile <= 0x67 or (_cleared(t) if cleared.is_empty() else cleared).has(c) or t.hammer.has(c) \
		or c == t.places.get("_New_Kasuto01")


## What the hammer or the flute takes away, and the way in that opens when the circle is done
static func _cleared(t: OWMapTables) -> Dictionary:
	var out := {}
	for b: Array in t.boulders + t.devils.values():
		out[b[0]] = true
	out[_circle_opens(t)] = true
	return out


## Are there walls on all four sides of `c`? He walks in no other direction. `but`: this tile is about to change, so it
## may be free.
static func walled_in(t: OWMapTables, c: Vector2i, but := Vector2i(-1, -1)) -> bool:
	return STEPS.all(func(d: Vector2i) -> bool: return c + d != but and not _gets_onto(t, c + d))


## Is Link shut in when he stands on `c`? {tile: true} of all that he can walk on from there, `c` among them, {} = he gets
## on. Whether he has what he needs for that is not asked: it may be meant so. More than one tile is not called shut in if
## a table was written by hand, as that counts more than the map and may open a way.
static func shut_in(p: ModProject, c: Vector2i) -> Dictionary:
	var t := tables(p)
	if not is_same(t, _walked.get("of")):
		_walked = {"of": t, "cleared": _cleared(t), "docks": {}}      # docks: tile -> the other ends of the routes that begin there
		for id: int in t.docks:
			if raft_goes(t, id):
				_walked.docks.get_or_add(t.docks[id], []).append(t.docks[id ^ 3])
		_gets_to = {}
	if not _gets_to.has(c):
		_walk(t, c)
	var tiles: Dictionary = _gets_to[c]
	return {} if tiles.size() > 1 and not _by_hand(p).is_empty() or _monsters_help(p, tiles) else tiles


## Finds that out, as far as the map says it, and at once for all tiles for which it is the same. What gets him on, beside
## what makes room for him (_gets_onto): an entrance that he walks into, and the raft, which does not start if he comes onto
## the dock from the side where the water is (main.gd, _check_ow_exits).
static func _walk(t: OWMapTables, c: Vector2i) -> void:
	var cleared: Dictionary = _walked.cleared
	var eye = t.places.get("_Three_Eye_Rock_Palace01")
	var tiles := {c: true}
	var todo := [c]
	var same := _gets_onto(t, c, cleared)      # he gets back to each of them. Not surely with the raft
	var on := false
	var n := 0
	while n < todo.size() and not on:
		for i in 4:
			var to: Vector2i = todo[n] + STEPS[i]
			if to != eye and not _gets_onto(t, to, cleared):
				continue
			if _gets_to.get(to, tiles).is_empty() or _goes_into(t, to, i):
				on = true
				break
			for over: Vector2i in _walked.docks.get(to, []):
				if (over - to).sign() != -STEPS[i] and not tiles.has(over):
					same = false
					tiles[over] = true
					todo.append(over)
			if not tiles.has(to):
				tiles[to] = true
				todo.append(to)
		n += 1
	for x: Vector2i in todo if same else [c]:
		_gets_to[x] = {} if on else tiles


## Does he get into an entrance on this tile when he comes walking this way (its place in STEPS)? The hammer opens two that
## are shut, and the flute one (ow_player.gd _ow_open_world_cell).
static func _goes_into(t: OWMapTables, c: Vector2i, way: int) -> bool:
	var e = t.cells.get(c)
	return e != null and e.access_rm[way] != null and (int(e.open) == 1 or t.hammer.get(c) == 0x0101
		or c in [t.places.get("_New_Kasuto01"), t.places.get("_Three_Eye_Rock_Palace01")])


## May a monster get him away from these tiles? One that catches him leads him into the entrance on which he stands, if that
## is there for it, or into a room for encounters (main.gd, _encounter_target). By that one he comes back to where he was,
## unless it has a door into another room. None of the original has.
static func _monsters_help(p: ModProject, tiles: Dictionary) -> bool:
	var t := tables(p)
	var grounds = p.at(MEETINGS, ["biome_tiles"])
	var all: Array = grounds.values() if grounds is Dictionary else []
	if not tiles.keys().any(func(c: Vector2i) -> bool:
			var code := t.tiles[c.x * SIZE + c.y]
			return code >> 8 == OWMapTables.PICTURES[PICTURE] and all.any(func(g: Variant) -> bool: return g is Array and float(code & 255) in g)):
		return false
	return tiles.keys().any(func(c: Vector2i) -> bool: return t.cells.has(c) and (t.cells[c].special_enc or t.cells[c].no_enc)) \
		or encounters(p).values().any(func(zone: Dictionary) -> bool: return zone.values().any(func(r: String) -> bool:
			return RoomBook.exits(p, r).any(func(e: Dictionary) -> bool: return leads_in(p, str(e.get("name", ""))) != "")))


## What is said of tiles in which he is shut in
static func how_small(tiles: Dictionary) -> String:
	return "there are walls on all sides" if tiles.size() == 1 else "there are only %d tiles he can walk on, with walls on all sides" % tiles.size()


## Is the Three Eye Rock Palace at `c` one that the flute can never open? He plays it two tiles above (ow_player.gd _flute).
static func no_flute(t: OWMapTables, c: Vector2i, but := Vector2i(-1, -1)) -> bool:
	var eye = t.places.get("_Three_Eye_Rock_Palace01")
	return eye != null and int(t.cells[eye].open) != 1 and c + Vector2i(0, -2) != but and not _gets_onto(t, c + Vector2i(0, -2))


## The places beside an entrance that was moved to `c`: one that is in a wall or off the map there becomes the usual one.
static func _beside(p: ModProject, e: Dictionary, c: Vector2i) -> void:
	if e.lands.all(func(l: Dictionary) -> bool: return l.by == Vector2i.ZERO):
		return
	var w := [e.layer, e.at]
	var t := tables(p)
	var lands := _lands(t, _fields(_object(p, w)))
	var new := lands.map(func(l: Dictionary) -> Dictionary: return l if l.by == Vector2i.ZERO or _stands(t, c + l.by) else _usual_land(p, c, e.room, l.door))
	if new != lands:
		_put_field(p, w, "_AccessOw", lands_words(new))
		if not _stands(t, c):
			_let_in(p, c)


## Where he stands when he comes out by this one door of an entrance here
static func _usual_land(p: ModProject, c: Vector2i, room: String, door: String) -> Dictionary:
	for l: Dictionary in usual_ways(p, c, room).lands + usual_ways(p, c, room, door).lands:
		if l.door == door:
			return l
	return {"door": door, "dir": AS_HE_CAME, "by": Vector2i.ZERO}


## What stands on this tile of the built-in map: {id -> object}, or its marks for the pause map
static func _home(p: ModProject, c: Vector2i, marks := false) -> Dictionary:
	if _homes.is_empty():
		_homes = {true: {}, false: {}}
		for l: Dictionary in p.own(PATH).layers:
			if not _kind(l.name) in ["", "area"]:
				for o: Dictionary in l.get("objects", []):
					_homes[_kind(l.name) == "scene"].get_or_add(_cell(o), {})[int(o.id)] = o
	return _homes[marks].get(c, {})


## Would this entrance have the places outside that it has in the built-in map, had _beside not changed them?
static func _was_so(p: ModProject, e: Dictionary, to: Vector2i) -> bool:
	var o: Dictionary = _home(p, to).get(e.id, {})
	if o.is_empty() or OWMapTables.full(e.room) != _fields(o)._RmName:
		return false
	var own := _lands(tables(p), _fields(o))
	return own != e.lands and own.size() == e.lands.size() and range(own.size()).all(func(i: int) -> bool:
		return e.lands[i] == own[i] or e.lands[i].door == own[i].door and e.lands[i] == _usual_land(p, e.cell, e.room, own[i].door))


## A thing that is again where the built-in map has it: what moving changed is as it was there, so that nothing is left of it
static func _come_home(p: ModProject, e: Dictionary, to: Vector2i, places: bool) -> void:
	var o: Dictionary = _home(p, to).get(e.id, {})
	if o.is_empty():
		return
	_put_wall(p, [e.layer, e.at], _fields(o).get("_Solid"))
	if places:
		_put_field(p, [e.layer, e.at], "_AccessOw", _fields(o)._AccessOw)
	var ground := _at(map(p), GROUND, to)
	var wall := _at(map(p), WALLS, to)
	var own := _here(p, _at(p.own(PATH), GROUND, to))
	var filled := own == 0 and ground != 0 and ground == _around(p, to)          # by _leave
	if (filled or ground == own) and wall == usual_wall(p, ground):
		put_tiles(p, GROUND, {to: own})
		put_tiles(p, WALLS, {to: _here(p, _at(p.own(PATH), WALLS, to))})


## What stands in a layer of tiles, 0 also if the map lacks it
static func _at(m: Dictionary, name: String, c: Vector2i) -> int:
	for l: Dictionary in m.layers:
		if str(l.get("name", "")) == name:     # one written by hand may have none
			return int(l.data[c.y * SIZE + c.x])
	return 0


## The ground that the tiles around this one have most often, the sea among them
static func _around(p: ModProject, c: Vector2i) -> int:
	var count := {}
	for d: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
		if inside(c + d):
			var g := _at(map(p), GROUND, c + d)
			count[g] = count.get(g, 0) + 1
	var out: int = count.keys()[0]
	for g: int in count:
		if count[g] > count[out]:
			out = g
	return out


## The tile from which the last thing was taken. Only where the built-in map has a thing can something be amiss below it;
## anywhere else is what was there before, and no ground is the sea. If there is none, it gets that of the tiles around it.
## Its wall is the usual one again if the thing had one of its own (_Solid): nobody saw that there is another in the map, as
## below the boulders of the circle.
static func _leave(p: ModProject, c: Vector2i, own_wall: bool) -> void:
	if _home(p, c).is_empty():
		return
	var ground := _at(map(p), GROUND, c)
	var none := ground == 0 and _at(p.own(PATH), GROUND, c) == 0
	if none:
		ground = _around(p, c)
		put_tiles(p, GROUND, {c: ground})
	if (none or own_wall) and not tables(p).boots.has(c):
		put_tiles(p, WALLS, {c: usual_wall(p, ground)})


## Takes an entrance away, with the others on its tile if it is not to be this one `alone`. The doors of its room stay as
## they are.
static func drop_entrance(p: ModProject, e: Dictionary, alone := false) -> void:
	var w := _find(p, e)
	if w.is_empty():
		return
	var c := _cell(_object(p, w))
	var own_wall := _fields(_object(p, w)).has("_Solid")
	var here := things(p).filter(func(x: Dictionary) -> bool: return x.cell == c and x.kind != "scene")
	var tile := here.filter(func(x: Dictionary) -> bool: return x.kind == "entrance")
	var gone := tile.filter(func(x: Dictionary) -> bool: return not alone or x.layer == w[0] and x.at == w[1])
	p.begin("Remove entrance")
	for x: Dictionary in gone:
		w = _find(p, x)
		var list: Array = map(p).layers[w[0]].objects.duplicate()
		list.remove_at(w[1])
		p.put(PATH, ["layers", w[0], "objects"], list)
		if int(x.id) >= int(p.own(PATH).nextobjectid) and int(x.id) == int(map(p).get("nextobjectid", 0)) - 1:
			p.put(PATH, ["nextobjectid"], x.id)     # made and taken away again: as if nothing had been
	for x: Dictionary in tile:                 # the last one said for all of them whether they are open
		w = _find(p, x) if not x in gone and x.doors != NONE else []
		if not w.is_empty():
			_put_field(p, w, "_Open", int(x.open))
			_put_field(p, w, "_CutScene", "_Fall_%02X" % x.falls if x.falls else "0")
	if gone.size() == tile.size() and layer(p, SPARKLES) >= 0:
		put_tiles(p, SPARKLES, {c: 0})
	if gone.size() == here.size():
		_leave(p, c, own_wall)
	p.commit()


## An entrance that is not there yet: on this tile, into this room, and in the picture `gid` (0 = a cave, or that of the
## entrance which is there already). Doors and places outside are those of usual_ways. Beside another one on the tile it is
## for whoever comes from the sides that are free. If none is, it is only made when `door` is named: he comes out there by
## it, as from the back of a palace. Returns it as entrances() has it, {} = there is no such room, or why_not.
static func new_entrance(p: ModProject, cell: Vector2i, room: String, door := "", gid := 0) -> Dictionary:
	var others := on_its_tile(p, {"cell": cell})
	if gid == 0:
		gid = number(p, PICTURE, 0xC0) if others.is_empty() else others[0].gid
	var new := {"kind": "entrance", "gid": gid}
	if door != "":
		new.doors = NONE
	if not RoomBook.exists(p, room) or why_not(p, new, cell) != "":
		return {}
	var ways := usual_ways(p, cell, room, door)
	ways.open = true
	for x: Dictionary in others:               # the game has one `open` and one `falls` for the tile
		for i in 4:
			if x.doors[i] != "":
				ways.doors[i] = ""
				ways.merge({"open": x.open, "falls": x.falls}, true)
	if not others.is_empty() and ways.doors == NONE and ways.lands.is_empty():
		return {}
	p.begin("New entrance")
	_bring_pictures(p, [gid])
	var i := _layer_there(p, layer_for(room))
	var id := int(map(p).get("nextobjectid", 1))
	for l: Dictionary in map(p).layers:
		for o: Dictionary in l.get("objects", []):
			id = maxi(id, int(o.get("id", 0)) + 1)
	var fields := {"_AccessOw": lands_words(ways.lands), "_AccessRm": doors_words(ways.doors), "_Change": 0,
		"_CutScene": "_Fall_%02X" % ways.falls if ways.falls else "0", "_Info": "0", "_Open": int(ways.open), "_RmName": OWMapTables.full(room)}
	if not is_hidden(p, gid):
		fields._Solid = 0
	var o := {"gid": gid, "height": TILE, "id": id, "name": "", "properties": fields.keys().map(
		func(k: String) -> Dictionary: return {"name": k, "type": "string" if fields[k] is String else "int", "value": fields[k]}),
		"rotation": 0, "type": "", "visible": true, "width": TILE, "x": cell.x * TILE, "y": (cell.y + 1) * TILE}
	p.put(PATH, ["layers", i, "objects"], map(p).layers[i].objects + [o])
	p.put(PATH, ["nextobjectid"], id + 1)
	if not is_hidden(p, gid):
		_dry(p, cell)
	_let_in(p, cell)
	_lead_out(p, ways.lands)
	p.commit()
	return entrances(p).filter(func(e: Dictionary) -> bool: return e.id == id)[0]


## The layer in which the original has the entrances to the rooms of this area
static func layer_for(room: String) -> String:
	var area := RoomBook.area_of(room)
	var n := "_Exit_" + ("Town" if area.begins_with("Town") else "Palace" if area.begins_with("Palc") else area)
	return n if n in ["_Exit_Town", "_Exit_Palace", "_Exit_MazIs", "_Exit_DthMt", "_Exit_EastA"] else "_Exit_WestA"


## {doors, lands, falls} for an entrance to this room, as the original does it most often:
##   a way in from above   he falls in from all sides, and by the other doors he comes out on the tile
##   the door 00, shut, and both edges   it is the mark for where he begins, in the middle. He goes on to the side at which
##                         he leaves
##   both edges            a tunnel: whoever comes from the left is at the left edge. In a passage, across or down, he comes
##                         out beyond the entrance
##   one door              in and out by this one from all sides
## Otherwise he stands on the entrance when he comes out and looks to where he can walk. Other doors are those of
## houses: they count only in a room that has nothing else. Only what leads to the overworld or nowhere is taken, and by
## which he does not come out at another entrance already (if all do, he gets in here and comes out there), unless `door`
## names one: then it is that alone, for a tunnel with two mouths.
static func usual_ways(p: ModProject, cell: Vector2i, room: String, door := "") -> Dictionary:
	var out := {"doors": ["", "", "", ""], "lands": [], "falls": 0}
	var all := RoomBook.exits(p, room)
	if door == "" and all.any(func(e: Dictionary) -> bool: return RoomBook.way(e) in [RoomBook.Way.LEFT, RoomBook.Way.RIGHT, RoomBook.Way.FROM_ABOVE]):
		all = all.filter(func(e: Dictionary) -> bool: return RoomBook.way(e) != RoomBook.Way.DOOR or RoomBook.number(e, "num") & 15 == 0 and RoomBook.number(e, "open", 1) == 0)
	var elsewhere := {}                        # doors by which he comes out at another entrance
	for x: Dictionary in entrances(p) if door == "" else []:
		for l: Dictionary in x.lands if x.cell != cell else []:
			elsewhere[l.door] = true
	var ours := func(e: Dictionary) -> bool: return _is_free(p, e) and not elsewhere.has(e.get("name"))
	var by := {}                               # kind of door -> the first one of it
	for e: Dictionary in all:
		if (ours.call(e) if door == "" else e.get("name") == door) and not by.has(RoomBook.way(e)):
			by[RoomBook.way(e)] = str(e.get("name", ""))
	var L := RoomBook.Way.LEFT
	var R := RoomBook.Way.RIGHT
	if by.is_empty():                          # he gets in, but comes out somewhere else
		var some := all.filter(func(e: Dictionary) -> bool: return RoomBook.way(e) in [L, R, RoomBook.Way.DOOR]) + all
		if some.is_empty():
			return out
		by[RoomBook.way(some[0])] = str(some[0].get("name", ""))
	var t := tables(p)
	var step := {RIGHT: Vector2i(1, 0), LEFT: Vector2i(-1, 0), DOWN: Vector2i(0, 1), UP: Vector2i(0, -1)}
	var free := func(dir: int) -> bool:        # water for the boots too
		var c: Vector2i = cell + step[dir]
		return inside(c) and (t.walls[c.x * SIZE + c.y] == 0 or t.boots.has(c))
	var ways := WALKS.filter(free)
	var to := {L: UP, R: DOWN} if ways == [DOWN, UP] else {L: LEFT, R: RIGHT}       # to which side these two lead
	var middle := by.has(L) and by.has(R) and by.has(RoomBook.Way.DOOR)
	var tunnel := by.has(L) and by.has(R) and not middle and not by.has(RoomBook.Way.FROM_ABOVE)
	var in_by: String = by.values()[0]
	for way: int in [R, L, RoomBook.Way.DOOR if middle else L, RoomBook.Way.FROM_ABOVE]:
		in_by = by.get(way, in_by)
	out.doors = [by[L], by[R], by[L], by[R]] if tunnel else [in_by, in_by, in_by, in_by]
	out.falls = DOWN if by.has(RoomBook.Way.FROM_ABOVE) else 0
	for way: int in by:
		if not ours.call(RoomBook.find_exit(p, by[way])[1]) or way in [RoomBook.Way.LIFT_DOWN, RoomBook.Way.LIFT_UP, RoomBook.Way.FALL] and by.size() > 1:
			continue
		var dir: int = to.get(way, LEFT if way == RoomBook.Way.FROM_ABOVE else AS_HE_CAME)
		if dir != AS_HE_CAME and not dir in ways and not ways.is_empty() and not middle and out.falls == 0:
			dir = DOWN if DOWN in ways else ways[-1]
		out.lands.append({"door": by[way], "dir": dir, "by": step[dir] if tunnel and ways in [[RIGHT, LEFT], [DOWN, UP]] else Vector2i.ZERO})
	return out


# ------------------------------------------------------------------ areas
## The rectangles that say which encounters happen where: [{layer, at, id, name, rect}, ...], name like WestA_01, rect in
## tiles. An area can have several.
static func zones(p: ModProject) -> Array:
	var out := []
	var layers: Array = map(p).layers
	for i in layers.size():
		var n := str(layers[i].get("name", ""))
		if layers[i].get("type") != "objectgroup" or _kind(n) != "area":
			continue
		for at: int in layers[i].objects.size():
			var o: Dictionary = layers[i].objects[at]
			var size := Vector2i(roundi(float(o.get("width", 0)) / TILE), roundi(float(o.get("height", 0)) / TILE))
			out.append({"layer": i, "at": at, "id": int(o.get("id", 0)), "name": n.substr(5, 5) + "_" + n.right(2), "rect": Rect2i(_cell(o), size)})
	return out


## The areas [[name, rect], ...], in the order of the map, as they count where they lie on each other: of those on a tile
## the last one here does. It is what the game takes when Link is walking there already (main.gd, _encounter_target): the
## last area of the map that has the tile gives the region, and of the region's areas there the lowest number counts. So
## each is followed by what it covers of those of its region that have a lower one.
static func counting(areas: Array) -> Array:
	var out := []
	for i in areas.size():
		var a: Array = areas[i]
		var lower := areas.slice(0, i).filter(func(b: Array) -> bool: return b[0].left(5) == a[0].left(5) and b[0] < a[0] and b[1].intersects(a[1]))
		lower.sort_custom(func(b: Array, c: Array) -> bool: return b[0] > c[0])
		out.append(a)
		out.append_array(lower.map(func(b: Array) -> Array: return [b[0], b[1].intersection(a[1])]))
	return out


## The name of the one that counts on this tile, "" = none
static func area_at(areas: Array, c: Vector2i) -> String:
	var here := counting(areas.filter(func(a: Array) -> bool: return a[1].has_point(c)))
	return here[-1][0] if not here.is_empty() else ""


## Writes the rectangle of an area: `rect` of what zones() gave, as far as it is on the map
static func put_zone(p: ModProject, z: Dictionary) -> void:
	var w := _find(p, z)
	var r: Rect2i = z.rect.abs().intersection(Rect2i(0, 0, SIZE, SIZE))
	if w.is_empty() or not r.has_area():
		return
	p.begin("Area")
	var keys := ["layers", w[0], "objects", w[1]]
	for k: Array in [["x", r.position.x], ["y", r.position.y], ["width", r.size.x], ["height", r.size.y]]:
		p.put(PATH, keys + [k[0]], k[1] * TILE)
	p.commit()


## area (as in zones: WestA_01) -> {kind of ground (GROUNDS) -> room}
static func encounters(p: ModProject) -> Dictionary:
	var out := {}
	var rooms = p.at(MEETINGS, ["rooms"])
	for k: String in rooms if rooms is Dictionary else {}:
		for g: String in GROUNDS:
			if k.begins_with("_Rm" + g + "_"):
				out.get_or_add(k.trim_prefix("_Rm" + g + "_"), {})[g] = str(rooms[k])
	return out


## Encounters on this ground in this area lead to `room` from now on, "" = to none. That makes it a room for encounters:
## whoever leaves it stands where he was on the overworld (main.gd _travel_to_ow). A room that no encounter leads to any
## more is what it was before.
static func put_encounter(p: ModProject, zone: String, ground: String, room: String) -> void:
	var keys := ["rooms", "_Rm%s_%s" % [ground, zone]]
	var was := str(p.at(MEETINGS, keys, ""))
	if room == was:
		return
	p.begin("Encounter")
	p.put(MEETINGS, keys, room if room != "" else ModProject.GONE)
	if RoomBook.exists(p, room):
		if RoomBook.number(p.at(RoomBook.ROOMS, ["rooms", room]), "encounter") == 0:
			p.put(RoomBook.ROOMS, ["rooms", room, "encounter"], 1)
		_lead_out(p, RoomBook.exits(p, room).filter(func(e: Dictionary) -> bool: return RoomBook.way(e) in [RoomBook.Way.LEFT, RoomBook.Way.RIGHT]).map(
			func(e: Dictionary) -> Dictionary: return {"door": str(e.get("name", ""))}))
	if RoomBook.exists(p, was) and not was in p.at(MEETINGS, ["rooms"], {}).values():
		p.put(RoomBook.ROOMS, ["rooms", was, "encounter"], p.own_at(RoomBook.ROOMS, ["rooms", was, "encounter"], ModProject.GONE))
		var list := RoomBook.exits(p, was).duplicate(true)
		for e: Dictionary in list:
			if RoomBook.way(e) in [RoomBook.Way.LEFT, RoomBook.Way.RIGHT] and str(e.get("goto")) == "OW" and not tables(p).landings.has(OWMapTables.full(str(e.name), 2)):
				var own := RoomBook.tables(p.own_at(RoomBook.ROOMS, ["rooms", was, "exits"])).filter(func(x: Dictionary) -> bool: return x.name == e.name)
				e.goto = null if own.is_empty() else own[0].goto
		RoomBook.put_exits(p, was, list)
	p.commit()


# ------------------------------------------------------------------ what does not work
## What is wrong with the overworld, in words, and is not already so in the original: what OWMapTables finds in the map
## (the game writes that to its log), and what only shows when one looks at the whole.
static func faults(p: ModProject) -> PackedStringArray:
	var out := tables(p).faults.duplicate()
	out.append_array(_by_hand(p))
	out.append_array(_lost_places(tables(p), original(p)))
	out.append_array(_closed_ways(p))
	out.append_array(_odd_areas(p))
	out.append_array(_odd_encounters(p))
	return out


## Files of the adventure that go over the map, or below it
static func _by_hand(p: ModProject) -> PackedStringArray:
	var out: PackedStringArray = []
	for path: String in OWMapFile.TABLES:
		var file := p.file_of(path)
		if FileAccess.file_exists(file):
			var d = ModProject._parse(ModFiles.read(file))
			if d is Dictionary and not ModFiles.changes(d, p.own(path)).is_empty():
				out.append("%s was written by hand. What stands in it counts, whatever the map says." % file.get_file())
	if FileAccess.file_exists(p.folder.path_join("ow_tile_data/OverworldData01.txt")):
		out.append("OverworldData01.txt is in this adventure: its tiles and walls count wherever the map is still that of the original.")
	return out


## What the story looks for on the map
static func _lost_places(t: OWMapTables, first: OWMapTables) -> PackedStringArray:
	var out: PackedStringArray = []
	var lost := {}                             # name -> is something of it still there?
	for k: String in first.places:
		if not t.places.has(k):
			lost[k.left(-2)] = t.places.keys().any(func(x: String) -> bool: return x.left(-2) == k.left(-2))
	for k: String in lost:
		out.append("%s%s is not on the map any more" % ["one side of " if lost[k] else "", story_name("0001_Town" + k)])
	if first.hammer.values().any(func(n: int) -> bool: return not n in t.hammer.values()):
		out.append("the house in the forest is not on the map any more")
	if t.devils.size() < first.devils.size():
		out.append("the River Devil is not on the map any more")
	if t.rauru_pass == null:
		out.append("the boulder near Rauru is not on the map any more")
	var hole = _circle_opens(t)
	if hole != null and not t.cells.has(hole):
		out.append("the boulder circle opens at %d,%d, three tiles below its boulder 01, but no entrance is there" % [hole.x, hole.y])
	return out


## Does the game take the wall of the entrance on `c` away when it opens it (ow_player.gd _ow_change_tile)? With the hammer
## New Kasuto and the house in the forest, with the flute the palace, unless that is open from the start: then the tune does
## nothing.
static func opens(t: OWMapTables, c: Vector2i) -> bool:
	return c == t.places.get("_New_Kasuto01") or t.hammer.get(c) == 0x0101 \
		or c == t.places.get("_Three_Eye_Rock_Palace01") and int(t.cells[c].open) != 1 and not no_flute(t, c)


## Where the way in is when all boulders of the circle are gone (OWMapTables.ow_hammer), null = the circle is not whole
static func _circle_opens(t: OWMapTables) -> Variant:
	return t.circle[1] + Vector2i(0, 3) if range(1, 9).all(func(i: int) -> bool: return t.circle.has(i)) else null


## Entrances that nobody gets to, and doors by which nobody gets back to his place
static func _closed_ways(p: ModProject) -> PackedStringArray:
	var out: PackedStringArray = []
	var t := tables(p)
	var first := original(p)
	var covered := _cleared(t)
	var shut := {}
	for c: Vector2i in t.cells:
		var at := c.x * SIZE + c.y
		if t.walls[at] != 0 and not t.boots.has(c) and not covered.has(c) and not opens(t, c) and t.cells[c].access_rm.any(func(d: Variant) -> bool: return d != null) \
				and not (first.cells.has(c) and first.walls[at] != 0):
			shut[c] = true
			out.append("the entrance to %s at %d,%d stands in a wall, Link cannot walk there" % [t.cells[c].room, c.x, c.y])
	var eye = t.places.get("_Three_Eye_Rock_Palace01")
	if eye != null and no_flute(t, eye):
		out.append("the flute cannot open the Three Eye Rock Palace at %d,%d: Link cannot stand two tiles above it" % [eye.x, eye.y])
	var stuck := {}                            # tiles from which he does not get on, and that is said: once for all of a place
	for id: int in t.docks:
		var tiles := shut_in(p, t.docks[id]) if raft_goes(t, id) and not stuck.has(t.docks[id]) else {}
		if not tiles.is_empty():
			stuck.merge(tiles)
			out.append("Link cannot walk away from the dock at %d,%d: %s" % [t.docks[id].x, t.docks[id].y, how_small(tiles)])
	var said := {}                             # door -> the places that entrances say for it
	var at_home := {}                          # door -> its entrance, if he comes out on that
	for e: Dictionary in entrances(p):
		for l: Dictionary in e.lands:
			said.get_or_add(OWMapTables.full(l.door, 2), {})[e.cell + l.by] = true
			if l.by == Vector2i.ZERO:
				at_home[OWMapTables.full(l.door, 2)] = e.cell
	var before: Dictionary = p.own(RoomBook.ROOMS).rooms
	var rooms := _rooms(p)
	for r: String in rooms:
		if RoomBook.number(rooms[r], "encounter") != 0:
			continue
		for e: Dictionary in RoomBook.exits(p, r):
			if str(e.get("goto")) != "OW" or RoomBook.way(e) == RoomBook.Way.FROM_ABOVE or RoomBook.number(e, "open", 1) == 0:
				continue
			var name := OWMapTables.full(str(e.get("name", "")), 2)
			if not t.landings.has(name) and (first.landings.has(name) or not RoomBook.tables(before.get(r, {}).get("exits")).any(
					func(x: Dictionary) -> bool: return x.name == e.name and str(x.goto) == "OW")):
				out.append("no entrance says where Link comes out by the door %s, so it is near the North Castle" % e.name)
			if not t.landings.has(name):
				continue
			var c: Vector2i = t.landings[name][0]
			if said.get(name, {}).size() > 1:
				out.append("two entrances say where Link comes out by the door %s: at %s. It is %d,%d" % [e.name,
					" and at ".join(said[name].keys().map(func(x: Vector2i) -> String: return "%d,%d" % [x.x, x.y])), c.x, c.y])
			var as_ever: bool = first.landings.has(name) and first.landings[name][0] == c and not _stands(first, c)
			var opened := opens(t, c)          # the palace has a second end on its tile, by which nobody gets in
			var broken: bool = (covered.has(c) or opened) and t.cells.has(c) and t.cells.keys().all(       # by whoever got in
				func(x: Vector2i) -> bool: return (r in t.cells[x].access_room or opened and x == c and at_home.get(name) == c) == (x == c))
			if not _stands(t, c) and not shut.has(c) and not as_ever and not broken:
				out.append("by the door %s Link comes out at %d,%d, %s" % [e.name, c.x, c.y, "in a wall" if inside(c) else "outside the map"])
			elif _stands(t, c) and not stuck.has(c):
				var tiles := shut_in(p, c)
				if not tiles.is_empty():
					stuck.merge(tiles)
					out.append("by the door %s Link comes out at %d,%d and cannot walk away from there: %s" % [e.name, c.x, c.y, how_small(tiles)])
	return out


static func _odd_areas(p: ModProject) -> PackedStringArray:
	var out: PackedStringArray = []
	var all := zones(p).map(func(z: Dictionary) -> Array: return [z.name, z.rect])
	var said := {}                             # an area has up to six rectangles: one place of each two areas is enough
	for i in all.size():
		for z: Array in all.slice(i + 1):
			var both: Rect2i = all[i][1].intersection(z[1])
			if z[0] != all[i][0] and both.has_area() and not said.has([all[i][0], z[0]]):
				said[[all[i][0], z[0]]] = true
				out.append("the areas %s and %s overlap at %d,%d: there it is %s" % [all[i][0], z[0], both.position.x, both.position.y, area_at(all, both.position)])
	return out


static func _odd_encounters(p: ModProject) -> PackedStringArray:
	var out: PackedStringArray = []
	var rooms := _rooms(p)
	var all := encounters(p)
	var seen := {}
	for zone: String in all:
		for ground: String in all[zone]:
			var r: String = all[zone][ground]
			if not rooms.has(r):
				out.append("encounters in %s on %s lead to the room %s, which does not exist" % [zone, GROUNDS[ground].to_lower(), r])
			elif RoomBook.number(rooms[r], "encounter") == 0 and not seen.has(r):
				out.append("encounters lead to the room %s, but it is not marked for them in spawns.json (\"encounter\": 1): Link comes out of it near the North Castle" % r)
			seen[r] = true
	var behind := {}
	for c: Vector2i in tables(p).cells:
		for r in tables(p).cells[c].access_room:
			if r != null and not behind.has(r) and RoomBook.number(rooms[r], "encounter") != 0:
				behind[r] = true
				out.append("the room %s is for encounters and has an entrance at %d,%d: whoever leaves it stands where he went in, whichever door he takes" % [r, c.x, c.y])
	return out


## The same for a person who knows nothing of the tables, and where it is: [{text, tab (of the page, that shows it), and one
## of cell, door (Link comes out by it), zone, or none of them}, ...]
static func problems(p: ModProject) -> Array:
	var out := []
	for e: Dictionary in Array(faults(p)).map(_plainly.bind(p)):
		if not e in out:                       # each of two docks says the same of its route
			out.append(e)
	return out


## [what OWMapTables or faults() says, the same in plain words]: names of properties and numbers in hexadecimal are for those
## who write the map by hand, and they read them in the log of the game. What is wrong comes first: a line of the list may be
## longer than the panel is wide.
const PLAINLY := [["^_Exit\\w* at (\\d+),(\\d+): there is no room (\\S*)$", "there is no room $3, to which the entrance at $1,$2 leads"],
	["^encounters in (\\S+) on (.+) lead to the room (\\S+), which does not exist$", "there is no room $3, to which encounters in $1 on $2 lead"],
	["^_Exit\\w* at (\\d+),(\\d+): room (\\S+) has no door \\S+$", "the entrance at $1,$2 leads to a door of $3 that does not exist"],
	["^_Exit\\w* at (\\d+),(\\d+): it needs .*$", "the entrance at $1,$2 is not complete: the game leaves it out"],
	["^_Exit\\w* at (\\d+),(\\d+): _AccessRm .*$", "the doors of the entrance at $1,$2 cannot be read. Choose them anew"],
	["^_Exit\\w* at (\\d+),(\\d+): _AccessOw .*$", "where Link comes out at the entrance at $1,$2 cannot be read. Choose it anew"],
	["^\\w+ at (\\d+),(\\d+): there is another dock .*$", "the dock at $1,$2 is there twice: this one counts"],
	["^\\w+ at (\\d+),(\\d+): there is another \\S+, this one counts$", "the story has two places for what stands at $1,$2: this one counts"],
	["^\\w+ at (\\d+),(\\d+): an area has to be .*$", "the area at $1,$2 cannot be read: the game leaves it out"],
	["^\\w+ at (-?\\d+),(-?\\d+): outside the map$", "something stands at $1,$2, outside the map: the game leaves it out"],

	["^the boulder circle needs its eight boulders.*$", "a boulder of the circle is missing: the way in below it never opens"],
	["^layer .*: tiles that are not from .*$", "some tiles are from a picture that the overworld does not have: the game leaves them out"],
	["it is not marked for them in spawns.json \\(.*\\)", "it is not a room for encounters. Choose it anew in the table"]]


static func _plainly(fault: String, p: ModProject) -> Dictionary:
	var out := {"tab": "Entrances", "text": fault}
	for rule: Array in PLAINLY:
		out.text = RegEx.create_from_string(rule[0]).sub(out.text, rule[1])
	var raft := RegEx.create_from_string("^_Raft (\\w+): a route needs two docks").search(fault)
	if raft != null:
		out.text = _no_route(p, raft.get_string(1).hex_to_int())
	var area := RegEx.create_from_string("(?<![\\w])(WestA|EastA|DthMt|MazIs)_(\\d\\d)\\b")
	var m := area.search(out.text)
	if m != null:
		out.tab = "Encounters"
		out.zone = m.get_string()
	while m != null:
		out.text = out.text.replace(m.get_string(), zone_title(m.get_string()))
		m = area.search(out.text)
	m = RegEx.create_from_string("the door (_\\w+)").search(out.text)
	if m != null:                              # by its kind, as in the tab Doors
		var at := RoomBook.find_exit(p, m.get_string(1))
		out.door = m.get_string(1)
		if not at.is_empty():
			out.text = out.text.replace(m.get_string(), "the %s of %s" % [RoomBook.WAYS[RoomBook.way(at[1])].to_lower(), at[0]])
	m = RegEx.create_from_string("\\bat (-?\\d+),(-?\\d+)").search(out.text)
	if m != null and inside(Vector2i(m.get_string(1).to_int(), m.get_string(2).to_int())):
		out.cell = Vector2i(m.get_string(1).to_int(), m.get_string(2).to_int())
	out.text = RegEx.create_from_string("(-?\\d+),(-?\\d+)").sub(out.text, "$1, $2", true)
	out.text = out.text.left(1).to_upper() + out.text.substr(1) if not "." in out.text.get_slice(" ", 0) else out.text
	return out


## Does the raft go from the dock `id`? The other one is in the same row or column.
static func raft_goes(t: OWMapTables, id: int) -> bool:
	var other = t.docks.get(id ^ 3)
	return other != null and (other.x == t.docks[id].x or other.y == t.docks[id].y)


## Why the raft does not go between the dock `id` and its other one
static func _no_route(p: ModProject, id: int) -> String:
	var docks := tables(p).docks
	var a: Vector2i = docks.get(mini(id, id ^ 3), docks.get(id, Vector2i.ZERO))
	if not docks.has(id ^ 3):
		return "the raft does not go: the dock at %d,%d has no other one" % [a.x, a.y]
	var b: Vector2i = docks[maxi(id, id ^ 3)]
	return "the raft does not go: its docks at %d,%d and %d,%d are not in one row or column" % [a.x, a.y, b.x, b.y]


## An area in words: "Western Hyrule 1" for WestA_01
static func zone_title(zone: String) -> String:
	return "%s %d" % [RoomBook.AREAS.get(zone.left(5), zone.left(5)), zone.right(2).to_int()]
