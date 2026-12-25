extends "base.gd"
## OWN_ERRORS
## Q15. The ending to the title (Cutscene_GameEnd_1B_update.gml:429-574 -> goto_title_rm.gml): Start saves the second quest in
## the same slot and the title comes up, without an error on the way.
func run() -> void:
	m = boot_main()
	played_file(1, 4000)
	Player.skills = 3
	Player.spells_learned = 255
	SaveGame.save("WestA_000")
	enter(m, "_WestA_3B")
	settle(m, 60)
	var cs = null
	for i in 400:
		for g in ["cutscenes", "cutscenes_late", "enemies"]:
			for n in in_group(g):
				if n is CutsceneGameEnd1B:
					cs = n
		if cs != null:
			break
		step(m)
	eq("Q15", "setup: the ending runs", cs != null, true)
	cs.timer = 0
	cs.sub_state = cs.Sub.RPLY_1A                      # "THE END" stands; a full run gives the same
	errs.take()
	key(KEY_ENTER, true)
	var n := 0
	while m.mode == m.Mode.SIDE_SCROLL and n < 600:
		step(m)
		n += 1
		key(KEY_ENTER, false)
	eq("Q15", "script errors on the way out", errs.take(), [])
	step(m, 30)
	await process_frame
	eq("Q15", "the title is up", m.mode == m.Mode.TITLE and m._title != null, true)
	var j = JSON.parse_string(read_text(SaveGame.slot_path(1)))
	eq("Q15", "the file is in its second quest, with what he keeps", [int(j.quest_num), int(j.atk), int(j.skills), int(j.spells), int(j.xp), int(j.items)],
		[2, 8, 3, 255, 4000, 0])
	eq("Q15", "script errors on the title", errs.take(), [])
