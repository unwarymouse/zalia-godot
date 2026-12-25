extends "res://tests/sweep/pass2/third_pass.gd"
## The small differences the third pass of the bug sweep had left for the user to decide (2026-12-24: match the original).
## T07 dying enemies, T08 far enemies, R01 the save jingle, R02 the walk to the target game, R03 to R05 the program.
class Spy extends AudioService:
	var log: Array = []
	func _init() -> void:
		pass
	func play(theme: String) -> void:
		log.append(theme)


func run() -> void:
	m = boot_main()
	await process_frame
	await dying()
	await far()
	await jingle()
	await walk()
	await flames()
	bolo()
	program()


## GOC1_create.gml:49 gives every shot 32, Guma_update.gml:15 halves it: the bolo flies 16, one px a frame, and starts at 213.
func bolo() -> void:
	enter(m, "_PalcA_8")
	settle(m)
	Player.debug_invincible = true
	var guma: GameObj = null
	for n in in_group("enemies"):
		if n is EnemyCaster and n.kind == EnemyCaster.Kind.GUMA:
			guma = n
	var seen := []
	for i in 1500:
		if guma == null:
			break
		m.player.xl = guma.xl - 90
		step(m)
		for w in in_group("goc"):
			if w is Projectile and w.kind == "bolo" and not w.is_queued_for_deletion():
				var from: int = w.xl
				var h: int = w.hspd
				step(m, 16)
				seen = [h, absi(w.xl - from) if is_instance_valid(w) else -1]
				break
		if not seen.is_empty():
			break
	eq("BOLO", "speed, and px in 16 frames", seen[0] in [16, 240] and seen[1] == 16 if seen.size() == 2 else false, true)
	note("bolo %s" % [seen])
	Player.debug_invincible = false


## [room, row, exit] of placed enemies `ob` in rooms that have a way to another room of the same area.
func places(ob: String, ok: Callable) -> Array:
	var out := []
	for q in m.spawn_db.rooms:
		var rows := rows_of(m, q)
		for i in rows.size():
			if str(rows[i].obj) != ob or str(rows[i].trigger) != "PRXM" or not ok.call(rows[i], str(q)):
				continue
			for x in m.spawn_db.rooms[q].exits:
				if str(x.get("goto")).begins_with(str(q).substr(0, 7)) and int(x.get("open", 0)) != 0:
					out.append([str(q), i + 1, str(x.name), rows[i]])
					break
	return out


## GOB_rm_end_clean_up_1.gml:1-18: as the room ends, every row whose object still has a `state` gets its permission back,
## also one that explodes (233) or drops its loot (64).
func dying() -> void:
	var h: Array = places("IrKnA", func(r, q): return q.begins_with("_Palc") and int(r.x) > 200 and int(r.x) < 420 and int(r.y) < 240)[0]
	for left in [10, 100]:                       # 69 steps after the blow he is gone (EXPLODE 37, DROP 32)
		await begin(h[0], h[2])
		var e = alive_at(h[1])
		var was: bool = e != null
		if was:
			kill(e)
		await steps(left)
		var gone := not is_instance_valid(e)
		await out_and_in(h[2])
		if left == 10:
			eq("T07", "%s left while the knight is dying: he is there again" % h[0], was and not gone and alive_at(h[1]) != null, true)
		else:
			eq("T07", "(guard) left after he is gone: he stays away", was and gone and alive_at(h[1]) == null, true)


## IronKnuckle_update.gml:52-55, Geldarm_update.gml:35-56, Wizard_update.gml, Gellzem_update.gml: out of view none of them gets
## to GOB_update_2b, the only place that asks for the distance. All others do (Bot_update.gml:37).
func far() -> void:
	for row in [["IrKnA", true], ["GeldA", true], ["WizaA", true], ["GlzmA", true], ["Bot_A", false]]:
		var done := false
		for h in places(row[0], func(_r, q): return not q.begins_with("_Town")):
			await begin(h[0], h[2])
			var w: int = m.current.get_meta("map_size_px", Vector2i(512, 1024)).x
			var x0 := int(h[3].x)
			var to := x0 + 500 if x0 + 540 < w else x0 - 510
			if to < 40:
				continue
			await walk_to(clampi(x0 - 60 * signi(to - x0) * -1, 40, w - 40), maxi(int(h[3].y) - 16, 16))
			var e = alive_at(h[1])
			if e == null:
				continue
			e.cur_hp = 5
			await walk_to(clampi(to, 24, w - 24), m.player.yt)
			await steps(30)
			var there: bool = is_instance_valid(e) and not e.is_queued_for_deletion()
			var far_off: bool = absi(m.player.xl - x0) > 479
			if not far_off:
				continue
			eq("T08", "%s in %s, hurt, Link %d px away: %s" % [row[0], h[0], absi(m.player.xl - x0), "the same one is still there" if row[1] else "(guard) he is gone"],
				there and e.cur_hp == 5 if row[1] else there, row[1])
			done = true
			break
		if not done:
			eq("T08", "%s: a room to try it in" % row[0], false, true)


