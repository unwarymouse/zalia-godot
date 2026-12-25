extends "base.gd"
## C019 C020 C021 C050
## Link's sword lies on the item: SwordHB is a value the item reads (GOB_body_collide_pc_sword).
func strike(m: Node, it: ItemPickup, ticks: int) -> int:
	m.player.live = true
	for i in ticks:
		m.player._hb_sword = it.body_box().grow(2)
		it.tick(m.player)
		if it.collected or it.rising:
			return i + 1
	return -1


func jars() -> Array:
	return in_group("enemies").filter(func(n): return n is ItemPickup and n.item_type == "_JAR" and not n.collected)


func run() -> void:
	var m := boot_main()
	Player.debug_invincible = true
	Player.spells_active = 0

	# C019. Item_update_1.gml:168-176: a jar of version 2 or 4 is remembered nowhere but in this visit
	# (version 1 or 3: in f.dm_jars, which g_Room_Start.gml:437 empties at an area change).
	enter(m, "_EastA_2A")
	settle(m)
	eq("C019", "setup: the jar of _EastA_2A", jars().size(), 1)
	if jars().size() > 0:
		eq("C019", "setup: struck", strike(m, jars()[0], 5) > 0, true)
	enter(m, "_WestA_44")
	settle(m)
	enter(m, "_EastA_2A")
	settle(m)
	eq("C019", "it is back at the next visit", jars().size(), 1)

	# C020. SpawnByStab_update.gml:119-131: the jar gets stun_timer 24; Item_update.gml:30 takes no stab before
	# that has run out (the object manager counts it down once a frame, before the step).
	# Only on screen (GOB_update_2.gml), so Link walks up to the statue from the exit next to it.
	Player.debug_invincible = true
	enter(m, "_PalcA_00", "_PalcA_0020")
	settle(m)
	step(m, 200, GameInput.R)
	step(m, 3)
	Player.debug_invincible = false
	var st: StabStatue = null
	for n in in_group("enemies"):
		if n is StabStatue and n.ver == 1:
			st = n
	eq("C020", "setup: a statue in _PalcA_00", st != null, true)
	if st != null:
		var old := jars()
		st.force_stab(m.player)
		step(m, 1)                 # SpawnByStab_update.gml:43-46: the reward comes in the next step
		var made := jars().filter(func(j): return not j in old)
		eq("C020", "setup: it leaves a jar", made.size(), 1)
		if made.size() > 0:
			# C050. Item_init.gml:3: depth -15, in front of the room; the port's layer for it.
			eq("C050", "the statue's jar is drawn in front of the room (z %d)" % made[0].z_index, made[0].z_index > 0, true)
			var t := strike(m, made[0], 40)
			eq("C020", "the same swing does not take it (taken on tick %d)" % t, t >= 23, true)

	# C050, the bag an enemy leaves
	enter(m, "_WestA_44")
	settle(m)
	var had := in_group("enemies")
	for n in had:
		if n is EnemyWalker:
			n._drop_type = "_PBAG"
			n._drop_ver = 1
			n._spawn_drop()
			break
	var bags := in_group("enemies").filter(func(n): return n is ItemPickup and not n in had)
	eq("C050", "setup: a bag dropped", bags.size() > 0, true)
	if bags.size() > 0:
		eq("C050", "it is drawn in front of the room (z %d)" % bags[0].z_index, bags[0].z_index > 0, true)

	# C021. Item_init_2.gml:19-22: with the second cucco item active the key of _PalcF_13 (448,96) starts at
	# y 56: read below.
	Player.spells_learned |= 8
	Player.cucco2_acquired = true
	Player.cucco2_option = true
	Player.cucco2_active = true
	enter(m, "_PalcF_13")
	var y := -1
	for n in in_group("enemies"):
		if n is ItemPickup and n.item_type == "_KEY":
			y = int(n.position.y)
	eq("C021", "the key of _PalcF_13 starts higher", y, 56)
	Player.cucco2_active = false
