extends "res://tests/sweep/pass2/editor_values.gd"
## What belongs to what in a room (Partners): said and drawn in the tab Entities, chosen with a click, and still right
## when things are taken away.

## Kind -> how many of them the original has
const OF_THE_ORIGINAL := {"ElevA": 172, "LoDoA": 42, "Challenge_SwitchB": 5, "SwchB": 7, "PushableRefresher": 1, "SmasherTrap01": 49,
	"Challenge_PushableMatching1": 1, "Challenge_BlockConfiguration": 1, "Challenge_IntermittentPlatformSequence": 2, "Challenge_Secret01": 1, "NPC_D": 2}
const ORANGE := Color(1, 0.7, 0.4)
const ENDED := "Nothing was chosen, because something else came in between."
const BLOCKS := "_MazIs_B6"                    # PalcZ_005: a block to push at place 5 of the list, and what brings it back

var part: RefCounted                           # editor/more/partners.gd
var told := {}                                 # every text that the tests have seen


func run() -> void:
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	EntityBook.load_all()
	the_original()
	each_kind()
	what_people_bring()
	like_the_game()
	what_is_missing()
	keys()
	edges()
	on_its_own()
	the_number()
	await fresh()
	await taking_away()
	await copies()
	part = ed.more.get("partners")
	eq("PART", "the part of the editor is there", part != null, true)
	if part != null:
		await on_the_screen()
		await choosing()
		await it_fits()
	await played()
	put_away(place)
	ModFiles.set_roots([])


func project(n := "partners") -> ModProject:
	var p := ModProject.new()
	put_away(place + "/mods/" + n)
	p.open(n)
	return p


## Its place in the list of the room, the first of this kind
func at(p: ModProject, room: String, obj: String) -> int:
	return RoomBook.rows(p, room).find_custom(func(r: Dictionary) -> bool: return r.obj == obj)


func of(p: ModProject, room: String, obj: String) -> Dictionary:
	return Partners.of(p, room, at(p, room, obj))


## The room with this list of entities instead of its own
func with_rows(p: ModProject, room: String, rows: Array) -> void:
	RoomBook.put_rows(p, room, rows)


func row(obj: String, x := 0, y := 0, more := {}) -> Dictionary:
	return {"obj": obj, "id": 0, "ver": 1, "x": x, "y": y, "trigger": "PRIO"}.merged(more, true)


# ------------------------------------------------------------------ without the window
## Each such thing of the original has all that it needs, and what is named for it is there.
func the_original() -> void:
	var p := project()
	var count := {}
	var silent := []
	var lacks := []
	var wrong := []
	var lifts := []
	for r: String in RoomBook.all(p):
		if p.at(RoomBook.ROOMS, RoomBook.rows_keys(p, r)) == null:
			continue                           # it shows the list of another room
		var rows := RoomBook.rows(p, r)
		for i in rows.size():
			var obj: String = rows[i].obj
			var found := Partners.of(p, r, i)
			if not OF_THE_ORIGINAL.has(obj):
				if not obj in ["PushA", "Kakusu014", "Spawner_FallingBlock", "BlckB"] and found.text != "":
					wrong.append([r, i, found])
				continue
			count[obj] = count.get(obj, 0) + 1
			told[found.text] = true
			if found.text == "":
				silent.append([r, i, obj])
			if found.lacks:
				lacks.append([r, i, found.text])
			if found.rows.any(func(n: int) -> bool: return n < 0 or n >= rows.size() or n == i):
				wrong.append([r, i, found.rows])
			if obj == "ElevA":
				var nums: Array = rows[i].get("exit_rows", {}).keys().map(func(k: String) -> int: return int(k))
				var t := str(rows[i].get("exit_data", ""))
				for n in t.length() / 2:
					nums.append(t.substr(n * 2, 2).hex_to_int())
				var there := []
				for n: int in nums:
					for e: Dictionary in RoomBook.exits(p, r):
						if int(e.num) == n:
							there.append(RoomBook.exit_area(e, RoomMap.size_of(p, r)))
				if there != Array(found.areas) or there.size() != nums.size():
					lifts.append([r, i, nums, found])
	eq("PART", "every such thing of the original is known", count, OF_THE_ORIGINAL)
	eq("PART", "... and something is said about it", silent, [])
	eq("PART", "... nothing is missing", lacks, [])
	eq("PART", "... and no row is named that is not there; nothing is said of other things", wrong, [])
	eq("PART", "each lift: exactly the doors whose numbers it has", lifts, [])


