extends SceneTree
## Service-layer probe (migration step 1): the autoload seam must behave
## identically under `-s` (ServiceBoot.install) and game boot ([autoload]).
## Verifies locator wiring and facade<->static equivalence.
## Run: godot --headless --path . -s tests/probe_services.gd

var fails := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  OK   ", msg)
	else:
		printerr("  FAIL ", msg)
		fails += 1


func _init() -> void:
	print("== SERVICES: install + locator wiring ==")
	check(get_root().get_node_or_null(NodePath("Audio")) == null,
		"autoloads absent under -s (the documented constraint)")
	ServiceBoot.install(get_root())
	# save-file traffic sandbox (W4 slot axis): probe saves/loads must never
	# touch the player's real user://save_*.json (or suppress the one-time
	# save.json -> slot-1 migration by creating slot files first).
	DirAccess.make_dir_recursive_absolute("user://probe_slots")
	SaveGame.dir = "user://probe_slots/"
	OptionsMenu.prefs_path = "user://probe_slots/preferences_sv.json"

	check(Svc.audio != null and Svc.game != null and Svc.pad != null
		and Svc.save != null and Svc.data != null and Svc.events != null,
		"all six services registered with the Svc locator")
	ServiceBoot.install(get_root())
	var count := 0
	for c in get_root().get_children():
		if c.name == "Audio":
			count += 1
	check(count == 1, "install is idempotent (no duplicates)")

	print("== FACADES: reads/writes land on the legacy statics ==")
	var hp0 := Player.hp
	Svc.game.hp = hp0 - 3
	check(Player.hp == hp0 - 3, "Game.hp writes through to Player.hp")
	Player.hp = hp0
	check(Svc.game.hp == hp0, "Game.hp reads back from Player.hp")
	GameObj.area_prefix = "PalcQ"
	check(Svc.game.area_prefix == "PalcQ", "Game.area_prefix mirrors GameObj")
	GameObj.area_prefix = ""

	Svc.pad.force_held = GameInput.R
	Svc.pad.poll()
	check(GameInput.held == GameInput.R and Svc.pad.held == GameInput.R,
		"Pad.poll drives GameInput.held (facade + static agree)")
	Svc.pad.force_held = 0
	Svc.pad.poll()

	Svc.save.mark_consumed("TestScene", 7)
	check(SaveGame.is_consumed("TestScene", 7) and Svc.save.is_consumed("TestScene", 7),
		"Save.mark_consumed lands in SaveGame.consumed")
	SaveGame.consumed.erase("TestScene")

	check(Svc.data.body_hb(26) == CombatData.body_hb(26),
		"Data.body_hb == CombatData.body_hb (row 26)")
	check(Svc.data.sprite_info("spr_Bago1") == SpriteMeta.info("spr_Bago1"),
		"Data.sprite_info == SpriteMeta.info")

	print("== KERNEL: FixedMath 4.4 vectors (step 2) ==")
	var s1 := FixedMath.step_44(16, 0)
	check(s1[0] == 1 and s1[1] == 0, "hspd 16 = 1 px/f exact")
	var s2a := FixedMath.step_44(8, 0)
	var s2b := FixedMath.step_44(8, 128)
	check(s2a[0] == 0 and s2a[1] == 128 and s2b[0] == 1 and s2b[1] == 0,
		"hspd 8 = 0.5 px/f via sub carry")
	var s3 := FixedMath.step_44(224, 0)
	check(s3[0] == -2 and s3[1] == 0, "vspd 224 = -2 px/f (signed byte)")
	var s4 := FixedMath.step_44(193, 0)
	check(s4[0] == -4 and s4[1] == 16, "vspd 193 = -63/16 px/f (Bago leap)")
	check(FixedMath.abs8b(224) == 32 and FixedMath.byte_to_int(224) == -32
		and FixedMath.byte_dir(224) == -1, "byte helpers agree on 224")
	check(GameObj.abs8b(224) == FixedMath.abs8b(224), "GameObj forwards to the kernel")

	print("== MOTION44: component owns the state, GameObj forwards (step 6a) ==")
	var mg := GameObj.new()
	mg.hspd = 16
	check(mg.motion.hspd == 16, "hspd property writes land in the component")
	mg.motion.vspd = 224
	check(mg.vspd == 224, "vspd property reads from the component")
	mg.hspd_sub = 128
	mg.step_x_44()                        # 16/16 = 1 px, sub preserved at 128? no:
	check(mg.xl == 1 and mg.hspd_sub == 128, "step_x_44 moves 1 px (hspd 16), sub keeps its remainder")
	mg.vspd_sub = 0
	mg.step_y_44()                        # 224 = -2 px/f
	check(mg.yt == -2 and mg.y_change == -2, "step_y_44 moves -2 px (vspd 224)")
	mg.free()
	var m2 := Motion44.new()
	m2.vspd = 0
	for i in 8:                           # updateY2: grav 32 x8 = 256 -> vspd 1
		m2.step_y_whole(32, 80)
	check(m2.vspd == 1 and m2.vspd_grav == 0, "updateY2 gravity carry: 8x32 -> vspd 1")
	m2.vspd = 80
	m2.step_y_whole(32, 80)
	check(m2.vspd_grav == 0, "updateY2 terminal clamp zeroes the gravity accumulator")

	print("== CSSENSORS: component owns offsets + scan, GameObj forwards (step 6b) ==")
	var cg := GameObj.new()
	cg.cs_top = [Vector2i(5, 0), Vector2i(11, 0)]
	check(cg.sensors.cs_top[0] == Vector2i(5, 0), "cs_top assignment lands in the component")
	cg.cs_btm = [Vector2i(5, 16), Vector2i(11, 16)]
	cg.cs_rgt = [Vector2i(13, 4), Vector2i(13, 12)]
	cg.cs_lft = [Vector2i(3, 4), Vector2i(3, 12)]
	# a 4x4 solid grid with a floor row at y=16 (cells row 2) and a right wall
	var gw := 4
	var gh := 4
	var sgrid := PackedInt32Array()
	sgrid.resize(gw * gh)
	for cx in gw:
		sgrid[2 * gw + cx] = 1        # floor at cell-row 2 (py 16..23)
	sgrid[1 * gw + 3] = 1             # wall cell at (3,1) -> px 24..31, py 8..15
	cg.solid = sgrid
	cg.solid_w = gw
	cg.solid_h = gh
	cg.xl = 8
	cg.yt = 0                          # feet sensor at yt+16 = row 2 = floor
	cg.vspd = 0
	cg.update_cs_base(1)               # scan facing right
	check(cg.cs & 4, "scan sets ground bit via the component (feet on floor)")
	check(cg.sensors.cs == cg.cs, "GameObj.cs reads back from the component")
	# right-wall detection: place the right sensor into the wall cell
	cg.xl = 12                         # cs_rgt[0] x=13 -> px 25 in the wall column
	cg.yt = 4                          # rgt sensor y 4/12 -> py 8/16
	cg.update_cs_base(1)
	check(cg.cs & 1, "scan sets right bit when the right sensor hits a wall")
	# one-way floor qualification: moving up (vspd bit7) never grounds
	cg.xl = 8
	cg.yt = 0
	cg.vspd = 224                      # -2 px/f (rising): one-way floors skip
	for cx in gw:
		sgrid[2 * gw + cx] = 2       # whole floor row now one-way (type 2)
	cg.update_cs_base(1)
	check(not (cg.cs & 4), "rising through a one-way floor does not ground (vspd bit7)")
	cg.free()

	print("== HEALTH: component owns vitals + strobe, GameObj forwards (step 6c) ==")
	var hgo := GameObj.new()
	hgo.set_vitals(6, 30)
	check(hgo.health.max_hp == 6 and hgo.cur_hp == 6 and hgo.xp_award == 30,
		"set_vitals lands in the component (max/cur/xp)")
	hgo.stun_timer = 5
	check(hgo.health.stun_timer == 5, "stun_timer forwards into the component")
	# update_EF11.gml: stun_timer--, then palidx = GO_update_pal_flash(stun_timer, 2) =
	# dg_PI_SEQ[0, (stun_timer >> 1) & 3] while it is still set
	var phases: Array = []
	hgo.stun_timer = 8
	for i in 9:
		hgo.vitals_tick()
		phases.append(int(hgo.get_meta("pal_flash", -1)))
	check(phases == [3, 3, 2, 2, 1, 1, 0, -1, -1] and hgo.modulate == Color.WHITE,
		"a stun runs through the four flash palettes (got %s)" % [phases])
	var orange: Array = (Palette.flash_material(1) as ShaderMaterial).get_shader_parameter("c_to")
	check(orange[1] == Color(str(Palette.mob_colors("ORG", GameObj.dungeon_scene)[1])),
		"flash phase 1 is the orange mob palette (p_init.gml:1054)")
	var link: Array = (Palette.flash_material(0) as ShaderMaterial).get_shader_parameter("c_to")
	check(link[1] == Player.palette_colors(0, false)[1],
		"flash phase 0 is Link's palette (p_init.gml:1053)")
	# hurt() routes through the forwarded props (one hit per cooldown window)
	hgo.set_vitals(3, 5)
	var killed := hgo.hurt(1)
	check(not killed and hgo.cur_hp == 2 and hgo.hurt_cd == 16,
		"hurt() subtracts hp + arms the per-swing cooldown via the component")
	check(hgo.hurt(1) == false and hgo.cur_hp == 2, "hurt() no-ops while hurt_cd is up")
	hgo.free()

	print("== FOUNDATION: packed arrays share by reference (Godot 4) ==")
	var g1 := PackedInt32Array([1, 1, 1])
	var g2 := g1
	g1[1] = 0
	check(g2[1] == 0, "PackedInt32Array assignment shares the buffer (no COW split)")

	print("== ENEMYDEF: EnemyFloat pilot conversion (step 5a) ==")
	seed(1)
	# def resolution: version-dependent + static values (GML-derived, not
	# read back from the port's output -- see the playbook)
	var db := EnemyFloat._def_for("BubbA", 1)
	check(db.kind == EnemyFloat.Kind.BUBBLE and db.sword_immune
		and db.bounce_speed == 16 and db.hp == 0
		and db.sprite_a == "spr_Skull_1a_WRB" and db.sprite_b == "spr_Skull_2a_WRB",
		"BubbA def: immune, bounce 16, default vitals, skull sprites")
	check(EnemyFloat._def_for("Moa_A", 1).palette == "RED"
		and EnemyFloat._def_for("Moa_A", 2).palette == "PUR"
		and EnemyFloat._def_for("Moa_A", 1).hp == 8
		and EnemyFloat._def_for("Moa_A", 2).hp == 48,
		"Moa_A def: v1 RED hp8 -> v2 PUR hp48 (Moa_init2.gml:1-9, GObjData Moa rows)")
	check(EnemyFloat._def_for("Mau_A", 1).xp == 5
		and EnemyFloat._def_for("Mau_A", 2).xp == 7
		and EnemyFloat._def_for("Mau_A", 1).counter_init == 255,
		"Mau_A def: xp 5@v1 -> 7@v2, counter primed to 255")
	check(EnemyFloat._def_for("GiruA", 1).hp == 16
		and EnemyFloat._def_for("MobyA", 1).hp == 3,
		"GiruA hp 16 (GObjData $0A) / MobyA hp 3 from the def")
	# application: make() builds a node whose fields match the def
	var bub := EnemyFloat.make("BubbA", 1)
	check(bub.kind == EnemyFloat.Kind.BUBBLE and bub.sword_immune
		and bub.max_hp == 1 and bub.material != null
		and bub.cs_top[0] == Vector2i(8, 1),
		"BubbA make: immune, default hp, material + dg_CS_OFF row 4 sensors")
	check(GameObj.abs8b(bub.hspd) == 16 and bub.vspd == 240,
		"BubbA make: random bounce velocity (|hspd|=16, vspd=240)")
	var mob := EnemyFloat.make("MobyA", 1)
	check(mob.max_hp == 3 and mob.xp_award == 2 and not mob.sword_immune
		and mob.counter == 0 and mob._tex_a != null and mob._tex_b != null,
		"MobyA make: hp 3 / xp 2, not immune, two sprites")
	var mau := EnemyFloat.make("Mau_A", 1)
	check(mau.counter == 255 and mau._tex_b == mau._tex_a,
		"Mau_A make: counter primed, single sprite reused for b")
	# make_generic routes through the same builder
	var gen := EnemyFloat.make_generic({"hp": 7, "xp": 3, "pal": "ORG",
		"spr_a": "spr_Girubokku1", "spr_b": "spr_Girubokku2"})
	check(gen.kind == EnemyFloat.Kind.GIRU and gen.max_hp == 7
		and gen.xp_award == 3 and gen.material != null,
		"make_generic: dict -> def -> node via _apply_def")
	bub.free()
	mob.free()
	mau.free()
	gen.free()
	# EnemyDef is a Resource (RefCounted) -> auto-freed

	print("== ENEMYDEF: EnemyGround via from_json bridge (step 5b) ==")
	var edb: Dictionary = {}
	var ef := FileAccess.open("res://data/enemies.json", FileAccess.READ)
	if ef != null:
		edb = JSON.parse_string(ef.get_as_text())
	# typed bridge: enemies.json entry -> def (values are GM-extracted data)
	var megd := EnemyDef.from_json(edb.get("MegmA", {}))
	check(megd.walk_speed == 12 and megd.hp == 4 and megd.xp == 5
		and megd.palette == "BLU" and megd.body_size == 16
		and megd.sprite_a == "spr_Megmat1",
		"from_json(MegmA): speed 12, hp 4, xp 5, BLU (GObjData:2640)")
	check(EnemyDef.from_json(edb.get("WosuA", {})).body_size == 32,
		"from_json(WosuA): 32-tall -> body_size 32")
	# application: make() builds a node whose config matches the def
	var meg := EnemyGround.make(EnemyGround.Kind.MEGMAT, edb.get("MegmA", {}), 1)
	check(meg.hh == 16 and meg.cs_top[0] == Vector2i(8, 1)
		and meg.walk_hspd == 12 and meg.max_hp == 4 and meg.xp_award == 5
		and meg.ogr == 0 and meg.death_body_size == Vector2i(16, 16),
		"MegmA make: 16px, dg_CS_OFF row 4, speed 12, hp 4, grounded")
	var wos := EnemyGround.make(EnemyGround.Kind.WOSU, edb.get("WosuA", {}), 2)
	check(wos.hh == 32 and wos.cs_top[0] == Vector2i(8, 20)
		and wos.walk_hspd == 16 and wos.ver == 2
		and wos.death_body_size == Vector2i(16, 32),
		"WosuA make: 32px, dg_CS_OFF row 30, speed 16 (Wosu_init2 HSPD1=$10), ver 2 carried")
	meg.free()
	wos.free()

	print("== ENEMYDEF: the 4 dict-driven families (step 5c) ==")
	check(EnemyDef.from_json(edb.get("Atta01", {})).projectile == "flame2v1",
		"from_json reads the projectile kind (Atta -> flame2)")
	# ambush (proj + default attack_dist)
	var ach := EnemyAmbush.make(EnemyAmbush.Kind.ACHE, edb.get("Ache01", {}), 1)
	check(ach.proj_kind == "fireball1" and ach.attack_dist == 32
		and ach.cs_top[0] == Vector2i(8, 1) and ach.ogr == 0,
		"Ache make: fireball1, attack_dist 32, dg_CS_OFF row 4")
	# caster (32-tall Guma; not a teleporter so counter stays 0)
	var gum := EnemyCaster.make(EnemyCaster.Kind.GUMA, edb.get("GumaA", {}), 1)
	check(gum.hh == 32 and gum.cs_top[0] == Vector2i(8, 20)
		and gum.proj_kind == "bolo" and gum.counter == 0 and gum.max_hp == 16,
		"Guma make: 32px, dg_CS_OFF row 30, bolo, hp 16 (GObjData $0A)")
	# emplace (Atta, flame2)
	var att := EnemyEmplace.make(EnemyEmplace.Kind.ATTA, edb.get("Atta01", {}), 1)
	check(att.proj_kind == "flame2v1" and att.cs_top[0] == Vector2i(8, 1),
		"Atta make: flame2, dg_CS_OFF row 4")
	# jumper (Tektite proj; Stalfos composite loads after _apply_def)
	var tek := EnemyJumper.make(EnemyJumper.Kind.TEKTITE, edb.get("TektA", {}), 1)
	check(tek.proj_kind == "bullet2" and tek.max_hp == 24,
		"Tektite make: bullet2, hp 24 (GObjData $0D)")
	var sta := EnemyJumper.make(EnemyJumper.Kind.STALFOS, edb.get("StalA", {}), 1)
	check(sta.hh == 32 and sta._body.size() == 4 and sta._legs.size() == 4
		and sta._arm != null,
		"Stalfos make: 32px + the 3-layer composite (4 bodies/legs + arm)")
	ach.free()
	gum.free()
	att.free()
	tek.free()
	sta.free()

	print("== ENEMYDEF: the walker family (step 5d) ==")
	GameObj.area_prefix = ""
	# named-roster defs (GML init2-derived values)
	var od := EnemyWalker._def_for("Octorok01", 3)
	check(od.palette == "PUR" and od.sprite_a == "spr_Octorok2_Idle"
		and od.walk_speed == 8 and od.body_size == 16,
		"Octorok def: v3 PUR + Octorok2 art, speed 8, 16px")
	var okt := EnemyWalker.make("Octorok01", 1)
	check(okt.kind == EnemyWalker.Kind.OCTOROK and okt.hops
		and okt.max_hp == 4 and okt.xp_award == 10
		and okt.cs_top[0] == Vector2i(8, 1) and okt.pal_override == "",
		"Octorok make: hop turret, hp 4 / xp 10, dg_CS_OFF row 4")
	GameObj.area_prefix = "EastA"
	var oke := EnemyWalker.make("Octorok01", 1)
	check(oke.max_hp == 12 and oke.xp_award == 20 and oke.pal_override == "BLU",
		"EastA octorok: hp 12 / xp 20, BLU override (Octorok_init2)")
	GameObj.area_prefix = ""
	var irk := EnemyWalker.make("IrKnA", 2)
	check(irk.kind == EnemyWalker.Kind.MOBLIN and irk.irkn_brain
		and irk.attack_dist_px == 28 and irk.max_hp == 24 and irk.xp_award == 100
		and irk._irkn_arm.size() == 4 and irk.hh == 32,
		"IrKnA v2 make: duel brain + shield, hp 24 / xp 100 (GObjData v2 row)")
	var grunt := EnemyWalker.make("MoblB", 1)
	check(grunt.kind == EnemyWalker.Kind.GRUNT and grunt.max_hp == 2
		and grunt.xp_award == 0 and grunt._legs.size() == 2
		and grunt._spear1 != null and grunt._spear2 != null,
		"MoblB make: grunt marcher, hp 2 / xp 0, legs + spear layers")
	# Myu now rides the Bot brain (Myu_update == Bot_update): walk-only wanderer,
	# BLU, hp3 xp3 (Myu_init2 + GObjData:2712) — Wave 2 rewire
	var myu := EnemyBot.new()
	myu.set_myu()
	check(myu.is_myu and myu.abl_walk and not myu.abl_jump
		and myu.max_hp == 3 and myu.xp_award == 3,
		"Myu make: Bot-brain wanderer (walk-only, hp3 xp3)")
	# throwers ride the from_json bridge (GoriA/DairA json entries)
	var gor := EnemyWalker.make_thrower(edb.get("GoriA", {}), 1, "goriya")
	check(gor.thrower_brain and gor.throw_kind == "boomerang"
		and gor.attack_dist_px == 96 and gor.max_hp == 12 and gor.hh == 32,
		"Goriya make: thrower brain, boomerang at 96px, hp 12 (GObjData $08)")
	var dai := EnemyWalker.make_thrower(edb.get("DairA", {}), 2, "daira")
	# base-row hp 18 here: the v2 24/100 delta rides main.gd's ver_stats overlay
	check(dai.melee_axe and dai.throw_kind == "axe" and dai.attack_dist_px == 55
		and dai.max_hp == 18, "Daira v2 make: axe melee 55px + thrown axe, base hp 18")
	okt.free()
	oke.free()
	irk.free()
	grunt.free()
	myu.free()
	gor.free()
	dai.free()

	print("== EVENTS: bus signals exist and connect ==")
	var got: Array[String] = []
	Svc.events.boss_defeated.connect(func(id: String) -> void: got.append(id))
	Svc.events.boss_defeated.emit("Horsehead01")
	check(got.size() == 1 and got[0] == "Horsehead01", "Events.boss_defeated round-trips")

	# --- boss chain phases 1-3: BossDirector ladder + ArenaGate math
	# (BOSS_CHAIN_PLAN §1; GM Boss_update_start:12-26 start_timer table,
	# ArenaGateA_update close duration = pieces<<3 + 1 with pieces = rows*2)
	var bh := BossHorsehead.new()
	check(bh.director.start_timer == 0 and bh.director.gates_enabled, "Horsehead: no intro delay, gates on")
	var br := BossRebonack.new()
	check(br.director.start_timer == 255, "Rebonack start_timer 255")
	var bs := BossShadowLonk.new()
	check(not bs.director.gates_enabled, "ShadowLonk excluded from gates (object 35)")
	bh.free()
	br.free()
	bs.free()
	# ladder timing (Carock 64): Carock_update.gml:1-20 tests the lock, the gates and
	# start_timer one after the other in one frame. Detached there are no gates
	# (Boss_update_4.gml:7 -> 1), so frames 0..63 count 64 down and frame 64 fights
	var bc2 := BossCarock.new()
	bc2.xl = 376
	bc2.yt = 100
	var pl2 := Player.new()
	bc2.director.arena_x = 384
	bc2.director.cam_x_override = 100.0        # camera far away: WAITING holds
	check(not bc2.director.frame_gate(bc2, pl2), "director WAITING while camera far")
	check(bc2.director.st == BossDirector.St.WAITING, "still WAITING")
	bc2.director.cam_x_override = 384.0        # camera arrives at arena_x
	var first_true := -1
	for i in 70:
		if bc2.director.frame_gate(bc2, pl2):
			first_true = i
			break
	check(first_true == 64, "Carock duel starts 64 frames after arrival, no frame lost (%d)" % first_true)
	check(not pl2.pc_lock, "pc_lock lifted before the duel")
	bc2.free()
	pl2.free()
	# ArenaGate close math on a synthetic world: 10 rows -> 20 pieces.
	# The dl_gob2 pump runs `if (timer) timer--` BEFORE scr_step
	# (update_GameObjectMgr.gml), so: tick 0 TRIG (timer 0) sets solids and
	# timer = (10<<1<<3)+1 = 161 (ArenaGateA_update:15-20); ticks 1..161 drain
	# it in CLOS (post-pump 160,152..8 -> 20 clanks/pieces, :25-29), tick 161
	# sees 0 -> timer 8 / CLSD (:32-33); ticks 162..169 drain 8, tick 169 sees
	# 0 -> DONE (:40). Index 169 (the old 171 came from checking before the
	# decrement, which added one tick per timed phase).
	var tw := TileWorld.new()
	tw.w = 8
	tw.h = 20
	tw.solid = PackedInt32Array()
	tw.solid.resize(tw.w * tw.h)
	var dummy_boss := Node2D.new()
	var gate := ArenaGate.new()
	gate.setup(16, 64, 144, tw, dummy_boss)
	check(gate.rows == 10 and gate.pieces == 20, "gate spans 10 rows / 20 pieces")
	gate.trigger()
	var done_at := -1
	for i in 200:
		gate.tick(null)
		if gate.is_done():
			done_at = i
			break
	check(done_at == 169 and gate.counter == 20,
		"gate DONE at tick index 169 = TRIG 0 + CLOS 161 + CLSD 8, 20 pieces (%d, %d)" % [done_at, gate.counter])
	check(tw.solid[(64 >> 3) * tw.w + 2] == 1, "gate column solid while closed")
	dummy_boss.free()                          # boss "dies"
	for i in 40:
		gate.tick(null)
	check(tw.solid[(64 >> 3) * tw.w + 2] == 0, "gate column cleared after the boss dies")
	if is_instance_valid(gate):
		gate.free()                            # it queue_freed itself already
	tw.free()

	print("== QPA: SaveGame progress-map persistence (QP0) ==")
	# The four maps (pushables/kakusu/barriers/challenges) + the new quests set were
	# SESSION-ONLY (never serialized) before this fix. Populate all five, save, WIPE
	# every static, load, and prove each restored with correct JSON typing.
	SaveGame.pushables = {}; SaveGame.kakusu = {}; SaveGame.barriers = {}
	SaveGame.challenges = {}; SaveGame.quests = {}
	SaveGame.save_pushable("QpaScene", 3, 40, 72)          # a Vector2i(40,72)
	SaveGame.defeat_kakusu("QpaScene", 5)                  # flag + _Defeated_Count=1
	SaveGame.set_barrier_state("QpaScene", 2, 3)           # pillar 2 complete (int)
	SaveGame.set_challenge("QpaScene", 7)                  # plate latch (bool)
	SaveGame.set_quest("_MidoChurch_Open")                 # a reen-latch quest flag
	SaveGame.save("QpaScene")
	SaveGame.pushables = {}; SaveGame.kakusu = {}; SaveGame.barriers = {}
	SaveGame.challenges = {}; SaveGame.quests = {}          # wipe -> values must come from disk
	SaveGame.load_save()
	var qp = SaveGame.get_pushable("QpaScene", 3)
	check(qp is Vector2i and qp == Vector2i(40, 72),
		"qpa_ pushable round-trips as Vector2i(40,72) (JSON [x,y] re-hydrated)")
	check(SaveGame.kakusu_defeated("QpaScene", 5) and SaveGame.kakusu_count() == 1,
		"qpa_ kakusu defeat flag + _Defeated_Count survive (count int-ified)")
	check(SaveGame.barrier_state("QpaScene", 2) == 3,
		"qpa_ barrier pillar state (3) survives as int")
	check(SaveGame.challenge_done("QpaScene", 7),
		"qpa_ challenge latch survives")
	check(SaveGame.has_quest("_MidoChurch_Open")
		and not SaveGame.has_quest("_FastTravel02_Open"),
		"qpa_ quests set survives (latched key true, unlatched key false)")
	# leave the shared statics clean for any later run
	SaveGame.pushables = {}; SaveGame.kakusu = {}; SaveGame.barriers = {}
	SaveGame.challenges = {}; SaveGame.quests = {}

	print("== AUD: theme registry + keepalive/fire mechanisms (W2 audio) ==")
	# registry row count, GML-derived: the RESEARCH_AUDIO census counted 87
	# Default rows; + _FileSelect (its guarded row resolves — asset
	# mus_Broomietunes_FileSelect01 = id 200 exists, Audio_Create.gml:2033-2039)
	# + _Battle2 (the 2-case battle for-loop registers a second Default row,
	# Audio_Create.gml:2248+) = 89.
	var themes: Dictionary = {}
	var af := FileAccess.open("res://data/audio_themes.json", FileAccess.READ)
	if af != null:
		themes = JSON.parse_string(af.get_as_text())
	check(themes.size() == 89, "aud_ registry has 89 Default rows (87 census + _FileSelect + _Battle2)")
	# spot rows (Audio_Create literals)
	check(str(themes.get("_GannonLaugh", {}).get("file")) == "snd_Laugh_Ganon_1a.wav"
		and float(themes.get("_GannonLaugh", {}).get("vol", 0)) == 1.0,
		"aud_ _GannonLaugh -> snd_Laugh_Ganon_1a.wav vol 1 (Audio_Create.gml:139-141)")
	check(str(themes.get("_Sword_Beam", {}).get("file")) == "snd_Sword_Beam_1a.wav"
		and float(themes.get("_Sword_Beam", {}).get("vol", 0)) == 0.6
		and float(themes.get("_StrikeSolid", {}).get("vol", 0)) == 0.6
		and float(themes.get("_StabItem", {}).get("vol", 0)) == 0.6,
		"aud_ the 0.6-vol rows: _Sword_Beam/_StrikeSolid/_StabItem (Audio_Create:171,184 + StabItem id 59)")
	check(str(themes.get("_FairyFly", {}).get("file")) == "snd_Item_Drop_1a.wav"
		and str(themes.get("_Boomerang", {}).get("file")) == "snd_Boomerang_1a.wav",
		"aud_ _FairyFly -> snd_Item_Drop_1a (id 57 oddity, :458); _Boomerang -> snd_Boomerang_1a (id 45)")
	# integrity: every row's file shipped (sounds/ or music/), except the
	# documented deferred copy (_FileSelect ships with UI Phase H/I)
	var missing_files: Array = []
	for t in themes:
		if t == "_FileSelect":
			continue
		var fn := str(themes[t].get("file"))
		if not (FileAccess.file_exists("res://assets/sounds/" + fn)
				or FileAccess.file_exists("res://assets/music/" + fn)):
			missing_files.append(fn)
	check(missing_files.is_empty(), "aud_ every registry file shipped (missing: %s)" % [missing_files])
	check(GameAudio.resolve_stream("_GannonLaugh") != null,
		"aud_ _GannonLaugh resolves a stream (GameOver laugh un-no-oped)")
	GameAudio.play("_NoSuchTheme", get_root())   # documented silent contract
	check(true, "aud_ unknown theme no-ops without error")
	# fire service (aud_play_fire + Audio_update_1:9-37): refractory literal 7
	# (dl_snd_fire slot 4, Audio_Create.gml:511); a serviced frame reloads 7
	# then decrements once -> 6; the 4 crackle files (ids 46-49) shipped.
	check(GameAudio.FIRE_REFRACTORY == 7, "aud_ fire refractory literal 7 (Audio_Create.gml:511)")
	var fire_ok := true
	for fn in GameAudio.FIRE_FILES:
		fire_ok = fire_ok and FileAccess.file_exists("res://assets/sounds/" + str(fn))
	check(fire_ok, "aud_ 4 fire crackles shipped (snd_Fire_1a..1d, ids 46-49)")
	GameAudio.fire_refract = 0
	GameAudio.fire_request()
	GameAudio.fire_tick(get_root())
	check(GameAudio.fire_refract == 6,
		"aud_ serviced fire frame: reload 7, same-frame decrement -> 6 (Audio_update_1:13,27-30)")
	GameAudio.fire_tick(get_root())              # no request this frame -> stop
	check(GameAudio.fire_refract == 6, "aud_ idle fire frame stops the crackle, refractory holds")
	# keepalive: one dedicated player per theme = GM one-instance-per-asset;
	# a second same-frame retrigger is skipped while the first plays
	var k1 := GameAudio.keepalive("_Boomerang", get_root())
	var k2 := GameAudio.keepalive("_Boomerang", get_root())
	check(k1 and not k2, "aud_ keepalive retriggers only when idle (one player per theme)")
	# low-HP beep literals + reset (update_low_hp_sound; Audio_Create.gml:2911-2914)
	check(GameAudio.LOW_HP_AMT == 32 and GameAudio.LOW_HP_PLAY_LIMIT == 8,
		"aud_ low-HP literals: threshold 32, free-play limit 8")
	GameAudio.low_hp_c1 = 5
	GameAudio.low_hp_c2 = 9
	GameAudio.low_hp_tick(32, get_root())
	check(GameAudio.low_hp_c1 == 0 and GameAudio.low_hp_c2 == 0,
		"aud_ hp >= 32 zeroes both low-HP counters")
	GameAudio.low_hp_tick(31, get_root(), true)
	var ending_beeps := GameAudio.low_hp_c1
	GameAudio.low_hp_tick(31, get_root())
	check(ending_beeps == 0 and GameAudio.low_hp_c1 == 1,
		"aud_ hp 31 beeps once (counter1 -> 1), never during the ending")
	# music registry: boss seal path + the dungeon_num fix (PalcG/H music)
	var mdb: Dictionary = {}
	var mf := FileAccess.open("res://data/music.json", FileAccess.READ)
	if mf != null:
		mdb = JSON.parse_string(mf.get_as_text())
	var mth: Dictionary = mdb.get("themes", {})
	check(mth.has("_Boss01")
		and FileAccess.file_exists("res://assets/music/" + str(mth.get("_Boss01", {}).get("file"))),
		"aud_ music.json _Boss01 present + file shipped (boss-seal path)")
	check(str(mth.get("_Dungeon7", {}).get("file")) == "mus_Great_Palace_Body_1a.ogg"
		and str(mth.get("_Dungeon8", {}).get("file")) == "mus_Broomietunes_DragmireTower.ogg"
		and FileAccess.file_exists("res://assets/music/mus_Great_Palace_Body_1a.ogg")
		and FileAccess.file_exists("res://assets/music/mus_Broomietunes_DragmireTower.ogg"),
		"aud_ _Dungeon7/_Dungeon8 rows + files (rm_data_init_Palc_G/H mus0; set_rm_data.gml:96-117)")
	check(str(mdb.get("rooms", {}).get("_PalcG_00", "")) == "_Dungeon7"
		and str(mdb.get("rooms", {}).get("_PalcA_00", "")) == "_Dungeon1",
		"aud_ rooms map: PalcG -> _Dungeon7, PalcA -> _Dungeon1")

	print("== RN_: RandoData overlay provider (R1, task #200) ==")
	RandoData.clear()
	check(not RandoData.active() and int(RandoData.rd("_X", 7)) == 7,
		"rn_ empty overlay: rd() falls to the default (the no-op provider seam)")
	# GM-shape sidecar: {"_Quest<NN>_Rando_Data": json_encode(overlay)} — the
	# quest submap is a NESTED-ENCODED string (Rando_randomize_file.gml:78-83)
	var rn_inner := {"_Rando_Seed": 123,
		"_Level_Cost0000": 150, "_Level_Cost0001": 260,
		"_Total_Location_Count": 2,
		"_Location01_Spawn_Datakey": "_EastA_12_PRIO00",
		"_Location01_Item_ID_Randomized": "_CANDLE",
		"_Location02_Spawn_Datakey": "undefined",
		"_Location02_Item_ID_Randomized": "_JUMP"}
	var rn_outer := {"_Quest01_Rando_Data": JSON.stringify(rn_inner)}
	var rn_f := FileAccess.open(RandoData.sidecar_path(1), FileAccess.WRITE)
	rn_f.store_string(JSON.stringify(rn_outer))
	rn_f.close()
	# R4a: applies gate on the file's `_Save_File_Settings` (GM-exact,
	# file_load:145/171/233) — install the fixture's settings first
	SaveGame.file_settings = {"_Randomize_Level_Cost": 1,
		"_Randomize_Item_Locations": 1}
	RandoData.load_for_slot(1, 1)
	check(RandoData.active() and int(RandoData.rd("_Rando_Seed")) == 123,
		"rn_ GM-shape sidecar parses (nested-encoded quest submap selected)")
	check(int(Player.dg_xp_next[0][0]) == 150 and int(Player.dg_xp_next[0][1]) == 260
		and int(Player.dg_xp_next[0][2]) == int(Player.DG_XP_NEXT[0][2])
		and int(Player.DG_XP_NEXT[0][0]) == 100,
		"rn_ _Level_Cost applies to the LIVE table only (file_load.gml:170-183)")
	check(str(RandoData.spawn_item_override.get("_EastA_12_PRIO00", "")) == "_CANDLE"
		and RandoData.spawn_item_override.size() == 1,
		"rn_ item override map built; 'undefined' spawn dks skipped (file_load:233-247)")
	RandoData.load_for_slot(1, 2)
	check(not RandoData.active(),
		"rn_ quest-2 load of a quest-1-only sidecar = empty overlay (per-quest keys)")
	check(int(Player.dg_xp_next[0][0]) == 100,
		"rn_ empty overlay resets the live xp table (no leak across loads)")
	var rn_d := DirAccess.open(SaveGame.dir)
	if rn_d != null:
		rn_d.remove("save_1_Rando_Data.txt")
	RandoData.clear()

	print("== RN_: RandoGen core-items generator (R3, task #201) ==")
	var rn_sdb: Dictionary = SceneLoader.load_json("res://data/spawns.json")
	var rg1 := RandoGen.new()
	rg1.generate(1, 0xC0FFEE, rn_sdb)
	var rg2 := RandoGen.new()
	rg2.generate(1, 0xC0FFEE, rn_sdb)
	check(JSON.stringify(rg1.sd_map) == JSON.stringify(rg2.sd_map)
		and rg1.sd_map.size() > 100,
		"rn_ determinism: same seed -> byte-identical overlay (%d rows)"
		% rg1.sd_map.size())
	var rg3 := RandoGen.new()
	rg3.generate(1, 0xBEEF01, rn_sdb)
	check(JSON.stringify(rg1.sd_map) != JSON.stringify(rg3.sd_map),
		"rn_ different seed -> different overlay")
	# SOLVER: N seeds, every crystal palace completable + every progression
	# item attainable post-placement (GM's own completability invariant)
	# NB: _ALLKEY deliberately absent — GM's lazy backfill only places it
	# when its spot qualifies; completability uses the key-count OR-arm
	# (can_reach_CrystalHolder's `_ALLKEY || key_count >= N`).
	var rn_prog := ["_CANDLE", "_GLOVE", "_RAFT", "_BOOTS", "_FLUTE",
		"_CROSS", "_HAMMER", "_BRACELET", "_BOOK", "_RFAIRY", "_NOTE",
		"_TROPHY", "_MIRROR", "_FLOWER", "_CHILD"]
	var rn_palaces := ["_Parapa_Palace", "_Midoro_Palace", "_Island_Palace",
		"_Maze_Island_Palace", "_Palace_On_The_Sea", "_Three_Eye_Rock_Palace"]
	var rn_bad := ""
	for si in 8:
		var gg := RandoGen.new()
		gg.generate(1, 1000 + si * 7919, rn_sdb)
		for dn in rn_palaces:
			if RandoQual.can_reach_CrystalHolder(gg, dn) != 1:
				rn_bad += "seed%d:%s " % [si, dn]
		for iid in rn_prog:
			if gg.is_attainable([iid]) != 1:
				rn_bad += "seed%d:%s " % [si, iid]
	check(rn_bad == "", "rn_ solver: 8 seeds x (6 palaces + 16 progression "
		+ "items) all completable %s" % rn_bad)
	# round-trip: generate_for_slot -> sidecars -> RandoData load, with the
	# full debug-lane settings (the R4 stat lanes generate + apply too)
	RandoGen.generate_for_slot(1, 0xC0FFEE, [1, 2], RandoGen.debug_lane_settings())
	SaveGame.file_settings = RandoGen.debug_lane_settings()
	RandoData.load_for_slot(1, 1)
	check(RandoData.active() and int(RandoData.rd("_Rando_Seed")) == 0xC0FFEE,
		"rn_ generated sidecar round-trips through RandoData (quest 1)")
	check(RandoData.spawn_item_override.size() > 50,
		"rn_ item placements land in the spawn override map (%d)"
		% RandoData.spawn_item_override.size())
	# ---- R4 stat lanes (task #203): the live tables under a generated seed.
	# Jitter envelopes derive from the GML: HP/XP ±25% (v0 = max(round(v*.25),
	# 1), min 1, zeros written as 0 — Rando_randomize_enemies:200-218 /
	# Rando_generate:329-355); damage ±10% (:219-244); GM round = BANKER'S.
	var rn_hp_ok := not StatTables.dl_hp.is_empty()
	if rn_hp_ok:
		for hi in StatTables.DL_HP_DEFAULT.size():
			var hd := int(StatTables.DL_HP_DEFAULT[hi])
			var hv := int(StatTables.dl_hp[hi])
			if hd == 0:
				rn_hp_ok = rn_hp_ok and hv == 0
			else:
				var h0: int = maxi(RandoGen._gm_round(hd * 0.25), 1)
				rn_hp_ok = rn_hp_ok and hv >= maxi(hd - h0, 1) and hv <= hd + h0
	check(rn_hp_ok, "rn_ _Enemy_HP apply: all 40 ladder rows inside the "
		+ "GM ±25%% envelope, zeros stay 0 (file_load:144-153, NO fallback)")
	var rn_xp_ok := not StatTables.dl_xp.is_empty()
	if rn_xp_ok:
		for xi in StatTables.DL_XP_DEFAULT.size():
			var xd := int(StatTables.DL_XP_DEFAULT[xi])
			var xv := int(StatTables.dl_xp[xi])
			if xd == 0:
				rn_xp_ok = rn_xp_ok and xv == 0
			else:
				var x0: int = maxi(RandoGen._gm_round(xd * 0.25), 1)
				rn_xp_ok = rn_xp_ok and xv >= maxi(xd - x0, 1) and xv <= xd + x0
	check(rn_xp_ok, "rn_ _XP apply: all 37 ladder rows inside the ±25%% "
		+ "envelope (file_load:184-193)")
	var rn_dmg_ok := not StatTables.enemy_damage.is_empty()
	if rn_dmg_ok:
		for ai in 16:
			for li in 9:
				var dd := CombatData.enemy_damage_default(ai, li + 1)
				var dv := StatTables.enemy_damage_for(ai, li + 1)
				if dd == 0:
					rn_dmg_ok = rn_dmg_ok and dv == 0
				else:
					var d0: int = maxi(RandoGen._gm_round(dd * 0.1), 1)
					rn_dmg_ok = rn_dmg_ok and dv >= maxi(dd - d0, 1) and dv <= dd + d0
	check(rn_dmg_ok, "rn_ _Enemy_Damage apply: 16x9 grid inside the ±10%% "
		+ "envelope (file_load:154-169)")
	# spell costs: generated cells even + strictly decreasing by ≥2 down each
	# column (randomize_spell_costs CASE 3 :86-126); the RE-CLAMP caps even
	# the untouched col 0 at its `_Rando_Cost_Max` 96 (file_load:248-262 —
	# fires under item rando ALONE, the GM quirk)
	var rn_sc_ok := not StatTables.spell_cost.is_empty()
	if rn_sc_ok:
		for ci in range(1, 10):
			var prevc := 999999
			for cj in 9:
				var cv := int(StatTables.spell_cost[ci][cj])
				rn_sc_ok = rn_sc_ok and (cv & 1) == 0 and cv >= 2
				rn_sc_ok = rn_sc_ok and (cj == 0 or cv <= prevc - 2 or cv == 2)
				prevc = cv
		rn_sc_ok = rn_sc_ok and int(StatTables.spell_cost[0][0]) == 96
	check(rn_sc_ok, "rn_ _Spell_Cost apply: even, descending-by-≥2 columns; "
		+ "col-0 240 re-clamped to cap 96 (init_data_spells_1a:105)")
	check(StatTables.spell_cost_for(1, 1) <= 64,
		"rn_ live cast cost: SHIELD@MAG1 <= its cost-max 64 (get_spell_cost:15)")
	# gates OFF -> pristine tables (settings-gated, not row-presence)
	SaveGame.file_settings = {}
	RandoData.load_for_slot(1, 1)
	check(StatTables.dl_hp.is_empty() and StatTables.dl_xp.is_empty()
		and StatTables.spell_cost.is_empty()
		and StatTables.enemy_damage.is_empty(),
		"rn_ settings OFF: same sidecar applies NOTHING (GM settings gates)")
	SaveGame.file_settings = RandoGen.debug_lane_settings()
	RandoData.load_for_slot(1, 2)
	check(RandoData.active()
		and int(RandoData.rd("_Rando_Seed")) == (0xC0FFEE ^ 0xFFFFFFFF),
		"rn_ quest-2 overlay present, seed = q1 ^ $FFFFFFFF")
	# ---- R6b hints (generation side). GM generates hints whenever item
	# rando is on regardless of the hint SETTINGS (Rando_generate:975-981) —
	# the debug-lane seed must carry _Rando_Hint rows.
	RandoData.load_for_slot(1, 1)
	var rn_hc := int(RandoData.rd("_Rando_Hint_Count", 0))
	check(rn_hc >= 1, "rn_ hints generate under item rando (count %d >= 1)" % rn_hc)
	var rn_hint_ok := rn_hc >= 1
	var rn_seed_dks: Array = RandoGen.hint_db().get("seed_dks", [])
	for hi2 in range(1, rn_hc + 1):
		var hddk := str(RandoData.rd("_Rando_Hint%02X_Dialogue_Datakey" % hi2, ""))
		var hdlg := str(RandoData.rd("_Rando_Hint%02X_Dialogue" % hi2, ""))
		# every NPC hint's dk is census-seeded and the reverse rows agree
		# (set_data_1a:177-183); "_Zelda_Hint" rows only under the setting
		rn_hint_ok = rn_hint_ok and rn_seed_dks.has(hddk) \
			and str(RandoData.rd("_Rando_Hint" + hddk, "")) == hdlg \
			and int(RandoData.rd("_Rando_Hint" + hddk + "_Hint_Num", 0)) == hi2 \
			and hdlg != ""
	check(rn_hint_ok, "rn_ every hint row: seed-dk datakey + consistent "
		+ "reverse rows (set_data_1a:177-183)")
	check(RandoData.rd("_Zelda_Hint_Dialogue") == null,
		"rn_ zelda hint absent when the setting is 0 (generate_hints:164)")
	# the ZELDA JUMP-town hint under _Zelda_Hint = 3
	var rn_zset := RandoGen.debug_lane_settings()
	rn_zset["_Zelda_Hint"] = 3
	var rgz := RandoGen.new()
	rgz.apply_settings(rn_zset)
	rgz.generate(1, 0xC0FFEE, rn_sdb)
	var rn_zd := str(rgz.sd_map.get("_Zelda_Hint_Dialogue", ""))
	check(rn_zd.contains("JUMP") and str(rgz.sd_map.get(
			"_Rando_Hint_Zelda_Hint", "")) == rn_zd,
		"rn_ _Zelda_Hint=3 -> the JUMP-town dialogue + the _Zelda_Hint rows "
		+ "(generate_hints:222-289): '%s'" % rn_zd)
	# per-dungeon key totals ride the overlay (port-only rows for hold-Y)
	var rn_kt := 0
	for kd in range(1, 7):
		rn_kt += RandoData.dungeon_key_total(kd)
	check(rn_kt > 0 and RandoData.dungeon_key_total(1) > 0,
		"rn_ _Dungeon<N>_Key_Count overlay rows present (total %d)" % rn_kt)
	# ---- R4f palettes: rows always generate; the runtime splice gates
	var rn_pa = RandoData.rd("_Palette_RandoArea_PalcA_")
	check(rn_pa is Dictionary and Array(rn_pa.get("bgr1", [])).size() == 8
		and Array(rn_pa.get("bgr2", [])).size() == 8
		and str(rn_pa.get("bgr4_b", "")).begins_with("#"),
		"rn_ dungeon area palette row: 8-colour BGR1/BGR2 + the BGR4 B slot")
	var rn_b4v := int(RandoGen._hsv_of(str(rn_pa.get("bgr4_b")))[2])
	check(rn_b4v <= 70,
		"rn_ BGR4 B slot dimmed (value %d, GM clamp [4,64] + rounding)" % rn_b4v)
	var rn_pt: Dictionary = RandoGen.palette_db().get("tiles", {})
	var rn_nd = RandoData.rd("_Palette_Rando_WestA_00")      # by room (:182, :303)
	var rn_used_ok := false
	if rn_nd is Dictionary:
		# JSON numbers arrive as floats; Array.has is type-strict -> int-ify
		for u in Array(rn_pt.get("WestA_000", {}).get("used", [])):
			if int(u) == int(rn_nd.get("col", -1)):
				rn_used_ok = true
	check(rn_used_ok,
		"rn_ non-dungeon row re-rolls a USED census column (WestA_000)")
	var rn_pc = RandoData.rd("_Palette_PC01")
	var rn_cc = RandoData.rd("_Palette_Cucco01")
	check(rn_pc is Dictionary and Array(rn_pc.get("tiers", [])).size() == 3
		and rn_cc is Dictionary and Array(rn_cc.get("tiers", [])).size() == 3,
		"rn_ _Palette_PC01/_Palette_Cucco01: 3 tunic tiers each")
	# runtime splice: fabricated 4x8 table, dungeon lane
	SaveGame.file_settings["_Randomize_Palette"] = 1
	var rn_tbl: Array = []
	for _c4 in 4:
		var rn_col: Array = []
		for _k8 in 8:
			rn_col.append(Color.WHITE)
		rn_tbl.append(rn_col)
	RandoData.apply_palette_rando(rn_tbl, "PalcA_016", {"layers": []})
	check(rn_tbl[0][1] == Color(str(Array(rn_pa.bgr1)[1]))
		and rn_tbl[3][2] == Color(str(rn_pa.bgr4_b)),
		"rn_ dungeon splice: cols 0/1 replaced + BGR4 shade patched")
	# p_Room_Start_palette_rando.gml:6 asks g.RandoPalette_state, not the file
	RandoData.set_state("palette", 0)
	var rn_tbl2: Array = [[Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE,
		Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]]
	RandoData.apply_palette_rando(rn_tbl2, "PalcA_016", {"layers": []})
	check(rn_tbl2[0][0] == Color.WHITE,
		"rn_ palette splice gates on RandoPalette_state (0 = untouched)")
	SaveGame.file_settings = RandoGen.debug_lane_settings()
	if rn_d != null:
		rn_d.remove("save_1_Rando_Data.txt")
		rn_d.remove("save_1_RandoDungeonTilesetData.txt")
		rn_d.remove("save_1_Rando_Spoiler.txt")
	SaveGame.file_settings = {}
	RandoData.clear()

	# ---- R5 S3: dungeon tilesets + wall styles (task #207;
	# Rando_randomize_dungeon_tilesets.gml, R5_STRUCTURAL_PLAN S3) -----------
	print("\n[R5 S3 dungeon-tileset rando]")
	# RandoData sidecar consumers (direct-injection lane), with
	# global.RandoDungeonTilesets_enabled as scene_enter_add_tiles.gml:346 asks
	RandoData.set_state("tilesets", 1)
	RandoData.overlay = {"_Rando_Seed": 1}
	RandoData.tileset = {
		"_Rando_Tileset_ts_DungeonA01": 6,             # GM INT bg-id shape
		"_Rando_Tileset_ts_DungeonB01": "ts_DungeonAlt03",  # port name shape
		"_WallStyle01PalcA_000": {"w": 2, "h": 1, "sheets": ["ts_WallStyle01_01"],
			"cells": [56, 0]},
		"_WallStyle01PalcA_000BG0201, FGWALL01_01": 1,
		"_WallStyle02PalcB_000": "541 6 5 ..."}        # GM ds_grid_write STRING
	check(RandoData.dungeon_tilesets_active(),
		"r5t_ swap rows present -> active (the row-presence enabled gate)")
	check(RandoData.dungeon_tileset_swap("ts_DungeonA01") == "ts_Cave01"
			and RandoData.dungeon_tileset_swap("ts_DungeonB01") == "ts_DungeonAlt03"
			and RandoData.dungeon_tileset_swap("ts_DungeonC01") == "ts_DungeonC01",
		"r5t_ swap: GM int id -> name, port name passthrough, absent = identity")
	check(RandoData.wall_style_marker(1, "PalcA_000", "BG0201, FGWALL01_01")
			and not RandoData.wall_style_marker(2, "PalcA_000", "BG0201, FGWALL01_01"),
		"r5t_ marker gate keys style+file+FULL layer name (:346/:354)")
	check(RandoData.wall_style_grid(1, "PalcA_000").get("cells", [])[0] == 56
			and RandoData.wall_style_grid(2, "PalcB_000").is_empty(),
		"r5t_ grid rows: port dict dialect parses; GM ds_grid_write string "
		+ "-> {} (recorded deviation: the port stores the walls as JSON)")
	RandoData.clear()
	check(not RandoData.dungeon_tilesets_active(),
		"r5t_ clear() drops the tileset sidecar (leak-free)")
	# _ws2_part edge-mask mapping (:629-698)
	check(RandoGen._ws2_part(0, 0, 1, 1) == 0
			and RandoGen._ws2_part(0, 0, 3, 1) == 2
			and RandoGen._ws2_part(2, 0, 3, 1) == 1
			and RandoGen._ws2_part(1, 0, 3, 1) == 3
			and RandoGen._ws2_part(0, 0, 1, 3) == 8
			and RandoGen._ws2_part(0, 2, 1, 3) == 4
			and RandoGen._ws2_part(0, 1, 1, 3) == 12,
		"r5t_ part mask: single 0; thin row 2/3/1; thin column 8/12/4")
	check(RandoGen._ws2_part(0, 0, 3, 3) == 10
			and RandoGen._ws2_part(2, 0, 3, 3) == 9
			and RandoGen._ws2_part(0, 2, 3, 3) == 6
			and RandoGen._ws2_part(2, 2, 3, 3) == 5
			and RandoGen._ws2_part(1, 0, 3, 3) == 8
			and RandoGen._ws2_part(1, 2, 3, 3) == 4
			and RandoGen._ws2_part(0, 1, 3, 3) == 2
			and RandoGen._ws2_part(2, 1, 3, 3) == 1
			and RandoGen._ws2_part(1, 1, 3, 3) == 16,
		"r5t_ part mask: corners 10/9/6/5, edges 8/4/2/1, interior 16")
	# wall-style synthesis on a fixture census (8x8, a 4x3 wall block)
	var r5_grid := PackedByteArray()
	r5_grid.resize(64)
	var r5_codes := [[10, 8, 8, 9], [2, 16, 16, 1], [6, 4, 4, 5]]
	for r5r in 3:
		for r5c in 4:
			r5_grid[(2 + r5r) * 8 + 2 + r5c] = r5_codes[r5r][r5c]
	RandoGen._wall_db = {"PalcA_000": {"w": 8, "h": 8, "xl": 2, "xr": 6,
		"yt": 2, "yb": 5, "layers": ["BG0201, FGWALL01_01"],
		"grid": Marshalls.raw_to_base64(r5_grid)}}
	RandoGen._wall_db_loaded = true
	var r5g := RandoGen.new()
	r5g._srand(0xABCD)
	r5g._wall_style1("_PalcA_", 48)
	var r5w1: Dictionary = r5g.tileset_map.get("_WallStyle01PalcA_000", {})
	var r5w1_ok := not r5w1.is_empty() \
		and int(r5g.tileset_map.get("_WallStyle01PalcA_000BG0201, FGWALL01_01", 0)) == 1
	if r5w1_ok:
		var r5cells: Array = r5w1.get("cells", [])
		for r5i in 64:
			var r5v := int(r5cells[r5i])
			if r5_grid[r5i]:                # every wall cell styled, bank offset
				r5w1_ok = r5w1_ok and r5v >= 256 + 48 and r5v <= 256 + 48 + 46
			else:                           # non-wall cells untouched
				r5w1_ok = r5w1_ok and r5v == 0
	check(r5w1_ok, "r5t_ style-01: marker + all 12 wall cells restyled into "
		+ "the offset bank window, non-wall cells zero (:271-357)")
	var r5g2 := RandoGen.new()
	r5g2._srand(0xABCD)
	r5g2._wall_style1("_PalcA_", 48)
	check(JSON.stringify(r5g2.tileset_map) == JSON.stringify(r5g.tileset_map),
		"r5t_ style-01 determinism: same seed -> identical grid")
	var r5g3 := RandoGen.new()
	r5g3._srand(0x1234)
	r5g3._wall_style2("_PalcA_")
	var r5w2: Dictionary = r5g3.tileset_map.get("_WallStyle02PalcA_000", {})
	var r5w2_ok := not r5w2.is_empty()
	if r5w2_ok:
		var r5vals := RandoGen.WALL2_TSRC.values()
		var r5cells2: Array = r5w2.get("cells", [])
		for r5i2 in 64:
			var r5v2 := int(r5cells2[r5i2])
			if r5_grid[r5i2] == 0:
				r5w2_ok = r5w2_ok and r5v2 == 0
			elif r5v2:                      # missing table combos stay 0 (val)
				r5w2_ok = r5w2_ok and r5vals.has(r5v2 - 256) and (r5v2 >> 8) in [1, 2, 3]
	check(r5w2_ok, "r5t_ style-02: blocks restyle only wall cells, every value "
		+ "from the WALL2 part table, sheets 1..3 (:541-707)")
	RandoGen._wall_db = {}
	RandoGen._wall_db_loaded = false
	# generator head: pool shuffle rows (:1-54) + determinism
	var r5h := RandoGen.new()
	r5h.quest_num = 1
	r5h.seed_val = 0xC0FFEE
	r5h.randomize_dungeon_tilesets()
	var r5rows := {}
	for r5k in r5h.tileset_map:
		if str(r5k).begins_with("_Rando_Tileset_"):
			r5rows[r5k] = int(r5h.tileset_map[r5k])
	var r5pool := RandoGen.TS_POOL_CANON.duplicate()
	r5pool.append_array(RandoGen.TS_POOL_EXTRA)
	var r5head_ok := r5rows.size() == 7
	var r5seen := {}
	for r5cn in RandoGen.TS_POOL_CANON:
		var r5v3 := int(r5rows.get("_Rando_Tileset_"
			+ str(RandoGen.BG_TS_NAME[r5cn]), -1))
		r5head_ok = r5head_ok and r5pool.has(r5v3) and not r5seen.has(r5v3)
		r5seen[r5v3] = 1
	check(r5head_ok, "r5t_ head: 7 canonical rows, 7 DISTINCT picks from the "
		+ "16-pool {A-G, Alt01-08, Cave} (:47-54)")
	var r5h2 := RandoGen.new()
	r5h2.quest_num = 1
	r5h2.seed_val = 0xC0FFEE
	r5h2.randomize_dungeon_tilesets()
	var r5h3 := RandoGen.new()
	r5h3.quest_num = 1
	r5h3.seed_val = 0xBEEF01
	r5h3.randomize_dungeon_tilesets()
	check(JSON.stringify(r5h2.tileset_map) == JSON.stringify(r5h.tileset_map)
			and JSON.stringify(r5h3.tileset_map) != JSON.stringify(r5h.tileset_map),
		"r5t_ phase determinism: same seed identical, different seed differs")
	# full-slot integration: the sidecar now carries REAL rows (the "{}" stub
	# is gone) and the loader swap lane repaints a palace from the new bank
	RandoGen.generate_for_slot(1, 0xC0FFEE, [1], RandoGen.debug_lane_settings())
	SaveGame.file_settings = RandoGen.debug_lane_settings()
	RandoData.load_for_slot(1, 1)
	check(RandoData.dungeon_tilesets_active(),
		"r5t_ generate_for_slot writes real tileset sidecar rows (was the R1 "
		+ "'{}' stub); load_for_slot picks them up")
	TileDB.build()
	RandoData.tileset = {"_Rando_Tileset_ts_DungeonA01": 6}   # A01 -> Cave01
	var r5scene := SceneLoader.build_scene("PalcA_016")
	var r5cave_sid := int(TileDB._scene_ids.get("ts_Cave01", -99))
	var r5swapped := false
	if r5scene != null:
		for r5ch in r5scene.get_children():
			if r5ch is TileMapLayer:
				for r5cell in (r5ch as TileMapLayer).get_used_cells():
					if (r5ch as TileMapLayer).get_cell_source_id(r5cell) == r5cave_sid:
						r5swapped = true
						break
			if r5swapped:
				break
		r5scene.free()
	check(r5swapped, "r5t_ loader: PalcA_016 rebuilt with ts_DungeonA01 "
		+ "swapped to ts_Cave01 — Cave cells painted (:391-394)")
	if rn_d != null:
		rn_d.remove("save_1_Rando_Data.txt")
		rn_d.remove("save_1_RandoDungeonTilesetData.txt")
		rn_d.remove("save_1_Rando_Spoiler.txt")
	SaveGame.file_settings = {}
	RandoData.clear()

	# ---- R5 S4: dungeon locations + boss (task #207;
	# Rando_generate.gml:363-838, R5_STRUCTURAL_PLAN S4) --------------------
	print("\n[R5 S4 dungeon locations + boss rando]")
	check(RandoGen.hex_even(15460) == "3C64" and RandoGen.hex_even(5) == "05"
			and RandoGen.hex_even(256) == "0100",
		"r5d_ hex_even = GM hex_str (even-length uppercase pad)")
	var r5pc := RandoGen._palace_cells()
	check(r5pc.size() == 7 and r5pc.has("_Parapa_Palace")
			and r5pc.has("_Great_Palace")
			and int(r5pc["_Parapa_Palace"].owrc) == ((60 << 8) | 100),
		"r5d_ palace cells: all 7 shuffle-list palaces resolved from "
		+ "ow_world (Parapa @ cell 100,60 -> owrc $3C64)")
	var r5g4 := RandoGen.new()
	r5g4.quest_num = 1
	r5g4.seed_val = 0xC0FFEE
	r5g4.randomize_dungeon_locations(rn_sdb)
	var r5A := {}
	for r5k4 in r5g4.sd_map:
		if str(r5k4).begins_with("_Dungeon_Rando") and str(r5k4).ends_with("A"):
			r5A[r5k4] = str(r5g4.sd_map[r5k4])
	var r5names := []
	for d5 in RandoGen.DUNGEONS:
		r5names.append(str(d5.name))
	var r5perm_ok := r5A.size() == 7
	var r5vals := {}
	for r5k5 in r5A:
		r5perm_ok = r5perm_ok and r5names.has(r5A[r5k5]) \
			and not r5vals.has(r5A[r5k5])
		r5vals[r5A[r5k5]] = 1
	check(r5perm_ok, "r5d_ locations: 7 `_Dungeon_RandoXA` rows form a "
		+ "permutation of the 7 palaces (:476)")
	# find a displaced pair and pin its row families
	var r5d1 := ""
	var r5d2 := ""
	for d6 in RandoGen.DUNGEONS:
		var an := str(r5g4.sd_map.get("_Dungeon_Rando" + str(d6.name) + "A", ""))
		if an != "" and an != str(d6.name):
			r5d2 = str(d6.name)             # content dungeon (area2)
			r5d1 = an                       # location identity (area1)
			break
	check(r5d1 != "", "r5d_ seed $C0FFEE displaces at least one palace "
		+ "(%s's slot holds %s)" % [r5d1, r5d2])
	if r5d1 != "":
		var r5dd1 := r5g4._dungeon_by_name(r5d1)
		var r5dd2 := r5g4._dungeon_by_name(r5d2)
		var r5owrc1 := int(r5pc[r5d1].owrc)
		var r5boss2 := str(r5dd2.boss)      # a room OF area2
		check(int(r5g4.sd_map.get(r5boss2 + "_OWRC", -1)) == r5owrc1
				and str(r5g4.sd_map.get(r5boss2 + "_Dungeon_Name", "")) == r5d1,
			"r5d_ area2 rooms carry the LOCATION identity (`_OWRC` = "
			+ "owrc1, `_Dungeon_Name` = name1; :482-494)")
		var r5acc2: Array = r5pc[r5d2].access_rm
		var r5row1 := str(r5g4.sd_map.get(
			"%s01_Exit" % RandoGen.hex_even(r5owrc1), ""))
		var r5row8 := str(r5g4.sd_map.get(
			"%s08_Exit" % RandoGen.hex_even(r5owrc1), ""))
		check(r5row1 == str(r5acc2[0]) and r5row8 == str(r5acc2[2]),
			"r5d_ OW rewire: bit 01 = area2 slot 0; bit 08 = area2 slot 2 "
			+ "(the ^12 vertical flip, :495-509)")
		var r5ent_exit := ""                # an area2 exit whose goto leaves
		for r5rm in rn_sdb.get("rooms", {}):
			if not str(r5rm).begins_with(str(r5dd2.area)):
				continue
			for r5x in rn_sdb.rooms[r5rm].get("exits", []):
				if str(r5x.get("goto", "")) == "OW":
					r5ent_exit = str(r5x.name)
					break
			if r5ent_exit != "":
				break
		check(r5ent_exit != "" and str(r5g4.sd_map.get(
				r5ent_exit + "_goto_reen", ""))
				== "_OvrwA_" + RandoGen.hex_even(r5owrc1)
				and int(r5g4.sd_map.get(r5ent_exit + "_OWRC", -1)) == r5owrc1,
			"r5d_ interior entrance exits return to owrc1 "
			+ "(`_OvrwA_` goto_reen + `_OWRC`; :510-537)")
		check(not r5g4.sd_map.has("_PalcG_3600_goto_reen")
				and not r5g4.sd_map.has("_PalcG_3600_OWRC"),
			"r5d_ the way out of the end game stays "
			+ "(_Rando_Safe, rm_data_init_Palc_G.gml:1412)")
	var r5g5 := RandoGen.new()
	r5g5.quest_num = 1
	r5g5.seed_val = 0xC0FFEE
	r5g5.randomize_dungeon_locations(rn_sdb)
	check(JSON.stringify(r5g5.sd_map) == JSON.stringify(r5g4.sd_map),
		"r5d_ locations determinism: same seed -> identical rows")
	# boss shuffle, chained on the locations rows (:600-608)
	r5g4.randomize_dungeon_boss(rn_sdb)
	var r5c := ""
	var r5b := ""
	for d7 in RandoGen.DUNGEONS.slice(0, 6):
		var bsc := str(d7.boss)
		var rnd := str(r5g4.sd_map.get("_Boss_Scene_Name" + bsc + "_Randomized", ""))
		if rnd != "" and rnd != bsc:
			r5b = bsc
			r5c = rnd
			break
	check(r5c != "", "r5d_ boss: at least one arena swapped (%s -> %s)"
		% [r5b, r5c])
	if r5c != "":
		var r5bd := {}
		for d8 in RandoGen.DUNGEONS:
			if str(d8.boss) == r5b:
				r5bd = d8
		check(str(r5g4.sd_map.get("_Boss_Scene_Name" + r5c + "_Normal", ""))
				== r5b
				and int(r5g4.sd_map.get(r5c + "_Dungeon_Num", -1))
				== int(r5bd.num)
				and str(r5g4.sd_map.get(r5c + "_Scene_Name", "")) == r5b,
			"r5d_ c-arena identity rows: `_Normal` reverse + b's dungeon "
			+ "num + `_Scene_Name` (:752-757)")
		var r5spl := str(r5g4.sd_map.get(r5c + "10_goto_reen", ""))
		var r5b2b := RandoGen._exit_goto(rn_sdb, r5b + "20")
		check((r5spl == "OW" and r5g4.sd_map.has(r5c + "10_OWRC"))
				or r5spl != "",
			"r5d_ boss-exit splice: `<c>10_goto_reen` + the _OvrwA_/OWRC "
			+ "branch (:771-781)")
		check(str(r5g4.sd_map.get(r5c + "20_goto_reen", "")) == r5b2b
				and str(r5g4.sd_map.get(r5b2b + "_goto_reen", "")) == r5c + "20",
			"r5d_ arena-entrance splice is bidirectional (:782-783)")
		check(str(r5g4.sd_map.get(r5c + "_Music", "")) != "",
			"r5d_ c-arena carries b's boss music row (:784-788)")
		# consumer: the reskin lane collapses the arena's dungeon banks to
		# the HOST palace's canonical tileset (scene_enter_add_tiles:34 +
		# :362-390 via `_Boss_Scene_Name<rm>_Normal`)
		RandoData.overlay = {"_Boss_Scene_Name_PalcA_D_Normal": "_PalcB_14"}
		var r5rs := SceneLoader.build_scene("PalcA_012", "_PalcA_D")
		var r5b01 := int(TileDB._scene_ids.get("ts_DungeonB01", -99))
		var r5resk := false
		if r5rs != null:
			for r5ch2 in r5rs.get_children():
				if r5ch2 is TileMapLayer:
					for r5cl in (r5ch2 as TileMapLayer).get_used_cells():
						if (r5ch2 as TileMapLayer).get_cell_source_id(r5cl) == r5b01:
							r5resk = true
							break
				if r5resk:
					break
			r5rs.free()
		check(r5resk, "r5d_ loader reskin: PalcA's arena rebuilt with "
			+ "ts_DungeonB01 cells under a `_Normal` -> _PalcB_14 row")
		RandoData.clear()

	# ---- R5 S5: town locations (task #207; Rando_randomize_town_locations,
	# R5_STRUCTURAL_PLAN S5; census = data/town_rando.json) -----------------
	print("\n[R5 S5 town location rando]")
	var r5tdb := RandoGen.town_db()
	var r5tt: Dictionary = r5tdb.get("towns", {})
	check(r5tt.size() == 9 and r5tt.has("_Bulblin")
			and int(r5tt["_Rauru"].owrc) == 23894
			and int(r5tt["_Saria"].owrc) == 32816,
		"r5t_ town_db: 9 towns; owrc == the OW data file `_OWRC_<town>01` "
		+ "rows (Rauru $5D56; Saria's 01 cell, not the row-130 bridge cell)")
	check(str(r5tt["_Ruto"].backside.D) == "_TownA_310"
			and str(r5tt["_Nabooru"].backside.D) == "_TownA_1910"
			and str(r5tt["_Rauru"].backside.D) == str(r5tt["_Rauru"].backside.B),
		"r5t_ backside D idioms: Ruto/Nabooru preserve the outer-scene D "
		+ "(Town_A:104/:785); elsewhere D aliases B (`_exit2 = _exit`)")
	var r5tll: Array = r5tdb.get("landlocked", [])
	check(r5tll.size() == 13 and r5tll.has("_TownA_3") and r5tll.has("_TownA_B2"),
		"r5t_ landlocked census: 13 rooms (the Ruto bridge, the street "
		+ "outers, the 6 fast-travel basements)")
	var r5tg := RandoGen.new()
	r5tg.quest_num = 1
	r5tg.seed_val = 0xC0FFEE
	r5tg.randomize_town_locations(rn_sdb)
	var r5tperm := true
	var r5tseen := {}
	for r5tn in ["_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru", "_Darunia",
			"_New_Kasuto", "_Old_Kasuto"]:
		var r5tv := str(r5tg.sd_map.get("_Town_Rando" + r5tn + "A", ""))
		r5tperm = r5tperm and r5tv != "" and not r5tseen.has(r5tv)
		r5tseen[r5tv] = 1
	check(r5tperm and not r5tseen.has("_Bulblin"),
		"r5t_ 8 `_Town_Rando<t>A` rows form a permutation (no _Bulblin; "
		+ ":21-49, self-pairs still author A/B)")
	# the rows of the original's own $C0FFEE world (scripts/rando_oracle):
	# Saria in New Kasuto's place, New Kasuto in Ruto's, Nabooru in Mido's ...
	check(int(r5tg.sd_map.get("_TownA_501_Open", -1)) == 0,
		"r5t_ ft door CLOSES when the slot town has no basement lift "
		+ "(Saria at New Kasuto's slot; :184)")
	check(str(r5tg.sd_map.get("_TownA_1203_goto_reen", "")) == "_TownA_B680"
			and int(r5tg.sd_map.get("_TownA_1203_Open", -1)) == 1
			and str(r5tg.sd_map.get("_TownA_B680_goto_reen", "")) == "_TownA_1203",
		"r5t_ ft splice bidirectional + opens: New Kasuto's door <-> "
		+ "Ruto's basement lift (:178-180)")
	check(str(r5tg.sd_map.get("_TownA_1A_FileName_Quest01", "")) == "TownA_028",
		"r5t_ NEW-KASUTO special: its right-end room file -> TownA_028 (:420-429)")
	check(str(r5tg.sd_map.get("_TownA_46_FileName_Quest01", "")) == "TownA_086"
			and str(r5tg.sd_map.get("_TownA_42_FileName_Quest01", "")) == "TownA_069"
			and str(r5tg.sd_map.get("_TownA_49_FileName_Quest01", "")) == "TownA_069"
			and str(r5tg.sd_map.get("_TownA_4C_FileName_Quest01", "")) == "TownA_065",
		"r5t_ street-file swap table, by room (:291-338)")
	check(str(r5tg.sd_map.get("803001_Exit", "")) == "_TownA_1110"
			and str(r5tg.sd_map.get("803008_Exit", "")) == "_TownA_1110"
			and str(r5tg.sd_map.get("4B2A01_Exit", "")) == "_TownA_1220"
			and str(r5tg.sd_map.get("4B2A02_Exit", "")) == "_TownA_1A10",
		"r5t_ OW rewire RAW-bit rows (NO ^12 flip): Ruto's cell opens "
		+ "into New Kasuto's two ends (:462-490)")
	check(int(r5tg.sd_map.get("_TownA_1110_OWRC", -1)) == 32816
			and str(r5tg.sd_map.get("_TownA_1110_goto_reen", "")) == "_OvrwA_8030",
		"r5t_ 2x2 end grid: a t2 end whose t1 twin went OW gets `_OWRC` = "
		+ "owrc1 + the `_OvrwA_` goto (:491-518)")
	check(str(r5tg.sd_map.get("_TownA_1910_goto_reen", "")) == "_TownA_4620"
			and str(r5tg.sd_map.get("_TownA_4620_goto_reen", "")) == "_TownA_1910",
		"r5t_ backside 4-way dir splice: Nabooru's D <-> the street's B "
		+ "(:345-354)")
	check(str(r5tg.sd_map.get("_TownA_610_goto_reen", "")) == "_TownA_F20"
			and str(r5tg.sd_map.get("_TownA_F20_goto_reen", "")) == "_TownA_610",
		"r5t_ 2x2 end grid interior pair splices bidirectionally "
		+ "(Saria's left goto <-> its new neighbour; :503-507)")
	check(int(r5tg.sd_map.get("_TownA_12_OWRC", -1)) == 19242
			and str(r5tg.sd_map.get("_TownA_12_Overworld_Town_Name", "")) == "_Ruto"
			and not r5tg.sd_map.has("_TownA_19_OWRC"),
		"r5t_ per-room rows: t2 rooms carry owrc1 + the slot town; "
		+ "landlocked rooms skipped (:519-531)")
	var r5tg2 := RandoGen.new()
	r5tg2.quest_num = 1
	r5tg2.seed_val = 0xC0FFEE
	r5tg2.randomize_town_locations(rn_sdb)
	check(JSON.stringify(r5tg2.sd_map) == JSON.stringify(r5tg.sd_map),
		"r5t_ towns determinism: same seed -> identical rows")
	# consumer: the overlay `_Open` read (Exit_construct:43-44 port thread
	# at main._check_exits — the rd() lane it rides)
	RandoData.overlay = {"_TownA_101_Open": 0}
	check(int(RandoData.rd("_TownA_101_Open")) == 0
			and RandoData.rd("_TownA_102_Open") == null,
		"r5t_ overlay `_Open` rd(): row present -> 0/1, absent -> null "
		+ "(the _check_exits gate input)")
	RandoData.clear()

	# ---- R5 S6: OW biome tsrc rando (task #207 dev lane;
	# Rando_randomize_overworld_biomes, R5_STRUCTURAL_PLAN S2) --------------
	print("\n[R5 S6 overworld biome rando]")
	var r5ob := RandoGen.OW_BIOMES
	var r5optin := 0
	for r5bio in r5ob:
		if int(r5bio.rando):
			r5optin += 1
	check(r5ob.size() == 8 and r5optin == 7
			and str(r5ob[7].name) == "_PATH_" and int(r5ob[7].rando) == 0
			and int(r5ob[5].sp) == 45 and int(r5ob[5].t) == 47,
		"r5o_ biome census: 8 registered, 7 opt-in, _PATH_ excluded; "
		+ "_CEMET carries all four tiers (Overworld_Create:274-288)")
	var r5og := RandoGen.new()
	r5og.quest_num = 1
	r5og.seed_val = 0x34337A73
	r5og.randomize_overworld_biomes()
	var r5orow := str(r5og.sd_map.get("_Overworld_TSRC_Randomized", ""))
	var r5omap = JSON.parse_string(r5orow)
	# the row of the original's own world of this seed (scripts/rando_oracle):
	# FIELD->FORES art, DESER->FIELD, CEMET->BEACH, ...
	check(r5omap is Dictionary and r5omap.size() == 16
			and int(r5omap.get("0420", -1)) == 1072
			and int(r5omap.get("0423", -1)) == 1072,
		"r5o_ map: 16 tier keys; FIELD P+Special both -> FORES P "
		+ "(no FORES Special -> the b-Primary default, :28-50)")
	check(int(r5omap.get("0425", -1)) == 1059
			and int(r5omap.get("042F", -1)) == 1089,
		"r5o_ tier matching: DESER Special -> FIELD Special ($0423); "
		+ "CEMET Tertiary -> BEACH P default (no BEACH Tertiary)")
	var r5og2 := RandoGen.new()
	r5og2.quest_num = 1
	r5og2.seed_val = 0x34337A73
	r5og2.randomize_overworld_biomes()
	check(str(r5og2.sd_map.get("_Overworld_TSRC_Randomized", "x")) == r5orow,
		"r5o_ biomes determinism: same seed -> identical row")
	# the consumer remap idiom ((val >> 2) << 2; refresh_tiles:40-47)
	RandoData.overlay = {"_Overworld_TSRC_Randomized": r5orow}
	RandoData.set_state("ow_tsrc", 1)
	RandoData.step_ow_tsrc()                      # Overworld_Step.gml:17
	check(RandoData.ow_tsrc_remap(0x420) == 1072
			and RandoData.ow_tsrc_remap(0x443) == (1069 >> 2) << 2
			and RandoData.ow_tsrc_remap(0x421) == -1,
		"r5o_ remap: keys mask to the base variant ($0439 -> $0438); "
		+ "member VARIANTS ($0421) stay original-biome (GM quirk)")
	# LIVE draw pin: the OW tsrc overlay layer rebuilds with remapped cells
	var r5oroot := Node2D.new()
	SceneLoader._add_ow_tsrc_layer(r5oroot)
	var r5olay: TileMapLayer = null
	for r5och in r5oroot.get_children():
		if r5och.name == "L_OW_TSRC":
			r5olay = r5och
	var r5ocell_ok := false
	if r5olay != null:
		# find any drawn cell whose ORIGINAL bytes were FIELD P (tile 32,
		# tset 4) and confirm it now shows FORES P (tile 48): atlas x/y from
		# the same cols math the loader uses
		var r5of := FileAccess.open("res://data/ow_tile_data/ow_tsrc.json", FileAccess.READ)
		var r5od = JSON.parse_string(r5of.get_as_text())
		var r5ocells := Marshalls.base64_to_raw(str(r5od.get("cells", "")))
		var r5oh := int(r5od.get("h", 256))
		var r5ores: Array = TileDB.resolve("ts_Overworld_1", true)
		var r5ocols := int(r5ores[1])
		for r5oi in range(0, r5ocells.size(), 2):
			if int(r5ocells[r5oi]) == 32 and int(r5ocells[r5oi + 1]) == 4:
				var r5oc := Vector2i((r5oi >> 1) / r5oh, (r5oi >> 1) % r5oh)
				r5ocell_ok = r5olay.get_cell_atlas_coords(r5oc) \
					== Vector2i(48 % r5ocols, 48 / r5ocols)
				break
	r5oroot.queue_free()
	check(r5ocell_ok, "r5o_ LIVE loader: a FIELD-primary OW cell draws FORES "
		+ "art under that row (draw lane only)")
	RandoData.clear()
	check(not RandoData.ow_tsrc_map().is_empty() and RandoData.ow_tsrc_remap(0x420) == 1072,
		"r5o_ a file without the row keeps the last map (file_load.gml:224-231)")
	RandoData.set_state("ow_tsrc", 0)
	RandoData.step_ow_tsrc()
	check(RandoData.ow_tsrc_remap(0x420) == -1, "r5o_ off = identity (Overworld_Step.gml:17)")

	# ---- R5 S1: scene rando (task #207 dev lane;
	# Rando_randomize_scenes, R5_STRUCTURAL_PLAN S1) -----------------------
	print("\n[R5 S1 scene rando]")
	var r5sdb := RandoGen.scene_db()
	var r5sgroups: Array = r5sdb.get("groups", [])
	var r5sshuf := 0
	var r5scov := 0
	for r5sg in r5sgroups:
		var r5sl: Array = r5sg.get("scenes", [])
		if r5sl.size() > 1:
			r5sshuf += 1
			r5scov += r5sl.size()
	check(r5sshuf == 40 and r5scov == 415
			and (r5sdb.get("eligible", []) as Array).size() == 493,
		"r5s_ census: 40 shuffle groups (>1) covering 415 scenes; 493 eligible")
	# known-group membership (the _GLOVE two-JUMP-exit signature)
	var r5sgrp: Array = []
	for r5sg in r5sgroups:
		if "_WestA_8" in (r5sg.get("scenes", []) as Array):
			r5sgrp = r5sg.get("scenes", [])
			break
	check("_PalcB_C" in r5sgrp and "_PalcF_D" in r5sgrp,
		"r5s_ group: _WestA_8, _PalcB_C, _PalcF_D share one group (_GLOVE sig)")
	# class_b / class_d spot pins (verified vs objects.json ancestry)
	# (JSON.parse yields floats -> key by int for membership)
	var r5scb := {}
	for r5x in (r5sdb.get("class_b", []) as Array):
		r5scb[int(r5x)] = true
	var r5scd := {}
	for r5x in (r5sdb.get("class_d", []) as Array):
		r5scd[int(r5x)] = true
	check(r5scb.has(196) and not r5scd.has(196)
			and r5scd.has(25) and not r5scb.has(25)
			and not r5scb.has(151) and not r5scb.has(218),
		"r5s_ class: 196 ElevA in b not d; 25 Boss in d not b; Item/Torch excl")
	# safe_pos + items (hand-verified _WestA_1 tile + _WestA_1A 2-path item)
	var r5ssafe: Dictionary = r5sdb.get("safe_pos", {})
	var r5sitems: Dictionary = r5sdb.get("items", {})
	var r5sw1: Array = r5ssafe.get("_WestA_1", [])
	var r5sw1a: Array = r5sitems.get("_WestA_1A", [])
	check(r5sw1.size() == 1 and int(r5sw1[0][0]) == 560 and int(r5sw1[0][1]) == 152
			and str(r5sw1[0][2]) == "_None" and r5sw1a.size() == 1
			and int(r5sw1a[0]["ord"]) == 1
			and str(r5sw1a[0]["cond"]) == "-_Path:_Exit10_Item01()-_Path:_Exit20_Item01()",
		"r5s_ safe_pos/items: _WestA_1 [560,152,_None]; _WestA_1A item ord1 2-path")
	# generator determinism (same seed -> identical row set)
	var r5sg1 := RandoGen.new()
	r5sg1.quest_num = 1
	r5sg1.seed_val = 0xC0FFEE
	r5sg1.randomize_scenes()
	var r5sg2 := RandoGen.new()
	r5sg2.quest_num = 1
	r5sg2.seed_val = 0xC0FFEE
	r5sg2.randomize_scenes()
	var r5sdet := r5sg1.sd_map.size() == r5sg2.sd_map.size() and not r5sg1.sd_map.is_empty()
	for r5k in r5sg1.sd_map:
		if r5sg2.sd_map.get(r5k) != r5sg1.sd_map[r5k]:
			r5sdet = false
	check(r5sdet, "r5s_ generator determinism: same seed -> identical scene rows")
	# permutation-within-group: every swap value shares its key's group, and
	# the mapping over one group is a bijection
	var r5spfx := "_SceneRando_Scene_Randomized"
	var r5sgi := {}
	for r5i in r5sgroups.size():
		for r5m in (r5sgroups[r5i].get("scenes", []) as Array):
			r5sgi[r5m] = r5i
	var r5ssame := true
	for r5k in r5sg1.sd_map:
		var r5ks := str(r5k)
		if r5ks.begins_with(r5spfx):
			var r5key := r5ks.substr(r5spfx.length())
			if r5sgi.get(r5key) != r5sgi.get(str(r5sg1.sd_map[r5k])):
				r5ssame = false
	check(r5ssame, "r5s_ permutation: every swap value shares its key's group")
	var r5svals := {}
	var r5sbij := true
	for r5m in r5sgrp:
		var r5v = r5sg1.sd_map.get(r5spfx + str(r5m))
		if r5v == null or not (r5v in r5sgrp):
			r5sbij = false
		else:
			r5svals[r5v] = true
	check(r5sbij and r5svals.size() == r5sgrp.size(),
		"r5s_ permutation: the _WestA_8 group maps onto itself (bijection)")
	# scene_swap gate: identity inactive / setting off; row when on
	RandoData.clear()
	SaveGame.file_settings.erase("_Randomize_Scene")
	check(RandoData.scene_swap("_WestA_8") == "_WestA_8",
		"r5s_ scene_swap identity when RandoData inactive")
	RandoData.overlay = {"_SceneRando_Scene_Randomized_WestA_8": "_PalcB_C"}
	check(RandoData.scene_swap("_WestA_8") == "_WestA_8",
		"r5s_ scene_swap identity when _Randomize_Scene off (absent = 0)")
	SaveGame.file_settings["_Randomize_Scene"] = 1
	RandoData.set_state("scenes", 1)              # global.SceneRando_enabled, g_Room_Start.gml:141
	check(RandoData.scene_swap("_WestA_8") == "_PalcB_C"
			and RandoData.scene_swap("_WestA_9") == "_WestA_9",
		"r5s_ scene_swap: row when on; identity for an unswapped rm")
	RandoData.clear()
	SaveGame.file_settings.erase("_Randomize_Scene")

	_rando_state_checks()
	_w1d_layer_checks()
	_w1d_payout_checks()
	_w2b_checks()
	_r2_checks()
	_w2e_checks()
	_rb_checks()
	# group queries need a running tree: the PC-projectile room-change free
	# runs on the first frame, then the token prints
	call_deferred("_w1d_tree_checks_and_finish")


