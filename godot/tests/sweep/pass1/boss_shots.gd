extends "base.gd"
## C030 C031 C032 C033 C066
func first(cls: Variant) -> Node:
	for n in get_nodes_in_group("enemies") + get_nodes_in_group("boss"):
		if is_instance_of(n, cls) and not n.is_queued_for_deletion():
			return n
	return null


func run() -> void:
	# C030. Barba_update.gml:107-110 / 144-147: `if (!facing_dir) hspd ^= 255`: `!` of -1 is true in GML
	# (true is > 0.5), so with facing_dir -1 the breath goes left: bit 128 set after `(h ^ 255) << 2 & 255`
	# for every table value (6..23): 249 << 2 & 255 = 228 .. 232 << 2 & 255 = 160.
	var ba := BossBarba.new()
	ba.setup_pits(PackedInt32Array(), 80, 60)
	ba.pits = [Vector2i(88, 24), Vector2i(188, 24), Vector2i(288, 24)] as Array[Vector2i]
	ba.pit_x = 200
	ba.y = 152
	for idx in [1, 0]:                                  # the middle pit aims, an outer one bounces
		for side in [300, 60]:
			ba.pit_idx = idx
			ba.timer = 64
			GameObj.gcounter1 = 1
			var pl := Player.new()
			pl.xl = side
			ba.facing = 1 if side > 200 else -1
			var s = ba.fire_attack1(pl)
			var what := "Barba's breath, pit %d, Link on the %s" % [idx, "right" if side > 200 else "left"]
			if eq("C030", "setup: " + what, s != null, true):
				eq("C030", what + " goes that way", "left" if s.hspd & 128 else "right", "right" if side > 200 else "left")
				s.free()
			pl.free()
	ba.free()

	var m := boot_main()
	Player.debug_invincible = true

	# C031. Thunderbird_update.gml:1-6: while Boss_update_1 is false (he strobes, dying) he sets the manager's
	# update_idx to its end: nothing after him is stepped, so his fireballs hang where they are.
	enter(m, "_PalcG_35")
	settle(m)
	var tb: BossThunderbird = null
	for x in range(40, 700, 2):                         # he comes in when the view reaches him
		m.player.xl = x
		step(m)
		tb = first(BossThunderbird)
		if tb != null:
			break
	eq("C031", "setup: Thunderbird", tb != null, true)
	if tb != null:
		var pr = m.spawn_enemy_shot("fireball2", GmView.xl + 400, GmView.yt + 60, -1, tb)
		eq("C031", "setup: a fireball", pr != null, true)
		if pr != null:
			pr.solid = PackedInt32Array()
			pr.hspd = 240
			pr.vspd = 0
			var x0: int = pr.xl
			tb.director.start_timer = 100
			tb.director.st = BossDirector.St.INTRO     # view_lock_boss: Boss_update_1.gml:5-8 says yes
			step(m, 2)
			eq("C031", "setup: it flies while he lives", pr.xl != x0, true)
			tb.director.exploding = 1               # what the last hit leaves behind
			tb.director.boss_update_5()
			step(m, 1)
			x0 = pr.xl
			step(m, 8)
			eq("C031", "setup: he is dying", tb.director.death_active(), true)
			eq("C031", "setup: the fireball is there", is_instance_valid(pr) and not pr.is_queued_for_deletion(), true)
			eq("C031", "it hangs while he strobes", pr.xl if is_instance_valid(pr) else -1, x0)

	# C033. RebonackA_update.gml:130-135: GOC1_create(_XC, Proj_YT) places the top-left there, then
	# set_xy(x - ww_): 4 px to the left (ww 8). _XC = arena_x + DIST1 * -_DIR, DIST1 = arena_x - (arena_xl + 8);
	# RebonackA_init2.gml:56-69: Proj_YT = the gate's DOOR_Y - 32.
	SaveGame.quest_num = 2
	enter(m, "_PalcC_E")
	settle(m)
	var rb: BossRebonack = null
	for i in 400:
		m.player.xl = 400
		step(m)
		rb = first(BossRebonack)
		if rb != null and rb.director.arena_xl > 0:
			break
	eq("C033", "setup: Rebonack", rb != null, true)
	if rb != null:
		var d := rb.director
		for dir in [1, -1]:
			for n in in_group("goc"):
				n.free()
			rb.target_side = dir
			# far from the end he turns at, so that he goes on in `dir`
			rb.xl = d.arena_x - 16 - 24 * dir
			rb.proj_token = true
			rb.hspd = (40 * dir) & 255
			var old := in_group("goc")
			rb._charge_step(m.player)
			var shots := in_group("goc").filter(func(n): return not n in old)
			if eq("C033", "setup: his flame, going %d" % dir, shots.size(), 1):
				var xc: int = d.arena_x + (d.arena_x - (d.arena_xl + 8)) * -dir
				var yt0: int = int(d.gates[0].door_y) - 32 if not d.gates.is_empty() else (rb.solid_h - 32 + 13) << 3
				eq("C033", "its place", "%d,%d" % [shots[0].xl, shots[0].yt], "%d,%d" % [xc - 4, yt0])
	SaveGame.quest_num = 1

	# C066. Ganon3_update.gml:296: QuestTimer_state = 2 when the fanfare begins.
	m.quest_timer_state = 1
	var g3 := BossGanon3.new()
	m.add_child(g3)
	g3.timer = 0
	m.player.ogr = 0
	g3._ss_fanfare_pre1(m.player)
	eq("C066", "the quest clock after Ganon's end", m.quest_timer_state, 2)
	g3.free()

	# C032. Ganon1_update_battle_2a.gml:4-19 works with Link's box as it was BEFORE the push
	# (Ganon1_update.gml:355-356, 423-426), so falling on his side hurts him: attack level 9 = 112.
	Player.debug_invincible = false
	Player.items = 0
	Player.spells_active = 0
	var grid := PackedInt32Array()
	grid.resize(64 * 64)
	for r in range(58, 64):
		for c in 64:
			grid[r * 64 + c] = 1
	var b := BossGanon1.new()
	b.solid = grid
	b.solid_w = 64
	b.solid_h = 64
	b.set_combat("Ganon1", 1)
	b.place_px(224, 512 - 136)
	b.director.arena_x = 256
	b.director.arena_xl = 16
	b.director.arena_xr = 496
	b.director.arena_w = 480
	b.anchor_spawn(377)
	b.sub_state = BossGanon1.SS.BATTLE
	b.timer = 0
	b.battle_state = BossGanon1.BS.A1_THOMP
	b.timer1 = 0
	b.ogr = 1
	b.vspd = 32
	b.hspd = 0
	b.yt = 464 - 136 - 60
	var pl := Player.new()
	pl.solid = grid
	pl.solid_w = 64
	pl.solid_h = 64
	get_root().add_child(pl)
	pl.place_at(12, 58)
	Player.HP_MAX = 256
	Player.hp = 256
	pl.xl = b.xl - 17
	pl.yt = 464 - 32
	pl.update_cs()
	var y_was: int = b.yt
	var due := false
	for t in 60:
		if b.yt + b.HH > pl.yt + 12 and pl.xl < b.xl - 12:
			pl.xl += 2                                  # he steps in, 2 px a frame
		var box := Rect2(pl.xl + 1, pl.yt + 6, 14, 26)
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		b.tick(pl)
		due = due or Rect2(b.xl, b.yt, b.WW, b.HH).intersects(box) and b.vspd != 0 and b.vspd < 128 and b.yt > y_was
		y_was = b.yt
	eq("C032", "setup: the falling Moai reached his box", due, true)
	eq("C032", "damage", 256 - Player.hp, 112)
	pl.free()
	b.free()
