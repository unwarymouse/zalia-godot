extends "base.gd"
## C005 C006 C007 C008 C009 C010 C011: what a room entry sets, keeps and clears.
func octoroks() -> Array:
	return in_group("enemies").filter(func(n): return n is EnemyWalker and n.kind == EnemyWalker.Kind.OCTOROK \
		and n.dstate == GameObj.DState.NORMAL)


func run() -> void:
	var m := boot_main()
	Player.debug_invincible = true

	# C005. g_Room_Start.gml:98-110: the area is the first 7 letters of the ROOM name. Octorok_init2.gml:32-39:
	# in _EastA_ HP_IDX 8 (init_data_hp: 12), XP_IDX 12 (init_data_xp: 20). `_EastA_11` stands on tile WestA_239.
	enter(m, "_EastA_11")
	settle(m)
	var o := octoroks()
	eq("C005", "setup: Octoroks in _EastA_11", o.size() > 0, true)
	for n in o.slice(0, 1):
		eq("C005", "Octorok HP in _EastA_11", n.max_hp, 12)
		eq("C005", "Octorok XP in _EastA_11", n.xp_award, 20)
	# the other way round: `_WestA_44` stands on tile EastA_255 and is not _EastA_
	enter(m, "_WestA_44")
	settle(m)
	for n in octoroks().slice(0, 1):
		eq("C005", "Octorok XP in _WestA_44 is not the eastern one", n.xp_award != 20, true)

	# C007. g_Room_Start.gml:431-438: the killed come back when the AREA NAME differs from the one before (_C2);
	# the overworld (room C) leaves area_name as it is (:96-112), and _C4 needs a dungeon or a town.
	enter(m, "_EastA_11")
	settle(m)
	var before := octoroks().size()
	for n in octoroks().slice(0, 1):
		n.die_start()
	step(m, 150)
	eq("C007", "setup: one Octorok is dead", octoroks().size() < before or before == 0, true)
	m._travel_to_ow(m._find_exit("_EastA_11", "_EastA_1120"))
	step(m, 5)
	m._travel_from_ow("_EastA_11", "_EastA_1120")
	settle(m)
	eq("C007", "it is still dead after a trip over the overworld", octoroks().size(), before - 1)
	m._travel_to_ow(m._find_exit("_EastA_11", "_EastA_1120"))
	step(m, 5)
	m._travel_from_ow("_WestA_44", "_WestA_4410")
	settle(m)
	m._travel_to_ow(m._find_exit("_WestA_44", "_WestA_4410"))
	step(m, 5)
	m._travel_from_ow("_EastA_11", "_EastA_1120")
	settle(m)
	eq("C007", "it is back after a visit to another area", octoroks().size(), before)

	# C006. g_Room_Start.gml:720-731: side-scroll room to the SAME room keeps the spells, to another clears them.
	enter(m, "_DthMt_D", "_DthMt_D20")
	settle(m)
	Player.spells_active = 1
	enter(m, "_DthMt_D", "_DthMt_D10")
	settle(m)
	eq("C006", "PROTECT stays on from a room into itself", Player.spells_active & 1, 1)
	Player.spells_active = 1
	enter(m, "_WestA_44")
	settle(m)
	eq("C006", "and ends in another room", Player.spells_active & 1, 0)

	# C009. data_spawn.gml:17-23: x + 3 for _KEY, _1UP, _PBAG, _JAR. _PalcC_4: key authored at 384, bag at 608.
	enter(m, "_PalcC_4")
	settle(m)
	for n in in_group("enemies"):
		if n is ItemPickup and n.item_type == "_KEY":
			eq("C009", "the key of _PalcC_4", int(n.position.x), 384 + 3)
		elif n is ItemPickup and n.item_type == "_PBAG":
			eq("C009", "the P-bag of _PalcC_4", int(n.position.x), 608 + 3)

	# C010. Exit_construct.gml:43-62: `open` starts as authored (0) in every file; only the quest flag of THIS
	# file opens the door. _WestA_4000 (_FastTravel03_Open), arriving through it opens it.
	var door: Dictionary = m._find_exit("_WestA_40", "_WestA_4000")
	SaveGame.quests.erase("_FastTravel03_Open")
	eq("C010", "setup: the door is shut", m._exit_open_live(door), false)
	enter(m, "_WestA_40", "_WestA_4000")
	settle(m)
	eq("C010", "setup: arriving through it opens it", m._exit_open_live(m._find_exit("_WestA_40", "_WestA_4000")), true)
	SaveGame.quests.erase("_FastTravel03_Open")           # another file
	eq("C010", "shut again for a file without the flag",
		m._exit_open_live(m._find_exit("_WestA_40", "_WestA_4000")), false)

	# C011. g_Room_Start.gml:214-238 (file select -> next-life screen).
	m.spell_ready = 16
	PauseMenu.spell_selected = 16
	Player.restore_timer_hp = 100
	Player.restore_timer_mp = 100
	m.file_run_start_resets()
	m.start_run_at("_WestA_0000")
	eq("C011", "no spell is queued at a file start", m.spell_ready, 0)
	eq("C011", "the spell cursor is on PROTECT", PauseMenu.spell_selected, 1)
	eq("C011", "no HP refill runs on", Player.restore_timer_hp, 0)
	eq("C011", "no MP refill runs on", Player.restore_timer_mp, 0)

	# C008. GameObject_create.gml:65-79: an item without `_Hold_Item` (KEY, JAR, PBAG) takes the costume off.
	# _TownA_63 is a house of a costume town and holds a P-bag (ItmF0 ver 4).
	Halloween.enabled = true
	enter(m, "_TownA_63")
	settle(m)
	eq("C008", "setup: a bag lies in _TownA_63",
		in_group("enemies").any(func(n): return n is ItemPickup and n.item_type == "_PBAG"), true)
	eq("C008", "Link has no costume there", m.player.disguise_enabled, false)
	enter(m, "_TownA_5")
	settle(m)
	eq("C008", "in a street without an item he keeps it", m.player.disguise_enabled, true)