func each_kind() -> void:
	var p := project()
	var f := of(p, "_MazIs_AA", "Challenge_SwitchB")
	eq("PART", "a door for two switches", [f.text, f.rows, f.areas],
		["When both floor switches of the room are pressed at once, the door in the frame opens and stays open until the game is loaded again.",
		[4, 5] as Array[int], [Rect2(320, 400, 8, 48)] as Array[Rect2]])
	f = of(p, "_MazIs_A0", "Challenge_SwitchB")
	eq("PART", "... for one", [f.text.begins_with("When the floor switch of the room is pressed, the door in the frame opens"), f.rows], [true, [3] as Array[int]])
	f = of(p, "_MazIs_B5", "Challenge_SwitchB")
	eq("PART", "the door 00 while both are down", [f.text, f.rows, f.areas], ["While both floor switches of the room are pressed at once, the door 00 is open.",
		[5, 6] as Array[int], [Rect2(47 * 8, 18 * 8, 16, 32)] as Array[Rect2]])
	for r: String in ["_MazIs_9C", "_MazIs_A7"]:
		f = of(p, r, "Challenge_SwitchB")
		eq("PART", "the two waterfalls of %s: 32 wide, 232 high, as Challenge_SwitchB_init.gml counts them" % r, [f.text, f.rows.size(), f.areas],
			["When the floor switch of the room is pressed, the waterfalls in the frames dry up until Link leaves the room.", 1,
			[Rect2(176, 280, 32, 232), Rect2(256, 280, 32, 232)] as Array[Rect2]])
	f = of(p, "_MazIs_AA", "SwchB")
	eq("PART", "a floor switch: what it works for", [f.text, f.rows], ["Belongs to \"Puzzle: floor switches\".", [6] as Array[int]])
	f = of(p, BLOCKS, "PushableRefresher")
	eq("PART", "what brings a block back: the block, and where the new one falls (PushableRefresher_update.gml: always at 184)", [f.text, f.rows, f.areas],
		["Struck with the sword, it takes the framed block away, and a new one falls from above in the long frame.", [4] as Array[int], [Rect2(184, 0, 16, 26 * 8 - 16)] as Array[Rect2]])
	f = of(p, BLOCKS, "PushA")
	eq("PART", "... and the block knows it", [f.text, f.rows], ["Belongs to \"Brings a pushed block back\".", [5] as Array[int]])
	eq("PART", "a door for a key: keys and doors of the whole palace", first_door(p, "PalcA", 1),
		"One key of this palace opens it. The palace has 3 keys and 3 locked doors.")
	eq("PART", "... in the Great Palace there is none", first_door(p, "PalcG", 1), "Only the skull key opens it: no key lies in this palace.")
	eq("PART", "a door with a button", [side(p, 1), side(p, 2), side(p, 3), side(p, 7)], ["Opens without a key when Link touches it from the right.",
		"Opens without a key when Link touches it from the left.", "Opens without a key when Link touches it, from both sides.", "Opens without a key when Link touches it, from both sides."])
	f = of(p, "_EastA_A7", "Challenge_PushableMatching1")
	eq("PART", "four blocks for four places in the columns 14, 21, 41, 48, and the wall they take away", [f.text, f.rows, f.areas],
		["Link has to push a block into each of the four frames at the floor. Then the wall in the frame at the left goes away.", [3, 4, 5, 6] as Array[int],
		[Rect2(112, 672, 16, 48), Rect2(168, 672, 16, 48), Rect2(328, 672, 16, 48), Rect2(384, 672, 16, 48), Rect2(48, 608, 16, 48)] as Array[Rect2]])
	f = of(p, "_PalcF_1E", "Challenge_BlockConfiguration")
	eq("PART", "the picture out of falling blocks: 11 x 8 blocks", [f.text, f.rows, f.areas],
		["The falling blocks have to lie in the large frame as the picture of a Bot. Then the framed block comes down.", [9, 1, 2] as Array[int], [Rect2(560, 352, 176, 128)] as Array[Rect2]])
	eq("PART", "... and its parts know it", [9, 1, 2].map(func(i: int) -> Array: return [Partners.of(p, "_PalcF_1E", i).text, Partners.of(p, "_PalcF_1E", i).rows]),
		range(3).map(func(_i: int) -> Array: return ["Belongs to \"Puzzle: blocks in the right place\".", [0] as Array[int]]))
	f = of(p, "_WestA_21", "Challenge_IntermittentPlatformSequence")
	eq("PART", "nine platforms that come and go", [f.text, f.areas.size(), f.areas[0]], ["Its 9 platforms (framed) come and go one after the other. It needs nothing else.", 9, Rect2(0x2C * 8, 0x0F * 8, 16, 16)])
	f = of(p, "_EastA_B1", "Challenge_IntermittentPlatformSequence")
	eq("PART", "... eleven, in a room of two pages counted from the lower one", [f.areas.size(), f.areas[0]], [11, Rect2(0x1C * 8, (0x14 + 32) * 8, 32, 16)])
	f = of(p, "_WestA_38", "Challenge_Secret01")
	eq("PART", "the place before the headstone", [f.text, f.areas], ["Link has to stand still in the frame for 30 seconds, looking to the right. A ghost comes, and if he goes on standing it leaves a bag.",
		[Rect2(511, 128, 18, 48)] as Array[Rect2]])
	f = of(p, "_MazIs_9A", "SmasherTrap01")
	eq("PART", "a smasher: the place that sets it off, 32 x 16 (SmasherTrap01_init1.gml)", [f.text, f.rows, f.areas], ["It goes off when Link stands on the framed ground.", [] as Array[int], [Rect2(256, 446, 32, 16)] as Array[Rect2]])
	eq("PART", "... one with a plate has a size of its own", of(p, "_MazIs_A4", "SmasherTrap01").areas, [Rect2(0x360, 0x1C0 - 2, 16, 16)] as Array[Rect2])
	var texts := {}
	for r: String in RoomBook.all(p):
		if p.at(RoomBook.ROOMS, RoomBook.rows_keys(p, r)) != null:
			var rows := RoomBook.rows(p, r)
			for i in rows.size():
				if rows[i].obj == "ElevA":
					var t: String = Partners.of(p, r, i).text
					texts[t] = texts.get(t, 0) + 1
	eq("PART", "lifts: out by one door or two, inside the room, for show", [texts.get("Takes Link out of the room by the door 40."), texts.get("Takes Link out of the room by the doors 40 and 80."),
		texts.get("Stays in the room. Where it waits depends on the door that Link comes in by: 80 or 40."), texts.get("It belongs to no door and stays in the room.")].map(func(n: Variant) -> bool: return n != null and n > 0),
		[true, true, true, true])
	note("lifts: %s" % [texts])


## What is said of the first locked door of this area and version
## NpcMerchant._d_init: a locked door at x 37 * 8 + 4, row 22 of the lowest page of the room, on the floor there
func what_people_bring() -> void:
	var p := project()
	var f := of(p, "_TownA_88", "NPC_D")
	eq("G4-07", "a shop keeper brings a locked door: it is in the frame", [f.lacks, f.areas], [false, [Partners.door_at(p, "_TownA_88", Vector2i(300, (RoomMap.size_of(p, "_TownA_88").y - 10) * 8))] as Array[Rect2]])
	eq("G4-07", "... which is said, and that all new shops share one payment", ["locked door" in EntityBook.ALWAYS.get("NPC_D", ""), "one payment" in EntityBook.ALWAYS.get("NPC_D", "")], [true, true])
	eq("G4-07", "a game host brings prizes, which is said", "prizes" in EntityBook.ALWAYS.get("NPC_B", ""), true)
	var small := RoomBook.new_room(p, "TownA", "_TownA_88", false, Vector2i(32, 32))
	with_rows(p, small, [row("NPC_D", 100, 184)])
	f = of(p, small, "NPC_D")
	eq("G4-07", "... in a room of 32 columns the door has no place", [f.lacks, f.areas], [true, [] as Array[Rect2]])


func first_door(p: ModProject, area: String, ver: int) -> String:
	for r: String in RoomBook.all(p):
		if RoomBook.area_of(r) == area:
			var rows := RoomBook.rows(p, r)
			for i in rows.size():
				if rows[i].obj == "LoDoA" and int(rows[i].ver) == ver:
					return Partners.of(p, r, i).text
	return "(none)"


func side(p: ModProject, n: int) -> String:
	with_rows(p, "_WestA_3", [row("LoDoA", 64, 64, {"ver": 2, "extras": ["_Side%02X" % n]})])
	return Partners.of(p, "_WestA_3", 0).text


