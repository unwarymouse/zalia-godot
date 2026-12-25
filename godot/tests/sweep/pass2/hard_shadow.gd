extends "base.gd"
## OWN_ERRORS (script errors are checked at the end)
## Hard, Shadow Link's fight: every step of the order once and in its order, struck with real blows of Link's; his
## end; Link's death in the middle of it and CONTINUE; and that Normal is the duel of eight blows it was.
const ROOM := ShadowPhases.ROOM
const FULL := 80

var sl: BossShadowLonk
var ph: ShadowPhases
var paid := 0
var clanks := 0


func one(held := 0) -> void:
	step(m, 1, held)
	paid += Player.xp_pending                    # no level-up menu in between
	Player.xp_pending = 0


func many(n: int, held := 0) -> void:
	for i in n:
		one(held)


func until(cond: Callable, most: int) -> int:
	for i in most:
		if cond.call():
			return i
		one()
	return -1


## Into the room and on to the duel, through the whole opening scene.
func duel() -> bool:
	sl = null
	SaveGame.quests.clear()
	m._area_dead.erase(ROOM + "|2")              # his fall in the part before
	Player.hp = Player.HP_MAX
	enter(m, ROOM, "_PalcG_3620")
	await frames(2)                              # what the last room had is freed
	settle(m)
	for i in 2500:
		for b in in_group("boss"):
			if b is BossShadowLonk:
				sl = b
		if sl != null and not sl.cutscene_wait and sl.director.st == BossDirector.St.DUEL:
			break
		one(GameInput.R if m.player.pc_lock_bits == 0 else 0)
	ph = m._hard_boss as ShadowPhases
	one()
	return sl != null and not sl.cutscene_wait


## Link stands before `e` on the floor.
func stand_at(e: Node, gap := 20) -> void:
	var p: Player = m.player
	var dir := 1 if e.xl > sl.director.arena_x else -1
	p.xl = e.xl - gap * dir
	p.yt = 432
	p.ogr = 0
	p.vspd = 0
	p.hspd = 0
	p.stun_timer = 0
	p.x_scale = dir
	p.position = Vector2(p.xl, p.yt)


## Strikes until his health has changed (he may guard) or `most` frames are over. True = wounded.
func strike(most := 600) -> bool:
	clanks = 0
	for i in most:
		if sl.stun_t == 0 and sl.ogr == 0:
			stand_at(sl)
			sl.timer3 = 0
			sl.down_held = 1
			sl.attack_phase = 0
		var had := sl.cur_hp
		one(GameInput.B if i % 24 == 0 else 0)
		clanks += int(m.player.control1_timer == 24)
		if sl.stun_t > 0 and sl.behavior != Player.Behavior.DAMAGE or sl.cur_hp < had:
			return true
	return false


func away() -> void:
	stand_at(sl, 150)


## The helper's own death by Link's sword; its health is brought down first.
func slay(e: GameObj) -> bool:
	e.cur_hp = 1
	for i in 1500:
		if not is_instance_valid(e) or e.dstate != GameObj.DState.NORMAL:
			return true
		if e.yt >= 400:
			stand_at(e, 18)
		one(GameInput.B if i % 24 == 0 else 0)
	return false


func others() -> Array:
	return in_group("enemies").filter(func(e): return e is GameObj and not e is NPC and e != sl and e.dstate == 0 and not e is DropFall and not e.is_in_group("goc"))


func to_guest() -> Node:
	until(func(): return ph.st == ShadowPhases.St.AWAY, 400)
	return ph.guest


func back() -> int:
	return until(func(): return ph.st == ShadowPhases.St.FIGHT, 900)


