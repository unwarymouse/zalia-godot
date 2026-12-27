extends "base.gd"
## Hard: the guards of the items of palaces 1 to 5. The numbers are those of the user's order (table of part d), the
## places those of data/spawns.json. Every room is built by main itself; Link's part is played by a few simple rules.

## room: [script, hp, strength, xp, item, its row, x of the door (0 = none), its row, his chamber (left, right), x where Link comes in]
var G := {
	"_PalcA_8": [BossGooma, 16, 2, 50, "ItmA0", 8, 288, 5, 320, 896, 992],
	"_PalcB_6": [BossHorsehead, 24, 3, 100, "ItmA1", 9, 288, 4, 320, 896, 992],
	"_PalcC_12": [BossHelmethead, 36, 3, 150, "ItmA2", 4, 0, 0, 320, 1024, 992],
	"_PalcD_10": [BossRebonack, 12, 4, 200, "ItmA3", 9, 712, 5, 0, 712, 16],
	"_PalcE_1A": [BossCarock, 8, 3, 250, "ItmA4", 8, 288, 4, 320, 576, 992],
}
## Who stands with him, [kind, version, x, y, health]: the user's order after playing, 2026-12-25
const WITH := {
	"_PalcA_8": [["StalA", 1, 560, 88, 8], ["IrKnA", 1, 800, 184, 16]],
	"_PalcB_6": [["StalA", 2, 560, 80, 12], ["StalA", 2, 800, 80, 12]],
	"_PalcC_12": [["IrKnA", 1, 608, 176, 16], ["IrKnA", 1, 816, 176, 16]],
}
const BIT := {"ItmA0": 1, "ItmA1": 2, "ItmA2": 4, "ItmA3": 8, "ItmA4": 16}
const MAGIC_KEY := 0x400000

var main: Node
var hurt := 0
var worst := 0
var clock := 0


func guard() -> GameObj:
	var g := in_group("item_guard")
	return g[0] if g.size() == 1 else null


func one(what: Callable) -> Node:
	for n in in_group("enemies"):
		if what.call(n):
			return n
	return null


func door() -> LockedDoor:
	return one(func(n: Node) -> bool: return n is LockedDoor)


func item(o: String) -> ItemPickup:
	return one(func(n: Node) -> bool: return n is ItemPickup and n.obj_name == o)


const MATE := 801                   # the rows of those who stand with a guard
const EXTRA := 900                  # the rows of HardExtras: a room without its guard gets more enemies as every room
var added := 0                      # so many of them the last there() saw


func fighters() -> Array:
	return in_group("enemies").filter(func(n: Node) -> bool: return n is GameObj and not n is LockedDoor and not n is Projectile and not n is EnemyFenser and not n is StabStatue)


## `n` steps; what he loses is noted and given back, so that the fight goes on
func play(n: int, held := Callable(), watch := Callable()) -> void:
	for i in n:
		clock += 1
		step(main, 1, held.call(clock) if held.is_valid() else 0)
		if Player.hp < Player.HP_MAX:
			hurt += 1
			worst = maxi(worst, Player.HP_MAX - Player.hp)
			Player.hp = Player.HP_MAX
		if watch.is_valid():
			watch.call()
		if i & 7 == 7:
			await process_frame


func put(x: int, y: int) -> void:
	var p: Player = main.player
	p.xl = x
	p.yt = y
	p.hspd = 0
	p.vspd = 0
	p.control1_timer = 0
	p.stun_timer = 0
	p.position = Vector2(x, y)
	GmView.snap(x + 8, y + 16)
	p.update_hitboxes()


func fresh() -> void:
	SaveGame.consumed.clear()
	SaveGame.file_settings.clear()
	Player.items = 0
	Player.keys_by_dungeon.clear()
	Player.spells_active = 0
	Player.xp = 0
	Player.xp_pending = 0
	Player.atk_level = 1
	Player.level_lif = 1
	Player.level_mag = 1
	Player.debug_invincible = false