## The places as the game's own objects work them out from the same rows and walls
func like_the_game() -> void:
	var p := project()
	for r: String in ["_MazIs_AA", "_MazIs_A0"]:
		var s: Dictionary = RoomBook.rows(p, r)[at(p, r, "Challenge_SwitchB")]
		var m := RoomBook.map(p, r)
		var d := LockedDoor.new()
		d.solid = RoomBook.walls_of(m)
		d.solid_w = int(m.width)
		d.solid_h = int(m.height)
		d.place_px(int(s.x), int(s.y))
		eq("PART", "%s: the door stands where LockedDoor puts it" % r, of(p, r, "Challenge_SwitchB").areas, [Rect2(d.xl, d.yt, d.ww, LockedDoor.DOOR_H)] as Array[Rect2])
		d.free()
	eq("PART", "a door beside the room: no floor is looked for", [-16, 99999].map(func(x: int) -> Rect2: return Partners.door_at(p, "_WestA_3", Vector2i(x, 100))), [Rect2(-16, 48, 8, 48), Rect2(99999, 48, 8, 48)])
	for e: Array in [["_WestA_21", 0], ["_EastA_B1", 32]]:
		var c := ChallengeIntermittent.make(RoomBook.rows(p, e[0])[0])
		c.row0 = e[1]
		c._build()
		eq("PART", "%s: the platforms of ChallengeIntermittent" % e[0], Array(of(p, e[0], "Challenge_IntermittentPlatformSequence").areas),
			range(c.p_clm.size()).map(func(i: int) -> Rect2: return Rect2(c.p_clm[i] * 8, c.p_row[i] * 8, c.p_clms[i] * 8, c.p_rows[i] * 8)))
		c.free()
	var s := RoomBook.rows(p, "_WestA_38")[at(p, "_WestA_38", "Challenge_Secret01")] as Dictionary
	var g := ChallengeSecret.make()
	g.place_px(int(s.x), int(s.y))
	eq("PART", "the place of ChallengeSecret", of(p, "_WestA_38", "Challenge_Secret01").areas, [g._headstone_rect()] as Array[Rect2])
	g.free()


func what_is_missing() -> void:
	var p := project()
	var r := "_WestA_3"                        # 32 rows, nothing of all this in it
	var ask := func(rows: Array, i := 0) -> Array:
		with_rows(p, r, rows)
		var f := Partners.of(p, r, i)
		told[f.text] = true
		return [f.lacks, f.text, f.rows, f.areas.size()]
	var one := func(room: String, obj: String) -> Array:
		var f := of(p, room, obj)
		told[f.text] = true
		return [f.lacks, f.text]
	var none: Array[int] = []
	eq("PART", "a puzzle without switches", ask.call([row("Challenge_SwitchB", 64, 64)]), [true, "There is no floor switch in this room, so nothing happens here.", none, 1])
	eq("PART", "a switch without a puzzle", ask.call([row("SwchB", 64, 64)]), [true, "Nothing happens when it is pressed: there is no \"Puzzle: floor switches\" in this room.", none, 0])
	RoomBook.put_exits(p, r, RoomBook.exits(p, r).filter(func(e: Dictionary) -> bool: return int(e.num) != 0))
	eq("PART", "no door 00", ask.call([row("Challenge_SwitchB", 0, 0, {"ver": 3}), row("SwchB", 64, 64)]),
		[true, "The floor switches open the door 00, and this room has none. \"New door...\", \"Door\" in the tab Doors makes one.", [1] as Array[int], 0])
	eq("PART", "no waterfall", ask.call([row("Challenge_SwitchB", 0, 0, {"ver": 4}), row("SwchB", 64, 64)]),
		[true, "There is no waterfall in this room. It has to be drawn on a layer \"Liquid without effect\" (tab Tiles).", [1] as Array[int], 0])
	eq("PART", "nothing to bring back", ask.call([row("PushableRefresher")]), [true, "There is no \"Block to push\" in this room that it could bring back.", none, 0])
	eq("PART", "no block chosen", ask.call([row("PushableRefresher"), row("PushA", 64, 64)]), [true, "It brings nothing back yet: choose the block.", none, 0])
	eq("PART", "... or something that is no block", ask.call([row("PushableRefresher", 0, 0, {"target_i": 3}), row("PushA", 64, 64), row("SwchB", 64, 64)]), [true, "It brings nothing back yet: choose the block.", none, 0])
	eq("PART", "... or nothing at all", [0, -4, 9].map(func(n: int) -> bool: return ask.call([row("PushableRefresher", 0, 0, {"target_i": n}), row("PushA", 64, 64)])[0]), [true, true, true])
	eq("PART", "the first in the list is number 1", ask.call([row("PushA", 64, 64), row("PushableRefresher", 0, 0, {"target_i": 1})], 1).slice(0, 3),
		[false, "Struck with the sword, it takes the framed block away, and a new one falls from above in the long frame.", [0] as Array[int]])
	var m := RoomBook.map(p, r)
	var walls: Array = m.layers[RoomBook.walls_layer(m)].data.duplicate()
	for b in RoomBook.banks(m):
		if b[1] == RoomBook.MARKER:
			walls[24] = b[0] + 1               # row 0, the second of the two columns
	p.put(RoomBook.map_path(RoomBook.tile(p, r)), ["layers", RoomBook.walls_layer(m), "data"], walls)
	eq("PART", "the new block cannot come in", ask.call([row("PushA", 64, 64), row("PushableRefresher", 0, 0, {"target_i": 1})], 1).slice(0, 2),
		[true, "The new block always falls from above in the columns 23 and 24, and there the top of this room is closed."])
	eq("PART", "a door with no button", ask.call([row("LoDoA", 64, 64, {"ver": 2})]), [true, "Nobody can open it: \"Opened by the switch on side\" has to be 1 (right), 2 (left) or 3 (both).", none, 0])
	eq("PART", "a lift without its door", ask.call([row("ElevA", 64, 64, {"exit_data": "80"})]), [true, "This room has no door 80 for this lift. Take it away: \"New door...\" in the tab Doors makes a door together with its lift.", none, 0])
	eq("PART", "three blocks for four places", ask.call([row("Challenge_PushableMatching1", 0, 160), row("PushA"), row("PushA"), row("PushA")]),
		[true, "It needs 4 blocks to push, one for each of the frames at the floor. This room has only 3.", [1, 2, 3] as Array[int], 5])
	eq("PART", "falling blocks: what is not there", ask.call([row("Challenge_BlockConfiguration", 64, 64, {"ver": 2}), row("Spawner_FallingBlock")]),
		[true, "It also needs \"Kakusu 14 (falling blocks)\" and \"Block\" in this room.", [1] as Array[int], 1])
	eq("PART", "a smasher that nothing sets off", ask.call([row("SmasherTrap01", 0, 0, {"extras": ["_Trap_Data0000000000A001B0010001B00000000000000000"]})]), [true, "Nothing sets it off yet: choose the place where Link has to stand.", none, 0])
	eq("PART", "... whose place hangs in the air", ask.call([row("SmasherTrap01", 0, 0, {"extras": ["_Trigger_Position00800040", "_Trap_Data0000000000A001B0010001B00000000000000000"]})]),
		[true, "Link cannot stand at the frame, so it never goes off. Choose another place.", none, 1])
	# a room that is too small
	var big := RoomBook.map(p, "_WestA_21")
	p.put(RoomBook.map_path(RoomBook.tile(p, "_WestA_21")), [], RoomBook.resized(big, 64, 32))
	eq("PART", "platforms that lie outside a smaller room", one.call("_WestA_21", "Challenge_IntermittentPlatformSequence"),
		[true, "4 of its 9 platforms lie outside this room: they are always in the same places."])
	big = RoomBook.map(p, "_EastA_A7")
	p.put(RoomBook.map_path(RoomBook.tile(p, "_EastA_A7")), [], RoomBook.resized(big, 32, int(big.height)))
	eq("PART", "places for blocks outside a smaller room", one.call("_EastA_A7", "Challenge_PushableMatching1"),
		[true, "This room is too small for it: the four places for its blocks are always in the columns 14 to 49."])


