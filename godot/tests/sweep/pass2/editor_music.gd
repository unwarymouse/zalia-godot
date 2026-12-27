extends "res://tests/sweep/pass2/editor_values.gd"
## The button for the music of a room (MusicPreview, tab "Room"). What it plays is held against the player of the game.

const SETS := "res://data/audio_sets.json"
const BOSS := "mus_Wyng1_BossBattle01.wav"     # has its intro in the same file: only what comes after it is repeated
var panel: RoomPanel


func run() -> void:
	await fresh()
	panel = ed._panels[3]
	await one_room()
	as_the_game()
	await a_part_of_a_file()
	loudness()
	await another_choice()
	await same_track_other_loudness()
	await own_tracks()
	await damaged_with_a_name_of_the_game()
	await odd_values()
	await nothing_to_hear()
	await another_adventure()
	await done()


func theme_of(room: String) -> String:
	return str(ed.p.at(RoomBook.MUSIC, ["rooms", room]))


func file_of(theme: String) -> String:
	return str(ed.p.at(RoomBook.MUSIC, ["themes", theme, "file"]))


func one_room() -> void:
	ed.open_room("_PalcA_3")
	await tab(3)
	await frames(3)
	var b := panel._hear_button.get_global_rect()
	var list := (panel._hear_button.get_parent().get_child(0) as Control).get_global_rect()
	eq("MUSIC", "the button is in the tab, beside the list, which has most of the room", [panel.get_global_rect().encloses(b), b.position.x >= list.end.x, b.position.y == list.position.y, list.size.x > b.size.x * 2], [true, true, true, true])
	await click(await at_mid(panel._hear_button))
	eq("MUSIC", "a click: the track of the room plays, over and over", [panel.hear.playing, panel.hear.stream is AudioStreamOggVorbis and panel.hear.stream.loop, panel._hear_button.text], [true, true, "Stop"])
	eq("MUSIC", "... the one that the table names", panel.hear.file, file_of(theme_of("_PalcA_3")))
	await click(await at_mid(panel._hear_button))
	eq("MUSIC", "a second click stops it", [panel.hear.playing, panel._hear_button.text], [false, "Play"])
	panel.play_music()
	await tab(0)
	eq("MUSIC", "another tab stops it", panel.hear.playing, false)
	await tab(3)
	eq("MUSIC", "... and the button says so", panel._hear_button.text, "Play")
	panel.play_music()
	ed.open_room("_WestA_3")
	await frames(3)
	eq("MUSIC", "another room stops it", [panel.hear.playing, panel._hear_button.text], [false, "Play"])
	panel.play_music()
	eq("MUSIC", "... and has its own", [panel.hear.playing, panel.hear.file], [true, file_of(theme_of("_WestA_3"))])
	ed.open_values(0)
	await frames()
	eq("MUSIC", "a page stops it", panel.hear.playing, false)
	ed.close_values()
	await frames()
	panel.play_music()
	ed.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	eq("MUSIC", "another window, such as the game that is started from here, stops it", [panel.hear.playing, panel._hear_button.text], [false, "Play"])
	eq("MUSIC", "a theme that does not exist, and none", [panel.hear.hear(ed.p, "_Nothing"), panel.hear.hear(ed.p, "")], [false, false])
	eq("MUSIC", "nothing in the adventure is changed", ed.p.unsaved(), false)


## What the game does with a theme whose intro was heard: volume, length, loop and where it starts
func in_game(theme: String) -> Array:
	var m: Node = load("res://scripts/main.gd").new()
	m.music_db = ed.p.data(RoomBook.MUSIC)
	m.music_player = AudioStreamPlayer.new()
	get_root().add_child(m.music_player)
	OptionsMenu.load_prefs()
	m._intro_consumed[theme] = true
	m._start_music(theme)
	if m._music_is_intro:                      # the title screen always has it
		m._on_intro_finished()
	var out := heard(m.music_player)
	m.music_player.free()
	m.free()
	OptionsMenu.mus_vol = 5                    # the editor does not read the options by itself
	return out


func heard(a: AudioStreamPlayer) -> Array:
	var s := a.stream
	return [a.playing, snappedf(a.volume_db, 0.01), snappedf(s.get_length(), 0.01), s.loop if s is AudioStreamOggVorbis else [s.loop_mode, s.loop_begin, s.loop_end], snappedf(a.get_playback_position(), 0.1)]


