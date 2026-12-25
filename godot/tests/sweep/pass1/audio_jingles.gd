extends "base.gd"
## C013. aud_play_sound.gml:25-44: a jingle stops the room music and plays; :46 it plays whatever its file type is.
func run() -> void:
	var m := boot_main()
	enter(m, "_TownA_0")
	settle(m)
	for set_name in ["_Default", "_Zelda1", "_SteelCrescent2"]:
		AudioSets.current = set_name
		for theme in ["_GetItem01", "_GetItem02", "_LevelUp", "_SaveGame", "_GetSpell", "_Fanfare", "_GameClear", "_WakeZelda"]:
			if not GameAudio.is_jingle(theme):
				continue
			var s := GameAudio.resolve_stream(theme)
			if s == null:
				note("%s %s has no file" % [set_name, theme])
				continue
			m._play_music("_Saria")
			GameAudio.play(theme, m)
			eq("C013", "%s %s (%s) sounds" % [set_name, theme, s.resource_path.get_file()],
				m.music_player.stream == s and m.music_player.playing, true)
	AudioSets.current = "_Default"