## Keys and locked doors, counted as "Look for problems" does: orange where that has a line, and only there
func keys() -> void:
	var add := func(p: ModProject, room: String, obj: String) -> void: with_rows(p, room, RoomBook.rows(p, room) + [row(obj, 200, 150)])
	var ask := func(p: ModProject, room: String) -> Array:
		var f := of(p, room, "LoDoA")
		told[f.text] = true
		var named: String = "outside the palaces" if not room.begins_with("_Palc") else RoomBook.AREAS[RoomBook.area_of(room)]
		return [f.lacks, f.text, Checker.keys(p).any(func(e: Array) -> bool: return named in e[1])]
	var p := project()
	add.call(p, "_WestA_3", "LoDoA")
	eq("PART", "a locked door outside the palaces, no key there", ask.call(p, "_WestA_3"), [true, "No key lies outside the palaces. Only the skull key opens it, if Link has it by then.", true])
	add.call(p, "_TownA_1", "ItmD0")
	eq("PART", "... a key outside opens it, as Player.use_key does with current_dungeon 0", ask.call(p, "_WestA_3"), [false, "One key from outside the palaces opens it. Outside there is 1 key and 1 locked door.", false])
	add.call(p, "_WestA_2", "LoDoA")
	eq("PART", "... only one of two", ask.call(p, "_WestA_3"), [true, "One key from outside the palaces opens it, but outside there is only 1 key for 2 locked doors.", true])
	add.call(p, "_PalcA_1", "ItmD0")
	eq("PART", "... and one in a palace does not help", ask.call(p, "_WestA_3")[0], true)
	add.call(p, "_TownA_1", "ItmK6")
	eq("PART", "... the skull key does", ask.call(p, "_WestA_3"), [false, "One key from outside the palaces opens it, and the skull key opens all. Outside there is 1 key and 2 locked doors.", false])
	p = project("palace")
	var rooms := RoomBook.all(p).filter(func(q: String) -> bool: return RoomBook.area_of(q) == "PalcA")
	var door: String = rooms.filter(func(q: String) -> bool: return at(p, q, "LoDoA") >= 0)[0]
	var key: String = rooms.filter(func(q: String) -> bool: return at(p, q, "ItmD0") >= 0)[0]
	eq("PART", "a palace as it is", ask.call(p, door), [false, "One key of this palace opens it. The palace has 3 keys and 3 locked doors.", false])
	var rows := RoomBook.rows(p, key).duplicate()
	rows.remove_at(at(p, key, "ItmD0"))
	with_rows(p, key, rows)
	eq("PART", "... with a key too few", ask.call(p, door), [true, "One key of this palace opens it, but the palace has only 2 keys for 3 locked doors.", true])
	var new := RoomBook.new_room(p, "PalcA", "_PalcA_3", false, Vector2i(64, 32))
	add.call(p, new, "ItmD0")
	eq("PART", "... the key lies where nobody gets to", ask.call(p, door), [true, "One key of this palace opens it, but the palace has only 2 keys for 3 locked doors. 1 more key lies where nobody gets to.", true])
	add.call(p, new, "LoDoA")
	eq("PART", "a door in such a room", of(p, new, "LoDoA").text, "One key of this palace opens it. No way leads to this room yet, so its doors and keys do not count.")
	told[of(p, new, "LoDoA").text] = true
	eq("PART", "... which is no fault of the door", of(p, new, "LoDoA").lacks, false)
	p = project("great")
	for q: String in RoomBook.all(p):
		if RoomBook.area_of(q) == "PalcG" and at(p, q, "ItmK6") >= 0:
			with_rows(p, q, RoomBook.rows(p, q).filter(func(e: Dictionary) -> bool: return e.obj != "ItmK6"))
	var great: String = RoomBook.all(p).filter(func(q: String) -> bool: return RoomBook.area_of(q) == "PalcG" and at(p, q, "LoDoA") >= 0 and int(RoomBook.rows(p, q)[at(p, q, "LoDoA")].ver) == 1)[0]
	eq("PART", "the Great Palace without its skull key", ask.call(p, great), [true, "No key lies in this palace. Only the skull key opens it, if Link has it by then.", true])


## The room with walls only in these cells
func with_walls(p: ModProject, room: String, cells: Array) -> void:
	var m := RoomBook.map(p, room)
	var walls := []
	walls.resize(int(m.width) * int(m.height))
	walls.fill(0)
	for b in RoomBook.banks(m):
		if b[1] == RoomBook.MARKER:
			for c: Vector2i in cells:
				walls[c.y * int(m.width) + c.x] = b[0] + 1
	p.put(RoomBook.map_path(RoomBook.tile(p, room)), ["layers", RoomBook.walls_layer(m), "data"], walls)


func trap(x: int, y: int) -> Dictionary:
	return row("SmasherTrap01", 0, 0, {"extras": ["_Trigger_Position%04X%04X" % [x, y], "_Trap_Data0000000000A001B0010001B00000000000000000"]})


const FLOOR := 28                              # row of the ground in the room for the smasher


func edges() -> void:
	var p := project()
	var never := func(x: int) -> bool:
		with_rows(p, "_WestA_3", [trap(x, FLOOR * 8)])
		return Partners.of(p, "_WestA_3", 0).lacks
	var ground := range(20, 34).map(func(c: int) -> Vector2i: return Vector2i(c, FLOOR))
	with_walls(p, "_WestA_3", ground)
	eq("PART", "ground from 160 to 272, a smasher's place of 32: he sets it off with the last pixel of his feet", [112, 120, 128, 264, 272, 280, 288].map(never), [true, true, false, false, false, true, true])
	with_walls(p, "_WestA_3", ground + range(20, 34).map(func(c: int) -> Vector2i: return Vector2i(c, FLOOR - 4)))
	eq("PART", "... where he has no room above the ground he cannot", never.call(200), true)
	with_walls(p, "_WestA_3", ground + range(20, 34).map(func(c: int) -> Vector2i: return Vector2i(c, FLOOR - 5)))
	eq("PART", "... with four free tiles he can", never.call(200), false)
	var plate := of(p, "_MazIs_A4", "SmasherTrap01")
	told[plate.text] = true
	eq("PART", "one with a plate: what happens to its picture", plate.text, "It goes off when Link stands on the framed ground. The tiles in the frame are its plate; they do not come along to another place.")


