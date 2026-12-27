class_name Partners
## What belongs to what in a room, and what a thing lacks to work: floor switches and what they open, a block and what
## brings it back, locked doors and keys, lifts and their doors, the puzzles, a smasher and the place that sets it off.
## The words say what the scripts of the game do; the places come from their own numbers.

const SWITCH := "SwchB"
const BLOCK := "PushA"
const REFRESHER := "PushableRefresher"
const TARGET := "target_i"                     # of a refresher: the place of its block in the list, counted from 1
const FALLING := ["Kakusu014", "Spawner_FallingBlock", "BlckB"]
## Those that name others of the room, and the kinds that they can name
const OWNERS := {"Challenge_SwitchB": [SWITCH], REFRESHER: [BLOCK], "Challenge_PushableMatching1": [BLOCK], "Challenge_BlockConfiguration": FALLING}
const TILE := 8
const NEW_BLOCK := 184                         # x of a block that is brought back, wherever the old one was


## What to say of the entity at place `i` of the room, and what belongs to it: {text, rows = places in the list, areas =
## places in the room in pixels, lacks = it does not work like this}. "" = nothing belongs to it
static func of(p: ModProject, room: String, i: int) -> Dictionary:
	return among(p, room, RoomBook.rows(p, room), i)


## The same with another list than the one of the room, such as while something is dragged
static func among(p: ModProject, room: String, rows: Array, i: int) -> Dictionary:
	var row: Dictionary = rows[i]
	match str(row.get("obj", "")):
		"Challenge_SwitchB":
			return _switches(p, room, rows, row)
		REFRESHER:
			return _refresher(p, room, rows, row)
		"LoDoA":
			return _locked(p, room, row)
		"ElevA":
			return _lift(p, room, row)
		"Challenge_PushableMatching1":
			return _matching(p, room, rows, row)
		"Challenge_BlockConfiguration":
			return _falling(rows, row)
		"Challenge_IntermittentPlatformSequence":
			return _platforms(p, room, row)
		"Challenge_Secret01":
			var at := Vector2(RoomBook.number(row, "x") + 8, RoomBook.number(row, "y") + 8)      # the headstone
			var size := Vector2(ChallengeSecret.RECT_W, ChallengeSecret.RECT_H)
			return _says("Link has to stand still in the frame for 30 seconds, looking to the right. A ghost comes, and if he goes on standing it leaves a bag.", [], [Rect2(at - size / 2, size)])
		EntityBook.SMASHER:
			return _smasher(p, room, row)
		"NPC_D":
			return _shop(p, room)
	return _part(p, room, rows, i)


static func _says(text: String, rows := [], areas := [], lacks := false) -> Dictionary:
	var out := {"text": text, "rows": [] as Array[int], "areas": [] as Array[Rect2], "lacks": lacks}
	out.rows.assign(rows)
	out.areas.assign(areas)
	return out


## The places in the list of all entities of this kind
static func all(rows: Array, obj: String) -> Array:
	return range(rows.size()).filter(func(i: int) -> bool: return rows[i].get("obj") == obj)


static func _title(obj: String) -> String:
	return "\"%s\"" % EntityBook.title(obj)


static func _and(list: Array) -> String:
	return " and ".join([", ".join(list.slice(0, -1)), list[-1]]) if list.size() > 1 else "".join(list)


## A part of a puzzle, or a block that is brought back: to which one it belongs
static func _part(p: ModProject, room: String, rows: Array, i: int) -> Dictionary:
	var obj := str(rows[i].get("obj", ""))
	var to := range(rows.size()).filter(func(k: int) -> bool: return obj in OWNERS.get(rows[k].get("obj"), []) and i in among(p, room, rows, k).rows)
	if to.is_empty():
		return _says("Nothing happens when it is pressed: there is no %s in this room." % _title("Challenge_SwitchB"), [], [], true) if obj == SWITCH else _says("")
	var names := {}
	for k: int in to:
		names[_title(rows[k].obj)] = true
	return _says("Belongs to %s." % _and(names.keys()), to)


# ------------------------------------------------------------------ the map
## [its walls (RoomBook.walls_of), its size in tiles]; nothing and 0, 0 without a map
static func _map(p: ModProject, room: String) -> Array:
	var m := RoomBook.map(p, room)
	return [RoomBook.walls_of(m), Vector2i(int(m.width), int(m.height))] if not m.is_empty() else [PackedInt32Array(), Vector2i.ZERO]


