extends "base.gd"
## Hard mode, more enemies (HardExtras). Every room of the game in both quests through add_rows, with the grids of its
## map: how many, which, how far from everything that kills; then main's own loop against it, and rooms played.

const TOO_NEAR := 128
const DANGER := 48
const WALKS := ["Bot_A", "Octorok01", "MegmA", "LowdA", "IrKnA", "GeruA", "GoriA", "DairA", "MoblA", "StalA", "WosuA", "MoblB"]
## A room of every sort the order names, and what does not get any: [room, quest, encounter 0 none 1 weak 2 strong, extras]
const PLAYED := [["_PalcA_1", 1, 0, true], ["_PalcA_8", 1, 0, false],    # there the guard stands alone
	["_PalcB_A", 1, 0, true], ["_PalcC_6", 1, 0, true], ["_PalcD_4", 1, 0, true],
	["_PalcE_9", 1, 0, true], ["_PalcF_6", 1, 0, true], ["_PalcG_17", 1, 0, true], ["_PalcG_2", 2, 0, true],
	["_WestA_7", 1, 0, true], ["_WestA_9", 1, 0, true], ["_DthMt_3", 1, 0, true], ["_DthMt_21", 1, 0, true],
	["_EastA_C0", 1, 0, true], ["_MazIs_44", 1, 0, true], ["_WestA_22", 1, 1, true], ["_WestA_22", 1, 2, true],
	["_WestA_27", 1, 1, true], ["_EastA_43", 1, 1, true], ["_EastA_95", 1, 0, true], ["_EastA_44", 1, 2, true],
	["_WestA_3", 1, 0, false], ["_TownB_1", 1, 0, false], ["_PalcG_1C", 1, 0, false]]

## What holds Link still for long (everything that sets pc_lock and goes on by itself), and rooms where main brings such
## a scene without a row: the waterfall, Shadow Link, the two of the ending, the statue that takes gold slime
const HOLDS := ["BarrA", "ReFaA", "CrHoA", "Barrier2", "Backwall01", "Challenge_SwitchB", "Zelda"]     # and all NPC_*
const HELD_ROOMS := ["_EastA_59", "_PalcG_36", "_WestA_00", "_WestA_3B", "_WestA_49"]

## In place of EnemyVariant: something stronger for every kind, with the rules an entry can have. "t_low" is not for
## corridors, "t_c" only for palace 3.
class Stand:
	func upgrades(kind: String, _ver: int) -> Array[String]:
		var o: Array[String] = ["t_low|" + kind, "t_c|" + kind]
		return o
	func entry(id: String) -> Dictionary:
		return {"not_low": true} if id.begins_with("t_low") else {"areas": ["PalcC"]}
	func row(id: String, x: int, y: int) -> Dictionary:
		return {"obj": id.get_slice("|", 1), "ver": 1, "x": x, "y": y, "pal": "ORG", "variant": id}

var kinds: Dictionary
var book: Dictionary
var spawns: Dictionary
var stats := {}


## Main as it stands when it asks: the room's name, its grids at Link, its view.
func stage(room: String, quest: int, enc: int) -> bool:
	SaveGame.quest_num = quest
	var tile := str(spawns.rooms[room].tile)
	var s := SceneLoader.build_scene(tile, room)
	if s == null or s.get_node_or_null("Solids") == null:
		if s != null:
			s.free()
		return false
	var size: Vector2i = s.get_meta("map_size_px")
	m.current_room = room
	m.ow_encounter_type = enc
	m.player.solid = s.get_node("Solids").get_meta("solid_grid")
	m.player.solid_w = size.x >> 3
	m.player.solid_h = size.y >> 3
	m.player.liquid = s.get_meta("liquid_grid", PackedInt32Array())
	m.player.spike = s.get_meta("spike_grid", PackedInt32Array())
	m.player.break_tiles = s.get_meta("break_grid", PackedInt32Array())
	GmView.room_start(size.x, size.y, int(m.scene_view.get(tile, 1)))
	s.free()
	return true


func own(room: String) -> Array:
	return m._item_x_rows(rows_of(m, room))


func sort_of(room: String) -> String:
	var r: Dictionary = spawns.rooms[room]
	if spawns.towns.has(room):
		return "town"
	if room.begins_with("_Palc"):
		return "palace"
	if int(r.get("encounter", 0)) != 0:
		return "encounter"
	if room in HardExtras.table().roads:
		return "road"
	return "cave" if room in HardExtras.table().caves else "open"