func whole_fight() -> void:
	eq("START", "the duel begins", await duel(), true)
	eq("START", "80 health, the bar has eight parts of ten", [sl.cur_hp, sl.max_hp, BossDirector.hp_bar_units(80, 80), BossDirector.hp_bar_units(39, 80)], [FULL, FULL, 8, 3])
	var h := ph.alive_helpers()
	eq("RED", "one red Fokkeru", [h.size(), others().size(), h[0].combat_objver if h.size() else ""], [1, 1, "FokuA01"])
	eq("RED", "it has its red", Palette.mob_colors("RED", true)[1] != "#010101", true)
	var seen := {}
	for i in 32:
		seen[ph.palette("RED")] = true
		one()
	eq("RED", "Shadow Link shines in its colour in turn with his black", seen.has("RED") and seen.has("BLACK"), true)
	OptionsMenu.background_flash = 0
	seen.clear()
	for i in 32:
		seen[ph.palette("RED")] = true
		one()
	OptionsMenu.background_flash = 2
	eq("RED", "all the time for those who want no flashing", seen.keys(), ["RED"])
	eq("RED", "no blow wounds him while it lives", [strike(300), sl.cur_hp, clanks > 0], [false, FULL, true])
	eq("RED", "it dies by the sword", slay(h[0]), true)
	eq("RED", "he can be wounded", [ph.guarded(), strike(), sl.cur_hp], [false, true, 70])
	many(30)
	away()
	sl.cur_hp = 70
	var from := sl.cur_hp
	many(180)
	eq("HEAL", "a point a second", sl.cur_hp - from, 3)
	sl.cur_hp = 45
	eq("HALF", "a blow stops at 40", [strike(), sl.cur_hp], [true, 40])
	h = ph.alive_helpers()
	eq("HALF", "one blue Fokka", [h.size(), others().size(), h[0].combat_objver if h.size() else ""], [1, 1, "FokkA02"])
	many(60)
	eq("HALF", "no blow wounds him while it lives", [strike(300), sl.cur_hp >= 40, clanks > 0], [false, true, true])
	eq("HALF", "it dies by the sword", slay(h[0]), true)
	sl.cur_hp = 30
	many(40)
	eq("HALF", "it came only once", others().size(), 0)
	sl.cur_hp = 15
	eq("WHOLE", "at one blow left he is whole again", [strike(), sl.cur_hp, ph.steps_done], [true, FULL, 3 - 1])
	helmethead()
	barba()
	thunderbird()
	last()


func gone(kind: String) -> void:
	eq(kind, "a spell flashes", m._bgr_flash > 0 or ph.st == ShadowPhases.St.LAND, true)
	var b := to_guest()
	eq(kind, "he is gone, the other is there", [sl.visible, sl.is_in_group("enemies"), b.get_script().get_global_name(), in_group("boss").size()], [false, false, StringName(kind), 2])
	eq(kind, "no gate, no second hold of the view", [in_group("gates").size(), b.director.view_locked, sl.director.view_locked], [0, false, true])
	var hp := sl.cur_hp
	until(func(): return b.director.st == BossDirector.St.DUEL, 200)
	many(300, GameInput.R)
	eq(kind, "Link cannot leave", [m.current_room, m.player.xl + 15 <= GmView.xr() + 1, m._vlb_x], [ROOM, true, 512])
	many(300, GameInput.L)
	eq(kind, "nor on the other side", [m.current_room, m.player.xl >= GmView.xl - 1], [ROOM, true])
	eq(kind, "Shadow Link's health waits", sl.cur_hp, hp)
	b.cur_hp = 30
	var t := 0
	while t < 120:
		one()
		t += 1
	eq(kind, "two points in two seconds", b.cur_hp, 32)


func returned(kind: String, hp: int) -> void:
	eq(kind, "he comes back", back() >= 0, true)
	eq(kind, "seen, on the floor, with his health", [sl.visible, sl.is_in_group("enemies"), sl.yt, sl.cur_hp], [true, true, 432, hp])
	eq(kind, "the music of the fight", [m._music_theme, m.music_player.playing], [sl.director.battle_theme, true])
	eq(kind, "the keeper lives", in_group("enemies").filter(func(e): return e is NPC and e.dstate == 0).size(), 1)
	eq(kind, "nobody else", [others().size(), in_group("boss").size()], [0, 1])
	eq(kind, "the end has not come", SaveGame.has_quest(CutsceneShadowBoss2.defeat_key()), false)
	many(60)


