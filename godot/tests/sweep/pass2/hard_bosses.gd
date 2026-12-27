extends "base.gd"
## OWN_ERRORS (script errors are checked at the end)
## HARD. Bosses heal one point a second and call helpers: two at the start, more at half health (the user's order of
## 2026-12-25). Each boss in his room, by the real program; what follows his death is compared with Normal.
## After `--`: names of rooms, to run only those.

## room -> [who comes at the start, who at half health], each "kind:health", and the second quest
const ROOMS := {
	"_PalcA_D": [["StalA01:8", "StalA01:8"], ["IrKnA01:16", "IrKnA01:16"]],    # Horsehead (these three: the user, 2026-12-25, after playing)
	"_PalcB_14": [["Aneru01:12", "Aneru01:12"], ["StalA:12", "StalA:12"]],     # Helmethead
	"_PalcC_E": [["IrKnA01:16", "IrKnA01:16"], ["IrKnA02:24", "IrKnA02:24"]],  # Rebonack
	"_PalcD_D": [["Moa_B:16", "Moa_B:16"], ["WizaA:1", "WizaA:1"]],            # Carock
	"_PalcE_6": [["Aneru01:12", "Aneru01:12"], ["Myu_A:3", "Myu_A:3"]],        # Gooma
	"_PalcF_16": [[], ["WizaA:1"]],                                            # Barba
	"_PalcG_35": [["Myu_A:6", "Myu_A:6"], ["BoBoA:56"]],                       # Thunderbird
	"_PalcF_8": [["IrKnA01:16", "IrKnA01:16"], ["IrKnA02:24", "IrKnA02:24"]],  # Rebonack before the Cross
	"_PalcF_11": [["IrKnA01:16", "IrKnA01:16"], ["IrKnA02:24", "IrKnA02:24"]], # Rebonack ver 2
	"_PalcG_3A": [["Aneru01:12", "Aneru01:12"], ["Myu_A:3", "Myu_A:3"]],       # Gooma ver 2
	"_EastA_51": [["Moa_B:16", "Moa_B:16"], ["Myu_A:3", "Myu_A:3"]],           # Carock ver 2
	"_PalcE_15": [["StalA01:8", "StalA01:8"], ["IrKnA01:16", "IrKnA01:16"], 2],# Horsehead, second quest
}


var normal := {}                             # room -> what it was like after his death in Normal


func the_boss() -> Node:
	for b in in_group("boss"):
		if b.get("director") != null:
			return b
	return null


## Over the middle of the arena on foot, from the side of the way in, as the view has to pass it.
func seal(side: int) -> bool:
	hold(KEY_RIGHT, m.player.xl < GmView.rm_w >> 1)
	hold(KEY_LEFT, m.player.xl > GmView.rm_w >> 1)
	await wait(func(): return the_boss() != null, 600)
	let_go()
	var b := the_boss()
	if b == null:
		return false
	var ax: int = b.director.arena_x
	m.player.xl = ax - 8 + 72 * side
	if m.player.yt < int(b.yt) - 40 or m.player.yt > int(b.yt) + 120:
		m.player.yt = int(b.yt) - 8
	m.player.position = Vector2(m.player.xl, m.player.yt)
	GmView.snap(m.player.xl + 8, m.player.yt + 16)
	for i in 400:
		if is_instance_valid(b) and b.director.st != 0:
			let_go()
			return true
		hold(KEY_LEFT, side > 0)
		hold(KEY_RIGHT, side < 0)
		hold(KEY_SPACE, i % 60 > 40)
		await frames(1)
	let_go()
	return false


## In the room, the gates shut, the first frame of the duel. Null = it did not begin.
func fight(room: String, quest := 0) -> Node:
	Player.debug_invincible = true
	SaveGame.quests.clear()
	m._area_dead.clear()
	Player.items = 4095
	Player.crystals = 127                    # Thunderbird stands behind the barrier
	Player.lives = 3
	Player.xp = 0
	Player.xp_pending = 0
	SaveGame.quest_num = quest if quest > 0 else (2 if ROOMS[room].size() > 2 else 1)
	for side in [1, -1]:
		await go(room)
		if room == "_EastA_51":
			m.world.break_tiles.fill(0)      # else the bridge falls to pieces under Link, and helpers fall as well
		if await seal(side):
			break
	var b := the_boss()
	if b == null:
		return null
	for i in 700:
		if not is_instance_valid(b) or b.director.st == BossDirector.St.DUEL:
			break
		await frames(1)
	return b if is_instance_valid(b) and b.director.st == BossDirector.St.DUEL else null