## W5-MAIN: burnables order, Eyenocc leg pause, game-over xp, pause gate.


## A seed builds the world the original game (1.7.12.0) builds from it. rando_gm_worlds.json
## comes out of the original itself (scripts/rando_oracle/README.md): the md5 of each group of
## rows of 6 worlds, the puzzles of 36 file starts, its dice and its colour functions.
func _seeds_checks() -> void:
	print("\n[seeds of the original]")
	var fix: Dictionary = SceneLoader.load_json("res://tests/rando_gm_worlds.json")
	var bad: Array = []
	for sd in fix.dice:
		var want: Dictionary = fix.dice[sd]
		var roll := {"random1": func(_i): return GmEngineRng.random(1.0),
			"irandomN": func(i): return GmEngineRng.irandom(i),
			"irandom_big": func(_i): return GmEngineRng.irandom(2147483646),
			"irandom_range": func(_i): return GmEngineRng.irandom_range(-5, 9),
			"choose5": func(_i): return GmEngineRng.choose([0, 1, 2, 3, 4])}
		for k in roll:
			GmEngineRng.set_seed(int(sd))
			for i in want[k].size():
				if absf(float(roll[k].call(i)) - float(want[k][i])) > 1e-15:
					bad.append("%s %s %d" % [sd, k, i])
		GmEngineRng.set_seed(int(sd))
		var l := range(23)
		GmEngineRng.shuffle(l)
		l.append(GmEngineRng.irandom(2147483646))
		for i in 24:
			if int(want.shuffle23[i]) != l[i]:
				bad.append("%s shuffle %d" % [sd, i])
	check(fix.dice.size() == 4 and bad.is_empty(), "seeds_ the dice of 4 seeds: random, irandom, irandom_range, choose, ds_list_shuffle %s" % [bad.slice(0, 4)])

	bad = []
	for r in fix.hsv_of:
		var h := RandoGen._hsv_of("#%02X%02X%02X" % [int(r[0]), int(r[1]), int(r[2])])
		if int(h[0]) != int(r[3]) or int(h[1]) != int(r[4]) or int(h[2]) != int(r[5]):
			bad.append([r, h])
	for r in fix.make_hsv:
		var c := Color(RandoGen._make_hsv(int(r[0]), int(r[1]), int(r[2])))
		if c.r8 != int(r[3]) or c.g8 != int(r[4]) or c.b8 != int(r[5]):
			bad.append([r, c.to_html(false)])
	check(fix.hsv_of.size() == 30 and fix.make_hsv.size() == 30 and bad.is_empty(),
		"seeds_ colour_get_hue/saturation/value and make_colour_hsv, 60 samples %s" % [bad.slice(0, 3)])

	var keep := [SaveGame.quest_num, SaveGame.quests, SaveGame.boulder_order, SaveGame.boulder_dialogue,
		SaveGame.spell_sequences, SaveGame.spell_hylian, SaveGame.file_settings]
	bad = []
	for line in fix.starts:
		var w: PackedStringArray = line.split("|")
		SaveGame.quest_num = int(w[0])
		SaveGame.quests = {}
		SaveGame.boulder_order = []
		SaveGame.spell_sequences = keep[4].duplicate()
		SaveGame.spell_sequences.clear()
		SaveGame.file_settings = {"_Randomize_Item_Locations" if w[2] == "3" else "_Randomize_XP": 1}
		SaveGame.file_start_puzzles(int(w[1]), true)
		var got := "%s|%s|%s|%s|" % [w[0], w[1], w[2], SaveGame.quests["_Target_Game_Order"]]
		for n in SaveGame.boulder_order:
			got += "%d," % n
		for i in 3:
			got += "|"
			for b in SaveGame.spell_sequences[i]:
				got += "%02X" % int(b)
			got += ":" + " ".join(SaveGame.spell_hylian[i])
		if got != line:
			bad.append(got)
	check(fix.starts.size() == 36 and bad.is_empty(),
		"seeds_ file start: boulder circle, spell sequences, tablet words and target game of 36 starts %s" % [bad.slice(0, 1)])
	SaveGame.quest_num = keep[0]
	SaveGame.quests = keep[1]
	SaveGame.boulder_order = keep[2]
	SaveGame.boulder_dialogue = keep[3]
	SaveGame.spell_sequences = keep[4]
	SaveGame.spell_hylian = keep[5]
	SaveGame.file_settings = keep[6]

	var spawn_db = SceneLoader.load_json("res://data/spawns.json")
	for wd in fix.worlds:
		var g := RandoGen.new()
		g.apply_settings(wd.settings)
		g.generate(int(wd.quest), int(wd.seed), spawn_db)
		var got := _seeds_groups(g)
		bad = []
		for grp in wd.groups:
			if [int(wd.groups[grp][0]), wd.groups[grp][1]] != got.get(grp):
				bad.append("%s: the original has %s, here %s" % [grp, wd.groups[grp], got.get(grp)])
		check(wd.groups.size() == 8 and got.size() == 8 and bad.is_empty(),
			"seeds_ quest %d, seed $%08X: the original's world, row for row %s" % [int(wd.quest), int(wd.seed), bad])


