extends "base.gd"
## OWN_ERRORS (script errors are checked at the end)
## CUT. A boss room left in the middle of the sealing, the fight or the explosion, by the quit box or by a death: no gate, view
## hold, lock, shake or boss music is left for the next start (g_Room_End / g_Room_Start build everything anew).
const ROOMS := ["_PalcA_D", "_PalcF_8", "_PalcF_16", "_PalcG_35", "_PalcG_3A", "_EastA_51", "_PalcH_1C", "_PalcH_21"]
const NO_SEAL := ["_PalcH_1C", "_PalcH_21"]             # Ganon1_update.gml, Ganon3: no Boss_update_start; the room stays open


func the_boss() -> Node:
	for b in in_group("boss"):
		if b.get("director") != null:
			return b
	return null


## Over the middle of the arena on foot, from the side of the way in, as the view has to pass it.
func seal(side: int) -> bool:
	hold(KEY_RIGHT, m.player.xl < GmView.rm_w >> 1)      # Thunderbird and others appear only when the view comes near
	hold(KEY_LEFT, m.player.xl > GmView.rm_w >> 1)
	await wait(func(): return the_boss() != null, 200)
	let_go()
	var b := the_boss()
	if b == null:
		return false
	var ax: int = b.director.arena_x
	if ax <= 0:
		ax = GmView.rm_w >> 1
	m.player.xl = ax - 8 + 72 * side
	if m.player.yt < int(b.yt) - 40 or m.player.yt > int(b.yt) + 120:      # else the floor he came in on
		m.player.yt = int(b.yt) - 8
	m.player.position = Vector2(m.player.xl, m.player.yt)
	GmView.snap(m.player.xl + 8, m.player.yt + 16)
	for i in 400:
		if m.player == null or menu() != 0:
			break
		if is_instance_valid(b) and b.director.st != 0:
			let_go()
			return true
		hold(KEY_LEFT, side > 0)
		hold(KEY_RIGHT, side < 0)
		hold(KEY_SPACE, i % 60 > 40)
		await frames(1)
	let_go()
	return false