func as_the_game() -> void:
	var off := {}
	var n := 0
	for t: String in ed.p.at(RoomBook.MUSIC, ["themes"]):
		n += 1
		var there := panel.hear.hear(ed.p, t)
		var here := heard(panel.hear)          # at once: the place where it is goes on by the clock
		var game := in_game(t)
		if not there or here != game:
			off[t] = [here, game]
	panel.hear.stop()
	eq("MUSIC", "%d themes: loop, loudness and start are those of the game" % n, [off, n > 30], [{}, true])


func a_part_of_a_file() -> void:
	var w: Array = ed.p.at(SETS, ["loop_windows", BOSS])
	ed.p.put(RoomBook.MUSIC, ["themes", "_Boss01", "file"], BOSS)
	panel.hear.hear(ed.p, "_Boss01")
	var here := heard(panel.hear)
	eq("MUSIC", "a file with its intro in it begins after that, as in the game", [here, here[-1]], [in_game("_Boss01"), snappedf(w[0], 0.1)])
	panel.hear.seek(w[0] + w[1] - 0.05)
	var end := Time.get_ticks_msec() + 500     # sound goes by the clock, frames do not here
	while Time.get_ticks_msec() < end:
		await process_frame
	var at := panel.hear.get_playback_position()
	eq("MUSIC", "... and goes back to there at its end (%.2f)" % at, at > w[0] and at < w[0] + 5, true)
	var last := "mus_Wyng1_Credits.ogg"
	ed.p.put(RoomBook.MUSIC, ["themes", "_Boss01", "file"], last)
	panel.hear.hear(ed.p, "_Boss01")
	here = heard(panel.hear)
	eq("MUSIC", "the one track that is not repeated", [here, panel.hear.stream.loop], [in_game("_Boss01"), false])
	panel.hear.stop()
	ed.p.undo()
	ed.p.undo()


func options_say(volume: int) -> void:
	var f := FileAccess.open(OptionsMenu.prefs_path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"_volume_music": volume}))
	f.close()


func loudness() -> void:
	var t := "_Overworld_Standard"             # 0.9 in the table
	for v in [[5, 0.45], [10, 0.9], [2, 0.18]]:
		options_say(v[0])
		panel.hear.hear(ed.p, t)
		var here := heard(panel.hear)
		eq("MUSIC", "options at %d: as loud as in the game" % v[0], [snappedf(panel.hear.volume_linear, 0.001), here], [v[1], in_game(t)])
	panel.hear.stop()
	options_say(0)
	panel.play_music()
	eq("MUSIC", "music off in the options: it says why nothing is to be heard", "options" in ed._status.text, true)
	panel.play_music()
	DirAccess.remove_absolute(OptionsMenu.prefs_path)


## The list, used while a track plays
func another_choice() -> void:
	var p := ed.p
	var room := ed.view.room
	var first := file_of(theme_of(room))
	panel.play_music()
	var s := panel.hear.stream
	p.put(RoomBook.MUSIC, ["rooms", room], "_Dungeon7")
	await frames(3)
	eq("MUSIC", "another music for the room is heard at once", [panel.hear.playing, panel.hear.file, panel._hear_button.text], [true, file_of("_Dungeon7"), "Stop"])
	p.undo()
	await frames(3)
	eq("MUSIC", "Undo: the one before", [panel.hear.playing, panel.hear.file], [true, first])
	s = panel.hear.stream
	p.put(RoomBook.MUSIC, ["rooms", room], "_Overworld_DeathMountain")
	await frames(3)
	eq("MUSIC", "another theme with the same track: it goes on", [first == file_of("_Overworld_DeathMountain"), panel.hear.playing, panel.hear.stream == s], [true, true, true])
	p.put(RoomBook.MUSIC, ["rooms", room], "")
	await frames(3)
	eq("MUSIC", "none: silence", [panel.hear.playing, panel._hear_button.text], [false, "Play"])
	p.undo()
	p.undo()
	await frames(3)
	eq("MUSIC", "Undo does not start what was stopped", panel.hear.playing, false)