func helmethead() -> void:
	many(60)
	sl.cur_hp = 66
	eq("BossHelmethead", "a blow stops at 64", [strike(), sl.cur_hp], [true, 64])
	gone("BossHelmethead")
	var b: BossHelmethead = ph.guest
	eq("BossHelmethead", "his numbers, on the floor", [b.max_hp, b.yt + 32], [48, 464])
	var heads := b.heads_popped
	for i in 900:
		if b.heads_popped > heads:
			break
		if m.player.ogr == 0:
			stand_at(b)
		one((GameInput.A if i % 60 < 24 else 0) | (GameInput.B if i % 60 == 4 + (i / 60 * 4) % 44 else 0))
	eq("BossHelmethead", "a jump stab takes a helmet, which flies", [b.heads_popped, others().size()], [heads + 1, 2])
	paid = 0
	b.heads_popped = 3
	b.damage_gob(999, m.player, b.xl)
	returned("BossHelmethead", 64)
	eq("BossHelmethead", "pays half of 200", paid, 100)


func barba() -> void:
	sl.cur_hp = 34
	eq("BossBarba", "a blow stops at 32", [strike(), sl.cur_hp], [true, 32])
	gone("BossBarba")
	var b: BossBarba = ph.guest
	eq("BossBarba", "five places, the floor hides him", [b.pits.size(), b.lava_y, b.max_hp], [5, 464, 192])
	var places := {}
	var near := 999
	var top := 999
	var was := b.state
	var shots := {}
	for i in 6000:
		one()
		if b.state == BossBarba.RISE and was != BossBarba.RISE:
			places[b.pit_x] = true
			near = mini(near, absi(b.pit_x - m.player.xl - 8))
			m.player.xl = 300 + (i * 37) % 400
		top = mini(top, b.y)
		was = b.state
		for s in in_group("goc"):
			if s is Projectile and s.kind == "flame2v2" and s.yt < 420:
				shots[s.get_instance_id()] = true
	note("Barba rose at %s, nearest to Link %d, highest %d, geysers %d" % [places.keys(), near, top, shots.size()])
	eq("BossBarba", "rises at several places, not under Link, and his geysers fly", [places.size() >= 4, near >= 40, shots.size() > 0], [true, true, true])
	b.cur_hp = 192
	var hit := false
	for i in 4000:
		if b.state == BossBarba.ATTACK:
			if m.player.ogr == 0:
				var dir := 1 if b.pit_x > 512 else -1
				m.player.xl = b.pit_x - 8 - 22 * dir
				m.player.x_scale = dir
				m.player.hspd = 0
			one((GameInput.A if i % 60 < 24 else 0) | (GameInput.B if i % 60 in [10, 34] else 0))
		else:
			one()
		if b.cur_hp < 190:
			hit = true
			break
	eq("BossBarba", "a jump stab reaches his head", hit, true)
	paid = 0
	b.damage_gob(999, m.player, b.pit_x)
	b.director.boss_update_5()
	returned("BossBarba", 32)
	eq("BossBarba", "pays half of 700", paid, 350)


func thunderbird() -> void:
	Player.spells_learned |= 128
	Player.mp = 10
	sl.cur_hp = 12
	eq("BossThunderbird", "a blow stops at 10", [strike(), sl.cur_hp], [true, 10])
	var b: BossThunderbird = to_guest()
	eq("BossThunderbird", "the magic is full, his face is shut", [Player.mp, b.revealed, b.max_hp], [Player.MP_MAX, false, 192])
	Player.mp = 0
	many(1100)
	eq("BossThunderbird", "no jar yet", in_group("enemies").filter(func(e): return e is ItemPickup).size(), 0)
	many(300)
	var jars := in_group("enemies").filter(func(e): return e is ItemPickup and e.obj_name == "ItmE0" and e.ver == 2)
	eq("BossThunderbird", "a small jar on the floor for him who has no magic", [jars.size(), int(jars[0].position.y) if jars.size() else 0], [1, 448])
	m.player.xl = int(jars[0].position.x) - 20
	m.player.x_scale = 1
	for i in 90:
		one(GameInput.D | (GameInput.B if i % 24 == 4 else 0))
	eq("BossThunderbird", "the sword takes it", Player.mp, 32)
	Player.mp = Player.MP_MAX
	m.spell_ready = 128
	m._cast_spell()
	eq("BossThunderbird", "THUNDER opens his face", [b.revealed, b.cur_hp], [true, 190])
	many(200)
	eq("BossThunderbird", "he flies in this arena", [b.xl > GmView.xl - 60 and b.xl < GmView.xr() + 30, b.yt > 280 and b.yt < 420], [true, true])
	paid = 0
	b.damage_gob(999, m.player, b.xl)
	b.director.boss_update_5()
	returned("BossThunderbird", FULL)
	eq("BossThunderbird", "pays half of 1000", paid, 500)