## Most parts look at the guard, his door and his item: `alone` sends those with him away. They have a part of their own.
func into(room: String, alone := true, way := "") -> void:
	Player.xp_next = 9000                          # no level-up menu in between
	Player.HP_MAX = 255                            # he lives through a blow of 96
	Player.hp = Player.HP_MAX
	enter(main, room, way, true)
	settle(main)
	if alone:
		send_away()
	await process_frame


func is_mate(i: int) -> bool:
	return i >= MATE and i < EXTRA


func mates() -> Array:
	return in_group("enemies").filter(func(n: Node) -> bool: return n is GameObj and is_mate(n.spawn_idx) and n.dstate == GameObj.DState.NORMAL)


func send_away() -> void:
	main._prxm_pending.assign(main._prxm_pending.filter(func(e: Dictionary) -> bool: return not is_mate(int(e.get("pi", 0)))))
	for k in main._prxm_alive.keys():
		var n: Variant = main._prxm_alive[k][1]
		if is_instance_valid(n) and is_mate(n.spawn_idx):
			main._prxm_alive.erase(k)
			n.free()


## What the room has, [kind, version, x, y], waiting ones too
func there() -> Array:
	var o: Array = []
	added = 0
	for n in in_group("spawned"):
		if n.has_meta("dbg_spawn"):
			var d: Dictionary = n.get_meta("dbg_spawn")
			if n is GameObj and n.spawn_idx >= EXTRA:
				added += 1
				continue
			o.append([d.obj, d.ver, d.x, d.y])
	for e in main._prxm_pending:
		if int(e.s.get("_pi", 0)) >= EXTRA:
			added += 1
			continue
		o.append([str(e.s.obj), int(e.s.ver), int(e.s.x), int(e.s.y)])
	o.sort()
	return o


func table(room: String) -> Array:
	var o: Array = []
	for r in rows_of(main, room):
		if main.spawn_quest_ok(r):
			o.append([str(r.obj), int(r.ver), int(r.x), int(r.y)])
	o.sort()
	return o


func in_wall(g: GameObj) -> bool:
	var w := 48 if g is BossRebonack else GameObj.gm_dims(g).x
	for y in range(g.yt, g.yt + GameObj.gm_dims(g).y, 8):
		for x in range(g.xl, g.xl + w, 8):
			if g.solid[(y >> 3) * g.solid_w + (x >> 3)] & 1:
				return true
	return false


# ------------------------------------------------------------------ Link's rules
## Goes for him and strikes: from the ground high and low by turns, or coming down from a jump, over the shield
func attack(g: Variant, jump: bool) -> Callable:
	return func(i: int) -> int:
		if not is_instance_valid(g) or g.dstate != GameObj.DState.NORMAL:
			return 0
		var p: Player = main.player
		var dx: int = g.xl + (GameObj.gm_dims(g).x >> 1) - p.xl - 8
		var to := GameInput.R if dx > 0 else GameInput.L
		var h := 0
		if absi(dx) > 28 or p.x_scale != (1 if dx > 0 else -1):
			h |= to
		if absi(dx) < 34 and not jump:
			h = (h | GameInput.D if i & 32 else h) | (GameInput.B if i % 8 < 2 else 0)
		elif absi(dx) < 60 and jump:
			if p.ogr == 0:
				h |= GameInput.A if i & 1 else 0
			elif p.vspd >= 128:
				h |= GameInput.A
			elif p.yt > g.yt - 44:
				h |= GameInput.B if i & 1 else 0
		return h


## Before Carock: turned to him, the shield where the wave comes
func reflect(g: Variant) -> Callable:
	return func(_i: int) -> int:
		Player.spells_active |= 32
		if not is_instance_valid(g) or g.dstate != GameObj.DState.NORMAL:
			return 0
		var p: Player = main.player
		for w in in_group("goc"):
			if w is Projectile and w.kind == "soundwave" and not w.reflected and w.yt + 4 > p.yt + 16:
				return GameInput.D
		var to: int = 1 if g.xl + 16 > p.xl + 8 else -1
		return 0 if p.x_scale == to else (GameInput.R if to > 0 else GameInput.L)