func gone(n: Node, most: int) -> void:
	for i in most:
		if not is_instance_valid(n):
			return
		await frames(1)


func brought() -> Array:
	return in_group("enemies").filter(func(e: Node) -> bool: return e.has_meta("brought"))


## "kind:health" of those that came, in order of the alphabet; with the version, which is the colour, where it is not the usual one here.
func kinds(l: Array) -> Array:
	var o := []
	for e in l:
		var full: String = e.combat_objver
		o.append("%s:%d" % [full if full.begins_with("IrKnA") or full == "StalA01" else full.left(-2), e.cur_hp])
	o.sort()
	return o


## The rules for how one comes, on the frame it does.
func check_way(tag: String, l: Array, dir: BossDirector) -> void:
	for e in l:
		var d := GameObj.gm_dims(e)
		var gap := maxi(e.xl - (m.player.xl + 16), m.player.xl - (e.xl + d.x))
		note("%s %s at %d,%d size %s, Link at %d, arena %d..%d, floor %d" % [tag, e.combat_objver, e.xl, e.yt, d, m.player.xl, dir.arena_xl, dir.arena_xr, dir.ground_y + 24])
		eq("HARD", tag + ": not within 48 px of Link", gap >= 48, true)
		eq("HARD", tag + ": inside the arena", e.xl >= dir.arena_xl and e.xl + d.x <= dir.arena_xr, true)
		var wall := false
		for y in range(e.yt, e.yt + d.y, 8):
			for x in [e.xl, e.xl + d.x - 1]:
				wall = wall or m.world.solid_at(x, y) == 1
		eq("HARD", tag + ": not in a wall", wall, false)
		if e is EnemyCaster:
			eq("HARD", tag + ": a caster stands on the floor", [m.world.solid_at(e.xl, e.yt + d.y), m.world.solid_at(e.xl + 15, e.yt + d.y)], [1, 1])
		else:
			eq("HARD", tag + ": harmless as it comes", e.harmless, true)


## Fiery Moas fly through the view, one after the other, drop fire from inside the arena, leave and come back.
func check_moas(room: String, l: Array) -> void:
	var fire := [0, 0]
	var seen := [0, 0]
	var passes := [0, 0]
	var was := [-1, -1]
	var both := 0
	var known := {}
	for i in 1500:
		await frames(1)
		for k in 2:
			var e: EnemyFieryMoa = l[k]
			seen[k] += int(e.state != EnemyFieryMoa.St.RESET and e.xl + 16 > GmView.xl and e.xl < GmView.xl + 480)
			passes[k] += int(e.state == EnemyFieryMoa.St.ENTER and was[k] != e.state)
			was[k] = e.state
			for w in in_group("goc"):
				if w is Projectile and w.kind == "flame1" and w.owner_go == e and not known.has(w.get_instance_id()):
					known[w.get_instance_id()] = true
					fire[k] += 1
		both += int(l[0].state != 0 and l[1].state != 0 and absi(l[0].xl - l[1].xl) < 16 and absi(l[0].yt - l[1].yt) < 16)
	note("%s Moas: seen %s, passes %s, fire %s, on one another %d frames" % [room, seen, passes, fire, both])
	for k in 2:
		eq("HARD", room + ": Moa %d comes again and again" % k, passes[k] >= 2, true)
		eq("HARD", room + ": Moa %d drops fire" % k, fire[k] >= 3, true)
	eq("HARD", room + ": they are not one picture", both < 60, true)


## One helper dies by Link: it pays (half, rounded up). `e` is its own object.
func check_pay(tag: String, e: GameObj) -> void:
	var due := (e.xp_award + 1) >> 1
	Player.xp = 0
	Player.xp_pending = 0
	e._drop_type = ""
	GameObj.kill_count1 = 0                  # no jar in its place
	GameObj.kill_count2 = 0
	e.damage_gob(255, null, e.xl)
	e.die_start()
	await gone(e, 200)
	await frames(60)
	eq("HARD", tag + ": it pays when Link kills it", Player.xp + Player.xp_pending, due)