func last() -> void:
	away()
	sl.cur_hp = 50
	many(300)
	eq("LAST", "no healing", sl.cur_hp, 50)
	for want in [40, 30, 20, 10]:
		eq("LAST", "a blow, and nobody comes", [strike(), sl.cur_hp, ph.guarded(), others().size(), sl.visible], [true, want, false, 0, true])
		many(60)
	eq("LAST", "the last blow", [strike(), sl.cur_hp, sl.stun_t > 200], [true, 0, true])
	eq("LAST", "no key before he has fallen", SaveGame.has_quest(CutsceneShadowBoss2.defeat_key()), false)
	until(func(): return not is_instance_valid(sl), 400)
	eq("END", "the key is written", SaveGame.has_quest(CutsceneShadowBoss2.defeat_key()), true)
	var cut: CutsceneShadowBoss2 = null
	for c in in_group("cutscenes") + in_group("cutscenes_late"):
		if c is CutsceneShadowBoss2:
			cut = c
	until(func(): return cut.sub_state != CutsceneShadowBoss2.Sub.BATTLE1, 900)
	eq("END", "the closing scene runs", cut.sub_state != CutsceneShadowBoss2.Sub.BATTLE1, true)
	eq("END", "no enemy is left", [others().size(), in_group("boss").size()], [0, 0])
	m.cutscene_active = false


## The bird without THUNDER.
func no_thunder() -> void:
	for c in [[0, 1, "not learned"], [128, 1, "too dear"]]:
		eq("OPEN", "duel", await duel(), true)
		Player.spells_learned = c[0]
		var cost: int = Player.spell_cost(128)
		var mp_max: int = Player.MP_MAX
		if c[0] == 128:
			Player.cont_pieces_mp = (cost / 32 - 1) * Player.CONT_PIECE_PER
			Player.recompute_stat_max()
		for h in ph.alive_helpers():
			h.die_start()
		many(80)
		ph.steps_done = 4
		sl.cur_hp = 12
		strike()
		var b = to_guest()
		note("cost %d, magic %d" % [cost, Player.MP_MAX])
		eq("OPEN", "THUNDER %s: he comes with his face open" % c[2], [b is BossThunderbird, b.revealed, b._pal_idx], [true, true, "BLU"])
		Player.cont_pieces_mp = (mp_max / 32) * Player.CONT_PIECE_PER
		Player.recompute_stat_max()