func counts(s: Dictionary, quest: int, enc: int) -> bool:
	return kinds.has(str(s.obj)) and (not s.has("quest") or ("%02X" % quest) in str(s.quest)) \
		and (enc == 0 or bool(s.get("strong", false)) == (enc == 2))


func at(g: PackedInt32Array, c: int, r: int) -> int:
	var w: int = m.player.solid_w
	return g[r * w + c] if c >= 0 and r >= 0 and c < w and r < m.player.solid_h and not g.is_empty() else 0


## What is wrong with the place of the added row `s`, "" = nothing. Counted from the map alone.
func fault(room: String, s: Dictionary, others: Array) -> String:
	var k: Dictionary = kinds.get(str(s.obj), {})
	var x := int(s.x)
	var y := int(s.y)
	var hh := int(k.get("h", 16))
	var sol: PackedInt32Array = m.player.solid
	var body := Rect2i(x, y, 16, hh)
	for c in range(x >> 3, (x + 23) >> 3):
		for r in range(y >> 3, (y + hh + 7) >> 3):
			if at(sol, c, r) & 1:
				return "in a wall"
	# the floor under it, both feet
	var f := (y + hh) >> 3
	while f < m.player.solid_h and not at(sol, x >> 3, f) & 3 and not at(sol, (x + 8) >> 3, f) & 3:
		f += 1
	if k.stand == "floor" and (f << 3 != y + hh or not at(sol, x >> 3, f) & 3 or not at(sol, (x + 8) >> 3, f) & 3):
		return "not on a floor"
	if f >= m.player.solid_h:
		return "over nothing"
	if k.stand == "ceiling" and str(s.obj) == "DeelA" and (f << 3) - y < 80:
		return "no room under it"
	var near := body.grow(DANGER)
	for r in range(maxi(near.position.y, 0) >> 3, (near.end.y + 7) >> 3):
		for c in range(maxi(near.position.x, 0) >> 3, (near.end.x + 7) >> 3):
			if at(m.player.liquid, c, r) == 172 or at(m.player.spike, c, r) != 0:
				return "near liquid or spikes"
	if k.stand != "air":
		for c in range(maxi(near.position.x >> 3, GmView.cam_xl_min() >> 3), mini((near.end.x + 7) >> 3, GmView.cam_xr_max() >> 3)):
			var r := f - 1
			while r < m.player.solid_h and not at(sol, c, r) & 3 and at(m.player.liquid, c, r) != 172:
				r += 1
			if r << 3 >= GmView.cam_yb_max() or at(m.player.liquid, c, r) == 172 and not at(sol, c, r) & 3:
				return "near a pit"
	for e in spawns.rooms[room].exits:
		var sx: int = m._exit_clm(e, "spawn_x", -1) << 3
		var sy := int(e.get("spawn_y", 0)) << 3
		if Rect2i(sx, sy, 16, 32).grow(TOO_NEAR).intersects(body):
			return "%d px from the entry %s" % [absi(sx - x), e.name]
	for o in others:
		if Rect2i(int(o.x), int(o.y), 16, int(kinds.get(str(o.obj), {}).get("h", 16))).intersects(body):
			return "on top of %s" % o.obj
	return ""