func in_normal(room: String) -> void:
	HardMode.forced = 0
	var b := await fight(room)
	if not eq("NORMAL", room + ": the fight begins", b != null, true):
		return
	b.cur_hp -= 1                            # a wound that no boss turns into something else
	var hp: int = b.cur_hp
	var slots := HardBoss.free_slots()
	await frames(1200)
	eq("NORMAL", room + ": no HardBoss", m._hard_boss, null)
	eq("NORMAL", room + ": nobody was brought", brought().size(), 0)
	eq("NORMAL", room + ": as many enemies as at the start", HardBoss.free_slots(), slots)
	eq("NORMAL", room + ": the wound stays", b.cur_hp, hp)
	if b is BossRebonack:
		b.cur_hp = 7                         # he gets off
		await frames(60)
	normal[room] = await death(room, b)
	eq("NORMAL", room + ": the gates open", [normal[room].gates, normal[room].free], [0, true])


func in_hard(room: String) -> void:
	var want: Array = ROOMS[room]
	HardMode.forced = 1
	var b := await fight(room)
	if not eq("HARD", room + ": the fight begins", b != null, true):
		return
	var hard: HardBoss = m._hard_boss
	var dir: BossDirector = b.director
	if b is BossThunderbird:
		await frames(300)
		eq("HARD", room + ": nobody before THUNDER", brought().size(), 0)
		b.apply_thunder()
	await frames(2)
	var first := brought()
	eq("HARD", room + ": who comes at the start", kinds(first), want[0])
	var moas := first.all(func(e): return e is EnemyFieryMoa)
	if not moas:
		check_way(room + " start", first, dir)
	var floor_y: int = 416 if room == "_EastA_51" else dir.ground_y + 24
	await frames(34)
	for e in first:
		eq("HARD", room + ": the warning is over", is_instance_valid(e) and not e.harmless, true)
	await frames(60)
	if moas and first.size() > 1:
		await check_moas(room, first)
		await check_pay(room, first[0])
	elif first.size() > 1:
		eq("HARD", room + ": they are on the floor or in a hop", first.all(func(e): return is_instance_valid(e) and e.yt > floor_y - 84), true)
		await check_pay(room, first[0])

	# he heals: one a second, not above the top
	var top: int = b.max_hp
	b.cur_hp = top - 5 if not b is BossRebonack else 12
	var from: int = b.cur_hp
	var every := 600 if b is BossCarock else 60      # the user's order for him: one in ten seconds
	await frames(every * 4)
	eq("HARD", room + ": four in %d frames" % (every * 4), b.cur_hp, from + 4)
	await frames(every * 2)
	eq("HARD", room + ": not above the top", [b.cur_hp, b.max_hp], [mini(top, from + 6), top])
	eq("HARD", room + ": nobody else came", brought().size(), maxi(0, first.size() - 1))
	if top >= 144:
		b.cur_hp = top - 62
		await frames(3600)
		eq("HARD", room + ": 60 in 3600 frames", b.cur_hp, top - 2)

	# half health
	for e in hard.alive_helpers():
		e.queue_free()
	await frames(2)
	if b is BossHelmethead:
		b.heads_popped = 1
		b.cur_hp = 10
		await frames(60)
		eq("HARD", room + ": not at the first helmet", brought().size(), 0)
		b.heads_popped = 2
	elif b is BossRebonack:
		b.cur_hp = 7
	else:
		b.cur_hp = top >> 1
	await frames(8)
	var who := HardBoss.fighter(b)
	eq("HARD", room + ": he flashes", who.has_meta("pal_flash"), true)
	eq("HARD", room + ": and nobody is there yet", brought().size(), 0)
	await wait(func(): return not brought().is_empty(), 40)
	var second := brought()
	eq("HARD", room + ": who comes at half health", kinds(second), want[1])
	check_way(room + " half", second, dir)
	await frames(1)
	eq("HARD", room + ": his flashing ends", who.has_meta("pal_flash"), false)
	if b is BossRebonack:
		var k: int = who.cur_hp
		who.cur_hp = k - 10
		await frames(120)
		eq("HARD", room + ": the knight heals too", [k, who.cur_hp], [48 if b.ver == 1 else 192, k - 8])
	var out := 0
	var lost := 0
	for i in 900:                            # 15 seconds of it: they stay in, a caster on firm ground
		await frames(1)
		for e in second:
			if is_instance_valid(e) and e.dstate == GameObj.DState.NORMAL:
				out += int(e.xl < dir.arena_xl - 2 or e.xl + GameObj.gm_dims(e).x > dir.arena_xr + 2)
				if e is EnemyCaster:
					lost += int(m.world.solid_at(e.xl, e.yt + 32) != 1 or m.world.solid_at(e.xl + 15, e.yt + 32) != 1)
	eq("HARD", room + ": they stay in the arena, on firm ground", [out, lost], [0, 0])
	if not b is BossRebonack and not b is BossHelmethead:
		b.cur_hp = top
		await frames(10)
		var n := brought().size()
		b.cur_hp = top >> 1
		await frames(60)
		eq("HARD", room + ": only once", brought().size(), n)

	if room == "_PalcA_D":                   # the last three slots are never taken
		var slots := GameObj.dl_gob1.duplicate()
		var dead := range(slots.size()).filter(func(i): return GameObj._slot_dead(slots[i]))
		for i in dead.slice(4):
			GameObj.dl_gob1[i] = b
		var some := hard.call_helpers(m, m.player, b, HardBoss.CALLS.BossHorsehead[0]).size()
		eq("HARD", room + ": four free slots, one helper; then none", [some, hard.call_helpers(m, m.player, b, HardBoss.CALLS.BossHorsehead[0]).size()], [1, 0])
		for i in dead.slice(4):
			GameObj.dl_gob1[i] = slots[i]

	# the big Bot bursts into five small ones
	for e in second:
		if is_instance_valid(e) and e is EnemyBossBot:
			e.cur_hp -= 9
			await frames(3)
			eq("HARD", room + ": five Bots with their own health", hard.alive_helpers().map(func(x): return x.cur_hp), [4, 4, 4, 4, 4])

	# he dies, and they with him; all that follows is as in Normal
	note("%s: %d helpers live as he dies" % [room, hard.alive_helpers().size()])
	var after := await death(room, b)
	eq("HARD", room + ": and they", [hard.alive_helpers().size(), brought().filter(func(e): return e.dstate == GameObj.DState.NORMAL).size()], [0, 0])
	eq("HARD", room + ": only the boss pays, half", after.xp, (int(normal[room].xp) + 1) >> 1)
	after.erase("xp")
	var before: Dictionary = normal[room].duplicate()
	before.erase("xp")
	eq("HARD", room + ": what follows is as in Normal", after, before)


