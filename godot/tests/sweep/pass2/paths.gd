extends "base.gd"
## OWN_ERRORS
## PATH. Every file the code or a table can ask for has to be there under exactly that name, letter by letter (the pack and
## other systems tell a from A; Windows' folders do not). 1. "res://..." in the scripts, scenes and shaders; names with a
## place holder have to fit at least one file. 2. Names put together from the JSON tables: sounds, music, sprites, sheets.
var files := {}                                  # exact name -> true
var lower := {}
var missing := []


func scan(dir: String) -> void:
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with("."):
			scan(dir.path_join(d))
	for f in DirAccess.get_files_at(dir):
		files[dir.path_join(f)] = true


func want(p: String, who: String) -> void:
	if not files.has(p):
		missing.append("%s (%s)%s" % [p, who, " other letters: " + lower[p.to_lower()] if lower.has(p.to_lower()) else ""])


func sound(f: Variant, who: String) -> void:
	if f == null or str(f) == "":
		return
	for d in ["res://assets/sounds/", "res://assets/music/", "res://assets/sounds_all/"]:
		if files.has(d + str(f)):
			return
	missing.append("%s (%s)" % [f, who])


func used(j: Dictionary, first: int) -> int:
	var next := 1 << 30
	for q in j.tilesets:
		if int(q.firstgid) > first:
			next = mini(next, int(q.firstgid))
	var n := 0
	for l in j.get("layers", []):
		if l.get("data") is Array:
			n += l.data.filter(func(v): return (int(v) & 0x1FFFFFFF) >= first and (int(v) & 0x1FFFFFFF) < next).size()
	return n


func js(n: String) -> Variant:
	return SceneLoader.load_json("res://data/%s.json" % n)


func run() -> void:
	scan("res://")
	var dirs := {}
	for f in files:
		lower[f.to_lower()] = f
		var d: String = f.get_base_dir()
		while d.length() > 6 and not dirs.has(d):
			dirs[d] = true
			d = d.get_base_dir()
	note("%d files" % files.size())
	var re := RegEx.create_from_string("\"(res://[^\"]*)\"")
	var asked := 0
	for f in files:
		if not f.get_extension() in ["gd", "tscn", "gdshader", "tres"] or f.begins_with("res://addons") or f.begins_with("res://tests") or f.begins_with("res://tools"):
			continue
		var i := 0
		for l in FileAccess.get_file_as_string(f).split("\n"):
			i += 1
			if l.strip_edges().begins_with("#"):
				continue
			for x in re.search_all(l):
				var p := x.get_string(1)
				asked += 1
				if p == "res://" or dirs.has(p.trim_suffix("/")):
					continue
				if "%" in p:
					var g := p.replace("%02d", "??").replace("%02X", "??").replace("%d", "*").replace("%s", "*")
					if not files.keys().any(func(q): return q.match(g)):
						missing.append("%s (%s:%d)" % [p, f.get_file(), i])
				elif p.get_extension() == "":
					if not files.keys().any(func(q): return q.begins_with(p)):
						missing.append("%s (%s:%d)" % [p, f.get_file(), i])
				else:
					want(p, "%s:%d" % [f.get_file(), i])
	eq("PATH", "names written in the code: %d, missing" % asked, missing, [])

	missing = []
	var th: Dictionary = AudioSets.db().themes
	for t in th:
		for e in th[t].tracks + th[t].alt.values():
			sound(e.get("file"), "audio_sets " + t)
			sound(e.get("intro"), "audio_sets " + t)
	var at: Dictionary = js("audio_themes")
	for t in at:
		if at[t] is Dictionary:
			sound(at[t].get("file"), "audio_themes " + t)
	var md: Dictionary = js("music")
	for t in md.themes:
		sound(md.themes[t].get("file"), "music " + t)
		sound(md.themes[t].get("intro"), "music " + t)
	for x in Halloween.TOWN_MUSIC_POOL:
		sound(x, "halloween")
	eq("PATH", "sounds of the tables, missing", missing, [])

	missing = []
	for t in [["enemies", "enemies"], ["items", "items"]]:
		var d: Dictionary = js(t[0])
		for e in d:
			if d[e] is Dictionary:
				for k in d[e]:
					if d[e][k] is String and d[e][k].begins_with("spr_"):
						want("res://assets/%s/%s_0.png" % [t[1], d[e][k]], "%s %s.%s" % [t[0], e, k])
	for i in PCSkins.count():
		want(PCSkins.SHEET_DIR + "skin_%02d.png" % i, "pc_skins")
	for t in js("tilesets_manifest"):
		want("res://assets/tilesets/%s.png" % t, "tilesets_manifest")
	for i in range(1, UIFont.CHARSET.length()):
		want("res://assets/ui/font/g%02d.png" % i, "font")
	eq("PATH", "pictures of the tables, missing", missing, [])

	missing = []
	TileDB.build()
	var scenes: Array = SceneLoader.list_scenes()
	var sheets := {}
	for s in scenes:
		want(SceneLoader.scene_json_path(s), "room")
		var j: Dictionary = SceneLoader.load_json(SceneLoader.scene_json_path(s))
		for q in j.get("tilesets", []):
			var t := str(q.get("source", q.get("name", ""))).get_file().get_basename()
			sheets[t] = true
			if TileDB.SKIP.has(t) or TileDB.resolve(t, false)[0] >= 0 or TileDB.resolve(t, true)[0] >= 0:
				continue
			if used(j, int(q.firstgid)) > 0:                # a sheet that no tile of the room uses may be missing
				missing.append("tile sheet %s (%s)" % [t, s])
	var sp: Dictionary = js("spawns")
	for r in sp.rooms:
		var tl := str(sp.rooms[r].get("tile", ""))
		if tl != "" and not tl in scenes:
			missing.append("tile file %s (%s)" % [tl, r])
	eq("PATH", "rooms: %d, sheets: %d, missing" % [scenes.size(), sheets.size()], missing, [])
	eq("G7-04", "script errors", errs.take(), [])
