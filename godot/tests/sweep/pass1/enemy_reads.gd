extends "base.gd"
## C034 C035 C036
func run() -> void:
	var m := boot_main()
	Player.debug_invincible = true

	# C036. Tyell_update.gml:115: `!((pc.x - x) * sign8b(hspd))`; `!` is true for every value <= 0.5, so a brick
	# that has gone past him, or whom he ran under and past, turns down as well.
	var t := EnemyTyell.make(2)
	var g := PackedInt32Array()
	g.resize(40 * 40)
	t.solid = g
	t.solid_w = 40
	t.solid_h = 40
	t.place_px(100, 100)
	var pl := Player.new()
	pl.xl = 160
	pl.yt = 200
	t.state = EnemyTyell.St.COUNTDOWN
	t.timer = 0
	t.countdown = 0
	t.tick(pl)
	for i in 5:
		t.tick(pl)
	eq("C036", "setup: it glides right", t.state == EnemyTyell.St.ATK1 and t.hspd > 0 and t.hspd < 128, true)
	pl.xl = 80                                         # Link runs back below it
	t.tick(pl)
	eq("C036", "with Link behind it, it turns down at once", t.state == EnemyTyell.St.ATK2, true)
	t.free()

	# C034. Input.dHeld is latched by PC_update_1.gml:343-346 only when Link has control. Geru_update.gml:75:
	# he puts the shield low when dHeld, else high. Link is knocked back (nothing latched), DOWN is pressed.
	pl.live = true
	var w := EnemyWalker.make("GeruA", 1)
	GameInput.attack_pressed = true
	GameInput.held = GameInput.D
	pl._in_down = false
	w._geru_attack(pl, 1)
	eq("C034", "Geru's shield with DOWN pressed by a Link without control", w.shield_idx, 2)
	pl._in_down = true
	w._geru_attack(pl, 1)
	eq("C034", "and with control", w.shield_idx, 1)
	GameInput.attack_pressed = false
	GameInput.held = 0
	w.free()
	pl.free()

	# C035. Wosu_init2.gml:6-8: facing_dir = sign_(x < the x of the DOOR Link came in by), wherever Link is.
	# _PalcE_17 has two that come back when the view reaches them again (96 and 576, 112). By the door
	# _PalcE_1780 Link starts at 111 * 8 + 8 = 896: both always look right.
	enter(m, "_PalcE_17", "_PalcE_1780")
	settle(m)
	var seen := {}
	var left := 0
	for path in [range(888, 30, -2), range(30, 1000, 2)]:
		for i in path:
			m.player.xl = i
			step(m)
			for n in in_group("enemies"):
				# hspd 0: put there, not stepped yet
				if n is EnemyGround and n.kind == EnemyGround.Kind.WOSU and n.hspd != 0 \
						and not seen.has(n.get_instance_id()):
					seen[n.get_instance_id()] = n.facing
					left += int(n.facing < 0)
	eq("C035", "setup: Wosus came in", seen.size() >= 2, true)
	eq("C035", "of %d Wosus so many look left at first" % seen.size(), left, 0)