## The part needs no other part, and the search for the ground is where both find it.
func on_its_own() -> void:
	eq("PART", "it names no other part", "res://editor/more/" in FileAccess.get_file_as_string("res://editor/more/partners.gd"), false)
	var walls := PackedInt32Array()
	walls.resize(64 * 32)
	for c in 64:
		walls[20 * 64 + c] = 1 if c < 30 else 0
	eq("PART", "the ground below a place, and none", [JumpReach.ground_at(walls, Vector2i(64, 32), Vector2i(10, 5)), JumpReach.ground_at(walls, Vector2i(64, 32), Vector2i(40, 5))], [Vector2i(10, 20), JumpReach.OFF])


# ------------------------------------------------------------------ the number of a block
func back(n: int) -> Dictionary:
	return row(Partners.REFRESHER, 0, 0, {"target_i": n, "extras": ["_PIBGR1", "_TargetSpawn%d" % n]})


func the_number() -> void:
	var rows := [row("TorchA"), row("PushA", 8), row("TorchA", 8), row("PushA", 16), back(2), back(4), row("PushableRefresher")]
	var kept := rows.duplicate(true)
	var numbers := func(gone: Array) -> Array: return Partners.renumber(rows, gone).filter(func(e: Dictionary) -> bool: return e.obj == Partners.REFRESHER).map(func(e: Dictionary) -> Variant: return e.get("target_i"))
	eq("PART", "taken away before, between, behind, several", [[0], [2], [6], [0, 2], [2, 0], []].map(numbers), [[1, 3, null], [2, 3, null], [2, 4], [1, 2, null], [1, 2, null], [2, 4, null]])
	eq("PART", "... a block itself: none is left for it, the other one stays", numbers.call([1]), [null, 3, null])
	eq("PART", "... in both places where it is written", [Partners.renumber(rows, [0])[3].extras, Partners.renumber(rows, [1])[3].get("extras")], [["_PIBGR1", "_TargetSpawn1"], ["_PIBGR1"]])
	eq("PART", "... the rest is as it was, and the old list as well", [Partners.renumber(rows, [0]).slice(0, 3), rows], [kept.slice(1, 4), kept])
	eq("PART", "copies: of both, of one, of one whose block is not here", [
		Partners.adopt(rows + [back(2), rows[1]], [7, 8], rows, [4, 1])[7].target_i, Partners.adopt(rows + [back(2)], [7], rows, [4])[7].target_i,
		Partners.adopt([row("TorchA"), back(2)], [1], rows, [4])[1].get("target_i")], [9, 2, null])


## The block that is brought back in the room that is open, {} = none
func meant() -> Dictionary:
	var rows := RoomBook.rows(ed.p, ed.view.room)
	var b := Partners.block_of(rows[at(ed.p, ed.view.room, Partners.REFRESHER)])
	return rows[b] if b >= 0 and b < rows.size() else {}


func steps() -> int:
	return ed.p._undo.size()


func taking_away() -> void:
	ed.open_room(BLOCKS)
	await tab(1)
	var v := ed.view
	var before: Array = RoomBook.rows(ed.p, BLOCKS).duplicate(true)
	var block: Dictionary = before[4]
	eq("PART", "the block of the original", meant(), block)
	await click(px(EntityBook.area(before[1]).get_center()))
	await press(KEY_DELETE)
	eq("PART", "a torch before it is gone: still the same block", [RoomBook.rows(ed.p, BLOCKS).size(), meant(), RoomBook.rows(ed.p, BLOCKS)[4].target_i], [5, block, 4.0])
	eq("PART", "... in one step", steps(), 1)
	await press(KEY_Z, true)
	eq("PART", "... which undo takes back, both", RoomBook.rows(ed.p, BLOCKS), before)
	await press(KEY_Y, true)
	eq("PART", "... and redo does again", [RoomBook.rows(ed.p, BLOCKS).size(), meant()], [5, block])
	await press(KEY_Z, true)
	v.sel.assign([3, 0])
	await press(KEY_X, true)
	eq("PART", "two of them cut", [RoomBook.rows(ed.p, BLOCKS).size(), meant()], [4, block])
	move(px(Vector2(200, 200)))
	await press(KEY_V, true)
	eq("PART", "... and put down again, behind the others", [RoomBook.rows(ed.p, BLOCKS).size(), meant()], [6, block])
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	v.sel.assign([4])
	await press(KEY_DELETE)
	var rows := RoomBook.rows(ed.p, BLOCKS)
	eq("PART", "the block itself is gone: it has none, and not the next one in the list", [rows[4].obj, rows[4].has("target_i"), rows[4].extras, Partners.of(ed.p, BLOCKS, 4).lacks], [Partners.REFRESHER, false, ["_PIBGR1"], true])
	await press(KEY_Z, true)
	v.sel.assign([5])
	await press(KEY_DELETE)
	eq("PART", "what brings it back is gone: the rest is as it was", RoomBook.rows(ed.p, BLOCKS), before.slice(0, 5))
	await press(KEY_Z, true)
	eq("PART", "all taken back", [RoomBook.rows(ed.p, BLOCKS), ed.p.can_undo()], [before, false])


func copies() -> void:
	var v := ed.view
	var before: Array = RoomBook.rows(ed.p, BLOCKS).duplicate(true)
	for order: Array in [[4, 5], [5, 4]]:
		v.sel.assign(order)
		await press(KEY_C, true)
		move(px(Vector2(300, 200)))
		await press(KEY_V, true)
		var rows := RoomBook.rows(ed.p, BLOCKS)
		eq("PART", "both copied: the copy brings back the copy of the block", [rows.size(), rows[6 + order.find(5)].target_i, rows[5].target_i], [8, float(7 + order.find(4)), 5.0])
		await press(KEY_Z, true)
	v.sel.assign([5])
	await press(KEY_C, true)
	v.sel.assign([0])
	await press(KEY_DELETE)
	await press(KEY_V, true)
	eq("PART", "copied alone, and then one before the block is gone: the same block", RoomBook.rows(ed.p, BLOCKS).slice(4).map(func(e: Dictionary) -> float: return e.target_i), [4.0, 4.0])
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	ed.open_room("_WestA_3")
	await frames()
	await press(KEY_V, true)
	eq("PART", "in another room it has none", [RoomBook.rows(ed.p, "_WestA_3")[-1].obj, RoomBook.rows(ed.p, "_WestA_3")[-1].has("target_i")], [Partners.REFRESHER, false])
	await press(KEY_Z, true)
	eq("PART", "all taken back", [RoomBook.rows(ed.p, BLOCKS), ed.p.can_undo()], [before, false])