# ------------------------------------------------------------------ the parts
func run() -> void:
	main = boot_main()
	var db := JSON.stringify(main.spawn_db.tiles) + JSON.stringify(main.spawn_db.rooms)
	for room: String in G:
		note("---------------- " + room)
		await normal(room)
		await stands_there(room)
		await with_him(room)
		await locked(room)
		await fight(room)
		await afterwards(room)
		await nobody(room)
	await beam()
	await shuffled()
	await door_numbers()
	await door_last()
	await door_of_a_moved_scene()
	eq("GUARD", "the table of the game's rows is as it was", JSON.stringify(main.spawn_db.tiles) + JSON.stringify(main.spawn_db.rooms) == db, true)
	HardMode.forced = -1


func normal(room: String) -> void:
	HardMode.forced = 0
	fresh()
	await into(room)
	eq("NORMAL", room + ": the rows of the table and nobody else", [there(), guard()], [table(room), null])
	if G[room][6] != 0:
		eq("NORMAL", room + ": the door has no guard", door().guard_room, "")
	HardMode.forced = 1


func stands_there(room: String) -> void:
	var w: Array = G[room]
	fresh()
	await into(room)
	var g := guard()
	if not eq("GUARD", room + ": he is there alone", [g != null, fighters().size(), is_instance_of(g, w[0])], [true, 1, true]):
		return
	eq("GUARD", room + ": health, strength", [g.max_hp, g.cur_hp, g.attack_level], [w[1], w[1], w[2]])
	eq("GUARD", room + ": experience", g.xp_award, 0 if g is BossRebonack else w[3])      # the horse pays nothing
	eq("GUARD", room + ": no boss", [in_group("boss").size(), in_group("gates").size()], [0, 0])
	eq("GUARD", room + ": there is light to see him by", main.rm_brightness, 2)
	eq("GUARD", room + ": THUNDER and ENIGMA", [g.react_thunder, g.react_spell], [0, 0])
	var other := table(room).filter(func(r: Array) -> bool: return not GameObj.GOB1_OBJS.has(r[0]) and r[0] != "SpDrA")
	eq("GUARD", room + ": torches, jars, door and item are left", there().filter(func(r: Array) -> bool: return not GameObj.GOB1_OBJS.has(r[0])), other)
	for x in main.spawn_db.rooms[room].exits:      # by whatever way he comes in
		enter(main, room, x.name, true)
		var far := absi(guard().xl - main.player.xl)
		eq("GUARD", "%s: by %s he comes in at least 128 px from the guard" % [room, x.name], far >= 128 + 16, true)
		for r: Array in WITH.get(room, []):
			eq("WITH", "%s: by %s he comes in at least 128 px from %s at %d" % [room, x.name, r[0], r[2]], absi(r[2] - main.player.xl) >= 128 + 16, true)
		settle(main)
		send_away()
		await process_frame
	g = guard()
	var x0 := g.xl
	var moved := [0]
	await play(400, Callable(), func() -> void: moved[0] = maxi(moved[0], absi(g.xl - x0)))
	eq("GUARD", room + ": he moves; no pin, Link is free, the room's music", [moved[0] > 8, main._vlb_x, main.player.pc_lock, main._music_theme, in_group("gates").size()],
		[true, -1, false, main._room_theme(), 0])


