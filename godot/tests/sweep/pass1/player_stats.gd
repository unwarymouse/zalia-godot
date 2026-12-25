extends "base.gd"
## C014, C090.
func run() -> void:
	var m := boot_main()
	enter(m, "_WestA_44")
	settle(m)
	# C014. update_stat_restore.gml:2-21 with init_mod_control_props.gml:56 (switch 1): the refill goes by
	# g.counter0. HP rises on odd counts, so 4 steps of counter0 give 2 rises however counter1 stands.
	for c1 in [38, 39]:
		Player.HP_MAX = 128
		Player.hp = 16
		Player.restore_timer_hp = 100
		Player.restore_timer_mp = 0
		var t0 := Player.restore_timer_hp
		for i in 4:
			GameObj.gcounter0 = 40 + i
			GameObj.gcounter1 = c1
			Player.update_stat_restore()
		eq("C014", "4 frames with counter1 at %d: refill steps" % c1, t0 - Player.restore_timer_hp, 2)
	# C090. PC_take_damage.gml:30-40: PROTECT and RING: round(damage * 0.33), a half goes to the even number.
	# 50 * 0.33 = 16.5 -> 16; 250 * 0.33 = 82.5 -> 82.
	Player.HP_MAX = 256
	# (the shipped table has no such value; RANDOMIZE ENEMY DAMAGE makes them, so the table is set here)
	for pair in [[50, 16], [250, 82]]:
		var t: Array = []
		for a in 16:
			var r: Array = []
			r.resize(9)
			r.fill(pair[0])
			t.append(r)
		StatTables.enemy_damage = t
		Player.spells_active = 1
		Player.items |= Player.RING_BIT
		Player.hp = 256
		m.player.iframes_timer = 0
		m.player.stun_timer = 0
		m.player.take_damage_from(m.player.xl + 40, false, 1)
		eq("C090", "damage %d with PROTECT and RING" % pair[0], 256 - Player.hp, pair[1])
	StatTables.enemy_damage = []
