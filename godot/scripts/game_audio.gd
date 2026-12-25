class_name GameAudio
## SFX playback keyed by ZALiA audio THEME names ("_Stab", "_PC_Damage", ...),
## mirroring aud_play_sound(get_audio_theme_track(name)) with the _Default set.
## Registry: godot/data/audio_themes.json (script-owned: scripts/extract_sounds.py
## regenerates it from Audio_Create's add_sound_data rows).
## Static + lazy so it works from any script without an autoload.
##
## GM never stream-loops SFX (RESEARCH_AUDIO.md §1.6): every continuous sound is
## a retrigger KEEPALIVE (`if (!audio_is_playing(track)) aud_play_sound(track)`)
## or the per-frame fire request/service pair (aud_play_fire + Audio_update_1).
## keepalive()/fire_request()/fire_tick()/low_hp_tick() mirror those mechanisms.

static var _themes := {}
static var _streams := {}
static var _pool: Array[AudioStreamPlayer] = []
static var _host: Node
# keepalive loops: one dedicated player per theme = GM's one-instance-per-asset
static var _keep := {}

## Options SOUND volume (GM audio_group gain = snd_vol/10, applied on group 2
## at OptionsMenu_Main_update.gml:154-163; default Volume_DEFAULT 5 -> 0.5).
## Multiplied into every SFX player's linear volume (W4).
static var sfx_gain := 0.5:
	set(v):
		if v != sfx_gain:
			set_muted(SOUND, false)      # audio_group_set_gain ends the mute of key N
		sfx_gain = v

## The two audio groups (Audio_Create.gml:18-20). aud_toggle_snd.gml and aud_toggle_mus.gml set
## a group's gain to 0 and back, for what plays as well: a bus each, so no player is missed.
const SOUND := "Sound"
const MUSIC := "Music"


static func group_bus(group: String) -> String:
	if AudioServer.get_bus_index(group) < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, group)
	return group


static func is_muted(group: String) -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(group_bus(group)))


static func set_muted(group: String, on: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(group_bus(group)), on)


static func _ensure(host: Node) -> void:
	if _host != null and is_instance_valid(_host):
		return
	_host = host
	_pool.clear()  # old pool died with its freed host
	_keep.clear()
	_fire_player = null
	if _themes.is_empty():
		var f := ModFiles.open("res://data/audio_themes.json")
		if f != null:
			_themes = JSON.parse_string(f.get_as_text())
	for i in 8:
		_pool.append(_new_player())


static var _pitch := 1.0

## Every sound player comes from here, so it has the group and the pitch of the others.
static func _new_player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = group_bus(SOUND)
	p.pitch_scale = _pitch
	_host.add_child(p)
	return p


## The player for `stream`: the one it plays on (aud_play_sound.gml:47-48 stops that same
## sound), else a free one, else one more. The original never stops another sound for it.
static func _player_for(stream: AudioStream) -> AudioStreamPlayer:
	var free_p: AudioStreamPlayer = null
	for p in _pool:
		if not is_instance_valid(p):
			continue
		if not p.playing and not p.stream_paused:
			if free_p == null:
				free_p = p
		elif p.stream == stream:
			return p
	if free_p == null:
		free_p = _new_player()
		_pool.append(free_p)
	return free_p


## Every live player: pool + keepalive players + the fire-crackle player.
static func _all_players() -> Array:
	var out: Array = []
	for p in _pool:
		if is_instance_valid(p):
			out.append(p)
	for t in _keep:
		if is_instance_valid(_keep[t]):
			out.append(_keep[t])
	if _fire_player != null and is_instance_valid(_fire_player):
		out.append(_fire_player)
	return out


## Freeze/resume every SFX player (DEL engine pause). The looping music
## has its own player on Main, paused separately.
static func pause_all(paused: bool) -> void:
	for p in _all_players():
		p.stream_paused = paused