## Where a locked door stands that is put at this place: out of the wall it was put into, then down to the floor
static func door_at(p: ModProject, room: String, at: Vector2i) -> Rect2:
	var m := _map(p, room)
	var d := LockedDoor.new()
	if at.x >= 0 and at.x < m[1].x * TILE:     # beside the room there is no floor to look for
		d.solid = m[0]
		d.solid_w = m[1].x
		d.solid_h = m[1].y
	d.place_px(at.x, maxi(at.y, 0))
	var out := Rect2(d.xl, d.yt, d.ww, LockedDoor.DOOR_H)
	d.free()
	return out


## The waterfalls that a puzzle of floor switches dries up. It looks for them on the first layer for them.
static func waterfalls(p: ModProject, room: String) -> Array:
	var m := RoomBook.map(p, room)
	var root := Node.new()
	for l: Dictionary in m.get("layers", []):
		if RoomBook.is_drawn(l) and "LIQUID_03" in str(l.name):
			var tiles := TileMapLayer.new()
			tiles.name = "LIQUID_03"
			for i in l.data.size():
				if int(l.data[i]) != 0:
					tiles.set_cell(Vector2i(i % int(m.width), i / int(m.width)), 0, Vector2i.ZERO)
			root.add_child(tiles)
			break
	var c := ChallengeSwitch.make(4)
	c.setup_ver4(root)
	var out := c.water.map(func(w: Dictionary) -> Rect2: return Rect2(w.xl, w.yt, w.w, w.h))
	c.free()
	root.free()
	return out


# ------------------------------------------------------------------ each kind
static func _switches(p: ModProject, room: String, rows: Array, row: Dictionary) -> Dictionary:
	var ver := RoomBook.number(row, "ver", 1)
	var to := all(rows, SWITCH)
	var areas := []
	if ver == 1:
		areas = [door_at(p, room, Vector2i(RoomBook.number(row, "x"), RoomBook.number(row, "y")))]
	elif ver == 3:
		areas = _doors(p, room, [0]).areas
	elif ver == 4:
		areas = waterfalls(p, room)
	else:
		return _says("")
	if to.is_empty():
		return _says("There is no floor switch in this room, so nothing happens here.", to, areas, true)
	var pressed := "all %d floor switches of the room are pressed at once" % to.size()
	if to.size() <= 2:
		pressed = "the floor switch of the room is pressed" if to.size() == 1 else "both floor switches of the room are pressed at once"
	if ver == 1:
		return _says("When %s, the door in the frame opens and stays open until the game is loaded again." % pressed, to, areas)
	if ver == 3:
		if areas.is_empty():
			return _says("The floor switches open the door 00, and this room has none. \"New door...\", \"Door\" in the tab Doors makes one.", to, [], true)
		return _says("While %s, the door 00 is open." % pressed, to, areas)
	if areas.is_empty():
		return _says("There is no waterfall in this room. It has to be drawn on a layer \"Liquid without effect\" (tab Tiles).", to, [], true)
	return _says("When %s, the %s until Link leaves the room." % [pressed, "waterfall in the frame dries up" if areas.size() == 1 else "waterfalls in the frames dry up"], to, areas)


## The place of its block in the list, -1 = it has none
static func block_of(row: Dictionary) -> int:
	return maxi(RoomBook.number(row, TARGET) - 1, -1) if row.get("obj") == REFRESHER else -1


## The new block comes from above the view (PushableRefresher_update.gml).
static func _refresher(p: ModProject, room: String, rows: Array, row: Dictionary) -> Dictionary:
	if all(rows, BLOCK).is_empty():
		return _says("There is no %s in this room that it could bring back." % _title(BLOCK), [], [], true)
	var block := block_of(row)
	if block < 0 or block >= rows.size() or rows[block].get("obj") != BLOCK:
		return _says("It brings nothing back yet: choose the block.", [], [], true)
	var m := _map(p, room)
	var walls: PackedInt32Array = m[0]
	var size: Vector2i = m[1]
	var c := NEW_BLOCK / TILE
	var r := 0
	while c + 1 < size.x and r < size.y and walls[r * size.x + c] == 0 and walls[r * size.x + c + 1] == 0:
		r += 1
	if r == 0 and size.y > 32:                 # it begins at the upper edge of what is seen, not of the room
		r = size.y
	var way := [Rect2(c * TILE, 0, 16, r * TILE)] if r > 0 else []
	if way.is_empty():
		return _says("The new block always falls from above in the columns %d and %d, and there the top of this room is closed." % [c, c + 1], [block], [], true)
	return _says("Struck with the sword, it takes the framed block away, and a new one falls from above in the long frame.", [block], way)