## Those who stand with him: ordinary enemies. They have nothing to do with the door.
func with_him(room: String) -> void:
	var w: Array = G[room]
	fresh()
	# from the side of the way to his item; past those at the other door of palace 3 the view would be put, not walk
	var way: Array = main.spawn_db.rooms[room].exits.filter(func(x: Dictionary) -> bool: return absi(int(x.spawn_x) * 8 - w[10]) < 32)
	await into(room, false, str(way[0].name) if not way.is_empty() else "")
	var want: Array = WITH.get(room, []).map(func(r: Array) -> Array: return r.slice(0, 4))
	want.sort()
	eq("WITH", room + ": who stands with him", there().filter(func(r: Array) -> bool: return r[0] in ["StalA", "IrKnA"]), want)
	if want.is_empty():
		return
	put(660, 150)                       # the view over all of the chamber
	var left := [9999]
	var right := [0]
	await play(900, func(i: int) -> int: return [GameInput.R, GameInput.L][(i / 60) & 1], func() -> void:
		for e in mates():
			left[0] = mini(left[0], e.xl)
			right[0] = maxi(right[0], e.xl + 16))
	var health: Array = WITH[room].map(func(r: Array) -> Array: return ["%s%02d" % [r[0], r[1]], r[4]])
	var there_ := mates().map(func(e: GameObj) -> Array: return [e.combat_objver, e.max_hp])
	health.sort()
	there_.sort()
	eq("WITH", room + ": both are there, with the health of their kind", there_, health)
	eq("WITH", room + ": on their feet, in the chamber", [mates().all(func(e: GameObj) -> bool: return e.yt + 32 == ItemGuard.ROOMS[room].floor or e.vspd != 0), left[0] >= w[8], right[0] <= w[9] + 64], [true, true, true])
	note("%s: those with him were at x %d..%d" % [room, left[0], right[0]])
	var one_: GameObj = mates()[0]
	Player.xp = 0
	Player.xp_pending = 0
	var due := (one_.xp_award + 1) >> 1
	one_._drop_type = ""
	GameObj.kill_count1 = 0
	GameObj.kill_count2 = 0
	one_.damage_gob(255, null, one_.xl)
	one_.die_start()
	await play(200)
	eq("WITH", room + ": killed, it pays half; the guard still holds the door", [mates().size(), Player.xp + Player.xp_pending, holds(room)], [1, due, true])
	var g := guard()
	g.damage_gob(255, null, g.xl)
	if g.dstate == GameObj.DState.NORMAL:
		g.die_start()
	await play(200)
	eq("WITH", room + ": he is dead, the door is free, though one of them lives", [guard(), holds(room), mates().size()], [null, false, 1])


## Keys, the all-key and hands: nothing helps
func locked(room: String) -> void:
	var w: Array = G[room]
	fresh()
	Player.debug_invincible = true
	await into(room)
	var g := guard()
	var it := item(w[4])
	eq("LOCK", room + ": the item is there", it != null, true)
	put(int(it.position.x) - 4, int(it.position.y) - 16)
	await play(60, func(_i: int) -> int:
		main.player.xl = int(it.position.x) - 4
		return 0)
	eq("LOCK", room + ": it cannot be taken", [Player.items, SaveGame.is_consumed(room, w[5]), is_instance_valid(it) and not it.collected], [0, false, true])
	if w[6] == 0:
		return
	var d := door()
	var out: int = 1 if w[10] > w[6] else -1
	Player.keys_by_dungeon[Player.current_dungeon] = 3
	for magic in [0, MAGIC_KEY]:
		Player.items = magic
		for cucco in [false, true]:
			Player.spells_active = 8 if cucco else 0
			for edge in [0, 8 * out]:                # in the middle of the door, and at its side
				await play(3)                          # he changes his size out in the room
				put(d.xl - 4 + edge - out, d.yt + (32 if cucco else 16))
				var flashed := [0]
				await play(60, Callable(), func() -> void: flashed[0] += int(guard().has_meta("pal_flash")))
				eq("LOCK", "%s: refused, all-key %s, cucco %s, %d" % [room, magic != 0, cucco, edge],
					[d.opened, d.counter, Player.key_count(), (main.player.xl + 8 - d.xl - 4) * out > 0, SaveGame.is_consumed(room, w[7])], [false, 0, 3, true, false])
				eq("LOCK", "%s: the guard flashed for 16 frames, all-key %s, cucco %s, %d" % [room, magic != 0, cucco, edge], flashed[0], 16)
			await play(200, func(_i: int) -> int: return GameInput.L if out > 0 else GameInput.R)
			eq("LOCK", room + ": pushing does not help", (main.player.xl + 8 - d.xl - 4) * out > 0, true)
	Player.spells_active = 0
	Player.items = 0
	Player.debug_invincible = false
	# leaving makes him whole again, and so does the file
	g = guard()
	g.cur_hp -= 3
	SaveGame.current_slot = 1
	SaveGame.register_slot(1, "HERO    ", 1, {}, {1: 5, 2: 6})
	SaveGame.save(main.spawn_db.rooms[room].tile)
	SaveGame.load_save()
	await into(room)
	eq("LOCK", room + ": whole again", [guard().cur_hp, door().opened], [w[1], false])