## Pitch/speed every SFX player (PgUp/PgDn engine speed) so sound slows
## with the sim. Music has its own player on Main, pitched separately.
static func set_pitch(scale: float) -> void:
	_pitch = scale
	for p in _all_players():
		p.pitch_scale = scale


## Theme row resolved through the CURRENT audio set (Phase D): the Default
## set keeps the exact audio_themes.json path (zero regression surface);
## off-Default consults AudioSets (dm[theme+set] w/ Default fallback,
## get_audio_theme_track.gml). `repick` rolls a fresh RANDOM pick — GM
## re-randomizes every SFX resolve (one roll per play; the jingle relay's
## second resolve reuses the cached pick).
static func theme_entry(theme: String, repick := false) -> Dictionary:
	if _themes.is_empty():
		var f := ModFiles.open("res://data/audio_themes.json")
		if f != null:
			_themes = JSON.parse_string(f.get_as_text())
	if AudioSets.current != "_Default":
		var alt := AudioSets.resolve(theme, repick)
		if not alt.is_empty() and alt.get("file") != null:
			return alt
	var e = _themes.get(theme)
	return e if e is Dictionary else {}


## Resolve a theme row to a loaded stream (null when the key/file is absent —
## the documented silent no-op contract). Also the probe hook for registry pins.
static func resolve_stream(theme: String) -> AudioStream:
	var e := theme_entry(theme)
	if e.is_empty() or e.get("file") == null:
		return null
	var fname := str(e.file)
	if not _streams.has(fname):
		# themes registry files live in the SFX dir; the music-theme rows the
		# registry also carries (towns/dungeons/...) live in assets/music
		var path := "res://assets/sounds/" + fname
		if not ResourceLoader.exists(path):
			path = "res://assets/music/" + fname
		_streams[fname] = load(path) if ResourceLoader.exists(path) else null
	return _streams[fname]


## ---- jingle (music-group) routing ------------------------------------------
## GM classifies a sound by its audio group: sound_is_audio_group(sound, 1) is
## true for mus_* assets (Audio_Create.gml:19-20 "_AudioGroup_mus"->1). Playing a
## music-group sound stops ALL music (audio_group_stop_all(1), aud_play_sound.gml
## :25-44), and Audio_update_2:30-76 restarts the room BODY (post-intro) when it
## ends. Room & boss music never reach play() (they go through Main._play_music),
## so the only mus_* themes seen here are the fanfare JINGLES: _GetItem01/02,
## _LevelUp, _SaveGame, _GetSpell, _Fanfare, _PlaceCrystal, _GameClear.
## Main registers jingle_cb (= play_jingle) so every jingle call site inherits the
## stop-music/play/restart-body model automatically — no per-call-site edits.
static var jingle_cb := Callable()


## True when the theme's RESOLVED asset is a mus_* file (GM classifies by the
## sound's audio group = filename prefix, add_sound_data.gml:42-43).
static func is_jingle(theme: String) -> bool:
	return str(theme_entry(theme).get("file", "")).begins_with("mus_")


## Play a theme SFX. Needs any in-tree node once (to host the players).
## No-op when off-tree (headless probes drive player/enemies outside the scene).
## GM restarts a sound that is already playing rather than overlapping it —
## one instance per asset (aud_play_sound.gml:45-49: audio_stop_sound then
## audio_play_sound) — so a pool player already holding this stream is reused.
static func play(theme: String, host: Node = null) -> void:
	# one RANDOM roll per play (GM resolves get_audio_theme_track per call);
	# every later resolve in this flow (is_jingle, the jingle relay's
	# resolve_stream) reuses the cached pick.
	var e := theme_entry(theme, true)
	# music-group JINGLE: hand off to Main's jingle path (stop room music -> play
	# jingle -> restart body on finish). Off-tree probes have no jingle_cb, so
	# jingles fall through to the (no-op) pool path — the headless contract holds.
	if jingle_cb.is_valid() and is_jingle(theme):
		jingle_cb.call(theme)
		return
	if _host == null or not is_instance_valid(_host):
		if host == null or not host.is_inside_tree():
			return
		_ensure(host)
	if e.is_empty() or e.get("file") == null:
		return
	var stream := resolve_stream(theme)
	if stream == null:
		return
	var p := _player_for(stream)
	p.stream = stream
	p.volume_db = linear_to_db(clampf(float(e.get("vol", 1.0)) * sfx_gain, 0.0001, 1.0))
	p.play()