## All rooms. Returns room -> what was added.
func all_rooms(quest: int, check := true, tag := "Q") -> Dictionary:
	var got := {}
	var held := []
	var bad := {"changed": 0, "limits": 0, "where": 0, "identity": 0, "place": 0, "kind": 0, "again": 0}
	var most_ms := 0
	for room in spawns.rooms:
		for enc in ([1, 2] if int(spawns.rooms[room].get("encounter", 0)) != 0 else [0]):
			if not stage(room, quest, enc):
				continue
			var rows := own(room)
			var before := rows.duplicate(true)
			var t0 := Time.get_ticks_usec()
			var out: Array = HardExtras.add_rows(m, rows)
			most_ms = maxi(most_ms, (Time.get_ticks_usec() - t0) / 1000)
			var add: Array = out.slice(rows.size())
			got["%s %d" % [room, enc]] = add
			var sort := sort_of(room)
			var mine := rows.filter(func(s: Dictionary) -> bool: return counts(s, quest, enc))
			tally(room, sort, mine.size(), add)
			if not check:
				continue
			if rows != before or out.slice(0, rows.size()) != before:
				bad.changed += 1
				note("CHANGED %s" % room)
			var source: bool = rows.any(func(s: Dictionary) -> bool: return str(s.obj) in ["SpGrA", "SpWoA"])
			var most := mini(4, maxi(1, (mine.size() + 1) / 2))
			if add.size() > most and not (source and add.size() <= 2) or not add.is_empty() and mine.size() + add.size() > 24:
				bad.limits += 1
				note("TOO MANY %s: %d and %d" % [room, mine.size(), add.size()])
			var shut: bool = rows.any(func(s: Dictionary) -> bool: return (not s.has("quest") or ("%02X" % quest) in str(s.quest)) \
				and (str(s.obj) in HardExtras.table().puzzles or book.get(str(s.obj), {}).get("group") == "Bosses"))
			if not add.is_empty() and (room in HELD_ROOMS or rows.any(func(s: Dictionary) -> bool:
					return str(s.obj) in HOLDS or str(s.obj).begins_with("NPC_"))):
				held.append(room)
			if not add.is_empty() and (sort in ["town", "open"] or shut or room == "_PalcG_36"):
				bad.where += 1
				note("NOT HERE %s" % room)
			var seen := {}
			for i in add.size():
				var s: Dictionary = add[i]
				seen["%s|%d" % [s._pr, s._pi]] = 1
				seen[s._sdk] = 1
				if s._pr != room or int(s._pi) < 900 or s._ovr != false or s.trigger != "PRXM" \
						or enc != 0 and bool(s.get("strong", false)) != (enc == 2):
					bad.identity += 1
					note("IDENTITY %s %s" % [room, s])
				var why := fault(room, s, mine + add.slice(0, i))
				if why != "":
					bad.place += 1
					note("PLACE %s %s:%d at %d,%d %s" % [room, s.obj, s.ver, s.x, s.y, why])
				if not mine.is_empty() and not rows.any(func(o: Dictionary) -> bool: return o.obj == s.obj):
					bad.kind += 1
					note("KIND %s %s" % [room, s.obj])
			if seen.size() != add.size() * 2:
				bad.identity += 1
				note("TWICE %s" % room)
			if HardExtras.add_rows(m, rows) != out:
				bad.again += 1
				note("OTHER %s" % room)
	if check:
		for b in bad:
			eq("%s%d-%s" % [tag, quest, b], "all rooms: %s" % b, bad[b], 0)
		eq("V01", "quest %d: none where something holds Link still" % quest, held, [])
	note("slowest room %d ms" % most_ms)
	return got


func tally(room: String, sort: String, had: int, add: Array) -> void:
	var key := "%s %s" % [room.substr(1, 5), sort]
	if not stats.has(key):
		stats[key] = {"rooms": 0, "with": 0, "more": 0, "had": 0, "add": 0, "up": 0, "none": []}
	var t: Dictionary = stats[key]
	t.rooms += 1
	if had == 0 and add.is_empty():
		return
	t.with += 1
	t.had += had
	t.add += add.size()
	if not add.is_empty():
		t.more += 1
	else:
		t.none.append(room)
	t.up += add.filter(func(s: Dictionary) -> bool: return s.has("_up")).size()


func show_table(title: String) -> void:
	print("TABLE %s: area | rooms | with enemies | get more | average before | after | upgraded of added" % title)
	var a := 0
	var u := 0
	for k in stats:
		var t: Dictionary = stats[k]
		if t.with and not k.ends_with("open") and not k.ends_with("town"):
			print("TABLE %s | %d | %d | %d | %.1f | %.1f | %d of %d | none: %s" % [k, t.rooms, t.with, t.more, float(t.had) / t.with,
				float(t.had + t.add) / t.with, t.up, t.add, ",".join(t.none.slice(0, 60))])
			a += t.add
			u += t.up
	print("TABLE all: %d added, %d upgraded" % [a, u])
	stats = {}


## px free over the floor under the added row `s`, over its left foot and its right one
func headroom(s: Dictionary) -> int:
	var most := 9999
	for c in [int(s.x) >> 3, (int(s.x) >> 3) + 1]:
		var r := (int(s.y) + 8) >> 3
		while r < m.player.solid_h and not at(m.player.solid, c, r) & 3:
			r += 1
		var f := r
		r -= 1
		while r >= 0 and not at(m.player.solid, c, r) & 3:
			r -= 1
		most = mini(most, (f - 1 - r) << 3)
	return most