## 1,500 frames at least, then he is killed by blows, or waves, of Link's own
func fight(room: String) -> void:
	var w: Array = G[room]
	fresh()
	await into(room)
	Player.atk_level = 1 + G.keys().find(room)     # about as strong as he is by then
	hurt = 0
	worst = 0
	var bad := {}
	var seen := [9999, 0]
	var most := [0]
	var shots := {}
	var start: Variant = guard()
	var watch := func() -> void:
		for g in in_group("item_guard"):
			if g.dstate != GameObj.DState.NORMAL:
				continue
			var wide := 48 if g is BossRebonack else GameObj.gm_dims(g).x
			seen[0] = mini(seen[0], g.xl)
			seen[1] = maxi(seen[1], g.xl + wide)
			if g.xl < w[8] or g.xl + wide > w[9]:
				bad["outside"] = g.xl
			if in_wall(g):
				bad["wall"] = [g.xl, g.yt]
			if absi(g.xl + (wide >> 1) - w[10]) < 100:
				bad["at the entry"] = g.xl
		most[0] = maxi(most[0], in_group("enemies").filter(func(n: Node) -> bool: return n is EnemyFenser and n.dstate == 0).size())
		for p in in_group("goc"):
			if p is Projectile and is_instance_valid(p.owner_go):
				shots["%s of %s" % [p.kind, "a head" if p.owner_go is EnemyFenser else "himself"]] = p.attack_level
	# Link stands about, in the way and at a distance, and never strikes
	put([600, 600, 600, 300, 520][G.keys().find(room)], 160)
	await play(1500, func(i: int) -> int: return [0, GameInput.R, 0, GameInput.L][(i / 90) & 3], watch)
	eq("FIGHT", room + ": 1500 frames, he keeps to his place", [bad, guard() == start], [{}, true])
	eq("FIGHT", room + ": he hurts Link", hurt > 0, true)
	note("%s: x %d..%d, %d blows on Link, the worst %d" % [room, seen[0], seen[1], hurt, worst])
	eq("FIGHT", room + ": no blow is stronger than his strength", worst <= CombatData.enemy_damage(4 if start is BossRebonack else w[2], 1), true)
	var frames := 0
	var pops := 0
	var horse: Variant = start if start is BossRebonack else null
	if horse != null:                              # down from the horse: one blow, real, when it is weak
		horse.cur_hp = 6
		for i in 1500:
			if horse.dismounted:
				break
			if horse.turn_timer == 0 and i % 40 == 0:
				put(horse.xl + (34 if horse.facing < 0 else -18), horse.yt - 10)
				main.player.x_scale = -1 if horse.facing < 0 else 1
			await play(1, func(_i: int) -> int: return GameInput.B if i % 8 < 2 else 0, watch)
		eq("FIGHT", room + ": he gets off at less than half", [horse.dismounted, guard() is RebonackKnight], [true, true])
		await play(2)
		eq("FIGHT", room + ": the knight: health, strength, experience", [guard().max_hp, guard().attack_level, guard().xp_award], [40, 1, 200])
		await play(700, Callable(), watch)
		eq("FIGHT", room + ": the knight is no boss either", in_group("boss").size(), 0)
		eq("FIGHT", room + ": the horse is gone, the knight not", [is_instance_valid(horse) and horse.horse_parked, guard() is RebonackKnight, holds(room)], [true, true, true])
	while guard() != null and holds(room) and frames < 6000:
		var g := guard()
		if g is BossCarock:
			if absi(g.xl + 16 - main.player.xl - 8) > 90 and frames % 60 == 0:
				put(clampi(g.xl + 60, 330, 560), 176)
			await play(20, reflect(g), watch)
		else:
			await play(20, attack(g, g is BossHorsehead or g is BossHelmethead), watch)
			if g is BossHelmethead:
				pops = maxi(pops, g.heads_popped)
		frames += 20
	note("%s: killed after %d frames by Link's rules; shots %s; x %d..%d" % [room, frames, shots, seen[0], seen[1]])
	eq("FIGHT", room + ": Link has beaten him", holds(room), false)
	eq("FIGHT", room + ": all the time in his place", bad, {})
	if w[0] == BossHelmethead:
		eq("FIGHT", room + ": two helmets, two heads", [pops, most[0]], [2, 2])
		eq("FIGHT", room + ": strength of the bullets", shots, {"bullet1 of himself": 2, "bullet1 of a head": 1})
	if w[0] == BossCarock:
		eq("FIGHT", room + ": strength of the waves", shots.values().all(func(v: int) -> bool: return v == 3), true)