## Helmethead_init2.gml:45-63: in the second quest one source of drops (123, Spawner_Drop) hangs from the ceiling over his
## arena, in one of four columns. Boss_update_end.gml:23-31 ends it with him.
func drops_over_helmethead() -> void:
	var fell := func() -> Array: return in_group("goc").filter(func(p: Node) -> bool: return p is Projectile and p.kind == "dripdrop")
	for quest in [1, 2]:
		var tag := "Helmethead, quest %d: " % quest
		Player.debug_invincible = true
		SaveGame.quests.clear()
		SaveGame.quest_num = quest
		Player.xp = 0
		Player.xp_pending = 0
		await go("_PalcB_14")
		var got := in_group("spawners")
		if quest == 1:
			eq("G1-02", tag + "nothing hangs from the ceiling", got, [])
			continue
		if not eq("G1-02", tag + "one source", got.size(), 1):
			continue
		var s: Node2D = got[0]
		var x := int(s.position.x)
		var y := int(s.position.y)
		eq("G1-02", tag + "in one of the four columns (arena centre 384: 48 - 22, - 8, + 6, + 20)", x >> 3 in [26, 40, 54, 68] and x & 7 == 0, true)
		eq("G1-02", tag + "right under the ceiling", [m.world.solid_at(384, y - 1) & 1, m.world.solid_at(384, y) & 1], [1, 0])
		var above: bool = m.world.solid_at(x, y - 1) != 0 or m.world.solid_at(x + 8, y - 1) != 0
		eq("G1-02", tag + "its four tiles, from those of the palace (Spawner_Drop_init2.gml:22-122), in red", [s._drip_tex.resource_path.get_file(), s._drip_srcs, s._drip_pal],
			["ts_DungeonB01.png", [Vector2i(16 if above else 0, 112), Vector2i(24 if above else 8, 112), Vector2i(0, 120), Vector2i(8, 120)], "RED"])
		eq("G1-02", tag + "a place in the list of the sources, as every other", GameObj.dl_gob2.has(s), true)
		# rm_data_init_Palc_B.gml:478-483: three torches, Helmethead, the crystal's place. Boss_init_2.gml makes the two gates of the
		# arena (221) before Helmethead_init2.gml:59 makes the source: 0 1 2 the torches, 3 4 the gates, 5 the source
		eq("VG-3", tag + "behind three torches and two gates", place(s), 3 + 2)
		eq("VG-3", tag + "every other object keeps its place in the list", GameObj.dl_gob2.filter(func(n: Object) -> bool: return n != s and place(n) != GameObj.dl_gob2.find(n)), [])
		var sealed := await seal(1) or await seal(-1)
		eq("G1-02", tag + "the fight begins", sealed, true)
		m.player.xl = x + 60
		GmView.snap(m.player.xl + 8, m.player.yt + 16)
		for p: Node in fell.call():
			p.queue_free()
		await frames(1)
		# every 64 frames, now and then every 128 (Spawner_Drop_update.gml:7-26)
		eq("G1-02", tag + "a drop comes", await wait(func() -> bool: return not fell.call().is_empty(), 200), true)
		var d: Projectile = fell.call()[0]
		eq("G1-02", tag + "out of the source", [d.xl, d.yt >= y + 2 and d.yt < y + 16], [x + 4, true])
		# rand.gml: byte 1 + place of the register; Spawner_Drop_update.gml: control = _RAND & 7 (0: the blue drop, which becomes a Bot)
		eq("VG-3", tag + "the two columns differ", await wait(func() -> bool: return (GmRandom.byte(1 + 5) ^ GmRandom.byte(1 + 3)) & 7 != 0, 200), true)
		var old: Array = fell.call()
		s.counter = 63
		s.tick(m.player)
		eq("VG-3", tag + "what falls comes from its own column of the random table", fell.call().filter(func(p: Node) -> bool: return not p in old).map(func(p: Projectile) -> int: return p.control), [GmRandom.byte(1 + 5) & 7])
		Player.debug_invincible = false
		Player.hp = 255
		var hurt := false
		for i in 600:                                    # he stands under it; Helmethead and his bullets stay away
			var b := the_boss()
			b.xl = x + (120 if x < 384 else -120)
			m.player.xl = x - 4
			for p: Node in in_group("goc"):
				if p is Projectile and p.kind != "dripdrop":
					p.queue_free()
			await frames(1)
			if Player.hp < 255:
				hurt = absi(b.xl - m.player.xl) > 60
				break
		eq("G1-02", tag + "it hurts Link", hurt, true)
		Player.debug_invincible = true
		the_boss().damage_gob(9999, null, x)
		await wait(func() -> bool: return the_boss() == null, 900)
		eq("G1-02", tag + "it is gone with him", [the_boss(), in_group("spawners")], [null, []])
		var guest := BossHelmethead.new()                # as ShadowPhases._make_guest makes him
		guest.solid = m.player.solid
		guest.solid_w = m.player.solid_w
		guest.solid_h = m.player.solid_h
		guest.director.arena_x = 384
		guest.director.gates_enabled = false
		guest.place_px(512, 176)
		m.add_child(guest)
		eq("G1-02", tag + "as a guest in Shadow Link's fight (Hard) he brings none", in_group("spawners"), [])
		guest.free()
	SaveGame.quest_num = 1


## The place an object reads the random table by (GameObject_create.gml:101-116, rand.gml).
func place(n: Object) -> int:
	return int(n.get_meta("update_idx", -1) if n.get("update_idx") == null else n.update_idx)