## The choice, the table and Undo, while a track plays: it goes on, as loud as the table says now.
func same_track_other_loudness() -> void:
	var p := ed.p
	var room := ed.view.room
	var loud := func() -> float: return snappedf(panel.hear.volume_linear, 0.001)
	p.put(RoomBook.MUSIC, ["themes", "_Mine"], {"file": file_of(theme_of(room)), "vol": 0.1, "intro": null})
	panel.play_music()
	var s := panel.hear.stream
	var got := [loud.call()]
	p.put(RoomBook.MUSIC, ["rooms", room], "_Mine")
	await frames(3)
	got.append(loud.call())
	p.put(RoomBook.MUSIC, ["themes", "_Mine", "vol"], 0.6)
	await frames(3)
	got.append(loud.call())
	p.undo()
	await frames(3)
	got.append(loud.call())
	eq("MUSIC", "the same track with another loudness: chosen, changed in the table, Undo", [got, panel.hear.playing, panel.hear.stream == s], [[0.45, 0.05, 0.3, 0.05], true, true])
	panel.play_music()
	p.undo()
	p.undo()
	await frames(3)


func put_track(n: String, bytes: PackedByteArray) -> void:
	DirAccess.make_dir_recursive_absolute(mod_dir + "/assets/music")
	var f := FileAccess.open(mod_dir + "/assets/music/" + n, FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()


func seconds() -> float:
	return snappedf(panel.hear.stream.get_length(), 0.1)


## Tracks in the folder of the adventure, put there while the editor is open
func own_tracks() -> void:
	var room := ed.view.room
	var own := file_of(theme_of(room))
	var short := FileAccess.get_file_as_bytes("res://assets/sounds/mus_GetItem01.ogg")
	var short_s := snappedf(AudioStreamOggVorbis.load_from_buffer(short).get_length(), 0.1)
	panel.play_music()
	var before := seconds()
	panel.play_music()
	put_track("mine.ogg", short)
	ed.p.put(RoomBook.MUSIC, ["themes", "_Mine"], {"file": "mine.ogg", "vol": 0.5, "intro": null})
	ed.p.put(RoomBook.MUSIC, ["rooms", room], "_Mine")
	await frames(3)
	panel.play_music()
	eq("MUSIC", "a track of the adventure, new since it was opened", [panel.hear.playing, panel.hear.file, seconds(), panel.hear.stream.loop, snappedf(panel.hear.volume_linear, 0.01)], [true, "mine.ogg", short_s, true, 0.25])
	panel.play_music()
	ed.p.undo()
	ed.p.undo()
	await frames(3)
	put_track(own, short)
	panel.play_music()
	eq("MUSIC", "one with the name of a track of the game takes its place", [seconds(), before == short_s], [short_s, false])
	panel.play_music()
	ModFiles.set_roots([mod_dir])              # as after opening the adventure again
	panel.play_music()
	var here := heard(panel.hear)
	eq("MUSIC", "... also when the game's loader knows it", [seconds(), here], [short_s, in_game(theme_of(room))])
	panel.play_music()
	DirAccess.remove_absolute(mod_dir + "/assets/music/" + own)
	panel.play_music()
	eq("MUSIC", "... taken away again: that of the game", [panel.hear.playing, seconds()], [true, before])
	panel.play_music()


## A sound file without any sound in it: it counts as damaged, and the engine does not complain.
func empty_wav() -> PackedByteArray:
	return "RIFF".to_utf8_buffer() + PackedByteArray([36, 0, 0, 0]) + "WAVEfmt ".to_utf8_buffer() + PackedByteArray([16, 0, 0, 0, 1, 0, 1, 0, 0x44, 0xAC, 0, 0, 0x88, 0x58, 1, 0, 2, 0, 16, 0]) + "data".to_utf8_buffer() + PackedByteArray([0, 0, 0, 0])


## The game plays its own track then. So does the button, but the person has to know that it is not theirs.
func damaged_with_a_name_of_the_game() -> void:
	var room := ed.view.room
	var n := "mus_Z1_GameClear.wav"
	ed.p.put(RoomBook.MUSIC, ["themes", "_Mine"], {"file": n, "vol": 1.0, "intro": null})
	ed.p.put(RoomBook.MUSIC, ["rooms", room], "_Mine")
	await frames(3)
	ed.say("")
	panel.play_music()
	eq("MUSIC", "setup: a track of the game, and nothing to say", [panel.hear.playing, ed._status.text], [true, ""])
	panel.play_music()
	put_track(n, empty_wav())
	for known in [false, true]:                # put there since the adventure was opened, or there already
		if known:
			ModFiles.set_roots([mod_dir])
		for time in 2:
			ed.say("")
			panel.play_music()
			eq("MUSIC", "a damaged track with the name of one of the game: that one plays, and it is said (%s, %d)" % [known, time + 1], [panel.hear.playing, n in ed._status.text, "damaged" in ed._status.text], [true, true, true])
			panel.play_music()
	DirAccess.remove_absolute(mod_dir + "/assets/music/" + n)
	ed.say("")
	panel.play_music()
	eq("MUSIC", "... taken away: nothing to say any more", [panel.hear.playing, ed._status.text], [true, ""])
	panel.play_music()
	ed.p.undo()
	ed.p.undo()


## Tables written by hand
func odd_values() -> void:
	var n := file_of("_Boss01")
	var off := []
	for vol in [null, [1], {"a": 1}, "loud", true]:
		ed.p.put(RoomBook.MUSIC, ["themes", "_Mine"], {"file": n, "vol": vol, "intro": null})
		if [panel.hear.hear(ed.p, "_Mine"), snappedf(panel.hear.volume_linear, 0.001)] != [true, 0.5]:
			off.append(vol)
		await frames(3)
		ed.p.undo()
	eq("MUSIC", "a loudness that is no number: as without one", off, [])
	off = []
	for window in [null, "text", 5, {"a": 1}, [], [5], [1, "x"], [null, 2], [1, 2, 3]]:
		ed.p.put(SETS, ["loop_windows", n], window)
		if [panel.hear.hear(ed.p, "_Boss01"), snappedf(panel.hear.get_playback_position(), 0.1)] != [true, 0.0]:
			off.append(window)
		await frames(3)                        # it is looked at in each frame
		ed.p.undo()
	eq("MUSIC", "a part to repeat that is not two numbers: the whole file", off, [])
	panel.hear.stop()


func nothing_to_hear() -> void:
	var room := ed.view.room
	ed.p.put(RoomBook.MUSIC, ["themes", "_Mine"], {"file": "gone.ogg", "vol": 1.0, "intro": null})
	ed.p.put(RoomBook.MUSIC, ["rooms", room], "_Mine")
	await frames(3)
	panel.play_music()
	eq("MUSIC", "a file that is not there: its name is said", [panel.hear.playing, panel._hear_button.text, "gone.ogg" in ed._status.text], [false, "Play", true])
	put_track("gone.wav", empty_wav())
	ed.p.put(RoomBook.MUSIC, ["themes", "_Mine", "file"], "gone.wav")
	ed.say("")
	panel.play_music()
	eq("MUSIC", "... so is that of a file without sound", [panel.hear.playing, panel._hear_button.text, "gone.wav" in ed._status.text], [false, "Play", true])
	ed.p.undo()
	ed.p.undo()
	ed.p.undo()
	ed.open_room("_PalcH_20")                  # "0" in the table: no such theme
	await frames(3)
	panel.play_music()
	eq("MUSIC", "a room without music", [panel.hear.playing, panel._hear_button.text, ed._status.text], [false, "Play", "This room has no music."])
	ed.open_room("_WestA_3")
	await frames(3)
	panel.play_music()
	ed.p.put(map_file("_WestA_3"), [], ModProject.GONE)
	await frames(3)
	eq("MUSIC", "the map of the room is gone, and with it the button: silence", [panel.hear.playing, is_instance_valid(panel._hear_button)], [false, false])
	ed.p.undo()
	await frames(3)
	eq("MUSIC", "... Undo: the button is there again", [panel.hear.playing, panel._hear_button.text], [false, "Play"])


## Leaving while a track of this adventure plays, and into another one
func another_adventure() -> void:
	ed.open_room("_WestA_3")
	await frames(3)
	var own := file_of(theme_of("_WestA_3"))
	panel.play_music()
	var before := seconds()
	panel.play_music()
	put_track(own, FileAccess.get_file_as_bytes("res://assets/sounds/mus_GetItem01.ogg"))
	ModFiles.set_roots([mod_dir])
	panel.play_music()
	eq("MUSIC", "setup: its own track plays", [panel.hear.playing, seconds() != before], [true, true])
	var old := panel
	var player := panel.hear
	ed.save()
	ed.leave()
	await frames(3)
	eq("MUSIC", "leaving for another adventure: it is gone", [is_instance_valid(old), is_instance_valid(player)], [false, false])
	for c in get_root().get_children():
		if c is Editor:
			ed = c
	ed._open_from_start("other")
	await frames(3)
	ed.open_room("_WestA_3")
	await tab(3)
	panel = ed._panels[3]
	panel.play_music()
	eq("MUSIC", "the other one has the track of the game", [ed.p.name, panel.hear.playing, seconds()], ["other", true, before])