static func _locked(p: ModProject, room: String, row: Dictionary) -> Dictionary:
	match RoomBook.number(row, "ver", 1):
		1:
			return _keyed(p, room)
		2:
			var side = EntityBook.extra(row, "_Side")
			match side & 3 if side is int else 0:
				1:
					return _says("Opens without a key when Link touches it from the right.")
				2:
					return _says("Opens without a key when Link touches it from the left.")
				3:
					return _says("Opens without a key when Link touches it, from both sides.")
			return _says("Nobody can open it: \"%s\" has to be 1 (right), 2 (left) or 3 (both)." % EntityBook.marks._Side[0], [], [], true)
	return _says("")


## A door for a key. A key counts in the palace where it lies, one from outside the palaces for all doors outside
## (Player.add_key, use_key). Orange where "Look for problems" has a line about it.
static func _keyed(p: ModProject, room: String) -> Dictionary:
	var l := Checker.locks(p)
	var area := Checker.palace(room)
	var one := "One key from outside the palaces opens it" if area == "" else "One key of this palace opens it"
	if l.cut.has(room):
		return _says("%s. No way leads to this room yet, so its doors and keys do not count." % one)
	var n: Dictionary = l.now[area]
	var few: bool = area in l.few
	var text := ""
	if n.keys == 0:
		var where := "outside the palaces" if area == "" else "in this palace"
		text = "No key lies %s. Only the skull key opens it, if Link has it by then." % where if few else "Only the skull key opens it: no key lies %s." % where
	else:
		var has := ("outside there %s" % ("is" if n.keys == 1 else "are")) if area == "" else "the palace has"
		var count := ["%d key%s" % [n.keys, "" if n.keys == 1 else "s"], "%d locked door%s" % [n.doors, "" if n.doors == 1 else "s"]]
		if few:
			text = "%s, but %s only %s for %s." % ([one, has] + count)
		else:                                  # fewer keys than doors and nothing missing: he may have the skull key
			text = "%s%s. %s %s and %s." % ([one, ", and the skull key opens all" if n.keys < n.doors else "", has[0].to_upper() + has.substr(1)] + count)
	if few and n.lost > 0:
		text += " %d more key%s where nobody gets to." % [n.lost, " lies" if n.lost == 1 else "s lie"]
	return _says(text, [], [], few)


## The doors of the room with these numbers: {names, areas, lost = numbers that no door has}
static func _doors(p: ModProject, room: String, nums: Array) -> Dictionary:
	var out := {"names": [], "areas": [], "lost": []}
	var exits := RoomBook.exits(p, room)
	var size: Vector2i = _map(p, room)[1]
	for n: int in nums:
		var i := exits.find_custom(func(e: Dictionary) -> bool: return RoomBook.number(e, "num", -1) == n)
		if i < 0:
			out.lost.append("%02X" % n)
		else:
			out.names.append(str(exits[i].get("name", "")).right(2))
			out.areas.append(RoomBook.exit_area(exits[i], size))
	return out


## A lift: two hex digits for each door that it leads to; without them it stays in the room, with a height for each door
## that Link can come in by (Elevator.init2)
static func _lift(p: ModProject, room: String, row: Dictionary) -> Dictionary:
	var inside := not row.has("exit_data")
	var nums := []
	if inside:
		nums = row.exit_rows.keys().map(func(k: Variant) -> int: return int(k)) if row.get("exit_rows") is Dictionary else []
	else:
		var t := str(row.exit_data)
		nums = range(t.length() / 2).map(func(i: int) -> int: return t.substr(i * 2, 2).hex_to_int())
	var d := _doors(p, room, nums)
	if not d.lost.is_empty():
		return _says("This room has no door %s for this lift. Take it away: \"New door...\" in the tab Doors makes a door together with its lift." % _and(d.lost), [], d.areas, true)
	if inside:
		return _says("Stays in the room." + (" Where it waits depends on the door that Link comes in by: %s." % " or ".join(d.names) if not nums.is_empty() else ""), [], d.areas)
	if nums.is_empty():
		return _says("It belongs to no door and stays in the room.")
	return _says("Takes Link out of the room by the door%s %s." % ["" if nums.size() == 1 else "s", _and(d.names)], [], d.areas)