## The rows of a generated world by group -> [count, md5], as make_fixture.py makes them.
func _seeds_groups(g: RandoGen) -> Dictionary:
	var rows := {"palettes": {}, "walls": {}}
	var room := RegEx.create_from_string("^(_(WestA|EastA|DthMt|MazIs|Palc[A-H]|Town[AB])_|[0-9A-F]{6}_Exit$)")
	var own := RegEx.create_from_string("_Version$|^_Dungeon\\d\\d_Key_Count$")      # the port's own rows
	for k: String in g.sd_map:
		var v = g.sd_map[k]
		if k.begins_with("_Palette_"):
			_seeds_palette(rows.palettes, k, JSON.parse_string(v) if v is String else v)
			continue
		if own.search(k) != null:
			continue
		var grp := "rooms" if room.search(k) != null else "items"
		for pre in [["_Randomize_Enemy", "enemies"], ["_Enemy_", "ladders"], ["_XP", "ladders"],
				["_Level_Cost", "ladders"], ["_Spell_Cost", "ladders"], ["_Rando_Hint", "hints"],
				["_Zelda_Hint", "hints"], ["_SceneRando", "scenes"]]:
			if k.begins_with(pre[0]):
				grp = pre[1]
				break
		if not rows.has(grp):
			rows[grp] = {}
		rows[grp][k] = _seeds_canon(v)
	var grid := RegEx.create_from_string("^_WallStyle\\d\\d\\w{5}_\\d{3}$")
	var bg := {"ts_WallStyle01_01": 38, "ts_Man_made_6a_WRB": 19, "ts_Man_made_7a_WRB": 20, "ts_Man_made_8a_HMS": 21}
	for k: String in g.tileset_map:
		var v = g.tileset_map[k]
		if grid.search(k) != null:
			var cells := PackedStringArray([str(int(v.w)), str(int(v.h))])
			for c in v.cells:
				cells.append(str((bg[v.sheets[int(c) >> 8]] << 8 | (int(c) & 255)) if int(c) else 0))
			rows.walls[k] = ",".join(cells).md5_text()
		elif not k.begins_with("_WallStyle"):       # names of layers
			rows.walls[k] = _seeds_canon(v)
	var out := {}
	for grp in rows:
		var keys: Array = rows[grp].keys()
		keys.sort()
		var lines := PackedStringArray()
		for k in keys:
			lines.append("%s=%s" % [k, rows[grp][k]])
		out[grp] = [lines.size(), "\n".join(lines).md5_text()]
	return out


func _seeds_canon(v: Variant) -> String:
	if v is String:
		return _seeds_canon(JSON.parse_string(v)) if v.left(1) in ["{", "["] else v
	if v is Dictionary:
		var keys: Array = v.keys()
		keys.sort()
		return "{" + ",".join(keys.map(func(k): return "%s:%s" % [k, _seeds_canon(v[k])])) + "}"
	if v is Array:
		return "[" + ",".join(v.map(_seeds_canon)) + "]"
	return str(int(v))


func _seeds_palette(out: Dictionary, k: String, v: Dictionary) -> void:
	var up := func(l: Array) -> String: return ",".join(l.map(func(c): return str(c).to_upper()))
	if v.has("tiers"):
		out[k] = "/".join(v.tiers.map(up))
	elif k.begins_with("_Palette_RandoArea_"):
		out["area_" + k.substr(19, 6)] = up.call(v.bgr1 + v.bgr2 + [v.bgr4_b])
	elif not v.has("area"):
		out[k.trim_prefix("_Palette_Rando")] = "%d,%s" % [int(v.col), up.call(v.pal)]


func _w5m_checks() -> void:
	print("== W5-MAIN: burnable order, Eyenocc legs, game-over xp ==")
	# BurnableMgr_update.gml:41 walks dg_Burnable from _COUNT-1 down. Two fires,
	# each with ONE unlit neighbour (one irandom(1) each, :104): the first draw
	# belongs to the NEWER fire, and `!irandom(1)` lights on a 0.
	var order_ok := true
	var seen := {}
	for sd in 24:
		var tw := TileWorld.new()
		tw.w = 16
		tw.h = 16
		tw.solid = PackedInt32Array()
		tw.solid.resize(256)
		tw.burn = PackedInt32Array()
		tw.burn.resize(256)
		for c in [Vector2i(3, 3), Vector2i(4, 3), Vector2i(10, 10), Vector2i(11, 10)]:
			tw.burn[c.y * 16 + c.x] = 1
		tw.ignite(3, 3)                        # older
		tw.ignite(10, 10)                      # newer
		for f in tw._fires:
			f.cnt = 100
			f.spread = 0
		GmEngineRng.set_seed(sd)
		var d1 := GmEngineRng.irandom(1)
		var d2 := GmEngineRng.irandom(1)
		GmEngineRng.set_seed(sd)
		tw.tick_burnables([])
		var newer_lit := tw.burn_val(11, 10) == 0
		order_ok = order_ok and newer_lit == (d1 == 0)
		if d1 == 1:                            # no ignition draws in between
			order_ok = order_ok and (tw.burn_val(4, 3) == 0) == (d2 == 0)
		seen[[d1, d2]] = true
		tw.free()
	check(order_ok and seen.size() == 4,
		"w5m_ burnables: the newest fire rolls its spread first (BurnableMgr_update:41,104)")
	# :4 walks dl_goc2 newest first: two flames on one bush -> the newer is spent
	var tw2 := TileWorld.new()
	tw2.w = 16
	tw2.h = 16
	tw2.solid = PackedInt32Array()
	tw2.solid.resize(256)
	tw2.burn = PackedInt32Array()
	tw2.burn.resize(256)
	tw2.burn[5 * 16 + 5] = 1
	var fl_old := PlayerFlame.new()
	var fl_new := PlayerFlame.new()
	fl_old.position = Vector2(44, 44)
	fl_new.position = Vector2(44, 44)
	tw2.tick_burnables([fl_old, fl_new])
	check(not fl_old._spent and fl_new._spent,
		"w5m_ burnables: the newest flame lights the bush and is spent (:4-20)")
	fl_old.free()
	fl_new.free()
	tw2.free()

	# Eyenocc_update.gml:121 `timer = $6` on arrival; the go pump takes 1 off
	# before each update script, which moves on `!timer` (:51): 5 still frames,
	# first 2px step on the 6th tick after the arrival tick
	var ey := Eyenocc.new()
	ey.sequences = [[Vector2i(4, 0), Vector2i(4, 64)]]
	ey._placed = true
	ey.sequence_num = 0x11
	ey.source = Vector2i(0, 0)
	ey.xl = 0
	ey.yt = 0
	ey.dest = Vector2i(4, 0)
	ey._leg_to(ey.dest)
	ey.sub_state = Eyenocc.Sub.MOVING
	ey.tick(null)                              # x 2
	ey.tick(null)                              # x 4 = arrival, timer 6
	check(ey.xl == 4 and ey.yt == 0 and ey.timer == 6, "w5m_ Eyenocc reaches the corner, timer 6")
	var wait := 0
	while ey.yt == 0 and wait < 20:
		ey.tick(null)
		wait += 1
	check(wait == 6 and ey.yt == 2,
		"w5m_ Eyenocc: next leg starts on tick 6 after the corner (got %d)" % wait)
	ey.free()

	# GameOverScreen_Create: f.xp = round(f.xp * .25), GML round = half to even:
	# 10 -> 2.5 -> 2, 14 -> 3.5 -> 4, 18 -> 4.5 -> 4 (half-up would give 3, 4, 5)
	var xp0 := Player.xp
	var ds := DeathScreen.new()
	var got := []
	for x in [10, 14, 18, 9]:
		Player.xp = x
		ds._enter_gameover()
		got.append(Player.xp)
	ds.free()
	Player.xp = xp0
	check(got == [2, 4, 4, 2], "w5m_ game over xp 10/14/18/9 -> 2/4/4/2 (got %s)" % [got])


func _w1d_tree_checks_and_finish() -> void:
	print("== W1-D: PC projectiles die on room change ==")
	# ProjectileFriendly.object.gmx <persistent>0: room_goto destroys GM PC
	# projectiles; main._swap calls free_pc_projectiles on every room change.
	var MainS: GDScript = load("res://scripts/main.gd")
	var bm := PlayerBeam.new()
	bm.add_to_group("beams")
	var fl := PlayerFlame.new()
	fl.add_to_group("player_flames")
	get_root().add_child(bm)
	get_root().add_child(fl)
	check(get_nodes_in_group("beams").size() == 1
			and get_nodes_in_group("player_flames").size() == 1,
		"w1d_ beam + flame live in their tick groups before the swap")
	MainS.free_pc_projectiles(self)
	check(get_nodes_in_group("beams").is_empty()
			and get_nodes_in_group("player_flames").is_empty(),
		"w1d_ swap: beam/flame leave the tick groups at once (no same-tick ghost tick)")
	check(bm.is_queued_for_deletion() and fl.is_queued_for_deletion(),
		"w1d_ swap: beam/flame are freed (non-persistent PCProj)")
	_seeds_checks()
	_w5m_checks()
	_rb_view_checks()      # a Camera2D needs the running tree
	_rd_checks()
	_rando_misc_checks()
	_save_notice_checks()  # it hangs on the running tree

	print("")
	if fails == 0:
		print("PROBE_SERVICES_OK")
	else:
		printerr("PROBE_SERVICES_FAILED (%d)" % fails)
	quit(1 if fails > 0 else 0)