# ------------------------------------------------------------------ on the screen
func panel() -> EntityPanel:
	return ed._panels[1]


func pick_row(i: int) -> void:
	ed.view.sel.assign([i])
	ed.view.chosen.emit()
	ed.view.over.queue_redraw()                # as after each click
	await frames()


func on_the_screen() -> void:
	var v := ed.view
	ed.open_room("_MazIs_AA")
	await tab(1)
	await frames()
	var l: Label = panel()._belongs
	eq("PART", "nothing is selected: nothing is said, nothing is drawn", [l.visible, part.found], [false, {}])
	await click(px(EntityBook.area(RoomBook.rows(ed.p, v.room)[6]).get_center()))
	var f := Partners.of(ed.p, v.room, 6)
	eq("PART", "a click on the puzzle: what it does stands in the tab, in the usual colour", [v.sel, l.visible, l.text, l.has_theme_color_override("font_color")], [[6] as Array[int], true, f.text, false])
	eq("PART", "... and its partners are drawn", part.found, f)
	await pick_row(4)
	eq("PART", "a floor switch leads back to it", part.found.rows, [6] as Array[int])
	v.sel.assign([6])
	v.chosen.emit()
	var once: Dictionary = part.found
	eq("PART", "worked out for the sentence", once.text, f.text)
	await frames()
	eq("PART", "... and not once more for the drawing", is_same(part.found, once), true)
	v.sel.assign([4, 5])
	v.chosen.emit()
	v.over.queue_redraw()
	await frames()
	eq("PART", "two things selected: nothing", [l.visible, part.found], [false, {}])
	await pick_row(6)
	await press(KEY_ESCAPE)
	eq("PART", "Esc: nothing", [l.visible, part.found], [false, {}])
	await pick_row(6)
	await tab(2)
	eq("PART", "in the tab Doors nothing is drawn", part.found, {})
	await tab(1)
	eq("PART", "... and back in the tab Entities it is again", part.found, f)
	# what is changed is said and drawn at once
	v.sel.assign([4, 5])
	await press(KEY_DELETE)
	await pick_row(4)
	eq("PART", "the switches are gone: orange", [l.text, l.get_theme_color("font_color"), part.found.rows], ["There is no floor switch in this room, so nothing happens here.", ORANGE, [] as Array[int]])
	await press(KEY_Z, true)
	await pick_row(6)
	eq("PART", "... and back again", [l.text, l.has_theme_color_override("font_color")], [f.text, false])
	# while it is dragged, what stands with it goes along
	var from := px(EntityBook.area(RoomBook.rows(ed.p, v.room)[6]).get_center())
	move(from)
	button(from, true)
	for i in 4:
		move(from + Vector2(-16 * i, 0) * v.zoom)
	await frames()
	eq("PART", "dragged: the door in the frame goes along before it is let go", [v._drag, part.found.areas[0].position.x], ["things", f.areas[0].position.x - 48])
	button(from + Vector2(-48, 0) * v.zoom, false)
	await frames()
	eq("PART", "... and stays there", part.found.areas[0].position.x, f.areas[0].position.x - 48)
	await press(KEY_Z, true)
	eq("PART", "... until it is taken back", part.found.areas, f.areas)
	# the first door that the tab Doors makes in a room without one is the door 00
	ed.open_room("_MazIs_B5")
	RoomBook.put_exits(ed.p, "_MazIs_B5", RoomBook.exits(ed.p, "_MazIs_B5").filter(func(e: Dictionary) -> bool: return int(e.num) != 0))
	var s := at(ed.p, "_MazIs_B5", "Challenge_SwitchB")
	await pick_row(s)
	eq("PART", "no door 00: orange", l.get_theme_color("font_color"), ORANGE)
	await tab(2)
	ed._panels[2].add(RoomBook.Way.DOOR)
	await tab(1)
	await pick_row(s)
	eq("PART", "... \"New door...\", \"Door\" mends it, as the sentence says", [l.text, l.has_theme_color_override("font_color")], ["While both floor switches of the room are pressed at once, the door 00 is open.", false])
	# a lift, and its door made in the other tab
	ed.open_room("_WestA_3")
	RoomBook.put_rows(ed.p, "_WestA_3", [row("ElevA", 64, 64, {"exit_data": "80"})])
	await pick_row(0)
	eq("PART", "a lift without its door", l.get_theme_color("font_color"), ORANGE)
	await tab(2)
	ed._panels[2].add(RoomBook.Way.LIFT_UP)
	await tab(1)
	await pick_row(0)
	eq("PART", "... and the door is made", [l.text, part.found.areas.size()], ["Takes Link out of the room by the door 80.", 1])
	while ed.p.can_undo():
		ed.undo()
	await frames()