## update_Dialogue.gml:36-60 saves as the box opens, :453-456 plays the jingle with the end of the text; Attack before
## that goes past it (:348-357).
func jingle() -> void:
	await begin("_TownA_2")
	var npc = first(func(e): return e is NPC and e.is_service and e.house_effect == "save")
	eq("R01", "there is a save house", npc != null, true)
	if npc == null:
		return
	var box: DialogueBox = get_first_node_in_group("dialogue_ui")
	var spy := Spy.new()
	var real := Svc.audio
	for early in [false, true]:
		spy.log.clear()
		SaveGame.cont_town = 0
		Svc.audio = spy
		m.player.xl = npc.door_xc - 7
		m.player.ogr = 0
		npc.entry_open = true
		GameInput.held = GameInput.U
		npc._service_if_entered(m.player)
		GameInput.held = 0
		var at_open: bool = "_SaveGame" in spy.log
		eq("R01", "saved as the box opens, still without a sound", DialogueBox.is_open and SaveGame.cont_town != 0 and not at_open, true)
		var came := -1
		var typed := -1
		for i in 900:
			if early and i == 60:
				box.on_press()
			await steps()
			if typed < 0 and box._state == DialogueBox.St.ACTN0:
				typed = i
			if came < 0 and "_SaveGame" in spy.log:
				came = i
			if box._state == DialogueBox.St.ACTN2 or not DialogueBox.is_open:
				break
		if early:
			eq("R01", "closed before the text is out: no jingle", came, -1)
		else:
			eq("R01", "the jingle comes on the step that ends the text (step %d), once" % came,
				came >= 0 and came == typed and box.is_fully_shown() and spy.log.count("_SaveGame") == 1, true)
		Svc.audio = real
		box.close()
		await steps(60)
	spy.free()


## MiniGameA_update.gml:22-38, walk_pc_to_x.gml: hspd 1, 2, ... 24 sixteenths, then 24. The first 24 steps make
## 300/16 = 18.75 px. updateX.gml shows whole pixels rounded down, so to the right he is there when 18.75 + 1.5 n >= 100,
## n = 55, and to the left, where down is ahead, as soon as 18.75 + 1.5 n > 99, n = 54.
func walk() -> void:
	await begin("_TownA_90")
	await steps(30)
	for dir in [1, -1]:
		put(400, m.player.yt)
		m.player.motion.hspd_sub = 0
		var g := MiniGameA.new()
		g.setup(m, 1, 3)
		m.add_child(g)
		g.stand_x = m.player.xl + 8 + 100 * dir
		m.player.ogr = 0
		g.tick(m.player)
		g.tick(m.player)
		var x0: int = m.player.xl
		var at24 := 0
		var n := 0
		while n < 200 and g.sub_state == MiniGameA.Sub.PRE2:
			m.player.tick()
			n += 1
			if n == 24:
				at24 = absi(m.player.xl - x0)
			g.tick(m.player)
		eq("R02", "direction %d: pixels after the 24 steps to full speed, and all steps" % dir, [at24, n, m.player.xl - x0],
			[18, 79, 100] if dir == 1 else [19, 78, -100])
		eq("R02", "direction %d: he stands, the walk is over" % dir, [m.player.hspd, m.player.walk_to_active], [0, false])
		m.player.pc_lock = false
		m.cutscene_cam_x = -1.0
		g.queue_free()
		await process_frame


## Blaze_init2.gml:26-68: the burning town's flames have the size that their row names, and the body that goes with it.
## The picture begins at the row's place (GO_sprite_init, set_xlyt), and is blue (GameObjectData_Create.gml:1019, PIc).
func flames() -> void:
	for q in ["_TownA_15", "_TownA_16", "_TownA_17"]:
		var want := []
		for r in rows_of(m, q):
			if str(r.obj) == "Blaze01" and int(r.ver) == 6:
				var size := int(str(r.extras[0]).trim_prefix("_Size"))
				want.append([int(r.x), int(r.y), size, {1: 86, 2: 48, 3: 1}[size]])
		await begin(q)
		var got := []
		var drawn := []
		for c in m.get_children():
			if c is EnemyBlaze and c.ver == 6 and not c.is_queued_for_deletion():
				got.append([c.xl, c.yt, c.size, c.body_hb_idx])
				var info := SpriteMeta.info(c._tex.resource_path.get_file().trim_suffix("_0.png"))
				var at: Vector2 = c.position + c._anchor() + Vector2(0, c.draw_y) - Vector2(info[2], info[3])
				drawn.append([at - Vector2(c.xl, c.yt), c.pal_override])
		want.sort()
		got.sort()
		eq("V46", "%s: %d flames, each with its size" % [q, want.size()], [want.size() > 3, got], [true, want])
		eq("V46", "... each drawn from its place, in blue", drawn.filter(func(d: Array) -> bool: return d != [Vector2.ZERO, "BLU"]), [])


func program() -> void:
	eq("R04", "the window's title", get_root().title, "ZALiA")
	eq("R04", "the save folder keeps its name", ProjectSettings.get_setting("application/config/name"), "zalia-godot")
	var icon: String = ProjectSettings.get_setting("application/config/windows_native_icon", "")
	eq("R03", "the icon", FileAccess.file_exists(icon), true)
	var cfg := ConfigFile.new()
	cfg.load("res://export_presets.cfg")
	eq("R03", "icon and version of the program", [cfg.get_value("preset.0.options", "application/icon"),
		cfg.get_value("preset.0.options", "application/file_version"), cfg.get_value("preset.0.options", "application/product_version")],
		[icon, "1.7.12.0", "1.7.12.0"])