## Who casts other spells first has too little left for JUMP after THUNDER, and without JUMP the bird is out of reach.
## Link's part is played by keys alone, and he gets no magic but what the fight brings him.
func spent() -> void:
	eq("V02", "duel", await duel(), true)
	Player.spells_learned = 255
	Player.spells_active = 0
	for h in ph.alive_helpers():
		h.die_start()
	many(80)
	ph.steps_done = 4
	sl.cur_hp = 12
	strike()
	var b: BossThunderbird = to_guest()
	until(func(): return b.director.st == BossDirector.St.DUEL, 400)
	eq("V02", "the bird is there, the magic is full", [b.revealed, Player.mp], [false, 256])
	for bit in [1, 16, 32, 1, 128]:              # 32 each and 128 at level 8 (init_data_spells_1a.gml)
		by_key(bit)
	eq("V02", "THUNDER opened him with the last of the magic", [b.revealed, Player.mp], [true, 0])
	var from_jars := {}
	var after := 0
	var i := 0
	while i < 9000 and is_instance_valid(b) and not b.director.death_active():
		i += 1
		var p: Player = m.player
		var jar: ItemPickup = null
		for e in in_group("enemies"):
			if e is ItemPickup:
				jar = e
				after += int(not from_jars.has(e.get_instance_id()) and Player.spells_active & 2 != 0)
				from_jars[e.get_instance_id()] = true
		if Player.spells_active & 2 == 0:
			if Player.mp >= Player.spell_cost(2):
				by_key(2)
				Player.mp = 0                    # nothing left for any other spell
			elif jar != null:
				var dx := int(jar.position.x) - 20 - p.xl
				one(GameInput.R if dx > 3 or absi(dx) <= 3 and p.x_scale < 0 else (GameInput.L if dx < -3 else
					GameInput.D | (GameInput.B if i % 24 < 3 else 0)))
			else:
				one()
			continue
		one(under_the_face(b))
	note("over after %d steps, %d jars, magic %d" % [i, from_jars.size(), Player.mp])
	eq("V02", "one jar pays for JUMP, and then none comes any more, however little he has", [from_jars.size(), after], [1, 0])
	eq("V02", "he can be beaten", not is_instance_valid(b) or b.director.death_active(), true)


## The spell is chosen as the menu does it, the key casts it.
func by_key(bit: int) -> void:
	until(func(): return m.player.ogr == 0 and m.player.control1_timer == 0, 200)
	m.spell_ready = bit
	key(KEY_T, true)
	many(3)
	key(KEY_T, false)
	many(40)


## Beside his face, a full jump, the blow at its height.
var _air := 0
func under_the_face(b: BossThunderbird) -> int:
	var p: Player = m.player
	var dx := int(b.body_rect().get_center().x) - p.xl - 8
	var to := GameInput.R if dx > 0 else GameInput.L
	if p.ogr != 0 or _air == 1:
		_air += 1
		return (GameInput.A if _air < 24 else 0) | (GameInput.B if _air % 12 < 3 else 0)
	_air = 0
	if absi(dx) > 23 or p.x_scale != (1 if dx > 0 else -1):
		return to
	if absi(dx) < 13:
		return GameInput.L if to == GameInput.R else GameInput.R
	_air = 1
	return GameInput.A


## Dead in the fifth phase, through the menus.
func dies() -> void:
	eq("DIES", "duel", await duel(), true)
	for h in ph.alive_helpers():
		h.die_start()
	many(80)
	ph.steps_done = 3
	sl.cur_hp = 33
	strike()
	var b := to_guest()
	eq("DIES", "Barba stands in for him", b is BossBarba, true)
	m._area_dead["_PalcG_35|7"] = true               # as his death there leaves it
	m._area_dead["_PalcG_35|1"] = true
	Player.lives = 1
	Player.debug_invincible = false
	Player.hp = 1
	m.player.iframes_timer = 0
	m.player.take_damage_no_inst()
	eq("DIES", "he is dead", m.player.is_dead, true)
	one()
	eq("DIES", "the bird is forgotten, the others are not", [m._area_dead.has("_PalcG_35|7"), m._area_dead.has("_PalcG_35|1")], [false, true])
	m.set_physics_process(true)
	await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 600)
	Player.xp_pending = 0
	await answer(0)
	await wait(func(): return menu() == 0, 900)
	eq("DIES", "CONTINUE: he acts at the start of the palace", [await ready_to_act(900), m.current_room], [true, "_PalcG_00"])
	eq("DIES", "nothing of the fight is left", [in_group("boss").size(), m._vlb_x, m.cutscene_cam_x], [0, -1, -1.0])
	m.set_physics_process(false)
	Player.debug_invincible = true
	Player.crystals = 127
	enter(m, "_PalcG_35")
	await frames(2)
	settle(m)
	for i in 1200:
		if not in_group("boss").is_empty():
			break
		one(GameInput.R if m.player.xl < GmView.rm_w >> 1 else GameInput.L)
	eq("DIES", "Thunderbird guards the way again", [in_group("boss").size(), in_group("boss")[0] is BossThunderbird if in_group("boss").size() else false], [1, true])
	var bird: BossThunderbird = in_group("boss")[0]
	until(func(): return bird.director.st == BossDirector.St.DUEL, 600)
	bird.reveal()
	bird.damage_gob(999, m.player, bird.xl)
	bird.director.boss_update_5()
	until(func(): return not is_instance_valid(bird) or bird.is_queued_for_deletion(), 600)
	for i in 1500:
		if m.current_room == ROOM:
			break
		one(GameInput.R | (GameInput.A if i % 50 < 20 else 0))
	eq("DIES", "the way past him leads to Shadow Link", [m.current_room, m._area_dead.has("_PalcG_35|7")], [ROOM, true])
	eq("DIES", "and Shadow Link begins anew", [await duel(), sl.cur_hp, ph.steps_done, ph.alive_helpers().size()], [true, FULL, 0, 1])