## audio_is_playing(get_audio_theme_track(theme)).
static func is_playing(theme: String) -> bool:
	var stream := resolve_stream(theme)
	for p in _pool:
		if stream != null and is_instance_valid(p) and p.stream == stream and p.playing:
			return true
	return false


## Raw-id play: GM's `aud_play_sound(Audio.SND_*)` sites that bypass the theme
## registry (e.g. SND_STEP_1A = snd_Z1_Step_1a, Audio_Create.gml:586, played at
## Blooby_update.gml:159). Same pool + one-instance-per-asset restart rule as
## play(), keyed by filename; `vol` = the add_sound_data default (1.0).
static func play_file(fname: String, vol := 1.0, host: Node = null) -> void:
	if _host == null or not is_instance_valid(_host):
		if host == null or not host.is_inside_tree():
			return
		_ensure(host)
	if not _streams.has(fname):
		var path := "res://assets/sounds/" + fname
		_streams[fname] = load(path) if ResourceLoader.exists(path) else null
	var stream: AudioStream = _streams[fname]
	if stream == null:
		return
	var p := _player_for(stream)
	p.stream = stream
	p.volume_db = linear_to_db(clampf(vol * sfx_gain, 0.0001, 1.0))
	p.play()


## ---- keepalive loops -------------------------------------------------------
## GM pattern (update_Boomerang.gml:4-9, aud_play_fairy1.gml,
## update_low_hp_sound.gml): call every frame the loop should live; the sound
## retriggers only when its dedicated player is idle. No stop() — GM lets the
## tail ring out when callers stop retriggering. Returns true when it played
## (the low-HP service counts plays).
## Same-frame stamp per theme: a sound started this physics frame IS playing
## for any later audio_is_playing check in the same frame (GM semantics), and
## it keeps the retrigger state machine exact in headless probes where no
## in-tree player can exist.
static var _keep_frame := {}


static func keepalive(theme: String, host: Node = null) -> bool:
	if _host == null or not is_instance_valid(_host):
		if host != null and host.is_inside_tree():
			_ensure(host)
	var e := theme_entry(theme)
	if e.is_empty() or e.get("file") == null:
		return false
	if _keep_frame.get(theme, -1) == Engine.get_physics_frames():
		return false          # started this frame -> audio_is_playing = true
	var p: AudioStreamPlayer = _keep.get(theme)
	if p != null and is_instance_valid(p) and p.playing:
		return false          # audio_is_playing(track) -> skip
	# a real retrigger: GM resolves get_audio_theme_track per retrigger -> roll
	e = theme_entry(theme, true)
	var stream := resolve_stream(theme)
	if stream == null:
		return false
	_keep_frame[theme] = Engine.get_physics_frames()
	if _host != null and is_instance_valid(_host):
		if p == null or not is_instance_valid(p):
			p = _new_player()
			_keep[theme] = p
		p.stream = stream
		p.volume_db = linear_to_db(clampf(float(e.get("vol", 1.0)) * sfx_gain, 0.0001, 1.0))
		p.play()
	return true


## ---- fire crackle service --------------------------------------------------
## aud_play_fire.gml writes a per-frame request into dl_snd_fire; Audio_update_1
## :9-33 services it: while requested, retrigger a RANDOM one of the 4 crackles
## SND_FIRE_1A..D (ids 46-49, vol 0.8, Audio_Create.gml:497-505) whenever the
## current one stopped OR the refractory ran out; refractory reloads from slot 4
## = 7 frames (Audio_Create.gml:511, the 5th ds_list_add). Not requested this
## frame -> audio_stop_sound (the crackle halts at once). Request + vol clear
## every frame (Audio_update_1:36-37).
const FIRE_FILES := ["snd_Fire_1a.wav", "snd_Fire_1b.wav",
	"snd_Fire_1c.wav", "snd_Fire_1d.wav"]