## The door that a shop keeper brings (NpcMerchant._d_init), on the lowest page of the room
static func _shop(p: ModProject, room: String) -> Dictionary:
	var size: Vector2i = _map(p, room)[1]
	var c := NpcMerchant.LODOA_CLM
	if size.x <= c:
		return _says("This room is too small for the locked door: it always stands in the columns %d and %d." % [c, c + 1], [], [], true)
	return _says("The locked door stands in the frame.", [], [door_at(p, room, Vector2i(c * TILE + 4, (size.y - 32 + NpcMerchant.LODOA_ROW_OFF) * TILE))])


## Its places: a block to push stands on each, 48 high (ChallengePushMatch._all_set)
static func _matching(p: ModProject, room: String, rows: Array, row: Dictionary) -> Dictionary:
	var c := ChallengePushMatch.make()
	c.place_px(RoomBook.number(row, "x"), RoomBook.number(row, "y"))
	var areas := ChallengePushMatch.SWITCH_COLS.map(func(clm: int) -> Rect2: return Rect2(clm * TILE, c.switch_row * TILE - 48, 16, 48))
	areas.append(Rect2(c.DOOR_COL * TILE, c.door_top * TILE, 16, c.DOOR_BLOCKS * 16))
	c.free()
	var blocks := all(rows, BLOCK)
	var need := ChallengePushMatch.SWITCH_COLS.size()
	var last: int = ChallengePushMatch.SWITCH_COLS[-1] + 1
	if _map(p, room)[1].x <= last:
		return _says("This room is too small for it: the four places for its blocks are always in the columns %d to %d." % [ChallengePushMatch.SWITCH_COLS[0], last], blocks, areas, true)
	if blocks.size() < need:
		return _says("It needs %d blocks to push, one for each of the frames at the floor. This room has %s." % [need, "only %d" % blocks.size() if not blocks.is_empty() else "none"], blocks, areas, true)
	return _says("Link has to push a block into each of the four frames at the floor. Then the wall in the frame at the left goes away.", blocks, areas)


static func _falling(rows: Array, row: Dictionary) -> Dictionary:
	var to := []
	var lost := []
	for obj: String in FALLING:
		var here := all(rows, obj)
		to.append_array(here if obj != "BlckB" else here.slice(0, 1))      # only the first one comes down
		if here.is_empty():
			lost.append(_title(obj))
	var at := Vector2i(RoomBook.number(row, "x"), RoomBook.number(row, "y")) / TILE * TILE
	var area := [Rect2(at, Vector2(ChallengeBlockConfig.CLMS, ChallengeBlockConfig.ROWS) * 16)]
	if not lost.is_empty():
		return _says("It also needs %s in this room." % _and(lost), to, area, true)
	return _says("The falling blocks have to lie in the large frame as the picture of a Bot. Then the framed block comes down.", to, area)


static func _platforms(p: ModProject, room: String, row: Dictionary) -> Dictionary:
	var size: Vector2i = _map(p, room)[1]
	# main.gd: in a high room whose view stands on the lower page they are counted from there
	var down := size.y - 32 if size.y > 32 and int(p.at("res://data/scene_view.json", [RoomBook.tile(p, room)], 1)) & 1 else 0
	var table: Array = ChallengeIntermittent.TABLE_V3 if RoomBook.number(row, "ver", 3) == 3 else ChallengeIntermittent.TABLE_V2
	var areas := table.map(func(t: Array) -> Rect2: return Rect2(t[0] * TILE, (t[1] + down) * TILE, t[2] * TILE, t[3] * TILE))
	var out := areas.filter(func(a: Rect2) -> bool: return not Rect2(Vector2.ZERO, size * TILE).encloses(a)).size()
	if out > 0:
		return _says("%d of its %d platforms %s outside this room: they are always in the same places." % [out, areas.size(), "lies" if out == 1 else "lie"], [], areas, true)
	return _says("Its %d platforms (framed) come and go one after the other. It needs nothing else." % areas.size(), [], areas)


