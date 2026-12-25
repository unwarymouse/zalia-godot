extends "base.gd"
## Q14. Audio_update_2.gml:61-73: the half-second fade-in belongs to the one sound that comes back. A track that starts after
## it has its own volume from its first frame.
func run() -> void:
	await boot()
	make_file(1)
	await title_to_select()
	await play_slot(1)
	AudioSets.current = "_SteelCrescent3" if AudioSets.sets().any(func(s): return s.key == "_SteelCrescent3") else "_Wyng"
	note("set " + AudioSets.current)
	var done := 0
	for room in ["_PalcG_36", "_PalcA_1", "_WestA_44", "_TownA_1"]:
		m.stop_music()
		m._music_body_file = ""
		enter(m, room)
		await wait(func(): return m._change_timer <= 0, 90)
		await frames(10)
		if not AudioSets.exc02_asset(m._music_body_file):
			continue
		if m._music_is_intro:
			m._on_intro_finished()
		await frames(30)
		m.play_jingle("_GetSpell")
		await frames(5)
		m.music_player.stop()
		for c in m.music_player.finished.get_connections():
			m.music_player.finished.disconnect(c.callable)
		m._on_jingle_finished()
		await frames(3)
		var was: String = m._music_body_file
		eq("Q14", "%s: setup: the old track comes in slowly" % room, m.music_player.volume_db < -20.0, true)
		m._play_music("_Title")
		if m._music_body_file == was:
			continue
		done += 1
		var want := linear_to_db(OptionsMenu.mus_vol / 10.0 * m._music_body_vol)
		await frames(2)
		eq("Q14", "%s: the next track is at its own volume at once" % room, snappedf(m.music_player.volume_db, 0.01), snappedf(want, 0.01))
		await frames(60)
		eq("Q14", "%s: and stays there" % room, snappedf(m.music_player.volume_db, 0.01), snappedf(want, 0.01))
	eq("Q14", "setup: at least one case", done > 0, true)
	AudioSets.current = "_Default"