func holds(room: String) -> bool:
	return ItemGuard.holds(room)


## He has just been struck dead
func afterwards(room: String) -> void:
	var w: Array = G[room]
	if holds(room):
		return
	Player.spells_active = 0
	Player.xp = 0
	Player.xp_pending = 0
	var explosions := in_group("enemies").filter(func(n: Node) -> bool: return n is Projectile and n.kind == "bossexplosion").size()
	await play(37 + 32 + 260)
	eq("DEAD", room + ": gone, as an enemy goes", [in_group("item_guard").size(), fighters().size(), explosions, main.player.pc_lock], [0, 0, 0, false])
	eq("DEAD", room + ": no head is left", one(func(n: Node) -> bool: return n is EnemyFenser), null)
	eq("DEAD", room + ": half the experience", Player.xp + Player.xp_pending, (w[3] + 1) / 2)
	eq("DEAD", room + ": the music goes on", main._music_theme, main._room_theme())
	var d := door()
	if w[6] != 0:
		eq("DEAD", room + ": the door does not open by itself", [d.opened, d.counter], [false, 0])
		var out: int = 1 if w[10] > w[6] else -1
		Player.keys_by_dungeon.clear()
		put(d.xl - 4 + 8 * out, d.yt + 16)
		await play(10)
		eq("DEAD", room + ": without a key it stays shut", d.counter, 0)
		Player.keys_by_dungeon[Player.current_dungeon] = 2
		put(d.xl - 4 + 8 * out, d.yt + 16)
		await play(40)
		eq("DEAD", room + ": a key opens it", [not is_instance_valid(d) or d.opened, Player.key_count(), SaveGame.is_consumed(room, w[7])], [true, 1, true])
	# saved and loaded, he stays dead and the item is free
	SaveGame.current_slot = 1
	SaveGame.register_slot(1, "HERO    ", 1, {}, {1: 5, 2: 6})
	SaveGame.save(main.spawn_db.rooms[room].tile)
	SaveGame.consumed = {}
	SaveGame.load_save()
	eq("DEAD", room + ": the file knows it", holds(room), false)
	await into(room)
	eq("DEAD", room + ": on coming back the room of the original, without the open door",
		there(), table(room).filter(func(r: Array) -> bool: return w[6] == 0 or r[0] != "LoDoA"))
	eq("DEAD", room + ": no guard, no lock", [guard(), item(w[4]).guard_room], [null, ""])
	Player.items = 0
	var it := item(w[4])
	put(int(it.position.x) - 4, int(it.position.y) - 16)
	await play(20)
	eq("DEAD", room + ": the item can be taken", [Player.items & BIT[w[4]], SaveGame.is_consumed(room, w[5])], [BIT[w[4]], true])
	await play(200)


