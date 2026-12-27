extends SceneTree
## Headless enemy-AI probe: deterministic per-enemy behavior asserts against
## the ported GML state machines. Enemies tick against a scripted Player on a
## real map runway (no rendering; tick() is called directly).
## Run: godot --headless --path . -s tests/probe_enemy_ai.gd

var fails := 0
var grid: PackedInt32Array
var gw := 0
var gh := 0
var spawn := Vector2i(-1, -1)


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  OK   ", msg)
	else:
		printerr("  FAIL ", msg)
		fails += 1


func _find_runway(g: PackedInt32Array, w: int, h: int, run_w: int, head: int) -> Vector2i:
	for y in range(h - 2, head, -1):
		for x in range(2, w - run_w - 2):
			var ok := true
			for i in run_w:
				if g[y * w + (x + i)] == 0:
					ok = false
					break
				for j in range(1, head):
					if g[(y - j) * w + (x + i)] != 0:
						ok = false
						break
				if not ok:
					break
			if ok:
				return Vector2i(x + 2, y - 1)
	return Vector2i(-1, -1)


func _player_at(cell_x: int, cell_y: int) -> Player:
	var p := Player.new()
	p.solid = grid
	p.solid_w = gw
	p.solid_h = gh
	p.place_at(cell_x, cell_y)
	for i in 10:
		p.tick()
	return p


func _wire(e: GameObj, px: int, py: int) -> void:
	e.solid = grid
	e.solid_w = gw
	e.solid_h = gh
	e.place_px(px, py)


func _db() -> Dictionary:
	var f := FileAccess.open("res://data/enemies.json", FileAccess.READ)
	return JSON.parse_string(f.get_as_text())


func _init() -> void:
	seed(1337)
	ServiceBoot.install(get_root())   # services exist in-game; mirror that here
	TileDB.build()
	for map_name in ["PalcA_016", "WestA_062", "EastA_014", "EastA_104"]:
		var scene := SceneLoader.build_scene(map_name)
		if scene == null:
			continue
		var solids := scene.get_node_or_null("Solids")
		if solids == null:
			scene.free()
			continue
		grid = solids.get_meta("solid_grid")
		var size: Vector2i = scene.get_meta("map_size_px")
		gw = size.x >> 3
		gh = size.y >> 3
		scene.free()
		spawn = _find_runway(grid, gw, gh, 20, 10)
		if spawn.x >= 0:
			break
	check(spawn.x >= 0, "found 20-cell runway at %s" % spawn)
	if spawn.x < 0:
		quit(1)
		return
	var db := _db()

	GameInput.force_held = 0
	GameInput.poll()

	print("== MEGMAT: perpetual hop toward the player ==")
	var pl := _player_at(spawn.x + 16, spawn.y)
	var m := EnemyGround.make(EnemyGround.Kind.MEGMAT, db["MegmA"], 1)
	_wire(m, spawn.x << 3, (spawn.y - 1) << 3)
	var x0 := m.xl
	var min_y := m.yt
	var airborne_frames := 0
	for i in 300:
		m.tick(pl)
		min_y = mini(min_y, m.yt)
		if (m.cs & 4) == 0:
			airborne_frames += 1
	check(m.xl > x0 + 16, "moved toward player (dx=%d)" % (m.xl - x0))
	check(min_y < ((spawn.y - 1) << 3) - 8, "hopped (min_y=%d start=%d)" % [min_y, (spawn.y - 1) << 3])
	check(airborne_frames > 100, "mostly airborne (%d/300)" % airborne_frames)

	print("== LOWDER: crawls toward the level player, faster when facing ==")
	var lw := EnemyGround.make(EnemyGround.Kind.LOWDER, db["LowdA"], 1)
	_wire(lw, (spawn.x + 12) << 3, (spawn.y - 1) << 3)
	x0 = lw.xl
	for i in 200:
		lw.tick(pl)
	check(lw.xl > x0, "moved toward player (dx=%d)" % (lw.xl - x0))
	check(absi(lw.yt - ((spawn.y - 1) << 3)) <= 8, "stayed grounded (yt=%d)" % lw.yt)

	print("== WOSU: fast lope with ground bounces ==")
	var wo := EnemyGround.make(EnemyGround.Kind.WOSU, db["WosuA"], 1)
	_wire(wo, spawn.x << 3, (spawn.y - 2) << 3)
	x0 = wo.xl
	var bounces := 0
	var was_air := false
	for i in 240:
		wo.tick(pl)
		var air := (wo.cs & 4) == 0
		if was_air and not air:
			bounces += 1
		was_air = air
	check(absi(wo.xl - x0) > 120, "ran far (dx=%d)" % (wo.xl - x0))
	check(bounces >= 3, "loping bounces (%d)" % bounces)

	print("== WHEEP: hover-bob stays near spawn ==")
	var wh := EnemyGround.make(EnemyGround.Kind.WHEEP, db["Wheep"], 1)
	var wy := (spawn.y - 4) << 3
	_wire(wh, (spawn.x + 8) << 3, wy)
	var lo := wy
	var hi := wy
	for i in 300:
		# the bob rides g.counter1 now (Wheep_update:6 get_hover_y_adj(3));
		# probes have no Main frame spine, so advance the mirror by hand
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		wh.tick(pl)
		lo = mini(lo, wh.yt)
		hi = maxi(hi, wh.yt)
	check(absi(wh.xl - ((spawn.x + 8) << 3)) == 0, "no horizontal drift")
	check(hi - lo >= 2 and hi - lo <= 12, "bobbing amplitude %d px" % (hi - lo))
	GameObj.gcounter1 = 0        # restore for the pins downstream

	print("== TEKTITE: leaps on its cycle and rests between (facing / slide / shots: w5e_) ==")
	var tk := EnemyJumper.make(EnemyJumper.Kind.TEKTITE, db["TektA"], 1)
	_wire(tk, (spawn.x + 4) << 3, (spawn.y - 2) << 3)
	min_y = tk.yt
	var ground_frames := 0
	for i in 400:
		tk.tick(pl)
		min_y = mini(min_y, tk.yt)
		if tk.cs & 4:
			ground_frames += 1
	check(min_y < ((spawn.y - 2) << 3) - 16, "tektite leapt (min_y=%d)" % min_y)
	check(ground_frames > 60, "tektite rests between leaps (%d)" % ground_frames)

	print("== STALFOS: inert beyond the page, then approaches and engages ==")
	var st := EnemyJumper.make(EnemyJumper.Kind.STALFOS, db["StalA"], 1)
	var far := Player.new()
	far.solid = grid
	far.solid_w = gw
	far.solid_h = gh
	far.place_at(2, 4)                      # way off-page
	far.xl = -900
	_wire(st, (spawn.x + 10) << 3, (spawn.y - 3) << 3)
	x0 = st.xl
	# the drop window is g.view_xl_og, which clamps to the ROOM (GmView.rm_w)
	var st_rmw := GmView.rm_w
	GmView.rm_w = gw << 3
	for i in 60:
		st.tick(far)
	check(st.xl == x0, "stalfos holds its post off-page")
	for i in 300:
		st.tick(pl)                          # pl stands on the runway
	GmView.rm_w = st_rmw
	check(absi(st.xl - pl.xl) < absi(x0 - pl.xl), "stalfos closed distance (%d -> %d)" % [absi(x0 - pl.xl), absi(st.xl - pl.xl)])
	check(absi(st.xl - pl.xl) < 48, "stalfos engages near the player (dist=%d)" % absi(st.xl - pl.xl))

	print("== FOKKA: leaps around, raises a shield ==")
	var fk := EnemyJumper.make(EnemyJumper.Kind.FOKKA, db["FokkA"], 1)
	_wire(fk, (spawn.x + 14) << 3, (spawn.y - 3) << 3)
	min_y = fk.yt
	for i in 400:
		fk.tick(pl)
		min_y = mini(min_y, fk.yt)
	check(min_y < ((spawn.y - 3) << 3) - 16, "fokka leapt (min_y=%d)" % min_y)
	check(fk.shield_idx > 0, "fokka guard raised (idx=%d)" % fk.shield_idx)

	print("== ACHE: roosts until the player is near, then swoops and returns ==")
	var ac := EnemyAmbush.make(EnemyAmbush.Kind.ACHE, db["Ache01"], 1)
	var roost_y := (spawn.y - 8) << 3
	_wire(ac, (pl.xl + 200), roost_y)      # player far: must stay roosted
	for i in 120:
		ac.tick(pl)
	check(ac.yt == roost_y and ac.behavior == 0, "ache holds the roost when far (yt=%d)" % ac.yt)
	ac.xl = pl.xl + 24                      # now in attack_dist
	var max_y := ac.yt
	var swooped := false
	for i in 400:
		ac.tick(pl)
		max_y = maxi(max_y, ac.yt)
		if ac.behavior != 0:
			swooped = true
	check(swooped, "ache swooped when the player came close")
	check(max_y > roost_y + 24, "ache dove (max_y=%d roost=%d)" % [max_y, roost_y])
	check(ac.yt == roost_y and ac.behavior == 0, "ache returned to the roost (yt=%d)" % ac.yt)

	print("== DEELER: drops on its thread when the player is close ==")
	var de := EnemyAmbush.make(EnemyAmbush.Kind.DEELER, db["DeelA"], 1)
	_wire(de, pl.xl + 20, (spawn.y - 10) << 3)
	# R1: the drop needs !ocs (Deeler_update.gml:15): put the view on the
	# Deeler (GM's camera follows the PC standing beside it)
	var de_vx := GmView.xl
	var de_vy := GmView.yt
	GmView.xl = de.xl - 128
	GmView.yt = de.yt - 32
	var dropped := false
	var climbed := false
	var lowest := de.yt
	for i in 900:
		de.tick(pl)
		lowest = maxi(lowest, de.yt)
		if de.counter == 1:
			dropped = true
		if dropped and de.counter == 0:
			climbed = true
			break
	check(dropped, "deeler dropped on its thread")
	check(lowest > ((spawn.y - 10) << 3) + 32, "deeler descended (lowest=%d)" % lowest)
	check(climbed, "deeler climbed back to the canopy")
	GmView.xl = de_vx
	GmView.yt = de_vy

	print("== RA: sine floats and re-enters from the view edge ==")
	var ra := EnemyAmbush.make(EnemyAmbush.Kind.RA, db["Ra__A"], 1)
	_wire(ra, pl.xl + 2000, (spawn.y - 6) << 3)   # far away -> repositions
	ra.tick(pl)
	check(absi(ra.xl - pl.xl) <= 248, "ra re-entered at the view edge (dx=%d)" % absi(ra.xl - pl.xl))
	var ys := {}
	for i in 200:
		ra.tick(pl)
		ys[ra.vspd] = true
	check(ys.size() > 10, "ra vspd sweeps a sine range (%d distinct)" % ys.size())

	print("== BAGIN: leaps when the player closes, sinks, resurfaces ==")
	var bg := EnemyEmplace.make(EnemyEmplace.Kind.BAGIN, db["Bagin01"], 1)
	bg.solid = grid
	bg.solid_w = gw
	bg.solid_h = gh
	bg.place_px(pl.xl + 30, (spawn.y - 4) << 3)
	var leapt := false
	var resurfaced := false
	min_y = bg.yt
	for i in 600:
		bg.tick(pl)
		min_y = mini(min_y, bg.yt)
		if bg.sub_state == 1:
			leapt = true
		if leapt and bg.sub_state == 0 and bg.yt == bg.y_idle:
			resurfaced = true
			break
	check(leapt, "bagin leapt at the near player")
	check(min_y < bg.y_idle - 24, "bagin rose in its leap (min_y=%d idle=%d)" % [min_y, bg.y_idle])
	check(resurfaced, "bagin sank and resurfaced to idle")

	print("== GELDARM: sword on the stack scrunches it, then it re-extends ==")
	var gd := EnemyEmplace.make(EnemyEmplace.Kind.GELDARM, db["GeldA"], 1)
	gd.solid = grid
	gd.solid_w = gw
	gd.solid_h = gh
	gd.place_px(pl.xl + 24, ((spawn.y) << 3) - (5 * 16))
	# tall, ground-relative height (GM Geldarm_init2): 4-7 segments, base on ground
	var g_height := (gd.segments + 1) * 16 - gd.segments * 3 - 1
	check(gd.segments >= 4 and gd.segments <= 7, "geldarm has 4-7 segments")
	check((gd.max_y + 16) - gd.min_y == g_height and g_height >= 67, "geldarm stands tall (>=67px)")
	check(gd.max_y == gd.min_y + g_height - 16, "geldarm scrunch range = height - head")
	# rooted: pushback must not slide it in x
	var g_x0 := gd.xl
	gd.set_pushback(24)
	gd.tick(pl)
	check(gd.xl == g_x0, "geldarm stays rooted under pushback")
	gd.scrunch_dir = 1                       # simulate the stack hit
	var scrunched := false
	var extended := false
	for i in 700:
		gd.tick(pl)
		if gd.yt == gd.max_y:
			scrunched = true
		if scrunched and gd.yt == gd.min_y:
			extended = true
			break
	check(scrunched, "geldarm scrunched to max_y")
	check(extended, "geldarm re-extended after its wait")

	print("== LEEVER: cycles burrow -> surface -> skim -> submerge ==")
	var lv := EnemyEmplace.make(EnemyEmplace.Kind.LEEVER, db["LeevA"], 1)
	lv.solid = grid
	lv.solid_w = gw
	lv.solid_h = gh
	lv.place_px(pl.xl + 60, (spawn.y - 1) << 3)
	var states := {}
	for i in 800:
		lv.tick(pl)
		states[lv.sub_state] = true
	check(states.size() == 4, "leever visited all 4 sand states (%d)" % states.size())

	print("== MAGO/WIZARD: teleport cycle, vulnerable only while solid ==")
	var mg := EnemyCaster.make(EnemyCaster.Kind.MAGO, db["MagoA"], 1)
	mg.solid = grid
	mg.solid_w = gw
	mg.solid_h = gh
	mg.place_px(pl.xl + 60, (spawn.y - 3) << 3)
	var solid_frames := 0
	var gone_frames := 0
	var teleported := false
	x0 = mg.xl
	for i in 512:
		mg.tick(pl)
		if mg.counter >= 192 and mg.counter < 224:
			solid_frames += 1
		if mg.counter < 160:
			gone_frames += 1
		if mg.xl != x0:
			teleported = true
	check(solid_frames > 30 and solid_frames < 200, "mago solid window (%d/512)" % solid_frames)
	check(gone_frames > 150, "mago vanished window (%d/512)" % gone_frames)
	check(teleported, "mago teleported to a new spot")

	print("== GORIYA: pulses an attack window near the player ==")
	var go := EnemyWalker.make_thrower(db["GoriA"], 1, "goriya")
	go.solid = grid
	go.solid_w = gw
	go.solid_h = gh
	go.place_px(pl.xl + 60, (spawn.y - 4) << 3)
	var attacked := false
	for i in 400:
		go.tick(pl)
		if go.behavior != 0:                  # Goriya BVR_ATK1 / ATK2
			attacked = true
	check(attacked, "goriya opened attack windows in range")
	# Enemy_update_1 dance: within attack_dist it MIRRORS the PC's hspd (halved)
	# while he moves, and freezes when he's pressed against a wall (cs & 3).
	pl.hspd = 24
	GameInput.held = GameInput.R
	pl.cs = 0
	go.xl = pl.xl + 40                    # inside attack_dist (96); ocs 0 = on camera
	go._brain_update_1(pl, 0)
	check(go.hspd == 12, "dance mirrors the PC's hspd halved (24 -> %d)" % go.hspd)
	pl.cs = 1                             # PC pressed on a wall
	go._brain_update_1(pl, 0)
	check(go.hspd == 0, "dance freezes while the PC is cornered")
	pl.cs = 0
	pl.hspd = 0
	GameInput.held = 0
	# W5: the zone test is ocsH1 (Enemy_update_1.gml:51, :124), not a distance:
	# ocs 0 = on camera -> charge, 31 = every x sample off -> patrol
	go.xl = pl.xl + 150                   # aggro zone, outside attack_dist
	go._brain_update_1(pl, 0)
	check(Player.byte_to_int(go.hspd) == -16, "approach zone closes at 1 px/f toward the PC")
	go.xl = pl.xl + 300                   # off camera: patrol square wave (full rate)
	go._brain_update_1(pl, 31)
	check(absi(Player.byte_to_int(go.hspd)) == 4, "patrol square wave (|hspd|=4, halving is dance-only)")

	print("== STALFOS: 3-layer composite (AREA-based bodies + legs + arm) ==")
	# SUPERSEDED (t3 playtest + Stalfos_init2:1-13): the body set keys on the
	# AREA, not the version — PalcC/D/F = armored Parutamu, elsewhere the
	# unarmored Stalfos bodies (the user's PalcA GM ref shows unarmored).
	var _area_keep := GameObj.area_prefix
	GameObj.area_prefix = "PalcA"
	var stx := EnemyJumper.make(EnemyJumper.Kind.STALFOS, db["StalA"], 1)
	check(stx._body.size() == 4 and stx._legs.size() == 4, "stalfos loads 4 bodies + 4 legs")
	check(stx._body[0] != null and "Stalfos_body" in stx._body[0].resource_path,
		"PalcA uses the unarmored Stalfos bodies")
	check(stx._arm != null and "Piece_Sword" in stx._arm.resource_path, "sword arm layer loaded")
	GameObj.area_prefix = "PalcC"
	var stx2 := EnemyJumper.make(EnemyJumper.Kind.STALFOS, db["StalA"], 2)
	check("Parutamu" in stx2._body[0].resource_path, "PalcC uses the armored Parutamu bodies")
	GameObj.area_prefix = _area_keep
	stx.free()
	stx2.free()

	print("== IRON KNUCKLE: brain (band gate, dance, revenge tokens, targeted stabs) ==")
	var ik := EnemyWalker.make("IrKnA", 1)
	_wire(ik, 200, 300)
	var pk := _player_at(20, 20)
	pk.xl = 180
	pk.yt = ik.yt                         # same floor: inside the [0,41] band
	pk.hspd = 24
	pk.ogr = 1                            # airborne PC -> dance NOT halved
	GameInput.held = 0
	ik._brain_irkn(pk)
	check(ik.hspd == 24, "duel dance mirrors the PC's hspd (24 -> %d)" % ik.hspd)
	pk.ogr = 0                            # grounded PC -> halved
	ik._brain_irkn(pk)
	check(ik.hspd == 12, "dance halves while the PC is grounded (24 -> %d)" % ik.hspd)
	pk.yt = ik.yt - 100                   # different floor: out of the band
	ik.behavior = 0
	ik._brain_irkn(pk)
	check(ik.behavior == 0 and ik.attack_tokens == 0, "no aggro outside the vertical band (sentry)")
	# revenge tokens as hit-stun ends: update_EF11 (IronKnuckle_update.gml:4)
	# counts the stun down BEFORE the `stun_timer == 2` test (:80), so the
	# frame that enters with 3 grants 4 | (_RAND & 3) of its own byte (W5: old
	# check entered with 2). Byte 3 -> 7.
	pk.yt = ik.yt
	var tok: Array = []
	for stn in [4, 3, 2]:
		ik.attack_tokens = 0
		ik.stun_timer = stn
		ik.update_idx = 3
		_w5e_byte(3, 3)
		ik.tick(pk)
		tok.append(ik.attack_tokens)
	GmRandom.reset()
	ik.update_idx = -1
	# ... and the same frame's duel spends one (:207-211): nothing stops for a stun
	check(tok == [0, 6, 0], "revenge tokens granted on the frame stun reaches 2 (%s)" % str(tok))
	# stance-targeted pick: crouching PC + token -> LOW draw (BVR_DRWL 3 in GM
	# numbering); force the branch by seeding until the stance path fires
	var saw_low := false
	for i in 40:
		ik.behavior = 0
		ik.attack_tokens = 1
		pk.hspd = 0
		GameInput.held = GameInput.D
		pk.xl = ik.xl - 20
		pk.yt = ik.yt
		ik._brain_irkn(pk)
		if ik.behavior == 3:                 # BVR_DRWL
			saw_low = true
			break
	check(saw_low, "stance-targeted: crouching PC draws a LOW stab (DRWL)")
	GameInput.held = 0
	# draw windup is DUR_ATK_DRAW = 24 (was wrongly 16); the fire sets the timer
	# AFTER the top-level decrement, so it reads 24 the frame it starts
	ik.behavior = 0
	ik.timer = 0
	ik.attack_tokens = 1
	pk.yt = ik.yt
	pk.xl = ik.xl - 20
	ik._brain_irkn(pk)
	check(ik.behavior in [1, 3] and ik.timer == 24,
		"DRW windup starts at DUR_ATK_DRAW 24 (%d)" % ik.timer)
	# DRW -> ATK transition: DRWH(1) becomes ATKH(2) when the timer expires
	# (IronKnuckle_update.gml:23-38, timer = DUR_ATK_STAB 16)
	ik.behavior = 1                          # BVR_DRWH
	ik.timer = 0
	pk.xl = ik.xl - 20
	ik._irkn_attack(pk)
	check(ik.behavior == 2 and ik.timer == 16,
		"DRWH -> ATKH on timer expiry (timer = DUR_ATK_STAB)")
	# reactive shield (ShieldHB_idx, ShieldAI 0): tracks the PC's height off-row
	pk.yt = ik.yt + 100
	ik._irkn_shield(pk)
	check(ik.shield_idx == 1, "PC below/level -> LOW guard")
	pk.yt = ik.yt - 100
	ik._irkn_shield(pk)
	check(ik.shield_idx == 2, "PC above -> HIGH guard")
	# the duel pace square wave rides the GLOBAL g.counter1 & 64
	# (IronKnuckle_update.gml:187) -- all IrKns pace in phase; session-32
	# mod-flag-confirm micro-fix (was the instance counter). PC still +
	# airborne (no halving), no attack pending.
	var ik_gc := GameObj.gcounter1
	pk.yt = ik.yt
	pk.xl = 180
	pk.hspd = 0
	pk.ogr = 1
	ik.behavior = 0
	ik.timer = 0
	ik.attack_tokens = 0
	ik.counter = 1                             # off the &63 attack window
	GameObj.gcounter1 = 64
	ik._brain_irkn(pk)
	var ik_w1 := ik.hspd
	ik.behavior = 0
	ik.timer = 0
	ik.counter = 1
	GameObj.gcounter1 = 0
	ik._brain_irkn(pk)
	check(ik_w1 == EnemyWalker.HSPD_PACE and ik.hspd == (256 - EnemyWalker.HSPD_PACE) & 255,
		"ik_ pace wave source = g.counter1 & 64 (update:187): +8 on the 64-bit, -8 off it")
	GameObj.gcounter1 = ik_gc
	# arm overlay offsets: dg_Arm_XOFF phases (facing right, high draw -> stab)
	ik.facing = 1
	ik.behavior = 1                          # DRWH: col 0, draw rows 0..2
	ik.timer = 24
	check(ik._irkn_arm_xoff() == -4, "DRWH phase 0 xoff = -4 (arm pulled back)")
	ik.timer = 10
	check(ik._irkn_arm_xoff() == -9, "DRWH phase 1 xoff = -9")
	ik.behavior = 2                          # ATKH: col 0, stab rows 3..5
	ik.timer = 16
	check(ik._irkn_arm_xoff() == 9, "ATKH phase 0 xoff = 9 (arm thrusts forward)")
	ik.timer = 1
	check(ik._irkn_arm_xoff() == 8, "ATKH phase 2 xoff = 8")
	ik.facing = -1                            # facing left -> columns 2/3 (mirrored)
	ik.behavior = 1
	ik.timer = 24
	check(ik._irkn_arm_xoff() == 6, "facing-left DRWH xoff from column 2 = 6")
	# body pose = shield stance: HIGH guard -> Walk2/Idle2 art
	ik.shield_idx = 2
	ik.cs = 4                                 # grounded
	ik.hspd = 0
	check(ik._irkn_body_tex() == ik._irkn_idle2, "HIGH guard idle -> Idle2 sprite")
	ik.hspd = 8                               # pacing (|hspd| < 16 -> gate 8)
	GameObj.gcounter1 = 8                     # Fokka_udp.gml:4 reads g.counter1
	check(ik._irkn_body_tex() == ik._irkn_walk2, "HIGH guard walk -> Walk2 sprite")
	ik.shield_idx = 1
	check(ik._irkn_body_tex() == ik._tex_a, "LOW guard walk -> Walk1 sprite")
	GameObj.gcounter1 = ik_gc
	GameInput.held = 0
	ik.free()
	pk.free()
	# ver 3 = the sword-beam knuckle (abilities&32): wider attack range, beam flag
	var ik3 := EnemyWalker.make("IrKnA", 3)
	check(ik3._irkn_beam, "ver 3 IrKn is a sword-beam knuckle (abilities&32)")
	var ik1 := EnemyWalker.make("IrKnA", 1)
	check(not ik1._irkn_beam, "ver 1 IrKn stabs (no beam)")
	ik3.free()
	ik1.free()

	print("== PROJECTILE: kinds move as specified ==")
	var pr := Projectile.make("bullet2", 100, 100, 1, 4096)
	pr.solid = grid
	pr.solid_w = gw
	pr.solid_h = gh
	for i in 16:
		pr.tick(null)
	check(pr.xl == 100 + 32 and pr.yt == 100, "bullet2 straight 2px/f (%d,%d)" % [pr.xl, pr.yt])
	pr.free()
	var bo := Projectile.make("boomerang", 100, 100, 1, 4096)
	bo.solid = grid
	bo.solid_w = gw
	bo.solid_h = gh
	var max_x := 100
	var came_back := false
	for i in 220:
		bo.tick(null)
		if not is_instance_valid(bo):
			break
		max_x = maxi(max_x, bo.xl)
		if bo.xl < 100:
			came_back = true
			break
	check(max_x > 140, "boomerang flew out (max_x=%d)" % max_x)
	check(came_back, "boomerang returned past origin")
	if is_instance_valid(bo):
		bo.free()
	var rb := Projectile.make("risingbubble", 200, 200, 1, 4096)
	rb.solid = grid
	rb.solid_w = gw
	rb.solid_h = gh
	for i in 32:
		rb.tick(null)
	var rb_ok := is_instance_valid(rb) and rb.yt < 200 - 40
	check(rb_ok, "risingbubble rose")
	if is_instance_valid(rb):
		rb.free()

	print("== R2 smalls: reflected-wave BodyHB vs caster + death corpse window ==")
	# W2-D (supersedes the R2 8x16-mask pin): update_SoundWave.gml:5-10 tests
	# the wave's BodyHB vs the caster's BodyHB (rectInRect). SoundWave row 48
	# = (2, 7, 4, 3) (init_body_hb_data.gml:178-182, HB_ADJ_W/H +1) -> a wave
	# at (100, 100) spans x 102..105, y 107..109. WizaA row 2 = (2, 3, 13, 24)
	# (:18-21, +1) -> caster body top = cyt + 3. Old pin: caster yt 112 (body
	# top 115) "hit" only because the 8x16 placement box reached y 115.
	#   cyt 112 -> top 115: 107 + 3 > 115 false -> NO hit (old-box-only overlap)
	#   cyt 107 -> top 110: 107 + 3 > 110 false -> NO hit (edge)
	#   cyt 106 -> top 109: 107 + 3 > 109 true  -> hit, 2 dmg (:17-20)
	for pm_case in [[112, false], [107, false], [106, true]]:
		var pm_wz := EnemyCaster.make(EnemyCaster.Kind.WIZARD, db.get("WizaA", {}), 1)
		pm_wz.xl = 100
		pm_wz.yt = int(pm_case[0])
		# R-C: make() now loads WizaA01 _BodyHB row 2 itself (GO_set_prop_values
		# .gml:3-4); the fixture used to assign it by hand
		check(pm_wz.body_hb_idx == 2, "pm_ EnemyCaster.make(WIZARD) body_hb_idx = WizaA01 row 2")
		pm_wz.behavior = 1                  # the caster's shoot window (:65)
		var pm_hp0: int = pm_wz.cur_hp
		var pm_sw := Projectile.make("soundwave", 100, 100, -1, 8192)
		pm_sw.solid = grid
		pm_sw.solid_w = gw
		pm_sw.solid_h = gh
		pm_sw.reflected = true
		pm_sw.owner_go = pm_wz
		pm_sw.hspd = 0
		pm_sw.vspd = 0
		pm_sw.tick(null)
		var pm_hit: bool = pm_wz.cur_hp < pm_hp0
		check(pm_hit == bool(pm_case[1]) and (pm_sw._disint == 242) == pm_hit,
			"w2d_ reflected wave vs caster body top %d: hit=%s (BodyHB y 107..109; hit -> EXPLODE 242, update_SoundWave:12-13)"
				% [int(pm_case[0]) + 3, str(pm_case[1])])
		pm_sw.free()
		pm_wz.free()
	# corpse window (state_EXPLODE_step:58-65): can_draw_self = timer >= 24 —
	# the body stays drawn, stun-strobing, for the first 13 EXPLODE frames;
	# the poof/XP painter rides a CHILD canvas item (over the corpse, GM
	# GameObjectB_Draw order).
	var cw := EnemyWalker.make("IrKnA", 1)
	cw.die_start()
	check(cw.dstate == GameObj.DState.EXPLODE and cw.death_timer == 37,
		"cw_ die_start -> EXPLODE, timer 37 (explosion_DURATION1)")
	check(cw.death_body_visible(), "cw_ corpse visible at timer 37")
	check(cw._death_fx != null and cw._death_fx.get_parent() == cw,
		"cw_ DeathFX child painter attached (poofs layer over the corpse)")
	while cw.death_timer > 24:
		cw.death_tick()
	check(cw.death_body_visible() and int(cw.get_meta("pal_flash", -1)) == 3,
		"cw_ visible at timer 24, flash phase (23 >> 1) & 3 (state_EXPLODE_step.gml:58-64)")
	cw.death_tick()
	check(not cw.death_body_visible() and not cw.has_meta("pal_flash"),
		"cw_ hidden + flash over at timer 23 (can_draw_self = 0)")
	cw.free()
	# data-grid contact tiers (GO_set_prop_values.gml:7-8 loads _AttackLevel for
	# EVERY spawned GOC; ATK_LV mirrors combat.json objects[<name>].atk_lvl)
	var tier_ok := true
	for tkk in Projectile.ATK_LV:
		var tp := Projectile.make(str(tkk), 0, 0, 1, 512)
		if tp.attack_level != int(Projectile.ATK_LV[tkk]):
			tier_ok = false
		tp.free()
	check(tier_ok, "atk_ every pkind carries its data-grid tier (axe 4/mace1 5/bolo 3/...)")
	var tsp := Projectile.spear(0, 0, 1, 512)
	check(tsp.attack_level == 2, "atk_ spear tier 2 (Spear v01 atk_lvl)")
	tsp.free()
	# spot literals vs the extracted grid (drift guard)
	var tdb: Dictionary = {}
	var tf := FileAccess.open("res://data/combat.json", FileAccess.READ)
	if tf != null:
		tdb = JSON.parse_string(tf.get_as_text()).get("objects", {})
	check(int(tdb.get("Axe", {}).get("01", {}).get("atk_lvl", -1)) == 4
		and int(tdb.get("Mace1", {}).get("01", {}).get("atk_lvl", -1)) == 5
		and int(tdb.get("Fireball1", {}).get("01", {}).get("atk_lvl", -1)) == 2
		and int(tdb.get("SoundWave", {}).get("01", {}).get("atk_lvl", -1)) == 4,
		"atk_ ATK_LV literals match combat.json (data_go_prop2 _AttackLevel column)")
	# PC FIRE flame = PCProj FIRE mode (spawn_pc_proj:104 + update_pc_proj_1b):
	# STRAIGHT 2.0 px/f, no gravity — 16 ticks = +32px, y unchanged
	var pf := PlayerFlame.new()
	pf.setup(100, 100, 1)
	for i in 16:
		pf.tick(null)
	check(is_instance_valid(pf) and int(pf.position.x) == 132 and int(pf.position.y) == 100,
		"fl_ PC fire flies straight 2.0 px/f, no gravity (updateX only; got %s)" % str(pf.position))
	if is_instance_valid(pf):
		pf.free()
	# disintegrate flash (Projectile_step:14-40): +1/frame from the seed to the
	# 256 wrap = death; sprite alternates on & 8
	var dz := Projectile.spark(50, 50)
	check(dz._disint == 240, "dz_ LockedDoor spark seeds counter 240 (LockedDoor_update:7-14)")
	var dz_alive := 0
	while is_instance_valid(dz) and not dz.is_queued_for_deletion() and dz_alive < 40:
		dz.tick(null)
		dz_alive += 1
	check(dz_alive == 16, "dz_ spark lives exactly 16 frames (240 -> wrap; got %d)" % dz_alive)
	if is_instance_valid(dz):
		dz.free()
	# bullet1 into solid -> EXPLODE at 244 (update_Bullet1.gml:3), 12f flash
	var dzb := Projectile.make("bullet1", 30, 30, 1, 512)
	dzb.solid = grid
	dzb.solid_w = gw
	dzb.solid_h = gh
	dzb.solid[((30 + 4) >> 3) * gw + ((30 + 4 + 2) >> 3)] = 1   # the (xl+4, yt+4) probe cell
	dzb.tick(null)
	check(dzb._disint > 0, "dz_ bullet1-on-terrain enters the disintegrate flash (244; got %d)" % dzb._disint)
	dzb.solid[((30 + 4) >> 3) * gw + ((30 + 4 + 2) >> 3)] = 0
	dzb.free()

	# group queries need a running tree: finish (pool test) on the first frame
	call_deferred("_pool_and_finish")


## Phase 1: real contact-damage tiers threaded through take_damage_from.
## Literals derived from GML, never from port output.
func _attack_level_checks() -> void:
	print("== ATTACK_LEVEL threading (Phase 1) ==")
	# dg_enemy_damage[atk][pc_lvl-1] spot values (data_stat_damage.gml; the
	# extract_combat.py:218 parse-guard pins [1][0]=16, [2][0]=32).
	check(CombatData.enemy_damage(1, 1) == 16,
		"enemy_damage(atk1, lif1) = 16 (dg_enemy_damage[1][0])")
	check(CombatData.enemy_damage(6, 1) == 224,
		"enemy_damage(atk6, lif1) = 224 (dg_enemy_damage[6][0], the harsh column)")
	# Thunderbird01 contact tier 6 (combat.json / GameObjectData_Create).
	check(BossThunderbird.ATTACK_LEVEL == 6, "Thunderbird atk 6")
	# Helmethead body tier: data-grid 4 in quest 1; the $06 raise lives INSIDE
	# the quest>1 branch (Helmethead_init2.gml:43-44 of the 65-line script —
	# the old ":85 unconditional" citation was wrong; #198 Q0 verify pass).
	SaveGame.quest_num = 1
	var hh := BossHelmethead.new()
	hh.set_combat("Helmethead01", 1)
	check(hh.attack_level == 4, "q2_ Helmethead atk 4 in quest 1 (data grid; init2 raise is quest-2-only)")
	hh.free()
	SaveGame.quest_num = 2
	var hh2 := BossHelmethead.new()
	hh2.set_combat("Helmethead01", 1)
	check(hh2.attack_level == 6, "q2_ Helmethead atk 6 in quest 2 (init2:43-44)")
	check(hh2.max_hp == 96 and hh2.xp_award == 400,
		"q2_ Helmethead q2 vitals 96/400 (dl_HP[22]/dl_XP[26], init2:38-42)")
	hh2.free()
	SaveGame.quest_num = 1
	# Blaze ver6 (Old Kasuto flame): Blaze_init2.gml:130 overrides data 2 -> 0.
	var bz := EnemyBlaze.make({"hp": 255, "xp": 2}, 6)
	bz.set_combat("Blaze01", 6)
	check(bz.attack_level == 0, "Blaze ver6 atk 0 (init2 override -> knockback only)")
	bz.free()


## BubbA CLING wall-crawler (Phase 3). Pins derived from Bubble_cling_*.gml,
## never from port output. clg_ prefix avoids collisions with the shared vars.
func _bubble_cling_checks() -> void:
	print("== BUBBA CLING (dg_cling wall-crawl) ==")
	var clg_view := [GmView.rm_w, GmView.rm_h, GmView.rm_pages_y, GmView.view_y_page_min,
		GmView.view_y_page_max, GmView.view_lock_rm, GmView.w, GmView.h]
	GmView.rm_w = 1024                            # a room of 4 x 4 pages, free to scroll
	GmView.rm_h = 1024
	GmView.rm_pages_y = 4
	GmView.view_y_page_min = 0
	GmView.view_y_page_max = 3
	GmView.view_lock_rm = 0
	GmView.w = GmView.VIEW_W
	GmView.h = GmView.VIEW_H
	var clg_area_keep := GameObj.area_prefix
	GameObj.area_prefix = ""

	# --- P1: ver-32 slow cling init (MazIs_170 row #1: 192,268,_Direction2) ---
	# Bubble_cling_init:57 snaps yt 268->264; :69 hspd=byte(16*bit_dir(2))=0xF0;
	# spdBase=$10 (no FAST); cling side 0 (no _Data02). Empty grid => no wall,
	# so the attach decision leaves side 0.
	var clg_g1 := PackedInt32Array()
	clg_g1.resize(40 * 40)                        # 320x320 px: keeps all probes in-rect
	var clg_b1 := EnemyBubble.make(EnemyBubble.CLNG, 2)   # ver 32 = CLNG, dir LEFT
	clg_b1.solid = clg_g1
	clg_b1.solid_w = 40
	clg_b1.solid_h = 40
	clg_b1.place_px(192, 268)
	clg_b1._cling_init()
	check(clg_b1.spd_base == 16, "P1 spdBase=$10 (1px/f, no FAST) [init2:67-70]")
	check(clg_b1.hspd == 0xF0, "P1 hspd=0xF0 (-1px/f left) [cling_init:69]")
	check(clg_b1.vspd == 0, "P1 vspd=0 [cling_init:70]")
	check(clg_b1.xl == 192, "P1 xl=192 (tile-aligned) [cling_init:57]")
	check(clg_b1.yt == 264, "P1 yt=264 (268 snapped down to /8) [cling_init:57]")
	check(clg_b1._clg_rotation == 0, "P1 rotation=0 [cling_init:12]")
	check(clg_b1._dg(0, 0) == 0, "P1 cling side=0 (no _Data02, no adjacent wall) [cling_init:99]")
	clg_b1.free()

	# --- P2: ver-34 FAST cling init (PalcE_014 row #7: 856,112,_Direction4) ---
	# spdBase=$20; :70 vspd=byte(32*bit_dir(4))=0x20; hspd=0; already tile-aligned.
	var clg_g2 := PackedInt32Array()
	clg_g2.resize(120 * 40)                       # 960x320 px: covers x~864
	var clg_b2 := EnemyBubble.make(34, 4)         # ver 34 = CLNG|FAST, dir DOWN
	clg_b2.solid = clg_g2
	clg_b2.solid_w = 120
	clg_b2.solid_h = 40
	clg_b2.place_px(856, 112)
	clg_b2._cling_init()
	check(clg_b2.spd_base == 32, "P2 spdBase=$20 (2px/f, FAST) [init2:67-69]")
	check(clg_b2.hspd == 0, "P2 hspd=0 [cling_init:69]")
	check(clg_b2.vspd == 0x20, "P2 vspd=0x20 (+2px/f down) [cling_init:70]")
	check(clg_b2.xl == 856, "P2 xl=856 [cling_init:57]")
	check(clg_b2.yt == 112, "P2 yt=112 [cling_init:57]")
	clg_b2.free()

	# --- P5: the 8-point cross geometry (cling_2a:23-34; -5/+4 asymmetry) ---
	# For centre (cx,cy)=(100,100): TL(-5,-5) TR(+4,-5) BL(-5,+4) BR(+4,+4)
	# R(+4,0) L(-5,0) B(0,+4) T(0,-5). Cols 1-4 corners, 5-8 centres.
	var clg_g5 := PackedInt32Array()
	clg_g5.resize(40 * 40)
	var clg_b5 := EnemyBubble.make(EnemyBubble.CLNG, 2)
	clg_b5.solid = clg_g5
	clg_b5.solid_w = 40
	clg_b5.solid_h = 40
	clg_b5._cling_alloc()
	clg_b5.xl = 92                                # cx=100
	clg_b5.yt = 92                                # cy=100
	clg_b5._cling_update_2a()
	var clg_pts := {
		1: Vector2i(95, 95), 2: Vector2i(104, 95), 3: Vector2i(95, 104), 4: Vector2i(104, 104),
		5: Vector2i(104, 100), 6: Vector2i(95, 100), 7: Vector2i(100, 104), 8: Vector2i(100, 95),
	}
	var clg_names := {1: "TL", 2: "TR", 3: "BL", 4: "BR", 5: "R", 6: "L", 7: "B", 8: "T"}
	for clg_c in clg_pts:
		var clg_exp: Vector2i = clg_pts[clg_c]
		check(clg_b5._dg(clg_c, 1) == clg_exp.x and clg_b5._dg(clg_c, 2) == clg_exp.y,
			"P5 probe %s = (%d,%d) [cling_2a:23-34]" % [clg_names[clg_c], clg_exp.x, clg_exp.y])
	# a chain counts as wall (:28-34): cell (13,12) = x 104-111, y 96-103 holds R (104,100);
	# TR (104,95) is just above it and BR (104,104) just below
	EnemyBubble.chain = {Vector2i(13, 12): true}
	clg_b5._cling_update_2a()
	check([1, 2, 3, 4, 5, 6, 7, 8].map(func(n: int) -> int: return clg_b5._dg(n, 0))
		== [0, 0, 0, 0, 1, 0, 0, 0] and clg_b5._dg(0, 4) == 1, "P5 it holds on to a chain")
	EnemyBubble.chain = {}
	# what the camera never shows counts as wall (:35-38): locked to the bottom page the view
	# ends VIEW_PAD_YB above the room's end
	GmView.view_y_page_min = 3
	clg_b5.yt = GmView.cam_yb_max() - 8 - 4       # centre 4 above the edge: only the feet are out
	clg_b5._cling_update_2a()
	check([1, 2, 3, 4, 5, 6, 7, 8].map(func(n: int) -> int: return clg_b5._dg(n, 0))
		== [0, 0, 1, 1, 0, 0, 1, 0], "P5 the edge of what the camera shows is a wall")
	GmView.view_y_page_min = 0
	clg_b5.free()

	# --- P4: PalcG cling buff (init2:96-115): ver 34 in PalcG -> atk 4, HP 255 ---
	GameObj.area_prefix = "PalcG"
	var clg_b4 := EnemyBubble.make(34, 4)         # PalcG_047 FAST cling
	clg_b4.set_combat("BubbA", 34)
	check(clg_b4.attack_level == 4, "P4 PalcG ver34 attack_level=4 [init2:112]")
	check(clg_b4.max_hp == 255, "P4 PalcG cling HP=dl_HP[$1F]=255 [init2:109]")
	clg_b4.free()
	GameObj.area_prefix = ""

	# --- P3: combat parity + never splits/ricochets ---
	var clg_b3a := EnemyBubble.make(EnemyBubble.CLNG, 2)
	check(clg_b3a.is_cling and not clg_b3a.is_giant,
		"P3 cling is_cling and NOT is_giant (split branch dead) [update:130]")
	clg_b3a.free()
	# MP drain: -2 every OTHER contact frame (update:110-111).
	var clg_g3 := PackedInt32Array()
	clg_g3.resize(60 * 40)
	var clg_b3 := EnemyBubble.make(EnemyBubble.CLNG, 2)
	clg_b3.solid = clg_g3
	clg_b3.solid_w = 60
	clg_b3.solid_h = 40
	clg_b3._cling_alloc()
	clg_b3._cling_inited = true                   # skip the init frame
	clg_b3.hspd = 0
	clg_b3.vspd = 0
	clg_b3.place_px(160, 160)
	var clg_pc := Player.new()
	clg_pc.solid = clg_g3
	clg_pc.solid_w = 60
	clg_pc.solid_h = 40
	clg_pc.xl = 160
	clg_pc.yt = 160
	clg_pc.position = Vector2(160, 160)
	clg_pc.dead_flag = false
	Player.mp = 40
	clg_b3.tick(clg_pc)                     # frame1: counter 0->1 (odd, no drain)
	clg_b3.tick(clg_pc)                     # frame2: counter 1->2 (even, -2)
	check(Player.mp == 38, "P3 cling drains 2 MP every other contact frame [update:110-111]")
	# no-ricochet: on open interior the cling path leaves velocity untouched and
	# never reaches the base bubble's edge/wall reversal (tick returns early).
	clg_b3.hspd = 16
	clg_b3.vspd = 0
	clg_b3._dg_set(0, 0, 0)
	var clg_hx := clg_b3.hspd
	clg_b3.tick(clg_pc)
	check(clg_b3.hspd == clg_hx and clg_b3.hspd == 16,
		"P3 cling drifts without hspd reversal (skips ricochet) [update:118-120]")
	clg_b3.free()
	clg_pc.free()

	# --- P6: synthetic 8-step crawl trace (hand-derived from cling_1a/_2a/_3a) ---
	# Grid 320x240. Floor row26 (y208-215) cols 8-14 (x64-119). Right wall col15
	# (x120-127) rows 24-26 (y192-215). Bubble starts flush-clung to the floor at
	# cx=112,cy=204 (xl=104,yt=196), cling side $4 (BTM), crawling RIGHT (hspd=16).
	var clg_W := 40
	var clg_H := 30
	var clg_g6 := PackedInt32Array()
	clg_g6.resize(clg_W * clg_H)
	for clg_col in range(8, 15):                   # floor cols 8..14, row 26
		clg_g6[26 * clg_W + clg_col] = 1
	for clg_row in range(24, 27):                  # right wall col15, rows 24..26
		clg_g6[clg_row * clg_W + 15] = 1
	var clg_b6 := EnemyBubble.make(EnemyBubble.CLNG, 4)
	clg_b6.solid = clg_g6
	clg_b6.solid_w = clg_W
	clg_b6.solid_h = clg_H
	clg_b6._cling_alloc()
	clg_b6._cling_inited = true
	clg_b6.xl = 104
	clg_b6.yt = 196
	clg_b6.position = Vector2(104, 196)
	clg_b6._dg_set(0, 0, 4)                         # clung to the floor (BTM)
	clg_b6.hspd = 16
	clg_b6.vspd = 0
	clg_b6._clg_rotation = 0
	var clg_far := Player.new()
	clg_far.xl = 2000
	check(clg_b6.xl == 104 and clg_b6._dg(0, 0) == 4, "P6 start: floor-clung at xl=104 side=BTM")
	# F1-F3: straight crawl right, 1px/f, side stays BTM, no rotation (Case B no-op)
	clg_b6.tick(clg_far)
	check(clg_b6.xl == 105 and clg_b6.yt == 196 and clg_b6._dg(0, 0) == 4,
		"P6 F1 crawl right xl=105 side=BTM [cling_1a Case B no-wrap]")
	clg_b6.tick(clg_far)
	check(clg_b6.xl == 106 and clg_b6._dg(0, 0) == 4, "P6 F2 crawl right xl=106")
	clg_b6.tick(clg_far)
	check(clg_b6.xl == 107 and clg_b6._clg_rotation == 0,
		"P6 F3 crawl right xl=107, rotation still 0 (no turn yet)")
	# F4: RIGHT centre (120,204) hits the wall -> inside corner: turn to crawl UP,
	# cling side -> RGT ($1), hspd=0 vspd=0xF0 (-1px/f), rotation -> -1
	clg_b6.tick(clg_far)
	check(clg_b6.xl == 108, "P6 F4 inside corner: xl=108 (no x snap, offset 0) [cling_1a:47-56]")
	check(clg_b6._dg(0, 0) == 1, "P6 F4 cling side flips BTM->RGT ($1) [cling_1a:91]")
	check(clg_b6.hspd == 0 and clg_b6.vspd == 0xF0,
		"P6 F4 turns UP: hspd=0 vspd=0xF0 (-1px/f) [cling_1a:88-89]")
	check(clg_b6._clg_rotation == -1, "P6 F4 skull rotation -> -1 [cling_3a:17]")
	# F5-F7: climb the wall, side stays RGT, 1px/f up
	clg_b6.tick(clg_far)
	check(clg_b6.yt == 195 and clg_b6.xl == 108 and clg_b6._dg(0, 0) == 1,
		"P6 F5 climb up yt=195 side=RGT [cling_1a Case B no-wrap]")
	clg_b6.tick(clg_far)
	check(clg_b6.yt == 194, "P6 F6 climb up yt=194")
	clg_b6.tick(clg_far)
	check(clg_b6.yt == 193 and clg_b6._dg(0, 0) == 1, "P6 F7 climb up yt=193 side=RGT")
	clg_b6.free()
	clg_far.free()

	GmView.rm_w = clg_view[0]
	GmView.rm_h = clg_view[1]
	GmView.rm_pages_y = clg_view[2]
	GmView.view_y_page_min = clg_view[3]
	GmView.view_y_page_max = clg_view[4]
	GmView.view_lock_rm = clg_view[5]
	GmView.w = clg_view[6]
	GmView.h = clg_view[7]
	GameObj.area_prefix = clg_area_keep


## Carock (Phase 4). Canon reflect-only damage model + ver-2 ATK_2/ATK_3 FSM.
## Every literal is derived from Carock_init2/update/update_SoundWave, never from
## port output. crk_ prefix keeps the shared probe vars clear.
func _carock_checks() -> void:
	print("== CAROCK: reflect-only damage + ver-2 ATK_2/ATK_3 FSM ==")
	# --- sub-state enum order (Carock_init2.gml:126-137) ---
	check(BossCarock.SS.ATK_1A == 1 and BossCarock.SS.ATK_1B == 2 \
		and BossCarock.SS.ATK_1D == 4 and BossCarock.SS.ATK_2A == 5 \
		and BossCarock.SS.ATK_3A == 7 and BossCarock.SS.ATK_3B == 8,
		"sub-state enum 1A=1 .. 3B=8")
	# --- durations (Carock_init2.gml:104-123) ---
	check(BossCarock.DURATION1 == 16 and BossCarock.DURATION3 == 208 \
		and BossCarock.DURATION7 == 319 and BossCarock.DURATION8 == 255,
		"DURATION1=16 / DURATION3(ATK_2 dur)=208 / DURATION7=319 / DURATION8=255")
	# --- ATK_2 constants (Carock_init2.gml:52-68) ---
	check(BossCarock.ATK2_SPACING == 32 and BossCarock.ATK2_TIMING == 8 \
		and BossCarock.ATK2_CUE0 == 208 and BossCarock.ATK2_CUE1 == 152 \
		and BossCarock.ATK2_CUE5 == 176 and BossCarock.ATK2_FLOAT_TMR == 32,
		"ATK_2 spacing 32 / timing 8 / CUE0 208 / CUE1 152 / CUE5 176 / float_tmr 32")
	# --- ATK_3 constants (Carock_init2.gml:73-88) ---
	check(BossCarock.ATK3_DURATION0 == 256 and BossCarock.ATK3_DURATION1 == 160 \
		and BossCarock.ATK3_CUE4 == 240,
		"ATK_3 3A=256 / 3B=160 / column-engine gate CUE4=240")
	# --- dg_Attack3 x-table (Carock_init2.gml:93-101), arena_xl-relative ---
	var crk_cols = BossCarock.ATK3_COL_OFF
	check(crk_cols.size() == 14 and crk_cols[0] == 44 and crk_cols[1] == 52 \
		and crk_cols[6] == 212 and crk_cols[7] == 220 and crk_cols[13] == 388,
		"dg_Attack3 14 cols: [0]=44 [1]=52 [6]=212 [7]=220 [13]=388")

	# --- ATK_2 CUE2 arena-width formula (init2:62): CUE1 - (arena_w div 32)*8 ---
	var crk_c := BossCarock.new()
	crk_c.director.arena_w = 448              # the source's worked arena ($1C0)
	crk_c._compute_atk_constants()
	check(crk_c._atk2_cue2 == 40 and crk_c._atk2_cue3 == 16,
		"ATK_2 CUE2=40 / CUE3=16 at arena_w=448 (152 - (448/32)*8)")
	crk_c.director.arena_w = 480             # the port's max sealed arena
	crk_c._compute_atk_constants()
	check(crk_c._atk2_cue2 == 32, "ATK_2 CUE2=32 at arena_w=480")
	crk_c.free()

	# --- ATK_3 setup (update:217-245): 1 two-column safe gap, 12 armed >=160 ---
	var crk_s := BossCarock.new()
	crk_s.configure_ver(2)
	crk_s._setup_atk3()
	var crk_zeros := 0
	var crk_armed := 0
	var crk_min := 99999
	var crk_gap := -1
	for i in crk_s._atk3_timer.size():
		if crk_s._atk3_timer[i] == 0:
			crk_zeros += 1
			if crk_gap < 0:
				crk_gap = i
		else:
			crk_armed += 1
			crk_min = mini(crk_min, crk_s._atk3_timer[i])
	check(crk_zeros == 2 and crk_armed == 12, "ATK_3: 12 columns armed, 2-column safe gap")
	check(crk_gap % 2 == 0 and crk_s._atk3_timer[crk_gap] == 0 \
		and crk_s._atk3_timer[crk_gap + 1] == 0, "safe gap is an even-aligned adjacent pair")
	check(crk_min >= 160, "every armed column delay >= Attack3_DURATION1 (160)")
	crk_s.free()

	# --- CANON DAMAGE: reflected SoundWave = 2, gated on behavior (update_SoundWave.gml:6-33) ---
	var crk_host := ShotHost.new()
	get_root().add_child(crk_host)
	var crk := BossCarock.new()
	crk.solid = grid; crk.solid_w = gw; crk.solid_h = gh
	crk.configure_ver(1)
	crk_host.add_child(crk)
	crk.place_px(200, 200)
	crk.behavior = 1                           # shoot window: the reflect-valid frame
	var crk_hp0: int = crk.cur_hp              # dl_HP[10] = 16
	var crk_bb := crk.body_box()
	var crk_cx := int(crk_bb.position.x + crk_bb.size.x / 2)
	var crk_cy := int(crk_bb.position.y + crk_bb.size.y / 2)
	var crk_w := Projectile.make("soundwave", crk_cx, crk_cy, -1, 8192)
	crk_w.reflected = true
	crk_w.owner_go = crk
	crk_w.hspd = 0; crk_w.vspd = 0; crk_w.vspd_adj = 0
	crk_w.solid = grid; crk_w.solid_w = gw; crk_w.solid_h = gh
	crk_host.add_child(crk_w)
	crk_w.tick(null)
	check(crk.cur_hp == crk_hp0 - 2,
		"reflected SoundWave deals 2 while behavior==1 (%d->%d)" % [crk_hp0, crk.cur_hp])
	if is_instance_valid(crk_w):
		crk_w.free()
	# negative: behavior==0 -> Carock invulnerable (outside his shoot frame)
	crk.behavior = 0
	crk.hurt_cd = 0
	var crk_hp1: int = crk.cur_hp
	var crk_w2 := Projectile.make("soundwave", crk_cx, crk_cy, -1, 8192)
	crk_w2.reflected = true
	crk_w2.owner_go = crk
	crk_w2.hspd = 0; crk_w2.vspd = 0; crk_w2.vspd_adj = 0
	crk_w2.solid = grid; crk_w2.solid_w = gw; crk_w2.solid_h = gh
	crk_host.add_child(crk_w2)
	crk_w2.tick(null)
	check(crk.cur_hp == crk_hp1,
		"reflected SoundWave does NOTHING while behavior==0 (still %d)" % crk.cur_hp)
	if is_instance_valid(crk_w2):
		crk_w2.free()

	# --- SWORD does NOT damage Carock (Carock_update never calls the sword-collide) ---
	var crk_sw := BossCarock.new()
	crk_sw.solid = grid; crk_sw.solid_w = gw; crk_sw.solid_h = gh
	crk_sw.configure_ver(1)
	crk_host.add_child(crk_sw)
	crk_sw.place_px(300, 200)
	crk_sw.director.st = BossDirector.St.DUEL          # drive straight to the duel
	crk_sw.director.arena_x = 316
	crk_sw.director.arena_xl = 92
	crk_sw.director.arena_w = 448
	crk_sw._ground_y = crk_sw.yt + BossCarock.HH
	crk_sw._arena_ready = true
	var crk_swpl := Player.new()
	crk_swpl.solid = grid; crk_swpl.solid_w = gw; crk_swpl.solid_h = gh
	crk_swpl.behavior = Player.Behavior.STAB_STAND
	crk_swpl.x_scale = 1
	var crk_hit := false
	var crk_hp_sw: int = crk_sw.cur_hp
	for i in 200:
		var cbb := crk_sw.body_box()
		crk_swpl.xl = int(cbb.position.x) - 8
		crk_swpl.yt = int(cbb.position.y)
		if crk_swpl.sword_box().size.x > 0 and crk_swpl.sword_box().intersects(crk_sw.body_box()):
			crk_hit = true
		crk_sw.tick(crk_swpl)
		if not is_instance_valid(crk_sw) or crk_sw.dstate != GameObj.DState.NORMAL:
			break
	check(crk_hit, "player sword overlapped Carock's body during the duel")
	check(crk_sw.cur_hp == crk_hp_sw,
		"sword never dents Carock (%d unchanged) — reflect-only kill" % crk_sw.cur_hp)
	crk_sw.free()
	crk_swpl.free()

	# --- ver gate: ONLY ver-2 picks the ATK_2/ATK_3 FSM (Carock_update.gml:212-215) ---
	for crk_pair in [[1, false], [2, true]]:
		var crk_v: int = crk_pair[0]
		var crk_expect: bool = crk_pair[1]
		var crk_x := BossCarock.new()
		crk_x.solid = grid; crk_x.solid_w = gw; crk_x.solid_h = gh
		crk_x.configure_ver(crk_v)
		crk_host.add_child(crk_x)
		crk_x.place_px(300, 200)
		crk_x.director.st = BossDirector.St.DUEL
		crk_x.director.arena_x = 316
		crk_x.director.arena_xl = 92
		crk_x.director.arena_w = 448
		crk_x._ground_y = crk_x.yt + BossCarock.HH
		crk_x._arena_ready = true
		crk_x.sub_state = BossCarock.SS.ATK_1D    # at the 1D decision, timer elapsed
		crk_x.sub_state_timer = 0
		crk_x.attack_timer = 0                    # cooldown done
		crk_x.cur_hp = 1                          # < max/2 (the special-attack gate)
		var crk_pl := _player_at(2, 2)
		crk_x.tick(crk_pl)
		var crk_special := (crk_x.sub_state == BossCarock.SS.ATK_2A \
			or crk_x.sub_state == BossCarock.SS.ATK_3A)
		check(crk_special == crk_expect, "ver-%d %s ATK_2/3 from 1D (sub_state -> %d)" \
			% [crk_v, ("selects" if crk_expect else "NEVER selects"), crk_x.sub_state])
		crk_x.free()
		crk_pl.free()

	# --- ATK_2 flame-wall cadence: every 8 frames, 32px spacing (update:298-315) ---
	var crk_host2 := ShotHost.new()
	get_root().add_child(crk_host2)
	var crk_a := BossCarock.new()
	crk_a.solid = grid; crk_a.solid_w = gw; crk_a.solid_h = gh
	crk_a.configure_ver(2)
	crk_host2.add_child(crk_a)
	crk_a.place_px(316, 200)
	crk_a.director.st = BossDirector.St.DUEL
	crk_a.director.arena_x = 316
	crk_a.director.arena_xl = 92
	crk_a.director.arena_w = 448
	crk_a._ground_y = crk_a.yt + BossCarock.HH
	crk_a._arena_ready = true
	crk_a._atk2_yt = 40
	crk_a.sub_state = BossCarock.SS.ATK_2A
	crk_a.sub_state_timer = BossCarock.DURATION3   # 208
	crk_a._atk2_dir = 1                            # sweep right->left, into the arena
	crk_a._set_attack2x()
	var crk_pl2 := _player_at(2, 2)
	for i in BossCarock.DURATION3:
		if crk_a.sub_state != BossCarock.SS.ATK_2A:
			break
		crk_a.tick(crk_pl2)
	crk_pl2.free()
	var crk_flames := []
	for shot in crk_host2.shots:
		if shot[0] == "flame1":
			crk_flames.append(shot)
	check(crk_flames.size() >= 3, "ATK_2 spawned a flame wall (%d flames)" % crk_flames.size())
	var crk_space_ok := crk_flames.size() >= 2
	for k in range(1, crk_flames.size()):
		if absi(int(crk_flames[k][1]) - int(crk_flames[k - 1][1])) != 32:
			crk_space_ok = false
	check(crk_space_ok, "ATK_2 flames are 32px apart (ATK2_SPACING)")

	crk_host2.free()
	crk_host.free()


func _pool_and_finish() -> void:
	print("== GOC POOL: capped at 32 live shots ==")
	# W2-D: the pool is dl_goc1's 32 slots (GameObjectMgr_Create.gml:16-20),
	# filled ONLY by Projectile_init (addToProjectileList, Projectile_init.gml:8)
	# and probed by avail_uidx_goc(32). Old pin counted the "goc" GROUP (40
	# dummy Nodes -> full); a non-shot "goc" member (the Ganon3 bot is a GOB,
	# GameObject_create obj 52) holds no dl_goc1 slot.
	var dummies: Array = []
	for i in 40:
		var d := Node.new()
		d.add_to_group("goc")
		get_root().add_child(d)
		dummies.append(d)
	check(Projectile.pool_free(self), "pool free with 40 non-Projectile goc members (no dl_goc1 slot)")
	# dl_goc1 starts empty at this point (no earlier check may leave a shot in
	# the tree): slot 0 is the lowest free one
	var p_base := Projectile.avail_uidx_goc(32)
	check(p_base == 0, "pool empty before the fill: lowest free dl_goc1 slot is 0 (got %d)" % p_base)
	var pshots: Array = []
	for i in 31:
		var ps := Projectile.make("rock1", 0, 0, 1, 512)
		get_root().add_child(ps)
		pshots.append(ps)
	check(Projectile.pool_free(self) and Projectile.avail_uidx_goc(32) == 31,
		"pool still FREE at 31 live shots: avail_uidx_goc(32) = slot 31 (avail_uidx_goc.gml:1-24)")
	var p32 := Projectile.make("rock1", 0, 0, 1, 512)
	get_root().add_child(p32)
	pshots.append(p32)
	check(p32.update_idx == 31 and not Projectile.pool_free(self),
		"pool FULL at 32 live shots: the 32nd takes slot 31, then avail_uidx_goc(32) = -1")
	var p33 := Projectile.make("rock1", 0, 0, 1, 512)
	get_root().add_child(p33)
	check(p33.update_idx == -1 and p33.is_queued_for_deletion(),
		"33rd shot: addToProjectileList.gml:12-17 returns -1 (no dl_goc1 entry) -> never stepped "
		+ "(update_GameObjectMgr.gml:52-68), destroyed by the :79-94 sweep; the port drops it")
	pshots[5].queue_free()                       # state = 0 (avail_uidx_goc.gml:20)
	check(Projectile.avail_uidx_goc(32) == 5 and Projectile.pool_free(self),
		"a despawned shot frees its slot the same frame: lowest free is slot 5")
	for ps in pshots:
		ps.free()
	if is_instance_valid(p33):
		p33.free()
	check(Projectile.avail_uidx_goc(32) == 0,
		"freed shots release their slots: lowest free is slot 0 again (GO_destroy_1a.gml:10-16)")
	for d in dummies:
		d.free()

	_combat_fidelity_checks()
	_enemies_vi_checks()
	_hitbox_vii_checks()
	_area_viii_checks()
	_area_ix_checks()
	_gm_random_checks()
	_stalfos_hang_checks()
	_phase_c_checks()
	_door_ceremony_checks()
	_townsfolk_cross_checks()
	_dialogue_cost_checks()
	_r2_placement_checks()
	_r3_gate_checks()
	_enemy_fidelity_w2_checks()
	_enemy_fidelity_w5_checks()
	_attack_level_checks()
	_bubble_cling_checks()
	_carock_checks()
	_polish_a_pace_checks()
	_polish_b_checks()
	_ganon1_w5_checks()
	_ganon2_w6_checks()
	_ganon3_w7_checks()
	_b3_draw_checks()
	# APPENDED LAST: EnemyTyell.make consumes shared randi() draws — keep new
	# random consumers after every seeded section (probe append-only rule).
	_l4_tyell_palette_checks()
	_playtest_r1_checks()
	_r7_anim_crackle_checks()
	_dripper_checks()
	# APPENDED LAST: _tick_fokkeru consumes randi() draws
	_w1b_projectile_checks()
	# APPENDED LAST: EnemyTyell.make / the manager shuffle consume RNG draws
	_w2c_checks()
	_w2d_projectile_checks()
	_ra_projectile_checks()
	_rc_shot_checks()
	_rc_coord_checks()
	_re_gate_checks()
	_re_boss_checks()
	_re_shower_checks()
	_re_rebonack_checks()
	_re_death_checks()
	_re2_xp_checks()
	_re2_rebonack_checks()
	_re2_item3_checks()
	_h1_helmethead_checks()
	_h1_fenser_checks()
	_h1_spawner_checks()
	_h1_bossbot_checks()
	_r1_rng_checks()
	_w5_boss_checks()
	_w5_enemy_checks()
	_pose_enemy_checks()
	_bs2_enemyboss_checks()

	print("")
	if fails == 0:
		print("ALL ENEMY-AI CHECKS PASSED")
	else:
		printerr("%d CHECKS FAILED" % fails)
	for id in Node.get_orphan_node_ids():      # the players the tests above left behind
		var o := instance_from_id(id)
		if o is Player and not o.is_queued_for_deletion():
			o.free()
	quit(1 if fails > 0 else 0)


## W2 POLISH-A §3: the Enemy_update_2 pacer (Zora + Aruroda) + Enemy_update_3
## gravity. Every literal GML-derived (never from port output):
##   - hspd bytes: fwd(+1) $08 = ($08*1)&$FF; back(+1) $EF = (($10*1)&$FF)^$FF;
##     "fwd"(-1) $0F = (($10*-1)&$FF)^$FF (frwd_bkwd -1 is FALSY in GML — the
##     shipped facing-asymmetry); back(-1) $F8 = ($08*-1)&$FF (frwd_bkwd +1).
##   - displacement over the first move window: hspd $08 = 0.5 px/f applied by
##     updateX on ticks 2..64 (hspd set at end of tick k, stepped at k+1) =
##     63 steps * 8/16 px = floor(63*128/256) = 31 px.
##   - back window ticks 129..192: 64 steps * $EF = -(64*17*16)/256 = -68 px.
##   - windows: counter&$40 exit (frozen 64..127); decision only at 0/128.
##   - gravity: VSPD_GRAV 2 (Zora_init2:21 / Aruroda_init2:14) — vspd after n
##     airborne ticks = 2n; fall displacement = floor(n(n-1)/16) (updateY 4.4).
func _polish_a_pace_checks() -> void:
	print("== POLISH-A: Zora/Aruroda Enemy_update_2 pace + Enemy_update_3 fall ==")
	var db := _db()
	var plr := _player_at(spawn.x + 18, spawn.y)      # far right: facing stays +1
	# R1: Zora_update.gml:11/:51/:58 read the GLOBAL g.counter1 (the old port
	# read its own counter, which this probe's tick() advanced from 0, so it
	# never hit 0 or a &63 multiple before tick 64). Hold g.counter1 at 1
	# for the Zora sub-blocks: `!g.counter1` false (no rise to timer 80) and
	# g.counter1 & 63 != 0 (no spit roll / re-face) -- the pacer-only setup
	# these checks assume.
	var pol_gc := GameObj.gcounter1
	GameObj.gcounter1 = 1

	# --- facing-RIGHT Zora: fwd window / pause / back-up flip ---
	var z := EnemyEmplace.make(EnemyEmplace.Kind.ZORA, db["ZoraA"], 1)
	_wire(z, (spawn.x + 8) << 3, (spawn.y - 4) << 3)   # CS rows 18/19: feet at yt+32
	z.facing = 1
	z.frwd_bkwd = 1                                    # Zora_init2:26
	z.timer = 0
	var zx0 := z.xl
	for i in 64:
		z.tick(plr)
	check(z.xl - zx0 == 31,
		"pol_ zora fwd window: +31px over ticks 1-64 ($08 = 0.5 px/f, "
		+ "Enemy_update_2:24 fwd branch; got %+d)" % (z.xl - zx0))
	check(z.hspd == 0, "pol_ zora pause window entered: hspd cleared at counter $40")
	for i in 63:
		z.tick(plr)                                    # ticks 65..127: frozen
	check(z.xl - zx0 == 31,
		"pol_ zora pause window $40-7F: no displacement (got %+d)" % (z.xl - zx0))
	z.tick(plr)                                        # tick 128: the back-up decision
	check(z.hspd == 0xEF,
		"pol_ zora counter $80 + band ok: hspd byte $EF = (($10*1)&$FF)^$FF "
		+ "= -1.0625 px/f (got $%02X)" % z.hspd)
	for i in 64:
		z.tick(plr)                                    # ticks 129..192: back window
	check(z.xl - zx0 == 31 - 68,
		"pol_ zora back window: -68px (64 steps * $EF; net %+d == -37)" % (z.xl - zx0))
	# standing freezes the pacer (Zora_update:72-77: counter++/pace only if !timer)
	var zpc := z.pace_counter
	z.timer = 80
	var zx1 := z.xl
	for i in 10:
		z.tick(plr)
	check(z.pace_counter == zpc and z.xl == zx1,
		"pol_ zora stand (timer>0): pace counter frozen, no drift")
	z.free()

	# --- facing-LEFT Zora: the ±1-truthiness inversion (port as written) ---
	var z2 := EnemyEmplace.make(EnemyEmplace.Kind.ZORA, db["ZoraA"], 1)
	_wire(z2, (spawn.x + 8) << 3, (spawn.y - 4) << 3)
	z2.facing = -1
	z2.frwd_bkwd = -1                                  # init frwd_bkwd = facing_dir
	z2.timer = 0
	var pll := _player_at(spawn.x + 2, spawn.y)        # player LEFT keeps facing -1
	z2.tick(pll)
	check(z2.hspd == 0x0F,
		"pol_ zora facing -1 'forward': frwd_bkwd -1 is FALSY -> hspd $0F = "
		+ "(($10*-1)&$FF)^$FF = +0.9375 px/f AWAY from facing (got $%02X)" % z2.hspd)
	z2.pace_counter = 127
	z2.tick(pll)                                       # -> 128: back-up decision
	check(z2.hspd == 0xF8,
		"pol_ zora facing -1 back-up: frwd_bkwd +1 truthy -> hspd $F8 = "
		+ "($08*-1)&$FF = -0.5 px/f TOWARD facing (got $%02X)" % z2.hspd)
	z2.free()
	pll.free()

	# --- band gate: near the left room edge the counter-$80 back-up is skipped
	# (wINwAll(x-$18,$30, 0,rm_w) fails when xc < $18) -> forward branch ---
	var z3 := EnemyEmplace.make(EnemyEmplace.Kind.ZORA, db["ZoraA"], 1)
	_wire(z3, 8, (spawn.y - 4) << 3)                   # xc = 16 < $18 = 24
	z3.facing = 1
	z3.frwd_bkwd = 1
	z3.timer = 0
	z3.pace_counter = 127
	z3.tick(plr)
	check(z3.hspd == 0x08,
		"pol_ zora band FAIL at the room edge: $80 decision goes FORWARD "
		+ "($08, not $EF; got $%02X)" % z3.hspd)
	z3.free()
	GameObj.gcounter1 = pol_gc

	# --- Aruroda: same pacer every frame + Enemy_update_3 gravity ---
	var ar := EnemyEmplace.make(EnemyEmplace.Kind.ARURODA, db["Aruroda01"], 1)
	_wire(ar, (spawn.x + 8) << 3, (spawn.y - 4) << 3)  # 32-tall: feet at yt+32
	ar.facing = 1
	ar.frwd_bkwd = 1
	var ax0 := ar.xl
	for i in 64:
		ar.tick(plr)
	check(ar.xl - ax0 == 31,
		"pol_ aruroda paces the same +31px window (Enemy_update_2 shared; got %+d)"
		% (ar.xl - ax0))
	ar.free()
	var ar2 := EnemyEmplace.make(EnemyEmplace.Kind.ARURODA, db["Aruroda01"], 1)
	_wire(ar2, (spawn.x + 8) << 3, (spawn.y - 12) << 3)  # airborne over the runway
	ar2.facing = 1
	ar2.frwd_bkwd = 1
	var ay0 := ar2.yt
	for i in 8:
		ar2.tick(plr)
	check(ar2.vspd == 16,
		"pol_ aruroda grav 2 = 0.125 px/f^2: vspd 2n = $10 after 8 airborne ticks "
		+ "(Aruroda_init2:14; got %d)" % ar2.vspd)
	check(ar2.yt - ay0 == 3,
		"pol_ aruroda fall displacement floor(n(n-1)/16) = 3px after 8 ticks (got %d)"
		% (ar2.yt - ay0))
	for i in 200:
		ar2.tick(plr)
	check(ar2.vspd == 0 and ((ar2.yt + 32) & 7) == 0,
		"pol_ aruroda lands + clips: vspd 0, feet snapped to a tile top "
		+ "(Enemy_update_3 grounded branch; yt=%d vspd=%d)" % [ar2.yt, ar2.vspd])
	ar2.free()
	plr.free()


## The NPC_4 door-service ceremony, re-keyed to the GM `counter` axis: 6f greet ->
## counter -1 approach -> 1/16/32 open -> 33-63 step-in -> 64 served -> 126 close
## -> 128 inside -> come-out -> 0 idle. Plus the ver->TYPE service map.
func _door_ceremony_checks() -> void:
	print("== DOOR CEREMONY (NPC_4 counter FSM + ver->TYPE) ==")
	# ver -> service TYPE (DialogueWindow_Create:45-53): 1=life 2=magic 3=save
	for pair in [[1, "life"], [2, "magic"], [3, "save"]]:
		var t := NPC.make("NPC_4", "TownA_000", 1, "00_01_", "", int(pair[0]))
		check(t.house_effect == str(pair[1]), "NPC_4 ver %d -> %s" % [pair[0], pair[1]])
		t.free()
	var npc := NPC.make("NPC_4", "TownA_000", 1, "00_01_", "", 1)
	get_root().add_child(npc)                 # talk()/service use get_tree()
	npc.solid = grid
	npc.solid_w = gw
	npc.solid_h = gh
	npc.place_px(spawn.x << 3, spawn.y << 3)
	var pkd := _player_at(spawn.x + 2, spawn.y)
	DialogueBox.is_open = false
	for i in 24:
		npc.tick(pkd)                         # settle to the floor + idle-pace
	check(npc.ground_y > 0, "door NPC captured its ground line")
	check(npc.door_counter == 0, "boots idle-pacing at counter 0")
	# talk: greet with the box OPEN; after 6 frames the walk is armed (counter -1)
	DialogueBox.is_open = true
	npc.talk(pkd)
	for i in 8:
		npc.tick(pkd)
	check(npc.door_counter == -1, "6f greet -> counter -1 (armed to approach)")
	# close the box -> approach, open the door, step in, open the served window
	DialogueBox.is_open = false
	var reached_open2 := false
	var served_opened := false
	for i in 220:
		npc.tick(pkd)
		if npc.door_state == 2:
			reached_open2 = true
		if npc.entry_open:
			served_opened = true
		if npc.door_counter == 128:
			break
	check(reached_open2, "door reaches OPEN2 (counter 32)")
	check(served_opened, "pc_can_enter opens the served window (counter 64)")
	check(npc.door_counter == 128 and not npc.entry_open,
		"door shuts at 126 -> inside (128), served window closed")
	# with the PC nearby she dwells, emerges, and walks back down to idle
	pkd.xl = npc.door_xc
	var out := false
	for i in 600:
		npc.tick(pkd)
		if npc.door_counter == 0:
			out = true
			break
	check(out, "she emerges + walks back down to idle (counter 0)")
	check(not npc.entry_open, "the house is closed again once she's back")
	npc.queue_free()
	pkd.free()
	# NPC_5 (interior door): boots INSIDE (counter 128), stays inside while Link is
	# far, and emerges once he is within 96px (NPC_init2:211 / NPC_4_update:145-169).
	var n5 := NPC.make("NPC_5", "TownA_000", 1, "05_00_", "", 1)
	get_root().add_child(n5)
	n5.solid = grid
	n5.solid_w = gw
	n5.solid_h = gh
	n5.place_px(spawn.x << 3, spawn.y << 3)
	check(n5.door_counter == 128, "NPC_5 boots INSIDE (counter 128)")
	var far := _player_at(spawn.x + 60, spawn.y)   # 480px away (>96)
	for i in 160:
		n5.tick(far)
	check(n5.door_counter == 128, "stays inside while Link is far (>96px)")
	far.xl = n5.xl                                  # bring Link to her door
	var emerged := false
	for i in 400:
		n5.tick(far)
		if n5.door_counter != 128:
			emerged = true
			break
	check(emerged, "emerges once Link is within 96px")
	# in_despawn_dist.gml with Link at 600 in a wide room: the old view is 472..727
	var n5_rm := GmView.rm_w
	GmView.rm_w = 2048
	far.xl = 600 - 8
	var gone: Array = []
	for x in [119, 120, 1079, 1080]:
		n5.door_counter = 0
		n5.door_xc = x
		n5.facing = 1
		n5.timer_a1 = 10
		n5.xl = x - 8
		n5.tick(far)
		gone.append(n5.door_counter == 128)
	GmView.rm_w = n5_rm
	check(gone == [true, false, false, true], "she is back inside 352 px off the old view (got %s)" % [gone])
	n5.queue_free()
	far.free()


## Wandering townsfolk (NPC_2/NPC_3) are ONE-WAY CROSSERS (NPC_3_update): per-VER
## speed 16/12/8/12, a frozen spawn direction re-asserted every frame (no
## turn-around), and a cull 352px past the original 256-wide view (in_despawn_dist).
func _townsfolk_cross_checks() -> void:
	print("== TOWNSFOLK ONE-WAY CROSS (NPC_2/NPC_3, NPC_3_update) ==")
	# per-VER speed byte: ver1=16, ver2=12, ver3=8, ver4=12 (Spawner_NPC_update)
	var want := [16, 12, 8, 12]
	for v in [1, 2, 3, 4]:
		var t := NPC.make("NPC_2", "TownA_030", -1, "02_0%d_" % (v - 1))
		t.setup_cross(v, 1)
		check(t.cross_spd == want[v - 1], "VER %d speed byte = %d" % [v, want[v - 1]])
		t.free()
	# a wide open floor so a crosser can traverse + cull without hitting a wall
	var W := 240
	var H := 26
	var g := PackedInt32Array()
	g.resize(W * H)
	g.fill(0)
	for x in W:
		g[24 * W + x] = 1
		g[25 * W + x] = 1
	var t2 := NPC.make("NPC_2", "TownA_030", -1, "02_00_", "Jack", 1)
	t2.solid = g
	t2.solid_w = W
	t2.solid_h = H
	t2.add_to_group("townsfolk")
	get_root().add_child(t2)
	t2.setup_cross(1, 1)                     # ver1 = 1.0 px/f, walk right
	t2.place_px(5 * 8, 18 * 8)
	var pl := Player.new()
	pl.solid = g
	pl.solid_w = W
	pl.solid_h = H
	pl.place_at(10, 20)
	for i in 20:
		pl.tick()
	for i in 30:                             # settle to the floor + begin crossing
		t2.tick(pl)
	var start_x := t2.xl
	check(t2.hspd == 16, "moves at hspd 16 (1.0 px/f), byte set from cross_spd")
	var one_way := true
	var max_x := t2.xl
	var despawned := false
	for i in 900:
		if not is_instance_valid(t2) or t2.is_queued_for_deletion():
			despawned = true
			break
		t2.tick(pl)
		if t2.facing != 1:
			one_way = false
		max_x = maxi(max_x, t2.xl)
	check(max_x - start_x > 300, "traverses the street (moved %d px one way)" % (max_x - start_x))
	check(one_way, "never turns around (facing stays +1)")
	check(despawned, "culled after crossing 352px past the view (in_despawn_dist)")
	check(not t2.is_in_group("townsfolk"), "frees its population slot on cull")
	if is_instance_valid(t2):
		t2.queue_free()
	pl.free()


## GM shows ONE context page per open (update_Dialogue_1a), never A->B->C, and
## "-P" is a literal cost token with the price glued in front (NPC_B game host /
## NPC_D map shop) -- so the box reads "60-P TO PLAY", never a bare "-P".
func _dialogue_cost_checks() -> void:
	print("== DIALOGUE: one context page + -P cost (NPC_B / NPC_D) ==")
	var gb := NPC.make("NPC_B", "TownA_007", 1, "0B_00_", "", 1)   # target game, COST 60
	check(gb.talk_pages.size() == 1, "game host shows ONE page (not paginate-all)")
	check(str(gb.talk_pages[0]) == "60-P TO<PLAY<TARGET<GAME.",
		"reads '60-P TO PLAY...' with the cost glued on")
	check(not str(gb.talk_pages[0]).begins_with("-P"), "no bare -P (cost prefixed)")
	gb.free()
	var mb := NPC.make("NPC_D", "TownA_007", 1, "0D_00_", "", 1)   # map shop, COST 5000
	check(str(mb.talk_pages[0]) == "GREAT DEAL<FOR THIS<MAP! ONLY<5000-P.",
		"map shop inserts 5000 before -P")
	mb.free()
	var tp := NPC.make("NPC_2", "TownA_030", -1, "02_00_", "Jack", 1)   # townsperson
	check(tp.talk_pages.size() == 1
		and str(tp.talk_pages[0]) == "I AM MUCH<TOO BUSY<TO TALK TO<A STRANGER.",
		"townsfolk: one page of real gossip (02_00_), no -P mangling")
	tp.free()


## R2 placement + anchors: NPCs have NO gravity (NPC_init2 places + snaps,
## no update script calls updateY); NPC_0 v1/v2 + NPC_C are invisible sprite-533
## anchors; NPC_8 v1 is a fairy floating at its authored spot.
func _r2_placement_checks() -> void:
	print("== R2 PLACEMENT (no gravity / invisible anchors / fairy) ==")
	var W := 40
	var H := 30
	var g := PackedInt32Array()
	g.resize(W * H)
	g.fill(0)
	for x in W:
		g[27 * W + x] = 1                     # floor top at y = 216
	# crosser placed mid-air: feet snap to the floor INSTANTLY (init2:165-172)
	var c := NPC.make("NPC_3", "TownA_030", 1, "03_01_", "Mary", 4)
	c.solid = g
	c.solid_w = W
	c.solid_h = H
	c.setup_cross(4, 1)
	c.place_px(80, 100)                       # authored mid-air
	check(c.yt == 216 - 32, "crosser snaps feet to the floor at place time (yt=%d)" % c.yt)
	var pl := Player.new()
	pl.solid = g
	pl.solid_w = W
	pl.solid_h = H
	pl.place_at(10, 25)
	for i in 10:
		pl.tick()
	var y0 := c.yt
	for i in 30:
		c.tick(pl)
	check(c.yt == y0, "no per-frame gravity: crosser holds its line (yt=%d)" % c.yt)
	c.queue_free()
	# fairy: floats at the authored mid-air spot, never falls
	var f := NPC.make("NPC_8", "TownA_089", 1, "08_00_", "", 1)
	f.solid = g
	f.solid_w = W
	f.solid_h = H
	f.place_px(168, 111)
	check(f.is_fairy, "NPC_8 ver1 is the fairy")
	for i in 30:
		f.tick(pl)
	check(f.yt == 111, "fairy floats at its authored y (%d)" % f.yt)
	f.free()
	# the sign (NPC_0 v2) DRAWS pole+board (NPC_draw's ver-2 branch overrides
	# the placement box); _INVIS (v1) + spell-seq (NPC_C) stay invisible
	var s0 := NPC.make("NPC_0", "TownA_009", 2, "00_03_", "", 2)
	check(s0.is_sign and not s0.is_invisible,
		"NPC_0 ver2 (town sign) draws the pole+board composite")
	s0.free()
	var s1 := NPC.make("NPC_0", "TownA_030", 1, "00_08_", "", 1)
	check(s1.is_invisible, "NPC_0 ver1 (_INVIS) is invisible")
	s1.free()
	var sc := NPC.make("NPC_C", "WestA_036", 1, "0C_00_", "", 1)
	check(sc.is_invisible and sc.covers_hole,
		"NPC_C is invisible and plugs its 2x2 hole cover")
	# the cover: place over a hole and assert the cells went solid
	var g2 := g.duplicate()
	sc.solid = g2
	sc.solid_w = W
	sc.solid_h = H
	g2[27 * W + 20] = 0                       # a hole under the spawn
	g2[27 * W + 21] = 0
	sc.place_px(160, 184)                     # feet at 216 -> block rows 27/28
	check((g2[27 * W + 20] & 1) == 1 and (g2[27 * W + 21] & 1) == 1,
		"NPC_C cover made the hole cells solid")
	sc.free()
	pl.free()


## R3 gates: the NPC_update_2 talk gate, the quest-item bit switch, the NPC_5
## Exit.open handshake, and the wizard already-taught page (t8 defects).
func _r3_gate_checks() -> void:
	print("== R3 GATES (talk / quest / exit-open / wizard page) ==")
	var pl := _player_at(spawn.x + 2, spawn.y)
	for i in 60:                               # settle to the floor (talk needs ogr=0)
		if pl.ogr == 0:
			break
		pl.tick()
	check(pl.ogr == 0, "probe player grounded for the talk-gate checks")
	# talk gate: door NPC talkable only at counter 0 and >=20px off her door
	var d := NPC.make("NPC_4", "TownA_009", 1, "04_00_", "Jill", 1)
	d.solid = grid
	d.solid_w = gw
	d.solid_h = gh
	d.place_px(spawn.x << 3, spawn.y << 3)
	d.xl = d.door_xc - 8                       # standing AT her door
	check(not d.can_talk(pl), "at the door (<20px): not talkable (NPC_update_2:39)")
	d.xl = d.door_xc - 28                      # paced away
	check(d.can_talk(pl), "20px+ off the door, idle: talkable")
	d.door_counter = 40                        # mid-ceremony
	check(not d.can_talk(pl), "mid-ceremony (counter!=0): NOT talkable (t8-4/9/10)")
	d.door_counter = 128                       # inside
	check(not d.can_talk(pl), "inside (128): NOT talkable (t8-6)")
	d.free()
	# quest gate: Mido needs the flower (bit 524288); Rauru is always open
	var q := NPC.make("NPC_5", "TownA_007", 1, "05_03_", "Barb", 1)
	q.quest_id = "_Mido_Spell"
	Player.items = 0
	check(not q._quest_complete(), "Mido quest locked without the flower")
	Player.items = 524288
	check(q._quest_complete(), "Mido quest opens with items bit 524288")
	Player.items = 0
	q.quest_id = "_Rauru_Spell"
	check(q._quest_complete(), "Rauru quest is authored always-open")
	# exit handshake: her door goes into Main's tables; the authored row stays what it is
	# (Exit_construct.gml:43 reads it again at every room start)
	var ex := {"name": "_TownA_901", "open": 0}
	var house := HouseHost.new()
	house.add_child(q)
	q.door_exit = ex
	q._toggle_exit(true)
	check(house.opened_exits.has("_TownA_901") and house.closed_exits.is_empty() and ex["open"] == 0,
		"served window opens the co-located exit")
	q._toggle_exit(false)
	check(house.closed_exits.has("_TownA_901") and house.opened_exits.is_empty() and ex["open"] == 0,
		"window end closes it again")
	house.free()
	# wizard: already-known spell -> page D, not the learn page (t8-8)
	var w := NPC.make("NPC_7", "TownA_096", 1, "07_00_", "Adam", 1)
	check(str(w.pages.get("D", "")) == "BOULDER<CIRCLE...>",
		"wizard revisit page D extracted (was dropped: _dlg var form)")
	w.spell_id = 1
	Player.spells_learned = 1                  # SHIELD already known
	check((Player.spells_learned & w.spell_id) != 0,
		"already-taught path selects page D (bit check)")
	w.free()
	pl.free()
	# data: the Mido wise-house door is authored CLOSED (open=0) so Link can't
	# walk in before the ceremony (PC_update_1c:163 only scans open exits)
	var f := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	var db: Dictionary = JSON.parse_string(f.get_as_text())
	var found_closed := false
	for e in db.get("rooms", {}).get("_TownA_9", {}).get("exits", []):
		if str(e.get("name", "")) == "_TownA_901":
			found_closed = int(e.get("open", 1)) == 0
	check(found_closed, "_TownA_901 (Mido wise door) authored open=0 in spawns.json")
	# NPC_6 down/up-thrust masters (update_Dialogue_1a:44-62): talk teaches the
	# skill bit; revisit keeps it. skills starts 0 -> earned, not free.
	var prev_skills := Player.skills
	Player.skills = 0
	var m1 := NPC.make("NPC_6", "TownA_096", 1, "06_00_", "Finn", 1)   # ver1 downthrust
	check(m1.is_master, "NPC_6 flagged is_master")
	get_root().add_child(m1)
	m1._lesson_page()                                 # the box asks once it is up
	check((Player.skills & 1) != 0 and m1._lesson_ver == "A", "down-stab master teaches skill bit 1")
	m1._lesson_page()                                 # revisit -> page B, bit stays set
	check((Player.skills & 1) != 0, "revisit keeps the down-stab skill")
	m1.free()
	var m2 := NPC.make("NPC_6", "TownA_096", 1, "06_01_", "Tony", 2)   # ver2 upthrust
	get_root().add_child(m2)
	m2._lesson_page()
	check((Player.skills & 2) != 0, "up-stab master teaches skill bit 2")
	m2.free()
	Player.skills = prev_skills
	# data: the two masters live in shared-tile basements -> attributed per-room
	var m64 := false
	for e in db.get("rooms", {}).get("_TownA_64", {}).get("spawns", []):
		if str(e.get("obj", "")) == "NPC_6" and int(e.get("ver", 0)) == 1:
			m64 = true
	check(m64, "_TownA_64 (Mido basement) carries NPC_6 v1 downthrust master")
	var m67 := false
	for e in db.get("rooms", {}).get("_TownA_67", {}).get("spawns", []):
		if str(e.get("obj", "")) == "NPC_6" and int(e.get("ver", 0)) == 2:
			m67 = true
	check(m67, "_TownA_67 (Darunia basement) carries NPC_6 v2 upthrust master")
	_talk_checks()


## NPC_update_1/_2.gml, NPC_activate_dialogue.gml, GOB_body_collide_pc_body_1a.gml.
func _talk_checks() -> void:
	print("== TALK (NPC_update_1 / _2) ==")
	var pl := _player_at(spawn.x + 2, spawn.y)
	for i in 60:
		if pl.ogr == 0:
			break
		pl.tick()
	var view_x := GmView.xl
	var view_y := GmView.yt
	var gc := GameObj.gcounter1
	GmView.xl = pl.xl - 200
	GmView.yt = pl.yt - 100
	var make_npc := func(o: String, v: int, dx: int) -> NPC:
		var n := NPC.make(o, "TownA_000", 1, "01_01_", "Jill", v)
		n.solid = grid
		n.solid_w = gw
		n.solid_h = gh
		n.place_px(pl.xl + dx, pl.yt)
		get_root().add_child(n)
		return n
	# BodyHB row 20 = [-12, 0, 41, 33] against Link's row 26 = [1, 0, 14, 30];
	# a sign has row 2 = [2, 3, 13, 24].
	var reach: Array = []
	for o in [["NPC_1", 1], ["NPC_0", 2]]:
		var n: NPC = make_npc.call(o[0], o[1], 0)
		var hit: Array = []
		for dx in range(-40, 41):
			n.xl = pl.xl + dx
			if n.in_talk_range(pl):
				hit.append(dx)
		reach.append([hit.min(), hit.max(), hit.size()])
		n.free()
	check(reach == [[-27, 26, 54], [-13, 12, 26]], "tk_ who is near enough to talk to (got %s)" % [reach])
	# the press greets him, stops the stab, and he keeps still, both face to face
	DialogueBox.is_open = false
	GameObj.gcounter1 = 1
	var who: NPC = make_npc.call("NPC_1", 1, 20)
	who.facing = 1
	GameInput.attack_pressed = true
	pl.attack_phase = 1
	who.tick(pl)
	var t0 := [who._talking, who.talked_to_count, pl.attack_phase, who.facing]
	DialogueBox.is_open = true
	GameInput.attack_pressed = false
	pl.x_scale = -1
	GameObj.gcounter1 = 2
	who.tick(pl)
	var t1 := [who.facing, pl.x_scale]
	who.xl = pl.xl                          # dir_to_pc.gml: level with him = -1
	who.tick(pl)
	t1.append_array([who.facing, pl.x_scale])
	check(t0 == [true, 1, 0, 1] and t1 == [-1, 1, -1, 1], "tk_ a greeting, then face to face (got %s %s)" % [t0, t1])
	# once it is over he looks for Link on every 64th frame only
	DialogueBox.is_open = false
	who.xl = pl.xl - 20
	who.facing = -1
	who.tick(pl)
	var f63 := who.facing
	GameObj.gcounter1 = 64
	who.tick(pl)
	check(not who._talking and f63 == -1 and who.facing == 1, "tk_ he turns to Link every 64th frame")
	# in the air nobody answers but the fairy's friend and Ache
	GameInput.attack_pressed = true
	var ogr := pl.ogr
	pl.ogr = 1
	who.tick(pl)
	check(not who._talking, "tk_ not to an airborne Link")
	pl.ogr = ogr
	# someone at a door is heard before the passer-by who was asked in the same frame
	var takes: Array = []
	for pair in [["NPC_2", "NPC_3"], ["NPC_2", "NPC_4"], ["NPC_3", "NPC_4"], ["NPC_3", "NPC_3"],
			["NPC_1", "NPC_4"], ["NPC_2", "NPC_1"]]:
		DialogueBox.is_open = false
		var a: NPC = make_npc.call(pair[0], 1, 10)
		var b: NPC = make_npc.call(pair[1], 1, 10)
		if b.is_door:
			b.door_xc = pl.xl + 60
		a._update_2(pl)
		DialogueBox.is_open = true
		b._update_2(pl)
		takes.append([a._talking, a.talked_to_count, b._talking])
		a.free()
		b.free()
	check(takes == [[false, 0, true], [false, 0, true], [false, 0, true], [true, 1, false],
		[true, 1, false], [true, 1, false]], "tk_ who is heard when two are asked (got %s)" % [takes])
	# a door lady looks back at her door while the text is still up
	DialogueBox.is_open = false
	var lady: NPC = make_npc.call("NPC_4", 1, 10)
	lady.door_xc = pl.xl + 60
	lady.facing = -1
	lady._update_2(pl)
	DialogueBox.is_open = true
	GameInput.attack_pressed = false
	var turns: Array = []
	for i in 7:
		lady.tick(pl)
		turns.append(lady.facing)
	check(turns == [-1, -1, -1, -1, -1, 1, 1] and lady.door_counter == -1,
		"tk_ after 6 frames she turns to her door, box or no box (got %s)" % [turns])
	lady.free()
	who.free()
	# GameObject_create.gml:47: as a room starts, everyone looks left
	GameObj.pc_unplaced = true
	var fresh: NPC = make_npc.call("NPC_4", 1, -100)
	fresh.take_create_dir(pl)
	var f0 := fresh.facing
	GameObj.pc_unplaced = false
	fresh.take_create_dir(pl)
	check(f0 == -1 and fresh.facing == 1, "tk_ townspeople look left as the room starts")
	fresh.free()
	DialogueBox.is_open = false
	GameInput.attack_pressed = false
	GameObj.gcounter1 = gc
	GmView.xl = view_x
	GmView.yt = view_y
	pl.free()


## Phase C: the six ex-generic roster enemies now on their real AI.
func _phase_c_checks() -> void:
	var db := _db()
	print("== PHASE C: Aneru == Octorok ==")
	var an := EnemyWalker.make_octorok(db["Aneru01"], 1)
	check(an.kind == EnemyWalker.Kind.OCTOROK, "Aneru routes to the Octorok kind")
	check(an.hops, "Aneru hops (abilities&8)")
	var an2 := EnemyWalker.make_octorok(db["Aneru01"], 2)
	check(an2.ver == 2, "Aneru v2 is the walking variant")

	print("== PHASE C: Blaze (floor flame / hopper / sized) ==")
	var bl2 := EnemyBlaze.make(db["Blaze01"], 2)
	check(bl2.hops, "Blaze v2 hops (ember-trail)")
	# grounded exactly on the runway floor (feet at (spawn.y+1)<<3)
	_wire(bl2, spawn.x << 3, ((spawn.y + 1) << 3) - 16)
	var pkb := _player_at(spawn.x + 6, spawn.y)   # to the right
	bl2.tick(pkb)                                  # settle: ogr -> 0
	bl2.timer = 0
	bl2.ogr = 0
	bl2._kids.clear()
	bl2.tick(pkb)                                  # grounded + ready -> JUMP
	check((bl2.vspd & 128) != 0 and bl2.hspd != 0, "Blaze v2 jump launches toward the PC")
	check(bl2._kids.size() == 1, "Blaze v2 drops an ember kid on the jump")
	var bl6 := EnemyBlaze.make(db["Blaze01"], 6)
	check(bl6.cur_hp == 1 and bl6.size == 2, "Blaze v6: HP row 1 (= 1), size 2 without a _Size row")
	pkb.free()
	bl2.free()
	bl6.free()

	print("== PHASE C: FieryMoa (Moa_B strafer) ==")
	var fm := EnemyFieryMoa.make(db["Moa_B"], 1)
	_wire(fm, 300, 200)
	var pkf := _player_at(20, 12)
	pkf.hspd = 0
	pkf.hspd_dir = -1
	fm.tick(pkf)
	check(fm.hspd == 32 and fm.xl == GmView.xl - 16 and fm.timer == 80 + 37 + 8
			and fm.state == EnemyFieryMoa.St.ENTER,
		"FieryMoa enters behind his back at 2 px/f, timer 80 + 37 + 8 (got %d, x %d, %d)" % [
		fm.hspd, fm.xl, fm.timer])
	fm.tick(pkf)
	check(fm.vspd == 4 or fm.vspd == 252, "FieryMoa bobs vertically each frame")
	pkf.free()
	fm.free()

	print("== PHASE C: Boggnipp (flying charge-hopper) ==")
	var bg := EnemyBoggnipp.make(db["Boggnipp01"], 1)
	_wire(bg, 200, 300)
	check(bg.yt == 295, "Boggnipp hovers at spawn_yt - 5 (YT_IDLE)")
	var pkg := _player_at(15, 18)
	pkg.xl = bg.xl + 150             # inside AGRO_DIST 208, outside ATTACK_DIST 80
	pkg.yt = bg.yt
	bg.facing = 1
	bg.state = EnemyBoggnipp.St.IDLE
	bg.tick(pkg)
	check(bg.state == EnemyBoggnipp.St.CHARGE, "Boggnipp charges when the PC enters agro range")
	pkg.free()
	bg.free()

	print("== PHASE C: BossBot (BoBoA -> 5-Bot burst) ==")
	var bb := EnemyBossBot.make(db["BoBoA"], 1)
	_wire(bb, 200, 300)
	var host := Node2D.new()
	get_root().add_child(host)
	host.add_child(bb)
	bb.cur_hp = bb.hp_max - 9          # past the split threshold
	var pkbb := _player_at(20, 18)
	bb.tick(pkbb)
	var bots := 0
	for c in host.get_children():
		if c is EnemyBot:
			bots += 1
	check(bots == 5, "BossBot bursts into 5 Bot_A children (%d)" % bots)
	check(bb.dead, "BossBot is consumed by the burst")
	pkbb.free()
	host.queue_free()

	print("== PHASE E: Tyell (camouflaged launcher brick) ==")
	var ty := EnemyTyell.make(1)              # ver 1: vertical line-up launcher
	_wire(ty, 300, 300)
	var pkt := _player_at(38, 40)             # far: no promote
	pkt.xl = 3000
	pkt.yt = 3000
	ty.tick(pkt)
	check(ty.state == EnemyTyell.St.IDLE, "Tyell stays camouflaged while the PC is far")
	pkt.xl = ty.xl                            # PC directly below within AGRO_DIST
	pkt.yt = ty.yt + 100
	ty.tick(pkt)
	check(ty.state == EnemyTyell.St.COUNTDOWN, "Tyell arms when the PC comes in range")
	ty.countdown = 0
	ty.timer = 0     # skip the IDL1 128f intro gate (Tyell_init2:73 timer = IDL1_DUR)
	ty.tick(pkt)                              # countdown done -> launch
	check(ty.state == EnemyTyell.St.ATK1 and (ty.vspd & 128) == 0 and ty.vspd != 0,
		"ver-1 Tyell launches DOWN toward the PC (line-up axis)")
	# a glove sword-smash shatters an idle brick (stand-stab tip lands in the box)
	var ty2 := EnemyTyell.make(1)
	_wire(ty2, 300, 300)
	Player.items = 2                          # the glove
	var pks2 := _player_at(38, 38)
	pks2.xl = ty2.xl - 20                     # tip = xl+8+20 = brick centre-ish
	pks2.yt = ty2.yt - 3
	pks2.x_scale = 1
	pks2.behavior = Player.Behavior.STAB_STAND
	check(ty2._box().has_point(Vector2(pks2.sword_scan_point())), "sword tip is in the brick")
	ty2.tick(pks2)
	check(ty2.dead, "glove sword-smash breaks an idle Tyell")
	# without the glove it does NOT break
	var ty3 := EnemyTyell.make(1)
	_wire(ty3, 300, 300)
	Player.items = 0                          # no glove
	ty3.tick(pks2)
	check(not ty3.dead, "no glove: the brick resists the sword")
	ty3.free()
	pkt.free()
	pks2.free()
	ty.free()
	ty2.free()
	# R1 residue pins (literals from GML):
	check(EnemyTyell.AGRO_DIST == 256,
		"ty_ manager AGRO_DIST = 256 (TyellManager_init1:2 via Tyell_init2:1-4)")
	check(EnemyTyell.ANIM[0][0] == 1 and EnemyTyell.ANIM[1][0] == 8
			and EnemyTyell.ANIM[2][0] == 8 and EnemyTyell.DONE1_DUR == 32,
		"ty_ crumble anim 1/8/8 + 32f corpse (Tyell_init2:29-41, update:166)")



## Combat Fidelity II: BodyHB table, data-driven boxes, boss death, Geldarm scrunch.
func _combat_fidelity_checks() -> void:
	print("== BODY_HB TABLE (rows 26-103 that the old extractor dropped) ==")
	check(PackedInt32Array(CombatData.body_hb(26)) == PackedInt32Array([1, 0, 14, 30, 0]), "PC stand box row 26 = [1,0,14,30]")
	check(PackedInt32Array(CombatData.body_hb(27)) == PackedInt32Array([1, 4, 14, 26, 0]), "PC crouch box row 27 = [1,4,14,26]")
	check(int(CombatData.body_hb(80)[4]) == 7, "row 80 is a circle (r=7)")
	check(CombatData.body_hb(103)[2] != 0, "row 103 (Stallakk) exists")

	print("== DATA-DRIVEN body_box per enemy (GM dg_BODY_HB) ==")
	var geld := EnemyEmplace.make(EnemyEmplace.Kind.GELDARM, _db()["GeldA"], 1)
	_wire(geld, 200, 300)
	geld.set_combat("GeldA", 1)
	var hb := geld.body_box()               # row 4 = the 9x9 head at the top
	check(hb.size == Vector2(9, 9), "Geldarm head box = 9x9 (row 4)")

	print("== GELDARM: a neck-stab scrunches it on frame 1 (no exclusion/cooldown) ==")
	var pl := Player.new()
	pl.solid = grid
	pl.solid_w = gw
	pl.solid_h = gh
	pl.behavior = Player.Behavior.STAB_STAND
	pl.x_scale = 1
	pl.xl = geld.xl - 16                    # centre-anchored blade: [geld.xl, +15]
	pl.yt = geld.yt + 40                    # sword lands in the neck column
	check(pl.sword_box().size.x > 0, "player is stab-attacking")
	var before: int = geld.scrunch_dir
	geld.tick(pl)
	check(before == 0 and geld.scrunch_dir == 1, "neck hit -> scrunch_dir 0->1 in one frame")
	# Geldarm_udp.gml:26-36: tall (4 cells and more) = two explosions on the ground
	var g_ground: int = geld.max_y + 16
	var g_ex: Vector2i = geld._explosions()
	check(g_ex.x == 2 and geld.yt + g_ex.y == g_ground - 32, "a tall Geldarm bursts twice, on the ground")
	geld.yt = geld.max_y
	g_ex = geld._explosions()
	check(g_ex.x == 1 and geld.yt + g_ex.y == g_ground - 16, "a flat one once")
	geld.free()
	pl.free()

	print("== BOSS: reaches 0 HP -> death sequence frees it (Horsehead) ==")
	var hh := BossHorsehead.new()
	hh.solid = grid
	hh.solid_w = gw
	hh.solid_h = gh
	hh.set_combat("Horsehead01", 1)
	get_root().add_child(hh)
	hh.place_px(200, 200)
	check(hh.react_proj == 65280, "boss react_proj = 0xFF00 (beam clanks, no chip)")
	# beam-vs-boss: the beam must NOT reduce boss HP (react_proj >>8 = clank)
	var hp0: int = hh.cur_hp
	hh.cur_hp = 0                           # simulate the killing sword blow
	var freed := false
	var pp := _player_at(2, 2)
	# full GM death: 127f dying strobe (EXPLODE_DELAY1) + 255f explosion
	# shower (Boss_update_5 timer = 255) before the free — round 5
	for i in 127 + 255 + 4:
		if not is_instance_valid(hh) or hh.is_queued_for_deletion():
			freed = true
			break
		hh.tick(pp)
	check(freed, "boss dies (freed) after the 127f strobe + 255f explosion")
	pp.free()
	# R-E: the 255f shower spawned pooled BossExplosion GOCs into the boss's
	# parent; the probe never pumps them, so release their slots here
	var hh_puffs := 0
	for c in get_root().get_children():
		if c is Projectile and c.kind == "bossexplosion":
			hh_puffs += 1
			c.free()
	check(hh_puffs > 0, "re_ GameObj boss shower leaves pooled BossExplosion GOCs (%d)" % hh_puffs)

	print("== PC body_box: crouch (Down held) swaps to row 27 ==")
	var pc := _player_at(2, 2)
	GameInput.held = 0
	var stand := pc.body_box()
	GameInput.held = GameInput.D
	var crouch := pc.body_box()
	GameInput.held = 0
	check(stand.size == Vector2(14, 30), "PC stand body_box = 14x30")
	check(crouch.size == Vector2(14, 26) and crouch.size.y < stand.size.y, "crouch body_box is shorter")
	pc.free()


## Records enemy shots (main.spawn_enemy_shot stand-in) for the probe.
## The two tables of Main that NPC_5 opens and shuts her door in.
class HouseHost extends Node2D:
	var opened_exits := {}
	var closed_exits := {}


class ShotHost extends Node2D:
	var shots: Array = []
	func spawn_enemy_shot(pk: String, x: int, y: int, dir: int, _owner: Node = null):
		shots.append([pk, x, y, dir])
		return null


## R1: a spawn_enemy_shot host that returns a real (detached) Projectile.
class FlameHost extends Node2D:
	var made: Array = []
	func spawn_enemy_shot(pk: String, x: int, y: int, dir: int, _owner: Node = null):
		var pr := Projectile.make(pk, x, y, dir, 512)
		made.append(pr)
		return pr


## Records spawner emissions and builds the real enemy (main._make_regular_enemy
## stand-in) so the geometry AND the field setup can be asserted.
class SpawnHost extends ShotHost:
	var made: Array = []
	var built: Array = []
	func _make_regular_enemy(oname: String, ver: int, x: int, y: int):
		made.append([oname, ver, x, y])
		var e: GameObj = null
		match oname:
			"Bago01":
				e = EnemyBago.make(ver)
			"MoblB":
				e = EnemyWalker.make(oname, ver)
			"WosuA":
				var db: Dictionary = JSON.parse_string(
					FileAccess.get_file_as_string("res://data/enemies.json"))
				e = EnemyGround.make(EnemyGround.Kind.WOSU, db["WosuA"], ver)
			"Boggnipp01":
				var dbb: Dictionary = JSON.parse_string(
					FileAccess.get_file_as_string("res://data/enemies.json"))
				e = EnemyBoggnipp.make(dbb["Boggnipp01"], ver)
			_:
				e = EnemyFloat.make(oname, ver)
		if e != null:
			e.place_px(x, y)     # GM GameObject_create: data coords = top-left
			e.add_to_group("enemies")
			built.append(e)
		return e


## Enemies VI: spawner rebinds (Bago/Grunt/Moby/Mau), Octorok rework, Horsehead.
func _enemies_vi_checks() -> void:
	GameObj.area_prefix = ""
	var host := ShotHost.new()
	get_root().add_child(host)
	var pl := _player_at(spawn.x + 10, spawn.y)
	var gnd := (spawn.y - 2) << 3            # yt of a 16px body on the runway

	print("== OCTOROK v1: hop turret -- faces Link, holds ground, apex rock ==")
	var gnd16 := (spawn.y - 1) << 3          # settled yt of a 16px body
	var oc := EnemyWalker.make("Octorok01", 1)
	_wire(oc, (spawn.x + 2) << 3, gnd16)
	host.add_child(oc)
	var x0 := oc.xl
	var min_y := oc.yt
	var faced := true
	for i in 300:
		oc.tick(pl)
		min_y = mini(min_y, oc.yt)
		if oc.facing != (1 if pl.xl > oc.xl else -1):
			faced = false
	check(absi(oc.xl - x0) <= 2, "v1 held its ground (dx=%d)" % (oc.xl - x0))
	check(faced, "v1 always faces Link")
	check(min_y <= gnd16 - 12, "v1 hops on the 128 cadence (rise=%d)" % (gnd16 - min_y))
	var rocks := 0
	for s in host.shots:
		if s[0] == "rock2":
			rocks += 1
	check(rocks >= 1, "spat a rock at the hop apex (%d)" % rocks)

	print("== OCTOROK v2: the walking spitter ==")
	var oc2 := EnemyWalker.make("Octorok01", 2)
	_wire(oc2, (spawn.x + 4) << 3, gnd)
	host.add_child(oc2)
	x0 = oc2.xl
	host.shots.clear()
	var walked := 0
	for i in 600:
		oc2.tick(pl)
		walked = maxi(walked, absi(oc2.xl - x0))
	check(walked > 24, "v2 walks (max dx=%d)" % walked)
	check(host.shots.size() >= 1, "v2 ground-spits on the random cooldown")
	GameObj.area_prefix = "EastA"
	var oce := EnemyWalker.make("Octorok01", 1)
	check(oce.cur_hp == 12 and oce.pal_override == "BLU", "EastA variant: BLU + hp 12")
	oce.free()
	GameObj.area_prefix = ""

	print("== GRUNT (MoblB): marching spear-poker, guard parry ==")
	var gr := EnemyWalker.make("MoblB", 1)
	_wire(gr, (spawn.x + 2) << 3, (spawn.y - 4) << 3)
	host.add_child(gr)
	gr.facing = 1
	gr.hspd = 16
	x0 = gr.xl
	for i in 40:
		gr.tick(pl)
	check(gr.xl >= x0 + 16, "marches at 1 px/f (dx=%d)" % (gr.xl - x0))
	pl.xl = gr.xl - 60                        # Link crosses behind it
	for i in 8:
		gr.tick(pl)
	check(gr.facing == 1, "never re-faces (Link behind, still marching away)")
	pl.xl = (spawn.x + 10) << 3               # restore
	# parry: poke pose lands on a standing guard -> clank, no damage
	var gp := _player_at(spawn.x + 10, spawn.y)
	gp.x_scale = -1                           # Link faces the grunt
	gp.iframes_timer = 0
	gp.stun_timer = 0
	var g2 := EnemyWalker.make("MoblB", 1)
	_wire(g2, gp.xl - 26, gp.yt)
	host.add_child(g2)
	g2.facing = 1
	var gr_view := [GmView.xl, GmView.yt]
	GmView.xl = g2.xl - 128                   # Grunt_udp only runs on camera (ocsHV1)
	GmView.yt = g2.yt - 100
	GameObj.gcounter1 = 16                    # poke pose (Grunt_udp:2 global bit 16)
	Player.hp = Player.HP_MAX
	for i in 3:
		g2.tick(gp)
	check(Player.hp == Player.HP_MAX, "standing guard parries the high poke")
	# parry = pushback_pc_and_go (GOB_sword_collision_2a): the GRUNT is shoved
	# 12 away (the old port pinned a hurt_cd; GM has no cooldown on the clank)
	check(g2.hspd_pushback != 0, "the parry shoved the grunt (pushback_pc_and_go GO 12)")
	# crouching drops the guard low -> the high poke connects. GM keys the
	# shield height on Input.dHeld (PC_update_shield_hb.gml:18), not the pose.
	var gp2 := _player_at(spawn.x + 10, spawn.y)
	gp2.x_scale = -1
	gp2.iframes_timer = 0
	gp2.stun_timer = 0
	gp2.behavior = Player.Behavior.CROUCH
	GameInput.held = GameInput.D              # Input.dHeld -> ShieldHB_yoff 17
	var g3 := EnemyWalker.make("MoblB", 1)
	_wire(g3, gp2.xl - 26, gp2.yt)
	host.add_child(g3)
	g3.facing = 1
	GameObj.gcounter1 = 16                    # poke pose (global bit 16)
	Player.hp = Player.HP_MAX
	for i in 3:
		g3.tick(gp2)
	check(Player.hp < Player.HP_MAX, "crouched guard misses the high poke (hit)")
	GmView.xl = gr_view[0]
	GmView.yt = gr_view[1]
	GameObj.gcounter1 = 0                     # restore for downstream pins
	GameInput.held = 0
	Player.hp = Player.HP_MAX

	print("== BAGO: screen-cresting leap, row spit arm, landing walk ==")
	var bg := EnemyBago.make(1)
	_wire(bg, (spawn.x + 4) << 3, gnd)
	host.add_child(bg)
	bg.facing = 1
	bg.hspd = 0        # vertical leap for the test (the spawner glide would
	bg.vspd = 193      # carry it off the runway into the pit)
	var top := bg.yt
	var armed := false
	# R-C: Bago_update.gml:1-5 despawns a Bago with no x sample on the GM view
	# (ocsH1); the fixture now centres GmView on it (it used to derive a view
	# from the PC position inside enemy_bago.gd)
	var bg_gv := [GmView.xl, GmView.yt, GmView.w, GmView.h]
	GmView.xl = bg.xl + 8 - 240
	GmView.w = 480
	for i in 300:
		bg.tick(pl)
		top = mini(top, bg.yt)
		armed = armed or bg.timer > 0
	GmView.xl = int(bg_gv[0])
	GmView.w = int(bg_gv[2])
	check(top <= gnd - 80, "leap crested high (rise=%d)" % (gnd - top))
	check(armed, "armed the spit cooldown crossing Link's row")
	check(bg.has_landed and bg.vspd == 0, "came down and landed")
	check(GameObj.abs8b(bg.hspd) == 16, "walks at 1 px/f after landing")

	print("== MOBY: dive to Link's row, then the strafe ==")
	var mb := EnemyFloat.make("MobyA", 1) as EnemyFloat
	_wire(mb, (spawn.x + 6) << 3, pl.yt - 120)
	host.add_child(mb)
	mb.facing = -1
	mb.hspd = 0
	mb.vspd = 32
	var dove := false
	for i in 100:
		mb.tick(pl)
		if mb.vspd == 32 and mb.yt < pl.yt:
			dove = true
	check(dove, "dove at 2 px/f")
	check(mb.vspd == 0 and GameObj.abs8b(mb.hspd) == 32, "leveled off into the strafe")
	check(mb.yt >= pl.yt and mb.yt <= pl.yt + 8, "leveled at Link's row (dy=%d)" % (mb.yt - pl.yt))

	print("== MAU: zig-zag, 64-frame shots, v2 front-teleport ==")
	var ma := EnemyFloat.make("Mau_A", 1) as EnemyFloat
	_wire(ma, (spawn.x + 2) << 3, pl.yt - 40)
	host.add_child(ma)
	ma.facing = 1
	host.shots.clear()
	var mx0 := ma.xl
	var ylo := ma.yt
	var yhi := ma.yt
	for i in 130:
		ma.tick(pl)
		ylo = mini(ylo, ma.yt)
		yhi = maxi(yhi, ma.yt)
	check(ma.xl != mx0 and yhi - ylo >= 16, "zig-zag moved on both axes (yspan=%d)" % (yhi - ylo))
	var bullets := 0
	for s in host.shots:
		if s[0] == "bullet1v2":    # Mau_init2:15-16: Bullet1 ver 2
			bullets += 1
	check(bullets >= 1, "shot on the 64-frame cadence (%d)" % bullets)
	var ma2 := EnemyFloat.make("Mau_A", 2) as EnemyFloat
	_wire(ma2, pl.xl - 40, pl.yt)
	host.add_child(ma2)
	ma2.facing = 1
	pl.x_scale = 1                            # Link looks away from it
	ma2.tick(pl)
	check(ma2.xl > pl.xl + 24, "v2 teleported to Link's front (x=%d pc=%d)" % [ma2.xl, pl.xl])

	print("== HORSEHEAD: stride legs, commitment, phases, head weak point ==")
	GameObj.area_prefix = ""
	var hhb := BossHorsehead.new()
	# no gravity (GM): place at rest -- feet plane yt+48 on the runway floor
	_wire(hhb, (spawn.x + 8) << 3, (spawn.y - 5) << 3)
	host.add_child(hhb)
	hhb.set_combat("Horsehead01", 1)
	# the BossDirector gates the duel behind camera-arrival + gate-close
	# (probe_services pins that ladder); arm the DUEL directly to test the brain
	hhb.director.st = BossDirector.St.DUEL
	check(hhb.cur_hp == 32, "GM HP 32 (dl_HP[15])")
	check(int(hhb.body_box().position.y) == hhb.yt - 10, "BodyHB row 14 pokes 10px above yt")
	var shield := Rect2(hhb.xl, hhb.yt + 3, 17, 33)
	check(hhb.body_box().position.y < shield.position.y, "head zone sits above the body shield")
	var pl2 := _player_at(spawn.x + 2, spawn.y)
	pl2.iframes_timer = 255
	hhb.facing = 1                            # Link is LEFT; face away, leg armed
	hhb.counter = 16
	var hx0 := hhb.xl
	var hhb_gc := GameObj.gcounter1
	GameObj.gcounter1 = 0                     # he runs on g.counter1 (Boss_update_3.gml:4)
	for i in 10:
		pl2.iframes_timer = 255
		GameObj.gcounter1 += 1
		hhb.tick(pl2)
	check(hhb.xl == hx0, "frozen mid-leg while facing away")
	for i in 40:
		pl2.iframes_timer = 255
		GameObj.gcounter1 += 1
		hhb.tick(pl2)
	check(hhb.facing == -1, "re-faced on the 32-frame tick")
	check(hhb.xl < hx0, "strode toward Link (dx=%d)" % (hhb.xl - hx0))
	hhb.xl = pl2.xl + 24
	var saw_drawback := false
	var saw_swing := false
	var saw_idle_after := false
	for i in 500:
		pl2.iframes_timer = 255
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		hhb.tick(pl2)
		hhb.xl = pl2.xl + 24                  # pin melee range
		if hhb.state == BossHorsehead.DRAWBACK:
			saw_drawback = true
		if saw_drawback and hhb.state == BossHorsehead.SWING:
			saw_swing = true
		if saw_swing and hhb.state == BossHorsehead.IDLE:
			saw_idle_after = true
			break
	GameObj.gcounter1 = hhb_gc
	check(saw_drawback, "melee drawback triggered inside 32px")
	check(saw_swing and saw_idle_after, "DRAWBACK -> SWING -> IDLE phase chain")
	GameObj.area_prefix = "PalcE"
	var hh2 := BossHorsehead.new()
	check(hh2.cur_hp == 56, "PalcE rematch HP 56 (dl_HP[18])")
	hh2.free()
	GameObj.area_prefix = ""

	_boss_fidelity_checks(host)

	_spawner_vi_checks(pl)


## Spawner geometry: bago water-line edge leap, grunt view-edge drop + mirror,
## moby above-screen dive, mau room-edge skip.
func _spawner_vi_checks(pl: Player) -> void:
	print("== SPAWNERS: bago/grunt/moby/mau placement ==")
	var sh := SpawnHost.new()
	get_root().add_child(sh)
	GameObj.area_prefix = ""
	pl.yt = (spawn.y - 4) << 3

	# H1 rewrite (old -> new -> GML). The old checks ran each spawner's OWN
	# counter for 128 ticks against a PC-centred clamp camera; GM gates on the
	# GLOBAL g.counter1 (`g.counter1 & 127`, Spawner_Bago/Grunt/Moby/Mau_update
	# .gml:1) and reads the real view (viewXL/viewXC/viewYT/viewYB), and the
	# side comes from rand() = dl_RandomOG[1 + update_idx]. The view, the
	# counter and the spawner's slot byte are pinned explicitly here:
	#   view (16, 8) 480x270 -> viewXC 256, viewYB 278; slot 3 -> byte 4.
	var keep_vx := GmView.xl
	var keep_vy := GmView.yt
	var keep_edge := GmView.view_at_rm_edge
	var keep_gc := GameObj.gcounter1
	var keep_held := GameInput.held
	GmView.xl = 16
	GmView.yt = 8
	GmView.view_at_rm_edge = 0
	GameInput.held = 0
	GameObj.go_mgr_room_start()
	pl.xl = 200
	var rb := PackedByteArray()
	rb.resize(GmRandom.SIZE)
	GmRandom._b = rb
	GmRandom._started = true

	var sp := Spawner.new()
	sp.kind = "bago_leap"
	sp.emit_name = "Bago01"
	sp.solid = grid
	sp.solid_w = gw
	sp.solid_h = gh
	sp.set_meta("update_idx", 3)
	sh.add_child(sp)
	# old: "fired once per 128f" (own counter, 128 ticks) -> new: nothing on
	# g.counter1 127, one on 128 (Spawner_Bago_update.gml:1 `g.counter1 & 127`)
	GameObj.gcounter1 = 127
	sp.tick(pl)
	var bago_quiet := sh.made.is_empty()
	GameObj.gcounter1 = 128
	sp.tick(pl)
	check(bago_quiet and sh.made.size() == 1,
		"bago spawner fires on g.counter1 & 127 == 0 only (Spawner_Bago_update.gml:1)")
	if sh.made.size() == 1:
		var r: Array = sh.made[0]
		check(r[0] == "Bago01" and int(r[1]) == 1, "emits Bago01 v1 outside PalcG")
		# old: yt = clamp-view yt + 246 -> new: viewYB - 24 = 8 + 270 - 24 = 254 (:18)
		check(int(r[3]) == 254, "bago leaps from viewYB - 24 = 254 (y=%s)" % r[3])
		# old: xl or xl+464 by randi -> new: byte 0 -> _DIR = -sign_(0) = +1 ->
		# viewXC + 240 * -1 + 8 - 8 = 16 (:17-18)
		check(int(r[2]) == 16, "bago rand byte 0 -> _DIR +1 -> x = viewXC - 240 + 8 - 8 = 16 (x=%s)" % r[2])
		var e: GameObj = sh.built[0]
		check(e.vspd == 193 and e.hspd == 32 and e.cur_hp == StatTables.hp_for(3),
			"leap vspd VSPD1 193, hspd HSPD2 32 * +1, hp dl_HP[3] (:24-29)")
	rb[4] = 1
	GmRandom._b = rb
	sh.made.clear()
	sh.built.clear()
	GameObj.gcounter1 = 256
	sp.tick(pl)
	check(sh.made.size() == 1 and int(sh.made[0][2]) == 480 and (sh.built[0] as GameObj).hspd == 224,
		"bago rand byte 1 -> _DIR -1 -> x = 256 + 240 - 8 - 8 = 480, hspd (32 * -1) & 255 = 224")
	rb[4] = 0
	GmRandom._b = rb

	var sg := Spawner.new()
	sg.kind = "grunt_sky"
	sg.emit_name = "MoblB"
	sg.solid = grid
	sg.solid_w = gw
	sg.solid_h = gh
	sg.set_meta("update_idx", 3)
	sh.add_child(sg)
	sh.made.clear()
	sh.built.clear()
	GameObj.gcounter1 = 128
	sg.tick(pl)
	check(sh.made.size() == 1, "grunt spawner fired on g.counter1 128")
	if sh.made.size() == 1:
		var e: GameObj = sh.built[0]
		# old: yt = viewYT + 168 -> new: set_xy(x, viewYT + 168) puts the
		# ORIGIN there; spr_Grunt_body1 yorig 16 -> yt = 8 + 168 - 16 = 160
		# (Spawner_Grunt_update.gml:29, set_xy.gml:14)
		check(e.yt == 160, "grunt set_xy(x, viewYT+168) -> yt 160 (got %d)" % e.yt)
		# old: xc + 233 / xc - 247 by randi -> new: enemy_spawn_2 _C1: byte 0 ->
		# sign_(0) = -1 -> 256 - 240 - 8 + 1 = 9 (enemy_spawn_2.gml:3-14)
		check(e.xl == 9, "grunt rand byte 0 -> x = viewXC - viewW_ - 8 + 1 = 9 (got %d)" % e.xl)
		# dir_to_pc: xl 9 < pc.xl 200 -> +1; hspd 16 * 1 (Grunt :28), vspd 32,
		# hp dl_HP[2] (:26-27 override enemy_spawn_2's HP_IDX 3)
		check(e.get("facing") == 1 and e.hspd == 16 and e.vspd == 32
				and e.cur_hp == StatTables.hp_for(2),
			"grunt faces Link (dir_to_pc), hspd 16, vspd 32, hp dl_HP[2]")
	# old: left-pinned clamp view over 4x128 own-counter ticks -> new:
	# g.view_at_rm_edge & 3 & dir8b(x > viewXC): byte 0 spawns left (x 17 <
	# 256 -> bit 2); edge bit 2 set -> mirror 256 - (17 - 256) = 495 -> xl 487
	GmView.view_at_rm_edge = 2
	sh.made.clear()
	sh.built.clear()
	GameObj.gcounter1 = 256
	sg.tick(pl)
	check(sh.built.size() == 1 and (sh.built[0] as GameObj).xl == 487,
		"left room edge (view_at_rm_edge 2) mirrors the left drop to xl 487 (Spawner_Grunt_update.gml:21-25)")
	GmView.view_at_rm_edge = 0

	var sm := Spawner.new()
	sm.kind = "moby_sky"
	sm.emit_name = "MobyA"
	sm.solid = grid
	sm.solid_w = gw
	sm.solid_h = gh
	sm.set_meta("update_idx", 3)
	sh.add_child(sm)
	sh.made.clear()
	sh.built.clear()
	GameObj.gcounter1 = 128
	sm.tick(pl)
	check(sh.made.size() == 1, "moby spawner fired on g.counter1 128")
	if sh.made.size() == 1:
		var r: Array = sh.made[0]
		# old: viewYT - 16 of the clamp view -> new: GmView.yt - 16 = -8
		check(int(r[3]) == -8, "moby starts at viewYT - 16 = -8 (y=%s)" % r[3])
		# old: vxl + 320 / + 144 by randi -> new: byte 0 -> 256 - 88 - 8 = 160
		check(int(r[2]) == 160, "moby rand byte 0 -> x = viewXC - 88 - 8 = 160 (x=%s)" % r[2])
		var e: GameObj = sh.built[0]
		check(e.vspd == 32 and e.hspd == 0 and e.cur_hp == StatTables.hp_for(3),
			"moby: hspd 0, vspd 32, hp dl_HP[3] (enemy_spawn_2.gml:18-22)")

	# mau: enemy_spawn_1 edge streaming, silent while the view is at a room edge
	var sa := Spawner.new()
	sa.kind = "edge_stream"
	sa.emit_name = "Mau_A"
	sa.solid = grid
	sa.solid_w = gw
	sa.solid_h = gh
	sa.set_meta("update_idx", 3)
	sh.add_child(sa)
	sh.made.clear()
	sh.built.clear()
	# old: clamp view pinned at x 0 for 256 ticks -> new: g.view_at_rm_edge
	# & 3 (Spawner_Mau_update.gml:1)
	GmView.view_at_rm_edge = 1
	GameObj.gcounter1 = 128
	sa.tick(pl)
	check(sh.made.is_empty(), "mau stream silent while g.view_at_rm_edge & 3")
	GmView.view_at_rm_edge = 0
	sa.tick(pl)
	check(sh.made.size() == 1, "mau streams in once the view is clear")
	if sh.made.size() == 1:
		var e: GameObj = sh.built[0]
		# enemy_spawn_1.gml:4-22: no held dir, byte 0 -> facing -sign_(0) = +1;
		# xl = viewXL + viewW * !1 - ww_ 8 + ((pc.yt & 255) < 3) = 8 (+carry)
		var carry := 1 if (pl.yt & 255) < 3 else 0
		check(e.get("facing") == 1 and e.xl == 8 + carry and e.yt == pl.yt + Player.HH - 34
				and e.hspd == 8,
			"mau: facing +1 -> xl viewXL - 8 = %d, yt pc.yt + hh - 34, hspd HSPD1 8 (got %d,%d,%d)"
				% [8 + carry, e.xl, e.yt, e.hspd])
	# held RIGHT (heldH & 1): facing -sign_(1) = -1 -> right edge 16 + 480 - 8
	GameInput.held = GameInput.R
	sh.made.clear()
	sh.built.clear()
	GameObj.gcounter1 = 256
	sa.tick(pl)
	GameInput.held = 0
	if sh.built.size() == 1:
		var e2: GameObj = sh.built[0]
		var carry2 := -1 if (pl.yt & 255) < 3 else 0
		check(e2.get("facing") == -1 and e2.xl == 488 + carry2 and e2.hspd == 248,
			"mau held R -> facing -1, xl viewXL + viewW - 8 = 488, hspd 248 (got %d,%d)" % [e2.xl, e2.hspd])
	else:
		check(false, "mau held R spawned (%d)" % sh.built.size())

	for n in sh.get_children():
		n.queue_free()
	GmView.xl = keep_vx
	GmView.yt = keep_vy
	GmView.view_at_rm_edge = keep_edge
	GameObj.gcounter1 = keep_gc
	GameInput.held = keep_held
	GmRandom.reset()
	GameObj.go_mgr_room_start()


## Hitbox VII: break-block alignment (PC_update_2b run-parity walk) + the
## Horsehead placement/no-gravity model (bosses never fall in GM).
func _hitbox_vii_checks() -> void:
	print("== BREAK BLOCKS: strike anywhere on a 2x2, the WHOLE block goes ==")
	var m = load("res://scripts/main.gd").new()      # detached: _ready never runs
	var tw := TileWorld.new()                         # step 3: alignment lives here
	tw.w = 8
	tw.h = 8
	var brk := PackedInt32Array()
	brk.resize(64)
	# two sword-blocks side by side: cells (1,1)-(4,2) all id 160
	for cy in range(1, 3):
		for cx in range(1, 5):
			brk[cy * 8 + cx] = 160
	tw.break_tiles = brk
	var a1: Vector2i = tw.align_block(2, 1, 160, 168)
	check(a1 == Vector2i(1, 1), "right column of block A aligns to (1,1) got %s" % a1)
	var a2: Vector2i = tw.align_block(4, 2, 160, 168)
	check(a2 == Vector2i(3, 1), "bottom-right of block B aligns to (3,1) got %s" % a2)
	var a3: Vector2i = tw.align_block(1, 2, 160, 168)
	check(a3 == Vector2i(1, 1), "bottom-left of block A aligns to (1,1) got %s" % a3)
	# crumble ids align over their own run (163/171), not the sword ids
	brk[3 * 8 + 1] = 163
	brk[3 * 8 + 2] = 163
	brk[4 * 8 + 1] = 163
	brk[4 * 8 + 2] = 163
	tw.break_tiles = brk
	var a4: Vector2i = tw.align_block(2, 4, 163, 171)
	check(a4 == Vector2i(1, 3), "crumble block aligns over 163/171 run got %s" % a4)
	# smash clears the aligned 2x2 in BOTH grids (shared-reference mutation)
	var sol := PackedInt32Array()
	sol.resize(64)
	for i in 64:
		sol[i] = 1
	tw.solid = sol
	tw.smash_block(1, 1)
	check(tw.solid[1 * 8 + 1] == 0 and tw.solid[2 * 8 + 2] == 0
		and tw.break_tiles[1 * 8 + 2] == 0 and sol[1 * 8 + 1] == 0,
		"smash clears solid+break 2x2 through the shared buffers")
	tw.free()

	print("== SPAWN ANCHOR: GameObject_create data coords are top-left ==")
	# GM: spawn_xl/yt = the data args; set_xy round-trips the sprite origin so
	# xl = data x EXACTLY. Pinned with the DthMt_006 octorok data (256,176):
	# the notch cells span x 256-271 and the notch floor is 192 = yt + 16.
	var anch := EnemyBot.new()
	m._place_spawn(anch, 256, 176)
	check(anch.xl == 256 and anch.yt == 176,
		"data (256,176) -> xl 256, yt 176 (feet 192, in the DthMt notch)")
	anch.free()

	print("== HORSEHEAD: 48-tall placement anchor, no gravity ==")
	GameObj.area_prefix = ""
	var b := BossHorsehead.new()
	check(b.hh == 48, "hh = 48 (base sprite 306 dims)")
	# main's call site freezes his user-verified net offset (-8, -24) pending
	# the boss-anchor audit (Boss_init_2b re-runs set_xy after a sprite swap)
	b.place_px(512 - 8, 168 - 24)
	check(b.xl == 504 and b.yt == 144, "frozen net: xl 504, yt 144 (got %d,%d)" % [b.xl, b.yt])
	b.solid = grid
	b.solid_w = gw
	b.solid_h = gh
	var pl := _player_at(spawn.x + 2, spawn.y)
	b.place_px((spawn.x + 8) << 3, ((spawn.y - 8) << 3))   # mid-air on purpose
	var y0 := b.yt
	for i in 30:
		pl.iframes_timer = 255
		b.tick(pl)
	check(b.yt == y0, "no gravity: stands where placed (yt %d)" % b.yt)
	b.free()
	m.free()


## Area VIII: GM _Spawn_Permission kill memory -- kills stick per connected
## area (types 0/2), types 1/3/4 exempt, any area change revives.
func _area_viii_checks() -> void:
	print("== AREA KILL MEMORY: permission model ==")
	var m = load("res://scripts/main.gd").new()
	# main.gd:7 types this Array[String]; an untyped literal through a Variant
	# is rejected at runtime (the old silent Area-VIII skip) -> build it typed.
	var av8_scenes: Array[String] = ["PalcA_008", "PalcA_009"]
	m.scenes = av8_scenes
	m.idx = 0
	m._area_tick("PalcA")
	m.record_kill(3, 2)            # IrKn/Stalfos class: sticks
	m.record_kill(4, 1)            # Bot/Wosu class: free respawn
	m.record_kill(5, 3)            # Octorok/boss class: fresh per room entry
	m.record_kill(6, 0)            # once-ever class: sticks
	check(m._area_dead.has("PalcA_008|3"), "type 2 kill recorded")
	check(not m._area_dead.has("PalcA_008|4"), "type 1 kill NOT recorded")
	check(not m._area_dead.has("PalcA_008|5"), "type 3 kill NOT recorded")
	check(m._area_dead.has("PalcA_008|6"), "type 0 kill recorded")
	# scene-scoped keys: the same index in another room is untouched
	m.idx = 1
	check(not m._area_dead.has("PalcA_009|3"), "kill keys are scene-scoped")
	m.idx = 0
	# staying in the area keeps the memory
	m._area_tick("PalcA")
	check(m._area_dead.has("PalcA_008|3"), "same area: stays dead")
	# stepping out to the overworld revives everything
	m._area_tick("OW")
	check(m._area_dead.is_empty(), "leaving to the OW revives the area")
	# and a different area prefix likewise
	m._area_tick("PalcA")
	m.record_kill(3, 2)
	m._area_tick("DthMt")
	check(m._area_dead.is_empty(), "area prefix change revives")
	# GameObj wiring: set_combat loads the respawn class from combat.json
	var e := EnemyWalker.make("IrKnA", 1)
	e.set_combat("IrKnA", 1)
	check(e.respawn_type == 2, "IrKnA respawn class 2 via set_combat")
	# Octorok respawn class = RSPc = 2 (GameObjectData_Create.gml:1248 `_RSP =
	# RSPc;` before the Octorok rows; RSPc = 2 at :190). The old pin (3) was the
	# extractor's file-final `_RSP` bug -- re-derived from GML, extractor-v2.
	var e2 := EnemyWalker.make("Octorok01", 1)
	e2.set_combat("Octorok01", 1)
	check(e2.respawn_type == 2, "Octorok respawn class 2 via set_combat (RSPc, GObjData:1248)")
	e.free()
	e2.free()
	m.free()

## Area IX (SPAWN_EXTRAS_PLAN, 2026-07-05): the _Data extras pipeline + the
## quest gate + Blooby/Aruroda/Gellzem.
func _area_ix_checks() -> void:
	print("== AREA IX: spawn extras + quest gate + Blooby/Aruroda/Gellzem ==")
	# --- extractor output: spawns.json carries the new fields ---
	var f := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	var db: Dictionary = JSON.parse_string(f.get_as_text())
	var maz: Array = db.get("tiles", {}).get("MazIs_254", {}).get("spawns", [])
	var bloobies := 0
	var named_ok := true
	for s in maz:
		if str(s.get("obj", "")) != "Blooby":
			continue
		bloobies += 1
		if not (int(s.get("dir", 0)) in [-1, 1]):
			named_ok = false            # the "_HSPD_Direction±1" ladder accident
		var has_hspd := false
		for x in s.get("extras", []):
			if x is String and (x as String).begins_with("_HSPD0"):
				has_hspd = true
		if not has_hspd:
			named_ok = false
	check(bloobies == 5, "MazIs_254 has the 5 named-form Bloobys (got %d)" % bloobies)
	check(named_ok, "each carries dir ±1 + the raw _HSPD extras slots")
	var q02 := 0
	var pal_n := 0
	for tile in db.get("tiles", {}):
		for s in db.tiles[tile].spawns:
			if str(s.get("quest", "")) == "02":
				q02 += 1
			if s.has("pal"):
				pal_n += 1
	check(q02 > 50, "quest-2-only spawns captured (%d)" % q02)
	check(pal_n > 200, "per-spawn _PI palettes captured (%d)" % pal_n)
	# --- the quest gate (GameObject_create.gml:32: string_pos(hex_str(
	# f.quest_num), val) -- threaded to SaveGame.quest_num, task #198) ---
	var M := load("res://scripts/main.gd")
	SaveGame.quest_num = 1
	check(not M.spawn_quest_ok({"quest": "02"}), "quest '02' spawn filtered in quest 1")
	check(M.spawn_quest_ok({"quest": "01"}), "quest '01' spawn allowed")
	check(M.spawn_quest_ok({"quest": "0102"}), "both-quests spawn allowed")
	check(M.spawn_quest_ok({}), "no override = allowed")
	SaveGame.quest_num = 2
	check(not M.spawn_quest_ok({"quest": "01"}), "q2_ quest '01' spawn filtered in quest 2")
	check(M.spawn_quest_ok({"quest": "02"}), "q2_ quest '02' spawn allowed in quest 2")
	check(M.spawn_quest_ok({"quest": "0102"}), "q2_ both-quests spawn allowed in quest 2")
	check(M.spawn_quest_ok({}), "q2_ no override = allowed in quest 2")
	# quest-2 tile-file pick (g_Room_Start.gml:257-265 via quest2_files.json —
	# the 7 rows from the set_rm_data_1a 3-arg census, extract_quest2_files.py)
	check(SceneLoader.quest_tile_file("PalcB_016") == "PalcB_019",
		"q2_ PalcB_016 -> PalcB_019 in quest 2 (rm_data_init_Palc_B.gml:489)")
	check(SceneLoader.quest_tile_file("TownA_063") == "TownA_072",
		"q2_ TownA_063 -> TownA_072 in quest 2 (rm_data_init_Town_A.gml:1090)")
	check(SceneLoader.quest_tile_file("PalcA_016") == "PalcA_016",
		"q2_ unmapped scene keeps its own file in quest 2")
	# Gooma vitals per ver/quest (Gooma_init2.gml:16-44 overrides the grid)
	var gq := BossGooma.new()
	gq.configure_ver(1)
	check(gq.max_hp == 192 and gq.xp_award == 600,
		"q2_ Gooma v1 q2 vitals 192/600 (dl_HP[$1B]/dl_XP[$1B + 1])")
	gq.configure_ver(2)
	check(gq.max_hp == 576 and gq.xp_award == 1700, "q2_ Gooma v2 576/1700 (dl_HP[36]/dl_XP[$22 + 1])")
	gq.free()
	var ck_xp := []                          # Carock01 XP_IDX $1A / $1B, += 2 in quest 2
	for q in [1, 2]:
		SaveGame.quest_num = q
		for v in [1, 2]:
			var cq := BossCarock.new()
			cq.configure_ver(v)
			ck_xp.append(cq.xp_award)
			cq.free()
	check(ck_xp == [400, 500, 600, 700], "q2_ Carock's xp by quest and ver (got %s)" % [ck_xp])
	SaveGame.quest_num = 1
	check(SceneLoader.quest_tile_file("PalcB_016") == "PalcB_016",
		"q2_ quest 1 keeps the quest-1 file")
	var gq1 := BossGooma.new()
	gq1.configure_ver(1)
	check(gq1.max_hp == 144 and gq1.xp_award == 500,
		"q2_ Gooma v1 q1 vitals 144/500 (dl_HP[$19]/dl_XP[$1B])")
	gq1.configure_ver(2)
	check(gq1.max_hp == 576 and gq1.xp_award == 1500, "q2_ Gooma v2 q1 vitals 576/1500 (dl_XP[$22])")
	gq1.free()
	# GO_set_prop_values.gml:41-45 reads both ladders live, so a randomized file reaches these two
	var keep_ladders := [StatTables.dl_hp, StatTables.dl_xp]
	var hp2: Array = StatTables.DL_HP_DEFAULT.duplicate()
	var xp2: Array = StatTables.DL_XP_DEFAULT.duplicate()
	hp2[27] = 168
	xp2[29] = 250
	xp2[32] = 400
	StatTables.dl_hp = hp2
	StatTables.dl_xp = xp2
	var live_v := []
	for bo in [BossBarba.new(), BossThunderbird.new()]:
		live_v.append(bo.max_hp)
		bo.damage_gob(bo.cur_hp, null, 0)
		live_v.append(bo.director.xp_award)
		bo.free()
	StatTables.dl_hp = keep_ladders[0]
	StatTables.dl_xp = keep_ladders[1]
	check(live_v == [168, 250, 168, 400], "q2_ Barba and Thunderbird read the live ladders (got %s)" % [live_v])

	# --- rn_ RANDO overlay consumers (R1, task #200; RANDOMIZER_PLAN R0) ---
	# tile-file override: the overlay outranks the static table (g_Room_Start.gml:344-345).
	# GM keys the row by room, so two rooms on one file can part; the port's older files have
	# it by tile file
	RandoData.overlay = {"_TownA_4A_FileName_Quest01": "TownA_086", "_PalcB_10_FileName_Quest02": "PalcB_777"}
	check(SceneLoader.quest_tile_file("TownA_089", "_TownA_4A") == "TownA_086"
			and SceneLoader.quest_tile_file("TownA_089", "_TownA_46") == "TownA_089",
		"rn_ quest-1 rando tile override goes by room")
	SaveGame.quest_num = 2
	check(SceneLoader.quest_tile_file("PalcB_016", "_PalcB_10") == "PalcB_777"
			and SceneLoader.quest_tile_file("PalcB_016", "_PalcB_11") == "PalcB_019",
		"rn_ ... and in quest 2, over quest2_files.json")
	SaveGame.quest_num = 1
	RandoData.overlay = {"PalcB_016_FileName_Quest01": "PalcB_777"}
	check(SceneLoader.quest_tile_file("PalcB_016") == "PalcB_777",
		"rn_ quest-1 rando tile override beats the scene's own file")
	SaveGame.quest_num = 2
	RandoData.overlay = {"TownA_063_FileName_Quest02": "TownA_777"}
	check(SceneLoader.quest_tile_file("TownA_063") == "TownA_777",
		"rn_ quest-2 rando tile override beats quest2_files.json")
	check(SceneLoader.quest_tile_file("PalcB_016") == "PalcB_019",
		"rn_ quest-2 static row survives an unrelated overlay")
	# an overlay-ONLY Quest02 row counts as quest-2 data (g_Room_Start:258-265)
	RandoData.overlay = {"PalcA_016_FileName_Quest02": "PalcA_777"}
	check(SceneLoader.quest_tile_file("PalcA_016") == "PalcA_777",
		"rn_ overlay-only Quest02 row promotes the room to its q2 file")
	SaveGame.quest_num = 1
	# enemy swap reads (g_Room_Start_1a:60-70): method 1 = per-SPAWN key,
	# method 2 = per-TYPE key; no method row = the settings gate holds
	RandoData.overlay = {"_Randomize_Enemy_Method": 1,
		"_Randomize_Enemy_Spawn_PalcA_16_PRIO00_OBJVER_Randomized": "OctoA01"}
	check(RandoData.enemy_swap_objver("_PalcA_16_PRIO00", "BotA01") == "OctoA01"
		and RandoData.enemy_swap_objver("_PalcA_16_PRIO01", "BotA01") == "",
		"rn_ method-1 swap keys on the spawn datakey")
	RandoData.overlay = {"_Randomize_Enemy_Method": 2,
		"_Randomize_Enemy_TypeBotA01_OBJVER_Randomized": "MyuA01"}
	check(RandoData.enemy_swap_objver("_AnyRm_PRIO00", "BotA01") == "MyuA01"
		and RandoData.enemy_swap_objver("_AnyRm_PRIO00", "BotA02") == "",
		"rn_ method-2 swap keys on the OBJVER type")
	RandoData.overlay = {
		"_Randomize_Enemy_Spawn_PalcA_16_PRIO00_OBJVER_Randomized": "OctoA01"}
	check(RandoData.enemy_swap_objver("_PalcA_16_PRIO00", "BotA01") == "",
		"rn_ no _Randomize_Enemy_Method row = no swap (settings gate)")
	check(RandoData.split_objver("MoblB01") == ["MoblB", 1]
		and RandoData.split_objver("Bago010A") == ["Bago01", 10]
		and RandoData.split_objver("X") == [],
		"rn_ split_objver: name + trailing 2-hex ver (g_Room_Start_1a:73-74)")
	RandoData.clear()
	check(SceneLoader.quest_tile_file("PalcB_016") == "PalcB_016",
		"rn_ cleared overlay restores vanilla tile picks (quest 1)")

	# --- rn_ R4 swap-tail helpers (task #203; g_Room_Start_1a:95-108) ---
	# go_prop placement sizes (data_go_prop1:9-10 = placement-sprite dims):
	# GeldA 64x64 / TektA 16x32 (extract_rando_enemy.py vs meta/sprites.json);
	# unknown objects fall to GM's val() default 16 (g_Room_Start_1a:21-22)
	check(RandoData.go_prop_size("GeldA") == Vector2i(64, 64)
		and RandoData.go_prop_size("TektA") == Vector2i(16, 32)
		and RandoData.go_prop_size("NoSuchObj") == Vector2i(16, 16),
		"rn_ go_prop sizes: GeldA 64x64, TektA 16x32, unknown -> 16 default")
	# StatTables value->tier remap (the set_vitals lane): identity when
	# pristine; live-ladder read at the GM tier when loaded; a literal NOT
	# on the ladder (Ganon2's 9, Ganon2_init1:85) passes through untouched
	check(StatTables.remap_hp(56) == 56 and StatTables.remap_xp(50) == 50,
		"rn_ pristine tables: remap is identity")
	StatTables.ensure_live_hp()
	StatTables.dl_hp[18] = 999                  # tier 18 = 56 (init_data_hp:19)
	check(StatTables.remap_hp(56) == 999 and StatTables.remap_hp(9) == 9,
		"rn_ live remap: 56 -> dl_hp[18], the off-ladder literal 9 unchanged")
	StatTables.reset()
	check(StatTables.remap_hp(56) == 56, "rn_ StatTables.reset restores vanilla")
	# item metamorphosis resolution (g_Room_Start_1a:39-47 via the port id
	# dialect): type by longest prefix -> dm_ITEM object; ver from the
	# overlay `<id>_Version` row (default 1)
	RandoData.overlay = {"_PBAGV05_Version": 2}
	check(RandoData.item_object_for("_CANDLEV01") == ["ItmA0", 1]
		and RandoData.item_object_for("_KEY0101") == ["ItmD0", 1]
		and RandoData.item_object_for("_HEART0401") == ["ItmB0", 1]
		and RandoData.item_object_for("_PBAGV05") == ["ItmF0", 2]
		and RandoData.item_object_for("XX") == [],
		"rn_ item_object_for: typed ids -> Itm objects, overlay _Version rows")
	# wise-man spell override (file_load.gml:214-231): gated on the
	# `_Randomize_Spell_Locations` setting; `<town>_Spell` name -> its bit
	RandoData.overlay = {"_Rauru_Spell": "_THUNDER"}
	check(RandoData.wizard_spell_bit("_Rauru", 1) == 1,
		"rn_ wizard bit: setting OFF keeps the authored spell")
	SaveGame.file_settings = {"_Randomize_Spell_Locations": 1}
	check(RandoData.wizard_spell_bit("_Rauru", 1) == 128
		and RandoData.wizard_spell_bit("_Ruto", 2) == 2
		and RandoData.wizard_spell_bit("", 1) == 1,
		"rn_ wizard bit: _Rauru -> THUNDER 128; no row / no town = authored")
	# ENIGMA pool roll (update_spell_effects:106-131): difficulty 1 always
	# lands in tier-1 (rare rolls need the setting >= the tier); the pick is
	# a member of the `_ENIGMA_Difficulty01` bucket
	SaveGame.file_settings = {"_Randomize_Enemy_ENIGMA": 1,
		"_Randomize_Enemy_Difficulty": 1}
	var rn_go := GameObj.new()
	rn_go.react_spell = 1
	var rn_t: Array = rn_go.enigma_target()
	var rn_bucket: Array = RandoData.enemy_data().get("enigma_tiers", {}).get("1", [])
	var rn_in_bucket := false
	for rb in rn_bucket:
		if str(rb.get("obj", "")) == str(rn_t[0]) and int(rb.get("ver", 1)) == int(rn_t[1]):
			rn_in_bucket = true
	check(rn_bucket.size() == 7 and rn_in_bucket,
		"rn_ ENIGMA pool: difficulty 1 -> a tier-1 bucket member (7 entries)")
	SaveGame.file_settings = {}
	check(rn_go.enigma_target() == ["Bot_A", 1, true],
		"rn_ ENIGMA setting OFF -> the vanilla Bot_A husk target")
	rn_go.free()
	RandoData.clear()

	# --- Blooby: named + positional extras parse ---
	var b := EnemyBumper.make(1, {"extras": ["_HSPD_Direction-1", "_HSPD08",
		"_XC_MIN120", "_XC_MAX138"]}, 512, 512)
	check(b.patrol_hdir == -1, "named: _HSPD_Direction-1 -> hdir -1")
	check(b.hspd == 248, "named: _HSPD08 -> hspd 8*-1 = 248 (got %d)" % b.hspd)
	check(b.xc_min == 288 and b.xc_max == 312, "named: XC bounds 120h/138h = 288/312")
	var b2 := EnemyBumper.make(1, {"extras": [1, 0]}, 512, 512)
	check(b2.patrol_hdir == 1 and b2.hspd == 0, "positional: (1, 0) -> hdir 1, hspd 0")
	check(b2.xc_max == 504, "positional: default XC_MAX = room_w - 8")
	# bound reflect: hspd toward xc_max flips patrol_hdir (Blooby_update:8-24)
	var b3 := EnemyBumper.make(1, {"extras": [1, 16, -1, 0, 100, 200, 8, 500]}, 512, 512)
	b3.solid = grid
	b3.solid_w = gw
	b3.solid_h = gh
	b3.place_px(195, 40)
	var plf := _player_at(spawn.x + 18, spawn.y)   # far: no sword
	b3.tick(plf)
	check(b3.patrol_hdir == -1, "edge reflect: moving right at XC_MAX flips to -1")
	# downstab bounce math: -max(1.3, round(|vspd|*1.4)) & 255
	plf.behavior = Player.Behavior.STAB_DOWN
	plf.vspd = 2
	b.solid = grid
	b.solid_w = gw
	b.solid_h = gh
	b._react(plf)
	check(plf.vspd == 253, "downstab pv=2 -> bounce -3 = 253 (got %d)" % plf.vspd)
	plf.vspd = 1
	b._react(plf)
	check(plf.vspd == 255, "downstab pv=1 -> bounce max(1.3)->1 = 255 (got %d)" % plf.vspd)
	# ver-2 cooldown ladder 12 -> 128 -> 16 after a stand-stab react
	var bv2 := EnemyBumper.make(2, {"extras": [1, 0]}, 512, 512)
	plf.behavior = Player.Behavior.STAB_STAND
	plf.vspd = 0
	bv2._react(plf)
	check(bv2.sub_state == EnemyBumper.Sub.CD0 and bv2.timer == 12,
		"ver2 react -> COOLDOWN0 timer 12")
	check(plf.control1_timer == 24, "stand-stab react shoves the PC (control lock 24)")
	b.free()
	b2.free()
	b3.free()
	bv2.free()

	# --- Aruroda: closed-eye armor clank vs open-eye damage ---
	var edb := _db()
	var ar := EnemyEmplace.make(EnemyEmplace.Kind.ARURODA, edb["Aruroda01"], 1)
	_wire(ar, (spawn.x + 4) << 3, (spawn.y - 3) << 3)
	ar.set_combat("Aruroda01", 1)
	check(ar.hh == 32, "aruroda body is 16x32")
	var pst := Player.new()
	pst.solid = grid
	pst.solid_w = gw
	pst.solid_h = gh
	pst.behavior = Player.Behavior.STAB_STAND
	pst.x_scale = 1
	pst.xl = ar.xl - 16
	pst.yt = ar.yt + 8          # stand sword y = yt+11 -> lands in BodyHB row 10 (yt+16..32)
	var hp0: int = ar.cur_hp
	Player.items = 0                       # no SWORD upgrade: armor holds
	var ar_view := [GmView.xl, GmView.yt]
	GmView.xl = ar.xl - 128
	GmView.yt = ar.yt - 100
	ar.tick(pst)
	check(ar.cur_hp == hp0, "eye CLOSED: sword clanks, no damage")
	check(pst.control1_timer == 24, "clank shoves the PC back")
	ar.tmr_eye_open = 32
	ar.hurt_cd = 0
	ar._sword_latch = false
	ar.tick(pst)
	GmView.xl = ar_view[0]
	GmView.yt = ar_view[1]
	check(ar.cur_hp < hp0, "eye OPEN: sword damages (hp %d -> %d)" % [hp0, ar.cur_hp])
	ar.free()
	pst.free()

	# --- Gellzem: eye stack geometry + all-down staged death ---
	var gz := EnemyEmplace.make(EnemyEmplace.Kind.GELLZEM, edb["GlzmA"], 1)
	_wire(gz, (spawn.x + 8) << 3, (spawn.y - 3) << 3)
	check(gz.eye_cnt == 3, "ver1 = 3 eyes")
	check(gz._gellzem_eye_y(2) - gz._gellzem_eye_y(0) == 16, "eyes stack at 8px pitch")
	check(gz._gellzem_eye_y(2) == gz.max_y + 16 - 24, "bottom eye at ground - 24")
	# eye-HB flip/parity nudge (C2.3, Gellzem_update:26-40): GM does NOT center
	# the 4x4 box. even eyes (sc=sign_(~i&1)=+1) -> xl+3, odd (-1) -> xl+0; the
	# body sway (g.counter1&16 => xScale +-1, Geldarm_udp:6-13, applied via
	# update_EF11 before the HB math) nudges the matching-facing eye +1. Pin both
	# facings x both parities. (No randi consumed: reuses gz.)
	var gz_gc := GameObj.gcounter1
	GameObj.gcounter1 = 0                     # sway flip=false (xScale=-1)
	check(gz._gellzem_eye_hb(0) == Rect2(gz.xl + 3, gz._gellzem_eye_y(0) + 2, 4, 4),
		"gz eye0 (even) HB=(xl+3,+2,4,4) flip=false (Gellzem_update:34 hb_x=xx+3)")
	check(gz._gellzem_eye_hb(1).position.x == gz.xl,
		"gz eye1 (odd) HB x=xl+0 flip=false (update:38 hb_x=xx+1, xx=xl-1 nudge)")
	check(gz._gellzem_eye_hb(2).position.x == gz.xl + 3,
		"gz eye2 (even) HB x=xl+3 flip=false")
	GameObj.gcounter1 = 16                    # sway flip=true (xScale=+1)
	check(gz._gellzem_eye_hb(0).position.x == gz.xl + 4,
		"gz eye0 (even) HB x=xl+4 flip=true (matching-facing sway nudge +1)")
	check(gz._gellzem_eye_hb(1).position.x == gz.xl + 1,
		"gz eye1 (odd) HB x=xl+1 flip=true (sway nudge +1)")
	GameObj.gcounter1 = gz_gc
	var gz2 := EnemyEmplace.make(EnemyEmplace.Kind.GELLZEM, edb["GlzmA"], 2)
	check(gz2.eye_cnt == 4 and gz2.max_hp == 8 and gz2.xp_award == 40,
		"ver2 = 4 eyes, hp 8, xp 40")
	var plg := _player_at(spawn.x + 18, spawn.y)
	for i in gz.eye_cnt:                   # all eyes down
		gz.eye_revive[i] = 60
	gz.tick(plg)
	check(gz.stun_timer == gz.eye_cnt * 8 + 33, "all eyes down arms the %d-frame staged death" % (gz.eye_cnt * 8 + 33))
	for i in 80:
		if gz.dstate != GameObj.DState.NORMAL:
			break
		gz.tick(plg)
	check(gz.dstate == GameObj.DState.EXPLODE, "staged death ends in die_start (EXPLODE)")
	gz.free()
	gz2.free()
	plg.free()
	plf.free()


## Stalfos chain hang (mod_STALFOS_CHAIN, playtest t2 #3): the data spawn is an
## AIR anchor; the chain re-anchors it below the ceiling and the update pins it
## there until Link's OG-256 window contains the body. Literals hand-derived
## from Stalfos_init2:27-41 (chain 572 = 4px + 1 pitch) + Stalfos_update:1-6.
## ENEMY_FIDELITY_PLAN Wave 2: Stallakk = floor pacer (Stallakk_update FSM,
## init1 literals $80/$C0/$60/$08/$0C), Myu = Bot brain walk-only wanderer
## (Myu_init2: BLU, hp3 xp3; PalcG/H hp dl_HP[$0D]=24).
## Boss fidelity batch 1 (BOSS_CHAIN_PLAN §7): Node2D bosses carry GM vitals
## and adopt the shared BossDirector (seal + camera lock + HP bar); the
## boss-side HP-bar unit math (Boss_HPBar_udp: hp div (max div 8), clamp 1..8).
func _boss_fidelity_checks(host: Node2D) -> void:
	print("== BOSS FIDELITY: Node2D vitals + director adoption + HP bar ==")
	# HP-bar unit math (Boss_HPBar_udp)
	check(BossDirector.hp_bar_units(192, 192) == 8, "HP bar full = 8 units")
	check(BossDirector.hp_bar_units(24, 192) == 1, "HP bar min clamps to 1 while alive")
	check(BossDirector.hp_bar_units(96, 192) == 4, "HP bar half = 4 units")
	# Barba: GM 192 hp, gates enabled (object != 34/36), intro 255
	var ba := BossBarba.new()
	ba.position = Vector2(432, 192)
	ba.setup_pits(PackedInt32Array(), 80, 60)
	check(ba.max_hp == 192, "Barba GM hp 192 (dl_HP[$18])")
	check(ba.director.gates_enabled and ba.director.start_timer == 255,
		"Barba adopts director: gates + 255f intro")
	# --- Barba Attacks_VER-3 volley (#205 S2, Barba_update.gml:173-258) -------
	check(ba.attack1_tokens >= 3 and ba.attack1_tokens <= 5,
		"q5_ Attack1 tokens seed 4 +/- 1 (Barba_refresh_Attack1_tokens)")
	SaveGame.quest_num = 1
	ba.state = BossBarba.ATTACK
	ba.timer = 0
	ba.attack1_tokens = 1
	ba.director.st = BossDirector.St.DUEL
	ba.director.start_timer = 0
	var q5pl := Player.new()
	q5pl.xl = 300
	q5pl.yt = 160
	ba.tick(q5pl)
	check(ba.state == BossBarba.SINK and ba.attack1_tokens == 0,
		"q5_ ATTACK end spends one token; NO refresh (the :165 precedence quirk)")
	ba.y = ba.yt_hide + BossBarba.HH_   # yt at YT_HIDE: DECEND ends (Barba_update.gml:240)
	ba.tick(q5pl)   # SINK completes with 0 tokens -> the volley
	check(ba.state == BossBarba.ATTACK3
		and ba.a3_tokens >= 8 and ba.a3_tokens <= 10
		and ba.a3_timer >= 63 and ba.a3_timer <= 128,
		"q5_ 0 tokens at the floor -> ATTACK3: tokens 8 + dmg-scale + jitter, timer 64+irandom(64) (:244-253)")
	SaveGame.quest_num = 2
	ba.state = BossBarba.SINK
	ba.y = ba.yt_hide + BossBarba.HH_
	ba.attack1_tokens = 0
	ba.tick(q5pl)
	check(ba.a3_tokens >= 11 and ba.a3_tokens <= 14,
		"q5_ quest 2 bumps the volley +3 tokens (:247)")
	SaveGame.quest_num = 1
	# exhaustion path: last token spends (parent-less spawn skipped), refresh
	ba.a3_tokens = 1
	ba.a3_timer = 1
	ba.tick(q5pl)
	check(ba.state == BossBarba.HIDE and ba.timer == 96
		and ba.attack1_tokens >= 3 and ba.attack1_tokens <= 5,
		"q5_ volley exhaustion refreshes the tokens + HIDE timer 96 = DURATION3 (:231-236)")
	q5pl.free()
	# --- Flame2 ver 2 = the geyser projectile (init_Flame2:19-27) -------------
	var q5f := Projectile.make("flame2v2", 100, 100, 1, 512)
	check(q5f.launch_t == 16 and q5f.hspd == 0 and q5f.vspd == 0
		and q5f.vspd_adj == 0,
		"q5_ flame2v2 spawns HELD: Launch_timer 16, frozen (init_Flame2:24-27)")
	for i in 16:
		q5f.tick(null)
	check(q5f.launch_t == 0 and q5f.hspd == 14 and q5f.vspd == 213
		and q5f.vspd_adj == 1,
		"q5_ launch end arms HSPD1 (14*dir)&255 / VSPD1 212 (+the same-frame adj, Projectile_update_3a gravity) (update_Flame2:1-13)")
	check(q5f.attack_level == 5,
		"q5_ Flame2 atk 5 (GObjData obj 239 data_go_prop2)")
	q5f.free()
	# --- Gooma ver-2 recolor (#205 S3, Gooma_init2.gml:45-50) -----------------
	Palette.set_room_mob(Palette.mob_set_for("_PalcG_1D", "PalcG", true))
	var q5v1 := BossGooma.new()
	var q5to: PackedColorArray = (q5v1.material as ShaderMaterial).get_shader_parameter("c_to")
	check(q5to[1] == Color("#D82800") and q5to[2] == Color("#7C0800"),
		"q5_ Gooma is red: PIb of PAL_MOB_SET2, C_RED3 / C_ORG4 (GameObjectData_Create.gml:852)")
	var q5gm := BossGooma.new()
	q5gm.configure_ver(2)
	q5to = (q5v1.material as ShaderMaterial).get_shader_parameter("c_to")
	check(q5gm.cur_hp == 576 and q5gm.material == q5v1.material
		and q5to[1] == Color("#D82800") and q5to[2] == Color("#010101"),
		"q5_ Gooma v2: hp 576; the room's whole red palette turns C_RED3 / C_BLK1 (Gooma_init2.gml:46-49)")
	q5v1.free()
	q5gm.free()
	# --- the room's enemy palettes (p_Room_Start.gml:124-150) -----------------
	check(Palette.mob_set_for("_TownA_15", "TownA", false)["BLU"][2] == "#0070EC"
		and Palette.mob_set_for("_TownA_19", "TownA", false)["RED"][0] == "#FCFCFC"
		and Palette.mob_set_for("_TownA_01", "TownA", false)["RED"][0] == "#FCBCB0"
		and Palette.mob_set_for("_EastA_51", "EastA", false)["RED"][2] == "#7C0800"
		and Palette.mob_set_for("_EastA_52", "EastA", false)["RED"][2] == "#010101",
		"rp_ Old Kasuto SET5, Nabooru SET1, other towns NPC_SET1, Carock's arena SET3, field SET1")
	Palette.set_room_mob(Palette.MOB_SET1)
	var rp_mat := Palette.mob_material("BLU")
	Palette.change_room_mob("BLU", ["#FCFCFC", "#FCFCFC", "#3CBCFC", "#00FF00"])
	q5to = rp_mat.get_shader_parameter("c_to")
	check(q5to[1] == Color("#FCFCFC") and q5to[3] == Color("#00FF00")
		and Palette.MOB_BLU1[1] == "#00E8D8",
		"rp_ change_pal recolours what already uses the palette, and only in this room")
	Palette.set_room_mob({})
	ba.free()
	# Thunderbird: GM 192 hp, NO gate (object 34), intro 144
	var tb := BossThunderbird.new()
	tb.place_px(528, 96)
	check(tb.max_hp == 192, "Thunderbird GM hp 192 (dl_HP[$18])")
	check(not tb.director.gates_enabled and tb.director.start_timer == 144,
		"Thunderbird adopts director: no gate, 144f intro")
	tb.free()
	# --- Node2D bosses on the react_proj beam framework (DEFERRED line 120) ---
	# Barba/Thunderbird react_proj = 0xFF00 (combat.json): the PC beam clanks
	# (disintegrates) off them, no HP loss (GOB_body_collide_pc_proj >>8 byte).
	var g0 := PackedInt32Array(); g0.resize(80 * 60)   # zero solid grid (no walls)
	var bar := BossBarba.new()
	bar.position = Vector2(200, 200)
	bar.setup_pits(PackedInt32Array(), 80, 60)
	check(bar.react_proj == 65280, "rp_ Barba react_proj = 0xFF00 (beam clanks)")
	var bar_v := [GmView.xl, GmView.yt]
	GmView.xl = bar.pit_x - 100
	GmView.yt = bar.lava_y - 200
	check(bar.beam_rects().is_empty() == (GmView.ocs(bar.pit_x, bar.y, 16, 16) != 0),
		"rp_ Barba not fully on screen -> no beam target (Barba_update.gml:17)")
	bar.y = bar.lava_y - 32 - BossBarba.HH_       # head top 32px above the lava
	check(bar.beam_rects() == ([Rect2(bar.pit_x - 8, bar.y - 8, 17, 25)] as Array[Rect2]),
		"rp_ Barba risen: BodyHB row 5 = 17 x 25 from the head's top left")
	host.add_child(bar)
	bar.add_to_group("boss")
	var bhp: int = bar.cur_hp
	var hrc := bar.body_rect()
	var beam := PlayerBeam.new()
	beam.setup(int(hrc.position.x) + 4, int(hrc.position.y) + 2, 1)
	host.add_child(beam)
	beam.tick(null)
	check(beam._spent and bar.cur_hp == bhp, "rp_ beam clanks off risen Barba (spent, no HP loss)")
	beam.free()
	bar.free()
	GmView.xl = int(bar_v[0])
	GmView.yt = int(bar_v[1])
	var tbr := BossThunderbird.new()
	tbr.place_px(300, 100)
	var rp_v := [GmView.xl, GmView.yt]
	GmView.xl = 200
	GmView.yt = 0
	var rp_un := tbr.beam_rects().size()
	tbr.revealed = true
	var rp_r := tbr.beam_rects()
	check(tbr.react_proj == 65280 and rp_un == 0 and rp_r.size() == 1
		and rp_r[0] == Rect2(310, 103, 13, 24),
		"rp_ Thunderbird react_proj 0xFF00; beam gate only once hp < HP (Thunderbird_update.gml:18-25), BodyHB row 12 (10,3,13,24)")
	GmView.xl = rp_v[0]
	GmView.yt = rp_v[1]
	tbr.free()
	# beam body-clank = GM-exact: SILENT (no _StrikeSolid) + shoves the enemy
	# 12*facing (GOB_body_collide_pc_proj react_proj>>8 _can_push_back=1).
	var bcg := PackedInt32Array(); bcg.resize(80 * 60)
	var bce := GameObj.new(); bce.set_vitals(24, 0); bce.react_proj = 0xFF00
	bce.xl = 350; bce.yt = 100
	bce.add_to_group("enemies"); host.add_child(bce)
	var bchp: int = bce.cur_hp
	var bcm := PlayerBeam.new(); bcm.setup(bce.xl, bce.yt, 1)
	host.add_child(bcm)
	bcm.tick(null)
	check(bcm._spent and bce.cur_hp == bchp and bce.hspd_pushback != 0,
		"rp_ beam body-clank: disintegrates, no dmg, pushes enemy 12 (react_proj>>8); push=%d" % bce.hspd_pushback)
	bcm.free(); bce.free()
	# Ganon3 (W7 — the stand-in is retired): hp 24 rando-proof, no gate (obj 36)
	var gn := BossGanon3.new()
	gn.set_combat("Ganon3", 1)
	check(gn.max_hp == 24 and not gn.director.gates_enabled,
		"Ganon3 GM hp 24 (dl_HP_DEFAULT[$0D], Ganon3_init2:115-116), no gate (obj 36)")
	check(gn.attack_level == 10, "Ganon3 atk 10 (data_go_prop2 / combat.json)")
	gn.free()
	# death ceremony (director.death_tick, still live via Barba): start_death
	# arms the 127f strobe, then the shower runs out the Boss_update_5 timer
	# (127 left), then the 32f DROP rise -> the boss frees
	var gd := BossBarba.new()
	gd.position = Vector2(200, 200)
	gd.setup_pits(PackedInt32Array(), 80, 60)
	host.add_child(gd)
	gd.director.st = BossDirector.St.DUEL
	gd.director.start_death()
	check(gd.director.dying == 127, "start_death arms the 127f strobe")
	var strobed_then_explo := false
	var freed := false
	var gd_gc := GameObj.gcounter1
	GameObj.gcounter1 = 0                       # even: a puff each shower frame (pool permitting)
	for i in 400:
		if not is_instance_valid(gd) or gd.is_queued_for_deletion():
			freed = true
			break
		if gd.director.dying == 0 and gd.director.exploding > 0:
			strobed_then_explo = true
		gd.tick(null)
	check(strobed_then_explo, "strobe -> explosion shower transition")
	check(freed, "ceremony completes and the boss frees (strobe 127 + EXPLODE to tick 255 + DROP 32 = 287f)")
	# the shower's BossExplosion GOCs (R-E) are main-ticked in game; the probe
	# never pumps them, so release their dl_goc1 slots here
	var puffs := 0
	var pool_full := Projectile.avail_uidx_goc(32) == -1
	for c in host.get_children():
		if c is Projectile and c.kind == "bossexplosion":
			puffs += 1
			c.free()
	check(puffs > 0 and pool_full,
		"re_ the director shower fills the free dl_goc1 slots with BossExplosion puffs (%d live, avail_uidx_goc gate)" % puffs)
	GameObj.gcounter1 = gd_gc
	# THUNDER screen-clear (apply_thunder): react_thunder 2 = -50, 0 = immune
	var tk := EnemyWalker.make("MoblA", 1)   # react_thun 2 (data)
	tk.set_combat("MoblA", 1)
	var thp := tk.cur_hp
	tk.apply_thunder()
	check(tk.cur_hp == thp - 50 and tk.react_thunder == 2, "THUNDER -50 vs react_thunder 2")
	tk.free()
	var tb2 := BossThunderbird.new()
	tb2.place_px(300, 100)
	var tbhp := tb2.cur_hp
	# R-C: react_thunder is 0 until start_timer runs out (Thunderbird_init2
	# .gml:16, Thunderbird_update.gml:7-14) -> immune before the DUEL phase
	tb2.apply_thunder()
	check(not tb2.revealed and tb2.cur_hp == tbhp,
		"THUNDER before the intro ends: react_thunder 0 -> no effect (update_spell_effects:29-31)")
	tb2.director.st = BossDirector.St.DUEL
	tb2.apply_thunder()
	check(tb2.revealed and tb2.cur_hp == tbhp - 2,
		"THUNDER reveals Thunderbird + chips 2 (opens the sword gate)")
	check(tb2.stun_timer == 48, "THUNDER damage_gob stun 48 drives the flash (damage_gob.gml:7)")
	tb2.cur_hp = 2
	var tb_xp0 := Player.xp_pending
	tb2.apply_thunder()
	# damage_gob from update_spell_effects runs OUTSIDE Thunderbird_update, so
	# the kill is state_EXPLODE timer explosion_DURATION1 37 (damage_gob.gml:
	# 9-16) with no Boss_update_5 strobe; `dead` (GM state 0) only after the
	# 37f shower + XP_RISE_DURATION 32 DROP (state_DROP_step.gml:12-18)
	check(tb2.cur_hp <= 0 and tb2.director.exploding == 37 and not tb2.director.pending
			and not tb2.dead,
		"THUNDER at hp 2 kills: hp -= 2 <= 0 -> state_EXPLODE timer 37, no strobe (damage_gob.gml:9-16)")
	var tb_gc := GameObj.gcounter1
	GameObj.gcounter1 = 1                       # odd: no shower puffs
	var tb_paid := -1
	for i in 80:
		if tb2.dead:
			break
		tb2.tick(null)
		if tb_paid < 0 and Player.xp_pending - tb_xp0 == 1000:
			tb_paid = i + 1
	check(tb2.dead and tb_paid == 69,
		"THUNDER kill: 37 shower + 32 DROP ticks -> xp 1000 (dl_XP[$20]) paid and state 0 on tick 69 (got %d)" % tb_paid)
	GameObj.gcounter1 = tb_gc
	Player.xp_pending = tb_xp0
	if is_instance_valid(tb2):
		tb2.free()
	# attack_level contact damage (dg_enemy_damage[atk_lvl][level_lif-1])
	check(CombatData.enemy_damage(1, 1) == 16 and CombatData.enemy_damage(2, 1) == 32
		and CombatData.enemy_damage(6, 1) == 224,
		"enemy_damage table: atk1=16, atk2=32, atk6=224 @ level 1")
	var pdmg := Player.new()
	pdmg.hp = 200
	Player.level_lif = 1
	Player.spells_active = 0
	Player.items = 0
	pdmg.iframes_timer = 0
	pdmg.stun_timer = 0
	pdmg.take_damage_from(0, false, 2)          # atk_lvl 2 -> 32 at level 1
	check(pdmg.hp == 168, "Moblin-tier (atk_lvl 2) contact deals 32 (was flat 16)")
	pdmg.free()


func _enemy_fidelity_w2_checks() -> void:
	print("== W2: STALLAKK floor pacer + MYU bot-wander ==")
	var W := 64
	var H := 40
	var g := PackedInt32Array()
	g.resize(W * H)
	for cx in W:
		g[30 * W + cx] = 1                          # floor row 30
	var sk := EnemyGround.make(EnemyGround.Kind.STALLAKK, _db()["Stallakk"], 1)
	sk.solid = g
	sk.solid_w = W
	sk.solid_h = H
	sk.place_px(128, 208)                           # feet on the floor
	check(sk.max_hp == 10 and sk.xp_award == 25, "Stallakk hp 10 / xp 25 (GObjData row)")
	check(sk.sub_state == 1 and sk.timer == 128, "boots IDLE1 with Idle_Still_DUR $80")
	var pfar := Player.new()
	pfar.solid = g
	pfar.solid_w = W
	pfar.solid_h = H
	pfar.xl = 480                                   # out of the $60 aggro range
	pfar.yt = 208
	var moved_in_idle1 := false
	for i in 129:                                   # burn IDLE1 (timer 128->0)
		sk.tick(pfar)
		if sk.sub_state == 1 and sk.hspd != 0:
			moved_in_idle1 = true
	check(not moved_in_idle1, "IDLE1 stands still (hspd 0)")
	# 129th tick already decremented the fresh $C0 once (family decrements first)
	check(sk.sub_state == 2 and sk.timer == 191, "IDLE1 -> IDLE2 pace with Idle_Move_DUR $C0")
	sk.tick(pfar)
	check(GameObj.abs8b(sk.hspd) == 8, "IDLE2 paces at Idle_HSPD $08")
	# aggro: put the player in front within $60 with row overlap
	pfar.xl = sk.xl + (60 if sk.facing > 0 else -60)
	pfar.yt = sk.yt
	sk.tick(pfar)
	check(sk.sub_state == 3 and sk.timer == 8, "aggro -> ATTACK0 with Attack_Delay_DUR $08")
	for i in 12:
		sk.tick(pfar)
	check(sk.sub_state == 4 and GameObj.abs8b(sk.hspd) == 12,
		"ATTACK charges at Attack_HSPD $0C (Idle_HSPD+$04)")
	sk.free()
	# --- Myu: Bot walk brain, BLU, hp3 xp3; PalcG override 24/10 ---
	GameObj.area_prefix = ""
	var my := EnemyBot.new()
	my.set_myu()
	check(my.max_hp == 3 and my.xp_award == 3 and my.abl_walk and not my.abl_jump,
		"Myu: hp3 xp3, walk-only (Myu_init2 + GObjData:2712)")
	GameObj.area_prefix = "PalcG"
	var my2 := EnemyBot.new()
	my2.set_myu()
	check(my2.max_hp == 24 and my2.xp_award == 10,
		"Myu PalcG: hp dl_HP[$0D]=24 / xp dl_XP[$0A]=10")
	GameObj.area_prefix = ""
	my.free()
	my2.free()
	pfar.free()


## Wave 5: Eyenocc waypoint-mover + SmasherTrap01 crusher. Literals derived from
## Eyenocc_init2/update (SPEED1=$20, _Sequence parse) and SmasherTrap01_init2/3 +
## _update_ATTACK (cubic ease speed_MAX=3, ACCEL_TIME=ROOM_SPEED_BASE=60).
func _enemy_fidelity_w5_checks() -> void:
	print("== W5: EYENOCC waypoint-mover + SMASHERTRAP crusher ==")
	# --- Eyenocc _Sequence parse (Eyenocc_init2:50-95) ---
	# the three rows of data/spawns.json. Each "_" ends a sequence, four hex digits are one
	# waypoint: X = (v & 255) << 3, Y = (v >> 8) << 3 (Eyenocc_init2.gml:8-28)
	var ey_rows := {}
	for k in ["MazIs_218", "MazIs_143", "MazIs_158"]:
		for r in _spawn_rows(k, "Eyenocc"):
			ey_rows[k] = str(r.get("sequence", ""))
	# 0D730D70_: $0D73 -> 115 * 8 = 920, 13 * 8 = 104; $0D70 -> 896, 104
	check(ey_rows.get("MazIs_218") == "0D730D70_"
		and Eyenocc._parse_sequences(ey_rows["MazIs_218"]) == [[Vector2i(920, 104), Vector2i(896, 104)]],
		"Eyenocc MazIs_218 0D730D70_: 1 sequence, (920,104) (896,104)")
	# 02480D480D54_: $0248 -> 576, 16; $0D48 -> 576, 104; $0D54 -> 672, 104
	check(ey_rows.get("MazIs_158") == "02480D480D54_"
		and Eyenocc._parse_sequences(ey_rows["MazIs_158"])
			== [[Vector2i(576, 16), Vector2i(576, 104), Vector2i(672, 104)]],
		"Eyenocc MazIs_158 02480D480D54_: 1 sequence, 3 waypoints")
	# 200A 201B 261B _ 201B 202C 302C 3034 2E34 _
	check(ey_rows.get("MazIs_143") == "200A201B261B_201B202C302C30342E34_"
		and Eyenocc._parse_sequences(ey_rows["MazIs_143"])
			== [[Vector2i(80, 256), Vector2i(216, 256), Vector2i(216, 304)],
				[Vector2i(216, 256), Vector2i(352, 256), Vector2i(352, 384), Vector2i(416, 384),
				Vector2i(416, 368)]],
		"Eyenocc MazIs_143: 2 sequences of 3 and 5 waypoints")
	# SPEED1 = $20 = 32 -> 2 px/f via 4.4 step_x_44
	var ey := Eyenocc.new()
	ey.source = Vector2i(0, 0)
	ey._leg_to(Vector2i(64, 0))
	check(ey.hspd == 32 and ey.vspd == 0, "Eyenocc _leg_to right: hspd $20 (32)")
	ey.xl = 0
	ey.step_x_44()
	check(ey.xl == 2, "Eyenocc SPEED1 = 2 px/f (32>>4)")
	ey._leg_to(Vector2i(-64, 0))
	check(ey.hspd == 224, "Eyenocc _leg_to left: hspd (32*-1)&255 = 224")
	ey.free()
	# --- SmasherTrap _Trap_Data parse + direction + spawn (init2:151-192, init3) ---
	var s := {"extras": ["_Trigger_Position010001C0", "_Speed1", "_Delay0080",
		"_Trap_Data0000000000A001B0010001B00000000000000000"]}
	var t := SmasherTrap.make(s)
	check(t.ww == 32 and t.hh == 32, "SmasherTrap default body 32x32 (Block06, W/H=0)")
	check(t.attack_x_direction == 1 and t.attack_x_head_x == 160,
		"SmasherTrap x-attack dir +1, head_x $A0=160 (end 256>start 160)")
	check(t.spawn_xl == 128 and t.spawn_yt == 416,
		"SmasherTrap spawn (128,416) = (headstart + ww_*-dir) - ww_, y - hh_")
	check(t.delay_timer == 128, "SmasherTrap _Delay0080 -> DELAY_timer 128")
	check(t.trigger_xl == 256 and t.trigger_yt == 448,
		"SmasherTrap _Trigger_Position -> (256,448)")
	# DELAY -> TELL -> ATTACK transition timing (D+T+2 ticks)
	t.sub_state = SmasherTrap.Sub.DELAY
	t.delay_timer = 3
	t.tell_timer = 2
	var reached_at := -1
	for i in 12:
		t.tick(null)
		if t.sub_state == SmasherTrap.Sub.ATTACK and reached_at < 0:
			reached_at = i + 1
	check(reached_at == 7, "SmasherTrap DELAY(3)->TELL(2)->ATTACK at tick 7 (D+T+2)")
	t.free()
	# --- cubic-ease slam speed = floor(3 * (time/60)^3) px (update_ATTACK:22-24) ---
	var g5 := PackedInt32Array()
	g5.resize(200 * 100)                               # empty 1600x800 room
	var t2 := SmasherTrap.new()
	t2.solid = g5
	t2.solid_w = 200
	t2.solid_h = 100
	t2.attack_x_direction = 1
	t2.attack_x_head_x = 100
	t2.xl = 68
	t2.yt = 100
	t2.sub_state = SmasherTrap.Sub.ATTACK
	t2.attack_x_time = 60                              # progress 1 -> floor(3)=3
	t2.tick(null)
	check(t2.attack_x_head_x == 103, "cubic ease @t=60: 3 px/f (head 100->103)")
	t2.attack_x_time = 42                              # (42/60)^3*3 = 1.029 -> 1
	var h_before := t2.attack_x_head_x
	t2.tick(null)
	check(t2.attack_x_head_x - h_before == 1, "cubic ease @t=42: floor(1.029)=1 px/f")
	t2.free()


func _stalfos_hang_checks() -> void:
	print("== STALFOS: chain math + hang pin + OG-window wake ==")
	var W2 := 128                                  # 1024px room
	var H2 := 40
	var g6 := PackedInt32Array()
	g6.resize(W2 * H2)
	for cx6 in W2:
		g6[5 * W2 + cx6] = 1                       # ceiling row 5
		g6[30 * W2 + cx6] = 1                      # floor row 30
	var st := EnemyJumper.make(EnemyJumper.Kind.STALFOS, _db()["StalA"], 1)
	st.solid = g6
	st.solid_w = W2
	st.solid_h = H2
	st.place_px(256, 120)
	var pfar := Player.new()
	pfar.solid = g6
	pfar.solid_w = W2
	pfar.solid_h = H2
	pfar.xl = 600                                  # og 480: window [480,736]
	pfar.yt = 200
	var hang_rmw := GmView.rm_w
	GmView.rm_w = W2 << 3                          # og clamps to the room
	for i in 5:
		st.tick(pfar)
	# ceiling found at row 5 -> CEILING_Y (5+1)<<3 = 48; links (120-48)/5+1 = 15;
	# hang = 48 + 5*14 + 3 = 121
	check(st.ceiling_y == 48 and st.chain_count == 15, "chain: ceiling 48, 15 links")
	check(st.yt == 121 and int(st.vspd) == 0, "pinned at the hang anchor (yt=%d)" % st.yt)
	check(not st.dropped, "never dropped: the chain still draws")
	pfar.xl = 300                                  # og 180: window [180,436] contains it
	for i in 40:
		st.tick(pfar)
	check(st.yt > 121, "OG window arrives -> it falls off the chain (yt=%d)" % st.yt)
	for i in 200:
		st.tick(pfar)
	check(st.dropped and st.yt + 32 >= 232 and st.yt + 32 <= 242,
		"lands on the floor and fights (feet=%d)" % (st.yt + 32))
	GmView.rm_w = hang_rmw
	st.free()
	pfar.free()


## GmRandom — the NES Zelda II LFSR (dl_RandomOG). The Spawner_FallingBlock
## ver-1 columns read this, so the register must cascade byte-exactly. Expected
## values hand-computed from update_og_rand.gml (see Phase A plan §1.9).
func _gm_random_checks() -> void:
	print("== GM RANDOM: NES LFSR byte cascade (update_og_rand) ==")
	GmRandom.reset()
	check(not GmRandom.started(), "reset = unseeded")
	GmRandom.seed_now()
	check(GmRandom.byte(0) == 165 and GmRandom.byte(1) == 0, "seed: b0 = 165 (RandomOG_START_VAL)")
	GmRandom.tick()
	check(GmRandom.byte(0) == 82 and GmRandom.byte(1) == 128, "tick 1: b0=82, b1=128")
	check(GmRandom.value(0) == 128, "value(0) = b[1] (rand.gml reads 1+idx)")
	GmRandom.tick()
	check(GmRandom.byte(0) == 169 and GmRandom.byte(1) == 64, "tick 2: b0=169, b1=64")
	GmRandom.tick()
	check(GmRandom.byte(0) == 84 and GmRandom.byte(1) == 160, "tick 3: b0=84, b1=160")
	GmRandom.reset()   # leave a clean register for gameplay


## W3 POLISH-B: boss anchor audit + per-area stat overrides + wizard/Mago
## teleport case-2 windows + Spawner_Rock edge stream. Every literal
## GML-derived:
##  - Boss_init_2b.gml: dir = sign_(pc.x < arena_x), sign_(0) = -1;
##    -1 arg keeps |x - arena_x|. Placement ww_: Horsehead 8 (spr 306 16x48),
##    Helmethead 8 (309 16x32), Gooma 12 (322 24x48), Rebonack 16 (539 32x32),
##    Carock 16 (318 32x48), Thunderbird 16 (333 32x80).
##  - Rebonack dist = (arena_w>>1) + $28*sign_(arena_w==256) (RebonackA_init2:
##    89-91), y-2 (:95); Thunderbird dist = viewW_()+ww_+$10 = 240+16+16 = 272
##    (Thunderbird_init2:8); Helmethead top = GROUND_Y-32 (Helmethead_init2:112);
##    Carock top = GROUND_Y(arena_xl+8)-48 (Carock_init2:37-40).
##  - area stats: Ache_init2:27-50, Deeler_init2:58-84, Moa_init2:32-42,
##    Bago_init2:30-35; dl_HP $00->0/$08->12, dl_XP $00->0/$03->3/$05->5/
##    $0A->10/$0E->30.
##  - Wizard case 2 (Wizard_update:84-91, shipped default via last-write
##    init_mod_control_props:414-416); Mago (Mago_update:120-139, ADJ1/ADJ3=1,
##    ADJ2=0); prevent_spawn_in_pc displacement = pc.x + (ww_+8)*sign_(x-pc.x).
##  - Spawner_Rock_update:6,19-29,41 + init2:34-48 (dl_YOFF+3).
func _polish_b_checks() -> void:
	print("== POLISH-B: boss anchors (Boss_init_2b + init2 Y) ==")
	GameObj.area_prefix = ""
	var db := _db()
	# synthetic flat room: 128x32 cells (1024x256 px), floor slab rows 26..31
	# -> floor top y = 208. view_yc proxy for a single-page room = 135
	# (Boss_init_2a start = ((135>>8)+1)<<8 - 24 = 232, inside the slab).
	var bw := 128
	var bh := 32
	var bgrid := PackedInt32Array()
	bgrid.resize(bw * bh)
	for r in range(26, 32):
		for c in bw:
			bgrid[r * bw + c] = 1

	# --- Horsehead: 2b(-1) side flip, Y untouched (PalcA_012 (512,168), arena 384)
	var hha := BossHorsehead.new()
	hha.solid = bgrid
	hha.solid_w = bw
	hha.solid_h = bh
	hha.place_px(512, 168)
	hha.director.arena_x = 384
	hha.anchor_spawn(100)                       # PC left of arena_x
	check(hha.xl == 512 and hha.yt == 168,
		"polb_ horsehead 2b(-1) PC-left: xc 384+|520-384| -> xl 512, yt raw 168 (got %d,%d)"
		% [hha.xl, hha.yt])
	hha.free()
	var hhb := BossHorsehead.new()
	hhb.solid = bgrid
	hhb.solid_w = bw
	hhb.solid_h = bh
	hhb.place_px(512, 168)
	hhb.director.arena_x = 384
	hhb.anchor_spawn(500)                       # PC at/right: sign_(0)=-1 side
	check(hhb.xl == 240 and hhb.yt == 168,
		"polb_ horsehead 2b(-1) PC-right: xc 384-136 -> xl 240 (got %d,%d)"
		% [hhb.xl, hhb.yt])
	hhb.free()

	# --- Helmethead: 2b(-1) + GROUND-SNAP top = GROUND_Y-32; NO gravity after
	var hm := BossHelmethead.new()
	hm.solid = bgrid
	hm.solid_w = bw
	hm.solid_h = bh
	hm.place_px(512, 120)                       # authored ABOVE the floor
	hm.director.arena_x = 384
	hm.anchor_spawn(100, 135)
	check(hm.xl == 512 and hm.yt == 208 - 32,
		"polb_ helmethead: xl flip 512 + ground snap yt = GROUND_Y(208)-32 = 176 (got %d,%d)"
		% [hm.xl, hm.yt])
	hm.director.st = BossDirector.St.DUEL
	var pfar := _player_at(spawn.x + 2, spawn.y)
	var hm_y0 := hm.yt
	for i in 10:
		hm.tick(pfar)
	check(hm.yt == hm_y0 and hm.vspd == 0,
		"polb_ helmethead NO gravity (Boss_update_2 = updateX only): yt %d == %d, vspd 0"
		% [hm.yt, hm_y0])
	hm.free()

	# --- Gooma: 2b(-1) (ww_ 12), raw Y, invented gravity DELETED
	var gmb := BossGooma.new()
	gmb.solid = bgrid
	gmb.solid_w = bw
	gmb.solid_h = bh
	gmb.place_px(504, 160)                      # PalcE_006 authored (feet 208)
	gmb.director.arena_x = 384
	gmb.anchor_spawn(100)
	check(gmb.xl == 504 and gmb.yt == 160,
		"polb_ gooma 2b(-1) PC-left: xc 384+|516-384| -> xl 504, yt raw 160 (got %d,%d)"
		% [gmb.xl, gmb.yt])
	gmb.director.st = BossDirector.St.DUEL
	var gm_y0 := gmb.yt
	for i in 10:
		gmb.tick(pfar)
	check(gmb.yt == gm_y0 and gmb.vspd == 0,
		"polb_ gooma raw anchor holds 10 ticks: yt %d, vspd 0 (no invented gravity)"
		% gmb.yt)
	gmb.free()

	# --- Rebonack: dist = (arena_w>>1) -/+ 40, face centre, y-2
	var rb := BossRebonack.new()
	rb.solid = bgrid
	rb.solid_w = bw
	rb.solid_h = bh
	rb.place_px(544, 176)                       # PalcC_012 authored
	rb.director.arena_x = 384
	rb.director.arena_xl = 160                  # preset arena: prepare_arena skips
	rb.director.arena_w = 448
	rb.anchor_spawn(100)                        # PC left -> right side
	check(rb.xl == 552 and rb.yt == 174 and rb.facing == -1,
		"polb_ rebonack arena_w 448: dist 224-40=184 -> xc 568/xl 552, y-2=174, faces centre "
		+ "(got %d,%d facing %d)" % [rb.xl, rb.yt, rb.facing])
	rb.free()
	var rb2 := BossRebonack.new()
	rb2.solid = bgrid
	rb2.solid_w = bw
	rb2.solid_h = bh
	rb2.place_px(544, 176)
	rb2.director.arena_x = 384
	rb2.director.arena_xl = 256
	rb2.director.arena_w = 256                  # PAGE_W arena: the +40 branch
	rb2.anchor_spawn(500)                       # PC right -> left side
	check(rb2.xl == 200 and rb2.facing == 1,
		"polb_ rebonack arena_w==PAGE_W(256): dist 128+40=168 -> xc 216/xl 200, faces +1 "
		+ "(got %d facing %d)" % [rb2.xl, rb2.facing])
	rb2.free()

	# --- Thunderbird: X = arena_x +- 272 fully off-view, Y raw
	var tb := BossThunderbird.new()
	tb.solid = bgrid
	tb.solid_w = bw
	tb.solid_h = bh
	tb.place_px(528, 96)                        # PalcG_021 authored
	tb.director.arena_x = 384
	tb.anchor_spawn(100)
	check(int(tb.pos.x) == 640 and tb.yt == 96,
		"polb_ thunderbird PC-left: xc 384+272(=240+16+16) -> xl 640, yt raw 96 (got %d,%d)"
		% [int(tb.pos.x), tb.yt])
	# GameObject_create.gml:47-48: facing_dir = dir_to_pc_1() from the AUTHORED
	# x (528+16 = 544 > pc 100 -> -1), hspd = (8 * -1) & 255 = 248
	check(tb.facing == -1 and tb.hspd == 248,
		"polb_ thunderbird create hspd = 8*dir_to_pc_1 = 248 (GameObject_create.gml:47-48; got %d)" % tb.hspd)
	tb.free()

	# --- Carock v1: GROUND_Y scan at arena_xl+8 -> top ground-48; 2b(-1) X
	var ck := BossCarock.new()
	ck.solid = bgrid
	ck.solid_w = bw
	ck.solid_h = bh
	ck.configure_ver(1)
	ck.place_px(904, 120)                       # authored yt off the floor on purpose
	ck.director.arena_x = 392                   # PalcD_025 _Arena_x188
	ck.anchor_spawn(100, 135)
	check(ck.yt == 208 - 48 and ck._ground_y == 208,
		"polb_ carock v1: GROUND_Y(arena_xl+8) = 208 -> yt 160 = ground-48 (got yt %d gy %d)"
		% [ck.yt, ck._ground_y])
	check(ck.xl == 904,
		"polb_ carock v1 2b(-1) PC-left keeps the authored side: xl 904 (got %d)" % ck.xl)
	ck.free()

	# --- Carock v2: random column on the far side, inside the half-arena
	var ck2 := BossCarock.new()
	ck2.solid = bgrid
	ck2.solid_w = bw
	ck2.solid_h = bh
	ck2.configure_ver(2)
	ck2.place_px(496, 384)
	ck2.director.arena_x = 512                  # EastA_077 _Arena_x200
	ck2.director.arena_xl = 288
	ck2.director.arena_w = 448
	ck2.anchor_spawn(100, 135)                  # PC left -> column on the RIGHT
	# spawn_xl = ($4 + irandom((224>>3)-4-2))<<3 in [32,208]; xl = 512+that-16
	check(ck2.xl >= 528 and ck2.xl <= 704 and ((ck2.xl - 528) & 7) == 0,
		"polb_ carock v2 column: xl in [528,704] on the far side, 8px-aligned (got %d)" % ck2.xl)
	check(ck2.yt == 208 - 48,
		"polb_ carock v2 shares the GROUND_Y-48 anchor (got %d)" % ck2.yt)
	ck2.free()
	pfar.free()

	print("== POLISH-B: per-area stat overrides (init2 area switches) ==")
	# Ache TownA full row (Ache_init2:27-50)
	GameObj.area_prefix = "TownA"
	var at := EnemyAmbush.make(EnemyAmbush.Kind.ACHE, db["Ache01"], 1)
	at.drop_class = 1                           # main sets drop BEFORE set_combat
	at.set_combat("Ache01", 1)
	check(at.max_hp == 0 and at.xp_award == 0 and at.attack_level == 3 \
			and at.respawn_type == 0 and at.drop_class == 0,
		"polb_ Ache TownA: hp 0 / xp 0 / atk 3 / respawn 0 / drop 0 "
		+ "(got %d/%d/%d/%d/%d)" % [at.max_hp, at.xp_award, at.attack_level,
		at.respawn_type, at.drop_class])
	at.free()
	# Ache EastA: atk 2 + xp 5, hp keeps the base 3
	GameObj.area_prefix = "EastA"
	var ae := EnemyAmbush.make(EnemyAmbush.Kind.ACHE, db["Ache01"], 1)
	ae.set_combat("Ache01", 1)
	check(ae.attack_level == 2 and ae.xp_award == 5 and ae.max_hp == 3,
		"polb_ Ache EastA: atk 2 / xp 5 / hp base 3 (got %d/%d/%d)"
		% [ae.attack_level, ae.xp_award, ae.max_hp])
	ae.free()
	# Deeler EastA v1 (atk3/hp12/xp5) + v2 (hp12/xp10)
	var d1 := EnemyAmbush.make(EnemyAmbush.Kind.DEELER, db["DeelA"], 1)
	d1.set_combat("DeelA", 1)
	check(d1.attack_level == 3 and d1.max_hp == 12 and d1.xp_award == 5,
		"polb_ Deeler EastA v1: atk 3 / hp $08->12 / xp $05->5 (got %d/%d/%d)"
		% [d1.attack_level, d1.max_hp, d1.xp_award])
	d1.free()
	var d2 := EnemyAmbush.make(EnemyAmbush.Kind.DEELER, db["DeelA"], 2)
	d2.set_combat("DeelA", 2)
	check(d2.max_hp == 12 and d2.xp_award == 10,
		"polb_ Deeler EastA v2: hp 12 / xp $0A->10 (got %d/%d)" % [d2.max_hp, d2.xp_award])
	d2.free()
	# Moa v2 TownA: xp $0E->30 + no drop (Moa_init2:32-42)
	GameObj.area_prefix = "TownA"
	var mo := EnemyFloat.make("Moa_A", 2)
	mo.drop_class = 1
	mo.set_combat("Moa_A", 2)
	check(mo.xp_award == 30 and mo.drop_class == 0,
		"polb_ Moa v2 TownA: xp 30 / drop 0 (base v2 xp 50; got %d/%d)"
		% [mo.xp_award, mo.drop_class])
	mo.free()
	# Bago WestA (all vers): atk 2 / xp $03->3 (Bago_init2:30-35)
	GameObj.area_prefix = "WestA"
	var bg := EnemyBago.make(1)
	bg.set_combat("Bago01", 1)
	check(bg.attack_level == 2 and bg.xp_award == 3,
		"polb_ Bago WestA: atk 2 / xp 3 (got %d/%d)" % [bg.attack_level, bg.xp_award])
	bg.free()
	GameObj.area_prefix = ""

	print("== POLISH-B: wizard/Mago teleport case-2 windows ==")
	# deterministic PC: centre 500 in a 1024-wide room -> view_xl_og = 372.
	# R1: the room width now comes from GmView (g.rm_w; cam_xl_min.gml /
	# cam_xr_max.gml): rm_w 1024, unlocked -> cam_xl_min 0, cam_xr_max
	# (1024-480)+480 = 1024 -> the same windows as the old solid_w form.
	var polb_rmw := GmView.rm_w
	var polb_lock := GmView.view_lock_rm
	GmView.rm_w = 1024
	GmView.view_lock_rm = 0
	var plw := Player.new()
	plw.solid = grid
	plw.solid_w = gw
	plw.solid_h = gh
	plw.place_at(spawn.x, spawn.y)
	plw.xl = 492
	plw.yt = 64
	var mg := EnemyCaster.make(EnemyCaster.Kind.MAGO, db["MagoA"], 1)
	mg.solid_w = 128
	mg.solid_h = 32
	check(mg.mago_teleport_x(0, 500, false) == 372 \
			and mg.mago_teleport_x(255, 500, false) == 627,
		"polb_ mago window: xl = view_xl_og(372) + rand byte -> [372, 627]")
	check(mg.mago_teleport_x(255, 500, true) == 540,
		"polb_ mago ADJ3 (solo + odd byte): centre 635 clamps to pc.x+48=548 -> xl 540 "
		+ "(got %d)" % mg.mago_teleport_x(255, 500, true))
	check(mg.mago_teleport_x(254, 500, true) == 626,
		"polb_ mago ADJ3 even byte: NO clamp (rand&1 gate) -> xl 626")
	mg.free()
	var wz := EnemyCaster.make(EnemyCaster.Kind.WIZARD, db["WizaA"], 1)
	wz.solid_w = 128
	wz.solid_h = 32
	wz.yt = 200                                  # off the PC rows: no overlap
	check(wz.wizard_teleport_x(0, plw) == 364 and wz.wizard_teleport_x(256, plw) == 620,
		"polb_ wizard case2 window @pc500: centres [max(64,372), 372+min(256, 960-372)] "
		+ "= [372, 628] -> xl [364, 620]")
	wz.yt = plw.yt                               # same rows: prevent_spawn_in_pc fires
	check(wz.wizard_teleport_x(128, plw) == 476,
		"polb_ wizard prevent_spawn_in_pc: centre 500 == pc.x -> sign_(0)=-1 -> "
		+ "pc.x - (ww_+8) = 484 -> xl 476 (got %d)" % wz.wizard_teleport_x(128, plw))
	wz.free()
	# pc near the left wall: the window left edge is the 64px room pad
	var plw2 := Player.new()
	plw2.solid = grid
	plw2.solid_w = gw
	plw2.solid_h = gh
	plw2.place_at(spawn.x, spawn.y)
	plw2.xl = 52
	plw2.yt = 64
	var wz2 := EnemyCaster.make(EnemyCaster.Kind.WIZARD, db["WizaA"], 1)
	wz2.solid_w = 128
	wz2.solid_h = 32
	wz2.yt = 200
	check(wz2.wizard_teleport_x(0, plw2) == 56,
		"polb_ wizard case2 @pc60: left = max(cam_xl_min+64, view_xl_og 0) = 64 -> xl 56 "
		+ "(got %d)" % wz2.wizard_teleport_x(0, plw2))
	wz2.free()
	plw2.free()
	GmView.rm_w = polb_rmw
	GmView.view_lock_rm = polb_lock

	print("== POLISH-B: Spawner_Rock (SpRoA) edge stream ==")
	check(Spawner.ROCK_YOFF == [3, 19, -13, -29, -45, -61, 3, 19],
		"polb_ dl_YOFF table: {0,$10,-$10,-$20,-$30,-$40,0,$10} each +3 (init2:34-48)")
	# H1: the view is GmView (was a PC-centred clamp proxy) -- pinned to the
	# old proxy's value for pc centre 500 in the 1024 room: viewXL 260.
	var rk_vx := GmView.xl
	var rk_gc := GameObj.gcounter1
	GmView.xl = 260
	var host := Node.new()
	get_root().add_child(host)
	var sp := Spawner.new()
	sp.kind = "rock_stream"
	sp.solid = grid
	sp.solid_w = 128
	sp.solid_h = 32
	sp.set_meta("update_idx", 3)
	host.add_child(sp)
	# viewXL 260: viewXC 500
	var r5 := sp.rock_stream_spawn(5, plw)       # idx 5: odd -> dir +1
	check(r5.xl == 256 and r5.yt == plw.yt - 61 + 1 and r5.hspd == 0x10,
		"polb_ rock idx5: left edge x = viewXC-240+4-8 = 256, yt = pc.yt-61+1, "
		+ "hspd $10 = 1.0 px/f (got %d,%d,$%02X)" % [r5.xl, r5.yt, r5.hspd])
	check(r5.vspd == 0 and r5.vspd_adj == 0 and r5.attack_level == 1,
		"polb_ rock flight: dead-flat (vspd 0, adj 0), atk $01")
	r5.free()
	var r2 := sp.rock_stream_spawn(2, plw)       # idx 2: even -> dir -1
	check(r2.xl == 728 and r2.yt == plw.yt - 13 + 1 and r2.hspd == 0xF0,
		"polb_ rock idx2: right edge x = viewXC+240-4-8 = 728, yt = pc.yt-13+1, "
		+ "hspd $F0 = -1.0 px/f (got %d,%d,$%02X)" % [r2.xl, r2.yt, r2.hspd])
	r2.free()
	# cadence: old = the spawner's own counter over 96 ticks -> new = the
	# global g.counter1 (Spawner_Rock_update.gml:2 `g.counter1 & 31`): ticks
	# at g.counter1 1..96 spawn at 32/64/96; _IDX = rand() & 7 at slot 3
	# (byte 4 pinned to 5 -> the idx-5 rock, x 256)
	var rrb := PackedByteArray()
	rrb.resize(GmRandom.SIZE)
	rrb[4] = 5
	GmRandom._b = rrb
	GmRandom._started = true
	var rocks_before := 0
	for c in host.get_children():
		if c is Projectile:
			rocks_before += 1
	for i in 96:
		GameObj.gcounter1 = i + 1
		sp.tick(plw)
	var rocks: Array = host.get_children().filter(func(c): return c is Projectile)
	check(rocks.size() - rocks_before == 3 and (rocks[0] as Projectile).xl == 256,
		"polb_ rock cadence: g.counter1 1..96 -> spawns at 32/64/96 = 3 rocks, rand 5 -> x 256 (got %d)"
		% (rocks.size() - rocks_before))
	host.free()
	# cap: old = 4 port-side children -> new = avail_uidx_goc(4) on the shared
	# dl_goc1 pool (Spawner_Rock_update.gml:6-10): the first 4 slots held by
	# other shots -> no rock even with slots 4+ free
	var host2 := Node.new()
	get_root().add_child(host2)
	var sp2 := Spawner.new()
	sp2.kind = "rock_stream"
	sp2.solid = grid
	sp2.solid_w = 128
	sp2.solid_h = 32
	sp2.set_meta("update_idx", 3)
	host2.add_child(sp2)
	var fillers: Array = []
	while Projectile.avail_uidx_goc(4) != -1:
		var filler := Node.new()
		host2.add_child(filler)
		Projectile.claim_slot(filler)
		fillers.append(filler)
	GameObj.gcounter1 = 32
	sp2.tick(plw)
	var rocks2: Array = host2.get_children().filter(func(c): return c is Projectile)
	check(rocks2.is_empty() and Projectile.avail_uidx_goc(32) != -1,
		"polb_ rock cap: dl_goc1 slots 0-3 taken -> the 32f spawn is refused though slot 4+ is free (avail_uidx_goc(4); got %d)"
		% rocks2.size())
	host2.free()
	GmView.xl = rk_vx
	GameObj.gcounter1 = rk_gc
	GmRandom.reset()
	plw.free()


## W5 Ganon endgame Phases 1-2: Ganon1 the Moai (boss_ganon1.gd). Every literal
## GML-derived (Ganon1_init1/init2/update/update_battle + data_stat_damage):
##  - ritual gate: f.items&ITM_BTL1(0x200000) + "_Bottle01_State" + last cast
##    == SPL_SUMM 256 (Ganon1_update.gml:18-20)
##  - cadence: SUMMON2->3 timer $40, 3->4 $60, POUR->5 $40, 5->6 $80, 6->7 $30,
##    7->RIVIVING $30; bottle y_min = (yt-$0C)-$14; PRE_BATTLE timer1 $C0
##  - floor: layer HPs 5/4/3 (Ground_HP1 4 + Ground_HP2 1, init1:179-193);
##    crack at hp 1, crumble at 0 (Ground_y +16, timer2 9); LAST layer ->
##    "_File_Quest01_Defeated__PalcH_1C_PRIO00" (update_battle:601-604)
##  - pound gate: landing vspd >= TERMINAL(96) - 96>>2 = 72 (update_battle:165)
##  - no gates / no camera pin: Boss_init_2.gml:70 excludes ancestor 36
##  - contact tier: dg_enemy_damage row 9 = 112 flat (data_stat_damage:83-92)
func _ganon1_w5_checks() -> void:
	var gc_was := GameObj.gcounter1
	GameObj.gcounter1 = 0
	print("== GN1 (W5): Ganon1 Moai — ritual gate, floor, immunity, no-frame ==")
	# ---- synthetic 64x64 room: floor rows 58-63, walls cols 0-1/62-63 with a
	# left doorway gap rows 51-57 (the door seal scans clm (Door_xl>>3)+1 = 1)
	var g1grid := PackedInt32Array()
	g1grid.resize(64 * 64)
	for r in range(58, 64):
		for c in 64:
			g1grid[r * 64 + c] = 1
	for r in range(0, 58):
		for c in [0, 1, 62, 63]:
			g1grid[r * 64 + c] = 1
	for r in range(51, 58):                       # the left doorway air gap
		g1grid[r * 64 + 0] = 0
		g1grid[r * 64 + 1] = 0
	# clean statics
	var _items_saved := Player.items
	var _hist_saved := Player.spell_history.duplicate()
	Player.items = 0
	Player.spell_history.clear()
	for k in ["_Bottle01_State", "_File_Quest01_Defeated__PalcH_1C_PRIO00",
			"_PalcH_1C_PRIO00_Battle_Count_Quest01", "_Has_Reached_Ganon1"]:
		SaveGame.quests.erase(k)

	var mk := func() -> BossGanon1:
		var b := BossGanon1.new()
		b.solid = g1grid
		b.solid_w = 64
		b.solid_h = 64
		b.set_combat("Ganon1", 1)
		b.place_px(224, 512 - 136)                # derived x=224; y overridden
		b.director.arena_x = 256                  # _Arena_x100 spawn prop
		b.director.arena_xl = 16                  # injected arena (prepare_arena
		b.director.arena_xr = 496                 #  no-ops when arena_w > 0)
		b.director.arena_w = 480
		b.anchor_spawn(377)                       # view_yc proxy
		return b

	var gp := Player.new()
	gp.solid = g1grid
	gp.solid_w = 64
	gp.solid_h = 64
	gp.place_at(24, 58)                           # grounded at x=192, right of arena_xl+56
	GameInput.force_held = 0
	GameInput.poll()
	for i in 10:
		gp.tick()

	# ---- anchor + geometry pins
	var gn := mk.call() as BossGanon1
	check(gn.yt == 512 - 136,
		"gn1_ buried anchor: yt = rm_h - hh = 376 (Ganon1_init2.gml:15, feet at room bottom)")
	check(gn.ground_y_gm == 464,
		"gn1_ GROUND_Y 464 = down-scan from yt (init2:20; floor top row 58)")
	check(gn.door_yt == 408 and gn.door_count_max == 3,
		"gn1_ door: lintel scan -> Door_yt 408, COUNT = (464-408)>>4 = 3 (init2:40-44)")
	check(gn.floor_hp == [5, 4, 3],
		"gn1_ floor layer HPs 5/4/3 (Ground_HP1 4 / Ground_HP2 1, init1:179-193)")
	check(gn.max_hp == 24 and gn.sub_state == BossGanon1.SS.SUMMON1,
		"gn1_ hp 24 VESTIGIAL (HP_IDX $0D, init1:17); boots dormant SUMMON1")
	check(SaveGame.has_quest("_Has_Reached_Ganon1"),
		"gn1_ _Has_Reached_Ganon1 set at init (init1:225)")
	check(not gn.director.view_locked and gn.director.gates.is_empty(),
		"gn1_ NO camera pin, NO gates (Boss_init_2.gml:70 excludes ancestor 36)")

	# ---- GROUND_Y start-in-solid (Ganon1_init2.gml:8 get_ground_y(x, yt, 1,
	# (rm_row0+26)<<3)): a lump on rows 46-48 of centre col 256>>3 = 32 puts
	# the start row 376>>3 = 47 INSIDE solid -> get_ground_y.gml latches
	# in-solid, re-latches at air row 49, returns on entering row 58 -> 464
	# (a first-solid scan would return 47<<3 = 376).
	var g1b := g1grid.duplicate()
	for r in range(46, 49):
		g1b[r * 64 + 32] = 1
	g1b[56 * 64 + 31] = 1                         # 1-cell ledge for the squeeze below
	var q1_saved := SaveGame.quests.duplicate()
	var gq := BossGanon1.new()
	gq.solid = g1b
	gq.solid_w = 64
	gq.solid_h = 64
	gq.set_combat("Ganon1", 1)
	gq.place_px(224, 512 - 136)
	gq.director.arena_x = 256
	gq.director.arena_xl = 16
	gq.director.arena_xr = 496
	gq.director.arena_w = 480
	gq.anchor_spawn(377)
	check(gq.ground_y_gm == 464,
		"gn1_ GROUND_Y start row 47 inside solid -> in-solid latch -> 464 (Ganon1_init2.gml:8; get_ground_y.gml)")
	# squeezed below (Ganon1_update.gml:387-392): Moai body (224,264) 64x136,
	# yb 400, was 8px higher last frame (y_prev 324); PC xl 240 yt 390 (y
	# 406, HB 396-422) did not overlap the prev body (prev HB yt 396 >= prev
	# yb 392) and is inside it horizontally, came from below (406 >= 324).
	# _y_max = min(get_ground_y(240+4 = col 30, 400, 1, ..) = 464,
	# get_ground_y(240+12 = col 31, 400, 1, ..) = 448 (the ledge row 56))
	# - 16 + 1 = 433; _y = clamp(406,
	# (400-2)+16 = 414, 433) = 414 -> pc yt 398 = yb - 2, x unchanged.
	gq.xl = 224
	gq.yt = 264
	gq._x_prev = 256
	gq._y_prev = (264 - 8) + 68
	gq.pc_is_inside = false
	var pq := Player.new()
	pq.solid = g1b
	pq.solid_w = 64
	pq.solid_h = 64
	pq.xl = 240
	pq.yt = 390
	pq.position = Vector2(pq.xl, pq.yt)
	gq._pc_prev_cx = 248
	gq._pc_prev_cy = 406
	gq._pc_push_tail(pq)
	check(pq.yt == 398 and pq.xl == 240,
		"gn1_ squeezed below: _y = clamp(pc.y 406, (yb-2)+hh_ 414, min(ground 464, ledge 448)-hh_+1 433) = 414 -> yt 398 (Ganon1_update.gml:387-392)")
	# infeasible squeeze (the Moai lands near the ledge): body yt 304 (yb
	# 440), prev 8px higher (y_prev 364, prev yb 432); PC xl 240 yt 420 (y
	# 436, HB 426-452) entering from below (prev y 442: prev HB yt 432 >=
	# 432, no prev overlap). _y_max = min(464, 448) - 16 + 1 = 433 < the low
	# bound (440-2)+16 = 454: GM clamp sets v = 454 then v > 433 -> 433
	# (HTML5 runner Function_Maths.js clamp: `if (v < min) v = min; if (v >
	# max) v = max`) -> yt 417, NOT 438 (lo-wins clampi).
	gq.yt = 304
	gq._x_prev = 256
	gq._y_prev = (304 - 8) + 68
	gq.pc_is_inside = false
	pq.xl = 240
	pq.yt = 420
	pq.position = Vector2(pq.xl, pq.yt)
	gq._pc_prev_cx = 248
	gq._pc_prev_cy = 442
	gq._pc_push_tail(pq)
	check(pq.yt == 433 - 16,
		"gn1_ squeezed below, lo > hi: GM clamp(436, 454, 433) = 433 (max wins) -> yt 417 (Ganon1_update.gml:390-392; GM runner clamp order)")
	pq.free()
	gq.free()
	SaveGame.quests = q1_saved

	# ---- ritual gate negatives (Ganon1_update.gml:18-20)
	for i in 8:
		_ganon_tick(gn, gp)
	check(gn.sub_state == BossGanon1.SS.SUMMON1,
		"gn1_ gate: no bottle -> dormant")
	Player.items |= 0x200000                      # ITM_BTL1 (g_Create.gml:1735)
	SaveGame.set_quest("_Bottle01_State")
	Player.record_spell_cast(256)                 # SUMMON
	Player.record_spell_cast(128)                 # ...then THUNDER: last != SUMMON
	for i in 4:
		_ganon_tick(gn, gp)
	check(gn.sub_state == BossGanon1.SS.SUMMON1,
		"gn1_ gate: SUMMON must be the LAST history entry (dl_spell_history tail read)")
	Player.record_spell_cast(256)                 # last cast = SUMMON -> gate opens
	_ganon_tick(gn, gp)
	check(gn.sub_state == BossGanon1.SS.SUMMON2,
		"gn1_ gate: bottle+blood+SUMMON-last -> ritual starts (pc right of arena_xl -> SUMMON2)")

	# ---- drive the ritual to BATTLE, recording state-entry timers
	var entry_timer := {}
	var prev_ss := gn.sub_state
	var reached_battle := false
	for i in 2600:
		gp.tick()
		_ganon_tick(gn, gp)
		if gn.sub_state != prev_ss:
			entry_timer[gn.sub_state] = gn.timer
			prev_ss = gn.sub_state
		if gn.sub_state == BossGanon1.SS.BATTLE:
			reached_battle = true
			break
	check(reached_battle, "gn1_ ritual runs SUMMON2..RIVIVING -> BATTLE")
	check(int(entry_timer.get(BossGanon1.SS.SUMMON3, -1)) == 0x40,
		"gn1_ cadence: SUMMON2->3 timer $40 (update:138)")
	check(int(entry_timer.get(BossGanon1.SS.SUMMON4, -1)) == 0x60,
		"gn1_ cadence: SUMMON3->4 timer $60 (update:193)")
	check(int(entry_timer.get(BossGanon1.SS.SUMMON5, -1)) == 0x40,
		"gn1_ cadence: POUR_BLOOD->5 timer $40 (update:263)")
	check(int(entry_timer.get(BossGanon1.SS.SUMMON6, -1)) == 0x80,
		"gn1_ cadence: SUMMON5->6 timer $80 (update:288)")
	check(int(entry_timer.get(BossGanon1.SS.SUMMON7, -1)) == 0x30,
		"gn1_ cadence: SUMMON6->7 timer $30 (update:311)")
	check(int(entry_timer.get(BossGanon1.SS.RIVIVING, -1)) == 0x30,
		"gn1_ cadence: SUMMON7->RIVIVING timer $30 (update:327)")
	check(gn.bottle_y_min == (376 - 0x0C) - 0x14,
		"gn1_ bottle rise stop: Bottle_y_MIN = (yt-$0C)-$14 (init1:135-138)")
	check(gn.timer1 == 0xC0 and gn.battle_state == BossGanon1.BS.A1_INIT,
		"gn1_ PRE_BATTLE: 192f grace + ATTACK1_INIT (update:430-431)")
	check(gn.yt == 464 - 136, "gn1_ risen: snapped to Ground_y - hh_ (update:426)")
	# 3 blocks x 16px seal rows 51-56 (Door_yt 408 down); the doorway's odd
	# 7th row (57) stays open — COUNT is floor((GROUND_Y-Door_yt)/16), GM-exact
	check(gn.door_count == 3 and (g1grid[51 * 64 + 0] & 1) and (g1grid[56 * 64 + 1] & 1),
		"gn1_ door-of-blocks: 3 blocks sealed the left exit as SOLID1 (update:360-372)")
	check(not gp.pc_lock, "gn1_ PRE_BATTLE releases the pc lock (update:421)")
	check(SaveGame.has_quest("_PalcH_1C_PRIO00_Battle_Count_Quest01"),
		"gn1_ Fought quest written at PRE_BATTLE (update:423-424)")
	check(not gn.director.view_locked,
		"gn1_ negative: still no camera pin after the whole ritual")

	# ---- immunity: nothing dents him (no sword intake path at all, RESEARCH 0.5)
	var hp0 := gn.cur_hp
	gp.xl = gn.xl - 20
	gp.position = Vector2(gp.xl, gp.yt)
	for i in 240:
		gp.tick()
		_ganon_tick(gn, gp)
	check(gn.cur_hp == hp0 and gn.cur_hp == 24,
		"gn1_ immune: 240 battle frames adjacent, hp still 24 (sword pipeline never runs)")

	# ---- pound gate: low drop (< 72 landing) does NOT damage the floor
	gp.xl = 80                                    # park the PC clear of the arena centre
	gp.position = Vector2(gp.xl, gp.yt)
	gn.sub_state = BossGanon1.SS.BATTLE
	gn.timer = 0
	gn.battle_state = BossGanon1.BS.A1_THOMP
	gn.timer1 = 0
	gn.ogr = 1
	gn.vspd = 0
	gn.hspd = 0
	gn.yt = gn.ground_y_cur - 136 - 16            # 16px drop: landing vspd ~36 < 72
	var hp_l0: int = gn.floor_hp[0]
	for i in 60:
		_ganon_tick(gn, gp)
		if gn.battle_state == BossGanon1.BS.DECIDE:
			break
	check(gn.floor_hp[0] == hp_l0,
		"gn1_ pound gate: 16px drop lands under vspd 72 -> NO floor damage (update_battle:165)")
	# ---- 12 real pounds break 5/4/3 with crack/crumble states
	var crack_seen := false
	var crumble_seen := false
	var g0_after_crumble := -1
	for pound in 12:
		gn.battle_state = BossGanon1.BS.A1_THOMP
		gn.timer1 = 0
		gn.ogr = 1
		gn.vspd = 0
		gn.yt = gn.ground_y_cur - 136 - 96        # high drop -> landing vspd >= 72
		for i in 120:
			_ganon_tick(gn, gp)
			if gn.battle_state == BossGanon1.BS.DECIDE:
				break
		if gn.floor_state[0] == 2:
			crack_seen = true
		for i in 12:                              # let timer2 clear the rubble
			_ganon_tick(gn, gp)
		if pound == 4:
			crumble_seen = gn.floor_state[0] <= 1
			g0_after_crumble = gn.ground_y_cur
	check(crack_seen, "gn1_ floor: layer 0 cracked at hp==Ground_HP2(1) (state 2, still solid)")
	check(crumble_seen and g0_after_crumble == 464 + 16,
		"gn1_ floor: 5th pound crumbles layer 0, Ground_y drops 16 (update_battle:630)")
	check(gn.floor_state == [0, 0, 0],
		"gn1_ floor: 12 pounds (5+4+3) clear all three layers")
	check(SaveGame.has_quest("_File_Quest01_Defeated__PalcH_1C_PRIO00"),
		"gn1_ DEFEATED quest at the last layer (get_defeated_dk()+dk_spawn, update_battle:601-604)")
	check((g1grid[58 * 64 + 32] & 1) == 0 and (g1grid[63 * 64 + 32] & 1) == 0,
		"gn1_ pit open: the arena floor cells are non-solid (fall-through to _PalcH_20)")
	gn.free()

	# ---- transition arming: a defeated Ganon1 re-anchors into REMOVE_FLOOR1
	var gn2 := mk.call() as BossGanon1
	check(gn2.sub_state == BossGanon1.SS.REMOVE_FLOOR1 and gn2.timer == 0x18
			and gn2.yt == 512 + 68,
		"gn1_ re-entry (Defeated): parked below room + REMOVE_FLOOR1 timer $18 (init2:60-66)")
	gn2.free()
	# fought-but-not-defeated: skip ritual, crystal already red
	SaveGame.quests.erase("_File_Quest01_Defeated__PalcH_1C_PRIO00")
	var gn3 := mk.call() as BossGanon1
	check(gn3.sub_state == BossGanon1.SS.PC_POSITION2 and gn3.crystal_state == 2
			and gn3.yt == 464 - 136,
		"gn1_ re-entry (Fought): ritual skipped, crystal red, ground snap (init2:67-75)")
	# PC_POSITION2 -> POSITION3 lock is 16777211 (all but bit 4: he keeps
	# falling), not the full lock (Ganon1_update.gml:61-68)
	var gp_keep := [gp.xl, gp.yt, gp.pc_lock_bits]
	gn3.timer = 0
	gp.xl = (gn3.director.arena_xl + (0x7 << 3)) - 8
	_ganon_tick(gn3, gp)
	check(gn3.sub_state == BossGanon1.SS.PC_POSITION3 and gp.pc_lock_bits == 16777211,
		"gn1_ PC_POSITION2: pc.x >= arena_xl+56 -> g.pc_lock = 16777211 (ALL & ~4, Ganon1_update.gml:66)")
	gp.xl = gp_keep[0]
	gp.yt = gp_keep[1]
	gp.pc_lock_bits = gp_keep[2]
	gn3.free()

	# (The single-form BossGanon stand-in is RETIRED in W7 — its 152px arm /
	#  no-pin pins moved to the gn3_ section on the real BossGanon3.)

	# ---- contact tier + data fixes
	check(CombatData.enemy_damage(9, 1) == 112 and CombatData.enemy_damage(9, 9) == 112,
		"gn1_ dg_enemy_damage row 9 = 112 FLAT (data_stat_damage.gml:83-92; Ganon1 atk 9)")
	check(CombatData.enemy_damage(10, 1) == 128,
		"gn1_ dg_enemy_damage row 10 = 128 (Ganon3 atk 10, W7)")
	var mscript = load("res://scripts/main.gd")
	check(256 in mscript.SPELL_ORDER \
			and StatTables.spell_cost_for(256, 1) == 96 \
			and StatTables.spell_cost_for(256, 9) == 96,
		"gn1_ SUMMON (bit 256) castable: in SPELL_ORDER, GM grid cost FLAT 96 (init_data_spells_1a:92-102)")

	# restore statics
	Player.items = _items_saved
	Player.spell_history = _hist_saved
	gp.pc_lock = false
	gp.free()
	for k in ["_Bottle01_State", "_File_Quest01_Defeated__PalcH_1C_PRIO00",
			"_PalcH_1C_PRIO00_Battle_Count_Quest01", "_Has_Reached_Ganon1"]:
		SaveGame.quests.erase(k)
	GameObj.gcounter1 = gc_was


## W6 Ganon endgame Phase 3: Ganon2 the advancing wall (boss_ganon2.gd).
## Every literal GML-derived (Ganon2_init1/init2/update/update_battle +
## SpikeBall1_*/init_Flame2/update_Flame2/init_Rock1 + data_stat_damage):
##  - anchor: set_xy centre (rm_w+8+ww_, GROUND_Y-hh_) -> top-left (rm_w+8,
##    GROUND_Y-176); GROUND_Y = down-scan at the room-centre clm from
##    (rm_row0<<3)+$80 (Ganon2_init2.gml:16-17)
##  - hp 9 HARD-CODED (init1:85); XP row dl_XP[32]=1000 NEVER PAID (death =
##    `state = 0` silent despawn, Ganon2_update.gml:461-468) -> xp_award 0
##  - intro: RM_ENTER timer 4 (init2:26) -> grounded -> INTRO1 $C0 stare
##    (update:25) -> INTRO2 dur9 $80 shake, walk left 1px per 4f to
##    StartBattle_X = (rm_w-$50)+ww_ (init1:192) -> BATTLE, lock cleared
##  - advance: round(32 + 40*(HP-hp)/HP) clamp $20..$48 sub-px/f
##    (update_battle:20-25); 1px per 256 sub-px; the px step EATS wall tiles
##    at (xl+1, yt+4+i*8) (update_battle:27-67)
##  - crystal: slots (0,-44)/(-60,-56)/(-60,16)/(-60,64) (init1:110-134);
##    slot dwell $FF+(irandom(2)<<4)+5, home dwell $40 +/- 16, grace timer2
##    $10 (update_battle:107-137); cadence 64f Rock1 / 128f SpikeBall1+Flame2
##    (:157-161); speed bytes $E0 / +/-$20, $E0/$FC, $E0/$00 (:174-198)
##  - 9-hit kill on the 4x6 hurtbox at (Crystal_X-2, Crystal_Y-3), one hit
##    per swing latch (cs&$20), stun $30, fade DUR2 $28; hp 0 -> Defeated
##    quest, timer2 176, stun 120 (:218-274)
##  - crush: PC pinned between body and a solid = get_stat_max("_Heart"),
##    halved when the solid is right of LEFT_WALL_XR ($28 here); iframes
##    always gate (PC_take_damage.gml:4 - the research-doc "bypass" is wrong)
##  - NO gates / NO camera pin / NO HP bar (Boss_init_2 obj-36 exclusion;
##    update_battle:8 commented out)
func _ganon2_w6_checks() -> void:
	var gc_was := GameObj.gcounter1
	GameObj.gcounter1 = 0
	print("== GN2 (W6): Ganon2 advancing wall — intro, advance/eat, crystal, crush ==")
	# ---- synthetic 128x64 room (1024x512 = PalcH_032 dims): ceiling row 0,
	# floor rows 59-63, left wall cols 0-1, a mid pillar at clm 10 (rows
	# 40-58, the half-crush solid) and an eat wall at clm 100 (rows 37-58).
	var g2grid := PackedInt32Array()
	g2grid.resize(128 * 64)
	for c in 128:
		g2grid[c] = 1
	for r in range(59, 64):
		for c in 128:
			g2grid[r * 128 + c] = 1
	for r in range(1, 59):
		g2grid[r * 128 + 0] = 1
		g2grid[r * 128 + 1] = 1
	for r in range(40, 59):
		g2grid[r * 128 + 10] = 1
	for r in range(37, 59):
		g2grid[r * 128 + 100] = 1
	var _hp_saved := Player.hp
	var _xp_saved := Player.xp_pending
	for k in [BossGanon2.quest_defeated_key(), BossGanon2.quest_fought_key(),
			BossGanon2.QUEST_REACHED, BossGanon2.QUEST_PHASE02]:
		SaveGame.quests.erase(k)
	SaveGame.set_quest(BossGanon2.QUEST_PHASE02)   # must be RESET by init2:98

	var mk2 := func() -> BossGanon2:
		var b := BossGanon2.new()
		b.solid = g2grid
		b.solid_w = 128
		b.solid_h = 64
		b.set_combat("Ganon2", 1)
		b.place_px(1032, 296)                      # spawns.json row (matches init2)
		# the room's GM view (find_rc_solid clips to the cam grid): 1024x512,
		# _View_Data 1 = bottom-page-locked (scene_view.json PalcH_032)
		GmView.room_start(1024, 512, 1)
		b.anchor_spawn()
		return b

	var pc := Player.new()
	pc.solid = g2grid
	pc.solid_w = 128
	pc.solid_h = 64
	pc.place_at(30, 58)                            # x=240; settles onto row 59
	GameInput.force_held = 0
	GameInput.poll()
	for i in 20:
		pc.tick()                                  # 8px fall + land -> ogr 0
	Player.hp = Player.HP_MAX

	# ---- anchor + geometry + vitals + flags
	var gn := mk2.call() as BossGanon2
	check(gn.xl == 1032 and gn.yt == 296 and gn.ground_y_gm == 472,
		"gn2_ anchor xl=rm_w+8=1032, yt=GROUND_Y-176=296, GROUND_Y=472 (Ganon2_init2.gml:16-17)")
	check(gn.max_hp == 9 and gn.cur_hp == 9,
		"gn2_ hp 9 HARD-CODED (Ganon2_init1.gml:85-86; overrides the data row)")
	check(gn.xp_award == 0,
		"gn2_ XP unpaid: death = state 0 silent despawn (Ganon2_update.gml:461-468; dl_XP[32]=1000 documented)")
	check(gn.start_battle_cx == 1008,
		"gn2_ StartBattle_X = (rm_w-$50)+ww_ = 1008 (Ganon2_init1.gml:192)")
	check(gn.left_wall_xr == 40,
		"gn2_ LEFT_WALL_XR = $28: find_row/clm_solid limit -1 = single-cell probes -> defaults (init2:20-22 + find_rc_solid.gml:16)")
	check(SaveGame.has_quest(BossGanon2.QUEST_REACHED)
		and SaveGame.has_quest(BossGanon2.quest_fought_key())
		and not SaveGame.has_quest(BossGanon2.QUEST_PHASE02),
		"gn2_ init flags: _Has_Reached_Ganon2 (init1:199) + Fought count (init2:96) + Ganon3_Phase02 RESET (init2:98)")
	check(BossGanon2.SLOT_OFF == [Vector2i(0, -44), Vector2i(-60, -56),
			Vector2i(-60, 16), Vector2i(-60, 64)]
		and BossGanon2.SLOT_PROJ == ["", "energyball", "flame2v1", "rock1"],
		"gn2_ dg_Positions slots (0,-44)/(-60,-56)/(-60,16)/(-60,64) -> SpikeBall1/Flame2/Rock1 (Ganon2_init1.gml:110-134)")
	check(not gn.director.gates_enabled and not gn.director.view_locked,
		"gn2_ NO gates / NO camera pin (Boss_init_2 excludes ancestor 36; no Boss_update_start call)")
	# W5: was a source-text search -> behavioural. No Ganon2 script calls
	# Boss_update_start or Boss_HPBar_udp. With the seal condition of the
	# director met (view centre at arena_x) a gated boss would seal and hold
	# its own FSM; he runs RM_ENTER -> INTRO1 -> a battle hit frame while the
	# director stays WAITING, which is also what keeps the bar undrawn
	# (BossDirector.draw_hp_bar draws nothing in WAITING).
	var g2q := SaveGame.quests.duplicate()
	var gh := mk2.call() as BossGanon2
	gh.director.arena_x = 512
	gh.director.cam_x_override = 512.0
	for i in 8:
		_ganon_tick(gh, pc)
	var gh_ran: bool = gh.sub_state == BossGanon2.SS.INTRO1
	gh.sub_state = BossGanon2.SS.BATTLE
	gh.place_px(600, 296)
	gh.crystal_timer = 70
	gh.cur_hp = 8
	_ganon_tick(gh, pc)
	check(gh_ran and gh.director.st == BossDirector.St.WAITING and not gh.director.view_locked
			and gh.director.gates.is_empty() and gh.director.hpbar_timer == 0
			and gh.adv_rate == 36,
		"gn2_ NO HP bar / no frame_gate: his FSM runs with the director left WAITING (no Boss_update_start / Boss_HPBar_udp call in Ganon2_update*.gml)")
	gh.free()
	pc.pc_lock = false
	pc.hspd = 0
	SaveGame.quests = g2q
	# ---- rm_row0 + get_ground_y start-in-solid (Ganon2_init2.gml:8-12):
	# rm_row0 = 64-32 = 32 (g_Room_Start.gml:333). A solid lump on rows 20 and
	# 47-50 of the centre column 64 (rm_w_>>3): the scan starts at row
	# ((32<<3)+128)>>3 = 48 INSIDE the lump, so get_ground_y.gml latches
	# in-solid, re-latches at the air row 51 and returns on entering row 59 ->
	# GROUND_Y 59<<3 = 472, yt 472-176 = 296 (a first-solid scan from row 48
	# would return 384; one from row 16 would return 160). LEFT_WALL_XR: col 0
	# row 33 opened -> find_row_solid(0, 32, 32, 1, -1, 37): cell(32,32) is
	# air -> 32, _ROW 33; find_clm_solid(0, 0, 33, 1, -1, 5): cell(0,33) air
	# -> 0 -> XR 0<<3 = 0 (row-0-based probes would read cell(0,1) solid -> 40).
	var g2b := g2grid.duplicate()
	g2b[20 * 128 + 64] = 1
	for r in range(47, 51):
		g2b[r * 128 + 64] = 1
	g2b[33 * 128 + 0] = 0
	var q2_saved := SaveGame.quests.duplicate()
	var gnb := BossGanon2.new()
	gnb.solid = g2b
	gnb.solid_w = 128
	gnb.solid_h = 64
	gnb.set_combat("Ganon2", 1)
	gnb.place_px(1032, 296)
	GmView.room_start(1024, 512, 1)
	gnb.anchor_spawn()
	check(gnb.ground_y_gm == 472 and gnb.yt == 296 and gnb.left_wall_xr == 0,
		"gn2_ GROUND_Y from rm_row0 row 48 inside solid -> 472 (get_ground_y.gml in-solid latch) + LEFT_WALL_XR at rm_row0 = 0 (Ganon2_init2.gml:8-12)")
	gnb.free()
	SaveGame.quests = q2_saved
	# ---- GM engine RNG at the puff sites (Ganon2_update.gml:100/:104 crystal
	# spray irandom(15)/irandom(31); :167-168 body puffs irandom(ww_+_off) *
	# sign_(irandom(1))): irandom is INCLUSIVE, so irandom(3) yields all of
	# 0..3 (the old randi() % (ww_+_off) dropped the top value), and the two
	# puff functions read the shared GmEngineRng, never randi().
	# R1: was a source grep (no `randi(` in the two puff functions) -> now
	# behavioural (the inclusive ends are proven on the crystal spray itself,
	# _w5_ganon2_spray). The body puffs at
	# timer2 $21 (count 2, _off -6 -> ww_+_off = 58; :167-168) replay
	# identically for the same engine seed whatever the LFSR holds (so no
	# randi / rand() draw), and every x offset stays inside +-58.
	var g2runs: Array = []
	var g2_in := true
	for run in 2:
		GmEngineRng.set_seed(4242)
		var lb := PackedByteArray()
		lb.resize(GmRandom.SIZE)
		lb.fill(0x5A if run == 0 else 0xA5)
		GmRandom._b = lb
		var gx := mk2.call() as BossGanon2
		gx.timer = 0
		gx.timer2 = 0x21
		gx._ss_explode_body(pc)
		g2runs.append(gx._puffs.duplicate(true))
		for pf in gx._puffs:
			g2_in = g2_in and absi(int(pf[0]) - gx._cx()) <= 58
		gx.free()
	GmRandom.reset()
	check((g2runs[0] as Array).size() == 2 and g2runs[0] == g2runs[1] and g2_in,
		"gn2_ puffs read the GM engine RNG: body puffs (update:167-168) replay per engine seed, LFSR-independent, |dx| <= ww_+_off 58")

	# ---- intro chain: RM_ENTER(4) -> INTRO1($C0) -> INTRO2(dur9, 1px/4f walk)
	check(gn.sub_state == BossGanon2.SS.RM_ENTER and gn.timer == 4,
		"gn2_ boots RM_ENTER with timer 4 (init2:26)")
	_ganon_tick(gn, pc)
	check(pc.pc_lock_bits == 16777211,
		"gn2_ RM_ENTER: g.pc_lock = PC_LOCK 16777211 every frame (ALL & ~4: the PC falls in; Ganon2_update.gml:13, init1:144)")
	for i in 4:
		_ganon_tick(gn, pc)
	check(gn.sub_state == BossGanon2.SS.INTRO1 and gn.timer >= 0xC0 - 1
		and pc.pc_lock and pc.behavior == Player.Behavior.IDLE,
		"gn2_ grounded PC -> full lock + IDLE + $C0 stare-down (Ganon2_update.gml:22-26)")
	gn.timer = 1
	_ganon_tick(gn, pc)
	check(gn.sub_state == BossGanon2.SS.INTRO2 and gn.timer == 0x80,
		"gn2_ INTRO1 -> INTRO2 arms dur9 = $80 shake delay (update:42; DURATION9 init1:81)")
	gn.timer = 1
	_ganon_tick(gn, pc)                                    # drain the delay
	var x0 := gn.xl
	for i in 32:
		_ganon_tick(gn, pc)
	check(x0 - gn.xl == 8,
		"gn2_ INTRO2 walk-in: 1px left per 4 frames (update:66-68) — 8px in 32f")
	var guard := 0
	while gn.sub_state != BossGanon2.SS.BATTLE and guard < 700:
		_ganon_tick(gn, pc)
		guard += 1
	check(gn.sub_state == BossGanon2.SS.BATTLE and gn.xl == 944 and not pc.pc_lock,
		"gn2_ BATTLE at centre <= StartBattle_X (xl 944 = rm_w-80) + lock cleared (update:69-82)")
	gn.free()

	# ---- advance speed tiers + the 8f/px accumulator + wall-eating
	var ga := mk2.call() as BossGanon2
	ga.sub_state = BossGanon2.SS.BATTLE
	ga.place_px(600, 296)
	ga.crystal_timer = 70                          # off the fire cadence beats
	_ganon_tick(ga, pc)
	check(ga.adv_rate == 32,
		"gn2_ advance at hp 9 = $20 sub-px/f (update_battle:20-25: 32+40*(9-hp)/9, round+clamp)")
	ga.cur_hp = 5
	_ganon_tick(ga, pc)
	check(ga.adv_rate == 50,
		"gn2_ advance at hp 5 = 50 (round(32+40*4/9) = round(49.78))")
	ga.cur_hp = 1
	_ganon_tick(ga, pc)
	check(ga.adv_rate == 68,
		"gn2_ advance at hp 1 = 68 (round(32+40*8/9) = round(67.56); $48 cap only at hp 0)")
	ga.cur_hp = 9
	ga.adv_sub = 0
	var ax := ga.xl
	for i in 8:
		_ganon_tick(ga, pc)
	check(ax - ga.xl == 1,
		"gn2_ accumulator: hspd_sub += 32; >$FF -> &$FF + 1px left = 8 frames per px at hp 9 (update_battle:27-31)")
	# eat wall: the px step lands his LEFT EDGE inside clm 100 (GM erases the
	# cell containing xl; the xl=799 boundary frame is GM's own 1-frame
	# no-op crunch — tile_change on the already-air cell 99)
	ga.place_px(801, 296)
	ga.adv_sub = 248                               # next tick overflows
	_ganon_tick(ga, pc)
	var eaten := true
	for r in range(37, 59):
		if g2grid[r * 128 + 100] != 0:
			eaten = false
	check(ga.xl == 800 and eaten and BossDirector.shake_timer > 0,
		"gn2_ wall-eat: the px step clears every solid cell on his left edge (22 probes, (xl>>3)<<3 per hit) + shake (update_battle:33-66)")
	# NO left bound: Ganon2_update_battle.gml:5-17 steps x-1 on every
	# hspd_sub overflow while hp > 0 with no x clamp — LEFT_WALL_XR only
	# grades the crush damage (:228-247). At xl 0 the next overflow -> -1.
	var pc_keep := [pc.xl, pc.yt, Player.hp]
	ga.place_px(0, 296)
	ga.adv_sub = 248
	_ganon_tick(ga, pc)
	check(ga.xl == -1,
		"gn2_ advance has no x bound: xl 0 -> -1 past LEFT_WALL_XR (update_battle:5-17; the wall only grades crush damage :238-246)")
	pc.xl = pc_keep[0]
	pc.yt = pc_keep[1]
	pc.position = Vector2(pc.xl, pc.yt)
	Player.hp = pc_keep[2]
	ga.sub_state = BossGanon2.SS.DIALOGUE1         # park it
	ga.free()

	# ---- crystal fade cadence literals
	var gc := mk2.call() as BossGanon2
	gc.sub_state = BossGanon2.SS.BATTLE
	gc.place_px(600, 296)
	gc.crystal_fade_state = 1                      # fading in at a firing slot
	gc.crystal_position = 2
	gc.crystal_timer = 1
	gc.timer2 = 0
	_ganon_tick(gc, pc)
	check(gc.crystal_timer >= 260 and gc.crystal_timer <= 292 and gc.timer2 == 0x10,
		"gn2_ slot dwell = $FF+(irandom(2)<<4)+5 (260..292) + $10 vulnerability grace (update_battle:107-115)")
	gc.crystal_fade_state = 2                      # fade-out at the slot
	gc.crystal_timer = 1
	_ganon_tick(gc, pc)
	check(gc.crystal_position == 0 and gc.crystal_fade_state == 1
		and gc.crystal_timer >= 48 and gc.crystal_timer <= 64,
		"gn2_ slot fade-out -> home, timer $40-irandom($10) = 48..64 (update_battle:121-131)")
	check(BossGanon2.shot_cadence("rock1") == 64
		and BossGanon2.shot_cadence("energyball") == 128
		and BossGanon2.shot_cadence("flame2v1") == 128,
		"gn2_ fire cadence: 64f Rock1 class / 128f SpikeBall1+Flame2 (update_battle:157-161 isVal)")
	check(BossGanon2.shot_bytes("energyball", true) == Vector2i(0xE0, 0x20)
		and BossGanon2.shot_bytes("energyball", false) == Vector2i(0xE0, 0xE0)
		and BossGanon2.shot_bytes("flame2v1", true) == Vector2i(0xE0, 0xFC)
		and BossGanon2.shot_bytes("rock1", true) == Vector2i(0xE0, 0),
		"gn2_ slot speed bytes: SpikeBall $E0/+-$20 (HSPD1=VSPD1=$20), Flame2 $E0/$FC, Rock1 $E0/$00 (update_battle:174-198)")
	gc.free()

	# ---- crystal hurtbox + hit + latch + 9-hit death chain
	var gk := mk2.call() as BossGanon2
	gk.sub_state = BossGanon2.SS.BATTLE
	gk.place_px(600, 296)
	gk.crystal_position = 1                        # slot 1: centre (604, 328)
	gk.crystal_fade_state = 0
	gk.crystal_timer = 70
	gk.timer2 = 0
	pc.pc_lock = false
	pc.behavior = Player.Behavior.STAB_STAND
	pc.x_scale = 1
	pc.xl = 584
	pc.yt = 319
	pc.position = Vector2(pc.xl, pc.yt)
	var swb: Rect2 = pc.sword_box()
	check(swb.intersects(Rect2(604 - 2, 328 - 3, 4, 6))
		and not swb.intersects(Rect2(604 - 2, 328 - 3 - 12, 4, 6)),
		"gn2_ crystal hurtbox = 4x6 at (Crystal_X-2, Crystal_Y-3) (update_battle:225)")
	_ganon_tick(gk, pc)
	check(gk.cur_hp == 8 and gk.stun_timer == 48 - 1
		and gk.crystal_fade_state == 2 and gk.crystal_timer == 0x28
		and pc.control1_timer == 0x18 and pc.hspd == 0xFC,
		"gn2_ crystal hit: hp--, stun $30 (tail-decremented like GM update_EF11), fade DUR2 $28, control1 $18, pushback hspd $FC (update_battle:229-243)")
	gk.crystal_fade_state = 0                      # latch: same swing, no 2nd hit
	gk.crystal_timer = 70
	var relatch := gk._crystal_damage(pc)
	check(relatch == false and gk.cur_hp == 8 and gk._sword_latch,
		"gn2_ one hit per swing: cs&CS_SW1 latch holds until the overlap breaks (update_battle:227-229,272)")
	for i in 8:                                    # drive the remaining 8 hits
		gk._sword_latch = false
		gk.crystal_position = 1
		gk.crystal_fade_state = 0
		gk.timer2 = 0
		gk._crystal_damage(pc)
	check(gk.cur_hp == 0 and gk.sub_state == BossGanon2.SS.POST_BATTLE1
		and gk.timer2 == 176 and gk.stun_timer == 120,
		"gn2_ 9th hit: Defeated -> POST_BATTLE1, timer2 $50+$30+$30=176, stun 176-($50-$10)+8=120 (update_battle:246-266)")
	check(SaveGame.has_quest(BossGanon2.quest_defeated_key()),
		"gn2_ Defeated quest = _File_Quest01_Defeated__PalcH_20_PRIO02 (init2:75, written at :246)")
	check(Player.xp_pending == _xp_saved,
		"gn2_ no XP pends on the scripted death (state=0 path; the 1000 row is never paid)")
	gk.free()

	# ---- crush rule (direct _crush calls; take_damage_from raw path)
	pc.behavior = Player.Behavior.IDLE
	pc.iframes_timer = 0
	pc.stun_timer = 0
	var gr := mk2.call() as BossGanon2
	gr.sub_state = BossGanon2.SS.BATTLE
	# half damage: pinned against the mid pillar (wx 87 >= LEFT_WALL_XR 40)
	gr.place_px(96, 320)
	pc.xl = 87
	pc.yt = 400
	pc.position = Vector2(pc.xl, pc.yt)
	Player.hp = Player.HP_MAX * 2                  # headroom: pin the DELTA
	gr._crush(pc)
	check(Player.hp == Player.HP_MAX * 2 - (Player.HP_MAX >> 1),
		"gn2_ crush away from the wall = get_stat_max(_Heart)>>1 (update_battle:301-303; alt dmg skips SHIELD/RING)")
	# full damage: pinned against the true left wall (wx 15 < 40)
	pc.iframes_timer = 0
	pc.stun_timer = 0
	gr.place_px(24, 320)
	pc.xl = 15
	pc.yt = 400
	pc.position = Vector2(pc.xl, pc.yt)
	Player.hp = Player.HP_MAX * 2
	gr._crush(pc)
	check(Player.hp == Player.HP_MAX * 2 - Player.HP_MAX,
		"gn2_ crush at the left wall = FULL get_stat_max(_Heart) (update_battle:298-304)")
	# iframes gate: PC_take_damage.gml:4 exits on iframes for ALL callers
	pc.iframes_timer = 2
	pc.stun_timer = 0
	Player.hp = Player.HP_MAX
	gr._crush(pc)
	check(Player.hp == Player.HP_MAX,
		"gn2_ crush gated by iframes (PC_take_damage.gml:4 — no bypass; research-doc claim corrected)")
	pc.iframes_timer = 0
	gr.free()

	# ---- slime exit: NF_LEAVE hops right until off-view -> DONE -> state 0
	var gl := mk2.call() as BossGanon2
	gl.sub_state = BossGanon2.SS.NF_LEAVE
	gl.timer = 0
	gl.place_px(536, 368)                          # slime centre (600,456), grounded
	pc.xl = 240
	pc.yt = 464
	pc.position = Vector2(pc.xl, pc.yt)
	pc.pc_lock = true
	var guard2 := 0
	while gl.sub_state != BossGanon2.SS.DONE and guard2 < 400:
		_ganon_tick(gl, pc)
		guard2 += 1
	check(gl.sub_state == BossGanon2.SS.DONE and not pc.pc_lock,
		"gn2_ slime off-view -> pc_lock 0 + DONE (Ganon2_update.gml:432-440; rectInView vs the 480x270 view)")
	_ganon_tick(gl, pc)
	check(gl.dead,
		"gn2_ DONE -> state 0: silent despawn, no ceremony re-run (update:461-468)")
	# (gl queue_free()s itself at DONE — no manual free)

	# ---- re-entry shortcuts (init2:78-94)
	var gd := mk2.call() as BossGanon2             # QUEST_DEFEATED is set now
	check(gd.sub_state == BossGanon2.SS.DONE and gd.xl < 0,
		"gn2_ Defeated re-entry: parked off-room (set_xy(-(ww<<1), rm_h+hh)) + DONE (init2:78-84)")
	gd.free()
	SaveGame.quests.erase(BossGanon2.quest_defeated_key())
	var gf := mk2.call() as BossGanon2             # QUEST_FOUGHT survives
	check(gf.sub_state == BossGanon2.SS.RM_ENTER and gf.xl == 944 and gf.dur9 == 0x10,
		"gn2_ refought re-entry: starts at StartBattle_X with DURATION9 min($10,$80>>3)=$10 (init2:87-94)")
	gf.free()

	# ---- projectile kinds (SpikeBall1 ver 2 / Flame2 ver 1 / Rock1)
	var pgrid := PackedInt32Array()
	pgrid.resize(64 * 64)
	for r in 64:
		pgrid[r * 64 + 4] = 1                      # solid column at clm 4
	for c in 64:
		pgrid[20 * 64 + c] = 1                     # floor row 20 (y 160)
	var eb := Projectile.make("energyball", 36, 100, -1, 512)
	eb.solid = pgrid
	eb.solid_w = 64
	eb.solid_h = 64
	eb.hspd = 0xE0
	eb.vspd = 0x20
	check(eb.life == 0x140,
		"gn2_ SpikeBall1 life timer $140 (SpikeBall1_init_1.gml:36)")
	eb.tick(null)                                  # x probe (36+4-4, 104) = clm 4 solid
	check(eb.hspd == 0x20 and eb._counter == 1,
		"gn2_ energyball bounce: byte_negate($E0)=$20 + collided_solid_counter++ (SpikeBall1_update.gml:10-36)")
	eb._counter = 9
	eb.hspd = 0xE0
	eb.xl = 36
	eb.tick(null)
	check(eb._disint > 0,
		"gn2_ energyball explodes at $A bounces into the disintegrate flash (SpikeBall1_update.gml:29 seed 242)")
	var fl := Projectile.make("flame2v1", 240, 148, -1, 512)
	fl.solid = pgrid
	fl.solid_w = 64
	fl.solid_h = 64
	fl.hspd = 0xE0
	fl.vspd = 0xFC
	check(fl.vspd_adj == 1,
		"gn2_ Flame2 vspd_adj 1 (init_Flame2.gml:17)")
	fl.tick(null)                                  # centre-bottom probe hits the floor
	check(fl._landed and ((fl.hspd == 0 and fl._counter == 0x30)
			or (Projectile.abs8b(fl.hspd) == 0x10 and fl._counter == 0xFF)),
		"gn2_ Flame2 lands: 25% slide (hspd +-$10, $FF frames) else parked $30 frames (update_Flame2.gml:77-98)")
	fl.free()
	var rk := Projectile.make("rock1", 100, 100, -1, 512)
	check(rk.vspd == 0 and rk.vspd_adj == 0 and rk.life == 0,
		"gn2_ Rock1 = bare straight shot, no arc (update_Rock1.gml + init_Rock1)")
	rk.free()

	# ---- contact tier row (documented runtime-unused: crush passes alt dmg)
	check(CombatData.enemy_damage(8, 1) == 240,
		"gn2_ dg_enemy_damage row 8 = $F0 at lif 1 (data_stat_damage.gml atk-8 block; Ganon2 atk 8)")

	# restore statics
	Player.hp = _hp_saved
	Player.xp_pending = _xp_saved
	pc.pc_lock = false
	pc.iframes_timer = 0
	pc.stun_timer = 0
	pc.free()
	for k in [BossGanon2.quest_defeated_key(), BossGanon2.quest_fought_key(),
			BossGanon2.QUEST_REACHED, BossGanon2.QUEST_PHASE02]:
		SaveGame.quests.erase(k)
	GameObj.gcounter1 = gc_was


## B3 boss DRAW-model sweep: layer offsets/origins pinned from the GML draw
## chains (never from port output). Shared plumbing: update_EF11 -> GO_udp_1
## sets xScale = facing_dir before every boss udp; update_draw_xy makes
## drawX/drawY = (x, y) = the placement-sprite centre (DRAW_*/draw_* all 0 for
## these bosses); draw_sprite_ places each layer sprite's OWN origin at the
## given point and mirrors about it iff xscale == -1.
func _b3_draw_checks() -> void:
	print("== B3: boss draw-model sweep (layer offsets/origins) ==")

	# --- Helmethead: head layer offsets (Helmethead_udp.gml:15-23) ------------
	# Head_yoff = -19 + min(Head_spawn_timer, 16): resting (timer 0) = -19; a
	# fresh pop (timer = Head_DURATION2 = 32, update:74) sits at -3 and rises.
	# Head_xoff = -Head_xscale only for sprite 313 = head_4 (udp:15-18).
	# Composed head origin = (x + Head_xoff, y + Head_yoff) with (x, y) =
	# (xl+8, yt+16) (placement 309 spr_Helmethead_body_1 16x32, origin 8,16).
	var hm := BossHelmethead.new()
	hm.place_px(100, 100)
	var hm_pc := Player.new()
	hm_pc.xl = 200
	hm._pc = hm_pc
	hm.udp()
	check(hm.head_draw_off() == Vector2i(0, -19),
		"b3_ helmethead head_1 resting off (0,-19) = -19 + min(0,16) (udp:15-23)")
	check(Vector2i(hm.xl + 8, hm.yt + 16) + hm.head_draw_off() == Vector2i(108, 97),
		"b3_ helmethead composed head origin (108,97) = (xl+8, yt+16-19)")
	hm.heads_popped = 2                        # HEAD_ORDER[2] = head_4 (313)
	hm.head_spawn_timer = 32                   # fresh pop: DURATION2 (update:74)
	hm.udp()
	check(hm.head_draw_off() == Vector2i(-1, -3),
		"b3_ helmethead head_4 pop off (-1,-3): xoff -Head_xscale, yoff -19+16")
	hm_pc.xl = 0
	hm.udp()
	check(hm.head_draw_off() == Vector2i(1, -3),
		"b3_ helmethead head_4 xoff flips with Head_xscale (udp:15-18)")
	hm.free()

	# --- Rebonack: XOFF_DATA turn table (RebonackA_init2.gml:35, udp:2-15) ----
	# "00FEFCFAF8FAFCFE0002040608060402" idx = Turn_timer>>2; GML truthiness
	# (-1 falsy): front takes the +8 half when facing LEFT, back when RIGHT.
	# Rider bobs (g.counter1 & 16) >> 4 (udp:32) at (drawX + Back_xoff).
	var rb := BossRebonack.new()
	rb.place_px(100, 100)
	rb.turn_timer = 16                          # the post-flip half peak
	rb.facing = 1
	check(rb.front_xoff() == -8 and rb.back_xoff() == 8,
		"b3_ rebonack turn peak facing +1: front $F8=-8 (idx 4), back +8 (idx 12)")
	rb.facing = -1
	check(rb.front_xoff() == 8 and rb.back_xoff() == -8,
		"b3_ rebonack turn peak facing -1: halves swap (GML !facing_dir, -1 falsy)")
	rb.turn_timer = 0
	var rb_gc := GameObj.gcounter1
	GameObj.gcounter1 = 16                      # Rider_yoff reads g.counter1 (udp:32)
	check(rb.front_xoff() == 0 and rb.back_xoff() == 0 and rb.rider_yoff() == 1,
		"b3_ rebonack idle: xoffs 0 (idx 0/8 both read 00), rider bob (16&16)>>4 = 1")
	rb.facing = 1
	rb.turn_timer = 16
	check(Vector2i(rb.xl + 16 + rb.back_xoff(), rb.yt + 16 + rb.rider_yoff()) == Vector2i(124, 117),
		"b3_ rebonack composed rider origin (124,117) = (xl+16+8, yt+16+1) "
		+ "(placement 539 32x32 origin 16,16; RebonackA_draw.gml:30)")
	GameObj.gcounter1 = rb_gc
	rb.free()

	# --- Rebonack dismounted knight: a Boss-chain death, not the 37f poof (L1.1)
	# RebonackB (obj 30) chain Rebonack01B -> Boss (obj 25): killed, it runs the
	# boss ceremony (Boss_update_5 EXPLODE_DELAY1=127 strobe -> Boss_update_end ->
	# state_EXPLODE 255f shower -> state_DROP). DROP_ID=0 (GObjData:840): no item;
	# the horse pays the XP (dl_XP_DEFAULT[25]=300, +1 quirk = 301, state_DROP_step
	# :15). The shared EnemyWalker.tick() calls death_tick() (virtual), which the
	# host reroutes to boss_death_tick().
	var rk := RebonackKnight.make_knight()
	check(rk.is_boss and rk.irkn_brain,
		"rk_ knight is a Boss (obj 30 -> Boss 25) wrapping the IrKn brain")
	check(not rk.death_tick(),
		"rk_ death_tick = boss_death_tick, idle while alive (NORMAL, hp > 0)")
	rk.cur_hp = 0                                   # the killing blow
	var rk_dying := rk.death_tick()                 # boss_death_tick arms the ceremony
	check(rk_dying and rk.dstate == GameObj.DState.EXPLODE
			and rk._boss_dying == GameObj.BOSS_DEATH_DELAY - 1,
		"rk_ death runs the 127f strobe (EXPLODE_DELAY1=127), not the 37f enemy poof")
	rk.free()

	# Integration: the knight's boss chain-kill (boss_death_tick phase 2 =
	# Boss_update_end) die_starts every live NON-boss "enemies" gob. The horse
	# (BossRebonack) is in "enemies"; is_boss=true (GM: RebonackA obj 29 -> Boss
	# 25) guards it so it survives the knight's death to mirror + open the gate.
	# Without the guard the horse would poof mid-fight.
	var rk_grid := PackedInt32Array()
	rk_grid.resize(48 * 48)
	var rk_host := Node2D.new()
	get_root().add_child(rk_host)
	var horse := BossRebonack.new()
	horse.solid = rk_grid
	horse.solid_w = 48
	horse.solid_h = 48
	rk_host.add_child(horse)
	horse.add_to_group("enemies")
	horse.add_to_group("boss")
	horse.place_px(200, 200)
	horse._dismount()                               # spawns the boss knight into rk_host
	var knight := horse._knuckle
	check(knight != null and knight.is_boss and knight.is_in_group("enemies"),
		"rk_ dismount spawns a Boss knight into the enemies group")
	knight.cur_hp = 0                               # the killing blow -> boss ceremony
	for i in 130:                                   # past the 127f strobe -> chain-kill fires
		if is_instance_valid(knight):
			knight.tick(null)
	check(is_instance_valid(horse) and horse.dstate == GameObj.DState.NORMAL,
		"rk_ horse SURVIVES the knight's chain-kill (is_boss guard, Boss_update_end)")
	rk_host.free()

	# --- Gooma: flail tables (Gooma_udp.gml:39-85) ---------------------------
	# DRAWBACK orbit idx = (timer>>1)&7, ^7 when facing RIGHT (`if (facing_dir)`
	# truthiness); x "04FCF8FC040C100C" / y "080C141C201C140C"; ball at
	# (xl + xoff + 8, yt + yoff + 9 - 1) (udp:80-85).
	var gmv_keep := [GmView.xl, GmView.w, GameObj.gcounter1]
	GmView.xl = 0
	GmView.w = 480
	var gm := BossGooma.new()
	gm.place_px(100, 100)
	var ball := func() -> Vector2i: return Vector2i(gm.xl + gm.blade.x + 8, gm.yt + gm.blade.y - 1)
	gm.state = 1                                # DRAWBACK
	gm.timer = 4
	gm.facing = -1
	GameObj.gcounter1 = 8
	gm.udp()
	check(ball.call() == Vector2i(100, 128) and gm._pose[0] == "1b" and gm._pose[2] and not gm._pose[3],
		"b3_ gooma DRAWBACK ball (100,128): idx 2 -> ($F8=-8, $14=20) -> (xl+0, yt+28); body 324 on counter1&8")
	gm.facing = 1
	GameObj.gcounter1 = 0
	gm.udp()
	check(ball.call() == Vector2i(120, 136) and gm._pose[0] == "1a",
		"b3_ gooma DRAWBACK facing right mirrors idx 2^7=5 -> ($0C=12, $1C=28); body 323 off-beat")
	# SWING lash idx = (counter1>>1)&7; right row "24282C3034382C20", left row
	# "E4E0DCD8D4D0DCE8" (udp:55-67); yoff 18 (+9) (udp:67,80-82); the chain
	# anchors ball_x + (-24 right / +16 left) + ((counter1 & 1) << 3) + 4
	# (udp:68-75).
	gm.state = 2                                # SWING
	GameObj.gcounter1 = 2
	gm.udp()
	check(ball.call() == Vector2i(148, 126) and gm.xl + int(gm._pose[4]) == 120 and gm._pose[3] and gm._pose[0] == "3a",
		"b3_ gooma SWING ball (148,126): idx 1 -> $28=40; chain x 120 = xl+40-24+0+4; body 327")
	gm.facing = -1
	gm.udp()
	check(ball.call() == Vector2i(76, 126) and gm.xl + int(gm._pose[4]) == 88,
		"b3_ gooma SWING left row: $E0=-32 -> ball (76,126), chain 88 = xl-32+16+4")
	# udp:56 wINwAll(x - ww_ - 8, ww + 8, view): at the screen's edge the ball is gone and
	# its box only sinks, 9 px a call (:80-82)
	GmView.xl = 93
	gm.udp()
	check(not gm._pose[2] and not gm._pose[3] and gm.blade == Vector2i(-32, 36),
		"b3_ gooma SWING at the view edge: no ball, no chain, box y 27 + 9")
	GmView.xl = 0
	gm.state = 0
	gm.hspd = 8
	gm.counter = 3
	gm.udp()
	check(gm._pose[0] == "2b", "b3_ gooma stride 326 (2b) on counter &7 in 3..5 (udp:5-8)")
	gm.free()
	GmView.xl = int(gmv_keep[0])
	GmView.w = int(gmv_keep[1])
	GameObj.gcounter1 = int(gmv_keep[2])

	# --- Barba: segment wiggle + head pose (Barba_udp.gml:2-30) ---------------
	# per segment: _val = ((counter1>>3)&7)+i; odd -> +-1, even -> 0/+-2; the
	# sign is -sign_(_val & 4) with sign_(0) = -1 (bit-2 clear = POSITIVE).
	var bb := BossBarba.new()
	var bb_c1 := GameObj.gcounter1
	GameObj.gcounter1 = 0
	var wave: Array[int] = []
	for i in 8:
		wave.append(bb.seg_xoff(i))
	check(wave == ([0, 1, 2, 1, 0, -1, -2, -1] as Array[int]),
		"b3_ barba wiggle at counter1 0: [0,1,2,1,0,-1,-2,-1] (udp:17-30)")
	GameObj.gcounter1 = 8
	check(bb.seg_xoff(0) == 1 and bb.seg_xoff(3) == 0 and bb.seg_xoff(7) == 0,
		"b3_ barba wiggle phase marches every 8 frames ((counter1>>3)&7 + i)")
	# head roars only in the ATTACK window ((timer-48)&255) < 48, alternating
	# 330 (1b) on timer bit 4 set / 331 (1c) clear (udp:2-15)
	bb.state = 2                                # ATTACK
	bb.timer = 60
	var roar_half := bb.head_key() == "head_half"
	bb.timer = 70
	var roar_full := bb.head_key() == "head_full"
	bb.timer = 100
	var closed := bb.head_key() == "head"
	check(roar_half and roar_full and closed,
		"b3_ barba head pose: t60 -> 330 (1b), t70 -> 331 (1c), t100 -> 329 closed")
	bb.pit_x = 200
	bb.lava_y = 160
	bb.y = 88
	GameObj.gcounter1 = 0
	check(bb.head_origin() == Vector2(200, 88),
		"b3_ barba composed head origin (200,88) = (x + dl_xoff[0], y) "
		+ "(head 329 48x16 origin 24,8; Barba_draw.gml:12)")
	bb.free()
	GameObj.gcounter1 = bb_c1

	# --- Thunderbird: wing flap offsets + face blink (Thunderbird_udp.gml) ----
	# Wings_yoff = ((counter1 & 6) >> 1) + 12 (udp:18-19); wings 337 at +yoff,
	# 338 at +(yoff << 1) (draw:6-7); face 335 while !(counter1 & 24) else 336
	# once wounded (udp:3-11).
	var tb := BossThunderbird.new()
	var b3_gc := GameObj.gcounter1
	GameObj.gcounter1 = 0
	var w0 := tb.wings_yoff()
	GameObj.gcounter1 = 6
	check(w0 == 12 and tb.wings_yoff() == 15,
		"b3_ thunderbird Wings_yoff 12..15: counter1 0 -> 12, 6 -> 15 (udp:18-19)")
	GameObj.gcounter1 = 0
	var fa := tb.face_key() == "face_a"
	GameObj.gcounter1 = 8
	var fb := tb.face_key() == "face_b"
	GameObj.gcounter1 = 32
	check(fa and fb and tb.face_key() == "face_a",
		"b3_ thunderbird face blink: 0 -> 335, 8 -> 336, 32 -> 335 (!(counter1 & 24))")
	GameObj.gcounter1 = b3_gc
	tb.free()

	# --- Carock: udp pose/xScale ladder (Carock_udp.gml:2-72) -----------------
	# GO_udp_1 xScale = facing_dir until an ATK_2A cue overrides it; with
	# arena_w 448: CUE2 = 152 - (448 div 32)*8 = 40, span3 = (152-40) div 3 = 37
	# (Carock_init2.gml:61-62).
	var ck := BossCarock.new()
	ck.configure_ver(2)
	ck.facing_dir = 1
	ck._atk2_dir = -1
	ck._atk2_cue2 = 40
	ck.sub_state = BossCarock.SS.ATK_2A
	ck.sub_state_timer = 200
	var p200: Array = ck._select_pose()
	ck.sub_state_timer = 160
	var p160: Array = ck._select_pose()
	ck.sub_state_timer = 100
	var p100: Array = ck._select_pose()
	ck.sub_state_timer = 60
	var p60: Array = ck._select_pose()
	ck.sub_state_timer = 30
	var p30: Array = ck._select_pose()
	check(p200[0] == BossCarock._tex.get("attack") and p200[1] == 1,
		"b3_ carock 2A t200: base ATTACK sprite, xScale = facing_dir (udp:7-9 + GO_udp_1)")
	check(p160[0] == BossCarock._tex.get("idle") and p160[1] == -1,
		"b3_ carock 2A t160 < CUE1+24: 318 idle, xScale = Attack2_dir (udp:13-17)")
	check(p100[0] == BossCarock._tex.get("fwd") and p100[1] == 1,
		"b3_ carock 2A t100 < CUE1-span3(115): 321 FORWARD, xScale = 1 (udp:23-27)")
	check(p60[0] == BossCarock._tex.get("attack") and p60[1] == 1,
		"b3_ carock 2A t60 < CUE2+span3(77): 319 attack, xScale = -Attack2_dir (udp:28-32)")
	check(p30[0] == BossCarock._tex.get("idle") and p30[1] == 1,
		"b3_ carock 2A t30 < CUE2: 318 idle, xScale = -Attack2_dir (udp:33-37)")
	ck.sub_state = BossCarock.SS.ATK_3A
	var p3a: Array = ck._select_pose()
	check(p3a[0] == BossCarock._tex.get("fwd") and p3a[1] == 1,
		"b3_ carock ATK_3A: always FORWARD at xScale 1 (udp:53-58)")
	ck.free()

	# --- ShadowLonk: the mirror-duel draw is the PC's own composite -----------
	# ShadowBoss_draw.gml is one call: draw_pc_skin(drawX, drawY, xScale,
	# yScale, behavior_at_udp, 0, 1, 1, palidx): the chosen skin's sheet
	# (PCSkins.texture()) with the Player's dst/rows.
	var sl := BossShadowLonk.new()
	var skin_keep := PCSkins.current
	var sheets := []
	for i in [0, 4]:
		PCSkins.current = i
		sheets.append(sl.sheet().resource_path.get_file())
	PCSkins.current = skin_keep
	check(sheets == ["skin_00.png", "skin_04.png"],
		"b3_ shadowlonk wears the skin Link wears (got %s)" % str(sheets))
	# build_pal.gml:77-106: a Y M K C of -2 = the W R B G of the same palette
	# in his palace room PI_MOB_RED = PAL_MOB_RED2, C_WHT1 C_RED3 C_ORG4 C_BLK1, and the blue
	# one PAL_MOB_BLU2 (p_Room_Start.gml:143, p_init.gml:769-771, 791)
	var rm_keep := Palette.room_mob
	Palette.set_room_mob(Palette.mob_set_for("_PalcG_36", "PalcG", true))
	var worn := func() -> Array:
		sl._udp_palette()
		var to: PackedColorArray = sl.material.get_shader_parameter("c_to")
		var out := []
		for c in to:
			out.append("#" + c.to_html(false).to_upper())
		return out
	var red := ["#FCFCFC", "#D82800", "#7C0800", "#010101"]
	var blu := ["#FCFCFC", "#3CBCFC", "#0000A8", "#010101"]
	sl.set_combat("ShadowLonk01", 1)              # his data row says PUR, init2:3 RED
	check(worn.call() == red + red, "bs4_ Shadow Link wears the room's PI_MOB_RED (got %s)" % str(worn.call()))
	sl.stun_t = 2
	check(worn.call() == blu + blu,
		"b3_ shadowlonk's blue strobe: Y M K C = W R B G (got %s)" % str(worn.call()))
	sl.stun_t = 4
	check(worn.call() == red + red, "bs4_ and his own between the blue frames")
	sl.stun_t = 0
	Palette.set_room_mob(rm_keep)
	check(sl.cur_hp == 8,
		"sl_ 8-hit duel: hp = dl_HP_DEFAULT[6] = 8 (ShadowBoss_init2:13-14)")
	sl.free()

	# --- ShadowLonk duel-path gravity: terminal fall = TERMINAL_VELOCITY 4 (L1.2)
	# ShadowBoss_init2.gml:24-25 GRAV_ADD=60 / TERMINAL_VELOCITY=4; ShadowBoss_
	# update_1.gml:21 runs updateY2(GRAV_ADD, TERMINAL_VELOCITY) in EVERY path
	# (stun :38 + duel :128). Airborne, the whole-px fall
	# (Motion44.step_y_whole) settles at terminal 4 px/f -- not 5, the old
	# (72, 5) typo. player = null exercises the pure gravity path.
	# W5: GROUND_Y = get_ground_y(arena_x, rm_h - 24, 1, spawn_yt + hh)
	# (ShadowBoss_init2.gml:4-5) falls back to his own feet in a room without
	# a floor, so the room now has one on row 47 (y 376; 24 frames fall < 96
	# px from yt 40), and the view holds him (no edge hop, update_1.gml:2-15).
	var slgrid := PackedInt32Array()
	slgrid.resize(48 * 48)
	for c in 48:
		slgrid[47 * 48 + c] = 1
	var slg_view := GmView.xl
	GmView.xl = 0
	var slg := BossShadowLonk.new()
	slg.solid = slgrid
	slg.solid_w = 48
	slg.solid_h = 48
	slg.place_px(160, 40)                           # airborne, high in the room
	slg.director.st = BossDirector.St.DUEL          # frame_gate -> DUEL (ticks the body)
	for i in 24:
		slg.tick(null)                              # duel path: update_y2(60, 4) each frame
	GmView.xl = slg_view
	check(slg.vspd == 4,
		"sl_ duel gravity terminal fall = TERMINAL_VELOCITY 4 (ShadowBoss_init2:25), not 5")
	slg.free()


## W7 Ganon endgame Phases 4+5: Ganon3 the slime+skull final battle
## (boss_ganon3.gd) + the room-21 cameo + the GameEnd handoff. Every literal
## GML-derived (Ganon3_init1/init2/update/update_battle + subsystems;
## ZALiA-src line numbers, re-verified against extracted/code):
##  - hp 24 = dl_HP_DEFAULT[$0D] (init2:115-116); rounds 3 x [skull 8, slime
##    6+2=8] (init2:120-135; 24 div 3 = 8, mod 0)
##  - INTRO1 arm |pc.x-x| < $13<<3 = 152 (update:169); door 2x2 blocks every
##    16f, COUNT = (GROUND_Y-Door_yt)>>4 (update:186-214, init2:165-170)
##  - skull launch by round: r1 $30 (SPEED4 = SPEED2-$10), r2/3 $40 (SPEED2)
##    (update_battle:170-191); MERGE2 vertical cap $70 (SPEED3, :489)
##  - timeouts $180/$300 = $40*6 / $40*$C (init1:118-119)
##  - refill penalty: pool = max(cur, default>>1), slime halved, hp = sum of
##    remaining pools (update_battle:609-618)
##  - THUNDER freeze $100 (init1:208 + update_battle:45-48); ENIGMA tokens
##    6+irandom(4), timer $40, one Bot per 16f beat -> the timer parks at 0
##    with tokens left = exactly 4 per cast (SlimeSpawn_update, verbatim)
##  - fire: burn $40, window [$C, $40-$C]=[12,52], corners 0/5 never flammable
##    (init1:229-240); ignition stride Slime_CLMS = (Slime_W_<<1)<<3 = 384
##    (init1:269 — row>0 is ds_grid OOB, row-0-only); spread target CLOBBERED
##    to cell 23 (Fire_update:87-88); coverage>=6 forced emerge (:46-67) is
##    UNREACHABLE via ignition (flammable universe = {1,2,3,4,23} = 5 cells)
##  - ProjRain: 16 slots, 16f cadence, dx -(1|2), dy 1+irandom(1), damage $C
##    ALT, splash $E, pop -2 (ProjRain_update:107-130, _1a:27-34); armed
##    $100+$20 / cooldown $200+$20 after the 33f cast flash (update_battle:
##    877-896)
##  - A2 hspd tiers $30/$40/$50/$60 by bands ww_+pc.ww_/+$28/+$60, vspd
##    -($30|$40), apex Flame2 vspd $10 (update_battle:738-799)
##  - A4 launch $60 toward centre, bounce -/+$18 & -$18, clamp pad hh_-3=13
##    (update_battle:1057-1090)
##  - DECIDE choice sets {2,3,4} / {2,4} on cooldown; Attack1 NEVER chosen
##    (update_battle:1156-1181); ProjRainCast_count += is unreachable (:1183)
##  - victory: EXPLODE Explosion_timer $A0, sound cue timer1 = ($A0-$78)+1 =
##    41, flicker cues $60/$48/$30 (init1:369-389, udp:8-25); fanfare failsafe
##    = round(len*60)+8 (init1:194-197); EXIT_RM mid door (exitNum&$F0) ==
##    EXIT_DIR_MID = $00 (g_Create:2277) -> goto _WestA_3B00 (rm_data_init_
##    West_A:1196,1214 — the dm_rm GameEnd1B indirection), game_end_state = 1
func _ganon3_w7_checks() -> void:
	var gc_was := GameObj.gcounter1
	GameObj.gcounter1 = 0
	print("== GN3 (W7): Ganon3 slime+skull — rounds, spells, fire, rain, handoff ==")
	# synthetic 64x64 (512px) room: floor row 56 (GROUND_Y 448), walls at cols
	# 4 and 59 with a doorway gap (lintel row 49) on the left wall
	var g3grid := PackedInt32Array()
	g3grid.resize(64 * 64)
	for c in 64:
		for r in range(56, 64):
			g3grid[r * 64 + c] = 1                     # floor
	for r in 64:
		if r <= 49 or r >= 56:
			g3grid[r * 64 + 4] = 1                     # left wall + doorway gap
		g3grid[r * 64 + 59] = 1                        # right wall
	var hp_save := Player.hp
	Player.spell_history.clear()
	var mk3 := func() -> BossGanon3:
		var b := BossGanon3.new()
		b.solid = g3grid
		b.solid_w = 64
		b.solid_h = 64
		b.set_combat("Ganon3", 1)
		b.place_px(312, 448)                           # data row (PalcH_255)
		b.director.arena_x = 256                       # _Arena_x100
		# the room's GM view (find_rc_solid clips to the cam grid): 512x512,
		# _View_Data 1 = bottom-page-locked (scene_view.json PalcH_255)
		GmView.room_start(512, 512, 1)
		return b
	for q in [BossGanon3.QUEST_PHASE02, BossGanon3.quest_defeated_key(),
			BossGanon3.QUEST_REACHED]:
		SaveGame.quests.erase(q)

	# ---- anchor + vitals + arena + door geometry
	var g := mk3.call() as BossGanon3
	g.anchor_spawn(0)
	check(g.max_hp == 24 and g.cur_hp == 24 and g.attack_level == 10,
		"gn3_ hp 24 (dl_HP_DEFAULT[$0D], init2:115-116) + atk 10 (data_go_prop2)")
	check(g.yt == 448 - 32 and g.xl == 312,
		"gn3_ anchor: data x KEPT, feet at GROUND_Y (init2:62 set_xy(x, GROUND_Y-hh_))")
	check(g.arena_xl == 40 and g.arena_xr == 472 and g.arena_x == 256,
		"gn3_ arena: find_clm_solid(1, rm_w_>>3=32, rm_row0+4=36, -1/+1) -> walls cols 4/59 -> xl (4+1)<<3=40, xr 59<<3=472 (init2:8-11; rm_row0 = 64-32, g_Room_Start.gml:333) + _Arena_x100")
	check(g.skull_def == [8, 8, 8] and g.slime_cur == [8, 8, 8] and g.slime_def == [6, 6, 6],
		"gn3_ rounds grid: 3 x [skull 8 = 24 div 3, slime current 8 = 6+2] (init2:120-135)")
	check(g.door_xl == 40 - 0x10 and g.door_yt == 400 and g.door_count_max == 3,
		"gn3_ door: lintel scan up -> Door_yt 400, COUNT = (448-400)>>4 = 3 (init2:165-170)")
	check(g.sub_state == BossGanon3.SS.INTRO1 and SaveGame.has_quest(BossGanon3.QUEST_PHASE02),
		"gn3_ battle room boots INTRO1 + sets the Phase02 flag (init2:105-107)")
	check(SaveGame.has_quest(BossGanon3.QUEST_REACHED),
		"gn3_ _Has_Reached_Ganon3 set at init (init1:428)")
	check(not g.director.gates_enabled and not g.director.view_locked,
		"gn3_ NO gates, NO camera pin (Boss_init_2 excludes ancestor obj 36)")
	check(BossGanon3.A1_TIMEOUT1 == 0x180 and BossGanon3.A1_TIMEOUT2 == 0x300
			and BossGanon3.SKULL_SPEED3 == 0x70 and BossGanon3.SKULL_SPEED4 == 0x30,
		"gn3_ literals: timeouts $180/$300 (init1:118-119), skull SPEED3 $70 / SPEED4 $30")
	# ---- rm_row0 + get_ground_y start-in-solid (Ganon3_init2.gml:2, :8-11):
	# rm_row0 = 64-32 = 32. Junk walls at cols 20/40 on rows 0-8 (only a
	# row-4 scan would hit them) and a lump on rows 47-50 of centre col 32:
	# GROUND_Y starts at row ((32<<3)+128)>>3 = 48 inside the lump ->
	# in-solid latch, re-latch at air row 51, return on entering row 56 ->
	# 448; walls scanned at row 36 -> cols 4/59 -> xl 40, xr 472.
	var g3b := g3grid.duplicate()
	for r in 9:
		g3b[r * 64 + 20] = 1
		g3b[r * 64 + 40] = 1
	for r in range(47, 51):
		g3b[r * 64 + 32] = 1
	var q3_saved := SaveGame.quests.duplicate()
	var gb3 := mk3.call() as BossGanon3
	gb3.solid = g3b
	gb3.anchor_spawn(0)
	check(gb3.ground_y_gm == 448 and gb3.arena_xl == 40 and gb3.arena_xr == 472,
		"gn3_ GROUND_Y from rm_row0 row 48 inside solid -> 448 + arena walls at rm_row0+4 = 36 -> 40/472 (Ganon3_init2.gml:2,8-11; get_ground_y.gml)")
	gb3.free()
	SaveGame.quests = q3_saved
	# ---- GM engine RNG in BattleState_Attack1 (Ganon3_update_battle.gml:206
	# sign_(irandom(1)), :215-217 Flame2 hspd/vspd irandom(1)<<3, :254/:257
	# rebound sign_(irandom(1)), :267-280 !irandom(3) + choose(SPEED4,
	# SPEED2), :334 RoarCooldown irandom(4)<<6): no randi() left in it.
	# R1: was a source grep -> now behavioural. A round-3 Flame2 lob
	# (:267-291) with the skull at arena_x: dir = sign_(irandom(1)) (:206),
	# hspd = (16 + (irandom(1) << 3)) * dir, vspd = 224 + (irandom(1) << 3)
	# (:215-217). Same engine seed -> same shot whatever the LFSR holds; the
	# values lie in those sets.
	var fh := FlameHost.new()
	get_root().add_child(fh)
	var g3runs: Array = []
	for run in 2:
		GmEngineRng.set_seed(777)
		var lb3 := PackedByteArray()
		lb3.resize(GmRandom.SIZE)
		lb3.fill(0x33 if run == 0 else 0xCC)
		GmRandom._b = lb3
		var ga := mk3.call() as BossGanon3
		fh.add_child(ga)
		ga.anchor_spawn(0)
		ga.timer = 0
		ga.stun_movement = 0
		ga.attack_round = 3
		ga.skull_hspd = 0
		ga.skull_vspd = 0
		GameObj.gcounter1 = 0
		ga.skull_x = ga.arena_x
		ga.skull_y = 400
		fh.made.clear()
		var gpl := Player.new()
		gpl.xl = 100
		gpl.yt = 400
		ga._bs_attack1(gpl)
		var shot_v: Array = []
		for pr in fh.made:
			shot_v.append([(pr as Projectile).hspd, (pr as Projectile).vspd])
			(pr as Projectile).free()
		g3runs.append(shot_v)
		ga.free()
		gpl.free()
	fh.free()
	GmRandom.reset()
	var g3_ok: bool = (g3runs[0] as Array).size() == 1 and g3runs[0] == g3runs[1]
	if g3_ok:
		var hv: Array = g3runs[0][0]
		g3_ok = int(hv[0]) in [16, 24, 240, 232] and int(hv[1]) in [224, 232]
	check(g3_ok,
		"gn3_ _bs_attack1 Flame2 lob reads the GM engine RNG: dir/hspd/vspd irandom(1) sets (update_battle:206,215-217), engine-seed replay, LFSR-independent (got %s)" % str(g3runs))

	# ---- INTRO arm + door cadence + music/bar arm
	var pl3 := Player.new()
	pl3.solid = g3grid
	pl3.solid_w = 64
	pl3.solid_h = 64
	pl3.place_at(10, 54)                               # x 80: |80+8 - 336| = 248
	Player.hp = Player.HP_MAX
	pl3.iframes_timer = 0
	g.timer = 0
	_ganon_tick(g, pl3)
	check(g.sub_state == BossGanon3.SS.INTRO1 and not pl3.pc_lock,
		"gn3_ INTRO1 holds while |pc.x - x| >= 152 (update:169)")
	pl3.xl = g._cx() - 140                             # inside the arm radius
	pl3.position = Vector2(pl3.xl, pl3.yt)
	_ganon_tick(g, pl3)
	check(g.sub_state == BossGanon3.SS.INTRO2 and pl3.pc_lock,
		"gn3_ INTRO1 arms at < 152 -> pc_lock + INTRO2 (update:169-175)")
	var placed_frames: Array[int] = []
	var f3 := 0
	while g.sub_state == BossGanon3.SS.INTRO2 and f3 < 200:
		var before := g.door_count
		_ganon_tick(g, pl3)
		f3 += 1
		if g.door_count > before:
			placed_frames.append(f3)
	check(g.door_count == 3 and placed_frames.size() == 3
			and (placed_frames[1] - placed_frames[0]) == 16
			and (placed_frames[2] - placed_frames[1]) == 16,
		"gn3_ INTRO2: 3 door blocks on the 16f counter beat (update:189-207)")
	check(g3grid[(400 >> 3) * 64 + 3] == 1 and g3grid[(400 >> 3) * 64 + 4] == 1,
		"gn3_ door blocks are SOLID 2x2 writes at Door_xl (tile_change_1a, TID_SOLID1)")
	check(g.timer == 0x10 or g.sub_state != BossGanon3.SS.INTRO2,
		"gn3_ INTRO2 -> INTRO3 arms timer $10 (update:211)")
	for i in 0x20:
		if g.sub_state == BossGanon3.SS.BATTLE:
			break                                      # stop on the FIRST battle
		_ganon_tick(g, pl3)                                    # frame (DECIDE not yet run)
	check(g.sub_state == BossGanon3.SS.BATTLE and g.battle_state == BossGanon3.BS.DECIDE
			and not pl3.pc_lock and g.director.st == BossDirector.St.DUEL,
		"gn3_ INTRO3: unlock + battle music + DECIDE -> BATTLE (update:224-235)")
	check(g.hp_bar_active(),
		"gn3_ HP bar POSITIVE: Ganon3 is the only Ganon that runs Boss_HPBar_udp "
		+ "(update_battle:14; Ganon1/2's calls are commented out)")

	# ---- DECIDE never picks Attack1; cooldown restricts to {2,4}
	var seen_cd := {}
	var seen_free := {}
	for i in 60:
		g.battle_state = BossGanon3.BS.DECIDE
		g.attack_id = 2
		g.timer = 0
		g.rain_cooldown = 1
		g._battle(null)
		seen_cd[g.attack_id] = true
	for i in 60:
		g.battle_state = BossGanon3.BS.DECIDE
		g.attack_id = 2
		g.timer = 0
		g.rain_cooldown = 0
		g._battle(null)
		seen_free[g.attack_id] = true
	check(not seen_cd.has(1) and not seen_cd.has(3) and seen_cd.has(2) and seen_cd.has(4),
		"gn3_ DECIDE on cooldown: {2,4} only (dg_AttackChoices row 1, init1:111-115)")
	check(not seen_free.has(1) and seen_free.has(3),
		"gn3_ DECIDE off cooldown: {2,3,4}, Attack1 NEVER chosen (update_battle:1156-1181)")
	check(g.rain_cast_count == 0,
		"gn3_ ProjRainCast_count += after the switch breaks is UNREACHABLE — stays 0 (:1183)")

	# ---- body-hit emergence: 8 sword hits -> the skull launches
	g.battle_state = BossGanon3.BS.A2_INIT
	g.attack_id = 2
	g.stun_timer = 0
	pl3.pc_lock = false
	pl3.xl = g.xl - 12                                 # stand-stab reaches the body
	pl3.yt = g.yt
	pl3.position = Vector2(pl3.xl, pl3.yt)
	pl3.behavior = Player.Behavior.STAB_STAND
	var emerged_at := -1
	for i in 10:
		g._body_latch = false
		g.stun_timer = 0
		g._battle_1c(pl3)
		if g.attack_id == 1 and g.battle_state == BossGanon3.BS.A1_INIT:
			emerged_at = i + 1
			break
	check(emerged_at == 8,
		"gn3_ 8 body hits (slime pool 6+2) -> Attack1 INIT (update_battle_1c:54-60)")
	check(g.stun_timer == 48, "gn3_ body counter-hit stun 48 (STUN_DURATION1)")
	# clank negative: while the skull is FREE, body hits do not count
	g.battle_state = BossGanon3.BS.A1
	g.attack_id = 1
	var slime_before: int = g.slime_cur[g.attack_round - 1]
	g._body_latch = false
	g.stun_timer = 0
	g._battle_1c(pl3)
	check(g.slime_cur[g.attack_round - 1] == slime_before and g.stun_timer == 0,
		"gn3_ body hit while the skull is out = CLANK, no counter (update_battle_1c:41-47)")
	# IDLE (skull resting on the body): the hit counts (_1c:28-36 else-leg),
	# the pool goes 0 -> -1, and `if (!col3)` (:39) is false for -1, so the
	# battle state stays IDLE (no Attack1_INIT re-arm)
	g.battle_state = BossGanon3.BS.A1_IDLE
	g.attack_id = 1
	g.slime_cur[g.attack_round - 1] = 0
	g._body_latch = false
	g.stun_timer = 0
	g._battle_1c(pl3)
	check(g.slime_cur[g.attack_round - 1] == -1 and g.battle_state == BossGanon3.BS.A1_IDLE
		and g.stun_timer == 48,
		"gn3_ IDLE body hit: pool 0 -> -1, only EXACTLY 0 launches -> stays IDLE (update_battle_1c:38-43)")

	# ---- skull launch speeds by round (IDLE, update_battle:164-208)
	pl3.behavior = Player.Behavior.IDLE
	pl3.xl = 80
	pl3.position = Vector2(pl3.xl, pl3.yt)
	for round_n in [1, 2, 3]:
		g.attack_round = round_n
		g.skull_cur = [8, 8, 8]
		g.battle_state = BossGanon3.BS.A1_IDLE
		g.attack_id = 1
		g.timer = 0
		g.a1_timeout = 100
		g._body_latch = true                           # cs & CS_SW1
		g.skull_x = g._cx()
		g.skull_y = g._cy()
		g._battle(null)
		var mag: int = BossGanon3._abs8(g.skull_hspd)
		if round_n == 1:
			check(mag == 0x30 and g.battle_state == BossGanon3.BS.A1_EMERGE,
				"gn3_ round-1 launch $30 (SPEED4) -> EMERGE (update_battle:174-176)")
		elif round_n == 2:
			check(mag == 0x40, "gn3_ round-2 launch $40 (SPEED2) (:178-180)")
		else:
			check(mag in [0x30, 0x40], "gn3_ round-3 launch $40 (1-in-4 mixes $30) (:182-188)")
	check(g.a1_timeout == 0 or g.battle_state == BossGanon3.BS.A1_EMERGE,
		"gn3_ launch clears Attack1Timeout (update_battle:197)")

	# ---- skull hit: pool/hp decrement + rebound + bar flash
	g.attack_round = 1
	g.skull_cur = [8, 8, 8]
	g.cur_hp = 24
	g.battle_state = BossGanon3.BS.A1
	g.attack_id = 1
	g.timer = 0
	g.a1_timeout = 500
	g.stun_timer = 0
	g._skull_latch = false
	pl3.behavior = Player.Behavior.STAB_STAND
	pl3.x_scale = 1
	pl3.xl = 200
	pl3.yt = 300
	pl3.position = Vector2(pl3.xl, pl3.yt)
	g.skull_x = pl3.xl + 26                            # on the blade, off the body
	g.skull_y = pl3.yt + 9
	g.skull_hspd = 0x30
	g.skull_vspd = 0x30
	g.stun_movement = 1                                # freeze the bounce step for
	g._battle(pl3)                                     # a deterministic hit frame
	check(g.skull_cur[0] == 7 and g.cur_hp == 23 and g.stun_timer == 48
			and g.director.hpbar_timer == 48,
		"gn3_ skull hit: pool-- hp-- stun 48 + HPBar_timer = stun (update_battle:320-334)")
	check(pl3.control1_timer == 0x18 and pl3.hspd == ((0x4 * -1) & 255),
		"gn3_ skull hit PC pushback: control1 $18 + hspd $4 away (update_battle:309-315)")
	check(BossGanon3._abs8(g.skull_hspd) == 0x30 and BossGanon3._bdir(g.skull_hspd) == 1,
		"gn3_ rebound: hspd magnitude kept, along the PC's swing (update_battle:336-345)")

	# ---- round-3 kill = the ONLY defeat path (DEV_BattleEnding 2)
	g.attack_round = 3
	g.skull_cur = [0, 0, 1]
	g.cur_hp = 1
	g._skull_latch = false
	g.stun_timer = 0
	g.skull_x = pl3.xl + 26
	g.skull_y = pl3.yt + 9
	var killed := g._battle(pl3)
	check(killed and g.skull_cur[2] == 0,
		"gn3_ 3rd-round pool empty -> return true = DEFEATED (update_battle:400-409)")

	# ---- refill penalty (A1_DONE with pool left) + round advance
	g.attack_round = 1
	g.skull_cur = [2, 8, 8]
	g.slime_cur = [8, 8, 8]
	g.battle_state = BossGanon3.BS.A1_DONE
	g.attack_id = 1
	g.timer = 0
	g._battle(null)
	check(g.skull_cur[0] == 4 and g.slime_cur[0] == 3 and g.cur_hp == 4 + 8 + 8
			and g.battle_state == BossGanon3.BS.DECIDE,
		"gn3_ timeout refill: pool max(2, 8>>1)=4, slime 6>>1=3, hp resummed = 20 "
		+ "(update_battle:609-618)")
	g.attack_round = 1
	g.skull_cur = [0, 8, 8]
	g.battle_state = BossGanon3.BS.A1_DONE
	g.timer = 0
	g._battle(null)
	check(g.attack_round == 2 and g.slime_change == 0x8,
		"gn3_ pool cleared -> Attack_round++ + SlimeChange $8 (update_battle:620-625)")

	# ---- THUNDER hook: freeze 256, battle-only, react_thun 0 = no damage
	var hp_b4 := g.cur_hp
	g.sub_state = BossGanon3.SS.BATTLE
	g.apply_thunder()
	check(g.stun_movement == 0x100 and g.cur_hp == hp_b4,
		"gn3_ THUNDER: slime frozen $100, NO damage (react_thun 0; update_battle:45-48)")
	g.stun_movement = 0
	g.sub_state = BossGanon3.SS.INTRO1
	g.apply_thunder()
	check(g.stun_movement == 0,
		"gn3_ THUNDER hook only lands during BATTLE (GM reads it in update_battle)")
	g.sub_state = BossGanon3.SS.BATTLE

	# ---- ENIGMA hook (gated-dormant: bit 64 has no cast arm in main._cast_
	# spell yet; the hook keys the spell-history tail and is live on cast)
	Player.spell_history.clear()
	g._spell_hist_len = -1
	g._slime_spawn_update(null)                        # sync the edge detector
	Player.spell_history.append(128)                   # THUNDER cast: NOT enigma
	g._slime_spawn_update(null)
	check(g.spawn_tokens == 0,
		"gn3_ ENIGMA negative: a non-64 cast arms nothing (SlimeSpawn_update:30)")
	Player.spell_history.append(64)
	g.stun_movement = 5                                # frozen: the cast is LOST
	g._slime_spawn_update(null)
	g.stun_movement = 0
	g._slime_spawn_update(null)
	check(g.spawn_tokens == 0,
		"gn3_ ENIGMA during the THUNDER freeze is lost (update_battle:52 gates the call)")
	Player.spell_history.append(64)
	g._slime_spawn_update(null)
	check(g.spawn_tokens >= 6 and g.spawn_tokens <= 10 and g.spawn_timer == 0x40,
		"gn3_ ENIGMA cast: tokens 6+irandom(4), timer $40 (SlimeSpawn_update:30-34)")
	var tokens_start := g.spawn_tokens
	for i in 70:
		g._slime_spawn_update(null)
	check(g.spawn_tokens == tokens_start - 4 and g.spawn_timer == 0,
		"gn3_ Bot beat: (timer&$F)==0 at 48/32/16/0 -> exactly 4 ejections per cast, "
		+ "the timer parks at 0 with tokens left (SlimeSpawn_update:4-24 verbatim)")
	Player.spell_history.clear()

	# ---- fire grid: literals + coverage branch + shipped unreachability
	check(g.fire_state[0] == -1 and g.fire_state[5] == -1,
		"gn3_ fire: top corners 0 and 5 never flammable (init1:238-240)")
	check(BossGanon3.SLIME_CLMS_GM == 384,
		"gn3_ fire stride Slime_CLMS = (24<<1)<<3 = 384 (init1:269) — NOT 6")
	# ignition-index arithmetic (update_battle_1b:48-53): row 0 in-grid,
	# row >= 1 out of the 24-cell grid = the GM ds_grid OOB no-op
	check((0 * BossGanon3.SLIME_CLMS_GM + 3) < BossGanon3.FIRE_CELLS
			and (1 * BossGanon3.SLIME_CLMS_GM + 3) >= BossGanon3.FIRE_CELLS,
		"gn3_ fire ignition row*384+clm: only the TOP 8px strip lands in-grid")
	g.attack_id = 2                                    # spread runs only off-Attack1
	g._fire_ignite(2)
	check(g.fire_state[2] == 0 and g.fire_timer[2] == 0x40,
		"gn3_ ignite: state 0, burn $40 (Fire_update_1a:6-7)")
	var spread_hit := false
	for i in 40:
		g._fire_update()
		if g.fire_timer[BossGanon3.FIRE_CELLS - 1] > 0:
			spread_hit = true
			break
	check(spread_hit,
		"gn3_ spread ALWAYS targets cell 23 — the 9-neighbor pick is clobbered by "
		+ "((ww>>3)*(hh>>3))-1 (Fire_update:87-88, extracted-verified)")
	# max simultaneous burnable via the shipped ignition surface = {1,2,3,4,23}
	for i in BossGanon3.FIRE_CELLS:
		g.fire_timer[i] = 0
		g.fire_state[i] = 1 if not (i == 0 or i == 5) else -1
	for clm in 6:
		var idx := 0 * BossGanon3.SLIME_CLMS_GM + clm
		if idx < BossGanon3.FIRE_CELLS and g.fire_state[idx] == 1:
			g._fire_ignite(idx)
	g._fire_ignite(BossGanon3.FIRE_CELLS - 1)          # the spread target
	var burnable := 0
	for i in BossGanon3.FIRE_CELLS:
		burnable += 1 if g.fire_timer[i] > 0 else 0
	g.battle_state = BossGanon3.BS.A2_INIT
	for i in 14:
		g._fire_update()                               # walk all into the window
	check(burnable == 5 and g.attack_id != 1,
		"gn3_ coverage>=6 is UNREACHABLE shipped: the flammable universe is 5 cells "
		+ "({1,2,3,4} row-0 + spread 23) — no forced emerge (Fire_update:46 negative)")
	# the >=6 branch itself, grid driven directly (probes may drive state)
	for i in BossGanon3.FIRE_CELLS:
		g.fire_timer[i] = 0
	for i in [1, 2, 3, 4, 10, 23]:
		g.fire_timer[i] = 40                           # inside [12, 52]
	g.attack_id = 2
	g.stun_timer = 0
	g._fire_update()
	check(g.attack_id == 1 and g.battle_state == BossGanon3.BS.A1_INIT
			and g.stun_timer == 48,
		"gn3_ coverage 6 branch: burn collapse + stun 48 + forced Attack1 "
		+ "(Fire_update:46-67)")
	for i in BossGanon3.FIRE_CELLS:
		g.fire_timer[i] = 0

	# ---- ProjRain: cast arming + slot spawn + damage 12 ALT + splash
	g.attack_id = 3
	g.battle_state = BossGanon3.BS.A3_CAST
	g.timer = 0
	g.rain_cooldown = 0
	g._battle(null)
	check(g.rain_timer == 0x100 + 0x20 and g.rain_cooldown == 0x200 + 0x20
			and g.battle_state == BossGanon3.BS.A3_DONE,
		"gn3_ A3 cast: rain $100+$20, cooldown $200+$20, 33f flash delay "
		+ "(update_battle:877-896)")
	g._rain_flash = 0                                  # past the cast flash
	GameObj.gcounter1 = 0x10                                  # on the &$F == 0 beat (the
													   # direct call skips tick's ++)
	var free_before := 0
	for r in g.rain:
		free_before += 1 if r[4] == 0 else 0
	g._rain_update(pl3)
	var spawned := -1
	for i in BossGanon3.RAIN_MAX:
		if g.rain[i][4] == 1:
			spawned = i
	check(spawned >= 0 and free_before == BossGanon3.RAIN_MAX,
		"gn3_ rain spawns one rock per 16f beat into a random free slot (:107-117)")
	check(g.rain[spawned][2] in [-1, -2] and g.rain[spawned][3] in [1, 2],
		"gn3_ rock velocity dx -(1|2), dy 1+irandom(1) (:128-129)")
	# damage: unblocked (PC facing away) = 12 raw ALT
	Player.hp = Player.HP_MAX
	pl3.iframes_timer = 0
	pl3.stun_timer = 0
	pl3.x_scale = -1                                   # rock is NOT from_front
	g.sub_state = BossGanon3.SS.BATTLE
	var ri := spawned
	g.rain[ri][0] = pl3.xl + 8
	g.rain[ri][1] = pl3.yt + 20
	g._rain_collide(ri, pl3)
	check(Player.hp == Player.HP_MAX - 12,
		"gn3_ rain damage: PC_take_damage(id, $0C) ALT — no mitigation "
		+ "(ProjRain_update_1a:27)")
	check(g.rain[ri][4] == 2 and g.rain[ri][5] == 0x0E,
		"gn3_ hit rock: splash state, disintegrate $E, pops -2 (ProjRain_1a:30-35)")

	# ---- A2 jump tiers + A4 launch/bounce
	g.stun_movement = 0
	g.battle_state = BossGanon3.BS.A2_JUMP
	g.attack_id = 2
	g.timer = 1
	g.yt = 448 - 32
	pl3.xl = g._cx() - 20                              # d0 < d1 = 32
	pl3.position = Vector2(pl3.xl, pl3.yt)
	g._bs_attack2_jump(pl3)
	# launch vspd -($30|$40) then updateY's POST-add +2 the same frame (updateY
	# .gml:37) -> observed magnitude $2E|$3E; hspd is untouched by updateX
	check(BossGanon3._abs8(g.hspd) == 0x30 and BossGanon3._abs8(g.vspd) in [0x2E, 0x3E],
		"gn3_ A2 point-blank: hspd $30 tier, vspd -($30|$40) (update_battle:742-757)")
	g.hspd = 0
	g.vspd = 0
	pl3.xl = g._cx() - 200                             # beyond d3 = 32+96
	pl3.position = Vector2(pl3.xl, pl3.yt)
	g.timer = 1
	g._bs_attack2_jump(pl3)
	check(BossGanon3._abs8(g.hspd) == 0x60,
		"gn3_ A2 long range: hspd $60 default tier (update_battle:746)")
	g.hspd = 0
	g.vspd = 0
	g.battle_state = BossGanon3.BS.A4_JUMP
	g.attack_id = 4
	g.timer = 0
	g.xl = g.arena_xl + 8                              # clung on the left wall
	g.hspd_dir_g = -1
	g._bs_attack4_jump()
	check(g.hspd == 0x60 and g.hspd_dir_g == 1 and g.vspd == 0,
		"gn3_ A4 launch: $60 toward the arena centre (update_battle:1062-1070)")
	g.xl = g.arena_xr - 40                             # reaches the right wall
	g._bs_attack4_jump()
	# bounce sets hspd -$18 / vspd -$18 then Ganon_update_xy runs the same
	# frame: hspd unchanged, vspd post-add +2 -> $EA (update_battle:1081-1085)
	check(g.hspd == ((0x18 * -1) & 255) and g.vspd == 0xEA
			and g.battle_state == BossGanon3.BS.A4_LAND1,
		"gn3_ A4 wall bounce: hspd -$18, vspd -$18, clamp pad hh_-3 (update_battle:1076-1088)")
	# lean body HBs while clinging (BODY_HB_IDX2/3 -> rows 99/100)
	g.battle_state = BossGanon3.BS.A4_JUMP_DELAY
	g.sub_state = BossGanon3.SS.BATTLE
	g.xl = g.arena_xl + 8
	var bb: Rect2 = g.body_box()
	check(bb.position.x == g.xl + 16 and bb.size == Vector2(24, 32),
		"gn3_ A4 cling body HB left wall = row 99 (16,8,24,32) (init_body_hb_data:465-470)")
	g.xl = g.arena_xr - 56
	bb = g.body_box()
	check(bb.position.x == g.xl + 8 and bb.position.y == g.yt + 16,
		"gn3_ A4 cling body HB right wall = row 100 (8,16,24,32) (:472-477)")
	g.battle_state = BossGanon3.BS.A2_INIT
	bb = g.body_box()
	check(bb == Rect2(g.xl + 8, g.yt + 8, 32, 24),
		"gn3_ base body HB row 98 = (8,8,32,24) of the 48x32 slime (:454-461)")

	# ---- contact source switching (skull circle vs body box)
	Player.hp = Player.HP_MAX
	pl3.iframes_timer = 0
	pl3.stun_timer = 0
	pl3.behavior = Player.Behavior.IDLE
	pl3.xl = g.xl + 8                                  # inside the body box
	pl3.yt = g.yt
	pl3.position = Vector2(pl3.xl, pl3.yt)
	g.attack_id = 1                                    # skull is the source
	g.skull_x = g.xl - 200                             # ...and the skull is far
	g.skull_y = g.yt - 100
	g.stun_timer = 0
	g._battle(pl3)
	check(Player.hp == Player.HP_MAX,
		"gn3_ contact source is the SKULL during Attack1 — body touch is free "
		+ "(update_battle:62-71)")
	g.attack_id = 2
	g.battle_state = BossGanon3.BS.A2_INIT2
	g.timer = 5
	g._battle(pl3)
	# atk-10 contact deals enemy_damage(10, lv1) = 128 >= the probe player's 64
	# hp -> the detached death fallback RESTORES hp (player._start_death:717),
	# so assert take_damage_from's side-effects instead of the hp delta
	check(pl3.iframes_timer == Player.IFRAMES_HIT and pl3.stun_timer == Player.STUN_DURATION1,
		"gn3_ contact source is the BODY otherwise, attack level 10 lands (:72-77)")

	# ---- victory chain: POST cues -> EXPLODE -> FANFARE -> EXIT_RM
	g.sub_state = BossGanon3.SS.POST_BATTLE1
	g.timer = 0
	_ganon_tick(g, null)
	check(g.sub_state == BossGanon3.SS.POST_BATTLE2 and g.stun_timer == 0x38 - 1
			and g.timer == 0x1C,
		"gn3_ POST_BATTLE1: combo1($C) + stun $28+$10, explode delay $1C (update:324-331)")
	for i in 0x1C:
		_ganon_tick(g, null)
	# PB2 fires on the tick that zeroes `timer`; the fresh Explosion_timer /
	# timer1 decrement at the HEAD of the NEXT tick, so they read exact here
	check(g.sub_state == BossGanon3.SS.EXPLODE_BODY and g.explosion_timer == 0xA0
			and g.timer1 == 41,
		"gn3_ POST_BATTLE2 arms Explosion $A0 + sound cue timer1 41 (update:344-350)")
	var flickered := false
	var puffed := false
	for i in 0xB0:
		_ganon_tick(g, null)
		puffed = puffed or g._puffs.size() > 0
		if g.sub_state == BossGanon3.SS.EXPLODE_BODY and not g.can_draw_self \
				and g.explosion_timer > 0 and g.explosion_timer < 0x30:
			flickered = true
	check(puffed, "gn3_ EXPLODE showers puffs around the SKULL (update:380-405)")
	check(flickered,
		"gn3_ body flickers out below CUE6 $30 (Ganon3_udp:8-25 cues $60/$48/$30)")
	check(g.sub_state == BossGanon3.SS.FANFARE_PRE1 and g.timer <= 0x60,
		"gn3_ explosion end -> 96f -> FANFARE_PRE1 (update:441-449)")
	var fan := GameAudio.resolve_stream("_GameClear")
	if fan != null:
		check(g.fanfare_failsafe == int(round(fan.get_length() * 60.0)) + 8,
			"gn3_ fanfare failsafe = round(track_len*60)+8 (Ganon3_init1:194-197)")
	pl3.ogr = 0
	pl3.pc_lock = false
	g.timer = 0
	_ganon_tick(g, pl3)
	check(g.sub_state == BossGanon3.SS.FANFARE and pl3.pc_lock
			and pl3.yt == g.ground_y_gm - 32 and pl3.behavior == Player.Behavior.IDLE,
		"gn3_ FANFARE_PRE1: PC snapped to ground + IDLE + pc_lock (update:478-499)")
	g.fanfare_failsafe = 1                             # off-tree: failsafe path
	_ganon_tick(g, pl3)
	g.timer = 0
	_ganon_tick(g, pl3)
	check(g.sub_state == BossGanon3.SS.EXIT_RM,
		"gn3_ FANFARE end -> $60 -> FANFARE_DONE -> EXIT_RM (update:510-557)")
	_ganon_tick(g, pl3)                                        # off-tree: holds, no crash
	check(g.sub_state == BossGanon3.SS.EXIT_RM,
		"gn3_ EXIT_RM without a room holds (GM loops until the door is found)")

	# ---- the forced door: mid-exit resolution + the GameEnd destination
	var f := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	var sdb: Dictionary = JSON.parse_string(f.get_as_text())
	var exits22: Array = sdb["rooms"]["_PalcH_22"]["exits"]
	var door := BossGanon3.resolve_gameend_exit(exits22)
	check(str(door.get("name", "")) == "_PalcH_2200" and str(door.get("goto", "")) == "_WestA_3B00",
		"gn3_ EXIT_RM: mid door (num&$F0)==EXIT_DIR_MID $00 (g_Create:2277) -> "
		+ "goto _WestA_3B00 (dm_rm GameEnd1B indirection, rm_data_init_West_A:1196,1214)")
	check(str(sdb["rooms"]["_WestA_3B"]["tile"]) == "WestA_059"
			and str(sdb["rooms"]["_WestA_00"]["exits"][1]["goto"]) == "_WestA_3B00",
		"gn3_ destination exists: _WestA_3B = North Castle tile WestA_059; the "
		+ "authored _WestA_0001 reen mirrors the same door (travel-safe for W8)")
	check(BossGanon3.GAMEEND_GOTO == "_WestA_3B00",
		"gn3_ GAMEEND_GOTO carries the GM dynamic destination verbatim")

	# ---- PHASE2 cameo: flag set on exit, consumed at init
	SaveGame.quests.erase(BossGanon3.QUEST_PHASE02)
	var cam3 := mk3.call() as BossGanon3
	cam3.director.arena_x = 384                        # _Arena_x180 (rm 21)
	cam3.anchor_spawn(2)
	check(cam3.sub_state == BossGanon3.SS.PHASE2 and cam3.arena_xl == -32
			and cam3.arena_xr == (64 << 3) + 64,
		"gn3_ PHASE2 cameo: arena widened to -PAGE_CLMS/rm_w+64 (init2:97-102)")
	cam3.xl = (64 << 3) + 1                            # fully past the right edge
	cam3.yt = cam3.ground_y_gm - 32                    # grounded
	# update:84-89 runs Ganon2_update_6($20,1) BEFORE the grounded+edge test:
	# an !irandom(7) hop kick (update_6a:1) leaves him airborne, so the exit
	# lands on the first grounded tick — tick until then (hop <= 64f)
	for _k in 64:
		_ganon_tick(cam3, null)
		if cam3.dead:
			break
	check(SaveGame.has_quest(BossGanon3.QUEST_PHASE02) and cam3.dead,
		"gn3_ cameo exit right -> Ganon3_Phase02 = 1 + despawn (update:77-94)")
	var cam4 := mk3.call() as BossGanon3
	cam4.anchor_spawn(2)
	check(cam4.dead and cam4.sub_state == BossGanon3.SS.DONE,
		"gn3_ cameo with the flag set despawns at init (init2:199-210)")
	cam4.free()
	if is_instance_valid(cam3):
		cam3.free()
	# battle-room re-entry with the (read-only) Defeated key routes to EXIT_RM
	SaveGame.set_quest(BossGanon3.quest_defeated_key())
	var g4 := mk3.call() as BossGanon3
	g4.anchor_spawn(0)
	check(g4.sub_state == BossGanon3.SS.EXIT_RM,
		"gn3_ defeated re-entry -> straight to EXIT_RM (init2:212-218; GM never "
		+ "WRITES the key — victory is scripted, no payout — read ported verbatim)")
	g4.free()
	SaveGame.quests.erase(BossGanon3.quest_defeated_key())

	g.free()
	pl3.free()
	Player.hp = hp_save
	Player.spell_history.clear()

	# == R2 town-niceties pins (leader-applied; literals from GML) ==
	# LIMIT census: every NPC joins group "townsfolk" (GM with(NPC) = NPC_0..D
	# vs LIMIT 8 — Spawner_NPC_update.gml:12-19 / Spawner_NPC_init2.gml:5)
	var r2n := NPC.make("NPC_4", "TownA_000", 1, "04_00_", "Jill", 1)
	check(r2n.is_in_group("townsfolk"),
		"r2_ every NPC counts vs the SpNPA LIMIT (GM with(NPC))")
	r2n.free()
	# NPC_data_init art rows: Bot NPC = spr_Bot art, 16x16 origin (8,8) under
	# the spr_Placement_16x32 origin (8,16) -> draw offset (0, +8)
	var r2b := NPC.make("NPC_9", "TownA_046", 1, "09_05_", "Bot", 5)
	check(r2b._tex_a != null and r2b._draw_off == Vector2(0, 8),
		"r2_ Bot NPC: Bot art at +8y (placement-origin math)")
	r2b.free()
	GameObj.gcounter1 = gc_was


## == L4.2 authored Tyell palette == (literals from GML). Object default =
## PIg = PI_BGR3 (GameObjectData_Create.gml:1312-1313); the self-draw uses the
## object palidx (Tyell_draw.gml:21 pal_swap_set(palette_image, palidx)); the
## disguise tile inherits its LAYER palette at DEPTH_BG (tile_change_1a:44-52
## tile_add_ carries no palette; Tyell_init1:3 default 128; "_Data01" spawn
## override Tyell_init2:10-27). Runs LAST: EnemyTyell.make rolls the shared
## randi() stream (countdown + atk_level).
func _l4_tyell_palette_checks() -> void:
	print("== L4.2: authored Tyell palette ==")
	check(EnemyTyell.DEFAULT_PAL == "BGR3",
		"ty_ no-pal default = object row PIg BGR3 (GameObjectData_Create:1312-1313)")
	check(EnemyTyell.pal_meta_key("BGR2") == "bgr2_material"
			and EnemyTyell.pal_meta_key("BGR1") == "bgr1_material"
			and EnemyTyell.pal_meta_key("") == "bgr3_material",
		"ty_ pal class -> room meta material key (default falls to BGR3)")
	var typal := EnemyTyell.make(1, "BGR2")
	check(typal.pal == "BGR2", "ty_ authored spawn _PI threads into make()")
	var ty_stub := Node2D.new()
	var ty_m1 := ShaderMaterial.new()
	var ty_m2 := ShaderMaterial.new()
	ty_stub.set_meta("bgr1_material", ty_m1)
	ty_stub.set_meta("bgr2_material", ty_m2)
	check(typal.resolve_pal_material(ty_stub) == ty_m2,
		"ty_ EastA_022 authored BGR2 -> the room bgr2 material (rm_data_init_East_A:1500-1517)")
	var typal2 := EnemyTyell.make(1, "BGR1")
	check(typal2.resolve_pal_material(ty_stub) == ty_m1,
		"ty_ PalcG authored BGR1 -> bgr1 material unchanged (Palc_G:1008 regression)")
	typal.free()
	typal2.free()
	ty_stub.free()
	# data pins: the extractor carried the authored _PI + _Data01 through
	# (spawns.json is the port's copy of the rm_data_init rows)
	var ty_sj: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/spawns.json"))
	var ty_e22: Array = ty_sj.get("tiles", {}).get("EastA_022", {}).get("spawns", [])
	var ty_n_bgr2 := 0
	var ty_n_d144 := 0
	for ty_s in ty_e22:
		if str(ty_s.get("obj", "")) == "Tyell":
			if str(ty_s.get("pal", "")) == "BGR2":
				ty_n_bgr2 += 1
			if "_Data01144" in ty_s.get("extras", []):
				ty_n_d144 += 1
	check(ty_n_bgr2 == 14 and ty_n_d144 == 14,
		"ty_ EastA_022 authors 14 Tyell rows _PIBGR2 + _Data01144 (East_A:1500-1517)")
	var ty_pg: Array = ty_sj.get("tiles", {}).get("PalcG_031", {}).get("spawns", [])
	var ty_n_bgr1 := 0
	for ty_s2 in ty_pg:
		if str(ty_s2.get("obj", "")) == "Tyell" and str(ty_s2.get("pal", "")) == "BGR1":
			ty_n_bgr1 += 1
	check(ty_n_bgr1 == 17,
		"ty_ PalcG_031 authors 17 Tyell rows _PIBGR1 (Palc_G:1008,1015-1039 — 8 quest-1 + 9 quest-2)")
	# --- C2 residue: crumble tint (C2.1), hidden-in-dark bit + depth proof (C2.2)
	# C2.2 depth->layer choice is PROVEN exact: depth_to_bgr (p_init.gml:685-704,
	# idx = (abs(depth)-128)>>4) == the authored _PI class for every shipped row,
	# so the port's pal-keyed model can never diverge for shipped rooms.
	check(EnemyTyell.depth_to_bgr(128) == "BGR1" and EnemyTyell.depth_to_bgr(144) == "BGR2",
		"ty_ depth 128->BGR1 (PalcG default) / 144->BGR2 (EastA_022) == authored _PI (p_init:685-704)")
	# C2.2 hidden bit semantics (tile_visibility.gml): HIDDEN=1 = hide 01 ->
	# invisible in the dark (brightness 0), visible once lit (>=1).
	check(TileWorld.tile_visibility(1, 0) == false and TileWorld.tile_visibility(1, 1) == true \
			and TileWorld.tile_visibility(1, 2) == true,
		"ty_ HIDDEN=1 disguise hides at brightness 0, shows >=1 (tile_visibility.gml)")
	# C2.2 the bit is OBSERVABLE: all 3 authored Tyell rooms are dark-class.
	var ty_dk := {}
	var ty_rooms: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/spawns.json")).rooms
	for r in ty_rooms:
		if ty_rooms[r].has("dark"):
			ty_dk[ty_rooms[r].tile] = true
	check(ty_dk.has("EastA_022") and ty_dk.has("PalcG_031") and ty_dk.has("PalcG_035"),
		"ty_ all 3 authored Tyell rooms are dark-class -> the hidden bit matters (set_rm_data _Dark)")
	# C2.1 the crumble routes onto a per-palette layer carrying hide_val=1 (the
	# crumble frames author HIDDEN=1, tile_data_init:425), reused per material.
	var ty_tw := TileWorld.new()
	var ty_root := Node2D.new()
	ty_root.add_child(ty_tw)
	var ty_cmat := ShaderMaterial.new()
	var ty_alyr := ty_tw._ensure_anim_pal_layer(ty_cmat)
	check(ty_alyr.material == ty_cmat and int(ty_alyr.get_meta("hide_val")) == 1,
		"ty_ crumble -> per-palette anim layer w/ hide_val=1 (C2.1 + tile_data_init:425)")
	check(ty_tw._ensure_anim_pal_layer(ty_cmat) == ty_alyr,
		"ty_ one crumble layer per material (reused)")
	# C2.1 no L_TYELL sibling -> null -> crumble stays on the bgr1 runtime layer
	# (the PalcG-bit-identical / FallingBlock path).
	check(ty_tw._pal_layer_material_at(2, 2) == null,
		"ty_ no L_TYELL sibling -> crumble stays bgr1 runtime (PalcG bit-identical)")
	# C2.1 positive: a L_TYELL_<pal> cell at the smash site -> crumble inherits
	# its material (minimal atlas so get_cell_source_id resolves headless).
	var ty_ts := TileSet.new()
	var ty_src := TileSetAtlasSource.new()
	ty_src.texture = ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
	ty_src.texture_region_size = Vector2i(8, 8)
	ty_src.create_tile(Vector2i(0, 0))
	var ty_sid := ty_ts.add_source(ty_src)
	var ty_tyl := TileMapLayer.new()
	ty_tyl.name = "L_TYELL_BGR2"
	ty_tyl.tile_set = ty_ts
	ty_tyl.material = ty_cmat
	ty_root.add_child(ty_tyl)
	ty_tyl.set_cell(Vector2i(4, 4), ty_sid, Vector2i(0, 0))
	check(ty_tw._pal_layer_material_at(4, 4) == ty_cmat,
		"ty_ L_TYELL_<pal> art at the smash cell -> crumble inherits its material (C2.1)")
	# C2.2 the disguise ALWAYS relocates to L_TYELL_<pal> carrying hide_val=1
	# (even BGR1). EnemyTyell.make consumes randi -> this is the last block.
	var ty_hd := EnemyTyell.make(1, "BGR1")
	ty_hd._world = ty_tw
	ty_hd.place_px(24, 24)
	ty_hd._relocate_disguise_art(ty_root, ShaderMaterial.new())
	check(ty_hd._pal_layer != null and int(ty_hd._pal_layer.get_meta("hide_val")) == 1,
		"ty_ disguise relocates to L_TYELL_BGR1 w/ hide_val=1 (HIDDEN=1, Tyell_init2:65,71)")
	ty_hd.free()
	ty_root.free()


## Playtest R1 defect pins (2026-07-11, notes/PLAYTEST_R1_DEFECTS.md):
## D3/D4 Wosu spawner speed/side survival, D2 the fixed Stalfos shield +
## downstab clank bounce, D1 projectile react_shield classes vs the REAL PC
## ShieldHB. Every literal GML-derived (citations inline).
func _playtest_r1_checks() -> void:
	print("== PLAYTEST R1: wosu spawner emits, stalfos shield, react_shield ==")
	var edb: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/enemies.json"))
	var wg := PackedInt32Array()
	wg.resize(64 * 40)
	for wxx in 64:
		wg[30 * 64 + wxx] = 1                    # floor top at y = 240
	var wpl := Player.new()
	wpl.solid = wg
	wpl.solid_w = 64
	wpl.solid_h = 40

	# D3/D4 — a SPAWNER-FED Wosu (spawn_idx = -1) keeps enemy_spawn_1's side
	# pick and the Spawner_Wosu 12/20 hspd roll through its first tick:
	# Wosu_init2.gml:4-25 runs the dir-to-pc facing ONLY for data spawns
	# (dk_spawn defined); Spawner_Wosu_update.gml:20-27 overrides hspd to
	# (20|12)*facing. Old port bug: first tick reset hspd to 16*to_pc.
	var wo := EnemyGround.make(EnemyGround.Kind.WOSU, edb["WosuA"], 1)
	wo.solid = wg
	wo.solid_w = 64
	wo.solid_h = 40
	wo.xl = 400
	wo.yt = 224
	wo.facing = -1                               # emit at the right edge
	wo.hspd = (20 * -1) & 255                    # the rand&2 fast roll = 236
	wpl.xl = 600                                 # PC RIGHT of it: the old
	wpl.yt = 208                                 # clobber would flip it
	wo.tick(wpl)
	check(wo.facing == -1 and wo.hspd == 236,
		"spawner-fed Wosu keeps side+speed (facing %d hspd %d, want -1/236)" % [wo.facing, wo.hspd])
	wo.free()
	# a DATA-SPAWN Wosu (spawn_idx >= 0) still faces the PC at HSPD1=16
	# (Wosu_init2:8,24-25)
	var wo2 := EnemyGround.make(EnemyGround.Kind.WOSU, edb["WosuA"], 1)
	wo2.solid = wg
	wo2.solid_w = 64
	wo2.solid_h = 40
	wo2.xl = 400
	wo2.yt = 224
	wo2.spawn_idx = 5
	wpl.xl = 100                                 # PC LEFT
	wo2.tick(wpl)
	check(wo2.facing == -1 and wo2.hspd == 240,
		"data-spawn Wosu faces the PC at hspd 16 (facing %d hspd %d, want -1/240)" % [wo2.facing, wo2.hspd])
	wo2.free()

	# D2 — Stalfos shield: ShieldHB_IDX = HGH = 2 at init and NEVER changes
	# (Stalfos_init2.gml:42-45; Stalfos_udp has no ShieldHB writes). Row 2 =
	# [14, 0, 0, 3, 14] (init_shield_hb_data.gml:11-15, HB_ADJ W/H = +1).
	var st := EnemyJumper.make(EnemyJumper.Kind.STALFOS, edb["StalA"], 1)
	st.solid = wg
	st.solid_w = 64
	st.solid_h = 40
	check(st.shield_idx == 2, "Stalfos shield is permanently HGH idx 2 (got %d)" % st.shield_idx)
	st.xl = 100
	st.yt = 100
	st.facing = 1
	# downstab onto the shield: GOB_shield_collision_1a ->
	# pc_sword_colliding_solid_body.gml:2-5 — STAB_DOWN bounces the PC
	# (PC_set_bounce: vspd $FE, grav 0, airborne), NO damage, _StrikeSolid.
	wpl.xl = 106
	wpl.yt = 70
	wpl.x_scale = 1
	wpl.behavior = Player.Behavior.STAB_DOWN     # sword box (106,103,15,4)
	wpl.vspd = 32
	var clanked := st.enemy_shield_clank(wpl)
	check(clanked, "downstab overlapping the Stalfos shield clanks")
	check(wpl.vspd == 254 and wpl.vspd_grav == 0 and wpl.ogr == 1,
		"downstab clank pogo-bounces the PC (vspd %d, want 254)" % wpl.vspd)
	# a stand-stab clank instead shoves BOTH back (pushback_pc_and_go: PC 4 +
	# enemy 12, control1_timer = Pushback_DURATION 24, PC_init.gml:351)
	wpl.behavior = Player.Behavior.STAB_STAND
	wpl.xl = 100                                 # sword box (116,107,15,4)
	wpl.yt = 100                                 # shield box (114,100,3,14)
	wpl.control1_timer = 0
	st.hspd_pushback = 0
	clanked = st.enemy_shield_clank(wpl)
	check(clanked and wpl.control1_timer == 24 and st.hspd_pushback != 0,
		"stand-stab clank = mutual pushback + 24f control lock")
	st.free()

	# D1 — enemy blade vs the PC ShieldHB (GOB_sword_collision_2a): overlap
	# parries (no damage, mutual shove); the old front/height heuristic is gone
	var fw := EnemyGround.make(EnemyGround.Kind.WOSU, edb["WosuA"], 1)  # any GameObj
	fw.xl = 130
	fw.yt = 100
	wpl.behavior = Player.Behavior.IDLE
	wpl.xl = 100
	wpl.yt = 100
	wpl.x_scale = 1
	wpl.control1_timer = 0
	GameInput.held = 0
	# PC shield (113,102,5,12); a blade poking it parries
	check(fw.pc_shield_parry(wpl, Rect2(116, 104, 14, 3)),
		"enemy blade into the PC shield box parries")
	check(wpl.control1_timer == 24 and fw.hspd_pushback != 0,
		"parry = pushback_pc_and_go (PC lock 24f + enemy shoved)")
	check(not fw.pc_shield_parry(wpl, Rect2(116, 120, 14, 3)),
		"a blade under the standing guard is NOT parried")
	fw.free()

	# D1 — projectile react_shield classes (data_go_prop3 rows,
	# GameObjectData_Create.gml:1353-1534; decode = Projectile_collision_1a):
	#   bullet2 PSa2 $010001 -> disintegrates on the shield ALWAYS
	#   axe     PSa5 $020101 -> conditional: passes w/o REFLECT/_SHIELD item
	#   spear   PSb2 $010002 -> BOUNCES always (hspd 8 back, vspd 248)
	wpl.iframes_timer = 0
	wpl.stun_timer = 0
	Player.items = 0
	Player.spells_active = 0
	var pr1 := Projectile.make("bullet2", 114, 104, -1, 512)
	pr1.solid_w = 64
	pr1.solid_h = 40
	pr1.solid = wg
	get_root().add_child(pr1)
	# W2-D: GO_can_collide_this_frame (Projectile_collision_1a.gml:9) — run
	# each shot on its slot's collide parity (odd slot: even counter1). Shot
	# BodyHB = row 48 (2,7,4,3) / Spear row 49 (2,7,11,3) at (xl, yt).
	var d1_gc := GameObj.gcounter1
	GameObj.gcounter1 = 0 if (pr1.update_idx & 1) else 1
	pr1.tick(wpl)                                # moves -2 -> (112,104): BodyHB
	                                             # (114,111,4,3) in shield (113,102,5,12)
	check(pr1.collided_shield and pr1._disint > 0 and wpl.iframes_timer == 0,
		"bullet2 disintegrates on the shield — the 14f flash, no damage (PSa2; seed 242)")
	# the axe hits at its DATA tier now (4, not the old inherited 1) — top up
	# HP so the fixture player survives the pr2 hit (a dead player would gate
	# the pr3/pr4 shield tests off)
	Player.hp = Player.HP_MAX
	wpl.dead_flag = false
	var pr2 := Projectile.make("axe", 114, 104, -1, 512)
	pr2.solid_w = 64
	pr2.solid_h = 40
	pr2.solid = wg
	get_root().add_child(pr2)
	GameObj.gcounter1 = 0 if (pr2.update_idx & 1) else 1
	pr2.tick(wpl)
	check(not pr2.collided_shield and wpl.iframes_timer > 0,
		"axe passes the BASIC shield and hurts (PSa5 conditional) — GM-true")
	wpl.iframes_timer = 0
	wpl.stun_timer = 0
	wpl.hspd_pushback = 0                        # the tier-4 hit knocks back;
	# re-seat the fixture player. W2-D: old yt 96 put the shield at y 98..109
	# — it met only the old 8x16 box (104..119); the axe's GM BodyHB at y
	# 104+7 = 111..113 passes under it. yt 100 -> shield (117,102,5,12) y
	# 102..113 holds BodyHB (114,111,4,3) (x 114..117 meets 117..121).
	wpl.xl = 104
	wpl.yt = 100
	wpl.position = Vector2(wpl.xl, wpl.yt)
	Player.items = 4096                          # the LV2 _SHIELD item
	var pr3 := Projectile.make("axe", 114, 104, -1, 512)
	pr3.solid_w = 64
	pr3.solid_h = 40
	pr3.solid = wg
	get_root().add_child(pr3)
	GameObj.gcounter1 = 0 if (pr3.update_idx & 1) else 1
	pr3.tick(wpl)
	check(pr3.collided_shield and pr3._disint > 0 and wpl.iframes_timer == 0,
		"the _SHIELD item (f.items & 4096) blocks the axe -> disintegrate flash (PSa5 >>8 bit)")
	Player.items = 0
	var pr4 := Projectile.make("spear", 114, 104, -1, 512)
	pr4.solid_w = 64
	pr4.solid_h = 40
	pr4.solid = wg
	get_root().add_child(pr4)
	GameObj.gcounter1 = 0 if (pr4.update_idx & 1) else 1
	pr4.tick(wpl)                                # BodyHB (114,111,11,3) in the shield
	check(pr4.collided_shield and not pr4.is_queued_for_deletion()
			and pr4.vspd == 248 and pr4.hspd == 8,
		"spear BOUNCES off the shield (hspd 8 back, vspd 248 — PSb2, :49-53)")
	GameObj.gcounter1 = d1_gc
	pr4.free()
	for prx in [pr1, pr2, pr3]:
		if is_instance_valid(prx):
			prx.free()
	wpl.free()


## R7 batch (#189/#190): fire-crackle one-liners + anim-sync p2 globals
## (R7_BURNABLES_PLAN §3/§4).
func _r7_anim_crackle_checks() -> void:
	print("== R7: fire-crackle one-liners (Fireball1 v2 / Flame1 / Flame2 v1) ==")
	# fireball1: only the ver-2 (Ache apex) shot crackles (update_Fireball1:3)
	var fb := Projectile.make("fireball1", 100, 100, 1, 4096)
	fb.solid = grid
	fb.solid_w = gw
	fb.solid_h = gh
	GameAudio._fire_req = false
	fb.tick(null)
	check(not GameAudio._fire_req, "r7_ fireball1 ver 1 is SILENT (no crackle)")
	fb.proj_ver = 2
	fb.tick(null)
	check(GameAudio._fire_req, "r7_ fireball1 ver 2 crackles (Ache_init2:13)")
	fb.free()
	# flame1: crackle while timer >= FADE_CUE2 = 56, silent in the fade tail
	# (update_Flame1.gml:1-4; port `life` mirrors the GM timer from 255)
	var f1 := Projectile.make("flame1", 100, 8, 1, 4096)   # airborne: no floor
	f1.solid = grid
	f1.solid_w = gw
	f1.solid_h = gh
	GameAudio._fire_req = false
	f1.tick(null)
	check(GameAudio._fire_req, "r7_ flame1 crackles while bright (life >= 56)")
	f1.life = 55
	GameAudio._fire_req = false
	f1.tick(null)
	check(not GameAudio._fire_req, "r7_ flame1 fade tail is silent (life < 56)")
	f1.free()
	# flame2v1: the LANDED ver-1 flame crackles while counter >= FADE_CUE = 32
	# (update_Flame2.gml:20-23); airborne flight never crackles
	var f2 := Projectile.make("flame2v1", (spawn.x + 2) << 3, ((spawn.y - 1) << 3) - 4, 1, 4096)
	f2.solid = grid
	f2.solid_w = gw
	f2.solid_h = gh
	f2.hspd = 0
	for i in 40:                       # fall to the runway floor + land
		f2.tick(null)
		if f2._landed:
			break
	check(f2._landed, "r7_ flame2v1 landed on the runway")
	GameAudio._fire_req = false
	f2.tick(null)
	var burn_crackled: bool = GameAudio._fire_req and f2._counter >= 32
	check(burn_crackled, "r7_ landed flame2v1 crackles while counter >= 32")
	f2._counter = 31
	GameAudio._fire_req = false
	f2.tick(null)
	check(not GameAudio._fire_req, "r7_ flame2v1 fade tail silent (counter < 32)")
	f2.free()

	print("== R7: anim-sync p2 — duel wave / grunt pose+legs on g.counter1 ==")
	var gc0 := GameObj.gcounter1
	# duel wave (Geru_update:160): 4 while counter1 bit-64 set, 252 while clear,
	# then halved with the sign kept (:162): 4 >> 1 = 2, 126 | 128 = 254. (W5:
	# the old check read 4/252 through an out-of-range wander arm GM lacks --
	# outside attack_dist a Geru charges, :164-171.)
	var gz := EnemyWalker.make("GeruA", 1)
	var gzp := Player.new()
	gzp.xl = gz.xl + 10
	gzp.ogr = 0
	GameObj.gcounter1 = 64
	gz._brain_geru(gzp, 1)
	var wave_hi := gz.hspd
	GameObj.gcounter1 = 0
	gz._brain_geru(gzp, 1)
	gzp.free()
	check(wave_hi == 2 and gz.hspd == 254,
		"r7_ duel wave rides g.counter1 & 64 (hspd 2/254 after the halving, Geru_update:160-162) (got %d/%d)" % [wave_hi, gz.hspd])
	# grunt pose (Grunt_udp:2): 4 = poke while counter1 bit-16 set, else 3
	GameObj.gcounter1 = 16
	var pose_hi: int = gz._grunt_pose()
	GameObj.gcounter1 = 0
	check(pose_hi == 4 and gz._grunt_pose() == 3,
		"r7_ grunt pose ((g.counter1 & 16) >> 4) + 3 — poke goes room-global")
	gz.free()
	GameObj.gcounter1 = gc0


class DripStub extends Node2D:
	var calls := 0
	var accept := true
	func dripper_convert(_d) -> bool:
		calls += 1
		return accept


## Task #204: the Dripper host mechanic — Spawner_Drop cadence + the Drop
## projectile + the update_Drop conversion policy statics (dp_ pins).
func _dripper_checks() -> void:
	print("\n[dripper host #204 — Spawner_Drop / update_Drop]")
	var MainS := load("res://scripts/main.gd")

	# --- entry-velocity policy (update_Drop:71-107) -------------------------
	check(MainS.drip_entry_velocity("Bot_A", 1, 1, 0) == [8, 224],
		"dp_ Bot_A hop: hspd (8*+1)&255 = 8, vspd 224 (update_Drop:93-94)")
	check(MainS.drip_entry_velocity("Bot_A", 1, -1, 0) == [248, 224],
		"dp_ facing -1: hspd (8*-1)&255 = 248")
	check(MainS.drip_entry_velocity("LowdA", 1, 1, 0) == [8, 254],
		"dp_ LowdA !uses_vspd_sub -> vspd 254 (Lowder_init2:4 / :95-98)")
	check(MainS.drip_entry_velocity("MegmA", 1, 1, 0) == [8, 251]
			and MainS.drip_entry_velocity("MegmA", 1, 1, 1) == [8, 252],
		"dp_ MegmA vspd 251 + (rand & 1) (:99-101)")
	check(MainS.drip_entry_velocity("Moa_A", 1, 1, 0) == []
			and MainS.drip_entry_velocity("Moa_A", 2, 1, 0) == []
			and MainS.drip_entry_velocity("BubbA", 8, 1, 0) == [],
		"dp_ dl_RandoEnemy_OBJVER2 floaters keep their own speeds (g_Create:1994-2001)")
	check(MainS.drip_entry_velocity("Ra__A", 1, 1, 0) == []
			and MainS.drip_entry_velocity("FokuA", 1, 1, 0) == []
			and MainS.drip_entry_velocity("WosuA", 1, 1, 0) == [],
		"dp_ Ra__A(84)/FokuA(61)/WosuA(96) excluded from the hop (:71/:91)")

	# --- ground scan (get_ground_y(x, y, -1, def); DRIPPER_PLAN D0) ---------
	var gw2 := 8
	var gh2 := 8
	var sol := PackedInt32Array()
	sol.resize(gw2 * gh2)
	for x in gw2:
		sol[5 * gw2 + x] = 1     # floor rows 5+6
		sol[6 * gw2 + x] = 1
	check(MainS.drip_ground_y(sol, gw2, gh2, 3, 5, 999) == 40,
		"dp_ embedded floor cell scans UP to the surface: row 5 top = 40")
	check(MainS.drip_ground_y(sol, gw2, gh2, 3, 6, 999) == 40,
		"dp_ 2-deep embed still returns the top surface")
	check(MainS.drip_ground_y(sol, gw2, gh2, 3, 2, 999) == 999,
		"dp_ air start -> the caller's default (the drop row, :59)")

	# --- data: the pool bucket the rando lane rolls from --------------------
	var tiers: Dictionary = RandoData.enemy_data().get("dripper_tiers", {})
	check(tiers.size() == 4 and (tiers.get("1", []) as Array).size() > 1,
		"dp_ rando_enemies.json dripper_tiers: 4 tiers, tier-1 COUNT>1 (the :28 gate)")

	# --- Spawner_Drop cadence + the drip projectile -------------------------
	var w := 40
	var h := 16
	var sol2 := PackedInt32Array()
	sol2.resize(w * h)
	for x in w:
		sol2[14 * w + x] = 1
		sol2[15 * w + x] = 1
	var pl := Player.new()
	pl.solid = sol2
	pl.solid_w = w
	pl.solid_h = h
	pl.place_at(3, 13)
	var host := Node2D.new()
	get_root().add_child(host)
	var sp := Spawner.new()
	sp.kind = "drop"
	sp.emit_ver = 1
	sp.solid = sol2
	sp.solid_w = w
	sp.solid_h = h
	sp.position = Vector2(200, 40)
	# H1: old = an LFSR slot hashed from the spawn cell + a PC-proximity
	# activation -> new = rand() at the spawner's own dl_gob2 slot (rand.gml)
	# and the init2:192-209 view activation. View (0,0) 480x270 holds the
	# centre (208,48); slot 5 -> byte 6 pinned to $5D: control $5D & 7 = 5,
	# $5D & 14 = 12 -> no cadence hiccup (Spawner_Drop_update.gml:20-25)
	var dp_vx := GmView.xl
	var dp_vy := GmView.yt
	GmView.xl = 0
	GmView.yt = 0
	sp.set_meta("update_idx", 5)
	host.add_child(sp)
	GmRandom.reset()
	GmRandom.seed_now()          # register = [165, 0, 0, ...]
	var dprb := GmRandom._b
	dprb[6] = 0x5D
	GmRandom._b = dprb
	var exp_ctl := 5
	for i in 63:
		sp.tick(pl)
	check(host.get_child_count() == 1, "dp_ no emission before the 64th frame")
	sp.tick(pl)
	var kids := host.get_children().filter(func(c): return c is Projectile)
	check(kids.size() == 1, "dp_ counter & (TIMING-1) == 0 fires on frame 64")
	var d: Projectile = kids[0] if kids.size() == 1 else null
	if d != null:
		check(d.kind == "dripdrop" and d.hspd == 0 and d.vspd == 0
				and d.vspd_adj == 1,
			"dp_ ver-1 drip: kind dripdrop, hspd 0 / vspd 0 (Spawner_Drop_update:46-47), gravity 1")
		check(d.xl == 204 and d.yt == 42,
			"dp_ spawn at (xl+4, yt+DROP_YOFF 2) — (204, 42)")
		check(d.control == exp_ctl and d.attack_level == 1,
			"dp_ control = _RAND & 7 from the LFSR slot; Drop atk_lvl 1")
		check(d.is_in_group("goc") and d.is_in_group("enemies"),
			"dp_ the drip occupies a GOC slot")
		# fall: the shared tail accumulates vspd_adj 1 per frame (update_Drop:133)
		var y0 := d.yt
		for i2 in 8:
			d.tick(pl)
		check(d.vspd == 8 and d.yt > y0, "dp_ gravity: vspd == 8 after 8 falling frames")
		# land on the floor (row 14, top 112): the RED drip (control != 0)
		# disintegrates at 242; a BLUE one would ask the (absent) host
		var guard := 400
		while guard > 0 and d._disint < 0 and not d.is_queued_for_deletion():
			d.tick(pl)
			guard -= 1
		check(d._disint >= 0 or d.is_queued_for_deletion(),
			"dp_ the drip resolves on the floor (disint or despawn) within the guard")
	# ver-2: Flame1 drips, TIMING 256 pre-advanced so the first fires at 64
	var sp2 := Spawner.new()
	sp2.kind = "drop"
	sp2.emit_ver = 2
	sp2.solid = sol2
	sp2.solid_w = w
	sp2.solid_h = h
	sp2.position = Vector2(216, 40)
	sp2.set_meta("update_idx", 6)
	host.add_child(sp2)
	var before := host.get_child_count()
	for i3 in 64:
		sp2.tick(pl)
	var kids2 := host.get_children().filter(
		func(c): return c is Projectile and c.kind == "flame1")
	check(host.get_child_count() == before + 1 and kids2.size() == 1,
		"dp_ ver-2 counter pre-advance: the first Flame1 drip fires 64f in (init2:188-191)")
	if kids2.size() == 1:
		var f: Projectile = kids2[0]
		check(f.hspd == 0 and f.vspd == 0 and f.life == 255,
			"dp_ ver-2 drip = Flame1 (obj 238): zero speeds, timer 255 (init_Flame1:5)")
	# H1: Spawner_Drop_update.gml:2-9 -- a dripper whose centre is outside the
	# view (+SPAWN_DIST1 8 + half size 8) and not in the qual_spawn_3a fringe
	# stays inactive: its counter never advances, no drip in 128 ticks.
	var sp3 := Spawner.new()
	sp3.kind = "drop"
	sp3.emit_ver = 1
	sp3.solid = sol2
	sp3.solid_w = w
	sp3.solid_h = h
	sp3.position = Vector2(1000, 40)            # centre x 1008 >= 0 + 480 + 16
	sp3.set_meta("update_idx", 7)
	host.add_child(sp3)
	var before3 := host.get_child_count()
	for i4 in 128:
		sp3.tick(pl)
	check(host.get_child_count() == before3 and sp3.counter == 0 and not sp3._drop_active,
		"dp_ off-view dripper stays inactive: counter 0, no drip (Spawner_Drop_init2.gml:192-209, _update:2-9)")
	GmView.xl = dp_vx
	GmView.yt = dp_vy
	# the landing conversion handshake (dripdrop -> host.dripper_convert)
	var stub := DripStub.new()
	var dd := Projectile.make("dripdrop", 100, 104, 1, w << 3)
	dd.solid = sol2
	dd.solid_w = w
	dd.solid_h = h
	dd.control = 0
	dd.yt = 110                  # centre cell (114>>3 = 14) = the floor row
	stub.add_child(dd)
	dd.tick(pl)
	check(stub.calls == 1 and dd.is_queued_for_deletion() and dd._disint < 0,
		"dp_ BLUE drip lands -> host.dripper_convert once -> silent despawn (:122)")
	var stub2 := DripStub.new()
	stub2.accept = false         # the <6 / 32-slot gates fell through
	var dd2 := Projectile.make("dripdrop", 100, 104, 1, w << 3)
	dd2.solid = sol2
	dd2.solid_w = w
	dd2.solid_h = h
	dd2.control = 0
	dd2.yt = 110
	stub2.add_child(dd2)
	dd2.tick(pl)
	check(stub2.calls == 1 and dd2._disint == 242,
		"dp_ conversion refused (gates) -> disintegrate 242 (:125-129)")
	var dd3 := Projectile.make("dripdrop", 100, 104, 1, w << 3)
	dd3.solid = sol2
	dd3.solid_w = w
	dd3.solid_h = h
	dd3.control = 5
	dd3.yt = 110
	stub.add_child(dd3)
	dd3.tick(pl)
	check(stub.calls == 1 and dd3._disint == 242,
		"dp_ RED drip (control 5) never asks the host -> disintegrate (:3/:125)")

	# --- C1 drip-source 4-tile overdraw (Spawner_Drop_init2 + _draw, dp2_) ----
	# AUTHORED lane: MazIs_077 baked row ts 16 cells [226,227,240,241] ->
	# srcx=(b&15)<<3, srcy=((b>>4)&15)<<3 (init2:10-19).
	var od := Spawner.new()
	od.kind = "drop"
	od.place_px(200, 64)
	od.setup_drip_overdraw("MazIs_077", {}, 0)
	check(od._drip_srcs == [Vector2i(16, 112), Vector2i(24, 112),
			Vector2i(0, 120), Vector2i(8, 120)]
			and od._drip_tex != null
			and od._drip_tex.resource_path.ends_with("ts_DungeonB01.png"),
		"dp2_ authored MazIs_077: ts16 cells 226/227/240/241 -> src px, DungeonB01 art")
	od.free()

	# FALLBACK lane, no solid above: _ts_nums = 3772903665 = $E0E1F0F1 -> bytes E0 E1 F0 F1;
	# dungeon_num 3 -> background 17 (DungeonC01).
	var of := Spawner.new()
	of.kind = "drop"
	of.solid_w = 8
	of.solid_h = 8
	of.solid = PackedInt32Array()
	of.solid.resize(64)                       # all air
	of.place_px(24, 40)                        # xl>>3=3, (yt>>3)-1 = row 4
	of.setup_drip_overdraw("__no_such_scene__", {}, 3)
	check(of._drip_srcs == [Vector2i(0, 112), Vector2i(8, 112),
			Vector2i(0, 120), Vector2i(8, 120)]
			and of._drip_tex.resource_path.ends_with("ts_DungeonC01.png"),
		"dp2_ fallback $E0E1F0F1 decode + dungeon 3 -> ts17 DungeonC01 (init2:24/44/115-122)")
	of.free()

	# FALLBACK solid-above variant: a solid at (col, row-1) OR (col+1, row-1)
	# keeps the low 16 bits and sets the top to $E2E3 (3806527488, init2:25-29) -> bytes
	# E2 E3 F0 F1.
	var ov := Spawner.new()
	ov.kind = "drop"
	ov.solid_w = 8
	ov.solid_h = 8
	ov.solid = PackedInt32Array()
	ov.solid.resize(64)
	ov.solid[4 * 8 + 3] = 1                     # (col 3, row 4) solid = the cell above
	ov.place_px(24, 40)
	ov.setup_drip_overdraw("__no_such_scene__", {}, 3)
	check(ov._drip_srcs == [Vector2i(16, 112), Vector2i(24, 112),
			Vector2i(0, 120), Vector2i(8, 120)],
		"dp2_ solid-above -> $E2E3 top bytes E2/E3 (init2:25-29)")
	ov.free()

	# FALLBACK non-dungeon _Type: dungeon_num 0, _Type 4 -> background 22
	# (DungeonH01) (init2:108-110).
	var ot := Spawner.new()
	ot.kind = "drop"
	ot.solid_w = 8
	ot.solid_h = 8
	ot.solid = PackedInt32Array()
	ot.solid.resize(64)
	ot.place_px(24, 40)
	ot.setup_drip_overdraw("__no_such_scene__", {"extras": ["_Type04"]}, 0)
	check(ot._drip_tex != null
			and ot._drip_tex.resource_path.ends_with("ts_DungeonH01.png"),
		"dp2_ non-dungeon _Type 4 -> ts22 DungeonH01 (init2:108-110)")
	ot.free()

	# cleanup (off-tree queue_free never processes in probes — free manually)
	stub.free()
	stub2.free()
	host.free()
	pl.free()


## main.spawn_enemy_shot stand-in that builds the REAL Projectile (make, then
## owner_go — main.gd's order) so kind/position/speed overrides can be asserted.
class RcFakeMain extends Node:
	var current: Node = null


class ProjShotHost extends Node2D:
	var made: Array = []
	func spawn_enemy_shot(pk: String, x: int, y: int, dir: int, owner: Node = null):
		var pr := Projectile.make(pk, x, y, dir, 512)
		pr.owner_go = owner
		made.append(pr)
		return pr


## W1-B: Spear two-piece draw + thrower palette; Atta / Fokkeru fire Flame2 v1.
## Every literal below is derived from the GML cited beside it.
func _w1b_projectile_checks() -> void:
	print("== W1-B: spear art/palette, Atta/Fokkeru Flame2 ver 1 ==")
	var p1 := "res://assets/enemies/spr_Spear_piece1_0.png"   # sprite 359
	var p2 := "res://assets/enemies/spr_Spear_piece2_0.png"   # sprite 360
	# make("spear"): GOC1_create.gml:46-47 hspd 32*dir / vspd 0; init_Spear.gml:4
	# vspd_adj 2; Spear01 atk_lvl 2 (GameObjectData_Create.gml:1512)
	var sr := Projectile.make("spear", 100, 50, 1, 512)
	check(sr.kind == "spear" and sr.hspd == 32 and sr.vspd == 0 and sr.vspd_adj == 2
			and sr.attack_level == 2,
		"w1b_ make(spear): hspd 32, vspd 0, vspd_adj 2, atk 2 (GOC1_create:46-47, init_Spear:4)")
	check(sr._tex != null and sr._tex.resource_path == p1,
		"w1b_ make(spear) base sprite = dl_sprites[0] 359 spr_Spear_piece1 (init_Spear:2-3), not spr_Rock1")
	# facing 1: spr_L = dl_sprites[1] = 360, spr_R = dl_sprites[0] = 359
	# (init_Spear:5-6); xScale = facing_dir = 1 -> unmirrored (usd_Spear:2-3).
	# Columns: x = xl + 4 (spr 359 origin 4), drawX = x -> spr_L art at local
	# x - 4 - xl = 0, spr_R at drawX + 8 -> local 8 (draw_Spear:5-6).
	var spr_ok := false
	var parts: Array = sr.spear_parts()
	if parts.size() == 2:
		spr_ok = (parts[0][0] as Texture2D).resource_path == p2 and parts[0][1] == 0 \
			and parts[0][3] == false \
			and (parts[1][0] as Texture2D).resource_path == p1 and parts[1][1] == 8 \
			and parts[1][3] == false \
			and parts[0][2] == 1 and parts[1][2] == 1
	check(spr_ok, "w1b_ spear facing +1: L=piece2@(0,1), R=piece1@(8,1), unmirrored (init_Spear:5-6, draw_Spear:5-6)")
	sr.free()
	# facing -1: spr_L = dl_sprites[0] = 359, spr_R = dl_sprites[1] = 360, both
	# xScale -1; origin 4 = half of 8 so the mirrored art keeps its column.
	var sl := Projectile.make("spear", 100, 50, -1, 512)
	spr_ok = false
	parts = sl.spear_parts()
	if parts.size() == 2:
		spr_ok = (parts[0][0] as Texture2D).resource_path == p1 and parts[0][1] == 0 \
			and parts[0][3] == true \
			and (parts[1][0] as Texture2D).resource_path == p2 and parts[1][1] == 8 \
			and parts[1][3] == true \
			and parts[0][2] == 1 and parts[1][2] == 1
	# vertical: drawY = y + DRAW_YOFF 1 (Projectile_init:7) with y = yt + 8
	# (origin 8) -> art top = drawY - 8 = yt + 1 -> local y 1 for both halves
	check(spr_ok, "w1b_ spear facing -1: L=piece1@(0,1), R=piece2@(8,1), both mirrored (xScale = facing_dir)")
	check(sl.hspd == 224, "w1b_ make(spear) facing -1 hspd (32*-1)&255 = 224 (GOC1_create:46)")
	sl.free()
	# spear() = the Moblin throw preset (Moblin_update:39-40 hspd 40*dir, vspd 232
	# + init_Spear:4 vspd_adj 2) draws the same two pieces
	var sp := Projectile.spear(100, 50, 1, 512)
	spr_ok = false
	parts = sp.spear_parts()
	if parts.size() == 2:
		spr_ok = (parts[0][0] as Texture2D).resource_path == p2 \
			and (parts[1][0] as Texture2D).resource_path == p1 and parts[1][1] == 8
	check(spr_ok and sp.hspd == 40 and sp.vspd == 232 and sp.vspd_adj == 2,
		"w1b_ spear(): two pieces + hspd 40 / vspd 232 / adj 2 (Moblin_update:39-40, init_Spear:4)")
	# default palette = Moblin01/Grunt01 PIa = PI_MOB_ORG (GameObjectData_Create:69,1227)
	check(sp._mob_idx == "ORG", "w1b_ spear() default palette ORG (Moblin01 PIa)")
	# a spear() caller that swaps in its own shot art keeps the single-sprite draw
	sp._tex = load("res://assets/enemies/spr_Flame_Small_1a_0.png")
	check(sp.spear_parts().is_empty(), "w1b_ spear() with overridden _tex draws single-sprite (no spear halves)")
	sp.free()
	# Palette: GOC1_create(..., palidx_def) (Moblin_update:37) applies the
	# thrower's palidx_def after init2 (GOC1_create:52-55). Own row before the
	# override: Spear01 PIb = PI_MOB_RED (GameObjectData_Create:70,1512).
	var mb3 := EnemyWalker.make("MoblA", 3)     # Moblin03 PIc = BLU (:71,1229)
	var mb1 := EnemyWalker.make("MoblA", 1)     # Moblin01 PIa = ORG (:69,1227)
	var host := ProjShotHost.new()
	get_root().add_child(host)                  # in-tree: _enter_tree fires
	var s3: Projectile = host.spawn_enemy_shot("spear", 10, 10, 1, mb3)
	check(s3._mob_idx == "RED", "w1b_ unowned spear row palette RED before adopt (Spear01 PIb)")
	host.add_child(s3)
	check(s3._mob_idx == "BLU" and s3.material == mb3.material,
		"w1b_ Moblin v3 spear adopts thrower palette BLU on spawn (GOC1_create:52-55)")
	var s1: Projectile = host.spawn_enemy_shot("spear", 10, 10, -1, mb1)
	host.add_child(s1)
	check(s1._mob_idx == "ORG" and s1.material == mb1.material,
		"w1b_ Moblin v1 spear adopts thrower palette ORG on spawn")
	# Atta (Atta_update.gml:11-18): GOC1_create(x - 4, yt - 4, sign_(_i)) with
	# x = xl + 8 (spr_Atta_1a 16x16 origin 8) -> shot xl = xl + 4; sign_(0) = -1
	# so the left shot comes first; vspd 224 / hspd 16*dir; obj 239 Flame2 ver 1
	# (Atta_init2.gml:12-13).
	var db := _db()
	var at := EnemyEmplace.make(EnemyEmplace.Kind.ATTA, db["Atta01"], 1)
	_wire(at, 200, 80)
	host.add_child(at)
	at.counter = 191                           # +1 before the test (Atta_update.gml:2-9)
	var at_xl := at.xl
	var at_yt := at.yt
	host.made.clear()
	var at_pc := _player_at(spawn.x + 16, spawn.y)
	at._tick_atta(at_pc)
	at_pc.free()
	var atta_ok := host.made.size() == 2
	if atta_ok:
		var a0: Projectile = host.made[0]
		var a1: Projectile = host.made[1]
		atta_ok = a0.kind == "flame2v1" and a1.kind == "flame2v1" \
			and a0.facing == -1 and a1.facing == 1 \
			and a0.xl == at_xl + 4 and a0.yt == at_yt - 4 \
			and a1.xl == at_xl + 4 and a1.yt == at_yt - 4 \
			and a0.hspd == 240 and a1.hspd == 16 and a0.vspd == 224 and a1.vspd == 224
	check(atta_ok, "w1b_ Atta volley: 2x flame2v1 at (xl+4, yt-4), left first, hspd 240/16, vspd 224 (Atta_update:11-18)")
	# Fokkeru (Fokkeru_update.gml:8-16): facing = dir_to_pc (xl < pc.xl -> 1);
	# on !(counter & 63) GOC1_create(xl, yt) of Flame2 ver 1 (Fokkeru_init2:1-4)
	# with vspd 224 / hspd 16*dir, after updateX, before updateY.
	var pl := _player_at(spawn.x + 16, spawn.y)
	var fk := EnemyJumper.make(EnemyJumper.Kind.FOKKERU, db["FokuA"], 1)
	_wire(fk, (spawn.x << 3), ((spawn.y - 3) << 3))
	host.add_child(fk)
	fk.hspd = 0
	fk.vspd = 0
	fk.counter = 63
	var fk_xl := fk.xl
	var fk_yt := fk.yt
	host.made.clear()
	fk._tick_fokkeru(pl)
	var fk_ok := host.made.size() == 1
	if fk_ok:
		var f0: Projectile = host.made[0]
		fk_ok = f0.kind == "flame2v1" and f0.facing == 1 and f0.xl == fk_xl \
			and f0.yt == fk_yt and f0.hspd == 16 and f0.vspd == 224 and f0.vspd_adj == 1
	check(fk_ok, "w1b_ Fokkeru shot: flame2v1 at (xl, yt), facing PC, hspd 16 / vspd 224, adj 1 (Fokkeru_update:10-16, init_Flame2:6)")
	for pr in host.made:
		if is_instance_valid(pr) and pr.get_parent() == null:
			pr.free()
	host.made.clear()
	mb3.free()
	mb1.free()
	pl.free()
	host.free()


## W2-C: dialogue 60 Hz tick, Tyell manager, waterfall masks, crystal holder,
## Eyenocc save-keyed progress. Every literal is GML arithmetic (shown inline),
## never port output.
func _w2c_checks() -> void:
	print("== W2-C: dialogue tick (update_Dialogue sub-states, 60 Hz) ==")
	var gc_keep := GameObj.gcounter1
	# Tick schedule from update_Dialogue.gml (timer-- at the top of every call,
	# :12-15): t1 OPEN0 -> OPEN1 (:36-65); t2 OPEN1 plays _OpenGUI, timer = 2
	# (:66-77); t3 timer 2->1, t4 1->0 + CSTR1 built 1 (:78-111); t5..t8 built
	# 2..5 -> DLG_0; t9 DLG_0 add_char_tmr = dg_DIALOGUE_DELAYS[2,0] =
	# max(10, floor(42*3/5)) = 25 (DialogueWindow_Create:90-116, :326); t10
	# DLG_1 -> TALK1; t11..t35 add_char_tmr 25 -> 0 (:358-365); t36 types char 1
	# and re-arms 3 (row 1); a char every 3+1 = 4 calls; '<' re-arms 6 (row 2 =
	# max(2, floor(11*3/5))) -> next char 7 calls later; '>' re-arms 27 (row 3 =
	# max(8, floor(45*3/5))) -> 28 calls later.
	var db := DialogueBox.new()
	db.open_text("AB<C>D")                 # skip CLOSE
	for i in 100:
		db._process(0.016)                 # render frames: visual only
	check(db._built == 0 and db._pos == 0 and db.snd_log.is_empty(),
		"dlg_ _process without ticks advances nothing (no build, no char, no sound)")
	db._physics_process(0.016)             # same gcounter1 as the open -> no tick
	check(db._state == DialogueBox.St.OPEN0,
		"dlg_ the opening step is not ticked (GM opens after update_menus)")
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
	db._physics_process(0.016)             # gameplay step happened -> one tick
	check(db._state == DialogueBox.St.OPEN1, "dlg_ fallback ticks once per gameplay step")
	db.tick()                              # t2
	check(db.snd_log == PackedStringArray(["_OpenGUI"]), "dlg_ t2: _OpenGUI at OPEN1 (:71-74)")
	for i in 5:
		db.tick()                          # t3..t7
	check(db._built == 4, "dlg_ t7: menu_built_count 4 (t3/t4 timer 2, then +1/call)")
	db.tick()                              # t8
	check(db._built == 5 and db._pos == 0, "dlg_ t8: window built (5), no text yet")
	for i in 27:
		db.tick()                          # t9..t35
	check(db._pos == 0, "dlg_ t35: still 0 chars (DLG_0 + DLG_1 + 25-call open delay)")
	db.tick()                              # t36
	check(db._pos == 1 and db._timer == 3, "dlg_ t36: first char, add_char_tmr 3")
	check(db.snd_log == PackedStringArray(["_OpenGUI", "_TypeChar"]),
		"dlg_ t36: _TypeChar on the typed call (:442-445)")
	for i in 3:
		db.tick()                          # t37..t39
	check(db._pos == 1, "dlg_ t39: 'B' not yet (3 decrement calls)")
	db.tick()                              # t40
	check(db._pos == 2, "dlg_ t40: 'B' (36 + 4)")
	for i in 4:
		db.tick()                          # t41..t44 -> '<' at t44
	check(db._pos == 3 and db._timer == 6, "dlg_ t44: '<' re-arms 6")
	for i in 6:
		db.tick()                          # t45..t50
	check(db._pos == 3, "dlg_ t50: 'C' not yet")
	db.tick()                              # t51
	check(db._pos == 4, "dlg_ t51: 'C' (44 + 7)")
	for i in 4:
		db.tick()                          # '>' at t55
	check(db._pos == 5 and db._timer == 27, "dlg_ t55: '>' re-arms 27")
	for i in 27:
		db.tick()                          # t56..t82
	check(db._pos == 5, "dlg_ t82: 'D' not yet")
	db.tick()                              # t83
	check(db._pos == 6 and db.is_fully_shown(), "dlg_ t83: 'D' (55 + 28), fully typed")
	for i in 3:
		db.tick()                          # t84..t86 run the last delay down
	db.tick()                              # t87 -> ACTN0 (:457)
	check(db._state == DialogueBox.St.ACTN0, "dlg_ t87: last delay spent -> ACTN0")
	db.on_press()
	db.tick()                              # t88: ACTN0 ignores Attack -> ACTN2
	check(db.is_open and db._state == DialogueBox.St.ACTN2,
		"dlg_ t88: a press on the ACTN0 call is ignored (:459-584)")
	db.tick()                              # t89 no press: wait
	check(db.is_open, "dlg_ ACTN2 waits for Attack (_0766 = 1, :666-670)")
	# R-C rewrite (old: "Attack in ACTN2 closes" on the press call). GM: the
	# press only sets CLOS0 (:666-671); t+1 CLOS0 -> DSTR1 (:672-678); t+2..t+7
	# DSTR1 menu_built_count 5 -> 4, 3, 2, 1, 0, -1 -> CLOS1 at -1 (:679-689);
	# t+8 CLOS1 closes + _OpenGUI (:690-766). Open (PC frozen) for 7 more calls.
	db.on_press()
	db.tick()                              # t90 press
	check(db.is_open and db._state == DialogueBox.St.CLOS0 and db._built == 5,
		"dlg_ Attack in ACTN2 sets CLOS0; the box stays open (:666-671)")
	db.tick()                              # t91
	check(db._state == DialogueBox.St.DSTR1 and db._built == 5, "dlg_ t91: CLOS0 -> DSTR1 (:672-678)")
	var shrink: Array = []
	for i in 6:
		db.tick()                          # t92..t97
		shrink.append(db._built)
	check(shrink == [4, 3, 2, 1, 0, -1] and db.is_open and db._state == DialogueBox.St.CLOS1,
		"dlg_ t92..t97: menu_built_count 4,3,2,1,0,-1 then CLOS1 (:679-689; got %s)" % str(shrink))
	var ogui_before := db.snd_log.count("_OpenGUI")
	db.tick()                              # t98
	check(not db.is_open and db.snd_log.count("_OpenGUI") == ogui_before + 1,
		"dlg_ t98 = press + 8: CLOS1 closes with _OpenGUI (:744-765)")
	# TOEND: a press at writ_char_pos 0 only skips the timer (one char, :370
	# `&& writ_char_pos`); a press at pos > 0 types the rest silently and keeps
	# add_char_tmr; a press in the trailing delay skips to ACTN0, NOT a close.
	db.open_text("ABCDE", "TOEND")
	for i in 19:
		db.tick()                          # t1..t19 (open delay running)
	db.on_press()
	db.tick()                              # t20
	check(db._pos == 1 and db._timer == 3, "dlg_ TOEND press at pos 0: one char, delay 3")
	var tc_before := db.snd_log.count("_TypeChar")
	db.on_press()
	db.tick()
	check(db._pos == 5 and db._timer == 3 and db.snd_log.count("_TypeChar") == tc_before,
		"dlg_ TOEND press at pos>0: rest typed, add_char_tmr kept, silent")
	db.on_press()
	db.tick()                              # trailing delay: press -> ACTN0
	check(db.is_open and db._state == DialogueBox.St.ACTN0,
		"dlg_ TOEND press in the trailing delay skips it, does not close")
	db.close()
	# CLOSE: presses during the build are ignored (not TALK1); mid-type dismisses
	db.open_text("ABCDE", "CLOSE")
	for i in 4:
		db.tick()
	db.on_press()
	db.tick()                              # t5 (CSTR1)
	check(db.is_open and db._built == 2, "dlg_ CLOSE press while building is ignored")
	for i in 31:
		db.tick()                          # t36: first char
	# R-C rewrite (old: "CLOSE press mid-type dismisses" on the press call).
	# GM: the press sends TALK1 to ACTN2 with _0766 = 0 (:343-357); t38 ACTN2
	# goes to CLOS0 with no second press (:666-670); t39 CLOS0; t40..t45 DSTR1
	# 5 -> -1; t46 CLOS1 = press + 9.
	db.on_press()
	db.tick()                              # t37
	check(db.is_open and db._state == DialogueBox.St.ACTN2,
		"dlg_ CLOSE press mid-type -> ACTN2 with _0766 = 0 (:343-357)")
	var mid_open: Array = []
	for i in 8:
		db.tick()                          # t38..t45
		mid_open.append(db.is_open)
	db.tick()                              # t46
	check(not mid_open.has(false) and not db.is_open,
		"dlg_ CLOSE press mid-type: shrink, closed on call 46 = press + 9 (ACTN2, CLOS0, 6 DSTR1, CLOS1)")
	# DIALOGUE2 service (NPC_update_2:26): ACTN1 runs the HEART/MAGIC action
	# (:585-601). "AB": A t36, B t40, delay 3 -> t44 ACTN0 (:457), t45 ACTN0 ->
	# ACTN1 (:576-579), t46 ACTN1 runs it -> ACTN2 (:600)
	var actn_calls := [0]
	db.open_service("AB", func(): actn_calls[0] += 1)
	for i in 45:
		db.tick()
	check(actn_calls[0] == 0 and db._state == DialogueBox.St.ACTN1,
		"dlg_ service: no refill while the text types (t45 = ACTN1 pending)")
	db.tick()                              # t46
	check(actn_calls[0] == 1 and db._state == DialogueBox.St.ACTN2,
		"dlg_ service: ACTN1 arms the refill once, on call 46, then ACTN2")
	db.close()
	# CLOSE press mid-text under DIALOGUE2: TALK1 -> ACTN1 (:348-351), so the
	# refill still starts on the next call, then ACTN2 closes without a press
	actn_calls[0] = 0
	db.open_service("ABCDE", func(): actn_calls[0] += 1)
	for i in 36:
		db.tick()                          # t36: first char
	db.on_press()
	db.tick()                              # t37
	check(actn_calls[0] == 0 and db._state == DialogueBox.St.ACTN1, "dlg_ service CLOSE press -> ACTN1")
	db.tick()                              # t38
	check(actn_calls[0] == 1 and db._state == DialogueBox.St.ACTN2, "dlg_ service: refill armed at t38")
	db.tick()                              # t39
	check(db._state == DialogueBox.St.CLOS0, "dlg_ service: ACTN2 -> CLOS0 with _0766 = 0")
	db.close()
	# update_Dialogue.gml:453-456: the saver's jingle on the call that finds the text at its end (t44 for
	# "AB"), none on a CLOSE press before that (:348-351)
	var jingles := [0]
	db.open_service("AB", Callable(), func(): jingles[0] += 1)
	for i in 43:
		db.tick()
	var before: int = jingles[0]
	db.tick()                              # t44
	check(before == 0 and jingles[0] == 1 and db._state == DialogueBox.St.ACTN0,
		"dlg_ saver: the jingle comes with the end of the text, on call 44")
	db.close()
	db.open_service("ABCDE", Callable(), func(): jingles[0] += 1)
	for i in 36:
		db.tick()
	db.on_press()
	for i in 6:
		db.tick()
	check(jingles[0] == 1, "dlg_ saver: no jingle for a box closed before the text is out")
	db.close()
	# NONE: Attack never shortens the delay (:358-365)
	db.open_text("ABCDE", "NONE")
	for i in 36:
		db.tick()
	db.on_press()
	db.tick()                              # t37
	check(db._pos == 1 and db._timer == 2, "dlg_ NONE press: delay still decrements")
	db.close()
	# ZLDA1 (0Z_00_ ending): no window/sounds (:19-29); char delay row 4 = 16,
	# 0 after a space (:414-425) -> A t36, B t53 (36+17), ' ' t70, C t71; then
	# it never leaves TALK1 (:449-452).
	db.snd_log.clear()
	db.open_text("AB C", "NONE", DialogueBox.ZLDA1)
	for i in 52:
		db.tick()
	check(db._pos == 1, "dlg_ ZLDA1 t52: 1 char")
	db.tick()
	check(db._pos == 2, "dlg_ ZLDA1 t53: 'B' (36 + 16 + 1)")
	for i in 17:
		db.tick()                          # t70 = ' '
	check(db._pos == 3 and db._timer == 0, "dlg_ ZLDA1 t70: space re-arms 0")
	db.tick()
	check(db._pos == 4, "dlg_ ZLDA1 t71: 'C' right after the space")
	for i in 100:
		db.tick()
	db.on_press()
	db.tick()
	check(db.is_open and db._state == DialogueBox.St.TALK1 and db.snd_log.is_empty(),
		"dlg_ ZLDA1 stays in TALK1, silent, never closes itself")
	db.close()
	check(db.snd_log.is_empty(), "dlg_ ZLDA1 close plays no _OpenGUI (gui_window_can_draw 0)")
	# ZLDA2: 12 per char (:434-437) -> A t36, B t49
	db.snd_log.clear()
	db.open_text("AB", "TOEND", DialogueBox.ZLDA2)
	for i in 48:
		db.tick()
	check(db._pos == 1, "dlg_ ZLDA2 t48: 1 char")
	db.tick()
	check(db._pos == 2 and db.snd_log.is_empty(), "dlg_ ZLDA2 t49: 'B' (36 + 13), silent")
	db.close()
	# The sign of Rauru (00_00_, init_data_dialogue.gml:525) begins with a blank, and
	# update_Dialogue.gml cuts nothing: it is typed like a letter, with its sound, and stands there.
	db.snd_log.clear()
	db.open_text(" WELCOME<__ TO<_ RAURU")
	for i in 36:
		db.tick()
	check(db._pos == 1 and db._lines_out[0] == " " and db.snd_log == PackedStringArray(["_OpenGUI", "_TypeChar"]),
		"dlg_ sign t36: the blank in front is typed")
	db.reveal_all()
	check(db._lines_out == PackedStringArray([" WELCOME", "   TO", "  RAURU"]), "dlg_ sign: the blanks stand in front of the words")
	db.close()
	# Hylian tablet + BOOK: the translate beat runs AT ACTN0, no press
	# (:567-574): H t36, Y t40, delay to t43, t44 -> ACTN0, t45 chord + timer
	# 32 -> CSTR1; t77 CSTR1 (timer 0, built stays 5) -> DLG_0; t78 DLG_0 picks
	# ver 'B' + delay 25; t79 DLG_1; t80..t104 delay; t105 first 'B' char.
	var items_keep := Player.items
	Player.items |= 1024
	db.snd_log.clear()
	db.open_tablet("HY", "ALT")
	for i in 45:
		db.tick()
	check(db.snd_log == PackedStringArray(["_OpenGUI", "_TypeChar", "_TypeChar",
			"_WalkWater02", "_CursorSpellMenu", "_CursorSpellMenu"]),
		"dlg_ Hylian + BOOK: chord at ACTN0 (t45) with no press")
	for i in 59:
		db.tick()                          # t46..t104
	check(db._raw == "ALT" and not db._hy_page and db._pos == 0,
		"dlg_ t104: translated page loaded, still in its 25-call delay")
	db.tick()
	check(db._pos == 1, "dlg_ t105: translated text starts")
	db.close()
	Player.items = items_keep
	db.free()
	GameObj.gcounter1 = gc_keep

	print("== W2-C: TyellManager runs every frame (TyellManager_update:9-57) ==")
	var keep_items := Player.items
	Player.items = 0
	# pump timer: update_GameObjectMgr.gml:42-45 decrements `timer` before
	# scr_step in EVERY state -> IDL1 (128, Tyell_init1:20) runs down while idle
	var tyi := EnemyTyell.make(1)
	_wire(tyi, 300, 300)
	var pfar := _player_at(38, 40)
	pfar.xl = 3000
	pfar.yt = 3000
	for i in 10:
		tyi.tick(pfar)
	check(tyi.state == EnemyTyell.St.IDLE and tyi.timer == 118,
		"ty_ IDL1 timer runs down while idle: 128 - 10 = 118")
	# timer 1 + countdown 0 + in range: decrement to 0, then COUNTDOWN's
	# `if (timer) break` passes on the SAME call (Tyell_update:73)
	pfar.xl = tyi.xl
	pfar.yt = tyi.yt + 100
	tyi.state = EnemyTyell.St.COUNTDOWN
	tyi.countdown = 0
	tyi.timer = 1
	tyi.tick(pfar)
	check(tyi.state == EnemyTyell.St.ATK1, "ty_ timer 1 -> launches on that call")
	# point_distance <= 256 is exact: dx 256, dy 1 -> sqrt(65537) > 256
	pfar.xl = tyi.xl - 256                 # (xl+8) - (pc.xl+8) = 256
	pfar.yt = tyi.yt + 8 - 16 - 1          # (yt+8) - (pc.yt+16) = 1
	check(not tyi._in_agro(pfar), "ty_ d = sqrt(256^2+1) is outside AGRO_DIST 256")
	pfar.yt = tyi.yt + 8 - 16              # dy 0 -> d = 256
	check(tyi._in_agro(pfar), "ty_ d = 256 is inside (<=)")
	tyi.free()
	# manager with brick 0 IN FLIGHT: brick 1 (idle, on-screen, in range) is
	# promoted the same frame — the manager does not wait on group[0]
	var tyhost := Node2D.new()
	get_root().add_child(tyhost)
	var pm := _player_at(38, 40)
	var b0 := EnemyTyell.make(1)
	var b1 := EnemyTyell.make(1)
	for b in [b0, b1]:
		b.solid = grid
		b.solid_w = gw
		b.solid_h = gh
		b.add_to_group("tyells")
		tyhost.add_child(b)
	b0.place_px(pm.xl + 64, pm.yt - 48)
	b1.place_px(pm.xl - 64, pm.yt - 48)
	b0.state = EnemyTyell.St.ATK1          # launched: flying toward its line-up
	b0.vspd = 16
	check(b1._on_screen(pm) and b1._in_agro(pm), "ty_ brick 1 is a valid candidate")
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
	b0.tick(pm)                            # first brick this frame runs the manager
	check(b1.state == EnemyTyell.St.COUNTDOWN,
		"ty_ manager promotes brick 1 while brick 0 is in flight")
	b1.tick(pm)
	check(b1.state == EnemyTyell.St.COUNTDOWN and EnemyTyell._mgr_gc == GameObj.gcounter1,
		"ty_ manager ran once this frame (guard keyed on gcounter1)")
	# Activated_MAX 1: with brick 1 counting down in range, nothing else arms
	var b2 := EnemyTyell.make(1)
	b2.solid = grid
	b2.solid_w = gw
	b2.solid_h = gh
	b2.add_to_group("tyells")
	tyhost.add_child(b2)
	b2.place_px(pm.xl, pm.yt - 64)
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
	b0.tick(pm)
	check(b2.state == EnemyTyell.St.IDLE, "ty_ Activated_MAX 1 - 1 countdown = 0 slots")
	tyhost.free()
	pm.free()
	pfar.free()
	Player.items = keep_items
	GameObj.gcounter1 = gc_keep

	print("== W2-C: waterfall completion masks (Cutscene_CreateWaterfall_update:55-87) ==")
	var sk_keep := Player.skills
	var sp_keep := Player.spells_learned
	var it_keep := Player.items
	Player.skills = 0
	Player.spells_learned = 0
	Player.items = 0
	var cw := CutsceneWaterfall.new()
	var we := GameObj.new()
	we.react_sword = 4                     # hurt only by the downthrust bit
	we.react_proj = 0
	cw.enemies_override = [we]
	# _ATK_BITS = 3 without f.skills & 1 -> 4 & 3 = 0 -> does not block
	check(not cw._has_any_threat(), "wf_ downthrust-only enemy, skill missing: no block")
	Player.skills = 1                      # _ATK_BITS = 3 | 4 -> 4 & 7 = 4
	check(cw._has_any_threat(), "wf_ downthrust-only enemy, skill owned: blocks")
	Player.skills = 0
	check(CutsceneWaterfall.blocks_completion(1, 0), "wf_ plain-stab bit 1 always blocks")
	# vul 1, SOLID 1: no item 32768 -> vul &= ~SOLID = 0; with it -> 1
	check(not CutsceneWaterfall.blocks_completion(0x0101, 0), "wf_ SOLID bit w/o item 32768: no block")
	Player.items = 32768
	check(CutsceneWaterfall.blocks_completion(0x0101, 0), "wf_ SOLID bit with item 32768: blocks")
	Player.items = 0
	check(not CutsceneWaterfall.blocks_completion(0, 2), "wf_ react_proj 2 w/o FIRE (16): no block")
	Player.spells_learned = 16
	check(CutsceneWaterfall.blocks_completion(0, 2), "wf_ react_proj 2 with FIRE: blocks")
	check(CutsceneWaterfall.blocks_completion(0, 1), "wf_ react_proj 1 always blocks")
	cw.free()
	we.free()
	Player.skills = sk_keep
	Player.spells_learned = sp_keep
	Player.items = it_keep

	_crystal_rite()

	print("== R-C: waterfall counts every Enemy with state != 0 (CHECK0/CHECK1) ==")
	# Cutscene_CreateWaterfall_update.gml:12-23 (CHECK0) and :45-49 (CHECK1)
	# test `with (Enemy) if (state)`: state_EXPLODE / state_DROP are nonzero,
	# so a dying enemy still counts until it is destroyed (state 0).
	var cwr := CutsceneWaterfall.new()
	var wex := GameObj.new()
	wex.react_sword = 1                    # plain-stab bit: always hurtable
	wex.dstate = GameObj.DState.EXPLODE
	cwr.enemies_override = [wex]
	check(cwr._has_any_threat(), "wf_ EXPLODE enemy still blocks (state != 0, :47-49)")
	wex.dstate = GameObj.DState.DROP
	check(cwr._has_any_threat(), "wf_ DROP enemy still blocks (state != 0)")
	var wnt := GameObj.new()               # react 0/0: never a CHECK1 threat
	wnt.react_sword = 0
	wnt.react_proj = 0
	cwr.enemies_override = [wnt]
	check(cwr._any_enemy_live() and not cwr._has_any_threat(),
		"wf_ CHECK0 sees any live Enemy (:12-23); CHECK1 needs a hurtable one")
	cwr.free()
	wex.free()
	wnt.free()

	print("== R-C: torch FIRE strike + global flicker (TorchA_update/udp/draw) ==")
	var gct_keep := GameObj.gcounter1
	var its_keep := Player.items
	Player.items = 0
	var tpc := Player.new()
	tpc.xl = 100
	tpc.yt = 100
	tpc.ogr = 0
	tpc.behavior = Player.Behavior.IDLE
	var tf := Torch.new()
	tf.position = Vector2(300, 120)
	var tfl := PlayerFlame.new()
	tfl.setup(304, 130, 1)
	# GOB_body_collide_pc_proj.gml:25-29: cs |= 64 + damage_gob, which sets
	# stun_timer = STUN_DURATION1 48 (damage_gob.gml:7, init_vars_go_2a.gml:2)
	# and plays _StrikeEnemy (:33)
	check(tf.ignition_check(tpc, [tfl], [], [], []) and (tf.cs & 64) != 0
		and tf.stun_timer == 48,
		"tc_ FIRE on the torch BodyHB runs damage_gob: cs&64, stun_timer 48 (_StrikeEnemy)")
	tf._ignite(true)                       # TorchA_update.gml:52-54 Torch_ignite
	check(tf.is_lit and tf.stun_timer == 0, "tc_ Torch_ignite zeroes stun_timer (Torch_ignite.gml:5)")
	# TorchA_init1.gml:10 fire_xscale 1; the ignition frame runs no udp
	check(tf.fire_xscale == 1, "tc_ fire_xscale starts at 1 (TorchA_init1.gml:10)")
	var tf2 := Torch.new()
	tf2.position = Vector2(340, 120)
	tf2._ignite(false)
	GameObj.gcounter1 = 4
	tf.tick(tpc)
	tf2.tick(tpc)
	check(tf.fire_xscale == 1 and tf2.fire_xscale == 1,
		"tc_ counter1 & 4 set -> fire_xscale = sign_(4) = 1 (TorchA_udp.gml:2)")
	GameObj.gcounter1 = 8
	tf.tick(tpc)
	tf.tick(tpc)                           # extra per-torch ticks do not matter
	tf2.tick(tpc)
	check(tf.fire_xscale == -1 and tf2.fire_xscale == -1,
		"tc_ counter1 & 4 clear -> sign_(0) = -1, shared by every torch (global counter)")
	tf.free()
	tf2.free()
	tfl.free()
	tpc.free()
	GameObj.gcounter1 = gct_keep
	Player.items = its_keep

	print("== W2-C: Eyenocc progress follows the save file (Eyenocc_init2:34) ==")
	var ey_keep: Dictionary = SaveGame.eyenocc.duplicate(true)
	SaveGame.eyenocc = {}
	SaveGame.set_eyenocc_seq("W2C_EYE", 0, 0x21)
	var ge := PackedInt32Array()
	ge.resize(40 * 40)
	var ey1 := Eyenocc.make({"sequence": "086B_1852_2040_"}, "W2C_EYE", 0)
	ey1.solid = ge
	ey1.solid_w = 40
	ey1.solid_h = 40
	ey1.place_px(64, 64)
	check(ey1.sequence_num == 0x21, "ey_ file A: resumes at its saved 0x21")
	ey1.free()
	SaveGame.eyenocc = {}                  # another file loaded (load_save replaces the map)
	var ey2 := Eyenocc.make({"sequence": "086B_1852_2040_"}, "W2C_EYE", 0)
	ey2.solid = ge
	ey2.solid_w = 40
	ey2.solid_h = 40
	ey2.place_px(64, 64)
	check(ey2.sequence_num == 0, "ey_ file B (no record): fresh eye, not file A's 0x21")
	ey2.free()
	SaveGame.set_eyenocc_seq("W2C_EYE", 0, 0x11)
	var ey3 := Eyenocc.make({"sequence": "086B_1852_2040_"}, "W2C_EYE", 0)
	ey3.solid = ge
	ey3.solid_w = 40
	ey3.solid_h = 40
	ey3.place_px(64, 64)
	check(ey3.sequence_num == 0x11, "ey_ same session, record changed: follows the save (0x11)")
	ey3.free()
	SaveGame.eyenocc = ey_keep



## W2-D: GM projectile BodyHB, alternate-frame collision, dl_goc1 slots and
## view-edge despawn. Literals from the GML arithmetic in each comment.
func _w2d_projectile_checks() -> void:
	print("== W2-D: projectile BodyHB / alternate frame / GOC slots / view despawn ==")
	var gc_keep := GameObj.gcounter1
	var gv_keep := [GmView.xl, GmView.yt, GmView.w, GmView.h]
	# --- BodyHB per kind: update_body_hb.gml (xl + xoff, yt + yoff, w, h) ---
	# row 48 = (3 + HB_ADJ_X 0 + _ADJ -1, 7, 3 + HB_ADJ_W 1, 2 + HB_ADJ_H 1)
	#        = (2, 7, 4, 3)   (init_body_hb_data.gml:178-182, g_Create:256-259)
	# row 49 = (2, 7, 10 + 1, 2 + 1) = (2, 7, 11, 3)          (:183-186)
	# row 80 = centre (8, 8), w 0, h 0, r 7                    (:203-207)
	# at (xl 100, yt 50): row 48 -> [102, 57, 4, 3, 0]; Spear -> [102, 57, 11, 3, 0]
	for bk in ["rock1", "rock2", "fireball1", "flame1", "flame2v1", "boomerang",
			"soundwave", "bullet1", "bullet2", "axe", "mace1", "swordbeam_e", "dripdrop"]:
		var bp := Projectile.make(bk, 100, 50, 1, 512)
		check(bp.body_hb() == [102, 57, 4, 3, 0],
			"w2d_ %s BodyHB row 48 at (100,50) = [102,57,4,3,0] (got %s)" % [bk, str(bp.body_hb())])
		bp.free()
	var bsp := Projectile.make("spear", 100, 50, 1, 512)
	check(bsp.body_hb() == [102, 57, 11, 3, 0],
		"w2d_ spear BodyHB row 49 = [102,57,11,3,0] (Spear01 HB 49; got %s)" % str(bsp.body_hb()))
	bsp.free()
	var bsw := Projectile.spear(100, 50, 1, 512)
	bsw._tex = null                              # Helmethead's swapped shot
	check(bsw.body_hb() == [102, 57, 4, 3, 0],
		"w2d_ spear() with swapped art = Bullet1/Fireball2 row 48 (Helmethead_init2:23, Barba_init2:17)")
	bsw.free()
	# SpikeBall1 v2: port (xl, yt) = GM centre - (4,4) -> GM xl = 36 - 4 = 32,
	# centre = (32 + 8, 96 + 8) = (40, 104), r 7
	var beb := Projectile.make("energyball", 36, 100, -1, 512)
	check(beb.body_hb() == [40, 104, 0, 0, 7],
		"w2d_ energyball BodyHB row 80 = circle (40,104) r7 (got %s)" % str(beb.body_hb()))
	beb.free()

	# --- GO_can_collide_this_frame.gml:1 ---
	check(Projectile.can_collide_this_frame(1, 0) and not Projectile.can_collide_this_frame(1, 1)
			and Projectile.can_collide_this_frame(0, 1) and not Projectile.can_collide_this_frame(0, 0)
			and Projectile.can_collide_this_frame(-1, 2),
		"w2d_ odd slot collides on even counter1, even slot on odd; -1 & 1 = 1 (odd rule)")

	# --- slot allocation: lowest free index (avail_uidx_goc.gml:1-24) ---
	# no earlier check leaves a shot in the tree -> slots 0, 1 in order
	var sa := Projectile.make("rock1", 0, 0, 1, 512)
	get_root().add_child(sa)
	var sb := Projectile.make("rock1", 0, 0, 1, 512)
	get_root().add_child(sb)
	check(sa.update_idx == 0 and sb.update_idx == 1,
		"w2d_ shots take the lowest free slot in creation order (0, 1; got %d, %d)" % [sa.update_idx, sb.update_idx])
	sa.queue_free()                              # state = 0 frees the slot NOW
	check(Projectile.avail_uidx_goc(32) == 0,
		"w2d_ a despawned shot's slot is free the same frame (avail_uidx_goc.gml:20 !state)")
	var sc := Projectile.make("rock1", 0, 0, 1, 512)
	get_root().add_child(sc)
	check(sc.update_idx == 0, "w2d_ the next shot reuses the freed lowest slot 0 (got %d)" % sc.update_idx)
	sa.free()
	sb.free()
	sc.free()

	# --- PC collisions through BodyHB, on the right parity ---
	GmView.xl = 0
	GmView.yt = 0
	GmView.w = 480
	GmView.h = 270
	Player.items = 0
	Player.spells_active = 0
	Player.hp = Player.HP_MAX
	var cpl := Player.new()
	cpl.xl = 100
	cpl.yt = 100                                 # body row 26 (1,0,14,30) ->
	cpl.x_scale = 1                              # (101,100,14,30); shield
	GameInput.held = 0                           # (113,102,5,12)
	# [xl, yt, hit]: rock1 BodyHB x = xl+2..xl+5, y = yt+7..yt+9
	#   (95, 110): x 97..100 vs body 101.. -> 97 + 4 > 101 false: miss although
	#              the old 8x16 box (95..102) overlapped
	#   (96, 110): 98 + 4 > 101 -> hit
	#   (100, 85): y 92..94 -> 92 + 3 > 100 false: miss although the old box
	#              (85..100) reached y 100 (the head graze)
	#   (100, 91): y 98..100 -> 98 + 3 > 100 -> hit
	for cc in [[95, 110, false], [96, 110, true], [100, 85, false], [100, 91, true]]:
		cpl.iframes_timer = 0
		cpl.stun_timer = 0
		cpl.dead_flag = false
		Player.hp = Player.HP_MAX
		cpl.xl = 100                         # re-seat (a hit can move the PC)
		cpl.yt = 100
		var cr := Projectile.make("rock1", int(cc[0]), int(cc[1]), 1, 512)
		cr.hspd = 0
		get_root().add_child(cr)
		GameObj.gcounter1 = 0 if (cr.update_idx & 1) else 1
		cr.tick(cpl)
		check((cpl.iframes_timer > 0) == bool(cc[2]) and cr.is_queued_for_deletion() == bool(cc[2]),
			"w2d_ rock1 at (%d,%d) vs PC body (101,100,14,30): hit=%s (BodyHB, not the 8x16 box)"
				% [int(cc[0]), int(cc[1]), str(cc[2])])
		cr.free()
	# parity: an overlapping shot on the WRONG frame does nothing, then hits
	# on its own frame (Projectile_collision_1a.gml:9-12)
	cpl.iframes_timer = 0
	cpl.stun_timer = 0
	cpl.dead_flag = false
	Player.hp = Player.HP_MAX
	cpl.xl = 100
	cpl.yt = 100
	# take slots until one even and one odd shot exist (lowest-free order)
	var par_shots: Array = []
	var p_even: Projectile = null
	var p_odd: Projectile = null
	while (p_even == null or p_odd == null) and par_shots.size() < 32:
		var px := Projectile.make("rock1", 96, 110, 1, 512)
		px.hspd = 0
		get_root().add_child(px)
		par_shots.append(px)
		if (px.update_idx & 1) == 0 and p_even == null:
			p_even = px
		elif (px.update_idx & 1) == 1 and p_odd == null:
			p_odd = px
	check(p_even != null and p_odd != null,
		"w2d_ shots on an even and an odd slot (%s)" % str(par_shots.map(func(q): return q.update_idx)))
	GameObj.gcounter1 = 6                         # even frame: only the odd slot
	p_even.tick(cpl)
	check(cpl.iframes_timer == 0 and not p_even.is_queued_for_deletion(),
		"w2d_ even slot %d skips collision on even counter1 6" % p_even.update_idx)
	p_odd.tick(cpl)
	check(cpl.iframes_timer > 0 and p_odd.is_queued_for_deletion(),
		"w2d_ odd slot %d hits on even counter1 6" % p_odd.update_idx)
	cpl.iframes_timer = 0
	cpl.stun_timer = 0
	cpl.dead_flag = false
	Player.hp = Player.HP_MAX
	cpl.xl = 100
	cpl.yt = 100
	GameObj.gcounter1 = 7                         # odd frame: the even slot hits
	p_even.tick(cpl)
	check(cpl.iframes_timer > 0 and p_even.is_queued_for_deletion(),
		"w2d_ even slot %d hits on odd counter1 7" % p_even.update_idx)
	for q in par_shots:
		q.free()
	# react_body PBa1 = 1 (Flame1, GameObjectData_Create.gml:1444): the flame
	# survives the body hit (Projectile_collision_1a.gml:74-77)
	cpl.iframes_timer = 0
	cpl.stun_timer = 0
	cpl.dead_flag = false
	Player.hp = Player.HP_MAX
	cpl.xl = 100
	cpl.yt = 100
	var fp := Projectile.make("flame1", 96, 110, 1, 512)
	fp.hspd = 0
	fp.vspd = 255                                # +adj 1 -> 0: stays put
	get_root().add_child(fp)
	GameObj.gcounter1 = 0 if (fp.update_idx & 1) else 1
	fp.tick(cpl)
	check(cpl.iframes_timer > 0 and not fp.is_queued_for_deletion(),
		"w2d_ Flame1 (react_body 1) hurts the PC and keeps burning")
	fp.free()
	# SpikeBall1 radius row: rectInCirc vs the PC body (101,100,14,30). Centre
	# (96,95): corner (101,100) dist^2 = 25 + 25 = 50 >= 49 -> miss (its 14x14
	# bbox would overlap); centre (97,96): 16 + 16 = 32 < 49 -> hit.
	for ec in [[96, 95, false], [97, 96, true]]:
		cpl.iframes_timer = 0
		cpl.stun_timer = 0
		cpl.dead_flag = false
		Player.hp = Player.HP_MAX
		cpl.xl = 100                         # re-seat (a hit can move the PC)
		cpl.yt = 100
		var ce := Projectile.make("energyball", int(ec[0]) - 4, int(ec[1]) - 4, -1, 512)
		ce.hspd = 0
		ce.vspd = 0
		get_root().add_child(ce)
		GameObj.gcounter1 = 0 if (ce.update_idx & 1) else 1
		ce.tick(cpl)
		check((cpl.iframes_timer > 0) == bool(ec[2]),
			"w2d_ energyball centre (%d,%d) r7 vs PC body corner: hit=%s (rectInCirc)" % [int(ec[0]), int(ec[1]), str(ec[2])])
		ce.free()
	cpl.free()

	# --- view-edge despawn (GO_update_ocs + Projectile_update_1a.gml:8-18) ---
	# 8x16 shot, x = xl + 4: off-left when x + 4 <= viewXL, off-right when
	# x - 4 >= viewXR (all five samples off). View xl 100, w 480 -> XR 580:
	#   xl 93 stays (x + 4 = 101 > 100), xl 92 goes (100 <= 100)
	#   xl 579 stays (x - 4 = 579 < 580), xl 580 goes (580 >= 580)
	# vertical, view yt 0 h 270 -> _YT = -8, _YB = 278 (:38-39), y = yt + 8:
	#   yt 277 stays (y - 8 = 277 < 278), yt 278 goes (all of 128/32/64 set)
	#   yt -23 stays (y + 8 = -7 > -8), yt -24 goes (-8 <= -8)
	GmView.xl = 100
	GmView.yt = 0
	for dc in [[93, 100, false], [92, 100, true], [579, 100, false], [580, 100, true],
			[300, 277, false], [300, 278, true], [300, -23, false], [300, -24, true]]:
		var dsh := Projectile.make("bullet2", int(dc[0]), int(dc[1]), 1, 512)
		dsh.hspd = 0
		dsh.vspd = 0
		dsh.tick(null)
		check(dsh.is_queued_for_deletion() == bool(dc[2]),
			"w2d_ bullet2 at (%d,%d), view (100,0,480,270): despawn=%s" % [int(dc[0]), int(dc[1]), str(dc[2])])
		dsh.free()
	# Flame2 (despawn_offscreen_hor = 0, init_Flame2.gml:5): horizontally off
	# the view it lives on (Projectile_update_1a.gml:15 needs !ocsV1); a
	# vertical exit still despawns it
	for fc in [[580, 100, false], [92, 100, false], [300, 278, true]]:
		var f2 := Projectile.make("flame2v1", int(fc[0]), int(fc[1]), 1, 512)
		f2.hspd = 0
		f2.vspd = 255                            # +adj 1 -> 0
		f2.tick(null)
		check(f2.is_queued_for_deletion() == bool(fc[2]),
			"w2d_ flame2v1 at (%d,%d): despawn=%s (vertical-only rule)" % [int(fc[0]), int(fc[1]), str(fc[2])])
		f2.free()
	var hf_bolo := Projectile.make("bolo", 0, 0, 1, 512)
	var hf_rb := Projectile.make("risingbubble", 0, 0, 1, 512)
	var hf_bm := Projectile.make("boomerang", 0, 0, 1, 512)
	check(not hf_bolo.despawn_offscreen_hor and not hf_rb.despawn_offscreen_hor
			and hf_bm.despawn_offscreen_hor,
		"w2d_ hor flag: Bolo/RisingBubble 0 (init_Bolo:4, init_RisingBubble:10), default 1 (init_vars_goc_1a:8)")
	hf_bolo.free()
	hf_rb.free()
	hf_bm.free()
	# Drop (update_Drop.gml:136-143): despawn when !ocsH1 or yt + 8 >
	# cam_yb_max(). Room 256 tall, 1 page: cam_yt_max = min(256, 256 - 8) - 270
	# = -22 -> cam_yb_max = 248. yt 240 stays (248 > 248 false), 241 goes.
	GmView.room_start(512, 256, 0)
	GmView.xl = 0
	GmView.yt = -22
	for rc in [[240, false], [241, true]]:
		var dr := Projectile.make("dripdrop", 100, int(rc[0]), 1, 512)
		dr.vspd = 255                            # +adj 1 -> 0: yt stays
		dr.tick(null)
		check(dr.yt == int(rc[0]) and dr.is_queued_for_deletion() == bool(rc[1]),
			"w2d_ drip at yt %d vs cam_yb_max 248: despawn=%s" % [dr.yt, str(rc[1])])
		dr.free()
	GmView.xl = int(gv_keep[0])
	GmView.yt = int(gv_keep[1])
	GmView.w = int(gv_keep[2])
	GmView.h = int(gv_keep[3])
	GameObj.gcounter1 = gc_keep
	check(Projectile.avail_uidx_goc(32) == 0, "w2d_ no shot left holding a dl_goc1 slot")


## R-A: react_shield with g.mod_REFLECT_more_obj = 1, the reverse semantics,
## Projectile_collision_2a, PC flame/beam pushback, the post-move boomerang
## catch. Literals from the GML arithmetic in each message.
func _ra_projectile_checks() -> void:
	print("== R-A: REFLECT reverse / collision_2a / PC-proj pushback / boomerang catch ==")
	var gc_keep := GameObj.gcounter1
	var gv_keep := [GmView.xl, GmView.yt, GmView.w, GmView.h]
	var items_keep := Player.items
	var spells_keep := Player.spells_active
	GmView.xl = 0
	GmView.yt = 0
	GmView.w = 480
	GmView.h = 270
	# --- the data_go_prop3 values the shipped build ends with -------------
	# PSa2 65537, PSa4 65793, PSa5 131329, PSb2 65538, PSc3 1028
	# (GameObjectData_Create.gml:79-94); mod_REFLECT_more_obj = 1
	# (init_mod_control_props.gml:83) ORs in PSc3 for Axe (:1362), Bullet1
	# (:1386, :1390), Bullet2 (:1400), Fireball1 (:1418, :1422), Mace1 (:1461),
	# Mace2 (:1471), Rock2 (:1495); SwordBeam is PSb2 (:1528)
	var rs_want := {"axe": 131329 | 1028, "mace1": 131329 | 1028, "mace2": 131329 | 1028,
		"bullet1": 65537 | 1028, "bullet1v2": 65537 | 1028, "bullet2": 65537 | 1028,
		"fireball1": 65793 | 1028, "rock2": 65538 | 1028, "swordbeam_e": 65538,
		"bolo": 131329, "rock1": 65537, "rock3": 65793, "boomerang": 65538,
		"spear": 65538, "energyball": 65538, "soundwave": 66565, "dripdrop": 65793}
	for k in rs_want:
		check(int(Projectile.REACT_SHIELD.get(k, -1)) == int(rs_want[k]),
			"ra_ react_shield %s = %d (got %d)" % [k, int(rs_want[k]), int(Projectile.REACT_SHIELD.get(k, -1))])
	var cpl := Player.new()
	cpl.x_scale = 1
	GameInput.held = 0                           # shield (xl+13, yt+2, 5, 12)
	# --- REFLECT reverse for every kind the mod made reversible ----------
	# PC (100,100) facing right -> shield (113,102,5,12). Shot (112,100):
	# BodyHB (114,107,4,3) overlaps it. hspd 240 (-16), facing -1, vspd 6,
	# vspd_adj 1 -> collision_1a:33-41: facing 1, vspd 0, vspd_adj 0, hspd =
	# max(16, 32) * sign_(116 >= 108) = 32
	Player.spells_active = 32
	Player.items = 0
	for rk in ["axe", "mace1", "mace2", "bullet1", "bullet1v2", "bullet2", "fireball1", "rock2"]:
		cpl.xl = 100
		cpl.yt = 100
		var rp := Projectile.make(rk, 112, 100, -1, 512)
		get_root().add_child(rp)
		rp.hspd = 240
		rp.facing = -1
		rp.vspd = 6
		rp.vspd_adj = 1
		GameObj.gcounter1 = 0 if (rp.update_idx & 1) else 1
		rp._collision_1a(cpl)
		check(rp.reflected and rp.collided_shield and rp.facing == 1 and rp.vspd == 0
				and rp.vspd_adj == 0 and rp.hspd == 32 and rp._disint < 0,
			"ra_ %s under REFLECT reverses: facing -1 -> 1, vspd/vspd_adj 0, hspd 32 (got f%d v%d a%d h%d)"
				% [rk, rp.facing, rp.vspd, rp.vspd_adj, rp.hspd])
		rp.free()
	# away = -1: PC facing left -> shield (98,102,5,12); shot (96,100) BodyHB
	# (98,107,4,3), x = 100 < pc.x 108 -> hspd byte(32 * -1) = 224, facing 1 -> -1
	cpl.x_scale = -1
	var rl := Projectile.make("bullet2", 96, 100, 1, 512)
	get_root().add_child(rl)
	rl.hspd = 16
	rl.facing = 1
	GameObj.gcounter1 = 0 if (rl.update_idx & 1) else 1
	rl._collision_1a(cpl)
	check(rl.reflected and rl.facing == -1 and rl.hspd == 224,
		"ra_ bullet2 reflected left of the PC: hspd byte(32 * -1) = 224, facing -1 (got h%d f%d)" % [rl.hspd, rl.facing])
	rl.free()
	# facing is NEGATED, not set from the push side (:36 vs :41): a shot facing
	# +1 on the PC's right (shield (113,102,5,12), x 116 >= 108) ends facing -1
	# although hspd is +32
	cpl.x_scale = 1
	cpl.xl = 100
	var rf := Projectile.make("bullet2", 112, 100, 1, 512)
	get_root().add_child(rf)
	rf.hspd = 16
	rf.facing = 1
	GameObj.gcounter1 = 0 if (rf.update_idx & 1) else 1
	rf._collision_1a(cpl)
	check(rf.reflected and rf.facing == -1 and rf.hspd == 32,
		"ra_ reverse negates facing_dir (1 -> -1) while hspd follows sign_(x >= pc.x) = +32 (got f%d h%d)"
			% [rf.facing, rf.hspd])
	rf.free()
	cpl.x_scale = 1
	# --- the same shield hit without REFLECT / with only LV2 ---------------
	# [kind, spells, items, want]: Axe $020505 all conditional -> passes
	# without REFLECT/LV2, disintegrates with LV2; Bullet2 $010405 -> s1 = 1:
	# disintegrates; Rock2 $010406 -> s1 = 2: bounces (hspd byte(8 * -facing)
	# = 8, vspd 248); SwordBeam $010002 -> bounces with or without REFLECT
	# (no reverse bit); Fireball1 $010505 + LV2 -> disintegrates
	for sc in [["axe", 0, 0, "pass"], ["axe", 0, 4096, "disint"], ["bullet2", 0, 0, "disint"],
			["rock2", 0, 0, "bounce"], ["swordbeam_e", 0, 0, "bounce"],
			["swordbeam_e", 32, 0, "bounce"], ["fireball1", 0, 4096, "disint"],
			["fireball1", 0, 0, "pass"]]:
		Player.spells_active = int(sc[1])
		Player.items = int(sc[2])
		cpl.xl = 100
		cpl.yt = 100
		cpl.iframes_timer = 0
		cpl.stun_timer = 0
		cpl.dead_flag = false
		Player.hp = Player.HP_MAX
		var sp := Projectile.make(str(sc[0]), 112, 100, -1, 512)
		get_root().add_child(sp)
		sp.hspd = 240
		sp.facing = -1
		sp.vspd = 0
		GameObj.gcounter1 = 0 if (sp.update_idx & 1) else 1
		sp._collision_1a(cpl)
		var got := "pass"
		if sp.collided_shield and sp._disint >= 0 and sp.yt == 98:
			got = "disint"
		elif sp.collided_shield and sp.hspd == 8 and sp.vspd == 248 and not sp.reflected:
			got = "bounce"
		elif sp.collided_shield:
			got = "other"
		check(got == str(sc[3]),
			"ra_ %s shield hit, spells %d items %d -> %s (got %s)" % [sc[0], sc[1], sc[2], sc[3], got])
		sp.free()
	Player.spells_active = 32
	Player.items = 0
	Player.hp = Player.HP_MAX
	cpl.free()

	# --- Projectile_collision_2a: reflected shot vs an enemy ---------------
	# IronKnuckle (IrKnA01): BodyHB row 2 = (2, 3, 13, 24); ShieldHB row 1 =
	# [14 right, 0 left, 18, 3, 9] (GOB_update_shield_offsets col !facing_dir)
	var host := Node2D.new()
	get_root().add_child(host)
	var ik := EnemyWalker.make("IrKnA", 1)
	ik.set_combat("IrKnA", 1)
	ik.xl = 200
	ik.yt = 100
	ik.facing = 1
	host.add_child(ik)
	ik.add_to_group("enemies")
	# R-C: collision_2a walks the real dl_gob1 slots now (was the enemies
	# group); main slots every created GOB1 (GameObject_create.gml:84-86)
	GameObj.gm_slot_register(ik, "IrKnA")
	ik.stun_timer = 0
	var ik_hp: int = ik.cur_hp
	var c2pl := Player.new()
	c2pl.xl = 160
	c2pl.yt = 100
	# shield branch (:26-46): facing right -> shield (214,118,3,9); shot (212,
	# 112) BodyHB (214,119,4,3) overlaps it (and the body): the shield wins,
	# no damage, set_xy(x, y - 2) -> yt 110, EXPLODE at 242
	var r2 := Projectile.make("bullet2", 212, 112, 1, 512)
	host.add_child(r2)
	r2.reflected = true
	GameObj.gcounter1 = 1 if (r2.update_idx & 1) else 0          # WRONG parity
	check(not r2._collision_2a(c2pl) and r2._disint < 0,
		"ra_ collision_2a waits for the slot's collide frame (:5-8)")
	GameObj.gcounter1 = 0 if (r2.update_idx & 1) else 1
	r2.reflected = false
	check(not r2._collision_2a(c2pl) and r2._disint < 0, "ra_ collision_2a ignores an unreflected shot (:1-4)")
	r2.reflected = true
	check(r2._collision_2a(c2pl) and r2._disint == 242 and r2.yt == 110 and ik.cur_hp == ik_hp,
		"ra_ reflected bullet2 on IrKnA's shield explodes (yt 112 -> 110, 242), no damage (hp %d)" % ik.cur_hp)
	r2.free()
	# body branch without a dl_ProjVuln entry for the shot (:67): facing left
	# -> shield (200,118,3,9); shot (205,105) BodyHB (207,112,4,3) inside the
	# body (202,103,13,24) only -> GM: _collided stays 0, no damage, flies on
	ik.facing = -1
	var r3 := Projectile.make("rock1", 205, 105, 1, 512)
	host.add_child(r3)
	r3.reflected = true
	GameObj.gcounter1 = 0 if (r3.update_idx & 1) else 1
	check(not r3._collision_2a(c2pl) and r3._disint < 0 and ik.cur_hp == ik_hp,
		"ra_ reflected Rock101 vs IrKnA body: not in its REFLECT_Vulnerable list -> no hit")
	r3.free()
	# body branch WITH a vuln entry (:47-71): IrKnA01's list is [Axe01,
	# Mace101, Mace201, SwordBeam01] (GameObjectData_Create.gml data_REFLECT_vuln,
	# combat.json reflect_vuln). The enemy's OBJVER is set explicitly here:
	# GameObj.combat_objver (set_combat nm + hex2 ver) when it exists, else a
	# runtime subclass declaring it — the check never relies on set_combat.
	check(CombatData.reflect_vuln("IrKnA01") == ["Axe01", "Mace101", "Mace201", "SwordBeam01"],
		"ra_ CombatData.reflect_vuln(IrKnA01) = [Axe01, Mace101, Mace201, SwordBeam01]")
	check(CombatData.reflect_vuln("Carock0101").is_empty(), "ra_ an OBJVER without a data_REFLECT_vuln row -> []")
	# [shot kind, PC behavior, enemy hp, want hit, want hp, want push]:
	#   Bullet201 is not listed -> no hit
	#   Axe01 hit: damage_gob(id, dl_ATTACK_DAMAGE[level_atk], 1) -> hp 24 - dmg,
	#     stun 48, GO push 12 by x 208 >= pc.x 168, doubled while stunned = 24
	#   PC STAB_DOWN: damage, no pushback (damage_gob.gml:18)
	#   lethal hit: EXPLODE, hspd_pushback 0 (damage_gob.gml:10-16)
	var dmg := Player.sword_power()
	for vc in [["bullet2", Player.Behavior.IDLE, 24, false, 24, 0],
			["axe", Player.Behavior.IDLE, 24, true, 24 - dmg, 24],
			["axe", Player.Behavior.STAB_DOWN, 24, true, 24 - dmg, 0],
			["axe", Player.Behavior.IDLE, dmg, true, 0, 0]]:
		var vg := _ra_vuln_gob()
		vg.set_vitals(int(vc[2]), 0)
		vg.body_hb_idx = 2
		vg.xl = 200
		vg.yt = 100
		vg.set("combat_objver", "IrKnA01")
		host.add_child(vg)
		vg.add_to_group("enemies")
		# R-C: collision_2a walks dl_gob1; vg takes the slot above ik's (the
		# reverse walk reaches it first, as the old reverse-tree order did)
		GameObj.gm_slot_register(vg, "IrKnA")
		c2pl.behavior = vc[1]
		var vs := Projectile.make(str(vc[0]), 205, 105, 1, 512)   # BodyHB (207,112,4,3)
		host.add_child(vs)
		vs.reflected = true
		GameObj.gcounter1 = 0 if (vs.update_idx & 1) else 1
		var hit := vs._collision_2a(c2pl)
		var ok := hit == bool(vc[3]) and vg.cur_hp == int(vc[4]) and vg.hspd_pushback == int(vc[5])
		if bool(vc[3]):
			# a survivor keeps damage_gob's stun 48; a kill is in EXPLODE (the
			# port's die_start owns the corpse timers, game_obj.gd die_start)
			ok = ok and vs._disint == 242 and vs.yt == 103 \
				and (vg.stun_timer == 48 if int(vc[4]) > 0 else vg.dstate != GameObj.DState.NORMAL)
		check(ok, "ra_ reflected %s vs IrKnA01 body (PC %s, hp %d): hit=%s hp %d push %d (got %s hp %d push %d)"
			% [vc[0], Player.Behavior.keys()[int(vc[1])], int(vc[2]), str(vc[3]), int(vc[4]), int(vc[5]),
				str(hit), vg.cur_hp, vg.hspd_pushback])
		vs.free()
		vg.free()
	c2pl.behavior = Player.Behavior.IDLE
	c2pl.free()

	# --- PC FIRE flame: damage_gob(.., 1) + set_go_hspd_pushbback ---------
	# GOB_body_collide_pc_proj.gml:28 damages (stun 48), :40 pushes 12 *
	# facing, doubled while stunned (set_go_hspd_pushbback.gml:3-6) -> 24;
	# a >>8 clank on an unstunned enemy pushes 12
	var fgrid := PackedInt32Array()
	fgrid.resize(80 * 60)
	for fc in [[1, 24], [-1, (((-12) & 255) << 1) & 255]]:
		var fe := GameObj.new()
		fe.set_vitals(24, 0)
		fe.react_proj = 2
		fe.xl = 200
		fe.yt = 100
		host.add_child(fe)
		var fl := PlayerFlame.new()
		fl.setup(fe.xl + 8, fe.yt + 8, int(fc[0]))
		fl._damage_enemies([fe])
		check(fe.cur_hp < 24 and fe.stun_timer == 48 and fe.hspd_pushback == int(fc[1]),
			"ra_ fire flame facing %d damages + pushes the stunned enemy %d (got hp %d push %d)"
				% [int(fc[0]), int(fc[1]), fe.cur_hp, fe.hspd_pushback])
		# stunned (:5-8): a second pass does nothing
		var hp1: int = fe.cur_hp
		fe.hspd_pushback = 0
		fl._damage_enemies([fe])
		check(fe.cur_hp == hp1 and fe.hspd_pushback == 0, "ra_ flame skips a stunned enemy (:5-8)")
		# latched (cs & 64) after the stun: no damage, no push unless the PC
		# is STAB_UP/STAB_DOWN/DAMAGE/HOLD (:24)
		fe.stun_timer = 0
		fl._damage_enemies([fe])
		check(fe.cur_hp == hp1 and fe.hspd_pushback == 0,
			"ra_ latched enemy, PC idle: no second hit and no push (:24-29)")
		var fpc := Player.new()
		fpc.behavior = Player.Behavior.STAB_DOWN
		fl._damage_enemies([fe], fpc)
		check(fe.cur_hp == hp1 and fe.hspd_pushback == ((12 * int(fc[0])) & 255),
			"ra_ latched enemy, PC STAB_DOWN: pushed %d without damage (:24, :38-41)" % ((12 * int(fc[0])) & 255))
		fpc.free()
		fl.free()
		fe.free()
	var fk := GameObj.new()
	fk.set_vitals(24, 0)
	fk.react_proj = 0x200                        # >>8 & BIT_FIR1: clank
	fk.xl = 200
	fk.yt = 100
	host.add_child(fk)
	var flk := PlayerFlame.new()
	flk.setup(fk.xl + 8, fk.yt + 8, 1)
	flk._damage_enemies([fk])
	check(flk._spent and fk.cur_hp == 24 and fk.hspd_pushback == 12,
		"ra_ fire clank (react_proj >> 8 & 2) on an unstunned enemy: no damage, push 12 (got %d)" % fk.hspd_pushback)
	flk.free()
	fk.free()
	# beam: same script with BIT_BEM1 -> damage pushes 24 (stunned)
	var be := GameObj.new()
	be.set_vitals(24, 0)
	be.react_proj = 1
	be.xl = 300
	be.yt = 100
	be.add_to_group("enemies")
	host.add_child(be)
	var bm := PlayerBeam.new()
	bm.setup(be.xl, be.yt, 1)
	host.add_child(bm)
	bm.tick(null)
	check(be.cur_hp < 24 and be.stun_timer == 48 and be.hspd_pushback == 24,
		"ra_ sword beam damage: stun 48 + push 12 doubled = 24 (got %d)" % be.hspd_pushback)
	bm.free()
	be.free()

	# --- boomerang catch on the MOVED BodyHB (update_Boomerang.gml:44-57) ---
	# thrower (200,100) -> catch (202,103,12,23); returning hspd 224 (-2 px):
	# xl 213 -> BodyHB x 215 misses before the move; after it xl 211 -> 213 <
	# 214 hits. Outbound hspd 32 from xl 211: 213 hits before the move, the
	# moved 215 misses.
	var thr := GameObj.new()
	thr.xl = 200
	thr.yt = 100
	host.add_child(thr)
	for bc in [[213, 224, true], [211, 32, false]]:
		var bmr := Projectile.make("boomerang", int(bc[0]), 100, 1, 512)
		bmr.owner_go = thr
		bmr.hspd = int(bc[1])
		bmr.vspd = 0
		bmr.facing = 1 if int(bc[1]) == 32 else -1
		bmr._counter = 255
		bmr.tick(null)
		check(bmr.is_queued_for_deletion() == bool(bc[2]) and bmr.xl == int(bc[0]) + (2 if bc[1] == 32 else -2),
			"ra_ boomerang from xl %d hspd %d: caught=%s on the post-move BodyHB (xl %d)"
				% [int(bc[0]), int(bc[1]), str(bc[2]), bmr.xl])
		bmr.free()
	thr.free()
	# BossExplosion runs Projectile_init (GameObjectData_Create.gml:1532 ini1
	# 1031) -> a port puff claims a dl_goc1 slot: lowest free, then released
	var pf_holder := Node2D.new()
	host.add_child(pf_holder)
	var cs0 := Projectile.claim_slot(pf_holder)
	var cs1 := Projectile.claim_slot(pf_holder)
	var ps_after := Projectile.make("rock1", 0, 0, 1, 512)
	host.add_child(ps_after)
	check(cs0 == 0 and cs1 == 1 and ps_after.update_idx == 2,
		"ra_ claimed puff slots 0, 1 push the next shot to slot 2 (got %d %d %d)" % [cs0, cs1, ps_after.update_idx])
	Projectile.release_slot(cs0, pf_holder)
	check(Projectile.avail_uidx_goc(32) == 0, "ra_ release_slot frees the puff's slot 0")
	host.remove_child(pf_holder)
	check(Projectile.avail_uidx_goc(32) == 0 and Projectile._slot_free(1),
		"ra_ a holder leaving the tree frees its remaining slot 1")
	pf_holder.free()
	ps_after.free()
	host.free()
	Player.items = items_keep
	Player.spells_active = spells_keep
	Player.hp = Player.HP_MAX
	GmView.xl = int(gv_keep[0])
	GmView.yt = int(gv_keep[1])
	GmView.w = int(gv_keep[2])
	GmView.h = int(gv_keep[3])
	GameObj.gcounter1 = gc_keep
	check(Projectile.avail_uidx_goc(32) == 0, "ra_ no shot left holding a dl_goc1 slot")


## A bare GameObj that carries an explicit combat_objver: GameObj's own field
## when it exists (set_combat, game_obj.gd), else a runtime subclass declaring
## it, so the collision_2a body pin does not depend on that slice.
func _ra_vuln_gob() -> GameObj:
	var probe_go := GameObj.new()
	if "combat_objver" in probe_go:
		return probe_go
	probe_go.free()
	var gs := GDScript.new()
	gs.source_code = "extends GameObj\nvar combat_objver := \"\"\n"
	var err := gs.reload()
	check(err == OK, "ra_ runtime combat_objver subclass compiles (err %d)" % err)
	return gs.new()


## R-C: boss shots get their GM objects (Bullet1 233 / Fireball2 237), Ganon2
## slot-shot spawn points, BossExplosion puffs hold real dl_goc1 slots.
func _rc_shot_checks() -> void:
	print("== R-C: boss shot objects, Ganon2 slot spawn, puff slots ==")
	# Fireball2 (GameObjectData_Create.gml:1424-1438): HBy row 48, atk 6/7
	# (data_go_prop2 arg 5), PBb1/PSa4 = 0x010101; init_Fireball2.gml:7-9
	# vspd_adj 1 for ver 2 only
	var f1 := Projectile.make("fireball2", 100, 50, -1, 512)
	var f2 := Projectile.make("fireball2v2", 100, 50, -1, 512)
	check(Projectile.REACT_SHIELD["fireball2"] == 0x010101 and f1.attack_level == 6
		and f1.vspd_adj == 0 and f1.despawn_offscreen_hor and f1._mob_idx == "RED"
		and f1._gm_objver() == "Fireball201",
		"rc_ fireball2 v1: PSa4 0x010101, atk 6, adj 0, despawns, PI_MOB_RED (init_Fireball2:1-2)")
	check(f2.attack_level == 7 and f2.vspd_adj == 1 and f2._gm_objver() == "Fireball202",
		"rc_ fireball2 v2: atk 7, vspd_adj 1 (init_Fireball2.gml:7-9)")
	check(f1.body_hb() == [102, 57, 4, 3, 0] and f2.body_hb() == [102, 57, 4, 3, 0],
		"rc_ Fireball2 BodyHB row 48 at (100,50) = [102,57,4,3,0] (HBy)")
	check((f1._tex as Texture2D).resource_path.ends_with("spr_Fireball2_0.png"),
		"rc_ fireball2 sprite 364 spr_Fireball2 (init_Fireball2.gml:1)")
	f1.free()
	f2.free()
	# update_Fireball2.gml:31-48: inside solid -> EXPLODE, counter 242 (v1) /
	# 244 (v2)
	var gw := 8
	var gh := 8
	var grid := PackedInt32Array()
	grid.resize(gw * gh)
	grid[1 * gw + 1] = 1                         # cell (1,1) = px 8..15
	for vk in [["fireball2", 242], ["fireball2v2", 244]]:
		var fs := Projectile.make(str(vk[0]), 4, 4, 1, 512)   # probe (xl+4, yt+4) = (8,8)
		fs.solid = grid
		fs.solid_w = gw
		fs.solid_h = gh
		fs.tick(null)
		check(fs._disint == int(vk[1]),
			"rc_ %s in solid -> disintegrate %d (update_Fireball2.gml:35-48; got %d)"
			% [vk[0], vk[1], fs._disint])
		fs.free()

	# Helmethead (Helmethead_update.gml:53-62): GOC1_create(xl, yt - 9, ...,
	# Bullet1 v1, id, PI_MOB_RED), vspd 2, attack 4; _TIMING 127 with no head
	# respawning -> g.counter1 128 & 127 == 0 fires (:53 reads g.counter1 --
	# the old instance-counter proxy 127 -> 128 is gone)
	var hgc_keep := GameObj.gcounter1
	var host := Node2D.new()
	get_root().add_child(host)
	var hpl := Player.new()
	hpl.xl = 400
	hpl.yt = 120
	var hm := BossHelmethead.new()
	host.add_child(hm)
	hm.place_px(300, 120)
	hm.director.st = BossDirector.St.DUEL
	GameObj.gcounter1 = 128
	hm.head_spawn_timer = 0
	hm.tick(hpl)
	var hshot: Projectile = null
	for c in host.get_children():
		if c is Projectile:
			hshot = c
	check(hshot != null and hshot.kind == "bullet1" and hshot.xl == hm.xl
		and hshot.yt == hm.yt - 9 and hshot.vspd == 2 and hshot.attack_level == 4
		and hshot._mob_idx == "RED" and hshot.is_in_group("goc"),
		"rc_ Helmethead fires Bullet1 v1 at (xl, yt - 9), vspd 2, atk 4, RED (Helmethead_update:53-62)")
	# Head_spawn_timer set -> _TIMING 255: counter 128 no longer fires
	for c in host.get_children():
		if c is Projectile:
			c.free()
	GameObj.gcounter1 = 128
	hm.head_spawn_timer = 8
	hm.tick(hpl)
	var any_shot := false
	for c in host.get_children():
		if c is Projectile:
			any_shot = true
	check(not any_shot and hm.head_spawn_timer == 7,
		"rc_ Helmethead: _TIMING 255 while Head_spawn_timer -> 128 & 255 != 0, no shot (:45-52); then :65-67 128&3 == 0 -> timer 8 -> 7")
	for c in host.get_children():
		if c is Projectile:
			c.free()
	hm.free()
	GameObj.gcounter1 = hgc_keep

	# Thunderbird (Thunderbird_update.gml:41-53): hp >= hp_CUE1 96 -> _TIMING
	# 31; counter1 0 fires Fireball2 v2 at (xl + 12, yt); RandomOG[2] = 0 after
	# reset -> hspd 2 << 0 = 2, not negated; vspd 240
	var gc_keep := GameObj.gcounter1
	GameObj.gcounter1 = 0
	GmRandom.reset()
	var tb := BossThunderbird.new()
	host.add_child(tb)
	tb.place_px(200, 60)
	tb.director.st = BossDirector.St.DUEL
	var tb_x0 := tb.xl                          # the shot (:44) precedes updateX (:55)
	var tb_y0 := tb.yt
	tb.tick(hpl)
	var tshot: Projectile = null
	for c in host.get_children():
		if c is Projectile:
			tshot = c
	check(tshot != null and tshot.kind == "fireball2v2" and tshot.xl == tb_x0 + 12
		and tshot.yt == tb_y0 and tshot.hspd == 2 and tshot.vspd == 240
		and tshot.is_in_group("goc"),
		"rc_ Thunderbird fires Fireball2 v2 at (xl+12, yt), hspd 2<<(R2&3)=2, vspd 240 (:41-53)")
	if tshot != null:
		tshot.free()
	# hp < hp_CUE1 (min(96, HP)) -> _TIMING 31 >> 1 = 15: counter1 16 fires,
	# counter1 8 does not
	tb.cur_hp = 95
	GameObj.gcounter1 = 8
	tb.tick(hpl)
	var t8 := false
	for c in host.get_children():
		if c is Projectile:
			t8 = true
	GameObj.gcounter1 = 16
	tb.tick(hpl)
	var t16 := false
	for c in host.get_children():
		if c is Projectile:
			t16 = true
	check(not t8 and t16, "rc_ Thunderbird hp < 96: _TIMING 15 -> fires on counter1 16, not 8")
	tb.free()
	GameObj.gcounter1 = gc_keep

	# Ganon2 slot shots (Ganon2_update_battle.gml:142-171): the shot's centre is
	# (xl - (abs8b(hspd)>>4) - max(1, ww_>>2), slot centre y), ww_ = the SHOT's
	# half width: 8x16 -> xl - 3, centre y -> port yt = y - 8; SpikeBall1 16x16
	# -> xl - 4, port box centre - 4
	var sh := ProjShotHost.new()
	get_root().add_child(sh)
	var g2 := BossGanon2.new()
	sh.add_child(g2)
	g2.xl = 400
	g2.yt = 100
	g2.crystal_fade_state = 0
	for pos_k in [[2, "flame2v1"], [3, "rock1"], [1, "energyball"]]:
		sh.made.clear()
		g2.crystal_position = int(pos_k[0])
		g2.crystal_timer = 0
		g2._slot_fire(null)
		var ccy: int = g2._cy() + BossGanon2.SLOT_OFF[int(pos_k[0])].y
		var ex: int = (400 - 4 - 4) if pos_k[1] == "energyball" else (400 - 3 - 4)
		var ey: int = (ccy - 4) if pos_k[1] == "energyball" else (ccy - 8)
		var ok: bool = sh.made.size() == 1 and sh.made[0].kind == pos_k[1] \
			and sh.made[0].xl == ex and sh.made[0].yt == ey
		check(ok, "rc_ Ganon2 %s spawns at port (%d,%d) (update_battle:170-171; got %s)"
			% [pos_k[1], ex, ey, str([sh.made[0].xl, sh.made[0].yt]) if sh.made.size() > 0 else "none"])
		for m in sh.made:
			m.free()
	sh.made.clear()

	# BossExplosion puffs (Ganon2_update.gml:159-162): each puff claims a
	# dl_goc1 slot; a full pool spawns none; the 15-frame end frees it
	var filler := Node.new()
	get_root().add_child(filler)
	var free0 := Projectile.avail_uidx_goc(32)
	g2.timer = 0
	g2.timer1 = 0
	g2.timer2 = 0x41                              # odd, < DUR1 0x90, > 0x40 -> count 1
	g2._puffs.clear()
	g2._ss_explode_body(null)
	check(g2._puffs.size() == 1 and int(g2._puffs[0][3]) == free0
		and Projectile._slots[free0] == g2,
		"rc_ Ganon2 puff claims the lowest free dl_goc1 slot (%d)" % free0)
	var filled := 0
	while Projectile.claim_slot(filler) != -1:
		filled += 1
	g2.timer2 = 0x43
	g2._ss_explode_body(null)
	check(g2._puffs.size() == 1, "rc_ Ganon2 full pool -> no puff (avail_uidx_goc == -1 break)")
	for i in 15:
		g2._tick_puffs()
	check(g2._puffs.is_empty() and Projectile._slot_free(free0),
		"rc_ Ganon2 puff ends after 15 frames and releases its slot")
	for i in Projectile.GOC_POOL:
		Projectile.release_slot(i, filler)
	filler.free()
	g2.free()
	sh.free()

	# Aruroda (Aruroda_init2.gml:12-13 ShieldHB_idx 255): collision_2a's
	# shield branch runs with GOB_update_shield_offsets.gml:5-11 shield = the
	# BodyHB row 10 (-4, 16, 25, 17) box -> at (200, 100): (196, 116, 25, 17).
	# A reflected Bullet2 at (198, 112) has BodyHB (200, 119, 4, 3) inside it:
	# shield hit -> set_xy(x, y - 2) -> yt 110, EXPLODE 242, no damage
	var ar := EnemyEmplace.make(EnemyEmplace.Kind.ARURODA, _db()["Aruroda01"], 1)
	ar.set_combat("Aruroda01", 1)
	ar.xl = 200
	ar.yt = 100
	host.add_child(ar)
	ar.add_to_group("enemies")
	GameObj.gm_slot_register(ar, "Aruroda01")   # dl_gob1 slot (GameObject_create.gml:84-86)
	var ar_hp: int = ar.cur_hp
	var ars := Projectile.make("bullet2", 198, 112, 1, 512)
	host.add_child(ars)
	ars.reflected = true
	GameObj.gcounter1 = 0 if (ars.update_idx & 1) else 1          # collide frame
	check(ar.body_hb_idx == 10 and ars._collision_2a(hpl) and ars._disint == 242
		and ars.yt == 110 and ar.cur_hp == ar_hp,
		"rc_ Aruroda ShieldHB 255 = its BodyHB: a reflected shot clanks off the body (no damage)")
	GameObj.gcounter1 = gc_keep
	ars.free()
	ar.free()
	hpl.free()
	host.free()

	print("== R-C: GM depths of Eyenocc (-16) and the intermittent platforms (0) ==")
	var eyz := Eyenocc.make({"sequence": "086B_"}, "RC_EYE", 0)
	check(eyz.z_index == RenderLayers.GOB2,
		"rc_ Eyenocc z = RenderLayers.GOB2 (GO_depth_init(-16), Eyenocc_init1.gml:9)")
	eyz.free()
	# depth 0 (objects.json Challenge_IntermittentPlatformSequence Depth 0) ->
	# RenderLayers.z_for_gm_depth(0, max z of tile layers deeper than 0): with
	# BG01 (GM 128) at z 3 and FG01 (GM -128) at z 40 -> z 3
	var fm := RcFakeMain.new()
	var scn := Node2D.new()
	var bg := Node2D.new()
	bg.name = "Tiles_BG01"
	bg.set_meta("pal_pi", 0)
	bg.z_index = 3
	scn.add_child(bg)
	var fg := Node2D.new()
	fg.name = "Tiles_FG01"
	fg.set_meta("pal_pi", 0)
	fg.z_index = 40
	scn.add_child(fg)
	fm.current = scn
	var ipz := ChallengeIntermittent.make({"ver": 3})
	ipz.main_ref = fm
	get_root().add_child(ipz)
	check(ipz.z_index == 3, "rc_ intermittent platforms z = the deepest-BG ladder z 3 for GM depth 0 (got %d)"
		% ipz.z_index)
	ipz.free()
	scn.free()
	fm.free()


## R-C follow-up: NPC item hand-off keeps Item_VER + takes a go_mgr slot;
## isProjSprAdjFrame tip / palette flash; collision_2a walks dl_gob1.
func _rc_coord_checks() -> void:
	print("== R-C: NPC item ver, proj adj-frame flash, dl_gob1 order ==")
	var had_talo := SaveGame.has_quest("_Talo_State")
	SaveGame.set_quest("_Talo_State")
	var host := Node2D.new()
	get_root().add_child(host)
	var tp := Player.new()
	tp.xl = 100
	tp.yt = 100
	var talo := NPC.make("NPC_9", "RCTALO", 5, "09_0C_", "", 12)
	host.add_child(talo)
	var itm := ItemPickup.make("ItmAA", 2)
	itm.scene_key = "RCTALO"
	itm.spawn_i = 3
	host.add_child(itm)
	talo.tick(tp)
	check(talo._caught_obj == "ItmAA" and talo._caught_ver == 2,
		"rc_ NPC_catch_item.gml:12-13 remembers Item_OBJ and Item_VER (2)")
	talo._give_item(tp)
	var given: ItemPickup = null
	for c in host.get_children():
		if c is ItemPickup and is_instance_valid(c) and not c.is_queued_for_deletion():
			given = c
	# ItmAA descends from GOB2 (objects.json; GameObj.GOB2_OBJS) -> dl_gob2
	check(given != null and given.ver == 2 and GameObj.GOB2_OBJS.has("ItmAA")
		and GameObj.dl_gob2.has(given),
		"rc_ NPC_update_3.gml:7 GameObject_create(.., Item_OBJ, Item_VER, ..): ver 2 + go_mgr slot")
	host.free()
	tp.free()
	if not had_talo:
		SaveGame.quests.erase("_Talo_State")

	# isProjSprAdjFrame.gml:1: go_mgr.counter + update_idx in {0, 32}
	var gmc_keep := GameObj.go_mgr_counter
	var ap := Projectile.make("spear", 100, 50, 1, 512)
	ap.update_idx = 5
	GameObj.go_mgr_counter = 27
	var adj27 := ap.is_proj_spr_adj_frame()
	GameObj.go_mgr_counter = 26
	var adj26 := ap.is_proj_spr_adj_frame()
	ap.update_idx = 0
	GameObj.go_mgr_counter = 0
	var adj00 := ap.is_proj_spr_adj_frame()
	check(adj27 and not adj26 and adj00,
		"rc_ adj frame: 27 + slot 5 = 32 yes, 26 + 5 no, 0 + slot 0 = 0 yes (isProjSprAdjFrame:1)")
	# usd_Spear.gml:7-11 (cat :40-44): facing 1 -> xScale 1; on the adj frame
	# spr_L gets xScale_L = -1 and palIdx_L PI_PC1; spr_R unchanged
	var parts: Array = ap.spear_parts()
	check(parts.size() == 2 and parts[0][3] == true and parts[0][4] == true
		and parts[1][3] == false and parts[1][4] == false,
		"rc_ spear tip flash: spr_L mirrored + PI_PC1 on the adj frame, spr_R plain")
	GameObj.go_mgr_counter = 1
	parts = ap.spear_parts()
	check(parts[0][3] == false and parts[0][4] == false, "rc_ off the adj frame both pieces plain")
	ap.free()
	# Projectile_udd.gml:21-33: palidx PI_PC1 on the adj frame, or reflected
	# on !(counter1 & 2); else the own palette
	var rp := Projectile.make("bullet2", 100, 50, 1, 512)
	var own: Material = rp.material
	var fake_pc := ShaderMaterial.new()
	rp._pc_mat = fake_pc
	rp.update_idx = 3
	GameObj.go_mgr_counter = 29
	rp._udd_palette(null)
	var on_adj := rp.material == fake_pc
	GameObj.go_mgr_counter = 30
	rp._udd_palette(null)
	var off_adj := rp.material == own
	var gc_keep := GameObj.gcounter1
	rp.reflected = true
	GameObj.gcounter1 = 1
	rp._udd_palette(null)
	var refl_on := rp.material == fake_pc
	GameObj.gcounter1 = 2
	rp._udd_palette(null)
	var refl_off := rp.material == own
	check(on_adj and off_adj and refl_on and refl_off,
		"rc_ udd palette: PI_PC1 on adj frame / reflected & !(counter1&2), own palette otherwise")
	GameObj.gcounter1 = gc_keep
	rp.free()
	GameObj.go_mgr_counter = gmc_keep

	# Projectile_collision_2a.gml:16-17/:90 walks dl_gob1 from the last slot
	# down: with two vulnerable bodies under the shot, the HIGHER slot is hit
	# (the shot then explodes, :85-87) — independent of tree order
	var h2 := Node2D.new()
	get_root().add_child(h2)
	var lo := EnemyWalker.make("IrKnA", 1)
	lo.set_combat("IrKnA", 1)
	var hi := EnemyWalker.make("IrKnA", 1)
	hi.set_combat("IrKnA", 1)
	for e in [hi, lo]:                            # tree order: hi first
		e.xl = 200
		e.yt = 100
		e.facing = -1                             # shield on the far (left) side
		e.stun_timer = 0
		h2.add_child(e)
		e.add_to_group("enemies")
	GameObj.go_mgr_room_start()
	GameObj.gm_slot_register(lo, "IrKnA")         # slot 0
	GameObj.gm_slot_register(hi, "IrKnA")         # slot 1
	var vpl := Player.new()
	vpl.xl = 400
	vpl.yt = 100
	# IrKnA01 dl_ProjVuln holds Axe01 (combat.json reflect_vuln); Axe BodyHB
	# row 48 at (206, 108) = (208, 115, 4, 3) inside both bodies (202..214,
	# 103..126); facing -1 puts both shields at the left (x 200) — missed
	var rs := Projectile.make("axe", 206, 108, -1, 512)
	h2.add_child(rs)
	rs.reflected = true
	GameObj.gcounter1 = 0 if (rs.update_idx & 1) else 1
	var lo_hp: int = lo.cur_hp
	var hi_hp: int = hi.cur_hp
	var hit := rs._collision_2a(vpl)
	check(hit and hi.cur_hp < hi_hp and lo.cur_hp == lo_hp,
		"rc_ collision_2a hits the higher dl_gob1 slot first (slot 1 over slot 0; hp %d/%d -> %d/%d)"
		% [hi_hp, lo_hp, hi.cur_hp, lo.cur_hp])
	GameObj.gcounter1 = gc_keep
	rs.free()
	h2.free()
	vpl.free()
	GameObj.go_mgr_room_start()


## R-E §1: ArenaGateA ported whole. Literals from the GML: the dl_gob2 pump
## decrements timer BEFORE ArenaGateA_step (update_GameObjectMgr.gml:20-24).
## 10 rows (64..144): TRIG timer = (10<<1<<3)+1 = 161 (ArenaGateA_update.gml:
## 19); CLOS sees 160..1 on ticks 1..160 and clanks on 160,152,..,8 = 20
## pieces (:25-29); tick 161 sees 0 -> timer 8 CLSD (:32); ticks 162..169 see
## 7..0 -> DONE on tick 169 (:40). DSTR: timer 32 (:49), fires on the 32nd
## tick (:58-66, pc_lock 16777215, timer explosion_DURATION1 37); ST_CTRL at
## timer <= 1 = the 36th EXPLODE tick (ArenaGateA_step.gml:6-9).
func _re_gate_checks() -> void:
	print("== R-E: ArenaGateA ladder / explosion / ST_CTRL release ==")
	var gc_keep := GameObj.gcounter1
	var v_keep := [GmView.xl, GmView.yt, GmView.view_lock, GmView.view_lock_rm]
	GmView.catchup_clear()
	var tw := TileWorld.new()
	tw.w = 8
	tw.h = 20
	tw.solid = PackedInt32Array()
	tw.solid.resize(tw.w * tw.h)
	var boss := Node2D.new()
	get_root().add_child(boss)
	var gate := ArenaGate.new()
	gate.setup(16, 64, 144, tw, boss)
	get_root().add_child(gate)
	var pl := Player.new()
	gate.trigger()
	var clanks := 0
	var clsd_at := -1
	var done_at := -1
	for i in 200:
		var c0 := gate.counter
		gate.tick(pl)
		clanks += gate.counter - c0
		if clsd_at < 0 and gate.sub_state == ArenaGate.Sub.CLSD:
			clsd_at = i
		if gate.is_done():
			done_at = i
			break
	check(clanks == 20 and gate.counter == 20,
		"re_ CLOS clanks exactly DOOR_ROWS<<1 = 20 pieces (ArenaGateA_update.gml:19-29; %d)" % clanks)
	check(clsd_at == 161 and done_at == 169,
		"re_ CLSD on tick 161, DONE on tick 169 (pump timer-- first; %d/%d)" % [clsd_at, done_at])
	check(tw.solid[(64 >> 3) * tw.w + 2] == 1, "re_ gate column solid while closed (:15-18)")
	gate.tick(pl)
	check(gate.sub_state == ArenaGate.Sub.DONE, "re_ DONE holds while the boss has state (:47)")
	boss.queue_free()                       # !instance_exists(boss)
	gate.tick(pl)
	check(gate.sub_state == ArenaGate.Sub.DSTR and gate.timer == 32,
		"re_ boss gone -> DSTR timer 32 (:47-50)")
	for i in 31:
		gate.tick(pl)
	check(gate.state == ArenaGate.GState.NORMAL and not pl.pc_lock,
		"re_ DSTR still waiting after 31 ticks (timer 1)")
	gate.tick(pl)
	check(gate.state == ArenaGate.GState.EXPLODE and gate.timer == 37 and pl.pc_lock
		and tw.solid[(64 >> 3) * tw.w + 2] == 0,
		"re_ 32nd DSTR tick: tiles off, pc_lock, EXPLODE timer 37 (:58-66)")
	# EXPLODE visuals (state_EXPLODE_step.gml:56-75)
	GameObj.gcounter1 = 4
	gate.tick(pl)                           # k=1, timer 36
	check(gate.explosion_count == 5 and gate.explosion_can_draw_self and gate.can_draw_self
		and gate.explosion_sprite == 377 and gate.explosion_yscale == 1 and gate.pal_flash == 35,
		"re_ k1: count max(80>>4,1)=5, sprite 377, yscale +1, pieces strobe on stun 36-1")
	GameObj.gcounter1 = 0
	for i in 13:
		gate.tick(pl)                       # k=14, timer 23
	check(not gate.can_draw_self and gate.explosion_sprite == 379 and gate.explosion_yscale == -1
		and gate.pal_flash == 0,
		"re_ k14 (timer 23): pieces hidden (<24), sprite 379, sign_(0) = -1")
	for i in 16:
		gate.tick(pl)                       # k=30, timer 7
	check(gate.explosion_sprite == 377, "re_ k30 (timer 7): back to sprite 377 (:67-74)")
	# PC off the view centre -> ViewCatchUp arms -> the lock stays (VER 2)
	GmView.xl = 0
	GmView.yt = 0
	GmView.view_lock_rm = 0
	GmView.view_lock = 3
	pl.xl = 300
	pl.yt = (GmView.h >> 1) - (Player.HH >> 1)
	for i in 5:
		gate.tick(pl)                       # k=35, timer 2
	check(gate.state == ArenaGate.GState.EXPLODE and pl.pc_lock, "re_ k35 still EXPLODE")
	gate.tick(pl)                           # k=36, timer 1 -> ST_CTRL
	check(gate.state == ArenaGate.GState.NONE and gate.is_queued_for_deletion(),
		"re_ ST_CTRL on the 36th EXPLODE tick (ArenaGateA_step.gml:6-9, :35-39)")
	check(GmView.view_lock == 0 and (GmView.catchup_state & 1) != 0 and pl.pc_lock,
		"re_ ST_CTRL: view_lock &= ~3 |= rm; catch-up armed -> pc_lock kept (:12-31)")
	# PC on the view centre -> no catch-up -> pc_lock = 0
	GmView.catchup_clear()
	var g2 := ArenaGate.new()
	g2.setup(16, 64, 144, tw, null)
	get_root().add_child(g2)
	g2.state = ArenaGate.GState.EXPLODE
	g2.timer = 2
	pl.xl = (GmView.w >> 1) - (Player.WW >> 1)
	g2.tick(pl)
	check(GmView.catchup_state == 0 and not pl.pc_lock and g2.is_queued_for_deletion(),
		"re_ ST_CTRL with no catch-up releases the PC (ArenaGateA_step.gml:27-31)")
	GameObj.gcounter1 = gc_keep
	GmView.xl = v_keep[0]
	GmView.yt = v_keep[1]
	GmView.view_lock = v_keep[2]
	GmView.view_lock_rm = v_keep[3]
	GmView.catchup_clear()
	pl.free()


## R-E §3: Barba Attack1 breath (Barba_update.gml:85-153, Barba_init2.gml:
## 22-27 / 86-92), Fireball2 ver 3 bounce (init/update_Fireball2.gml), and
## the Thunderbird motion / wound gate (Thunderbird_update.gml:18-76).
func _re_boss_checks() -> void:
	print("== R-E: Barba breath table / Fireball2 v3 / Thunderbird motion ==")
	var gc_keep := GameObj.gcounter1
	var ba := BossBarba.new()
	ba.position = Vector2(200, 192)
	ba.setup_pits(PackedInt32Array(), 80, 60)
	ba.pits = [Vector2i(88, 24), Vector2i(188, 24), Vector2i(288, 24)] as Array[Vector2i]
	ba.pit_x = 200
	ba.pit_idx = 1                                  # Pit_idx 1 (inner -> ver 1)
	ba.y = 152                                      # head centre y
	ba.facing = 1
	var pl := Player.new()
	pl.xl = 300                                     # pc.x = 308
	ba.timer = 70
	GameObj.gcounter1 = 0
	check(ba.fire_attack1(pl) == null, "re_ Barba breath needs odd g.counter1 (:85)")
	GameObj.gcounter1 = 1
	ba.timer = 80
	check(ba.fire_attack1(pl) == null, "re_ Barba breath window ends at CUE1+DURATION1-1 = 79 (:85)")
	ba.timer = 64
	var s1 := ba.fire_attack1(pl)
	# _DIST1 = max(0, 108-16) >> 4 = 5 -> (0x12, 0x0A) << 2 = (72, 40);
	# X = 200 + (8+4)*1 + 0 = 212 -> xl 208; Y = 152 + 2 = 154 -> yt 146
	check(s1 != null and s1.kind == "fireball2" and s1.hspd == 72 and s1.vspd == 40
		and s1.xl == 208 and s1.yt == 146,
		"re_ Barba dist col 5: hspd 72 vspd 40 at (208,146) (:86-87, :139-150)")
	if s1 != null:
		s1.free()
	pl.xl = 60                                      # pc.x 68: PC on the LEFT
	ba.facing = -1
	var s2 := ba.fire_attack1(pl)
	# _DIST1 = (132-16) >> 4 = 7 -> (0x13, 0x07). `!facing_dir` is true for -1 (GML: only a
	# number above 0.5 is true), so hspd = ((0x13 ^ 255) << 2) & 255 = (236 << 2) & 255 = 176
	# (Barba_update.gml:144-149), vspd 7 << 2 = 28; X = 200 - 12 = 188 -> xl 184
	check(s2 != null and s2.hspd == 176 and s2.vspd == 28 and s2.xl == 184,
		"re_ Barba facing left: hspd (19 ^ 255) << 2 = 176, to the left (got %d), spawn X mirrors to 184" % (s2.hspd if s2 != null else -1))
	if s2 != null:
		s2.free()
	ba.pit_x = 100
	ba.pit_idx = 0                                  # Pit_idx 0 -> _C1 bounce
	ba.facing = 1
	pl.xl = 300
	var s3 := ba.fire_attack1(pl)
	# col = 12-3-irandom(2) in {9,8,7}: (0x15,0x06) (0x14,0x06) (0x13,0x07);
	# vspd ^= 255 then << 2: 6 -> 249 -> 228, 7 -> 248 -> 224
	var ok3 := s3 != null and s3.kind == "fireball2v3" and s3.fb_timer == 255 \
		and ([s3.hspd, s3.vspd] in [[84, 228], [80, 228], [76, 224]])
	check(ok3, "re_ Barba outer pit: Fireball2 v3, timer 255, col 9/8/7 up-shot (:88-112, init_Fireball2.gml:10-11)")
	if s3 != null:
		s3.free()
	ba.free()
	_barba_gm_model_checks()
	# Fireball2 v3 bounce (update_Fireball2.gml:5-24): probe (|76|>>4)+2 = 6 px
	# ahead of x = xl+4 -> cell (13, 13) solid -> byte_negate(76) = 180
	var grid := PackedInt32Array()
	grid.resize(80 * 60)
	grid[13 * 80 + 13] = 1
	var fb := Projectile.make("fireball2v3", 100, 100, 1, 640)
	fb.solid = grid
	fb.solid_w = 80
	fb.solid_h = 60
	fb.hspd = 76
	fb.vspd = 0
	fb.tick(null)
	check(fb.hspd == 180 and fb.fb_timer == 254 and fb._disint < 0,
		"re_ Fireball2 v3 bounces off solid 6px ahead: hspd 76 -> 180, timer 254")
	fb.fb_timer = 1
	fb.tick(null)
	check(fb._disint == 242 or (fb._disint > 242 and fb._disint < 256),
		"re_ Fireball2 v3 timer 0 -> EXPLODE disintegrate 242 (:46-58)")
	fb.free()
	# Thunderbird motion
	var host := Node2D.new()
	get_root().add_child(host)
	var tb := BossThunderbird.new()
	host.add_child(tb)
	tb.place_px(200, 60)
	tb.director.st = BossDirector.St.DUEL
	tb.hspd = 0
	pl.xl = 500
	pl.yt = 300
	GameObj.gcounter1 = 5                          # no shot (5 & 31), no bob, no re-aim
	tb.tick(pl)
	check(tb.vspd == 8 and tb.yt == 60,
		"re_ Thunderbird vspd 8 (init2:12): 0.5px/f, sub-pixel carry (yt 60 after 1f)")
	GameObj.gcounter1 = 4
	tb.tick(pl)
	check(tb.vspd == 7 and tb.counter == 0 and tb.yt == 61,
		"re_ Thunderbird bob: counter1&3 == 0, counter even -> vspd-- (:57-70)")
	tb.vspd = 240
	GameObj.gcounter1 = 36
	tb.tick(pl)
	check(tb.counter == 1 and tb.vspd == 241, "re_ Thunderbird |vspd| 16 flips the bob phase (:59-66)")
	GameObj.gcounter1 = 64
	for c in host.get_children():
		if c is Projectile:
			c.free()
	tb.tick(pl)
	check(tb.facing == 1 and tb.hspd == 16, "re_ Thunderbird re-aims every 32nd frame: hspd 16*dir_to_pc (:72-76)")
	for c in host.get_children():
		if c is Projectile:
			c.free()
	GameObj.gcounter1 = gc_keep
	host.free()
	pl.free()


## R-E §5: the boss death shower = pooled BossExplosion GOCs
## (state_EXPLODE_step.gml:39-46, mod_BossExplosionsCenteredOnBoss = 1;
## init/update/usd_BossExplosion.gml; g_Create.gml:1106-1108).
func _re_shower_checks() -> void:
	print("== R-E: boss death shower puffs (pooled, RandomOG-seeded) ==")
	var gc_keep := GameObj.gcounter1
	GmRandom.reset()
	GmRandom._b[2 + 3] = 0x0F                    # RandomOG[2 + update_idx]
	GmRandom._b[1 + 3] = 0x1F                    # RandomOG[1 + update_idx]
	var host := Node2D.new()
	get_root().add_child(host)
	var bo := GameObj.new()                      # no ww/hh -> GM origin (xl+8, yt+8)
	host.add_child(bo)
	bo.is_boss = true
	bo.cur_hp = 1
	bo.xl = 100
	bo.yt = 100
	bo.update_idx = 3
	bo._boss_explo = 51
	GameObj.gcounter1 = 1
	bo.boss_death_tick()                         # odd counter1: no puff
	var n_odd := 0
	for c in host.get_children():
		if c is Projectile:
			n_odd += 1
	GameObj.gcounter1 = 2
	bo.boss_death_tick()
	var puff: Projectile = null
	for c in host.get_children():
		if c is Projectile:
			puff = c
	# _XL = ((108 - 8) + 15) - 8 = 107; _YT = ((108 - 16) + 31) - 7 = 116
	check(n_odd == 0 and puff != null and puff.kind == "bossexplosion"
		and puff.xl == 107 and puff.yt == 116 and puff.fb_timer == 14
		and puff.update_idx >= 0 and Projectile._slots[puff.update_idx] == puff,
		"re_ even counter1 -> one BossExplosion at (107,116) holding a dl_goc1 slot, timer 15-1 (:39-46)")
	if puff != null:
		var life := 1                            # the creation frame
		while is_instance_valid(puff) and not puff.is_queued_for_deletion() and life < 40:
			puff.tick(null)
			life += 1
		check(life == 15, "re_ puff lives BossExplosion_Inst_DURATION 15 frames, freed at timer 0 (got %d)" % life)
	GameObj.gcounter1 = gc_keep
	host.free()
	GmRandom.reset()


## R-E: Rebonack phase-1 movement (RebonackA_update.gml:6-14, 45-50, 78-141;
## RebonackA_update_sway.gml; RebonackA_update_hover.gml -> get_hover_y_adj(2)).
func _re_rebonack_checks() -> void:
	print("")
	print("== R-E: Rebonack sway / charge / turn (RebonackA_update) ==")
	var gc_keep := GameObj.gcounter1
	var pl := Player.new()                     # xl 0: dir_to_pc = -1 for the boss
	var rb := BossRebonack.new()
	rb.place_px(200, 100)
	# sway: g.counter1 bit 6 picks -hspd_SWAY & 255 (252) else hspd_SWAY 4
	GameObj.gcounter1 = 64
	rb._sway()
	var s_neg := rb.hspd
	GameObj.gcounter1 = 0
	rb._sway()
	check(s_neg == 252 and rb.hspd == 4,
		"re_ rebonack sway hspd = -4&255 (252) on counter1&64 else 4 (update_sway.gml:1-8, hspd_SWAY 4 init2:27)")
	# pre-lock (director WAITING): hover + sway + updateX every frame (:6-14).
	# counter1 0: hover sign_(0&16) = -1 on every 4th frame; hspd 4 = 4/16 px/f
	rb.director.arena_x = 384
	rb.director.cam_x_override = 0.0           # view far from the arena: stays WAITING
	var x0 := rb.xl
	var y0 := rb.yt
	for i in 4:
		rb.tick(pl)
	check(rb.director.st == BossDirector.St.WAITING and rb.xl == x0 + 1 and rb.yt == y0 - 4
			and rb.hspd == 4,
		"re_ rebonack pre-lock: 4 frames of sway hspd 4 -> +1 px, hover -1/frame at counter1 0 (:10-13)")
	# duel: charge toward target_side's padded edge on even counter1 frames
	rb.director.st = BossDirector.St.DUEL
	rb.director.arena_xl = 128
	rb.director.arena_w = 256
	rb.director.arena_xr = 384
	rb.facing = -1                             # = dir_to_pc: no turn arms
	rb.target_side = 1                         # target = arena_xr - 96 = 288 > x 216
	rb.hspd = 0
	rb.move_timer = 0
	GameObj.gcounter1 = 2
	rb.tick(pl)
	check(rb.hspd == 1 and rb.move_timer == 0,
		"re_ rebonack charge: even counter1, x < arena_xr-96 -> hspd += 1 (:103-121)")
	rb.hspd = 255                              # -1 + 1 lands on 0 -> 83f sway
	rb.tick(pl)
	check(rb.hspd == 0 and rb.move_timer == 83,
		"re_ rebonack hspd crossing 0 arms timer 83 (:122-125)")
	rb.tick(pl)
	check(rb.move_timer == 82 and rb.hspd == 4,
		"re_ rebonack timer set: pump -1 then update_sway (counter1 2 -> +4) (:93-95)")
	rb.move_timer = 0
	rb.hspd = 48
	rb.tick(pl)
	var cap1 := rb.hspd
	rb.ver = 2
	rb.hspd = 48
	rb.tick(pl)
	check(cap1 == 48 and rb.hspd == 49,
		"re_ rebonack hspd_MAX 48 ver 1, 56 ver 2 (init2:28 48 + ((ver==2)<<3))")
	GameObj.gcounter1 = 3
	rb.hspd = 30
	rb.tick(pl)
	check(rb.hspd == 30, "re_ rebonack no charge step on odd counter1 (:101)")
	# turn: Turn_timer 16 (= DURATION>>1) flips target_side and facing_dir
	rb.turn_timer = 16
	rb.tick(pl)
	check(rb.target_side == -1 and rb.facing == -1 and rb.turn_timer == 15,
		"re_ rebonack Turn_timer 16 flips target_side/facing, then -- (:80-88)")
	# arm: facing away from the PC with |hspd| <= 8 -> Turn_timer 31
	rb.turn_timer = 0
	rb.facing = 1
	rb.hspd = 8
	rb.tick(pl)
	var armed := rb.turn_timer
	rb.turn_timer = 0
	rb.facing = 1
	rb.hspd = 9
	rb.tick(pl)
	check(armed == 31 and rb.turn_timer == 0,
		"re_ rebonack turn arms at ((hspd+8)&255) < 17 (hspd 8 yes, 9 no), Turn_timer = 31 (:89-91)")
	GameObj.gcounter1 = gc_keep
	rb.free()
	pl.free()


## R-E: the GM boss death timeline (Boss_update_5.gml:3-6 timer 255 / stun
## EXPLODE_DELAY1 127; Boss_update_end.gml:1 checks !stun_timer BEFORE
## update_EF11's stun--; the pump decrements timer first; state_EXPLODE_step
## :3-13 -> state_DROP timer XP_RISE_DURATION 32; state_DROP_step.gml:12-18
## pays xp at timer 0; damage_gob.gml:15 = 37 for kills outside the update).
## Kill on tick 0 -> strobe ticks 1..127, EXPLODE from tick 128 at timer 127,
## DROP on tick 255, xp + destroy on tick 287 (= 255 + 32).
func _re_death_checks() -> void:
	print("")
	print("== R-E: boss death timeline + XP at the DROP end ==")
	var gc_keep := GameObj.gcounter1
	var xp_keep := Player.xp_pending
	GameObj.gcounter1 = 1                       # odd: no shower puffs (pool untouched)
	var hb := BossHorsehead.new()
	hb.place_px(200, 100)
	hb.xp_award = 50
	Player.xp_pending = 0
	hb.cur_hp = 0
	var killed := hb.hurt(0) or hb.cur_hp <= 0
	check(killed and Player.xp_pending == 0,
		"re_ boss kill in hurt() pays NO xp (paid at the DROP end, state_DROP_step.gml:12-18)")
	hb.die_start()                              # Boss_update_5 on the kill tick
	var t_explo := -1
	var t_drop := -1
	var t_paid := -1
	var explo0 := -1
	for i in range(1, 300):
		if hb.is_queued_for_deletion():
			break
		hb.boss_death_tick()
		if t_explo < 0 and not hb._boss_pending:
			t_explo = i
			explo0 = hb._boss_explo
		if t_drop < 0 and hb._boss_drop:
			t_drop = i
		if t_paid < 0 and Player.xp_pending == 50:
			t_paid = i
	check(t_explo == 128 and explo0 == 127,
		"re_ boss strobe ticks 1..127, state_EXPLODE on tick 128 at timer 255-128 = 127 (got %d/%d)" % [t_explo, explo0])
	check(t_drop == 255 and t_paid == 287 and hb.is_queued_for_deletion(),
		"re_ DROP on tick 255, xp paid + destroyed on tick 287 (+XP_RISE 32) (got %d/%d)" % [t_drop, t_paid])
	hb.free()
	# damage_gob kill from outside the update (reflected shot): 37 + 32 = 69
	var hb2 := BossHorsehead.new()
	hb2.place_px(200, 100)
	hb2.xp_award = 50
	Player.xp_pending = 0
	hb2.cur_hp = 0
	hb2.boss_explode_direct()
	var pend2 := hb2._boss_pending
	var t2 := -1
	for i in range(1, 100):
		if hb2.is_queued_for_deletion():
			break
		hb2.boss_death_tick()
		if t2 < 0 and Player.xp_pending == 50:
			t2 = i
	check(not pend2 and t2 == 69,
		"re_ outside-update boss kill: no strobe, EXPLODE 37 (damage_gob.gml:15) + DROP 32 -> paid on tick 69 (got %d)" % t2)
	hb2.free()
	# the Node2D director copy: same ticks
	var bd := BossDirector.new()
	var host := Node2D.new()
	get_root().add_child(host)
	var dummy := Node2D.new()
	host.add_child(dummy)
	bd.xp_award = 600
	Player.xp_pending = 0
	bd.start_death()
	var d_explo := -1
	var d_drop := -1
	var d_paid := -1
	var d_ex0 := -1
	for i in range(1, 300):
		if dummy.is_queued_for_deletion():
			break
		bd.death_tick(dummy)
		if d_explo < 0 and not bd.pending:
			d_explo = i
			d_ex0 = bd.exploding
		if d_drop < 0 and bd.dropping:
			d_drop = i
		if d_paid < 0 and Player.xp_pending == 600:
			d_paid = i
	check(d_explo == 128 and d_ex0 == 127 and d_drop == 255 and d_paid == 287,
		"re_ director ceremony: EXPLODE tick 128 (timer 127), DROP 255, xp 600 on 287 (got %d/%d/%d/%d)" % [d_explo, d_ex0, d_drop, d_paid])
	# Barba sword kill inside Barba_update -> damage_gob EXPLODE then
	# Boss_update_5 (:21) turns it into the pending strobe
	var ba := BossBarba.new()
	ba.director.st = BossDirector.St.DUEL
	ba.cur_hp = 1
	var bk := ba.damage_gob(1, null, 0)
	var direct37 := ba.director.exploding == 37 and not ba.director.pending
	ba.director.boss_update_5()
	check(bk and direct37 and ba.director.pending and ba.director.dying == 127
			and ba.director.exploding == 0 and ba.director.xp_award == (900 if SaveGame.quest_num > 1 else 700),
		"re_ barba damage_gob kill = EXPLODE 37, then Boss_update_5 -> pending strobe 127, xp held for DROP")
	ba.free()
	host.free()
	# Rebonack: hp < HP_CUE (max_hp >> 1) dismounts on ANY update, not just a
	# killing sword hurt() (RebonackA_update.gml:143, init2:21)
	var pl := Player.new()
	var rb := BossRebonack.new()
	rb.place_px(200, 100)
	rb.director.st = BossDirector.St.DUEL
	rb.director.arena_xl = 128
	rb.director.arena_w = 256
	rb.director.arena_xr = 384
	var cue := rb.max_hp >> 1
	rb.cur_hp = cue
	rb.tick(pl)
	var held := not rb.dismounted
	rb.cur_hp = cue - 1                         # e.g. a non-sword hit
	rb.tick(pl)
	check(held and rb.dismounted and rb.cur_hp == 1,
		"re_ rebonack dismounts at hp %d < HP_CUE %d on the next update; hp = 1 after (:143-177)" % [cue - 1, cue])
	rb.free()
	pl.free()
	GameObj.gcounter1 = gc_keep
	Player.xp_pending = xp_keep



## R-E2: one kill pays exactly the GML XP, once. GM's only kill payout is
## state_DROP_step.gml:12-18 (`xp && !drop_item_obj` at the DROP end;
## damage_gob.gml never pays). Values = dl_XP_DEFAULT[XP_IDX] of each
## object's data row (combat.json xp_idx = data_go_prop2 col 7).
func _run_death(g: GameObj) -> void:
	for i in 400:                               # boss ceremony = 287 ticks
		if g.is_queued_for_deletion() or g._death_done:
			return
		if g.is_boss:
			g.boss_death_tick()
		else:
			g.death_tick()


func _re2_xp_checks() -> void:
	print("")
	print("== R-E2: one kill = exactly the GML XP (state_DROP_step.gml:12-18) ==")
	var xp_keep := Player.xp_pending
	var kc1 := GameObj.kill_count1
	var kc2 := GameObj.kill_count2
	var gc := GameObj.gcounter1
	GameObj.gcounter1 = 1
	# walker: MoblA ver 1, XP_IDX $0A -> 10 (sword: damage_gob + die_start)
	var xw := StatTables.xp_for(int(CombatData.obj("MoblA", 1).get("xp_idx", -1)))
	GameObj.kill_count1 = 0
	GameObj.kill_count2 = 0
	var w := EnemyWalker.make("MoblA", 1)
	Player.xp_pending = 0
	if w.damage_gob(w.cur_hp, null, w.xl + 8):
		w.die_start()
	_run_death(w)
	var got_w := Player.xp_pending
	w.free()
	# pushable crush (Pushable_update.gml:115-121 damage_gob(id, hp, 0))
	GameObj.kill_count1 = 0
	GameObj.kill_count2 = 0
	var w2 := EnemyWalker.make("MoblA", 1)
	var pb := Pushable.make(1)
	Player.xp_pending = 0
	pb.crush_kill(w2)
	_run_death(w2)
	var got_p := Player.xp_pending
	w2.free()
	pb.free()
	# caster: WizaA ver 1, XP_IDX $15
	var xc := StatTables.xp_for(int(CombatData.obj("WizaA", 1).get("xp_idx", -1)))
	GameObj.kill_count1 = 0
	GameObj.kill_count2 = 0
	var cz := EnemyCaster.make(EnemyCaster.Kind.WIZARD, _db().get("WizaA", {}), 1)
	Player.xp_pending = 0
	if cz.damage_gob(cz.cur_hp, null, cz.xl + 8):
		cz.die_start()
	_run_death(cz)
	var got_c := Player.xp_pending
	cz.free()
	# spawner child (is_from_spawner): same DROP-end payout when no drop rolls
	GameObj.kill_count1 = 0
	GameObj.kill_count2 = 0
	var sc := EnemyWalker.make("MoblA", 1)
	sc.add_to_group("from_spawner")
	Player.xp_pending = 0
	if sc.damage_gob(sc.cur_hp, null, sc.xl + 8):
		sc.die_start()
	_run_death(sc)
	var got_s := Player.xp_pending
	sc.free()
	# boss: Horsehead XP_IDX $15 = 100 (GameObjectData_Create:827)
	var hb := BossHorsehead.new()
	var xb := StatTables.xp_for(21)
	Player.xp_pending = 0
	if hb.hurt(hb.cur_hp):
		hb.die_start()
	_run_death(hb)
	var got_b := Player.xp_pending
	hb.free()
	check(got_w == xw, "re2_ walker MoblA01 kill pays %d once (got %d)" % [xw, got_w])
	check(got_p == xw, "re2_ pushable crush pays %d once (got %d)" % [xw, got_p])
	check(got_c == xc, "re2_ caster WizaA01 kill pays %d once (got %d)" % [xc, got_c])
	check(got_s == xw, "re2_ spawner child MoblA01 kill pays %d once (got %d)" % [xw, got_s])
	check(got_b == xb and xb == 100, "re2_ boss Horsehead kill pays %d once at the DROP end (got %d)" % [xb, got_b])
	GameObj.kill_count1 = kc1
	GameObj.kill_count2 = kc2
	GameObj.gcounter1 = gc
	Player.xp_pending = xp_keep


## R-E2 item 2: Rebonack GM-exact collisions / tiers (RebonackA_update.gml).
## View 0,0 480x270 so the horse at (100,100) is wholly on-screen (ocs 0).
func _re2_reb_make(parent: Node) -> BossRebonack:
	var rb := BossRebonack.new()
	if parent != null:
		parent.add_child(rb)
	rb.place_px(100, 100)
	rb.director.st = BossDirector.St.DUEL
	rb.director.arena_xl = 0
	rb.director.arena_w = 256
	rb.director.arena_xr = 256
	rb.turn_timer = 0
	rb.move_timer = 40                         # sway branch: no charge step
	rb.update_idx = 1                          # GO_can_collide_this_frame on even counter1
	return rb


func _re2_rebonack_checks() -> void:
	print("")
	print("== R-E2: Rebonack hitboxes / lance / tiers (RebonackA_update) ==")
	var gc_keep := GameObj.gcounter1
	var vx := GmView.xl
	var vy := GmView.yt
	GmView.xl = 0
	GmView.yt = 0
	# (a) BodyHB by facing: mod_RebonackA_HBBalance 1 (init_mod_control_props
	# .gml:178); `if (facing_dir)` -> RGT 2 (row [2,3,13,24]) else LFT 13
	# (row [18,3,13,24]) (:58-68, init2:46-47)
	var pl := Player.new()
	pl.xl = 400
	pl.yt = 100
	var rb := _re2_reb_make(null)
	GameObj.gcounter1 = 1
	rb.facing = 1
	rb.tick(pl)
	var b2 := rb.body_box()
	var ok_r := rb.body_hb_idx == 2 and b2 == Rect2(rb.xl + 2, rb.yt + 3, 13, 24)
	rb.facing = -1
	rb.tick(pl)
	var b13 := rb.body_box()
	check(ok_r and rb.body_hb_idx == 13 and b13 == Rect2(rb.xl + 18, rb.yt + 3, 13, 24),
		"re2_ rebonack BodyHB facing +1 -> row 2 (xl+2,yt+3,13x24), -1 -> row 13 (xl+18) (:58-68)")
	# contact on LAST update's cs & 16: the body pass sets it (update_idx 1,
	# even counter1), damage lands on the next update's :54-57
	rb = _re2_reb_make(null)
	rb.facing = 1
	pl = Player.new()
	pl.xl = rb.xl - 4                          # PC body over row 2, clear of the lance
	pl.yt = rb.yt
	GameObj.gcounter1 = 4
	rb.tick(pl)
	var set16 := rb._cs16 and pl.iframes_timer == 0
	GameObj.gcounter1 = 6
	rb.tick(pl)
	check(set16 and pl.iframes_timer == Player.IFRAMES_HIT,
		"re2_ rebonack contact: cs|=16 on update N (GOB_body_collide_pc_body_1a:5-7), PC_take_damage on N+1 (:54-57)")
	# (b) shield clank exits before hover/move: ShieldHB 5 = [17,1,5,16,33]
	# (cols xoff_R, xoff_L, yoff, w, h) facing +1 -> (xl+17, yt+5, 16x33); a
	# facing-left stand stab spans
	# pc.xl-14 .. pc.xl+1 at y pc.yt+7 (PC sword_box)
	rb = _re2_reb_make(null)
	rb.facing = 1
	rb.hspd = 64                               # 4 px/f if updateX ran
	pl = Player.new()
	pl.xl = rb.xl + 30
	pl.yt = rb.yt
	pl.x_scale = -1
	pl.behavior = Player.Behavior.STAB_STAND
	var sr := rb.shield_rect()
	var x0 := rb.xl
	var y0 := rb.yt
	GameObj.gcounter1 = 0                      # hover frame (would move y -1)
	rb.tick(pl)
	check(sr == Rect2(rb.xl + 17, rb.yt + 5, 16, 33) and rb.xl == x0 and rb.yt == y0,
		"re2_ rebonack shield clank (ShieldHB 5 at xl+17,yt+5,16x33) exits before hover/updateX (:41-44)")
	# (c) the lance: SwordHB at xl + XOFF_DATA[Turn_timer>>2] + 15 (facing +1),
	# yt + 25, 15x2 (udp:33-45, init2:52-53); on the PC body with no iframes
	# -> PC_take_damage, then vspd (254<<1)&255 = 252, hspd 24*dir_to_pc (+1)
	rb = _re2_reb_make(null)
	rb.facing = 1
	pl = Player.new()
	pl.xl = rb.xl + 18
	pl.yt = rb.yt
	var hp_keep := Player.hp
	Player.hp = 255                            # atk 4 vs level_lif 1 = 96 (data_stat_damage) would kill + respawn
	GameObj.gcounter1 = 1
	var lr := rb.lance_rect()
	rb.tick(pl)
	Player.hp = hp_keep
	check(lr == Rect2(rb.xl + 15, rb.yt + 25, 15, 2) and pl.iframes_timer == Player.IFRAMES_HIT
			and pl.vspd == 252 and pl.hspd == 24,
		"re2_ rebonack lance hits PC: iframes 84, vspd 254<<1 = 252, hspd 24 (GOB_sword_collision_1a:4-15)")
	pl.vspd = 0
	pl.hspd = 0
	rb.tick(pl)
	check(pl.vspd == 0 and pl.hspd == 0,
		"re2_ rebonack lance with PC iframes set: no damage, no boss launch (:6-8)")
	# (d) sword damage = dl_ATTACK_DAMAGE[level_atk] via the body pass
	rb = _re2_reb_make(null)
	rb.facing = 1
	rb.set_vitals(16, 0)
	pl = Player.new()
	pl.xl = rb.xl + 16                         # facing-left stab spans xl+2..xl+17 (shield starts at 17)
	pl.yt = rb.yt + 4                          # blade at yt+11 (row 2 spans yt+3..27)
	pl.x_scale = -1
	pl.behavior = Player.Behavior.STAB_STAND
	pl.iframes_timer = 10
	var atk_keep := Player.atk_level
	Player.atk_level = 1                       # f.level_atk 1 -> dl_ATTACK_DAMAGE[1] = 2
	GameObj.gcounter1 = 1
	rb.tick(pl)
	Player.atk_level = atk_keep
	check(rb.cur_hp == 14,
		"re2_ rebonack sword hit at level_atk 1 = dl_ATTACK_DAMAGE[1] 2 -> hp 16 -> 14 (get_pc_attack_damage.gml:1) (got %d)" % rb.cur_hp)
	# (e)+(f) knight tier: GameObject_create(.., 30, 1 + (ver == 2)) (:147-148);
	# Rebonack01B 01 HP_IDX $11 -> 48, XP_IDX $19 -> 300, atk 1; 02 HP_IDX $1B
	# -> 192, XP_IDX $1C -> 600, atk 3 (GameObjectData_Create.gml:840-841)
	var host := Node2D.new()
	rb = _re2_reb_make(host)
	rb._dismount()
	var k1: GameObj = rb._knuckle
	var ok1: bool = k1 != null and k1.max_hp == 48 and k1.xp_award == 300 and k1.attack_level == 1
	var host2 := Node2D.new()
	var rb2 := _re2_reb_make(host2)
	rb2.set_combat("Rebonack01A", 2)
	rb2._dismount()
	var k2: GameObj = rb2._knuckle
	check(ok1 and k2 != null and k2.max_hp == 192 and k2.xp_award == 600 and k2.attack_level == 3,
		"re2_ rebonack knight ver 1: hp 48 / xp 300 / atk 1; horse ver 2 -> knight ver 2: 192 / 600 / atk 3")
	check(rb2.ver == 2 and rb2.pal_override == "PUR",
		"re2_ rebonack ver 2 via set_combat: ver 2, PI_MOB_PUR palette (RebonackA_init2.gml:3-5)")
	# Rebonack01B xp 300 pays 301 at its DROP end (state_DROP_step.gml:15)
	var xp0 := Player.xp_pending
	k1.cur_hp = 0
	k1.die_start()
	_run_death(k1)
	check(Player.xp_pending - xp0 == 301,
		"re2_ rebonack knight xp 300 pays 301 once (`xp == 300 && ancestor 30`, state_DROP_step.gml:15) (got %d)" % (Player.xp_pending - xp0))
	# (g) phase 2 -> 3 when the horse is wholly off-screen (!ocsH1, :181-184)
	rb.place_px(GmView.xl + GmView.w + 40, 100)
	rb.tick(pl)
	var parked := rb.horse_parked
	rb2.place_px(GmView.xl + GmView.w - 20, 100)
	rb2.tick(pl)
	check(parked and not rb2.horse_parked,
		"re2_ rebonack phase 3 only when every x sample is off-view (!ocsH1); partly on-screen stays phase 2")
	for n in [k1, k2]:
		if is_instance_valid(n):
			GameObj.dl_gob1.erase(n)
	host.free()
	host2.free()
	GameObj.gcounter1 = gc_keep
	GmView.xl = vx
	GmView.yt = vy


## R-E2 item 3: BossBot split (BossBot_update.gml:1-6 + BossBot_update_2.gml)
## and the Mau on-screen cap (Spawner_Mau_update.gml:31-40).
func _re2_item3_checks() -> void:
	print("")
	print("== R-E2: BossBot split / Mau cap ==")
	GameObj.go_mgr_room_start()                # 32 free dl_gob1 slots
	GmRandom.reset()
	GmRandom.seed_now()
	for i in 40:
		GmRandom.tick()
	var host := Node2D.new()
	get_root().add_child(host)
	var bb := EnemyBossBot.make(_db()["BoBoA"], 1)
	host.add_child(bb)
	bb.place_px(250, 300)
	bb.xl = 250
	bb.yt = 300
	bb.cur_hp = bb.hp_max - 9                  # :1 hp < dl_HP[HP_IDX] - 8
	var xp0 := Player.xp_pending
	var bb_pc := Player.new()
	bb_pc.xl = 900
	bb.tick(bb_pc)
	bb_pc.free()
	var bots: Array = []
	for c in host.get_children():
		if c is EnemyBot:
			bots.append(c)
	# :4-32 x = xl + {-24,-24,-8,-8,8} + 1; y = yt + {4,8,0,8,4} + carry, the
	# carry only for i 4 here: byte(250) + 8 > 255, then 0 + byte(255) + 1 > 255
	var want_xy := [Vector2i(227, 304), Vector2i(227, 308), Vector2i(243, 300),
		Vector2i(243, 308), Vector2i(259, 305)]
	var xy_ok := bots.size() == 5
	var hs_ok := bots.size() == 5
	var hp_ok := bots.size() == 5
	for i in bots.size():
		var b: EnemyBot = bots[i]
		xy_ok = xy_ok and Vector2i(b.xl, b.yt) == want_xy[i]
		hs_ok = hs_ok and b.hspd == ((GmRandom.byte(2 + b.update_idx) & 31) + 240) & 255 \
			and b.vspd == 208 and b.stun_timer == 1
		hp_ok = hp_ok and b.cur_hp == 216
	check(xy_ok, "re2_ bossbot split: 5 Bot_A at xl+{-23,-23,-7,-7,9}, yt+{4,8,0,8,5} (i 4 carry, BossBot_update_2:4-32)")
	check(hs_ok, "re2_ bossbot split hspd = (dl_RandomOG[2 + Bot.update_idx] & 31) + 240, vspd 208, stun 1 (:35-39)")
	check(hp_ok, "re2_ bossbot split Bot hp = dl_HP[HP_IDX 28] = 216 (:37-38, init_data_hp.gml:29)")
	check(Player.xp_pending == xp0 and bb.is_queued_for_deletion(),
		"re2_ bossbot split is state 0: removed, no EXPLODE / no xp (BossBot_update.gml:3)")
	host.free()
	# Mau cap: every NORMAL Mau_A with any x sample on-screen counts
	GameObj.go_mgr_room_start()
	var vx := GmView.xl
	var vy := GmView.yt
	GmView.xl = 0
	GmView.yt = 0
	var h2 := Node2D.new()
	get_root().add_child(h2)
	var sp := Spawner.new()
	h2.add_child(sp)
	var xs := [40, 200, 600, 300]               # 600: wholly off the 480-wide view
	var maus: Array = []
	for x in xs:
		var m := EnemyFloat.make("Mau_A", 1)
		m.set_combat("Mau_A", 1)
		m.add_to_group("enemies")
		h2.add_child(m)
		m.xl = x
		m.yt = 100
		maus.append(m)
	(maus[3] as GameObj).dstate = GameObj.DState.EXPLODE
	var c2 := sp.mau_on_screen()
	(maus[3] as GameObj).dstate = GameObj.DState.NORMAL
	var c3 := sp.mau_on_screen()
	check(c2 == 2 and c3 == 3,
		"re2_ Mau cap count: NORMAL + ocsH1 only (off-view / EXPLODE excluded), 3 = no spawn (Spawner_Mau_update:31-40) (got %d/%d)" % [c2, c3])
	h2.free()
	GmView.xl = vx
	GmView.yt = vy
	GameObj.go_mgr_room_start()


## H1: Helmethead head pop / hp reset (Helmethead_update.gml:20-105).
## Boss at (300,120): BodyHB 51 = (302,110,13x33), ShieldHB 3 = (300,125,
## 17x33). A facing-left stand stab from pc (314,105) spans x 300..315,
## y 112..116 -- on the helmet line, above the shield.
func _h1_hm_setup(host: Node2D) -> BossHelmethead:
	var hm := BossHelmethead.new()
	host.add_child(hm)
	hm.place_px(300, 120)
	hm.facing = 1                              # turned to Link already (Boss_update_3.gml:4)
	hm.director.st = BossDirector.St.DUEL
	return hm


func _h1_stab_pc(y: int) -> Player:
	var pl := Player.new()
	pl.xl = 314
	pl.yt = y
	pl.x_scale = -1
	pl.behavior = Player.Behavior.STAB_STAND
	return pl


func _h1_helmethead_checks() -> void:
	print("")
	print("== H1: Helmethead head pop (Helmethead_update.gml:20-105) ==")
	var gc_keep := GameObj.gcounter1
	var atk_keep := Player.atk_level
	var q_keep := SaveGame.quest_num
	var vx := GmView.xl
	var vy := GmView.yt
	GmView.xl = 0
	GmView.yt = 0
	Player.atk_level = 1                       # dl_ATTACK_DAMAGE[1] = 2
	SaveGame.quest_num = 1
	GameObj.go_mgr_room_start()
	GameObj.gcounter1 = 1                      # not a shot / timer frame
	var host := Node2D.new()
	get_root().add_child(host)
	var hm := _h1_hm_setup(host)
	check(hm.max_hp == 48 and hm.xp_award == 200,
		"h1_ Helmethead q1 vitals = data HP_IDX 17 -> 48, XP_IDX 23 -> 200 (GameObjectData_Create.gml:830)")
	var pl := _h1_stab_pc(105)
	hm.tick(pl)
	var heads: Array = []
	for c in host.get_children():
		if c is EnemyFenser:
			heads.append(c)
	# first hit: damage 2 then the :70-104 pop: Head_spawn_timer = DURATION2
	# 32, hp = dl_HP[17] 48 - min(3, 2) * Head_num 1 = 46, Head_num -> 2
	check(hm.cur_hp == 46 and hm.head_spawn_timer == 32 and hm.heads_popped == 1,
		"h1_ hit pops head 1: hp = 48 - min(3,2)*1 = 46, Head_spawn_timer 32 (:70-88) (got %d/%d)" % [hm.cur_hp, hm.head_spawn_timer])
	var f: EnemyFenser = heads[0] if heads.size() == 1 else null
	check(f != null and f.xl == 300 and f.yt == 107 and f.cur_hp == 216 and f.hspd == 240
			and f.vspd == 208 and f.is_from_helmethead == 1 and f.facing == 1 and f.update_idx >= 0,
		"h1_ GameObject_create(xl, yt-13, 28): Fenser at (300,107), hp dl_HP[28] 216, hspd (16*-1)&255 240, vspd 208 (:89-103)")
	# while the head respawns: BodyHB_IDX2 52, react_sword 0 -> no damage
	hm._sword_latch = false
	hm.tick(pl)
	check(hm.cur_hp == 46 and hm.body_hb_idx == 52 and hm.react_sword == 0,
		"h1_ Head_spawn_timer > 0: BodyHB 51+1, react_sword 0 -> the sword passes (:20-36)")
	# the shield clanks a stab at body height (y 127..131 on ShieldHB 3)
	hm.head_spawn_timer = 0
	hm._sword_latch = false
	var pl2 := _h1_stab_pc(120)
	hm.tick(pl2)
	check(hm.cur_hp == 46 and hm.heads_popped == 1,
		"h1_ ShieldHB 3 (xl+0, yt+5, 17x33) clanks a body-height stab: no damage, no pop (Boss_update_2.gml:8-11)")
	# Head_num 4 = Head_COUNT: plain damage, no pop
	hm.heads_popped = 3
	hm._sword_latch = false
	pl = _h1_stab_pc(105)
	hm.tick(pl)
	var n_heads := 0
	for c in host.get_children():
		if c is EnemyFenser:
			n_heads += 1
	check(hm.cur_hp == 44 and n_heads == 1 and hm.head_spawn_timer == 0,
		"h1_ Head_num == Head_COUNT 4 (MoreHead=1): hit = plain damage 46 -> 44, no pop (:70)")
	# quest 2: hp_IDX 22 (96), timer 32 + 24 (mod_Quest2BossDifficulty = 1)
	SaveGame.quest_num = 2
	var hq := _h1_hm_setup(host)
	pl = _h1_stab_pc(105)
	hq.tick(pl)
	check(hq.cur_hp == 94 and hq.head_spawn_timer == 56,
		"h1_ quest 2 pop: hp dl_HP[22] 96 - 2*1 = 94, timer 32+24 = 56 (:80-88)")
	SaveGame.quest_num = 1
	# no free dl_gob1 slot: GameObject_create returns -4, no head, Head_num++
	var fill: Array = []
	while true:
		var dn := Node2D.new()
		if GameObj.add_to_update_list_b1(dn) == -1:
			dn.free()
			break
		fill.append(dn)
	var hn := _h1_hm_setup(host)
	pl = _h1_stab_pc(105)
	var before := 0
	for c in host.get_children():
		if c is EnemyFenser:
			before += 1
	hn.tick(pl)
	var after := 0
	for c in host.get_children():
		if c is EnemyFenser:
			after += 1
	check(after == before and hn.heads_popped == 1 and hn.cur_hp == 46,
		"h1_ pool full: no Fenser (GameObject_create -4), but Head_num++ and hp reset still run (:84-104)")
	GameObj.go_mgr_room_start()
	for dn in fill:
		dn.free()
	host.free()
	GameObj.gcounter1 = gc_keep
	Player.atk_level = atk_keep
	SaveGame.quest_num = q_keep
	GmView.xl = vx
	GmView.yt = vy


## H1: Fenser (Fenser_init2 / Fenser_update). Floor = solid row 25 (y 200).
func _h1_fenser_checks() -> void:
	print("")
	print("== H1: Fenser (Fenser_init2 / Fenser_update) ==")
	var gc_keep := GameObj.gcounter1
	var vx := GmView.xl
	var vy := GmView.yt
	GmView.xl = 0
	GmView.yt = 0
	GameObj.go_mgr_room_start()
	var sw := 64
	var sh := 32
	var sol := PackedInt32Array()
	sol.resize(sw * sh)
	for c in sw:
		sol[25 * sw + c] = 1
	# init2: get_ground_y(x 304, 107, +1) -> row 25 top 200; Rise_YT 200-96
	var f := EnemyFenser.make(300, 107, sol, sw, sh)
	check(f.rise_YT == 104 and f.rise_yt == 104 and f.body_hb_idx == 22 and f.attack_level == 2,
		"h1_ Fenser init2 Rise_YT = GROUND_Y 200 - 96 = 104; data HBv 22, atk 2 (Fenser_init2:2-12)")
	# floor bounce: yt 187 (csBtm1Y 200 in row 25; csLft2 y 199 clear),
	# vspd 32, hspd 240. :29-48 timer 48, hspd (240>>1)|128 = 248, Bounce_vspd
	# 32 -> vspd 224, Bounce_vspd 24, counter 1, snap yt -= 200&7 = 0;
	# :74-75 updateY -2 -> 185, vspd 226. updateX first: hspd 240 = -1 px.
	f.yt = 187
	f.vspd = 32
	f.hspd = 240
	GameObj.gcounter1 = 5
	f.tick(null)
	check(f.counter == 1 and f.timer == 48 and f.bounce_vspd == 24 and f.vspd == 226
			and f.hspd == 248 and f.yt == 185 and f.xl == 299,
		"h1_ Fenser floor bounce: timer 48, hspd 248, vspd -32 then +2 = 226, yt 187 -> 185 (:29-75) (got c%d t%d v%d h%d y%d x%d)"
			% [f.counter, f.timer, f.vspd, f.hspd, f.yt, f.xl])
	# the PC sword never hits it (no GOB_body_collide_pc_sword in Fenser_update)
	var pl := Player.new()
	pl.xl = f.xl + 10
	pl.yt = f.yt - 8
	pl.x_scale = -1
	pl.behavior = Player.Behavior.STAB_STAND
	pl.iframes_timer = 50
	var hp0 := f.cur_hp
	f.tick(pl)
	check(f.cur_hp == hp0, "h1_ Fenser ignores the PC sword (Fenser_update.gml has no sword pass)")
	# drift shot: counter 3, Rise_done 1, control 127 -> 128 (&127 == 0),
	# facing +1 == dir_to_pc; goDist1(340, 300) = 84 + 211 = 295 & 255 = 39,
	# (39 - 20) >> 4 = 1 -> vspd $14 20, hspd $0A 10 (:113-140)
	var host := Node2D.new()
	get_root().add_child(host)
	var f2 := EnemyFenser.make(300, 120, sol, sw, sh)
	host.add_child(f2)
	f2.counter = 3
	f2.rise_done = 1
	f2.control = 127
	f2.facing = 1
	f2.hspd = 0
	f2.vspd = 0
	var pl3 := Player.new()
	pl3.xl = 340
	pl3.yt = 120
	pl3.iframes_timer = 50
	GameObj.gcounter1 = 5
	check(EnemyFenser.go_dist1(340, 300) == 39, "h1_ goDist1(pc 340, xl 300) = 39 (goDist1.gml:1-5)")
	f2.tick(pl3)
	var shot: Projectile = null
	for c in host.get_children():
		if c is Projectile:
			shot = c
	check(shot != null and shot.kind == "bullet1" and shot.vspd == 20 and shot.hspd == 10
			and shot.xl == 304 and shot.yt == 125 and shot._mob_idx == "BLU",
		"h1_ Fenser fires Bullet1 v1: idx 1 -> vspd $14, hspd $0A at (xl+4, yt+5), BLU (:113-140)")
	host.free()
	f.free()
	GameObj.go_mgr_room_start()
	GameObj.gcounter1 = gc_keep
	GmView.xl = vx
	GmView.yt = vy


## Barba GM y/pit model (Barba_init2.gml:15-84, Barba_update.gml:30-66 /
## :239-258): a 1024x256 room mirroring PalcF_033's row-29 pits (measured:
## cols 20-23, 32-37, 44-47, 54-59, 72-75), ceiling row 0, left wall col 17,
## lava (liquid 172) rows 28-31, _Arena_x180 = 384.
func _barba_gm_model_checks() -> void:
	print("== BARBA GM model: dg_PITS scan, pit pick, integer rise, DECEND ==")
	var w := 128
	var h := 32
	var sol := PackedInt32Array()
	sol.resize(w * h)
	var liq := PackedInt32Array()
	liq.resize(w * h)
	for c in w:
		sol[c] = 1                                       # ceiling row 0
		for r in range(28, 32):
			liq[r * w + c] = 172
			var pit := (c >= 20 and c <= 23) or (c >= 32 and c <= 37) \
				or (c >= 44 and c <= 47) or (c >= 54 and c <= 59) \
				or (c >= 72 and c <= 75)
			sol[r * w + c] = 0 if pit else 1
	for r in h:
		sol[r * w + 17] = 1                              # left wall col 17
	var v_keep := [GmView.xl, GmView.yt]
	GmView.room_start(1024, 256, 1)                      # scene_view.json PalcF_033 = 1
	GmView.yt = GmView.cam_yt_min()                      # 256-270-8 = -22 (cam_yt_min.gml:21-26)
	GmView.xl = 144
	var bp := BossBarba.new()
	bp.position = Vector2(504, 192)
	bp.solid = sol
	bp.director.arena_x = 384                            # _Arena_x180
	bp.setup_pits(liq, w, h)
	# arena: ceiling row 1, wall col 17 -> xl 144 (clamp 384-240..376), w 480
	# (Boss_init_2.gml:13-29). Pit scan from col (144>>3)-1 = 17 along row
	# ((((113>>8)+1)<<8)-24)>>3 = 29: runs (20,4) (32,6) (44,4) (54,6) (72,4)
	# then the non-solid search from 76 runs off the 128-col camera grid ->
	# default 76 -> stop (Barba_init2.gml:46-61); unpacked << 3 (:63-71).
	check(bp.director.arena_xl == 144 and bp.director.arena_w == 480
		and bp.pits == ([Vector2i(160, 32), Vector2i(256, 48), Vector2i(352, 32),
			Vector2i(432, 48), Vector2i(576, 32)] as Array[Vector2i]),
		"bgm_ dg_PITS = find_clm_solid runs on row 29 from col 17: 5 pits [xl,w] (Barba_init2.gml:46-71)")
	# no _Arena_x prop: Boss_init_2.gml:1 arena_x = g.rm_w_ = 1024 >> 1 = 512
	var bpf := BossBarba.new()
	bpf.position = Vector2(504, 192)
	bpf.solid = sol
	bpf.setup_pits(liq, w, h)
	check(bpf.director.arena_x == 512,
		"bgm_ no _Arena_x row: arena_x = g.rm_w_ = 512, not the spawn x (Boss_init_2.gml:1)")
	bpf.free()
	# YT_HIDE = viewYB()+8 = 248+8 = 256 -> y 264 (:15-16); Attack1_Y =
	# ((113>>8)<<8)+144 = 144 (:29); Liquid_YT: col 48 rows 31..28 lava, row
	# 27 not -> (27+1)<<3 = 224 (:72-84)
	check(bp.yt_hide == 256 and bp.y == 264 and bp.attack1_y == 144 and bp.lava_y == 224
		and not bp.emerged(),
		"bgm_ YT_HIDE 256 (y 264), Attack1_Y 144, Liquid_YT 224 (Barba_init2.gml:15-16,29,72-84)")
	bp.director.st = BossDirector.St.DUEL
	bp.director.start_timer = 0
	var pl := Player.new()
	pl.xl = 892                                          # pc.x 900: right of every pit
	pl.yt = 100
	# HIDE with tokens: Pit_idx = 1 + irandom(5-3) in 1..3; pc.x right of the
	# pit centre -> X = xl + w - min(16, w>>1) (Barba_update.gml:35-53)
	bp.attack1_tokens = 3
	bp.timer = 0
	bp.state = BossBarba.HIDE
	bp.tick(pl)
	var want_r := {1: 256 + 48 - 16, 2: 352 + 32 - 16, 3: 432 + 48 - 16}
	check(bp.state == BossBarba.RISE and bp.pit_idx >= 1 and bp.pit_idx <= 3
		and bp.pit_x == int(want_r.get(bp.pit_idx, -1)),
		"bgm_ tokens -> inner pit 1..3, X on the PC-side edge: idx %d x %d (Barba_update.gml:35-53)" % [bp.pit_idx, bp.pit_x])
	# RISE with tokens: y -= 3 while y >= 144: 264 - 3*41 = 141 after 41
	# frames; frame 42 arms ATTACK with timer Attack1_DURATION2 160 (:56-66)
	for i in 41:
		bp.tick(pl)
	var y41 := bp.y
	var st41 := bp.state
	bp.tick(pl)
	check(y41 == 141 and st41 == BossBarba.RISE and bp.state == BossBarba.ATTACK
		and bp.timer == 160 and bp.y == 141,
		"bgm_ rise 3px/f integer: 264 -> 141 in 41 frames, then ATTACK timer 160 (Barba_update.gml:56-66)")
	# HIDE without tokens: Pit_idx = (5-1) * irandom(1) in {0,4}; pc.x LEFT
	# of every pit -> X = xl + min(16, w>>1)
	pl.xl = -8                                           # pc.x 0
	bp.attack1_tokens = 0
	bp.timer = 0
	bp.y = 264
	bp.state = BossBarba.HIDE
	bp.tick(pl)
	var want_l := {0: 160 + 16, 4: 576 + 16}
	check(bp.state == BossBarba.RISE and (bp.pit_idx == 0 or bp.pit_idx == 4)
		and bp.pit_x == int(want_l.get(bp.pit_idx, -1)),
		"bgm_ no tokens -> outer pit 0/4, X on the PC-side edge: idx %d x %d (Barba_update.gml:39-53)" % [bp.pit_idx, bp.pit_x])
	# RISE without tokens: while yt > rm_h - (8<<4) = 128: yt 256 - 3*43 =
	# 127 (y 135) after 43 frames, then ATTACK (:57)
	for i in 43:
		bp.tick(pl)
	var y43 := bp.y
	bp.tick(pl)
	check(y43 == 135 and bp.state == BossBarba.ATTACK,
		"bgm_ tokenless rise stops at yt 127 <= rm_h-128 (y 135) after 43 frames (Barba_update.gml:57-59)")
	# ATTACK bob (:74-84): pump timer 160 -> 159 (odd: no move), -> 158 (even;
	# 158 = %10011110, so 158 & 32 = 0 -> y - 1)
	var yb0 := bp.y
	bp.tick(pl)
	var yb1 := bp.y
	bp.tick(pl)
	check(bp.timer == 158 and yb1 == yb0 and bp.y == yb0 - 1,
		"bgm_ ATTACK bob: odd timer holds, even timer 158 (&32 = 0) -> y - 1 (Barba_update.gml:74-84)")
	# DECEND (:239-258): y += 2 until yt >= YT_HIDE; with tokens left -> HIDE
	# timer Attack1_DURATION3 96
	bp.state = BossBarba.SINK
	bp.attack1_tokens = 2
	bp.y = 264 - 4                                       # yt 252 < 256
	bp.tick(pl)
	var yd1 := bp.y
	bp.tick(pl)
	bp.tick(pl)
	check(yd1 == 262 and bp.state == BossBarba.HIDE and bp.timer == 96,
		"bgm_ DECEND +2/f to YT_HIDE, then HIDE timer = Attack1_DURATION3 96 (Barba_update.gml:240-257)")
	# ATTACK3 arm (:246-250): 8 + 3*(q>=2) + ((HP-hp) div (HP/3))*2 +
	# irandom(round_(t*0.25)); HP 248 hp 166: 82 div 82.67 = 0 -> 11 +
	# irandom(round_(2.75) = 3) = 11..14; round_(2.5) = 3 (halves UP,
	# round_.gml:1-8), round_(2.25) = 2
	var qn := SaveGame.quest_num
	SaveGame.quest_num = 2
	bp.max_hp = 248
	bp.cur_hp = 166
	bp.attack1_tokens = 0
	bp.y = 264
	bp.state = BossBarba.SINK
	bp.tick(pl)
	SaveGame.quest_num = qn
	check(bp.state == BossBarba.ATTACK3 and bp.a3_tokens >= 11 and bp.a3_tokens <= 14
		and BossBarba._round_div(10, 4) == 3 and BossBarba._round_div(9, 4) == 2,
		"bgm_ ATTACK3 tokens 11..14 (div truncates (HP-hp)/(HP/3), round_ halves up) (Barba_update.gml:246-250)")
	pl.free()
	bp.free()
	GmView.xl = v_keep[0]
	GmView.yt = v_keep[1]


## H1 stub host for Spawner_NPC: records spawn_townsperson(x, yt, dir, ver).
class NpcHost extends Node2D:
	var calls: Array = []
	func spawn_townsperson(sx: int, sy: int, dir: int, vr: int) -> void:
		calls.append([sx, sy, dir, vr])


## H1 item 2: Wosu / Boggnipp / NPC spawners (Spawner_*_update.gml). Grid
## 64x34 cells (512x272 px), floor rows 30-33 (top y 240); view (16, 8).
func _h1_spawner_checks() -> void:
	print("")
	print("== H1: Wosu / Boggnipp / NPC spawners ==")
	var keep_vx := GmView.xl
	var keep_vy := GmView.yt
	var keep_edge := GmView.view_at_rm_edge
	var keep_pmax := GmView.view_y_page_max
	var keep_rmh := GmView.rm_h
	var keep_gc := GameObj.gcounter1
	var keep_held := GameInput.held
	GmView.xl = 16
	GmView.yt = 8
	GmView.view_at_rm_edge = 0
	GameInput.held = 0
	GameObj.go_mgr_room_start()
	var gw2 := 64
	var gh2 := 34
	var sol := PackedInt32Array()
	sol.resize(gw2 * gh2)
	for r in range(30, 34):
		for c in gw2:
			sol[r * gw2 + c] = 1
	var rb := PackedByteArray()
	rb.resize(GmRandom.SIZE)
	rb[4] = 2                                  # slot 3: rand() = 2
	GmRandom._b = rb
	GmRandom._started = true
	var pl := Player.new()
	pl.xl = 250
	pl.yt = 200
	var sh := SpawnHost.new()
	get_root().add_child(sh)

	# Wosu: Spawner_Wosu_update.gml:14-27. rand 2: bit 0 clear -> enemy_spawn_1
	# facing -sign_(0) = +1 (xl viewXL - ww_ 8 = 8); _RAND & 2 -> hspd 20.
	# _YT = get_ground_y(rm_w_ 256, GROUND_Y_BASE rm_h - 24 = 248, up) = 240
	# (row 31 is solid, row 29 open -> (29 + 1) << 3); yt = 240 - hh 32 - 8 = 200
	var sw := Spawner.new()
	sw.kind = "wosu_edge"
	sw.emit_name = "WosuA"
	sw.solid = sol
	sw.solid_w = gw2
	sw.solid_h = gh2
	sw.set_meta("update_idx", 3)
	sh.add_child(sw)
	GameObj.gcounter1 = 128
	sw.tick(pl)
	if sh.built.size() == 1:
		var w: GameObj = sh.built[0]
		check(w.xl == 8 and w.yt == 200 and w.hspd == 20 and w.get("facing") == 1,
			"h1_ wosu: xl viewXL-8 = 8, yt ground 240 - 32 - 8 = 200, rand&2 -> hspd 20 (got %d,%d,%d)"
				% [w.xl, w.yt, w.hspd])
	else:
		check(false, "h1_ wosu spawned once (got %d)" % sh.built.size())
	# rand 1: facing -1 (right edge 16 + 480 - 8 = 488), !(_RAND & 2) -> 12 * -1
	rb[4] = 1
	GmRandom._b = rb
	sh.built.clear()
	sh.made.clear()
	GameObj.gcounter1 = 256
	sw.tick(pl)
	check(sh.built.size() == 1 and (sh.built[0] as GameObj).xl == 488
			and (sh.built[0] as GameObj).hspd == 244,
		"h1_ wosu rand 1: facing -1 -> xl 488, hspd (12 * -1) & 255 = 244")
	# cap: the 2 spawned + 2 more = 4 WosuA -> no spawn (:1-13). Audit fix:
	# the 2 extra are finished deaths (_death_done, no longer in sign(state))
	# -- :1 instance_number(WosuA) >= 4 still counts them
	for i in 2:
		var wx: GameObj = sh._make_regular_enemy("WosuA", 1, 0, 0)
		wx._death_done = true
		sh.add_child(wx)
	sh.built.clear()
	sh.made.clear()
	GameObj.gcounter1 = 384
	sw.tick(pl)
	check(sh.built.is_empty(), "h1_ wosu: 4 WosuA instances (2 finished deaths) -> none (instance_number, Spawner_Wosu_update.gml:1)")
	for n in sh.get_children():
		if n != sw:
			n.free()
	sw.free()

	# Boggnipp: Spawner_Boggnipp_update.gml:18-28. pc.x 258 is inside
	# (viewW_ 240, rm_w 512 - 240): rand 1 -> sign_(1) = +1 -> _XL = 256 -
	# 240 + 8 - 8 = 16 at the spawner's yt; facing +1, sub_state CHARGE
	sh.built.clear()
	sh.made.clear()
	var sb := Spawner.new()
	sb.kind = "boggnipp_edge"
	sb.emit_name = "Boggnipp01"
	sb.solid = sol
	sb.solid_w = gw2
	sb.solid_h = gh2
	sb.position = Vector2(300, 224)
	sb.set_meta("update_idx", 3)
	sh.add_child(sb)
	GameObj.gcounter1 = 128
	sb.tick(pl)
	check(sh.made.size() == 1 and int(sh.made[0][2]) == 16 and int(sh.made[0][3]) == 224
			and sh.built.size() == 1 and (sh.built[0] as EnemyBoggnipp).facing == 1
			and (sh.built[0] as EnemyBoggnipp).state == EnemyBoggnipp.St.CHARGE,
		"h1_ boggnipp mid-room: rand 1 -> _DIR +1 -> (16, spawner yt 224), CHARGE facing +1")
	# pc.x 108 <= viewW_: _DIR = sign_(108 > rm_w_ 256) = -1 regardless of rand
	# -> _XL = 256 + 240 - 8 - 8 = 480
	pl.xl = 100
	sh.built.clear()
	sh.made.clear()
	GameObj.gcounter1 = 256
	sb.tick(pl)
	check(sh.made.size() == 1 and int(sh.made[0][2]) == 480,
		"h1_ boggnipp near the left room edge: _DIR -1 from pc.x, not rand -> x 480")
	for n in sh.get_children():
		n.free()
	sh.free()

	# NPC spawner: Spawner_NPC_update.gml:1-42. counter 255 -> 0 acts; rand 1
	# -> _VER 2 -> _dir (2 - 1) & 1 = 1 -> -1; rand 2 -> _VER 3 -> _dir 0 -> +1.
	# Audit fix: old "x = viewXL - 32 either way" -> new: :31 `if (!_dir)` with
	# GM truthiness > 0.5 is TRUE for -1 -> right edge viewXR() - 1 + 8 =
	# 16 + 480 + 7 = 503; +1 -> viewXL - 32 = -16 (:32-37). y (both columns
	# floored):
	# cam_yb_max = min(256, 272 - 8) = 256 -> scan up from 248 = 240, - 32 =
	# 208; create snap get_ground_y(x, 208, down) = 240 - hh_ 16 -> set_xy
	# -> yt 240 - 32 = 208
	GmView.view_y_page_max = 0
	GmView.rm_h = 272
	var nh := NpcHost.new()
	get_root().add_child(nh)
	var sn := Spawner.new()
	sn.kind = "townsfolk"
	sn.emit_name = "NPC_2"
	sn.solid = sol
	sn.solid_w = gw2
	sn.solid_h = gh2
	sn.set_meta("update_idx", 3)
	nh.add_child(sn)
	sn.counter = 254
	sn.tick(pl)
	var quiet := nh.calls.is_empty()
	rb[4] = 1
	GmRandom._b = rb
	sn.tick(pl)
	rb[4] = 2
	GmRandom._b = rb
	sn.counter = 255
	sn.tick(pl)
	# _VER = (rand()&3)+1 (Spawner_NPC_update.gml:15): b[4]=1 -> 2, b[4]=2 -> 3;
	# the same _VER reaches the NPC (passed, not re-rolled)
	check(quiet and nh.calls == [[503, 208, -1, 2], [-16, 208, 1, 3]],
		"h1_ npc spawner: acts at counter 0 only; dir -1 -> viewXR-1+8 = 503, dir +1 -> viewXL-32 = -16, yt 208, _VER 2/3 handed to the NPC (got %s)" % str(nh.calls))
	# LIMIT 8 (init2:1): 8 NPC children with state -> none
	for i in 8:
		var npc := NPC.new()
		nh.add_child(npc)
	nh.calls.clear()
	sn.counter = 255
	sn.tick(pl)
	check(nh.calls.is_empty(), "h1_ npc spawner: 8 NPCs -> no spawn (LIMIT 8, Spawner_NPC_init2.gml:1)")
	nh.free()
	pl.free()
	GmView.xl = keep_vx
	GmView.yt = keep_vy
	GmView.view_at_rm_edge = keep_edge
	GmView.view_y_page_max = keep_pmax
	GmView.rm_h = keep_rmh
	GameObj.gcounter1 = keep_gc
	GameInput.held = keep_held
	GmRandom.reset()
	GameObj.go_mgr_room_start()


## H1 item 3: BossBot split timing + seeded hop (BossBot_update.gml:1-6,
## BossBot_update_1.gml:1-4).
func _h1_bossbot_checks() -> void:
	print("")
	print("== H1: BossBot split timing / hop roll ==")
	var bb_vx := GmView.xl
	var bb_vy := GmView.yt
	var bb_gc := GameObj.gcounter1
	GmView.xl = 0
	GmView.yt = 0
	var atk_keep := Player.atk_level
	Player.atk_level = 1                       # dl_ATTACK_DAMAGE[1] = 2
	GameObj.go_mgr_room_start()
	GmRandom.reset()
	GmRandom.seed_now()
	var host := Node2D.new()
	get_root().add_child(host)
	var bb := EnemyBossBot.make(_db()["BoBoA"], 1)
	bb.set_combat("BoBoA", 1)
	host.add_child(bb)
	bb.place_px(300, 100)
	check(GameObj.gm_dims(bb) == Vector2i(32, 32) and bb._anchor().x == 16.0
			and bb.body_box() == Rect2(300, 108, 33, 25),
		"h1_ bossbot: spr_Placement_32x32, body row HBg 32 x 24 under the picture (GameObjectData_Create.gml:1036, :1038) (got %s %s)"
			% [bb._anchor(), bb.body_box()])
	bb.behavior = true
	bb.cur_hp = bb.hp_max - 8                  # 48: not < dl_HP[18] 56 - 8
	var pl := _h1_stab_pc(105)                 # blade x 300..315, y 112..116
	bb.tick(pl)                                # frame N: GOB_update_2 hits (-2)
	var bots_n := host.get_children().filter(func(c): return c is EnemyBot).size()
	check(bb.cur_hp == bb.hp_max - 10 and bots_n == 0 and not bb.is_queued_for_deletion(),
		"h1_ bossbot: the hit frame only damages (48 -> 46), no split yet (got hp %d, %d bots)"
			% [bb.cur_hp, bots_n])
	bb.tick(pl)                                # frame N+1: :1-6 split first
	var bots_n1 := host.get_children().filter(func(c): return c is EnemyBot).size()
	check(bots_n1 == 5 and bb.is_queued_for_deletion(),
		"h1_ bossbot splits on the NEXT update, before its sword pass (BossBot_update.gml:1-6) (got %d)" % bots_n1)
	host.free()
	pl.free()
	# hop: on the floor (cs & 4), !(rand() & 7) at update_idx 2 -> byte 3
	var gw2 := 40
	var gh2 := 20
	var sol := PackedInt32Array()
	sol.resize(gw2 * gh2)
	for r in range(16, 20):
		for c in gw2:
			sol[r * gw2 + c] = 1
	var hops: Array = []
	for b3 in [8, 1]:
		var h2 := Node2D.new()
		get_root().add_child(h2)
		var hb := EnemyBossBot.make(_db()["BoBoA"], 1)
		hb.solid = sol
		hb.solid_w = gw2
		hb.solid_h = gh2
		h2.add_child(hb)
		hb.place_px(100, 96)                   # feet on the floor top y 128
		hb.behavior = true
		hb.update_idx = 2
		var rb := GmRandom._b
		rb[3] = b3
		GmRandom._b = rb
		var far := Player.new()
		far.xl = 300
		far.yt = 0
		hb.tick(far)
		hops.append([hb.vspd, hb.hspd])
		h2.free()
		far.free()
	# audit fix: the hop re-runs updateY the SAME frame (BossBot_update_1.gml
	# :4-16): vspd 232 + VSPD_GRAV 2 = 234 (was pinned 232, a frame late);
	# no hop: updateY from vspd 0 only adds gravity -> 2 (updateY.gml:1-5)
	check(hops[0] == [234, 16] and hops[1] == [2, 0],
		"h1_ bossbot hop: rand 8 (&7 == 0) -> vspd 232 then same-frame updateY 234, hspd 16; rand 1 -> [2, 0] (got %s)" % str(hops))
	# audit fix: contact bit gate (GOB_body_collide_pc_body_1a.gml:5) --
	# overlapping, collide parity on, on-view: stunned -> no contact damage,
	# unstunned -> damage. update_idx 1 + g.counter1 even = parity frame.
	var ct_res: Array = []
	var hp_keep := Player.hp
	for stun in [24, 0]:
		var h3 := Node2D.new()
		get_root().add_child(h3)
		var cb := EnemyBossBot.make(_db()["BoBoA"], 1)
		cb.set_combat("BoBoA", 1)
		h3.add_child(cb)
		cb.place_px(100, 60)
		cb.behavior = true
		cb.update_idx = 1
		cb.stun_timer = stun
		var rbc := GmRandom._b
		rbc[2] = 1                             # no hop
		GmRandom._b = rbc
		GameObj.gcounter1 = 2
		var cpl := Player.new()
		cpl.xl = 104
		cpl.yt = 60
		Player.hp = 255
		cb.tick(cpl)
		ct_res.append(Player.hp < 255)
		h3.free()
		cpl.free()
	Player.hp = hp_keep
	check(ct_res == [false, true],
		"h1_ bossbot contact: stunned -> no cs|16 damage, unstunned -> damage (GOB_body_collide_pc_body_1a.gml:5) (got %s)" % str(ct_res))
	Player.atk_level = atk_keep
	GmView.xl = bb_vx
	GmView.yt = bb_vy
	GameObj.gcounter1 = bb_gc
	GmRandom.reset()
	GameObj.go_mgr_room_start()


## R1: enemy rand() parity -- one LFSR byte per instance per frame
## (rand.gml: dl_RandomOG[1 + update_idx]), GML masks / value sets.
func _r1_rng_checks() -> void:
	print("")
	print("== R1: enemy RNG parity ==")
	var keep_held := GameInput.held
	var db := _db()
	var pl := Player.new()
	pl.xl = 120
	pl.yt = 100
	var set_byte := func(idx: int, v: int) -> void:
		var b := PackedByteArray()
		b.resize(GmRandom.SIZE)
		b[1 + idx] = v
		GmRandom._b = b
		GmRandom._started = true
	# Goriya v2 attack pick, Enemy_update_1.gml:101-119: crouching PC ->
	# isVal(_RAND & 7, 0, 2) low else high; standing -> isVal(_RAND & 7, 4, 6)
	# high else low. Old port: r > 2 high / 4 <= r <= 6 high.
	var hi_d: Array = []
	var hi_s: Array = []
	for held in [GameInput.D, 0]:
		GameInput.held = held
		for r in 8:
			var go := EnemyWalker.make_thrower(db["GoriA"], 2, "goriya")
			go.xl = 100
			go.yt = 100
			go.cs = 4
			go.counter = 63                    # steps to 64 inside the script (:57)
			go.update_idx = 2
			set_byte.call(2, r)
			go._brain_update_1(pl)
			(hi_d if held else hi_s).append(go.behavior == 3)   # BVR_ATK2
			go.free()
	GameInput.held = 0
	check(hi_d == [false, true, false, true, true, true, true, true]
			and hi_s == [false, false, false, false, true, false, true, false],
		"r1_ goriya pick: crouch isVal(r&7, 0, 2) -> low else high; stand isVal(r&7, 4, 6) -> high (Enemy_update_1.gml:101-119) (got %s / %s)"
			% [str(hi_d), str(hi_s)])
	# quick re-trigger !(_RAND & _num) -> counter 224 (:70-86): Daira v1 _num
	# 3 (old port 15), Daira v2 7, Goriya v1 15 / v2 7 / v3 3. Byte 4: &3 = 0
	# but &7 / &15 = 4; byte 8: &7 = 0, &15 = 8.
	var rt: Array = []
	for row in [["DairA", 1, "daira", 4], ["DairA", 2, "daira", 4], ["DairA", 2, "daira", 8],
			["GoriA", 1, "goriya", 8], ["GoriA", 1, "goriya", 16], ["GoriA", 3, "goriya", 4]]:
		var w := EnemyWalker.make_thrower(db[row[0]], int(row[1]), str(row[2]))
		w.xl = 100
		w.yt = 100
		w.cs = 4
		w.counter = 127                        # steps to 128: & 63 and & 127 both 0 (:57-67)
		w.update_idx = 2
		set_byte.call(2, int(row[3]))
		w._brain_update_1(pl)
		rt.append(w.counter == 224)
		w.free()
	check(rt == [true, false, true, false, true, true],
		"r1_ re-trigger _num: D1 3, D2 7, G1 15, G3 3 -> counter 224 on !(_RAND & _num) (Enemy_update_1.gml:70-86) (got %s)" % str(rt))
	# Moa_update.gml:44-51: `rand() & 1` -> vspd byte(-8), else byte(8) (old
	# port had them swapped)
	var mv: Array = []
	for r in [1, 0]:
		var m := EnemyFloat.make("Moa_A", 1)
		m.xl = 100
		m.yt = 100
		m.counter = 0
		m.update_idx = 4
		set_byte.call(4, r)
		m._tick_moa(pl)
		mv.append(m.vspd)
		m.free()
	check(mv == [248, 8], "r1_ moa: rand() & 1 -> vspd 248 (-8), else 8 (Moa_update.gml:44-51) (got %s)" % str(mv))
	# Boon_update.gml:24 base = g.view_xl_og = clamp(pc.x - 128, cam_xl_min,
	# cam_xr_max - 256) (update_view_og.gml:3); room 1024: 0 / 472 / 768
	var rmw := GmView.rm_w
	var lockr := GmView.view_lock_rm
	GmView.rm_w = 1024
	GmView.view_lock_rm = 0
	var og := [EnemyAmbush.view_xl_og(100), EnemyAmbush.view_xl_og(600), EnemyAmbush.view_xl_og(1000)]
	GmView.rm_w = rmw
	GmView.view_lock_rm = lockr
	check(og == [0, 472, 768],
		"r1_ view_xl_og helper = clamp(pc.x-128, 0, rm_w-256): pc.x 100/600/1000 -> 0/472/768; the live Boon / Leever checks are w5e_ (got %s)" % str(og))
	# Bot_update.gml:6 ONE _RAND per frame: the walk-FSM flip reads it twice
	# (:115/:119 timer = $C0 | (_RAND & 63); :121 walk_dir = sign_(~_RAND &
	# 1)). Byte $2A -> 234 / +1, $2B -> 235 / -1 (old port: two randi()).
	var bgr := PackedInt32Array()
	bgr.resize(30 * 12)
	for c in 30:
		bgr[10 * 30 + c] = 1
	var bres: Array = []
	for bv in [0x2A, 0x2B]:
		var bt := EnemyBot.new()
		bt.solid = bgr
		bt.solid_w = 30
		bt.solid_h = 12
		bt.place_at(15, 10)
		bt.go_cs()
		bt.is_idle = false
		bt.timer = 0
		bt.counter = 0
		bt.update_idx = 5
		set_byte.call(5, bv)
		var bpl := Player.new()
		bpl.xl = 900
		bpl.yt = 0
		bt.tick(bpl)
		bres.append([bt.is_idle, bt.timer, bt.walk_dir])
		bt.free()
		bpl.free()
	check(bres == [[true, 234, 1], [true, 235, -1]],
		"r1_ bot: one _RAND per frame -> idle timer $C0|(r&63) + walk_dir sign_(~r&1) from the same byte (Bot_update.gml:6,115-121) (got %s)" % str(bres))
	# Kakusu_update.gml:1 ONE irandom(255) per frame (engine rng): a frame
	# that flips the walk timer consumes exactly one engine draw, and timer
	# (:138 $C0 | (_RAND & 63)) and walk_dir (:144 sign_(_RAND & 1)) agree.
	var kgr := PackedInt32Array()
	kgr.resize(30 * 12)
	for c in 30:
		kgr[10 * 30 + c] = 1
	var k_ok := true
	var k_draws_ok := true
	for sd in 24:
		var kk := Kakusu.make("Kakusu002")
		kk.solid = kgr
		kk.solid_w = 30
		kk.solid_h = 12
		kk.abilities = Kakusu.WALK
		kk.special = Kakusu.Special.NONE
		kk.place_px(120, 64)
		kk.update_cs_base(1)
		kk.is_idle = false
		kk.timer = 0
		kk.stun_timer = 0
		GmEngineRng.set_seed(1000 + sd)
		kk._tick_base(pl)
		var after := GmEngineRng.irandom(255)
		GmEngineRng.set_seed(1000 + sd)
		GmEngineRng.irandom(255)
		k_draws_ok = k_draws_ok and after == GmEngineRng.irandom(255)
		k_ok = k_ok and kk.is_idle and kk.timer >= 192 and kk.timer <= 255 \
			and kk.walk_dir == (1 if (kk.timer & 1) else -1)
		kk.free()
	check(k_ok and k_draws_ok,
		"r1_ kakusu: one irandom(255) per frame (Kakusu_update.gml:1); idle timer $C0|(r&63) and walk_dir sign_(r&1) share it (:138,:144)")
	# ---- R1 follow-up pins ----
	var fl := PackedInt32Array()
	fl.resize(30 * 12)
	for c in 30:
		fl[10 * 30 + c] = 1
	# Bot_update.gml:8-29: hop needs abilities & 8 (ver 1 only, Bot_init2.gml
	# :19) and then `is_hostile || g.counter1 & 64` (:17). Byte 0 -> _C1.
	# harmless+gc 0 -> no hop; harmless+gc 64 -> hop; hostile+gc 0 -> hop;
	# ver 3 (abilities 0, init2:26-27) with byte 8 in range -> no hop (old
	# port: v3 hopped via its own branch).
	var gc_keep := GameObj.gcounter1
	var hops: Array = []
	for row in [[1, true, 0, 0], [1, true, 64, 0], [1, false, 0, 0], [3, false, 0, 8]]:
		var hb := EnemyBot.new()
		hb.set_version(int(row[0]))
		hb.solid = fl
		hb.solid_w = 30
		hb.solid_h = 12
		hb.place_at(15, 10)
		hb.go_cs()
		hb.harmless = bool(row[1])
		hb.timer = 50
		hb.update_idx = 6
		set_byte.call(6, int(row[3]))
		GameObj.gcounter1 = int(row[2])
		var hpl := Player.new()
		hpl.xl = hb.xl + 10
		hpl.yt = hb.yt - 16
		hb.tick(hpl)
		hops.append(hb.ogr == 1)
		hb.free()
		hpl.free()
	GameObj.gcounter1 = gc_keep
	check(hops == [false, true, true, false],
		"r1_ bot hop gates: harmless needs g.counter1&64 (Bot_update.gml:17); ver 3 has no abilities&8 (Bot_init2.gml:26-27) (got %s)" % str(hops))
	# Deeler_update.gml:15 _C1 = _IN_DIST_ATK && !(_RAND & 31) && !ocs: PC
	# beside it, byte 0 -> drops (counter 1+) on camera, stays 0 off camera.
	var gvx := GmView.xl
	var gvy := GmView.yt
	var dres: Array = []
	for vx in [0, 2000]:
		GmView.xl = vx
		GmView.yt = 0
		var dl := EnemyAmbush.make(EnemyAmbush.Kind.DEELER, db["DeelA"], 1)
		var air := PackedInt32Array()
		air.resize(30 * 12)
		dl.solid = air
		dl.solid_w = 30
		dl.solid_h = 12
		dl.place_px(100, 40)
		dl.counter = 0
		dl.update_idx = 7
		set_byte.call(7, 0)
		var dpl := Player.new()
		dpl.xl = 100
		dpl.yt = 60
		dl._tick_deeler(dpl)
		dres.append(dl.counter != 0)
		dl.free()
		dpl.free()
	GmView.xl = gvx
	GmView.yt = gvy
	check(dres == [true, false],
		"r1_ deeler _C1 needs !ocs (Deeler_update.gml:15): on camera drops, off camera holds (got %s)" % str(dres))
	# Zora_update.gml:58 `if (!g.counter1) timer = 80` reads the GLOBAL
	# counter: gc 0 rises even with instance counter 254; gc 5 does not even
	# when the instance counter wraps to 0 (old port read the instance one).
	var zres: Array = []
	for row in [[0, 254], [5, 255]]:
		var zz := EnemyEmplace.make(EnemyEmplace.Kind.ZORA, db["ZoraA"], 1)
		zz.solid = fl
		zz.solid_w = 30
		zz.solid_h = 12
		zz.place_px(120, 64)
		zz.timer = 0
		zz.counter = int(row[1])
		zz.update_idx = 8
		set_byte.call(8, 0)
		GameObj.gcounter1 = int(row[0])
		zz.tick(pl)
		zres.append(zz.timer)
		zz.free()
	GameObj.gcounter1 = gc_keep
	check(zres == [80, 0],
		"r1_ zora rise: `!g.counter1` -> timer 80 (Zora_update.gml:58) off the global counter (got %s)" % str(zres))
	# Kakusu_update.gml:34/:110 have no stun gate (nor does the step chain:
	# update_GameObjectMgr -> Kakusu_step -> GameObjectB_step -> scr_update):
	# a stunned walker still flips its idle/walk timer, a stunned hopper
	# (jump_chance 1 -> !(_RAND & 0)) still hops.
	var kst: Array = []
	for ab in [Kakusu.HOP, Kakusu.WALK]:
		var ks := Kakusu.make("Kakusu002")
		ks.solid = fl
		ks.solid_w = 30
		ks.solid_h = 12
		ks.abilities = ab
		ks.special = Kakusu.Special.NONE
		ks.jump_chance = 1
		ks.place_px(120, 64)
		ks.update_cs_base(1)
		ks.is_idle = false
		ks.timer = 0
		ks.stun_timer = 20
		ks._tick_base(pl)
		kst.append(ks.ogr == 1 if ab == Kakusu.HOP else (ks.is_idle and ks.timer >= 192))
		ks.free()
	check(kst == [true, true],
		"r1_ kakusu hops / flips its walk timer while stunned (Kakusu_update.gml:34, :110-145 no stun gate) (got %s)" % str(kst))
	# Blaze_update.gml:80-82: landing from a hop (ogr 1), !(rand() & 3) ->
	# timer = DUR_DELAY_JUMP 128 + 32 * sign_(g.counter1 & 1): gc odd -> 160,
	# gc even -> 96.
	var bzr: Array = []
	for gc in [1, 2]:
		var bz2 := EnemyBlaze.make(db["Blaze01"], 2)
		bz2.solid = fl
		bz2.solid_w = 30
		bz2.solid_h = 12
		bz2.place_px(120, 64)
		bz2.ogr = 1
		bz2.vspd = 0
		bz2.timer = 5
		bz2.update_idx = 9
		set_byte.call(9, 0)
		GameObj.gcounter1 = gc
		bz2.tick(pl)
		bzr.append(bz2.timer)
		bz2.free()
	GameObj.gcounter1 = gc_keep
	check(bzr == [160, 96],
		"r1_ blaze hop delay 128 + 32*sign_(g.counter1&1) (Blaze_update.gml:80-82) (got %s)" % str(bzr))
	# Mago_update.gml:46 / Wizard_update.gml:67-68 read g.view_xl_og =
	# clamp(pc.x-128, cam_xl_min, cam_xr_max-256) (update_view_og.gml:3). A
	# view-locked 1024 room: cam_xl_min = 512-240 = 272, cam_xr_max = 752;
	# pc.x 300 -> view_xl_og 272 (old 0..rm_w-256 form gave 172). Mago byte 0
	# -> xl 272; Wizard max(272+64, 272) = 336, W = min(592, 688)-336 = 256,
	# draw 0 -> centre 336 -> xl 328 (old 164).
	var crw := GmView.rm_w
	var clk := GmView.view_lock_rm
	GmView.rm_w = 1024
	GmView.view_lock_rm = 1
	var mg2 := EnemyCaster.make(EnemyCaster.Kind.MAGO, db["MagoA"], 1)
	var wz3 := EnemyCaster.make(EnemyCaster.Kind.WIZARD, db["WizaA"], 1)
	wz3.yt = 400
	var cpl := Player.new()
	cpl.xl = 292
	cpl.yt = 64
	var cm := [mg2.mago_teleport_x(0, 300, false), wz3.wizard_teleport_x(0, cpl)]
	GmView.rm_w = crw
	GmView.view_lock_rm = clk
	mg2.free()
	wz3.free()
	cpl.free()
	check(cm == [272, 328],
		"r1_ mago/wizard view base = cam-form view_xl_og (update_view_og.gml:3): locked 1024 room pc 300 -> 272 / 328 (got %s)" % str(cm))
	pl.free()
	GameInput.held = keep_held
	GmRandom.reset()


## W5 boss parity (audit_r2 D1/D5/D6/D8/D9/D10): every literal is derived from
## the cited GML. GM engine draws are only checked as ranges / branch structure.
func _w5_boss_checks() -> void:
	_w5_walkers()
	print("== W5 BOSS: Carock / Ganon1-3 / Horsehead / ShadowLonk parity ==")
	var view_keep := [GmView.xl, GmView.yt, GmView.w, GmView.h, GmView.rm_w, GmView.rm_h]
	var gc_keep := GameObj.gcounter1
	_w5_carock()
	_w5_ganon1_walks()
	_w5_horsehead()
	_w5_ganon3_draws()
	_w5_shake()
	_w5_ganon2_spray()
	_w5_shadowlonk()
	_w5_drown_end()
	_w5_spell_flash()
	_w5_boss_launch()
	_w5_horsehead_counter()
	GameObj.gcounter1 = gc_keep
	GmView.xl = view_keep[0]
	GmView.yt = view_keep[1]
	GmView.w = view_keep[2]
	GmView.h = view_keep[3]
	GmView.rm_w = view_keep[4]
	GmView.rm_h = view_keep[5]
	GmRandom.reset()


func _w5_carock() -> void:
	# --- D1: Carock_set_Attack2x.gml:1-2. arena_xl + (arena_w - 8) * !!dir:
	# GML truth is > 0.5, so !!(1) = 1 and !!(-1) = 0 -> dir +1 starts at the
	# RIGHT edge, dir -1 at the LEFT edge. Then += (irandom((32>>3)-1)<<3) *
	# -dir = 0/8/16/24 px inward. arena_xl 92, arena_w 448: dir +1 -> 532 -
	# {0,8,16,24}; dir -1 -> 92 + {0,8,16,24}.
	for dir in [1, -1]:
		var edge := {}
		for i in 64:
			GmEngineRng.set_seed(100 + i)
			var ce := BossCarock.new()
			ce.director.arena_xl = 92
			ce.director.arena_w = 448
			ce._atk2_dir = dir
			ce._set_attack2x()
			edge[ce._atk2_xl] = true
			ce.free()
		var want := [532, 524, 516, 508] if dir == 1 else [92, 100, 108, 116]
		var edge_ok := edge.size() == 4
		for v in want:
			edge_ok = edge_ok and edge.has(v)
		check(edge_ok,
			"w5_ carock ATK_2 dir %d starts at the %s edge (Carock_set_Attack2x.gml:1-2: !!(-1) = 0) (got %s)" \
			% [dir, "right" if dir == 1 else "left", str(edge.keys())])
	# the whole sweep, ticked: the first flame lands at the start edge and each
	# later one 32 px further along -dir (Carock_update.gml:190-202)
	for dir in [1, -1]:
		var ch := ShotHost.new()
		get_root().add_child(ch)
		var cs := BossCarock.new()
		_wire(cs, 316, 200)
		cs.configure_ver(2)
		ch.add_child(cs)
		cs.place_px(316, 200)
		cs.director.st = BossDirector.St.DUEL
		cs.director.arena_x = 316
		cs.director.arena_xl = 92
		cs.director.arena_xr = 540
		cs.director.arena_w = 448
		cs._ground_y = cs.yt + BossCarock.HH
		cs._compute_atk_constants()
		cs._arena_ready = true
		cs._atk2_dir = dir
		cs._set_attack2x()
		cs.sub_state = BossCarock.SS.ATK_2A
		cs.sub_state_timer = BossCarock.DURATION3
		var cp := _player_at(2, 2)
		for i in BossCarock.DURATION3 - 1:
			cs.tick(cp)
		var fx: Array = []
		for s in ch.shots:
			if s[0] == "flame1":
				fx.append(int(s[1]))
		var sweep_ok := fx.size() >= 14
		if sweep_ok:
			var f0: int = fx[0]
			sweep_ok = (f0 >= 508 and f0 <= 532) if dir == 1 else (f0 >= 92 and f0 <= 116)
			for k in range(1, fx.size()):
				sweep_ok = sweep_ok and int(fx[k]) - int(fx[k - 1]) == -32 * dir
		check(sweep_ok,
			"w5_ carock ATK_2 dir %d: the flame wall crosses the arena from its start edge (got %s)" % [dir, str(fx)])
		cp.free()
		ch.free()
	# --- D10: Carock_update.gml:82-88. SoundWave at sub_state_timer 8 only when
	# !ocs; _DIST = 13 + !!facing_dir: 14 facing right, 13 facing left. x =
	# xl + 16 = 216: right 216 + 14 - 4 = 226, left 216 - 13 - 4 = 199. View
	# 0..480 x 0..270 holds the whole 32x48 body at (200,100) -> ocs 0; view xl
	# 210 puts its left samples (200, 208) at <= viewXL -> ocs != 0 -> no shot.
	for row in [[260, 0, 226], [100, 0, 199], [260, 210, -1]]:
		var sh := ShotHost.new()
		get_root().add_child(sh)
		var cw := BossCarock.new()
		_wire(cw, 200, 100)
		cw.configure_ver(1)
		sh.add_child(cw)
		cw.place_px(200, 100)
		cw.director.st = BossDirector.St.DUEL
		cw.director.arena_x = 256
		cw.director.arena_xl = 16
		cw.director.arena_w = 480
		cw._arena_ready = true
		cw.sub_state = BossCarock.SS.ATK_1B
		cw.sub_state_timer = 9
		GmView.xl = int(row[1])
		GmView.yt = 0
		var wp := Player.new()
		wp.xl = int(row[0])
		wp.yt = 100
		wp.iframes_timer = 9
		cw.tick(wp)
		var got := -1
		for s in sh.shots:
			if s[0] == "soundwave":
				got = int(s[1])
		check(got == int(row[2]),
			"w5_ carock soundwave x %d (pc xl %d, view xl %d; -1 = off camera, no shot) (Carock_update.gml:82-88) (got %d)" \
			% [row[2], row[0], row[1], got])
		wp.free()
		sh.free()


## 64x64 room, floor from row 58 (y 464), everything else open.
func _w5_floor_grid() -> PackedInt32Array:
	var g := PackedInt32Array()
	g.resize(64 * 64)
	for r in range(58, 64):
		for c in 64:
			g[r * 64 + c] = 1
	return g


func _w5_ganon1_walks() -> void:
	var gc_was := GameObj.gcounter1
	GameObj.gcounter1 = 0
	var g := _w5_floor_grid()
	var keep_held := GameInput.held
	var keep_pressed := GameInput.pressed
	GameInput.held = 0
	GameInput.pressed = 0
	var quests := SaveGame.quests.duplicate()
	var mk := func() -> BossGanon1:
		var b := BossGanon1.new()
		b.solid = g
		b.solid_w = 64
		b.solid_h = 64
		b.set_combat("Ganon1", 1)
		b.place_px(224, 376)
		b.director.arena_x = 256
		b.director.arena_xl = 16
		b.director.arena_xr = 496
		b.director.arena_w = 480
		b.anchor_spawn(377)
		return b
	var mkp := func(x_centre: int, yt: int) -> Player:
		var p := Player.new()
		p.solid = g
		p.solid_w = 64
		p.solid_h = 64
		p.xl = x_centre - 8
		p.yt = yt
		p.position = Vector2(p.xl, p.yt)
		p.ogr = 0
		p.hspd = 0
		p.vspd = 0
		p.stun_timer = 0
		p.update_cs()
		return p
	# --- PC_WALK1 (Ganon1_update.gml:37-57 + PC_update_1.gml:224-234 +
	# walk_pc_to_x.gml): full lock the whole way, WalkTo arena_xl + 56 = 72 at
	# hspd_max 16. hspd steps by 1 per PC frame from 0: 1, 2 .. 16, then 16.
	# Travel to x 72 from 12 = 60 px = 960/16: sum 1..16 = 136, then 16 per
	# frame: (960 - 136) / 16 = 51.5 -> 16 + 52 = 68 PC frames; the last step
	# lands past/on 72 and set_xy snaps x to exactly 72; the boss tick of that
	# frame sees pc.x == 72 -> WalkTo_active 0, hspd 0, SUMMON2, still locked.
	var b1 := mk.call() as BossGanon1
	b1.sub_state = BossGanon1.SS.PC_WALK1
	b1.timer = 0
	var p1 := mkp.call(12, 432) as Player
	p1.pc_lock_bits = 16777211
	_ganon_tick(b1, p1)                                   # arms the WalkTo
	var lock_ok := p1.pc_lock_bits == 16777215
	var ramp: Array = []
	var arrive := -1
	for i in 90:
		p1.tick()
		ramp.append(p1.hspd)
		_ganon_tick(b1, p1)
		lock_ok = lock_ok and p1.pc_lock_bits == 16777215
		if b1.sub_state != BossGanon1.SS.PC_WALK1:
			arrive = i + 1
			break
	var ramp_ok := ramp.size() >= 18
	if ramp_ok:
		for i in 17:
			ramp_ok = ramp_ok and int(ramp[i]) == mini(i + 1, 16)
	check(ramp_ok,
		"w5_ ganon1 PC_WALK1: hspd steps 1 per frame up to 16 (walk_pc_to_x.gml:9-14) (got %s)" % str(ramp.slice(0, 18)))
	check(lock_ok,
		"w5_ ganon1 PC_WALK1: g.pc_lock stays 16777215 for the whole walk (Ganon1_update.gml:45)")
	check(arrive == 68 and p1.xl + 8 == 72 and p1.hspd == 0
			and b1.sub_state == BossGanon1.SS.SUMMON2,
		"w5_ ganon1 PC_WALK1: snaps to exactly arena_xl+56 = 72 on PC frame 68 (got frame %d x %d)" % [arrive, p1.xl + 8])
	b1.free()
	p1.free()
	# --- the post-summon walk-off (Ganon1_update.gml:443-464), only while
	# pc.x > 168 - (16>>4) = 167: from x 200 the 4.4 sum after 39 steps is
	# -(136 + 16 * 23) = -504/16 = -31.5, which updateX.gml floors to -32 ->
	# x 168; step 40 finds x == 168 and ends it: hspd 0, xScale 1, IDLE, lock
	# full. hspd bytes 255, 254 .. 240. PC_update_vertical runs under
	# lock 1019 (bit 4 clear), so a PC 24 px above the floor lands meanwhile.
	var b2 := mk.call() as BossGanon1
	b2.sub_state = BossGanon1.SS.SUMMON3
	b2.timer = 0x40
	b2.walking_pc_to_target = true
	var p2 := mkp.call(200, 432 - 24) as Player
	p2.pc_lock = true
	p2.x_scale = 1
	var off: Array = []
	var face_ok := true
	var lk2 := true
	var done := -1
	for i in 60:
		p2.tick()
		_ganon_tick(b2, p2)
		lk2 = lk2 and p2.pc_lock_bits == 16777215
		if not b2.walking_pc_to_target:
			done = i + 1
			break
		off.append(p2.hspd)
		face_ok = face_ok and p2.x_scale == -1
	var off_ok := off.size() >= 18
	if off_ok:
		for i in 17:
			off_ok = off_ok and int(off[i]) == 256 - mini(i + 1, 16)
	check(off_ok and face_ok,
		"w5_ ganon1 walk-off: hspd -1 .. -16 one step per frame, facing the target (Ganon1_update.gml:455, walk_pc_to_x.gml) (got %s)" % str(off.slice(0, 18)))
	check(done == 40 and p2.xl + 8 == 168 and p2.hspd == 0 and p2.x_scale == 1
			and p2.behavior == Player.Behavior.IDLE,
		"w5_ ganon1 walk-off ends at exactly x 168 with hspd 0, xScale 1, IDLE (Ganon1_update.gml:455-462) (got step %d x %d)" % [done, p2.xl + 8])
	check(lk2 and p2.yt == 432 and p2.ogr == 0,
		"w5_ ganon1 walk-off: lock full on every frame while the PC still falls and lands (lock 1019 only around PC_update_vertical, :449-454) (got lock %s yt %d)" % [str(lk2), p2.yt])
	b2.free()
	p2.free()
	# pc.x <= 167: the block is skipped and the flag stays set (:447)
	var b3 := mk.call() as BossGanon1
	b3.sub_state = BossGanon1.SS.SUMMON3
	b3.timer = 0x40
	b3.walking_pc_to_target = true
	var p3 := mkp.call(167, 432) as Player
	p3.pc_lock = true
	for i in 12:
		p3.tick()
		_ganon_tick(b3, p3)
	check(b3.walking_pc_to_target and p3.xl + 8 == 167 and p3.pc_lock,
		"w5_ ganon1 walk-off runs only while pc.x > 167 (Ganon1_update.gml:447) (got x %d flag %s)" % [p3.xl + 8, str(b3.walking_pc_to_target)])
	b3.free()
	p3.free()
	# WalkTo_active clears on any frame without the full lock (PC_update_1.gml:236-238)
	var p4 := mkp.call(100, 432) as Player
	p4.walk_to_active = true
	p4.walk_to_x = 140
	p4.walk_to_hspd_max = 16
	p4.pc_lock = false
	p4.tick()
	p4.pc_lock = true
	p4.hspd = 0
	p4.tick()
	check(not p4.walk_to_active and p4.xl + 8 == 100,
		"w5_ WalkTo_active drops as soon as the full lock is off (PC_update_1.gml:236-238)")
	p4.free()
	GameInput.held = keep_held
	GameInput.pressed = keep_pressed
	SaveGame.quests = quests
	GameObj.gcounter1 = gc_was


func _w5_horsehead() -> void:
	# D8: Boss_update_3a.gml:1-5 + goDist1.gml (8-bit): d = (pc.xl & 255) +
	# byte(~xl) + (pc.xl in 0..7), & 255; if d & 128, d ^= 255. xl 256 (low
	# byte 0, ~ = 255), so d = (pc.xl - 1) & 255 before the fold:
	#   pc.xl 288 (+32) -> 31           < DISTANCE1 32 -> melee roll
	#   pc.xl 224 (-32) -> 223 ^255 = 32  not < 32     -> no roll
	#   pc.xl 496 (+240) -> 239 ^255 = 16 < 32         -> melee roll
	#   pc.xl 400 (+144) -> 143 ^255 = 112 >= 96       -> toward leg, no roll
	# LFSR all 0 -> _RAND 0: !(0 & 7) -> counter = 16 | 0, return
	# !attack_state -> DRAWBACK (facing the PC). d >= 96 -> counter 16, IDLE.
	var g := PackedInt32Array()
	g.resize(96 * 40)
	var zero := PackedByteArray()
	zero.resize(GmRandom.SIZE)
	for row in [[288, true, 16], [224, false, 0], [496, true, 16], [400, false, 16]]:
		GmRandom._b = zero.duplicate()
		var hh := BossHorsehead.new()
		hh.solid = g
		hh.solid_w = 96
		hh.solid_h = 40
		hh.set_combat("Horsehead01", 1)
		hh.place_px(256, 100)
		hh.director.st = BossDirector.St.DUEL
		hh.update_idx = 0
		hh.counter = 0
		GameObj.gcounter1 = 7                  # off every &31 / &63 beat
		var p := Player.new()
		p.solid = g
		p.solid_w = 96
		p.solid_h = 40
		p.xl = int(row[0])
		p.yt = 116
		p.iframes_timer = 200
		hh.facing = 1 if p.xl > hh.xl else -1
		hh.tick(p)
		check((hh.state == BossHorsehead.DRAWBACK) == bool(row[1]) and hh.counter == int(row[2]),
			"w5_ horsehead distance is the wrapped goDist1 byte: pc %+d px -> %s (Boss_update_3a.gml:1-22) (got state %d counter %d)" \
			% [int(row[0]) - 256, "melee" if row[1] else "no melee", hh.state, hh.counter])
		hh.free()
		p.free()


## Gooma_update.gml and the walk the three share (Boss_update_2/3a/3b.gml).
func _w5_walkers() -> void:
	print("== W5 BOSS2: Gooma's brain, the shared walk ==")
	var gc := GameObj.gcounter1
	var keep_b := GmRandom._b.duplicate()
	var vk := [GmView.xl, GmView.yt, GmView.w]
	GmView.xl = 0
	GmView.yt = 0
	GmView.w = 480
	var g := PackedInt32Array()
	g.resize(96 * 40)
	var zero := PackedByteArray()
	zero.resize(GmRandom.SIZE)
	GmRandom._b = zero.duplicate()
	var b := BossGooma.new()
	b.solid = g
	b.solid_w = 96
	b.solid_h = 40
	b.set_combat("Gooma01", 1)
	b.place_px(200, 100)
	b.director.st = BossDirector.St.DUEL
	b.update_idx = 0
	var p := Player.new()
	p.solid = g
	p.solid_w = 96
	p.solid_h = 40
	p.xl = 262                                 # goDist1 = 61 < 64
	p.yt = 40                                  # above the ball's reach
	p.iframes_timer = 0
	GameObj.gcounter1 = 7
	b.tick(p)
	check(b.state == BossGooma.DRAWBACK and b.timer == 47 and b.counter == 16,
		"w5_ gooma: 1 chance in 8 inside 64 px -> DRAWBACK 47, a leg of 16 (Gooma_update.gml:46-50) (got %d/%d/%d)" % [b.state, b.timer, b.counter])
	var n := 1
	while b.state == BossGooma.DRAWBACK and n < 100:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		b.tick(p)
		n += 1
	check(n == 48 and b.state == BossGooma.SWING and b.timer == 15, "w5_ gooma: 47 frames later the lash, 15 (got %d/%d)" % [n, b.timer])
	n = 0
	while b.state == BossGooma.SWING and n < 100:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		b.tick(p)
		n += 1
	check(n == 15 and b.timer == 32, "w5_ gooma: then 32 frames of rest (got %d/%d)" % [n, b.timer])
	# a hit shoves him: hspd is the pushback, one less each frame (GOB_update_1.gml)
	b.hspd = 0
	b.counter = 0
	b.set_pushback(12)
	var x0 := b.xl * 256 + b.hspd_sub
	b.tick(p)
	check(b.hspd_pushback == 11 and b.xl * 256 + b.hspd_sub == x0 + 12 * 16,
		"w5_ the bosses are pushed back 12/16 px (Boss_update_2.gml:2) (got %d, %d)" % [b.hspd_pushback, b.xl * 256 + b.hspd_sub - x0])
	# the ball: twice the launch, 24 to the side, and he turns to Link
	b.hspd_pushback = 0
	b.facing = -1
	p.xl = b.xl + 20
	p.yt = b.yt
	Player.hp = 1000                           # survives it
	b.boss_blade(p, p.body_box())
	Player.hp = Player.HP_MAX
	check(b.facing == 1 and p.hspd == 24 and p.iframes_timer > 0, "w5_ GOB_sword_collision_1a: Link flies 24, the boss turns to him")
	b.free()
	p.free()
	GmRandom._b = keep_b
	GameObj.gcounter1 = gc
	GmView.xl = int(vk[0])
	GmView.yt = int(vk[1])
	GmView.w = int(vk[2])


## The next six engine draws after `fn` ran from seed `seed_v`: two bodies that
## consume the same draws leave the same tail, any other number of draws a
## different one.
func _w5_tail(seed_v: int, fn: Callable) -> Array:
	GmEngineRng.set_seed(seed_v)
	fn.call()
	var t: Array = []
	for i in 6:
		t.append(GmEngineRng.irandom(1000000))
	return t


func _w5_ganon3_draws() -> void:
	var gc_was := GameObj.gcounter1
	GameObj.gcounter1 = 0
	# D9: Ganon3_Fire_update_1a.gml:3-4 draw irandom(5) twice; :5-8 one
	# irandom(3) when cell % 384 is 0 or 383; :9-12 one irandom(3) when the row
	# argument is 0. dg_fire has (48 >> 3) * (32 >> 3) = 24 cells
	# (Ganon3_init1.gml:111), so 383 cannot occur and that half of the test is
	# not covered; cell 0 covers the branch, with row 0 and with row 1.
	# Structure = the stream left behind.
	for row in [[3, 0, [5, 5, 3]], [0, 0, [5, 5, 3, 3]], [0, 1, [5, 5, 3]],
			[23, 1, [5, 5]], [23, 0, [5, 5, 3]]]:
		var same := true
		for s in [11, 12, 13]:
			var b := BossGanon3.new()
			var got := _w5_tail(s, func() -> void: b._fire_ignite(int(row[0]), int(row[1])))
			var want := _w5_tail(s, func() -> void:
				for n in row[2]:
					GmEngineRng.irandom(int(n)))
			same = same and got == want and b.fire_state[int(row[0])] == 0 \
				and b.fire_timer[int(row[0])] == 64
			b.free()
		check(same,
			"w5_ ganon3 ignite cell %d row %d consumes irandom%s in order (Ganon3_Fire_update_1a.gml:3-12)" \
			% [row[0], row[1], str(row[2])])
	# D9: Ganon3_update_battle.gml:195 `&& avail_uidx_goc(32) != -1` guards the
	# whole lob, direction irandom(1) included: with all 32 slots taken the
	# round-3 lob frame draws nothing.
	var host := FlameHost.new()
	get_root().add_child(host)
	var full: Array = []
	for i in 40:
		if not Projectile.pool_free(self):
			break
		var ps := Projectile.make("rock1", 8, 8, 1, 512)
		host.add_child(ps)
		full.append(ps)
	var pool_full := not Projectile.pool_free(self)
	var g3 := BossGanon3.new()
	host.add_child(g3)
	g3.arena_x = 336
	g3.arena_w = 480
	g3.timer = 0
	g3.stun_movement = 0
	g3.attack_round = 3
	g3.roar_cooldown = 100
	g3.a1_timeout = 100
	GameObj.gcounter1 = 0
	g3.skull_x = 336
	g3.skull_y = 400
	g3.skull_hspd = 0
	g3.skull_vspd = 0
	var gp5 := Player.new()
	gp5.xl = 100
	gp5.yt = 400
	var before := host.made.size()
	var tail_got := _w5_tail(21, func() -> void: g3._bs_attack1(gp5))
	var tail_want := _w5_tail(21, func() -> void: pass)
	check(pool_full and host.made.size() == before and tail_got == tail_want,
		"w5_ ganon3 round-3 lob: a full 32-slot pool skips the direction draw too (Ganon3_update_battle.gml:195)")
	gp5.free()
	host.free()
	# the draws of the free-skull state (ranges and branch structure only)
	var g4 := BossGanon3.new()
	g4.arena_x = 336
	g4.arena_w = 480
	g4.attack_round = 3
	g4.stun_movement = 5                       # no skull movement / lob
	var gp6 := Player.new()
	gp6.xl = 200
	gp6.yt = 400
	gp6.x_scale = 1
	# :331-335 no hit, cooldown out: 256 + (irandom(4) << 6) + RoarDelay 1 =
	# 257 / 321 / 385 / 449 / 513, all five reachable (irandom is inclusive)
	var roar := {}
	gp6.behavior = Player.Behavior.IDLE
	for s in 200:
		GmEngineRng.set_seed(s)
		g4.timer = 0
		g4.a1_timeout = 100
		g4.roar_cooldown = 0
		g4._bs_attack1(gp6)
		roar[g4.roar_cooldown] = true
	var roar_keys := roar.keys()
	roar_keys.sort()
	check(roar_keys == [257, 321, 385, 449, 513],
		"w5_ ganon3 roar cooldown = 256 + (irandom(4) << 6) + 1 (Ganon3_update_battle.gml:331-335) (got %s)" % str(roar_keys))
	# :267-283 the round-3 rebound: stand stab (blade xl+16..+30, yt+7..+10) on
	# the skull. Both speeds < SPEED2 $40 and !irandom(3): one axis = $40, the
	# other choose(SPEED4 $30, SPEED2 $40); otherwise the speeds stay. From
	# ($10,$10): {(16,16), (64,48), (64,64), (48,64)}. From ($44,$10) the gate
	# fails: {(68,16)} only.
	gp6.behavior = Player.Behavior.STAB_STAND
	for row in [[0x10, [[16, 16], [48, 64], [64, 48], [64, 64]]], [0x44, [[68, 16]]]]:
		var seen_v := {}
		for s in 400:
			GmEngineRng.set_seed(s)
			g4.timer = 0
			g4.a1_timeout = 100
			g4.roar_cooldown = 100
			g4._skull_latch = false
			g4.skull_cur[2] = 5
			g4.cur_hp = 5
			g4.skull_x = gp6.xl + 22
			g4.skull_y = gp6.yt + 8
			g4.skull_hspd = int(row[0])
			g4.skull_vspd = 0x10
			g4._bs_attack1(gp6)
			seen_v[[Projectile.abs8b(g4.skull_hspd), Projectile.abs8b(g4.skull_vspd)]] = true
		var vk := seen_v.keys()
		vk.sort()
		check(vk == row[1],
			"w5_ ganon3 round-3 rebound speeds from |h| $%x (Ganon3_update_battle.gml:267-283 choose(SPEED4, SPEED2)) (got %s)" % [row[0], str(vk)])
	g4.free()
	gp6.free()
	GameObj.gcounter1 = gc_was


## D10: Surface_Step.gml:40-73, the one screen-shake step of every room. While
## the user pref is on and the timer runs: timer--, then each axis with a
## strength re-rolls its offset ((irandom(s-1)+1) * choose(1,-1)); the frame
## the timer reaches 0 still draws its offset. The next step (or any step with
## the pref off) zeroes timer, offsets and strengths.
func _w5_shake() -> void:
	var pref_keep := BossDirector.screen_shake_enabled
	BossDirector.screen_shake_enabled = true
	BossDirector.set_shake(2, 1, 1)
	var seq: Array = []
	for i in 3:
		BossDirector.step_shake()
		seq.append([BossDirector.shake_timer, absi(BossDirector.shake_off.x), absi(BossDirector.shake_off.y)])
	check(seq == [[1, 1, 1], [0, 1, 1], [0, 0, 0]]
			and BossDirector.shake_sx == 0 and BossDirector.shake_sy == 0,
		"w5_ shake: timer 2 draws two offset frames, the third clears offset + strengths (Surface_Step.gml:42-72) (got %s)" % str(seq))
	BossDirector.screen_shake_enabled = false
	BossDirector.set_shake(16, 2, 2)
	var tail := _w5_tail(31, func() -> void: BossDirector.step_shake())
	check(BossDirector.shake_timer == 0 and BossDirector.shake_off == Vector2i.ZERO
			and tail == _w5_tail(31, func() -> void: pass),
		"w5_ shake with the preference off: timer cleared, no offset, no draws (Surface_Step.gml:42, :65-72)")
	BossDirector.screen_shake_enabled = true
	# the battle setters leave the other axis alone (Ganon1_update_battle.gml
	# :113-114, :135-136 write strength_y only, :197-198 strength_x only)
	BossDirector.set_shake(5, 1, 0)
	BossDirector.set_shake(32, -1, 1)
	check(BossDirector.shake_timer == 32 and BossDirector.shake_sx == 1 and BossDirector.shake_sy == 1,
		"w5_ ganon1 battle shakes write one axis and keep the other (Ganon1_update_battle.gml:113-114)")
	BossDirector.clear_shake()
	BossDirector.step_shake()
	BossDirector.screen_shake_enabled = pref_keep


## Probe debt: the Ganon2 crystal spray (Ganon2_update.gml:97-108). GOC x =
## x + dg_Positions[0] 0 + (irandom(15) - 8) + 6 - 8, y = y - 44 + (irandom(31)
## - 7) - 2 - 6 - 8; the puff centre is +8/+8: x - 2 .. x + 13 and y - 59 ..
## y - 28. irandom is INCLUSIVE: every one of the 16 / 32 offsets must come up,
## both ends included, and nothing else.
func _w5_ganon2_spray() -> void:
	var xs := {}
	var ys := {}
	var b := BossGanon2.new()
	b.place_px(600, 296)
	var free0 := Projectile.avail_uidx_goc(32)
	for s in 800:
		GmEngineRng.set_seed(s)
		b.timer = 0
		b.timer2 = 0x21                        # odd and <= _DUR1 $50
		b._ss_post_battle1(null)
		for pf in b._puffs:
			xs[int(pf[0]) - b._cx()] = true
			ys[int(pf[1]) - b._cy()] = true
			Projectile.release_slot(int(pf[3]), b)
		b._puffs.clear()
	var xk := xs.keys()
	var yk := ys.keys()
	xk.sort()
	yk.sort()
	check(xk == range(-2, 14) and yk == range(-59, -27),
		"w5_ ganon2 crystal spray: irandom(15) - 2 and irandom(31) - 59 round the home slot, both ends reached (Ganon2_update.gml:97-108) (got x %s..%s n %d, y %s..%s n %d)" \
		% [xk.min(), xk.max(), xk.size(), yk.min(), yk.max(), yk.size()])
	# an even timer2 frame and a full pool draw nothing (:97)
	b.timer = 0
	b.timer2 = 0x20
	var even_ok := _w5_tail(41, func() -> void: b._ss_post_battle1(null)) == _w5_tail(41, func() -> void: pass)
	check(even_ok and b._puffs.is_empty() and Projectile.avail_uidx_goc(32) == free0,
		"w5_ ganon2 crystal spray only on odd timer2 frames (Ganon2_update.gml:97)")
	b.free()


## D5: the duel AI of ShadowBoss_update.gml:47-279 (+ ShadowBoss_update_1 /
## _1a / _2). x = GM centre; floor y 464 -> GROUND_Y 464, body yt 432. LFSR
## bytes and g.counter1 are set by hand; irandom(99) is checked as a rate.
func _w5_shadowlonk() -> void:
	var g := _w5_floor_grid()
	var keep := [GameInput.held, GameInput.pressed, Player.items, Player.hp, Player.skills]
	GameInput.held = 0
	GameInput.pressed = 0
	Player.items = 0
	Player.hp = Player.HP_MAX
	GmView.xl = 0
	GmView.yt = 200
	GmView.w = 480
	GmView.h = 270
	var bytes := func(b1: int, b2: int, b3: int) -> void:
		var b := PackedByteArray()
		b.resize(GmRandom.SIZE)
		b[1] = b1
		b[2] = b2
		b[3] = b3
		GmRandom._b = b
		GmRandom._started = true
	# the Shadow's centre at x, the PC's centre at x + dx, both on the floor
	var mk := func(x: int, dx: int) -> Array:
		var s := BossShadowLonk.new()
		s.solid = g
		s.solid_w = 64
		s.solid_h = 64
		s.set_combat("ShadowLonk01", 1)
		s.place_px(x - 8, 432)
		s.director.st = BossDirector.St.DUEL
		s.director.arena_x = 256
		s.facing = 1 if dx > 0 else -1
		var p := Player.new()
		p.solid = g
		p.solid_w = 64
		p.solid_h = 64
		p.xl = x + dx - 8
		p.yt = 432
		p.ogr = 0
		p.hspd = 0
		p.cs = 4
		p.x_scale = -1 if dx > 0 else 1
		p.behavior = Player.Behavior.IDLE
		p.attack_phase = 0
		return [s, p]
	var fr := func(a: Array) -> void:
		(a[0] as Node).free()
		(a[1] as Node).free()

	# --- spacing (:49-119): _DIST = (|dx| + 3 + (pc.x <= x)) >> 4.
	#   >= 6 stands; 2..5 and g.counter1 & 192 -> timer2 2, hspd 20 toward the
	#   PC; g.counter1 & 192 == 0 -> stands. dx 93: 96>>4 = 6; dx 92: 95>>4 = 5;
	#   dx -92: 96>>4 = 6; dx -91: 95>>4 = 5 (hspd -20 = 236).
	for row in [[93, 64, 0], [92, 64, 20], [-92, 64, 0], [-91, 64, 236], [60, 63, 0], [60, 192, 20]]:
		bytes.call(1, 1, 1)
		GameObj.gcounter1 = int(row[1])
		var a: Array = mk.call(240, int(row[0]))
		a[0].tick(a[1])
		check(a[0].hspd == int(row[2]) and a[0].attack_phase == 0,
			"w5_ shadow spacing: dx %d, counter1 %d -> hspd %d (ShadowBoss_update.gml:49-127) (got %d)" \
			% [row[0], row[1], row[2], a[0].hspd])
		fr.call(a)
	# --- the retreat (:70-74, :120-123): _DIST < 2, !(RandomOG[3] & 3) ->
	# hspd_dir_next = -dir, timer2 16; hspd (20 * -1) & 255 = 236 while timer2
	# runs, ahead of the attack's hspd = 0 (:99): with byte 3 = 1 on the next
	# frame the stab starts and he still backs off.
	GameObj.gcounter1 = 0
	bytes.call(1, 1, 4)
	var r: Array = mk.call(240, 12)
	r[0].tick(r[1])
	var r1: Array = [r[0].hspd, r[0].timer2, r[0].attack_phase]
	bytes.call(1, 1, 1)
	r[0].tick(r[1])
	check(r1 == [236, 16, 0] and r[0].hspd == 236 and r[0].timer2 == 15 and r[0].attack_phase == 1,
		"w5_ shadow retreat: 16 frames at -20, a stab started meanwhile keeps retreating (ShadowBoss_update.gml:70-74, :96-123) (got %s, %d %d %d)" \
		% [str(r1), r[0].hspd, r[0].timer2, r[0].attack_phase])
	fr.call(r)

	# --- the attack chain (:94-111, :177-197): phase 1 timer1 16, then 2 and 3
	# timer1 8. down_held = Input.dHeld ^ 1: the PC not holding Down -> a
	# CROUCH stab (+2), holding it -> a standing one. The stab pose spans
	# frames 18..25 (phase becomes 2 at the end of 17, 3 at the end of 25); on
	# 26 phase 3 re-arms phase 1. iframes keep the blade harmless here.
	for held in [0, GameInput.D]:
		bytes.call(1, 1, 1)
		GameInput.held = int(held)
		var at: Array = mk.call(240, 12)
		var stab_pose: int = Player.Behavior.STAB_STAND if held else Player.Behavior.STAB_CROUCH
		var draw_pose: int = Player.Behavior.DRAWBACK if held else Player.Behavior.CROUCH
		var stab: Array = []
		var draw_ok := true
		for i in range(1, 51):
			at[1].iframes_timer = 9
			at[0].tick(at[1])
			if at[0].behavior == stab_pose:
				stab.append(i)
			else:
				draw_ok = draw_ok and at[0].behavior == draw_pose
		var want: Array = range(18, 26) + range(43, 51)
		check(stab == want and draw_ok,
			"w5_ shadow stab cycle: 16 + 8 + re-arm = 25 frames, %s (ShadowBoss_update.gml:94-111, :177-197) (got %s)" \
			% ["standing when Down is held" if held else "crouched when Down is not held", str(stab)])
		fr.call(at)
	GameInput.held = 0
	# he never starts a stab at a PC below him: yt >= pc.yt fails (:94)
	bytes.call(1, 1, 1)
	var lo: Array = mk.call(240, 12)
	lo[1].yt = 440
	lo[0].tick(lo[1])
	check(lo[0].attack_phase == 0,
		"w5_ shadow stab needs yt >= pc.yt (ShadowBoss_update.gml:94)")
	fr.call(lo)

	# --- the jump (:64-69, ShadowBoss_update_1a.gml, ShadowBoss_update_1
	# .gml:21): pressedC and !(RandomOG[1] & 7) -> vspd 252, ogr 1, hspd 24
	# (x 240 < arena_x 256) when RandomOG[2] & 3; updateY2 the same frame moves
	# -4 px and adds GRAV_ADD 60.
	bytes.call(8, 1, 1)
	GameInput.pressed = GameInput.A
	var j: Array = mk.call(240, 12)
	j[0].tick(j[1])
	check(j[0].ogr == 1 and j[0].hspd == 24 and j[0].vspd == 252 and j[0].vspd_grav == 60
			and j[0].yt == 428,
		"w5_ shadow jump on a pressed A/B (ShadowBoss_update.gml:64-69) (got ogr %d hspd %d vspd %d yt %d)" \
		% [j[0].ogr, j[0].hspd, j[0].vspd, j[0].yt])
	fr.call(j)
	GameInput.pressed = 0

	# --- the view edge (ShadowBoss_update_1.gml:2-20): x - 8 < viewXL on the
	# ground -> RandomOG[2] = 3, a hop toward the arena (24), whatever the LFSR
	bytes.call(1, 0, 1)
	GameObj.gcounter1 = 0
	GmView.xl = 180
	var e: Array = mk.call(180, 200)
	e[0].tick(e[1])
	check(GmRandom.byte(2) == 3 and e[0].ogr == 1 and e[0].hspd == 24,
		"w5_ shadow at the view edge: RandomOG[2] := 3 and he hops back in (ShadowBoss_update_1.gml:11-15) (got byte %d ogr %d hspd %d)" \
		% [GmRandom.byte(2), e[0].ogr, e[0].hspd])
	fr.call(e)
	GmView.xl = 0

	# --- shield vs body (:201-249). dg_ShieldHB 10 (standing) = GM xl + 19,
	# yt + 4, 7x10 -> x+3..x+10, y 436..446; 9 (crouched) yt + 17 -> 449..459.
	# PC 22 px to the right, stand stab facing left: blade x+22-22 = x..x+15,
	# y 432+7 = 439..443. Standing guard -> ShadowBoss_update_2: no damage,
	# control1 24, pc.hspd 4, hspd = 4 ^ 255 = 251. Crouched guard -> the blade
	# passes over the shield into the body (x-2..x+3): hp 7, stun 24, timer3
	# 56, hspd -10 = 246, vspd 253, ogr 2, attack_phase 0.
	# (RandomOG[3] = 0 keeps him from attacking: he retreats, 1-2 px this frame)
	for dh in [0, 1]:
		bytes.call(1, 1, 0)
		var s: Array = mk.call(240, 21)
		s[1].behavior = Player.Behavior.STAB_STAND
		s[1].attack_phase = 2
		s[1].iframes_timer = 9
		s[0].down_held = dh
		s[0].tick(s[1])
		if dh == 0:
			check(s[0].cur_hp == 8 and s[1].control1_timer == 24 and s[1].hspd == 4 and s[0].hspd == 251,
				"w5_ shadow standing guard blocks a standing stab (ShadowBoss_update.gml:201-228, ShadowBoss_update_2.gml) (got hp %d control1 %d pc.hspd %d hspd %d)" \
				% [s[0].cur_hp, s[1].control1_timer, s[1].hspd, s[0].hspd])
		else:
			check(s[0].cur_hp == 7 and s[0].stun_t == 24 and s[0].timer3 == 56 and s[0].hspd == 246
					and s[0].vspd == 253 and s[0].ogr == 2 and s[0].attack_phase == 0,
				"w5_ shadow crouched guard lets a standing stab through: hp--, stun 24, launch (ShadowBoss_update.gml:229-249) (got hp %d stun %d hspd %d vspd %d)" \
				% [s[0].cur_hp, s[0].stun_t, s[0].hspd, s[0].vspd])
			# g.boss_stun_timer is decremented ahead of the pump (g_Step.gml:79,
			# update_game_timers.gml:30-33): 23 .. 1 = 23 DAMAGE frames, then the
			# AI branch runs at 0
			var dmg := 0
			for i in 30:
				s[0].tick(s[1])
				if s[0].behavior != Player.Behavior.DAMAGE:
					break
				dmg += 1
			check(dmg == 23 and s[0].cur_hp == 7,
				"w5_ shadow stun 24 = 23 stunned updates, no second hit (update_game_timers.gml:30-33, ShadowBoss_update.gml:31-46) (got %d)" % dmg)
		fr.call(s)

	# --- his blade (:250-273): SwordHB 15x3 at x + 8 facing right, y_base + 3
	# (crouch y_base yt + 16 -> 451..454). PC 20 px away: body xl + 1 .. 14 ->
	# hit unless the PC shield (xl - 2, yt + 2 standing / + 17 crouched, 5x12)
	# is in the way. enemy_collide_pc_body -> PC_take_damage: hspd 13 away and
	# vspd VSPD_DAMAGE 254 -- the doubled boss launch belongs to object 25's
	# children in GOB_sword_collision_1a only. Attack level 5.
	for held in [0, GameInput.D]:
		bytes.call(1, 1, 1)
		GameInput.held = int(held)
		var b: Array = mk.call(240, 20)
		Player.hp = 400
		b[0].attack_phase = 2
		b[0].timer1 = 5
		b[0].down_held = 1
		b[1].iframes_timer = 0
		b[1].stun_timer = 0
		b[0].tick(b[1])
		if held == 0:
			check(Player.hp == 400 - CombatData.enemy_damage(5, Player.level_lif)
					and b[1].hspd == 13 and b[1].vspd == 254,
				"w5_ shadow crouch stab hits a standing PC, single PC_take_damage launch (ShadowBoss_update.gml:269-272) (got hp %d hspd %d vspd %d)" \
				% [Player.hp, b[1].hspd, b[1].vspd])
		else:
			check(Player.hp == 400 and b[1].control1_timer == 24 and b[0].hspd == (int(b[1].hspd) ^ 255),
				"w5_ shadow crouch stab is stopped by the crouched PC shield (ShadowBoss_update.gml:265-268)")
		fr.call(b)
	GameInput.held = 0
	Player.hp = Player.HP_MAX

	# --- mod_ShadowBoss_ADJ1 (:77-93): with the SWORD item (32768) and the PC
	# in attack phase 1/2, irandom(99) < 50 (30 when he is in phase 1/2) ->
	# is_blocking_attack, down_held = Input.dHeld. Rates over 400 seeds; the
	# bounds are 5 sigma (sigma 2.5 % / 2.3 %). Without the item: never.
	for row in [[32768, 0, 37, 63], [32768, 1, 18, 42], [0, 0, 0, 0]]:
		var n := 0
		var stance := true
		for i in 400:
			bytes.call(1, 1, 1)
			GmEngineRng.set_seed(i)
			Player.items = int(row[0])
			GameInput.held = GameInput.D if (i & 1) else 0
			var c: Array = mk.call(240, 21)
			c[0].attack_phase = int(row[1])
			c[0].timer1 = 9
			c[1].attack_phase = 1
			c[1].iframes_timer = 9
			c[0].tick(c[1])
			if c[0].is_blocking_attack:
				n += 1
				stance = stance and c[0].down_held == (i & 1)
			fr.call(c)
		var pct := n / 4.0
		check(stance and pct >= float(row[2]) and pct <= float(row[3]),
			"w5_ shadow block chance: items %d, his phase %d -> %d..%d%% (ShadowBoss_update.gml:77-93) (got %.1f%%)" \
			% [row[0], row[1], row[2], row[3], pct])
	GameInput.held = keep[0]
	GameInput.pressed = keep[1]
	Player.items = keep[2]
	Player.hp = keep[3]
	Player.skills = keep[4]
	GmRandom.reset()


## PC_update_1.gml:28-151, state_DROWN: `if (yt >= (DrownLiquid_y + 16) || yt >=
## (viewYB() - 24))` is tested on yt BEFORE that update's y + 1. PalcF_033: a
## 256 px room with the lava surface at y 216; the room camera rests at yt -22
## (cam_yt_min.gml: 256 - 270 - pad 8), so viewYB 248 and the bound is 224, on
## the edge where main._clamp_player holds him (256 - 32). From yt 184 (feet
## 216) update n starts at 184 + n - 1: n = 41 ends it, n = 49 (yt 232) when
## the view is lower and only the first half can fire. The rescue leaves DROWN
## on that update. Death only sets is_dead there: PC_update_death.gml:1 acts at
## the head of the first later frame with stun_timer 0 -- the next one (42 / 50),
## or, with 50 stun frames left at contact, frame 50; he sinks on until then.
## The rescue case sets the fairy ITEM and the FAIRY spell: it pins when and from
## where the flight starts, NOT which of the two GM tests (f.items & 256).
func _w5_drown_end() -> void:
	var sp_keep := Player.spells_learned
	var it_keep := Player.items
	var hp_keep := Player.hp
	var dc_keep := Player.death_count
	var lv_keep := Player.lives
	GmView.room_start(512, 256, 0)
	GmView.snap(279, 200)
	check(GmView.yb() == 248, "w5_ drown: viewYB() of a one-page room is 248 (viewYB.gml, cam_yt_min.gml) (got %d)" % GmView.yb())
	var room_yt := GmView.yt
	for c in [[false, room_yt, 42, 224, 16], [true, room_yt, 41, 224, 16],
			[false, room_yt + 100, 50, 232, 16], [false, room_yt, 50, 224, 50],
			[true, room_yt, 41, 224, 50]]:
		GmView.yt = c[1]
		var p := Player.new()
		p.place_at(4, 8)
		p.xl = 272
		p.yt = 184
		p.drown_liquid_y = 216
		p.state = Player.PC_state.DROWN
		p.stun_timer = int(c[4])            # 16 = PC_update_1c.gml:28
		Player.hp = Player.HP_MAX
		Player.items = 256 if c[0] else 0
		Player.spells_learned = CombatData.spell_bit("FAIRY") if c[0] else 0
		var d0 := Player.death_count
		var ended := -1
		var stun16 := -1
		for n in range(1, 81):
			p.tick()
			if n == 16:
				stun16 = p.stun_timer
			if p.state != Player.PC_state.DROWN:
				ended = n
				break
			p.yt = mini(p.yt, (256 if c[3] == 224 else 512) - Player.HH)   # main._clamp_player
		if c[0]:
			check(ended == c[2] and p.state == Player.PC_state.RESCUE and p.rescue_y_start == c[3]
					and Player.death_count == d0,
				"w5_ drown ends in the rescue flight on update %d from yt %d (PC_update_1.gml:33-60) (got %d, state %d, from %d)" \
				% [c[2], c[3], ended, p.state, p.rescue_y_start])
		else:
			check(ended == c[2] and Player.death_count == d0 + 1,
				"w5_ drown: death on frame %d (end condition at yt %d, view yb %d, stun %d) (PC_update_1.gml:33, :140-143, PC_update_death.gml:1) (got %d, deaths %d)" \
				% [c[2], c[3], GmView.yb(), c[4], ended, Player.death_count - d0])
		check(stun16 == int(c[4]) - 16,
			"w5_ drown: stun %d runs down 1 per frame during the sink (update_game_timers.gml:34-37) (got %d after 16)" % [c[4], stun16])
		p.free()
	Player.spells_learned = sp_keep
	Player.items = it_keep
	Player.hp = hp_keep
	Player.death_count = dc_keep
	Player.lives = lv_keep


## update_Pallete_1a.gml:86-101 counts Flash_Pal_timer / SpellFlash_PC_timer
## down once per A2 frame (g_Step_A2.gml:10-13), before PC_update_1 and with no
## test of g.pc_lock or the PC state: no player mode may hold it.
func _w5_spell_flash() -> void:
	var gc_was := GameObj.gcounter1
	GameObj.gcounter1 = 0
	var g := _w5_floor_grid()
	GmView.yt = 400                            # the drown case is far from its end
	GmView.h = 270
	var held := GameInput.held
	var pressed := GameInput.pressed
	var sa := Player.spells_active
	GameInput.held = 0
	GameInput.pressed = 0
	for m in ["normal", "locked", "stun", "cucco", "hold item", "entry walk", "drown", "rescue"]:
		var p := Player.new()
		p.solid = g
		p.solid_w = 64
		p.solid_h = 64
		p.xl = 200
		p.yt = 432
		p.ogr = 0
		Player.spells_active = 0
		match m:
			"locked":
				p.pc_lock = true
			"stun":
				p.stun_timer = 20
			"cucco":                       # bit 8; the fairy form needs the mod off
				Player.spells_active = 8
			"hold item":
				p.hold_item_timer = 20
			"entry walk":
				p.entry_walk = 20
				p.entry_side = 2
			"drown":
				p.drown_liquid_y = 464
				p.state = Player.PC_state.DROWN
				p.stun_timer = 16
			"rescue":
				p.rescue_x_start = 200
				p.rescue_x_end = 400
				p.rescue_y_start = 432
				p.rescue_y_end = 432
				p.state = Player.PC_state.RESCUE
		p.spell_flash_timer = 10
		for i in 3:
			p.tick()
		check(p.spell_flash_timer == 7,
			"w5_ the spell flash counts 1 per frame in mode '%s' (update_Pallete_1a.gml:98-101) (got 10 -> %d)" % [m, p.spell_flash_timer])
		p.free()
	Player.spells_active = sa
	# Ganon1.gml PC_WALK1 (:37-57) -> SUMMON2 (:89 waits for !Flash_Pal_timer)
	# -> SUMMON3, cast in the corridor of PalcH_064 (arena_xl 48, PC xl 16)
	var quests := SaveGame.quests.duplicate()
	var b := BossGanon1.new()
	b.solid = g
	b.solid_w = 64
	b.solid_h = 64
	b.set_combat("Ganon1", 1)
	b.place_px(224, 376)
	b.director.arena_x = 256
	b.director.arena_xl = 48
	b.director.arena_xr = 464
	b.director.arena_w = 416
	b.anchor_spawn(377)
	b.sub_state = BossGanon1.SS.PC_WALK1
	b.timer = 0
	var pw := Player.new()
	pw.solid = g
	pw.solid_w = 64
	pw.solid_h = 64
	pw.xl = 16
	pw.yt = 432
	pw.ogr = 0
	pw.update_cs()
	pw.pc_lock_bits = 16777211
	pw.spell_flash_timer = 30
	var at := -1
	for i in 300:
		pw.tick()
		_ganon_tick(b, pw)
		if b.sub_state == BossGanon1.SS.SUMMON3:
			at = i + 1
			break
	check(at != -1 and pw.xl + 8 == 104,
		"w5_ ganon1 SUMMON cast in the entry corridor (flash 30, arena_xl 48) reaches SUMMON3 at the mark x 104 (got frame %d, sub_state %d, flash %d)" \
		% [at, b.sub_state, pw.spell_flash_timer])
	b.free()
	pw.free()
	SaveGame.quests = quests
	GameInput.held = held
	GameInput.pressed = pressed
	GameObj.gcounter1 = gc_was


## The launch of a boss hit. enemy_collide_pc_body.gml / PC_take_damage(id):
## pushback 13 away, vspd VSPD_DAMAGE 254. Only GOB_sword_collision_1a.gml:8-16
## (a WEAPON hit by a child of object 25) doubles it: hspd 24, vspd 252. The PC
## stands right of the boss centre, so both speeds are positive.
func _w5_boss_launch() -> void:
	var g := _w5_floor_grid()
	GmView.xl = 0
	GmView.yt = 200
	GmView.w = 480
	GmView.h = 270
	var gc := GameObj.gcounter1
	var hp := Player.hp
	var zero := PackedByteArray()
	zero.resize(GmRandom.SIZE)
	var mkp := func(x: int, y: int) -> Player:
		var p := Player.new()
		p.solid = g
		p.solid_w = 64
		p.solid_h = 64
		p.xl = x
		p.yt = y
		p.ogr = 0
		Player.hp = 1000                       # survives any hit (a kill respawns him)
		return p
	var one := func(who: String, src: String, p: Player, want: Array) -> void:
		check([p.hspd, p.vspd] == want,
			"w5_ launch: %s -> hspd %d vspd %d (%s) (got %d / %d)" % [who, want[0], want[1], src, p.hspd, p.vspd])
		p.free()
	var single := [13, 254]
	var doubled := [24, 252]
	# Carock_update.gml:107-112
	var ca := BossCarock.new()
	ca.place_px(200, 420)
	ca.set_combat("Carock01", 1)
	var p1 := mkp.call(212, 432) as Player
	ca._contact_pc(p1)
	one.call("Carock body", "Carock_update.gml:109-112", p1, single)
	ca.free()
	# Ganon1_update_battle_2a.gml:9-18 (falling onto the PC)
	var g1 := BossGanon1.new()
	g1.place_px(200, 400)
	g1.director.arena_x = 256
	g1.director.arena_xl = 16
	g1.director.arena_xr = 496
	g1.director.arena_w = 480
	g1.vspd = 48
	g1._y_prev = 0
	var p2 := mkp.call(g1.xl + (g1.WW >> 1), 420) as Player
	g1._battle_2a(p2, Vector2i(p2.xl, p2.yt))
	one.call("Ganon1 crush", "Ganon1_update_battle_2a.gml:17", p2, single)
	g1.free()
	# Ganon3_update_battle.gml:62-77
	var g3 := BossGanon3.new()
	g3.place_px(200, 400)
	g3.director.arena_x = 256
	g3.arena_x = 256
	g3.arena_w = 480
	g3.battle_state = -1                       # contact only, no battle move
	var p3 := mkp.call(g3._cx() - 2, g3.yt + 4) as Player
	g3._battle(p3)
	one.call("Ganon3 body", "Ganon3_update_battle.gml:74-77", p3, single)
	g3.free()
	# Barba_update.gml:13-16
	var ba := BossBarba.new()
	ba.director.st = BossDirector.St.DUEL
	ba.pit_x = 200
	ba.lava_y = 464
	ba.y = 430
	ba.state = BossBarba.HIDE
	ba.timer = 50
	var p4 := mkp.call(196, 420) as Player
	for i in 2:                                # frame 1 finds the touch (:19), frame 2 hurts (:13)
		GameObj.gcounter1 = 1 + 2 * i          # slot 0 tests the body on odd frames
		ba.tick(p4)
	one.call("Barba body", "Barba_update.gml:13-16", p4, single)
	ba.free()
	# Horsehead: body Boss_update_2.gml:14-17, mace Horsehead_update.gml:21-24.
	# With both on the PC the body comes first (:18 before :23) and its 4
	# iframes keep the mace from doubling (GOB_sword_collision_1a.gml:6-8).
	for r in [["body", 8, BossHorsehead.IDLE, single], ["mace", 24, BossHorsehead.SWING, doubled],
			["body and mace", 8, BossHorsehead.SWING, single]]:
		GmRandom._b = zero.duplicate()
		GameObj.gcounter1 = 6                 # slot -1 tests the body on even frames
		var hh := BossHorsehead.new()
		_wire(hh, 200, 416)
		hh.solid = g
		hh.solid_w = 64
		hh.solid_h = 64
		hh.set_combat("Horsehead01", 1)
		hh.director.st = BossDirector.St.DUEL
		hh.facing = 1
		hh.state = r[2]
		hh.timer = 9
		var p5 := mkp.call(hh.xl + int(r[1]), hh.yt + 12) as Player
		hh.tick(p5)
		one.call("Horsehead " + str(r[0]), "Boss_update_2.gml:14-17, Horsehead_update.gml:18-24", p5, r[3])
		hh.free()
	# Gooma: the same pair, Gooma_update.gml:18, :23-26
	for r in [["body", BossGooma.IDLE, single], ["flail", BossGooma.SWING, doubled],
			["body and flail", BossGooma.SWING, single]]:
		GameObj.gcounter1 = 6
		var go := BossGooma.new()
		_wire(go, 200, 416)
		go.solid = g
		go.solid_w = 64
		go.solid_h = 64
		go.set_combat("Gooma01", 1)
		go.director.st = BossDirector.St.DUEL
		go.facing = 1
		go.state = r[1]
		go.timer = 9
		# Gooma_udp.gml: the lash is 18 down, + 9 for the hand; 15 x 2 (HB_ADJ_W/H)
		var px: int = go.xl + 12
		if r[0] != "body":
			var found := false
			for k in range(0, 16, 2):
				var ball := Rect2(go.xl + BossGooma.BALL_X_SWING_R[(k >> 1) & 7], go.yt + 27, 15, 2)
				for x in range(go.xl + 13, go.xl + 80):
					var pb := Rect2(x + 1, go.yt + 12, 14, 30)
					if not found and ball.intersects(pb) \
							and go.body_box().intersects(pb) == (r[0] == "body and flail"):
						found = true
						GameObj.gcounter1 = k
						px = x
			check(found, "w5_ launch: a place where Gooma's %s meets Link" % r[0])
		var p6 := mkp.call(px, go.yt + 12) as Player
		go.tick(p6)
		one.call("Gooma " + str(r[0]), "Boss_update_2.gml:14-17, Gooma_update.gml:18-26", p6, r[2])
		go.free()
	# Thunderbird_update.gml:18-33: GOB_body_collide_pc_body_1a only sets his own
	# cs bit 16. Its readers are all `if (cs & 16)` in other objects' own update
	# scripts; PC_take_damage / enemy_collide_pc_body have no call on his path
	# (GameObjectB_step -> Thunderbird_update -> Boss_update_1/_5, update_EF11).
	var tb := BossThunderbird.new()
	tb.place_px(200, 420)
	tb.director.st = BossDirector.St.DUEL
	tb.revealed = true
	tb.cur_hp = 100
	GameObj.gcounter1 = 5                      # no shot, no bob, no re-aim
	var hb := tb.body_rect()
	var p7 := mkp.call(int(hb.position.x), int(hb.position.y) - 6) as Player
	var touching := hb.intersects(p7.body_box()) and tb._border_in_view(hb)
	tb.tick(p7)
	check(touching and Player.hp == 1000 and p7.hspd == 0 and p7.vspd == 0
			and p7.iframes_timer == 0 and p7.stun_timer == 0,
		"w5_ Thunderbird body contact does nothing to the PC (Thunderbird_update.gml:29-32) (got hp %d hspd %d vspd %d)" \
		% [Player.hp, p7.hspd, p7.vspd])
	p7.free()
	tb.free()
	Player.hp = hp
	GameObj.gcounter1 = gc


## Horsehead runs on the shared g.counter1: the re-face beat (Boss_update_3.gml:4,
## & 31) and the leg countdown (Boss_update_3b.gml:11, & 1).
func _w5_horsehead_counter() -> void:
	var g := PackedInt32Array()
	g.resize(96 * 40)
	var gc := GameObj.gcounter1
	var ones := PackedByteArray()
	ones.resize(GmRandom.SIZE)
	ones.fill(255)                             # & 7 / & 3 != 0: no melee roll
	var res: Array = []
	# [g.counter1, ticks, PC dx, facing, counter]
	for r in [[32, 1, -60, 1, 0], [33, 40, -60, 1, 0], [2, 1, 60, 1, 16], [3, 1, 60, 1, 16]]:
		GmRandom._b = ones.duplicate()
		var hh := BossHorsehead.new()
		hh.solid = g
		hh.solid_w = 96
		hh.solid_h = 40
		hh.set_combat("Horsehead01", 1)
		hh.place_px(256, 100)
		hh.director.st = BossDirector.St.DUEL
		hh.facing = int(r[3])
		hh.counter = int(r[4])
		var p := Player.new()
		p.xl = 256 + int(r[2])
		p.yt = 116
		GameObj.gcounter1 = int(r[0])
		for i in int(r[1]):
			p.iframes_timer = 200
			hh.tick(p)
		res.append([hh.facing, hh.counter])
		hh.free()
		p.free()
	check(res[0][0] == -1 and res[1][0] == 1,
		"w5_ horsehead re-faces when g.counter1 & 31 is 0 (32), never at 33 (Boss_update_3.gml:4) (got %s)" % str(res))
	check(res[2][1] == 16 and res[3][1] == 15,
		"w5_ horsehead leg counter drops by g.counter1 & 1 (2 -> 16, 3 -> 15) (Boss_update_3b.gml:11) (got %s)" % str(res))
	GameObj.gcounter1 = gc


## W5 enemy parity (audit_r1 M1-M9, m1-m11; audit_baseline items 16a-f, 7).
## Every literal is derived from the cited GML. View / counter / input globals
## are set per check and restored here.
func _w5_enemy_checks() -> void:
	print("")
	print("== W5 ENEMY: audit_r1 + audit_baseline behaviour ==")
	var view_keep := [GmView.xl, GmView.yt, GmView.w, GmView.h, GmView.rm_w,
		GmView.rm_h, GmView.rm_pages_y, GmView.view_y_page_min,
		GmView.view_y_page_max, GmView.view_lock_rm]
	var gc_keep := GameObj.gcounter1
	var held_keep := GameInput.held
	_w5e_view(1024)
	_w5e_leever()
	_w5e_blaze()
	_w5e_walkers()
	_w5e_tektite()
	_w5e_kakusu()
	_w5e_minors()
	_w5e_moa()
	_w5e_rockgeru()
	_w5i_touch()
	_w5i_moa()
	_w5i_knuckle()
	_w5i_wizard()
	_w5j_snakes()
	_w5j_flyers()
	_w5k_walkers()
	_w5k_bubble()
	_w5k_ambush()
	_w5k_kakusu()
	_w5j_knight()
	_w5j_contact()
	GameObj.gcounter1 = gc_keep
	GameInput.held = held_keep
	GmView.xl = view_keep[0]
	GmView.yt = view_keep[1]
	GmView.w = view_keep[2]
	GmView.h = view_keep[3]
	GmView.rm_w = view_keep[4]
	GmView.rm_h = view_keep[5]
	GmView.rm_pages_y = view_keep[6]
	GmView.view_y_page_min = view_keep[7]
	GmView.view_y_page_max = view_keep[8]
	GmView.view_lock_rm = view_keep[9]
	GmRandom.reset()


## A one-page-tall room `rm_w` px wide with the camera at its left end:
## cam_yt_min = 256 - 270 - 8 = -22 (cam_yt_min.gml), cam_yb_max = 248.
func _w5e_view(rm_w: int, vx := 0) -> void:
	GmView.rm_w = rm_w
	GmView.rm_h = 256
	GmView.rm_pages_y = 1
	GmView.view_y_page_min = 0
	GmView.view_y_page_max = 0
	GmView.view_lock_rm = 0
	GmView.w = GmView.VIEW_W
	GmView.h = GmView.VIEW_H
	GmView.xl = vx
	GmView.yt = -22


## 128 x 32 cells, solid from `row` down between columns c0..c1.
func _w5e_floor(row: int, c0 := 0, c1 := 127) -> PackedInt32Array:
	var g := PackedInt32Array()
	g.resize(128 * 32)
	for r in range(row, 32):
		for c in range(c0, c1 + 1):
			g[r * 128 + c] = 1
	return g


func _w5e_put(o: Variant, g: PackedInt32Array, px: int, py: int) -> void:
	o.solid = g
	o.solid_w = 128
	o.solid_h = 32
	o.place_px(px, py)


func _w5e_pc(px: int, py: int) -> Player:
	var p := Player.new()
	p.xl = px
	p.yt = py
	return p


## dl_RandomOG[1 + idx] = v, every other byte 0 (rand.gml:1-4).
func _w5e_byte(idx: int, v: int) -> void:
	var b := PackedByteArray()
	b.resize(GmRandom.SIZE)
	b[1 + idx] = v
	GmRandom._b = b
	GmRandom._started = true


## M1. Leever_update.gml:18-31 SUB_STATE_NEWXY. pc.x 300, room 1024 ->
## view_xl_og = 300 - 128 = 172 (update_view_og.gml:3). _X = 172 + rand + 8;
## _Y = row*8 - 4 (Leever_in_ground_y, IN_GROUND_YOFF -4) + hh_ 8; no ground
## at _X - 8 -> _X += 8; no ground at _X + 8 -> _X -= 8; floor to 8; set_xy
## sets the CENTRE, so xl = _X - 8 and yt = row*8 - 4.
func _w5e_leever() -> void:
	var db := _db()
	var pc := _w5e_pc(292, 128)
	var got: Array = []
	# [rand, first floor column, last floor column]
	#  45: _X 225 -> 224 -> xl 216.
	#  44, floor from column 28 (x 224): left cell 27 open -> 232 -> xl 224.
	#  44, floor up to column 28: right cell 29 open -> 216 -> xl 208.
	for r in [[45, 0, 127], [44, 28, 127], [44, 0, 28]]:
		var lv := EnemyEmplace.make(EnemyEmplace.Kind.LEEVER, db["LeevA"], 1)
		_w5e_put(lv, _w5e_floor(20, int(r[1]), int(r[2])), 40, 156)
		lv.update_idx = 2
		_w5e_byte(2, int(r[0]))
		lv.sub_state = 0
		lv.timer = 0
		lv.tick(pc)
		got.append([lv.xl, lv.yt, lv.timer, lv.sub_state])
		lv.free()
	check(got == [[216, 156, 80, 1], [224, 156, 80, 1], [208, 156, 80, 1]],
		"w5e_ leever NEWXY: centre snap + left/right ledge nudges, buried at row*8-4 (Leever_update.gml:18-31) (got %s)" % str(got))
	# The ground search starts at IN_GROUND_ROW_MIN = max(cam_yt_min(), 24)
	# >> 3 = 3 (Leever_init2.gml:14), not near the PC: a shelf at row 10 above
	# the PC wins. SURFC then rises 1 px on timer 24, 22 .. 2 = 12 px
	# (Leever_update.gml:39-46): 10*8 - 4 - 12 = 64.
	var g := _w5e_floor(20)
	for c in 128:
		g[10 * 128 + c] = 1
	var l2 := EnemyEmplace.make(EnemyEmplace.Kind.LEEVER, db["LeevA"], 1)
	_w5e_put(l2, g, 40, 156)
	l2.update_idx = 2
	_w5e_byte(2, 45)
	l2.sub_state = 0
	l2.timer = 0
	l2.tick(pc)
	var y0: int = l2.yt
	for i in 80:
		l2.tick(pc)
	check(y0 == 76 and l2.yt == 64 and l2.sub_state == 2,
		"w5e_ leever ground search from row 3, then a 12 px rise (Leever_init2.gml:14, Leever_update.gml:39-46) (got %d -> %d, state %d)" % [y0, l2.yt, l2.sub_state])
	l2.free()
	pc.free()


func _w5e_mk_blaze(g: PackedInt32Array, ver: int, px: int, py: int) -> EnemyBlaze:
	var b := EnemyBlaze.make(_db()["Blaze01"], ver)
	b.set_combat("Blaze01", ver)
	_w5e_put(b, g, px, py)
	return b


## Baseline item 16. Blaze_update.gml.
## CrystalHolder_init2.gml, _update.gml, _udp.gml.
func _crystal_rite() -> void:
	print("== W5: the palace crystal ==")
	var keep := [Player.crystals, Player.hp, Player.mp, Player.xp, Player.xp_next,
		Player.xp_pending, Player.restore_timer_hp, Player.restore_timer_mp,
		GameObj.gcounter1, SaveGame.consumed.duplicate(true)]
	var view := [GmView.xl, GmView.yt]
	GmView.xl = 0
	GmView.yt = 0
	var g := PackedInt32Array()
	g.resize(40 * 32)
	for x in 40:
		for r in range(21, 32):
			g[r * 40 + x] = 1                  # floor top y 168, as in PalcA_012
	var pc := Player.new()
	pc.solid = g
	pc.solid_w = 40
	pc.solid_h = 32
	pc.yt = 136
	pc.ogr = 0
	var mk := func(n: int) -> CrystalHolder:
		var h := CrystalHolder.new()
		h.dungeon = n
		h.solid = g
		h.solid_w = 40
		h.solid_h = 32
		h.place_px(200, 176)
		return h
	Player.crystals = 2
	var placed: CrystalHolder = mk.call(2)
	check(placed.state == CrystalHolder.St.DONE, "cr_ palace 2's crystal is placed: seated (init2:22-29)")
	placed.free()
	var h: CrystalHolder = mk.call(1)
	# init2:18-21: floor 168 searched up from ((176 >> 8) + 1) * 256 - 24 = 232; - 78
	check(h.state == CrystalHolder.St.IDLE and h.yt == 90, "cr_ socket 78 px over the floor (got %d)" % h.yt)
	# body box row 21: x 203..205; the PC's body is xl + 3, 10 wide (or as body_box has it)
	var body := pc.body_box()
	var bx := int(body.position.x) - pc.xl
	pc.xl = 206 - bx
	for i in 2:
		GameObj.gcounter1 = i
		h.tick(pc)
	var beside := h.state
	pc.xl = 205 - bx
	pc.ogr = 1
	for i in 2:
		GameObj.gcounter1 = i
		h.tick(pc)
	var in_air := h.state
	pc.ogr = 0
	for i in 2:                                # it looks every other frame
		GameObj.gcounter1 = i
		if h.state == CrystalHolder.St.IDLE:
			h.tick(pc)
	check(beside == CrystalHolder.St.IDLE and in_air == CrystalHolder.St.IDLE
			and h.state == CrystalHolder.St.RISING and h.crystal_y == 136
			and pc.pc_lock and Player.crystals == 3,
		"cr_ a grounded touch of its 3 px column starts it: Link held, crystal at his height, placed at once (:22-37)")
	Player.hp = Player.HP_MAX - 40
	Player.mp = Player.MP_MAX - 16
	Player.xp = 120
	Player.xp_next = 500
	Player.xp_pending = 0
	var n := 0
	while h.state == CrystalHolder.St.RISING and n < 100:
		h.tick(pc)
		n += 1
	check(n == 46 and h.flash_timer == 98 and h.crystal_y == 90,
		"cr_ 46 px at 1 a frame, then Flash_timer 98 (:39-51) (got %d)" % n)
	h.tick(pc)                                # no music off the tree: the fanfare is over
	var hp0 := Player.hp
	check(h.state == CrystalHolder.St.REFILL and hp0 == Player.HP_MAX - 40 and pc.pc_lock,
		"cr_ the refill is only armed (:53-65)")
	n = 0
	while h.state == CrystalHolder.St.REFILL and n < 400:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		GameObj.gcounter0 = (GameObj.gcounter0 + 1) & 255
		Player.update_stat_restore()
		h.tick(pc)
		n += 1
	check(h.state == CrystalHolder.St.DONE and Player.hp == Player.HP_MAX and Player.mp == Player.MP_MAX
			and n > 32 and not pc.pc_lock and Player.xp_pending == 380,
		"cr_ HP and MP run full, then Link is free and XP fills to the next level (:66-75) (%d frames, xp %d)" % [
		n, Player.xp_pending])
	check(SaveGame.consumed == keep[9], "cr_ nothing is written to the save")
	h.free()
	pc.free()
	# a save without the bits
	var old := {"palaces": 3, "consumed": {"_PalcC_E": [8], "_PalcA_D": [2, 5]}}
	check(SaveGame._old_crystals(old) == 7 and SaveGame._old_crystals(
			{"palaces": 1, "consumed": {"_PalcF_16": [6]}}) == 32,
		"cr_ old saves: the statues used, then the count")
	Player.crystals = keep[0]
	Player.hp = keep[1]
	Player.mp = keep[2]
	Player.xp = keep[3]
	Player.xp_next = keep[4]
	Player.xp_pending = keep[5]
	Player.restore_timer_hp = keep[6]
	Player.restore_timer_mp = keep[7]
	GameObj.gcounter1 = keep[8]
	GmView.xl = view[0]
	GmView.yt = view[1]


func _w5e_blaze() -> void:
	var g := _w5e_floor(20)                    # floor top y 160: grounded yt 144
	GameObj.gcounter1 = 0
	# 16b/16c: the hop frame drops an ember at (x, yt + hh - 2) with t = 64
	# (:61-63). Aging runs at the START of the update (:5-10), so it reads 64
	# after its own frame, 1 after 63 more and is gone on the 64th.
	var b := _w5e_mk_blaze(g, 2, 200, 144)
	var far := _w5e_pc(600, 128)
	b.ogr = 0
	b.timer = 0
	b.tick(far)
	var k0: Array = []
	if b._kids.size() == 1:
		k0 = [int(b._kids[0].x), int(b._kids[0].y), int(b._kids[0].t)]
	check(k0 == [204, 158, 64],                # 8 wide (spr_Flame1): x = xl + 4
		"w5e_ blaze ember at centre x 204, yt+hh-2 158, 64 frames left after its own frame (Blaze_update.gml:5-10, :61-63) (got %s)" % str(k0))
	b.timer = 200                              # hold further hops
	for i in 63:
		b.tick(far)
	var alive: int = b._kids.size()
	b.tick(far)
	check(alive == 1 and b._kids.is_empty(),
		"w5e_ blaze ember lives exactly 64 further frames (got %d, then %d)" % [alive, b._kids.size()])
	# 16a: a grounded PC on the ember puts it out and takes nothing; an
	# airborne PC (pc.ogr) leaves it burning, also unhurt (:14-17).
	var res: Array = []
	for og in [0, 1]:
		var b2 := _w5e_mk_blaze(g, 2, 400, 144)
		b2.timer = 200
		b2._kids = [{"t": 40, "x": 208, "y": 158}]
		var pc := _w5e_pc(200, 128)
		pc.ogr = og
		b2.tick(pc)
		res.append([b2._kids.size(), pc.iframes_timer, pc.stun_timer])
		b2.free()
		pc.free()
	check(res == [[0, 0, 0], [1, 0, 0]],
		"w5e_ blaze ember: grounded PC snuffs it, airborne PC does not, neither is hurt (Blaze_update.gml:14-17) (got %s)" % str(res))
	# the snuff box is pc.x-6, 12 wide against ember x-2, 4 wide: overlap
	# needs |dx| < 8. PC centre 215 (dx 7) snuffs, 216 (dx 8) does not.
	var edge: Array = []
	for pxl in [207, 208]:
		var b3 := _w5e_mk_blaze(g, 2, 400, 144)
		b3.timer = 200
		b3._kids = [{"t": 40, "x": 208, "y": 158}]
		var pc := _w5e_pc(pxl, 128)
		pc.ogr = 0
		b3.tick(pc)
		edge.append(b3._kids.size())
		b3.free()
		pc.free()
	check(edge == [0, 1],
		"w5e_ blaze ember box 4x4 vs pc.x-6 w12 (Blaze_update.gml:14) (got %s)" % str(edge))
	# 16d: Blaze_draw.gml:6 hides an ember when t < KID_CUE1 24 and
	# g.counter1 & 2 (ANIM_SPEED 4 >> 1)
	var vis: Array = []
	for r in [[24, 2], [23, 2], [23, 1], [0, 1]]:
		GameObj.gcounter1 = int(r[1])
		vis.append(b.kid_visible(int(r[0])))
	GameObj.gcounter1 = 0
	check(vis == [true, false, true, false],
		"w5e_ blaze ember blinks out below 24 frames on g.counter1 & 2 (Blaze_draw.gml:6) (got %s)" % str(vis))
	b.free()
	# 16e: a hard landing (vspd > 14) halves hspd only from exactly +-16
	# (:27-42). vspd 40 -> 248 (-8), 60 -> 241 (-15). Feet 1 px into the
	# floor row: the clip puts yt back to 144, then y - 1 and updateY from
	# there: 143 + floor(-0.5) / floor(-0.94) = 142.
	var land: Array = []
	for r in [[16, 40], [240, 40], [8, 40], [16, 60]]:
		var b4 := _w5e_mk_blaze(g, 2, 200, 145)
		b4.ogr = 1
		b4.timer = 200
		b4.hspd = int(r[0])
		b4.vspd = int(r[1])
		b4.tick(far)
		land.append([b4.hspd, b4.vspd, b4.yt])
		b4.free()
	check(land == [[8, 248, 142], [248, 248, 142], [8, 248, 142], [8, 241, 142]],
		"w5e_ blaze bounce halves hspd only from 16 (Blaze_update.gml:27-42) (got %s)" % str(land))
	# 16f: no stun gate for ver 1/2 (GOB_update_2 -> update_EF11 only counts
	# it down): a stunned flame in mid-air keeps falling (vspd + 1, :95).
	var b5 := _w5e_mk_blaze(g, 1, 200, 60)
	b5.stun_timer = 20
	b5.vspd = 16
	b5.tick(far)
	check(b5.vspd == 17 and b5.yt == 61,
		"w5e_ blaze ver 1 keeps falling while stunned (Blaze_update.gml:21-115 no stun gate) (got vspd %d yt %d)" % [b5.vspd, b5.yt])
	b5.free()
	# ceiling: cs & 8 while rising zeroes vspd at the end (GO_vspd_update1)
	var g2 := _w5e_floor(20)
	for c in 128:
		g2[10 * 128 + c] = 1
	var b6 := _w5e_mk_blaze(g2, 2, 200, 86)
	b6.ogr = 1
	b6.vspd = 240
	b6.tick(far)
	check(b6.vspd == 0,
		"w5e_ blaze head hit zeroes the rise (Blaze_update.gml:114 GO_vspd_update1) (got %d)" % b6.vspd)
	b6.free()
	far.free()


## Tick `e` n times against a PC parked at (px, py) that cannot be hurt; `e` is
## held at (hx, hy). Returns [[tick, behavior], ...], one row per change.
func _w5e_phases(e: EnemyWalker, pc: Player, n: int, hx: int, hy: int) -> Array:
	var out: Array = []
	var last := 0
	for i in n:
		e.xl = hx
		e.yt = hy
		pc.iframes_timer = 200
		e.tick(pc)
		if e.behavior != last:
			last = e.behavior
			out.append([i + 1, last])
	return out


func _w5e_mk_walker(kind: String, ver: int) -> EnemyWalker:
	var db := _db()
	match kind:
		"goriya":
			return EnemyWalker.make_thrower(db["GoriA"], ver, "goriya")
		"daira":
			return EnemyWalker.make_thrower(db["DairA"], ver, "daira")
	return EnemyWalker.make(kind, ver)


func _w5e_walkers() -> void:
	var g := _w5e_floor(20)                    # floor y 160: a 32 px body stands at yt 128
	GameInput.held = 0
	GameObj.gcounter1 = 0
	_w5e_view(1024)
	# M2. Geru_update.gml:122-148: counter steps once per idle frame in range.
	# Ver 1 mask 31 -> phase 1 on tick 32 (timer 24), 2 at +24 (timer 12), 3 at
	# +36, 0 at +48 where the count resumes (33): 31 frames later 64 -> +79.
	# rand 2: (:138) & 1 clear -> phase 1; & 3 set -> no counter 192.
	var pc := _w5e_pc(210, 68)                 # dx 10, 60 px up: no blade contact
	pc.ogr = 0
	var ge := _w5e_mk_walker("GeruA", 1)
	_w5e_put(ge, g, 200, 128)
	ge.update_idx = 2
	_w5e_byte(2, 2)
	var ph := _w5e_phases(ge, pc, 112, 200, 128)
	check(ph == [[32, 1], [56, 2], [68, 3], [80, 0], [111, 1]],
		"w5e_ geru ver 1 attack period 79 frames, one counter step per idle frame (Geru_update.gml:22-33, :122-148) (got %s)" % str(ph))
	ge.free()
	# M2, Enemy_update_1.gml:55-88 for a Moblin: off camera there is no
	# _CAN_AGGRO, only the 64-frame window. rand 1: & 1 set -> no counter 224,
	# standing isVal(1, 4, 6) false -> DRWL 1 (24) -> ATKL 2 (16) -> 0.
	_w5e_view(1024, 500)
	var mo := _w5e_mk_walker("MoblA", 2)
	_w5e_put(mo, g, 200, 128)
	mo.update_idx = 2
	_w5e_byte(2, 1)
	ph = _w5e_phases(mo, pc, 130, 200, 128)
	check(ph == [[64, 1], [88, 2], [104, 0], [128, 1]],
		"w5e_ moblin window every 64 frames, counter stepped once (Enemy_update_1.gml:55-88, Moblin_update.gml:17-48) (got %s)" % str(ph))
	mo.free()
	_w5e_view(1024)
	# M3. Enemy_update_1.gml:51-52, :89-121, :124-149. On camera (any x sample):
	# Moblin 1-3 and Daira ver 1 arm at once at any distance, Daira ver 2 and
	# Goriya do not; everything beyond attack_dist charges at 16 toward the PC.
	# PC 120 px right: v = 119, outside every ORIG window (max +96). Off camera:
	# no arming, hspd 4 * sign_(g.counter1 & 64) = 252, facing byte_dir -> -1.
	var far := _w5e_pc(320, 128)
	var on: Array = []
	var off: Array = []
	for r in [["MoblA", 1], ["MoblA", 2], ["MoblA", 3], ["daira", 1], ["daira", 2], ["goriya", 1]]:
		for cam in [0, 500]:
			_w5e_view(1024, int(cam))
			var e := _w5e_mk_walker(str(r[0]), int(r[1]))
			_w5e_put(e, g, 200, 128)
			e.update_idx = 2
			_w5e_byte(2, 1)
			e.tick(far)
			(off if cam else on).append([e.behavior, e.hspd, e.facing])
			e.free()
	check(on == [[3, 16, 1], [1, 16, 1], [1, 16, 1], [1, 16, 1], [0, 16, 1], [0, 16, 1]],
		"w5e_ on camera: Moblin 1-3 / Daira 1 arm at 120 px, all charge at 16 (Enemy_update_1.gml:51-52, :145-149) (got %s)" % str(on))
	check(off == [[0, 252, -1], [0, 252, -1], [0, 252, -1], [0, 252, -1], [0, 252, -1], [0, 252, -1]],
		"w5e_ off camera: no arming, the +-4 patrol wave (Enemy_update_1.gml:124-128) (got %s)" % str(off))
	_w5e_view(1024)
	# M4. Geru_update.gml:164-171: outside attack_dist it charges at 16 toward
	# the PC at ANY distance; inside, the wave halved: 4 -> 2, 252 -> 254.
	var gr: Array = []
	for r in [[300, 0], [100, 0], [-300, 0], [10, 0], [10, 64]]:
		var g1 := _w5e_mk_walker("GeruA", 1)
		_w5e_put(g1, g, 400, 128)
		var p := _w5e_pc(400 + int(r[0]), 68)
		p.ogr = 0
		GameObj.gcounter1 = int(r[1])
		g1.tick(p)
		gr.append(g1.hspd)
		g1.free()
		p.free()
	GameObj.gcounter1 = 0
	check(gr == [16, 16, 240, 254, 2],
		"w5e_ geru charges at 16 from any distance, dances at +-2 in reach (Geru_update.gml:150-171) (got %s)" % str(gr))
	# M9. timer = 24 (Enemy_update_1.gml:120), release on !timer: armed on tick
	# 1, thrown on tick 25. Goriya ver 1: counter 127 -> 128 & 127 = 0; rand 17:
	# & 15 = 1 no re-trigger, & 7 = 1 low (behavior 1): from (xl, yt + 17),
	# vspd rand & 16 = 16; stunned or not. Crouch-held low byte & 7 = 1 ->
	# high (3): yt + 0, vspd 240.
	var thr: Array = []
	for r in [[0, 0], [0, 40], [GameInput.D, 0]]:
		GameInput.held = int(r[0])
		var fh := FlameHost.new()
		get_root().add_child(fh)
		var go := _w5e_mk_walker("goriya", 1)
		_w5e_put(go, g, 200, 128)
		fh.add_child(go)
		go.update_idx = 2
		_w5e_byte(2, 17)
		go.counter = 127
		go.stun_timer = int(r[1])
		var near := _w5e_pc(250, 68)
		near.ogr = 0
		var at := 0
		var row: Array = []
		for i in 40:
			go.xl = 200
			go.tick(near)
			if at == 0 and fh.made.size() > 0:
				at = i + 1
				row = [at, fh.made[0].xl, fh.made[0].yt, fh.made[0].vspd]
		thr.append(row)
		for pr in fh.made:
			pr.free()
		fh.free()
		near.free()
	GameInput.held = 0
	check(thr == [[25, 200, 145, 16], [25, 200, 145, 16], [25, 200, 128, 240]],
		"w5e_ goriya boomerang leaves 24 frames after arming, also while stunned (Goriya_update.gml:2-23, Enemy_update_1.gml:120) (got %s)" % str(thr))
	# Daira_update.gml:9-36: 1 (24 frames), 2 (5), 3 (5, ver 1 only), 0. Ver 1
	# re-arms the frame it returns to 0 (_CAN_AGGRO). Ver 2 throws the axe on
	# entering 2, from (xl, yt).
	var dph: Array = []
	var axes: Array = []
	for v in [1, 2]:
		var sh := ShotHost.new()
		get_root().add_child(sh)
		var da := _w5e_mk_walker("daira", v)
		_w5e_put(da, g, 200, 128)
		sh.add_child(da)
		da.update_idx = 2
		_w5e_byte(2, 1)
		da.counter = 63
		dph.append(_w5e_phases(da, pc, 40, 200, 128))
		axes.append(sh.shots.duplicate())
		sh.free()
	check(dph == [[[1, 1], [25, 2], [30, 3], [35, 1]], [[1, 1], [25, 2], [30, 0]]],
		"w5e_ daira phases 24 / 5 / 5 (Daira_update.gml:9-36) (got %s)" % str(dph))
	check(axes == [[], [["axe", 200, 128, 1]]],
		"w5e_ daira ver 2 throws one axe from (xl, yt) (Daira_update.gml:20-26) (got %s)" % str(axes))
	# the swing: one frame, box (xl + 16*dir, yt + 11) 15 x 2; the PC shield
	# only parries it with REFLECT (32) or the magic shield item (Daira_update
	# .gml:15-19). PC 20 px right facing it: shield y + 2..14 is in the way.
	var spells := Player.spells_active
	var items := Player.items
	var dh: Array = []
	for sp in [0, 32]:
		Player.items = 0
		Player.spells_active = sp
		var d1 := _w5e_mk_walker("daira", 1)
		_w5e_put(d1, g, 200, 128)
		d1.behavior = 1
		d1.timer = 2
		var p2 := _w5e_pc(220, 128)
		p2.ogr = 0
		p2.x_scale = -1
		d1.tick(p2)
		var early := p2.iframes_timer
		d1.tick(p2)
		dh.append([early > 0, p2.iframes_timer > 0, p2.control1_timer > 0])
		d1.free()
		p2.free()
	Player.spells_active = spells
	Player.items = items
	check(dh == [[false, true, false], [false, false, true]],
		"w5e_ daira swing lands on the frame behavior becomes 2; only REFLECT / the magic shield parries it (Daira_update.gml:12-19) (got %s)" % str(dh))
	# Enemy_update_1.gml:11, :18-21: the script exits while a pushback was live
	# at its copy (12 -> 12 frames), so the first decision is frame 13.
	var mb := _w5e_mk_walker("MoblA", 1)
	_w5e_put(mb, g, 200, 128)
	mb.hspd_pushback = 12
	ph = _w5e_phases(mb, far, 14, 200, 128)
	check(ph == [[13, 3]],
		"w5e_ moblin decides nothing during a 12-frame pushback (Enemy_update_1.gml:11-21) (got %s)" % str(ph))
	mb.free()
	pc.free()
	far.free()
	_w5e_blades()


## GOB_update_sword_offsets.gml. Moblin (:39-58): 4 * -dir while drawing back
## or in the ATKL tail, 8 * dir else, doubled for timer 3..12, y 9, + 8 for
## behavior < 3. Geru (:26-38): 6 * dir, doubled for ver 2 or timer 3..8, y 9,
## + 8 only for behavior 5. Boxes 15 x 2 (14 + HB_ADJ_W 1, 1 + HB_ADJ_H 1).
func _w5e_blades() -> void:
	var got: Array = []
	# [object, ver, behavior, timer, facing]
	for r in [["MoblA", 1, 4, 15, 1], ["MoblA", 1, 4, 12, 1], ["MoblA", 1, 4, 12, -1],
			["MoblA", 2, 2, 8, 1], ["MoblA", 2, 2, 7, 1],
			["GeruA", 1, 2, 11, 1], ["GeruA", 1, 2, 8, 1], ["GeruA", 1, 5, 8, -1], ["GeruA", 2, 2, 0, 1]]:
		var e := _w5e_mk_walker(str(r[0]), int(r[1]))
		e.place_px(100, 100)
		e.behavior = int(r[2])
		e.timer = int(r[3])
		e.facing = int(r[4])
		var b: Rect2 = e._sword_box()
		got.append([int(b.position.x) - 100, int(b.position.y) - 100, int(b.size.x), int(b.size.y)])
		e.free()
	check(got == [[8, 9, 15, 2], [16, 9, 15, 2], [-16, 9, 15, 2], [16, 17, 15, 2], [-8, 17, 15, 2],
			[6, 9, 15, 2], [12, 9, 15, 2], [-12, 17, 15, 2], [12, 9, 15, 2]],
		"w5e_ moblin / geru blade boxes (GOB_update_sword_offsets.gml:26-58) (got %s)" % str(got))


## M5. Tektite_update.gml.
func _w5e_tektite() -> void:
	var g := _w5e_floor(20)
	var db := _db()
	GameObj.gcounter1 = 1
	var mk := func(px: int, py: int, rnd: int) -> EnemyJumper:
		var t := EnemyJumper.make(EnemyJumper.Kind.TEKTITE, db["TektA"], 1)
		t.set_combat("TektA", 1)
		_w5e_put(t, g, px, py)
		t.update_idx = 2
		_w5e_byte(2, rnd)
		return t
	# Grounded (cs & 4, vspd 0): vspd stays 0 (gravity only lives in updateY,
	# the airborne branch :27-35), it re-faces the PC every frame (:38-42) and
	# does not move (:43 needs vspd || !(cs & 4)).
	var pr := _w5e_pc(400, 128)
	var pl := _w5e_pc(20, 128)
	var a: Array = []
	for p in [pr, pl]:
		var t: EnemyJumper = mk.call(200, 128, 1)       # dg_CS_OFF row 30: feet at yt + 32
		t.facing = -1 if p == pr else 1
		for i in 3:
			t.tick(p)
		a.append([t.facing, t.xl, t.yt, t.vspd])
		t.free()
	check(a == [[1, 200, 128, 0], [-1, 200, 128, 0]],
		"w5e_ tektite at rest re-faces the PC and does not slide (Tektite_update.gml:27-54) (got %s)" % str(a))
	# The leap (:19-23): counter 248, rand even, grounded: vspd 197, y - 1, then
	# updateY: 197 = -59/16 -> -4 px (first frame, sub 80), + grav 2 = 199. In
	# flight hspd = 16 * the OLD facing (:45-48), so it flies on past the PC.
	var t2: EnemyJumper = mk.call(200, 128, 2)
	t2.facing = 1
	t2.counter = 247
	t2.cs = 4                                  # grounded in last frame's GO_update_cs
	t2.tick(pl)
	var leap := [t2.vspd, t2.yt, t2.xl, t2.facing]
	for i in 10:
		t2.tick(pl)
	leap.append(t2.xl)
	leap.append(t2.facing)
	check(leap == [199, 123, 201, 1, 211, 1],
		"w5e_ tektite leap: vspd 197 + 2, 1 px/f along the take-off facing (Tektite_update.gml:19-54) (got %s)" % str(leap))
	# updateY has no terminal clamp (only 127): 100 -> 102
	t2.vspd = 100
	t2.yt = 20
	t2.tick(pl)
	check(t2.vspd == 102,
		"w5e_ tektite fall is not capped at 80 (updateY.gml:32-42) (got %d)" % t2.vspd)
	t2.free()
	# The shot (:55-60) rides g.counter1 & 63 and an even byte, from (xl, the
	# frame's starting yt), whatever its own counter says.
	var shots: Array = []
	for r in [[64, 2, 5], [65, 2, 5], [64, 3, 5], [65, 2, 63]]:
		var sh := ShotHost.new()
		get_root().add_child(sh)
		var t3: EnemyJumper = mk.call(200, 144, int(r[1]))
		sh.add_child(t3)
		t3.counter = int(r[2])
		GameObj.gcounter1 = int(r[0])
		t3.tick(pr)
		shots.append(sh.shots.duplicate())
		sh.free()
	GameObj.gcounter1 = 1
	check(shots == [[["bullet2", 200, 144, 1]], [], [], []],
		"w5e_ tektite shoots on g.counter1 & 63 == 0 with an even byte (Tektite_update.gml:55-60) (got %s)" % str(shots))
	# Body box (:66-73): ((counter + 8 + carry) & 255) >= 16 -> row 10 (short)
	# else 2 (tall). At rest carry = DC91_carry = xl < pc.x - 8. counter 6 -> 7:
	# 15 with the PC left, 16 with the PC right.
	var hb: Array = []
	for r in [[6, false], [6, true], [12, false], [246, false]]:
		var t4: EnemyJumper = mk.call(200, 144, 1)
		t4.counter = int(r[0])
		t4.tick(pr if r[1] else pl)
		hb.append(t4.body_hb_idx)
		t4.free()
	check(hb == [2, 10, 10, 10],
		"w5e_ tektite body box tall / short by counter + carry (Tektite_update.gml:66-73) (got %s)" % str(hb))
	pr.free()
	pl.free()


## M7 + m6. Kakusu_update.gml.
func _w5e_kakusu() -> void:
	var g := _w5e_floor(20)
	for r in 20:
		g[r * 128 + 40] = 1                    # wall, x 320..327
	var pc := _w5e_pc(900, 60)
	var mk := func(px: int, py: int) -> Kakusu:
		var k := Kakusu.make("Kakusu010")
		_w5e_put(k, g, px, py)
		k.abilities = Kakusu.WALK | Kakusu.PHASE   # no HOP: its engine draw could fire
		k.rpb = 0
		k.is_idle = false
		k.timer = 100
		return k
	# :110-155 airborne: !(cs & 3) -> updateX (hspd 32 = 2 px), else hspd = 0.
	var k1: Kakusu = mk.call(200, 60)
	k1.cs = 0
	k1.ogr = 1
	k1.hspd = 32
	k1.vspd = 0
	k1._tick_base(pc)
	var flew := [k1.xl, k1.hspd]
	k1.free()
	var k2: Kakusu = mk.call(307, 60)          # rgt sensor x 13 -> 320: the wall
	k2.cs = 0
	k2.ogr = 1
	k2.hspd = 32
	k2._tick_base(pc)
	flew.append_array([k2.xl, k2.hspd])
	k2.free()
	check(flew == [202, 32, 307, 0],
		"w5e_ kakusu flies 2 px/f in a hop and stops at a wall (Kakusu_update.gml:148-155) (got %s)" % str(flew))
	# :114-132 the walk pulse tests counter & 15 (15 or 3) BEFORE the step, and
	# counter steps only on grounded, non-idle frames; the fast phase is
	# ((g.counter1 - RPB) & 255) < 128 -> hspd 64 (4 px) else 32 (2 px).
	var w: Array = []
	for r in [[15, 0, false], [15, 128, false], [3, 127, false], [14, 0, false], [15, 0, true]]:
		var k3: Kakusu = mk.call(200, 144)
		k3.counter = int(r[0])
		k3.is_idle = bool(r[2])
		k3.walk_dir = 1
		k3.hspd = 0
		GameObj.gcounter1 = int(r[1])
		k3._tick_base(pc)
		w.append([k3.xl - 200, k3.counter])
		k3.free()
	GameObj.gcounter1 = 1
	check(w == [[4, 16], [2, 16], [4, 4], [0, 15], [0, 15]],
		"w5e_ kakusu walk pulse / counter / fast phase on g.counter1 (Kakusu_update.gml:114-132) (got %s)" % str(w))
	pc.free()


## `_make_regular_enemy` stand-in that builds real walkers / jumpers.
class AmbushHost extends Node2D:
	var built: Array = []
	func _make_regular_enemy(oname: String, ver: int, x: int, y: int) -> GameObj:
		var e: GameObj
		if oname == "FokkA":
			var db: Dictionary = JSON.parse_string(
				FileAccess.get_file_as_string("res://data/enemies.json"))
			e = EnemyJumper.make(EnemyJumper.Kind.FOKKA, db["FokkA"], ver)
		else:
			e = EnemyWalker.make(oname, ver)
		e.place_px(x, y)
		built.append(e)
		return e


## audit_r1 minors m1, m3-m11.
func _w5e_minors() -> void:
	var g := _w5e_floor(20)
	var db := _db()
	var pc := _w5e_pc(600, 128)
	pc.ogr = 0
	GameInput.held = 0
	# m1. Zora_update.gml:56-64: on the rise frame (`!timer`, !g.counter1) timer
	# becomes 80 AND the pacer still runs. Over one 256-frame cycle the pump
	# leaves timer nonzero on 79 frames: 256 - 79 = 177 pacer steps.
	var z := EnemyEmplace.make(EnemyEmplace.Kind.ZORA, db["ZoraA"], 1)
	_w5e_put(z, g, 200, 144)
	z.update_idx = 2
	_w5e_byte(2, 0)
	z.timer = 0
	GameObj.gcounter1 = 0
	z.tick(pc)
	var rise := [z.timer, z.pace_counter]
	var steps: int = z.pace_counter
	for i in range(1, 256):
		GameObj.gcounter1 = i
		var before: int = z.pace_counter
		z.tick(pc)
		steps += (z.pace_counter - before) & 255
	check(rise == [80, 1] and steps == 177,
		"w5e_ zora paces on its rise frame: 177 steps per 256 frames (Zora_update.gml:56-64) (got %s, %d)" % [str(rise), steps])
	z.free()
	# :72-98 shot origin, mod_ZoraProjectileXY = 1 (init_mod_control_props.gml
	# :134). The art (spr 288-290) is 32 px wide with origin 16, so GM x = body xl
	# + 8 and GM xl = body xl - 8. Tall: x / x - 8, yt + 4; ducked: x + 8 / xl, y.
	var zs: Array = []
	for r in [[40, 600], [40, 40], [0, 600], [0, 40]]:
		var sh := ShotHost.new()
		get_root().add_child(sh)
		var zz := EnemyEmplace.make(EnemyEmplace.Kind.ZORA, db["ZoraA"], 1)
		_w5e_put(zz, g, 200, 144)
		sh.add_child(zz)
		var zp := _w5e_pc(int(r[1]), 128)
		zz.facing = 1 if int(r[1]) > 200 else -1
		zz.timer = int(r[0])
		zz.sub_state = 1
		zz.vspd = 0
		GameObj.gcounter1 = 1
		var before := [zz.xl, zz.yt]
		zz.tick(zp)
		zs.append([sh.shots[0][1] - before[0], sh.shots[0][2] - zz.yt] if sh.shots.size() == 1 else [])
		sh.free()
		zp.free()
	check(zs == [[8, 4], [0, 4], [16, 16], [-8, 16]],
		"w5e_ zora shot leaves its mouth (Zora_update.gml:72-98) (got %s)" % str(zs))
	# m3 / m4. Girubokku_update.gml:5-39.
	var mkg := func(px: int, py: int, rnd: int) -> EnemyFloat:
		var f := EnemyFloat.make("GiruA", 1)
		f.set_combat("GiruA", 1)
		_w5e_put(f, g, px, py)
		f.facing = 1
		f._faced_once = true
		f.update_idx = 2
		_w5e_byte(2, rnd)
		return f
	# :7-18 reads counter BEFORE :19 steps it: 31 no bob, 32 -> 8, 95 (64 clear
	# of 32? 95 = 64 + 31) no, 96 -> 248; :20 re-faces when the NEW value & 63
	# is 0.
	var gv: Array = []
	for c in [31, 32, 63, 95, 96]:
		var f: EnemyFloat = mkg.call(700, 60, 1)
		f.counter = c
		f.tick(pc)
		gv.append([f.vspd, f.counter, f.facing])
		f.free()
	check(gv == [[0, 32, 1], [8, 33, 1], [8, 64, -1], [0, 96, 1], [248, 97, 1]],
		"w5e_ girubokku bobs off the counter before its step (Girubokku_update.gml:7-23) (got %s)" % str(gv))
	# :5, :36-39: timer 63 -> 62 frozen frames (counter included); the pump
	# makes it 0 on the 63rd, which moves again.
	var gp: EnemyFloat = mkg.call(200, 60, 1)
	gp.timer = 63
	gp.counter = 5
	for i in 62:
		gp.tick(pc)
	var held := gp.counter
	gp.tick(pc)
	check(held == 5 and gp.counter == 6,
		"w5e_ girubokku eye-open pause: 62 frozen frames, counter included (Girubokku_update.gml:5, :19) (got %d, %d)" % [held, gp.counter])
	gp.free()
	# :24-25 no wall test: 16 frames of hspd 8 = 8 px into a wall
	var gw2 := _w5e_floor(0, 30, 31)
	var gx: EnemyFloat = mkg.call(228, 60, 1)
	gx.solid = gw2
	for i in 16:
		gx.tick(pc)
	check(gx.xl == 236,
		"w5e_ girubokku drifts through walls (Girubokku_update.gml:24-25 updateX has no cs gate) (got %d)" % gx.xl)
	gx.free()
	# :27-34: byte 0 opens the eye (timer 63), except on a frame where the PC
	# sword hits the closed-eye shield without the 32768 sword item. Shield row
	# 6 = (-1, 2, 19 x 14); PC 20 px right stabbing left: blade x +8..-7 of his
	# centre, y + 7 or so -> overlaps it.
	var items := Player.items
	var roll: Array = []
	for r in [[true, 0], [true, 32768], [false, 0]]:
		Player.items = int(r[1])
		var fg: EnemyFloat = mkg.call(200, 60, 0)
		fg.max_hp = 200
		fg.cur_hp = 200
		var sp := _h1_stab_pc(56)
		sp.xl = 222
		sp.iframes_timer = 200
		if not r[0]:
			sp.behavior = Player.Behavior.IDLE
		fg.tick(sp)
		roll.append([fg.timer, fg.cur_hp < 200])
		fg.free()
		sp.free()
	Player.items = items
	check(roll == [[0, false], [63, true], [63, false]],
		"w5e_ girubokku shield clank skips the hit and the eye roll unless item 32768 (Girubokku_update.gml:27-34) (got %s)" % str(roll))
	_w5e_minors2(g, db, pc)
	pc.free()


func _w5e_minors2(g: PackedInt32Array, db: Dictionary, pc: Player) -> void:
	# m5. Fokka_update.gml:112 the pace wave reads g.counter1 & 64: +-8 halved
	# on the ground = 4 / 252. The instance counter says the opposite here.
	var fw: Array = []
	for r in [[64, 0], [0, 64]]:
		var fk := EnemyJumper.make(EnemyJumper.Kind.FOKKA, db["FokkA"], 1)
		_w5e_put(fk, g, 200, 128)
		fk.update_idx = 2
		_w5e_byte(2, 1)
		fk.counter = int(r[1])
		GameObj.gcounter1 = int(r[0])
		fk.tick(pc)
		fw.append(fk.hspd)
		fk.free()
	check(fw == [4, 252],
		"w5e_ fokka pace wave on g.counter1 & 64 (Fokka_update.gml:112) (got %s)" % str(fw))
	# m5. Stallakk_update.gml:112 re-faces on g.counter1 & 63 while charging
	var sf: Array = []
	for r in [[64, 0], [65, 63]]:
		var st := EnemyGround.make(EnemyGround.Kind.STALLAKK, db["Stallakk"], 1)
		_w5e_put(st, g, 200, 128)
		st._faced_once = true
		st.facing = -1
		st.sub_state = 4
		st.timer = 0
		st.counter = int(r[1])
		GameObj.gcounter1 = int(r[0])
		st.tick(pc)
		sf.append(st.facing)
		st.free()
	check(sf == [1, -1],
		"w5e_ stallakk charge re-faces on g.counter1 & 63 (Stallakk_update.gml:112) (got %s)" % str(sf))
	# m5. Boon_update.gml:1-14: the rock drops on g.counter1 & 31 in the upper
	# half page, before the stun exit; a stunned Boon faces byte_dir(hspd).
	var bd: Array = []
	for r in [[32, 40, 0], [33, 40, 0], [32, 140, 0], [32, 40, 20]]:
		var sh := ShotHost.new()
		get_root().add_child(sh)
		var bn := EnemyAmbush.make(EnemyAmbush.Kind.BOON, db["Boon01"], 1)
		_w5e_put(bn, g, 200, int(r[1]))
		sh.add_child(bn)
		bn.counter = 1
		bn.timer = 10
		bn.hspd = 224
		bn.facing = 1
		bn.stun_timer = int(r[2])
		GameObj.gcounter1 = int(r[0])
		bn.tick(pc)
		bd.append([sh.shots.size(), bn.facing])
		sh.free()
	check(bd == [[1, 1], [0, 1], [0, 1], [1, -1]],
		"w5e_ boon drops on g.counter1 & 31, stunned too (Boon_update.gml:1-14) (got %s)" % str(bd))
	# Boon_update.gml:21-60, view 0..480 x -22..: counter 0 -> xl = view_xl_og
	# (pc.x 608: 480) + rand 37, yt = viewYT - hh_ - hh_ = -38, timer 32. Then it
	# sinks 2 px/frame while yt <= viewYT - 8 + 80 = 50: 45 frames (-38 -> 52).
	_w5e_view(1024, 300)
	var bo := EnemyAmbush.make(EnemyAmbush.Kind.BOON, db["Boon01"], 1)
	_w5e_put(bo, g, 200, 40)
	bo.update_idx = 2
	_w5e_byte(2, 37)
	GameObj.gcounter1 = 1
	bo.tick(pc)
	var born := [bo.xl, bo.yt, bo.counter, bo.timer]
	var sink := 0
	while sink < 100:
		bo.tick(pc)
		if bo.vspd != 32:                            # rand & 3 = 1: a rise burst
			break
		sink += 1
	check(born == [517, -38, 1, 32] and sink == 45,
		"w5e_ boon re-enters at view_xl_og + rand above the view, sinks to row 52 (Boon_update.gml:21-49) (got %s, %d)" % [str(born), sink])
	bo.free()
	_w5e_view(1024)
	# m6 / baseline 7. Bot_update.gml:80-108: ver 2 is fast (64 = 4 px pulse)
	# while ((g.counter1 - ((ver2_inst << 5) & 192)) & 255) < 128, else 2 px.
	var bf: Array = []
	for r in [[0, 0], [127, 0], [128, 0], [32, 64], [64, 64], [191, 64], [192, 64]]:
		var bt := EnemyBot.new()
		bt.set_version(2)
		_w5e_put(bt, g, 200, 144)
		bt.ver2_stagger = int(r[1])
		bt.is_idle = false
		bt.timer = 50
		bt.walk_dir = 1
		bt.counter = 15
		bt.update_idx = 2
		_w5e_byte(2, 1)
		GameObj.gcounter1 = int(r[0])
		bt.tick(pc)
		bf.append(bt.xl - 200)
		bt.free()
	check(bf == [4, 4, 2, 2, 4, 4, 2],
		"w5e_ bit fast phase on g.counter1 minus its stagger (Bot_update.gml:80-108) (got %s)" % str(bf))
	# Bot_init2.gml:34-49: ver2_inst = rank by update_idx among the live ver-2
	# Bot_A: slots 1, 3, 4, 5, 6 -> ranks 0..4 -> (rank << 5) & 192 = 0, 0, 64,
	# 64, 128. It restarts with the room (no running sequence).
	var gob_keep: Array = GameObj.dl_gob1
	for pass_i in 2:
		GameObj.dl_gob1 = []
		var par := Node2D.new()
		get_root().add_child(par)
		var rk: Array = []
		for v in [1, 2, 1, 2, 2, 2, 2]:
			var b2 := EnemyBot.new()
			b2.set_version(v)
			b2.place_px(100, 100)
			GameObj.gm_slot_register(b2, "Bot_A")
			par.add_child(b2)
			if v == 2:
				rk.append(b2.ver2_stagger)
		check(rk == [0, 0, 64, 64, 128],
			"w5e_ bit wave rank restarts per room, pass %d (Bot_init2.gml:34-49) (got %s)" % [pass_i + 1, str(rk)])
		par.free()
	GameObj.dl_gob1 = gob_keep
	# m7. The pump decrements timer before every update, stunned or airborne
	# (update_GameObjectMgr.gml:41-44); 0 is then tested the same frame. Bot
	# timer 1 -> flips now; 5 stunned -> 4; 5 in the air -> 4.
	var tm: Array = []
	for r in [[1, 0, 144], [5, 20, 144], [5, 0, 40]]:
		var bt := EnemyBot.new()
		_w5e_put(bt, g, 200, int(r[2]))
		bt.is_idle = true
		bt.timer = int(r[0])
		bt.stun_timer = int(r[1])
		bt.update_idx = 2
		_w5e_byte(2, 1)
		bt.tick(pc)
		tm.append([bt.is_idle, bt.timer])
		bt.free()
	check(tm == [[false, 65], [true, 4], [true, 4]],
		"w5e_ bot timer pumped before the update, stunned and airborne too (Bot_update.gml:110-120) (got %s)" % str(tm))
	# m7. Octorok ver 2 the same (Octorok_update.gml:52-58, reload rand | 128
	# = 1 | 128 = 129); its counter stops while stunned (:1-10).
	var oc: Array = []
	for r in [[1, 0], [5, 20]]:
		var sh := ShotHost.new()
		get_root().add_child(sh)
		var ok := EnemyWalker.make("Octorok01", 2)
		_w5e_put(ok, g, 200, 144)
		sh.add_child(ok)
		ok.cs = 4
		ok.facing = 1
		ok.hspd = 8
		ok.counter = 10
		ok.timer = int(r[0])
		ok.stun_timer = int(r[1])
		ok.update_idx = 2
		_w5e_byte(2, 1)
		ok.tick(pc)
		oc.append([sh.shots.size(), ok.timer, ok.counter])
		sh.free()
	check(oc == [[1, 129, 11], [0, 4, 10]],
		"w5e_ octorok ver 2 shot timer pumped every frame, counter frozen by stun (Octorok_update.gml:1-10, :52-58) (got %s)" % str(oc))
	# m8. The teleport leaves counter 0 (Mago_update.gml:43-83, Wizard_update
	# .gml:42-73), so the cycle is 256 (Mago) and 193 (Wizard 255..63) frames.
	var cy: Array = []
	for k in [EnemyCaster.Kind.MAGO, EnemyCaster.Kind.WIZARD]:
		var c := EnemyCaster.make(k, db["MagoA" if k == EnemyCaster.Kind.MAGO else "WizaA"], 1)
		_w5e_put(c, g, 200, 128)
		c.update_idx = 2
		_w5e_byte(2, 100)
		pc.iframes_timer = 200
		c.tick(pc)
		var first: int = c.counter
		var n := 1
		while c.counter != 0 and n < 400:
			c.tick(pc)
			n += 1
		c.tick(pc)
		cy.append([first, n, c.counter])
		c.free()
	check(cy == [[255, 256, 255], [255, 193, 255]],
		"w5e_ mago / wizard cycles 256 / 193 frames through counter 0 (Mago_update.gml:2, :43, Wizard_update.gml:3, :42-45) (got %s)" % str(cy))
	# The live Wizard draw (-1): _x = max(64, og) + irandom(_W). Room 1024, pc.x
	# 608 -> og 480, _W = min(736, 960) - 480 = 256: xl in 472..728, the PC's own
	# column pushed 16 px off his centre (prevent_spawn_in_pc).
	var wz := EnemyCaster.make(EnemyCaster.Kind.WIZARD, db["WizaA"], 1)
	wz.yt = 128
	var wlo := 9999
	var whi := -9999
	var inside := 0
	for i in 400:
		var x: int = wz.wizard_teleport_x(-1, pc)
		wlo = mini(wlo, x)
		whi = maxi(whi, x)
		if Rect2(x, 128, 16, wz.hh).intersects(pc.body_box()):
			inside += 1
	check(wlo >= 472 and whi <= 728 and whi - wlo > 128 and inside == 0,
		"w5e_ wizard live teleport stays in 472..728 and never on the PC (Wizard_update.gml:65-72) (got %d..%d, %d on PC)" % [wlo, whi, inside])
	wz.free()
	# m9 / m10. A 512 px room is camera-locked (g_Room_Start.gml:758-782 lock
	# 3): cam_xl_min = 256 - 240 = 16, so g.view_xl_og for pc.x 100 is 16, not 0.
	_w5e_view(512)
	GmView.view_lock_rm = 3
	var p100 := _w5e_pc(92, 60)
	var sl: Array = []
	for sx in [8, 16]:
		var s := EnemyJumper.make(EnemyJumper.Kind.STALFOS, db["StalA"], 1)
		_w5e_put(s, g, sx, 60)
		s.tick(p100)
		sl.append(s.counter == 1)
		s.free()
	check(sl == [false, true],
		"w5e_ stalfos drop window starts at view_xl_og 16 in a 512 px room (Stalfos_update.gml:1) (got %s)" % str(sl))
	# RockGeru_update.gml:59-75, rand 0, pc.hspd 0: 64 + 16 = 80
	var rg := EnemyRockGeru.make(1)
	_w5e_put(rg, g, 300, 128)
	rg.update_idx = 2
	_w5e_byte(2, 0)
	rg.tick(p100)
	check(rg.xl == 80,
		"w5e_ rockgeru ver 1 teleport base view_xl_og 16 in a 512 px room (RockGeru_update.gml:59-75) (got %d)" % rg.xl)
	rg.free()
	p100.free()
	_w5e_view(1024)
	# m11. SpawnByStab_update.gml:67-81: counter = 17, stun 8, hp dl_HP[13]
	var ah := AmbushHost.new()
	get_root().add_child(ah)
	var ss := StabStatue.make(2)
	ss.place_px(200, 128)
	ah.add_child(ss)
	ss._spawn_ambush(pc)
	var am: Array = []
	if ah.built.size() == 1:
		am = [ah.built[0].counter, ah.built[0].stun_timer, ah.built[0].xl]
	check(am == [17, 8, 203],
		"w5e_ stab statue ambush starts at counter 17 (SpawnByStab_update.gml:67-81) (got %s)" % str(am))
	ah.free()


## M8. Moa_update.gml:18-64, room 1024, view_yt_og = 8 (one-page room).
func _w5e_moa() -> void:
	var db_g := _w5e_floor(31)
	var mk := func(px: int, py: int, rnd: int) -> EnemyFloat:
		var m := EnemyFloat.make("Moa_A", 1)
		_w5e_put(m, db_g, px, py)
		m.update_idx = 2
		_w5e_byte(2, rnd)
		return m
	# First frame (counter 0, timer 0): hspd = 8 * dir from the create call. The
	# step is hspd + pc.hspd + carry + 8 * dir_to_pc = 8 + 0 + 1 + 8 = 17 -> 1 px;
	# then counter 1 and a vspd: rows from the view top (yt - 8): 71 -> down 8
	# whatever the byte, 72 / 199 -> the byte (1 -> 248, 0 -> 8), 200 -> 248.
	var pr := _w5e_pc(900, 60)
	var band: Array = []
	for r in [[79, 1], [80, 1], [207, 0], [208, 0]]:
		var m: EnemyFloat = mk.call(400, int(r[0]), int(r[1]))
		m.tick(pr)
		band.append([m.xl, m.vspd, m.hspd, m.counter])
		m.free()
	check(band == [[401, 8, 8, 1], [401, 248, 8, 1], [401, 8, 8, 1], [401, 248, 8, 1]],
		"w5e_ moa first step 17/16 px and vspd bands 72 / 200 from view_yt_og (Moa_update.gml:18-52) (got %s)" % str(band))
	# Inertia (:54-64): hspd 8 -> -32 one per frame = 40 frames after the arming
	# one, then 32 frames level flight, then back up to +32 in 64.
	var m2: EnemyFloat = mk.call(400, 100, 0)
	var ev: Array = []
	var last := 0
	for i in 140:
		m2.tick(pr)
		if m2.counter != last:
			last = m2.counter
			ev.append([i + 1, last, m2.hspd, m2.facing])
	check(ev == [[1, 1, 8, 1], [41, 0, 224, -1], [73, 1, 224, -1], [137, 0, 32, 1]],
		"w5e_ moa impel cycle: 8 -> -32 in 40, 32 level frames, -32 -> 32 in 64 (Moa_update.gml:26-64) (got %s)" % str(ev))
	m2.free()
	# pc.hspd is added to the step (:20): PC left, running right at 24: 8 + 24 +
	# 0 + 248 + (32 > 255 = 0) = 280 & 255 = 24 -> 1 px right; standing: 8 + 248
	# = 256 & 255 = 0 -> none.
	var drift: Array = []
	for hs in [24, 0]:
		var pl := _w5e_pc(100, 60)
		pl.hspd = hs
		var m3: EnemyFloat = mk.call(400, 100, 0)
		m3.hspd = 8
		m3._hspd_dir = 1
		m3._impel_dir = 1
		m3.tick(pl)
		drift.append(m3.xl)
		m3.free()
		pl.free()
	check(drift == [401, 400],
		"w5e_ moa step adds pc.hspd (Moa_update.gml:20-23) (got %s)" % str(drift))
	# :7-10 a ver 2 Moa runs Moa_udp (can_draw_self, init 0) only with the CROSS
	# (f.items & 32), or while stunned (:1-5 -> GOB_update_2 -> update_EF11)
	var items := Player.items
	var shown: Array = []
	for r in [[1, 0, 0], [2, 0, 0], [2, 32, 0], [2, 0, 10]]:
		Player.items = int(r[1])
		var m4 := EnemyFloat.make("Moa_A", int(r[0]))
		_w5e_put(m4, db_g, 400, 100)
		m4.stun_timer = int(r[2])
		m4.tick(pr)
		shown.append(m4.udp_shown())
		m4.free()
	Player.items = items
	check(shown == [true, false, true, true],
		"w5e_ moa ver 2 unseen without the CROSS until hit (Moa_update.gml:1-10) (got %s)" % str(shown))
	# ver 3 (:66-98), room 1024: born right of centre -> hspd -20; turns when
	# 5/8 of the half room (320 px) left of centre: centre x <= 192, then +1 on
	# odd g.counter0 frames until +20.
	var m5 := EnemyFloat.make("Moa_A", 3)
	_w5e_put(m5, db_g, 700, 100)
	var g0 := GameObj.gcounter0
	var turn := []
	for i in 600:
		GameObj.gcounter0 = i & 255
		m5.tick(pr)
		if turn.is_empty() and m5.counter == 1:
			turn.append(m5.xl + 8 <= 192 and m5.xl + 8 >= 188)
		elif turn.size() == 1 and m5.counter == 0:
			turn.append(m5.hspd)
	GameObj.gcounter0 = g0
	check(turn == [true, 20],
		"w5e_ moa ver 3 sweeps and turns at 5/8 of the half room (Moa_update.gml:66-98) (got %s)" % str(turn))
	m5.free()
	pr.free()


## M6. RockGeru ver 2: RockGeru_update.gml:77-91, RockGeru_init2.gml:168-196.
func _w5e_rockgeru() -> void:
	var g := _w5e_floor(20)
	var p := _w5e_pc(600, 128)
	# the wall strip = spawn xl + ("_Clms" hex << 3): the nine shipped rows
	var walls: Array = []
	for x in [320, 576, 768, 144, 496, 784, 176, 368, 656]:
		var r := EnemyRockGeru.make(2)
		r.solid_w = 128
		r.place_px(x, 136)
		walls.append(r.wall_xr - r.wall_xl)
		r.free()
	check(walls == [96, 64, 96, 80, 208, 112, 80, 112, 112],
		"w5e_ rockgeru ver 2 wall widths from _Clms (TownB_000/001/002 rows) (got %s)" % str(walls))
	# state 0 on camera: _x = max(viewXL, Wall_XL) + irandom(_W), _W =
	# min(viewXR, Wall_XR) - that; pc.hspd < 128 adds 8, >= 128 takes 8; clamp to
	# the strip; the CENTRE goes there, so xl = _x - 8. Exactly two engine draws
	# (:83, :90); timer = (irandom(255) & 31) + 36.
	var ok := true
	var draws := true
	var seen := {}
	for sd in 60:
		for hs in [0, 24, 232]:
			var r := EnemyRockGeru.make(2)
			_w5e_put(r, g, 576, 136)
			_w5e_view(1024, 300)                # view 300..780: whole strip 576..640
			p.hspd = hs
			GmEngineRng.set_seed(500 + sd)
			r._fsm(p)
			var after := GmEngineRng.irandom(255)
			GmEngineRng.set_seed(500 + sd)
			var d1 := GmEngineRng.irandom(64)
			var d2 := GmEngineRng.irandom(255)
			draws = draws and after == GmEngineRng.irandom(255)
			var want := clampi(576 + d1 + (0 if hs == 0 else (8 if hs < 128 else -8)), 576, 640) - 8
			ok = ok and r.xl == want and r.timer == (d2 & 31) + 36 and r.counter == 1 and r.yt == 136
			seen[r.xl] = true
			r.free()
	p.hspd = 0
	check(ok and draws and seen.size() > 20,
		"w5e_ rockgeru ver 2 pops up inside its strip with two engine draws (RockGeru_update.gml:77-91) (%s %s, %d spots)" % [ok, draws, seen.size()])
	# strip off camera (Wall_XL + 8, Wall_W - 16 outside the view): no move, no
	# draw, timer stays 0, the cycle still steps (:78-81, :93)
	_w5e_view(1024, 0)                          # view 0..480
	var r2 := EnemyRockGeru.make(2)
	_w5e_put(r2, g, 576, 136)
	GmEngineRng.set_seed(77)
	r2._fsm(p)
	var a := GmEngineRng.irandom(255)
	GmEngineRng.set_seed(77)
	check(r2.xl == 576 and r2.timer == 0 and r2.counter == 1 and a == GmEngineRng.irandom(255),
		"w5e_ rockgeru ver 2 off camera: no draw, no move, counter steps (RockGeru_update.gml:78-93) (got %d %d %d)" % [r2.xl, r2.timer, r2.counter])
	r2.free()
	p.free()


## GOB_body_collide_pc_body_1a.gml:5: BodyHB, GO_can_collide_this_frame (slot
## parity on g.counter1), !stun_timer, ocsH2, !(pc.ocs & 4), NORMAL.
func _w5i_touch() -> void:
	var g := _w5e_floor(20)
	GmView.xl = 0
	var o := GameObj.new()
	o.xl = 200
	o.yt = 100
	o.update_idx = 2
	var p := _w5e_pc(200, 100)
	var me := Rect2(200, 100, 16, 16)
	var got := []
	for r in [[1, 0, 0], [2, 0, 0], [1, 20, 0], [1, 0, 205], [1, 0, 215]]:
		GameObj.gcounter1 = r[0]
		o.stun_timer = r[1]
		GmView.xl = r[2]            # 205: Link's centre 208 still in view; 215: not
		got.append(o.touches_pc(p, me))
	GmView.xl = 0
	o.stun_timer = 0
	GameObj.gcounter1 = 1
	o.dstate = GameObj.DState.EXPLODE
	got.append(o.touches_pc(p, me))
	check(got == [true, false, false, true, false, false],
		"w5i_ touch: slot frame, not stunned, Link in view, alive (got %s)" % str(got))
	o.free()
	p.free()
	# the same through an enemy's own update: Goriya on top of Link, both frames
	var hits := []
	for stun in [20, 0]:
		var w := _w5e_mk_walker("goriya", 1)
		_w5e_put(w, g, 200, 128)
		w.update_idx = 2
		w.stun_timer = stun
		var q := _w5e_pc(200, 128)
		Player.hp = 100
		for f in [1, 2]:
			GameObj.gcounter1 = f
			w.tick(q)
		hits.append(Player.hp < 100)
		w.free()
		q.free()
	Player.hp = 1000
	check(hits == [false, true], "w5i_ a stunned Goriya does not hurt, a free one does (got %s)" % str(hits))


class W5iParent:
	extends Node2D
	var shots: Array = []
	func gm_depth_z(depth: int) -> int:
		return depth
	func spawn_enemy_shot(kind: String, _x: int, _y: int, _d: int, _by: Object = null) -> Variant:
		shots.append(kind)
		return null


## Moa ver 2 with no CROSS: seen while stunned (Moa_update.gml:1-5) and as a
## corpse (state_EXPLODE_step.gml:58-65), gone again in between. Ver 3 swaps
## depth 275 <-> -275 as each turn ends (Moa_update.gml:84-92).
func _w5i_moa() -> void:
	var g := _w5e_floor(31)
	var items := Player.items
	Player.items = 0
	var pr := _w5e_pc(900, 60)
	var m := EnemyFloat.make("Moa_A", 2)
	_w5e_put(m, g, 400, 100)
	m.stun_timer = 10
	m.tick(pr)
	var seq := [m.udp_shown()]
	for i in 12:
		m.tick(pr)
	seq.append(m.udp_shown())
	m.dstate = GameObj.DState.EXPLODE
	m.death_timer = 37                    # state_EXPLODE_step.gml:4, EXPLODE_DUR
	m.tick(pr)
	seq.append(m.udp_shown())
	m.free()
	Player.items = items
	check(seq == [true, false, true], "w5i_ moa ver 2: seen stunned, gone, seen as a corpse (got %s)" % str(seq))
	var par := W5iParent.new()
	var m3 := EnemyFloat.make("Moa_A", 3)
	par.add_child(m3)
	_w5e_put(m3, g, 700, 100)
	m3.z_index = 275
	var zs := [275]
	var g0 := GameObj.gcounter0
	for i in 1300:                           # there and back is about 1070 frames
		GameObj.gcounter0 = i
		m3.tick(pr)
		if m3.z_index != zs.back():
			zs.append(m3.z_index)
	GameObj.gcounter0 = g0
	check(zs.slice(0, 3) == [275, -275, 275], "w5i_ moa ver 3 goes in front and behind by turns (got %s)" % str(zs))
	par.free()
	pr.free()


## IronKnuckle_update.gml:272-293 patrol and :201-219 the attack window.
func _w5i_knuckle() -> void:
	var g := _w5e_floor(20)
	var p := _w5e_pc(200, 400)               # another floor: nobody in band
	var k := EnemyWalker.make("IrKnA", 1)
	_w5e_put(k, g, 300, 128)
	k.facing = 1
	k.counter = 0
	k.timer = 0
	var leg := []
	for t in [0, 1, 0, 0]:                    # timer expired / running / expired twice
		k.timer = t
		k._brain_irkn(p, 0, 1)
		leg.append([k.hspd, k.facing, k.counter, k.timer])
	check(leg == [[8, 1, 1, 80], [0, 1, 1, 1], [0, -1, 2, 80], [248, -1, 3, 80]],
		"w5i_ knuckle patrol: walk, stand, turn, walk back, 80 frames each (got %s)" % str(leg))
	# in range: every 64th duel frame, or a token at once; not off screen (ocs & 4)
	p.xl = 280
	p.yt = 128
	p.ogr = 0
	var fire := []
	for r in [[62, 0, 0, 1], [63, 0, 0, 1], [10, 1, 0, 1], [63, 0, 4, 1], [63, 0, 0, 0]]:
		k.behavior = 0
		k.timer = 0
		k.counter = r[0]
		k.attack_tokens = r[1]
		k._brain_irkn(p, r[2], r[3])
		fire.append([k.behavior != 0, k.counter, k.attack_tokens])
	check(fire == [[false, 63, 0], [true, 64, 0], [true, 10, 0], [false, 63, 0], [true, 32, 0]],
		"w5i_ knuckle attacks on counter & 63 == 0 or a token; byte & 15 == 0 -> 32 (got %s)" % str(fire))
	k.free()
	p.free()


## Wizard_update.gml:12: the spell leaves only with the whole body on screen.
func _w5i_wizard() -> void:
	var g := _w5e_floor(20)
	var shots := []
	for vx in [0, 296]:
		var par := W5iParent.new()
		var w := EnemyCaster.make(EnemyCaster.Kind.WIZARD, _db().get("Wizard01", {}), 1)
		par.add_child(w)
		_w5e_put(w, g, 290, 128)
		w.proj_kind = "x"
		w.counter = 177
		GmView.xl = vx
		var p := _w5e_pc(400, 128)
		w._tick_wizard(p)
		shots.append(par.shots.size())
		par.free()
		p.free()
	GmView.xl = 0
	check(shots == [1, 0], "w5i_ wizard casts only while fully in view (got %s)" % str(shots))


## Snaraa_update.gml: hidden until Link stands in front, 48 frames of shaking, then
## 4..48 / 16 px a frame along the row, braking, into the opposite wall.
func _w5j_snakes() -> void:
	_w5e_view(480)
	var g := _w5e_floor(20)
	for r in 20:                              # walls: columns 0..9 and 50..59
		for cl in range(0, 10):
			g[r * 128 + cl] = 1
			g[r * 128 + cl + 50] = 1
	var s := EnemySnaraa.make(_db()["Snaraa"], 1)
	s.set_combat("Snaraa", 1)
	_w5e_put(s, g, 80, 128)
	# x 88: path column 11 -> the wall face at column 50, 8 px short of it
	check(s.facing == 1 and s.path_dir == 1 and s.path_dist == 400 - 8 - 88
			and s.rc_b == Vector2i(49, 17) and s.timer == 64,
		"w5j_ snake: out of the left wall, 304 px to the right one (got %d %d %s)" % [
		s.facing, s.path_dist, s.rc_b])
	var p := _w5e_pc(200, 128)
	p.stun_timer = 0
	s.update_idx = 0
	GameObj.gcounter1 = 1                     # slot 0's contact frame
	var seen := []
	for i in 63:
		s.tick(p)
	seen.append(s.state)
	s.tick(p)
	seen.append(s.state)
	for i in 48:
		s.tick(p)
	seen.append(s.state)
	check(seen == [EnemySnaraa.St.IDLE, EnemySnaraa.St.AGRO, EnemySnaraa.St.ATK],
		"w5j_ snake: 64 frames, then 48 of shaking, then off (got %s)" % str(seen))
	p.xl = s.xl
	p.iframes_timer = 0
	s.tick(p)
	check(p.iframes_timer > 0, "w5j_ snake: it hurts on the way")
	p.xl = 400
	p.yt = 400
	var top := 0
	var n := 0
	while s.state != EnemySnaraa.St.SETTLE and n < 600:
		s.tick(p)
		top = maxi(top, GameObj.abs8b(s.hspd))
		n += 1
	check(top == 48 and s.xl == (49 << 3) - 8 and s.facing == -1 and s.path_dir == 2 and s.timer == 28,
		"w5j_ snake: 3 px a frame at most, ends in the far wall turned round (got %d, x %d, %d)" % [
		top, s.xl, s.facing])
	p.xl = s.xl
	p.yt = 128
	p.iframes_timer = 0
	s.tick(p)
	check(p.iframes_timer == 0, "w5j_ snake: harmless in the wall")
	p.free()
	s.free()


## GOB_update_2a runs for all three: the sword hurts them (react_sword 255).
func _w5j_flyers() -> void:
	_w5e_view(1024)
	var g := _w5e_floor(20)
	var got := []
	for r in [["Snaraa", EnemySnaraa.make(_db()["Snaraa"], 1)],
			["Boggnipp01", EnemyBoggnipp.make(_db()["Boggnipp01"], 1)],
			["Moa_B", EnemyFieryMoa.make(_db()["Moa_B"], 1)]]:
		var e: GameObj = r[1]
		e.set_combat(r[0], 1)
		_w5e_put(e, g, 200, 100)
		if e is EnemyFieryMoa:
			e.state = EnemyFieryMoa.St.CROSS
		var hp0 := e.cur_hp
		var p := _b1_like_stab(e)
		e.tick(p)
		got.append(e.cur_hp < hp0 or e.dstate != GameObj.DState.NORMAL)
		p.free()
		e.free()
	check(got == [true, true, true], "w5j_ the sword hurts Snaraa, Boggnipp and FieryMoa (got %s)" % str(got))
	# FieryMoa_update.gml:62-80: the entry arms 64, the pump leaves 63 frames of 1 px up
	# while 32 turns to -31, and the crossing starts
	var m := EnemyFieryMoa.make(_db()["Moa_B"], 1)
	m.set_combat("Moa_B", 1)
	_w5e_put(m, g, 200, 300)
	var far := _w5e_pc(700, 400)
	far.hspd = 0
	far.hspd_dir = -1
	m.state = EnemyFieryMoa.St.ENTER
	m.hspd = 32
	m._dir_reset = 1
	m.timer = 1
	var my := m.yt
	GameObj.gcounter1 = 1                     # bobbing up 4/16 px a frame: 17 px in 65
	for i in 65:
		m.tick(far)
	check(m.hspd == 225 and my - m.yt == 63 + 17 and m.state == EnemyFieryMoa.St.CROSS,
		"w5j_ FieryMoa: 32 to -31 and 63 px up in 63 frames, then across (got %d, %d)" % [m.hspd, my - m.yt])
	m.free()
	# Boggnipp: |y - pc.y| <= 32 - 8 + 16 = 40
	var near := []
	for dy in [40, 41]:
		var b := EnemyBoggnipp.make(_db()["Boggnipp01"], 1)
		b.set_combat("Boggnipp01", 1)
		_w5e_put(b, g, 400, 100)
		far.xl = 500
		far.yt = b.yt + 8 - 16 + dy
		b.tick(far)
		near.append(b.state == EnemyBoggnipp.St.CHARGE)
		b.free()
	check(near == [true, false], "w5j_ Boggnipp sees 40 px up or down, not 41 (got %s)" % str(near))
	far.free()


## Link standing left of `e`, stabbing right, the blade on its body.
func _b1_like_stab(e: GameObj) -> Player:
	var p := _w5e_pc(0, 0)
	p.x_scale = 1
	p.behavior = Player.Behavior.STAB_STAND
	p.attack_phase = 2
	var sw: Rect2 = p.sword_box()
	var me := e.body_box()
	p.xl = int(me.get_center().x - sw.get_center().x)
	p.yt = int(me.get_center().y - sw.get_center().y)
	return p


## GOB_update_sword_offsets.gml:6-25; RebonackB_update.gml:21-45.
func _w5j_knight() -> void:
	_w5e_view(1024)
	var g := _w5e_floor(20)
	var k := EnemyWalker.make("IrKnA", 1)
	k.set_combat("IrKnA", 1)
	_w5e_put(k, g, 200, 128)
	var xs := []
	for f in [1, -1]:
		k.facing = f
		for t in [14, 12, 3, 2]:
			k.timer = t
			xs.append(int(k._irkn_blade().position.x) - 200)
	check(xs == [9, 16, 16, 8, -7, -15, -15, -8],
		"w5j_ knuckle blade reach by timer, right then left (got %s)" % str(xs))
	k.behavior = EnemyWalker.BVR_ATKH
	var hi := k._irkn_blade()
	k.behavior = EnemyWalker.BVR_ATKL
	var lo := k._irkn_blade()
	check(hi.position.y == 128 + 9 and lo.position.y == 128 + 25 and lo.size == Vector2(15, 2),
		"w5j_ knuckle blade 15 x 2 at yt+9 high, yt+25 low")
	# the low stab goes under a standing shield (yt + 2..14)
	var p := _w5e_pc(214, 128)
	p.x_scale = -1
	GameInput.held = 0
	k.facing = 1
	k.timer = 10
	p.iframes_timer = 0
	k._irkn_attack(p)
	check(p.iframes_timer > 0, "w5j_ knuckle's low stab hurts a standing Link")
	# IronKnuckle_update.gml:41-44: a clank ends the update, he does not slide
	p.free()
	k.behavior = 0
	k.shield_idx = 2
	k.facing = -1
	k.hspd = 240
	var sh := k.shield_rect()
	p = _b1_like_stab(k)
	p.xl += int(sh.get_center().x - k.body_box().get_center().x)
	p.yt += int(sh.get_center().y - k.body_box().get_center().y)
	var x0 := k.xl
	k.tick(p)
	k.tick(p)
	check(k.xl == x0 and k.hspd_pushback != 0, "w5j_ knuckle stands still while the blade is on his shield")
	p.free()
	k.free()
	# the horse's knight: tokens from counter1 & 64, three stun counts a frame
	var kn := RebonackKnight.make_knight()
	kn.set_combat("Rebonack01B", 1)
	_w5e_put(kn, g, 200, 128)
	p = _w5e_pc(600, 128)
	kn.stun_timer = 40
	GameObj.gcounter1 = 64
	kn.tick(p)
	var tok := kn.attack_tokens
	GameObj.gcounter1 = 128
	kn.tick(p)
	check(kn.stun_timer == 34 and tok == 64 and kn.attack_tokens == 0,
		"w5j_ Rebonack's knight: stun 40 -> 34 in two frames, tokens 64 then 0 (got %d, %d, %d)" % [
		kn.stun_timer, tok, kn.attack_tokens])
	kn.free()
	p.free()


## Who hurts by touch, and with which box.
func _w5j_contact() -> void:
	_w5e_view(1024)
	var g := _w5e_floor(20)
	GameObj.gcounter1 = 1
	# GOB_update_2a.gml:5-8: no contact on a frame the blade clanks
	var t := GameObj.new()
	t.solid = g
	t.solid_w = 128
	t.solid_h = 32
	t.xl = 200
	t.yt = 100
	t.update_idx = 0
	t.react_sword = 0xFF00
	t.set_vitals(24, 2)
	var p := _b1_like_stab(t)
	p.xl += 9
	var over := t.body_box().intersects(p.body_box())
	p.iframes_timer = 0
	t.combat_tail(p)
	var clank := p.iframes_timer
	t.hspd_pushback = 0
	p.attack_phase = 0
	p.behavior = Player.Behavior.IDLE
	t.combat_tail(p)
	check(over and clank == 0 and p.iframes_timer > 0,
		"w5j_ an armoured enemy does not hurt while the sword clanks on it (%s, %d, %d)" % [
		over, clank, p.iframes_timer])
	# GOB_update_2a.gml:1 ocs < 224: not from above the view
	p.iframes_timer = 0
	GmView.yt = 200
	var up := t.touches_pc(p, t.body_box())
	check(not up and t.touches_pc(p, t.body_box(), true), "w5j_ no touch from outside the view, but for direct tests")
	GmView.yt = -22
	# rectInCirc.gml: row 80, centre (8, 8), radius 7: corners do not touch
	t.body_hb_idx = 80
	var c := []
	for d in [12, 13]:                        # corner 4.2 / 5.7 px off the centre line
		c.append(t._box_hit(t.body_box(), Rect2(200 + d, 100 + d, 14, 30)))
	check(c == [true, false], "w5j_ a round trap hits as a circle (got %s)" % str(c))
	# state_EXPLODE_step.gml:9-11
	BossDirector.shake_timer = 30
	t.dstate = GameObj.DState.EXPLODE
	t.death_timer = 1
	t.death_tick()
	check(BossDirector.shake_timer == 0, "w5j_ a dead enemy ends the shake")
	t.free()
	p.free()
	# boxes: Gooma's lower half (row 16), Blaze 7 x 4 (row 3), size rows 86 / 48 / 1
	var go := BossGooma.new()
	go.set_combat("Gooma01", 1)
	check(go.body_box() == Rect2(go.xl + 4, go.yt + 24, 17, 25), "w5j_ Gooma's box is his lower half")
	go.free()
	var bx := []
	for sz in [1, 2, 3]:
		var b := EnemyBlaze.make({"size": sz}, 6)
		b.set_combat("Blaze01", 6)
		b.update_idx = 0
		_w5e_put(b, g, 200, 100)
		var q := _w5e_pc(196, 90)
		q.iframes_timer = 0
		b.tick(q)
		bx.append([b.body_hb_idx, q.iframes_timer > 0, b.dstate == GameObj.DState.NORMAL])
		q.free()
		b.free()
	check(bx == [[86, false, true], [48, true, true], [1, true, true]],
		"w5j_ flames by size: the small one is only for show (got %s)" % str(bx))
	# Kakusu014_update.gml has no contact call
	var kk := Kakusu.new()
	kk.set_combat("Kakusu014", 1)
	kk.update_idx = 0
	_w5e_put(kk, g, 200, 100)
	var r := _w5e_pc(200, 96)
	r.iframes_timer = 0
	kk._tick_block_switch(r)
	check(r.iframes_timer == 0, "w5j_ the block-switch Kakusu never hurts")
	r.free()
	kk.free()


## The floor enemies follow their scripts line by line.
func _w5k_walkers() -> void:
	_w5e_view(1024)
	GameInput.held = 0
	GameObj.gcounter1 = 1
	var g := _w5e_floor(20)
	for r in 20:                              # a wall: columns 28 and 29
		g[r * 128 + 28] = 1
		g[r * 128 + 29] = 1
	var far := _w5e_pc(600, 40)
	# Bot_update.gml:137-140: in the air it keeps the speed of its last shuffle, 2 px
	var bt := EnemyBot.new()
	bt.set_version(2)
	bt.set_combat("Bot_A", 2)
	_w5e_put(bt, g, 60, 40)
	bt.hspd = 32
	for i in 3:
		bt.tick(far)
	check(bt.xl == 66 and bt.hspd == 32, "w5k_ Bot goes off a ledge at 2 px a frame (got %d, %d)" % [bt.xl, bt.hspd])
	bt.free()
	# Bot_init2.gml:52-96
	var keep := GameObj.area_prefix
	var tn := []
	for a in ["TownA", "PalcG", "EastA"]:
		GameObj.area_prefix = a
		var b := EnemyBot.new()
		b.set_version(1)
		b.drop_class = 1
		b.set_combat("Bot_A", 1)
		tn.append([b.attack_level, b.drop_class, b.max_hp])
		b.free()
	GameObj.area_prefix = keep
	check(tn[0] == [1, 0, 3] and tn[1] == [4, 1, 48] and tn[2][1] == 1,
		"w5k_ Bot ver 1: weak and dropping nothing in town, strong in the Great Palace (got %s)" % str(tn))
	# Grunt_update.gml:18-27: at the wall (sensor x + 14 = 224) it turns and steps back
	var gr := _w5e_mk_walker("MoblB", 1)
	gr.set_combat("MoblB", 1)
	_w5e_put(gr, g, 210, 128)
	gr.facing = 1
	gr.hspd = 16
	gr.tick(far)
	check([gr.xl, gr.hspd, gr.facing] == [209, 240, -1],
		"w5k_ Grunt turns at the wall in the same frame (got %s)" % str([gr.xl, gr.hspd, gr.facing]))
	gr.free()
	# GameObject_create.gml:48-49, IronKnuckle_init2.gml:16
	var cr := []
	for k in ["Octorok01", "IrKnA"]:
		var w := _w5e_mk_walker(k, 1)
		_w5e_put(w, g, 800, 128)
		w.go_create(far)
		cr.append([w.facing, w.hspd])
		w.free()
	check(cr == [[-1, 248], [-1, 8]], "w5k_ walkers start facing Link, the knuckle pacing right (got %s)" % str(cr))
	# IronKnuckle_update.gml:55-70: half off the screen nothing tests him, and the touch
	# bit he had (cs & 16, GO_update_cs_1.gml keeps it) goes on hurting
	var hurt := []
	for vx in [208, 180]:
		_w5e_view(1024, vx)
		var ik := _w5e_mk_walker("IrKnA", 1)
		ik.set_combat("IrKnA", 1)
		_w5e_put(ik, g, 200, 128)
		ik.update_idx = 0
		ik.touching = true
		far.iframes_timer = 0
		ik.tick(far)
		hurt.append(far.iframes_timer > 0)
		ik.free()
	check(hurt == [true, false], "w5k_ knuckle half off the screen keeps his last touch (got %s)" % str(hurt))
	_w5e_view(1024)
	far.iframes_timer = 0
	# RockGeru_update.gml has no GOB_update_2 at all
	var rg := EnemyRockGeru.make(1)
	rg.set_combat("GeruB", 1)
	_w5e_put(rg, g, 300, 100)
	rg.timer = 60
	rg.update_idx = 0
	var pc := _b1_like_stab(rg)
	rg.tick(pc)
	var on := _w5e_pc(300, 100)
	on.iframes_timer = 0
	rg.tick(on)
	check(rg.cur_hp == rg.max_hp and rg.dstate == GameObj.DState.NORMAL and on.iframes_timer == 0,
		"w5k_ Rock Geru can neither be cut nor touched")
	rg.free()
	pc.free()
	on.free()
	# Bago_update.gml:52: updateX without a wall test
	var bg := EnemyBago.make(1)
	bg.set_combat("Bago01", 1)
	_w5e_put(bg, g, 205, 100)
	bg.hspd = 16
	bg.vspd = 193
	bg.timer = 90
	for i in 10:
		bg.tick(far)
	check(bg.xl == 215, "w5k_ Bago flies through a wall at 1 px (got %d)" % bg.xl)
	bg.free()
	# Boggnipp_update.gml:66: a raft going its way halves the distance it turns off at
	var st := []
	for with_raft in [false, true]:
		var host := Node2D.new()
		get_root().add_child(host)
		if with_raft:
			var rf := PlatformRaft.make({})
			host.add_child(rf)
			rf.hspd = 12
		var bo := EnemyBoggnipp.make(_db()["Boggnipp01"], 1)
		bo.set_combat("Boggnipp01", 1)
		_w5e_put(bo, _w5e_floor(20), 340, 60)
		host.add_child(bo)
		bo.impel = 1
		bo.hspd_dir = 1
		bo.hspd = 32
		bo.state = EnemyBoggnipp.St.CHARGE
		var at := _w5e_pc(400, 60)
		at.hspd = 0
		bo.tick(at)
		st.append(bo.state)
		host.free()
		at.free()
	check(st == [EnemyBoggnipp.St.JUMP, EnemyBoggnipp.St.CHARGE],
		"w5k_ Boggnipp comes nearer beside a raft (got %s)" % str(st))
	far.free()


## Bubble_update.gml.
func _w5k_bubble() -> void:
	_w5e_view(1024)
	GameObj.gcounter1 = 1
	var g := _w5e_floor(24)
	var far := _w5e_pc(700, 40)
	# :66-86 under dl_HP[27] = 192: two FAST ones, from (x - 16, y - 16) and (x, y)
	GameObj.go_mgr_room_start()
	var host := Node2D.new()
	get_root().add_child(host)
	var gi := EnemyBubble.make(8, 0x06)       # left and down
	gi.set_combat("BubbA", 8)
	_w5e_put(gi, g, 200, 100)
	GameObj.gm_slot_register(gi, "BubbA")
	host.add_child(gi)
	var spd := [gi.hspd, gi.vspd]
	gi.cur_hp = 192
	gi.tick(far)
	var whole := host.get_child_count() == 1
	gi.cur_hp = 191
	var xp := Player.xp_pending
	gi.tick(far)
	var kids := []
	for k in host.get_children():
		if k != gi:
			kids.append([k.ver, k.xl, k.yt, k.hspd, k.vspd])
	check(spd == [240, 16] and whole and kids == [[2, 198, 102, 224, 32], [2, 214, 118, 224, 223]]
			and gi.dstate == GameObj.DState.NORMAL and gi.is_queued_for_deletion() and Player.xp_pending == xp,
		"w5k_ giant bubble splits below 192 hp, without an explosion (got %s %s)" % [str(spd), str(kids)])
	host.free()
	# :87-124 ver 4: the blade or a beam sends it off Link's way, once per touch
	var sb := EnemyBubble.make(4, 0x0A)
	sb.set_combat("BubbA", 4)
	_w5e_put(sb, g, 200, 100)
	sb.vspd = 0
	far.x_scale = 1
	var tr := []
	for i in 2:
		sb.shot_hit = true
		sb.tick(far)
		tr.append([sb.xl, sb.hspd])
	check(tr == [[200, 16], [201, 16]], "w5k_ a stab turns the ver 4 bubble round (got %s)" % str(tr))
	sb.free()
	# :125-141 off the screen by its centre (GO_update_ocs.gml: x + 8 <= 100), a step back
	_w5e_view(1024, 100)
	var ed := EnemyBubble.make(1, 0x0A)
	ed.set_combat("BubbA", 1)
	_w5e_put(ed, g, 94, 100)
	ed.vspd = 0
	var ex := []
	for i in 2:
		ed.tick(far)
		ex.append([ed.xl, ed.hspd])
	check(ex == [[93, 240], [93, 16]], "w5k_ bubble bounces when its centre leaves the screen (got %s)" % str(ex))
	ed.free()
	_w5e_view(1024)
	# :1-44 asleep it answers to nothing
	var dz := EnemyBubble.make(18, 0x0A)
	dz.set_combat("BubbA", 18)
	check(dz.react_sword == 0 and dz.react_proj == 0 and dz.react_thunder == 0, "w5k_ a sleeping bubble cannot be hit")
	dz.free()
	far.free()


## Ache_update.gml:22-66, Deeler_init2.gml:1-33, Ra_init2.gml:31-47.
func _w5k_ambush() -> void:
	_w5e_view(1024)
	GameObj.gcounter1 = 1
	var g := _w5e_floor(24)
	var pc := _w5e_pc(600, 160)
	var dv := []
	for x in [100, 300, 900]:                 # first page, an inner one, last page
		var a := EnemyAmbush.make(EnemyAmbush.Kind.ACHE, _db()["Ache01"], 1)
		a.set_combat("Ache01", 1)
		_w5e_put(a, g, x, 40)
		a.tick(pc)
		dv.append([a.behavior, a.hspd if a.behavior else 0, a.vspd])
		a.free()
	check(dv == [[1, 8, 63], [0, 0, 0], [1, 248, 63]],
		"w5k_ Ache dives inwards from the end pages of a wide room however far Link is (got %s)" % str(dv))
	var hd := []
	for d in [{}, {"distance": 64}]:
		var e := EnemyAmbush.make(EnemyAmbush.Kind.DEELER, _db()["DeelA"].merged(d, true), 1)
		hd.append(e.hang_dist)
		e.free()
	check(hd == [94, 62], "w5k_ Deeler thread: 96 or the row's _Distance, less 2 (got %s)" % str(hd))
	var ra := []
	for dir in [-1, 1]:
		_w5e_view(1024, 200)
		var r := EnemyAmbush.make(EnemyAmbush.Kind.RA, _db()["Ra__A"], 1)
		_w5e_put(r, g, 300, 60)
		GameObj.pc_unplaced = true
		pc.entry_side = 1 if dir < 0 else 2
		r.ra_init2(pc)
		ra.append([r.xl, GmView.view_at_rm_edge])
		r.free()
	check(ra == [[200 - 24, 1], [200 + GmView.w + 8, 2]],
		"w5k_ Ra waits outside the side Link walks to (got %s)" % str(ra))
	GameObj.pc_unplaced = false
	GmView.view_at_rm_edge = 0
	_w5e_view(1024)
	pc.free()


## Kakusu_init.gml, Kakusu_update.gml and dir_to_pc_1.gml.
func _w5k_kakusu() -> void:
	_w5e_view(1024)
	GameObj.gcounter1 = 1
	var g := _w5e_floor(24)
	var pc := _w5e_pc(600, 160)
	# gravity 3 (VSPD_INC_HGH), capped at 80; it starts idle, drifting at half a pixel
	var k := Kakusu.make("Kakusu010")
	k.set_combat("Kakusu010", 1)
	_w5e_put(k, g, 200, 20)
	k.revealed = true
	k.abilities = Kakusu.WALK
	var vs := []
	for i in 3:
		k.tick(pc)
		vs.append(k.vspd)
	k.vspd = 79
	k.tick(pc)
	check(vs == [3, 6, 9] and k.vspd == 80 and k.hspd == 8, "w5k_ Kakusu falls by 3 a frame up to 80 (got %s, %d)" % [str(vs), k.vspd])
	k.free()
	var cf := []
	for n in ["Kakusu001", "Kakusu005", "Kakusu006", "Kakusu008", "Kakusu010", "Kakusu011"]:
		var c := Kakusu.make(n)
		cf.append([c.hspd_jump, c.vspd_jump, c.jump_chance, c.shot, c.revealed, c.is_idle])
		c.free()
	check(cf == [[32, 158, 128, "", false, true], [48, 144, 64, "flame2v1", false, true],
			[48, 158, 128, "flame1", false, true], [48, 144, 64, "flame2v1", true, true],
			[48, 158, 128, "", false, true], [48, 144, 64, "flame1", false, true]],
		"w5k_ Kakusu jumps, shots and hiding, by number (got %s)" % str(cf))
	# :181-190 Kakusu003: a downthrust from the row's _Distance or higher, nothing else
	var dn := []
	for d in [383, 384]:
		var t := Kakusu.make("Kakusu003")
		t.set_combat("Kakusu003", 1)
		_w5e_put(t, g, 200, 176)
		t.drop_dist = 384
		var p := _w5e_pc(200, 150)
		p.behavior = Player.Behavior.STAB_DOWN
		p.yt = t.yt - 30
		p.drop_y = p.yt - d
		p.ogr = 1
		t.tick(p)
		dn.append([t.dstate == GameObj.DState.NORMAL, t._sword_latch])
		p.free()
		t.free()
	check(dn == [[true, true], [false, true]], "w5k_ Kakusu003 dies to a fall of 384 px, not 383 (got %s)" % str(dn))
	# dir_to_pc_1: made as the room starts, all face left (but for x < 8)
	var dr := []
	for u in [true, false]:
		GameObj.pc_unplaced = u
		var w := _w5e_mk_walker("Octorok01", 1)
		_w5e_put(w, g, 300, 176)
		w.go_create(pc)
		dr.append([w.facing, w.hspd])
		w.free()
	GameObj.pc_unplaced = false
	check(dr == [[-1, 248], [1, 8]], "w5k_ enemies made with the room face left, later ones Link (got %s)" % str(dr))
	pc.free()


## One frame of a Ganon form: g_Step counts g.counter1, then the instance steps.
func _ganon_tick(b: GameObj, pl: Player) -> void:
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
	b.tick(pl)


# ---- poses are fixed at update_EF11 ------------------------------------------

## Put `e` in the test room, tick it `want.size()` times with g.counter1 held at `gc`, and
## compare what `read` finds stored after each. `prep` sets the state it starts from.
func _pose_run(name: String, e: GameObj, at: Vector2i, pc: Player, gc: int, prep: Callable,
		read: Callable, want: Array) -> void:
	if e.has_method("place_px"):              # (the Fenser is made in its place)
		_w5e_put(e, _w5e_floor(26), at.x, at.y)
	e.set("update_idx", 0)                    # its rand() is the byte _w5e_byte(0, ..) set
	prep.call()
	GameObj.gcounter1 = gc
	var got := []
	for i in want.size():
		e.tick(pc)
		got.append(read.call())
	check(got == want, "pose_ %s (got %s)" % [name, str(got)])
	e.free()


## update_EF11.gml:8-24 fixes sprite, xScale and part offsets in the middle of a step: what
## the script changes below that call shows on the next picture, what it changes above it on
## this one. Link stands left of everything, so what looks right turns to him.
func _pose_enemy_checks() -> void:
	print("")
	print("== POSE: sprites and flips as update_EF11 leaves them ==")
	var view_keep := [GmView.xl, GmView.yt, GmView.w, GmView.h, GmView.rm_w,
		GmView.rm_h, GmView.rm_pages_y, GmView.view_y_page_min,
		GmView.view_y_page_max, GmView.view_lock_rm]
	var gc_keep := GameObj.gcounter1
	var gc0_keep := GameObj.gcounter0
	var items_keep := Player.items
	Player.items = 0
	_w5e_view(1024)
	_w5e_byte(0, 0)                           # every rand() reads 0
	var db := _db()
	var pc := _w5e_pc(100, 176)
	_pose_ground(db, pc)
	_pose_small(db, pc)
	_pose_air(db, pc)
	_pose_casters(db, pc)
	_pose_jumpers(db, pc)
	_pose_emplace(db, pc)
	_pose_walkers(db, pc)
	_pose_hidden(db, pc)
	_pose_first_dir(db)
	_pose_killing_step(db)
	pc.free()
	Player.items = items_keep
	GameObj.gcounter1 = gc_keep
	GameObj.gcounter0 = gc0_keep
	GmView.xl = view_keep[0]
	GmView.yt = view_keep[1]
	GmView.w = view_keep[2]
	GmView.h = view_keep[3]
	GmView.rm_w = view_keep[4]
	GmView.rm_h = view_keep[5]
	GmView.rm_pages_y = view_keep[6]
	GmView.view_y_page_min = view_keep[7]
	GmView.view_y_page_max = view_keep[8]
	GmView.view_lock_rm = view_keep[9]
	GmRandom.reset()


func _pose_ground(db: Dictionary, pc: Player) -> void:
	# Lowder_update.gml turns him below GOB_update_2
	var lw := EnemyGround.make(EnemyGround.Kind.LOWDER, db["LowdA"], 1)
	_pose_run("Lowder turns one picture late", lw, Vector2i(200, 192), pc, 0, func():
		lw._faced_once = true
		lw.facing = 1
		lw.hspd = 8, func(): return [lw.facing, lw.udp_flip], [[-1, false], [-1, true]])
	# Wosu_update.gml: counter ^= 1 on the ground, below GOB_update_2; Wosu_udp.gml reads it
	var wo := EnemyGround.make(EnemyGround.Kind.WOSU, db["WosuA"], 1)
	_pose_run("Wosu's step shows one picture late", wo, Vector2i(200, 192), pc, 0, func():
		wo._faced_once = true
		wo.hspd = 16, func():
			wo.yt = 100                       # in the air the count stays
			return [wo.counter, wo.udp_tex == wo._tex_b], [[1, false], [1, true]])
	# Wheep_udp.gml sets facing_dir after GO_udp_1 took it
	var wh := EnemyGround.make(EnemyGround.Kind.WHEEP, db["Wheep"], 1)
	_pose_run("Wheep's flip is the last frame's facing", wh, Vector2i(200, 100), pc, 8, func():
		wh._faced_once = true
		wh.facing = -1, func(): return [wh.facing, wh.udp_flip], [[1, true], [1, false]])
	# Megmat_update.gml ends with GOB_update_2: the jump of this frame is seen on it
	var mm := EnemyGround.make(EnemyGround.Kind.MEGMAT, db["MegmA"], 1)
	_pose_run("Megmat's jump shows at once", mm, Vector2i(200, 192), pc, 0, func():
		mm._faced_once = true
		mm.facing = 1
		mm.cs = 4, func(): return [mm.udp_flip, mm.udp_tex == mm._tex_b], [[true, true]])
	# Stallakk_update.gml: update_EF11 heads the script, ATTACK0 ends below it
	var sk := EnemyGround.make(EnemyGround.Kind.STALLAKK, db["Stallakk"], 1)
	_pose_run("Stallakk's blade comes out one picture late", sk, Vector2i(200, 176), pc, 0, func():
		sk._faced_once = true
		sk.facing = 1
		sk.sub_state = 3
		sk.timer = 1, func(): return [sk.sub_state, sk.udp_tex == sk._tex_top_b, sk.udp_flip],
		[[4, false, false], [4, true, true]])


func _pose_small(db: Dictionary, pc: Player) -> void:
	# Bot_update.gml: is_idle flips on the script's last lines; Bot_udp.gml squishes the idle one
	var bt := EnemyBot.new()
	_pose_run("Bot's pose changes one picture late", bt, Vector2i(200, 192), pc, 0, func():
		bt.is_idle = true
		bt.counter = 0
		bt.timer = 1, func(): return [bt.is_idle, bt.udp_squish, bt.udp_ball],
		[[false, true, false], [false, false, true]])
	# Bago_update.gml ends with GOB_update_2
	var bg := EnemyBago.make(1)
	_pose_run("Bago's turn as it lands shows at once", bg, Vector2i(200, 192), pc, 8, func():
		bg.facing = 1
		bg.vspd = 0
		bg.cs = 4, func(): return [bg.udp_flip, bg.udp_tex == bg._tex_b], [[true, true]])
	# Blooby_update.gml: the cooldown states follow update_EF11, Blooby_udp.gml greys CD1
	var bm := EnemyBumper.make(1, {"extras": []}, 1024, 256)
	_pose_run("Bumper greys one picture late", bm, Vector2i(200, 100), pc, 3, func():
		bm.sub_state = EnemyBumper.Sub.CD0
		bm.timer = 1, func(): return [bm.sub_state == EnemyBumper.Sub.CD1, bm.udp_grey],
		[[true, false], [true, true]])
	# Boggnipp_update.gml: facing_dir = its way, below GOB_update_2
	var bp := EnemyBoggnipp.make(db["Boggnipp01"], 1)
	_pose_run("Boggnipp turns one picture late", bp, Vector2i(400, 100), pc, 0, func():
		bp.facing = 1
		bp.impel = -1
		bp.hspd_dir = -1, func(): return [bp.facing, bp.udp_flip], [[-1, false], [-1, true]])
	# RockGeru_update.gml:9 turns above update_EF11
	var rg := EnemyRockGeru.make(1)
	_pose_run("RockGeru's turn shows at once", rg, Vector2i(200, 176), pc, 0, func():
		rg.facing = 1, func(): return rg.udp_flip, [true])
	# Snaraa_update.gml: its states come first, GOB_update_2 last (Snaraa_update_4.gml)
	var sn := EnemySnaraa.make(db["Snaraa"], 1)
	_pose_run("Snaraa springs at once", sn, Vector2i(200, 100), pc, 0, func():
		sn.state = EnemySnaraa.St.AGRO
		sn.timer = 1, func(): return [sn.state == EnemySnaraa.St.ATK, sn.udp_pose], [[true, 1]])


	# Balshot_update.gml ends with update_EF11; Balshot_udp.gml: open below 2, shut from there
	# to (cooldown >> 2) * 3 = 45, open above; xScale = its facing
	var bs := EnemyBalshot.make({"dir": -1, "extras": ["_Cooldown3F"]})
	bs.proj_kind = ""
	bs.facing = -1
	_pose_run("Balshot shuts its eye at 44, facing left", bs, Vector2i(200, 100), pc, 0, func():
		bs.shoot_timer = 47, func(): return [bs.shoot_timer, bs.udp_open, bs.facing],
		[[46, true, -1], [45, true, -1], [44, false, -1]])
	# Blaze_udp.gml: xScale by g.counter1 & 4; ver 6 size 1 runs update_EF11 alone (:160)
	for gc in [0, 4]:
		var bz := EnemyBlaze.make(db["Blaze01"].merged({"size": 1}, true), 6)
		_pose_run("Blaze ver 6 mirrored by g.counter1 & 4 (%d)" % gc, bz, Vector2i(200, 100), pc, gc,
			func(): pass, func(): return [bz.udp_shown(), bz.udp_flip], [[true, gc == 0]])


func _pose_air(db: Dictionary, pc: Player) -> void:
	# Fenser_update.gml:2 update_EF11, :107 it turns when g.counter1 is 0
	var fe := EnemyFenser.make(200, 100, _w5e_floor(26), 128, 32)
	_pose_run("Fenser turns one picture late", fe, Vector2i(200, 100), pc, 0, func():
		fe.counter = EnemyFenser.BOUNCE_MAX
		fe.rise_done = 1
		fe.facing = 1, func(): return [fe.facing, fe.udp_flip], [[-1, false], [-1, true]])
	# Giru_update.gml: its turn and its step come above update_EF11
	var gi := EnemyFloat.make("GiruA", 1)
	_pose_run("Giru turns at once", gi, Vector2i(200, 60), pc, 0, func():
		gi._faced_once = true
		gi.facing = 1
		gi.counter = 63, func(): return [gi.counter, gi.udp_flip], [[64, true]])
	# Deeler_udp.gml: 9 px down its thread three links 3 apart from targetY_up + 1, half a gap
	# lower on even frames; on its feet once it moves, mirrored by g.counter1 & 8
	var de := EnemyAmbush.make(EnemyAmbush.Kind.DEELER, db["DeelA"], 1)
	_pose_run("Deeler's thread", de, Vector2i(200, 57), pc, 8, func():
		de.idle_y = 50
		de.counter = 1, func(): return [de.yt, de.udp_flip, de.udp_vflip, de.udp_web],
		[[59, true, false, [52, 55, 58]]])
	# Moa_update.gml:54-64: the turn of its speed is below update_EF11
	var mo := EnemyFloat.make("Moa_A", 1)
	_pose_run("Moa's halves follow the speed one picture late", mo, Vector2i(200, 60), pc, 0, func():
		mo._hspd_dir = 1
		mo._impel_dir = 1
		mo.hspd = 8
		mo.counter = 1, func(): return [mo.hspd, mo.udp_hspd], [[7, 8], [6, 7]])
	# Mau_update.gml, ver 2: it crosses over to stay in front of Link, below GOB_update_2
	var ma := EnemyFloat.make("Mau_A", 2)
	_pose_run("Mau ver 2 crosses over, then turns", ma, Vector2i(200, 60), pc, 0, func():
		ma.facing = pc.x_scale
		ma.counter = 32, func(): return [ma.facing == -pc.x_scale, ma.udp_flip == (pc.x_scale > 0)],
		[[true, false], [true, true]])
	# FieryMoa_update.gml:69-80
	var fm := EnemyFieryMoa.make(db["Moa_B"], 1)
	_pose_run("FieryMoa's halves follow the speed one picture late", fm, Vector2i(200, 60), pc, 0,
		func():
			fm.state = EnemyFieryMoa.St.TURN
			fm.timer = 9
			fm.hspd = 20
			fm._dir_reset = 1, func(): return [fm.hspd, fm.udp_hspd], [[19, 20], [18, 19]])
	# Boon_update.gml: facing = byte_dir(hspd) above GOB_update_2, dir_to_pc below it
	var bn := EnemyAmbush.make(EnemyAmbush.Kind.BOON, db["Boon01"], 1)
	_pose_run("Boon looks where it flies, not at Link", bn, Vector2i(200, 100), pc, 1, func():
		bn.counter = 1
		bn.behavior = 3                       # right
		bn.timer = 9
		bn.hspd = 32, func(): return [bn.facing, bn.udp_flip], [[-1, false], [-1, false]])
	# Ache_update.gml ends with GOB_update_2: the dive opens its wings at once
	var ac := EnemyAmbush.make(EnemyAmbush.Kind.ACHE, db["Ache01"], 1)
	_pose_run("Ache at rest hangs upside down, diving it does not", ac, Vector2i(200, 60), pc, 8, func():
		ac.idle_y = 50
		ac.behavior = 1
		ac.vspd = 64, func(): return [ac.udp_vflip, ac.udp_tex == ac._tex_b], [[false, true]])
	# Bubble_update.gml:130-146: it bounces off the view's edge below GOB_update_2
	var bu := EnemyBubble.make(1, 0)
	_pose_run("Bubble turns one picture late", bu, Vector2i(GmView.w - 8, 100), pc, 0, func():
		bu.hspd = 16
		bu.facing = 1, func(): return [bu.facing, bu.udp_flip], [[-1, false], [-1, true]])


func _pose_casters(db: Dictionary, pc: Player) -> void:
	# Guma_update.gml, Doomknocker_update.gml: facing on the last lines
	var gu := EnemyCaster.make(EnemyCaster.Kind.GUMA, db["GumaA"], 1)
	_pose_run("Guma turns one picture late", gu, Vector2i(200, 176), pc, 16, func():
		gu.facing = 1
		gu.counter = 1, func(): return [gu.facing, gu.udp_flip], [[-1, false], [-1, true]])
	var dk := EnemyCaster.make(EnemyCaster.Kind.DOOMKNOCKER, db["DoomA"], 1)
	_pose_run("Doomknocker turns one picture late", dk, Vector2i(200, 176), pc, 1, func():
		dk.facing = 1
		dk.counter = 1, func(): return [dk.facing, dk.udp_flip], [[-1, false], [-1, true]])
	# Wizard_udp.gml: spr_Wizard2 from $C0 up, where only odd counts run update_EF11
	var wz := EnemyCaster.make(EnemyCaster.Kind.WIZARD, db["WizaA"], 1)
	_pose_run("Wizard fades in on odd counts", wz, Vector2i(200, 176), pc, 1, func():
		wz.counter = 195, func(): return [wz.counter, wz.udp_shown(), wz.udp_tex == wz._tex_b],
		[[194, false, false], [193, true, true], [192, false, true], [191, true, false]])
	# Mago_update.gml: from 191 down to 160 only the even counts run update_EF11
	var mg := EnemyCaster.make(EnemyCaster.Kind.MAGO, db["MagoA"], 1)
	_pose_run("Mago fades out on even counts and is gone below 160", mg, Vector2i(200, 176), pc, 1, func():
		mg.counter = 164, func(): return [mg.counter, mg.udp_shown()],
		[[163, false], [162, true], [161, false], [160, true], [159, false], [158, false]])


func _pose_jumpers(db: Dictionary, pc: Player) -> void:
	# Tektite_update.gml:7 update_EF11, :38 facing, :66-73 the body box its pose goes by
	var tk := EnemyJumper.make(EnemyJumper.Kind.TEKTITE, db["TektA"], 1)
	_pose_run("Tektite turns and squats one picture late", tk, Vector2i(200, 192), pc, 1, func():
		tk.facing = 1
		tk.vspd = 0
		tk.counter = 20
		tk.body_hb_idx = 2, func(): return [tk.facing, tk.udp_flip, tk.body_hb_idx, tk.udp_tex == tk._tex_a],
		[[-1, false, 10, true], [-1, true, 10, false]])
	# Fokka_update.gml: facing below the first line's update_EF11
	var fk := EnemyJumper.make(EnemyJumper.Kind.FOKKA, db["FokkA"], 1)
	_pose_run("Fokka turns one picture late", fk, Vector2i(200, 176), pc, 1, func():
		fk.facing = 1, func(): return [fk.facing, fk.udp_flip], [[-1, false], [-1, true]])
	# Fokkeru_update.gml: facing and counter above GOB_update_2
	var fu := EnemyJumper.make(EnemyJumper.Kind.FOKKERU, db["FokuA"], 1)
	_pose_run("Fokkeru turns at once", fu, Vector2i(200, 100), pc, 1, func():
		fu.facing = 1
		fu.counter = 15, func(): return [fu.counter, fu.udp_flip, fu.udp_tex == fu._tex_b],
		[[16, true, true]])
	# Stalfos_update.gml: the stab begins on the last lines; Stalfos_udp.gml body = behavior
	var st := EnemyJumper.make(EnemyJumper.Kind.STALFOS, db["StalA"], 1)
	_pose_run("Stalfos raises its sword one picture late", st, Vector2i(120, 176), pc, 1, func():
		st._chain_setup = true
		st.counter = 1
		st.dropped = true
		st.timer = 1
		_w5e_byte(0, 1), func(): return [st.behavior, st.udp_tex == st._body[1]],
		[[1, false], [1, true]])
	_w5e_byte(0, 0)


func _pose_emplace(db: Dictionary, pc: Player) -> void:
	# Atta_udp.gml: DUR_COOLDOWN $C0 - 4 .. + $20; the count is above GOB_update_2
	var at := EnemyEmplace.make(EnemyEmplace.Kind.ATTA, db["Atta01"], 1)
	_pose_run("Atta opens at 188", at, Vector2i(200, 100), pc, 1, func():
		at.counter = 186, func(): return [at.counter, at.udp_tex == at._atta_tex.atk],
		[[187, false], [188, true]])
	# Bagin_udp.gml: yScale -1 once vspd has no $80
	var bg := EnemyEmplace.make(EnemyEmplace.Kind.BAGIN, db["Bagin01"], 1)
	_pose_run("Bagin turns over at the top of its leap", bg, Vector2i(200, 100), pc, 0, func():
		bg.sub_state = 1
		bg.y_dive = 200
		bg.vspd = 254, func(): return [bg.vspd, bg.udp_vflip], [[255, false], [0, true]])
	# Leever_update.gml:53: it takes its new place and side below GOB_update_2
	var lv := EnemyEmplace.make(EnemyEmplace.Kind.LEEVER, db["LeevA"], 1)
	_pose_run("Leever turns one picture late", lv, Vector2i(120, 220), pc, 0, func():
		lv.facing = 1
		_w5e_byte(0, 160), func(): return [lv.facing, lv.udp_flip],
		[[-1, false], [-1, true]])
	_w5e_byte(0, 0)
	# Zora_update.gml: facing on !(g.counter1 & $3F), below GOB_update_2
	var zo := EnemyEmplace.make(EnemyEmplace.Kind.ZORA, db["ZoraA"], 1)
	_pose_run("Zora turns one picture late", zo, Vector2i(200, 176), pc, 64, func():
		zo.facing = 1, func(): return [zo.facing, zo.udp_flip], [[-1, false], [-1, true]])
	# Aruroda_update.gml:39-46: the eye opens on the last lines ((~rand & $FC) == 0)
	var ar := EnemyEmplace.make(EnemyEmplace.Kind.ARURODA, db["Aruroda01"], 1)
	_pose_run("Aruroda's eye opens one picture late", ar, Vector2i(200, 176), pc, 1, func():
		_w5e_byte(0, 255), func(): return [ar.tmr_eye_open, ar.udp_head == ar._aru_tex.head2],
		[[32, false], [32, true]])
	_w5e_byte(0, 0)
	# Geldarm_udp.gml: mirrored by g.counter1 & $10, never by its facing
	var gd := EnemyEmplace.make(EnemyEmplace.Kind.GELDARM, db["GeldA"], 1)
	_pose_run("Geldarm's gap is that of its step", gd, Vector2i(200, 100), pc, 16, func():
		gd.min_y = 100
		gd.max_y = 164
		gd.scrunch_dir = 1
		gd.timer = 1, func(): return [gd.udp_gap == gd.max_y - gd.yt, gd.udp_flip, gd.udp_sway],
		[[true, false, 0]])
	# Gellzem_update.gml: the revive count runs below update_EF11
	var gz := EnemyEmplace.make(EnemyEmplace.Kind.GELLZEM, db["GlzmA"], 1)
	_pose_run("a Gellzem eye opens one picture late", gz, Vector2i(200, 60), pc, 0, func():
		gz.eye_revive[0] = 1, func(): return [gz.eye_revive[0], gz.udp_eyes[0] == gz._eye_shut],
		[[0, true], [0, false]])
	# Gellzem_udp.gml with 3 eyes, 8 frames each: at stun 15 eye 2 (from 16) is gone, eye 1
	# (8..15) still flashes shut until 12 and is open below it
	var g2 := EnemyEmplace.make(EnemyEmplace.Kind.GELLZEM, db["GlzmA"], 1)
	_pose_run("a dying Gellzem's eyes go one by one", g2, Vector2i(200, 60), pc, 0, func():
		g2.stun_timer = 13, func(): return [g2.stun_timer, g2.udp_eyes[2] == null,
			g2.udp_eyes[1] == g2._eye_shut, g2.udp_eye_lit[1]],
		[[12, true, true, true], [11, true, false, false]])


func _pose_walkers(db: Dictionary, pc: Player) -> void:
	# GOB_udp_1.gml(8): dl_sprites[1] = the open mouth while g.counter1 & 8 (Octorok_init2.gml:7-8)
	for gc in [0, 8]:
		var oc := EnemyWalker.make("Octorok01", 1)
		_pose_run("Octorok ver 1 turns at once, mouth by g.counter1 & 8 (%d)" % gc, oc,
			Vector2i(200, 192), pc, gc, func(): oc.facing = 1,
			func(): return [oc.udp_parts[0][0] == oc._tex_b, oc.udp_parts[0][1]], [[gc == 8, true]])
	# Octorok_update.gml: ver 2 looks round at counter << 1 == $80, below GOB_update_2
	var o2 := EnemyWalker.make("Octorok01", 2)
	_pose_run("Octorok ver 2 turns one picture late", o2, Vector2i(200, 192), pc, 0, func():
		o2.facing = 1
		o2.timer = 9
		o2.counter = 63, func(): return [o2.facing, o2.udp_parts[0][1]], [[-1, false], [-1, true]])
	# Enemy_update_1.gml:22, Geru_update.gml, IronKnuckle_update.gml: all below update_EF11
	var them := {"Goriya": EnemyWalker.make_thrower(db["GoriA"], 1, "goriya"),
		"Daira": EnemyWalker.make_thrower(db["DairA"], 1, "daira"),
		"Moblin": EnemyWalker.make("MoblA", 1), "Geru": EnemyWalker.make("GeruA", 1),
		"Iron Knuckle": EnemyWalker.make("IrKnA", 1)}
	for n in them:
		var w: EnemyWalker = them[n]
		_pose_run("%s turns one picture late" % n, w, Vector2i(200, 176), pc, 1, func():
			w.facing = 1
			w.timer = 9, func(): return [w.facing, w.udp_parts[-1][1]], [[-1, false], [-1, true]])
	# Moblin_udp.gml case 3: the high draw, spear halves at 12 and -8 with yoff -8; the stab
	# starts on the last lines of Enemy_update_1.gml (timer 24, 23 as it is first drawn)
	var mb := EnemyWalker.make("MoblA", 1)
	_pose_run("Moblin draws its spear one picture late", mb, Vector2i(200, 176), pc, 1, func():
		mb.facing = -1, func(): return [mb.behavior, mb.udp_parts.size(),
			mb.udp_parts[0][2]], [[3, 1, Vector2.ZERO], [3, 3, Vector2(-12, -8)]])
	# Grunt_udp.gml: spears at 8 / -12, poking at 20 / 12; the legs by & 8
	for gc in [0, 24]:
		var gr := EnemyWalker.make("MoblB", 1)
		_pose_run("Grunt's spear at g.counter1 %d" % gc, gr, Vector2i(200, 176), pc, gc, func():
			gr.facing = 1, func(): return [gr.behavior, gr.udp_parts[0][2].x, gr.udp_parts[1][2].x,
				gr.udp_parts[2][0] == gr._legs[1]], [[4, 20.0, 12.0, true] if gc else [3, 8.0, -12.0, false]])
	# Daira_udp.gml:22-67: raised = upside down at -16 + 3, swung = upright at 16
	var da := EnemyWalker.make_thrower(db["DairA"], 1, "daira")
	da.facing = 1
	var seen := []
	for b in [1, 2, 3]:
		da.behavior = b
		da.udp()
		seen.append([da.udp_parts[0][1], da.udp_parts[0][2], da.udp_parts[0][3]])
	da.free()
	check(seen == [[true, Vector2(-13, -8), true], [false, Vector2(16, -7), false],
		[false, Vector2(9, 9), false]], "pose_ Daira's arm (got %s)" % str(seen))


class KillHost extends Node2D:
	var shots: Array = []
	var made: Array = []
	var player: Player = null
	var row: Dictionary = {}
	func spawn_enemy_shot(pk: String, x: int, y: int, dir: int, _owner: Node = null):
		shots.append([pk, x, y, dir])
		return null
	func _make_regular_enemy(_nm: String, ver: int, _x: int, _y: int) -> GameObj:
		var e := EnemyEmplace.make(EnemyEmplace.Kind.BAGIN, row, ver)
		made.append(e)
		return e


## GameObject_create.gml:47-49: facing_dir = dir_to_pc_1(id), hspd = ($08 * facing_dir) & $FF,
## and in a room's own rows Link still stands at 0, so all of them look left.
func _pose_first_dir(db: Dictionary) -> void:
	var g := _w5e_floor(26)
	var pc := _w5e_pc(600, 176)
	GameObj.gcounter1 = 1
	# Ra_init2.gml:33-44 stops only one that Link walks in upon by a side
	var ra := []
	for side in [0, 2]:
		_w5e_view(1024)
		GameObj.pc_unplaced = true
		pc.entry_side = side
		var r := EnemyAmbush.make(EnemyAmbush.Kind.RA, db["Ra__A"], 1)
		_w5e_put(r, g, 300, 60)
		r.take_create_dir(pc)
		r.ra_init2(pc)
		ra.append(r.hspd)
		if side == 0:
			for i in 4:                       # Ra_update.gml moves it at that: half a pixel
				r.tick(pc)
			ra.append(r.xl)
		r.free()
	check(ra == [248, 298, 0], "pose_ Ra in view drifts left until it leaves (got %s)" % str(ra))
	pc.entry_side = 0
	GmView.view_at_rm_edge = 0
	_w5e_view(1024)
	# Guma_update.gml: the Bolo goes by facing_dir, which only `!(g.counter1 & $F)` turns
	var host := KillHost.new()
	var gu := EnemyCaster.make(EnemyCaster.Kind.GUMA, db["GumaA"], 1)
	host.add_child(gu)
	_w5e_put(gu, g, 200, 176)
	GameObj.pc_unplaced = false
	gu.take_create_dir(pc)
	pc.xl = 40                                # Link has gone past it since
	gu.counter = 1
	gu.timer = 2
	gu.tick(pc)
	pc.xl = 600
	check(host.shots.size() == 1 and host.shots[0][3] == 1,
		"pose_ Guma's first throw goes where it was made to look (got %s)" % str(host.shots))
	host.free()
	# Zora_init2.gml, Aruroda_init2.gml: frwd_bkwd = facing_dir; Enemy_update_2.gml takes it as
	# it is on counter 1: 1 -> $08 * 1, -1 (falsy) -> (($10 * -1) & $FF) ^ $FF
	var pace := []
	for k in [EnemyEmplace.Kind.ZORA, EnemyEmplace.Kind.ARURODA]:
		for un in [true, false]:
			GameObj.pc_unplaced = un
			var z := EnemyEmplace.make(k, db["ZoraA" if k == EnemyEmplace.Kind.ZORA else "Aruroda01"], 1)
			_w5e_put(z, g, 200, 176)
			z.set("update_idx", 0)
			z.take_create_dir(pc)
			z.tick(pc)
			pace.append([z.facing, z.hspd])
			z.free()
	check(pace == [[-1, 0x0F], [1, 0x08], [-1, 0x0F], [1, 0x08]],
		"pose_ Zora and Aruroda start by the side Link is on (got %s)" % str(pace))
	GameObj.pc_unplaced = false
	pc.free()


## damage_gob.gml only sets state and timer: the script that asked goes on to its end, with
## hspd_pushback 0 and `timer` 37. Link stabs from the left, one hit from the death.
func _pose_kill(host: KillHost, e: GameObj, nm: String, ver: int, y: int, pc: Player) -> void:
	host.add_child(e)
	e.set_combat(nm, ver)
	_w5e_put(e, _w5e_floor(26), 122, y)
	e.update_idx = 0
	e.cur_hp = 1
	e.facing = -1
	pc.behavior = Player.Behavior.STAB_STAND if y < 192 else Player.Behavior.STAB_CROUCH


func _pose_killing_step(db: Dictionary) -> void:
	var pc := _w5e_pc(100, 176)
	pc.x_scale = 1
	GameObj.gcounter1 = 1
	var host := KillHost.new()
	host.player = pc
	host.row = db["Bagin01"]
	# Lowder_update.gml: facing Link it steps at twice $F8; `!timer` fails, so no new aim
	var lw := EnemyGround.make(EnemyGround.Kind.LOWDER, db["LowdA"], 1)
	_pose_kill(host, lw, "LowdA", 1, 192, pc)
	lw._faced_once = true
	lw.hspd = 248
	lw.tick(pc)
	check([lw.dstate, lw.xl, lw.timer] == [GameObj.DState.EXPLODE, 121, 37],
		"pose_ a killed Lowder still takes its step (got %d, %d, %d)" % [lw.dstate, lw.xl, lw.timer])
	# Enemy_update_1.gml: the orange Moblin in view and idle starts its attack all the same,
	# timer = $18, and that is the explosion's too: 23 on the next step, the body gone
	var mb := EnemyWalker.make("MoblA", 1)
	_pose_kill(host, mb, "MoblA", 1, 176, pc)
	mb.tick(pc)
	var mob := [mb.dstate, mb.behavior, mb.udp_shown()]
	mb.tick(pc)
	mob.append_array([mb.death_timer, mb.udp_shown()])
	check(mob == [GameObj.DState.EXPLODE, 3, true, 23, false],
		"pose_ a killed Moblin's attack shortens its explosion (got %s)" % str(mob))
	# Leever_update.gml:10: any hit leaves stun_timer, and that ends the script
	var lv := EnemyEmplace.make(EnemyEmplace.Kind.LEEVER, db["LeevA"], 1)
	_pose_kill(host, lv, "LeevA", 1, 192, pc)
	lv.sub_state = 2
	lv.timer = 9
	lv.hspd_dir = -1
	lv.hspd = 240
	lv.tick(pc)
	check([lv.dstate, lv.xl] == [GameObj.DState.EXPLODE, 122],
		"pose_ a killed Leever stops at once (got %d, %d)" % [lv.dstate, lv.xl])
	# Stallakk_update.gml:50: it moves and falls, then `state != state_NORMAL` ends it
	var st := EnemyGround.make(EnemyGround.Kind.STALLAKK, db["Stallakk"], 1)
	_pose_kill(host, st, "Stallakk", 1, 176, pc)
	st._faced_once = true
	st.sub_state = 1
	st.hspd = 240
	st.tick(pc)
	check([st.dstate, st.xl, st.sub_state] == [GameObj.DState.EXPLODE, 121, 1],
		"pose_ a killed Stallakk moves but plans nothing (got %d, %d, %d)" % [st.dstate, st.xl, st.sub_state])
	# Wosu_update.gml, end: ver 2 leaves Flame1 at x - 4, yt, where the step took it. Thunder
	# (update_spell_effects.gml) kills outside the script
	host.shots.clear()
	var fl := []
	for thunder in [false, true]:
		var wo := EnemyGround.make(EnemyGround.Kind.WOSU, db["WosuA"], 2)
		_pose_kill(host, wo, "WosuA", 2, 176, pc)
		wo._faced_once = true
		wo.hspd = 240
		if thunder:
			wo.react_thunder = 1
			wo.apply_thunder()
		wo.tick(pc)
		fl.append([wo.dstate, wo.xl])
		if not thunder:
			fl.append(host.shots == [["flame1", wo.xl + 8 - 4, wo.yt, -1]])
	check(fl == [[GameObj.DState.EXPLODE, 121], true, [GameObj.DState.EXPLODE, 122]] and host.shots.size() == 1,
		"pose_ the red Wosu leaves its flame where it ends (got %s, %s)" % [str(fl), str(host.shots)])
	# Bagin_update_1.gml: the next one waits `timer` + $FF, 37 by then; none after Thunder
	var bt := []
	for thunder in [false, true]:
		var bg := EnemyEmplace.make(EnemyEmplace.Kind.BAGIN, db["Bagin01"], 1)
		_pose_kill(host, bg, "Bagin01", 1, 176, pc)
		if thunder:
			bg.react_thunder = 1
			bg.apply_thunder()
		bg.tick(pc)
		bt.append(bg.dstate)
	bt.append(host.made.size())
	bt.append(host.made[0].timer if host.made.size() else -1)
	check(bt == [GameObj.DState.EXPLODE, GameObj.DState.EXPLODE, 1, 292],
		"pose_ a stabbed Bagin comes again after 292 frames (got %s)" % str(bt))
	for e in host.made:
		e.free()
	_pose_kill_all(host, db, pc)
	host.free()
	pc.free()


## Every script that runs on past the hit, killed from both sides: it ends as a corpse that
## harms nobody, and goes in the time its `timer` gives it.
func _pose_kill_all(host: KillHost, db: Dictionary, pc: Player) -> void:
	var W := EnemyWalker
	var all := {
		"Ache01": func(v): return EnemyAmbush.make(EnemyAmbush.Kind.ACHE, db["Ache01"], v),
		"DeelA": func(v): return EnemyAmbush.make(EnemyAmbush.Kind.DEELER, db["DeelA"], v),
		"Boon01": func(v): return EnemyAmbush.make(EnemyAmbush.Kind.BOON, db["Boon01"], v),
		"Ra__A": func(v): return EnemyAmbush.make(EnemyAmbush.Kind.RA, db["Ra__A"], v),
		"Boggnipp01": func(v): return EnemyBoggnipp.make(db["Boggnipp01"], v),
		"Bot_A": func(_v): return EnemyBot.new(),
		"GumaA": func(v): return EnemyCaster.make(EnemyCaster.Kind.GUMA, db["GumaA"], v),
		"DoomA": func(v): return EnemyCaster.make(EnemyCaster.Kind.DOOMKNOCKER, db["DoomA"], v),
		"MagoA": func(v): return EnemyCaster.make(EnemyCaster.Kind.MAGO, db["MagoA"], v),
		"Atta01": func(v): return EnemyEmplace.make(EnemyEmplace.Kind.ATTA, db["Atta01"], v),
		"ZoraA": func(v): return EnemyEmplace.make(EnemyEmplace.Kind.ZORA, db["ZoraA"], v),
		"Aruroda01": func(v): return EnemyEmplace.make(EnemyEmplace.Kind.ARURODA, db["Aruroda01"], v),
		"Moa_B": func(v): return EnemyFieryMoa.make(db["Moa_B"], v),
		"Moa_A": func(v): return EnemyFloat.make("Moa_A", v),
		"MobyA": func(v): return EnemyFloat.make("MobyA", v),
		"Mau01": func(v): return EnemyFloat.make("Mau01", v),
		"MegmA": func(v): return EnemyGround.make(EnemyGround.Kind.MEGMAT, db["MegmA"], v),
		"LowdA": func(v): return EnemyGround.make(EnemyGround.Kind.LOWDER, db["LowdA"], v),
		"Wheep": func(v): return EnemyGround.make(EnemyGround.Kind.WHEEP, db["Wheep"], v),
		"TektA": func(v): return EnemyJumper.make(EnemyJumper.Kind.TEKTITE, db["TektA"], v),
		"StalA": func(v): return EnemyJumper.make(EnemyJumper.Kind.STALFOS, db["StalA"], v),
		"FokkA": func(v): return EnemyJumper.make(EnemyJumper.Kind.FOKKA, db["FokkA"], v),
		"FokuA": func(v): return EnemyJumper.make(EnemyJumper.Kind.FOKKERU, db["FokuA"], v),
		"Snaraa": func(v): return EnemySnaraa.make(db["Snaraa"], v),
		"Octorok01": func(v): return W.make("Octorok01", v),
		"MoblA": func(v): return W.make("MoblA", v),
		"MoblB": func(v): return W.make("MoblB", v),
		"GeruA": func(v): return W.make("GeruA", v),
		"IrKnA": func(v): return W.make("IrKnA", v),
	}
	var alive := []
	var bad := []
	pc.iframes_timer = 0
	for nm in all:
		for side in [-1, 1]:
			var e: GameObj = all[nm].call(1)
			host.add_child(e)
			e.set_combat(nm, 1)
			e.react_sword = 15                # the blade alone matters here
			_w5e_put(e, _w5e_floor(26), 200, 192 if GameObj.gm_dims(e).y <= 16 else 176)
			e.update_idx = 0
			e.cur_hp = 1
			for v in ["counter", "tmr_eye_open"]:
				if nm in ["MagoA", "Aruroda01"] and v in e:
					e.set(v, 200)
			if "shield_idx" in e:
				e.shield_idx = 0
			pc.x_scale = -side
			var n := 0
			while e.dstate == GameObj.DState.NORMAL and n < 40:
				# the middle of the blade on the middle of the body
				var mid := e.body_box().get_center()
				pc.xl = int(mid.x) - 8 + 15 * side
				pc.yt = int(mid.y) - 9
				pc.behavior = Player.Behavior.STAB_STAND
				GameObj.gcounter1 = n + 1
				e.tick(pc)
				n += 1
			if e.dstate == GameObj.DState.NORMAL:
				alive.append(nm)
				continue
			var left := int(e.get("timer")) if e.get("timer") != null else 37
			var steps := 0
			while e.dstate == GameObj.DState.EXPLODE and steps < 300:
				e.tick(pc)
				steps += 1
			if e.touching or steps != left:
				bad.append([nm, side, e.touching, steps, left])
	check(alive.is_empty() and bad.is_empty(),
		"pose_ all of them die to the end of their script (alive %s, bad %s)" % [str(alive), str(bad)])


## can_draw_self: off as a step begins (g_Step_A2.gml:7), on in the udp script.
func _pose_hidden(db: Dictionary, pc: Player) -> void:
	var lw := EnemyGround.make(EnemyGround.Kind.LOWDER, db["LowdA"], 1)
	var seq := [lw.udp_shown()]
	_w5e_put(lw, _w5e_floor(26), 200, 192)
	lw.tick(pc)
	seq.append(lw.udp_shown())
	lw.xl = 900                               # GOB_update_2.gml: outside ocsHV1 no update_EF11
	lw.tick(pc)
	seq.append(lw.udp_shown())
	lw.free()
	check(seq == [false, true, false], "pose_ nothing before update_EF11, nor off screen (got %s)" % str(seq))
	# BossBot_update.gml:7-17: no update_EF11 until Link comes near
	var bb := EnemyBossBot.make(db["BoBoA"], 1)
	_pose_run("BossBot hides until Link is near", bb, Vector2i(400, 160), pc, 0, func(): pass,
		func(): return bb.udp_shown(), [false, false])
	# Geldarm_update.gml: tall and off screen it stops above update_EF11
	var gd := EnemyEmplace.make(EnemyEmplace.Kind.GELDARM, db["GeldA"], 1)
	_pose_run("Geldarm off screen", gd, Vector2i(900, 100), pc, 0, func(): gd.scrunch_dir = 0,
		func(): return gd.udp_shown(), [false])
	# Tyell_update.gml: disguised it runs no update_EF11, flying it does
	var ty := EnemyTyell.make(1)
	ty._setup_done = true
	_pose_run("Tyell shows once it flies", ty, Vector2i(200, 100), pc, 0, func():
		ty.state = EnemyTyell.St.IDLE, func():
			var seen := ty.udp_shown()
			ty.state = EnemyTyell.St.ATK1
			ty.timer = 9
			return seen, [false, true])
	# state_EXPLODE_step.gml:58-65: a corpse runs update_EF11 on, so its pose still moves, and
	# `timer` is the death's: 36 on the first step after 37, seen down to 24
	var oc := EnemyWalker.make("Octorok01", 1)
	_w5e_put(oc, _w5e_floor(26), 200, 192)
	oc.tick(pc)
	oc.dstate = GameObj.DState.EXPLODE
	oc.death_timer = 37
	var corpse := []
	for gc in [0, 8]:
		GameObj.gcounter1 = gc
		oc.tick(pc)
		corpse.append([oc.death_timer, oc.udp_parts[0][0] == oc._tex_b, oc.udp_shown()])
	for i in 11:
		oc.tick(pc)
	corpse.append([oc.death_timer, oc.udp_shown()])
	oc.tick(pc)
	corpse.append([oc.death_timer, oc.udp_shown()])
	oc.free()
	check(corpse == [[36, false, true], [35, true, true], [24, true], [23, false]],
		"pose_ a corpse goes on moving until 24 (got %s)" % str(corpse))
	# The same for a Kakusu. Kakusu_udp.gml: idle it is squashed (1) while !(g.counter1 & 4)
	var kk := Kakusu.make("Kakusu002")
	_w5e_put(kk, _w5e_floor(26), 200, 192)
	kk.is_idle = true
	kk.dstate = GameObj.DState.EXPLODE
	kk.death_timer = 37
	corpse = []
	for gc in [0, 4]:
		GameObj.gcounter1 = gc
		kk.drawn_at = Vector2.INF
		kk.tick(pc)
		corpse.append([kk.udp_seen, kk.udp_pose, kk.drawn_at])
	kk.free()
	check(corpse == [[true, 1, Vector2(200, 192)], [true, 0, Vector2(200, 192)]],
		"pose_ an exploding Kakusu goes on moving (got %s)" % str(corpse))
	# The horse's knight: Boss_update_end.gml:1 strobe, then state_EXPLODE_step.gml:52-53, both
	# with update_EF11. RebonackB_udp.gml:3-4 stops him, so Fokka_udp.gml shows him standing
	var kn := RebonackKnight.make_knight()
	_w5e_put(kn, _w5e_floor(26), 200, 176)
	kn.hspd = 16
	kn.cur_hp = 0
	var dying := []
	for i in 2:
		kn.tick(pc)
		dying.append([kn._boss_dying > 0, kn.can_draw, kn.hspd, kn.udp_parts[-1][0] == kn._tex_b])
	kn._boss_dying = 0
	kn.tick(pc)                               # the change to state_EXPLODE
	kn._boss_explo = GameObj.BOSS_FLASH_CUE + 1
	kn.tick(pc)
	dying.append([kn._boss_explo, kn.can_draw])
	kn.tick(pc)                               # :52 timer < BOSS_DEATH_FLASH_CUE: gone
	dying.append([kn._boss_explo, kn.can_draw])
	kn.free()
	check(dying == [[true, true, 0, true], [true, true, 0, true], [104, true], [103, false]],
		"pose_ the dying knight is drawn until the flash (got %s)" % str(dying))


## A room for what reads the exit Link came in by, and for a shot's place.
class DoorHost extends ShotHost:
	var _exit_enter := {"num": 128, "spawn_x": 60}
	func _exit_clm(e: Dictionary, key: String, _page: int) -> int:
		return int(e[key])


## The rows of object `oname` in scene `key` of data/spawns.json.
func _spawn_rows(key: String, oname: String) -> Array:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json"))
	return d.tiles.get(key, {}).get("spawns", []).filter(func(r): return str(r.obj) == oname)


## A room with a quest clock, shots that stay, and the enemies a boss throws.
class ArenaHost extends Node2D:
	var quest_timer_state := 1
	var made: Array = []
	var bgr := {"BGR2": ShaderMaterial.new()}
	func spawn_enemy_shot(pk: String, x: int, y: int, dir: int, _owner: Node = null):
		var pr := Projectile.make(pk, x, y, dir, 512)
		pr.z_index = RenderLayers.HOSTILE_PROJ
		made.append(pr)
		add_child(pr)
		return pr
	func _make_regular_enemy(oname: String, ver: int, x: int, y: int, _row := {}):
		assert(oname == "Bot_A")
		var e := EnemyBot.new()
		e.set_version(ver)
		e.place_px(x, y)
		made.append(e)
		return e
	func _bgr_material(pal: String) -> Material:
		return bgr.get(pal)


## Bug sweep, wave 2: C030, C032-C037 in the enemies and bosses. Wave 3: C066-C072, C095
## and the palette and tiles of the drip source.
func _bs2_enemyboss_checks() -> void:
	print("== BS2: enemies and bosses against the GML ==")
	var view_keep := [GmView.xl, GmView.yt, GmView.w, GmView.h, GmView.rm_w,
		GmView.rm_h, GmView.rm_pages_y, GmView.view_y_page_min,
		GmView.view_y_page_max, GmView.view_lock_rm]
	var keep := [GameObj.gcounter1, Player.items, Player.hp, Player.spells_active,
		GameInput.held, GameInput.attack_pressed, SaveGame.quest_num]
	Player.items = 0
	Player.spells_active = 0
	_w5e_view(1024)
	_w5e_byte(0, 0)
	_bs2_barba()
	_bs2_places()
	_bs2_latched_pad()
	_bs2_tyell()
	_bs2_cucco_enemies()
	_bs2_cucco_ganons()
	_bs3_ganon3()
	_bs3_horse_puffs()
	_bs3_drip_source()
	_bs3_boss_middles()
	_bs4_small()
	GameObj.gcounter1 = keep[0]
	Player.items = keep[1]
	Player.hp = keep[2]
	Player.spells_active = keep[3]
	GameInput.held = keep[4]
	GameInput.attack_pressed = keep[5]
	SaveGame.quest_num = keep[6]
	GmView.xl = view_keep[0]
	GmView.yt = view_keep[1]
	GmView.w = view_keep[2]
	GmView.h = view_keep[3]
	GmView.rm_w = view_keep[4]
	GmView.rm_h = view_keep[5]
	GmView.rm_pages_y = view_keep[6]
	GmView.view_y_page_min = view_keep[7]
	GmView.view_y_page_max = view_keep[8]
	GmView.view_lock_rm = view_keep[9]
	GmRandom.reset()


## C030, the bouncing breath. Barba_update.gml:104-111, 149-150: column 9 / 8 / 7 = (21, 6)
## (20, 6) (19, 7), hspd ^ 255 when it faces left (`!(-1)` is true), vspd ^ 255, both << 2:
## (21 ^ 255) << 2 & 255 = 168, 20 -> 172, 19 -> 176; 6 -> 228, 7 -> 224.
func _bs2_barba() -> void:
	var ba := BossBarba.new()
	ba.setup_pits(PackedInt32Array(), 80, 60)
	ba.pits = [Vector2i(88, 24), Vector2i(188, 24), Vector2i(288, 24)] as Array[Vector2i]
	ba.pit_x = 300
	ba.pit_idx = 2
	ba.y = 152
	ba.facing = -1
	ba.timer = 64
	GameObj.gcounter1 = 1
	var pc := _w5e_pc(60, 176)
	var s := ba.fire_attack1(pc)
	check(s != null and [s.hspd, s.vspd] in [[168, 228], [172, 228], [176, 224]],
		"bs2_ C030 Barba's bouncing breath goes left with him (got %s)" % str([s.hspd, s.vspd] if s != null else null))
	if s != null:
		s.free()
	pc.free()
	ba.free()


## C032, C033, C035: where things are measured from.
func _bs2_places() -> void:
	# Ganon1_update_battle_2a.gml:4: the box is the one of Ganon1_update.gml:355-356, taken
	# before the push: body 200..264 x 400..536 falling, Link's box (185 + 1, 14 wide) is off
	# it after the push and was in it before (195 + 1 .. 210). Attack level 9 = 112.
	var g1 := BossGanon1.new()
	g1.place_px(200, 400)
	g1.director.arena_x = 256
	g1.director.arena_xl = 16
	g1.director.arena_xr = 496
	g1.director.arena_w = 480
	g1.vspd = 48
	g1._y_prev = 0
	var pc := _w5e_pc(185, 500)
	Player.hp = 256
	g1._battle_2a(pc, Vector2i(185, 500))
	var clear := 256 - Player.hp
	g1._battle_2a(pc, Vector2i(195, 500))
	check(clear == 0 and 256 - Player.hp == 112,
		"bs2_ C032 the Moai hurts by the box from before the push (got %d, %d)" % [clear, 256 - Player.hp])
	g1.free()

	# RebonackA_update.gml:130-135 + GOC1_create.gml:44: arena_x 256, arena_xl 16 -> DIST1 =
	# 256 - 24 = 232, going right _XC = 256 - 232 = 24; top-left (24 - 4, DOOR_Y - 32). No gate:
	# Proj_YT = (rm_row0 + 13) << 3 = (64 - 32 + 13) << 3 = 360.
	SaveGame.quest_num = 2
	var host := ShotHost.new()
	var rb := BossRebonack.new()
	host.add_child(rb)
	rb.solid_h = 64
	rb.director.arena_x = 256
	rb.director.arena_xl = 16
	rb.director.arena_xr = 496
	rb.director.arena_w = 480
	rb.xl = 200
	rb.target_side = 1
	rb.proj_token = true
	rb.hspd = 40
	rb._charge_step(pc)
	check(host.shots == [["flame2v1", 20, 360, 1]],
		"bs2_ C033 Rebonack's flame starts at (_XC - 4, Proj_YT) = (20, 360) (got %s)" % str(host.shots))
	host.free()

	# Wosu_init2.gml:6-8: sign_(x < _Spawn_x * 8 + 8) = 488. Link stands left of both.
	var door := DoorHost.new()
	var got := []
	for x in [472, 480]:                      # centres 480, 488
		var w := EnemyGround.make(EnemyGround.Kind.WOSU, _db()["WosuA"], 1)
		door.add_child(w)
		_w5e_put(w, _w5e_floor(31), x, 100)
		pc.xl = 40
		w.tick(pc)
		got.append([w.facing, w.hspd])
	check(got == [[1, 16], [-1, 240]],
		"bs2_ C035 Wosu looks to the door Link came in by (got %s)" % str(got))
	door.free()
	pc.free()


## C034. Input.dHeld / hHeld are written in Link's own step (PC_update_1.gml:343-346, 502-505):
## while he cannot act the pad does not count. ShieldHB_IDX_LOW 1, HGH 2.
func _bs2_latched_pad() -> void:
	var pc := _w5e_pc(100, 176)
	pc.live = true
	GameInput.attack_pressed = true
	_w5e_byte(0, 1)                           # rand() & 1, & 3: they do react
	var ger := EnemyWalker.make("GeruA", 2)
	var irk := EnemyWalker.make("IrKnA", 1)
	var fok := EnemyJumper.make(EnemyJumper.Kind.FOKKA, _db()["FokkA"], 1)
	irk.update_idx = 0
	pc.ogr = 0
	irk.yt = pc.yt                            # the same row: he goes by the pad
	_w5e_put(fok, _w5e_floor(26), 160, 176)
	var got := []
	for row in [[GameInput.D, false], [0, true]]:
		GameInput.held = row[0]
		pc._in_down = row[1]
		ger._geru_attack(pc, 1)
		irk._irkn_shield(pc)
		fok.tick(pc)
		got.append([ger.shield_idx, irk.shield_idx, fok.shield_idx])
	check(got == [[2, 2, 2], [1, 1, 1]],
		"bs2_ C034 shields follow the DOWN that Link took, not the pad (Geru_update.gml:75, IronKnuckle_update_ShieldHB_idx.gml:17, Fokka_update.gml:88) (got %s)" % str(got))
	# Enemy_update_1.gml:135-143: hHeld and pc.hspd 24 -> (24 >> 1) = 12, else the wave 4 -> 2
	GameInput.held = GameInput.R
	pc.hspd = 24
	pc.cs = 0
	pc._in_h = 0
	var wave := ger._dance_hspd(pc, 4)
	pc._in_h = GameInput.R
	check([wave, ger._dance_hspd(pc, 4)] == [2, 12],
		"bs2_ C034 the dance follows Input.hHeld (got %s)" % str([wave, ger._dance_hspd(pc, 4)]))
	# ShadowBoss_update.gml, in the air: down_held = Input.dHeld
	var sl := BossShadowLonk.new()
	sl._ground_y = 400
	sl.yt = 100
	GameInput.held = GameInput.D
	pc._in_down = false
	sl._land_and_pose(pc)
	var off := sl.down_held
	pc._in_down = true
	sl._land_and_pose(pc)
	check([off, sl.down_held] == [0, 1], "bs2_ C034 Shadow Link ducks by Input.dHeld (got %s)" % str([off, sl.down_held]))
	for n in [sl, ger, irk, fok, pc]:
		n.free()
	GameInput.held = 0
	GameInput.attack_pressed = false
	_w5e_byte(0, 0)


## C036. Tyell_update.gml:115, 131: `!((target - pos) * sign8b(speed))`, true at 0 and below.
func _bs2_tyell() -> void:
	var pc := _w5e_pc(160, 200)
	var got := []
	for link_x in [140, 80]:                  # ahead of the brick (100, going right) / behind it
		var t := EnemyTyell.make(2)
		_w5e_put(t, _w5e_floor(31), 100, 100)
		t.state = EnemyTyell.St.ATK1
		t.hspd = 16
		pc.xl = link_x
		t._tick_atk1(pc)
		got.append([t.state == EnemyTyell.St.ATK2, t.xl])
		t.free()
	check(got == [[false, 101], [true, 80]],
		"bs2_ C036 Tyell turns once past Link, set to his x (:117) (got %s)" % str(got))
	# Up and down: target = pc.y - 8; pc.yt 200 -> 216 - 8 = 208. Going down from 100 (centre
	# 108) it flies on, from 210 (218) it turns at Link: hspd +-, no step.
	got = []
	pc.xl = 160
	for y in [100, 210]:
		var t := EnemyTyell.make(1)
		_w5e_put(t, _w5e_floor(31), 100, y)
		t.state = EnemyTyell.St.ATK1
		t.atk_level = 0
		t.vspd = 16
		t._tick_atk1(pc)
		got.append([t.state == EnemyTyell.St.ATK2, t.yt, t.vspd])
		t.free()
	check(got == [[false, 101, 16], [true, 210, 0]],
		"bs2_ C036 and the same up and down (got %s)" % str(got))
	pc.free()


## C037. PC_update_1a.gml:13-17: a cucco is 16 high: pc.hh 16, pc.y = yt + 8, pc.yb = yt + 16.
## Every pair: a place that only the 32 px man reaches, then one that the cucco reaches.
func _bs2_cucco_enemies() -> void:
	var db := _db()
	var air := _w5e_floor(32)
	var pc := _w5e_pc(100, 100)
	pc.is_cucco = true
	pc.ogr = 0
	# Blaze_update.gml:14: ember 4x4 at (108, y) - 2 against pc.yt 100, hh 16
	var bz := EnemyBlaze.make(db["Blaze01"], 1)
	var got := []
	for y in [120, 114]:
		bz._kids = [{"t": 9, "x": 108, "y": y}]
		bz._tick_kids(pc)
		got.append(bz._kids.size())
	bz.free()
	check(got == [1, 0], "bs2_ C037 Blaze's ember under a cucco burns on (got %s)" % str(got))
	# Stallakk_update.gml:47: hINh(yt, hh, pc.yt - 4, pc.hh + 8): yt < 120
	got = []
	for y in [126, 112]:
		var sk := EnemyGround.make(EnemyGround.Kind.STALLAKK, db["Stallakk"], 1)
		_w5e_put(sk, air, 160, y)
		sk.facing = -1
		sk._faced_once = true
		sk.tick(pc)
		got.append(sk.sub_state)
		sk.free()
	check(got == [1, 3], "bs2_ C037 Stallakk strikes at a cucco within hh 16 + 8 (got %s)" % str(got))
	# Snaraa_update.gml:11: inRange(y, pc.yt, pc.yt + pc.hh) = 100..116
	var sn := EnemySnaraa.make(db["Snaraa"], 1)
	sn.facing = -1
	got = []
	for y in [112, 104]:                      # centres 120, 112
		_w5e_put(sn, air, 160, y)
		got.append(sn._sees(pc))
	sn.free()
	check(got == [false, true], "bs2_ C037 Snaraa sees a cucco within its 16 px (got %s)" % str(got))
	# Magnot_update.gml:17: vspd = 32 * sign_(pc.y - y): pc.y 108 against its centre 112
	var mg := EnemyEmplace.make(EnemyEmplace.Kind.MAGNOT, db["MagnA"], 2)
	_w5e_put(mg, air, 160, 104)
	mg.auto_return = true
	mg.idle_timer = 0
	mg._trig_set = true
	mg._tick_magnot(pc)
	check(mg.vspd == 224, "bs2_ C037 Magnot goes for a cucco's middle (got %d)" % mg.vspd)
	mg.free()
	# BossBot_update.gml:14: |y - pc.y| - (hh_ + pc.hh_) < 24 gives 8 px more reach. His hh_ 16:
	# y - 108 - 24 = 30 / 22 for y 162 / 154; 50 px away he starts only with the 56
	got = []
	for y in [146, 138]:
		var bb := EnemyBossBot.make(db["BoBoA"], 1)
		_w5e_put(bb, air, 108 + 50 - (bb.ww >> 1), y + 16 - (bb.hh >> 1))
		bb.cs = 0
		bb._tick_live(pc)
		got.append(bb.behavior)
		bb.free()
	check(got == [false, true], "bs2_ C037 the big Bot's reach above a cucco (got %s)" % str(got))
	# enemy_spawn_1.gml:19: yt = pc.yt + pc.hh - 34 = 82
	var host := SpawnHost.new()
	var sp := Spawner.new()
	var w: GameObj = sp.enemy_spawn_1(host, pc, "WosuA", 16)
	check(w != null and w.yt == 82, "bs2_ C037 a spawned Wosu starts at the cucco's height (got %s)" % str(w.yt if w != null else null))
	if w != null:
		w.free()
	sp.free()
	host.free()
	# update_view_og.gml:6: pc.y - 120 = 508 - 120 in a room high enough
	GmView.room_start(512, 1024, 0)
	pc.yt = 500
	var mo := EnemyFloat.make("MoaA", 1)
	check(mo._view_yt_og(pc) == 388, "bs2_ C037 g.view_yt_og from a cucco's middle (got %d)" % mo._view_yt_og(pc))
	mo.free()
	pc.free()
	_w5e_view(1024)


func _bs2_cucco_ganons() -> void:
	Player.spells_active = 8
	var pc := _w5e_pc(300, 100)
	pc.update_form()
	check(pc.is_cucco and pc.hh() == 16, "bs2_ setup: a cucco")
	# Ganon1_init1.gml:18-21 with the cucco's points: (3, 4), 13 - 3 = 10, 16 - 4 = 12
	var g1 := BossGanon1.new()
	g1._take_pc_box(pc)
	check(g1.pc_box == Rect2i(3, 4, 10, 12), "bs2_ C037 Ganon 1's box of a cucco (got %s)" % str(g1.pc_box))
	# Ganon1_update.gml:383-387: from above, _y = yt - pc.hh_ + 2, so his feet are 2 px in
	g1.place_px(200, 400)
	g1.pc_x_min = 16
	g1.pc_x_max = 496
	g1._x_prev = 232
	g1._y_prev = 468
	pc.xl = 224
	pc.yt = 390                               # box 394..406; the frame before 384..396
	g1._pc_prev_cx = 232
	g1._pc_prev_cy = 388
	g1._pc_push_tail(pc)
	check(pc.yt + 16 == 402, "bs2_ C037 a cucco stands on Ganon 1 (feet at %d)" % (pc.yt + 16))
	g1.free()
	# Ganon2_update_1.gml:9: min(x, xl - (csRgt1X - x)) = 296 - 5 = 291 -> xl 283
	var g2 := BossGanon2.new()
	g2.place_px(296, 80)
	pc.solid = _w5e_floor(32)
	pc.solid_w = 128
	pc.solid_h = 32
	pc.xl = 290
	pc.yt = 100
	g2._pc_clamp(pc)
	check(pc.xl == 283, "bs2_ C037 Ganon 2 stops a cucco 5 px from its middle (xl %d)" % pc.xl)
	g2.free()
	# Ganon3_update.gml:290: set_xy(x, GROUND_Y - hh_): on the ground
	var g3 := BossGanon3.new()
	g3.ground_y_gm = 200
	g3.timer = 0
	pc.ogr = 0
	g3._ss_fanfare_pre1(pc)
	check(pc.yt == 184, "bs2_ C037 the cucco stands on the ground for the fanfare (yt %d)" % pc.yt)
	# Ganon3_update_battle.gml:632: inRange(y, GROUND_Y - ww_ - pc.hh_, GROUND_Y - ww_ - 1), ww_ 24:
	# 176 - 16 = 160 .. 175 for a man, 168 .. 175 for a cucco. y = yt + 16.
	var got := []
	for form in [0, 8]:
		Player.spells_active = form
		pc.update_form()
		var ok := []
		for y in [159, 160, 167, 168, 175, 176]:
			g3.arena_x = 256
			g3.arena_w = 480
			g3.arena_xl = 16
			g3.arena_xr = 496
			g3.xl = 496 - 48
			g3.yt = y - 16
			g3.hspd = 0
			g3.vspd = 0
			g3.hspd_dir_g = 1
			g3.timer = 0
			g3.stun_movement = 0
			g3.battle_state = BossGanon3.BS.A4_POSITION1
			g3._bs_attack4_position(pc)
			if g3.battle_state == BossGanon3.BS.A4_JUMP_DELAY:
				ok.append(y)
		got.append(ok)
	check(got == [[160, 167, 168, 175], [168, 175]],
		"bs2_ C037 Ganon 3 clings to the wall within pc.hh_ (got %s)" % str(got))
	g3.free()
	pc.free()
	Player.spells_active = 0


func _bs3_ganon3() -> void:
	var pc := _w5e_pc(100, 100)
	var host := ArenaHost.new()
	get_root().add_child(host)
	var g3 := BossGanon3.new()
	host.add_child(g3)
	g3.z_index = RenderLayers.GOB
	g3.place_px(200, 100)
	# Ganon3_update.gml:296: QuestTimer_state = 2 with the fanfare, not before
	g3.timer = 1
	g3._ss_fanfare_pre1(pc)
	var before := host.quest_timer_state
	g3.timer = 0
	pc.ogr = 0
	g3._ss_fanfare_pre1(pc)
	check(before == 1 and host.quest_timer_state == 2,
		"bs3_ C066 the quest clock stops with Ganon 3's fanfare (%d, %d)" % [before, host.quest_timer_state])
	# Ganon3_draw.gml:96-99: 90 against the clock at the right wall, 270 at the left one. The
	# flat bottom (0, 1) of the slime comes to lie on that wall
	var feet := []
	for ax in [100, 400]:
		g3.arena_x = ax
		feet.append(Vector2i(Vector2(0, 1).rotated(g3.wall_angle()).round()))
	check(feet == [Vector2i(1, 0), Vector2i(-1, 0)],
		"bs3_ C067 Ganon 3's flat side lies on the wall he clings to (got %s)" % str(feet))
	# Ganon3_update_battle.gml:551, Ganon3_SlimeSpawn_update.gml:14: depth + 1, behind all of
	# him; the skull is his child at z - 1
	g3.timer = 0
	g3.stun_movement = 0
	g3.solid = _w5e_floor(32)
	g3.solid_w = 128
	g3.solid_h = 32
	g3.ground_y_gm = 256
	g3.ogr = 1
	g3.hspd = 0
	g3.vspd = 254                             # -2, falling after this frame
	for i in 4:
		if host.made.is_empty():
			g3._bs_attack2_jump(pc)
	g3._eject_bot()
	var zs := host.made.map(func(n): return [n is Projectile, n.z_index])
	check(zs == [[true, 46], [false, 46]] and g3.z_index + g3._fx_under.z_index == 47,
		"bs3_ C070 his flame and his Bot come from behind him, skull and all (got %s)" % str(zs))
	host.free()
	pc.free()
	# Bubble_draw.gml:5-8, 21. On the right side of a block, on its way down after the corner
	# (Bubble_cling_update_4a.gml: 0 - 1, & 3 = 3): 270 against the clock = the top (0, -1)
	# points right, away from the wall
	var bu := EnemyBubble.make(EnemyBubble.CLNG, 2)
	var tops := []
	for r in [0, 1, 2, 3]:
		bu._clg_rotation = r
		tops.append(Vector2i(Vector2(0, -1).rotated(bu.skull_angle()).round()))
	bu.free()
	check(tops == [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0)],
		"bs3_ C072 the skull's top turns against the clock (got %s)" % str(tops))


## C068. RebonackA_draw.gml:35-53: middle of the copy = horse - (puff - knight). Horse 200, 100
## -> middle 216, 116. Knight 16x32 at 240, 100 -> 248, 116. Puffs 16x16 at 250, 90 -> 258, 98
## and at 230, 112 -> 238, 120: 216 - 10, 116 + 18 and 216 + 10, 116 - 4.
func _bs3_horse_puffs() -> void:
	var host := Node2D.new()
	get_root().add_child(host)
	var rb := BossRebonack.new()
	host.add_child(rb)
	rb.place_px(200, 100)
	var kn := RebonackKnight.make_knight()
	host.add_child(kn)
	kn.place_px(240, 100)
	rb.dismounted = true
	rb._knuckle = kn
	kn._boss_explo = 200
	var none := rb.mirror_puffs().size()
	for at in [Vector2i(250, 90), Vector2i(230, 112)]:
		var p := Projectile.make("bossexplosion", at.x, at.y, 1, 0)
		p.fb_timer = 8 if at.x == 250 else 7
		host.add_child(p)
	var got := rb.mirror_puffs().map(func(m): return [m[0], m[1].resource_path.get_file()])
	check(none == 0 and got == [[Vector2i(206, 134), "spr_Explosion1A_0.png"],
			[Vector2i(226, 112), "spr_Explosion1B_0.png"]],
		"bs3_ C068 the horse mirrors each puff of the knight (got %s)" % str(got))
	rb.explode_ctr = 32                       # Explode_DURATION (RebonackA_init2.gml:13)
	check(rb.mirror_puffs().is_empty(), "bs3_ C068 no more than 32 pictures")
	host.free()


## Spawner_Drop_init2.gml:66-114, 146-153; Spawner_Drop_update.gml:1 (GO_add_palidx_set.gml)
func _bs3_drip_source() -> void:
	var dark_keep := [GameObj.room_dark_level, GameObj.dark_bgr2_mat]
	GameObj.room_dark_level = -1
	var rows := _spawn_rows("EastA_135", "SpDrA")
	var host := ArenaHost.new()
	get_root().add_child(host)
	var sp := Spawner.new()
	sp.kind = "drop"
	sp.solid_w = 0
	sp.place_px(int(rows[0].x), int(rows[0].y))
	sp.setup_drip_overdraw("EastA_135", rows[0], 0)
	check(rows.size() == 2 and sp._drip_tex != null
			and sp._drip_tex.resource_path.ends_with("ts_DungeonH01.png"),
		"bs3_ _EastA_AA: _Type04 -> tileset 22 for the drip source")
	host.add_child(sp)
	var lit: bool = sp.material == host.bgr["BGR2"]
	GameObj.room_dark_level = 1
	GameObj.dark_bgr2_mat = ShaderMaterial.new()
	sp._drip_paint()
	check(lit and sp.material == GameObj.dark_bgr2_mat,
		"bs3_ the drip source wears its row's BGR2, lit and in the dark")
	host.free()
	GameObj.room_dark_level = dark_keep[0]
	GameObj.dark_bgr2_mat = dark_keep[1]
	# without _Type and palette: tileset 15, PI_MOB_RED
	var sp2 := Spawner.new()
	sp2.kind = "drop"
	sp2.setup_drip_overdraw("__none__", {}, 0)
	check(sp2._drip_tex.resource_path.ends_with("ts_DungeonA01.png") and sp2._drip_pal == "RED",
		"bs3_ a plain drip source: tileset 15, MOB_RED")
	sp2.free()


## state_EXPLODE_step.gml:41-46: the explosions come round the boss's x, y = the place plus the
## origin of his placement sprite (GameObjectData_Create.gml:825-859, extracted/meta/sprites.json).
func _bs3_boss_middles() -> void:
	var want := {"horsehead": Vector2i(8, 24), "helmethead": Vector2i(8, 16),
		"gooma": Vector2i(12, 24), "carock": Vector2i(16, 24), "thunderbird": Vector2i(16, 40),
		"barba": Vector2i(8, 8), "knight": Vector2i(8, 16)}
	var got := {}
	var made := {"horsehead": BossHorsehead.new(), "helmethead": BossHelmethead.new(),
		"gooma": BossGooma.new(), "carock": BossCarock.new(), "thunderbird": BossThunderbird.new(),
		"barba": BossBarba.new(), "knight": RebonackKnight.make_knight()}
	for k in made:
		var b = made[k]
		if k == "barba":
			b.pit_x = 100 + 8                 # his x and y are the middle already
			b.y = 100 + 8
			got[k] = b.gm_xy() - Vector2i(100, 100)
		elif k == "thunderbird":
			b.place_px(100, 100)
			got[k] = b.gm_xy() - Vector2i(100, 100)
		else:
			got[k] = Vector2i(b._anchor())
		b.free()
	check(got == want, "bs3_ every boss explodes round his middle (got %s)" % str(got))
	# One real puff: Thunderbird at 200, 80 -> 216, 120. RandomOG[2] and [1] (slot 0) all 0:
	# xl = 216 - 8 + 0 - 8 = 200, yt = 120 - 16 + 0 - 7 = 97
	_w5e_byte(1, 0)
	_w5e_byte(2, 0)
	var host := Node2D.new()
	get_root().add_child(host)
	var tb := BossThunderbird.new()
	tb.set_meta("update_idx", 0)
	host.add_child(tb)
	tb.place_px(200, 80)
	tb.director.exploding = 101
	GameObj.gcounter1 = 2
	tb.director.death_tick(tb)
	var at := []
	for c in host.get_children():
		if c is Projectile:
			at.append(Vector2i(c.xl, c.yt))
	check(at == [Vector2i(200, 97)], "bs3_ Thunderbird's explosion is at his middle (got %s)" % str(at))
	host.free()


func _bs4_small() -> void:
	var db := _db()
	var pc := Player.new()
	pc.xl = 900
	pc.yt = 100
	# Bagin_init2.gml:28 counter = 96. The first step makes it 97: & 64 -> +1, (97 & 63) = 33
	# -> back by 1: he lies at y_idle
	var bg := EnemyEmplace.make(EnemyEmplace.Kind.BAGIN, db["Bagin01"], 1)
	bg.place_px(200, 100)
	bg.tick(pc)
	check(bg.counter == 97 and bg.yt == bg.y_idle,
		"bs4_ Bagin's wave starts at 96 (counter %d, y %+d)" % [bg.counter, bg.yt - bg.y_idle])
	bg.free()
	# Zora_init2.gml:37-40: 32 px art, so GM's xl is 8 left of the port's. dir_to_pc.gml:
	# 100 < 104 -> 1, 100 < 100 -> -1
	var z := EnemyEmplace.make(EnemyEmplace.Kind.ZORA, db["ZoraA"], 1)
	z.place_px(108, 100)
	pc.xl = 104
	var d1 := z._dir_to_pc(pc)
	pc.xl = 100
	check(d1 == 1 and z._dir_to_pc(pc) == -1, "bs4_ the Zora turns by the edge of its wide art")
	# GO_update_cam_vars.gml with ww_ 16: x = right edge + 10 still has its left end in view
	z.place_px(GmView.xr() + 10 - 8, GmView.yt + 60)
	var near := GmView.ocs_h1(z.go_ocs())
	z.place_px(GmView.xr() + 18 - 8, GmView.yt + 60)
	check(near and not GmView.ocs_h1(z.go_ocs()), "bs4_ the Zora is on screen while its art is")
	z.free()
	# Mago_update.gml:48 instance_number: one that is dying counts until it is gone
	var host := Node2D.new()
	get_root().add_child(host)
	var mg: Array = []
	for i in 2:
		var m := EnemyCaster.make(EnemyCaster.Kind.MAGO, db["MagoA"], 1)
		m.add_to_group("enemies")
		host.add_child(m)
		mg.append(m)
	mg[1].dstate = GameObj.DState.EXPLODE
	var dying: bool = mg[0]._mago_is_solo()
	mg[1].queue_free()
	check(not dying and mg[0]._mago_is_solo(), "bs4_ a Mago is not alone while the other one dies")
	host.free()
	# Boss_update_start.gml:36-49: column 10 is left of the arena (384 - 240 = 144): (152 >> 3) + 1 = 20
	var bc := BossCarock.new()
	bc.xl = 376
	bc.yt = 100
	bc.director.arena_x = 384
	bc.director.cam_x_override = 384.0
	GmView.view_dir_x = 1
	pc.rescue_rc = (5 << 8) | 10
	bc.director.frame_gate(bc, pc)
	check(bc.director.arena_xl == 144 and (pc.rescue_rc & 255) == 20,
		"bs4_ the seal moves the fairy's place into the arena (xl %d, column %d)"
		% [bc.director.arena_xl, pc.rescue_rc & 255])
	bc.free()
	pc.free()
