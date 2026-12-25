extends "base.gd"
## OWN_ERRORS (a wrong file may be reported)
## Q10. A save file of right JSON with a wrong type in one field: the rest of the file loads, the field gets a value of its
## own type, nothing is left of the game played before. Missing and additional fields: the same.
func used() -> void:
	SaveGame.mark_explored("_A", 1)
	SaveGame.mark_consumed("_A", 1)
	SaveGame.mark_spell_seq_done("_A", 1)
	SaveGame.is_explored("_A", 1)


func run() -> void:
	played_file(1, 1234)
	SaveGame.file_start_puzzles(5, false)
	SaveGame.mark_consumed("_WestA_00", 2)
	SaveGame.mark_explored("_PalcA_D", 1)
	SaveGame.set_barrier_state("_PalcG_1", 1, 3)
	Player.keys_by_dungeon = {1: 2}
	SaveGame.save("WestA_000")
	var g: Dictionary = JSON.parse_string(read_text(SaveGame.slot_path(1)))
	note("%d fields" % g.size())
	var missing := []
	var wrong := {}
	var left := []
	var n := 0
	for k in g:
		var d := g.duplicate(true)
		d.erase(k)
		for v in [&"gone", null, "abc", [], [1], {}, {"x": null}, {"x": [1]}, {"x": {}}, -5, true]:
			if v is StringName:
				d.erase(k)
			else:
				d[k] = v
			write_text(SaveGame.slot_path(1), JSON.stringify(d))
			SaveGame.quests = {"OTHER": true}
			Player.lives = 77
			errs.take()
			SaveGame.read_slot_card(1)
			RandoInfo.settings_of(1)
			SaveGame.slot_seeds(1)
			var r := SaveGame.load_save()
			used()
			n += 1
			var e := errs.take()
			if not e.is_empty() or (r != "WestA_000" and k != "scene"):
				if v is StringName:
					missing.append(k)
				else:
					wrong[k] = int(wrong.get(k, 0)) + 1
			if SaveGame.quests.has("OTHER") or (Player.lives == 77):
				if not k in left:
					left.append(k)
	note("%d loads" % n)
	eq("Q10", "a missing field: errors at", missing, [])
	eq("Q10", "a field of a wrong type: errors at", wrong.keys(), [])
	eq("Q10", "something of the game played before is left, field", left, [])
	# an unknown field changes nothing
	var x := g.duplicate(true)
	x["nonsense"] = {"a": [1]}
	write_text(SaveGame.slot_path(1), JSON.stringify(x))
	SaveGame.load_save()
	eq("Q10", "an unknown field: the file loads", [Player.xp, Player.atk_level], [1234, 8])
	# the whole file is something else
	for t in ["[1,2]", "5", "\"hi\"", "true", "null", "", "   "]:
		write_text(SaveGame.slot_path(1), t)
		DirAccess.remove_absolute(SaveGame.slot_path(1) + ".bak")     # else the earlier copy is loaded (Q01, Q02)
		errs.take()
		var r2 := SaveGame.load_save()
		eq("Q10", "the file is %s: no error, no scene" % (t if t.strip_edges() else "blank"), [errs.take(), r2], [[], ""])
	# a huge number where a list belongs: it must not count up to it
	for f in ["boulder_order", "boulder_dialogue"]:
		x = g.duplicate(true)
		x[f] = 3000000
		write_text(SaveGame.slot_path(1), JSON.stringify(x))
		var t0 := Time.get_ticks_msec()
		SaveGame.load_save()
		eq("Q10", "%s = 3000000: list length" % f, (SaveGame.boulder_order if f == "boulder_order" else SaveGame.boulder_dialogue).size() < 100, true)
		note("%s took %d ms" % [f, Time.get_ticks_msec() - t0])