## The knight's own beam, sent back, kills him outside his step: he dies as a guard there too
func beam() -> void:
	var room := "_PalcD_10"
	fresh()
	await into(room)
	guard().cur_hp = 5
	await play(3)
	var k := guard()
	k.cur_hp = 1
	var shot := Projectile.make("swordbeam_e", k.xl, k.yt, 1, 1024)
	shot._damage_gob_proj(k, 9, main.player)
	shot.free()
	eq("BEAM", "the knight is dead and the door free", [k.dstate != GameObj.DState.NORMAL, holds(room)], [true, false])
	await play(37 + 32 + 260)
	eq("BEAM", "he is gone, for half the experience", [in_group("item_guard").size(), Player.xp + Player.xp_pending], [0, 100])


## A file of Normal that goes on in Hard: item taken, or door open: no guard
func nobody(room: String) -> void:
	var w: Array = G[room]
	for row in [w[5], w[7]]:
		if row == 0:
			continue
		fresh()
		SaveGame.mark_consumed(room, row)
		await into(room)
		eq("NOBODY", "%s: row %d is gone: no guard" % [room, row], [guard(), there()],
			[null, table(room).filter(func(r: Array) -> bool: return r[0] != ("LoDoA" if row == w[7] else w[4]))])


func all_doors() -> Array:
	return in_group("enemies").filter(func(n: Node) -> bool: return n is LockedDoor and n.spawn_i >= 0)


## The number of an opened door in the file is its place in the table, counted from 1: for every door of the game, in
## both quests, Normal and Hard. A door that such a file has as opened is gone.
func door_numbers() -> void:
	var wrong := []
	var shut := []
	var n := 0
	for room: String in main.spawn_db.rooms:
		var want := []
		var rows := rows_of(main, room)
		for i in rows.size():
			if rows[i].obj == "LoDoA":
				want.append([room, i + 1])
		if want.is_empty():
			continue
		for quest in [1, 2]:
			for hard in [0, 1]:
				HardMode.forced = hard
				fresh()
				SaveGame.quest_num = quest
				enter(main, room, "", true)
				n += want.size()
				var got := all_doors().map(func(d: LockedDoor) -> Array: return [d.scene_key, d.spawn_i])
				if got != want:
					wrong.append([room, quest, hard, got])
				for w: Array in want:
					SaveGame.mark_consumed(w[0], w[1])
				enter(main, room, "", true)
				if not all_doors().is_empty():
					shut.append([room, quest, hard])
				await process_frame
	SaveGame.quest_num = 1
	HardMode.forced = 1
	eq("V03", "the doors have the numbers of the table (%d looked at)" % n, wrong, [])
	eq("V03", "a door that was opened before stays open", shut, [])


## An adventure with the key door behind the enemies in the list, and with four puzzles at its end
func door_last() -> void:
	var room := "_PalcA_8"
	var rows := rows_of(main, room)
	rows.append(rows.pop_at(4))                       # the door, now number 8
	for o in [["Challenge_SwitchB", 1], ["Challenge_BlockConfiguration", 2], ["Challenge_Secret01", 1], ["Challenge_PushableMatching1", 1]]:
		rows.append({"obj": o[0], "ver": o[1], "x": 440, "y": 160, "trigger": "CHALLENGE"})
	for hard in [0, 1]:
		HardMode.forced = hard
		fresh()
		Player.debug_invincible = true
		enter(main, room, "", true)
		var name_: String = ["Normal", "Hard"][hard]
		eq("V03", name_ + ", the door last: the guard is there in Hard", guard() != null, hard == 1)
		var puzzles := {}
		for p in in_group("enemies"):
			if p is ChallengeSwitch or p is ChallengeBlockConfig or p is ChallengeSecret or p is ChallengePushMatch:
				puzzles[p.get_script().get_global_name()] = p.spawn_i
		eq("V03", name_ + ": the puzzles have their numbers in the list", puzzles,
			{&"ChallengeSwitch": 9, &"ChallengeBlockConfig": 10, &"ChallengeSecret": 11, &"ChallengePushMatch": 12})
		settle(main)
		if hard:
			SaveGame.mark_consumed(room, ItemGuard.ROW)       # as his death does it (ItemGuard.died)
		Player.keys_by_dungeon[Player.current_dungeon] = 1
		await open_door()
		eq("V03", name_ + ": a key opens it, and its number is kept", [Player.key_count(), SaveGame.consumed], [0, {room: [ItemGuard.ROW, 8] if hard else [8]}])
		await into(room)
		var others := func(r: Array) -> bool: return r[0] != "LoDoA" and not r[0].begins_with("Challenge_")
		eq("V03", name_ + ": it is open on coming back, and nothing else is gone", [all_doors().size(), there().filter(others)], [0, table(room).filter(others)])
	Player.debug_invincible = false
	for i in 4:
		rows.pop_back()
	rows.insert(4, rows.pop_back())