## The two buttons: a click in the room says which block, or which place
func choosing() -> void:
	var v := ed.view
	ed.open_room(BLOCKS)
	await tab(1)
	RoomBook.put_rows(ed.p, BLOCKS, RoomBook.rows(ed.p, BLOCKS) + [row("PushA", 320, 144)])
	var before: Array = RoomBook.rows(ed.p, BLOCKS).duplicate(true)
	var other := px(EntityBook.area(before[6]).get_center())
	var torch := px(EntityBook.area(before[1]).get_center())
	var b: Button = panel()._choose
	await pick_row(0)
	eq("PART", "no button for other things", b.visible, false)
	await pick_row(5)
	eq("PART", "the button for the block; no number of a row is shown any more", [b.visible, b.disabled, b.text, panel()._box.get_children().any(func(c: Node) -> bool: return c is Label and c.text == EntityBook.fields.target_i[0])],
		[true, false, "Choose the block...", false])
	await click(await at_mid(b))
	eq("PART", "it waits for a click", [v.pick.is_valid(), ed._status.text], [true, "Click the \"Block to push\" that it brings back. Esc stops."])
	eq("PART", "... without the box of Link's size", v.pick_box, false)
	await click(torch)
	eq("PART", "something else: it says so and goes on waiting", [v.pick.is_valid(), ed._status.text, v.sel, RoomBook.rows(ed.p, BLOCKS)],
		[true, "That is no \"Block to push\". Click another one, or press Esc.", [5] as Array[int], before])
	eq("PART", "... still without the box", v.pick_box, false)
	await click(other)
	eq("PART", "a block: it is the one, and what brings it back is still selected", [v.pick.is_valid(), meant(), v.sel, part.found.rows], [false, before[6], [5] as Array[int], [6] as Array[int]])
	await press(KEY_Z, true)
	eq("PART", "... in one step", RoomBook.rows(ed.p, BLOCKS), before)
	await click(await at_mid(b))
	await click(torch, MOUSE_BUTTON_RIGHT)
	eq("PART", "the right button ends it", [v.pick.is_valid(), v.sel], [false, [5] as Array[int]])
	await click(await at_mid(b))
	await press(KEY_ESCAPE)
	eq("PART", "Esc ends it", v.pick.is_valid(), false)
	await pick_row(5)
	ed.play_here()
	await click(await at_mid(b))
	eq("PART", "F5 before it no longer waits as well", [v.pick.is_valid(), v.play_pick], [true, false])
	await press(KEY_ESCAPE)
	await click(torch)
	eq("PART", "... the next click selects as usual, nothing was changed", [v.sel, RoomBook.rows(ed.p, BLOCKS)], [[1] as Array[int], before])
	await pick_row(5)
	await click(await at_mid(b))
	ed.open_room("_MazIs_B5")
	await frames()
	await click(px(EntityBook.area(RoomBook.rows(ed.p, "_MazIs_B5")[4]).get_center()))
	eq("PART", "another room while it waits: a block there is not taken", [v.pick.is_valid(), v.sel, RoomBook.rows(ed.p, BLOCKS), ed._status.text], [false, [4] as Array[int], before, ENDED])
	ed.open_room(BLOCKS)
	RoomBook.put_rows(ed.p, BLOCKS, [before[5]])
	await pick_row(0)
	eq("PART", "no block in the room: the button is grey, and the line above it says why", [b.disabled, panel()._belongs.text], [true, "There is no \"Block to push\" in this room that it could bring back."])
	# the smasher
	ed.open_room("_MazIs_9A")
	var i := at(ed.p, "_MazIs_9A", "SmasherTrap01")
	var old: Dictionary = RoomBook.rows(ed.p, "_MazIs_9A")[i].duplicate(true)
	await pick_row(i)
	var a: Rect2 = part.found.areas[0]
	eq("PART", "the button for the place", [b.visible, b.disabled, b.text], [true, false, "Choose the place..."])
	v.look_at_px(a.position)
	await click(await at_mid(b))
	await click(px(Vector2(a.position.x + 56, a.position.y - 20)))
	eq("PART", "... for a place it is there", v.pick_box, true)
	eq("PART", "a click over the pit beside it: it goes on waiting", [v.pick.is_valid(), ed._status.text], [true, "There is no ground below this place. Click another one, or press Esc."])
	await click(px(Vector2(a.position.x - 8, a.position.y - 20)))      # over the left edge of the small platform
	var new: Dictionary = RoomBook.rows(ed.p, "_MazIs_9A")[i]
	eq("PART", "a click above the platform, 24 to the left of the old place: there, on the ground", [part.found.areas, part.found.lacks, v.sel, new.extras.size()], [[Rect2(a.position - Vector2(24, 0), a.size)] as Array[Rect2], false, [i] as Array[int], old.extras.size()])
	eq("PART", "... the smasher itself stays", [EntityBook.area(new), new.extras.filter(func(e: String) -> bool: return not e.begins_with("_Trigger_Position"))], [EntityBook.area(old), old.extras.filter(func(e: String) -> bool: return not e.begins_with("_Trigger_Position"))])
	await press(KEY_Z, true)
	eq("PART", "... in one step", RoomBook.rows(ed.p, "_MazIs_9A")[i], old)
	await no_longer(i, old)
	await pick_row(i)
	var bare := old.duplicate(true)
	bare.extras = old.extras.filter(func(e: String) -> bool: return not e.begins_with("_Trigger"))
	eq("PART", "one without a place gets one of the usual size, one with a size keeps it", [Partners.trigger(Partners.with_trigger(bare, Vector2i(10, 20))), Partners.trigger(Partners.with_trigger(RoomBook.rows(ed.p, "_MazIs_A4")[at(ed.p, "_MazIs_A4", "SmasherTrap01")], Vector2i(10, 20))),
		Partners.trigger(Partners.with_trigger(bare, Vector2i(0, 20)))], [Rect2(72, 158, 32, 16), Rect2(80, 158, 16, 16), Rect2(0, 158, 32, 16)])
	# no ground below
	var m := RoomBook.map(ed.p, "_MazIs_9A")
	var empty := []
	empty.resize(int(m.width) * int(m.height))
	empty.fill(0)
	ed.p.put(RoomBook.map_path(RoomBook.tile(ed.p, "_MazIs_9A")), ["layers", RoomBook.walls_layer(m), "data"], empty)
	await pick_row(i)
	eq("PART", "the ground is gone: orange", panel()._belongs.get_theme_color("font_color"), ORANGE)
	await click(await at_mid(b))
	await click(px(a.position))
	eq("PART", "no ground below the place: it says so and goes on waiting", [v.pick.is_valid(), ed._status.text], [true, "There is no ground below this place. Click another one, or press Esc."])
	await press(KEY_ESCAPE)
	while ed.p.can_undo():
		ed.undo()
	await frames()


## Something else comes in between while it waits for a click: the wait ends at once, and says so once.
func no_longer(i: int, old: Dictionary) -> void:
	var v := ed.view
	var b: Button = panel()._choose
	var at_px := px(Vector2(248, 426))
	for t: int in [0, 2, 3, 4]:
		await pick_row(i)
		await click(await at_mid(b))
		eq("PART", "it waits", v.pick.is_valid(), true)
		await tab(t)
		await frames()
		eq("PART", "the tab %d: it has ended and says so" % t, [v.pick.is_valid(), ed._status.text], [false, ENDED])
		ed.say("x")
		await click(at_px)
		eq("PART", "... a click there does not touch the smasher, and nothing is said again", [RoomBook.rows(ed.p, v.room)[i], ENDED == ed._status.text], [old, false])
		await tab(1)
		await frames()
		eq("PART", "... nor back in the tab Entities", [v.pick.is_valid(), ENDED == ed._status.text], [false, false])
	while ed.p.can_undo():
		ed.undo()
	await pick_row(i)
	await click(await at_mid(b))
	await press(KEY_DELETE)
	await frames()
	eq("PART", "deleted while it waits", [v.pick.is_valid(), ed._status.text], [false, ENDED])
	await press(KEY_Z, true)
	await pick_row(i)
	await click(await at_mid(b))
	var n := RoomBook.rows(ed.p, v.room).size()
	panel()._place(panel()._objs.find("TorchA"))
	await frames()
	eq("PART", "a kind chosen in the list while it waits", v.pick.is_valid(), false)
	await click(at_px)
	eq("PART", "... the first click puts it down", [RoomBook.rows(ed.p, v.room).size(), RoomBook.rows(ed.p, v.room)[-1].obj], [n + 1, "TorchA"])
	await press(KEY_Z, true)
	# undo puts another smasher at the same place of the list
	await pick_row(i)
	await press(KEY_DELETE)
	await pick_row(i)
	eq("PART", "the next smasher is in its place now", [RoomBook.rows(ed.p, v.room)[i].obj, RoomBook.rows(ed.p, v.room)[i] != old], ["SmasherTrap01", true])
	await click(await at_mid(b))
	await press(KEY_Z, true)
	await frames()
	eq("PART", "... undo while it waits: the click is not for the other one", [v.pick.is_valid(), RoomBook.rows(ed.p, v.room)[i]], [false, old])
	while ed.p.can_undo():
		ed.undo()
	await pick_row(i)