## The settings of the RANDO OPTIONS page and what goes by them.
func _rando_state_checks() -> void:
	print("\n[rando option states]")
	RandoData.clear()
	RandoData.states = {}
	var full := {"_Randomize_Item_Locations": 1, "_Randomize_Key_Locations": 1,
		"_Randomize_PBAG_Locations": 1, "_Randomize_Palette": 1, "_Randomize_Enemy_Method": 1,
		"_Randomize_Scene": 1, "_Item_Location_Hint": 1}
	SaveGame.file_settings = full.duplicate()
	RandoData.overlay = {"_Total_Location_Count": 0}
	check(RandoData.state("palette") == 2 and RandoData.state("hints") == 1
		and RandoData.state("scenes") == 1 and RandoData.state("ow_tsrc") == 0,
		"rs_ old preferences: the states follow the file")
	RandoData.overlay["_Overworld_TSRC_Randomized"] = "{}"
	check(RandoData.state("ow_tsrc") == 1, "rs_ an old file with a biome row and no setting shows it")
	RandoData.overlay.erase("_Overworld_TSRC_Randomized")
	RandoData.states_from_prefs({"_Rando_Enemy": 0})
	check(RandoData.states == {"marks": 0, "palette": 0, "enemies": 0, "ow_tsrc": 0, "scenes": 0,
		"hints": 0, "tilesets": 0, "map_keys": 0}, "rs_ a missing key keeps its default (load_game_pref:113-140)")
	RandoData.latch_generated(full)
	check(RandoData.states == {"marks": 0, "palette": 2, "enemies": 1, "ow_tsrc": 0, "scenes": 1,
		"hints": 1, "tilesets": 0, "map_keys": 0}, "rs_ making a file sets them (Rando_randomize_*.gml)")
	RandoData.states.enemies = 0
	RandoData.latch_generated({})
	check(RandoData.states == {"marks": 0, "palette": 0, "enemies": 0, "ow_tsrc": 0, "scenes": 0,
		"hints": 1, "tilesets": 0, "map_keys": 0},
		"rs_ a normal file: off, but the hints and enemies have no say (Rando_generate:1501, _enemies:10)")
	var prefs := {}
	RandoData.states_to_prefs(prefs)
	check(prefs.size() == 8 and prefs["_Rando_Hint"] == 1 and prefs["_Rando_Dungeon_Tileset_"] == 0,
		"rs_ save_game_pref.gml:25-32 keys")
	# palettes (p_Room_Start_palette_rando.gml:6-35)
	var col := ["#010203", "#040506", "#070809", "#0A0B0C", "#010203", "#040506", "#070809", "#0A0B0C"]
	RandoData.overlay = {"_Palette_RandoArea_PalcA_": {"bgr1": col, "bgr2": col, "bgr4_b": "#111111"},
		"_Palette_RandoArea_WestA_": {"bgr1": col, "bgr2": col, "bgr4_b": "#111111"}}
	var recolours := func(tile: String) -> bool:
		var t := []
		for c in 4:
			t.append([])
			for k in 8:
				t[c].append(Color.WHITE)
		RandoData.apply_palette_rando(t, tile, {"layers": []})
		return t[0][0] != Color.WHITE
	var got := []
	for st in 3:
		RandoData.states.palette = st
		got.append([recolours.call("PalcA_016"), recolours.call("WestA_000")])
	check(got == [[false, false], [true, false], [true, true]],
		"rs_ palette 0 nothing, 1 dungeons, 2 every scene (%s)" % [got])
	RandoData.overlay["_Palette_PC01"] = {"tiers": [["#111111", "#222222", "#333333"], [], []]}
	RandoData.states.palette = 1
	RandoData.take_pc_palette()
	RandoData.states.palette = 0
	check(not RandoData.pc_tunic_tier("_Palette_PC01", 0).is_empty(),
		"rs_ Link keeps his colours until a room starts or his skin changes")
	RandoData.take_pc_palette()
	check(RandoData.pc_tunic_tier("_Palette_PC01", 0).is_empty(), "rs_ then the state counts")
	RandoData.states.palette = 2
	SaveGame.file_settings = {"_Randomize_Enemy_Difficulty": 1, "_Randomize_Palette": 0}
	check(recolours.call("PalcA_016") and recolours.call("WestA_000"),
		"rs_ a normal file with rows obeys the state too (p_Room_Start_palette_rando.gml:14-28)")
	var rows_kept := RandoData.overlay
	RandoData.overlay = {}
	check(not recolours.call("PalcA_016") and not recolours.call("WestA_000")
		and RandoData.pc_tunic_tier("_Palette_PC01", 0).is_empty(),
		"rs_ a file without rows stays as it is (:25 and :104 is_undefined)")
	RandoData.states.scenes = 1
	RandoData.states.tilesets = 1
	RandoData.tileset = {}
	check(RandoData.scene_swap("_WestA_8") == "_WestA_8" and not RandoData.dungeon_tilesets_active(),
		"rs_ nor does it get other rooms or graphics")
	RandoData.overlay = rows_kept
	SaveGame.file_settings = full.duplicate()
	# enemies
	RandoData.overlay = {"_Randomize_Enemy_Spawn_WestA_7_PRIO00_OBJVER_Randomized": "OctoA01"}
	RandoData.states.enemies = 1
	var on := RandoData.enemy_swap_objver("_WestA_7_PRIO00", "BotA01")
	RandoData.states.enemies = 0
	check(on == "OctoA01" and RandoData.enemy_swap_objver("_WestA_7_PRIO00", "BotA01") == "",
		"rs_ ENEMY RANDO off: the file's own enemies (g_Room_Start_1a:93)")
	_torch_checks()
	_new_file_checks()
	_save_keep_checks()
	_save_safe_checks()
	RandoData.states = {"marks": 0, "palette": 0, "enemies": 1, "ow_tsrc": 0, "scenes": 0,
		"hints": 0, "tilesets": 0, "map_keys": 0}
	SaveGame.file_settings = full.duplicate()
	# biomes (Overworld_Step.gml:17, Overworld_refresh_tiles.gml)
	RandoData.overlay = {"_Overworld_TSRC_Randomized": "{\"0420\": 1072}"}
	RandoData.states.ow_tsrc = 1
	RandoData.ow_tsrc_active = false
	check(RandoData.ow_tsrc_remap(0x420) == -1, "rs_ the biomes wait for a step of the overworld")
	RandoData.step_ow_tsrc()
	check(RandoData.ow_tsrc_remap(0x420) == 1072, "rs_ which turns them on")
	var world := Node2D.new()
	get_root().add_child(world)
	TileDB.build()
	RandoData.ow_tsrc_active = false
	SceneLoader._add_ow_tsrc_layer(world)
	var layer: TileMapLayer = world.find_child("L_OW_TSRC", true, false)
	var ow := OWPlayer.new()
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/ow_tile_data/ow_tsrc.json"))
	ow.tsrc_tiles = Marshalls.base64_to_raw(str(data.cells))
	ow.grid_h = int(data.get("h", 256))
	ow.grid_w = ow.grid_h
	world.add_child(ow)
	var cell := Vector2i(-1, -1)
	for i in range(0, ow.tsrc_tiles.size(), 2):
		if ow.tsrc_tiles[i] == 32 and ow.tsrc_tiles[i + 1] == 4:
			@warning_ignore("integer_division")
			cell = Vector2i((i >> 1) / ow.grid_h, (i >> 1) % ow.grid_h)
			break
	ow.pcrc_cell = cell
	var cols := int(TileDB.resolve("ts_Overworld_1", true)[1])
	var tile := func() -> int:
		var a := layer.get_cell_atlas_coords(cell)
		return a.y * cols + a.x
	var seen := [tile.call()]
	RandoData.step_ow_tsrc()
	ow.refresh_tiles()
	seen.append(tile.call())
	RandoData.states.ow_tsrc = 0
	RandoData.step_ow_tsrc()
	ow.refresh_tiles()
	seen.append(tile.call())
	check(seen == [32, 48, 32], "rs_ the cells around Link follow the setting at the next step (%s)" % [seen])
	world.free()
	_item_mark_checks(full)
	RandoData.clear()
	RandoData.states = {}
	RandoData.ow_tsrc_active = false
	SaveGame.file_settings = {}


## g_Room_Start_2.gml:36-375
func _torch_checks() -> void:
	RandoData.lit_torches = {}
	var spot := {"x": 16, "y": 176, "side": 2}
	var sdk := func(room: String, objs: Array) -> Array:
		var out := []
		for i in objs.size():
			out.append({"obj": objs[i], "trigger": "PRIO", "x": 500, "y": 100, "_ai": i + 1,
				"_sdk": "%s_PRIO%02X" % [room, i]})
		return out
	var lit := func(rows: Array) -> Array: return rows.map(func(r): return r.get("lit", false))
	var own := func(room: String, candle: int) -> Array:
		return lit.call(RandoData.torch_rows(room, sdk.call(room, ["BotA", "TorchA", "TorchA", "TorchA"]),
			candle, spot))
	RandoData.states.enemies = 0
	check(own.call("_WestA_7", 0) == [false, false, false, false], "rs_ no torch is lit with the enemies off")
	RandoData.states.enemies = 1
	check(own.call("_WestA_7", 1) == [false, false, false, false], "rs_ nor with the candle")
	check(own.call("_WestA_8", 0) == [false, false, false, false], "rs_ nor in another room")
	check(own.call("_WestA_7", 0) == [false, true, true, false], "rs_ two torches make brightness 2")
	check(own.call("_WestA_7", 0) == [false, true, true, false], "rs_ the next visit lights no third (:61-79)")
	check(own.call("_WestA_7", 1) == [false, true, true, false], "rs_ they stay lit")
	# another scene in the room
	var places := []
	for side in [0, 1, 2, 4, 8]:
		places.append(RandoData.entry_torch_xy({"x": 100, "y": 100, "side": side}, 1))
	check(places == [Vector2i(60, 108), Vector2i(24, 108), Vector2i(176, 108), Vector2i(104, 68),
		Vector2i(104, 132)], "rs_ the second torch by an entry of each side (:119-131): %s" % [places])
	var shown: Array = sdk.call("_PalcB_1", ["BotA", "GeruA"])
	var host: Array = sdk.call("_WestA_8", ["TorchA", "OctoA", "TorchA", "TorchA"])
	var at := func(rows: Array) -> Array:
		return rows.map(func(r): return [r.obj, r.x, r.y, r.get("lit", false)])
	check(at.call(RandoData.torch_rows("_WestA_8", shown, 0, spot, true, host)) == [
		["TorchA", 64, 184, false], ["TorchA", 92, 184, false], ["BotA", 500, 100, false],
		["GeruA", 500, 100, false]], "rs_ a scene in a dark room: two of the room's torches by the entry (:85-190)")
	check(RandoData.torch_rows("_WestA_8", shown, 1, spot, true, host).size() == 3, "rs_ one with the candle")
	host[1] = host[0].duplicate()
	host[1].merge({"lit": true, "_sdk": "_WestA_8_PRIO01"}, true)
	check(at.call(RandoData.torch_rows("_WestA_8", shown, 0, spot, true, host)).slice(0, 2) == [
		["TorchA", 64, 184, false], ["TorchA", 92, 184, true]] and
		RandoData.torch_rows("_WestA_8", shown, 0, spot, true, host).size() == 4,
		"rs_ a lit one counts as light; the third has no more room")
	check(at.call(RandoData.torch_rows("_WestA_D", shown, 0, spot, true, sdk.call("_WestA_D", ["OctoA"])))
		.slice(2) == [["TorchA", 64, 184, false], ["TorchA", 92, 184, false]],
		"rs_ a room without torches gets two to light (:312-375)")
	check(RandoData.torch_rows("_WestA_D", shown, 1, spot, true, []).size() == 2, "rs_ none with the candle (:312)")
	RandoData.states.enemies = 0
	check(at.call(RandoData.torch_rows("_PalcA_7", shown, 0, spot, true,
		sdk.call("_PalcA_7", ["TorchA", "TorchA", "TorchA"]))).slice(0, 2) == [["TorchA", 64, 184, true],
		["TorchA", 92, 184, true]], "rs_ in the seven rooms they come lit (:204-238)")
	RandoData.states.enemies = 1
	RandoData.lit_torches = {}


## FileSelect_register_file.gml:189-193: Rando_randomize_file runs for a normal file as well,
## and Rando_randomize_overworld_biomes.gml:8, _scenes.gml:9, _dungeon_tilesets.gml:10 and
## _palettes.gml:4-5 turn off what the file before had on.
func _new_file_checks() -> void:
	var on := {"_Randomize_Palette": 1, "_Randomize_Scene": 1, "_Randomize_Overworld_Biome": 1,
		"_Randomize_Dungeon_Tileset_": 1}
	RandoGen.generate_for_slot(2, 0x1234, [1], on)
	SaveGame.file_settings = on
	RandoData.load_for_slot(2, 1)
	var four := func() -> Array:
		return ["palette", "scenes", "ow_tsrc", "tilesets"].map(func(k): return RandoData.state(k))
	check(four.call() == [2, 1, 1, 1], "nf_ a randomized file turns its four on")
	RandoGen.generate_for_slot(3, 0x1234, [1], {})
	SaveGame.file_settings = {}
	RandoData.load_for_slot(3, 1)
	RandoData.step_ow_tsrc()
	var table := []
	for c in 4:
		table.append([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])
	RandoData.apply_palette_rando(table, "PalcA_016", {"layers": []}, "_PalcA_3", "PalcA_016")
	check(four.call() == [0, 0, 0, 0] and RandoData.active() and table[0][0] == Color.WHITE
		and RandoData.pc_tunic_tier("_Palette_PC01", 0).is_empty() and not RandoData.ow_tsrc_active
		and not RandoData.dungeon_tilesets_active(), "nf_ a normal file made after it looks normal")
	RandoData.states = {}
	OptionsMenu.load_prefs()
	check(four.call() == [0, 0, 0, 0] and not RandoData.states.is_empty(), "nf_ and does so after a restart")
	# the same file while the first one's states are on again
	RandoData.set_state("palette", 2)
	RandoData.set_state("scenes", 1)
	RandoData.apply_palette_rando(table, "PalcA_016", {"layers": []}, "_PalcA_3", "PalcA_016")
	check(table[0][0] != Color.WHITE and RandoData.overlay.keys().any(func(k):
		return str(k).begins_with("_SceneRando_Scene_Randomized") and RandoData.scene_swap(
			str(k).trim_prefix("_SceneRando_Scene_Randomized")) == str(RandoData.overlay[k])),
		"nf_ its rows act once a state is on (Rando_generate.gml:485-503)")
	# a normal file and preferences from before the states: palette rows only, none of the keys
	var kept := {}
	for k in RandoData.overlay:
		if str(k).begins_with("_Palette_"):
			kept[k] = RandoData.overlay[k]
	var sf := FileAccess.open(RandoData.sidecar_path(3), FileAccess.WRITE)
	sf.store_string(JSON.stringify({"_Quest01_Rando_Data": JSON.stringify(kept)}))
	sf.close()
	DirAccess.remove_absolute(RandoData.tileset_path(3))
	var pf := FileAccess.open(OptionsMenu.prefs_path, FileAccess.WRITE)
	pf.store_string(JSON.stringify({"_volume_sound": 5}))
	pf.close()
	RandoData.states = {}
	OptionsMenu.load_prefs()
	RandoData.load_for_slot(3, 1)
	RandoData.step_ow_tsrc()
	check(RandoData.states.is_empty() and RandoData.overlay.size() == kept.size() and four.call()[0] == 0
		and not RandoData.ow_tsrc_active and not RandoData.dungeon_tilesets_active()
		and RandoData.scene_swap("_WestA_8") == "_WestA_8", "nf_ an old normal file with old preferences looks normal")
	for k in ["palette", "scenes", "ow_tsrc", "tilesets"]:
		RandoData.set_state(k, 1)
	RandoData.step_ow_tsrc()
	table[0][0] = Color.WHITE
	RandoData.apply_palette_rando(table, "PalcA_016", {"layers": []}, "_PalcA_3", "PalcA_016")
	check(table[0][0] != Color.WHITE and RandoData.scene_swap("_WestA_8") == "_WestA_8"
		and not RandoData.dungeon_tilesets_active() and RandoData.ow_tsrc_active,
		"nf_ all on: its palettes act, rooms and tiles have no rows, the biomes are the last file's")
	DirAccess.remove_absolute(OptionsMenu.prefs_path)
	RandoData.clear()


## Overworld_Room_Start.gml:128-290, Overworld_udp.gml:195-292 and :381-463
func _item_mark_checks(full: Dictionary) -> void:
	var items0 := Player.items
	var used0 := SaveGame.consumed
	var beat0 := SaveGame.kakusu
	SaveGame.consumed = {}
	SaveGame.kakusu = {}
	Player.items = 0
	RandoData.overlay = {"_Total_Location_Count": 5,
		"_Location01_Item_ID_Randomized": "_HEART0401", "_Location01_Spawn_Datakey": "_WestA_11_PRIO00",
		"_Location02_Item_ID_Randomized": "_PBAGV06", "_Location02_Spawn_Datakey": "_WestA_29_PRIO00",
		"_Location03_Item_ID_Randomized": "_KEY0401", "_Location03_Spawn_Datakey": "_WestA_29_PRIO01",
		"_Location04_Item_ID_Randomized": "_CANDLE", "_Location04_Spawn_Datakey": "_WestA_1F_PRIO00",
		"_Location05_Item_ID_Randomized": "_JUMP", "_Location05_Spawn_Datakey": "undefined"}
	var db := SceneLoader.load_json("res://data/spawns.json")
	var m := OWItemMarks.new()
	m.setup(db)
	var ids := {}
	for v in OWItemMarks._vanilla:
		ids[v[0]] = v
	check(ids.size() == 52 and ids["_HEART0401"][2] == "_WestA_11_PRIO00"
		and ids["_MAGIC0401"][2] == "_WestA_20_PRIO00" and ids["_1UP04"][2] == "_PalcG_29_PRIO04"
		and ids["_1UP04"][4] == "01" and ids["_HEART0903"][2] == "_TownA_91_PRIO01",
		"im_ 18 + 18 pieces, 4 dolls, 12 Kakusu, numbered in data_spawn's order (%d)" % ids.size())
	check(m.maps.is_empty() and m.marks.size() == 4, "im_ no map, no markers; 4 places (a spell has none)")
	var at := OWItemMarks.room_cell("_WestA_29")
	check(m.marks[1].slice(0, 6) == [at, false, "_PBAG", 2, 0, true],
		"im_ a bag and a key at one spot are a mixed one (%s)" % [m.marks[1]])
	GameObj.gcounter1 = 64
	RandoData.states.marks = 1
	check(OWItemMarks.mark_picture(m.marks[3]) == "", "im_ 1: only what he has")
	RandoData.states.marks = 2
	check(OWItemMarks.mark_picture(m.marks[3]) == "spr_CheckMark2_0"
		and OWItemMarks.mark_text(m.marks[1]) == "0/2", "im_ 2: all, white until complete, with a count")
	Player.items = 1                                   # the candle
	SaveGame.mark_consumed("_WestA_29", 4)
	m.setup(db)
	check(m.marks[3][1] and OWItemMarks.mark_picture(m.marks[3]) == "spr_CheckMark2_1",
		"im_ his candle: green")
	check(OWItemMarks.mark_picture(m.marks[1]) == "spr_CheckMark2_0"
		and OWItemMarks.mark_text(m.marks[1]) == "1/2", "im_ one of two taken: still white")
	SaveGame.mark_consumed("_WestA_29", 5)
	m.setup(db)
	check(OWItemMarks.mark_picture(m.marks[1]) == "spr_CheckMark2_4", "im_ both: magenta, a mixed spot")
	GameObj.gcounter1 = 0
	check(OWItemMarks.mark_picture(m.marks[3]) == "", "im_ they blink with counter1 & $40")
	# the maps
	Player.items = 0
	SaveGame.consumed = {}
	for obj in ItemPickup.registry():
		if str(ItemPickup.registry()[obj].get("type", "")) == "_MAP1":
			Player.items = int(ItemPickup.registry()[obj].bit)
	m.setup(db)
	var types := func() -> Array: return m.maps.map(func(e): return e[0])
	check(types.call().count("_Kakusu") == 6 and types.call().count("_HEART") == 1
		and types.call().count("_KEY") == 0, "im_ map 1: its 6 Kakusu, the piece where it lies now")
	check(m.maps[6] == ["_HEART", OWItemMarks.room_cell("_WestA_11")], "im_ at the place's cell")
	SaveGame.file_settings["_File_Start_Container_HP"] = 4
	m.setup(db)
	check(types.call().count("_HEART") == 0, "im_ a file started with 4 containers has the pieces of the 4th")
	SaveGame.file_settings.erase("_File_Start_Container_HP")
	SaveGame.defeat_kakusu("_WestA_32", 1)
	SaveGame.mark_consumed("_WestA_11", 1)
	m.setup(db)
	check(types.call().count("_Kakusu") == 5 and types.call().count("_HEART") == 0,
		"im_ what is done goes")
	for obj in ItemPickup.registry():
		if str(ItemPickup.registry()[obj].get("type", "")) == "_MAP2":
			Player.items = int(ItemPickup.registry()[obj].bit)
	RandoData.states.map_keys = 1
	m.setup(db)
	check(types.call().count("_KEY") == 1 and types.call().count("_Kakusu") == 6,
		"im_ map 2 and KEYSANITY: the key of palace 4")
	SaveGame.file_settings = {}
	RandoData.overlay = {}
	m.setup(db)
	check(types.call().count("_KEY") == 0 and types.call().count("_Kakusu") == 6
		and m.marks.is_empty(), "im_ a normal file: map 2 without keys, no check marks")
	_normal_map_checks(m, db)
	SaveGame.file_settings = full
	m.free()
	Player.items = items0
	SaveGame.consumed = used0
	SaveGame.kakusu = beat0


## The maps in a file with nothing randomized: Overworld_Room_Start.gml:135-211 asks for the
## map, the quest and what is taken; the settings only choose the place's datakey.
func _normal_map_checks(m: OWItemMarks, db: Dictionary) -> void:
	SaveGame.consumed = {}
	SaveGame.kakusu = {}
	var quest0 := SaveGame.quest_num
	SaveGame.quest_num = 1
	var bit := {}
	for e in ItemPickup.registry().values():
		if e.get("bit") != null:
			bit[str(e.type)] = int(e.bit)
	var shown := func(items: int) -> Array:
		Player.items = items
		m.setup(db)
		var types := m.maps.map(func(e): return e[0])
		return ["_Kakusu", "_HEART", "_MAGIC", "_1UP", "_KEY"].map(func(t): return types.count(t))
	check(shown.call(~(bit._MAP1 | bit._MAP2) & 0x3FFFFFFF) == [0, 0, 0, 0, 0], "im_ normal: no map, no markers")
	# the rows of rm_data_init_*.gml with STR_Treasure+STR_Map+"01" / "02"
	check(shown.call(bit._MAP1) == [6, 12, 10, 2, 0], "im_ normal: map 1's own (%s)" % [shown.call(bit._MAP1)])
	check(shown.call(bit._MAP2) == [6, 6, 8, 2, 0], "im_ normal: map 2's own (%s)" % [shown.call(bit._MAP2)])
	RandoData.states.map_keys = 1
	check(shown.call(bit._MAP1 | bit._MAP2) == [12, 18, 18, 4, 0],
		"im_ normal: both; no keys whatever RANDO OPTIONS says (:143-150)")
	check(["_HEART", OWItemMarks.room_cell("_WestA_11")] in m.maps
		and OWItemMarks.room_cell("_WestA_11") == Vector2i(94, 101), "im_ normal: at the room's own cell")
	SaveGame.mark_consumed("_WestA_11", 1)
	SaveGame.mark_consumed("_DthMt_22", 4)
	SaveGame.defeat_kakusu("_WestA_32", 1)
	check(m.maps.size() == 52, "im_ normal: the list stands for the visit")
	check(shown.call(bit._MAP1 | bit._MAP2) == [11, 17, 18, 3, 0]
		and not ["_HEART", Vector2i(94, 101)] in m.maps, "im_ normal: what is taken is gone at the next entry")
	check(SaveGame.doll_acquired("_1UP01") and not SaveGame.doll_acquired("_1UP02"),
		"im_ normal: as the save has the doll")
	SaveGame.file_settings = {"_File_Start_Container_HP": 6}
	check(shown.call(bit._MAP1)[1] == 11, "im_ normal: start containers are for randomized files (register_file:98)")
	SaveGame.file_settings = {}
	SaveGame.quest_num = 2
	check(shown.call(bit._MAP2)[3] == 1, "im_ quest 2 has no doll in the Great Palace")
	SaveGame.quest_num = quest0


## W1-D: RenderLayers (PORT_CONTRACT §5) — every z ordering derives from the
## GM depths cited in render_layers.gd; GM draws LOWER depth in FRONT, Godot
## draws HIGHER z in front.
func _w1d_layer_checks() -> void:
	print("== W1-D: RenderLayers ordering = reversed GM depth ==")
	# [gm depth, z]: PCProj_init.gml:9 -32, PC_init.gml:11 -33,
	# Projectile_init.gml:5-6 -34, PlatformRaft_init_2.gml:8 -34,
	# GameObjectB_init.gml:11 -26, Ache/Girubokku/... init2 -248
	var rows := [
		[-26, RenderLayers.GOB], [-32, RenderLayers.PC_PROJ], [-33, RenderLayers.PC],
		[-34, RenderLayers.HOSTILE_PROJ], [-34, RenderLayers.RAFT],
		[-36, RenderLayers.CHALLENGE_SECRET],      # Challenge_Secret01_init_2.gml:1
		[-248, RenderLayers.FLYER_FLOOR],
		[-273, RenderLayers.FRONT_OF_TILES]]       # Spawner_Rock_update.gml:29 FG8-1
	var mono := true
	for a in rows:
		for b in rows:
			if int(a[0]) < int(b[0]) and not (int(a[1]) > int(b[1])):
				mono = false
			if int(a[0]) == int(b[0]) and int(a[1]) != int(b[1]):
				mono = false
	check(mono, "w1d_ z order strictly reverses GM depth; equal depth -> equal z")
	check(RenderLayers.GM_GOB == -26 and RenderLayers.GM_PC_PROJ == -32
			and RenderLayers.GM_PC == -33 and RenderLayers.GM_HOSTILE_PROJ == -34
			and RenderLayers.GM_RAFT == -34 and RenderLayers.GM_FLYER == -248,
		"w1d_ GM depth column verbatim (GOB -26, PCProj -32, PC -33, proj/raft -34, flyer -248)")
	check(RenderLayers.PC_PROJ > RenderLayers.GOB and RenderLayers.PC_PROJ < RenderLayers.PC,
		"w1d_ PC projectile (-32) in front of GOBs (-26), behind the PC (-33)")
	check(RenderLayers.HOSTILE_PROJ > RenderLayers.PC and RenderLayers.RAFT > RenderLayers.PC,
		"w1d_ hostile projectile and raft (-34) in front of the PC (-33)")
	# FG tile layers: scene_loader.gd:354 z = TILE_FG_BASE + file index (>= 1),
	# GM -128..-272 — all in front of every sprite band, behind the flyers'
	# floor only when they are deeper than -248 (flyer_z lifts per scene)
	check(RenderLayers.FLYER_FLOOR > RenderLayers.HOSTILE_PROJ
			and RenderLayers.FLYER_FLOOR <= RenderLayers.TILE_FG_BASE,
		"w1d_ flyer floor: in front of the PC band, behind every FG layer (z > TILE_FG_BASE)")
	check(RenderLayers.flyer_z(0) == RenderLayers.FLYER_FLOOR
			and RenderLayers.flyer_z(RenderLayers.TILE_FG_BASE + 6) == RenderLayers.TILE_FG_BASE + 6,
		"w1d_ flyer_z = max(floor, deepest-layer z): never under the floor, follows FG1..6")
	check(RenderLayers.RUNTIME_TILE < RenderLayers.GOB and RenderLayers.GOB != RenderLayers.UNSET
			and RenderLayers.FLYER_FLOOR != RenderLayers.UNSET,
		"w1d_ runtime tiles under sprites; no sprite layer equals the unset z 0")
	check(RenderLayers.GM_CHALLENGE_SECRET == mini(RenderLayers.GM_PC, -15) - 3
			and RenderLayers.GM_FRONT_OF_TILES == -272 - 1,
		"w1d_ GM -36 = min(pc depth -33, -15) - 3; GM -273 = FG8 (-272) - 1")
	check(RenderLayers.CHALLENGE_SECRET > RenderLayers.HOSTILE_PROJ
			and RenderLayers.CHALLENGE_SECRET < RenderLayers.FLYER_FLOOR,
		"w1d_ Challenge_Secret01 (-36) in front of PC/shots/raft (-33/-34), behind flyers/FG")
	# FG z = TILE_FG_BASE + file layer index <= TILE_FG_BASE + TILE_LAYERS_MAX;
	# the census below pins TILE_LAYERS_MAX against every shipped room
	check(RenderLayers.FRONT_OF_TILES > RenderLayers.TILE_FG_BASE + RenderLayers.TILE_LAYERS_MAX
			and RenderLayers.FRONT_OF_TILES < 90 and RenderLayers.FRONT_OF_TILES < RenderLayers.DEBUG_OVERLAY,
		"w1d_ FG8-1 (-273) over every FG layer, under the fall overlay (fall_scene.gd:110 z 90) + debug")
	var max_layers := 0
	var max_room := ""
	var dirs := [SceneLoader.SCENE_DATA_DIR]
	while not dirs.is_empty():
		var dpath: String = dirs.pop_back()
		var da := DirAccess.open(dpath)
		if da == null:
			continue
		for sub in da.get_directories():
			dirs.append(dpath + "/" + sub)
		for fn in da.get_files():
			if not fn.ends_with(".json"):
				continue
			var jd := SceneLoader.load_json(dpath + "/" + fn)
			var nl := (jd.get("layers", []) as Array).size()
			if nl > max_layers:
				max_layers = nl
				max_room = fn
	check(max_layers > 0 and max_layers <= RenderLayers.TILE_LAYERS_MAX,
		"w1d_ census: most layers in any room = %d (%s) <= TILE_LAYERS_MAX" % [max_layers, max_room])
	# HUD/menus draw on CanvasLayer CL_UI above the FX canvas above the world (0)
	check(RenderLayers.CL_UI > RenderLayers.CL_FX and RenderLayers.CL_FX > 0,
		"w1d_ UI canvas above FX canvas above the world canvas")

	print("== W1-D: flyer z in real rooms (FG1..FG6 under, FG7/FG8 over) ==")
	# GiruA rooms with an FG07 layer (rm_tile_data EastA_072: FG03 + FG07;
	# EastA_012: FG04 + FG06 + FG07). GM: -248 is in front of FG1..FG6 (-128..
	# -240) and behind FG7 (-256) (g_Create.gml:786-793).
	var MainS: GDScript = load("res://scripts/main.gd")
	for rm in ["EastA_072", "EastA_012"]:
		var sc := SceneLoader.build_scene(rm)
		var m = MainS.new()                   # detached: _ready never runs
		m.current = sc
		var fz: int = m._flyer_z()
		var front_ok := fz >= RenderLayers.FLYER_FLOOR
		var n_fg := 0
		for c in sc.get_children():
			if not (c is CanvasItem) or not c.has_meta("pal_pi"):
				continue
			var nm := str(c.name)
			var p := nm.find("FG0")
			if p < 0:
				continue
			n_fg += 1
			var num := int(nm.substr(p + 3, 1))
			var lz := (c as CanvasItem).z_index
			if num <= 6 and fz < lz:
				front_ok = false          # must draw over FG1..FG6 (tie: added later)
			if num >= 7 and fz >= lz:
				front_ok = false          # must stay under FG7/FG8
		check(n_fg >= 2 and front_ok,
			"w1d_ %s flyer z %d over FG1..6, under FG7 (%d FG layers)" % [rm, fz, n_fg])
		m.free()
		sc.free()

	print("== W1-D: populate-loop z — factory z is authoritative ==")
	# main._apply_spawn_z is the call the populate loop and _make_regular_enemy
	# make after every factory; detached main (current = null) -> flyer floor.
	var mz = MainS.new()
	var edb := SceneLoader.load_json("res://data/enemies.json")
	var bw_row := {"obj": "Backwall01", "ver": 1, "x": 0, "y": 976, "depth": -145,
		"dir": 8, "speed": 8, "extras": ["_Depth-145", "_Min_Y68", "_Direction08",
		"_Speed08", "_Delay80"]}                # PalcZ_011 row (spawns.json)
	var bw := Backwall.make(bw_row)
	var bw_z := bw.z_index
	mz._apply_spawn_z(bw, "Backwall01", 1)
	check(bw_z != RenderLayers.UNSET and bw.z_index == bw_z,
		"w1d_ Backwall keeps its factory FG-slot z %d (GameObject_create.gml:132-134 _Depth -145)" % bw_z)
	var rf := PlatformRaft.make({"width": 64, "dir": 1})
	mz._apply_spawn_z(rf, "PlatformRaft", 1)
	check(rf.z_index == RenderLayers.RAFT and rf.z_index > RenderLayers.PC,
		"w1d_ raft survives the loop at -34 (PlatformRaft_init_2.gml:8), in front of the PC")
	var el := Elevator.make(64, 64, "")
	var el_z := el.z_index
	mz._apply_spawn_z(el, "ElevA", 1)
	check(el_z != RenderLayers.UNSET and el.z_index == el_z,
		"w1d_ Elevator keeps its factory z %d (no blanket GOB clobber)" % el_z)
	var gd := EnemyEmplace.make(EnemyEmplace.Kind.GELDARM, edb["GeldA"], 1)
	mz._apply_spawn_z(gd, "GeldA", 1)
	check(gd.z_index == -1,
		"w1d_ Geldarm keeps z -1 (Geldarm_init2.gml:3,7 GO_depth_init(177/241): behind tiles)")
	var bt := EnemyBot.new()
	mz._apply_spawn_z(bt, "Bot_A", 1)
	check(bt.z_index == RenderLayers.GOB,
		"w1d_ an unset factory z takes the GOB layer (GameObjectB_init.gml:11 -26)")
	var gr := EnemyFloat.make("GiruA", 1)
	mz._apply_spawn_z(gr, "GiruA", 1)
	var fm := EnemyFieryMoa.make(edb["Moa_B"], 1)
	mz._apply_spawn_z(fm, "Moa_B", 1)
	check(gr.z_index == RenderLayers.FLYER_FLOOR and fm.z_index == RenderLayers.FLYER_FLOOR,
		"w1d_ Girubokku_init2.gml:4 / FieryMoa_init2.gml:2 (-248) take the flyer layer")
	var m3 := EnemyFloat.make("Moa_A", 3)
	mz._apply_spawn_z(m3, "Moa_A", 3)
	check(m3.z_index == -1 and mz.is_flyer("Moa_A", 2) and not mz.is_flyer("Moa_A", 3),
		"w1d_ Moa ver 3 is NOT a -248 flyer but behind the scenery (Moa_init2.gml:27-31 DEPTH1 = 275)")
	for nd in [bw, rf, el, gd, bt, gr, fm, m3]:
		nd.free()
	# remediation factories (GM depths): Balshot Enemy -26 (Balshot_init1.gml:1
	# -> GameObjectB_init.gml:11); SwchB -26 (SwitchB_init.gml:1) in FRONT of
	# PushA -16 (GameObjectB_init.gml:15, GOB2, Pushable_init2 sets none);
	# Challenge_Secret01 -36 (Challenge_Secret01_init_2.gml:1)
	var bs := EnemyBalshot.make({"dir": -1})
	var pp := PressurePlate.make({})
	var pu := Pushable.make(1)
	var cs := ChallengeSecret.make()
	for nd in [bs, pp, pu, cs]:
		mz._apply_spawn_z(nd, "", 1)
	check(bs.z_index == RenderLayers.GOB and pp.z_index == RenderLayers.GOB,
		"w1d_ Balshot01 / SwchB keep the GOB layer (-26) through the loop")
	check(pp.z_index > pu.z_index,
		"w1d_ SwchB (-26) draws in front of PushA (-16)")
	check(cs.z_index == RenderLayers.CHALLENGE_SECRET and cs.z_index > RenderLayers.PC,
		"w1d_ Challenge_Secret01 ghost (-36) draws in front of the PC")
	for nd in [bs, pp, pu, cs]:
		nd.free()
	mz.free()

	print("== W1-D: kill counters reset on the FILE run start ==")
	# g_Room_Start.gml:236-237: rmB_NextLife from FILE -> kill_count1/2 = 0
	GameObj.kill_count1 = 5
	GameObj.kill_count2 = 7
	MainS.file_run_start_resets()
	check(GameObj.kill_count1 == 0 and GameObj.kill_count2 == 0,
		"w1d_ FILE run start zeroes kill_count1/kill_count2 (g_Room_Start.gml:236-237)")