const FIRE_REFRACTORY := 7      # dl_snd_fire slot 4 (Audio_Create.gml:511)
const FIRE_VOL := 0.8           # add_sound_data(46..49, 0.8) (Audio_Create.gml:498)

static var _fire_req := false
static var _fire_vol := -1.0
static var fire_refract := 0    # dl_snd_fire slot 3 (probe-readable)
static var _fire_player: AudioStreamPlayer


## Call every frame a fire wants its crackle (torches, Flame1/2, Fireball1/2,
## the PC FIRE projectile, burnables — aud_play_fire(1) sites).
static func fire_request(vol := -1.0) -> void:
	_fire_req = true
	_fire_vol = clampf(vol, 0.0, 1.0) if vol >= 0.0 else -1.0


## Service the request once per frame from Main's frame spine (GM Audio_update
## runs at g_Step:28). The refractory state machine runs even with no player
## host (headless probes); the crackle output itself is best-effort.
static func fire_tick(host: Node = null) -> void:
	if (_host == null or not is_instance_valid(_host)) \
			and host != null and host.is_inside_tree():
		_ensure(host)
	if _fire_req:
		var playing := _fire_player != null and is_instance_valid(_fire_player) \
			and _fire_player.playing
		if not playing or fire_refract == 0:
			fire_refract = FIRE_REFRACTORY
			var fname: String = FIRE_FILES[GmEngineRng.irandom(3)]
			if not _streams.has(fname):
				var path := "res://assets/sounds/" + fname
				_streams[fname] = load(path) if ResourceLoader.exists(path) else null
			if _streams[fname] != null and _host != null and is_instance_valid(_host):
				if _fire_player == null or not is_instance_valid(_fire_player):
					_fire_player = _new_player()
				_fire_player.stream = _streams[fname]
				var v := _fire_vol if _fire_vol >= 0.0 else FIRE_VOL
				_fire_player.volume_db = linear_to_db(clampf(v * sfx_gain, 0.0001, 1.0))
				_fire_player.play()
		if fire_refract > 0:
			fire_refract -= 1
	elif _fire_player != null and is_instance_valid(_fire_player):
		_fire_player.stop()                                # audio_stop_sound
	_fire_req = false
	_fire_vol = -1.0


## ---- low-HP beep service ---------------------------------------------------
## update_low_hp_sound.gml (called per gameplay frame, g_Step_A2:15, side-scroll
## rooms only): while f.hp < LowHPSound_HP_AMT keepalive "_LowHPBeep"; after
## LowHPSound_PLAY_LIMIT1 plays, mod_LOW_HP_SOUND (=1,
## init_mod_control_props.gml:23) thins it to one burst per 128 frames.
## Constants: Audio_Create.gml:2911-2914.
const LOW_HP_AMT := 32          # LowHPSound_HP_AMT
const LOW_HP_PLAY_LIMIT := 8    # LowHPSound_PLAY_LIMIT1

static var low_hp_c1 := 0       # LowHPSound_counter1 (plays)
static var low_hp_c2 := 0       # LowHPSound_counter2 (thinning clock)


static func low_hp_tick(hp: int, host: Node = null, ending := false) -> void:
	if LOW_HP_AMT <= hp:
		low_hp_c1 = 0
		low_hp_c2 = 0
		return
	if low_hp_c1 >= LOW_HP_PLAY_LIMIT:
		low_hp_c2 += 1
	if ending:                                 # g.game_end_state
		return
	if low_hp_c1 < LOW_HP_PLAY_LIMIT or not (low_hp_c2 & 127):
		if keepalive("_LowHPBeep", host):
			low_hp_c1 += 1