## What stands in dl_gob2, by the places the objects themselves have.
func gob2() -> Array:
	var out := []
	for n in GameObj.dl_gob2:
		if GameObj._slot_dead(n):
			out.append("")
		elif place(n) != out.size():
			out.append("%s has place %d" % [n, place(n)])
		else:
			out.append("gate" if n is ArenaGate else "source" if n is Spawner else str(n.get_meta("dbg_spawn").obj))
	return out


## Boss_init_2.gml:41-50: a boss makes the two gates of his arena (221, GOB2) when he is made, before his own things and what
## the room has behind him. Thunderbird, Shadow Link and Ganon (34, 35, 36) make none. The rows: rm_data_init_Palc_A.gml:308-313,
## _B:478-483, _C:322-332, _D:319-325, _E:174-182 and 591-595, _F:241-255, 435-448 and 544-550. "_PalcF_8" and "_PalcF_11": he
## comes with the view, after all others (_PRXM).
func places_of_the_gates() -> void:
	var t := func(n: int, behind: Array) -> Array:
		var a := []
		a.resize(n)
		a.fill("TorchA")
		return a + ["gate", "gate"] + behind
	var want := {"_PalcA_D": t.call(3, ["CrHoA"]), "_PalcB_14": t.call(3, ["CrHoA"]), "_PalcC_E": t.call(6, ["CrHoA"]), "_PalcD_D": t.call(4, ["CrHoA"]),
		"_PalcE_6": t.call(3, ["CrHoA"]), "_PalcE_15": ["TorchA", "TorchA", "TorchA"], "_PalcF_11": t.call(6, []), "_PalcF_16": t.call(4, ["CrHoA"])}
	# an item is made first of all (go_spawn_priorities.gml:14-65), here in its row; nothing reads the place of an item, a torch
	# or a gate, so only their number counts: _PalcF_8 6 torches, _PalcG_3A 2 (rm_data_init_Palc_G.gml:1457-1461), _EastA_51 none
	var number := {"_PalcF_8": 6 + 2 + 1, "_PalcG_3A": 2 + 2 + 1, "_EastA_51": 2 + 1}
	for quest in [1, 2]:
		if quest == 2:
			want["_PalcB_14"] = t.call(3, ["source", "CrHoA"])             # Helmethead_init2.gml:59
			want["_PalcE_15"] = t.call(3, [])                              # Horsehead stands there in the second quest only
		for room: String in want.keys() + number.keys() + ["_PalcG_35", "_PalcH_1C"]:
			var tag := "%s, quest %d: " % [room, quest]
			Player.debug_invincible = true
			Player.items = 4095
			Player.crystals = 127
			SaveGame.quests.clear()
			SaveGame.consumed.clear()
			SaveGame.quest_num = quest
			m._area_dead.clear()
			Player.xp = 0
			Player.xp_pending = 0                                          # no level-up in the middle
			await go(room)
			if room != "_PalcE_15" or quest == 2:
				hold(KEY_RIGHT, m.player.xl < GmView.rm_w >> 1)
				hold(KEY_LEFT, m.player.xl > GmView.rm_w >> 1)
				await wait(func() -> bool: return the_boss() != null, 400)
				let_go()
				eq("B1", tag + "he is there, and has not begun", [the_boss() != null, the_boss() != null and the_boss().director.st == BossDirector.St.WAITING], [true, true])
			if want.has(room):
				eq("B1", tag + "the gates have their places", gob2(), want[room])
			elif number.has(room):
				eq("B1", tag + "the gates have two places", [gob2().size(), gob2().count("gate")], [number[room], 2])
			else:
				eq("B1", tag + "no gates", gob2().count("gate"), 0)
			eq("B1", tag + "before the seal nobody sees them", in_group("gates"), [])
	# to the end: the places are theirs until they are gone, and the room of a beaten boss has none
	var held: Array = GameObj.dl_gob2.filter(func(n: Variant) -> bool: return n is ArenaGate)
	eq("B1", "the last room was one without gates", held, [])
	SaveGame.quest_num = 1
	m._area_dead.clear()
	await go("_PalcA_D")
	held = GameObj.dl_gob2.filter(func(n: Variant) -> bool: return n is ArenaGate)
	m._area_dead.clear()
	await go("_PalcA_D")
	eq("B1", "Link leaves before the seal: the gates go with the boss", held.map(func(n: Variant) -> bool: return is_instance_valid(n)), [false, false])
	held = GameObj.dl_gob2.filter(func(n: Variant) -> bool: return n is ArenaGate)
	eq("B1", "the seal", await seal(1) or await seal(-1), true)
	eq("B1", "the same two gates shut", [in_group("gates") == held, held.map(place), held.map(func(g: ArenaGate) -> int: return g.xl)],
		[true, [3, 4], [the_boss().director.arena_xl - 8, the_boss().director.arena_xr]])
	the_boss().damage_gob(9999, null, 0)
	await wait(func() -> bool: return the_boss() == null, 900)
	eq("B1", "the boss is gone, they stand a while", gob2(), ["TorchA", "TorchA", "TorchA", "gate", "gate", "CrHoA"])
	Player.xp_pending = 0
	await wait(func() -> bool: return in_group("gates").is_empty(), 200)
	eq("B1", "then their places are free", gob2(), ["TorchA", "TorchA", "TorchA", "", "", "CrHoA"])
	await go("_PalcA_D")
	eq("B1", "the room of a beaten boss has no gates", [the_boss(), gob2()], [null, ["TorchA", "TorchA", "TorchA", "CrHoA"]])