func share(got: Dictionary, begins: Array) -> float:
	var n := 0
	var up := 0
	for k in got:
		if begins.any(func(b: String) -> bool: return k.begins_with(b)):
			n += got[k].size()
			up += got[k].filter(func(s: Dictionary) -> bool: return s.has("_up")).size()
	return 100.0 * up / maxi(1, n)


func with_variants() -> void:
	HardExtras.variants = Stand.new()
	var got := all_rooms(1)
	show_table("quest 1, every kind can be stronger")
	var low := 0
	var wrong := 0
	var there := {}
	for k in got:
		for s in got[k]:
			var v := str(s.get("variant", "")).get_slice("|", 0)
			there[v] = int(there.get(v, 0)) + 1
			if v == "t_c" and not k.begins_with("_PalcC"):
				wrong += 1
			if v == "t_low" and str(s.obj) != "BubbA":
				stage(k.get_slice(" ", 0), 1, int(k.get_slice(" ", 1)))
				if headroom(s) < 64:
					low += 1
					note("LOW %s %s" % [k, s])
	eq("V1", "variants for high rooms in a corridor", low, 0)
	eq("V2", "variants of palace 3 elsewhere", wrong, 0)
	eq("V3", "both sorts are taken", there.get("t_low", 0) > 50 and there.get("t_c", 0) > 0, true)
	var west := share(got, ["_West", "_PalcA"])
	var late := share(got, ["_PalcE", "_PalcF", "_PalcG"])
	note("share west and palace 1 %.0f, palaces 5 to 7 %.0f" % [west, late])
	eq("V4", "the late palaces have more stronger ones than the west", late > west * 1.5, true)


## An adventure's table with something wrong in it: that one thing is the game's own again and the log says so, the
## rest of the table counts.
func damaged_tables() -> void:
	var own: Dictionary = JSON.parse_string(ModFiles.read(HardExtras.TABLE))
	var rooms := ["_PalcA_1", "_PalcA_8", "_PalcA_D", "_WestA_7", "_WestA_3", "_EastA_95", "_PalcB_00"]      # with Stalfos, item, boss, cave, open, road
	for room: String in spawns.rooms:
		if rooms.size() < 10 and own_kinds(room).any(func(o: String) -> bool: return own.sources.has(o)):
			rooms.append(room)
	var plain := extras_of(rooms)
	eq("V14", "the rooms get some", plain.filter(func(a: Array) -> bool: return not a.is_empty()).size() >= 4, true)
	for d: String in ['{"bosses": null}', '{"puzzles": null}', '{"traps": null}', '{"caves": null}', '{"roads": null}', '{"kinds": null}',
			'{"next": null}', '{"sources": null}', '{"bosses": 5}', '{"puzzles": [1, 2]}', '{"kinds": {"StalA": {"h": null}}}',
			'{"kinds": {"StalA": {"h": "x"}}}', '{"kinds": {"StalA": {"h": 1000000000}}}', '{"sources": {"SpGrA": {"most": null}}}']:
		var said := use_table(d)
		eq("V14", d + ": the game's own table", HardExtras.table() == own, true)
		eq("V14", d + ": the same added ones, one line in the log, no script error", [extras_of(rooms) == plain, said.size(), errs.take()], [true, 1, []])
	use_table('{"bosses": null, "puzzles": ["StalA"]}')
	eq("V14", "what is right beside it counts", [HardExtras.table().get("puzzles"), HardExtras.table().get("bosses")], [["StalA"], own.bosses])
	var lines := use_table(JSON.stringify({"kinds": {"Snaraa": {"stand": "floor"}, "DairA": {"vers": 2}, "Newone": {"stand": 5, "h": 16}},
		"next": {"StalA:2": "x", "IrKnA:1": 3}, "sources": {"SpRoA": {}}}))
	var t := HardExtras.table()
	eq("V14", "entries the game does not have, or not like that",
		[t.kinds.Snaraa, t.kinds.DairA, t.kinds.Newone, t.next.has("StalA:2"), t.next["IrKnA:1"], lines.size()],
		[{}, own.kinds.DairA, {"h": 16.0}, false, 3.0, 4])
	extras_of(rooms)
	eq("V14", "no script error with them", errs.take(), [])
	eq("V14", "null takes one entry away, as the guide says", [use_table('{"kinds": {"BubbA": null}}').size(), HardExtras.table().kinds.has("BubbA")], [0, false])
	ModFiles.set_roots([])
	HardExtras._table = {}