# ------------------------------------------------------------------ smashers
## The place that sets it off, as the game reads it; no size = there is none
static func trigger(row: Dictionary) -> Rect2:
	var t := SmasherTrap.make(row)
	var out := Rect2(t.trigger_xl, t.trigger_yt + SmasherTrap.TRIG_OFFSET, t.trigger_hb_w, t.trigger_hb_h) if t.trigger_xl >= 0 and t.trigger_yt >= 0 else Rect2()
	t.free()
	return out


## The same smasher, set off by Link when he stands on the ground at `c` (as RoomView.pick counts it)
static func with_trigger(row: Dictionary, c: Vector2i) -> Dictionary:
	var t := SmasherTrap.make(row)
	var x := maxi(c.x * TILE + 8 - t.trigger_hb_w / 2, 0)
	t.free()
	var out := row.duplicate(true)
	var extras: Array = out.get("extras", [])
	var at := 0
	for i in range(extras.size() - 1, -1, -1):
		if EntityBook._is(extras[i], EntityBook.TRIGGER):
			at = i
			extras.remove_at(i)
	extras.insert(at, EntityBook.TRIGGER + "%04X%04X" % [x, c.y * TILE])
	out.extras = extras
	return out


static func _smasher(p: ModProject, room: String, row: Dictionary) -> Dictionary:
	var a := trigger(row)
	var t := SmasherTrap.make(row)
	var plate := t.trigger_type == 2 and t.trigger_depth != 0        # _build_plate
	t.free()
	if not a.has_area():
		return _says("Nothing sets it off yet: choose the place where Link has to stand.", [], [], true)
	if not _can_stand(p, room, a):
		return _says("Link cannot stand at the frame, so it never goes off. Choose another place.", [], [a], true)
	return _says("It goes off when Link stands on the framed ground." + (" The tiles in the frame are its plate; they do not come along to another place." if plate else ""), [], [a])


## Is there a place where he stands with his feet in the frame, or less than its height below (SmasherTrap._tick_idle)?
## What counts is the strip between his feet, and at an edge he can stand on its last pixel.
static func _can_stand(p: ModProject, room: String, a: Rect2) -> bool:
	var m := _map(p, room)
	var walls: PackedInt32Array = m[0]
	var size: Vector2i = m[1]
	for x in range(maxi(int(a.position.x) / TILE - 2, 0), mini(ceili(a.end.x / TILE) + 1, size.x)):
		for y in range(1, size.y):
			var c := Vector2i(x, y)
			if y * TILE > a.position.y and y * TILE < a.end.y + a.size.y and JumpReach.has_room(walls, size, c) and JumpReach._ground(walls, size, JumpReach.body(c)) \
					and JumpReach.body(c).x + 4 < a.end.x and JumpReach.last_pixel(walls, size, c, 1).x + 12 > a.position.x:
				return true
	return false


# ------------------------------------------------------------------ the number of a block
## What is left of the list when the entities at the places `gone` are taken away. Each thing that brings a block back
## still means the same one; it has none any more if that one is taken away.
static func renumber(rows: Array, gone: Array) -> Array:
	var out := []
	for i in rows.size():
		if i in gone:
			continue
		var block := block_of(rows[i])
		var before := gone.filter(func(g: int) -> bool: return g < block).size()
		out.append(rows[i] if block < 0 else with_block(rows[i], -1 if block in gone else block - before))
	return out


## The list `rows`, in which the entities at the places `new` are copies of those at the places `from` of the list `old`.
## What brings a block back means the copy of its block if there is one, else the block itself, else (in another room) none.
static func adopt(rows: Array, new: Array, old: Array, from: Array) -> Array:
	var out := rows.duplicate()
	for n in new.size():
		var block := block_of(rows[new[n]])
		if block >= 0:
			var copy := from.find(block)
			out[new[n]] = with_block(rows[new[n]], new[copy] if copy >= 0 else (rows.find(old[block]) if block < old.size() else -1))
	return out


## The same thing for the block at this place in the list, -1 = for none
static func with_block(row: Dictionary, i: int) -> Dictionary:
	return EntityBook.with(row, TARGET, i + 1 if i >= 0 else null)