func items() -> Array:
	return in_group("spawned").filter(func(n: Node) -> bool: return n is ItemPickup and not n.collected)


## Into Carock's second room (rm_data_init_East_A.gml:1362-1368: he, version 2, and after him the room's item in the middle).
## True = `lies` items came with the room, and in no picture since it was made one could be seen.
func to_carock(lies := 1) -> bool:
	for n in in_group("spawned"):
		n.remove_from_group("spawned")                   # the last room's
		n.queue_free()
	Player.debug_invincible = true
	Player.xp = 0
	Player.xp_pending = 0
	Player.lives = 3
	Player.crystals = 127
	m._area_dead.clear()
	enter(m, "_EastA_51")
	var hidden: bool = items().size() == lies
	for i in 120:
		hidden = hidden and items().all(func(it: ItemPickup) -> bool: return not it.visible)
		await frames(1)
	m.world.break_tiles.fill(0)                          # else the bridge falls to pieces under Link
	return hidden and await ready_to_act()


## His end; what has fallen from him the moment he is gone, and where he was: [items, his x, his y].
func carock_dies() -> Array:
	var b: BossCarock = the_boss()
	b.damage_gob(9999, null, 0)
	var at := Vector2i.ZERO
	var early := 0
	for i in 900:
		if not is_instance_valid(b):
			break
		at = Vector2i(b.xl + (BossCarock.WW >> 1), b.yt + (BossCarock.HH >> 1))
		early += items().size()
		await frames(1)
	Player.xp_pending = 0
	return [items(), at.x, at.y, early]