## The adventure's table is `text`. Returns what the log says of it.
var _mods := 0
func use_table(text: String) -> Array:
	_mods += 1
	var d := ProjectSettings.globalize_path("user://mods/x%d" % _mods)
	DirAccess.make_dir_recursive_absolute(d + "/data")
	write_text(d + "/data/hard_extras.json", text)
	ModFiles.set_roots([d])
	HardExtras._table = {}
	HardExtras.table()
	return ModFiles._said.keys().filter(func(s: String) -> bool: return "hard_extras.json" in s and s != ModFiles.outside(HardExtras.TABLE) + " is used")


func own_kinds(room: String) -> Array:
	return rows_of(m, room).map(func(s: Dictionary) -> String: return str(s.obj))


func extras_of(rooms: Array) -> Array:
	return rooms.map(func(room: String) -> Array:
		stage(room, 1, 0)
		return HardExtras.add_rows(m, own(room)).slice(own(room).size()))


## The seed of the file decides, nothing else, and the game's own random numbers do not move.
func seeds() -> void:
	var other := 0
	var same := 0
	var n := 0
	for room in spawns.rooms:
		if not sort_of(room) in ["palace", "cave"] or n == 60 or not stage(room, 1, 0):
			continue
		SaveGame.file_seeds = {1: 777}
		var a: Array = HardExtras.add_rows(m, own(room))
		if a.size() < own(room).size() + 2:
			continue
		n += 1
		var st := [GmEngineRng._st.duplicate(), GmEngineRng._i, GmRandom._b.duplicate()]
		SaveGame.file_seeds = {1: 778}
		other += int(HardExtras.add_rows(m, own(room)) != a)
		SaveGame.file_seeds = {1: 777}
		same += int(HardExtras.add_rows(m, own(room)) == a and st == [GmEngineRng._st, GmEngineRng._i, GmRandom._b])
	eq("S1", "rooms the same with the same seed, random numbers untouched", same, 60)
	eq("S2", "most rooms differ with another seed (%d of 60)" % other, other > 55, true)
	SaveGame.file_seeds = {}
	stage("_PalcA_8", 1, 0)
	var none: Array = HardExtras.add_rows(m, own("_PalcA_8"))
	eq("S3", "a file without a seed", none.size() > own("_PalcA_8").size() and none == HardExtras.add_rows(m, own("_PalcA_8")), true)


## What main has lined up for the room when Link enters it: [kind:version, x, y, ordinal]
func lined_up(room: String, enc: int, hard: int) -> Array:
	HardMode.forced = hard
	m._area_dead.clear()
	m.ow_encounter_type = enc
	enter(m, room)
	HardMode.forced = -1
	return m._prxm_pending.map(func(e: Dictionary) -> Array:
		return ["%s:%d" % [e.s.obj, int(e.s.ver)], int(e.s.x), int(e.s.y), m._prxm_pi(e), str(e.get("dk", ""))])


## Main's own loop against what add_rows took for the enemies of the room, with the shuffle of enemies too.
func in_the_game(tag: String) -> void:
	var moved := 0
	var strange := 0
	var added := 0
	var normal := 0
	for i in range(0, spawns.rooms.size(), 13):
		var room: String = spawns.rooms.keys()[i]
		if sort_of(room) in ["town", "open"]:
			continue
		var enc := 1 + i % 2 if sort_of(room) == "encounter" else 0
		var was := lined_up(room, enc, 0)
		var now := lined_up(room, enc, 1)
		normal += was.filter(func(r: Array) -> bool: return r[3] >= 900 or "HARD" in r[4]).size()
		if now.slice(0, was.size()) != was:
			moved += 1
			note("MOVED %s" % room)
		for r in now.slice(was.size()):
			added += 1
			var kind: String = r[0].get_slice(":", 0)
			# a stronger one of a weak encounter can come from its strong list; where only a source is, from that
			if not was.is_empty() and not was.any(func(o: Array) -> bool: return o[0].get_slice(":", 0) == kind) \
					and not (enc == 1 and own(room).any(func(o: Dictionary) -> bool: return o.obj == kind)):
				strange += 1
				note("STRANGE %s %s in %s" % [room, r, was])
	eq(tag + "1", "Normal has none of them", normal, 0)
	eq(tag + "2", "the room's own rows are what and where they were", moved, 0)
	eq(tag + "3", "added ones of a kind that is there (%d added)" % added, strange, 0)
	eq(tag + "4", "some were added", added > 40, true)


