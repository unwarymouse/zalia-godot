extends "base.gd"
## C038 C039 C040 C041 C042
func run() -> void:
	var m := boot_main()
	Player.debug_invincible = true
	# C039. set_rm_data.gml:311-319 writes <room>_Music, Audio_Room_Start.gml:26 reads it by ROOM.
	# RoomData: _TownA_B2 a basement, _TownB_41 a house; the tile file's own room is another one.
	Player.items |= 512
	for row in [["_TownA_B2", "_Basement01"], ["_WestA_41", "_Battle1"], ["_TownB_41", "_House01"]]:
		enter(m, row[0])
		settle(m)
		eq("C039", "music of %s" % row[0], m._music_theme, row[1])

	# C040. Audio_Create.gml:2210-2212 (_Minigame01) and :2463-2465 (_WakeZelda2) both have a track.
	for t in ["_Minigame01", "_WakeZelda2"]:
		m._play_music("_Saria")
		m._change_timer = 0
		m._play_music(t)
		eq("C040", "%s plays" % t, m.music_player.playing, true)

	# C041. Audio_update_2.gml:36-53: <theme>_Intro_CanPlay goes to 0 when the intro is played, and
	# Audio_Room_Start.gml:187-219 sets _Overworld_Standard's back only at file select / CONTINUE.
	m._play_music("_Saria")
	m._play_music("_Overworld_Standard")
	eq("C041", "setup: the first overworld entry has the intro", m._music_is_intro, true)
	m._play_music("_Saria")
	m._play_music("_Overworld_Standard")
	eq("C041", "the second one starts with the body", m._music_is_intro, false)

	# C042. aud_play_sound.gml:45-49 stops only the SAME sound, never another one.
	GameAudio.play("_PC_Death", m)
	eq("C042", "setup: the death sound plays", GameAudio.is_playing("_PC_Death"), true)
	for t in ["_Stab", "_StrikeEnemy", "_HitShield", "_BlockBreak", "_StrikeSolid", "_EnemyDeath",
			"_WalkWater01", "_WalkWater02", "_OpenGUI"]:
		GameAudio.play(t, m)
	eq("C042", "it still plays after 9 other sounds", GameAudio.is_playing("_PC_Death"), true)

	# C038. PC_update_death.gml:6 stops the music; the death rooms have another body, so
	# Audio_Room_Start.gml:139-164 starts the room's theme afresh.
	enter(m, "_WestA_44")
	settle(m)
	eq("C038", "setup: music in _WestA_44", m.music_player.playing, true)
	Player.debug_invincible = false
	Player.lives = 3
	m.player.hp = 0
	m.player.is_dead = true
	m.player.stun_timer = 0
	step(m, 3)
	eq("C038", "setup: the death screen is up", m._menus.death_screen.phase != 0, true)
	for i in 900:
		step(m)
		if i > 30 and m._menus.gui_state == 0 and m.player != null and m._change_timer <= 0:
			break
	settle(m)
	eq("C038", "setup: Link is back", m.current_room + " " + str(Player.lives), "_WestA_44 2")
	eq("C038", "the room music plays again", m.music_player.playing, true)