## W1-D: kill-drop PBag / Jar payouts by drop_item_ver (update_kill_count).
func _w1d_payout_checks() -> void:
	print("== W1-D: PBag / Jar payouts by drop version ==")
	# dl_XP (init_data_xp.gml): index 16 -> 50 (line 17), 23 -> 200 (line 24);
	# ItmF0 01 = XPc2 (16), 04 = XPd2 (23) (GameObjectData_Create.gml:652,655)
	check(ItemPickup.pbag_xp(4) == 200 and ItemPickup.pbag_xp(1) == 50,
		"w1d_ PBag ver 4 = 200 XP, ver 1 = 50 XP")
	# R-B F3: every ItmF0 row by its instance ver. XP index per ver
	# (GameObjectData_Create.gml:652-661 -> XPc2 16, XPd0 21, XPd1 22, XPd2 23,
	# XPd3 24, XPe0 25, XPe1 26, XPe2 27, XPe4 29, XPf0 32 per :144-160), then
	# dl_XP[index] counting init_data_xp.gml's ds_list_add order from 0
	# (0..10 = idx 0..10, 15 = 11, 20 = 12, 25 = 13, 30 = 14, 40 = 15, 50 = 16,
	# 60..90 = 17..20, 100 = 21, 150 = 22, 200 = 23, 250 = 24, 300 = 25,
	# 400 = 26, 500 = 27, 600 = 28, 700 = 29, 800 = 30, 900 = 31, 1000 = 32).
	var want_xp := [50, 100, 150, 200, 250, 300, 400, 500, 700, 1000]
	var got_xp := []
	for v in range(1, 11):
		got_xp.append(ItemPickup.pbag_xp(v))
	check(got_xp == want_xp, "rb_ ItmF0 ver 1..10 pay dl_XP[XP index] = %s (got %s)" % [want_xp, got_xp])
	# get_jar_restore_dur.gml: (cnt * 32) >> 1; ver 2/3 cnt 1 -> 16; ver 1/4
	# cnt = cont_cnt_mp() = pieces div 3 (cont_cnt_mp.gml:1, f_init.gml:73)
	var keep := Player.cont_pieces_mp
	Player.cont_pieces_mp = 12            # 4 containers
	check(ItemPickup.jar_restore_dur(1) == 64 and ItemPickup.jar_restore_dur(4) == 64,
		"w1d_ full jar (ver 1/4) at 4 MP containers = 4*32>>1 = 64")
	Player.cont_pieces_mp = 11            # 3 whole containers + 2 pieces
	check(ItemPickup.jar_restore_dur(1) == 48,
		"w1d_ full jar counts WHOLE containers only (11 pieces div 3 = 3 -> 48)")
	check(ItemPickup.jar_restore_dur(2) == 16 and ItemPickup.jar_restore_dur(3) == 16,
		"w1d_ small jar (ver 2/3) = 1*32>>1 = 16")
	# get_jar_restore_dur.gml:2-16: the switch has no default arm, so a ver
	# outside 1..4 keeps _container_cnt 0 -> (0*32)>>1 = 0 (no ItmE0 row
	# exists past 04, GameObjectData_Create.gml:641-644).
	check(ItemPickup.jar_restore_dur(0) == 0 and ItemPickup.jar_restore_dur(5) == 0,
		"rb_ jar ver outside 1..4 restores 0 (no default case)")
	# Real payouts through ItemPickup.pay_out on the instance ver
	# (Item_update_1.gml:168-186). 12 pieces = 4 containers -> full jar 64.
	Player.cont_pieces_mp = 12
	var xp0 := Player.xp_pending
	var mp0 := Player.restore_timer_mp
	var bag4 := ItemPickup.make("ItmF0", 4)
	bag4.pay_out()
	var jar1 := ItemPickup.make("ItmE0", 1)
	jar1.pay_out()
	check(Player.xp_pending - xp0 == 200 and Player.restore_timer_mp - mp0 == 64,
		"rb_ authored ItmF0 ver 4 pays 200 XP, ItmE0 ver 1 refills 4 containers (64) (got %d / %d)"
		% [Player.xp_pending - xp0, Player.restore_timer_mp - mp0])
	var bag1 := ItemPickup.make("ItmF0")
	check(bag1.ver == 1, "rb_ make() default ver = NPC_catch_item.gml:3 Item_VER 1")
	Player.xp_pending = xp0
	Player.restore_timer_mp = mp0
	Player.cont_pieces_mp = keep
	for n in [bag4, jar1, bag1]:
		n.free()
	# spawns.json census: the authored rows the payout now honours (20 ItmF0
	# ver 4, 18 ItmE0 ver 1 -- rm_data_init_* data_spawn rows, extracted).
	var sj = JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json"))
	var cnt := {"F4": 0, "E1": 0}
	var stack: Array = [sj]
	while not stack.is_empty():
		var v = stack.pop_back()
		if v is Dictionary:
			if v.has("obj"):
				if str(v.obj) == "ItmF0" and int(v.get("ver", 0)) == 4:
					cnt.F4 += 1
				elif str(v.obj) == "ItmE0" and int(v.get("ver", 0)) == 1:
					cnt.E1 += 1
			for x in v.values():
				stack.append(x)
		elif v is Array:
			stack.append_array(v)
	check(cnt.F4 == 20 and cnt.E1 == 18,
		"rb_ authored rows: 20 ItmF0 ver 4 (200 XP), 18 ItmE0 ver 1 (full) (got %s)" % cnt)


## W2-B: the clamped GM view (GmView), THUNDER/ENIGMA screen gates, the
## update_cast_spell gate, and the g_Step/A2 frame-order fixes.
## Wave 5 R2: shared helpers + RNG-parity structure (never a drawn value).
func _r2_checks() -> void:
	print("== R2: gm_clamp / get_ground_y up / shadow jump / Carock init / puzzles ==")
	# GM clamp: `if (v<lo) v=lo; if (v>hi) v=hi;` -> crossed bounds give hi
	check(GameObj.gm_clamp(5, 10, 8) == 8 and GameObj.gm_clamp(3, 1, 4) == 3
			and GameObj.gm_clamp(9, 1, 4) == 4 and GameObj.gm_clamp(0, 1, 4) == 1,
		"r2_ gm_clamp: lo > hi -> hi (GM runner clamp); ordinary bounds unchanged")
	# get_ground_y.gml:3,34-37: sign_(-1) = -1 is FALSY (<= 0.5), so the up
	# scan returns on LEAVING a solid run at (row + !(-1)) << 3 = (row+1) << 3
	var gg := PackedInt32Array()
	gg.resize(1 * 12)
	for r in range(5, 10):
		gg[r] = 1                                        # solid rows 5..9, clm 0
	check(GameObj.get_ground_y(gg, 1, 12, 0, 8 << 3, -1, 88) == 40,
		"r2_ get_ground_y up from inside a run (row 8) -> top row 5 -> (4+1)<<3 = 40 (get_ground_y.gml:34-37)")
	check(GameObj.get_ground_y(gg, 1, 12, 0, 3 << 3, -1, 88) == 88,
		"r2_ get_ground_y up from air: entering the run only re-latches -> off the top -> default 88 (:31-41)")
	check(GameObj.get_ground_y(gg, 1, 12, 0, 2 << 3, 1, 88) == 40,
		"r2_ get_ground_y down from air -> entering row 5 -> 5<<3 = 40 (!1 = 0)")
	# ShadowBoss_update.gml:48-50,64: _DIST = (|pc.x-x| + 3 + (pc.x<=x)) >> 4
	# < 2, Input.pressedC, !(dl_RandomOG[1] & 7)
	var b_keep := GmRandom._b.duplicate()
	GmRandom._b = PackedByteArray()
	GmRandom._b.resize(GmRandom.SIZE)
	GmRandom._b[1] = 8
	var j_ok := BossShadowLonk._jump_roll(100, 116, true)      # (16+3+1)>>4 = 1
	var j_far := BossShadowLonk._jump_roll(100, 131, true)     # (31+3+1)>>4 = 2
	var j_nopress := BossShadowLonk._jump_roll(100, 116, false)
	GmRandom._b[1] = 9
	var j_odd := BossShadowLonk._jump_roll(100, 116, true)
	GmRandom._b = b_keep
	check(j_ok and not j_far and not j_nopress and not j_odd,
		"r2_ shadow jump: _DIST<2 && pressedC && !(b[1]&7); 15px left of him -> 1 (jump), 31px -> 2 (no), b[1]=9 -> no (ShadowBoss_update.gml:48-64)")
	# Carock_init2.gml:74 attack_timer = DURATION7 + irandom(DURATION8) at init
	var bc := BossCarock.new()
	bc._compute_atk_constants()
	check(bc.attack_timer >= 319 and bc.attack_timer <= 319 + 255,
		"r2_ Carock init rolls attack_timer = 319 + irandom(255) in [319, 574] (Carock_init2.gml:72-74)")
	bc.free()
	# FileSelect_Step.gml:110-159 via SaveGame.file_start_puzzles
	var q_keep := SaveGame.quests.duplicate()
	var ss_keep := SaveGame.spell_sequences.duplicate()
	var bo_keep := SaveGame.boulder_order.duplicate()
	var bd_keep := SaveGame.boulder_dialogue.duplicate()
	var sh_keep := SaveGame.spell_hylian.duplicate()
	SaveGame.quests = {}
	SaveGame.spell_sequences = {}
	SaveGame.boulder_order = []
	SaveGame.file_start_puzzles(77, true)
	var bo := SaveGame.boulder_order.duplicate()
	var bo_sorted := bo.duplicate()
	bo_sorted.sort()
	var seq_ok := true
	for t in 3:
		var sq: Array = SaveGame.spell_sequences.get(t, [])
		var hy: Array = SaveGame.spell_hylian.get(t, [])
		var head := 32 if t == 0 else 64
		seq_ok = seq_ok and sq.size() == 4 and hy.size() == 4 and sq.has(head)
	var tgo := str(SaveGame.quests.get("_Target_Game_Order", ""))
	check(bo_sorted == [1, 2, 3, 4, 5, 6, 7, 8] and seq_ok
			and SaveGame.has_quest("_Quest_Puzzles_Set") and tgo.length() == 160
			and SaveGame.quests.get("_Target_Game_Order_Reset", "") == tgo,
		"r2_ file start: boulder order = a permutation of 1..8, 3 tablets x 4 spells (32/64/64 head) + 4 Hylian words, latch set, 160-char course order + _Reset (new_quest_init_puzzles; FileSelect_Step:110-159)")
	var ss1 := SaveGame.spell_sequences.duplicate(true)
	SaveGame.file_start_puzzles(5, true)
	check(SaveGame.boulder_order == bo and SaveGame.spell_sequences == ss1
			and str(SaveGame.quests.get("_Target_Game_Order", "")) == tgo,
		"r2_ file start again: `_Quest_Puzzles_Set` / `_Target_Game_Order_Set` latched -> nothing regenerates (:111, :131)")
	# same rando seed -> the same puzzles (random_set_seed(_SEED), :114)
	SaveGame.quests = {}
	SaveGame.spell_sequences = {}
	SaveGame.boulder_order = []
	SaveGame.file_start_puzzles(77, true)
	check(SaveGame.boulder_order == bo and SaveGame.spell_sequences == ss1
			and str(SaveGame.quests.get("_Target_Game_Order", "")) == tgo,
		"r2_ rando seed: random_set_seed(_SEED) before new_quest_init_puzzles -> same seed, same puzzles + order (FileSelect_Step:113-114)")
	# an older port save already holding puzzles (no latch key) keeps them
	SaveGame.quests = {}
	SaveGame.boulder_order = [8, 7, 6, 5, 4, 3, 2, 1]
	var old_seq: Array[int] = [32, 1, 4, 2]
	SaveGame.spell_sequences = {0: old_seq, 1: old_seq, 2: old_seq}
	SaveGame.file_start_puzzles(77, true)
	check(SaveGame.boulder_order == [8, 7, 6, 5, 4, 3, 2, 1]
			and SaveGame.spell_sequences[0] == old_seq
			and SaveGame.has_quest("_Quest_Puzzles_Set"),
		"r2_ a save with puzzles but no `_Quest_Puzzles_Set` keeps them unchanged and only latches the key")
	# valued dm_quests keys survive save/load (strings, ints) and a fresh
	# file has no `_MerchantNN0x_Paid` (init_save_data1.gml:22-30 -> 0)
	var slot_keep := SaveGame.current_slot
	SaveGame.current_slot = 3
	SaveGame.register_slot(3, "PROBE", 1)
	SaveGame.load_save()
	var paid_fresh := SaveGame.quests.has("_Merchant0101_Paid")
	SaveGame.quests["_Target_Game_Order"] = "0A0B0C"
	SaveGame.quests["_Merchant0101_Paid"] = 1
	SaveGame.quests["_Quest_Puzzles_Set"] = 1
	SaveGame.save("")
	SaveGame.quests = {}
	SaveGame.load_save()
	check(not paid_fresh and str(SaveGame.quests.get("_Target_Game_Order", "")) == "0A0B0C"
			and SaveGame.quests.get("_Merchant0101_Paid") == 1
			and SaveGame.has_quest("_Quest_Puzzles_Set"),
		"r2_ dm_quests values persist (string order, int Paid); a fresh file has no Paid key = 0 (init_save_data1.gml:22-30)")
	SaveGame.current_slot = slot_keep
	SaveGame.quests = q_keep
	SaveGame.spell_sequences = ss_keep
	SaveGame.boulder_order = bo_keep
	SaveGame.boulder_dialogue = bd_keep
	SaveGame.spell_hylian = sh_keep
	GmEngineRng.set_seed(0)


func _w2b_checks() -> void:
	print("== W2-B: GmView = the CLAMPED GM view ==")
	var MainW: GDScript = load("res://scripts/main.gd")
	var modes: Dictionary = MainW.get_script_constant_map()["Mode"]
	# 512x256 room, _View_Data 1 (EastA/WestA default). rm_set_cam_1a
	# (pc 100,200): cam_xl_min 0 / cam_xl_max 512-480 = 32 -> xl clamp(-140) = 0;
	# cam_yt_min = (0+1)<<8 - 270 - PAD_YB 8 = -22 = cam_yt_max (min(256,248)-270).
	# Locks (g_Room_Start.gml:770-782): _LOCK&1 -> yt = 256-8-270 = -22;
	# rm_pages_x == 2 -> xl = rm_w_ - viewW_ = 256-240 = 16.
	GmView.room_start(512, 256, 1)
	GmView.update(100, 200)
	check(GmView.rect() == Rect2i(16, -22, 480, 270),
		"w2b_ 512-wide room: GM view pinned to (16,-22) 480x270 (got %s)" % GmView.rect())
	GmView.update(103, 200)
	check(GmView.xl == 16 and GmView.view_lock_rm == 15,
		"w2b_ 512 room: view_lock_rm 3|12 holds xl at 16 while the PC walks")
	# 1024x256 (WestA_071 dims): left edge pc.x 40 -> clamp(40-240, 0, 544) = 0
	GmView.room_start(1024, 256, 1)
	GmView.update(40, 200)
	check(GmView.xl == 0 and GmView.yt == -22,
		"w2b_ 1024 room left edge: view xl 0, yt -22 (got %d,%d)" % [GmView.xl, GmView.yt])
	# right edge pc.x 1000 -> clamp(760, 0, 1024-480 = 544) = 544
	GmView.room_start(1024, 256, 1)
	GmView.update(1000, 200)
	check(GmView.xl == 544 and GmView.xr() == 1024,
		"w2b_ 1024 room right edge: view xl 544 .. xr 1024 (got %d)" % GmView.xl)
	# update_view_1.gml non-smooth x follow (use_smooth_cam_x 0): view moves
	# by the PC's own x_change: snap pc 400 -> xl 160; +3 -> 163
	GmView.room_start(1024, 256, 1)
	GmView.update(400, 200)
	GmView.update(403, 200)
	check(GmView.xl == 163, "w2b_ x follow = pc x_change (160 + 3 = 163, got %d)" % GmView.xl)
	# :22-28 edge pad 2: snap pc 783 -> xl 543 (cam max 544); moving right with
	# cam_xr_max - viewXR = 1024 - 1023 = 1 <= 2 -> view_at_rm_edge |= 1, no
	# follow -> GM's view rests 1 px short of the edge
	GmView.room_start(1024, 256, 1)
	GmView.update(783, 200)
	GmView.update(786, 200)
	check(GmView.xl == 543, "w2b_ edge pad 2: view stops at 543, 1 px short (got %d)" % GmView.xl)
	# tall room, _View_Data 0 (no bottom lock): page_min 0 != page_max 1 ->
	# cam_yt_min = VIEW_PAD_YT 8; cam_yt_max = min(512, 512-8) - 270 = 234
	GmView.room_start(768, 512, 0)
	check(GmView.cam_yt_min() == 8 and GmView.cam_yt_max() == 234,
		"w2b_ unlocked 512-tall room: cam yt range 8..234")
	# bottom-locked tall room (EastA_109 768x512 bits 1): page_min = page_max = 1
	# -> cam_yt_min = (1+1)<<8 - 270 - 8 = 234 = cam_yt_max; view yt pinned 234
	GmView.room_start(768, 512, 1)
	GmView.update(300, 100)
	check(GmView.yt == 234, "w2b_ bottom-locked 512-tall room: view yt 234 even with the PC high (got %d)" % GmView.yt)
	# rectInView (rectInRect strict overlap): view 0..480
	GmView.room_start(1024, 256, 1)
	GmView.update(40, 200)
	check(GmView.rect_in_view(470, 100, 16, 16) and not GmView.rect_in_view(480, 100, 16, 16)
			and not GmView.rect_in_view(-16, 100, 16, 16),
		"w2b_ rectInView strict: x 470 in, x 480 / -16 (touching edges) out")

	print("== W2-B: THUNDER / ENIGMA screen gates vs the GM view ==")
	# view (0,-22,480,270) — PC at the 1024 room's left edge (raw camera centre
	# 48 would have put the old |x-cam|<=272 cut at 320)
	# 16x32 enemy xl 400 (centre 408 inside (0,480)) -> ocsHV1 -> hit
	var o_vis := GmView.ocs(408, 192, 16, 32)
	check(MainW.thunder_gate(1, o_vis) and MainW.thunder_gate(2, o_vis),
		"w2b_ THUNDER hits a visible enemy at xl 400 near the left edge (ocs %d)" % o_vis)
	# xl 470: left edge sample 470 < 480 -> ocsH1 true -> hit
	check(MainW.thunder_gate(1, GmView.ocs(478, 192, 16, 32)),
		"w2b_ THUNDER hits an enemy straddling the right view edge (xl 470)")
	# xl 480: every x sample >= viewXR 480 -> ocs&31 = 31 -> ocsH1 false -> miss
	var o_out := GmView.ocs(488, 192, 16, 32)
	check((o_out & 31) == 31 and not MainW.thunder_gate(1, o_out),
		"w2b_ THUNDER misses an enemy just outside (xl 480: all five x samples off)")
	# vertical: yt -60 hh 16 -> top -60 / centre -52 / bottom -44 all < viewYT-8
	# = -30 -> 128|64|32 -> ocs >= 224 -> miss; yt -40 -> bottom -24 on -> hit
	check(not MainW.thunder_gate(2, GmView.ocs(208, -52, 16, 16))
			and MainW.thunder_gate(2, GmView.ocs(208, -32, 16, 16)),
		"w2b_ THUNDER vertical gate: all three y samples above viewYT-8 miss; one inside hits")
	# react 3 (Thunderbird) has no screen gate (update_spell_effects.gml:48-50)
	check(MainW.thunder_gate(3, o_out), "w2b_ react_thunder 3 ignores the screen")
	# ENIGMA ocsHV3: CENTRE x strictly inside — xl 470 (centre 478) in, xl 472
	# (centre 480 >= viewXR) out though its left edge is visible
	check(GmView.ocs_hv3(GmView.ocs(478, 192, 16, 32))
			and not GmView.ocs_hv3(GmView.ocs(480, 192, 16, 32)),
		"w2b_ ENIGMA ocsHV3 needs the centre x strictly inside the view")
	# pinned 512 room (view 16..496): xl 0 enemy fully left of 16 -> miss
	GmView.room_start(512, 256, 1)
	GmView.update(100, 200)
	check(not MainW.thunder_gate(1, GmView.ocs(8, 192, 16, 32))
			and MainW.thunder_gate(1, GmView.ocs(12, 192, 16, 32)),
		"w2b_ pinned 512 room: xl 0 (right edge 16 <= viewXL) missed, xl 4 hit")

	print("== W2-B: update_cast_spell gate (update_cast_spell.gml:1) ==")
	check(MainW.cast_gate(true, 128, 128, 1, 0, false),
		"w2b_ cast: pressed + learned + state NORMAL + no lock -> casts")
	check(not MainW.cast_gate(true, 128, 128, 1, Player.PC_LOCK_ALL, false),
		"w2b_ cast refused under pc_lock ($FFFFFF has bit 256)")
	check(not MainW.cast_gate(true, 128, 128, 0, 0, false)
			and not MainW.cast_gate(true, 128, 128, -1, 0, false),
		"w2b_ cast refused with pc.state 0 (SPAWN) / -1 (NULL): GML truthiness > 0.5")
	check(not MainW.cast_gate(true, 128, 128, 1, 0, true),
		"w2b_ cast refused while a dialogue box is up (NPC_activate_dialogue.gml:3 pc_lock $FFFFFF)")
	check(MainW.cast_gate(true, 128, 128, 224, 0, false)
			and not MainW.cast_gate(true, 128, 64, 1, 0, false)
			and not MainW.cast_gate(false, 128, 128, 1, 0, false),
		"w2b_ cast: DROWN 224 is truthy; unlearned slot / no press refuse")
	# Spawner_NPC_update.gml:15 rolls _VER once and hands it to the NPC it
	# creates (:41-...): the host takes it as a parameter, no re-roll
	var mt: Node = MainW.new()
	check(mt.get_method_argument_count("spawn_townsperson") == 4,
		"w2b_ spawn_townsperson(sx, sy, dir, vr): the spawner's _VER is passed in (Spawner_NPC_update.gml:15 rolls once)")
	mt.free()
	# R2: was a source grep -> behavioural. The NPC takes the PASSED _VER
	# (no re-roll), and the costume roll draws the engine stream ONLY when
	# Halloween is on (`global.Halloween1_enabled && !irandom(3)`,
	# Spawner_NPC_update.gml:44 short-circuit; the sheet irandom(1) only on a
	# costume hit, :59-68)
	var mts: Node = MainW.new()
	mts.player = Player.new()
	var tp_sc: Array[String] = ["TownA_000"]
	mts.scenes = tp_sc
	mts.idx = 0
	var hw0 := Halloween.enabled
	Halloween.enabled = false
	GmEngineRng.set_seed(11)
	mts.spawn_townsperson(100, 200, 1, 3)
	var after_off := GmEngineRng.irandom(1000000)
	GmEngineRng.set_seed(11)
	var fresh := GmEngineRng.irandom(1000000)
	var tp: NPC = null
	for c in mts.get_children():
		if c is NPC:
			tp = c
	check(tp != null and tp.ver == 3 and after_off == fresh,
		"w2b_ townsperson: NPC built with the spawner's _VER 3, and no engine draw when Halloween is off (Spawner_NPC_update.gml:15,44)")
	# the whole chain: the real Spawner's update rolls _VER = (rand() & 3) + 1
	# (:15) and the real Main builds THAT townsperson (switch (_VER) :47-147).
	# rand() = b[1 + update_idx] (rand.gml:1-4) = the byte set here
	mts.player.solid_w = 64
	mts.player.solid_h = 34
	mts.player.solid = PackedInt32Array()
	mts.player.solid.resize(64 * 34)
	var sp_b := GmRandom._b.duplicate()
	var sp_n := Spawner.new()
	sp_n.kind = "townsfolk"
	sp_n.emit_name = "NPC_2"
	sp_n.solid = mts.player.solid
	sp_n.solid_w = 64
	sp_n.solid_h = 34
	sp_n.set_meta("update_idx", 3)
	mts.add_child(sp_n)
	var sp_vers: Array = []
	for r in 4:
		for c in mts.get_children():
			if c is NPC:
				c.free()
		var sp_rb := PackedByteArray()
		sp_rb.resize(GmRandom.SIZE)
		sp_rb[4] = r
		GmRandom._b = sp_rb
		sp_n.counter = 255                               # (:1) wraps to 0 = acts
		sp_n._tick_townsfolk(mts.player)
		for c in mts.get_children():
			if c is NPC:
				sp_vers.append(c.ver)
	GmRandom._b = sp_b
	var folk: Array = []
	mts.current_town = "_Bulblin"
	for v in 4:
		for c in mts.get_children():
			if c is NPC:
				c.free()
		mts.spawn_townsperson(100, 200, 1, v + 1)
		for c in mts.get_children():
			if c is NPC:
				folk.append([c.sprite_key, c.dialogue_dk, c._mob_idx])
	mts.current_town = ""
	check(folk == [["Geru", "02_40_", "BLU"], ["Goriya", "02_41_", "RED"], ["Daira", "02_42_", "RED"],
		["Moblin", "02_43_", "BLU"]], "w5_ Bulblin's passers-by are monsters (Spawner_NPC_update.gml:50-160) (got %s)" % [folk])
	# init_data_dialogue.gml: a name joined to the text (:615-624, :1184), one wording of
	# several (:589, :669, :748, :1187), the first of all (:523-525); and nobody is speechless
	var dlg := SceneLoader.load_json("res://data/dialogue.json")
	var dlg_want := {"00_00_": " WELCOME<__ TO<_ RAURU", "00_20_": "___ TO<_ _RAURU",
		"00_25_": "___ TO< _DARUNIA", "00_40_": " MONSTER<_ TOWN<_BULBLIN",
		"00_0E_": "THE HERO<_ERDRICK<RESTS HERE", "01_0A_": "LOOK AT<YOUR MAP<FOR AN<AREAS NAME",
		"01_11_": "A HEART IS<IN NORTH<CASTLE<FIELD.",
		"09_11_": "LOOK SOUTH<OF DEATH<VALLEY FOR<DRAGMIRE.",
		"09_12_": "LINK, GO<TO ZELDA<WITH THE<TRIFORCE."}
	var dlg_bad: Array = []
	for k in dlg_want:
		if str(dlg.get(k, {}).get("A", "")) != dlg_want[k]:
			dlg_bad.append(k)
	check(dlg_bad.is_empty(), "w5_ the wording of signs and hints (bad: %s)" % [dlg_bad])
	var mute: Array = []
	var church := ""
	var sdb := SceneLoader.load_json("res://data/spawns.json")
	for tile in sdb["tiles"]:
		for r in sdb["tiles"][tile].get("spawns", []):
			if str(r["obj"]).begins_with("NPC_") and not dlg.has(str(r.get("dialogue", ""))):
				mute.append([tile, r["obj"], r["ver"]])
			if tile == "TownA_030" and r["obj"] == "NPC_0":
				church = str(r.get("dialogue", ""))
	check(mute.is_empty() and church == "00_08_",
		"w5_ everyone placed in a room has his own text (mute: %s, church door %s)" % [mute, church])
	check(sp_vers == [1, 2, 3, 4],
		"w2b_ Spawner -> Main -> NPC: rand 0..3 builds townsperson ver 1..4 (Spawner_NPC_update.gml:15,42-47) (got %s)" % str(sp_vers))
	Halloween.enabled = true
	var draws_seen := {}
	for sd in 40:
		GmEngineRng.set_seed(1000 + sd)
		mts.spawn_townsperson(100, 200, 1, 2)
		var probe_v := GmEngineRng.irandom(1000000)
		# count how many draws the spawn consumed: replay 1 / 2 draws
		for k in [1, 2]:
			GmEngineRng.set_seed(1000 + sd)
			for _d in k:
				GmEngineRng.irandom(1)
			if GmEngineRng.irandom(1000000) == probe_v:
				draws_seen[k] = true
	Halloween.enabled = hw0
	check(draws_seen.has(1) and draws_seen.has(2) and draws_seen.size() == 2,
		"w2b_ townsperson costume: Halloween on -> 1 draw (!irandom(3) miss) or 2 (hit + sheet irandom(1)) (Spawner_NPC_update.gml:44,59-68)")
	for c in mts.get_children():
		c.free()
	mts.player.free()
	mts.free()
	GmEngineRng.set_seed(0)
	# rand.gml:1-5: b[1+idx] for idx in [0, dl_RandomOG_SIZE-2] (SIZE 35,
	# g_Create:239); otherwise irandom(255) from the engine RNG
	GmEngineRng.set_seed(7)
	var fb := GmRandom.value(34)
	GmEngineRng.set_seed(7)
	var ref := GmEngineRng.irandom(255)
	GmEngineRng.set_seed(7)
	var fb_neg := GmRandom.value(-1)
	check(fb == ref and fb_neg == ref and GmRandom.value(33) == GmRandom.byte(34),
		"w2b_ rand(): idx 34 (= SIZE-1) / -1 fall back to irandom(255) on the engine stream; idx 33 reads b[34] (rand.gml:1-5)")
	GmEngineRng.set_seed(0)
	# update_cast_spell.gml:1 tests ONLY bit 256 of g.pc_lock
	check(not MainW.cast_gate(true, 128, 128, 1, 256, false)
			and MainW.cast_gate(true, 128, 128, 1, Player.PC_LOCK_ALL ^ 256, false),
		"w2b_ cast gate is !(g.pc_lock & 256): bit 256 alone refuses, $FFFFFF^256 casts (update_cast_spell.gml:1)")
	check(not MainW.cast_gate(true, 128, 128, 1, Player.PC_LOCK_ALL ^ 48, false)
			and MainW.cast_gate(true, 128, 128, 1, Player.PC_LOCK_ALL ^ 318, false)
			and MainW.cast_gate(true, 128, 128, 1, 194 | 1, false),
		"w2b_ cast: MiniGameA v1 lock $FFFFFF^48 refuses (MiniGameA_init:34), v2 ^318 casts (318&256), elevator 194|1 casts (ElevatorA_init_1:18-25)")
	var mc = MainW.new()                  # detached: _ready never runs
	var pc_c := Player.new()
	mc.player = pc_c
	mc.spell_ready = 128
	var learned0 := Player.spells_learned
	var mp0 := Player.mp
	Player.spells_learned |= 128
	Player.mp = 128
	pc_c.pc_lock = true
	var cast_locked: bool = mc._update_cast_spell(true)
	pc_c.pc_lock = false
	pc_c.state = Player.PC_state.SPAWN
	var cast_spawn: bool = mc._update_cast_spell(true)
	check(not cast_locked and not cast_spawn and Player.mp == 128 and mc.spell_ready == 128,
		"w2b_ the real cast path refuses under pc_lock and with pc.state 0 (MP + slot untouched)")
	Player.spells_learned = learned0
	Player.mp = mp0

	print("== W2-B: g_Step frame order ==")
	var keep_inst := MenuDirector._inst
	var md := MenuDirector.new()          # _init claims MenuDirector._inst
	md.death_screen = DeathScreen.new()
	mc._menus = md
	mc.mode = int(modes["SIDE_SCROLL"])
	mc.cutscene_active = true             # skip the menu pump: gui_state is set by hand
	var keep_c1 := GameObj.gcounter1
	var keep_rb := GmRandom._b.duplicate()
	var keep_rs := GmRandom._started
	var xp0 := Player.xp
	var xpp0 := Player.xp_pending
	Player.xp_pending = 30
	md.gui_state = MenuDirector.GuiState.LEVEL_UP
	pc_c.state = Player.PC_state.NORMAL
	mc._tick_side_scroll()
	check(Player.xp == xp0 and Player.xp_pending == 30,
		"w2b_ update_xp is A2-only: XP does not drain under LEVEL_UP (g_Step.gml:90)")
	# update_QuestTimer.gml:9 QuestTimer_time += delta_time (real usec), gated
	# only by :3-7 — PAUSE / LEVEL_UP accrue
	var keep_qd := SaveGame.quest_duration
	SaveGame.quest_duration = 0
	md.gui_state = MenuDirector.GuiState.PAUSE
	mc._quest_timer_tick(1000000)         # first sample: no delta yet
	mc._quest_timer_tick(1016667)         # 16667 usec of wall clock later
	check(SaveGame.quest_duration == 16667,
		"w2b_ quest timer advances by the real delta under the PAUSE freeze (got %d)" % SaveGame.quest_duration)
	md.gui_state = MenuDirector.GuiState.OPTIONS
	mc._quest_timer_tick(1033334)
	check(SaveGame.quest_duration == 16667, "w2b_ quest timer holds under OPTIONS (:7)")
	SaveGame.quest_duration = keep_qd
	var ss: int = modes["SIDE_SCROLL"]
	check(MainW.quest_timer_accrues(1, 0, ss, MenuDirector.GuiState.LEVEL_UP, DeathScreen.Phase.NONE, false, false)
			and MainW.quest_timer_accrues(1, 0, int(modes["OVERWORLD"]), MenuDirector.GuiState.NONE, DeathScreen.Phase.NONE, false, false)
			and MainW.quest_timer_accrues(1, 0, ss, MenuDirector.GuiState.DEATH, DeathScreen.Phase.DEATH, false, false)
			and MainW.quest_timer_accrues(1, 0, ss, MenuDirector.GuiState.DEATH, DeathScreen.Phase.NEXTLIFE, false, false),
		"w2b_ quest timer accrues: LEVEL_UP, room C, rmB_Death, rmB_NextLife")
	# update_QuestTimer.gml:5 `room_type != "C" || !overworld_paused`
	check(MainW.quest_timer_accrues(1, 0, MainW.Mode.OVERWORLD, MenuDirector.GuiState.NONE, DeathScreen.Phase.NONE, false, false, false)
		and not MainW.quest_timer_accrues(1, 0, MainW.Mode.OVERWORLD, MenuDirector.GuiState.NONE, DeathScreen.Phase.NONE, false, false, true),
		"w5m_ quest timer: runs on the overworld, holds under overworld_paused (:5)")
	check(not MainW.quest_timer_accrues(1, 0, ss, MenuDirector.GuiState.DEATH, DeathScreen.Phase.GAMEOVER, false, false)
			and not MainW.quest_timer_accrues(1, 0, ss, MenuDirector.GuiState.DEATH, DeathScreen.Phase.CONTINUE_SAVE, false, false)
			and not MainW.quest_timer_accrues(1, 0, ss, MenuDirector.GuiState.GEE, DeathScreen.Phase.NONE, false, false)
			and not MainW.quest_timer_accrues(1, 0, ss, MenuDirector.GuiState.NONE, DeathScreen.Phase.NONE, true, false)
			and not MainW.quest_timer_accrues(1, 0, ss, MenuDirector.GuiState.NONE, DeathScreen.Phase.NONE, false, true)
			and not MainW.quest_timer_accrues(1, 1, ss, MenuDirector.GuiState.NONE, DeathScreen.Phase.NONE, false, false)
			and not MainW.quest_timer_accrues(2, 0, ss, MenuDirector.GuiState.NONE, DeathScreen.Phase.NONE, false, false)
			and not MainW.quest_timer_accrues(1, 0, int(modes["TITLE"]), MenuDirector.GuiState.NONE, DeathScreen.Phase.NONE, false, false),
		"w2b_ quest timer holds: GameOver/ContinueSave, GEE, QUIT_APP, app pause, game end, state 2, title")
	# PC_update_death at the A2 head runs under DIALOGUE too, and the PC's
	# stun runs down there (update_game_timers.gml:34-37): stun 1 -> 0 -> death
	md.gui_state = MenuDirector.GuiState.NONE
	var keep_dlg := DialogueBox.is_open
	DialogueBox.is_open = true
	pc_c.is_dead = true
	pc_c.stun_timer = 1
	mc._tick_side_scroll()
	check(not pc_c.is_dead and md.gui_state == MenuDirector.GuiState.DEATH
			and md.death_screen.phase == DeathScreen.Phase.DEATH,
		"w2b_ PC death fires while a dialogue box is up (stun 1 -> 0 under DIALOGUE)")
	DialogueBox.is_open = keep_dlg
	Player.xp = xp0
	Player.xp_pending = xpp0
	GameObj.gcounter1 = keep_c1
	GmRandom._b = keep_rb
	GmRandom._started = keep_rs
	md.death_screen.free()
	md.free()
	MenuDirector._inst = keep_inst
	pc_c.free()
	mc.free()
	# update_Platforms (g_Step_A2.gml:14) steps the Platform family before the PC
	var pa := PlatformA.new()
	var praft := PlatformRaft.new()
	var bot := EnemyBot.new()
	check(MainW._is_gm_platform(pa) and MainW._is_gm_platform(praft)
			and not MainW._is_gm_platform(bot),
		"w2b_ PlatformA + PlatformRaft (Platform children) step in the update_Platforms slot")
	pa.free()
	praft.free()
	bot.free()
	check(MainW.unknown_scene_arg("NoSuchScene_999", ["EastA_109"])
			and not MainW.unknown_scene_arg("EastA_109", ["EastA_109"])
			and not MainW.unknown_scene_arg("", ["EastA_109"]),
		"w2b_ --scene=<unknown> is detected (boot prints UNKNOWN SCENE + exits 2)")