## Carock_init2.gml:12 NPC_catch_item(): he has the room's item from the moment he is made, and GameObjectB_step.gml:61-72 lets it
## fall at the end of his death, at x - 4, y - 16, with its spawn key and its id.
func pendant() -> void:
	var bit := 16384                                     # g_Create.gml, ITM_PEND
	SaveGame.quest_num = 1
	HardMode.forced = 0
	for hard in [0, 1]:
		HardMode.forced = hard
		var tag := "Carock 2, %s: " % ["Normal", "Hard"][hard]
		SaveGame.quests.clear()
		SaveGame.consumed.clear()
		Player.items = 4095
		eq("B-N1", tag + "nobody sees the item of his room, not in the first picture either", await to_carock(), true)
		eq("B-N1", tag + "he is there, the item is not", [the_boss() != null, items()], [true, []])
		m.player.xl = 508 - 4
		m.player.yt = 384
		await frames(30)
		eq("B-N1", tag + "Link stands in the middle and has got nothing", [Player.items & bit, SaveGame.consumed.has("_EastA_51")], [0, false])
		eq("B-N1", tag + "the fight", await seal(1) or await seal(-1), true)
		await frames(100)
		eq("B-N1", tag + "left in the middle of the fight, the room is as it was", [await to_carock(), the_boss() != null, items()], [true, true, []])
		eq("B-N1", tag + "the fight again", await seal(1) or await seal(-1), true)
		var got := await carock_dies()
		eq("B-N1", tag + "nothing falls before his end", got[3], 0)
		if not eq("B-N1", tag + "at his end one item falls", got[0].size(), 1):
			continue
		var it: ItemPickup = got[0][0]
		eq("B-N1", tag + "the Pendant, 4 left of his middle and 16 over it", [it.obj_name, it.ver, it.position], ["ItmAC", 1, Vector2(got[1] - 4, got[2] - 16)])
		eq("B-N1", tag + "with the room's key, a drop, standing in the air", [it.scene_key, it.spawn_i, it.is_drop, it.fall().vspd], ["_EastA_51", 2, true, 0])
		eq("B-N1", tag + "it has a place in the list of its kind", GameObj.dl_gob2[place(it)], it)
		await wait(func() -> bool: return it.fall().at_rest(), 300)
		eq("B-N1", tag + "it lies on the floor of the arena", [it.position.y, m.world.solid_at(512, 415) != 0, m.world.solid_at(512, 416) != 0], [400.0, false, true])
		if hard == 0:                                    # he is beaten and it stays behind: the boss does not come again, it does
			enter(m, "_EastA_51")
			await ready_to_act()
			eq("B-N1", tag + "the next visit: no boss, and the item in its own place", [the_boss(), items().map(func(n: ItemPickup) -> Array: return [n.obj_name, n.position.x, n.spawn_i])],
				[null, [["ItmAC", 508.0, 2]]])
		m.player.xl = 504
		m.player.yt = 384
		m.player.position = Vector2(504, 384)
		await wait(func() -> bool: return Player.items & bit != 0, 120)
		eq("B-N1", tag + "Link takes it, and that is saved", [Player.items & bit, SaveGame.is_consumed("_EastA_51", 2)], [bit, true])
		enter(m, "_EastA_51")
		await ready_to_act()
		eq("B-N1", tag + "it never comes a second time", items(), [])
		eq("B-N1", tag + "Carock again (a new game of the area), nothing in his room", await to_carock(0), true)
		eq("B-N1", tag + "the fight without an item", await seal(1) or await seal(-1), true)
		eq("B-N1", tag + "then nothing falls", (await carock_dies())[0], [])
	HardMode.forced = 0
	# go_spawn_priorities.gml:45: an item Link has already is not made, so Carock finds none
	SaveGame.quests.clear()
	SaveGame.consumed.clear()
	Player.items = 65535
	eq("B-N1", "Link has the Pendant: nobody sees one", await to_carock(), true)
	eq("B-N1", "Link has the Pendant: the fight", await seal(1) or await seal(-1), true)
	eq("B-N1", "Link has the Pendant: none falls", (await carock_dies())[0], [])
	# "whatever rando puts here" (ZALiA-src, GameObjectB_step.gml): a key of palace 3 keeps its id and counts for palace 3
	SaveGame.quests.clear()
	SaveGame.consumed.clear()
	Player.items = 4095
	RandoData.overlay = {"test": 1}
	RandoData.spawn_item_override = {"_EastA_51_PRIO01": "_KEY0302"}
	eq("B-N1", "a shuffled key: nobody sees it", await to_carock(), true)
	eq("B-N1", "a shuffled key: the fight", await seal(1) or await seal(-1), true)
	var fell: Array = (await carock_dies())[0]
	eq("B-N1", "a shuffled key falls, with its id", fell.map(func(n: ItemPickup) -> Array: return [n.obj_name, n.rando_item_id, n.spawn_i, n.key_number()]), [["ItmD0", "_KEY0302", 2, _digit()]])
	if fell.size() == 1:
		var before: int = Player.keys_acquired_by_dungeon.get(3, 0)
		m.player.xl = 504
		m.player.yt = 384
		await wait(func() -> bool: return not is_instance_valid(fell[0]) or fell[0].fall().at_rest(), 300)
		(fell[0] as ItemPickup).pay_out()
		eq("B-N1", "it is a key of palace 3", int(Player.keys_acquired_by_dungeon.get(3, 0)) - before, 1)
	RandoData.spawn_item_override = {"_EastA_51_PRIO01": "_RFAIRY"}
	Player.items &= ~256
	SaveGame.quests.clear()
	eq("B-N1", "a shuffled fairy: nobody sees it", await to_carock(), true)
	eq("B-N1", "a shuffled fairy: the fight", await seal(1) or await seal(-1), true)
	fell = (await carock_dies())[0]
	# Item_init_2.gml:14-18: over the floor (416): 16 and half its height above it
	eq("B-N1", "a shuffled fairy hovers over the floor", fell.map(func(n: ItemPickup) -> Array: return [n.obj_name, n.fall(), n.position.y]), [["ItmA8", null, 416.0 - 16 - 16]])
	RandoData.overlay = {}
	RandoData.spawn_item_override = {}
	# version 1 (palace 4) takes nothing (Carock_init2.gml:2)
	var one := BossCarock.new()
	one.configure_ver(1)
	one.place_px(496, 100)
	await go("_PalcD_D")
	var jar := ItemPickup.make("ItmE0", 1)
	jar.add_to_group("spawned")
	m.add_child(jar)
	m.add_child(one)
	eq("B-N1", "version 1 takes no item", is_instance_valid(jar) and not jar.is_queued_for_deletion(), true)
	one.free()
	jar.free()
	# and the item may stand before him in the list of an adventure's room
	var two := BossCarock.new()
	two.configure_ver(2)
	jar = ItemPickup.make("ItmE0", 1)
	m.add_child(jar)
	m.add_child(two)
	eq("B-N1", "version 2 takes one that is there before him at once", jar.is_queued_for_deletion() and not jar.visible, true)
	two.free()
	Player.items = 4095