func open_door() -> void:
	var d := all_doors()[0] as LockedDoor
	put(d.xl - 4 + 8, d.yt + 16)
	await play(40)


## The shuffle of scenes shows palace 1's item room in a room of palace 2. Its door comes with the scene, and so does
## its number: the original keeps it under the scene's name (dk_spawn, g_Room_Start_1c.gml:16-20, LockedDoor_update.gml:114).
func door_of_a_moved_scene() -> void:
	HardMode.forced = 0
	fresh()
	Player.debug_invincible = true
	SaveGame.file_settings["_Randomize_Scene"] = 1
	RandoData.overlay = {"_SceneRando_Scene_Randomized_PalcB_6": "_PalcA_8"}
	await into("_PalcB_6")
	var was := there()
	eq("V03", "moved scene: its door is there", all_doors().size(), 1)
	Player.keys_by_dungeon[Player.current_dungeon] = 1
	await open_door()
	eq("V03", "moved scene: opened under the scene's name and number", [Player.key_count(), SaveGame.consumed], [0, {"_PalcA_8": [5]}])
	await into("_PalcB_6")
	eq("V03", "moved scene: open on coming back, and nothing else is gone", [all_doors().size(), there()],
		[0, was.filter(func(r: Array) -> bool: return r[0] != "LoDoA")])
	RandoData.clear()
	fresh()
	HardMode.forced = 1


## Without a sure REFLECT Gooma stands in palace 5
func shuffled() -> void:
	for k in ["_Randomize_Spell_Locations", "_Randomize_Spell_Cost", "_Randomize_Item_Locations", "_Randomize_Dungeon_Locations"]:
		fresh()
		SaveGame.file_settings[k] = 1
		await into("_PalcE_1A")
		var g := guard()
		eq("SHUFFLE", k + ": Gooma, 72, 4", [g is BossGooma, g.max_hp, g.attack_level, g.xp_award], [true, 72, 4, 250])
	fresh()
	await into("_PalcB_6")
	var rows := rows_of(main, "_PalcB_6")
	var guarded := func() -> bool: return ItemGuard.change_rows(main, rows).any(func(r: Dictionary) -> bool: return r.has("guard"))
	eq("SHUFFLE", "his room with its own scene: a guard", guarded.call(), true)
	var counted := rows + [{"obj": "PushableRefresher", "ver": 1, "x": 0, "y": 0, "trigger": "PRIO", "target_i": 1}]
	eq("GUARD", "what counts the rows of the room keeps them all: no guard", ItemGuard.change_rows(main, counted), counted)
	SaveGame.file_settings["_Randomize_Scene"] = 1
	RandoData.overlay = {"_SceneRando_Scene_Randomized_PalcB_6": "_PalcA_8"}
	eq("SHUFFLE", "another scene in his room: no guard", [RandoData.scene_swap("_PalcB_6"), guarded.call()], ["_PalcA_8", false])
	RandoData.clear()