## W2-E: the Wave-2 follow-ups wired in main.gd (spin-trap dispatch, gm_round,
## dialogue tick order, CrHoA revisit, THUNDER damage path + shake, counter0 /
## pumped DropFall, PRXM + dripper view math on GmView).
func _w2e_checks() -> void:
	var MainW: GDScript = load("res://scripts/main.gd")
	print("== W2-E: FixedMath.gm_round = GM round() (banker's) ==")
	check(FixedMath.gm_round(0.5) == 0 and FixedMath.gm_round(1.5) == 2
			and FixedMath.gm_round(2.5) == 2 and FixedMath.gm_round(-0.5) == 0
			and FixedMath.gm_round(-1.5) == -2,
		"w2e_ gm_round: 0.5->0, 1.5->2, 2.5->2, -0.5->0, -1.5->-2 (half to even)")
	check(FixedMath.gm_round(2.4) == 2 and FixedMath.gm_round(2.6) == 3
			and FixedMath.gm_round(-2.6) == -3,
		"w2e_ gm_round: non-half values round to nearest")

	print("== W2-E: SpTrC / FiRoA dispatch (depth -16) ==")
	# GameObjectB_init.gml:9-16: ancestor 24 (Enemy) -> -26, every other GOB
	# (SpikeTrapC 208 / FireRope 217) -> -16 = BEHIND the enemy band
	check(RenderLayers.GM_GOB2 == -16 and RenderLayers.GOB2 < RenderLayers.GOB
			and RenderLayers.GOB2 < 46 and RenderLayers.GOB2 > RenderLayers.RUNTIME_TILE
			and RenderLayers.GOB2 > RenderLayers.TILE_LAYERS_MAX,
		"w2e_ GOB2 (-16) behind GOB (-26) and the -24 drip spawner (z 46), above BG tiles")
	var sdb := SceneLoader.load_json("res://data/spawns.json")
	var tiles: Dictionary = sdb.get("tiles", {})
	var row_sp: Dictionary = tiles.get("MazIs_219", {}).get("spawns", [{}])[0]
	var row_fr: Dictionary = tiles.get("MazIs_232", {}).get("spawns", [{}])[0]
	check(str(row_sp.get("obj", "")) == "SpTrC" and str(row_fr.get("obj", "")) == "FiRoA"
			and str(row_sp.get("trigger", "")) == "PRIO" and str(row_fr.get("trigger", "")) == "PRIO",
		"w2e_ real rows: MazIs_219[0] SpTrC / MazIs_232[0] FiRoA, both PRIO (data_spin_trap.gml:11)")
	var sp_n: GameObj = MainW.build_spin_trap(row_sp, "SpTrC", PackedInt32Array(), 0, 0)
	# data_spin_trap(208,1,224,320,BLU,7,-1,4,270): len = (7<<3)+LEN_OFF 8 = 64,
	# angle 270 -> lengthdir (round(64cos270)=0, round(-64sin270)=64) ->
	# ball centre (224, 384); placement 16x16 -> xl/yt (216, 376)
	var sp_t := sp_n as SpinTrap
	check(sp_t != null and sp_t.z_index == RenderLayers.GOB2 and sp_t.is_in_group("enemies")
			and sp_t.chain_length == 7 and sp_t.spin_dir == -1 and sp_t.rev_dur == 4
			and sp_t.gx == 224 and sp_t.gy == 384 and sp_t.xl == 216 and sp_t.yt == 376
			and sp_t.pal_override == "BLU",
		"w2e_ SpTrC row -> SpinTrap z GOB2 in 'enemies', centre (224,384) xl/yt (216,376), BLU")
	var fr_n: GameObj = MainW.build_spin_trap(row_fr, "FiRoA", PackedInt32Array(), 0, 0)
	# data_spin_trap(217,1,256,256,-1,22,1,16,0): tip len 22<<3 = 176 at angle 0
	# -> (432, 256); placement 8x8 -> xl/yt (428, 252); HostileFire ORG
	var fr_t := fr_n as FireRope
	check(fr_t != null and fr_t.z_index == RenderLayers.GOB2 and fr_t.is_in_group("enemies")
			and fr_t.is_in_group(Torch.FIRE_ROPE_GROUP) and fr_t.fireball_count == 22
			and fr_t.gx == 432 and fr_t.gy == 256 and fr_t.xl == 428 and fr_t.yt == 252
			and fr_t.pal_override == "ORG",
		"w2e_ FiRoA row -> FireRope z GOB2 in 'enemies' + the torch FIRE_ROPE group, tip (432,256)")
	check(not MainW.is_flyer("SpTrC", 1) and not MainW.is_flyer("FiRoA", 1),
		"w2e_ neither is a flyer -> _apply_spawn_z keeps the factory z (not UNSET)")
	sp_n.free()
	fr_n.free()
	# shared tile files: rows emitted per NON-owner room (rooms[rm].spawns);
	# populate uses rooms[current_room] when its tile matches
	var rooms: Dictionary = sdb.get("rooms", {})
	var ef: Dictionary = rooms.get("_MazIs_EF", {})
	var ef_traps := 0
	for r in ef.get("spawns", []):
		if str(r.get("obj", "")) in ["SpTrC", "FiRoA"]:
			ef_traps += 1
	var tile_traps := 0
	for r in tiles.get(str(ef.get("tile", "")), {}).get("spawns", []):
		if str(r.get("obj", "")) in ["SpTrC", "FiRoA"]:
			tile_traps += 1
	check(str(ef.get("tile", "")) == "MazIs_218" and ef_traps == 3 and tile_traps == 0,
		"w2e_ _MazIs_EF owns its 3 traps on shared tile MazIs_218 (owner list has none)")
	# rando swap ONTO a trap: SpikeTrapC_init2.gml:3-25 / FireRope_init2.gml:6-29
	# read the HOST dk_spawn (no _Spawn_Datakey_Randomized redirect); the pal
	# still comes from the paired row (GameObject_create_3a.gml:6-14)
	var adopted := {"obj": "SpTrC", "ver": 1, "x": 0, "y": 0, "pal": "BLU",
		"length": 7, "dir": -1, "duration": 4, "angle": 270}
	var h_mob: Dictionary = MainW.spin_trap_host_extras(adopted, {"obj": "MoblA", "dir": 1})
	check(not h_mob.has("length") and not h_mob.has("dir") and not h_mob.has("duration")
			and not h_mob.has("angle") and str(h_mob.get("pal", "")) == "BLU",
		"w2e_ trap swapped onto a MoblA row: init2 defaults (host has no _Length/_MoveDir/_Duration/_Angle; its dir is _Direction)")
	var h_fr: Dictionary = MainW.spin_trap_host_extras(adopted,
		{"obj": "FiRoA", "length": 22, "dir": 1, "duration": 16, "angle": 0})
	check(int(h_fr.get("length", 0)) == 22 and int(h_fr.get("dir", 0)) == 1
			and int(h_fr.get("duration", 0)) == 16 and int(h_fr.get("angle", -1)) == 0
			and str(h_fr.get("pal", "")) == "BLU",
		"w2e_ trap swapped onto a FiRoA row: the HOST's length/dir/duration/angle")
	var h_du: Dictionary = MainW.spin_trap_host_extras(adopted, {"obj": "WosuA", "duration": 5})
	check(int(h_du.get("duration", 0)) == 5 and not h_du.has("length"),
		"w2e_ host _Duration (data_spawn.gml:296) is read by the trap init2")

	print("== W2-E: dialogue = update_menus before the A2 pump, once per step ==")
	var mc = MainW.new()                  # detached: _ready never runs
	var pc_e := Player.new()
	mc.player = pc_e
	var stub := GDScript.new()
	stub.source_code = "extends RefCounted\nvar rec: Array = []\nvar tag := \"\"\n" \
		+ "func tick(_p = null) -> void:\n\trec.append(tag)\n" \
		+ "func on_press() -> void:\n\trec.append(tag + \":press\")\n"
	stub.reload()
	var order: Array = []
	var sd = stub.new()
	sd.rec = order
	sd.tag = "dlg"
	var se = stub.new()
	se.rec = order
	se.tag = "enemy"
	var sc = stub.new()
	sc.rec = order
	sc.tag = "cutscene"
	mc._dialogue_a1([sd], true)
	mc._pump([se, sc], [])
	check(order == ["dlg:press", "dlg", "enemy", "cutscene"],
		"w2e_ DIALOGUE frame order: Attack press, update_Dialogue, GO pump (got %s)" % str(order))
	order.clear()
	mc._dialogue_a1([sd], false)
	mc._pump([se, sc], [])
	check(order == ["dlg", "enemy", "cutscene"],
		"w2e_ no Attack -> no on_press (Jump is never routed: update_Dialogue.gml:346,358,370,666)")
	var keep_c1 := GameObj.gcounter1
	var keep_open := DialogueBox.is_open
	var dbx := DialogueBox.new()
	dbx.open_text("HELLO", "CLOSE")
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255   # update_game_timers this step
	mc._dialogue_a1([dbx], false)
	var s_main := [dbx._state, dbx._built, dbx._pos, dbx._gm_timer, dbx._timer]
	dbx._physics_process(0.016)
	var s_fb := [dbx._state, dbx._built, dbx._pos, dbx._gm_timer, dbx._timer]
	check(int(s_main[0]) == DialogueBox.St.OPEN1 and s_main == s_fb
			and dbx._last_gc == GameObj.gcounter1,
		"w2e_ main's tick (OPEN0 -> OPEN1) stamps the step; the _physics_process fallback stays idle")
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255   # a step main did not tick
	dbx._physics_process(0.016)
	var s_next := [dbx._state, dbx._built, dbx._pos, dbx._gm_timer, dbx._timer]
	check(s_next != s_fb and dbx._last_gc == GameObj.gcounter1,
		"w2e_ the fallback ticks exactly the step main skipped")
	dbx.free()
	DialogueBox.is_open = keep_open
	GameObj.gcounter1 = keep_c1
	sd = null
	se = null
	sc = null

	print("== W2-E: CrHoA on revisit (CrystalHolder_init2.gml:21-28) ==")
	# f.dm_jars is no part of a save (Item_update_1.gml:168-176, g_Room_Start.gml:437)
	check(MainW.spawn_survives_consumed("CrHoA") and MainW.spawn_survives_consumed("ItmE0")
			and not MainW.spawn_survives_consumed("ItmF0") and not MainW.spawn_survives_consumed("SpTrC"),
		"w2e_ only CrHoA and a magic jar are built from a consumed slot")

	print("== W2-E: THUNDER -> damage_gob(id, dmg, 0) ==")
	# damage_gob.gml: stun 48, hp -= dmg, then pushback_pc_and_go(id) DEFAULTS
	# (arg2 0 falsy): control1 24, PC hspd = abs8b(4) * sign_(pc.x - x) & 255,
	# GO 12 away by x >= pc.x, doubled because stun_timer was just set
	# (set_go_hspd_pushbback.gml:3-5): (12 << 1) & 255 = 24
	var go := GameObj.new()
	mc.add_child(go)
	go.react_thunder = 2
	go.cur_hp = 100
	go.xl = 200                           # GM x = 200 + 16>>1 = 208
	go.yt = 100
	pc_e.xl = 100                         # pc.x = 108 < 208
	pc_e.cs = 0
	pc_e.hspd = 0
	pc_e.control1_timer = 0
	pc_e.behavior = Player.Behavior.IDLE
	go.apply_thunder()
	check(go.stun_timer == 48 and go.cur_hp == 50 and go.hspd_pushback == 24
			and pc_e.hspd == 252 and pc_e.control1_timer == 24
			and go.dstate == GameObj.DState.NORMAL,
		"w2e_ THUNDER react 2: stun 48, hp 100->50, GO pushback 24 (right), PC hspd 252 (-4), control1 24")
	var go_l := GameObj.new()
	mc.add_child(go_l)
	go_l.react_thunder = 2
	go_l.cur_hp = 100
	go_l.xl = 0                           # x 8 < pc.x 108 -> -12 & 255 = 244 -> doubled 232
	pc_e.hspd = 0
	go_l.apply_thunder()
	check(go_l.hspd_pushback == 232 and pc_e.hspd == 4,
		"w2e_ enemy left of the PC: GO pushback (-12<<1)&255 = 232, PC shoved right (+4)")
	var go_s := GameObj.new()
	mc.add_child(go_s)
	go_s.react_thunder = 2
	go_s.cur_hp = 100
	go_s.xl = 200
	pc_e.hspd = 0
	pc_e.control1_timer = 0
	pc_e.behavior = Player.Behavior.STAB_DOWN
	go_s.apply_thunder()
	check(go_s.stun_timer == 48 and go_s.cur_hp == 50 and go_s.hspd_pushback == 0
			and pc_e.hspd == 0 and pc_e.control1_timer == 0,
		"w2e_ PC STAB_DOWN: damage + stun, no pushback_pc_and_go (damage_gob.gml:18)")
	pc_e.behavior = Player.Behavior.IDLE
	var keep_k1 := GameObj.kill_count1
	var keep_k2 := GameObj.kill_count2
	var go_k := GameObj.new()
	mc.add_child(go_k)
	go_k.react_thunder = 1
	go_k.cur_hp = 10
	go_k.xl = 200
	pc_e.hspd = 0
	go_k.apply_thunder()
	check(go_k.dstate == GameObj.DState.EXPLODE and go_k.hspd_pushback == 0 and pc_e.hspd == 0,
		"w2e_ react 1 (all HP): kill -> EXPLODE, pushback 0, no PC shove (damage_gob.gml:10-17)")
	GameObj.kill_count1 = keep_k1
	GameObj.kill_count2 = keep_k2
	var go_0 := GameObj.new()
	mc.add_child(go_0)
	go_0.react_thunder = 1
	go_0.cur_hp = 0
	go_0.apply_thunder()
	check(go_0.stun_timer == 0 and go_0.dstate == GameObj.DState.NORMAL,
		"w2e_ react 1 with hp 0: _DAMAGE = max(0, hp) = 0 -> no damage_gob (:52)")
	# update_spell_effects.gml:12-17 + Surface_Step.gml:42-73
	mc._thunder_shake_start()
	check(BossDirector.shake_timer == 24 and BossDirector.shake_sx == 3 and BossDirector.shake_sy == 3,
		"w2e_ THUNDER shake: ScreenShake_timer = DUR1 24, strength 3/3")
	var shake_ok := true
	for _i in 24:
		BossDirector.step_shake()
		var o: Vector2i = BossDirector.shake_off
		if absi(o.x) < 1 or absi(o.x) > 3 or absi(o.y) < 1 or absi(o.y) > 3:
			shake_ok = false
	var t_end: int = BossDirector.shake_timer
	BossDirector.step_shake()
	check(shake_ok and t_end == 0 and BossDirector.shake_off == Vector2i.ZERO
			and BossDirector.shake_sx == 0,
		"w2e_ 24 shaken frames of +-(1..3) px per axis, then the else-branch clears it")
	pc_e.free()
	mc.free()                             # frees the GameObj children too

	print("== W2-E: frozen-state leaks ==")
	# get_bottle_bubbling_frame.gml: counter0 & 63 < 21 / < 42 / else
	check(ItemPickup.bubbling_frame(20) == 0 and ItemPickup.bubbling_frame(21) == 1
			and ItemPickup.bubbling_frame(41) == 1 and ItemPickup.bubbling_frame(42) == 2
			and ItemPickup.bubbling_frame(63) == 2 and ItemPickup.bubbling_frame(64) == 0,
		"w2e_ bottle liquid frame = counter0 & 63 -> 0 / 1 / 2 at 21 / 42")
	var it := ItemPickup.make("ItmE0")
	var df := DropFall.new()
	var sol := PackedInt32Array()
	sol.resize(32 * 32)
	df.solid = sol
	df.solid_w = 32
	df.solid_h = 32
	it.add_child(df)
	it.place_px(80, 40)
	var pc_far := Player.new()
	pc_far.xl = 220
	pc_far.yt = 40
	it.tick(pc_far)
	check(df.vspd == 1, "w2e_ Item_update_vertical runs from ItemPickup.tick (the GO pump): vspd 0 -> 1")
	it.collected = true
	it.tick(pc_far)
	check(df.vspd == 1, "w2e_ no fall step once the item is taken (Item_update.gml:31-47 exits)")
	it.free()
	pc_far.free()

	print("== W2-E: PRXM spawn + dripper edge on GmView ==")
	# 1024x256 room (_View_Data 1): snap pc (400,200) -> view (160,-22,480,270),
	# view_lock = view_lock_rm 12 (bottom lock), view_dir_x 1. 16x32 enemy:
	# w_ 8, h_ 16 -> R = (152, -38, 496, 302): right edge 648; fringe +8 = 656
	GmView.room_start(1024, 256, 1)
	GmView.update(400, 200)
	check(GmView.xl == 160 and GmView.yt == -22 and GmView.view_lock == 12,
		"w2e_ PRXM test view (160,-22), view_lock 12")
	check(MainW.qual_spawn_3a(640, 8, 150, 16, 2) and MainW.qual_spawn_3a(647, 8, 150, 16, 2)
			and not MainW.qual_spawn_3a(639, 8, 150, 16, 2)
			and not MainW.qual_spawn_3a(648, 8, 150, 16, 2),
		"w2e_ qual_spawn_3a: centre 648..655 (xl 640..647) spawns; 647 (inside R) and 656 (past the fringe) do not")
	# left fringe xc 144..151 needs view_dir_x falsy (> 0.5 truthiness)
	check(not MainW.qual_spawn_3a(143, 8, 150, 16, 2),
		"w2e_ left fringe refused while the view sweeps right")
	GmView.view_dir_x = -1
	check(MainW.qual_spawn_3a(143, 8, 150, 16, 2) and not MainW.qual_spawn_3a(135, 8, 150, 16, 2),
		"w2e_ view sweeping left: centre 151 (inRange 18..19) spawns; 143 is past the fringe")
	GmView.view_dir_x = 1
	# respawn type 1: SPAWN_DIST2 24 -> R right edge 672
	check(MainW.qual_spawn_3a(664, 8, 150, 16, 1) and not MainW.qual_spawn_3a(640, 8, 150, 16, 1),
		"w2e_ respawn 1: fringe moves out by SPAWN_DIST2 24 (centre 672 in, 648 now inside R)")
	# bottom: view_lock & 4 set (bottom-locked room) -> never from below
	check(not MainW.qual_spawn_3a(300, 8, 248, 16, 2),
		"w2e_ bottom-locked room: no spawn from the fringe below (view_lock & 4)")
	# room entry (update_go_spawn_1b :18-28, :79-93): area x 160-8-8 = 144,
	# w 480+16+16 = 512 -> [144, 656); y -22-8-16 = -46, h 270+16+32 = 318 -> [-46, 272)
	check(MainW.prxm_enter_ok(655, 271, 16, 32, 2) and MainW.prxm_enter_ok(144, -46, 16, 32, 2)
			and not MainW.prxm_enter_ok(656, 100, 16, 32, 2)
			and not MainW.prxm_enter_ok(300, 272, 16, 32, 2)
			and not MainW.prxm_enter_ok(143, 100, 16, 32, 2),
		"w2e_ entry pass: centre in [144,656) x [-46,272) spawns at once")
	check(MainW.prxm_enter_ok(679, 100, 16, 32, 1) and not MainW.prxm_enter_ok(680, 100, 16, 32, 1),
		"w2e_ entry pass respawn 1: +24 per side -> right bound 680")
	# 512x256 room: view_lock_rm 3|12 = 15 -> qual_spawn_3a never streams
	GmView.room_start(512, 256, 1)
	GmView.update(100, 200)
	check(GmView.view_lock == 15 and not MainW.qual_spawn_3a(488, 8, 150, 16, 2),
		"w2e_ fully view-locked 512 room: no steady-state PRXM spawn (qual_spawn_3a.gml:1-4)")
	# update_view_og.gml:3: clamp(pc.x - 128, cam_xl_min, cam_xr_max - 256):
	# locked 512 room -> cam_xl_min 16, cam_xr_max 496 -> clamp(-28, 16, 240) = 16
	check(MainW.calc_view_xl_og(100) == 16,
		"w2e_ dripper view_xl_og in a locked 512 room = 16 (old formula gave 0)")
	GmView.room_start(1024, 256, 1)
	GmView.update(400, 200)
	check(MainW.calc_view_xl_og(400) == 272 and MainW.calc_view_xl_og(1000) == 768,
		"w2e_ view_xl_og 1024 room: pc 400 -> 272; pc 1000 -> cam_xr_max 1024 - 256 = 768")
	# R-G far-despawn (GOB_update_2b.gml:1-4 + in_despawn_dist.gml:1-2):
	# view_xl_og 272 -> despawn when x < 272 - 352 = -80 or x > 272 + 255 + 352
	# = 879 (and off-screen). The old port rule was |xl - pc.xl| > 592.
	check(not MainW.gob_far_despawn_due(879, 200, 16, 32, 272)
			and MainW.gob_far_despawn_due(880, 200, 16, 32, 272),
		"rg_ far-despawn right edge: x 879 stays, 880 despawns (view_xr_og 527 + 352)")
	check(not MainW.gob_far_despawn_due(-80, 200, 16, 32, 272)
			and MainW.gob_far_despawn_due(-81, 200, 16, 32, 272),
		"rg_ far-despawn left edge: x -80 stays, -81 despawns (view_xl_og 272 - 352)")
	# GO_update_ocs.gml with the view pinned at xl 500 (xr 980), 16-wide body
	# at x 984: left samples 984/984/976 -> bits 4|8 (976 on-screen), right
	# samples 984/984/992 -> 4|2|1 => ocs 15; ocsH2 = !(15&24) || !(15&3) = false
	var vxl_save := GmView.xl
	GmView.xl = 500
	check(GmView.ocs(984, 200, 16, 32) == 15 and GmView.ocs(700, 200, 16, 32) == 0,
		"rg_ GO_update_ocs: x 984 vs view 500..980 -> ocs 15; x 700 -> 0")
	# an on-screen body (view pinned away from the PC) is never despawned,
	# even past view_xr_og + 352 (GOB_update_2/2a only reach 2b off-screen)
	check(not MainW.gob_far_despawn_due(900, 200, 16, 32, 272)
			and MainW.gob_far_despawn_due(984, 200, 16, 32, 272),
		"rg_ far-despawn needs !ocsHV2: x 900 on the pinned view stays; 984 despawns")
	# IronKnuckle_update.gml:52-55, Geldarm_update.gml:2-56, Wizard_update.gml, Gellzem_update.gml: out of view
	# they never reach GOB_update_2b; a Geldarm does while it sinks (scrunch_dir != 0)
	var geld := EnemyEmplace.new()
	var rests: bool = MainW.stays_when_far("GeldA", geld)
	geld.scrunch_dir = 1
	check(rests and not MainW.stays_when_far("GeldA", geld) and MainW.stays_when_far("IrKnA", null)
			and MainW.stays_when_far("WizaA", null) and MainW.stays_when_far("GlzmA", null)
			and not MainW.stays_when_far("Bot_A", null),
		"rg_ knights, wizards, Gellzem and a resting Geldarm are never taken away for distance")
	geld.free()
	GmView.xl = vxl_save
	# R-G save isolation: every --frames soak / soak-hook launch saves under
	# user://soak_slots/; an interactive launch keeps the player's user://
	check(MainW.soak_save_dir(PackedStringArray(["--scene=PalcA_012", "--play", "--god",
			"--frames=900"])) == "user://soak_slots/"
			and MainW.soak_save_dir(PackedStringArray(["--killboss=500"])) == "user://soak_slots/"
			and MainW.soak_save_dir(PackedStringArray(["--scene=PalcA_012", "--play"])) == ""
			and MainW.soak_save_dir(PackedStringArray()) == "",
		"rg_ soak_save_dir: --frames/hook runs -> user://soak_slots/, interactive -> unchanged")
	# R-G: every PRXM row whose object is a Boss (obj 25 chain) has a build
	# path -- PRXM_STREAM_BOSSES (boss dispatch at stream-in). Before R-G these
	# rows reached _make_regular_enemy, got null and were dropped (f75818b
	# main.gd:4032-4035). H3: ShadowLonk01 streams too (its row is `_PRXM`,
	# rm_data_init_Palc_G.gml:1408) -> 4 PRXM boss rows game-wide: Rebonack
	# PalcF_008/_024, Thunderbird PalcG_021, ShadowLonk PalcG_064.
	var bosses := ["Horsehead01", "Helmethead01", "Rebonack01A", "Carock01", "Gooma01",
		"Barba01", "Thunderbird01", "ShadowLonk01", "Ganon1", "Ganon2", "Ganon3"]
	var sp_db = JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json"))
	var orphan: Array = []
	var streamed := 0
	for t in sp_db["tiles"]:
		for row in sp_db["tiles"][t]["spawns"]:
			var o := str(row.get("obj", ""))
			if str(row.get("trigger", "")) == "PRXM" and o in bosses:
				if MainW.PRXM_STREAM_BOSSES.has(o):
					streamed += 1
				else:
					orphan.append("%s:%s" % [t, o])
	check(orphan.is_empty() and streamed == 4,
		"rg_ PRXM boss rows all buildable: 4 streamed (PalcF_008/_024 Rebonack, PalcG_021 Thunderbird, PalcG_064 ShadowLonk), orphans %s" % str(orphan))


## R-B: audit remediation pins (death drop timing/placement, item removal,
## go_mgr slots + counter, GM depth -> z, Surface_Step shake, GameEnd lock).
## D-6: the DRAWN camera is GM's view. A real Camera2D in the probe root is
## centred by main.cam_to_gm_view (the per-frame _sync_drawn_view write) after
## GmView is placed by the GM rules; its screen top-left must equal
## (GmView.xl, GmView.yt), with the expected xl/yt derived from the GML.
func _rb_view_tl(c: Camera2D, MainV: GDScript) -> Vector2i:
	MainV.cam_to_gm_view(c)
	c.force_update_scroll()
	var vsz := c.get_viewport_rect().size
	return Vector2i(c.get_screen_center_position() - vsz / 2.0)


## R-D: ViewCatchUp VER 2, the boss-lock release, the Boss_update_start
## column trigger, an elevator ride's view, the GmView readers, the bubble kind.
func _rd_checks() -> void:
	print("== R-D: ViewCatchUp VER 2 (ViewCatchUp_init / update_view_1 / ease_in_out) ==")
	var MainD: GDScript = load("res://scripts/main.gd")
	# 1024x256 View_Data 1: snap PC (512,200) -> xl 272 (xc 512), yt -22,
	# view_lock_rm 12 (g_Room_Start.gml:769-772) -> the y axis never arms
	GmView.room_start(1024, 256, 1)
	GmView.update(512, 200)
	GmView.view_lock = GmView.view_lock_rm
	# ViewCatchUp_init.gml:30-45: PC x 700 > viewXC 512, view_lock&1 clear ->
	# state |= 1, start 512, end 700, distance 188, duration =
	# clamp(floor(188 / DIST2 3) = 62, MIN 16, MAX 48) = 48
	GmView.catchup_init(700, 200)
	check(GmView.catchup_state == 1 and GmView.cu_x_start == 512 and GmView.cu_x_end == 700
			and GmView.cu_x_distance == 188 and GmView.cu_x_duration == 48 and GmView.cu_y_duration == 0,
		"rd_ catchup_init: state 1, 512 -> 700, distance 188, duration 48; y locked (view_lock 12)")
	# update_view_1.gml:58-67 with the PC still (locked): xc = floor(ease_in_out(
	# 512, 188, t, 48)) per tick (ease_in_out.gml: t/24, quad in, quad out):
	# t0 512, t1 512, t2 512, t3 513 ...; after 12 ticks 531, 24 -> 598,
	# 36 -> 672; tick 48 = x_end 700 (:63-66), then :113-131 ends it + pc_lock 0
	var cu_xc := []
	var cu_unlock_tick := -1
	for k in 48:
		GmView.update(700, 200)
		cu_xc.append(GmView.xc())
		if GmView.consume_pc_unlock() and cu_unlock_tick < 0:
			cu_unlock_tick = k + 1
	check(cu_xc.slice(0, 4) == [512, 512, 512, 513] and cu_xc[11] == 531 and cu_xc[23] == 598
			and cu_xc[35] == 672 and cu_xc[47] == 700,
		"rd_ ease steps: 512,512,512,513 / 12->531 / 24->598 / 36->672 / 48->700 (got %s..%d,%d,%d,%d)"
			% [str(cu_xc.slice(0, 4)), cu_xc[11], cu_xc[23], cu_xc[35], cu_xc[47]])
	check(cu_unlock_tick == 48 and GmView.cu_x_duration == 0 and GmView.catchup_state == 0,
		"rd_ the ease ends on tick 48: duration cleared, state bits cleared, pc_lock released (:113-142)")
	check(is_equal_approx(GmView.ease_in_out(0, 100, 24, 48), 50.0)
			and is_equal_approx(GmView.ease_in_out(0, 100, 12, 48), 12.5),
		"rd_ ease_in_out midpoint 50 / quarter 12.5 (ease_in_out.gml:5-11)")
	# view_lock&2 blocks a leftward arm (ViewCatchUp_init.gml:31)
	GmView.room_start(1024, 256, 1)
	GmView.update(512, 200)
	GmView.view_lock = GmView.view_lock_rm | 2
	GmView.catchup_init(300, 200)
	check(GmView.catchup_state == 0 and GmView.cu_x_duration == 0,
		"rd_ catchup_init does not arm left while view_lock & 2")
	# room_start clears every ViewCatchUp global (g_Room_Start.gml:25-37)
	GmView.view_lock = GmView.view_lock_rm
	GmView.catchup_init(700, 200)
	GmView.room_start(1024, 256, 1)
	check(GmView.catchup_state == 0 and GmView.cu_x_duration == 0 and GmView.cu_x_end == 0,
		"rd_ room_start zeroes the ViewCatchUp globals")

	print("== R-D: boss-lock release (ArenaGateA_step.gml:10-31) ==")
	var md = MainD.new()
	var mpl := Player.new()
	md.player = mpl
	md.world = TileWorld.new()
	GmView.room_start(1024, 256, 1)
	GmView.update(512, 200)
	# latched gated lock, boss gone, no gate alive -> release: view_lock back
	# to view_lock_rm, ViewCatchUp_init, pc_lock held while the state is set
	md._vlb_x = 512
	md._vlb_gated = true
	md._vlb_catchup = true
	mpl.pc_lock = false
	md._boss_view_lock_step(700, 200)
	check(md._vlb_x == -1 and GmView.view_lock == GmView.view_lock_rm and GmView.catchup_state == 1
			and GmView.cu_x_duration == 48 and mpl.pc_lock,
		"rd_ gated release: lock cleared, ViewCatchUp armed (48f), PC kept locked (:25-30)")
	# a gate-less, non-Thunderbird lock (ShadowLonk) releases WITHOUT a catch-up
	# (GameObjectB_step.gml:38-47 inits only for is_ancestor(34))
	GmView.room_start(1024, 256, 1)
	GmView.update(512, 200)
	md._vlb_x = 512
	md._vlb_gated = false
	md._vlb_catchup = false
	mpl.pc_lock = false
	md._boss_view_lock_step(700, 200)
	check(md._vlb_x == -1 and GmView.catchup_state == 0 and not mpl.pc_lock,
		"rd_ gate-less non-34 release: no ViewCatchUp, PC untouched")
	md.world.free()
	md.free()
	mpl.free()

	print("== R-D: Boss_update_start column trigger (Boss_update_start.gml:5-8) ==")
	# (viewXC >> 3) == (arena_x >> 3) - !view_dir_x: arena 384 (col 48);
	# centre 376 (col 47) fires only while the view last moved left (!(-1) = 1)
	var btr := BossCarock.new()
	var btp := Player.new()
	btr.director.arena_x = 384
	btr.director.cam_x_override = 376.0
	GmView.view_dir_x = 1
	btr.director.frame_gate(btr, btp)
	var st_right: int = btr.director.st
	GmView.view_dir_x = -1
	btr.director.frame_gate(btr, btp)
	check(st_right == BossDirector.St.WAITING and btr.director.st != BossDirector.St.WAITING,
		"rd_ col 47 vs arena col 48: waits while view_dir_x 1, seals while view_dir_x -1")
	GmView.view_dir_x = 1
	btr.free()
	btp.free()

	print("== R-D: elevator ride view (Elevator_update_1 -> update_view_1 1/5) ==")
	# 512x768 shaft, View_Data 0. Elevator_update_1.gml:102 set_xy's the PC on
	# the cage inside PC_update_1 (PC_update_vertical), so update_view_1 sees
	# an ordinary PC move: no elevator view branch. Lift top 200 -> PC centre y
	# 224; snap yt = clamp(224-135, cam_yt_min 8, 760-270=490) = 89, xl 16
	# (rm_pages_x 2). VSPD 24 (4.4) = 1.5 px/f -> PC y 224 + floor(1.5k); view
	# diff = round(|pc - yc| / 5) (update_view_1a): tick 1 89, 2 90, 3 91;
	# 16 ticks: PC 248 (+24 px), yt 107; 60 ticks: PC 314, yt 173
	var eW := 64
	var eH := 96
	var eg := PackedInt32Array()
	eg.resize(eW * eH)
	for ex in eW:
		eg[94 * eW + ex] = 1
	var el := Elevator.make(256, 200, "40")
	el.solid = eg
	el.solid_w = eW
	el.solid_h = eH
	var ep := Player.new()
	ep.solid = eg
	ep.solid_w = eW
	ep.solid_h = eH
	ep.xl = 256 - (Player.WW >> 1)
	ep.yt = int(el.floor_y()) - Player.HH
	GmView.room_start(512, 768, 0)
	GmView.update(ep.xl + 8, ep.yt + 16)
	var e_yt0 := GmView.yt
	var e_xl0 := GmView.xl
	var e_seq := []
	var e_py := []
	ep._in_v = GameInput.D
	for k in 60:
		el.ride(ep)
		GmView.update(ep.xl + 8, ep.yt + 16)
		GmView.pc_cam_vars(ep.xl + 8, ep.yt + 16)
		e_seq.append(GmView.yt)
		e_py.append(ep.yt + 16)
	check(e_yt0 == 89 and e_xl0 == 16, "rd_ elevator room snap: yt 89, xl 16 (got %d,%d)" % [e_yt0, e_xl0])
	check(e_seq.slice(0, 3) == [89, 90, 91] and e_py[15] == 248 and e_seq[15] == 107
			and e_py[59] == 314 and e_seq[59] == 173,
		"rd_ elevator ride: yt 89,90,91 / 16f PC 248 yt 107 / 60f PC 314 yt 173 (got %s, %d/%d, %d/%d)"
			% [str(e_seq.slice(0, 3)), e_py[15], e_seq[15], e_py[59], e_seq[59]])
	el.free()
	ep.free()

	print("== R-D: GmView readers + bubble kind ==")
	var mn2 = MainD.new()
	var npl := Player.new()
	mn2.player = npl
	var ns := NightSkyLayer.new()
	ns.mn = mn2
	GmView.room_start(1024, 256, 1)
	GmView.update(512, 200)
	check(ns._view_rect() == Rect2(272, -22, 480, 270),
		"rd_ night sky view = GmView rect (StarSky_1_Draw.gml:11-12 viewXL/viewYT): (272,-22)")
	ns.free()
	mn2.free()
	npl.free()
	# Spawner_PoisonBubble_init2.gml:1-2 projectile 242 = RisingBubble ver 1;
	# init_RisingBubble.gml:5-10 hspd 4, vspd 228, facing 1
	var bhost := Node2D.new()
	var bsp := Spawner.new()
	bsp.kind = "bubble"
	bsp.position = Vector2(200, 300)
	bhost.add_child(bsp)
	var bpl := Player.new()
	var bpr = bsp._emit(bpl)
	check(bpr != null and bpr.kind == "risingbubble" and bpr.hspd == 4 and bpr.vspd == 228
			and bpr.facing == 1 and not bpr.despawn_offscreen_hor,
		"rd_ SpPoA emits RisingBubble (obj 242): hspd 4, vspd 228, facing 1, despawn_hor 0")
	bhost.free()
	bpl.free()
	GmView.room_start(256, 256, 1)