## Rooms an adventure can have: his row and items of every kind, some before him in the list. GM makes all the items first, but none
## that Link has (go_spawn_priorities.gml:11-57, :45), and Carock takes the first of them. A kind with a bit of its own Link has or
## has not; a doll, a key, a bag, a jar, a piece of a container has an id for its row (data_spawn.gml:48-127): what is there is not taken.
func carocks_rooms() -> void:
	var spawns: Dictionary = m.spawn_db.tiles["EastA_077"]
	var own: Array = spawns.spawns
	var he: Dictionary = own[0]
	var row := func(o: String, x := 508, v := 1) -> Dictionary:
		return {"obj": o, "id": 1, "ver": v, "x": x, "y": 256, "trigger": "PRIO"}
	SaveGame.quest_num = 1
	SaveGame.start_dolls = 0
	# [what, cid, rows, the rows of the items that lie there in the first pictures, what falls: object and row]
	var rooms := [["a doll", "H-01", [he, row.call("ItmG0")], [], ["ItmG0", 2]],
		["a doll before him", "H-01", [row.call("ItmG0"), he], [], ["ItmG0", 1]],
		["a heart piece", "H-01", [he, row.call("ItmB0")], [], ["ItmB0", 2]],
		["a magic piece", "H-01", [he, row.call("ItmB1")], [], ["ItmB1", 2]],
		["a key", "H-01", [he, row.call("ItmD0")], [], ["ItmD0", 2]],
		["a bag", "H-01", [he, row.call("ItmF0", 508, 4)], [], ["ItmF0", 2]],
		["a full jar", "H-01", [he, row.call("ItmE0", 508, 1)], [], ["ItmE0", 2]],
		["a small jar", "H-01", [he, row.call("ItmE0", 508, 2)], [], ["ItmE0", 2]],
		["the fairy", "H-01", [he, row.call("ItmA8")], [], ["ItmA8", 2]],
		["the Pendant and a key", "H-03", [he, row.call("ItmAC"), row.call("ItmD0", 600)], [3], ["ItmAC", 2]],
		["the Candle, which Link has, and a key", "H-03", [he, row.call("ItmA0"), row.call("ItmD0", 600)], [], ["ItmD0", 3]],
		["the Candle before him, a key behind", "H-03", [row.call("ItmA0"), he, row.call("ItmD0", 600)], [], ["ItmD0", 3]],
		["the Candle and the Glove, then a doll", "H-03", [row.call("ItmA0"), row.call("ItmA1", 600), he, row.call("ItmG0")], [], ["ItmG0", 4]],
		["the Candle and the Glove alone", "H-03", [he, row.call("ItmA0"), row.call("ItmA1", 600)], [], []]]
	for c: Array in rooms:
		var tag := "Carock 2 with %s: " % c[0]
		SaveGame.quests.clear()
		SaveGame.consumed.clear()
		SaveGame.dolls = 0
		Player.items = 15                                # the Candle, the Glove, the Raft, the Boots
		Player.cont_pieces_hp = 12
		Player.cont_pieces_mp = 12
		spawns.spawns = c[2]
		await to_carock()
		eq(c[1], tag + "what lies there", items().map(func(n: ItemPickup) -> int: return n.spawn_i), c[3])
		var fell: Array = (await carock_dies())[0].filter(func(n: ItemPickup) -> bool: return n.is_drop)
		eq(c[1], tag + "what falls", fell.map(func(n: ItemPickup) -> Array: return [n.obj_name, n.spawn_i]), [c[4]] if not c[4].is_empty() else [])
		if fell.size() != 1 or not c[4][0] in ["ItmG0", "ItmB0", "ItmB1"]:
			continue
		for i in 300:                                    # Link takes it, and it is his for good
			if not is_instance_valid(fell[0]) or fell[0].collected:
				break
			m.player.xl = int(fell[0].position.x) - 4
			await frames(1)
		var have: int = {"ItmG0": SaveGame.dolls, "ItmB0": Player.cont_pieces_hp - 12, "ItmB1": Player.cont_pieces_mp - 12}[c[4][0]]
		eq(c[1], tag + "Link takes it, once", [have, SaveGame.is_consumed("_EastA_51", c[4][1])], [1, true])
		SaveGame.quests.clear()
		await to_carock()
		eq(c[1], tag + "the next Carock has none", [the_boss() != null, items(), (await carock_dies())[0]], [true, [], []])
	spawns.spawns = own
	SaveGame.dolls = 0
	Player.items = 4095