## His death blow, and the room some seconds later.
func death(room: String, b: Node) -> Dictionary:
	Player.xp = 0
	Player.xp_pending = 0
	var who := HardBoss.fighter(b)
	who.damage_gob(9999, null, who.xl)
	if not who is GameObj:
		who.director.boss_update_5()
	await gone(b, 700)
	eq("DEATH", room + ": he is gone", is_instance_valid(b), false)
	await wait(func(): return in_group("gates").is_empty(), 300)
	var free: bool = await ready_to_act(600)
	await frames(200)
	return {"gates": in_group("gates").size(), "free": free, "xp": Player.xp + Player.xp_pending, "music": m._music_theme, "playing": m.music_player.playing,
		"there": there(), "room": m.current_room}


## What stands in the room, by its class.
func there() -> Array:
	var o := []
	for n in m.get_children():
		var sc: Script = n.get_script()
		if n is Node2D and sc != null and sc.get_global_name() != &"":
			o.append(str(sc.get_global_name()))
	o.sort()
	return o


## In the second quest a shallow swamp stands in Helmethead's room: his helpers come all the same.
func swamp(room: String) -> void:
	HardMode.forced = 1
	var b := await fight(room, 2)
	await frames(2)
	eq("HARD", room + ", second quest: who comes at the start", [b is BossHelmethead, kinds(brought())], [true, ROOMS[room][0]])


## Left in the middle: the next visit begins anew.
func left(room: String) -> void:
	HardMode.forced = 1
	var b := await fight(room)
	if b == null:
		return
	await frames(2)
	var old: HardBoss = m._hard_boss
	b.cur_hp = b.max_hp >> 1
	await frames(60)
	await go(room)
	eq("HARD", room + " left: a new one", [m._hard_boss != old, m._hard_boss.helpers.size(), brought().size()], [true, 0, 0])
	b = await fight(room)
	await frames(2)
	eq("HARD", room + " left: whole again, and the first two come", [b.cur_hp == b.max_hp, kinds(brought())], [true, ROOMS[room][0]])


func run() -> void:
	await boot(20)
	make_file(1)
	await title_to_select()
	await play_slot(1)
	Player.atk_level = 8
	Player.level_mag = 8
	Player.level_lif = 8
	Player.xp_next = 9999                    # no level-up menu in between
	var a := OS.get_cmdline_user_args()
	for r in (a if a.size() else ROOMS.keys()):
		await in_normal(r)
		if r == "_PalcE_6":
			await left(r)
		await in_hard(r)
		if r == "_PalcB_14":
			await swamp(r)
	HardMode.forced = -1
	eq("HARD", "script errors", errs.take(), [])
