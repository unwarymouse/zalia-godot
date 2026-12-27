extends "base.gd"
## LIFE. Boot, title, file, play, room changes, overworld, death, next life, game over, CONTINUE or SAVE & QUIT, title, the
## next file: six full rounds with two files in turn. Nodes, orphans, signal connections, autoloads, static variables and
## the variables of the long-lived objects have to be what they were at the same place a round earlier.
## Left out by name: caches that fill up, and what counts on for ever by design (WALKS).
const WALKS := ["S game_obj.timer_b", "S game_obj.gcounter0", "S player._water_steps", "S player.death_count",
	"S save_game.quest_duration", "S secret_jokes.link_map", "S tile_db._live", "I main._qt_last_usec", "I main._ow_timer_b",
	"S game_audio._keep_frame", "S game_input._looks", "I menus._none_at", "I death._cs_counter", "I death._cs_idx", "I death._cs_flash"]
const NEARLY := {"N objects": 25.0, "N resources": 10.0}     # these go up and down a little; what leaks grows every round


# ---------------------------------------------------------------- snapshots
const SKIP := ["_tex", "_db", "_cache", "_mats", "glyph", "_sheets", "_imgs", "_frames"]

static func brief(v: Variant) -> String:
	match typeof(v):
		TYPE_OBJECT:
			if not is_instance_valid(v):
				return "<freed>"
			return "<%s>" % (v.get_script().resource_path.get_file() if v.get_script() != null and v.get_script().resource_path != "" else v.get_class())
		TYPE_CALLABLE:
			return "callable valid=%s" % v.is_valid()
		TYPE_DICTIONARY:
			if v.size() > 24:
				return "{%d}#%d" % [v.size(), str(v.keys()).hash()]
			var parts := []
			for k in v:
				parts.append("%s: %s" % [brief(k), brief(v[k]).left(60)])
			parts.sort()
			return "{%d} %s" % [v.size(), ", ".join(parts)]
		TYPE_ARRAY:
			if v.size() > 40:
				return "[%d]" % v.size()
			var parts := []
			for x in v:
				parts.append(brief(x).left(60))
			return "[%d] %s" % [v.size(), ", ".join(parts)]
		TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_COLOR_ARRAY:
			return "packed[%d]#%d" % [v.size(), hash(v)]
	return str(v)

var _static_names := {}

func _scan_statics(dir: String) -> void:
	for d in DirAccess.get_directories_at(dir):
		if d not in ["addons", "tests", "tools", ".godot", "data", "assets"]:
			_scan_statics(dir.path_join(d))
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			var p := dir.path_join(f)
			var names := []
			for line in FileAccess.get_file_as_string(p).split("\n"):
				if line.begins_with("static var "):
					names.append(line.substr(11).get_slice(":", 0).get_slice("=", 0).strip_edges())
			if not names.is_empty():
				_static_names[p] = names