func _digit() -> String:
	return "3" if SaveGame.setting("_Randomize_Key_Locations") else ""


## RebonackA_update.gml:16-20: until the view stands over the arena he only sways, his script ends before GOB_update_2, which is the
## one that takes an enemy of the _PRXM rows away far from Link (GOB_update_2b.gml). :73 asks for !ocs, so not in the fight either.
func rebonack_waits() -> void:
	for room in ["_PalcF_11", "_PalcF_8"]:
		SaveGame.quests.clear()
		SaveGame.consumed.clear()
		Player.items = 4095
		Player.debug_invincible = true
		m._area_dead.clear()
		await go(room)
		hold(KEY_RIGHT)
		await wait(func() -> bool: return the_boss() != null, 400)
		let_go()
		var b := the_boss()
		if not eq("B-N3", room + ": he has come with the view", b != null and b.director.st == BossDirector.St.WAITING, true):
			continue
		var gates: Array = GameObj.dl_gob2.filter(func(n: Variant) -> bool: return n is ArenaGate)
		b.hspd = 0
		m.player.xl = 40
		GmView.snap(48, m.player.yt + 16)
		# _PalcF_8 is too small for it, there he only has to stay as he did (x < view - 352 or x > view + 255 + 352)
		eq("B-N3", room + ": so far away an enemy would go", m.gob_far_despawn_due(b.xl + 16, b.yt + 16, 32, 32, 0), room == "_PalcF_11")
		await frames(200)
		eq("B-N3", room + ": Link is back at the way in, he stays", [is_instance_valid(b), the_boss() == b], [true, true])
		eq("B-N3", room + ": his gates too", [gates.size(), gates.all(func(n: Variant) -> bool: return is_instance_valid(n) and GameObj.dl_gob2.has(n))], [2, true])
		eq("B-N3", room + ": and he fights", await seal(1) or await seal(-1), true)
		eq("B-N3", room + ": it is he", the_boss() == b, true)