## Link beside the added one at `x`, `y`, on a floor and with the view on him; the game then makes what is in view.
func go_near(x: int, y: int) -> void:
	var sol: PackedInt32Array = m.player.solid
	var best := Vector3i(1 << 20, 0, 0)
	for c in range((GmView.cam_xl_min() >> 3) + 2, (GmView.cam_xr_max() >> 3) - 3):
		for f in range(6, m.player.solid_h):
			if at(sol, c, f) & 3 and at(sol, c + 1, f) & 3 and range(1, 5).all(func(i: int) -> bool:
					return at(sol, c, f - i) == 0 and at(sol, c + 1, f - i) == 0):
				var far := absi(absi((c << 3) - x) - 96) + 2 * absi((f << 3) - 32 - y)
				if far < best.x:
					best = Vector3i(far, c << 3, (f << 3) - 32)
	m.player.xl = best.y
	m.player.yt = best.z
	m.player.hspd = 0
	m.player.vspd = 0
	GmView.snap(best.y + 8, best.z + 16)
	m._prxm_stream_in(true)


## The rooms of PLAYED: Link goes to each of the added ones and stands there 200 steps.
func played(list: Array) -> void:
	var live := 0
	var made := 0
	for p in list:
		SaveGame.quest_num = p[1]
		var mine := lined_up(p[0], p[2], 1).filter(func(r: Array) -> bool: return r[3] >= 900)
		eq("P-%s-%d" % [p[0], p[2]], "has added ones: %s" % [mine.map(func(r: Array) -> String: return r[0])], not mine.is_empty(), p[3])
		settle(m)
		var fell := []
		var missing := []
		for r in mine:
			var key := "%s|%d" % [p[0], r[3]]
			go_near(r[1], r[2])
			if not m._prxm_alive.has(key):
				missing.append(r)
				continue
			made += 1
			var o: GameObj = m._prxm_alive[key][1]
			var last := Vector2i.ZERO
			for i in 200:
				Player.hp = 255
				step(m)
				if not is_instance_valid(o) or o.is_queued_for_deletion() or m.current_room != p[0]:
					break
				last = Vector2i(o.xl, o.yt)
				if last.y >= GmView.cam_yb_max():
					fell.append(r)
					break
			if is_instance_valid(o) and not o.is_queued_for_deletion() or m._prxm_pending.any(
					func(e: Dictionary) -> bool: return m._prxm_key(e) == key):      # out of view: it waits there
				live += 1
			else:
				note("%s: %s is gone, last at %s, view %d,%d, Link %d,%d, now in %s" % [p[0], r, last, GmView.xl, GmView.yt,
					m.player.xl, m.player.yt, m.current_room])
			if m.current_room != p[0]:
				break
		for i in 900:                          # a life lost here (thrown into the water) ends here
			if not m.player.is_dead and m._death_cell.x < 0 and menu() == 0:
				break
			step(m)
		eq("F-%s-%d" % [p[0], p[2]], "all are made, none falls out of the room", [missing, fell], [[], []])
	eq("F", "how many of them are still there", live, made)
	SaveGame.quest_num = 1


func run() -> void:
	m = boot_main()
	enter(m, "_PalcA_8")
	settle(m)
	spawns = m.spawn_db
	kinds = HardExtras.table().kinds
	book = SceneLoader.load_json("res://data/entity_kinds.json").kinds
	SaveGame.file_seeds = {1: 777, 2: 888}
	with_variants()
	HardExtras.variants = EnemyVariant
	all_rooms(1, true, "V19 Q")
	show_table("quest 1")
	all_rooms(2)
	show_table("quest 2")
	seeds()
	damaged_tables()
	SaveGame.quest_num = 1
	SaveGame.file_seeds = {1: 777, 2: 888}
	in_the_game("G")
	played(PLAYED)
	# the shuffle of enemies, as --rando-gen sets it up
	var setts := RandoGen.debug_lane_settings()
	RandoGen.generate_for_slot(1, 777, [1], setts, false)
	RandoData.debug_file = RandoData.sidecar_path(1)
	RandoData.debug_settings = setts
	SaveGame.quest_num = 1
	RandoData.load_for_slot(1, 1)
	eq("R0", "the shuffle is on", RandoData.active() and RandoData.enemy_method_on(), true)
	in_the_game("R")
	eq("E", "script errors", errs.take(), [])