## Every text that there is, in the tab: all of it can be read, and the settings are still there
func it_fits() -> void:
	var l: Label = panel()._belongs
	ed.open_room(BLOCKS)
	for size: Vector2i in [Vector2i(1440, 810), Vector2i(1000, 600)]:
		get_root().size = size
		await frames(3)
		await pick_row(5)
		var off := []
		var most := 0
		for t: String in told:
			if t == "":
				continue
			l.text = t
			await frames()
			var words := Array(t.split(" ")).map(func(w: String) -> float: return l.get_theme_font("font").get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x)
			most = maxi(most, l.get_line_count())
			if l.get_line_count() > 5 or words.max() > l.size.x or l.get_visible_line_count() < l.get_line_count() or not panel().get_global_rect().encloses(l.get_global_rect()) \
					or not Rect2(Vector2.ZERO, size).encloses(panel()._choose.get_global_rect()) or panel()._box.get_parent().size.y < 60:
				off.append([t, l.get_line_count(), l.get_global_rect(), panel().get_global_rect(), panel()._box.get_parent().size.y])
		eq("PART", "%d texts fit into the tab at %d x %d, in at most 5 lines" % [told.size(), size.x, size.y], off, [])
		note("at most %d lines at %d x %d, the tab is %s" % [most, size.x, size.y, panel().size])
	get_root().size = Vector2i(1440, 810)
	await frames(3)


# ------------------------------------------------------------------ in the game
## The game itself with an adventure where a torch before the block was taken away
func played() -> void:
	ed.open_room(BLOCKS)
	ed.view.sel.assign([1])
	await tab(1)
	await press(KEY_DELETE)
	ed.open_room("_MazIs_9A")
	var s := at(ed.p, "_MazIs_9A", "SmasherTrap01")
	await pick_row(s)
	ed.view.look_at_px(Vector2(256, 440))
	await click(await at_mid(panel()._choose))
	await click(px(Vector2(248, 426)))
	eq("PART", "saved", ed.save(), true)
	ed.queue_free()
	await frames()
	ModFiles.set_roots([mod_dir])
	ModInfo.edit = false
	SaveGame.current_slot = 1
	SaveGame.register_slot(1, "HERO    ", 1, {}, {})
	SaveGame.load_save()
	var main := boot_main()
	enter(main, BLOCKS)
	settle(main)
	var it: PushableRefresher = in_group("enemies").filter(func(e: Node) -> bool: return e is PushableRefresher)[0]
	var blocks := in_group("pushables")
	eq("PART", "in the game: the block that it means is the one that stands there", [it.target_i, it.target_row.obj, blocks.map(func(b: Pushable) -> int: return b.spawn_i)], [4, "PushA", [4]])
	it._reset_target()
	eq("PART", "... and it takes it away", it._old, blocks[0])
	# the place that was chosen sets the smasher off, 24 to its right he does not
	for x: int in [248 + 32, 248]:
		enter(main, "_MazIs_9A")
		settle(main)
		var t: SmasherTrap = in_group("enemies").filter(func(e: Node) -> bool: return e is SmasherTrap and e.trigger_xl == 232 and e.trigger_yt == 448)[0]
		var link: Player = main.player
		link.xl = x - 8
		link.yt = 448 - 32
		link.ogr = 0
		t.trigger_state = 0                    # he may have come in over the place
		t._tick_idle(link)
		eq("PART", "... Link at %d: the smasher %s" % [x, "goes off" if x == 248 else "waits"], t.trigger_state != 0, x == 248)
	edge_of_the_game(main.player)
	for r: String in ["_MazIs_9C", "_MazIs_A7"]:
		enter(main, r)
		settle(main)
		var c: ChallengeSwitch = in_group("enemies").filter(func(e: Node) -> bool: return e is ChallengeSwitch)[0]
		var p := project("empty")
		eq("PART", "%s: the waterfalls that the game finds" % r, Array(of(p, r, "Challenge_SwitchB").areas), c.water.map(func(w: Dictionary) -> Rect2: return Rect2(w.xl, w.yt, w.w, w.h)))
	enter(main, "_TownA_88")
	settle(main)
	var brought := in_group("enemies").filter(func(e: Node) -> bool: return e is LockedDoor and e.spawn_i == -1)
	eq("G4-07", "in the game: the door that the shop keeper brings stands where the editor frames it",
		Array(of(project("empty"), "_TownA_88", "NPC_D").areas), brought.map(func(d: LockedDoor) -> Rect2: return Rect2(d.xl, d.yt, d.ww, LockedDoor.DOOR_H)))
	main.queue_free()
	await process_frame


## For every place of a smasher along a piece of ground: does the smasher of the game go off for some pixel on which he can stand?
func edge_of_the_game(link: Player) -> void:
	var p := project("edge")
	with_walls(p, "_WestA_3", range(20, 34).map(func(c: int) -> Vector2i: return Vector2i(c, FLOOR)))
	var walls := RoomBook.walls_of(RoomBook.map(p, "_WestA_3"))
	var size := Vector2i(int(RoomBook.map(p, "_WestA_3").width), int(RoomBook.map(p, "_WestA_3").height))
	var here := []
	var there := []
	for y: int in [FLOOR * 8 - 24, FLOOR * 8 - 16, FLOOR * 8, FLOOR * 8 + 8]:
		for x in range(96, 312, 8):
			with_rows(p, "_WestA_3", [trap(x, y)])
			here.append(not Partners.of(p, "_WestA_3", 0).lacks)
			var t := SmasherTrap.make(trap(x, y))
			link.ogr = 0
			link.yt = FLOOR * 8 - 32
			for xl in range(100, 320):
				if JumpReach._ground(walls, size, Vector2i(xl, link.yt)) and t.trigger_state == 0:
					link.xl = xl
					t._tick_idle(link)
			there.append(t.trigger_state != 0)
			t.free()
	eq("PART", "%d places of a smasher, %d of them of use: as SmasherTrap says for each pixel" % [there.size(), there.count(true)], here, there)