func _rb_view_checks() -> void:
	print("== R-B D-6: drawn camera == GmView (cam_to_gm_view) ==")
	var MainV: GDScript = load("res://scripts/main.gd")
	var c := Camera2D.new()
	get_root().add_child(c)
	c.make_current()
	# a room-bounded start (what _swap leaves for the free camera) must not
	# clamp the GmView-driven camera
	c.limit_left = 0
	c.limit_top = 0
	c.limit_right = 1024
	c.limit_bottom = 256
	var vsz := c.get_viewport_rect().size
	check(vsz == Vector2(480, 270), "rb_view viewport is the 480x270 GM view (got %s)" % vsz)
	# 1024x256, View_Data 1 (bottom-locked): g_Room_Start.gml:769-772
	# yt = rm_h - VIEW_PAD_YB - viewH = 256 - 8 - 270 = -22; PC x 512 ->
	# xl = clamp(512 - 240, cam_xl_min 0, cam_xl_max 1024-480=544) = 272
	GmView.room_start(1024, 256, 1)
	GmView.update(512, 200)
	var tl := _rb_view_tl(c, MainV)
	check(GmView.xl == 272 and GmView.yt == -22 and tl == Vector2i(272, -22),
		"rb_view 256-tall room: drawn top-left (272,-22) == GmView (got %s, view %d,%d)" % [tl, GmView.xl, GmView.yt])
	check(c.limit_top == -MainV.CAM_FREE_LIMIT and c.limit_bottom == MainV.CAM_FREE_LIMIT,
		"rb_view cam_to_gm_view opens the room limits")
	# left edge: PC x 16 -> clamp(16-240, 0, 544) = 0
	GmView.room_start(1024, 256, 1)
	GmView.update(16, 200)
	tl = _rb_view_tl(c, MainV)
	check(tl == Vector2i(0, -22), "rb_view left room edge: drawn top-left (0,-22) (got %s)" % tl)
	# right edge: PC x 1008 -> clamp(1008-240=768, 0, 544) = 544
	GmView.room_start(1024, 256, 1)
	GmView.update(1008, 200)
	tl = _rb_view_tl(c, MainV)
	check(tl == Vector2i(544, -22), "rb_view right room edge: drawn top-left (544,-22) (got %s)" % tl)
	# 512-wide (rm_pages_x == 2) pin, g_Room_Start.gml:774-778:
	# xl = rm_w_ - viewW_ = 256 - 240 = 16 wherever the PC stands
	GmView.room_start(512, 256, 1)
	GmView.update(40, 200)
	tl = _rb_view_tl(c, MainV)
	check(tl == Vector2i(16, -22), "rb_view 512-wide pinned room: drawn top-left (16,-22) (got %s)" % tl)
	# tall 1024x768 room, View_Data 0 (free vertical scroll): snap PC (512,100):
	# yt = clamp(100-135, cam_yt_min = VIEW_PAD_YT 8, cam_yt_max =
	# min(768, 768-8) - 270 = 490) = 8. PC jumps to y 500; update_view_1a
	# smooth: d = 500 - yc, diff = round(d/5): 357->71 (yt 79), 286->57
	# (yt 136), 229->46 (yt 182) after 3 ticks; xl stays 272 (x unchanged)
	GmView.room_start(1024, 768, 0)
	GmView.update(512, 100)
	var yt0 := GmView.yt
	for k in 3:
		GmView.update(512, 500)
		GmView.pc_cam_vars(512, 500)
	tl = _rb_view_tl(c, MainV)
	check(yt0 == 8 and GmView.yt == 182 and tl == Vector2i(272, 182),
		"rb_view tall room 1/5 smoothing: snap yt 8, 3 ticks -> drawn top-left (272,182) (got %d -> %s)" % [yt0, tl])
	# the shake offset rides on top (cam.offset is not part of the view)
	c.offset = Vector2(3, -3)
	tl = _rb_view_tl(c, MainV)
	check(tl == Vector2i(275, 179) and c.position == Vector2(GmView.xc(), GmView.yc()),
		"rb_view shake offset adds on top of the GmView centre (got %s)" % tl)
	c.offset = Vector2.ZERO
	c.free()
	GmView.room_start(256, 256, 1)


func _rb_checks() -> void:
	print("== R-B: kill-drop death timeline (state_EXPLODE/DROP_step) ==")
	var MainR: GDScript = load("res://scripts/main.gd")
	var host := Node2D.new()
	get_root().add_child(host)
	var keep_xp := Player.xp_pending
	var keep_c1 := GameObj.gcounter1
	# no drop: EXPLODE 37 pump ticks (timer 37 -> 0, explosion_DURATION1
	# init_vars_go_2a.gml:3), then `timer = XP_RISE_DURATION` 32
	# (state_EXPLODE_step.gml:5-8; g_Create.gml:1925); DROP pump ticks
	# decrement 32 -> 0: ticks 38..68 rise y -= counter1 & 1
	# (state_DROP_step.gml:4-10), tick 69 (timer 0) pays xp (:12-19).
	var g := GameObj.new()
	host.add_child(g)
	g.position = Vector2(100, 80)
	g.xp_award = 50
	g.dstate = GameObj.DState.EXPLODE
	g.death_timer = GameObj.EXPLO_DUR
	GameObj.gcounter1 = 0
	Player.xp_pending = 0
	var pay_tick := -1
	var drop_tick := -1
	var rise := 0
	var y0 := g.position.y
	for t in range(1, 80):
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		if g.dstate == GameObj.DState.DROP and drop_tick < 0:
			drop_tick = t
		g.death_tick()
		if Player.xp_pending > 0 and pay_tick < 0:
			pay_tick = t
		if g._death_done:
			break
	rise = int(y0 - g.position.y)
	# ticks 38..68 with counter1 = t (odd t rises): odd numbers in 38..68 = 15
	check(drop_tick == 38 and pay_tick == 69 and Player.xp_pending == 50 and rise == 15,
		"rb_ no-drop kill: DROP from tick 38, 15 px rise on odd counter1, 50 XP paid at tick 69 (got %d/%d/%d/%d)"
		% [drop_tick, pay_tick, Player.xp_pending, rise])
	# drop: EXPLODE leaves timer 0 -> the next pump tick (38) spawns the item
	# at the enemy (xl, yt), pays NO xp (`xp && !drop_item_obj`), no rise.
	var gd := GameObj.new()
	host.add_child(gd)
	gd.position = Vector2(100, 80)
	gd.xp_award = 50
	gd._drop_type = "_PBAG"
	gd._drop_ver = 4
	gd.dstate = GameObj.DState.EXPLODE
	gd.death_timer = GameObj.EXPLO_DUR
	Player.xp_pending = 0
	var spawn_tick := -1
	for t in range(1, 80):
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		gd.death_tick()
		if gd._death_done:
			spawn_tick = t
			break
	var dropped: ItemPickup = null
	for c in host.get_children():
		if c is ItemPickup:
			dropped = c
	check(spawn_tick == 38 and Player.xp_pending == 0 and dropped != null
			and dropped.position == Vector2(100, 80) and dropped.ver == 4 and dropped.is_drop,
		"rb_ drop kill: item on tick 38 at the enemy (xl, yt), ver 4, IS_DROP, no XP (got t%d xp%d %s)"
		% [spawn_tick, Player.xp_pending, str(dropped.position) if dropped != null else "none"])
	check(not gd._xp_can_draw, "rb_ drop carrier never sets xp_can_draw (no rising XP digits)")
	# GameObjectB_step.gml:76-82 snap: 4x6 grid, enemy (8,16) -> item x 12
	# (col 1), yb 32, _y = 31 (row 3). Col 1 rows 3..5 type 1 -> _y = (3-1)<<3
	# = 16 default; get_ground_y(12, 32 -> row 4, -1): rows 4,3 solid, row 2
	# air -> (2+1)<<3 = 24 -> yt = 24 - 16 = 8.
	var sol := PackedInt32Array()
	sol.resize(24)
	for r in [3, 4, 5]:
		sol[r * 4 + 1] = 1
	check(GameObj.drop_place(sol, 4, 6, 8, 16) == Vector2i(8, 8),
		"rb_ drop in a solid cell snaps up onto the run top (yt 8 = ground 24 - 16)")
	for r in [1, 2]:
		sol[r * 4 + 1] = 1
	# rows 1..5 solid, row 0 air -> (0+1)<<3 = 8 -> yt -8
	check(GameObj.drop_place(sol, 4, 6, 8, 16) == Vector2i(8, -8),
		"rb_ deeper run: get_ground_y climbs to its top (ground 8 -> yt -8)")
	sol[0 * 4 + 1] = 1
	# whole column solid: the walk leaves the grid -> _DEFAULT = 16 -> yt 0
	check(GameObj.drop_place(sol, 4, 6, 8, 16) == Vector2i(8, 0),
		"rb_ all-solid column: get_ground_y returns _DEFAULT (16) -> yt 0")
	var air := PackedInt32Array()
	air.resize(24)
	check(GameObj.drop_place(air, 4, 6, 8, 16) == Vector2i(8, 16),
		"rb_ drop over air keeps (xl, yt)")
	# down-search (+1): from row 0 in air, first solid row 3 -> 3 << 3 = 24
	var col := PackedInt32Array()
	col.resize(24)
	col[3 * 4 + 1] = 1
	check(GameObj.get_ground_y(col, 4, 6, 12, 0, 1, 40) == 24,
		"rb_ get_ground_y dir +1 returns the first solid row top ((row + !dir) << 3)")
	host.free()
	Player.xp_pending = keep_xp

	print("== R-B: Item below the view is removed (GOB_update_2.gml:2-7) ==")
	var kv := [GmView.rm_h, GmView.view_y_page_max, GmView.h]
	GmView.rm_h = 256
	GmView.view_y_page_max = 0
	GmView.h = GmView.VIEW_H
	# cam_yb_max = cam_yt_max() + viewH() = (min(256, 256 - 8) - 270) + 270 = 248;
	# removal at yt >= 248 + 24 = 272
	var ipc := Player.new()
	ipc.xl = 0
	ipc.yt = 0
	var low := _rb_drop_item(272)
	low.tick(ipc)
	var hi := _rb_drop_item(271)
	hi.tick(ipc)
	check(low.collected and low.is_queued_for_deletion() and not hi.collected,
		"rb_ drop at yt 272 (= cam_yb_max 248 + 24) is removed; yt 271 stays")
	check(GameObj.live_kill_drop_count([low, hi]) == 1,
		"rb_ a removed drop leaves update_kill_count's live IS_DROP cap")
	hi.free()
	ipc.free()
	GmView.rm_h = kv[0]
	GmView.view_y_page_max = kv[1]
	GmView.h = kv[2]

	print("== R-B: go_mgr update slots (GameObject_create.gml:84-116) ==")
	GameObj.go_mgr_room_start()
	var g1: Array = []
	var ok32 := true
	for i in 32:
		var n := GameObj.new()
		ok32 = ok32 and GameObj.gm_slot_register(n, "MoblA") and n.update_idx == i
		g1.append(n)
	var n33 := GameObj.new()
	check(ok32 and not GameObj.gm_slot_register(n33, "MoblA")
			and GameObj.available_update_idx_gob(32) == -1,
		"rb_ 32 GOB1 take dl_gob1 0..31; the 33rd is refused (-1 -> GameObject_create -4)")
	g1[5].free()
	check(GameObj.available_update_idx_gob(32) == 5 and GameObj.gm_slot_register(n33, "MoblA")
			and n33.update_idx == 5,
		"rb_ a freed occupant's slot 5 is the first available and is reused")
	g1[9]._death_done = true                         # state 0 after DROP
	var n34 := GameObj.new()
	check(GameObj.gm_slot_register(n34, "GeruA") and n34.update_idx == 9,
		"rb_ a finished death (state 0) frees its slot (available_update_idx_gob.gml:15)")
	GameObj.uidx_swap_gob = 12                        # ENIGMA (update_spell_effects.gml:134)
	var husk := GameObj.new()
	check(GameObj.gm_slot_register(husk, "Bot_A") and husk.update_idx == 12
			and g1[12].update_idx == -1 and GameObj.uidx_swap_gob == -1,
		"rb_ uIdxSwap_gob: the husk takes slot 12, the replaced GOB's update_idx -> -1")
	var it2 := ItemPickup.make("ItmF0")
	var trap := GameObj.new()
	GameObj.gm_slot_register(it2, "ItmF0")
	GameObj.gm_slot_register(trap, "FiRoA")
	check(int(it2.get_meta("update_idx", -9)) == 0 and trap.update_idx == 1,
		"rb_ GOB2 objects append to dl_gob2 (0, 1) whatever dl_gob1 holds")
	it2.collected = true
	var trap2 := GameObj.new()
	GameObj.gm_slot_register(trap2, "SpTrC")
	check(trap2.update_idx == 0, "rb_ a taken Item (state 0) frees its dl_gob2 index for reuse")
	var plain := Node2D.new()
	check(GameObj.gm_slot_register(plain, "NIAO") and not plain.has_meta("update_idx"),
		"rb_ a non-GOB object (NIAO: GameObject child) takes no slot")
	for n in g1:
		if is_instance_valid(n):
			n.free()
	for n in [n33, n34, husk, it2, trap, trap2, plain]:
		n.free()
	# N13 go_mgr counter: Room_Start 0, +1 per pump, 31 -> 0
	GameObj.go_mgr_room_start()
	for i in 31:
		GameObj.go_mgr_step_counter()
	var c31 := GameObj.go_mgr_counter
	GameObj.go_mgr_step_counter()
	check(c31 == 31 and GameObj.go_mgr_counter == 0,
		"rb_ g.go_mgr.counter steps 0..31 and wraps (update_GameObjectMgr.gml:1-8)")
	# ancestry tables vs extracted/meta/objects.json (Parent chains)
	var oj_path := ProjectSettings.globalize_path("res://").path_join("../extracted/meta/objects.json")
	var oj = JSON.parse_string(FileAccess.get_file_as_string(oj_path))
	if oj is Array:
		var par := {}
		for o in oj:
			par[str(o.Name)] = o.Parent
		var want1 := {}
		var want2 := {}
		for nm in par.keys():
			var c = par[nm]
			while c != null:
				if str(c) == "GOB1":
					want1[nm] = 1
				elif str(c) == "GOB2":
					want2[nm] = 1
				c = par.get(str(c))
		check(want1.keys().size() == GameObj.GOB1_OBJS.size() and want2.keys().size() == GameObj.GOB2_OBJS.size()
				and want1.keys().all(func(k): return GameObj.GOB1_OBJS.has(k))
				and want2.keys().all(func(k): return GameObj.GOB2_OBJS.has(k)),
			"rb_ GOB1_OBJS (%d) / GOB2_OBJS (%d) = objects.json descendants of GOB1 / GOB2"
			% [GameObj.GOB1_OBJS.size(), GameObj.GOB2_OBJS.size()])
	else:
		check(false, "rb_ extracted/meta/objects.json readable at " + oj_path)

	# combat_objver = GameObject_create.gml:25-26 _OBJ_NAME + hex_str(ver);
	# hex_str.gml one-arg: uppercase, odd length padded -> 1 "01", 10 "0A",
	# $123 "0123", 0 "00" (the data_go_prop2 o_name + "01" keys)
	var cg := GameObj.new()
	cg.set_combat("MoblA", 1)
	var cg_a := cg.combat_objver
	cg.set_combat("ItmF0", 10)
	check(cg_a == "MoblA01" and cg.combat_objver == "ItmF00A" and GameObj.hex_str(0x123) == "0123"
			and GameObj.hex_str(0) == "00",
		"rb_ combat_objver = name + hex_str(ver): MoblA01 / ItmF00A (got %s / %s)" % [cg_a, cg.combat_objver])
	cg.free()

	print("== R-B: one GM depth -> z path (GameObject_create.gml:132-135) ==")
	check(RenderLayers.z_for_gm_depth(-26, 3) == RenderLayers.GOB
			and RenderLayers.z_for_gm_depth(-36, 3) == RenderLayers.CHALLENGE_SECRET
			and RenderLayers.z_for_gm_depth(-20, 3) == RenderLayers.NO_Z
			and RenderLayers.z_for_gm_depth(129, 3) == 3
			and RenderLayers.z_for_gm_depth(-145, 61) == 61
			and RenderLayers.z_for_gm_depth(-145, 2) == RenderLayers.FLYER_FLOOR,
		"rb_ sprite band by table, depth >= 0 -> deeper ladder z, <= -128 -> >= FLYER_FLOOR")
	var mz = MainR.new()
	var fake := Node2D.new()
	# scene_loader z = file layer index (BG back-to-front), FG = 60 + index
	for spec in [["BG07_back", 0], ["BG06_PILLARS", 1], ["BG02_wall", 2], ["BG01_front", 3],
			["FG01_a", 61], ["FG03_b", 62]]:
		var L := Node2D.new()
		L.name = spec[0]
		L.z_index = spec[1]
		L.set_meta("pal_pi", 0)
		fake.add_child(L)
	mz.current = fake
	var keep_dn := Player.current_dungeon
	Player.current_dungeon = 0
	# Bagin 129 (Bagin_init2.gml:6): deeper = BG02 144 / BG06 240 / BG07 256 ->
	# max z 2 -> over BG02, under BG01 (z 3)
	var nb := Node2D.new()
	mz._apply_spawn_z(nb, "Bagin01", 1, {})
	# row _Depth-26 beats init2 129 (GameObject_create.gml:132-135) -> GOB
	var nb2 := Node2D.new()
	mz._apply_spawn_z(nb2, "Bagin01", 1, {"depth": -26})
	# Leever 259 (Leever_init2.gml:4): no slot deeper than 259 -> -1 (behind all)
	var nl := Node2D.new()
	mz._apply_spawn_z(nl, "LeevA", 1, {})
	# Backwall row -145: deeper FG01 (-128) z 61 -> 61 (under FG03 z 62)
	var nw := Node2D.new()
	mz._apply_spawn_z(nw, "Backwall01", 1, {"depth": -145})
	# Geldarm outside a dungeon: 241 (Geldarm_init2.gml:5-8) -> deeper BG07 z 0
	var ng := Node2D.new()
	mz._apply_spawn_z(ng, "GeldA", 1, {})
	check(nb.z_index == 2 and nb2.z_index == RenderLayers.GOB and nl.z_index == -1
			and nw.z_index == 61 and ng.z_index == 0,
		"rb_ Bagin 129 -> 2, row -26 -> GOB, Leever 259 -> -1, Backwall -145 -> 61, Geldarm 241 -> 0 (got %d/%d/%d/%d/%d)"
		% [nb.z_index, nb2.z_index, nl.z_index, nw.z_index, ng.z_index])
	# in a dungeon the LAST PILLAR slot wins: BG06 240 - 1 = 239 (:9-22) ->
	# deeper BG06 / BG07 -> z 1
	Player.current_dungeon = 1
	check(mz.geldarm_depth("") == 239, "rb_ dungeon Geldarm: PILLAR layer BG06 (240) - 1 = 239")
	var ng2 := Node2D.new()
	mz._apply_spawn_z(ng2, "GlzmA", 1, {})
	check(ng2.z_index == 1, "rb_ Gellzem shares the Geldarm depth path (z 1, got %d)" % ng2.z_index)
	Player.current_dungeon = keep_dn
	check(mz.gm_depth_for("GeruB", 1) == 227 and mz.gm_depth_for("GeruB", 2) == 259
			and mz.gm_depth_for("Blaze01", 6) == 177 and mz.gm_depth_for("Blaze01", 1) == MainR.NO_GM_DEPTH
			and mz.gm_depth_for("Boggnipp01", 1) == 128,
		"rb_ init2 depths: RockGeru 227/259, Blaze ver 6 177 (others default), Boggnipp 128")
	for n in [nb, nb2, nl, nw, ng, ng2]:
		n.free()
	fake.free()

	print("== R-B: Surface_Step shake + GameEnd_1B view lock ==")
	BossDirector.shake_timer = 24
	BossDirector.shake_sx = 3
	BossDirector.shake_sy = 3
	var keep_pref: bool = BossDirector.screen_shake_enabled
	BossDirector.screen_shake_enabled = true
	mz._surface_step_shake()                          # mode BOOT: not side-scroll
	check(BossDirector.shake_timer == 23,
		"rb_ the ScreenShake countdown runs outside the gameplay A2 (Surface_Step.gml:40-44)")
	BossDirector.screen_shake_enabled = keep_pref
	check(MainR.pin_view_lock(true, 0) == Vector2i(15, 15)
			and MainR.pin_view_lock(false, 4) == Vector2i(4, 7),
		"rb_ GameEnd_1B pin = view_lock_rm 15 (Cutscene_GameEnd_1B_update.gml:32-33); others lock_rm | 3")
	mz.free()
	GameObj.gcounter1 = keep_c1


## Wave 6: the randomizer's small gaps. Expected values from the GML named per check.
func _rando_misc_checks() -> void:
	print("== RM: randomizer, small gaps ==")
	var keep_ov := RandoData.overlay
	var keep_set := SaveGame.file_settings.duplicate()
	var keep_items := RandoData.spawn_item_override
	var db: Dictionary = SceneLoader.load_json("res://data/spawns.json")
	# g_Create.gml dl_RandoEnemy_OBJVER_A1/1/2/3 hold neither, and their Dripper / ENIGMA
	# difficulty is 0 (Rando_init_enemy_data.gml:38 for CappA)
	var en: Dictionary = SceneLoader.load_json("res://data/rando_enemies.json")
	var picks := JSON.stringify([en.pools, en.enigma_tiers, en.dripper_tiers])
	check(picks.contains("Bot_A01") and not picks.contains("CappA") and not picks.contains("GeruB"),
		"rm_ the randomizer never places a CappA or a GeruB (g_Create.gml enemy lists)")

	# --- a streamed Geldarm: Geldarm_init2.gml:8-12
	var MainR = load("res://scripts/main.gd")
	var mz = MainR.new()
	mz.enemy_db = SceneLoader.load_json("res://data/enemies.json")
	mz.player = Player.new()
	mz.player.solid.resize(64 * 32)
	mz.player.solid_w = 64
	mz.player.solid_h = 32
	var bg := Node2D.new()
	for spec in [["BG07_back", 0], ["BG03_mid", 1], ["BG01_front", 2]]:   # 256, 176, 128
		var L := Node2D.new()
		L.name = spec[0]
		L.z_index = spec[1]
		L.set_meta("pal_pi", 0)
		bg.add_child(L)
	mz.current = bg
	var keep_dn := Player.current_dungeon
	Player.current_dungeon = 0
	RandoData.overlay = {"_Randomize_Enemy_Spawn_WestA_7_PRXM00_Spawn_Datakey_Randomized": "_WestA_8_PRXM00"}
	var zs: Array = []
	for dk in ["_WestA_7_PRXM00", "_WestA_7_PRXM01"]:
		zs.append(mz.geldarm_depth(dk))
		var ge: GameObj = mz._make_regular_enemy("GeldA", 1, 64, 64, {}, dk)
		zs.append(ge.z_index)
		ge.free()
	check(zs[0] == 177 and zs[2] == 241 and zs[1] == mz.gm_depth_z(177) and zs[3] == mz.gm_depth_z(241),
		"rm_ a streamed Geldarm takes depth 177 with a randomized datakey, else 241 (got %s)" % [zs])
	Player.current_dungeon = keep_dn
	mz.player.free()
	mz.free()
	bg.free()

	# --- signs: NPC_init2.gml:166-184
	RandoData.overlay = {"_Town_Rando_Old_KasutoA": "_Saria", "_Town_Rando_RauruA": "_Rauru"}
	SaveGame.file_settings["_Randomize_Town_Locations"] = 1
	check(RandoData.sign_dialogue("00_07_", "_Old_Kasuto", "_TownA_15") == "00_13_"
			and RandoData.sign_dialogue("00_00_", "_Rauru", "_TownA_1") == "00_00_"
			and RandoData.sign_dialogue("00_07_", "_Old_Kasuto", "_TownA_C2") == "00_07_"
			and RandoData.sign_dialogue("00_07_", "", "_TownA_15") == "00_07_",
		"rm_ the sign of a moved Old Kasuto reads 00_13_, but not in a landlocked room")
	RandoData.overlay["_Town_Rando_Old_KasutoA"] = "_Old_Kasuto"
	var stays := RandoData.sign_dialogue("00_07_", "_Old_Kasuto", "_TownA_15")
	RandoData.overlay["_Town_Rando_Old_KasutoA"] = "_Saria"
	SaveGame.file_settings["_Randomize_Town_Locations"] = 0
	check(stays == "00_07_" and RandoData.sign_dialogue("00_07_", "_Old_Kasuto", "_TownA_15") == "00_07_",
		"rm_ ... nor where it did not move, or without the town setting")

	# --- dolls: go_spawn_priorities.gml:27-66, item_acquired.gml:46-49
	var keep_sd := SaveGame.start_dolls
	SaveGame.start_dolls = 2
	check(RandoData.item_acquired("_1UP01") and RandoData.item_acquired("_1UP02")
			and not RandoData.item_acquired("_1UP03"),
		"rm_ two start dolls: _1UP01 and _1UP02 are acquired, _1UP03 is not")
	var dolls: Array = []
	for t in db.rooms:
		var n := {}
		for row in db.tiles.get(str(db.rooms[t].tile), {}).get("spawns", []):
			var trig := str(row.get("trigger", ""))
			var dk := "%s_%s%02X" % [t, trig, int(n.get(trig, 0))]
			n[trig] = int(n.get(trig, 0)) + 1
			if (row.obj == "ItmG0") != (MainR.spawn_doll_id(dk, true) != ""):
				dolls.append("wrong " + dk)
			elif row.obj == "ItmG0":
				dolls.append(MainR.spawn_doll_id(dk, true))
	check(dolls == ["_1UP01", "_1UP02", "_1UP03", "_1UP04"],
		"rm_ the four authored dolls and their ids (1up_data; got %s)" % [dolls])
	RandoData.spawn_item_override = {"_DthMt_22_PRIO00": "_CANDLE", "_WestA_7_PRIO00": "_1UP03"}
	check(MainR.spawn_doll_id("_DthMt_22_PRIO00", true) == ""
			and MainR.spawn_doll_id("_WestA_7_PRIO00", true) == "_1UP03"
			and MainR.spawn_doll_id("_WestA_7_PRIO00", false) == "",
		"rm_ the placed item's id goes before the authored one")
	# a doll Link took counts too (Item_update_1.gml:303-309). Rows count from 1: the doll is
	# the 4th of _DthMt_22 and the 6th of _PalcB_16, where another PRIO row comes first
	SaveGame.start_dolls = 0
	var keep_con := SaveGame.consumed
	var keep_dk := RandoData.item_spawn_dk
	RandoData.spawn_item_override = {}
	RandoData.item_spawn_dk = {}
	var ids := ["_1UP01", "_1UP02", "_1UP03", "_1UP04"]
	SaveGame.consumed = {"_DthMt_22": [3], "_PalcB_16": [1, 5], "_WestA_00": [1]}
	var none := ids.filter(RandoData.item_acquired)
	SaveGame.consumed = {"_DthMt_22": [4], "_PalcB_16": [6]}
	var took := ids.filter(RandoData.item_acquired)
	var old_n := SaveGame._old_dolls()
	check(none == [] and took == ["_1UP01", "_1UP03"] and old_n == 2,
		"rm_ the dolls Link took are acquired, by their own spawn rows (got %s, %s, %d)" % [none, took, old_n])
	RandoData.spawn_item_override = {"_DthMt_22_PRIO00": "_CANDLE", "_PalcB_16_PRIO01": "_1UP01"}
	RandoData.item_spawn_dk = {"_CANDLE": "_DthMt_22_PRIO00", "_1UP01": "_PalcB_16_PRIO01"}
	SaveGame.consumed = {"_DthMt_22": [4]}
	var swapped := ids.filter(RandoData.item_acquired)
	SaveGame.consumed = {"_PalcB_16": [6]}
	check(swapped == [] and ids.filter(RandoData.item_acquired) == ["_1UP01"],
		"rm_ a placed doll is acquired where the randomizer put it")
	SaveGame.consumed = keep_con
	RandoData.item_spawn_dk = keep_dk
	SaveGame.start_dolls = keep_sd

	# --- palettes: Rando_randomize_palettes.gml:170-307, Rando_generate.gml:1191-1261
	var g := RandoGen.new()
	g.quest_num = 1
	g.seed_val = 0xC0FFEE
	g.randomize_palettes(db)
	var r1: Dictionary = g.sd_map.get("_Palette_Rando_WestA_1", {})
	var r2: Dictionary = g.sd_map.get("_Palette_Rando_WestA_2", {})
	check(r1.get("tile") == "WestA_001" and r2.get("tile") == "WestA_001" and r1.pal != r2.pal
			and not g.sd_map.has("_Palette_RandoWestA_001") and not g.sd_map.has("_Palette_Rando_PalcA_1"),
		"rm_ two rooms with one tile file roll their own palettes (:182-303)")
	RandoData.overlay = g.sd_map
	SaveGame.file_settings["_Randomize_Palette"] = 1
	var j: Dictionary = SceneLoader.load_json(SceneLoader.scene_json_path("WestA_001"))
	var shown: Array = []
	for room in ["_WestA_1", "_WestA_2"]:
		var tb := Palette.scene_table(j)
		RandoData.apply_palette_rando(tb, "WestA_001", j, room, "WestA_001")
		var row: Dictionary = g.sd_map["_Palette_Rando" + room]
		shown.append(tb[int(row.col)][1] == Color(str(row.pal[1])))
	check(shown == [true, true], "rm_ each room shows its own row (p_Room_Start_palette_rando.gml:28)")
	RandoData.overlay = {"_Palette_RandoWestA_001": r2}
	var old := Palette.scene_table(j)
	RandoData.apply_palette_rando(old, "WestA_001", j, "_WestA_1", "WestA_001")
	check(old[int(r2.col)][1] == Color(str(r2.pal[1])), "rm_ a file with rows by tile still shows them")

	# --- boss arenas: Rando_generate.gml:1162-1261; the palaces' own cells, 1019-1023
	g.set_sd("_PalcA_D_OWRC", 1)        # S4a moved palace A's own rooms: not read for the exit
	g.randomize_dungeon_boss(db)
	var cells := {"_Parapa_Palace": 0x3C64, "_Midoro_Palace": 0x6734, "_Island_Palace": 0x8961,
		"_Maze_Island_Palace": 0x5FD6, "_Palace_On_The_Sea": 0x7CB8, "_Three_Eye_Rock_Palace": 0xABAC}
	var arenas := 0
	var exits_ok := true
	var pal_ok := true
	RandoData.overlay = g.sd_map
	for d in RandoGen.DUNGEONS.slice(0, 6):
		var b = g.sd_map.get("_Boss_Scene_Name%s_Normal" % d.boss)
		if b == null:
			continue
		arenas += 1
		for host in RandoGen.DUNGEONS.slice(0, 6):       # palaces unmoved: a = b
			if str(host.boss) == str(b):
				exits_ok = exits_ok and int(g.sd_map.get(str(d.boss) + "10_OWRC", -1)) \
					== int(cells[host.name])
		var c_file := str(db.rooms[d.boss].tile)
		var b_file := str(db.rooms[b].tile)
		var cj: Dictionary = SceneLoader.load_json(SceneLoader.scene_json_path(c_file))
		var got := Palette.scene_table(cj)
		RandoData.apply_palette_rando(got, c_file, cj, str(d.boss), c_file)
		var own := Palette.scene_table(SceneLoader.load_json(SceneLoader.scene_json_path(b_file)))
		var ar: Dictionary = g.sd_map["_Palette_RandoArea" + str(b).substr(0, 7)]
		pal_ok = pal_ok and got[0][1] == Color(str(ar.bgr1[1])) and got[1][1] == Color(str(ar.bgr2[1])) \
			and got[2][1] == own[2][1]
	check(arenas >= 2 and exits_ok,
		"rm_ a moved arena's right exit leads to the cell of the palace it stands in (%d arenas)" % arenas)
	check(arenas >= 2 and pal_ok, "rm_ a moved arena wears the palette of the room it replaces")

	# --- Link: p_Room_Start.gml:240-247 + get_pc_skin_palette.gml:39-61, over PAL_PC_1 / PAL_PC_3
	RandoData.overlay = {"_Palette_PC01": {"tiers": [["#FCBCB0", "#112233", "#887000"], [],
		["#FCBCB0", "#445566", "#887000"]]}}
	var hex := func(key: int) -> Array:
		return Array(Player.palette_colors(key, false)).slice(0, 5).map(
			func(c: Color) -> String: return "#" + c.to_html(false).to_upper())
	check(hex.call(0) == ["#FCBCB0", "#112233", "#887000", "#010101", "#FCFCFC"]
			and hex.call(2) == ["#FCBCB0", "#445566", "#3E3E3E", "#010101", "#FCFCFC"],
		"rm_ only the tunic colour is random: hair, outline and sword stay (got %s)" % [[hex.call(0), hex.call(2)]])

	_rando_misc_zelda(db)
	RandoData.overlay = keep_ov
	RandoData.spawn_item_override = keep_items
	SaveGame.file_settings = keep_set