func run() -> void:
	await boot()
	make_file(1)
	await title_to_select()
	await play_slot(1)
	var a := OS.get_cmdline_user_args()
	if a.is_empty() or "drops" in a:
		await drops_over_helmethead()
	if "drops" in a:
		return
	if a.is_empty() or "places" in a:
		await places_of_the_gates()
	if "places" in a:
		return
	if a.is_empty() or "pendant" in a:
		await pendant()
	if a.is_empty() or "rooms" in a:
		await carocks_rooms()
	if a.is_empty() or "waits" in a:
		await rebonack_waits()
	if "pendant" in a or "rooms" in a or "waits" in a:
		return
	for r in (a[0].split(",") if a.size() else ROOMS):
		for c in [[6, "quit", false], [90, "death", false], [40, "quit", true], [200, "death", true]]:
			Player.debug_invincible = true
			SaveGame.quests.clear()
			Player.items = 4095
			Player.crystals = 127                             # Thunderbird stands behind the barrier
			Player.xp = 0
			Player.xp_pending = 0
			Player.lives = 1
			await go(r)
			var ok := await seal(1)
			if r in NO_SEAL and the_boss() != null and menu() == 0:
				ok = true
			if not ok:
				await go(r)
				ok = await seal(-1)
			var tag := "%s %s+%d %s" % [r, "explodes" if c[2] else "sealed", c[0], c[1]]
			if not ok:
				note("NOT SEALED %s" % tag)
				break
			if c[2]:
				var b := the_boss()
				await wait(func(): return not is_instance_valid(b) or b.director.st == 3, 300)
				if is_instance_valid(b):
					b.director.start_death()
			await frames(c[0])
			if m.player == null or menu() != 0:
				note("he left by himself %s gui %d" % [tag, menu()])
				m._menus.drop_menu()
				continue
			var out := false
			if c[1] == "quit":
				out = await quit_box_yes()
			else:
				Player.debug_invincible = false
				m.player.is_dead = true
				m.player.stun_timer = 0
				out = await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 600)
			if not eq("CUT", tag + ": leaves", out, true):
				continue
			Player.xp_pending = 0
			Player.xp = 0
			await answer(0)
			await wait(func(): return menu() == 0, 900)
			eq("CUT", tag + ": he acts", await ready_to_act(700), true)
			eq("CUT", tag + ": music", [m._music_theme, m.music_player.playing, m._music_held], [m._room_theme(), true, false])
			eq("CUT", tag + ": the view is free", [m._vlb_x, m._vlb_gated, m._vlb_catchup, m.cutscene_cam_x, m.cutscene_active, GmView.view_lock & ~GmView.view_lock_rm],
				[-1, false, false, -1.0, false, 0])
			eq("CUT", tag + ": Link is to be seen", m.player.visible, true)
	eq("CUT", "script errors", errs.take(), [])