## Hundred seconds of anything, with a push over each threshold now and then.
func play() -> void:
	eq("PLAY", "duel", await duel(), true)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5
	var held := 0
	var steps := {}
	for i in 6000:
		if i % 16 == 0:
			held = [GameInput.R, GameInput.L, GameInput.R | GameInput.A, GameInput.L | GameInput.A, GameInput.D][rnd.randi() % 5]
		one(held | (GameInput.B if i % 20 < 2 else 0))
		Player.hp = Player.HP_MAX
		if not is_instance_valid(sl):
			break
		steps[ph.steps_done] = true
		if i % 200 == 199:
			for h in ph.alive_helpers():
				h.cur_hp = mini(h.cur_hp, 8)
			if ph.st == ShadowPhases.St.FIGHT and ph.steps_done < 5:
				sl.cur_hp = mini(sl.cur_hp, ph.line())
			if ph.st == ShadowPhases.St.AWAY and is_instance_valid(ph.guest) and i % 400 == 399:
				if ph.guest is GameObj:
					ph.guest.damage_gob(999, m.player, ph.guest.xl)
				elif not ph.guest.director.death_active():
					ph.guest.damage_gob(999, m.player, 512)
					ph.guest.director.boss_update_5()
	note("steps seen %s, he lives %s" % [steps.keys(), is_instance_valid(sl)])
	eq("PLAY", "6000 frames without a script error", errs.take(), [])


func normal() -> void:
	HardMode.forced = 0
	eq("NORMAL", "duel", await duel(), true)
	eq("NORMAL", "eight points, alone, no phases", [sl.cur_hp, sl.max_hp, sl.phases, m._hard_boss, others().size()], [8, 8, null, null, 0])
	eq("NORMAL", "the room's red stays black", Palette.mob_colors("RED", true)[1], "#010101")
	var got := []
	for i in 8:
		strike()
		got.append(sl.cur_hp)
		many(30)
	eq("NORMAL", "eight blows of one", got, [7, 6, 5, 4, 3, 2, 1, 0])
	until(func(): return not is_instance_valid(sl), 400)
	eq("NORMAL", "he has fallen", SaveGame.has_quest(CutsceneShadowBoss2.defeat_key()), true)
	m.cutscene_active = false


func run() -> void:
	await boot()
	make_file(1)
	await title_to_select()
	await play_slot(1)
	m.set_physics_process(false)
	Player.debug_invincible = true
	Player.crystals = 127
	Player.items = 4095
	Player.cont_pieces_mp = 8 * Player.CONT_PIECE_PER
	Player.recompute_stat_max()
	Player.level_mag = 8
	Player.atk_level = 8
	HardMode.forced = 1
	var a := OS.get_cmdline_user_args()
	for part in (a[0].split(",") if a.size() else ["whole_fight", "no_thunder", "spent", "dies", "play", "normal"]):
		HardMode.forced = 1
		await call(part)
	HardMode.forced = -1
	eq("ERR", "script errors", errs.take(), [])