func snap() -> Dictionary:
	if _static_names.is_empty():
		_scan_statics("res://")
	var o := {}
	for p in _static_names:
		var s: Script = load(p)
		for n in _static_names[p]:
			o["S %s.%s" % [p.get_file().get_basename(), n]] = brief(s.get(n))
	var inst := {"main": m, "menus": m._menus, "pause": m._menus.pause_menu, "lvl": m._menus.level_up_menu,
		"death": m._menus.death_screen, "opt": m._menus.options_menu, "gee": m._menus.gee_menu, "quit": m._quit_menu, "hud": m._hud}
	for d in get_nodes_in_group("dialogue_ui"):
		inst["dlg"] = d
	if m.player != null:
		inst["pc"] = m.player
	for k in inst:
		var ob: Object = inst[k]
		for pr in ob.get_property_list():
			if pr.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				o["I %s.%s" % [k, pr.name]] = brief(ob.get(pr.name))
	o["N nodes"] = str(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	o["N orphans"] = str(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	o["N objects"] = str(Performance.get_monitor(Performance.OBJECT_COUNT))
	o["N resources"] = str(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	o["N children"] = str(m.get_child_count())
	var kids := {}
	for c in m.get_children():
		var nm := brief(c)
		kids[nm] = int(kids.get(nm, 0)) + 1
	o["N kids"] = brief(kids)
	var grp := {}
	var conn := 0
	var st: Array = [get_root()]
	while not st.is_empty():
		var n: Node = st.pop_back()
		for g in n.get_groups():
			if not str(g).begins_with("_"):
				grp[str(g)] = int(grp.get(str(g), 0)) + 1
		conn += n.get_incoming_connections().size()
		st.append_array(n.get_children())
	o["N groups"] = brief(grp)
	o["N connections"] = str(conn)
	o["N rs_post_draw"] = str(RenderingServer.frame_post_draw.get_connections().size())
	var evs := 0
	for sg in Svc.events.get_signal_list():
		evs += Svc.events.get_signal_connection_list(sg.name).size()
	o["N events"] = str(evs)
	o["N buses"] = str(range(AudioServer.bus_count).map(func(i): return "%s %.1f %s" % [AudioServer.get_bus_name(i), AudioServer.get_bus_volume_db(i), AudioServer.is_bus_mute(i)]))
	o["N ticks"] = str(Engine.physics_ticks_per_second)
	return o

func one_round(r: int, titles: Array, rooms: Array) -> void:
	await wait(func(): return m.mode == m.Mode.TITLE and m._title != null, 900)
	await frames(40)
	titles.append(snap())
	eq("LIFE", "round %d: file select" % r, await title_to_select(), true)
	GmRandom.reset()
	seed(5)
	eq("LIFE", "round %d: the file plays" % r, await play_slot(1 + r % 2), true)
	await frames(20)
	rooms.append(snap())
	await go("_WestA_44")
	await frames(120)
	await go("_PalcA_00")
	await frames(60)
	await go("_TownA_1")
	await frames(60)
	await press(KEY_ENTER)
	await frames(60)
	await press(KEY_ENTER)
	await frames(60)
	await go("_PalcA_00")
	m._travel_to_ow({"name": "_PalcA_0020"})
	await frames(90)
	eq("LIFE", "round %d: overworld" % r, m.mode, m.Mode.OVERWORLD)
	m._travel_from_ow("_WestA_44", "_WestA_4410")
	await ready_to_act()
	Player.lives = 2
	m.player.is_dead = true
	eq("LIFE", "round %d: death" % r, await wait(func(): return menu() == MenuDirector.GuiState.DEATH, 600), true)
	await wait(func(): return menu() == 0, 1800)
	eq("LIFE", "round %d: the next life" % r, await ready_to_act(), true)
	m.player.is_dead = true
	await answer([1, 1, 2, 2][r % 4])
	eq("LIFE", "round %d: title after game over" % r, await wait(func(): return m.mode == m.Mode.TITLE, 900), true)


func changed(a: Dictionary, b: Dictionary) -> Array:
	var out := []
	for k in a:
		if k in NEARLY and absf(float(a[k]) - float(b[k])) <= NEARLY[k]:
			continue
		if a[k] != b.get(k) and not k in WALKS:
			out.append(k)
			note("%s:  %s  ->  %s" % [k, str(a[k]).left(170), str(b.get(k)).left(170)])
	return out


func run() -> void:
	await boot()
	make_file(1)
	make_file(2)
	var titles := []
	var rooms := []
	for r in 6:
		await one_round(r, titles, rooms)
	eq("LIFE", "script errors", errs.take(), [])
	# rounds 0 and 1 fill the caches; from then on equal files stand side by side
	for r in [4, 5]:
		eq("LIFE", "title of round %d and %d: different" % [r - 2, r], changed(titles[r - 2], titles[r]), [])
		eq("LIFE", "first room of round %d and %d: different" % [r - 2, r], changed(rooms[r - 2], rooms[r]), [])