## The awake Zelda: Zelda_init2.gml:68-92, Zelda_update.gml:4-31, update_Dialogue.gml:200-206.
func _rando_misc_zelda(db: Dictionary) -> void:
	var keep := [SaveGame.quest_num, SaveGame.quests.duplicate(), Player.items,
		RandoData.hints_recorder.duplicate()]
	SaveGame.quest_num = 2
	SaveGame.quests.erase(ZeldaNPC.BOTTLE_QUEST)
	Player.items = 0
	var room := Node2D.new()
	get_root().add_child(room)
	var pl := Player.new()
	pl.solid.resize(96 * 32)
	pl.solid_w = 96
	pl.solid_h = 32
	var z := ZeldaNPC.new()
	z.ver = 2
	z.setup(false, null)
	z.pages = SceneLoader.load_json("res://data/dialogue.json")["0Z_01_"]
	z.rm_w_ = 384
	z.place_px(400, 136)               # centre 408 = rm_w_ + 24
	room.add_child(z)
	var row: Dictionary = db.tiles.WestA_000.spawns[-1]
	var itm := ItemPickup.make("ItmC5", 1)
	itm.scene_key = "_WestA_00"
	itm.spawn_i = 5
	itm.place_px(int(row.x), int(row.y))
	room.add_child(itm)
	pl.xl = 100
	pl.yt = 100
	var p02 := z.page_text()
	z.tick(pl)
	check(row.obj == "ItmC5" and itm.is_queued_for_deletion() and p02.begins_with("TAKE THIS")
			and Vector2i(pl.xl, pl.yt) == Vector2i(384 - 24 - 8, 136),
		"rm_ the awake Zelda takes the bottle, says page 02 and holds Link at rm_w_ - 24 (got %d,%d)" % [pl.xl, pl.yt])
	z._talking = true                    # her window has closed
	DialogueBox.is_open = false
	z.tick(pl)
	var given: ItemPickup = null
	for c in room.get_children():
		if c is ItemPickup and not c.is_queued_for_deletion():
			given = c
	check(given != null and given.obj_name == "ItmC5" and given.spawn_i == 5
			and Vector2i(given.position) == Vector2i(pl.xl + 8 - 8, pl.yt + 16 - 8),
		"rm_ ... then the bottle falls at Link (NPC_update_3.gml:7-12)")
	check(not SaveGame.has_quest(ZeldaNPC.BOTTLE_QUEST), "rm_ page 02 stays until he has it")
	Player.items |= 0x200000
	z.tick(pl)
	SaveGame.file_settings["_Zelda_Hint"] = 0
	var luck := z.page_text()
	check(SaveGame.has_quest(ZeldaNPC.BOTTLE_QUEST) and luck.ends_with("ON YOUR JOURNEY!"),
		"rm_ with the bottle: page 01, good luck")
	pl.xl = 100
	z.tick(pl)
	check(pl.xl == 100, "rm_ and Link is free to go")
	SaveGame.file_settings["_Zelda_Hint"] = 1
	RandoData.overlay = {"_Zelda_Hint_Dialogue": "THE FLUTE<IS IN<SARIA", "_Rando_Hint_Zelda_Hint_Hint_Num": 3,
		"_Rando_Hint03_Item": "_FLUTE"}
	RandoData.hints_recorder = {}
	z.talk(pl)
	check(z.page_text() == "THE FLUTE<IS IN<SARIA"
			and RandoData.hints_recorder.get("_Hint03_Dialogue") == "THE FLUTE IS IN SARIA",
		"rm_ under ZELDA HINT page 01 is her hint, and it is written down")
	room.free()
	pl.free()
	SaveGame.quest_num = keep[0]
	SaveGame.quests = keep[1]
	Player.items = keep[2]
	RandoData.hints_recorder = keep[3]


func _rb_drop_item(y: int) -> ItemPickup:
	var it := ItemPickup.make("ItmF0", 1)
	it.is_drop = true
	it.place_px(400, y)
	return it


func _sk_write(path: String, data: Variant) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(data if data is String else JSON.stringify(data))
	f.close()


func _sk_read(n: int) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(SaveGame.slot_path(n)))


## What a save file keeps, and what goes with it.
func _save_keep_checks() -> void:
	print("== sk_: what a save file keeps ==")
	var keep := [SaveGame.dir, SaveGame.current_slot, SaveGame.file_settings, SaveGame.file_seeds,
		SaveGame.quests, SaveGame.quest_num, RandoData.overlay, RandoData.hints_recorder,
		RandoData.full, RandoData.states.duplicate(), Player.xp, Player.items,
		SaveGame.challenges, SaveGame.consumed]
	DirAccess.make_dir_recursive_absolute("user://probe_slots/keep")
	SaveGame.dir = "user://probe_slots/keep/"
	SaveGame.current_slot = 1
	SaveGame.register_slot(1, "KEEP    ")
	SaveGame.load_save()

	# file_save.gml:60-86 has no f.dm_challenges and set_save_props_def.gml:39 clears it, so a
	# solved Challenge_SwitchB / BlockConfiguration is unsolved after a load. PushableMatching
	# and Secret01 are f.dm_quests (file_save.gml:73): they stay.
	SaveGame.set_challenge("_WestA_38", 4)
	SaveGame.set_session_challenge("_PalcF_1E", 1)
	check(SaveGame.challenge_done("_WestA_38", 4) and SaveGame.challenge_done("_PalcF_1E", 1),
		"sk_ both kinds of challenge are solved while the game runs")
	SaveGame.save("")
	SaveGame.load_save()
	check(SaveGame.challenge_done("_WestA_38", 4) and not SaveGame.challenge_done("_PalcF_1E", 1),
		"sk_ after a load only the dm_quests kind is")
	# a file of an older version of the port, which saved all four kinds
	var old := _sk_read(1)
	old["challenges"] = {"_MazIs_A0:5": true, "_PalcF_1E:1": true, "_EastA_A7:3": true,
		"_WestA_38:4": true, "_NoSuchRoom:7": true}
	old["xp"] = 321
	_sk_write(SaveGame.slot_path(1), old)
	SaveGame.load_save()
	var left := SaveGame.challenges.keys()
	left.sort()
	check(left == ["_EastA_A7:3", "_NoSuchRoom:7", "_WestA_38:4"] and Player.xp == 321,
		"sk_ an older file loses the plates and the block shape, nothing else (got %s)" % [left])

	# file_save.gml:12-48: erasing empties the three rando files and the hint recorder.
	var side := func() -> int:
		return int(FileAccess.file_exists(RandoData.sidecar_path(2))) \
			+ int(FileAccess.file_exists(RandoData.tileset_path(2))) \
			+ int(FileAccess.file_exists(RandoGen.spoiler_path(2)))
	var litter := func() -> void:
		for p in [RandoData.sidecar_path(2), RandoData.tileset_path(2), RandoGen.spoiler_path(2)]:
			_sk_write(p, {"_Found_Hint": "{\"_Hint01_Item\":\"_RAFT\"}"})
		RandoData.hints_recorder = {"_Hint01_Item": "_RAFT"}
	SaveGame.register_slot(2, "KEEP    ")
	litter.call()
	SaveGame.eliminate_slot(2)
	check(side.call() == 0 and RandoData.hints_recorder.is_empty()
		and not SaveGame.read_slot_card(2).created, "sk_ an erased file takes its rando files along")
	litter.call()                                # erased by an older version of the port
	SaveGame.register_slot(2, "KEEP    ")
	check(side.call() == 0 and RandoData.hints_recorder.is_empty(),
		"sk_ a new name in an empty slot finds none of them")
	litter.call()
	SaveGame.register_slot(2, "KEEP    ", 2)
	check(side.call() == 3, "sk_ quest 2 in the same file keeps them (_WILL_ELIMINATE = 0)")
	SaveGame.eliminate_slot(2)

	# g_Room_Start.gml:392-415 comes after file_load.gml:170-183: xpNext out of this file's costs
	var setts := {"_Randomize_Level_Cost": 1}
	SaveGame.current_slot = 3
	SaveGame.register_slot(3, "KEEP    ", 1, setts, {1: 777, 2: 777 ^ 0xFFFFFFFF})
	RandoGen.generate_for_slot(3, 777, [1], setts, false)
	SaveGame.load_save()
	var low := mini(Player.xp_next_for(0), mini(Player.xp_next_for(1), Player.xp_next_for(2)))
	SaveGame.current_slot = 1
	SaveGame.register_slot(1, "KEEP    ")
	Player.xp_next = 0
	SaveGame.current_slot = 3
	SaveGame.load_save()
	check(Player.xp_next == low, "sk_ XP for the next level from the file's own costs (%d, lowest %d)"
		% [Player.xp_next, low])
	SaveGame.current_slot = 1
	SaveGame.load_save()
	check(Player.xp_next == 50, "sk_ and 50 in a plain file after it (got %d)" % Player.xp_next)

	# file_save.gml:49-61: quest 2 is written into the map the file holds, and "_XP" is not among
	# the keys: the XP last saved stays, what was won since is lost (file_load.gml:50 reads it).
	Player.xp = 3500
	SaveGame.save("")
	Player.xp = 100
	SaveGame.quest2_rollover()
	SaveGame.load_save()
	check(SaveGame.quest_num == 2 and Player.xp == 3500,
		"sk_ quest 2 starts with the XP last saved (got %d)" % Player.xp)

	# Kakusu_update_defeated.gml:6-13 stores each look, file_load.gml:53-54 reads the map as it
	# was. A save of before holds `true` for a look: no look.
	var beaten := SaveGame.kakusu
	SaveGame.kakusu = {}
	SaveGame.defeat_kakusu("_TestRoom", 1, 2)
	SaveGame.defeat_kakusu("_TestRoom", 2, 0)
	SaveGame.kakusu["03_Sprite_Type"] = true
	SaveGame.save("")
	SaveGame.load_save()
	check(SaveGame.kakusu == {"_TestRoom:1": true, "_TestRoom:2": true, "_Defeated_Count": 2,
			"01_Sprite_Type": 2, "02_Sprite_Type": 0},
		"sk_ the looks of the beaten Kakusu survive a load (got %s)" % [SaveGame.kakusu])
	SaveGame.kakusu = beaten

	# update_Dialogue.gml:52-55: the save house stores clamp(xp + xpPending - xpDrain, 0, 9999);
	# ContinueSaveScreen_step.gml:47 stores the plain xp. Neither changes the running one.
	var flow := [Player.xp_pending, Player.xp_drain]
	var stored: Array = []
	for row in [[100, 50, 0, true], [100, 50, 0, false], [100, 0, 30, true], [20, 0, 30, true],
			[9990, 50, 0, true]]:
		Player.xp = row[0]
		Player.xp_pending = row[1]
		Player.xp_drain = row[2]
		SaveGame.save("", row[3])
		stored.append(int(_sk_read(SaveGame.current_slot)["xp"]))
	check(stored == [150, 100, 70, 0, 9999] and Player.xp == 9990,
		"sk_ the save house stores the XP still running in or out (got %s)" % [stored])
	Player.xp_pending = flow[0]
	Player.xp_drain = flow[1]

	# file_load.gml:22, 25-27: quest 1..2, the three levels 1..9
	var held: Array = []
	for row in [[0, 0], [7, 12], [2, 5]]:
		var odd := _sk_read(SaveGame.current_slot)
		odd["quest_num"] = row[0]
		for k in ["atk", "mag", "lif"]:
			odd[k] = row[1]
		_sk_write(SaveGame.slot_path(SaveGame.current_slot), odd)
		SaveGame.load_save()
		held.append([SaveGame.quest_num, Player.atk_level, Player.level_mag, Player.level_lif])
	check(held == [[1, 1, 1, 1], [2, 9, 9, 9], [2, 5, 5, 5]],
		"sk_ quest and levels are held in their range (got %s)" % [held])

	# FileSelect_register_file.gml:12-54 and Cutscene_GameEnd_1B_update.gml:507: the start items
	# come again in quest 2 only when one of the 18 settings was on. _Randomize_Enemy_Difficulty
	# (on by default) is not one of them.
	var again: Array = []
	for k in ["_Randomize_Enemy_Difficulty", "_Randomize_XP"]:
		SaveGame.register_slot(1, "KEEP    ", 1, {k: 1, "_File_Start_Items": 1})
		SaveGame.current_slot = 1
		SaveGame.load_save()
		SaveGame.quest2_rollover()
		again.append(Player.items)
	check(again == [0, 1], "sk_ start items in quest 2 only for a rando file (got %s)" % [again])

	for n in [1, 2, 3]:
		SaveGame.eliminate_slot(n)
	SaveGame.dir = keep[0]
	SaveGame.current_slot = keep[1]
	RandoData.clear()
	SaveGame.file_settings = keep[2]
	SaveGame.file_seeds = keep[3]
	SaveGame.quests = keep[4]
	SaveGame.quest_num = keep[5]
	RandoData.overlay = keep[6]
	RandoData.hints_recorder = keep[7]
	RandoData.full = keep[8]
	RandoData.states = keep[9]
	Player.xp = keep[10]
	Player.items = keep[11]
	SaveGame.challenges = keep[12]
	SaveGame.consumed = keep[13]
	Player.recompute_xp_next_on_load()


func _ss_clean() -> void:
	for fn in DirAccess.get_files_at(SaveGame.dir):
		FileAccess.set_read_only_attribute(SaveGame.dir + fn, false)      # of a run that broke off
		DirAccess.remove_absolute(SaveGame.dir + fn)


## A small game in slot 1 with this XP, as text; the folder is empty afterwards.
func _ss_game(xp: int) -> String:
	SaveGame.register_slot(1, "SAFE    ")
	SaveGame.load_save()
	Player.xp = xp
	SaveGame.save("")
	var t := FileAccess.get_file_as_string(SaveGame.slot_path(1))
	_ss_clean()
	return t


## No GML behind these: file_save.gml writes straight into the file. The rule is that no save
## gets lost, whenever the program ends and whatever happened to a file.
func _save_safe_checks() -> void:
	print("== ss_: no save gets lost ==")
	var keep := [SaveGame.dir, SaveGame.current_slot, SaveGame.file_settings, SaveGame.file_seeds,
		SaveGame.quests, SaveGame.quest_num, RandoData.overlay, RandoData.hints_recorder,
		RandoData.full, RandoData.states.duplicate(), Player.xp, Player.items,
		SaveGame.challenges, SaveGame.consumed, Player.skills, Player.atk_level]
	DirAccess.make_dir_recursive_absolute("user://probe_slots/safe")
	SaveGame.dir = "user://probe_slots/safe/"
	SaveGame.current_slot = 1
	SaveGame.file_settings = {}
	SaveGame.file_seeds = {}
	_ss_clean()
	var p := SaveGame.slot_path(1)
	var old := _ss_game(1000)
	var new := _ss_game(2000)
	# Every moment at which the program can end while save() replaces 1000 XP by 2000, and what
	# the next start has to find: [name, .bak, .tmp] and the XP. .bak is the save before (500).
	var older := _ss_game(500)
	var got: Array = []
	for row in [[old, older, new.left(300)], [old, older, new], [old, null, new], [null, old, new],
			["", older, new], [new.left(300), old, new], [new, old, new], [new, old, null]]:
		_ss_clean()
		for i in 3:
			if row[i] != null:
				_sk_write(p + ["", ".bak", ".tmp"][i], row[i])
		Player.xp = -1
		SaveGame.load_save()
		got.append(Player.xp)
	check(got == [1000, 1000, 1000, 2000, 2000, 2000, 2000, 2000],
		"ss_ a save that was cut short: the old one or the new one is there (got %s)" % [got])
	# the same moments while a slot is erased: there is no .bak, .tmp holds the empty card
	var card := JSON.stringify({"save_created": 0, "save_name": "        "})
	got = []
	for row in [[old, card.left(9)], [old, card], [null, card], [card, card], [card, null]]:
		_ss_clean()
		for i in 2:
			if row[i] != null:
				_sk_write(p + ["", ".tmp"][i], row[i])
		got.append(SaveGame.read_slot_card(1).created)
	check(got == [true, true, false, false, false], "ss_ and an erasure cut short (got %s)" % [got])
	_ss_clean()
	_sk_write(p + ".bak", old)
	check(not SaveGame.read_slot_card(1).created and SaveGame.load_save() == "",
		"ss_ a file the player took away stays away")

	# no way back to the game that was there before
	var gone: Array = []
	for way in [func(): SaveGame.eliminate_slot(1), func(): SaveGame.register_slot(1, "NEXT    "),
			func(): SaveGame.quest2_rollover()]:
		_ss_clean()
		SaveGame.register_slot(1, "SAFE    ")
		SaveGame.load_save()
		SaveGame.save("")
		SaveGame.save("")
		var had := FileAccess.file_exists(p + ".bak")
		way.call()
		gone.append(had and Array(DirAccess.get_files_at(SaveGame.dir)) == ["save_1.json"])
	check(gone == [true, true, true], "ss_ erased, new and quest 2: no copy of the game before (got %s)" % [gone])
	# quest 2 is one write: what is carried over is in the first file that says quest 2
	Player.skills = 3
	Player.atk_level = 6
	SaveGame.quest_num = 1
	SaveGame.save("")
	SaveGame.quest2_rollover()
	var q2 := _sk_read(1)
	check(int(q2.quest_num) == 2 and int(q2.skills) == 3 and int(q2.atk) == 6
		and not FileAccess.file_exists(p + ".bak"), "ss_ quest 2 is written once, with skills and levels")

	# a file nobody can read: its bytes stay, also a second time, and with the world of the slot
	_ss_clean()
	var side := RandoData.sidecar_path(1)
	for t in [old.left(-1), new.left(-1), new.left(-1)]:
		_sk_write(p, t)
		_sk_write(side, {"_Quest01_Rando_Data": t.left(20)})
		SaveGame.register_slot(1, "NEXT    ")
		DirAccess.remove_absolute(p)
	var stem := SaveGame.dir + "save_1.damaged"
	check(FileAccess.get_file_as_string(stem) == old.left(-1)
		and FileAccess.get_file_as_string(stem + "2") == new.left(-1)
		and not FileAccess.file_exists(stem + "3")
		and FileAccess.file_exists(SaveGame.dir + "save_1_Rando_Data.damaged")
		and not FileAccess.file_exists(side), "ss_ damaged files are kept, each one once")
	_save_refused_checks()
	_damaged_card_checks()
	_world_again_checks()
	_save_type_checks()
	# rm_data_init_*.gml: a room whose own spawn list is empty has no spawns, also when its
	# tile file is another room's that has some. main.gd reads the same rows this way.
	var rooms: Dictionary = SceneLoader.load_json("res://data/spawns.json")["rooms"]
	var rows := RandoGen.room_rows(SceneLoader.load_json("res://data/spawns.json"))
	var bare := rooms.keys().filter(func(r): return rooms[r].has("spawns") and rooms[r].spawns.is_empty())
	check(bare.has("_DthMt_39") and bare.all(func(r): return rows[r].is_empty()),
		"ss_ the generator finds no spawns in the %d rooms with an empty list" % bare.size())
	# read from .bak: the next save keeps the damaged file and leaves the good .bak alone
	_ss_clean()
	_sk_write(p, new.left(-1))
	_sk_write(p + ".bak", old)
	SaveGame.load_save()
	var xp := Player.xp
	SaveGame.save("")
	check(xp == 1000 and FileAccess.get_file_as_string(stem) == new.left(-1)
		and FileAccess.get_file_as_string(p + ".bak") == old and int(_sk_read(1).xp) == 1000,
		"ss_ a damaged file is replaced by the save before it")

	_ss_clean()
	SaveGame.dir = keep[0]
	SaveGame.current_slot = keep[1]
	SaveGame.file_settings = keep[2]
	SaveGame.file_seeds = keep[3]
	SaveGame.quests = keep[4]
	SaveGame.quest_num = keep[5]
	RandoData.overlay = keep[6]
	RandoData.hints_recorder = keep[7]
	RandoData.full = keep[8]
	RandoData.states = keep[9]
	Player.xp = keep[10]
	Player.items = keep[11]
	SaveGame.challenges = keep[12]
	SaveGame.consumed = keep[13]
	Player.skills = keep[14]
	Player.atk_level = keep[15]
	Player.recompute_xp_next_on_load()


## A file that cannot be written: the caller is told, the old file stays, and nobody is stuck.
## (The game reports each refused file once with push_error; these are switched off here.)
func _save_refused_checks() -> void:
	_ss_clean()
	SaveGame.register_slot(1, "SAFE    ")
	SaveGame.load_save()
	Player.xp = 1000
	var p := SaveGame.slot_path(1)
	var got := [SaveGame.save("")]
	var good := FileAccess.get_file_as_string(p)
	FileAccess.set_read_only_attribute(p, true)
	Engine.print_error_messages = false
	Player.xp = 2000
	Player.skills = 3
	var ds := DeathScreen.new()
	ds.phase = DeathScreen.Phase.CONTINUE_SAVE
	ds._cs_state = DeathScreen.CsState.IDLE
	ds._cs_idx = DeathScreen.OPT_SAVE
	GameInput.pause_pressed = true
	ds._tick_continue_save()
	var stays: bool = ds._cs_state == DeathScreen.CsState.IDLE
	got += [SaveGame.save(""), SaveGame.set_file_setting("_X", 1), SaveGame.register_slot(1, "NEXT    "),
		SaveGame.eliminate_slot(1), SaveGame.quest2_rollover()]
	check(got == [true, false, false, false, false, false] and FileAccess.get_file_as_string(p) == good,
		"ss_ a write-protected save: every writer says no, the file is as it was (got %s)" % [got])
	check(SaveGame.quest_num == 1 and Player.xp == 2000 and Player.skills == 3,
		"ss_ and the run after a refused quest 2 is still the run of quest 1")
	FileAccess.set_read_only_attribute(p, false)
	SaveGame.file_settings = {}
	ds._tick_continue_save()
	check(stays and ds._cs_state == DeathScreen.CsState.SELECTED and int(_sk_read(1).xp) == 2000,
		"ss_ SAVE & QUIT goes on only when the game is saved")
	ds.free()

	# REGISTER while a folder of that name stands in the place of slot 1
	_ss_clean()
	DirAccess.make_dir_absolute(p)
	var fs := FileSelect.new()
	fs.build_visuals = false
	fs.open()
	var offered: Array = []
	for i in 2:
		GameInput.pause_pressed = true
		fs.main_cursor = FileSelect.SAVE_FILE_MAX
		fs._main_update()
		offered.append(fs.register_file_num)
		fs.register_cursor = FileSelect.ROW_DONE
		fs._register_update()
		offered.append([fs.cards[0].created, fs.cards[1].created, fs.state_pending == FileSelect.STATE_MAIN])
	GameInput.pause_pressed = false
	check(offered == [1, [false, false, true], 2, [false, true, true]],
		"ss_ a file that cannot be made is no card, and the next slot is offered (got %s)" % [offered])
	fs.free()
	Engine.print_error_messages = true
	DirAccess.remove_absolute(p)
	SaveGame.current_slot = 1


## A file nobody can read, without a good .bak: marked, taken, not to be played, only to be erased.
func _damaged_card_checks() -> void:
	var good := _ss_game(1000)
	var fs := FileSelect.new()
	fs.build_visuals = false
	var row := func(a, b, c, a_bak = null) -> Array:       # the files of the slots -> what the page does
		_ss_clean()
		for i in 3:
			if [a, b, c][i] != null:
				_sk_write(SaveGame.slot_path(i + 1), [a, b, c][i])
		if a_bak != null:
			_sk_write(SaveGame.slot_path(1) + ".bak", a_bak)
		fs.open()
		var stops: Array = []
		var at := 4
		for i in 5:
			at = FileSelect.cursor_move_main(at, 1, fs._created(), fs._taken())
			stops.append(at)
		return [fs.names.duplicate(), fs.registered.duplicate(), stops, fs._free_slot(),
			FileSelect.cursor_move_eliminate(3, 1, fs._taken())]
	var none := "        "
	var got: Array = [row.call(good.left(300), good, null), row.call(good.left(300), good, ""),
		row.call("", "[1]", "{"), row.call(good.left(300), null, null, good), row.call(good, good, good)]
	check(got == [
		[["DAMAGED ", "SAFE    ", none], [false, true, false], [1, 3, 4, 1, 3], 3, 0],
		[["DAMAGED ", "SAFE    ", "DAMAGED "], [false, true, false], [1, 4, 1, 4, 1], 0, 0],
		[["DAMAGED ", "DAMAGED ", "DAMAGED "], [false, false, false], [4, 4, 4, 4, 4], 0, 0],
		[["SAFE    ", none, none], [true, false, false], [0, 3, 4, 0, 3], 2, 0],
		[["SAFE    ", "SAFE    ", "SAFE    "], [true, true, true], [0, 1, 2, 4, 0], 0, 0]],
		"ss_ a damaged file is marked and counts as taken (got %s)" % [got])
	# erased, and its text stays in a file
	row.call(good.left(300), good, good)
	fs.eliminate_cursor = 0
	GameInput.pause_pressed = true
	fs._eliminate_update()
	GameInput.pause_pressed = false
	check(fs.names == [none, "SAFE    ", "SAFE    "] and fs._free_slot() == 1 and fs.eliminate_cursor == 1
		and FileAccess.get_file_as_string(SaveGame.dir + "save_1.damaged") == good.left(300),
		"ss_ it can be erased, and a copy of it stays")
	fs.free()


## The message of a failed save: one, 4 seconds of real time, for slots and randomizer files only.
func _save_notice_checks() -> void:
	var keep := [SaveGame.dir, SaveGame.current_slot, SaveGame.file_settings, RandoData.hints_recorder]
	SaveGame.dir = "user://probe_slots/safe/"
	SaveGame.current_slot = 1
	_ss_clean()
	var up := func() -> bool: return is_instance_valid(SaveNotice._now) and not SaveNotice._now.is_queued_for_deletion()
	SaveGame.register_slot(1, "SAFE    ")
	SaveGame.load_save()
	RandoData.hints_recorder = {"_Found_Hint_Num": "01"}
	Engine.print_error_messages = false
	var files := [SaveGame.slot_path(1), RandoData.sidecar_path(1)]
	_sk_write(files[1], "{}")
	for f in files:
		FileAccess.set_read_only_attribute(f, true)
	SaveGame.save("")
	check(not up.call(), "ss_ no message without a running game")
	var before := current_scene
	var scene := Node.new()
	get_root().add_child(scene)
	current_scene = scene
	var prefs := OptionsMenu.prefs_path
	OptionsMenu.prefs_path = "user://not_there/prefs.json"
	OptionsMenu.save_prefs()
	OptionsMenu.prefs_path = prefs
	check(not up.call(), "ss_ and none for the preferences")
	SaveGame.save("")                                       # the slot and the hints both fail
	var one := SaveNotice._now
	check(up.call() and one.layer > RenderLayers.CL_UI and SaveNotice.LINES[0] == "SAVE FAILED",
		"ss_ a refused save is told to the player")
	for i in 39:
		one._process(0.1)
	var there: bool = up.call()
	SaveGame.set_file_setting("_X", 1)
	there = there and SaveNotice._now == one
	for i in 39:
		one._process(5.0)                                   # a frame that took long
	there = there and up.call()
	one._process(0.1)
	one._process(0.1)
	check(there and not up.call(), "ss_ for 4 seconds, and a second one only starts the time again")
	for f in files:
		FileAccess.set_read_only_attribute(f, false)
	Engine.print_error_messages = true
	SaveGame.save("")
	check(not up.call(), "ss_ a good save says nothing")
	current_scene = before
	scene.free()
	_ss_clean()
	SaveGame.dir = keep[0]
	SaveGame.current_slot = keep[1]
	SaveGame.file_settings = keep[2]
	RandoData.hints_recorder = keep[3]


## A randomizer file whose world is gone. file_load.gml:78-125 leaves the tables empty and plays
## the normal world. One seed builds one world, so the lost one can be made again.
func _world_again_checks() -> void:
	_ss_clean()
	var setts := RandoGen.debug_lane_settings()
	SaveGame.register_slot(1, "WORLD   ", 1, setts, {1: 4242, 2: 4242 ^ 0xFFFFFFFF}, true)
	SaveGame.load_save()
	var side := RandoData.sidecar_path(1)
	var world := RandoData.overlay.duplicate(true)
	var tiles := RandoData.tileset.duplicate(true)
	DirAccess.remove_absolute(side)
	DirAccess.remove_absolute(RandoData.tileset_path(1))
	SaveGame.load_save()
	check(world.size() > 1000 and RandoData.overlay == world and RandoData.tileset == tiles
		and RandoData.spawn_item_override.size() > 100 and FileAccess.file_exists(side),
		"ss_ the lost world is built again and equals the first one (%d rows)" % world.size())
	# Rando_generate.gml:228-236 puts every table back before it starts: with the XP of another
	# file still in memory the seed builds the same world (the merchant's prices ask for it)
	var plain := setts.duplicate()
	plain["_Randomize_XP"] = 0
	StatTables.reset()
	var first := JSON.stringify(RandoGen.build_world(2, 4251, [1], plain)).md5_text()
	StatTables.ensure_live_xp()
	for i in StatTables.dl_xp.size():
		StatTables.dl_xp[i] = 5000
	check(JSON.stringify(RandoGen.build_world(2, 4251, [1], plain)).md5_text() == first,
		"ss_ a seed builds the same world after a file with other XP")
	SaveGame.load_save()
	# the file has quest 1 only, quest 2 is running: that quest is added, the hints stay
	RandoData.hints_recorder = {"_Hint01_Item": "_RAFT"}
	SaveGame.save("")
	RandoData.load_for_slot(1, 2)
	var full := SaveGame.read_json(side)
	check(RandoData.active() and RandoData.overlay != world and full.has("_Quest01_Rando_Data")
		and full.has("_Quest02_Rando_Data") and RandoData.hints_recorder == {"_Hint01_Item": "_RAFT"},
		"ss_ a world without the running quest gets it, the found hints stay")
	# not for the developer's overlay file, nor for a normal game with the default settings
	RandoData.debug_file = SaveGame.dir + "none.txt"
	RandoData.load_for_slot(1, 1)
	var lane := RandoData.active()
	RandoData.debug_file = ""
	_ss_clean()
	SaveGame.register_slot(1, "PLAIN   ", 1, {"_Randomize_Enemy_Difficulty": 1}, {1: 4242, 2: 7})
	SaveGame.load_save()
	check(not lane and not RandoData.active() and not FileAccess.file_exists(side),
		"ss_ but a normal game or --rando-file gets no world")
	SaveGame.file_settings = {}
	SaveGame.file_seeds = {}


## Right JSON with a wrong value in one field. The field gets what a file without it gets, the
## others load, and nothing of the game played before is left.
func _save_type_checks() -> void:
	_ss_clean()
	SaveGame.register_slot(1, "TYPES   ", 1, {}, {1: 5, 2: 7})
	SaveGame.load_save()
	SaveGame.file_start_puzzles(5, false)
	SaveGame.mark_consumed("_WestA_00", 2)
	SaveGame.mark_explored("_PalcA_D", 1)
	SaveGame.mark_spell_seq_done("_PalcF_5", 1)
	SaveGame.set_barrier_state("_PalcG_1", 1, 3)
	SaveGame.set_quest("_MidoChurch_Open")
	Player.keys_by_dungeon = {1: 2}
	Player.xp = 1234
	SaveGame.save("WestA_000")
	var good := _sk_read(1)
	var held := JSON.stringify(SaveGame._run_data("", 0))
	# as the file wrote it: numbers come back as floats and are whole numbers again
	Player.xp = 0
	SaveGame.load_save()
	check(JSON.stringify(SaveGame._run_data("", 0)) == held, "ss_ all fields come back as they were saved")
	var differs: Array = []
	for k in good:
		var texts := {}
		for v in ["gone", null, "x", [[]], [{}], {"x": [null]}, 1e30]:
			var d := good.duplicate(true)
			d[k] = v
			if v is String and v == "gone" or (v is String and good[k] is String):
				d.erase(k)
			_ss_clean()
			_sk_write(SaveGame.slot_path(1), d)
			SaveGame.quests = {"_Before": true}
			SaveGame.explored = {"_Before_p1": true}
			Player.lives = 77
			Player.xp = 77
			SaveGame.load_save()
			texts[JSON.stringify(SaveGame._run_data("", Player.xp))] = true
			# a map that is there but holds nothing usable
			if v is Dictionary and k == "keys_acquired":
				texts.erase(texts.keys().back())
		if texts.size() != 1 or "_Before" in texts.keys()[0] or "77," in texts.keys()[0]:
			differs.append(k)
	check(good.size() == 48 and differs == [], "ss_ a field of a wrong type loads like a missing one (not so: %s)" % [differs])
	var none: Array = []
	for t in ["[1,2]", "5", "null", "   "]:
		_ss_clean()
		_sk_write(SaveGame.slot_path(1), t)
		none.append(SaveGame.load_save() + str(SaveGame.read_slot_card(1).created))
	check(none == ["false", "false", "false", "false"], "ss_ a file that is no game is none (got %s)" % [none])
	SaveGame.file_seeds = {}
