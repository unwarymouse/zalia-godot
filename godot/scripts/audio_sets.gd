class_name AudioSets
## Multi-set audio registry + resolution (OPTIONS_PARITY_PLAN §Phase D).
## Registry: godot/data/audio_sets.json (script-owned: scripts/
## extract_audio_sets.py regenerates it from Audio_Create's add_sound_data
## corpus). Mirrors GM's Audio object state:
##   current    = Audio.audio_set ("_Default"; pref `_Music_Set`)
##   qualified  = Audio.dm_random_custom (theme+hex(i) -> 0/1; pref
##                `_Audio_Random_Custom`; default = ALL 1, Audio_Create:2880-89)
##   _rand_pick = Audio.current-random-track memory: RANDOM sets re-pick a
##                music theme's track only when the theme CHANGES
##                (Audio_Room_Start.gml:124-130)
## Resolution = get_audio_theme_track.gml: dm[theme+set] with the
## dm[theme+"_Default"] fallback; RANDOM* via get_audio_theme_track_random.
## Static + lazy so probes reach it without an autoload.

static var _db := {}
static var current := "_Default"
static var qualified := {}          # "theme%X" -> int 0/1
static var _rand_pick := {}         # theme -> entry Dictionary (music re-picks)


static func db() -> Dictionary:
	if _db.is_empty():
		var f := ModFiles.open("res://data/audio_sets.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_db = d
	return _db


## dl_AUDIO_SETS order incl. _Random1/_RandomCustom (Audio_Create:24-129).
static func sets() -> Array:
	return db().get("sets", [{"key": "_Default", "name": "ZELDA II (NES)"}])


static func set_display(key: String) -> String:
	for s in sets():
		if str(s.key) == key:
			return str(s.name)
	return key


## string_pos("RANDOM", string_upper(audio_set)) (get_audio_theme_track.gml:3)
static func is_random(key := current) -> bool:
	return key.to_upper().contains("RANDOM")


## ◄► wrap over the set list (OptionsMenu_Main_update.gml:177-185).
static func cycle(dir: int) -> void:
	var l := sets()
	var i := 0
	for j in l.size():
		if str(l[j].key) == current:
			i = j
			break
	current = str(l[posmod(i + dir, l.size())].key)
	_rand_pick.clear()        # a fixed->RANDOM hop re-picks on next resolve


## Non-random resolve: {file, vol, intro} or {} (silent no-op contract).
## get_audio_theme_track.gml:9-10 — dm[theme+set] w/ Default fallback.
static func entry_fixed(theme: String, set_key: String) -> Dictionary:
	var t = db().get("themes", {}).get(theme)
	if t == null:
		return {}
	var alt: Dictionary = t.get("alt", {})
	return alt.get(set_key, alt.get("_Default", {}))


## GM _Unique_Track_Music: first-occurrence dedupe (by file) of the theme's
## music tracks (add_sound_data.gml:130-156). The RandomCustom resolver and
## the Qualified default-init index THIS list; the AudioCustom page indexes
## the raw _Track_Music list — a real GM index-space mismatch on the 14
## themes with duplicate registrations, replicated faithfully.
static func unique_music(theme: String) -> Array:
	var out: Array = []
	var seen := {}
	for tr in db().get("themes", {}).get(theme, {}).get("tracks", []):
		if int(tr.get("music", 0)) == 1 and not seen.has(str(tr.file)):
			seen[str(tr.file)] = true
			out.append(tr)
	return out


## The raw music track list (GM _Track_Music; AudioCustom page rows).
static func music_tracks(theme: String) -> Array:
	var out: Array = []
	for tr in db().get("themes", {}).get(theme, {}).get("tracks", []):
		if int(tr.get("music", 0)) == 1:
			out.append(tr)
	return out


## RANDOM resolve (get_audio_theme_track_random.gml). Pool gates:
##   _Random1: full _Track list, minus rando2 assets; rando1 assets survive
##             only on !irandom(3) (25%).
##   _RandomCustom: unique MUSIC list gated by Qualified (when the theme has
##             music tracks), else the whole unique list. GM's rando1 gate
##             there never fires (key-order mismatch, see below).
## Empty pool -> the _Default entry (GM keeps _track = theme_Default).
static func entry_random(theme: String) -> Dictionary:
	var t = db().get("themes", {}).get(theme)
	if t == null:
		return {}
	var tracks: Array = t.get("tracks", [])
	var dflt: Dictionary = t.get("alt", {}).get("_Default", {})
	if tracks.size() <= 1:
		return dflt
	var pool: Array = []
	var d := db()
	if current == "_RandomCustom":
		var uniq := unique_music(theme)
		if not uniq.is_empty():
			for i in uniq.size():
				if int(qualified.get("%s%X" % [theme, i + 1], 1)) != 0:
					pool.append(uniq[i])
		else:
			var seen := {}
			for tr in tracks:
				if seen.has(str(tr.file)):
					continue
				seen[str(tr.file)] = true
				# NO rando1 gate here: :50 (and the unique branch :37) read
				# "_Rando_Value01" + name, but Audio_Create.gml:4130+ writes
				# name + "_Rando_Value01" -> val() is 0, the `||` short-circuits,
				# every track qualifies and irandom(3) is never drawn
				pool.append(tr)
	else:
		for tr in tracks:
			if str(tr.file) in d.get("rando2", []):
				continue
			# :19 `!val(name+"_Rando_Value01") || !irandom(3)`: the draw only
			# happens for rando1 assets (25% keep)
			if str(tr.file) in d.get("rando1", []) and GmEngineRng.irandom(3) != 0:
				continue
			pool.append(tr)
	if pool.is_empty():
		return dflt
	GmEngineRng.shuffle(pool)                    # ds_list_shuffle + [0] (:83-86)
	return pool[0]


## Full resolve for the CURRENT set. `repick` = the caller crossed a theme
## change (room entry): RANDOM sets draw a fresh track then (and only then,
## Audio_Room_Start:124-130); SFX callers pass repick=true per play — GM's
## get_audio_theme_track re-randomizes every SFX resolve.
static func resolve(theme: String, repick := false) -> Dictionary:
	if not is_random(current):
		return entry_fixed(theme, current)
	if repick or not _rand_pick.has(theme):
		_rand_pick[theme] = entry_random(theme)
	return _rand_pick[theme]


## --- scene-exception + jingle-resume + loop-window lookups ------------------

## _SceneMusicThemeException01 gate (Audio_Room_Start.gml:45-51): the room is
## flagged (music.json exception_rooms) AND the set is flagged — for RANDOM
## sets the flag of the PREVIOUS body asset decides.
static func exc01_active(prev_body_file: String) -> bool:
	if is_random(current):
		return prev_body_file in db().get("exc01_assets", [])
	return current in db().get("exc01_sets", [])


static func exc02_theme(theme: String) -> bool:
	return theme in db().get("exc02_themes", [])


static func exc02_asset(file: String) -> bool:
	return file in db().get("exc02_assets", [])


## [intro_len, body_len] or empty (Wyng single-file windows, Create:4020-4129)
static func loop_window(file: String) -> Array:
	return db().get("loop_windows", {}).get(file, [])


static func loops_off(file: String) -> bool:
	return file in db().get("loop0_files", [])


## --- random-custom Qualified persistence -------------------------------------

## default = every unique music track qualified (Audio_Create:2880-2889).
static func qualified_reset() -> void:
	qualified.clear()
	for theme in db().get("music_themes", []):
		var n := unique_music(theme).size()
		for i in n:
			qualified["%s%X" % [theme, i + 1]] = 1


static func to_prefs() -> Dictionary:
	return qualified.duplicate()


static func from_prefs(d) -> void:
	if d is Dictionary and not d.is_empty():
		qualified = {}
		for k in d:
			qualified[str(k)] = int(d[k])
	else:
		qualified_reset()
