extends "base.gd"
## C025 C026 C027 C028 C029 C060 C062
func npcs() -> Array:
	return in_group("enemies").filter(func(n): return n is NPC) + in_group("npcs").filter(func(n): return n is NPC)


func all_npcs(n: Node, out: Array) -> Array:
	for c in n.get_children():
		if c is NPC and not c.is_queued_for_deletion():
			out.append(c)
		all_npcs(c, out)
	return out


func exit_open(m: Node, room: String, nm: String) -> bool:
	return m._exit_open_live(m._find_exit(room, nm))


func run() -> void:
	var m := boot_main()
	Player.debug_invincible = true

	# C026. NPC_init2.gml:165-172: get_ground_y(x, yt, 1, .., 3): one-way ground counts too. In _TownA_7 (tile TownA_005) the
	# man at 576,168 stands on the bridge (its row begins at 200): yt = 200 - 32 = 168.
	enter(m, "_TownA_7")
	settle(m)
	var man: NPC = null
	for n in all_npcs(m, []):
		if n.home_x == 576:
			man = n
	eq("C026", "setup: the man on the bridge of _TownA_7", man != null, true)
	if man != null:
		eq("C026", "he stands on it", man.yt, 168)

	# C025. update_Dialogue.gml:590-601 arms g.StatRestore_timer_hp; update_stat_restore runs in every
	# room, so the refill goes on when Link leaves.
	var healer: NPC = null
	for r in ["_TownA_0", "_TownA_1", "_TownA_2", "_TownA_3", "_TownA_4", "_TownA_6", "_TownA_7", "_TownA_8", "_TownA_9", "_TownA_A"]:
		if not m.spawn_db.rooms.has(r):
			continue
		enter(m, r)
		settle(m)
		for n in all_npcs(m, []):
			if n.is_service and n.house_effect == "life":
				healer = n
		if healer != null:
			break
	eq("C025", "setup: a healer in town", healer != null, true)
	if healer != null:
		Player.HP_MAX = 256
		Player.hp = 16
		healer.entry_open = true
		m.player.xl = healer.door_xc - 8
		m.player.ogr = 0
		GameInput.held = GameInput.U
		healer._service_if_entered(m.player)
		for i in 1500:
			step(m, 1, GameInput.B if i % 8 == 0 else 0)
			if Player.hp > 16 and not DialogueBox.is_open:
				break
		eq("C025", "setup: she heals", Player.hp > 16 and Player.hp < 240, true)
		enter(m, "_WestA_44")
		settle(m)
		var h := Player.hp
		Player.hp = 16
		step(m, 60)
		eq("C025", "the healing goes on after leaving (hp was %d)" % h, Player.hp > 16, true)
		Player.restore_timer_hp = 0

	# C060. update_Dialogue_1a.gml:35-42 sets <town>_Quest_Complete when she sees the quest is done.
	Player.items |= 262144
	SaveGame.quests.erase("_Ruto_Quest_Complete")
	enter(m, "_TownA_4")
	settle(m)
	var lady: NPC = null
	for n in all_npcs(m, []):
		if n.get("quest_id") == "_Ruto_Spell":
			lady = n
	eq("C060", "setup: the lady of _TownA_4 sees the trophy", lady != null and lady._quest_complete(), true)
	if lady != null:
		lady.talk(m.player)
		step(m, 5)
		eq("C060", "_Ruto_Quest_Complete is written", SaveGame.has_quest("_Ruto_Quest_Complete"), true)

	# C027. update_Dialogue.gml:642-668: with the path flag set, ATTACK at the end of the Scroblin's page opens
	# exit <room>00; NPC_init2.gml:264-277: it stays open.
	Player.items |= 512                              # the MASK: NPC_init2.gml:1-5 wants the disguise in Bulblin
	SaveGame.set_quest("_Scroblin_Open_Path")
	enter(m, "_TownB_41")
	settle(m)
	var scrob: NPC = null
	for n in all_npcs(m, []):
		if n.obj_name == "NPC_9" and n.ver == 8:
			scrob = n
	eq("C027", "setup: the Scroblin of _TownB_41", scrob != null, true)
	eq("C027", "setup: the door is shut before he is asked", exit_open(m, "_TownB_41", "_TownB_4100"), false)
	if scrob != null:
		scrob.talk(m.player)
		step(m, 5)
		eq("C027", "setup: he talks", DialogueBox.is_open, true)
		for i in 1500:
			step(m, 1, GameInput.B if i % 8 == 0 else 0)
			if not DialogueBox.is_open:
				break
		eq("C027", "the door opens", exit_open(m, "_TownB_41", "_TownB_4100"), true)
		enter(m, "_WestA_44")
		settle(m)
		enter(m, "_TownB_41")
		settle(m)
		eq("C027", "and is open at the next visit", exit_open(m, "_TownB_41", "_TownB_4100"), true)

	# C028. Zelda_update.gml:41-52 with GameObjectData_Create.gml:765 (HBae = row 45):
	# init_body_hb_data.gml:170-177: x + (32 - 16) / 2 = 8, y + 32 - 2 - 4 = 26, 17 x 5.
	SaveGame.quest_num = 1
	enter(m, "_WestA_00")
	settle(m)
	var z = null
	for n in in_group("zelda"):
		if n.ver == 1:
			z = n
	eq("C028", "setup: the sleeping princess", z != null, true)
	if z != null:
		var p: Player = m.player
		p.live = true
		p._ab = 4
		for row in [["above her", Rect2(z.xl + 12, z.yt + 4, 4, 12), false], ["at her body", Rect2(z.xl + 12, z.yt + 20, 4, 9), true]]:
			p._hb_sword = Rect2(-500, -500, 4, 4)
			z.tick(p)
			p.vspd = 7
			p._hb_sword = row[1]
			p._ab = 4
			z.tick(p)
			eq("C028", "a down stab %s bounces" % row[0], p.vspd != 7, row[2])

	# C029, C062. MiniGameA_update.gml:81-84: the first target comes at viewXC() -+ (viewW_() + 8); viewW_ is
	# HALF the view (240). GameObjectData_Create.gml:499: body row 1 = 2,3 12+1 x 10+1.
	enter(m, "_TownA_90")
	settle(m)
	var g := MiniGameA.new()
	g.setup(m, 1, 0)
	m.add_child(g)
	var tg = null
	for i in 3000:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		g.tick(m.player)
		if g._targets.size() > 0:
			tg = g._targets[0]
			break
	eq("C029", "setup: the first target", tg != null, true)
	if tg != null:
		var d := absi(tg.xl() + 8 - g.stand_x)
		eq("C029", "it starts outside the 480 px view (distance %d, original 248)" % d, d >= 240, true)
		var b: Rect2 = tg.box()
		eq("C062", "its body", str(Rect2i(int(b.position.x) - tg.xl(), int(b.position.y) - tg.yt(), int(b.size.x), int(b.size.y))),
			str(Rect2i(2, 3, 13, 11)))
