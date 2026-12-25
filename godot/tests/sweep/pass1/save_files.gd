extends "base.gd"
## C015 C016 C017 C018 C059 C091 C092: what a save file keeps.
func fresh(slot: int, setts := {}, seed_ := 777, quest := 1) -> void:
	SaveGame.current_slot = slot
	SaveGame.register_slot(slot, "TESTER  ", quest, setts, {1: seed_, 2: seed_ ^ 0xFFFFFFFF})
	if not setts.is_empty():
		RandoGen.generate_for_slot(slot, seed_, [quest], setts, false)
	SaveGame.load_save()


func run() -> void:
	var m := boot_main()
	Player.debug_invincible = true
	fresh(1)

	# C059. Kakusu_update_defeated.gml:6-9 stores the sprite type (2 = the seated one);
	# file_load.gml:53-54 reads the map back as it was.
	SaveGame.defeat_kakusu("_TestRoom", 1, 2)
	SaveGame.defeat_kakusu("_TestRoom", 2, 0)
	var was := SaveGame.kakusu.duplicate(true)
	SaveGame.save("")
	SaveGame.load_save()
	for k in was:
		eq("C059", "kakusu record %s after a load" % k, SaveGame.kakusu.get(k), was[k])

	# C015. file_save.gml:60-86 does not write f.dm_challenges; set_save_props_def.gml:39 clears it.
	# So the block puzzle of _PalcF_1E is unsolved again after a load.
	enter(m, "_PalcF_1E")
	settle(m)
	var c: ChallengeBlockConfig = null
	for n in in_group("enemies"):
		if n is ChallengeBlockConfig:
			c = n
	eq("C015", "setup: the block puzzle stands in _PalcF_1E", c != null, true)
	if c != null:
		for i in ChallengeBlockConfig.ROWS:
			for j in ChallengeBlockConfig.CLMS:
				var at: int = ((c.yt >> 3) + (i << 1)) * c.world_ref.w + (c.xl >> 3) + (j << 1)
				c.world_ref.break_tiles[at] = 160 if ChallengeBlockConfig.config_bit(j, i) == 1 else 0
		c.tick(m.player)
		eq("C015", "setup: solved", c.complete, true)
	SaveGame.save("")
	SaveGame.load_save()
	enter(m, "_PalcF_1E")
	var solved := false
	for n in in_group("enemies"):
		if n is ChallengeBlockConfig:
			solved = n.complete
	eq("C015", "unsolved after save and load", solved, false)

	# C016. file_save.gml:22-37 (_WILL_ELIMINATE): the rando file of the slot is emptied, found hints with it.
	var setts := {"_Randomize_Item_Locations": 1, "_Item_Location_Hint": 1}
	fresh(2, setts)
	eq("C016", "setup: a new file knows no hint", RandoData.hints_recorder.size(), 0)
	RandoData.hints_recorder["_Found_Hint_Num"] = "01"
	RandoData.hints_recorder["_Hint01_Dialogue"] = "OLD GAME HINT"
	RandoData.hints_recorder["_Hint01_Item"] = "_RAFT"
	SaveGame.save("")
	SaveGame.eliminate_slot(2)
	fresh(2, setts, 12345)
	eq("C016", "hints known in the next file of the slot", RandoData.hints_recorder.size(), 0)

	# C017. g_Room_Start.gml:392-415 runs after file_load.gml:170-183 has put this file's costs in:
	# with xp 0 xpNext is the lowest of the three costs of THIS file.
	for sd in [777, 4242]:
		fresh(3, {"_Randomize_Level_Cost": 1}, sd)
		var low := mini(Player.xp_next_for(0), mini(Player.xp_next_for(1), Player.xp_next_for(2)))
		eq("C017", "seed %d: XP for the first level" % sd, Player.xp_next, low)
	fresh(1)
	eq("C017", "a plain file after it", Player.xp_next,
		mini(Player.xp_next_for(0), mini(Player.xp_next_for(1), Player.xp_next_for(2))))

	# C092. file_load.gml:22-27: clamp(value, 1, 9) for the three levels.
	fresh(1)
	Player.atk_level = 12
	SaveGame.save("")
	SaveGame.load_save()
	eq("C092", "attack level is held to 9", Player.atk_level, 9)

	# C018. Cutscene_GameEnd_1B_update.gml:442-476 -> file_save.gml:49-61: the map of the file is read first
	# and only overwritten key by key; "_XP" is not among the keys, so the SAVED xp stays.
	fresh(1)
	Player.xp = 3500
	SaveGame.save("")
	Player.xp = 100                              # won after the last save: lost
	SaveGame.quest2_rollover()
	SaveGame.load_save()
	eq("C018", "setup: quest 2", SaveGame.quest_num, 2)
	eq("C018", "XP at the start of quest 2", Player.xp, 3500)

	# C091. update_Dialogue.gml:52-55: the save house stores xp + pending - drain.
	fresh(1)
	Player.xp = 100
	Player.xp_pending = 50
	Player.xp_drain = 0
	m.house_service("save")
	SaveGame.load_save()
	eq("C091", "XP saved with 50 still coming in", Player.xp, 150)
