class_name MusicPreview
extends AudioStreamPlayer
## The track of a theme (data/music.json) as the game plays it once the intro is over: the same loop and the same
## loudness (main.gd _start_body, _load_music_stream, apply_music_volume, _music_window_tick).

const FOLDER := "res://assets/music/"
const SETS := "res://data/audio_sets.json"

var file := ""                                 # what the table names for the theme that was asked for last
var damaged := false                           # the adventure's own file cannot be used: what plays is that of the game
var _window := []                              # [seconds of the intro, seconds of what is repeated] of a file with both


## False = there is nothing to play: the theme has no track (`file` is ""), or its file is not there or damaged.
func hear(p: ModProject, theme: String) -> bool:
	stop()
	damaged = false
	file = track(p, theme)
	stream = _load(p, file) if file != "" else null
	if stream == null:
		return false
	var again: bool = not file in p.at(SETS, ["loop0_files"], [])
	if stream is AudioStreamOggVorbis:
		stream.loop = again
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD if again else AudioStreamWAV.LOOP_DISABLED
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
	set_loudness(p, theme)
	var w = p.at(SETS, ["loop_windows", file])
	_window = w if w is Array and w.size() == 2 and w.all(_is_number) else []
	play(float(_window[0]) + 0.001 if not _window.is_empty() else 0.0)
	return true


## By itself for a track that goes on: another theme may have the same one, but not as loud.
func set_loudness(p: ModProject, theme: String) -> void:
	var v = p.at(RoomBook.MUSIC, ["themes", theme, "vol"])
	volume_db = linear_to_db(maxf(0.0001, volume() / 10.0 * (float(v) if _is_number(v) else 1.0)))


## A table may be written by hand.
static func _is_number(v: Variant) -> bool:
	return v is float or v is int


## The name of the file in assets/music, "" = this theme has none, or there is no such theme
static func track(p: ModProject, theme: String) -> String:
	var f = p.at(RoomBook.MUSIC, ["themes", theme, "file"])
	return f if f is String else ""


## The music volume of the game's options, 0 to 10. Read each time: they may have been changed in a game since.
static func volume() -> int:
	return clampi(int(SaveGame.read_json(OptionsMenu.prefs_path).get("_volume_music", OptionsMenu.mus_vol)), 0, 10)


## The adventure's own file, or that of the game. Looked for in the folder itself, since ModFiles knows only what was
## there when the adventure was opened. Never the copy that the engine keeps: that may be the file as it was before.
func _load(p: ModProject, n: String) -> AudioStream:
	var path := FOLDER + n
	var own := ModFiles.asset(path)
	if own == "":
		own = p.folder.path_join("assets/music").path_join(n)
	if FileAccess.file_exists(own):
		var s := ModLoader.read(own) as AudioStream
		if s != null:
			return s
		damaged = true
	if ModFiles.asset(path) != "":             # damaged, or taken away since: the built-in one counts, as in the game
		ModFiles.drop_asset(path)
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as AudioStream if ResourceLoader.exists(path) else null


## Goes back to the end of the intro, not to the start of the file
func _process(_delta: float) -> void:
	if not _window.is_empty() and playing:
		var at := get_playback_position()
		if at >= float(_window[0]) + float(_window[1]):
			seek(at - float(_window[1]))
