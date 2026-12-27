extends SceneTree
## Headless palace-systems probe: elevator ride physics + key-door behavior,
## driven directly on a synthetic solid grid (no rendering).
## Run: godot --headless --path . -s tests/probe_palace.gd

var fails := 0


## Stand-in for Main: ChallengeSwitch only touches these two. The door in the real room: sweep/pass2/switch_door.gd.
class MainStub:
	extends Node
	var closed_exits := {}
	var opened_exits := {}


## Stand-in for Main as the Moai host: the reward node latches the mouth exit
## via `opened_exits` and asserts `cutscene_active` (task #208c).
class MoaiMainStub:
	extends Node
	var opened_exits := {}
	var cutscene_active := false


## Stand-in for Main as an NPC host: NPC._ensure_door_art reads `world` (the
## scene's TileWorld) off its parent to reach the scene root's tile layers.
class DoorHostStub:
	extends Node2D
	var world


## Stand-in for Main as the NPC_2 gag host: _npc2_gag calls host._make_regular_
## enemy(name, ver, x, y, {pal}) and adds the returned mob as a child. Mirrors
## main.gd:2913's essential steps for the two objects the gag spawns (Bot_A /
## Ache01) -- construct, wire solid, apply the per-spawn "_PI" palette override.
class GagHostStub:
	extends Node2D
	var grid: PackedInt32Array
	var gw := 0
	var gh := 0
	var current_town := "_Saria"
	func _make_regular_enemy(oname: String, ver: int, _x: int, _y: int, s: Dictionary = {}) -> GameObj:
		var e: GameObj = null
		if oname == "Bot_A":
			var b := EnemyBot.new()
			b.set_version(ver)
			e = b
		else:                                          # "Ache01"
			e = EnemyAmbush.make(EnemyAmbush.Kind.ACHE, {}, ver)
		e.solid = grid
		e.solid_w = gw
		e.solid_h = gh
		var sp := str(s.get("pal", ""))
		if sp in ["ORG", "RED", "BLU", "PUR"] and e.pal_override == "":
			e.pal_override = sp                        # PI_MOB_BLU -> "BLU"
		e.add_to_group("enemies")
		return e


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  OK   ", msg)
	else:
		printerr("  FAIL ", msg)
		fails += 1


## A minimal 8px TileSet with one atlas tile, for synthetic tile-layer fixtures
## (TileDB.resolve returns -1 under headless -s, so real scenes paint 0 cells).
func _qpc_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(8, 8)
	var src := TileSetAtlasSource.new()
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	src.texture = ImageTexture.create_from_image(img)
	src.texture_region_size = Vector2i(8, 8)
	src.create_tile(Vector2i(0, 0))
	ts.add_source(src, 0)
	return ts


## Build a synthetic _EastA_59 fixture: a "Scene" root (32 rows -> block row0 14)
## with a BG0202 (Block_DEPTH) layer painting `cells`, plus an FG0203 aquifer.
func _qpc_build_scene(cells: Array) -> Node2D:
	var ts := _qpc_tileset()
	var scene := Node2D.new()
	scene.name = "Scene"
	scene.set_meta("map_size_px", Vector2i(96 * 8, 32 * 8))
	var bg := TileMapLayer.new()
	bg.name = "L06_BG0202"
	bg.tile_set = ts
	for cell in cells:
		bg.set_cell(cell, 0, Vector2i(0, 0))
	scene.add_child(bg)
	var fg := TileMapLayer.new()
	fg.name = "L07_FG0203"
	fg.tile_set = ts
	fg.set_cell(Vector2i(0, 29), 0, Vector2i(0, 0))
	scene.add_child(fg)
	return scene


## Count how many of `cells` are still painted on the scene's Block_DEPTH layer
## (BG0202). -1 if the scene/layer is missing. (qpc_ waterfall probe.)
func _qpc_painted(scene: Node2D, cells: Array) -> int:
	if scene == null:
		return -1
	var bg: TileMapLayer = null
	for c in scene.get_children():
		if c is TileMapLayer and (c as TileMapLayer).name.contains("BG0202"):
			bg = c as TileMapLayer
			break
	if bg == null:
		return -1
	var n := 0
	for cell in cells:
		if bg.get_cell_source_id(cell) != -1:
			n += 1
	return n


func _init() -> void:
	# save-file traffic sandbox (same pattern as the other probes): probe-driven
	# rites hit real save code — the crystal ceremony below reaches CrystalHolder
	# RESTORE and crystal_holder.gd:81 calls SaveGame.save(), which was rewriting
	# the player's REAL user://save_1.json every run (#217 audit F3, task #220).
	DirAccess.make_dir_recursive_absolute("user://probe_slots")
	SaveGame.dir = "user://probe_slots/"
	var W := 40
	var H := 40
	var grid := PackedInt32Array()
	grid.resize(W * H)
	for y in H:
		for x in W:
			grid[y * W + x] = 1 if y >= 35 else 0     # floor at row 35+

	print("== XV2: extractor-v2 recovered combat rows + typed exits ==")
	# combat.json rows the old parse_objects dropped via the cur-object clobber
	# (RESEARCH_EXTRACTOR_V2 §1.1-1.2; sequential rewrite 2026-07-10).
	check(int(CombatData.obj("SpTrB", 1).get("atk_lvl", -1)) == 3,
		"xv2_ SpTrB 01 row recovered: atk 3 (GameObjectData_Create data_go_prop2:421)")
	check(int(CombatData.obj("Mace1", 1).get("atk_lvl", -1)) == 5,
		"xv2_ Mace1 projectile row recovered: atk 5 (data_go_prop2:1457)")
	check(int(CombatData.obj("BarrA", 1).get("atk_lvl", -1)) == CrystalBarrier.ATTACK_LEVEL,
		"xv2_ BarrA 01 atk == CrystalBarrier.ATTACK_LEVEL mirror (data_go_prop2:391)")
	check(int(CombatData.obj("FaBlA", 1).get("atk_lvl", -1)) == 1
		and int(CombatData.obj("PushA", 1).get("atk_lvl", -1)) == 2
		and int(CombatData.obj("SpikeTrapD", 1).get("atk_lvl", -1)) == 4
		and int(CombatData.obj("SpTrA", 1).get("atk_lvl", -1)) == 3,
		"xv2_ hazard base tiers in json: FaBlA 1 / PushA 2 / SpikeTrapD 4 / SpTrA 3")
	# typed exits + the Great-Palace connector (§2c: the 12 etB2/etB3 doors were
	# DEAD -- type null fell into num-routing and num==0 read as an entry anchor).
	var xv2f := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	var xv2db: Dictionary = JSON.parse_string(xv2f.get_as_text())
	var xv2rooms: Dictionary = xv2db.get("rooms", {})
	var xv2gp: Dictionary = {}
	for xe in xv2rooms.get("_EastA_65", {}).get("exits", []):
		if str(xe.get("name", "")) == "_EastA_6500":
			xv2gp = xe
	check((int(xv2gp.get("type", 0)) & 240) == 16
		and str(xv2gp.get("goto", "")) == "_PalcH_600",
		"xv2_ Great-Palace connector _EastA_6500: DOOR class (etB2 & 240 == 16, "
		+ "PC_update_1c:208), goto _PalcH_600")
	var xv2dest := str(xv2rooms.get("_PalcH_6", {}).get("tile", ""))
	check(xv2dest != "" and FileAccess.file_exists(
		"res://data/rm_tile_data/%s/%s.json" % [xv2dest.substr(0, 5), xv2dest]),
		"xv2_ connector goto resolves: _PalcH_6 tile '%s' exists" % xv2dest)
	var xv2pf: Dictionary = {}
	for xe in xv2rooms.get("_PalcF_12", {}).get("exits", []):
		if str(xe.get("name", "")) == "_PalcF_1240":
			xv2pf = xe
	check(int(xv2pf.get("type", -1)) == 262144 and int(xv2pf.get("num", -1)) == 64
		and int(xv2pf.get("x", 0)) == -32 and int(xv2pf.get("w", 0)) == 192
		and str(xv2pf.get("goto", "")) == "_PalcF_1580",
		"xv2_ ev() unary-minus row _PalcF_1240 present, etA1-typed "
		+ "(0|FallScene_BIT_DOWN, RoomData_Create:418)")

	print("== ELEVATOR: rides down, pins the PC, stops at the shaft floor ==")
	var el := Elevator.make(160, 80, "40")            # centre col20, top row10
	el.solid = grid
	el.solid_w = W
	el.solid_h = H
	var p := Player.new()
	p.solid = grid
	p.solid_w = W
	p.solid_h = H
	p.xl = 160 - (Player.WW >> 1)
	p.yt = int(el.floor_y()) - Player.HH               # feet on the cage floor
	p.elevator = el
	GameInput.held = GameInput.D                       # hold Down
	var start := el.yt
	for i in 20:
		p.tick()
	check(el.yt == start + 30, "descends 1.5 px a frame with Down held (%d -> %d)" % [start, el.yt])
	check(p.yt == el.floor_y() - Player.HH, "PC feet pinned to the cage floor")
	check(int(p.vspd) == 0 and p.ogr == 0, "PC vspd zeroed while riding")
	GameInput.jump_pressed = true
	GameInput.jump_held = true
	p.tick()
	GameInput.jump_pressed = false
	GameInput.jump_held = false
	check(p.ogr == 0 and p.yt == el.floor_y() - Player.HH, "no jump off a lift (PC_update_vertical.gml:1-9)")
	for i in 300:
		p.tick()
	# GM: descent stops when the RIDER lands (feet on the row-35 floor), not the cage
	check(absi(p.yt + Player.HH - 35 * 8) <= 2, "descent stops when the rider lands (feet=%d)" % (p.yt + Player.HH))
	# Up reverses direction
	GameInput.held = GameInput.U
	var before_up := el.yt
	for i in 10:
		p.tick()
	check(el.yt == before_up - 15, "reverses upward with Up held")
	GameInput.held = 0
	# Elevator_update.gml: it takes hold of him where his feet meet the band [0,34,25,9]
	p.elevator = null
	p.xl = el.xl + 4
	p.yt = el.yt + 34 - Player.HH + 4
	el.tick(p)
	var got_on := p.elevator == el
	p.elevator = null
	p.yt = el.yt + 60
	el.tick(p)
	check(got_on and p.elevator == null, "the cage claims Link by its body box only")
	p.elevator = null
	el.free()
	p.free()

	print("== LOCKED DOOR: key opens+consumes, no key stays shut, magic key bypasses ==")
	var g2 := PackedInt32Array()
	g2.resize(W * H)
	for gx in W:                                       # floor row at y=160
		g2[20 * W + gx] = 1
	var pl := Player.new()
	pl.solid = g2
	pl.solid_w = W
	pl.solid_h = H
	pl.xl = 100
	pl.yt = 100
	GmView.xl = 0
	GmView.yt = 0
	GameObj.gcounter1 = 0                              # slot -1 touches on even frames
	var d := LockedDoor.new()
	d.solid = g2
	d.solid_w = W
	d.place_px(pl.xl + 8, pl.yt)                       # data spawn mid-air
	# GM LockedDoor_init2 ground-snaps: top = GROUND_Y − 48 (session-18 rd 2)
	check(d.yt == 160 - 48, "door ground-snaps to floor−48 (yt=%d)" % d.yt)
	var cell := (d.yt >> 3) * W + ((pl.xl + 8) >> 3)
	check(g2[cell] == 0, "the door writes no wall tiles: it is an object that shoves (LockedDoor_update:36-49)")
	# keys are per-dungeon since session 18 (get_key_count model)
	Player.items = 0
	Player.current_dungeon = 1
	Player.keys_by_dungeon = {}
	d.tick(pl)
	check(not d.opened and pl.hspd == 256 - 4 and pl.control1_timer == 24,
		"no key: door stays locked and shoves Link 4 away for 24 frames (pushback_pc_and_go)")
	GameObj.gcounter1 = 1
	pl.hspd = 16
	d.tick(pl)
	check(pl.hspd == 16, "on the frames between it does not touch him (GO_can_collide_this_frame)")
	GameObj.gcounter1 = 0
	Player.keys_by_dungeon = {1: 2}
	d.tick(pl)
	# LockedDoor_update.gml:99-124 — the key starts an 18-frame ceremony:
	# counter=1, PC velocities zeroed + g.pc_lock = 16777215 (:103-107); the PC
	# stays LOCKED until counter >= 18 (:2-33), then pc_lock = 0 + state = 0.
	check(not d.opened and d.counter == 1, "key starts the 18f ceremony (not open yet)")
	check(Player.key_count(1) == 1, "exactly one key consumed")
	check(pl.pc_lock and pl.hspd == 0 and pl.vspd == 0, "ceremony freezes the PC (pc_lock, velocities zeroed)")
	for cf in 16:
		d.tick(pl)
	check(not d.opened and pl.pc_lock, "still sealed+locked at counter 17")
	d.tick(pl)                                        # counter -> 18
	check(d.opened, "door opens at ceremony frame 18")
	check(not pl.pc_lock, "pc_lock released at ceremony end (:15)")
	var d2 := LockedDoor.new()
	d2.solid = g2
	d2.solid_w = W
	d2.place_px(pl.xl + 8, pl.yt)
	Player.keys_by_dungeon = {}
	Player.items = LockedDoor.MAGIC_KEY
	d2.tick(pl)
	for cf in 17:
		d2.tick(pl)
	check(d2.opened and Player.key_count(1) == 0, "Magical Key opens without consuming a key")
	pl.pc_lock = false
	Player.items = 0
	Player.current_dungeon = 0

	print("== LOCKED DOOR: in-wall spawn skips the wall (get_ground_y semantics) ==")
	# PalcA_041 pattern (§6.16): the data spawn sits INSIDE the wall above
	# the doorway gap; get_ground_y skips the leading solid run, then the
	# next solid top is the floor: wall rows 10-20, gap 21-26, floor 27.
	var gdw := PackedInt32Array()
	gdw.resize(W * H)
	for gxw in W:
		gdw[27 * W + gxw] = 1
	for rww in range(10, 21):
		gdw[rww * W + 36] = 1
	var dw := LockedDoor.new()
	dw.solid = gdw
	dw.solid_w = W
	dw.place_px(288, 120)
	check(dw.yt == 216 - 48, "in-wall spawn snaps to the gap floor - 48 (yt=%d)" % dw.yt)
	dw.free()

	print("== BOSS HP BAR: unit math (Boss_HPBar_udp) ==")
	check(BossDirector.hp_bar_units(64, 64) == 8 and BossDirector.hp_bar_units(32, 64) == 4
		and BossDirector.hp_bar_units(1, 64) == 1,
		"units = hp div (max div 8), clamped 1..8 while alive")

	print("== TORCH: candle walk-by box is TOP-LEFT anchored (TorchA_update:11-16) ==")
	# GM: rectInRect(bodyHB, pc.x−3, pc.y−4, 6, 6) — the box spans
	# [pc.y−4, pc.y+2]. Boundary case: pc centre 1px ABOVE the body top must
	# ignite (the round-2 regression treated y−4 as a centre and missed).
	var tor := Torch.new()
	tor.position = Vector2(200, 120)                   # body [120, 136]
	Player.items = 1                                   # the candle
	pl.xl = 200 + 4 - (Player.WW >> 1)
	pl.yt = (120 - 1) - (Player.HH >> 1)               # pc centre y = 119
	tor.tick(pl)
	check(tor.is_lit, "walk-by ignites with the pc centre 1px above the body")
	# BodyHB, not the 8x16 sprite box: row HBac 41 = (1, -8, 6, 26)
	# (init_body_hb_data.gml:150-155) -> body [112, 138) for yt 120. The old
	# check placed the pc centre at 114 (box [110,116)) against a [120,136]
	# sprite box; vs the GM BodyHB that box OVERLAPS (110 < 138, 116 > 112),
	# so the no-ignite boundary is centre yt-10 = 110 (box [106,112): 112 > 112
	# fails rectInRect's strict test) and centre 111 ignites.
	var tor2 := Torch.new()
	tor2.position = Vector2(200, 120)
	pl.yt = (120 - 10) - (Player.HH >> 1)              # centre y = 110: box ends 112 = HB top
	tor2.tick(pl)
	check(not tor2.is_lit, "box bottom pc.y+2 = BodyHB top (yt-8) does not ignite")
	var tor3 := Torch.new()
	tor3.position = Vector2(200, 120)
	pl.yt = (120 - 9) - (Player.HH >> 1)               # centre y = 111: box [107,113) overlaps 112
	tor3.tick(pl)
	check(tor3.is_lit, "box bottom 1px into the BodyHB top (yt-8) ignites")
	tor3.free()
	Player.items = 0
	tor.free()
	tor2.free()
	d.free()
	d2.free()
	pl.free()

	print("== ELEVATOR CAGE: GM geometry (floor pin = top + 40) ==")
	var el2 := Elevator.make(160, 80, "40")
	el2.solid = grid
	el2.solid_w = W
	el2.solid_h = H
	check(el2.floor_y() == 120, "cage floor = top + 40 (feet pin)")
	check(Elevator.HH == 48 and Elevator.CHAIN_CNT == 5, "cage 48 tall, 5 chain links")
	el2.free()

	print("== ELEVATOR GATING: shaft-core up-probe + rider-lands down-stop ==")
	# UP: solid at the plate-edge columns must NOT block (the 24px plates overhang
	# the 16px shaft); solid==1 at the core (xl+4 / xl+12) must block.
	var g4 := PackedInt32Array()
	g4.resize(W * H)
	var e4 := Elevator.make(160, 160, "40")   # core = 152..168
	e4.solid = g4
	e4.solid_w = W
	e4.solid_h = H
	# Elevator_update_1.gml:26-36: x = xl + 4 + 8i (i 0..2) at yt + 8 = columns 19..21, row 20;
	# the cage's left edge, x 148, is column 18
	var p4 := Player.new()
	p4.solid = g4
	p4.solid_w = W
	p4.solid_h = H
	p4.xl = 152
	var ride_up := func(clm: int, v: int) -> bool:
		g4.fill(0)
		if clm >= 0:
			g4[20 * W + clm] = v
		e4.solid = g4
		p4.solid = g4
		e4.yt = 157
		e4._ysub = 0
		p4.yt = e4.floor_y() - Player.HH
		p4.cs = 0
		p4._in_v = GameInput.U
		e4.ride(p4)
		return e4.yt < 157
	check([ride_up.call(-1, 0), ride_up.call(18, 1), ride_up.call(19, 1), ride_up.call(21, 1), ride_up.call(19, 2)]
			== [true, true, false, false, true],
		"only solid 1 over the cage's three columns stops the ride up")
	# DOWN: no cage probe; the RIDER's landing stops it (_PC_CS & 4)
	p4._in_v = GameInput.D
	p4.cs = 4
	var y4 := e4.yt
	e4.ride(p4)
	check(e4.yt == y4, "rider's feet landing stops the descent")
	p4.cs = 0
	e4.ride(p4)
	check(e4.yt == y4 + 1 or e4.yt == y4 + 2, "down free while the rider's feet are free")
	e4.free()
	p4.free()

	print("== SWORDHB2: the point box clanks, but does not wound ==")
	var g5 := PackedInt32Array()
	g5.resize(W * H)
	var pw := Player.new()
	pw.solid = g5
	pw.solid_w = W
	pw.solid_h = H
	pw.xl = 100
	pw.yt = 100
	pw.x_scale = 1
	pw.ogr = 0
	pw.behavior = Player.Behavior.STAB_STAND
	var tgt := EnemyEmplace.make(EnemyEmplace.Kind.ATTA, {"hp": 4, "xp": 2, "pal": "ORG", "spr_a": "spr_Atta_1a", "spr_b": "spr_Atta_1a", "h": 16}, 1)
	tgt.solid = g5
	tgt.solid_w = W
	tgt.solid_h = H
	tgt.set_combat("Atta01", 1)               # body row 1 = [2,3,13,11]
	tgt.place_px(pw.xl + 20, pw.yt - 1)       # body band 102..113; blade band 107..111 -> hits
	tgt.vspd = 0
	# SwordHB2 hangs on Link's centre: y 116 - 5 = 111, 4 + 3 high (PC_init.gml:496-502,
	# PC_update_sword_hb.gml:55-68). Lower the target until the 4 px blade misses
	tgt.yt = pw.yt + 9                        # body 112..123; blade 107..111; HB2 111..118
	tgt.cs = 4                                # GOB_body_collide_pc_sword.gml:10
	tgt.react_sword = 0xFF00                  # armoured: every stance clanks
	var r := tgt.resolve_sword_hit(pw, tgt.body_box())
	check(r == GameObj.CLANKED, "SwordHB2 alone clanks off armour (r=%d)" % r)
	tgt.react_sword = 255
	var hb2_hp := tgt.cur_hp
	r = tgt.resolve_sword_hit(pw, tgt.body_box())
	check(r == 0 and tgt.cur_hp == hb2_hp, "SwordHB2 alone never wounds (:62-66) (r=%d)" % r)
	tgt.free()
	pw.free()

	print("== SPRITE META: origins from data.win resource order ==")
	check(SpriteMeta.by_id(545) == "spr_Elevator_2a_WRB", "sprite id 545 resolves (elevator body)")
	check(SpriteMeta.by_id(549) == "spr_Crystal_1a", "sprite id 549 resolves (crystal)")
	var mi: Array = SpriteMeta.info("spr_Elevator_2a_WRB")
	check(int(mi[0]) == 24 and int(mi[2]) == 12, "elevator body 24 wide, origin x 12")

	print("== PALETTES: data-driven per version (combat.json pal) ==")
	check(str(CombatData.obj("GeldA", 1).get("pal")) == "PUR", "GeldA v1 palette = PUR (GM PId)")
	check(str(CombatData.obj("Bot_A", 2).get("pal")) == "RED", "Bot_A v2 palette = RED")
	check(str(CombatData.obj("IrKnA", 3).get("pal")) == "BLU", "IrKnA v3 palette = BLU")

	print("== NPC SHADE VARIANTS (C1.1: PAL_NPC_* string swaps) ==")
	# GM p_init.gml build_pal fills the W/R/B/G base slots; C_* ints are byte-order
	# R=lo/G/B=hi (VERIFIED vs the extracted mob sets: C_RED3=#D82800, C_PUR3=
	# #8000F0). The port maps base #FFFFFF/#FF0000/#0000FF/#00FF00 -> these 4.
	var vb: ShaderMaterial = Palette.npc_variant_material("BLU1")
	var vbto: PackedColorArray = vb.get_shader_parameter("c_to")   # C_RED1,C_VLT3,C_BLK1,C_BLK1
	check(vbto[0].is_equal_approx(Color("#FCBCB0")) and vbto[1].is_equal_approx(Color("#2038EC"))
		and vbto[2].is_equal_approx(Color("#010101")) and vbto[3].is_equal_approx(Color("#010101")),
		"c1_ PAL_NPC_BLU1 = [C_RED1,C_VLT3,C_BLK1,C_BLK1] (p_init.gml:778)")
	var vp1to: PackedColorArray = Palette.npc_variant_material("PUR1").get_shader_parameter("c_to")
	check(vp1to[0].is_equal_approx(Color("#FCBCB0")) and vp1to[1].is_equal_approx(Color("#8000F0"))
		and vp1to[2].is_equal_approx(Color("#010101")) and vp1to[3].is_equal_approx(Color("#010101")),
		"c1_ PAL_NPC_PUR1 = [C_RED1,C_PUR3,C_BLK1,C_BLK1] (p_init.gml:780)")
	var vp4to: PackedColorArray = Palette.npc_variant_material("PUR4").get_shader_parameter("c_to")
	check(vp4to[0].is_equal_approx(Color("#FCBCB0")) and vp4to[1].is_equal_approx(Color("#A7A9A7"))
		and vp4to[2].is_equal_approx(Color("#44009C")) and vp4to[3].is_equal_approx(Color("#010101")),
		"c1_ PAL_NPC_PUR4 = [C_RED1,C_GRY2,C_PUR4,C_BLK1] (p_init.gml:785)")
	var vbfrom: PackedColorArray = vb.get_shader_parameter("c_from")
	check(vbfrom[0].is_equal_approx(Color("#FFFFFF")) and vbfrom[1].is_equal_approx(Color("#FF0000")),
		"c1_ variant remaps the base W/R slots (mob-material shape)")
	# apply_gm_palette threads the 3 authored sites (init2 write / _Palette extra).
	var m6 := NPC.new()
	m6.obj_name = "NPC_6"
	m6.ver = 2
	m6.apply_gm_palette("PUR")
	check(m6.material == Palette.npc_variant_material("PUR4"),
		"c1_ NPC_6 master -> PAL_NPC_PUR4 (NPC_init2:218 init2 write wins)")
	m6.free()
	var bil := NPC.new()
	bil.obj_name = "NPC_9"
	bil.ver = 10
	bil.apply_gm_palette("BLU", "09_0A_")
	check(bil.material == Palette.npc_variant_material("BLU1"),
		"c1_ Bill NPC_9 v10 DK090A -> PAL_NPC_BLU1 (East_A:569 _Palette)")
	bil.free()
	var brb := NPC.new()
	brb.obj_name = "NPC_1"
	brb.ver = 1
	brb.apply_gm_palette("PUR", "01_0C_")
	check(brb.material == Palette.npc_variant_material("PUR1"),
		"c1_ Barb NPC_1 v1 DK010C -> PAL_NPC_PUR1 (West_A:722 _Palette)")
	brb.free()
	# a plain NPC_1 (no authored _Palette) stays on the mob class, not a variant
	var plainn := NPC.new()
	plainn.obj_name = "NPC_1"
	plainn.ver = 1
	plainn.apply_gm_palette("RED", "01_15_")
	check(plainn.material != null and plainn.material != Palette.npc_variant_material("PUR1"),
		"c1_ plain NPC_1 (no _Palette) uses the mob class, not a variant")
	plainn.free()

	print("== MOBLIN TOWNSPERSON (C1.2: NPC_9 v3 forced sprite 415) ==")
	check(ResourceLoader.exists("res://assets/enemies/spr_NPC_Moblin_1a_1_0.png"),
		"c1_ sprite 415 art shipped (spr_NPC_Moblin_1a_1)")
	var mob := NPC.make("NPC_9", "TownA_075", 1, "01_0D_", "", 3, "PUR")
	check(mob._tex_a != null and mob._draw_off == Vector2.ZERO,
		"c1_ NPC_9 v3 wears the Moblin sheet at draw_off (0,0) (NPC_init2:53-55)")
	mob.free()

	print("== CRYSTAL HOLDER: touch -> rise -> flash -> restore -> palaces_done ==")
	var g3 := PackedInt32Array()
	g3.resize(W * H)
	var pl3 := Player.new()
	pl3.solid = g3
	pl3.solid_w = W
	pl3.solid_h = H
	pl3.xl = 100
	pl3.yt = 130
	pl3.ogr = 0                                  # grounded

	print("== FALLING BLOCK: land -> 2x2 solid break-160 masonry; body = head clunk ==")
	var W2 := 40
	var H2 := 40
	var gfb := PackedInt32Array()
	gfb.resize(W2 * H2)
	var tw := TileWorld.new()
	tw.w = W2
	tw.h = H2
	tw.solid = gfb
	var brk := PackedInt32Array()
	brk.resize(W2 * H2)
	tw.break_tiles = brk
	root.add_child(tw)                                 # so queue_free is valid
	var blk := FallingBlock.make(null)
	blk.solid = tw.solid
	blk.solid_w = W2
	blk.solid_h = H2
	blk.world_ref = tw
	blk.place_px(160, 224)                              # col 20, top row 28 (2x2 = rows 28-29)
	root.add_child(blk)
	blk._land()
	check(tw.solid[28 * W2 + 20] == 1 and tw.solid[28 * W2 + 21] == 1
		and tw.solid[29 * W2 + 20] == 1 and tw.solid[29 * W2 + 21] == 1,
		"landed block writes a 2x2 solid footprint")
	check((tw.break_tiles[28 * W2 + 20] & 255) == 160
		and (tw.break_tiles[29 * W2 + 21] & 255) == 160,
		"footprint tagged break-160 (re-smashable pile-up)")
	check(blk.dead, "block despawns after converting to tiles")
	# head clunk: a mid-air body overlap starts the 17f crumble (counter=1), no land
	var blk2 := FallingBlock.make(null)
	blk2.solid = gfb
	blk2.solid_w = W2
	blk2.solid_h = H2
	blk2.place_px(80, 80)                               # mid-air (no floor here)
	var pfb := Player.new()
	pfb.solid = gfb
	pfb.solid_w = W2
	pfb.solid_h = H2
	pfb.xl = 80
	pfb.yt = 84                                         # body overlaps the block
	pfb.iframes_timer = 0
	pfb.stun_timer = 0
	GmView.xl = 0
	GmView.yt = 0
	GameObj.gcounter1 = 0                               # slot -1 tests on even frames
	blk2.tick(pfb)
	check(blk2.counter == 1, "body contact starts the crumble (counter=1) — the head clunk")
	check(not blk2.dead, "head-clunk block keeps falling (breaks over 17f, not instantly)")
	blk2.free()
	pfb.free()
	tw.free()

	print("== SPIKE TRAP A: vertical slider reflects at the floor + re-arms the pause ==")
	var Ws := 40
	var Hs := 40
	var gsl := PackedInt32Array()
	gsl.resize(Ws * Hs)
	for gxs in Ws:
		gsl[20 * Ws + gxs] = 1                         # floor row 20 (y=160)
		gsl[5 * Ws + gxs] = 1                          # ceiling row 5
	var pcz := Player.new()
	pcz.solid = gsl
	pcz.solid_w = Ws
	pcz.solid_h = Hs
	pcz.xl = 8
	pcz.yt = 8                                          # far from the traps
	var sl := SpikeTrap.make_slider({"dir": 4, "speed": 32, "duration": 2, "extras": []},
		0, 0, 160, 80)
	sl.solid = gsl
	sl.solid_w = Ws
	sl.solid_h = Hs
	sl.place_px(160, 80)
	check(int(sl.vspd) == 32, "down slider starts vspd +32 (sign_(dir&5))")
	var reversed := false
	for i in 200:
		sl.tick(pcz)
		if sl.vspd & 128:
			reversed = true
			break
	check(reversed, "slider reflects off the floor (vspd negates to up)")
	check(sl.idle_timer > 0, "idle pause re-armed on the reflect")
	sl.free()

	# Phase 1: contact tier. Base = combat.json SpTrA 01 atk 3 (GameObjectData_
	# Create data_go_prop2 line 416, row recovered by extractor-v2);
	# SpikeTrapA_init2.gml:72-74 -> $06 in PalcF/PalcG (runtime area override).
	var _prev_area := GameObj.area_prefix
	GameObj.area_prefix = "EastA"
	var sa := SpikeTrap.make_slider({"dir": 4, "speed": 32, "duration": 2, "extras": []},
		0, 0, 160, 80)
	check(sa.attack_level == 3, "SpikeTrapA base atk 3 (non-palace area)")
	sa.free()
	GameObj.area_prefix = "PalcF"
	var sf := SpikeTrap.make_slider({"dir": 4, "speed": 32, "duration": 2, "extras": []},
		0, 0, 160, 80)
	check(sf.attack_level == 6, "SpikeTrapA atk 6 in PalcF (SpikeTrapA_init2.gml:73)")
	sf.free()
	GameObj.area_prefix = _prev_area

	print("== SPIKE TRAP B: ver-2 roller turns at a ledge instead of falling ==")
	var grl := PackedInt32Array()
	grl.resize(Ws * Hs)
	for gxr in range(10, 21):
		grl[20 * Ws + gxr] = 1                          # platform cols 10..20, then a gap
	var rl := SpikeTrap.make_roller({"ver": 2, "dir": 1, "speed": 2, "extras": []})
	check(rl.attack_level == 3,
		"xv2_ SpikeTrapB roller atk 3 read from combat.json (SpTrB, data_go_prop2:421-422)")
	rl.solid = grl
	rl.solid_w = Ws
	rl.solid_h = Hs
	rl.place_px(96, 144)                                # col 12, feet on the platform
	var hd0: int = rl.hspd_dir
	for i in 300:
		rl.tick(pcz)
		if rl.hspd_dir != hd0:
			break
	check(rl.hspd_dir == -1, "ver-2 roller flips direction at the ledge")
	check(rl.yt + rl.hh <= 20 * 8 + 8, "roller stayed on the platform (didn't fall off)")
	# HBx = 24: 2, 9, 12 x 7; colour PIc = PI_MOB_BLU unless the row names one
	check(rl.body_box() == Rect2(rl.xl + 2, rl.yt + 9, 12, 7) and rl.pal_override == "",
		"SpTrB: only the lower 12 x 7 px touch Link (GameObjectData_Create.gml:40, :59, :422)")
	# the sword clanks (SWDc 0xFF00) without the upgrade, destroys it with it
	var view_r := [GmView.xl, GmView.yt, GmView.w, GmView.h]
	GmView.xl = 0
	GmView.yt = 0
	GmView.w = 480
	GmView.h = 270
	var items0 := Player.items
	Player.items = 0
	var psw := Player.new()
	psw.solid = grl
	psw.solid_w = Ws
	psw.solid_h = Hs
	psw.behavior = Player.Behavior.STAB_STAND
	psw.x_scale = 1
	psw.yt = rl.yt + 3                         # the blade is 7 .. 11 under his top
	psw.xl = rl.xl - 22
	var hit_r := rl.resolve_sword_hit(psw, rl.body_box())
	check(hit_r == GameObj.CLANKED and rl.dstate == GameObj.DState.NORMAL,
		"SpTrB: a stab clanks (GOB_body_collide_pc_sword.gml:30-42) (got %d)" % hit_r)
	Player.items = 32768
	hit_r = rl.resolve_sword_hit(psw, rl.body_box())
	check(hit_r == 2, "SpTrB: with the sword upgrade it is destroyed (:32-36) (got %d)" % hit_r)
	Player.items = items0
	psw.free()
	GmView.xl = view_r[0]
	GmView.yt = view_r[1]
	GmView.w = view_r[2]
	GmView.h = view_r[3]
	rl.free()
	pcz.free()

	print("== STAB STATUE: break-block detect + glove-stab trigger + jar drop ==")
	var Wt := 40
	var Ht := 40
	var gst := PackedInt32Array()
	gst.resize(Wt * Ht)
	var bst := PackedInt32Array()
	bst.resize(Wt * Ht)
	bst[12 * Wt + 20] = 160                             # break-160 cell at (160, 96)
	var st := StabStatue.make(1)
	st.solid = gst
	st.solid_w = Wt
	st.solid_h = Ht
	st.break_tiles = bst
	st.place_px(160, 96)
	check(st.is_break_block, "statue on a break-160 cell detects IS_BREAK_BLOCK")
	var st0 := StabStatue.make(1)
	st0.solid = gst
	st0.solid_w = Wt
	st0.solid_h = Ht
	st0.break_tiles = bst
	st0.place_px(8, 8)                                  # empty cell
	check(not st0.is_break_block, "statue on a plain cell is body-triggered")
	st0.free()
	var pst := Player.new()
	pst.solid = gst
	pst.solid_w = Wt
	pst.solid_h = Ht
	pst.behavior = Player.Behavior.STAB_STAND
	pst.x_scale = 1
	pst.xl = 140
	pst.yt = 100                                        # sword point (168,103) in the cell
	# no glove: the stab does not release the statue
	Player.items = 0
	st.tick(pst)
	check(not st.fired, "no glove -> the stab does not trigger the break-block statue")
	# glove: it fires once and drops a jar
	Player.items = 2
	root.add_child(st)
	GameObj.go_mgr_room_start()
	st.tick(pst)
	check(st.fired, "glove stab in the cell fires the statue")
	st.tick(pst)                                        # SpawnByStab_update.gml:46: the reward, one step later
	var jars := 0
	var jar_ok := false
	for n in root.get_children():
		if n is ItemPickup:
			jars += 1
			# SpawnByStab_update.gml:119 GameObject_create(.., 190, 1): ItmE0
			# ver 1 takes dl_gob2 slot 0 (fresh room, add_to_update_list_b2)
			if n.obj_name == "ItmE0" and n.ver == 1 and int(n.get_meta("update_idx", -1)) == 0 \
					and GameObj.dl_gob2.size() == 1 and GameObj.dl_gob2[0] == n:
				jar_ok = true
	check(jars >= 1, "ver 1 spawns a magic jar (ItmE0)")
	check(jar_ok, "rb_ stab jar = ItmE0 ver 1 registered in dl_gob2 slot 0 (GameObject_create.gml:84-116)")
	# ver 2 fires too (reward is jar/ambush; the roll itself isn't asserted here)
	var st2 := StabStatue.make(2)
	st2.solid = gst
	st2.solid_w = Wt
	st2.solid_h = Ht
	st2.break_tiles = bst
	st2.place_px(160, 96)
	root.add_child(st2)
	st2.tick(pst)
	check(st2.fired, "ver 2 statue also fires on the glove stab")
	Player.items = 0
	pst.free()

	print("== TILE CRUMBLE (163): holds solid past 18f, drops after cue 33, ends ~49f ==")
	var Wc := 40
	var Hc := 40
	var twc := TileWorld.new()
	twc.w = Wc
	twc.h = Hc
	twc.solid = PackedInt32Array()
	twc.solid.resize(Wc * Hc)
	twc.break_tiles = PackedInt32Array()
	twc.break_tiles.resize(Wc * Hc)
	for oo in [[0, 0], [1, 0], [0, 1], [1, 1]]:
		twc.solid[(10 + oo[1]) * Wc + (10 + oo[0])] = 1
		twc.break_tiles[(10 + oo[1]) * Wc + (10 + oo[0])] = 163
	root.add_child(twc)
	twc.spawn_anim(163, 10, 10)
	check(twc.solid[10 * Wc + 10] == 1, "crumble block solid at frame 0")
	for i in 20:
		twc.tick_anims()                               # counter ~20
	check(twc.solid[10 * Wc + 10] == 1,
		"still SOLID at 20 frames (the old 18f vanish is gone — GM holds to cue 33)")
	for i in 20:
		twc.tick_anims()                               # counter ~40 > 33
	check(twc.solid[10 * Wc + 10] == 0, "solid drops after cue 33 (becomes passable)")
	for i in 15:
		twc.tick_anims()                               # counter ~55 > 49
	check(twc._anims.is_empty(), "163 one-shot completes (~49f) and frees the slot")
	check(twc.break_tiles[10 * Wc + 10] == 0, "break code cleared (won't re-trigger)")
	# 171 regrows: after the full down-swing it reverses and restores solid
	var twr := TileWorld.new()
	twr.w = Wc
	twr.h = Hc
	twr.solid = PackedInt32Array()
	twr.solid.resize(Wc * Hc)
	twr.break_tiles = PackedInt32Array()
	twr.break_tiles.resize(Wc * Hc)
	for oo2 in [[0, 0], [1, 0], [0, 1], [1, 1]]:
		twr.solid[(10 + oo2[1]) * Wc + (10 + oo2[0])] = 1
		twr.break_tiles[(10 + oo2[1]) * Wc + (10 + oo2[0])] = 171
	root.add_child(twr)
	twr.spawn_anim(171, 10, 10)
	for i in 110:
		twr.tick_anims()                               # past cue 104: begins regrow
	check(not twr._anims.is_empty(), "171 is still animating past 104f (regrowing, not gone)")
	for i in 130:
		twr.tick_anims()                               # regrow back to intact
	check(twr.solid[10 * Wc + 10] == 1, "171 regrows the floor solid again")
	twc.free()
	twr.free()

	print("== PUSHABLE: solid object, 22f bracelet charge, slide, fall, crush (Pushable_update.gml) ==")
	GameObj.solid_insts.clear()
	var Wp := 40
	var Hp := 40
	var gp := PackedInt32Array()
	gp.resize(Wp * Hp)
	for gxp in Wp:
		gp[20 * Wp + gxp] = 1                          # floor row 20 (y=160)
	SaveGame.reset_pushable("TEST", 999)
	var pshb := _mk_push(gp, Wp, Hp, 200, 112, 999)     # feet at 160 = on the floor
	var pp := _mk_player(gp, Wp, Hp, 185, 160 - Player.HH)
	pshb.tick(pp)
	check(pshb.solid_box == Rect2i(200, 115, 16, 48) and pshb.solid_type == 1 and gp[14 * Wp + 25] == 0,
		"push_ a solid object with BodyHB = ww x hh, 3 px down (init2:79-92), nothing in the tiles")
	pp.hspd_dir = 1
	pp.update_cs()
	check(pp.cs & 1 and pp.cs & 4, "push_ its side stops Link (his right points are 15 px in)")
	Player.items = 128                                 # the bracelet
	GameInput.force_held = 0
	GameInput.held = GameInput.R
	for i in 21:
		pshb.tick(pp)
	check(pshb.push_counter == 21 and pshb.moving_dir == 0, "push_ charging: the counter builds, not moving yet")
	pshb.tick(pp)
	check(pshb.moving_dir == 1, "push_ PUSH_DUR 22 -> it slides right")
	GameInput.held = 0
	Player.items = 0
	var pp2 := _mk_player(gp, Wp, Hp, 200, 115 - Player.HH)
	pshb.tick(pp)
	pp2.update_cs()
	check(pp2.btm_inst == pshb and pp2.cs & 4, "push_ Link stands on top of it")
	for i in 31:
		pshb.tick(pp2)
	check(pshb.xl == 216 and pshb.moving_dir == 0 and pp.xl == 185 and pp2.xl == 216,
		"push_ MOVE_DIST1 16 at 0.5 px/f; who stands on it goes along, the pusher does not (%d, %d)" % [pshb.xl, pp2.xl])
	# Link lands on it: solid_clip_correction puts his feet on the box's top
	var pp3 := _mk_player(gp, Wp, Hp, 216, 60)
	pp3.ogr = 1
	for i in 60:
		if pp3.ogr != 0:
			pp3.tick()
	check(pp3.ogr == 0 and pp3.btm_inst == pshb and pp3.yt == 115 - Player.HH,
		"push_ Link lands on it, feet on the top of its box (yt %d)" % pp3.yt)
	pp3.free()
	# a fall: from yt 40 to the floor
	SaveGame.reset_pushable("TEST", 998)
	var psf := _mk_push(gp, Wp, Hp, 80, 40, 998)
	psf.tick(null)
	check(psf.moving_dir == 4 and psf.vspd == 4 and psf.yt == 40, "push_ nothing under it: vspd_grav 4 first")
	for i in 60:
		psf.tick(null)
	check(psf.yt == 112 and psf.moving_dir == 0 and psf.vspd == 0 and psf.dstate == GameObj.DState.NORMAL,
		"push_ it lands on the floor (yt %d)" % psf.yt)
	# onto another block: destroy_Pushable(id, 1)
	SaveGame.reset_pushable("TEST", 997)
	var psg := _mk_push(gp, Wp, Hp, 80, 40, 997)
	SaveGame.save_pushable("TEST", 997, 88, 40)
	for i in 60:
		if psg.dstate == GameObj.DState.NORMAL:
			psg.tick(null)
	check(psg.dstate == GameObj.DState.EXPLODE and SaveGame.get_pushable("TEST", 997) == null,
		"push_ landing on another solid object breaks it; next time it is at its first place")
	# onto Link: hurt, and it breaks
	SaveGame.reset_pushable("TEST", 996)
	var psh := _mk_push(gp, Wp, Hp, 120, 40, 996)
	var pph := _mk_player(gp, Wp, Hp, 120, 160 - Player.HH)
	Player.hp = 96
	for i in 60:
		if psh.dstate == GameObj.DState.NORMAL:
			psh.tick(pph)
	check(psh.dstate == GameObj.DState.EXPLODE and Player.hp < 96, "push_ it hurts Link and breaks on him")
	Player.hp = Player.HP_MAX
	# ver 3 keeps the room it fell into (f.dm_quests <dk>_Rm)
	SaveGame.save_pushable("TEST", 995, 160, -48, "_MazIs_B5")
	check(SaveGame.pushable_room("TEST", 995) == "_MazIs_B5" and SaveGame.pushable_room("TEST", 999) == "TEST",
		"push_ the room a block fell into is remembered")
	SaveGame.reset_pushable("TEST", 995)
	check(SaveGame.pushable_room("TEST", 995) == "TEST", "push_ a reset brings it home")
	for n in [pshb, pp, pp2, psf, psg, psh, pph]:
		n.free()
	# PRESSURE PLATE: the PC standing on it presses it (block-on-plate + the
	# group-driven paths need a live SceneTree, so they're soak-verified in
	# PalcZ_004 instead of here — get_nodes_in_group is empty under -s _init).
	var gpl := PackedInt32Array()
	gpl.resize(Wp * Hp)
	for gxl in Wp:
		gpl[20 * Wp + gxl] = 1
	var plate := PressurePlate.make({"extras": []})
	plate.solid = gpl
	plate.solid_w = Wp
	plate.solid_h = Hp
	plate.place_px(200, 152)
	check(plate.ground_y == 160, "plate: GROUND_Y is the floor under it (SwitchB_init.gml)")
	var ppl := Player.new()
	ppl.solid = gpl
	ppl.solid_w = Wp
	ppl.solid_h = Hp
	ppl.cs = 4                                          # grounded
	ppl.xl = 196                                        # centre x 204 in the plate box
	ppl.yt = 160 - Player.HH                            # his feet in the 12 x 3 box at the floor
	plate.tick(ppl)
	check(plate.pressed and plate.pressed_count == 1, "PC standing on the plate presses it")
	ppl.xl = 40
	plate.tick(ppl)
	check(not plate.pressed, "plate: up again without him")
	plate.pressed_count = 0
	GameObj.solid_insts.clear()
	SaveGame.reset_pushable("TEST", 999)
	var pshp := _mk_push(gpl, Wp, Hp, 200, 112, 999)
	pshp.tick(null)
	plate.tick(ppl)
	check(plate.pressed and plate.pressed_count == 1, "plate: a solid object over (x, y - 1) presses it")
	pshp.free()
	ppl.xl = 196
	plate.tick(ppl)
	check(plate.pressed_count == 1, "held press does not re-count (edge-triggered)")
	ppl.cs = 0                                          # step off
	ppl.xl = 8
	plate.tick(ppl)
	check(not plate.pressed, "plate releases when the PC steps off")
	ppl.free()
	plate.free()

	print("== KAKUSU: variant config + 014 block-switch + 006 stab-reveal ==")
	var k8 := Kakusu.make("Kakusu008")
	check(k8.abilities == (Kakusu.WALK | Kakusu.PHASE | Kakusu.HOP | Kakusu.PROJ)
		and k8.max_hp == 72 and k8.jump_chance == 64, "Kakusu008 = jumper (all abilities, hp 72, jump2)")
	var k4 := Kakusu.make("Kakusu004")
	check(k4.abilities == 0 and k4.max_hp == 1 and k4.is_idle, "Kakusu004 = hp-1 idle sitter")
	k8.free()
	k4.free()
	# Kakusu014: a stab flips the switch ON for 512 frames, then back to idle
	var Wk := 40
	var Hk := 40
	var gk := PackedInt32Array()
	gk.resize(Wk * Hk)
	var k14 := Kakusu.make("Kakusu014")
	k14.solid = gk
	k14.solid_w = Wk
	k14.solid_h = Hk
	k14.place_px(200, 152)
	var pk := Player.new()
	pk.solid = gk
	pk.solid_w = Wk
	pk.solid_h = Hk
	pk.behavior = Player.Behavior.STAB_STAND
	pk.x_scale = 1
	pk.xl = 180
	pk.yt = 152                                        # stand-sword overlaps k14
	k14.tick(pk)
	check(k14.sub_state == 1 and k14.sub_timer == 512, "stab flips Kakusu014 ON (SWITCH1, 512f)")
	pk.behavior = Player.Behavior.IDLE                 # stop stabbing
	for i in 515:
		k14.tick(pk)
	check(k14.sub_state == 0, "Kakusu014 returns to idle after the 512f window")
	k14.free()
	# Kakusu006: hidden until a sword touch reveals it
	var k6 := Kakusu.make("Kakusu006")
	k6.solid = gk
	k6.solid_w = Wk
	k6.solid_h = Hk
	k6.place_px(200, 152)
	check(not k6.revealed, "Kakusu006 starts hidden")
	pk.behavior = Player.Behavior.STAB_STAND
	k6.tick(pk)
	var k6_hit := [k6.revealed, k6.cur_hp, k6.stun_timer]
	k6.tick(pk)
	check(k6_hit == [false, 72, 48] and k6.revealed and k6.hspd == 208 and k6.vspd == 158,
		"a stab brings Kakusu006 out on the next frame, unhurt: hspd -48, vspd 158 (Kakusu006_update.gml)")
	k6.free()
	pk.free()

	print("== DECORATIVE ELEVATOR: down-snap to ground; GM up-branch no-op ==")
	var Wd := 40
	var Hd := 40
	var gde := PackedInt32Array()
	gde.resize(Wd * Hd)
	for gxd in Wd:
		gde[30 * Wd + gxd] = 1                          # ground at row 30 (y=240)
	var pde := Player.new()
	pde.solid = gde
	pde.solid_w = Wd
	pde.solid_h = Hd
	# PC BELOW the lift anchor (centre y 216 >= 80+24) -> down-snap
	pde.xl = 8
	pde.yt = 200
	var eld := Elevator.make(160, 80, "")               # exit_data "" = decorative
	eld.solid = gde
	eld.solid_w = Wd
	eld.solid_h = Hd
	eld.init2({}, pde.yt + 16)
	check(int(eld.yt) == 240 - Elevator.HH,
		"PC below: cage bottom lands on the ground (top=%d)" % int(eld.yt))
	# PC ABOVE -> the GM up branch is a bounds-break NO-OP (find_rc_solid:
	# column arg = pixel-aligned x 160 >= 40 cells -> _DEFAULT = yt unchanged)
	pde.yt = 8
	var elu := Elevator.make(160, 80, "")
	elu.solid = gde
	elu.solid_w = Wd
	elu.solid_h = Hd
	elu.init2({}, pde.yt + 16)
	check(int(elu.yt) == 80,
		"PC above: GM's broken column scan leaves the lift at its spawn (top=%d)" % int(elu.yt))
	# a RIDABLE lift (exit_data set) must NOT snap
	pde.yt = 200
	var elr := Elevator.make(160, 80, "40")
	elr.solid = gde
	elr.solid_w = Wd
	elr.solid_h = Hd
	GmView.room_start(512, 512, 0)
	elr.init2({"num": 32}, pde.yt + 16)
	var elr_y := [elr.yt]
	elr.init2({"num": 64}, pde.yt + 16)
	elr_y.append(elr.yt)
	check(elr_y == [80, GmView.cam_yb_max() + 16 - Elevator.HH],
		"a lift stays in place unless he comes by its exit: then 16 px outside (Elevator_init2.gml:53-76; %s)" % [elr_y])
	# a BARE data_spawn(196) mid-shaft cage (no GM _ExitData key at all —
	# Elevator_init2:13 false) must not snap either (ELEVATOR_GHOSTS_FIX F1)
	var elb := Elevator.make(160, 80, "")
	elb.bare = true
	elb.exit_rows = {128: 27, 64: 60}
	elb.solid = gde
	elb.solid_w = Wd
	elb.solid_h = Hd
	elb.init2({"num": 32}, pde.yt + 16)
	var elb_y := [elb.yt]
	for n in [128, 64]:
		elb.init2({"num": n}, pde.yt + 16)
		elb_y.append(elb.yt)
	check(elb_y == [80, 27 * 8, 60 * 8],
		"el_ a lift inside a room waits by the exit he comes from (Elevator_init2.gml:80-103; %s)" % [elb_y])
	elb.free()
	eld.free()
	elu.free()
	elr.free()
	pde.free()

	# ELEVATOR_GHOSTS_FIX data invariants: the 4 bare rows (CELL coords, no
	# exit_data key) live in MazIs_131/136/141; each of those tiles also
	# carries >= 1 keyed data_Elev lift; the PalcZ_020 decorative pair keeps
	# its explicit "" key (GM data_Elev(0,...) -> _ExitData 0).
	var el_db_f := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	if el_db_f != null:
		var el_db: Dictionary = JSON.parse_string(el_db_f.get_as_text())
		var el_bare := 0
		var el_bare_tiles := {}
		var el_pz := 0
		for el_t in ["MazIs_131", "MazIs_136", "MazIs_141", "PalcZ_020"]:
			var el_keyed := 0
			for el_s in el_db.get("tiles", {}).get(el_t, {}).get("spawns", []):
				if str(el_s.get("obj", "")) != "ElevA":
					continue
				if not el_s.has("exit_data"):
					el_bare += 1
					el_bare_tiles[el_t] = true
				else:
					el_keyed += 1
					if el_t == "PalcZ_020" and str(el_s.exit_data) == "":
						el_pz += 1
			# only MazIs_131 pairs its bare cages with data_Elev transit lifts;
			# rooms 136/141 author the bare lift as their ONLY cage (GML :263/:399)
			if el_t == "MazIs_131":
				check(el_keyed >= 1, "el_ %s keeps >= 1 keyed data_Elev lift" % el_t)
		check(el_bare == 4 and el_bare_tiles.size() == 3,
			"el_ exactly 4 bare mid-shaft rows across the 3 MazIs tiles")
		check(el_pz == 2, "el_ PalcZ_020 decorative pair keeps the explicit \"\" key")

	print("== CRYSTAL BARRIER: gate on crystals; ceremony retracts; touch hurts ==")
	var Wb := 40
	var Hb := 40
	var gbr := PackedInt32Array()
	gbr.resize(Wb * Hb)
	for gxb in Wb:
		gbr[30 * Wb + gxb] = 1                          # ground row 30 (y=240)
	SaveGame.barriers = {}
	var bar := CrystalBarrier.make()
	bar.solid = gbr
	bar.solid_w = Wb
	bar.solid_h = Hb
	bar.scene_key = "TESTG"
	bar.place_px(64, 144)                               # pillars 144..240 (12 rows)
	check(bar.rows_def == 12, "pillar height = rows to the ground (12)")
	var pgb := Player.new()
	pgb.solid = gbr
	pgb.solid_w = Wb
	pgb.solid_h = Hb
	pgb.xl = 64 + 8
	pgb.yt = 240 - Player.HH                            # standing among the pillars
	# touch: an idle pillar re-damages (iframes zeroed). Barrier01 contact tier
	# is atk 6 (data_go_prop2 line 391; GM Barrier_update_1:38 enemy_collide_pc
	# _body -> PC_take_damage @ attack_level 6). This is a Great-Palace hazard,
	# so model an endgame defense level: enemy_damage(6, lif8) = 36 (survivable),
	# not the lif1 one-shot of 224 -- otherwise the PC dies and the ceremony
	# (which needs a live PC to lock) can't run.
	var _prev_lif := Player.level_lif
	Player.level_lif = 8
	Player.hp = Player.HP_MAX
	pgb.iframes_timer = 20
	GmView.xl = 0
	GmView.yt = 0
	for i in 2:                                # GO_can_collide_this_frame
		GameObj.gcounter1 = i
		bar.tick(pgb)
	# Barrier_update_2.gml:35-40: the iframes are dropped, and Link always goes left
	check(Player.hp < Player.HP_MAX and pgb.hspd == 243,
		"idle pillar touch damages through iframes and throws Link left, 256 - 13 (got %d)" % pgb.hspd)
	pgb.xl = 64 - 32                                    # beside them, alive
	Player.hp = Player.HP_MAX
	# no crystals: the ceremony must NOT fire
	Player.palaces_done = 0
	bar.sub = CrystalBarrier.Sub.IDLE
	bar.timer = 0
	bar.tick(pgb)
	check(bar.sub == CrystalBarrier.Sub.IDLE, "0 crystals: no ceremony")
	# palaces 2 and 5 only: those two pillars, in 12 * 4 + 1 frames each (update_2:135-155);
	# the others blink with them, one frame in four (:53-59)
	Player.crystals = 0b010010
	var up := [0, 0, 0, 0, 0, 0]
	var seen := 0
	for i in 2000:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		bar.tick(pgb)
		for k in 6:
			up[k] += int(int(bar.states[k]) == 2)
		seen += int(int(bar.states[1]) == 2 and bar.shown[0])
		if bar.sub == CrystalBarrier.Sub.RAISING and not pgb.pc_lock:
			break
	check(bar.states == [0, 3, 0, 0, 3, 0] and up == [0, 49, 0, 0, 49, 0] and seen in [12, 13],
		"palaces 2 and 5 placed: pillars 2 and 5 go, 49 frames each (got %s %s, %d)" % [bar.states, up, seen])
	check(SaveGame.barrier_state("TESTG", 4) == 3 and SaveGame.barrier_state("TESTG", 0) == 0,
		"only those two are remembered")
	# all 6: pillars retract one by one and persist COMPLETE
	bar.sub = CrystalBarrier.Sub.IDLE
	bar.timer = 0
	Player.palaces_done = 6
	for i in 2000:
		bar.tick(pgb)
		if bar.sub == CrystalBarrier.Sub.RAISING and not pgb.pc_lock:
			break
	check(not pgb.pc_lock, "6 crystals: all pillars raise (ceremony completes)")
	check(bar.complete_count() == 6, "all 6 pillars COMPLETE")
	check(SaveGame.barrier_state("TESTG", 5) == 3, "pillar states persist (dm_quests model)")
	check(not pgb.pc_lock, "pc_lock released after the ceremony")
	Player.palaces_done = 0
	Player.level_lif = _prev_lif
	bar.free()

	print("== TRIFORCE WALL: 7x3 blocks written solid ==")
	var gtw := PackedInt32Array()
	gtw.resize(Wb * Hb)
	var bwl := BarrierWall.make()
	bwl.place_px(160, 96, gtw, Wb, Hb)                  # centre 160 -> left 104
	check(gtw[(96 >> 3) * Wb + (104 >> 3)] == 1 and gtw[((96 >> 3) + 5) * Wb + ((104 + 111) >> 3)] == 1,
		"wall corners solid (14 cells x 6 rows)")
	check(gtw[(96 >> 3) * Wb + (96 >> 3)] == 0, "cell left of the wall stays open")
	# Barrier2_update.gml: only the second quest opens it, 24 + 56 px from its middle at most
	bwl.scene_key = "TESTB2"
	var q_b2 := SaveGame.quest_num
	var pw2 := Player.new()
	pw2.solid = gtw
	pw2.solid_w = Wb
	pw2.solid_h = Hb
	pw2.yt = 112
	pw2.xl = 160 + 80 - 8
	pw2.ogr = 0
	SaveGame.quest_num = 1
	bwl.tick(pw2)
	check(bwl.sub == BarrierWall.Sub.IDLE1, "first quest: the wall stays (:9-12)")
	SaveGame.quest_num = 2
	pw2.xl = 160 + 81 - 8
	bwl.tick(pw2)
	var b2_far := bwl.sub == BarrierWall.Sub.IDLE1
	pw2.xl -= 1
	bwl.tick(pw2)
	check(b2_far and bwl.sub == BarrierWall.Sub.ACTIVATING and pw2.pc_lock,
		"second quest: starts within Activate_DIST = 80 px, Link locked")
	bwl.timer = 1
	bwl.tick(pw2)
	check(bwl.sub == BarrierWall.Sub.REMOVING and pw2.behavior == Player.Behavior.HOLD1,
		"Link holds the Triforce up until the fanfare ends")
	# a block bursts 37 frames; the next one starts when 29 are left, on the same frame if
	# it comes later in the grid: 21 blocks take 20 * 8 frames more or less one each
	var b2_n := 0
	while bwl.sub == BarrierWall.Sub.REMOVING and b2_n < 400:
		bwl.tick(pw2)
		b2_n += 1
	check(b2_n >= 20 * 7 + 38 and b2_n <= 20 * 8 + 38,
		"the blocks burst one by one, 8 frames apart (%d frames)" % b2_n)
	check(gtw[(96 >> 3) * Wb + (104 >> 3)] == 0 and not pw2.pc_lock
		and SaveGame.has_quest("TESTB2_Barrier_State"), "open, Link free, saved for good")
	SaveGame.quests.erase("TESTB2_Barrier_State")
	SaveGame.quest_num = q_b2
	pw2.free()
	bwl.free()

	print("== LAVA WALL: delay holds, then rises at 0.5 px/f to _Min_Y ==")
	var lav := Backwall.make({"extras": ["_Delay10", "_Min_Y10"]})  # delay 16f, min 16px
	lav.place_px(0, 240)
	var pl2 := Player.new()
	pl2.solid = gbr
	pl2.solid_w = Wb
	pl2.solid_h = Hb
	pl2.xl = 8
	pl2.yt = -40                                        # far above: never caught
	for i in 16:
		lav.tick(pl2)
	check(lav.wall_y == 248, "wall holds for the _Delay window (16f), y = its row + 8")
	# Backwall_update.gml:26-75: 2, 5, 8, 8... sixteenths a frame, never under its row
	var ys: Array = []
	for i in 5:
		lav.tick(pl2)
		ys.append(lav.wall_y)
	check(ys == [240, 240, 240, 239, 239], "it is on its row at once, then ramps to 0.5 px/f (%s)" % str(ys))
	for i in 600:
		lav.tick(pl2)
	check(lav.wall_y == 16, "clamps at _Min_Y (16)")
	# update.gml:104-160: caught with the feet 8 px under, he sinks to his head, then dies
	Player.hp = Player.HP_MAX
	pl2.yt = 16 + 8 - Player.HH
	lav.tick(pl2)
	check(not lav.pc_is_drowning, "feet 8 px under the edge: not caught yet")
	pl2.yt += 1
	lav.tick(pl2)
	check(lav.pc_is_drowning and Player.hp == 0 and pl2.pc_lock and pl2.stun_timer == 16
			and not pl2.is_dead, "a pixel deeper: all life gone, locked, stunned for 16")
	pl2.spawn_cell = Vector2i(2, 2)
	var sink := 0
	while Player.hp == 0 and sink < 100:                # a bare Player respawns at once
		sink += 1
		lav.tick(pl2)
	check(sink == Player.HH - 8, "he sinks until his head is under: %d frames" % sink)
	check(Player.hp == Player.HP_MAX and pl2.stun_timer == 0 and pl2.xl == 16,
		"then he is dead (bare Player: respawn at spawn_cell)")
	lav.free()
	pl2.free()
	pgb.free()

	print("== CHALLENGE SWITCH: ver-3 doorway toggle; ver-1 one-way latch ==")
	var m3 := MainStub.new()
	var pch := Player.new()
	pch.solid = PackedInt32Array()
	var pa := PressurePlate.make({"extras": []})
	var pb2 := PressurePlate.make({"extras": []})
	var ch3 := ChallengeSwitch.make(3)
	ch3.main_ref = m3
	ch3._plates_override = [pa, pb2]
	ch3.adopt_exit("_TEST_EXIT", Rect2(96, 144, 16, 32))
	check(m3.closed_exits.has("_TEST_EXIT"), "ver 3 adopts exit-0 CLOSED (data_exit open=0)")
	pa.pressed = true
	pb2.pressed = true
	for i in 60:
		ch3.tick(pch)
	check(not m3.closed_exits.has("_TEST_EXIT") and m3.opened_exits.has("_TEST_EXIT"), "both plates pressed -> the doorway opens")
	check(not pch.pc_lock, "pc_lock released after the ceremony")
	pa.pressed = false
	for i in 60:
		ch3.tick(pch)
	check(m3.closed_exits.has("_TEST_EXIT") and m3.opened_exits.is_empty(), "releasing a plate re-closes the doorway")
	# Challenge_SwitchB_update.gml: the change is seen in frame 0, the lock comes in 1, 32 frames,
	# the door in 34, 16 frames, the lock goes in 51, COMPLETE1 / COMPLETE2 / COMPLETE are
	# 52-54, and 55 is the next look at the plates.
	pa.pressed = true
	var ch3_seen := [-1, -1, -1, -1]                 # lock on, door open, lock off, next change
	for i in 60:
		ch3.tick(pch)
		if i == 0:
			pa.pressed = false                       # let go: looked at only when idle again
		if ch3_seen[0] < 0 and pch.pc_lock:
			ch3_seen[0] = i
		if ch3_seen[1] < 0 and not m3.closed_exits.has("_TEST_EXIT"):
			ch3_seen[1] = i
		if ch3_seen[0] >= 0 and ch3_seen[2] < 0 and not pch.pc_lock:
			ch3_seen[2] = i
		if i > 0 and ch3_seen[3] < 0 and not ch3.complete:
			ch3_seen[3] = i
	check(ch3_seen == [1, 34, 51, 55], "ver 3 frame by frame: 1, 34, 51, 55 (got %s)" % [ch3_seen])
	# ver 1: latch + keyless door
	SaveGame.challenges = {}
	var gld := PackedInt32Array()
	gld.resize(40 * 40)
	for gxl2 in 40:
		gld[30 * 40 + gxl2] = 1
	var door := LockedDoor.new()
	door.ver = 3
	door.solid = gld
	door.solid_w = 40
	door.place_px(160, 120)
	Player.keys_by_dungeon = {1: 5}
	Player.current_dungeon = 1
	var pk1 := Player.new()
	pk1.solid = gld
	pk1.solid_w = 40
	pk1.solid_h = 40
	pk1.xl = 156
	pk1.yt = door.yt
	door.tick(pk1)
	check(not door.opened and Player.key_count(1) == 5,
		"keyless challenge door ignores keys (no consume)")
	var ch1 := ChallengeSwitch.make(1)
	ch1.scene_key = "TESTCH"
	ch1.spawn_i = 7
	ch1.locked_door = door
	ch1._plates_override = [pa, pb2]
	pa.pressed = true
	pb2.pressed = true
	for i in 60:
		ch1.tick(pch)
	for i in 18:
		door.tick(pk1)          # LockedDoor_update:2-33 — 18f open ceremony
	check(door.opened, "ver 1: all plates once -> the door opens")
	check(SaveGame.challenge_done("TESTCH", 7), "ver 1 latch persists (dm_challenges)")
	pa.pressed = false
	for i in 60:
		ch1.tick(pch)
	check(door.opened and ch1.complete, "ver 1 stays complete after release (one-way)")
	Player.keys_by_dungeon = {}
	Player.current_dungeon = 0
	pa.free()
	pb2.free()
	ch3.free()
	ch1.free()
	door.free()
	pk1.free()
	pch.free()
	m3.free()

	print("== PUSHABLE REFRESHER: strike resets the target block's saved spot ==")
	SaveGame.save_pushable("TESTR", 5, 300, 200)       # a moved block
	var rf := PushableRefresher.make({"target_i": 5})
	rf.scene_key = "TESTR"
	rf.solid = PackedInt32Array()
	rf.solid.resize(40 * 40)
	rf.solid_w = 40
	rf.solid_h = 40
	rf.set_combat("PushableRefresher", 1)
	root.add_child(rf)
	rf.place_px(48, 160)
	var prf := Player.new()
	prf.solid = rf.solid
	prf.solid_w = 40
	prf.solid_h = 40
	prf.behavior = Player.Behavior.STAB_STAND
	prf.x_scale = 1
	prf.xl = 28
	prf.yt = 156                                       # stand sword reaches (48..64,163)
	rf.tick(prf)
	check(rf.st == PushableRefresher.St.TRIGGERED, "sword strike triggers the refresher")
	check(SaveGame.get_pushable("TESTR", 5) == null, "target's saved position reset to home")
	for i in 33:
		rf.tick(prf)
	check(rf.st == PushableRefresher.St.COOLDOWN, "32f countdown -> fresh block spawned -> cooldown")
	var fresh: Array = root.get_children().filter(func(n): return n is Pushable)
	check(fresh.size() == 1 and fresh[0].ver == 3 and fresh[0].xl == 184 and fresh[0].yt == GmView.yt - 48,
		"a fresh ver-3 block was created above the view at XL 184")
	for n in fresh:
		n.free()
	prf.free()

	print("== KAKUSU005 REWARD: bridge cleared + a one-way floor row laid ==")
	var tw5 := TileWorld.new()
	tw5.w = 40
	tw5.h = 40
	tw5.solid = PackedInt32Array()
	tw5.solid.resize(40 * 40)
	tw5.break_tiles = PackedInt32Array()
	tw5.break_tiles.resize(40 * 40)
	for cyw in 40:                                     # left wall cols 0-1
		tw5.solid[cyw * 40 + 0] = 1
		tw5.solid[cyw * 40 + 1] = 1
	for cxw in range(10, 14):                          # a crumble bridge at row 20
		tw5.solid[20 * 40 + cxw] = 1
		tw5.break_tiles[20 * 40 + cxw] = 163
	root.add_child(tw5)
	var k5 := Kakusu.make("Kakusu005")
	k5.world_ref = tw5
	k5.solid = tw5.solid
	k5.solid_w = 40
	k5.solid_h = 40
	k5._ground_row = 36                                # Kakusu005_init2.gml:23-24
	k5._ground_clm = 2
	check(not k5.revealed, "Kakusu005 starts hidden (torch challenge)")
	k5._fire_torch_reward()
	check(tw5.break_tiles[20 * 40 + 11] == 0 and tw5.solid[20 * 40 + 11] == 0,
		"the crumble bridge is cleared (break + solid)")
	check(tw5.solid[36 * 40 + 2] == 2 and tw5.solid[36 * 40 + 30] == 2,
		"a ONE-WAY (solid 2) floor row laid at rows-4 from the wall edge")
	check(tw5.solid[36 * 40 + 0] == 1, "the wall itself is untouched")
	k5.free()
	tw5.free()

	print("== ITEM PICKUP: keys/jars/pbags need the SWORD (Item_update:32) ==")
	var gkey := PackedInt32Array()
	gkey.resize(40 * 40)
	for gxk in 40:
		gkey[25 * 40 + gxk] = 1                            # floor y=200
	var pkey := Player.new()
	pkey.solid = gkey
	pkey.solid_w = 40
	pkey.solid_h = 40
	Player.current_dungeon = 1
	Player.keys_by_dungeon = {}
	var key := ItemPickup.make("ItmD0")
	key.place_px(160, 184)                                 # on the floor
	pkey.xl = 158                                          # standing ON the key
	pkey.yt = 200 - Player.HH
	pkey.behavior = Player.Behavior.IDLE
	key.tick(pkey)
	check(not key.collected, "touching a key does NOT collect it")
	pkey.xl = 136                                          # sword reach from the left
	pkey.x_scale = 1
	pkey.behavior = Player.Behavior.STAB_CROUCH            # floor item = crouch stab
	key.tick(pkey)
	check(key.collected and Player.key_count(1) == 1, "stabbing the key collects it")
	# non-strike items still collect by touch (heart container)
	var hc := ItemPickup.make("ItmB0") if ItemPickup.known("ItmB0") else null
	if hc != null and str(hc.item_type) != "_KEY":
		hc.place_px(200, 184)
		pkey.behavior = Player.Behavior.IDLE
		pkey.xl = 198
		# Item_update.gml:16 hold items need `!global.pc.ogr`: airborne
		# (GameObj default ogr 2) -> not taken; grounded -> taken
		pkey.ogr = 2
		hc.tick(pkey)
		check(not hc.collected, "hold item NOT taken while the PC is airborne (Item_update.gml:16 !pc.ogr)")
		pkey.ogr = 0                                       # standing on the floor
		hc.tick(pkey)
		check(hc.collected, "a non-strike item still collects on touch")
		hc.free()
	_pbag_rise_pins(pkey)
	_bubble_spawner_pins(pkey)
	Player.keys_by_dungeon = {}
	Player.current_dungeon = 0
	key.free()
	pkey.free()

	print("== BUBBA: flag decode, diagonal ricochet, giant split, MP drain ==")
	# flags: ver IS the bitmask (FAST 2 / GIANT 8 / DORMANT 16)
	var bg := EnemyBubble.make(8, 0x0A)                 # GIANT
	check(bg.is_giant and bg.ww == 32 and bg.max_hp == 255, "ver 8 = giant 32x32, hp 255")
	var bf := EnemyBubble.make(2, 0x0A)                 # FAST, default dir up-left
	check(bf.spd_base == 32 and bf.hspd_dir == -1 and bf.vspd_dir == -1
		and int(bf.hspd) == 224, "ver 2 = FAST up-left (hspd -32)")
	var bd := EnemyBubble.make(18, 0x0A)                # DORMANT|FAST
	check(bd.is_dormant and int(bd.hspd) == 0 and bd.vspd_grav == 1, "ver 18 = dormant (rests)")
	var bdr := EnemyBubble.make(1, 0x05)                # dir +x|+y = down-right
	check(bdr.hspd_dir == 1 and bdr.vspd_dir == 1, "dir 0x5 = down-right")
	bg.free()
	bf.free()
	bd.free()
	bdr.free()
	# ricochet: a bubble drifting left into a wall reverses hspd
	var Wu := 128
	var Hu := 40
	var gu := PackedInt32Array()
	gu.resize(Wu * Hu)
	for ry in Hu:
		gu[ry * Wu + 10] = 1                            # wall column 10 (x=80)
	var pcu := Player.new()
	pcu.solid = gu
	pcu.solid_w = Wu
	pcu.solid_h = Hu
	pcu.xl = 700                                        # far right: the view won't clip the bubble
	pcu.yt = 120
	var bub := EnemyBubble.make(1, 0x02)               # base, moving LEFT (bit 2)
	bub.solid = gu
	bub.solid_w = Wu
	bub.solid_h = Hu
	bub.place_px(96, 120)                               # just right of the wall
	check(int(bub.hspd) == 240, "moving left (hspd -16)")
	var bounced := false
	for i in 30:
		bub.tick(pcu)
		if not (bub.hspd & 128):                        # hspd went positive
			bounced = true
			break
	check(bounced and bub.hspd_dir == 1, "ricochets off the wall (hspd flips right)")
	bub.free()
	# giant split: below 192 hp it bursts into two FAST bubbles
	var bgi := EnemyBubble.make(8, 0x0A)
	bgi.solid = gu
	bgi.solid_w = Wu
	bgi.solid_h = Hu
	bgi.cur_hp = 100                                    # already under the split threshold
	bgi.place_px(200, 120)
	root.add_child(bgi)
	var before := 0
	for n in root.get_children():
		if n is EnemyBubble:
			before += 1
	bgi._do_split()
	var after := 0
	for n in root.get_children():
		if n is EnemyBubble and not (n as EnemyBubble).is_giant:
			after += 1
	check(after >= 2, "giant splits into two FAST bubbles")
	check(bgi.dead, "the giant is consumed by the split")
	# MP drain on touch (every other frame, -2)
	var pmp := Player.new()
	pmp.solid = gu
	pmp.solid_w = Wu
	pmp.solid_h = Hu
	pmp.xl = 300
	pmp.yt = 120
	pmp.iframes_timer = 0
	Player.mp = 40
	var bt := EnemyBubble.make(1, 0)                    # no drift, sits on the PC
	bt.solid = gu
	bt.solid_w = Wu
	bt.solid_h = Hu
	bt.place_px(300, 120)
	bt.hspd = 0
	bt.vspd = 0
	for i in 4:
		bt.tick(pmp)
	check(Player.mp < 40, "touching a bubble drains MP")
	bt.free()
	pmp.free()
	pcu.free()

	print("== PHASE D: BlockB static solid footprint ==")
	var blkb := BlockB.make()
	blkb.solid = grid
	blkb.solid_w = W
	blkb.solid_h = H
	blkb.place_px(80, 80)                # cell (10,10)
	blkb.tick(null)
	check(grid[10 * W + 10] == 1, "BlockB writes a solid footprint cell")

	print("== PHASE D: Balshot turret (extras decode + cadence) ==")
	var bals := EnemyBalshot.make({"dir": -1, "extras": ["_Direction-1", "_Cooldown3F"]})
	check(bals.shoot_cooldown == 63, "Balshot _Cooldown3F -> 63 frames")
	check(bals.facing == -1, "Balshot faces its _Direction (-1)")
	var bal2 := EnemyBalshot.make({"dir": -1, "extras": ["_Direction-1", "_Cooldown3F", "_Delay1F",
		"_Projectile_ObjectFireball1", "_Projectile_Attack_Level04"]})
	check(bal2.shoot_timer == 32 and bal2.proj_kind == "fireball1" and bal2.proj_atk == 4,
		"Balshot_init2.gml:20-55: _Delay1F -> 1 + 31, Fireball1, attack level 4")
	bal2.free()
	bals.solid = grid
	bals.solid_w = W
	bals.solid_h = H
	bals.place_px(160, 80)
	bals.shoot_timer = 2
	var seen_fire_window := false
	for i in 4:
		bals.tick(null)                 # null host: no shot fired, but cadence runs
		if bals.shoot_timer == 0:
			seen_fire_window = true
	check(seen_fire_window, "Balshot cools down to a fire frame")

	print("== PHASE D: SpikeTrapD (extras, jab cycle, live-spike hurt) ==")
	var sptd := SpikeTrapD.make({"extras": ["_Spike_Count14", "_Attack_Direction08"]})
	check(sptd.spike_count == 20, "SpikeTrapD _Spike_Count14 -> 20")
	check(sptd.attack_level == 4,
		"xv2_ SpikeTrapD atk 4 read from combat.json (data_go_prop2:432)")
	check(sptd.dir_y == -1 and sptd.dir_x == 0, "_Attack_Direction08 -> jabs up (dir_y -1)")
	check(sptd.ww == 160 and sptd.hh == 16, "bar spans Spike_count*8 across the jab axis")
	sptd.solid = grid
	sptd.solid_w = W
	sptd.solid_h = H
	sptd.place_px(80, 240)
	sptd.state = SpikeTrapD.St.COOLDOWN
	sptd.timer = 1
	sptd.disp = 0
	sptd.tick(null)                     # cooldown expires -> ATTACK
	check(sptd.state == SpikeTrapD.St.ATTACK, "COOLDOWN expiry arms the ATTACK jab")
	for i in 10:
		sptd.tick(null)
	check(sptd.disp == SpikeTrapD.ATTACK_DIST, "the bar jabs out to full extent (16px)")
	# Link in the bar's line of spike tiles takes a hit in his own step
	# (SpikeTrapD_update.gml:72-80, PC_update_1c.gml:33-60)
	var pspd := Player.new()
	pspd.solid = grid
	pspd.solid_w = W
	pspd.solid_h = H
	pspd.xl = sptd.xl + 8
	pspd.yt = sptd.yt
	pspd.iframes_timer = 0
	pspd.spike = PackedInt32Array()
	pspd.spike.resize(W * H)
	sptd.disp = SpikeTrapD.ATTACK_DIST - 2
	var hp0: int = Player.hp
	sptd.tick(pspd)
	pspd._update_1c()
	check(Player.hp < hp0 or pspd.iframes_timer > 0, "extended spikes hurt a PC in the bar")
	blkb.free()
	bals.free()
	sptd.free()
	pspd.free()

	print("== PHASE G: Challenge_Secret01 (headstone stand-still ghost) ==")
	var sec := ChallengeSecret.make()
	sec.spawn_i = -1                     # skip the disk-side save in this unit probe
	get_root().add_child(sec)
	sec.place_px(512, 144)
	check(sec.headstone_x == 520 and sec.ghost_home_x == 432,
		"headstone (x+8) + ghost home (headstone-88) geometry")
	check(sec._waypoints.size() == 4 and sec._waypoints[3] == 432 + 160,
		"4 drift waypoints, last forced to home+160")
	# stand perfectly still on the headstone: counter accrues to the reveal
	sec._pc_still_override = 1
	sec._pc_box_override = Rect2(512, 130, 16, 32)     # overlaps the 18x48 box
	for i in 1802:
		sec.tick(null)
	check(sec.st == ChallengeSecret.St.REVEAL, "1800f of standing still triggers the reveal")
	# keep still: reveal -> drift the full +160 -> DONE (reward dropped)
	var reached_done := false
	for i in 4000:
		sec.tick(null)
		if sec.st == ChallengeSecret.St.DONE:
			reached_done = true
			break
	check(reached_done, "ghost drifts the full +160px and reaches DONE")
	check(sec.complete or sec.item_ref != null, "reward P-bag dropped / secret completed")
	# Challenge_Secret01_update.gml:96 GameObject_create(.., 191, 10): ItmF0
	# ver 10 -> dl_XP[10] = 1000 XP
	check(sec.item_ref != null and sec.item_ref.obj_name == "ItmF0" and sec.item_ref.ver == 10
			and ItemPickup.pbag_xp(sec.item_ref.ver) == 1000,
		"rb_ secret reward = ItmF0 ver 10, pays 1000 XP (update.gml:96)")
	# a PC that MOVES mid-drift aborts back to the headstone
	var sec2 := ChallengeSecret.make()
	sec2.spawn_i = -1
	get_root().add_child(sec2)
	sec2.place_px(512, 144)
	sec2._pc_still_override = 1
	sec2._pc_box_override = Rect2(512, 130, 16, 32)
	for i in 1935:                       # -> past REVEAL(128) into MOVING1
		sec2.tick(null)
	check(sec2.st == ChallengeSecret.St.MOVING1, "after the reveal the ghost is drifting (MOVING1)")
	sec2._pc_still_override = 0           # PC moves
	for i in 40:
		sec2.tick(null)
	check(sec2.st == ChallengeSecret.St.IDLE and sec2.counter1 == 0,
		"moving mid-drift resets the ghost to the headstone (IDLE)")
	sec.free()
	sec2.free()

	print("== PHASE H: an enemy's Flame1 wakes a dormant bubble ==")
	var dbub := EnemyBubble.make(EnemyBubble.DORM, 0x0A)
	dbub.solid = grid
	dbub.solid_w = W
	dbub.solid_h = H
	dbub.place_px(80, 80)
	check(dbub.is_dormant, "DORMANT bubble starts inert (invincible floor hazard)")
	# Bubble_update.gml:21 `with (Flame1)`: the enemies' flame (obj 238). Link's is a PCProj
	# (ProjectileFriendly, obj 251) and never wakes it.
	var mine := PlayerFlame.new()
	mine.setup(dbub.xl + 8, dbub.yt + 8, 1)
	dbub._flames_override = [mine]
	dbub.tick(null)
	check(dbub.is_dormant and not mine._spent, "Link's own flame passes through a dormant bubble")
	mine.free()
	var flame := Projectile.make("flame1", dbub.xl, dbub.yt, 1, 512)
	dbub._flames_override = [flame]      # inject (probe nodes aren't in the tree)
	dbub.tick(null)                      # dormant scan sees the overlapping flame -> wake
	check(not dbub.is_dormant, "an enemy's Flame1 wakes the bubble")
	check(dbub.vspd_grav == 0 and (dbub.vspd & 128) != 0,
		"woken bubble launches upward with gravity off")
	check(flame.is_queued_for_deletion(), "the flame is gone on the wake (state = 0)")
	# Flame1 rolls forward in the facing direction
	var eg := PackedInt32Array()
	eg.resize(40 * 40)
	var flame2 := PlayerFlame.new()
	flame2.setup(80, 40, 1)
	var fx0 := flame2.position.x
	for i in 16:
		flame2.tick(null)
	check(flame2.position.x > fx0, "Flame1 rolls forward (px/f from the 4.4 launch)")
	dbub.free()
	flame.free()
	flame2.free()

	print("== PHASE G: Challenge_PushableMatching1 (push blocks -> door drops) ==")
	var pmw := 40
	var pmh := 40
	var pmg := PackedInt32Array()
	pmg.resize(pmw * pmh)
	var pm := ChallengePushMatch.make()
	pm.spawn_i = -1
	pm.solid = pmg
	pm.solid_w = pmw
	pm.solid_h = pmh
	pm.place_px(440, (2 + 20) << 3)          # row0 = 2 -> switch row 28, door row 14
	check(pm.switch_row == 28 and pm.door_top == 14,
		"layout derived from spawn Y (switch row0+26, door row0+12)")
	var dcell := 14 * pmw + 6
	check((pmg[dcell] & 1) != 0, "door blocks solid the exit until solved")
	var blocks: Array = []
	for col in ChallengePushMatch.SWITCH_COLS:
		var b := Pushable.make(1)
		b.moving_dir = 0
		b.xl = col << 3
		b.yt = (28 << 3) - b.hh               # bottom rests on the switch row (28)
		blocks.append(b)
	pm._pushables_override = blocks
	check(pm._all_set(), "all four switch cells covered by settled blocks")
	for i in 40:
		pm.tick(null)
	check(pm.st == ChallengePushMatch.St.DONE and (pmg[dcell] & 1) == 0,
		"solved -> the block wall drops (door cells cleared)")
	pm.free()
	for b in blocks:
		b.free()

	# =====================================================================
	# PlatformA (obj 254): waypoint moving platform + one-way footprint + carry.
	# Pins from PlatformA_init_2 path decode + update + spawns.json MazIs_138.
	# =====================================================================
	print("")
	print("== PLATFORM_A: MazIs_138 path decode, 1.0 px/f, solid object, carry ==")
	GameObj.solid_insts.clear()
	var pla_W := 90
	var pla_H := 40
	var pla_grid := PackedInt32Array()
	pla_grid.resize(pla_W * pla_H)                       # all-open (platforms over a pit)
	# MazIs_138 middle row: path "009001A000900240", hspd 16, width 32, start 0.
	var pla_row := {"width": 32, "hspd": 16, "vspd": 0, "dir": 1, "start": 0,
		"path": "009001A000900240"}
	var pla := PlatformA.make(pla_row)
	# YYYYXXXX blocks -> raw-TL waypoints (init_2 L53-54): (416,144)->(576,144)
	check(pla.wp.size() == 2 and pla.wp[0] == Vector2i(416, 144) and pla.wp[1] == Vector2i(576, 144),
		"path decodes to raw-TL waypoints (416,144)->(576,144)")
	check(pla.ww == 32 and pla.ww_ == 16, "width 32 -> ww 32 (Body_mid_segments 2)")
	check(pla.location_a == 0 and pla.location_b == 1 and pla.path_dir == 1,
		"start 0 -> location_a 0, location_b 1, path_dir 1")
	pla.solid = pla_grid
	pla.solid_w = pla_W
	pla.solid_h = pla_H
	pla.place_px(0, 0)
	check(pla.xl == 416 and pla.yt == 144, "parks at waypoint a top-left (416,144)")
	check(pla.timer == PlatformA.DELAY1_DUR, "starts paused DELAY1_DUR (64f)")
	check(GameObj.solid_insts.has(pla) and pla.solid_type == 2 and pla.solid_box == Rect2i(416, 144, 32, 8)
		and pla_grid[18 * pla_W + 52] == 0,
		"a solid object of type 2 (Platform_init_1), ww x 8; the tiles stay empty")
	# burn the 64f endpoint pause (moves 1px on the 64th tick), then step
	for i in 64:
		pla.tick(null)
	var pla_x0 := pla.xl
	pla.tick(null)
	check(pla.xl - pla_x0 == 1, "hspd 16 steps 1.0 px/f (dx=%d)" % (pla.xl - pla_x0))
	for i in 5:
		pla.tick(null)
	check(pla.xl == pla_x0 + 6, "steady 1.0 px/f over 6 frames")
	# rider carry: a PC standing on the deck follows the platform's dx
	var pla_pc := Player.new()
	pla_pc.solid = pla_grid
	pla_pc.solid_w = pla_W
	pla_pc.solid_h = pla_H
	pla_pc.xl = pla.xl                                   # centre within the plank span
	pla_pc.yt = pla.yt - Player.HH                       # feet flush on the deck top
	var pla_pcx0 := pla_pc.xl
	pla_pc.update_cs()
	check(pla_pc.btm_inst == pla and pla_pc.cs & 4, "Link stands on it (cs_btm_inst)")
	pla.tick(pla_pc)
	check(pla_pc.xl - pla_pcx0 == pla.xl - (pla_x0 + 6), "PC carried by the platform dx (one frame)")
	check(pla_pc.xl - pla_pcx0 == 1, "carry = 1px this frame (matches 1.0 px/f)")
	pla_pc.yt = pla.yt - 8                               # beside and through it: no wall
	pla_pc.hspd_dir = 1
	pla_pc.xl = pla.xl - 12
	pla_pc.update_cs()
	check(pla_pc.cs & 3 == 0, "a platform is only solid from above")
	pla.free()
	pla_pc.free()

	# =====================================================================
	# Challenge_IntermittentPlatformSequence (obj 262): cadence + grid flip + count.
	# =====================================================================
	print("")
	print("== INTERMITTENT: cadence 24/24/144, grid flips solid 1 at FULL, ver->count ==")
	check(ChallengeIntermittent.DUR_TELL == 24 and ChallengeIntermittent.DUR_ANIM == 24
		and ChallengeIntermittent.DUR_FULL == 144, "cadence TELL 24 / ANIM 24 / FULL 144")
	check(ChallengeIntermittent.DUR_START == 128 and ChallengeIntermittent.DUR_SLEEP == 255
		and ChallengeIntermittent.WAKE_WINDOW == 80, "DUR_START 128, DUR_SLEEP 255, wake window 80")
	var ips_W := 100
	var ips_H := 40
	var ips_grid := PackedInt32Array()
	ips_grid.resize(ips_W * ips_H)
	# ver 3 = 11 platforms (case 3; the doc's "12" was the dead case-1 test table)
	var ips3 := ChallengeIntermittent.make({"ver": 3, "extras": ["HIDDEN1"]})
	ips3.solid = ips_grid
	ips3.solid_w = ips_W
	ips3.solid_h = ips_H
	ips3.tick(null)                                      # first tick builds the table
	check(ips3.p_clm.size() == 11, "ver 3 -> 11 platforms (case 3)")
	check(ips3.hidden_type == 1, "extra HIDDEN1 -> HIDDEN_TYPE 1")
	# platform 0 block = CLM 0x1C=28, ROW 0x14=20, 4x2 (no row0 shift here)
	check(ips3.p_clm[0] == 28 and ips3.p_row[0] == 20 and ips3.p_clms[0] == 4,
		"ver3 platform 0 = CLM28 ROW20 4x2")
	# run the wave until platform 0 is FULL: 128 sleep + 24 tell + 24 anim_in
	for i in 200:
		ips3.tick(null)
	check(ips_grid[20 * ips_W + 28] == 1 and ips_grid[21 * ips_W + 31] == 1,
		"platform 0 writes solid 1 into the shared grid while FULL")
	# run past ANIM_OUT (FULL 144 + ANIM 24): cells restore to 0
	for i in 170:
		ips3.tick(null)
	check(ips_grid[20 * ips_W + 28] == 0 and ips_grid[21 * ips_W + 31] == 0,
		"platform 0 clears the grid back to 0 after ANIM_OUT")
	ips3.free()
	# ver 2 = 9 platforms; row0 shift check on a fresh ver-3
	var ips2 := ChallengeIntermittent.make({"ver": 2, "extras": ["HIDDEN1"]})
	ips2.solid = ips_grid
	ips2.solid_w = ips_W
	ips2.solid_h = ips_H
	ips2.tick(null)
	check(ips2.p_clm.size() == 9, "ver 2 -> 9 platforms (case 2)")
	ips2.free()
	var ips_sh := ChallengeIntermittent.make({"ver": 3, "extras": ["HIDDEN1"]})
	ips_sh.solid = ips_grid
	ips_sh.solid_w = ips_W
	ips_sh.solid_h = ips_H
	ips_sh.row0 = 32                                     # tall bottom-locked room
	ips_sh.tick(null)
	check(ips_sh.p_row[0] == 20 + 32, "large-room rm_row0 shifts platform rows by +32")
	ips_sh.free()

	# =====================================================================
	# Kakusu001 (obj 102): 5-anchor one-way scan + reveal launch + defeat count.
	# =====================================================================
	print("")
	print("== KAKUSU001: 5-anchor scan, reveal launch 224/158, defeat count ==")
	var k1_W := 128
	var k1_H := 32
	var k1_grid := PackedInt32Array()
	k1_grid.resize(k1_W * k1_H)
	# DthMt_015 model: 5x 2-cell one-way (value 2) ledges on row 22, cols 16-49
	for ledge in [16, 24, 32, 40, 48]:
		k1_grid[22 * k1_W + ledge] = 2
		k1_grid[22 * k1_W + ledge + 1] = 2
	var k1 := Kakusu.make("Kakusu001")
	check(k1.special == Kakusu.Special.PLATFORM_PUZZLE and not k1.revealed,
		"Kakusu001 = PLATFORM_PUZZLE, hidden until solved")
	k1.solid = k1_grid
	k1.solid_w = k1_W
	k1.solid_h = k1_H
	k1.place_px(0, 0)                                    # runs the anchor scan + park
	check(k1.puz_clm == [16, 24, 32, 40, 48], "scan pins 5 anchors at cols 16,24,32,40,48")
	check(k1.puz_row == [22, 22, 22, 22, 22], "all 5 anchors on the one-way ledge row 22")
	check(k1.xl == (32 << 3) and k1.yt == (22 << 3) - 16, "parks at anchor 2 (centre ledge)")
	# reveal launch (update L114-125): hspd (32*-1)&255=224, vspd 158
	check(k1.hspd_jump == 32 and k1.vspd_jump == 158, "base jump bytes hspd 32 / vspd 158")
	k1._reveal_kakusu()
	check(k1.hspd == 224 and k1.vspd == 158, "reveal launch hspd 224 (-2 px/f), vspd 158 (-6.125 px/f)")
	check(k1.revealed and k1.facing == -1, "reveal flips to a live hopping Kakusu facing left")
	k1.free()
	# defeat feeds the SaveGame kakusu count (one-shot via _recorded)
	var k1_before := SaveGame.kakusu_count()
	var k1d := Kakusu.make("Kakusu001")
	k1d.scene_key = "PROBE_K1"
	k1d.spawn_i = 0
	k1d.dstate = GameObj.DState.EXPLODE
	k1d.tick(null)
	check(SaveGame.kakusu_count() == k1_before + 1 and SaveGame.kakusu_defeated("PROBE_K1", 0),
		"defeat records +1 to the saved kakusu count")
	k1d.tick(null)
	check(SaveGame.kakusu_count() == k1_before + 1, "one-shot: defeat does not double-count")
	k1d.free()

	print("")
	print("== KAKUSU009: waypoint teleporter (TownA_111, RESEARCH §2) ==")
	# --- waypoint parse (Kakusu009_init2:46-71): 4 hex chars/waypoint; X=low<<3,
	# Y=high<<3. The GM source (rm_data_init_Town_A.gml:2893-2894) concatenates
	# 11+11 four-char blocks = 88 hex chars = 22 waypoints (the research doc's "23"
	# was a miscount — VERIFIED against the GML). wp0 "7827": X=0x27<<3=312, Y=0x78<<3=960.
	var k9 := Kakusu.make("Kakusu009")
	k9.solid = PackedInt32Array()
	k9.solid_w = 0
	k9.solid_h = 0
	k9.scene_key = "PROBE_K9"
	k9.spawn_i = 0
	k9.place_px(0, 0)                                   # x,y ignored -> relocate to wp0
	check(k9.waypoints.size() == 22, "k9_ 22 waypoints parsed (len 88 >> 2; NOT 23)")
	check(k9.waypoints[0] == Vector2i(312, 960), "k9_ wp0 = (312,960): X=low byte<<3, Y=high byte<<3")
	check(k9.xl == 304 and k9.yt == 952, "k9_ the places are its centre (set_xy, Kakusu009_init2.gml:63-65)")
	var k9g := PackedInt32Array()
	k9g.resize(64 * 128)
	k9.solid = k9g
	k9.solid_w = 64
	k9.solid_h = 128
	var k9v := [GmView.xl, GmView.yt]
	GmView.xl = 180
	GmView.yt = 860
	var k9pl := Player.new()
	k9pl.solid = k9g
	k9pl.solid_w = 64
	k9pl.solid_h = 128
	k9pl.xl = 200
	k9pl.yt = 900
	k9.tick(k9pl)
	k9.stun_timer = 1
	k9.vspd = 0
	k9.hspd = 0
	k9.tick(k9pl)
	check(k9.sequence_idx == 1 and k9.xl == 224 and k9.yt == 952 and k9.stun_timer == 0,
		"k9_ the last stunned frame moves it to the next place, centre (232, 960) (Kakusu_update.gml:17-40)")
	# --- a stab stuns it for half the time and never kills (:68-79) ---
	k9.vspd = 0
	k9.hspd = 0
	var k9body := k9.body_box()
	k9pl.behavior = Player.Behavior.STAB_STAND         # attack_bits() = 1 -> live sword
	k9pl.x_scale = 1
	k9pl.xl = int(k9body.position.x) - 8               # sword reaches into the body
	k9pl.yt = int(k9body.position.y) - 3
	check(k9pl.sword_box().intersects(k9body), "k9_ (precondition) sword box overlaps body")
	k9.tick(k9pl)
	check(k9.stun_timer == 24 and k9.dstate == GameObj.DState.NORMAL, "k9_ a stab stuns it 24 frames and never kills")
	k9.tick(k9pl)
	check(k9.react_sword == 0 and k9.react_proj == 0, "k9_ stunned, nothing can hit it (:2-9)")
	k9pl.free()
	GmView.xl = k9v[0]
	GmView.yt = k9v[1]
	# --- lethal only via a MOVING block crush (Kakusu_update:90-101). The per-block
	# decision (_is_crush_block) is pure so it's testable without the SceneTree; the
	# group scan (_waypoint_crush) + the death->defeat path are exercised below. ---
	k9.stun_timer = 0
	var k9blk := BlockB.make()
	k9blk.xl = k9.xl
	k9blk.yt = k9.yt
	k9blk.vspd = 0                                      # stationary block
	check(not k9._is_crush_block(k9blk), "k9_ a stationary block does NOT crush (vspd 0)")
	k9blk.vspd = 16                                     # a MOVING block (falling)
	check(k9._is_crush_block(k9blk), "k9_ a MOVING block overlapping the body IS a lethal crush")
	var k9far := BlockB.make()
	k9far.xl = k9.xl + 200                              # moving but not overlapping
	k9far.yt = k9.yt
	k9far.vspd = 16
	check(not k9._is_crush_block(k9far), "k9_ a moving block that doesn't overlap does NOT crush")
	# defeat feeds the SaveGame kakusu count (crush -> die_start -> death pipeline)
	var k9before := SaveGame.kakusu_count()
	k9.dstate = GameObj.DState.EXPLODE                  # a crush would set this via die_start
	k9.tick(null)                                       # death pipeline records the defeat
	check(SaveGame.kakusu_count() == k9before + 1 and SaveGame.kakusu_defeated("PROBE_K9", 0),
		"k9_ crush defeat feeds the SaveGame kakusu count (+1)")
	k9blk.free()
	k9far.free()
	k9.free()

	# =====================================================================
	# Phase 6a — LoDoA ver-2 switch-side doors (RESEARCH_SECRETS_TRIGGERS §5).
	# Pins derived from LockedDoor_init2:24-43 / _update:86 / _draw:9.
	# =====================================================================
	print("")
	print("== LODOA VER 2: _SideN extras decode + position-gated key-free unlock ==")
	var ld2_W := 40
	var ld2_H := 40
	var ld2_grid := PackedInt32Array()
	ld2_grid.resize(ld2_W * ld2_H)
	for ld2_x in ld2_W:
		ld2_grid[20 * ld2_W + ld2_x] = 1                   # floor row 20 (y=160)
	# --- extras decode (LockedDoor_init2:24-43: str_hex of the _Side tail, &3;
	# _Respawn tail -> respawn_type). Real rows: TownA_077 ["_Side1"],
	# TownA_110 ["_Side2"], MazIs_144 ["_Side1","_Respawn01"].
	var ld2_a := LockedDoor.new()
	ld2_a.ver = 2
	ld2_a.apply_extras(["_Side1"])
	check(ld2_a.switch_side == 1 and ld2_a.respawn_type == 0,
		"ld2_ TownA_077 extras: _Side1 -> switch_side 1, respawn_type 0")
	var ld2_b := LockedDoor.new()
	ld2_b.ver = 2
	ld2_b.apply_extras(["_Side2"])
	check(ld2_b.switch_side == 2, "ld2_ TownA_110 extras: _Side2 -> switch_side 2")
	var ld2_c := LockedDoor.new()
	ld2_c.ver = 2
	ld2_c.apply_extras(["_Side1", "_Respawn01"])
	check(ld2_c.switch_side == 1 and ld2_c.respawn_type == 1,
		"ld2_ MazIs_144 extras: _Side1 + _Respawn01 -> side 1, respawn_type 1")
	ld2_b.free()
	ld2_c.free()
	# --- unlock gate (LockedDoor_update:86): _C1 = side3 | (side1 & door.x<pc.x)
	# | (side2 & door.x>=pc.x); AND pc grounded (global.pc.cs & 4). No key.
	SaveGame.consumed = {}
	Player.current_dungeon = 1
	Player.keys_by_dungeon = {1: 2}
	ld2_a.solid = ld2_grid
	ld2_a.solid_w = ld2_W
	ld2_a.scene_key = "PROBE_LD2"
	ld2_a.spawn_i = 11
	ld2_a.place_px(160, 100)                               # snaps: yt = 160-48 = 112
	GmView.xl = 0
	GmView.yt = 0
	GameObj.gcounter1 = 0
	var ld2_pl := Player.new()
	ld2_pl.solid = ld2_grid
	ld2_pl.solid_w = ld2_W
	ld2_pl.solid_h = ld2_H
	ld2_pl.yt = 130                                        # overlaps the door band
	# wrong side (_Side1 needs the PC on the RIGHT: door x 164 < pc.x): left PC
	ld2_pl.xl = 145                                        # centre 153 < 164
	ld2_pl.cs = 4                                          # grounded
	ld2_a.tick(ld2_pl)
	check(not ld2_a.opened, "ld2_ _Side1: PC on the LEFT cannot open (update:86 _C1)")
	# right side but AIRBORNE (cs&4 = 0): still shut
	ld2_pl.xl = 165                                        # centre 173 > 164
	ld2_pl.cs = 0
	ld2_a.tick(ld2_pl)
	check(not ld2_a.opened, "ld2_ airborne PC cannot press (needs global.pc.cs & 4)")
	# right side + grounded: opens, key-free (18f ceremony first,
	# LockedDoor_update:2-33 + :103-107 pc_lock freeze)
	ld2_pl.cs = 4
	ld2_a.tick(ld2_pl)
	check(not ld2_a.opened and ld2_pl.pc_lock,
		"ld2_ switch press starts the ceremony (PC locked, door still shut)")
	for i in 17:
		ld2_a.tick(ld2_pl)
	check(ld2_a.opened, "ld2_ _Side1: grounded PC on the RIGHT opens the door")
	check(not ld2_pl.pc_lock, "ld2_ pc_lock released at ceremony end")
	check(Player.key_count(1) == 2, "ld2_ switch unlock consumes NO key (ver-2 path)")
	# --- persistence: respawn_type 0 latches dm_openedLocks (LockedDoor_update:112)
	check(SaveGame.is_consumed("PROBE_LD2", 11),
		"ld2_ respawn_type 0 latches permanently (f.dm_openedLocks model)")
	# respawn_type 1 (MazIs_144 _Respawn01) does NOT latch (update:117 sets only
	# the runtime _Spawn_Permission -> the door re-closes on a fresh room build)
	var ld2_d := LockedDoor.new()
	ld2_d.ver = 2
	ld2_d.apply_extras(["_Side1", "_Respawn01"])
	ld2_d.solid = ld2_grid
	ld2_d.solid_w = ld2_W
	ld2_d.scene_key = "PROBE_LD2"
	ld2_d.spawn_i = 12
	ld2_d.place_px(240, 100)
	ld2_pl.xl = 245
	ld2_pl.cs = 4
	ld2_d.tick(ld2_pl)
	for i in 17:
		ld2_d.tick(ld2_pl)
	check(ld2_d.opened and not SaveGame.is_consumed("PROBE_LD2", 12),
		"ld2_ _Respawn01 opens but does NOT persist (Spawn_Permission only)")
	Player.keys_by_dungeon = {}
	Player.current_dungeon = 0
	ld2_a.free()
	ld2_d.free()
	ld2_pl.free()

	# =====================================================================
	# Phase 6b — boss Phase-6 tail (RESEARCH_SECRETS_TRIGGERS §4).
	# =====================================================================
	print("")
	print("== BOSS P6: gate-open PC re-lock ceremony (ArenaGateA_update DSTR / step ST_CTRL) ==")
	var bp6_boss := Node2D.new()
	root.add_child(bp6_boss)
	var bp6_gate := ArenaGate.new()
	bp6_gate.setup(160, 112, 160, null, bp6_boss)
	root.add_child(bp6_gate)
	var bp6_pl := Player.new()
	bp6_gate.sub_state = ArenaGate.Sub.DONE
	bp6_gate.tick(bp6_pl)
	check(bp6_gate.sub_state == ArenaGate.Sub.DONE, "bp6_ gate DONE holds while the boss lives")
	bp6_boss.free()                                        # the boss dies
	bp6_gate.tick(bp6_pl)
	check(bp6_gate.sub_state == ArenaGate.Sub.DSTR and bp6_gate.timer == 32,
		"bp6_ boss death arms DSTR after 32f (ArenaGateA_update:49 timer=32)")
	# The dl_gob2 pump decrements BEFORE scr_step (update_GameObjectMgr.gml:
	# `if (timer) timer--;` then script_execute(scr_step)), so DSTR's
	# `if (timer) break` (ArenaGateA_update:54) first sees 0 on the 32nd tick
	# after arming: 31 idle ticks, then the ceremony.
	for i in 31:
		bp6_gate.tick(bp6_pl)                              # timer 31..1 after the pump
	check(not bp6_pl.pc_lock, "bp6_ PC still free for the 31 idle ticks of the 32f wait")
	bp6_gate.tick(bp6_pl)                                  # timer 0 -> ceremony fires
	check(bp6_pl.pc_lock, "bp6_ gate-open RE-LOCKS the PC (g.pc_lock=16777215, update:62)")
	check(bp6_gate.state == ArenaGate.GState.EXPLODE and bp6_gate.timer == 37,
		"bp6_ gate explosion: state_EXPLODE, timer = explosion_DURATION1 37 (update:65-66, init_vars_go_2a.gml:3)")
	# ArenaGateA_step:6 leaves EXPLODE when the post-pump timer <= 1: 37 -> 1
	# takes 36 ticks, so ticks 1..35 stay locked and tick 36 runs ST_CTRL.
	# view_lock_rm = 15 pins VER-2's no-catch-up branch: ViewCatchUp_init arms
	# no axis whose view_lock bit is set (ViewCatchUp_init.gml case 2), so
	# :27-31 `if (!ViewCatchUp_state) g.pc_lock = 0` releases the PC.
	var bp6_vl := GmView.view_lock
	var bp6_vlrm := GmView.view_lock_rm
	GmView.view_lock_rm = 15
	GmView.catchup_clear()
	for i in 35:
		bp6_gate.tick(bp6_pl)
	check(bp6_pl.pc_lock and bp6_gate.state == ArenaGate.GState.EXPLODE and bp6_gate.timer == 2,
		"bp6_ PC stays locked through the explosion (timer 2 after 35 ticks)")
	bp6_gate.tick(bp6_pl)                                  # timer 1 -> ST_CTRL
	check(GmView.catchup_state == 0 and not bp6_pl.pc_lock,
		"bp6_ ST_CTRL releases the PC with no catch-up armed (g.pc_lock=0, ArenaGateA_step:27-31)")
	check((GmView.view_lock & 15) == 15, "bp6_ ST_CTRL restores view_lock |= view_lock_rm (ArenaGateA_step:13)")
	check(bp6_gate.state == ArenaGate.GState.NONE and bp6_gate.is_queued_for_deletion(),
		"bp6_ gate state 0 + GO_destroy_1a after the ceremony (ArenaGateA_step:35-39)")
	GmView.view_lock = bp6_vl
	GmView.view_lock_rm = bp6_vlrm
	GmView.catchup_clear()
	bp6_pl.free()

	print("== BOSS P6: mod_ScreenShake window + amplitude (state_EXPLODE_step:28) ==")
	check(BossDirector.SHAKE_FLASH_CUE == 104,
		"bp6_ shake window keyed to BOSS_DEATH_FLASH_CUE 104 (g_Create:1948)")
	check(BossDirector.SHAKE_CONTENT_ON and BossDirector.screen_shake_enabled,
		"bp6_ defaults ON (mod_ScreenShake=1 init_mod_control_props:14; user_pref=1 g_Create:247)")
	# odd frame inside the window (timer < 96, > 15): strength 2 -> offset ±(1..2)
	var bp6_max2 := 0
	var bp6_bad2 := false
	for i in 400:
		BossDirector.tick_explosion_shake(95)
		BossDirector.step_shake()
		var ox := absi(BossDirector.shake_off.x)
		var oy := absi(BossDirector.shake_off.y)
		if ox == 0 or oy == 0 or ox > 2 or oy > 2:
			bp6_bad2 = true
		bp6_max2 = maxi(bp6_max2, maxi(ox, oy))
	check(not bp6_bad2 and bp6_max2 == 2,
		"bp6_ odd in-window frame: offset ±(1..2) (irandom(strength-1)+1, strength 2)")
	# (timer & 15) == 1 -> strength 3 (the every-16f _ADD kick)
	var bp6_max3 := 0
	var bp6_bad3 := false
	for i in 400:
		BossDirector.tick_explosion_shake(17)
		BossDirector.step_shake()
		var ox3 := absi(BossDirector.shake_off.x)
		var oy3 := absi(BossDirector.shake_off.y)
		if ox3 == 0 or oy3 == 0 or ox3 > 3 or oy3 > 3:
			bp6_bad3 = true
		bp6_max3 = maxi(bp6_max3, maxi(ox3, oy3))
	check(not bp6_bad3 and bp6_max3 == 3,
		"bp6_ (timer&15)==1 frame: strength 2+_ADD=3 (state_EXPLODE_step:30-33)")
	# gates: even frame / timer<=15 / timer >= CUE-8 / user pref off -> ZERO
	BossDirector.tick_explosion_shake(96)
	BossDirector.step_shake()
	var bp6_z1 := BossDirector.shake_off == Vector2i.ZERO
	BossDirector.tick_explosion_shake(15)
	BossDirector.step_shake()
	var bp6_z2 := BossDirector.shake_off == Vector2i.ZERO
	BossDirector.tick_explosion_shake(97)
	BossDirector.step_shake()
	var bp6_z3 := BossDirector.shake_off == Vector2i.ZERO
	check(bp6_z1 and bp6_z2 and bp6_z3,
		"bp6_ no shake on even frames, timer<=15, or timer>=CUE-8 (96)")
	BossDirector.screen_shake_enabled = false
	BossDirector.tick_explosion_shake(95)
	BossDirector.step_shake()
	check(BossDirector.shake_off == Vector2i.ZERO,
		"bp6_ ScreenShake_user_pref off suppresses the shake (Surface_Step:42)")
	BossDirector.screen_shake_enabled = true
	BossDirector.clear_shake()

	print("== BOSS P6: chain-kill also kills live Spawners (Boss_update_end:23) ==")
	# group scans are dead under -s _init (see the pressure-plate note above),
	# so the spawner list is injected via the probe seam; the group wiring is
	# ordinary engine machinery shared with the gob chain-kill (soak-covered).
	var bp6_sp := Spawner.new()
	var bp6_b2 := Node2D.new()
	root.add_child(bp6_b2)
	var bp6_dir := BossDirector.new()
	bp6_dir._spawners_override = [bp6_sp]
	# pending_death with stun_timer already 0: Boss_update_end.gml:1 fires on
	# this tick (the old `dying = 1` predates the GM check-before-stun-- order:
	# Boss_update_end tests !stun_timer BEFORE update_EF11 decrements it)
	bp6_dir.pending = true
	bp6_dir.dying = 0
	bp6_dir.death_tick(bp6_b2)                             # strobe over -> chain-kill
	check(bp6_sp.is_queued_for_deletion(),
		"bp6_ boss chain-kill frees a live Spawner (with(Spawner) damage_gob parity)")
	BossDirector.clear_shake()
	bp6_b2.queue_free()

	print("== QPC WATERFALL: Nabooru fountain quest (Cutscene_CreateWaterfall) ==")
	SaveGame.quests = {}
	# GML-cited block region: cols 45..53 ($2D..), rows 14..16 -- 27 cells
	# (init_1:8/72-75 -> update_1a). rm_rows(32) - PAGE_ROWS(32) = 0 -> row0 14.
	var qpc_cells: Array = []
	for qr in range(14, 17):
		for qc in range(45, 54):
			qpc_cells.append(Vector2i(qc, qr))
	check(CutsceneWaterfall.DUR2 == 16 and CutsceneWaterfall.WFALL_ROWS == 16
		and CutsceneWaterfall.AQUIFER_YOFF_MAX == 20 and CutsceneWaterfall.AQUIFER_RISE_SPEED == 3,
		"qpc_ ceremony literals: DUR2 16, ROWS 16, aquifer yoff_MAX 20, rise 3 (init_1:28/33/63/61)")
	var qpc_scene := _qpc_build_scene(qpc_cells)
	root.add_child(qpc_scene)
	var qpc_wf := TileMapLayer.new()
	qpc_wf.name = "L03_BG0403, VISIBLE_00"
	qpc_wf.visible = false
	qpc_scene.add_child(qpc_wf)
	var qpc := CutsceneWaterfall.new()
	qpc.setup(qpc_scene)
	check(qpc.block_cells() == qpc_cells,
		"qpc_ block region = cols 45-53 rows 14-16, 27 cells (GML init_1:8/72-75)")
	check(_qpc_painted(qpc_scene, qpc_cells) == 27,
		"qpc_ BG0202 (Block_DEPTH) has all 27 water-block cells painted at entry")
	# detector: a live Tyell blocks completion (GM is_ancestor(Tyell) update:53)
	var qpc_ty := EnemyTyell.make(1)
	var qpc_mago := GameObj.new()            # MagoA stand-in: react_sword 255 (combat.json)
	qpc_mago.react_sword = 255
	qpc.enemies_override = [qpc_ty, qpc_mago]
	qpc.tick(null)
	qpc.tick(null)
	check(not SaveGame.has_quest("_Nabooru_Quest_Complete"),
		"qpc_ live Tyell present -> quest NOT complete, nothing happens")
	check(_qpc_painted(qpc_scene, qpc_cells) == 27, "qpc_ blocks intact while a Tyell lives")
	# a dead Tyell but a live vulnerable MagoA still blocks (GM sword check :89-108)
	qpc_ty.dead = true
	qpc.tick(null)
	check(not SaveGame.has_quest("_Nabooru_Quest_Complete"),
		"qpc_ vulnerable MagoA (react_sword 255) still blocks completion")
	check(_qpc_painted(qpc_scene, qpc_cells) == 27, "qpc_ blocks intact while MagoA lives")
	# an EXPLODE-state MagoA STILL blocks: Cutscene_CreateWaterfall_update.gml
	# :46-49 `with (Enemy) if (state)` -- state_EXPLODE is non-zero, and its
	# react_sword 255 passes the :55-79 vulnerability test -> _complete = 0
	qpc_mago.dstate = GameObj.DState.EXPLODE
	qpc.tick(null)
	qpc.tick(null)
	check(not SaveGame.has_quest("_Nabooru_Quest_Complete") and _qpc_painted(qpc_scene, qpc_cells) == 27,
		"qpc_ an EXPLODE-state MagoA (state != 0) still blocks completion (update:46-49)")
	# clear the last threat -> flag set at detection (update:182) + ceremony runs.
	# GM "gone" = state 0 + instance_destroy (GO_destroy_1a.gml:37): the
	# instance leaves the `with (Enemy)` set, so drop it from the scan list.
	qpc.enemies_override = [qpc_ty]
	var qpc_pl := Player.new()
	qpc_pl.pc_lock = false
	var qpc_locked_mid := false
	var qpc_door := LockedDoor.new()
	qpc_door.ver = 3
	qpc.door = qpc_door
	check(not qpc_wf.visible, "qpc_ the waterfall layer (VISIBLE_00) is dry until the quest is done")
	var qpc_grow := 0                          # frames with 1..15 rows
	GameObj.gcounter1 = 0
	for i in 400:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		qpc.tick(qpc_pl)
		if qpc.state == CutsceneWaterfall.St.ACTV2 and qpc.rows_added in range(1, 16):
			qpc_grow += 1
			if qpc_wf.visible:
				qpc_grow = -1000
		if qpc_pl.pc_lock:
			qpc_locked_mid = true
		if qpc.state == CutsceneWaterfall.St.DONE:
			qpc.tick(qpc_pl)                   # run the DONE body (release pc_lock)
			break
	check(SaveGame.has_quest("_Nabooru_Quest_Complete"),
		"qpc_ all threats dead -> _Nabooru_Quest_Complete set (update:182)")
	check(_qpc_painted(qpc_scene, qpc_cells) == 0,
		"qpc_ ceremony erased all 27 water-block cells (update:219 update_1a)")
	check(qpc_locked_mid, "qpc_ PC locked during the ceremony (update:200 PC_LOCK_ALL)")
	check(qpc_grow == 120 and qpc_wf.visible,
		"qpc_ it falls a row every 8 frames, then the tile layer shows (update:277-285; %d)" % qpc_grow)
	check(qpc_door.counter == -1, "qpc_ the cave door is told to open (update:225-231)")
	qpc_door.free()
	check(not qpc_pl.pc_lock, "qpc_ pc_lock released at DONE (update:324)")
	# persistence: rebuild the room with the flag set -> tiles applied at once,
	# NO ceremony and NO pc_lock (GM Cutscene_CreateWaterfall_init_2:17-30).
	var qpc_scene2 := _qpc_build_scene(qpc_cells)
	root.add_child(qpc_scene2)
	var qpc_fg2 := qpc_scene2.get_node("L07_FG0203") as TileMapLayer
	var qpc_fg_y0: float = qpc_fg2.position.y
	var qpc2 := CutsceneWaterfall.new()
	var qpc_pl2 := Player.new()
	qpc_pl2.pc_lock = false
	qpc2.setup(qpc_scene2)
	check(_qpc_painted(qpc_scene2, qpc_cells) == 0,
		"qpc_ rebuild with flag: blocks removed immediately, no ceremony (init_2:19)")
	check(qpc_fg2.position.y == qpc_fg_y0 - CutsceneWaterfall.AQUIFER_YOFF_MAX,
		"qpc_ rebuild raises the aquifer (FG0203) by yoff_MAX 20 (init_2:25)")
	qpc2.tick(qpc_pl2)
	check(not qpc_pl2.pc_lock and qpc2.state == CutsceneWaterfall.St.DONE,
		"qpc_ persistence path is inert: never locks the PC (init_2 has no PC_LOCK)")
	SaveGame.quests = {}
	if is_instance_valid(qpc):
		qpc.free()
	qpc2.free()
	qpc_ty.free()
	qpc_mago.free()
	qpc_pl.free()
	qpc_pl2.free()
	qpc_scene.free()
	qpc_scene2.free()

	_polish_a_checks()

	_w4_challenge_checks()

	_b1_batch1_checks()

	_w8_gameend_checks()

	_h2_merchant_checks()

	# Batch-4 checks (folded in from the temp tests/probe_batch4.gd at the
	# session-28 wrap): smasher riding/shake, raft cluster, dark-rooms P2.
	_b4_smasher_riding()
	_b4_smasher_shake()
	_b4_raft_undulate()
	_b4_raft_spawner_offsets()
	_b4_raft_item()
	_b4_hidden_tiles()

	# L3 leftovers (2026-07-10): R2 town-behavior pins (Talo catch/give/state,
	# NPC_2 Ache/Bot gag literals, tablet spell-name clue) + Eyenocc cross-save
	# sequence persistence. Literals derived from the GML, cited inline.
	_r2_town_pins()
	_l3_eyenocc_pins()

	# L2 extraction-rider lock-pins (leader-applied, 2026-07-10)
	_l2_extraction_pins()

	# L4.1 authored NPC spawn palettes (2026-07-11)
	_l4_npc_palette_pins()

	# R7 batch: the BurnableMgr burnable-bush system (2026-07-17)
	_r7_burnable_pins()

	# #208 OTHER-page consumers: _Crystal_Required_Count + the Moai reward
	_oc_pins()

	# R5 S1 scene-rando: the swapped-room spawn MERGE statics (session 40h)
	_r5s_pins()

	# W1-C: update_kill_count drops + TorchA ignition paths (2026-12-20)
	_w1c_kill_count_pins()
	_w1c_torch_pins()

	# W2-A: data_spin_trap extraction + SpTrC / FiRoA objects (2026-12-20)
	_w2a_spin_extraction_pins()
	_w2a_spin_trap_pins()
	_w2a_fire_rope_pins()

	_pose_boss_checks()
	_pose_object_checks()
	_pose_kill_checks()
	_sweep_item_checks()
	_sweep_item_checks_p2()
	_sweep_item_checks_p3()

	print("")
	if fails == 0:
		print("ALL PALACE CHECKS PASSED")
	else:
		printerr("%d PALACE CHECKS FAILED" % fails)
	for id in Node.get_orphan_node_ids():      # the players the tests above left behind
		var o := instance_from_id(id)
		if o is Player and not o.is_queued_for_deletion():
			o.free()
	quit(1 if fails > 0 else 0)


## W2 POLISH-A (RESEARCH_POLISH_BUNDLE §5/§6/§7/§8/§10). Literals GML-derived:
##   §6 SpikeTrapD_init2:23-45,101-114 — _SubState 2 = ATTACKING (jabs from
##      room load) / 1 = COOLDOWN seeded to its full duration; the MazIs walls
##      author _Attack_Duration60 = 96f (default $40 = 64).
##   §5 Item_update_vertical.gml — vspd byte +1/frame = 1/16 px/f² (no cap);
##      fall displacement after n ticks = floor(n(n+1)/32); landing >= $0E
##      bounces $F7 (soft) / $F0 (hard, >= $30); PBags rest at $FF.
##   §7 tile_data_init.gml:825-1045 — TID_BREAK3 cues 1/2/10/18/146/154/159/
##      160 (+$80 regen gap); solid + break code 168 restored at cue 159;
##      brick frames in ts_Man_made_7a_WRB, dust in 1a.
##   §8 g_create_sprites.gml:552-611 + NPC_draw_door.gml:13-27 — TownDoor1 =
##      2x4 grid of $D8 with the $D9 knob at rc "20"; span color =
##      get_pal_color(pal_rm_curr, DOOR_PI, "B") = palette slot 2 (base order
##      "WRBGYMKC"), NOT the old near-black.
##   §10 update_Dialogue:727-744 + update_stat_restore:26-61 — arm
##      max(stat_max, $FF); +2 hp odd frames / +2 mp even frames; timer cut to
##      0 at max.
func _polish_a_checks() -> void:
	print("== POLISH-A: SpikeTrapD _SubState phases + authored durations ==")
	var pol_extras := ["_Spike_Count8", "_Attack_Direction08",
		"_Cooldown_Duration60", "_Attack_Duration60"]
	var pol_w := 40
	var pol_h := 40
	var pol_grid := PackedInt32Array()
	pol_grid.resize(pol_w * pol_h)
	for y in range(35, pol_h):
		for x in pol_w:
			pol_grid[y * pol_w + x] = 1                # floor rows 35+
	var pol_t2 := SpikeTrapD.make({"extras": pol_extras + ["_SubState2"]})
	var pol_t1 := SpikeTrapD.make({"extras": pol_extras + ["_SubState1"]})
	check(pol_t2.state == SpikeTrapD.St.ATTACK and pol_t2.timer == 96,
		"pol_ _SubState2 boots ATTACKING with timer = _Attack_Duration60 = 96 "
		+ "(SpikeTrapD_init2:111-113)")
	check(pol_t1.state == SpikeTrapD.St.COOLDOWN and pol_t1.timer == 96,
		"pol_ _SubState1 boots COOLDOWN with timer = _Cooldown_Duration60 = 96 "
		+ "(init2:107-109)")
	check(pol_t2.attack_dur == 96 and pol_t1.attack_dur == 96,
		"pol_ authored _Attack_Duration60 = 96f honored (was hardcoded 64)")
	pol_t2.place_px(160, 240)
	pol_t1.place_px(224, 240)
	for i in 8:
		pol_t2.tick(null)
		pol_t1.tick(null)
	check(pol_t2.disp == SpikeTrapD.ATTACK_DIST,
		"pol_ the 2 trap is fully extended within 8 ticks (2 px/f from load)")
	check(pol_t1.disp == 0, "pol_ the 1 trap has not moved yet (96f out of phase)")
	for i in range(8, 96):
		pol_t1.tick(null)
	check(pol_t1.disp == 0, "pol_ the 1 trap still home after its 96f cooldown tick-down")
	pol_t1.tick(null)                                  # tick 97: first ATTACK step
	check(pol_t1.disp == 2 and pol_t1.state == SpikeTrapD.St.ATTACK,
		"pol_ the 1 trap first leaves spawn at tick 97 (COOLDOWN 96 -> ATTACK)")
	pol_t2.free()
	pol_t1.free()

	print("== POLISH-A: item-drop byte fall (Item_update_vertical) ==")
	var pol_floor_top := 35 << 3                       # 280
	var pol_rest_y := pol_floor_top - 16               # 264
	var pol_it := Node2D.new()
	pol_it.position = Vector2(80, pol_rest_y - 40)     # 40px above rest
	root.add_child(pol_it)
	var pol_df := DropFall.new()
	pol_df.solid = pol_grid
	pol_df.solid_w = pol_w
	pol_df.solid_h = pol_h
	pol_it.add_child(pol_df)
	var pol_y0 := pol_it.position.y
	for i in 5:
		pol_df.tick_fall()
	check(int(pol_it.position.y - pol_y0) == 0,
		"pol_ drop-fall: no whole px in the first 5 ticks (floor(n(n+1)/32))")
	pol_df.tick_fall()
	check(int(pol_it.position.y - pol_y0) == 1,
		"pol_ drop-fall: first pixel at tick 6 (updateY sub-carry, +1 vspd/f)")
	for i in range(6, 37):
		pol_df.tick_fall()                             # lands inside tick 37
	check(pol_df.vspd == 0xF8,
		"pol_ soft landing (impact $24 in [$0E,$2F]) -> bounce $F7, +1 grav = $F8 "
		+ "(Item_update_vertical:16,21; got $%02X)" % pol_df.vspd)
	check(pol_it.position.y < float(pol_rest_y),
		"pol_ bounce includes the 1px unstick (set_xy y-1)")
	for i in 100:
		pol_df.tick_fall()
	check(int(pol_it.position.y) == pol_rest_y and pol_df.vspd == 0,
		"pol_ drop rests stable at the tile top ($FF/$00 oscillation, no jitter)")
	pol_it.free()
	# hard landing: 96px fall -> impact vspd $37 >= $30 -> $F0 bounce
	var pol_it2 := Node2D.new()
	pol_it2.position = Vector2(80, pol_rest_y - 96)
	root.add_child(pol_it2)
	var pol_df2 := DropFall.new()
	pol_df2.solid = pol_grid
	pol_df2.solid_w = pol_w
	pol_df2.solid_h = pol_h
	pol_it2.add_child(pol_df2)
	for i in 56:
		pol_df2.tick_fall()
	check(pol_df2.vspd == 0xF1,
		"pol_ hard landing (impact $37 >= $30) -> bounce $F0, +1 grav = $F1 "
		+ "(Item_update_vertical:14-15; got $%02X)" % pol_df2.vspd)
	pol_it2.free()
	# PBag exemption: lands dead at $FF (-> byte 0 after gravity), no lift
	var pol_it3 := Node2D.new()
	pol_it3.position = Vector2(80, pol_rest_y - 40)
	root.add_child(pol_it3)
	var pol_df3 := DropFall.new()
	pol_df3.is_pbag = true
	pol_df3.solid = pol_grid
	pol_df3.solid_w = pol_w
	pol_df3.solid_h = pol_h
	pol_it3.add_child(pol_df3)
	for i in 40:
		pol_df3.tick_fall()
	check(int(pol_it3.position.y) == pol_rest_y and pol_df3.vspd == 0,
		"pol_ PBag lands DEAD (ITEM_TYPE == STR_PBAG never bounces, :11)")
	pol_it3.free()
	# integration: _spawn_drop rides a DropFall on the pickup, dropped stays false
	var pol_host := Node2D.new()
	root.add_child(pol_host)
	var pol_g := GameObj.new()
	pol_g.solid = pol_grid
	pol_g.solid_w = pol_w
	pol_g.solid_h = pol_h
	pol_g._drop_type = "_JAR"
	pol_host.add_child(pol_g)
	pol_g.position = Vector2(80, 200)
	pol_g._spawn_drop()
	var pol_drop: ItemPickup = null
	for c in pol_host.get_children():
		if c is ItemPickup:
			pol_drop = c
	var pol_rider: DropFall = null
	if pol_drop != null:
		for c in pol_drop.get_children():
			if c is DropFall:
				pol_rider = c
	check(pol_drop != null and not pol_drop.dropped and pol_rider != null
		and not pol_rider.is_pbag and pol_rider.solid_w == pol_w,
		"pol_ _spawn_drop attaches the byte-fall rider; item_pickup's invented "
		+ "float-fall stays off (dropped == false)")
	pol_host.free()

	print("== POLISH-A: BREAK__03 / code-168 regenerating block ==")
	TileDB.build()
	var pol_sid7 := int(TileDB.resolve("ts_Man_made_7a_WRB", false)[0])
	var pol_sid1 := int(TileDB.resolve("ts_Man_made_1a_WRB", false)[0])
	check(pol_sid7 >= 0 and pol_sid1 >= 0 and pol_sid7 != pol_sid1,
		"pol_ both 168 tilesets resolve (7a bricks / 1a dust)")
	var pol_tw := TileWorld.new()
	pol_tw.w = pol_w
	pol_tw.h = pol_h
	pol_tw.solid = PackedInt32Array()
	pol_tw.solid.resize(pol_w * pol_h)
	pol_tw.break_tiles = PackedInt32Array()
	pol_tw.break_tiles.resize(pol_w * pol_h)
	for oo in [[0, 0], [1, 0], [0, 1], [1, 1]]:
		pol_tw.solid[(10 + oo[1]) * pol_w + (10 + oo[0])] = 1
		pol_tw.break_tiles[(10 + oo[1]) * pol_w + (10 + oo[0])] = 168
	var pol_scene := Node2D.new()
	pol_scene.add_child(pol_tw)
	root.add_child(pol_scene)
	var pol_i := 10 * pol_w + 10
	pol_tw.smash_block(10, 10)
	check(pol_tw.solid[pol_i] == 0 and pol_tw.break_tiles[pol_i] == 0,
		"pol_ 168 smash clears solid+code immediately (break_block.gml:33-39)")
	var pol_rt := pol_tw._runtime_layer
	check(pol_rt != null and pol_rt.get_cell_source_id(Vector2i(10, 10)) == pol_sid7
		and pol_rt.get_cell_atlas_coords(Vector2i(10, 10)) == Vector2i(6, 8),
		"pol_ opens on the 7a CRACKED frame (TSRC_BREAK3_B $86 = col 6 row 8)")
	for i in 10:
		pol_tw.tick_anims()                            # counter 10: dust
	check(pol_rt.get_cell_source_id(Vector2i(10, 10)) == pol_sid1
		and pol_rt.get_cell_atlas_coords(Vector2i(10, 10)) == Vector2i(15, 4),
		"pol_ dust frame swaps to the 1a tileset (TSRC_BREAK1_C $4F, cue 10)")
	for i in 8:
		pol_tw.tick_anims()                            # counter 18: empty
	check(pol_rt.get_cell_source_id(Vector2i(10, 10)) == -1
		and pol_tw.solid[pol_i] == 0,
		"pol_ empty at cue 18 (the +$80 regen gap begins)")
	for i in 127:
		pol_tw.tick_anims()                            # counter 145: still empty
	check(pol_rt.get_cell_source_id(Vector2i(10, 10)) == -1
		and pol_tw.solid[pol_i] == 0,
		"pol_ still empty at counter 145 (regen delay holds through 18..145)")
	pol_tw.tick_anims()                                # counter 146: dust regrows
	check(pol_rt.get_cell_source_id(Vector2i(10, 10)) == pol_sid1,
		"pol_ regrow dust at cue 146 (1a)")
	for i in 8:
		pol_tw.tick_anims()                            # counter 154: cracked
	check(pol_rt.get_cell_source_id(Vector2i(10, 10)) == pol_sid7,
		"pol_ regrow cracked at cue 154 (back to 7a)")
	for i in 5:
		pol_tw.tick_anims()                            # counter 159: RESTORED
	check(pol_tw.solid[pol_i] == 1 and pol_tw.break_tiles[pol_i] == 168
		and pol_rt.get_cell_atlas_coords(Vector2i(10, 10)) == Vector2i(2, 8),
		"pol_ cue 159 restores TID_SOLID1 + break code 168 (TSRC_BREAK3_A $82)")
	for i in 3:
		pol_tw.tick_anims()                            # past cue 160: slot freed
	check(pol_tw._anims.is_empty() and pol_tw.solid[pol_i] == 1
		and pol_tw.break_tiles[pol_i] == 168,
		"pol_ one-shot ends with the block intact and re-breakable")
	pol_tw.smash_block(10, 10)
	check(pol_tw.solid[pol_i] == 0 and not pol_tw._anims.is_empty(),
		"pol_ the regrown block breaks AGAIN (second smash re-seeds the anim)")
	pol_scene.free()

	print("== POLISH-A: TownDoor1 leaf stitch + DOOR_PI tint ==")
	var pol_img := NPC.stitch_leaf_image()
	check(pol_img != null and pol_img.get_width() == 16 and pol_img.get_height() == 32,
		"pol_ leaf stitch is 16x32 (2x4 grid of $D8, g_create_sprites:552-611)")
	var pol_knob_differs := false
	if pol_img != null:
		for py in 8:
			for px in 8:
				if pol_img.get_pixel(px, 16 + py) != pol_img.get_pixel(px, py):
					pol_knob_differs = true
	check(pol_knob_differs,
		"pol_ the knob cell (rc 20 = $D9) differs from the plank cell ($D8)")
	# integration: the DOOR_PI layer scan finds the doorframe tile's layer and
	# the span color resolves to that palette's "B" slot (base order idx 2)
	var pol_tbl := []
	for pj in 4:
		pol_tbl.append([Color("#101010"), Color("#202020"), Color("#123456"),
			Color("#404040"), Color("#505050"), Color("#606060"),
			Color("#707070"), Color("#808080")])
	var pol_mat := Palette.layer_material(pol_tbl, 0, "WRBGYMKC")
	var pol_dscene := Node2D.new()
	var pol_dtw := TileWorld.new()
	pol_dscene.add_child(pol_dtw)
	var pol_lay := TileMapLayer.new()
	pol_lay.tile_set = TileDB.scene_set
	pol_lay.set_cell(Vector2i(11, 17), pol_sid1, Vector2i(8, 13))  # $D8 doorframe
	pol_lay.material = pol_mat
	pol_dscene.add_child(pol_lay)
	root.add_child(pol_dscene)
	var pol_hostd := DoorHostStub.new()
	pol_hostd.world = pol_dtw
	root.add_child(pol_hostd)
	var pol_npc := NPC.new()
	pol_npc.is_door = true
	pol_npc.door_xc = 100                              # scan cell (100>>3)-1 = 11
	pol_npc.ground_y = 160                             # (160-24)>>3 = row 17
	pol_hostd.add_child(pol_npc)
	pol_npc._ensure_door_art()
	check(pol_npc._leaf_tex != null,
		"pol_ door leaf texture baked (DOOR_PI layer found by the $D8 scan)")
	check(pol_npc._span_color.is_equal_approx(Color("#123456")),
		"pol_ span color == the layer palette's 'B' slot (idx 2), not the old "
		+ "Color(0.03,0.03,0.03) near-black")
	pol_hostd.free()
	pol_dscene.free()

	# The houses only arm Player.restore_timer_hp/_mp; the refill is update_stat_restore.gml:17-61
	# by counter0 (main's loop, in every room): +2 HP on odd, +2 MP on even counts.
	print("== POLISH-A: healer gradual StatRestore drain ==")
	var pol_c0: int = GameObj.gcounter0
	var pol_it0: int = Player.items
	Player.items &= ~16384
	Player.restore_timer_hp = 0
	Player.restore_timer_mp = 0
	GameObj.gcounter0 = 0
	var pol_step := func() -> void:
		GameObj.gcounter0 += 1
		Player.update_stat_restore()
	var pol_hp0: int = Player.hp
	var pol_hpmax0: int = Player.HP_MAX
	var pol_mp0: int = Player.mp
	var pol_mpmax0: int = Player.MP_MAX
	Player.HP_MAX = 64
	Player.hp = 10
	Player.MP_MAX = 64
	Player.mp = 20
	var pol_heal := NPC.new()
	pol_heal.house_effect = "life"
	pol_heal._arm_stat_restore()
	check(Player.restore_timer_hp == 255,
		"pol_ arm = max(stat_max, $FF) = 255 (update_Dialogue:727-736)")
	pol_step.call()                                    # counter0 1 (odd): +2 hp
	check(Player.hp == 12,
		"pol_ +2 hp on the first ODD tick (update_stat_restore:43-51)")
	pol_step.call()                                    # counter0 2 (even): hp holds
	check(Player.hp == 12, "pol_ even tick leaves hp (mp's slot) — 1/frame average")
	check(Player.mp == 20, "pol_ life house never touches mp")
	for i in range(2, 53):
		pol_step.call()
	check(Player.hp == 64 and Player.restore_timer_hp == 0,
		"pol_ drain tops out at exactly tick 53 (27 odd ticks * 2 = 54 hp) and "
		+ "cuts the timer dead (got hp %d timer %d)" % [Player.hp, Player.restore_timer_hp])
	for i in 10:
		pol_step.call()
	check(Player.hp == 64, "pol_ drain stays dead at max")
	# arming while already full is a no-op (update_Dialogue:729 gate)
	pol_heal._arm_stat_restore()
	check(Player.restore_timer_hp == 0, "pol_ arm at full hp is a no-op")
	pol_heal.free()
	var pol_mag := NPC.new()
	pol_mag.house_effect = "magic"
	pol_mag._arm_stat_restore()
	GameObj.gcounter0 = 0
	check(Player.restore_timer_mp == 255, "pol_ magic house arms the MP timer")
	pol_step.call()                                    # counter0 1 (odd): mp holds
	check(Player.mp == 20, "pol_ mp waits for an EVEN tick (:53-61)")
	pol_step.call()                                    # counter0 2 (even): +2 mp
	check(Player.mp == 22, "pol_ +2 mp on the even tick")
	pol_mag.free()
	Player.restore_timer_mp = 0
	GameObj.gcounter0 = pol_c0
	Player.items = pol_it0
	Player.hp = pol_hp0
	Player.HP_MAX = pol_hpmax0
	Player.mp = pol_mp0
	Player.MP_MAX = pol_mpmax0


## W4 CHALLENGES (RESEARCH_EXTRACTOR_V2 item 3). Literals GML-derived:
##   ver 2 — Challenge_BlockConfiguration_init.gml:23-31 (the 11x8 "Shape of
##   Bot" bitmap, 50 set bits), update.gml:12-52 (CHCK: isVal(break&$FF,
##   TID_BREAK1=160, TID_BREAK3=168) at 2-cell pitch from anchor (xl>>3,
##   yt>>3) = (70,44); match -> Complete + spawner state=0/destroy + timer1
##   $FF + timer $20), :61-94 (CLEN: 1 break/frame on counter1&3 != 0 frames,
##   band _Y = ((viewYT()>>4)<<4)+(((yt>>3)&1)<<3) down to yt+$10), :128-155
##   (SPWN ver 2: BlckB Chain_connected=false after timer $0C; timer $04),
##   :171-177 (END: _Secret + destroy).
##   BlockB — BlockB_init2.gml:15-47 (chain: `_ChainHang` extra + ceiling scan
##   find_row_solid(TID_SOLID1|TID_ONEWY1) up from yt>>3; VSPD_MAX $50 :62,
##   grav 2 :63, Fall_delay 3 :72), BlockB_update.gml (release edge -> 3f
##   delay -> updateY fall capped $50; the chain block SKIPS the fall-start
##   tile clear :36-37 — hang cells stay solid, GM quirk; PC body damage at
##   vspd >= $10 :90-98; landing re-solids + _BridgeCrumble :71-89).
##   ver 4 — Challenge_SwitchB_init.gml:109-213 (LIQUID_03 layer scan -> two
##   falls XL 176/256, YT 280, 32x232 (cols 22-25/32-35 x rows 35-63, both
##   MazIs_156/167 jsons verified); tile_layer_delete :210), update.gml
##   (:44-63 complete toggles on the plate edge; :106-109 ver-4 CHANGING1
##   syncs plates only — the dm_challenges persist is COMMENTED OUT :108;
##   :128-155 CHANGING2 has NO ver-4 action/sound; :226-242 no ver-4
##   COMPLETE reset — parks; recede :294-313: width -2 every counter1&7==0
##   frame, cur_xl = xl+((w-cur_w)>>1); then cur_yt += 1+(counter1&1),
##   cur_h = h-(cur_yt-yt), Active=false only at EXACTLY 0 :309).
func _w4_challenge_checks() -> void:
	print("== W4 ver-2: Challenge_BlockConfiguration shape detector (PalcF_028) ==")
	SaveGame.challenges = {}
	# --- config table pins (init.gml:23-31) ---
	var ch24_ones := 0
	for i in 8:
		for j in 11:
			ch24_ones += ChallengeBlockConfig.config_bit(j, i)
	check(ch24_ones == 50, "ch24_ config bitmap has exactly 50 set cells")
	check(ChallengeBlockConfig.config_bit(0, 0) == 0
		and ChallengeBlockConfig.config_bit(3, 1) == 1
		and ChallengeBlockConfig.config_bit(2, 2) == 1
		and ChallengeBlockConfig.config_bit(4, 3) == 0
		and ChallengeBlockConfig.config_bit(6, 3) == 0
		and ChallengeBlockConfig.config_bit(5, 3) == 1
		and ChallengeBlockConfig.config_bit(0, 4) == 1
		and ChallengeBlockConfig.config_bit(10, 5) == 1
		and ChallengeBlockConfig.config_bit(0, 6) == 0
		and ChallengeBlockConfig.config_bit(9, 6) == 1
		and ChallengeBlockConfig.config_bit(5, 7) == 0,
		"ch24_ spot cells match the authored rows (eyes (4,3)/(6,3) are holes)")
	check((560 >> 3) == 70 and (352 >> 3) == 44,
		"ch24_ spawn (560,352) anchors the scan at cell (70,44)")
	# --- fixture: 96x64 world + player (viewYT) + spawner + chained BlockB ---
	var ch24_W := 96
	var ch24_H := 64
	var ch24_tw := TileWorld.new()
	ch24_tw.w = ch24_W
	ch24_tw.h = ch24_H
	ch24_tw.solid = PackedInt32Array()
	ch24_tw.solid.resize(ch24_W * ch24_H)
	ch24_tw.break_tiles = PackedInt32Array()
	ch24_tw.break_tiles.resize(ch24_W * ch24_H)
	root.add_child(ch24_tw)
	var ch24_pl := Player.new()
	ch24_pl.solid = ch24_tw.solid
	ch24_pl.solid_w = ch24_W
	ch24_pl.solid_h = ch24_H
	ch24_pl.yt = 300                       # viewYT = clamp(300+16-135,0,242) = 181
	# ceiling for the chain scan (column 64, row 20) + landing floor (rows 60)
	ch24_tw.solid[20 * ch24_W + 64] = 1
	for ch24_c in range(60, 71):
		ch24_tw.solid[60 * ch24_W + ch24_c] = 1
	GameObj.solid_insts.clear()
	# the branches the room scripts take: Rando_RauruPass_VER 3 (g_Create:139), mod_P5HorseHead 1
	var br: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json"))
	check(br.tiles.WestA_097.spawns.map(func(r): return r.obj) == ["PushA"] and br.rooms._WestA_5B.exits.size() == 2
		and int(br.rooms._WestA_5B.exits[0].spawn_y) == 52,
		"rm_data_init_West_A:1704 case 3: one push block, two exits, floor at row0 + 20")
	check(br.tiles.PalcE_018.spawns.map(func(r): return r.obj) == ["TorchA", "TorchA", "TorchA", "Horsehead01", "IrKnA"],
		"rm_data_init_Palc_E:589: only the first branch's spawns")
	var ch24_rows: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json")).tiles \
		.PalcF_028.spawns.filter(func(r): return r.obj == "BlckB")
	check(ch24_rows.size() == 1 and "_ChainHang" in ch24_rows[0].extras and int(ch24_rows[0].x) == 504
		and int(ch24_rows[0].y) == 272, "ch24_ the PalcF_028 row carries _ChainHang at (504, 272)")
	var ch24_bb := BlockB.make(ch24_rows[0])
	ch24_bb.solid = ch24_tw.solid
	ch24_bb.solid_w = ch24_W
	ch24_bb.solid_h = ch24_H
	root.add_child(ch24_bb)
	ch24_bb.place_px(504, 272)             # boots at place (grid already wired)
	check(ch24_bb.chain_hang and ch24_bb.chain_connected,
		"ch24_ BlockB arms Chain_hang (extra + ceiling found, BlockB_init2:45)")
	check(ch24_bb.chain_yt == 160 and ch24_bb.chain_count == 14,
		"ch24_ chain scan: ceiling row 20 -> Chain_YT 160, 14 links ((272-160)/8)")
	check(ch24_tw.solid[34 * ch24_W + 63] == 1 and ch24_tw.solid[35 * ch24_W + 64] == 1,
		"ch24_ hanging block writes its 2x2 solid cells (init2:85-91)")
	var ch24_fbs := FallingBlockSpawner.new()
	ch24_fbs.is_active = true
	root.add_child(ch24_fbs)
	var ch24_ch := ChallengeBlockConfig.make()
	ch24_ch.world_ref = ch24_tw
	ch24_ch.scene_key = "PROBE_CH24"
	ch24_ch.spawn_i = 1
	ch24_ch._kakusu_override = [ch24_pl]   # any non-null: "the Kakusu lives"
	ch24_ch._spawner_override = [ch24_fbs]
	ch24_ch._blockb_override = [ch24_bb]
	ch24_ch.place_px(560, 352)
	root.add_child(ch24_ch)
	# --- build the shape MINUS one cell -> no fire ---
	for i in 8:
		for j in 11:
			if ChallengeBlockConfig.config_bit(j, i) == 1 and not (j == 5 and i == 4):
				var ch24_px := (70 + (j << 1)) << 3
				var ch24_py := (44 + (i << 1)) << 3
				for k in 4:
					ch24_tw.write_tile(ch24_px + ((k & 1) << 3), ch24_py + ((8 if k > 1 else 0)),
						"ts_Man_made_1a_WRB", 0x90, 1, 160)
	ch24_ch.tick(ch24_pl)
	check(ch24_ch.st == ChallengeBlockConfig.St.CHCK and not ch24_ch.complete,
		"ch24_ one missing cell -> the detector holds (CHCK early-exit)")
	# --- fill the hole but also fill an EYE (bit-0 cell) -> still no fire ---
	for k in 4:
		ch24_tw.write_tile(((70 + 10) << 3) + ((k & 1) << 3), ((44 + 8) << 3) + ((8 if k > 1 else 0)),
			"ts_Man_made_1a_WRB", 0x90, 1, 160)          # (5,4) -> cell (80,52)
		ch24_tw.write_tile(((70 + 8) << 3) + ((k & 1) << 3), ((44 + 6) << 3) + ((8 if k > 1 else 0)),
			"ts_Man_made_1a_WRB", 0x90, 1, 160)          # eye (4,3) -> cell (78,50)
	ch24_ch.tick(ch24_pl)
	check(ch24_ch.st == ChallengeBlockConfig.St.CHCK,
		"ch24_ a filled EYE cell blocks the match (bit-0 must NOT be 160/168)")
	# --- clear the eye -> WIN ---
	for k in 4:
		var ch24_ei := (50 + (1 if k > 1 else 0)) * ch24_W + 78 + (k & 1)
		ch24_tw.break_tiles[ch24_ei] = 0
		ch24_tw.solid[ch24_ei] = 0
	ch24_ch.tick(ch24_pl)
	check(ch24_ch.complete and SaveGame.challenge_done("PROBE_CH24", 1),
		"ch24_ full shape -> Complete latched (update:32)")
	check(not ch24_fbs.is_active and ch24_fbs.is_queued_for_deletion(),
		"ch24_ spawner turned OFF and destroyed (update:35-42, mod_destroy_go_on_death=1)")
	check(ch24_ch.st == ChallengeBlockConfig.St.CLEN
		and ch24_ch.timer == 0x20 and ch24_ch.timer1 == 0xFF,
		"ch24_ -> CLEN with timer $20 + cleanup cap timer1 $FF (update:49-51)")
	# --- CLEN cadence: a stray block above the shape, deterministic counter ---
	for k in 4:
		ch24_tw.write_tile((70 << 3) + ((k & 1) << 3), (36 << 3) + ((8 if k > 1 else 0)),
			"ts_Man_made_1a_WRB", 0x90, 1, 160)          # stray at cells (70,36)+
	# g.counter1 (update_game_timers.gml:54) steps before the challenge's update
	var ch24_gc := GameObj.gcounter1
	var ch24_step := func(c: Node, p: Player) -> void:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		c.tick(p)
	GameObj.gcounter1 = 0
	for t in 32:                                          # T1..T32: the $20 pause
		ch24_step.call(ch24_ch, ch24_pl)                             # (T32 lands on counter1&3==0)
	check(ch24_ch.st == ChallengeBlockConfig.St.CLEN
		and (ch24_tw.break_tiles[36 * ch24_W + 70] & 255) == 160,
		"ch24_ pause holds through $20 frames (+ the counter1&3==0 skip frame)")
	ch24_step.call(ch24_ch, ch24_pl)                                 # T33: break the stray
	check((ch24_tw.break_tiles[36 * ch24_W + 70] & 255) == 0
		and ch24_ch.st == ChallengeBlockConfig.St.CLEN,
		"ch24_ CLEN breaks ONE band block on an eligible frame (band rows 22..44)")
	ch24_step.call(ch24_ch, ch24_pl)                                 # T34: scan empty -> SPWN
	check(ch24_ch.st == ChallengeBlockConfig.St.SPWN and ch24_ch.timer == 0x0C
		and ch24_ch.timer1 == 0,
		"ch24_ empty band -> SPWN with timer $0C (update:91-93)")
	check((ch24_tw.break_tiles[46 * ch24_W + 76] & 255) == 160,
		"ch24_ the SHAPE itself survives the cleanup (band stops at yt+$10; bit (3,1))")
	for t in 12:                                          # T35..T46: SPWN countdown
		ch24_ch.tick(ch24_pl)
	check(not ch24_bb.chain_connected,
		"ch24_ SPWN releases the chained BlckB (Chain_connected=false, update:131-134)")
	check(ch24_ch.st == ChallengeBlockConfig.St.END and ch24_ch.timer == 0x04,
		"ch24_ -> END with timer $04 (update:153)")
	for t in 4:                                           # T47..T50: _Secret + destroy
		ch24_ch.tick(ch24_pl)
	check(ch24_ch.done, "ch24_ END: _Secret + self-destroy (update:171-177)")

	print("== W4 BlockB: chain-release fall physics (BlockB_update.gml) ==")
	ch24_pl.xl = 900                                      # PC far away (off the fall column)
	ch24_pl.yt = 300
	ch24_bb.tick(ch24_pl)                                 # release edge -> delay 3 -> 2
	check(ch24_bb.fall_delay == 2 and ch24_bb.vspd == 0,
		"ch24_ release edge arms Fall_delay 3 (decrements same frame; init2:72)")
	ch24_bb.tick(ch24_pl)                                 # 2 -> 1
	ch24_bb.tick(ch24_pl)                                 # 1 -> 0 -> first fall frame
	check(ch24_bb.vspd == 2 and ch24_bb.yt == 272,
		"ch24_ first fall frame: updateY seeds vspd = grav 2, no displacement yet")
	check(ch24_tw.solid[34 * ch24_W + 63] == 1,
		"ch24_ chain block SKIPS the fall-start tile clear -- hang cells STAY solid "
		+ "(GM quirk, update:36-37)")
	check(ch24_bb._falling, "ch24_ falling latch on (the Kakusu crush group)")
	for t in 42:
		ch24_bb.tick(ch24_pl)
	check(ch24_bb.vspd == 0x50 and ch24_bb.yt < 464,
		"ch24_ vspd ramps +2/f and caps at VSPD_MAX $50 (update:62-64)")
	for t in 75:
		ch24_bb.tick(ch24_pl)
	check(ch24_bb.yt == 464 and ch24_bb.vspd == 0 and not ch24_bb.chain_hang,
		"ch24_ lands on the floor row: yt 464, vspd 0, Chain_hang cleared (update:71-89)")
	check(ch24_tw.solid[58 * ch24_W + 63] == 1 and ch24_tw.solid[59 * ch24_W + 64] == 1,
		"ch24_ landing re-writes the 2x2 solid cells at the rest position")
	check(not ch24_bb._falling, "ch24_ falling latch off after landing")
	# PC body damage while falling at vspd >= $10 (update:90-98)
	var ch24_bb2 := BlockB.make()
	ch24_bb2.solid = ch24_tw.solid
	ch24_bb2.solid_w = ch24_W
	ch24_bb2.solid_h = ch24_H
	root.add_child(ch24_bb2)
	ch24_bb2.place_px(200, 80)                            # mid-air, no support
	var ch24_hp0 := 64
	Player.hp = ch24_hp0
	ch24_pl.xl = 200
	ch24_pl.yt = 92
	ch24_pl.iframes_timer = 0
	ch24_pl.stun_timer = 0
	for t in 12:
		ch24_bb2.tick(ch24_pl)
	check(Player.hp < ch24_hp0,
		"ch24_ a falling block (vspd >= $10) damages the PC body (update:90-98)")
	for t in 200:
		ch24_bb2.tick(ch24_pl)
	check(ch24_bb2.is_queued_for_deletion(),
		"ch24_ despawns below cam_yb_max()+$18 (update:104-108)")
	Player.hp = Player.HP_MAX
	ch24_pl.iframes_timer = 0
	ch24_pl.stun_timer = 0
	SaveGame.challenges = {}
	# init re-entry paths (init.gml:159-171)
	var ch24_chd := ChallengeBlockConfig.make()
	ch24_chd.world_ref = ch24_tw
	ch24_chd.tick(ch24_pl)                                # no Kakusu anywhere ->
	check(ch24_chd.done, "ch24_ init: Kakusu permanently defeated -> self-destroy (init:161-164)")
	var ch24_chc := ChallengeBlockConfig.make()
	ch24_chc.world_ref = ch24_tw
	ch24_chc.complete = true
	ch24_chc._kakusu_override = [ch24_pl]
	ch24_chc._blockb_override = []
	ch24_chc.place_px(560, 352)
	ch24_chc.tick(ch24_pl)
	check(ch24_chc.st != ChallengeBlockConfig.St.CHCK and not ch24_chc.done,
		"ch24_ init: already Complete -> straight to SPWN (reward re-applies, init:166-171)")
	ch24_chc.free()
	ch24_pl.free()

	print("== W4 ver-4: Challenge_SwitchB waterfall recede (MazIs_156/167) ==")
	# fixture: the LIQUID_03 layer exactly as both rooms author it
	var ch24_ts := _qpc_tileset()
	var ch24_scene := Node2D.new()
	var ch24_lay := TileMapLayer.new()
	ch24_lay.name = "L05_FG0303__LIQUID_03_DIR_04_SPEED_01"
	ch24_lay.tile_set = ch24_ts
	ch24_lay.z_index = 65
	for ch24_c in [22, 23, 24, 25, 32, 33, 34, 35]:
		for ch24_r in range(35, 64):
			ch24_lay.set_cell(Vector2i(ch24_c, ch24_r), 0, Vector2i(0, 0))
	ch24_scene.add_child(ch24_lay)
	var ch24_p4 := Player.new()
	ch24_p4.solid = PackedInt32Array()
	var ch24_pa := PressurePlate.make({"extras": []})
	var ch24_c4 := ChallengeSwitch.make(4)
	ch24_c4.scene_key = "PROBE_CH24V4"
	ch24_c4.spawn_i = 3
	ch24_c4._plates_override = [ch24_pa]
	ch24_c4.setup_ver4(ch24_scene)
	check(ch24_c4.water.size() == 2,
		"ch24_ two waterfall records scanned from the LIQUID_03 layer (init:155-206)")
	var ch24_w0: Dictionary = ch24_c4.water[0]
	var ch24_w1: Dictionary = ch24_c4.water[1]
	check(int(ch24_w0.xl) == 176 and int(ch24_w1.xl) == 256
		and int(ch24_w0.yt) == 280 and int(ch24_w1.yt) == 280,
		"ch24_ fall rects at XL 176 / 256, YT 280 (cols 22/32 x row 35)")
	check(int(ch24_w0.w) == 32 and int(ch24_w0.h) == 232
		and int(ch24_w1.w) == 32 and int(ch24_w1.h) == 232,
		"ch24_ each fall 32 px wide x 232 tall (4 cols x 29 rows << 3)")
	check(not ch24_lay.visible, "ch24_ the LIQUID_03 layer is removed at init (tile_layer_delete :210)")
	check(ch24_c4.z_index == 66, "ch24_ challenge draws one slot above the layer (GO_depth_init(_depth-1))")
	ch24_c4._ensure_ver4_textures()
	check(ch24_c4._lip_tex != null and ch24_c4._lip_tex.get_width() == 16
		and ch24_c4._lip_tex.get_height() == 8,
		"ch24_ lip strip = 16x8 of tile $F2 (TSRC1+2, draw:48-58)")
	check(ch24_w0.tex != null and (ch24_w0.tex as Texture2D).get_width() == 32
		and (ch24_w0.tex as Texture2D).get_height() == 240,
		"ch24_ body surface = 32 x (29+1)<<3 = 240 of tile $F8 stamps (draw:77-92)")
	# --- plate press -> ceremony + the recede starts the SAME frame ---
	GameObj.gcounter1 = 7                                 # next tick: counter 8 (&7 == 0)
	ch24_pa.pressed = true
	ch24_step.call(ch24_c4, ch24_p4)
	check(ch24_c4.st == ChallengeSwitch.St.LOCK,
		"ch24_ plate edge: complete != all_pressed -> ceremony starts (update:57-63)")
	check(int(ch24_w0.cur_w) == 30 and int(ch24_w0.cur_xl) == 177,
		"ch24_ recede runs the SAME frame (post-switch driver): -2 width, centered +1")
	ch24_step.call(ch24_c4, ch24_p4)
	check(ch24_p4.pc_lock, "ch24_ CHANGING1 locks the PC (update:86)")
	for t in 7:
		ch24_step.call(ch24_c4, ch24_p4)                             # counters 10..16
	check(int(ch24_w0.cur_w) == 28 and int(ch24_w1.cur_w) == 28,
		"ch24_ next width step exactly 8 frames later (counter1&7, update:298)")
	for t in 45:
		ch24_step.call(ch24_c4, ch24_p4)
	check(not ch24_p4.pc_lock and ch24_c4.st == ChallengeSwitch.St.DONE,
		"ch24_ ceremony: 32f + 16f then unlock; ver 4 PARKS (no COMPLETE reset, :226-242)")
	check(not SaveGame.challenge_done("PROBE_CH24V4", 3),
		"ch24_ ver 4 writes NO dm_challenges latch (commented out, update:108)")
	check(ch24_pa.complete, "ch24_ CHANGING1 pins the plates complete (update:107)")
	ch24_pa.pressed = false
	for t in 20:
		ch24_step.call(ch24_c4, ch24_p4)
	check(ch24_c4.st == ChallengeSwitch.St.DONE and not ch24_p4.pc_lock,
		"ch24_ releasing the plate after the ceremony changes nothing (parked)")
	for t in 130:
		ch24_step.call(ch24_c4, ch24_p4)
	check(int(ch24_w0.cur_w) == 2 and int(ch24_w0.cur_xl) == 191,
		"ch24_ narrow phase ends at width 2, cur_xl = 176+((32-2)>>1) = 191")
	check(int(ch24_w0.cur_yt) > 280
		and int(ch24_w0.cur_h) == 232 - (int(ch24_w0.cur_yt) - 280),
		"ch24_ sink phase: top edge sinks 1+(counter1&1) px/f, height rederived (:306-307)")
	# exact-zero deactivation (+ the parity quirk, :309)
	ch24_w1.active = true
	ch24_w1.cur_w = 2
	ch24_w0.cur_yt = 280 + 229                            # h = 3
	ch24_w0.cur_h = 3
	ch24_w1.cur_yt = 280 + 231                            # h = 1
	ch24_w1.cur_h = 1
	GameObj.gcounter1 = 1
	ch24_step.call(ch24_c4, ch24_p4)                                 # counter 2 (+1): h 2 / 0
	ch24_step.call(ch24_c4, ch24_p4)                                 # counter 3 (+2): h 0 / -2
	check(not ch24_w0.active and int(ch24_w0.cur_h) == 0,
		"ch24_ Active clears when height hits EXACTLY 0 (update:309)")
	check(not ch24_w1.active,
		"ch24_ (w1 hit 0 on the +1 frame first -- deactivated)")
	ch24_w1.active = true                                 # force the parity MISS
	ch24_w1.cur_yt = 280 + 231                            # h = 1 again
	ch24_w1.cur_h = 1
	GameObj.gcounter1 = 2                                 # next tick: counter 3 -> +2
	ch24_step.call(ch24_c4, ch24_p4)
	check(ch24_w1.active and int(ch24_w1.cur_h) == -1,
		"ch24_ a parity that skips 0 never deactivates (GM exact-equality quirk, :309)")
	GameObj.gcounter1 = ch24_gc
	# fresh re-entry: a new instance rebuilds BOTH falls at full size
	var ch24_c4b := ChallengeSwitch.make(4)
	ch24_c4b.setup_ver4(ch24_scene)
	check(ch24_c4b.water.size() == 2 and int(ch24_c4b.water[0].cur_w) == 32
		and int(ch24_c4b.water[1].cur_w) == 32,
		"ch24_ re-entry restores both falls (ver 4 is one-shot PER VISIT)")
	ch24_c4b.free()
	ch24_c4.free()
	ch24_pa.free()
	ch24_p4.free()
	ch24_scene.free()
	SaveGame.challenges = {}


## Batch 1 (deferred-restore) pins. All literals GML-derived:
##   GOB_body_collide_pc_sword.gml (react_sword mask: low=damage / >>8=clank /
##   >>24=react-no-damage / 0=inert); PC_update_SwordHB_xy.gml:3-18 (attack_bits
##   1/2/4/8); PCProj_init_vars.gml:12 + GOB_body_collide_pc_proj.gml:21 (fire =
##   BIT_FIR1 = react_proj bit 2); apply_thunder (react_thunder token); TorchA_
##   update.gml:52-64 + init1:11 (FireSound_DUR 20); rm_data_init_Town_A.gml:1214-
##   1219 (Old Kasuto NPC_7 _Spell_ID hex 80 = 128 = THUNDER).
func _b1_batch1_checks() -> void:
	var W := 40
	var H := 40
	var grid := PackedInt32Array()
	grid.resize(W * H)
	var root := get_root()
	var oldit := Player.items

	print("== B1 react_sword MASK: clank / inert / damage / boss-skip / upgrade ==")
	# a stand-stab from a Player at xl=100 (sword box (116,107,15,4), facing right)
	# onto a 16x16 body placed at (116,100). react_sword drives the verdict.
	# TektA 0xFF00: every stance CLANKS (>>8 = 0xFF), no damage; PC is shoved.
	var tek := GameObj.new(); tek.xl = 116; tek.yt = 100; tek.set_vitals(24, 2)
	tek.react_sword = 0xFF00
	var plt := _b1_stab_player(grid, W, H)
	var vt := tek.resolve_sword_hit(plt, Rect2(116, 100, 16, 16))
	check(vt == GameObj.CLANKED and tek.cur_hp == 24,
		"b1_ TektA(0xFF00) stand-stab CLANKS: no damage (r=%d hp=%d)" % [vt, tek.cur_hp])
	check(plt.control1_timer == 24, "b1_ TektA clank shoves the PC (pushback_pc_and_go, ctl=24)")
	tek.free(); plt.free()

	# WizaA 0: sword wholly inert (:1) -- no damage AND no clank (control1_timer 0)
	var wiz := GameObj.new(); wiz.xl = 116; wiz.yt = 100; wiz.set_vitals(24, 2)
	wiz.react_sword = 0
	var plw := _b1_stab_player(grid, W, H)
	var vw := wiz.resolve_sword_hit(plw, Rect2(116, 100, 16, 16))
	check(vw == 0 and wiz.cur_hp == 24 and plw.control1_timer == 0,
		"b1_ WizaA(0) sword INERT: no damage, no clank (r=%d ctl=%d)" % [vw, plw.control1_timer])
	wiz.free(); plw.free()

	# Octorok 255: full damage (unchanged from the pre-mask path)
	var oct := GameObj.new(); oct.xl = 116; oct.yt = 100; oct.set_vitals(24, 2)
	oct.react_sword = 255
	var plo := _b1_stab_player(grid, W, H)
	var vo := oct.resolve_sword_hit(plo, Rect2(116, 100, 16, 16))
	check(vo == 1 and oct.cur_hp < 24, "b1_ Octorok(255) stand-stab DAMAGES (r=%d hp=%d)" % [vo, oct.cur_hp])
	oct.free(); plo.free()

	# StalA 247 (0xF7): stand-stab damages; upstab (bit 8) not in the low byte -> whiff
	var stl := GameObj.new(); stl.xl = 116; stl.yt = 100; stl.set_vitals(24, 2)
	stl.react_sword = 247
	var pls := _b1_stab_player(grid, W, H)
	var vs := stl.resolve_sword_hit(pls, Rect2(116, 100, 16, 16))
	check(vs == 1 and stl.cur_hp < 24, "b1_ StalA(247) stand-stab DAMAGES (r=%d)" % vs)
	check((247 & 8) == 0, "b1_ StalA(247) upstab bit (8) absent from the damage byte -> whiff")
	stl.free(); pls.free()

	# boss skip: is_boss + 0xFF00 still DAMAGES (bosses keep their own weak-point logic)
	var bos := GameObj.new(); bos.xl = 116; bos.yt = 100; bos.set_vitals(24, 2)
	bos.react_sword = 0xFF00; bos.is_boss = true
	var plb := _b1_stab_player(grid, W, H)
	var vb := bos.resolve_sword_hit(plb, Rect2(116, 100, 16, 16))
	check(vb == 1 and bos.cur_hp < 24, "b1_ boss(0xFF00) SKIPS the mask -> damage on the clean hit (r=%d)" % vb)
	bos.free(); plb.free()

	# sword upgrade (items & 32768) folds the clank byte into damage (:27-30)
	Player.items = 32768
	var tk2 := GameObj.new(); tk2.xl = 116; tk2.yt = 100; tk2.set_vitals(24, 2)
	tk2.react_sword = 0xFF00
	var pl2 := _b1_stab_player(grid, W, H)
	var v2 := tk2.resolve_sword_hit(pl2, Rect2(116, 100, 16, 16))
	check(v2 == 1 and tk2.cur_hp < 24, "b1_ sword upgrade damages THROUGH the TektA clank (r=%d)" % v2)
	tk2.free(); pl2.free()
	Player.items = oldit

	print("== B1 THUNDER: react_thunder token kills sword-immune foes ==")
	# WizaA/MagnA/TektA all carry react_thun 2 (combat.json) = -$32 = 50 dmg
	var thn := GameObj.new(); thn.react_thunder = 2; thn.set_vitals(1, 0)   # WizaA hp 1
	thn.apply_thunder()
	check(thn.dstate == GameObj.DState.EXPLODE, "b1_ THUNDER token 2 (-50) kills a react_thun-2 foe (WizaA hp 1)")
	thn.free()
	var thn0 := GameObj.new(); thn0.react_thunder = 0; thn0.set_vitals(1, 0)
	thn0.apply_thunder()
	check(thn0.dstate == GameObj.DState.NORMAL and thn0.cur_hp == 1, "b1_ THUNDER no-ops on react_thun 0 (immune)")
	thn0.free()

	print("== B1 FIRE: flame damages BIT_FIR1 (react_proj bit 2), not the beam bit ==")
	# TektA react_proj 2 -> flame DAMAGES; WizaA react_proj 0xFF00 -> flame CLANKS
	# (react_proj>>8 & BIT_FIR1 = disintegrate + push, was pass-through).
	# (Drive _damage_enemies directly: get_nodes_in_group is empty under -s _init.)
	var fe := GameObj.new(); fe.set_vitals(24, 0); fe.react_proj = 2
	fe.xl = 200; fe.yt = 100                     # body_box (200,100,16,16)
	var fl := PlayerFlame.new(); fl.setup(fe.xl + 8, fe.yt + 8, 1)
	fl._damage_enemies([fe])                     # flame body_rect (202,102,12,12) overlaps
	check(fe.cur_hp < 24, "b1_ flame DAMAGES TektA (react_proj bit 2 set); hp=%d" % fe.cur_hp)
	fl.free(); fe.free()
	var fw := GameObj.new(); fw.set_vitals(24, 0); fw.react_proj = 0xFF00
	fw.xl = 300; fw.yt = 100
	var fl2 := PlayerFlame.new(); fl2.setup(fw.xl + 8, fw.yt + 8, 1)
	fl2._damage_enemies([fw])
	check(fl2._spent and fw.cur_hp == 24 and fw.hspd_pushback != 0,
		"b1_ flame CLANKS off WizaA (react_proj>>8 & 2): disintegrates, no dmg, pushes; hp=%d push=%d" % [fw.cur_hp, fw.hspd_pushback])
	fl2.free(); fw.free()

	print("== B1 TORCH: fire-crackle armed on runtime ignite, silent when pre-lit ==")
	# pre-lit torch: never arms the sound timer (TorchA_init2 sets is_lit directly)
	var trp := Torch.new(); trp.position = Vector2(420, 100); trp.pre_lit = true
	trp.solid = grid; trp.solid_w = W; root.add_child(trp)
	check(trp._fire_sound_tmr == 0, "b1_ pre-lit torch stays silent (FireSound_tmr 0)")
	trp.free()
	# runtime candle walk-by: arms FireSound_DUR (20) and requests the fire loop
	var tr := Torch.new(); tr.position = Vector2(400, 100)
	tr.solid = grid; tr.solid_w = W; root.add_child(tr)
	GameAudio._fire_req = false
	Player.items = 1                          # candle (f.items & 1)
	var trpl := Player.new(); trpl.solid = grid; trpl.solid_w = W; trpl.solid_h = H
	trpl.xl = int(tr.position.x) + 3 - (Player.WW >> 1)    # (pc.x-3) box over the torch
	trpl.yt = int(tr.position.y) + 4 - (Player.HH >> 1)
	tr.tick(trpl)
	check(tr.is_lit and tr._fire_sound_tmr == Torch.FIRE_SOUND_DUR,
		"b1_ walk-by ignite arms FireSound_tmr = 20 (got %d)" % tr._fire_sound_tmr)
	check(GameAudio._fire_req, "b1_ ignition requests the fire loop (aud_play_fire(1))")
	var t0 := tr._fire_sound_tmr
	tr.tick(trpl)
	check(tr._fire_sound_tmr == t0 - 1, "b1_ lit torch counts the crackle timer down 1/frame")
	Player.items = oldit
	tr.free(); trpl.free()

	print("== B1 FALL SOUND: _FallScene_Sound theme + file resolve (update_change_room:118-122) ==")
	# update_change_room.gml:118-122: tile_delete_all -> audio_group_stop_all ->
	# aud_play_sound(_FallScene_Sound); the port fires it at main.gd:2018 after
	# music_player.stop(). Verify the theme row + backing file both resolve.
	var af := FileAccess.open("res://data/audio_themes.json", FileAccess.READ)
	check(af != null, "b1_ audio_themes.json opens")
	if af != null:
		var at = JSON.parse_string(af.get_as_text())
		af.close()
		var row = at.get("_FallScene_Sound", {}) if at is Dictionary else {}
		var fname := str(row.get("file", ""))
		check(fname == "snd_FallScene01.wav", "b1_ _FallScene_Sound theme row -> snd_FallScene01.wav (got %s)" % fname)
		check(fname != "" and FileAccess.file_exists("res://assets/sounds/" + fname),
			"b1_ the fall-scene sound file is present in assets/sounds")

	print("== B1 THUNDER TEACH: Old Kasuto NPC_7 spawn teaches spell bit 128 ==")
	var f := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	check(f != null, "b1_ spawns.json opens")
	if f != null:
		var sp = JSON.parse_string(f.get_as_text())
		f.close()
		var ok := false
		if sp is Dictionary:
			var room = sp.get("rooms", {}).get("_TownA_6B", {})   # 0x6B = rm_num 107 = Old Kasuto
			for s in room.get("spawns", []):
				if str(s.get("obj")) == "NPC_7" and int(s.get("spell_id", 0)) == 128:
					ok = true
		check(ok, "b1_ Old Kasuto (_TownA_6B) NPC_7 spawn teaches spell_id 128 = THUNDER")
	# npc.gd:835-841 teaches spell_id generically (Player.spells_learned |= bit),
	# and main.gd:2834 wires npc.spell_id from the spawn -> bit 128 is handled.
	var learn0 := Player.spells_learned
	Player.spells_learned = 0
	Player.spells_learned |= 128                 # the npc.gd:841 op with spell_id 128
	check((Player.spells_learned & 128) != 0, "b1_ teach op sets spells_learned bit 128 (THUNDER)")
	Player.spells_learned = learn0
	Player.items = oldit


## Build a right-facing STAB_STAND player at xl=100 (sword box (116,107,15,4)).
func _b1_stab_player(grid: PackedInt32Array, w: int, h: int) -> Player:
	var p := Player.new()
	p.solid = grid; p.solid_w = w; p.solid_h = h
	p.xl = 100; p.yt = 100; p.x_scale = 1; p.ogr = 0
	p.behavior = Player.Behavior.STAB_STAND
	return p


## ---------------------------------------------------------------------------
## W8 GAMEEND (plan: notes/unported_mechanics/W8_GAMEEND_PLAN.md). Literals
## from the GML, cited per check. The cutscenes are driven off a Main stub;
## nodes sit in-tree (group scans) but the Player stays off-tree.
## Stand-in for Main around the offering NPCs (npc_merchant.gd): the room id
## NPC_D_init2 keys Merchant_NUM on, the GO grid, music hooks, the PC.
class MerchantMainStub:
	extends Node2D
	var current_room := ""
	var player: Player = null
	var world = null
	var current = null
	var cutscene_cam_x := -1.0
	var played: Array = []
	var stopped := 0
	func stop_music() -> void:
		stopped += 1
	func _play_music(theme: String) -> void:
		played.append(theme)


class GameEndMainStub:
	extends Node2D
	var player: Player = null
	var world = null
	var current = null
	var spawn_db := {}
	var game_end_state := 0
	var cutscene_active := false
	var cutscene_cam_x := -1.0
	var quest_timer_state := 1
	var spell_ready_flash := 0
	var backdrop_color := Color(0, 0, 0)
	var _hud = null
	var cam = null
	var flashes: Array = []
	var played: Array = []
	var stopped := 0
	var traveled: Array = []
	var titled := 0
	func screen_flash(frames := 32) -> void:
		flashes.append(frames)
	func stop_music() -> void:
		stopped += 1
	func _play_music(theme: String) -> void:
		played.append(theme)
	func _travel(e: Dictionary) -> bool:
		traveled.append(e)
		return true
	func goto_title() -> void:
		titled += 1
	func quest_time_text() -> String:
		return Main_quest_text(0)
	static func Main_quest_text(usec: int) -> String:
		return load("res://scripts/main.gd").quest_time_text_of(usec)


static func can_draw_flag(cs: CutsceneGameEnd1B) -> bool:
	return cs.can_draw_l_and_z


## One frame of an end scene: the game's clocks (update_game_timers.gml), Link's ordered walk
## (PC_update_1.gml:224-229), then the scene (g_Step.gml:75-90).
func _ge_step(scene: Node, pl: Player) -> void:
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
	GameObj.step_timer_b()
	if pl.pc_lock and pl.walk_to_active:
		pl.walk_pc_to_x(pl.walk_to_x, pl.walk_to_hspd_max)
	scene.tick(pl)


func _w8_gameend_checks() -> void:
	print("")
	print("== W8: GameEnd - quest-1 Triforce ceremony / 1A / 1B credits ==")
	var save_quests_backup: Dictionary = SaveGame.quests
	var clock_backup := [GameObj.gcounter1, GameObj.timer_b]
	SaveGame.quests = {}

	# --- trigger + key (GOB_update_data_defeated / get_defeated_dk.gml;
	# dk_spawn = first _PRXM row of rm_data_init_Palc_G.gml:1408)
	SaveGame.quest_num = 1
	check(CutsceneShadowBoss2.defeat_key() == "_File_Quest01_Defeated__PalcG_36_PRXM00",
		"ge_ SB2 defeat key = _File_Quest01_Defeated__PalcG_36_PRXM00 (get_defeated_dk + dk_spawn)")
	SaveGame.quest_num = 2
	check(CutsceneShadowBoss2.defeat_key() == "_File_Quest02_Defeated__PalcG_36_PRXM00",
		"q2_ SB2 defeat key embeds hex_str(f.quest_num) (get_defeated_dk.gml)")
	SaveGame.quest_num = 1

	# --- SB2 ladder (Cutscene_ShadowBoss_2_update.gml quest-1 branch) ---------
	var stub := GameEndMainStub.new()
	var pl := Player.new()
	pl.xl = 400
	pl.yt = 400
	pl.ogr = 0
	pl.pc_lock = false
	stub.player = pl
	stub.spawn_db = {"rooms": {"_PalcG_36": {"exits": [
		{"name": "_PalcG_3600", "num": 0, "type": 16, "goto": "_WestA_0000"},
		{"name": "_PalcG_3620", "num": 32, "type": 0, "goto": "_PalcG_3510"},
	]}}}
	var sb2 := CutsceneShadowBoss2.new()
	stub.add_child(sb2)
	sb2.setup(stub)
	check(sb2.sub_state == CutsceneShadowBoss2.Sub.BATTLE1,
		"ge_ SB2 fresh room arms at BATTLE1 (init sub_state ladder)")
	_ge_step(sb2, pl)
	check(sb2.sub_state == CutsceneShadowBoss2.Sub.BATTLE1 and stub.stopped == 0,
		"ge_ BATTLE1 idles until the defeated key flips (Cutscene_ShadowBoss_update_1a)")
	SaveGame.set_quest(CutsceneShadowBoss2.defeat_key())
	_ge_step(sb2, pl)
	check(sb2.sub_state == CutsceneShadowBoss2.Sub.POST_BATTLE1
		and sb2.timer == 63 and stub.stopped == 1 and stub.flashes == [47],
		"ge_ BATTLE1 fire: music stop + flash 47 + timer 63 (update.gml:26-36)")
	check(pl.spell_flash_timer == 47,
		"ge_ BATTLE1 arms SpellFlash_PC 47 (update.gml:32)")
	# flash tail -> black background at Flash_Bgr == 1 (update.gml:39-44)
	for i in 46:
		_ge_step(sb2, pl)
	check(stub.backdrop_color == Color("#010101"),
		"ge_ POST_BATTLE1 blackout at flash==1: BackgroundColor_scene = C_BLK1 (:44)")
	check(stub.cutscene_active and stub.cutscene_cam_x == 512.0,
		"ge_ ceremony asserts g.cutscene + the boss-locked view at ARENA_X 512")
	# the 63f beat outlives the 47f flash; grounded PC -> lock + freeze + 128
	for i in 17:
		_ge_step(sb2, pl)
	check(pl.pc_lock and stub.quest_timer_state == 2 and sb2.timer == 128
		and sb2.sub_state == CutsceneShadowBoss2.Sub.WALK_PC,
		"ge_ POST_BATTLE1 exit: pc_lock + QuestTimer_state 2 + timer 128 (:50-61)")
	# 128f idle wait (behavior forced IDLE, :67-71); the walk starts once the
	# beat expires (ticks 1..127 wait, tick 128 takes the first step)
	for i in 64:
		_ge_step(sb2, pl)
	check(pl.behavior == Player.Behavior.IDLE,
		"ge_ WALK_PC wait forces IDLE while the timer runs (:67-71)")
	for i in 63:
		_ge_step(sb2, pl)
	# WalkTo ARENA_X (:82-85): armed at the end of this frame, he walks from the next one on.
	# walk_pc_to_x.gml: hspd +1 (1/16 px) a frame up to 16: 136/16 = 8 px in the first 16
	# frames, then 1 px a frame. Centre 408 -> 512 = 104 px: (136 + 16 * (n - 16)) / 16 >= 104
	# at n = 112
	var walk_x0 := pl.xl
	_ge_step(sb2, pl)
	check(pl.xl == walk_x0 and pl.walk_to_active and pl.walk_to_x == 512
			and pl.walk_to_hspd_max == 16,
		"bs4_ Shadow Link's end: Link gets the walk to the middle as an order (:82-85)")
	for i in 16:
		_ge_step(sb2, pl)
	check(pl.xl == walk_x0 + 8 and pl.x_scale == 1,
		"bs4_ he speeds up: 8 px in the first 16 frames (walk_pc_to_x.gml)")
	for i in 95:
		_ge_step(sb2, pl)
	check(sb2.sub_state == CutsceneShadowBoss2.Sub.WALK_PC and pl.xl == walk_x0 + 103,
		"bs4_ one frame before the middle after 111 frames")
	_ge_step(sb2, pl)
	check(pl.xl + (Player.WW >> 1) == 512,
		"ge_ WalkTo lands the PC centre exactly at ARENA_X 512")
	check(sb2.sub_state == CutsceneShadowBoss2.Sub.REVEAL_TK
		and sb2.timer == 212 + GameObj.timer_b and not pl.walk_to_active,
		"ge_ arrival: REVEAL timer = 212 + g.timer_b (:107)")
	check(sb2.tk_cx == 512 + 24,
		"ge_ TK teleported to pc.x + 24 (:100-104)")
	check(pl.behavior == Player.Behavior.IDLE and pl.x_scale == 1,
		"ge_ arrival: PC snapped IDLE facing right (:90-92)")
	# blink window [68..129]: visibility follows counter1 & 1 (:118-131)
	sb2.timer = 131
	_ge_step(sb2, pl)   # timer 130 -> hidden (above the window)
	var vis_out := sb2.tk_visible
	_ge_step(sb2, pl)   # timer 129 -> in window, parity-gated
	var vis_a := sb2.tk_visible
	_ge_step(sb2, pl)   # timer 128
	var vis_b := sb2.tk_visible
	check((not vis_out) and vis_a != vis_b,
		"ge_ REVEAL 129..68: the keeper blinks in on alternate frames (:121)")
	sb2.timer = 51
	_ge_step(sb2, pl)
	check(sb2.tk_visible and sb2.tk_tri_overhead,
		"ge_ REVEAL <67: keeper solid, Triforce overhead (tri_can_draw 2, :123-128)")
	sb2.timer = 3
	_ge_step(sb2, pl)   # timer 2 -> the fire
	check(sb2.sub_state == CutsceneShadowBoss2.Sub.HOLD_TRIFORCE
		and sb2.tb1 == 21 and stub.flashes == [47, 64],
		"ge_ REVEAL end: flash 64 + timer_b1 = 21 + _GameClear (:138-156)")
	Player.hp = 10
	Player.mp = Player.MP_MAX
	Player.restore_timer_hp = 0
	Player.restore_timer_mp = 0
	_ge_step(sb2, pl)
	check(sb2.pc_col == 13 and sb2.tri_over_pc and not pl.visible,
		"ge_ HOLD: PC pose col 13 = behavior_HOLD_ITEM4 (PC_init.gml:60) + tri above")
	check(Player.restore_timer_hp == 255 and Player.restore_timer_mp == 0,
		"ge_ HOLD arms StatRestore hp max(255, HP_MAX); full mp stays idle (:190-199)")
	var hp0 := Player.hp
	for i in 8:
		_ge_step(sb2, pl)
	check(Player.hp == hp0,
		"ge_ the scene itself fills nothing: g_Step_A2.gml:8 update_stat_restore does")
	var ge_c0: int = GameObj.gcounter0
	for i in 8:
		GameObj.gcounter0 = i
		Player.update_stat_restore()
	GameObj.gcounter0 = ge_c0
	check(Player.hp == hp0 + 8,
		"ge_ +2 hp on odd counter0 frames (update_stat_restore.gml:17-44)")
	Player.restore_timer_hp = 0
	# the hold clock: 21 wraps of the 21-frame timer_b -> the door force
	var guard := 0
	while sb2.sub_state != CutsceneShadowBoss2.Sub.DONE and guard < 460:
		_ge_step(sb2, pl)
		guard += 1
	check(guard >= 380 and guard < 460 and stub.traveled.size() == 1,
		"ge_ HOLD lasts ~441f (timer_b1 21 x 21f wraps) then forces the door (:200-215)")
	check((int(stub.traveled[0].get("num", -1)) & 0xF0) == 0
		and str(stub.traveled[0].get("goto", "")) == "_WestA_0000",
		"ge_ the forced exit is the MID door -> _WestA_0000 (rm_data_init_Palc_G.gml:1411)")
	check(stub.game_end_state == 1 and stub.quest_timer_state == 0,
		"ge_ door force: game_end_state = 1 + QuestTimer off (:211-212)")
	check(pl.visible and pl.pc_lock,
		"ge_ PC draw restored for the travel; pc_lock persists (GM keeps the lock)")
	sb2.free()

	# --- SB2 re-entry replay (:218-238 + Cutscene_ShadowBoss_1_init.gml:22-33)
	var sb2b := CutsceneShadowBoss2.new()
	stub.add_child(sb2b)
	sb2b.setup(stub)
	check(sb2b.sub_state == CutsceneShadowBoss2.Sub.DONE,
		"ge_ re-entry with the key set spawns at DONE (ShadowBoss_1_init re-entry path)")
	# :218-225 sets sub_state alone: cutscene_timer is 0, so the walk is ordered one step later
	# (:65-85); g.cutscene, the view and the quest clock stay as they are
	stub.cutscene_active = false
	stub.cutscene_cam_x = -1.0
	stub.quest_timer_state = 1
	pl.pc_lock = false
	pl.walk_to_active = false
	pl.xl = 400
	_ge_step(sb2b, pl)
	check(sb2b.sub_state == CutsceneShadowBoss2.Sub.WALK_PC and sb2b.timer == 0
		and sb2b.arena_x == 512 and not pl.pc_lock,
		"ge_ DONE quest-1 replays the ceremony from WALK_PC at ARENA_X rm_w_ 512 (:218-225)")
	_ge_step(sb2b, pl)
	check(pl.pc_lock and pl.walk_to_active and pl.walk_to_x == 512 and not stub.cutscene_active
		and stub.cutscene_cam_x < 0.0 and stub.quest_timer_state == 1,
		"bs4_ Link walks at once, no wait, camera pin or stopped clock")
	sb2b.free()

	# --- SB2 QUEST-2 lane (#205 S1): grey hologram reveal + bottle grant ------
	SaveGame.quest_num = 2
	SaveGame.quests.erase("_Bottle01_State")
	var q5_travels := stub.traveled.size()
	pl.pc_lock = false
	pl.visible = true
	var sb2q := CutsceneShadowBoss2.new()
	stub.add_child(sb2q)
	sb2q.setup(stub)
	check(sb2q.sub_state == CutsceneShadowBoss2.Sub.BATTLE1,
		"q5_ q2 fresh room arms at BATTLE1 (the q2 defeat key is separate)")
	SaveGame.set_quest(CutsceneShadowBoss2.defeat_key())
	var q5g := 0
	while sb2q.sub_state != CutsceneShadowBoss2.Sub.FILL1 and q5g < 700:
		_ge_step(sb2q, pl)
		q5g += 1
	var q5_pc_cy := pl.yt + (Player.HH >> 1)
	check(sb2q.sub_state == CutsceneShadowBoss2.Sub.FILL1 and sb2q.timer <= 64
		and sb2q.boss_x == 512 and sb2q.boss_y == q5_pc_cy - 24
		and sb2q.boss_target_y == sb2q.boss_y - 32
		and sb2q.bottle_x == 512 and sb2q.bottle_y == q5_pc_cy - 22,
		"q5_ REVEAL q2 tail: anchors Boss(ARENA_X, pc.y-24/-56) Bottle(pc.y-22), timer 64 -> FILL1 (:158-173)")
	check(pl.xl + (Player.WW >> 1) == 512 - 16,
		"q5_ q2 walk target = ARENA_X - 16 (:74-77)")
	check(sb2q.tk_cx == 512 + 16,
		"q5_ q2 keeper mirrored across the arena centre: 512 + (512 - 496) (:94-97)")
	while sb2q.sub_state != CutsceneShadowBoss2.Sub.FILL5 and q5g < 2500:
		_ge_step(sb2q, pl)
		q5g += 1
	check(sb2q.sub_state == CutsceneShadowBoss2.Sub.FILL5
		and SaveGame.has_quest("_Bottle01_State") and sb2q.liquid_level >= 1,
		"q5_ FILL4 completion writes _Bottle01_State = 1 (:365-370) — the Ganon1 ritual key")
	check(sb2q.tk_visible,
		"q5_ the keeper stays on stage through the bottle scene (:462-483)")
	while sb2q.sub_state != CutsceneShadowBoss2.Sub.HOLD_BOTTLE and q5g < 3200:
		_ge_step(sb2q, pl)
		q5g += 1
	check(sb2q.sub_state == CutsceneShadowBoss2.Sub.HOLD_BOTTLE
		and sb2q.bottle_full and sb2q.pc_col == 12 and not pl.visible,
		"q5_ FILL7: corked bottle to Link's hands, pose col 12 = HOLD_ITEM2 (PC_init:62)")
	while sb2q.sub_state != CutsceneShadowBoss2.Sub.DONE and q5g < 3500:
		_ge_step(sb2q, pl)
		q5g += 1
	check(sb2q.sub_state == CutsceneShadowBoss2.Sub.DONE and not pl.pc_lock
		and pl.visible and stub.traveled.size() == q5_travels,
		"q5_ HOLD_BOTTLE releases the room — NO forced exit in quest 2 (:436-460; GameEnd = Ganon3's)")
	_ge_step(sb2q, pl)
	check(sb2q.tk_cx == 512 + 16 and sb2q.tk_visible,
		"q5_ DONE q2 re-seats the keeper at ARENA_X + 16 (:226-237)")
	sb2q.free()
	SaveGame.quests.erase("_Bottle01_State")

	# --- Zelda ver-2 re-talk gating (#205 S5, Zelda_update.gml:1-32) ----------
	var zq := ZeldaNPC.new()
	zq.ver = 2
	zq.setup(false, null)
	zq.place_px(pl.xl + 8, pl.yt)
	check(not zq.in_talk_range(pl),
		"q5_ Zelda v2 without a greet page is not talkable (spawn threading owns it)")
	zq.pages = {"02": "TAKE THIS"}
	var zq_view := [GmView.xl, GmView.yt]
	GmView.xl = pl.xl - 200
	GmView.yt = pl.yt - 100
	check(zq.in_talk_range(pl),
		"q5_ Zelda v2 with the page + proximity is on the talk dispatch (NPC_update_1)")
	var zr: Array = []                       # BodyHB row 20 [-12, 0, 41, 33] on row 26 [1, 0, 14, 30]
	for dx in [-28, -27, 26, 27]:
		zq.place_px(pl.xl + dx, pl.yt)
		zr.append(zq.in_talk_range(pl))
	check(zr == [false, true, true, false], "q5_ Zelda v2 talks body to body (got %s)" % [zr])
	GmView.xl = zq_view[0]
	GmView.yt = zq_view[1]
	# the 64f re-face clock (Zelda_update.gml:26-29)
	zq.place_px(pl.xl - 40, pl.yt)
	SaveGame.set_quest(ZeldaNPC.BOTTLE_QUEST)       # until then Link is held in front of her
	for i in 64:
		zq.tick(pl)
	SaveGame.quests.erase(ZeldaNPC.BOTTLE_QUEST)
	check(zq.x_scale == 1,
		"q5_ Zelda v2 re-faces the PC every 64 frames (dir_to_pc, :26-29)")
	zq.free()
	SaveGame.quest_num = 1

	# --- #206 MiniGameA gallery (live: NPC_B_update.gml:85 creates it in
	# _TownA_90; this is the --minigame debug lane, setup() = forced course) --
	MiniGameA.load_courses()
	var mgc: Dictionary = MiniGameA.courses.get("ver1", {})
	check(mgc.size() == 13 and (mgc.get("1", []) as Array).size() == 30
		and (MiniGameA.courses.get("ver2", []) as Array).size() == 32,
		"mg_ courses baked: 13 ver-1 layouts x30 + the 32-row ver-2 lob course")
	var mg_r0: Array = mgc["1"][0]
	check(mg_r0[4] is Array and mg_r0[4].size() == 3 and int(mg_r0[4][0]) == 64,
		"mg_ the default course keeps init:69's choose(DELAY_5,6,7) as a list")
	SaveGame.quests.clear()
	pl.pc_lock = false
	pl.ogr = 0
	var mg := MiniGameA.new()
	stub.add_child(mg)
	mg.setup(stub, 1, 3)             # forced course (the g.TargetGame_case lane)
	check(mg.course_case == 3 and mg.course.size() == 30
		and SaveGame.quests.is_empty(),
		"mg_ the case override skips the order peel (init:43-44)")
	var mg_played := stub.played.size()
	var mgg := 0
	while mg.sub_state != MiniGameA.Sub.PLY1 and mgg < 600:
		mg.tick(pl)
		mgg += 1
	check(mg.sub_state == MiniGameA.Sub.PLY1
		and stub.cutscene_cam_x == float(mg.stand_x)
		and stub.played.size() > mg_played and not pl.pc_lock,
		"mg_ PRE ladder: lock -> walk -> camera pin -> fanfare -> _Minigame01 loop")
	check(pl.pc_lock_bits == (16777215 ^ 48),
		"mg_ at the stand: g.pc_lock = 16777215 ^ pc_allow 48 (MiniGameA_update:32, init:34) -- stab only")
	var mg_baked: Array = mgc["1"]
	var mg_live: Array = MiniGameA._resolve_delays(mg_baked)
	var mg_drawn := mg_live.size() == mg_baked.size()
	var mg_lists := 0
	for i in mg_live.size():
		var bd = mg_baked[i][4]
		var ld = mg_live[i][4]
		if ld is Array:
			mg_drawn = false
		elif bd is Array:
			mg_lists += 1
			var hit := false
			for o in bd:
				hit = hit or int(o) == int(ld)
			mg_drawn = mg_drawn and hit
	check(mg_drawn and mg_lists > 0 and (mgc["1"][0][4] is Array),
		"mg_ init draws each choose(DELAY_...) cell once into a live copy (engine rng, init:69); the baked lists stay")
	for i in 65:                     # DUR_DELAY_FIRST 64 -> the first target
		mg.tick(pl)
	check(mg._targets.size() >= 1 and mg._targets[0].num == 1,
		"mg_ PLY1 spawns course targets on the delay clock (update:67-131)")
	var mt = mg._targets[0]
	var mx1: int = mt.xl()
	for i in 16:
		mg.tick(pl)
	check(is_instance_valid(mt) and mt.xl() - mx1 == mt._sb(mt.hspd),
		"mg_ 4.4 target motion: 16 frames = signed-hspd px (HSPD tiers)")
	while is_instance_valid(mg) and not mg.done and mgg < 15000:
		mg.tick(pl)
		mgg += 1
	check(is_instance_valid(mg) and mg.done and stub.cutscene_cam_x < 0.0,
		"mg_ all-miss run wraps: PST fanfare -> END unlock + camera release (:204-217)")
	if is_instance_valid(mg):
		mg.free()

	# --- 1A (Cutscene_GameEnd_1A_init/_update.gml; DUR1 95) -------------------
	var stub2 := GameEndMainStub.new()
	var pl2 := Player.new()
	pl2.xl = 376
	pl2.yt = 152
	pl2.spawn_xl = 376                     # the _WestA_0000 arrival
	pl2.spawn_yt = 152
	pl2.pc_lock = true
	stub2.player = pl2
	stub2.spawn_db = {"rooms": {"_WestA_00": {"exits": [
		{"name": "_WestA_0000", "num": 0, "type": 16, "goto": "_WestA_0000"},
		{"name": "_WestA_0001", "num": 1, "type": 16, "goto": "_WestA_3B00"},
	]}}}
	# interlock: no game_end_state -> self-destructs (init:1-4)
	var ge0 := CutsceneGameEnd1A.new()
	stub2.add_child(ge0)
	ge0.setup(stub2)
	check(ge0.interlock_dead,
		"ge_ 1A self-destructs while game_end_state == 0 (init:1-4 interlock)")
	stub2.game_end_state = 1
	Player.hp = 5
	Player.mp = 7
	var ge1a := CutsceneGameEnd1A.new()
	stub2.add_child(ge1a)
	ge1a.setup(stub2)
	check(Player.hp == Player.HP_MAX and Player.mp == Player.MP_MAX,
		"ge_ 1A init refills hp/mp INSTANTLY (init:22-23)")
	check(stub2.stopped >= 1,
		"ge_ 1A init stops the room music (init:16-18)")
	var zn := ZeldaNPC.new()
	zn.ver = 1
	zn.setup(false, null)
	zn.place_px(368, 128)
	stub2.add_child(zn)
	ge1a.zelda = zn
	check(zn.sub_state == ZeldaNPC.Sub.SLEP,
		"ge_ Zelda ver 1 spawns asleep (Zelda_init2.gml:26)")
	_ge_step(ge1a, pl2)   # part 0: sparks seeded at the door
	var door_cx := (47 << 3) + (Player.WW >> 1)
	check(ge1a.sparks.size() == 3 and ge1a.sparks[0].x == door_cx
		and ge1a.sparks[0].y == (23 << 3) - Player.HH - 8,
		"ge_ 1A sparks seed at (spawn_xl + ww_, spawn_yt - 8) (:20-27)")
	check(pl2.behavior == Player.Behavior.HOLD5,
		"ge_ 1A pose = behavior_HOLD_ITEM5 -> skin col 14 (PC_init.gml:64)")
	check(ge1a.timer == 95 and ge1a.part == 1,
		"ge_ 1A part ladder waits DUR1 = 95 (Cutscene_init_vars.gml)")
	for i in 95:
		_ge_step(ge1a, pl2)
	check(stub2.played == ["_WakeZelda"],
		"ge_ 1A part 1 starts _WakeZelda as the looping body (:43-53)")
	# the cues are g.counter1's (Cutscene_GameEnd_1A_update.gml:62): with 0 as the clock the
	# wait ends at 95, the sparks move at the next multiple of 8
	GameObj.gcounter1 = 0
	var c1x: int = ge1a.sparks[1].x
	var moved_at := -1
	for i in 100:
		_ge_step(ge1a, pl2)   # part-2 gate wait
		if moved_at < 0 and ge1a.sparks[1].x != c1x:
			moved_at = GameObj.gcounter1
	check(moved_at == 96, "bs4_ 1A: the sparks step on g.counter1 & 7 == 0 (got %d)" % moved_at)
	# spread: every 8 frames spark1 +1 / spark2 -1 (sign_(0) = -1) / spark0 up
	var s1x: int = ge1a.sparks[1].x
	var s2x: int = ge1a.sparks[2].x
	for i in 8:
		_ge_step(ge1a, pl2)
	check(ge1a.sparks[1].x == s1x + 1 and ge1a.sparks[2].x == s2x - 1,
		"ge_ 1A sparks drift +-1 per 8f (sign_(i&1); GM sign_(0) = -1) (:66-81)")
	var guard2 := 0
	while ge1a.part == 2 and guard2 < 6000:
		_ge_step(ge1a, pl2)
		guard2 += 1
	check(ge1a.part == 3 and absi(door_cx - ge1a.sparks[1].x) >= 76,
		"ge_ 1A part 2 ends when |pc.x - spark1.x| >= 76 (:82-86)")
	for i in 96:
		_ge_step(ge1a, pl2)   # part 3 wait 95 + fire
	check(stub2.flashes.has(96),
		"ge_ 1A part 3 flash = 96 (:93-96)")
	while ge1a.part < 5 and guard2 < 7000:
		_ge_step(ge1a, pl2)
		guard2 += 1
	for i in 96:
		_ge_step(ge1a, pl2)   # part 5 wait + wake
	check(zn.sub_state == ZeldaNPC.Sub.WAKE,
		"ge_ 1A part 5 wakes Zelda (SUB_STATE_WAKE, :117-119)")
	while ge1a.part != 0 and guard2 < 8000:
		_ge_step(ge1a, pl2)
		guard2 += 1
	check(stub2.traveled.size() == 1 and int(stub2.traveled[0].get("num", -1)) == 1
		and str(stub2.traveled[0].get("goto", "")) == "_WestA_3B00",
		"ge_ 1A part 7 forces exitNum 1 -> _WestA_3B00 (:137-148, rm_data_init_West_A.gml:39)")
	check(pl2.hold_item_timer == 0,
		"ge_ 1A door force clears HoldItem_timer (:145)")
	ge1a.free()
	zn.free()

	# --- Zelda ver-2 quest gate (Zelda_init2.gml:2-9) -------------------------
	var zv2 := ZeldaNPC.new()
	zv2.ver = 2
	zv2.setup(false, null)
	check(zv2.is_queued_for_deletion(),
		"ge_ Zelda ver 2 self-frees outside the GameEnd room in quest 1 (Zelda_init2:2-9)")
	var zv2b := ZeldaNPC.new()
	zv2b.ver = 2
	zv2b.setup(true, null)
	check(not zv2b.is_queued_for_deletion(),
		"ge_ Zelda ver 2 survives inside GameEnd1B_RM_NAME (Zelda_init2:2)")
	zv2b.free()

	# --- 1B (Cutscene_GameEnd_1B; the credits + tableau) ----------------------
	var stub3 := GameEndMainStub.new()
	var pl3 := Player.new()
	pl3.xl = 248
	pl3.yt = 440 - Player.HH
	pl3.pc_lock = false
	pl3.visible = true
	stub3.player = pl3
	var zn3 := ZeldaNPC.new()
	zn3.ver = 1
	zn3.setup(true, null)
	zn3.place_px(520, 439)
	stub3.add_child(zn3)
	var ge1b := CutsceneGameEnd1B.new()
	stub3.add_child(ge1b)
	ge1b.setup(stub3)
	ge1b.zelda = zn3
	check(stub3.game_end_state == 1,
		"ge_ 1B init forces game_end_state = 1 (init:29 - the Ganon3 receiver is order-proof)")
	check(pl3.pc_lock and not pl3.visible,
		"ge_ 1B locks + hides the PC from frame 0 (the W7 pc_lock seam closes here)")
	_ge_step(ge1b, pl3)   # INIT_1A
	check(stub3.cutscene_cam_x == 512.0,
		"ge_ 1B camera parks at rm_w_ = 512 (set_camera_xy(rm_w_ - viewW_), :34)")
	check(ge1b.curtain_clm == 32,
		"ge_ curtain spans 64 cols from CLM (rm_w_>>3)-32 = 32 (init:30-31)")
	_ge_step(ge1b, pl3)   # INIT_2A
	check(zn3.xl + (zn3.ww() >> 1) == 520 and zn3.x_scale == -1,
		"ge_ 1B Zelda placed at centre rm_w_+8 = 520 facing left (:107-111)")
	check(pl3.xl + (Player.WW >> 1) == 504,
		"ge_ 1B Link placed 16 left of Zelda (centre 504) (:113)")
	check(zn3.sub_state == ZeldaNPC.Sub.TALK1,
		"ge_ 1B Zelda stands to TALK1 (:122)")
	check(ge1b.timer == 95 and ge1b.sub_state == CutsceneGameEnd1B.Sub.DLOG_1A,
		"ge_ 1B beats wait DUR1 = 95")
	# no DialogueBox headless: DLOG advances once the (absent) box is done
	for i in 96:
		_ge_step(ge1b, pl3)
	for i in 96:
		_ge_step(ge1b, pl3)
	# CURT_1B with no authored pillars completes on the first 8f step
	var guard3 := 0
	while ge1b.sub_state != CutsceneGameEnd1B.Sub.KISS_1A and guard3 < 300:
		_ge_step(ge1b, pl3)
		guard3 += 1
	check(ge1b.sub_state == CutsceneGameEnd1B.Sub.KISS_1A,
		"ge_ curtain falls (every-8f steps, end_pad 2) then KISS (:162-173)")
	var kiss_x0 := pl3.xl
	var kiss_zx0 := zn3.xl
	for i in 96:
		_ge_step(ge1b, pl3)
	check(pl3.xl == kiss_x0 + 4 and zn3.xl == kiss_zx0 - 4
		and zn3.sub_state == ZeldaNPC.Sub.KISS,
		"ge_ KISS: both step 4px together; Zelda KISS pose (:179-188)")
	guard3 = 0
	while ge1b.sub_state != CutsceneGameEnd1B.Sub.CURT_2A and guard3 < 400:
		_ge_step(ge1b, pl3)
		guard3 += 1
	check(ge1b.the_end and stub3.played == ["_Credits"] and stub3.stopped >= 1,
		"ge_ OTHR_1B: THE END + stop music + the looping _Credits roll (:200-231)")
	guard3 = 0
	while ge1b.sub_state != CutsceneGameEnd1B.Sub.CRDT_1B and guard3 < 800:
		_ge_step(ge1b, pl3)
		guard3 += 1
	check(ge1b.sub_state == CutsceneGameEnd1B.Sub.CRDT_1B and ge1b.c_idx == 1
		and ge1b.c_hdr == 1,
		"ge_ CRDT_1A arms credit 1 with the header beat DUR3 = 7 (:301-311)")
	check(not can_draw_flag(ge1b),
		"ge_ credits stage: Link and Zelda hidden behind the curtain (:253)")
	# fade ladder: 7 -> step 1 (title PAL1)
	GameInput.pause_pressed = false
	for i in 7:
		_ge_step(ge1b, pl3)
	check(ge1b.c_step == 1 and ge1b.c_title_on == 1
		and ge1b.t_col == Color("#A80010"),
		"ge_ credit fade-in: title PAL1 face C_PNK4 #A80010 after DUR3 (:330-334)")
	for i in 8 * 3:
		_ge_step(ge1b, pl3)
	check(ge1b.c_step == 4 and ge1b.t_col == Color("#FCFCFC")
		and ge1b.c_dur == 176,
		"ge_ step 4 holds 176f (CREDITS_DUR1 = 192 - 16) at white (:343-346)")
	# skip gate: Pause at credit 1 pre-fade is IGNORED (:401-402)
	GameInput.pause_pressed = true
	_ge_step(ge1b, pl3)
	check(ge1b.sub_state == CutsceneGameEnd1B.Sub.CRDT_1B,
		"ge_ skip needs idx > 1 or step >= 9 (:402)")
	GameInput.pause_pressed = false
	# roll credit 1 out, credit 2 in, then skip
	var guard4 := 0
	while ge1b.c_idx < 2 and guard4 < 2000:
		_ge_step(ge1b, pl3)
		guard4 += 1
	GameInput.pause_pressed = true
	_ge_step(ge1b, pl3)
	GameInput.pause_pressed = false
	check(ge1b.sub_state == CutsceneGameEnd1B.Sub.TRIF_1A
		and ge1b.c_idx == CutsceneGameEnd1B.CREDITS_COUNT1 - 1
		and ge1b.timer == 32,
		"ge_ Pause skip parks on the THANKS card (idx COUNT-1) -> tableau (:404-417)")
	check(CutsceneGameEnd1B.CREDITS_COUNT1 == 24
		and CutsceneGameEnd1B.CREDITS.size() == 24,
		"ge_ CREDITS_COUNT1 = 24 authored entries (init:89-307)")
	check(str(CutsceneGameEnd1B.CREDITS[23][0]) == "THANKS A MILLION!"
		and str(CutsceneGameEnd1B.CREDITS[23][1]) == "START  - 2ND QUEST"
		and str(CutsceneGameEnd1B.CREDITS[23][2]) == "SELECT - DO NOT SAVE",
		"ge_ the last card strings verbatim (init:302-306)")
	for i in 33:
		_ge_step(ge1b, pl3)
	check(ge1b.sub_state == CutsceneGameEnd1B.Sub.RPLY_1A and ge1b.tableau,
		"ge_ TRIF_1A: the Triforce tableau after 32f (:419-427)")
	# natural end: the LAST card's step 8 pushes idx to COUNT -> same-tick park
	# (:367-370 + :408-417) — replay the machine from the last card directly
	var ge1b_n := CutsceneGameEnd1B.new()
	stub3.add_child(ge1b_n)
	ge1b_n.setup(stub3)
	ge1b_n.zelda = zn3
	ge1b_n.sub_state = CutsceneGameEnd1B.Sub.CRDT_1B
	ge1b_n.c_idx = CutsceneGameEnd1B.CREDITS_COUNT1 - 1
	ge1b_n.c_step = 7
	ge1b_n.c_dur = 1
	ge1b_n.c_names_on = 1
	ge1b_n.c_title_on = 1
	GameInput.pause_pressed = false
	_ge_step(ge1b_n, pl3)   # dur 1 -> 0: step 8 fires, idx -> COUNT, machine parks
	check(ge1b_n.sub_state == CutsceneGameEnd1B.Sub.TRIF_1A
		and ge1b_n.c_idx == CutsceneGameEnd1B.CREDITS_COUNT1 - 1,
		"ge_ natural credits end: last card step 8 -> idx COUNT -> tableau park (:367-370,:408-417)")
	ge1b_n.free()
	for i in 9:
		_ge_step(ge1b, pl3)
	GameInput.pause_pressed = true      # START (2ND QUEST is PARKED -> exits)
	_ge_step(ge1b, pl3)
	GameInput.pause_pressed = false
	check(ge1b.sub_state == CutsceneGameEnd1B.Sub.RSET_1A
		and stub3.quest_timer_state == 0,
		"ge_ RPLY exit: music stop + QuestTimer off + 95f black (:436-441)")
	for i in 96:
		_ge_step(ge1b, pl3)
	check(stub3.titled == 1,
		"ge_ RSET_1A -> goto_title_rm (:566-573)")
	check(pl3.visible and not pl3.pc_lock,
		"ge_ the PC handed back before the title reset")
	ge1b.free()
	zn3.free()

	# --- quest clock (update_QuestTimer.gml / file_save.gml:63) ---------------
	check(GameEndMainStub.Main_quest_text(3723 * 1000000) == "1:02:03",
		"ge_ quest time text H:MM:SS zero-padded (update_QuestTimer.gml:11-24)")
	check(GameEndMainStub.Main_quest_text(0) == "0:00:00",
		"ge_ quest time text zero case")

	SaveGame.quests = save_quests_backup
	GameObj.gcounter1 = clock_backup[0]
	GameObj.timer_b = clock_backup[1]
	Player.hp = Player.HP_MAX
	Player.mp = Player.MP_MAX
	pl.free()
	pl2.free()
	pl3.free()
	stub.free()
	stub2.free()
	stub3.free()


# ===== Batch-4 fold (smasher riding/shake, raft cluster, dark rooms P2) =====
# Moved verbatim from the temp tests/probe_batch4.gd (session-28 wrap).
func _grid(w: int, h: int) -> PackedInt32Array:
	var g := PackedInt32Array()
	g.resize(w * h)
	return g


func _mk_trap(g: PackedInt32Array, w: int, h: int) -> SmasherTrap:
	var t := SmasherTrap.new()
	t.solid = g
	t.solid_w = w
	t.solid_h = h
	t.ww = 32
	t.hh = 32
	t.spawn_xl = 64
	t.spawn_yt = 96
	return t


func _mk_player(g: PackedInt32Array, w: int, h: int, px: int, py: int) -> Player:
	var p := Player.new()
	p.solid = g
	p.solid_w = w
	p.solid_h = h
	p.xl = px
	p.yt = py
	p.position = Vector2(px, py)
	p.ogr = 0
	return p


func _mk_push(g: PackedInt32Array, w: int, h: int, px: int, py: int, idx: int) -> Pushable:
	var b := Pushable.make(1)
	b.solid = g
	b.solid_w = w
	b.solid_h = h
	b.scene_key = "TEST"
	b.spawn_i = idx
	b.place_px(px, py)
	b.add_to_group("pushables")
	return b


# --- 1a. smasher PC-riding ---------------------------------------------------
func _b4_smasher_riding() -> void:
	print("== B4: smasher PC-riding (SmasherTrap01_update:46 + update_go_xy_on_moving_platform) ==")
	GameObj.solid_insts.clear()
	var w := 40
	var h := 20
	var g := _grid(w, h)
	var t := _mk_trap(g, w, h)
	t.place_px(0, 0)
	t.tick(null)
	check(t.solid_type == 1 and t.solid_box == Rect2i(64, 96, 32, 32) and g[12 * w + 8] == 0,
		"b4_ the trap is a solid object, its whole body")

	# x carry: who stands on it follows an ATTACKing horizontal trap (speed_MAX 3 at full ease)
	var p := _mk_player(g, w, h, 72, 64)      # feet at 96 == trap yt, centre on deck
	p.update_cs()
	check(p.btm_inst == t, "b4_ Link stands on it")
	t.sub_state = SmasherTrap.Sub.ATTACK
	t.attack_x_direction = 1
	t.attack_x_head_x = 64 + 32
	t.attack_x_time = 60                      # progress 1 -> floor(speed) = 3 px/f
	t.tick(p)
	check(t.xl == 67 and p.xl == 75 and t.solid_box.position.x == 67,
		"b4_ riding PC carried the head's dx (+3 at full ease) -- update_go_xy:30-31")

	# a wall his side points touch on the way it goes stops the sideways part (:28)
	GameObj.solid_insts.clear()
	var g2 := _grid(w, h)
	var t2 := _mk_trap(g2, w, h)
	t2.place_px(0, 0)
	t2.tick(null)
	var p2 := _mk_player(g2, w, h, 73, 64)
	for r in range(8, 12):                    # wall column at cx 11 = px 88..95 = his right points
		g2[r * w + 11] = 1
	p2.update_cs()
	t2.sub_state = SmasherTrap.Sub.ATTACK
	t2.attack_x_direction = 1
	t2.attack_x_head_x = 64 + 32
	t2.attack_x_time = 60
	t2.tick(p2)
	check(t2.xl == 67 and p2.xl == 73,
		"b4_ carry SKIPPED into a contacted solid (update_go_xy:28 cs gate)")

	# y carry: riding PC follows a downward slam (update_go_xy:34-38 unconditional)
	GameObj.solid_insts.clear()
	var g3 := _grid(w, h)
	var t3 := _mk_trap(g3, w, h)
	t3.place_px(0, 0)
	t3.tick(null)
	var p3 := _mk_player(g3, w, h, 72, 64)
	p3.update_cs()
	t3.sub_state = SmasherTrap.Sub.ATTACK
	t3.attack_y_direction = 1
	t3.attack_y_head_y = 96 + 32
	t3.attack_y_time = 60
	t3.tick(p3)
	check(t3.yt == 99 and p3.yt == 67,
		"b4_ riding PC carried the head's dy (+3, unconditional) -- update_go_xy:34-38")

	# any tile stops the head, a one-way one too: (((96 - 16) >> 3) << 3) - 16 = 64
	GameObj.solid_insts.clear()
	var g4 := _grid(w, h)
	var t4 := _mk_trap(g4, w, h)
	t4.place_px(0, 0)
	g4[(96 >> 3) * w + 12] = 2
	t4.sub_state = SmasherTrap.Sub.ATTACK
	t4.attack_x_direction = 1
	t4.attack_x_head_x = 64 + 32
	t4.attack_x_time = 60
	t4.tick(null)
	check(t4.sub_state == SmasherTrap.Sub.DONE and t4.xl == 64, "b4_ a tile in the way: slam (update_ATTACK:30-45)")

	# :120-218 the slam takes Link along and hurts him once his far side meets a wall:
	# HP_MAX, half of it if his feet are less than 4 px under the trap's top
	for low in [true, false]:
		GameObj.solid_insts.clear()
		var g5 := _grid(w, h)
		for r in h:
			g5[r * w + 14] = 1                    # wall at x 112
		var t5 := _mk_trap(g5, w, h)
		t5.place_px(0, 0)
		var p5 := _mk_player(g5, w, h, 97, 96 if low else 67)   # his left points at 98
		t5.sub_state = SmasherTrap.Sub.ATTACK
		t5.attack_x_direction = 1
		t5.attack_x_head_x = 64 + 32
		t5.attack_x_time = 60
		Player.hp = Player.HP_MAX * 2
		t5.tick(p5)
		var lost := Player.HP_MAX * 2 - Player.hp
		if low:
			check(p5.xl == 98 and lost == Player.HP_MAX, "b4_ pinned: pushed to %d, HP_MAX lost (%d)" % [p5.xl, lost])
		else:
			check(p5.xl == 97 and lost == 0, "b4_ his side points above it: neither pushed nor hurt (%d)" % lost)
		p5.free()
		t5.free()
	Player.hp = Player.HP_MAX
	for n in [t, p, t2, p2, t3, p3, t4]:
		n.free()


# --- 1b. smasher slam screen shake -------------------------------------------
func _b4_smasher_shake() -> void:
	print("== B4: smasher slam shake (update_ATTACK:214-227 -> Surface_Step:42-73) ==")
	var w := 20
	var h := 20
	var g := _grid(w, h)
	var t := _mk_trap(g, w, h)
	t.attack_x_direction = 1
	t._slam()
	check(BossDirector.shake_timer == 0x10, "b4_ slam arms ScreenShake_timer = $10 (update_ATTACK:217)")
	check(BossDirector.shake_sx == 1 and BossDirector.shake_sy == 0,
		"b4_ x-slam sets strength_x = 1 only (update_ATTACK:220)")
	check(t.sub_state == SmasherTrap.Sub.DONE, "b4_ slam parks the trap in DONE (update_ATTACK:226)")

	BossDirector.screen_shake_enabled = true
	BossDirector.step_shake()
	check(absi(BossDirector.shake_off.x) == 1 and BossDirector.shake_off.y == 0,
		"b4_ shake frame: +-1 x offset, 0 y (Surface_Step:47 irandom(0)+1 * choose)")
	for i in 16:
		BossDirector.step_shake()
	check(BossDirector.shake_timer == 0 and BossDirector.shake_off == Vector2i.ZERO,
		"b4_ 16 shaken frames, the 17th step zeroes the offset (Surface_Step:44,69-73)")

	var ty := _mk_trap(g, w, h)
	ty.attack_y_direction = 1
	BossDirector.clear_shake()
	ty._slam()
	check(BossDirector.shake_sx == 0 and BossDirector.shake_sy == 1,
		"b4_ y-slam sets strength_y = 1 only (update_ATTACK:224)")
	BossDirector.screen_shake_enabled = false
	BossDirector.step_shake()
	check(BossDirector.shake_off == Vector2i.ZERO,
		"b4_ ScreenShake_user_pref off suppresses the slam shake (Surface_Step:42)")
	BossDirector.screen_shake_enabled = true
	BossDirector.clear_shake()


# --- 2a. raft WaterUndulate + sea-sway ---------------------------------------
## scene_enter_add_tiles.gml:305-323 / :716-778 / :868-890, update_tile_anims.gml:87-187
func _moving_scenery() -> void:
	var gc := GameObj.gcounter1
	# MazIs_171 "FG0203, LIQUID_01 DIR_01 SPEED_04": right, 1 px every 4th step, 7 back on the 8th
	var sea := SceneLoader.build_scene("MazIs_171", "_MazIs_AB")
	var tw: TileWorld = sea.get_node("TileWorld")
	check(tw.liquids.size() == 1 and tw.liquids[0].slice(1) == [3, 1, 0, 0],
		"lq_ one moving liquid, mask bit1st(4) - 1, to the right")
	var tml: TileMapLayer = tw.liquids[0][0]
	check(tml.position == Vector2(0, 1), "lq_ LIQUID_01 lies 1 px lower")
	check(tml.get_cell_source_id(Vector2i(0, 60)) >= 0 and tml.get_cell_source_id(Vector2i(-1, 60)) >= 0
		and tml.get_cell_source_id(Vector2i(128, 60)) < 0, "lq_ a column more where it comes from")
	var xs: Array = []
	for i in range(1, 33):
		GameObj.gcounter1 = i
		tw.tick_anims()
		if i % 4 == 0:
			xs.append(int(tml.position.x))
	check(xs == [1, 2, 3, 4, 5, 6, 7, 0] and tml.position.y == 1, "lq_ it goes 8 px and starts over (got %s)" % [xs])
	check(tw.chain.size() == 96 and tw.chain.has(Vector2i(16, 35)) and tw.chain.has(Vector2i(111, 35)),
		"lq_ the room's chain cells")
	sea.free()
	# EastA_020 "FG0203, LIQUID_03 DIR_04 SPEED_01": falls, each tile mirrored at random
	var fall := SceneLoader.build_scene("EastA_020")
	tw = fall.get_node("TileWorld")
	tml = tw.liquids[0][0]
	var alts := {}
	for cell in tml.get_used_cells():
		alts[tml.get_cell_alternative_tile(cell)] = true
	check(tw.liquids[0].slice(1) == [0, 4, 0, 0] and alts.size() == 4 and tml.position == Vector2.ZERO,
		"lq_ a waterfall: down every step, mirrored four ways (got %s)" % [alts.keys()])
	for i in 7:
		tw.tick_anims()
	check(tml.position == Vector2(0, 7), "lq_ 7 px down")
	tw.tick_anims()
	check(tml.position == Vector2.ZERO, "lq_ and back up")
	fall.free()
	# pictures of an animated tileset: 8 steps each
	GameObj.gcounter1 = 8
	var anim := TileWorld.new()
	anim.scene_anims = ["ts_Animation0301"]
	anim.tick_anims()
	check(TileDB._live["ts_Animation0301"][1] == 1
		and TileDB.LIVE["ts_Animation0301"][1] == "ts_Animation030102", "lq_ second picture at 8")
	GameObj.gcounter1 = 24
	anim.tick_anims()
	check(TileDB._live["ts_Animation0301"][1] == 0, "lq_ the first again at 24")
	anim.free()
	# Error's joke: odd rooms mirrored, in palaces the first 6 columns of a sheet mixed up
	SecretJokes.text_on = true
	var plain := 0
	var mixed := 0
	for room in [["PalcA_001", "_PalcA_1"], ["PalcA_002", "_PalcA_2"]]:
		var sc := SceneLoader.build_scene(room[0], room[1])
		var turned := 0
		for n in sc.get_children():
			if n is TileMapLayer:
				for cell in n.get_used_cells():
					turned += int(n.get_cell_alternative_tile(cell) != 0)
		if room[1] == "_PalcA_1":
			mixed = turned
		else:
			plain = turned
		sc.free()
	check(mixed > 100 and plain < mixed, "lq_ the joke mirrors odd rooms (%d, even room %d)" % [mixed, plain])
	var land := TileMapLayer.new()
	TileDB.build()
	land.tile_set = TileDB.ow_set
	var sid: int = TileDB.resolve("ts_Overworld_1", true)[0]
	for x in range(-20, 21):
		land.set_cell(Vector2i(x, 0), sid, Vector2i(0, 2))       # tile 32
		land.set_cell(Vector2i(x, 1), sid, Vector2i(0, 0))
	SecretJokes.mirror_map(land, Vector2i.ZERO)
	var far := land.get_cell_alternative_tile(Vector2i(17, 0)) + land.get_cell_alternative_tile(Vector2i(-17, 0))
	var near := 0
	var other := 0
	for x in range(-16, 17):
		near += int(land.get_cell_alternative_tile(Vector2i(x, 0)) != 0)
		other += land.get_cell_alternative_tile(Vector2i(x, 1))
	check(near > 5 and far == 0 and other == 0, "lq_ and some tiles of the map in view (%d)" % near)
	land.free()
	SecretJokes.text_on = false
	GameObj.gcounter1 = gc


func _niao(kind: int, ver: int, rc: int, data := [], room: Node2D = null, town := "",
		sky := Color("#3CBCFC")) -> Scenery:
	return Scenery.make({"init": kind, "ver": ver, "rc": rc, "pal": -1, "data": data},
		room if room != null else self_room, town, sky)


var self_room := Node2D.new()


## The sky and wall decoration of a room (NIAO_Room_Start.gml and the scripts it runs).
## Where pictures sit: update_draw_xy.gml, GameObjectB_init.gml:5-8 and the NPC udp scripts.
func _drawn_places() -> void:
	var offs: Array = []
	for o in ["Bot_A", "GeruA", "Kakusu001", "BubbA", "Ra__A", "Ganon2", "PushA"]:
		var g := GameObj.new()
		GameObj.gm_slot_register(g, o)
		offs.append(g.draw_y)
		g.free()
	check(offs == [1, 1, 1, 0, 0, 0, 0], "dr_ enemies are drawn 1 px down, some kinds and things are not (got %s)" % [offs])
	var c1 := GameObj.gcounter1
	var folk := {}
	for q in [["NPC_9", "Ache", 4], ["NPC_9", "Bot", 5], ["NPC_7", "Adam", 1], ["NPC_7", "Zant", 1],
			["NPC_3", "Moa", 1], ["NPC_3", "Girubokku", 3], ["NPC_4", "Jill", 1], ["NPC_1", "Octorok", 1],
			["NPC_8", "", 1], ["NPC_4", "Girubokku", 1]]:
		folk[q[0] + q[1]] = NPC.make(q[0], "TownA_000", 0, "", q[1], q[2])
	# [counter1, who, frame 0 / 1 / 2 (cast or ball), y, mirrored, upside down], all facing right
	for q in [[0, "NPC_9Ache", 0, 1, false, true], [8, "NPC_9Ache", 0, 1, false, true],
			[128, "NPC_9Bot", 1, 1, false, false], [132, "NPC_9Bot", 0, 1, false, false],
			[0, "NPC_9Bot", 2, 1, false, false], [8, "NPC_9Bot", 0, 1, false, false],
			[0, "NPC_7Adam", 1, 1, false, false], [16, "NPC_7Adam", 0, 1, false, false],
			[0, "NPC_7Zant", 1, 0, true, false], [24, "NPC_7Zant", 0, -3, true, false],
			[0, "NPC_3Moa", 0, 1, false, true], [16, "NPC_3Moa", 0, 1, false, false],
			[0, "NPC_3Girubokku", 0, -5, false, false], [0, "NPC_4Jill", 0, 1, false, false],
			[0, "NPC_1Octorok", 1, 1, false, false], [16, "NPC_1Octorok", 0, 1, false, false],
			[4, "NPC_8", 0, 0, false, false]]:
		var n: NPC = folk[q[1]]
		GameObj.gcounter1 = q[0]
		n.facing = 1
		var p := n._pose()
		check(p[0] != null and p[0] == [n._tex_a, n._tex_b, n._bot_ball][q[2]] and p.slice(1) == q.slice(3),
			"dr_ %s at count %d (got %s)" % [q[1], q[0], p])
	folk.NPC_7Zant.cast_timer = 5
	check(folk.NPC_7Zant._pose()[0].resource_path.ends_with("spr_Fairy_Monster_2b_0.png")
		and folk.NPC_7Zant._wings.size() == 2, "dr_ Zant casts in his own pose, with wings")
	folk.NPC_4Jill.door_counter = 31
	var opening: bool = folk.NPC_4Jill._pose()[0] == folk.NPC_4Jill._tex_b
	folk.NPC_4Jill.door_counter = 32
	check(opening and folk.NPC_4Jill._pose()[0] == folk.NPC_4Jill._tex_a, "dr_ she opens the door with her other frame")
	GameObj.gcounter1 = c1
	# Bulblin's flyers: 64 px over the ground, 16 a frame (NPC_init2.gml:165-172, 293-296)
	var gnd := PackedInt32Array()
	gnd.resize(64 * 32)
	for x in 64:
		gnd[27 * 64 + x] = 1
	var fly: NPC = folk.NPC_3Girubokku
	for n in [fly, folk.NPC_4Girubokku]:
		n.solid = gnd
		n.solid_w = 64
		n.solid_h = 32
	fly.setup_cross(3, 1)
	fly.place_px(96, 184)
	check(fly.yt == 216 - 64 and fly.cross_spd == 16, "dr_ a Girubokku flies past (got %d, %d)" % [fly.yt, fly.cross_spd])
	# TownA_074: the ferryman's portrait 48 px right, 28 up on the 8 px grid (NPC_draw.gml:51-57)
	var bagu := NPC.make("NPC_9", "TownA_074", 0, "09_00_", "Jack", 1)
	bagu.place_px(48, 184)
	bagu.hang_portrait(null)
	check(bagu.position + bagu.get_child(bagu.get_child_count() - 1).position == Vector2(104, 172),
		"dr_ the portrait on Bagu's wall")
	bagu.free()
	for n in folk.values():
		n.free()


func _placed_scenery() -> void:
	var view := [GmView.rm_w, GmView.rm_h, GmView._view_data, GmView.xl, GmView.yt]
	GmView.room_start(768, 256, 1)
	GmView.set_camera_xy(0, -22)
	var sky := _niao(Scenery.CLOUD, 1, 0)
	check(sky.cloud_spots() == [[true, 0, 0], [true, 64, 48], [false, 96, 80], [true, 224, 64],
		[false, 320, 32], [true, 448, 96]], "sky_ the six clouds of a screen (got %s)" % [sky.cloud_spots()])
	for i in 12:
		sky.tick()
	check(sky.move.map(func(m): return m[0]) == [-4, 61, 92, 218, 317, 442],
		"sky_ in 12 steps they go 4, 3, 4, 6, 3 and 6 px left (got %s)" % [sky.move])
	for i in 1012:
		sky.tick()
	check(sky.move[3][0] == 224 and sky.move[1][0] == 64 - 256,
		"sky_ 512 px on they start over (got %s)" % [sky.move])
	check(sky.gm_depth == 280 and sky.permut == 0, "sky_ behind everything, white by day")
	sky.free()
	check(Scenery.brightness(Color("#3CBCFC")) == 165 and Scenery.brightness(Color("#183C5C")) == 54,
		"sky_ get_color_brightness: 60, 188, 252 -> 165; 24, 60, 92 -> 54")
	sky = _niao(Scenery.CLOUD, 1, 0, [], null, "", Color("#183C5C"))
	check(sky.permut == 5, "sky_ dark clouds before a dark sky (under 64)")
	sky.free()
	# two pages high, 4 rows (32 px) lower: the odd page 256 px to the left; one page further
	GmView.room_start(768, 512, 1)
	GmView.set_camera_xy(0, 232)
	sky = _niao(Scenery.CLOUD, 1, 1024)
	check(sky.cloud_spots() == [[true, 256, 288], [true, 320, 336], [false, 352, 368],
		[false, 64, 320], [true, 192, 384]], "sky_ the second page (got %s)" % [sky.cloud_spots()])
	sky.free()
	sky = _niao(Scenery.CLOUD, 2, 0)
	check(sky.cloud_spots().size() == 6 and sky.cloud_spots()[1] == [true, 64, 304],
		"sky_ ver 2 stacks its rows up from the lowest page (got %s)" % [sky.cloud_spots()])
	GmView.set_camera_xy(0, 8)
	check([true, 256, 120] in sky.cloud_spots() and [true, 64, 32] in sky.cloud_spots(),
		"sky_ 136 px apart, every other row shifted (got %s)" % [sky.cloud_spots()])
	sky.free()
	# the storm: three layers of cover, the front one fastest
	GmView.room_start(768, 256, 1)
	var storm := _niao(Scenery.COVER, 1, 0, [5])
	check(storm.move == [[-32, -32, -13, 24, 0], [-27, -27, 1, 16, 0], [-22, -22, 12, 8, 0]]
		and storm.permut == 5 and storm.gm_depth == 280, "sky_ cover from above (got %s)" % [storm.move])
	storm.tick()
	storm.tick()
	check(storm.move.map(func(m): return m[1]) == [-35, -29, -23], "sky_ 3, 2 and 1 px in two steps")
	for i in 41:
		storm.tick()
	check(storm.move[0][1] == -32, "sky_ after 64 px the front layer starts over (got %s)" % [storm.move])
	storm.free()
	storm = _niao(Scenery.COVER, 2, 512, [-1, -275, 3])
	check(storm.move.map(func(m): return [m[2], m[3]]) == [[255, 32], [241, 24], [230, 16]]
		and storm.at.y == 3 and storm.gm_depth == -275 and storm.permut == 0,
		"sky_ cover from below (got %s)" % [storm.move])
	storm.free()
	var img := Scenery._cover.get_image()
	var ts: Image = (load("res://assets/tilesets/ts_Natural_1a_WRB.png") as Texture2D).get_image()
	ts.convert(Image.FORMAT_RGBA8)
	check(img.get_size() == Vector2i(64, 32) and img.get_region(Rect2i(8, 0, 8, 8)).get_data()
		== ts.get_region(Rect2i(14 * 8, 12 * 8, 8, 8)).get_data()
		and img.get_region(Rect2i(0, 24, 8, 8)).get_data()
		== ts.get_region(Rect2i(6 * 8, 14 * 8, 8, 8)).get_data(), "sky_ its picture is made of tiles")
	# colour order 5 = B R W G; the room's own palette stays as it was for whoever comes next
	var dark := SceneLoader.build_scene("EastA_102", "_EastA_75")
	var dark_c := func(m: ShaderMaterial) -> Array:
		return Array(m.get_shader_parameter("c_to")).slice(0, 4).map(func(q): return (q as Color).to_html(false))
	var bgr4: ShaderMaterial = dark.get_meta("bgr4_material")
	var dark_was: Array = dark_c.call(bgr4)
	var dark_1 := _niao(Scenery.CLOUD, 1, 0, [], dark, "", Color("#24188C"))
	var dark_2 := _niao(Scenery.COVER, 1, 0, [5], dark, "", Color("#24188C"))
	var dark_got := [dark_was, dark_c.call(dark_1.material), dark_c.call(dark_2.material), dark_c.call(bgr4)]
	check(dark_got == [["747474", "3e3e3e", "010101", "010101"], ["010101", "3e3e3e", "747474", "010101"],
		["010101", "3e3e3e", "747474", "010101"], ["747474", "3e3e3e", "010101", "010101"]],
		"sky_ clouds under a dark sky (got %s)" % [dark_got])
	dark_1.free()
	dark_2.free()
	dark.free()
	# what the rooms set out
	var rooms: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/niao.json"))
	var known: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json")).rooms
	var n := {}
	for r in rooms:
		if not known.has(r) and r != "_Title_00":
			check(false, "sky_ no such room " + r)
		for row in rooms[r]:
			var s := Scenery.make(row, self_room, "", Color.BLACK)
			if s != null:
				n[s.kind] = int(n.get(s.kind, 0)) + 1
				s.free()
	check(n == {Scenery.CLOUD: 236, Scenery.COVER: 12, Scenery.FOUNTAIN: 5, Scenery.FIRE: 1,
		Scenery.PICTURES: 9}, "sky_ all rows made (got %s)" % [n])
	var town := SceneLoader.build_scene("TownA_005", "_TownA_7")
	GmView.room_start(1024, 256, 1)
	var water := Scenery.make(rooms["_TownA_7"].filter(
		func(e): return int(e.init) == Scenery.FOUNTAIN)[0], town, "_Saria", Color.BLACK)
	check(water.at == Vector2i(680, 168) and water.gm_depth == 163 and water.visible
		and water.material == town.get_meta("bgr3_material"),
		"sky_ Saria's fountain behind its basin (tile 243, BG03) (got %s, %d)" % [water.at, water.gm_depth])
	water.free()
	var dry := _niao(Scenery.FOUNTAIN, 1, 5461, [], town, "_Nabooru")
	check(not dry.visible, "sky_ no water in Nabooru before the fairies are freed")
	dry.free()
	town.free()
	var wall := Scenery.make(rooms["_MazIs_84"].filter(
		func(e): return int(e.init) == Scenery.PICTURES)[0], self_room, "", Color.BLACK)
	check(wall.pictures == [Vector2i(696, 451)] and wall.gm_depth == 159 and wall.quest == "",
		"sky_ a carved skull (got %s)" % [wall.pictures])
	wall.free()
	wall = Scenery.make(rooms["_TownA_18"].filter(
		func(e): return int(e.init) == Scenery.PICTURES)[0], self_room, "", Color.BLACK)
	check(wall.pictures == [Vector2i(256, 184)] and wall.quest == "_Ruto_Quest_Complete",
		"sky_ the trophy on Ruto's shelf once it is back (got %s)" % [wall.pictures])
	wall.free()
	var sky_of: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/scene_backdrop.json"))
	check(sky_of["PalcH_000"] == "#0070EC" and sky_of["WestA_030"] == "#3CBCFC"
		and sky_of["_WestA_1E"] == "#5C94FC", "sky_ the colour of the sky, by room where a map is shared")
	self_room.free()
	GmView.room_start(view[0], view[1], view[2])
	GmView.set_camera_xy(view[3], view[4])


func _b4_raft_undulate() -> void:
	print("== B4: raft WaterUndulate (PlatformRaft_init_2:65-72, update:57-97), moving liquids ==")
	_moving_scenery()
	_placed_scenery()
	_drawn_places()
	check(PlatformRaft.WU_DUR1 == 48 and PlatformRaft.WU_DUR2 == 20 and PlatformRaft.WU_DUR3 == 12,
		"b4_ WaterUndulate_DUR1/2/3 = 48/20/12 (PlatformRaft_init_2:65-67)")

	var w := 100
	var h := 30
	var g := _grid(w, h)
	var scene := Node2D.new()
	scene.name = "Scene"
	var water := TileMapLayer.new()
	scene.add_child(water)
	var tw := TileWorld.new()
	tw.name = "TileWorld"
	scene.add_child(tw)
	SceneLoader._add_liquid(tw.liquids, water, "FG0403, LIQUID_01 DIR_01 SPEED_01", w, h)
	var r := PlatformRaft.make({})
	r.solid = g
	r.solid_w = w
	r.solid_h = h
	scene.add_child(r)
	r.place_px(696, 188)
	check(r.yt == 188 and r.solid_type == 2, "b4_ the deck lies at the authored $BC = 188")
	check(r.hspd == 12, "b4_ hspd set at creation: hspd1 $0C * dir (init_2:49-50,63-64)")
	check(r.wu_yoff == 2 and r.wu_dir == -1 and r.wu_timer == 48,
		"b4_ undulate boots yoff +2 / dir -1 / timer DUR1 (init_2:68-72)")

	var p := _mk_player(g, w, h, 10, 10)
	for i in 8:
		r.tick(p)
	check(int(water.position.y) == 1,
		"b4_ LIQUID_01 layer starts +1 y (scene_enter_add_tiles:748-757,876-881)")

	for i in 40:                                # ticks 9..48
		r.tick(p)
	check(r.wu_yoff == 1 and r.wu_dir == -1 and r.wu_timer == 20 and r.yt == 187,
		"b4_ 48th frame bobs the deck 1px up: yoff 1, dwell -> DUR2 20 (update:60-81)")
	check(int(water.position.y) == 0,
		"b4_ the water layer bobs WITH the deck (tile_layer_shift(liquid,0,dir) — update:63)")
	check(r.solid_box == Rect2i(r.xl, 187, 64, 8) and g[(184 >> 3) * w + (r.xl >> 3)] == 0,
		"b4_ the solid deck goes with the swell")

	for i in 52:                                # ticks 49..100: 20 + 12 + 20
		r.tick(p)
	check(r.wu_yoff == -2 and r.wu_dir == 1 and r.wu_timer == 48 and r.yt == 184,
		"b4_ full half-period 48+20+12+20: yoff -2, dir flips, dwell DUR1 (update:65-80)")
	check(int(water.position.y) == -3,
		"b4_ water layer followed the whole 4px rise (1 - 4)")
	scene.free()
	# the dock (PlatformRaft_init_2:41-64, update:14-55): it waits for Link to step on its middle
	GameObj.solid_insts.clear()
	var rd := PlatformRaft.make({"path": "_Dock", "dir": 1})
	rd.solid = g
	rd.solid_w = w
	rd.solid_h = h
	rd.place_px(400, 188)
	p.entry_side = 2                              # in from the left, against its way
	p.xl = 400
	p.yt = 188 - Player.HH
	rd.tick(p)
	p.update_cs()
	check(rd.dock_state == PlatformRaft.Dock.DOCKED0 and p.btm_inst == rd, "b4_ raft: docked, Link on its end")
	rd.tick(p)
	check(rd.dock_state == PlatformRaft.Dock.DOCKED0 and rd.xl == 400, "b4_ raft: 24 px off its middle it stays (16)")
	p.xl = 416
	rd.tick(p)
	check(rd.dock_state == PlatformRaft.Dock.FREE0, "b4_ raft: within 16 px of its middle it leaves")
	for i in 60:                                  # 60 x 0.75 = 45; one swell step on the 48th frame
		p.update_cs()
		rd.tick(p)
	check(rd.xl == 445 and p.xl == 416 + 45 and rd.yt == 187 and p.yt == 187 - Player.HH,
		"b4_ raft: 0.75 px/f, Link goes along, up and down too (%d, %d, %d)" % [rd.xl, p.xl, rd.yt])
	rd.free()
	p.free()


# --- 2b. raft-relative spawner offsets ---------------------------------------
func _b4_raft_spawner_offsets() -> void:
	print("== B4: raft-relative Bago/Moby spawns (Spawner_Bago_update:34-44, Spawner_Moby_update:21-33) ==")
	# Bago same-dir teleport: set_xy(raft.x + 128 * -facing_dir) -> top-left -8
	check(Spawner.bago_raft_x(500, 1) == 500 - 128 - 8,
		"b4_ Bago chase spawn = raft centre - 128 (facing == raft dir) — Bago_update:38")
	check(Spawner.bago_raft_x(500, -1) == 500 + 128 - 8,
		"b4_ Bago chase spawn mirrors with facing -1 (+128)")
	# Moby: +-80 relative, always along the raft's travel direction
	check(Spawner.moby_raft_diff(1, 1) == 80 and Spawner.moby_raft_diff(-1, 1) == 80,
		"b4_ Moby DIFF = +80 when the raft travels right (both facings) — Moby_update:23-31")
	check(Spawner.moby_raft_diff(-1, -1) == -80 and Spawner.moby_raft_diff(1, -1) == -80,
		"b4_ Moby DIFF = -80 when the raft travels left (both facings)")
	# the shared crossing gate (raft moving + view strictly inside the room)
	check(Spawner.raft_crossing_active(12, 1, 960),
		"b4_ crossing gate open mid-scroll (hspd != 0, 0 < viewXL, viewXR < rm_w)")
	check(not Spawner.raft_crossing_active(0, 1, 960),
		"b4_ crossing gate shut when the raft has no direction (PlatformRaft.hspd == 0)")
	check(not Spawner.raft_crossing_active(12, 0, 960) \
			and not Spawner.raft_crossing_active(12, 480, 960),
		"b4_ crossing gate shut when the view is pinned to a room edge")


# --- 2c. raft item gate + obtainability --------------------------------------
func _b4_raft_item() -> void:
	print("== B4: ITM_RAFT gate + quest-1 obtainability (PlatformRaft_init_2:1) ==")
	check(PlatformRaft.ITM_RAFT == 4, "b4_ ITM_RAFT = 4 (f.items bit 2 — PlatformRaft_init_2:1)")
	var fi := FileAccess.open("res://data/items.json", FileAccess.READ)
	var items = JSON.parse_string(fi.get_as_text()) if fi != null else null
	var raft_item: Dictionary = items.get("ItmA2", {}) if items is Dictionary else {}
	check(int(raft_item.get("bit", 0)) == 4 and str(raft_item.get("type", "")) == "_RAFT",
		"b4_ items.json ItmA2 = the RAFT, bit 4")
	var fs := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	var sp = JSON.parse_string(fs.get_as_text()) if fs != null else null
	var found := false
	var raft_rooms := []
	if sp is Dictionary:
		for src in ["tiles", "rooms"]:
			for rm in sp.get(src, {}):
				for row in sp[src][rm].get("spawns", []):
					if str(row.get("obj", "")) == "ItmA2":
						found = found or rm == "PalcC_017"
					if str(row.get("obj", "")) == "PlatformRaft" and not raft_rooms.has(rm):
						raft_rooms.append(rm)
	check(found, "b4_ the raft item is OBTAINABLE in quest 1: ItmA2 PRIO row in PalcC_017")
	raft_rooms.sort()
	check(raft_rooms == ["EastA_100", "EastA_101", "EastA_102", "EastA_103"],
		"b4_ 4 PlatformRaft rows: the EastA_100..103 ferry chain (data_Platform)")


# --- 3. dark rooms Phase 2: light-gated HIDDEN tile layers --------------------
func _b4_hidden_tiles() -> void:
	print("== B4: light-gated tiles (scene_enter_add_tiles:425-435, tile_visibility.gml, update_rm_brightness:30-32) ==")
	# tile_visibility verbatim: lit (>=1) hides bit2; dark (0) hides bit1
	check(TileWorld.tile_visibility(1, 0) == false and TileWorld.tile_visibility(1, 1) == true \
			and TileWorld.tile_visibility(1, 2) == true,
		"b4_ hide 01: invisible in the dark, visible at ANY brightness >= 1")
	check(TileWorld.tile_visibility(2, 0) == true and TileWorld.tile_visibility(2, 1) == false,
		"b4_ hide 02: the inverse — visible dark, hidden lit")
	check(TileWorld.tile_visibility(3, 0) == false and TileWorld.tile_visibility(3, 1) == false,
		"b4_ hide 03: always hidden")
	check(TileWorld.tile_visibility(16, 0) == true and TileWorld.tile_visibility(16, 1) == true,
		"b4_ hide $10 (the MazIs_159 'HIDDEN01_01' typo): never hidden")
	# str_hex nibble fold incl. the invalid-char-0 quirk (str_hex.gml:26-31)
	check(SceneLoader.str_hex2("01") == 1 and SceneLoader.str_hex2("1_") == 16,
		"b4_ layer-name hide parse: '01' -> 1; '1_' -> $10 (invalid char folds 0)")

	# apply flow on a synthetic scene (tile_hidden_update_2a equivalent)
	var scene := Node2D.new()
	var la := TileMapLayer.new()
	la.set_meta("hide_val", 1)
	var lb := TileMapLayer.new()
	lb.set_meta("hide_val", 16)
	var lc := TileMapLayer.new()
	scene.add_child(la)
	scene.add_child(lb)
	scene.add_child(lc)
	var tw := TileWorld.new()
	scene.add_child(tw)
	tw.apply_hidden_tiles(0)
	check(not la.visible and lb.visible and lc.visible,
		"b4_ dark room: HIDDEN_01 layers vanish; the $10 typo layer and plain layers stay")
	tw.apply_hidden_tiles(1)
	check(la.visible, "b4_ one light level (candle OR a lit torch) reveals the HIDDEN_01 layers")
	scene.free()

	# data flow: the authored HIDDEN layers land as hide_val metas on real scenes
	TileDB.build()
	var pa := SceneLoader.build_scene("PalcA_005")
	var n_hidden := 0
	if pa != null:
		for c in pa.get_children():
			if c is TileMapLayer and c.has_meta("hide_val") and int(c.get_meta("hide_val")) == 1:
				n_hidden += 1
	check(n_hidden > 0, "b4_ PalcA_005 (a DARK room) builds with hide_val-1 layers (the soak room)")
	if pa != null:
		pa.free()
	var mz := SceneLoader.build_scene("MazIs_159")
	var quirk := false
	if mz != null:
		for c in mz.get_children():
			if c is TileMapLayer and c.has_meta("hide_val") and int(c.get_meta("hide_val")) == 16:
				quirk = true
		mz.free()
	check(quirk, "b4_ MazIs_159's 'HIDDEN01_01' layer parses to $10 (GM parity: never hidden)")
	var fd := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	var dk = JSON.parse_string(fd.get_as_text()) if fd != null else null
	check(dk is Dictionary and dk.rooms["_PalcA_5"].tile == "PalcA_005" and dk.rooms["_PalcA_5"].has("dark"),
		"b4_ PalcA_005's room is dark — the gate is live there")


## R-F P-bag take sequence (Item_update.gml:30-46, Item_update_1.gml:178-186,
## update_GameObjectMgr.gml:20-27, GameObjectB_step.gml:19-29/92-100,
## state_DROP_step.gml:1-19) + per-version item palettes.
## Take frame F: timer = XP_RISE_DURATION (32, g_Create.gml:1925) + 2 = 34,
## state_DROP; the bag is still drawn (Item_udp ran before the test). Each
## later frame the pump decrements timer FIRST, then state_DROP_step:
##   F+1  timer 33: can_draw_self = 0; 33 > 32 -> no number, no rise
##   F+2..F+33  timer 32..1: number drawn, y -= g.counter1 & 1
##   F+34 timer 0: f.xpPending += xp, state 0.
## ver 4 xp = dl_XP[XPd2 = 23] = 200 (GameObjectData_Create.gml:655, init_data
## _xp.gml). Rise over F+2..F+33 with counter1 = 2..33: 16 odd values -> 16 px.
func _pbag_rise_pins(pc: Player) -> void:
	print("== R-F: P-bag take -> 34-frame rise -> XP (state_DROP) ==")
	var bag := ItemPickup.make("ItmF0", 4)
	bag.place_px(160, 184)
	pc.xl = 136                                    # crouch-stab reach, as the key
	pc.x_scale = 1
	pc.behavior = Player.Behavior.STAB_CROUCH
	var xp0 := Player.xp_pending
	GameObj.gcounter1 = 0
	bag.tick(pc)                                   # frame F: the take
	check(bag.rising and not bag.collected and bag.drop_timer == 34 and Player.xp_pending == xp0,
		"pb_ take frame: state_DROP, timer 34, no XP yet (Item_update_1.gml:185-186)")
	check(bag._can_draw_self, "pb_ take frame: bag still drawn (Item_udp before the test)")
	var y0 := int(bag.position.y)
	pc.behavior = Player.Behavior.IDLE
	GameObj.gcounter1 = 1
	bag.tick(pc)                                   # F+1
	check(not bag._can_draw_self and not bag._xp_can_draw and bag.drop_timer == 33
		and int(bag.position.y) == y0,
		"pb_ F+1: bag hidden, timer 33 > 32 -> no number, no rise (state_DROP_step.gml:3-6)")
	var drew_all := true
	for f in range(2, 34):                         # F+2 .. F+33
		GameObj.gcounter1 = f
		bag.tick(pc)
		if not bag._xp_can_draw:
			drew_all = false
	check(drew_all and Player.xp_pending == xp0 and not bag.collected,
		"pb_ F+2..F+33: number drawn every frame, XP still unpaid (32 rise frames)")
	check(y0 - int(bag.position.y) == 16,
		"pb_ rise = count of odd counter1 in 2..33 = 16 px (y -= counter1 & 1) (got %d)"
		% (y0 - int(bag.position.y)))
	GameObj.gcounter1 = 34
	bag.tick(pc)                                   # F+34
	check(Player.xp_pending - xp0 == 200 and bag.collected,
		"pb_ F+34: xpPending += 200 (ver 4 = dl_XP[23]), state 0 (state_DROP_step.gml:12-18)")
	Player.xp_pending = xp0
	if is_instance_valid(bag):
		bag.free()
	# GameObjectData_Create.gml:69-71 PIa ORG / PIb RED / PIc BLU; ItmF0 all
	# vers PIa (:652-661); ItmE0 01/04 PIb, 02/03 PIc (:641-644); ItmD0 PIa (:637)
	var mats_ok := true
	for pair in [["ItmF0", 1, "ORG"], ["ItmF0", 4, "ORG"], ["ItmE0", 1, "RED"],
			["ItmE0", 2, "BLU"], ["ItmE0", 3, "BLU"], ["ItmE0", 4, "RED"], ["ItmD0", 1, "ORG"]]:
		var it := ItemPickup.make(str(pair[0]), int(pair[1]))
		if it.material != Palette.mob_material(str(pair[2]), GameObj.dungeon_scene):
			mats_ok = false
			print("    palette mismatch %s ver %d (want %s)" % [pair[0], pair[1], pair[2]])
		it.free()
	check(mats_ok, "pb_ item palettes by OBJ+VER: PBag ORG, jar 1/4 RED, jar 2/3 BLU, key ORG")


## R-F Spawner_PoisonBubble (SpPoA) placement + cadence, from
## Spawner_PoisonBubble_update.gml / _init2.gml / init_RisingBubble.gml.
func _bubble_spawner_pins(pc: Player) -> void:
	print("== R-F: SpPoA poison-bubble placement / cadence ==")
	# :12-14 _XL = round8(viewXL + irandom(viewW) + 96 * sign(pc.x_change));
	# round8.gml = ((v>>3)<<3) + ((v&4)<<1):
	#   (0 + 100 + 0)    = 100 -> 96 + (4<<1)  = 104
	#   (272 + 3 + 96)   = 371 -> 368 + 0      = 368  (371 & 4 = 0)
	#   (272 + 3 - 96)   = 179 -> 176 + 0      = 176  (179 & 4 = 0)
	#   (8 + 4 + 0)      = 12  -> 8 + 8        = 16
	check(Spawner.bubble_spawn_xl(0, 100, 0) == 104 and Spawner.bubble_spawn_xl(272, 3, 5) == 368
		and Spawner.bubble_spawn_xl(272, 3, -2) == 176 and Spawner.bubble_spawn_xl(8, 4, 0) == 16,
		"sb_ bubble x = round8(viewXL + irandom(viewW) + 96*sign(x_change)): 104/368/176/16")
	# :15 + :20-35: origin y = viewYB - hh_ (8) -> yt = viewYB - 16 (origin y 8);
	# GmView.room_start(512, 256) + snap: yt as the view sets it, yb = yt + 270
	GmView.room_start(512, 256, 1)
	GmView.snap(256, 128)
	check(Spawner.bubble_spawn_yt(false) == GmView.yt + 270 - 16 and Spawner.bubble_spawn_yt(true) == GmView.yt,
		"sb_ bubble yt = viewYB - 16 (bottom); top variant viewYT + hh_ - 8 = viewYT")
	# :35-46 SpawnDir_OPTIONS: 4 -> bottom; 8 -> top; 12 -> choose
	check(not Spawner.bubble_from_top(4, 1) and Spawner.bubble_from_top(8, 0)
		and Spawner.bubble_from_top(12, 1) and not Spawner.bubble_from_top(12, 0),
		"sb_ SpawnDir_OPTIONS 4 bottom / 8 top / 12 choose")
	# cadence :2-6: counter (own, from 0) +1 then `counter & 31` -> fires on
	# tick 32 only within 1..32; no proximity gate; avail_uidx_goc(32) gate.
	var host := Node2D.new()
	root.add_child(host)
	var sp := Spawner.new()
	sp.kind = "bubble"
	sp.position = Vector2(-4000, -4000)            # far from the PC: GM has no activation gate
	host.add_child(sp)
	var fired_at := []
	for t in range(1, 33):
		var before := host.get_child_count()
		sp.tick(pc)
		if host.get_child_count() > before:
			fired_at.append(t)
	check(Projectile.pool_free(null) and fired_at == [32],
		"sb_ bubble cadence: own counter & 31 -> first bubble on tick 32, none before (got %s)" % [fired_at])
	var bub: Projectile = null
	for c in host.get_children():
		if c is Projectile:
			bub = c
	check(bub != null, "sb_ the tick-32 bubble is a Projectile child of the host")
	if bub != null:
		check(bub.yt == GmView.yb() - 16 and (bub.xl & 7) == 0 and bub.vspd == 228 and bub.hspd == 4,
			"sb_ emitted bubble: yt viewYB-16, x on the 8-grid, vspd 228 / hspd 4 (init_RisingBubble.gml:4-7)")
	host.free()
	# Spawner_Bullet_update.gml:22-29: left shot hspd = speed ^ 255 (one's
	# complement): 6 ^ 255 = 249, 19 ^ 255 = 236; right shot = speed.
	check(Spawner.bullet_hspd(6, 1) == 6 and Spawner.bullet_hspd(6, -1) == 249
		and Spawner.bullet_hspd(19, -1) == 236,
		"sb_ bullet turret hspd: right = speed, left = speed ^ 255 (6->249, 19->236)")
	# Spawner_Bullet_init2.gml:1-2 projectile 233 = Bullet1 ver 1; fires on
	# !(g.counter1 & 31) with the turret wholly on camera (ocs == 0).
	# Turret ver 2 (facing -1) at xl 200, PC at xl 120 (left, 80 <= 224 away):
	# goDist1 = (120 + (255 - 200) + 0) & 255 = 175 -> &128 -> 175 ^ 255 = 80;
	# (80 + 235 + (-1 >= -1)) & 255 = 60; 60 >> 4 = 3 -> speeds [15, 17]:
	# hspd = 15 ^ 255 = 240, vspd 17.
	GmView.room_start(512, 256, 1)
	GmView.snap(128, 128)
	var bh := Node2D.new()
	root.add_child(bh)
	var bt := Spawner.new()
	bt.kind = "bullet"
	bt.facing_dir = -1
	bt.position = Vector2(200, 120)
	bh.add_child(bt)
	var bpc := Player.new()
	bpc.xl = 120
	bpc.yt = 112
	GameObj.gcounter1 = 31
	bt.tick(bpc)
	var none_early := bh.get_child_count() == 1
	GameObj.gcounter1 = 32
	bt.tick(bpc)
	var shot: Projectile = null
	for c in bh.get_children():
		if c is Projectile:
			shot = c
	check(none_early and shot != null and shot.kind == "bullet1" and shot.hspd == 240
		and shot.vspd == 17 and shot.xl == 204 and shot.yt == 125,
		"sb_ turret fires Bullet1 on counter1&31==0: hspd 240, vspd 17 at (xl+4, yt+5)")
	bh.free()
	bpc.free()
	GmView.room_start(256, 256, 1)


## == R2 town pins == (L3.1). The residue-R2 town behaviors (Talo BOOK hand-off,
## NPC_2 Ache/Bot gag, tablet spell-name clue) shipped functionally verified but
## never got real pins (their throwaway harness was deleted). Literals derived
## from the GML and cited inline; driven against npc.gd's real API
## (_catch_item/_give_item/_caught_*/_talo_state/_npc2_gag/_tablet_clue_text).
func _r2_town_pins() -> void:
	var tp := Player.new()
	tp.xl = 200
	tp.yt = 100

	print("== R2 TOWN: Talo BOOK catch -> give -> state-2 (NPC_catch_item / NPC_update_3) ==")
	# NPC_init2:153-165 — a Talo (NPC_9 v$C) with _Talo_State armed absorbs the
	# co-located Item on its first parented tick; caught-something -> _talo_state 1
	# ("take this item", page B), nothing-to-catch -> 2 ("nothing left", page C).
	# The give (NPC_update_3) re-spawns the item carrying its ORIGINAL room/spawn
	# id so pickup marks the AUTHORED row consumed (item_pickup.gd) — the GM ceremony.
	var had_talo_quest := SaveGame.has_quest("_Talo_State")
	SaveGame.set_quest("_Talo_State")               # Anju arms it (NPC_9 v$B, npc.gd:1184)
	var host := Node2D.new()
	root.add_child(host)
	var talo := NPC.make("NPC_9", "TALOROOM", 5, "09_0C_", "", 12)
	host.add_child(talo)
	# co-located BOOK item (ItmAA, bit 1024) on its OWN authored row (spawn_i 9)
	var book := ItemPickup.make("ItmAA")
	book.scene_key = "TALOROOM"
	book.spawn_i = 9
	book.add_to_group("enemies")
	host.add_child(book)
	talo.tick(tp)                                   # first parented tick -> _catch_item
	check(talo._caught_obj == "ItmAA" and talo._caught_scene == "TALOROOM" and talo._caught_i == 9,
		"r2_ Talo catches the co-located BOOK, remembers its row (NPC_catch_item.gml)")
	check(talo._talo_state == 1, "r2_ caught-something -> _Talo_State 1 (NPC_init2:153-165)")
	var live_items := 0
	for c in host.get_children():
		if c is ItemPickup and is_instance_valid(c) and not c.is_queued_for_deletion():
			live_items += 1
	check(live_items == 0, "r2_ the caught BOOK vanished into the NPC (state=0)")
	# give: the box-close hand-off re-spawns the BOOK carrying the ORIGINAL row id
	talo._give_item(tp)
	var given: ItemPickup = null
	for c in host.get_children():
		if c is ItemPickup and is_instance_valid(c) and not c.is_queued_for_deletion():
			given = c
	check(given != null and given.obj_name == "ItmAA" and given.scene_key == "TALOROOM"
		and given.spawn_i == 9 and given.dropped,
		"r2_ give re-spawns the BOOK with the original consumed-row id, dropped (NPC_update_3)")
	check(talo._caught_obj == "", "r2_ Item_SPAWN_DATAKEY cleared -> a re-talk can't dup")
	# NPC_9_update.gml:7 NPC_update_3(global.pc.x, global.pc.y): PC origin of
	# the 16x32 placement sprite 533 (origin 8,16; PC_init.gml:12) = (200+8,
	# 100+16) = (208, 116) is GameObject_create's _XL/_YT (GameObject_create
	# .gml:44-46 -> xl = 208). ItmAA is IS_HOLD_ITEM, so set_xy(id, xl, yt)
	# (NPC_update_3.gml:9-12) moves its origin there: sprite 529 origin (4,8)
	# (GameObjectData_Create.gml:548) -> xl = 208 - 4 = 204, yt = 116 - 8 = 108.
	# vspd = 1 (NPC_update_3.gml:17).
	var gdf_v := -1
	if given != null:
		for c in given.get_children():
			if c is DropFall:
				gdf_v = (c as DropFall).vspd
	check(given != null and given.position == Vector2(204, 108) and gdf_v == 1,
		"r2_ hand-off: hold item re-centred on pc.x/pc.y -> (204,108), vspd 1 (got %s / %d)"
		% [given.position if given != null else Vector2(-1, -1), gdf_v])
	# NPC_catch_item.gml:5-17: only the FIRST Item is examined -- a state-0
	# first Item breaks the scan even with a live Item behind it.
	var host3 := Node2D.new()
	root.add_child(host3)
	var talo3 := NPC.make("NPC_9", "TALOROOM3", 5, "09_0C_", "", 12)
	host3.add_child(talo3)
	var dead_first := ItemPickup.make("ItmAA")
	dead_first.collected = true                     # GM state 0, instance not yet destroyed
	host3.add_child(dead_first)
	var live_second := ItemPickup.make("ItmC1")
	host3.add_child(live_second)
	talo3.tick(tp)
	check(talo3._caught_obj == "" and not live_second.is_queued_for_deletion(),
		"r2_ catch scan stops at a dead first Item (NPC_catch_item.gml:7-10 break)")
	host3.free()
	# state 2: a Talo with nothing to catch (item already consumed) derives state 2
	var host2 := Node2D.new()
	root.add_child(host2)
	var talo2 := NPC.make("NPC_9", "TALOROOM2", 5, "09_0C_", "", 12)
	host2.add_child(talo2)
	talo2.tick(tp)
	check(talo2._caught_obj == "" and talo2._talo_state == 2,
		"r2_ nothing to catch -> _Talo_State 2 (page C 'nothing left')")
	talo2._give_item(tp)                            # empty-handed: must be a no-op
	var none_spawned := true
	for c in host2.get_children():
		if c is ItemPickup:
			none_spawned = false
	check(none_spawned, "r2_ a state-2 Talo gives nothing")
	if not had_talo_quest:
		SaveGame.quests.erase("_Talo_State")
	host.free()
	host2.free()

	print("== R2 TOWN: NPC_2 Ache/Bot gag (update_Dialogue.gml SUB_STATE_CLOS1 :695-741) ==")
	# Normal mode: town in {_Saria,_Darunia} AND dl_RandomOG[2] < 103. Object =
	# Ache01 (40) by default, Bot_A (52) when !(dl_RandomOG[3] & 1). Spawn at the
	# NPC's (xl,yt), ver 1, palette PI_MOB_BLU, capped at instance_number < 6.
	#   Ache: facing = NPC facing; behavior 3; hspd = vspd = 0; IDLE_Y = ((yt>>8)<<8)+64.
	#   Bot:  facing = -sign_(rand()&1); vspd = INIT_VEL_DEF 229 (init_vars_Bot.gml:13);
	#         hspd = (hspd_jump 16 * facing) & 255; hp = 0.
	var gg := PackedInt32Array()
	gg.resize(40 * 40)
	# force dl_RandomOG so the roll is deterministic (byte(2) threshold, byte(3) parity)
	_gag_force_rand(50, 1)                           # byte2 50 (<103), byte3 odd -> Ache
	var hg := GagHostStub.new()
	hg.grid = gg
	hg.gw = 40
	hg.gh = 40
	root.add_child(hg)
	var n1 := _gag_npc("SARIA_RM", 512, 300)         # yt 300 -> IDLE_Y ((300>>8)<<8)+64 = 320
	hg.add_child(n1)
	var fired1: bool = n1._npc2_gag(tp)
	var ache: EnemyAmbush = null
	for c in hg.get_children():
		if c is EnemyAmbush and (c as EnemyAmbush).kind == EnemyAmbush.Kind.ACHE:
			ache = c
	check(fired1 and ache != null, "r2_ Saria + RandomOG[2] 50<103 + odd RandomOG[3] -> an Ache spawns")
	check(ache != null and ache.idle_y == ((300 >> 8) << 8) + 64,
		"r2_ Ache IDLE_Y = ((yt>>8)<<8)+64 = 320 (update_Dialogue.gml:727)")
	check(ache != null and ache.behavior == 3 and ache.hspd == 0 and ache.vspd == 0
		and ache.facing == 1, "r2_ Ache: behavior 3, hspd=vspd=0, keeps the NPC facing")
	check(ache != null and ache.pal_override == "BLU", "r2_ Ache palette PI_MOB_BLU")
	# Bot arm: byte(3) even -> Bot_A
	_gag_force_rand(50, 2)                           # byte3 even -> Bot
	var n2 := _gag_npc("SARIA_RM", 400, 260)
	hg.add_child(n2)
	var fired2: bool = n2._npc2_gag(tp)
	var bot: EnemyBot = null
	for c in hg.get_children():
		if c is EnemyBot and not (c as EnemyBot).is_myu:
			bot = c
	check(fired2 and bot != null, "r2_ even RandomOG[3] -> a Bot spawns instead")
	check(bot != null and bot.vspd == 229, "r2_ Bot vspd = INIT_VEL_DEF 229 (init_vars_Bot.gml:13)")
	check(bot != null and bot.cur_hp == 0, "r2_ Bot hp 0 (dies to any hit)")
	check(bot != null and (bot.walk_dir == 1 or bot.walk_dir == -1)
		and bot.hspd == ((16 * bot.walk_dir) & 255),
		"r2_ Bot hspd = (hspd_jump 16 * facing) & 255")
	check(bot != null and bot.pal_override == "BLU", "r2_ Bot palette PI_MOB_BLU")
	# threshold gate: byte(2) >= 103 -> no gag
	_gag_force_rand(200, 1)
	var n3 := _gag_npc("SARIA_RM", 300, 260)
	hg.add_child(n3)
	check(not n3._npc2_gag(tp), "r2_ RandomOG[2] 200 >= 103: the gag does NOT fire")
	# town gate: not Saria/Darunia -> no gag
	_gag_force_rand(50, 1)
	var n4 := _gag_npc("RAURU_RM", 300, 260)
	hg.current_town = "_Rauru"
	hg.add_child(n4)
	check(not n4._npc2_gag(tp), "r2_ non-Saria/Darunia town: the gag does NOT fire")
	# cap: 6 live monsters of the picked object -> no gag (instance_number < 6)
	var hcap := GagHostStub.new()
	hcap.grid = gg
	hcap.gw = 40
	hcap.gh = 40
	root.add_child(hcap)
	for i in 6:
		var b := EnemyBot.new()
		b.set_version(1)
		hcap.add_child(b)
	_gag_force_rand(50, 2)                           # want Bot; 6 already live
	var n5 := _gag_npc("SARIA_RM", 300, 260)
	hcap.add_child(n5)
	check(not n5._npc2_gag(tp), "r2_ 6 live monsters -> capped (instance_number < 6)")
	GmRandom.reset()                                # leave a clean register
	hg.free()
	hcap.free()

	print("== R2 TOWN: tablet spell-name clue ('<'-joined names) ==")
	# generate_spell_sequences.gml:72-82 page B: each bit -> string_letters(dm_Spell
	# [hex(bit)+"_Name"]) (underscore stripped) joined by CHAR_END_LINE1 ('<').
	# Names g_Create.gml:1850-1867: 1 _PROTECT, 2 _JUMP, 4 _HEAL, 8 _FAIRY, 16 _FIRE,
	# 32 _REFLECT, 64 _ENIGMA, 128 _THUNDER, 256 _SUMMON. seq [1,8,2,16] -> the clue:
	var tab := NPC.make("NPC_C", "TABLETROOM", 0, "0C_00_", "", 1)
	tab.seq_bits = [1, 8, 2, 16]
	check(tab._tablet_clue_text() == "PROTECT<FAIRY<JUMP<FIRE",
		"r2_ tablet clue = spell names '<'-joined (generate_spell_sequences:72-82 + g_Create:1850-1867)")
	# fallback name = STR_THUNDER (val(..., '_THUNDER')): a bit with no _Name reads THUNDER
	tab.seq_bits = [1, 512]
	check(tab._tablet_clue_text() == "PROTECT<THUNDER",
		"r2_ an unmapped spell bit falls back to THUNDER (generate_spell_sequences:76 val default)")
	tab.free()
	tp.free()


## Force the dl_RandomOG register so the gag roll is deterministic: byte(2) = the
## <103 threshold source, byte(3) = the Ache/Bot parity source. Reassigns the whole
## PackedByteArray (CoW-safe) rather than a bare element write.
func _gag_force_rand(b2: int, b3: int) -> void:
	GmRandom.reset()
	GmRandom.seed_now()
	var regs := GmRandom._b
	regs[2] = b2
	regs[3] = b3
	GmRandom._b = regs


## A spawner-fed NPC_2 crosser at (xl,yt) whose scene_key maps to a forced town.
func _gag_npc(scene: String, xl: int, yt: int) -> NPC:
	var n := NPC.make("NPC_2", scene, 0, "", "", 1)
	n.facing = 1
	n.xl = xl
	n.yt = yt
	return n


## == L3.2: Eyenocc cross-save sequence persistence ==. GM writes the packed
## sequence_num to f.dm_quests[dk_spawn + "_Sequence_Num"] on every sword advance
## (Eyenocc_update.gml:26-29) and reads it back at spawn (Eyenocc_init2.gml:34).
## The port persists it through SaveGame.eyenocc (a valued quest key), seeds the
## in-session static cache from it at make(), and writes both on an advance.
func _l3_eyenocc_pins() -> void:
	print("== L3.2: EYENOCC cross-save persistence (f.dm_quests[dk+_Sequence_Num]) ==")
	# key round-trip: the valued quest key stores/returns the packed sequence_num
	SaveGame.eyenocc = {}
	SaveGame.set_eyenocc_seq("PalcQ_0", 3, 0x21)
	check(SaveGame.get_eyenocc_seq("PalcQ_0", 3) == 0x21,
		"l3_ eyenocc quest-key round-trips the packed sequence_num (0x21)")
	check(SaveGame.get_eyenocc_seq("PalcQ_0", 9) == 0,
		"l3_ an unset eyenocc key defaults to 0 (a fresh eye)")
	# disk round-trip: save serializes the map, load rehydrates it (int-ified)
	var sv_dir := SaveGame.dir
	var sv_slot := SaveGame.current_slot
	SaveGame.dir = "user://probe_slots/__l3eye_"    # sandbox: never touches a real slot
	SaveGame.current_slot = 1
	SaveGame.eyenocc = {}
	SaveGame.set_eyenocc_seq("EYEROOM", 2, 0x31)
	SaveGame.save("EYEROOM")
	SaveGame.eyenocc = {}                           # wipe in-memory (simulate a fresh boot)
	check(SaveGame.get_eyenocc_seq("EYEROOM", 2) == 0, "l3_ eyenocc cleared before load")
	SaveGame.load_save()
	check(SaveGame.get_eyenocc_seq("EYEROOM", 2) == 0x31,
		"l3_ eyenocc sequence survives a save/load cycle (0x31)")
	if FileAccess.file_exists(SaveGame.slot_path(1)):
		DirAccess.remove_absolute(SaveGame.slot_path(1))
	SaveGame.dir = sv_dir
	SaveGame.current_slot = sv_slot

	# resume-at-sequence: a placed eye whose SaveGame progress is mid-sequence
	# resumes at that packed sequence_num (Eyenocc_init2:34 -> make() seed ->
	# place_px). 3-sequence data so hi-nibble 2 is a live (non-final) sequence.
	SaveGame.eyenocc = {}
	SaveGame.set_eyenocc_seq("EYERESUME", 0, 0x21)   # sequence 2, sub-step 1
	var geye := PackedInt32Array()
	geye.resize(40 * 40)
	var eye := Eyenocc.make({"sequence": "086B_1852_2040_"}, "EYERESUME", 0)
	eye.solid = geye
	eye.solid_w = 40
	eye.solid_h = 40
	eye.place_px(64, 64)
	check(eye.sequence_num == 0x21,
		"l3_ the eye resumes at the persisted sequence_num (0x21, mid-sequence)")
	check(eye.eye_state == Eyenocc.Eye.OPEN_HALF,
		"l3_ a mid-sequence resume is not the closed/dormant end state")
	eye.free()

	# write-through: a real sword advance in IDLE writes the new sequence_num
	# through to SaveGame (Eyenocc_update.gml:26-29), so it would persist.
	SaveGame.eyenocc = {}
	var g2 := PackedInt32Array()
	g2.resize(40 * 40)
	var eye2 := Eyenocc.make({"sequence": "086B_1852_2040_"}, "EYEWRITE", 4)
	eye2.solid = g2
	eye2.solid_w = 40
	eye2.solid_h = 40
	eye2.place_px(200, 100)
	var pe := Player.new()
	pe.solid = g2
	pe.solid_w = 40
	pe.solid_h = 40
	pe.xl = 200
	pe.yt = 100
	pe.x_scale = 1
	pe.ogr = 0
	pe.behavior = Player.Behavior.STAB_STAND
	# place the eye rect over the live sword box so the stab lands in IDLE
	var sb := pe.sword_box()
	eye2.xl = int(sb.position.x) - 4
	eye2.yt = int(sb.position.y) - 6
	eye2.tick(pe)
	check(eye2.sequence_num == 0x11,
		"l3_ a sword stab advances the eye to sequence 1 sub-step 1 (0x11)")
	check(SaveGame.get_eyenocc_seq("EYEWRITE", 4) == 0x11,
		"l3_ the advance writes through to SaveGame (Eyenocc_update.gml:26-29)")
	eye2.free()
	pe.free()
	SaveGame.eyenocc = {}


# ===== L2 extraction-rider lock-pins (leader-applied from the L2 report) =====
# Guards the tile-ownership + ev() fixes against extractor regressions.
func _l2_extraction_pins() -> void:
	print("== L2: extraction-rider lock-pins ==")
	var _f := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	var _sdb: Dictionary = JSON.parse_string(_f.get_as_text())
	var _mf := FileAccess.open("res://data/music.json", FileAccess.READ)
	var _mdb: Dictionary = JSON.parse_string(_mf.get_as_text())
	check(str(_sdb["tiles"]["WestA_000"]["room"]) == "_WestA_00",
		"l2_ WestA_000 owner = area-match _WestA_00 not _MazIs_C0 borrower (West_A:23 vs MazIs_A:422)")
	check([_mdb["rooms"]["_WestA_00"], _mdb["rooms"]["_MazIs_C0"]] == ["_Overworld_Standard", "_Basement"],
		"l2_ one tile file, two rooms: _WestA_00 (West_A:23) and _MazIs_C0 (MazIs_A:422) keep their own theme")
	var _gL := ""
	var _gR := ""
	var _x0 := -1
	var _sx0 := -1
	for e in _sdb["rooms"]["_WestA_3B"]["exits"]:
		match int(e["num"]):
			0:
				_x0 = int(e["x"])
				_sx0 = int(e["spawn_x"])
			32:
				_gL = str(e.get("goto", ""))
			16:
				_gR = str(e.get("goto", ""))
	check(_x0 == 62 and _sx0 == 63,
		"l2_ _WestA_3B00 x/spawn_x = clm3-1/clm3 = 62/63 (West_A:1211 sprite_get_width(spr_Placement_16x32)=16, rm_w=1024)")
	check(_gL == "_WestA_0010" and _gR == "_WestA_0020",
		"l2_ _WestA_3B L/R gotos = North Palace _WestA_0010/_WestA_0020 (West_A:1216-1217, _val=string_copy=00)")


# ===== L4.1 authored NPC spawn palettes (2026-07-11) =====
# GM ladder inside GameObject_create.gml: :39 GameObject_create_3a -> :128
# scr_init2 -> :136 explicit arg. create_3a:11-15 applies the spawn row's
# authored _pal_idx (rm_data_init "_PI.." via data_spawn.gml:24-35 +
# data_spawn_3a.gml:30-33) and EXITS; :16-19 else the data_go_prop2 object
# default (data_go_prop2.gml:73-76). The sprite name never picks a palette
# (NPC_get_init_sprite reads only _Sprite_Datakey) — the CHAR_PAL letter
# guess/hash is retired for the GM table.
func _l4_npc_palette_pins() -> void:
	print("== L4.1: authored NPC spawn palettes ==")
	# authored mob class rides the spawn (create_3a:11-15 exits before default)
	var l4a := NPC.make("NPC_1", "PROBE_L4", 0, "01_02_", "Joey", 1, "RED")
	check(l4a._mob_idx == "RED" and l4a.scene_pal == "",
		"l4_ authored _PIRED wins over the NPC_1 default (GameObject_create_3a:11-15; TownA_000 row)")
	# no-pal rows land the data_go_prop2 object default, never a letter guess
	var l4b := NPC.make("NPC_7", "PROBE_L4", 0, "07_00_", "Adam", 1)
	check(l4b._mob_idx == "ORG",
		"l4_ no-pal wizard = object default PIa ORG (GameObjectData_Create:717)")
	var l4c := NPC.make("NPC_4", "PROBE_L4", 0, "04_04_", "Zoey", 3)
	check(l4c._mob_idx == "BLU",
		"l4_ no-pal NPC_4 v3 saver = default PIc BLU (GameObjectData_Create:704)")
	# C1.1: Bill's row authors "_Palette"+PAL_NPC_BLU1 (East_A:569), a SHADE swap
	# over the PIc BLU class (GameObjectData_Create:735) -> the variant material
	# wins (material set directly, no _mob_idx). The class stays BLU underneath.
	var l4d := NPC.make("NPC_9", "PROBE_L4", 0, "09_0A_", "Bill", 10)
	check(l4d.material == Palette.npc_variant_material("BLU1") and l4d._mob_idx == "",
		"l4_ NPC_9 v0A Bill: authored _Palette BLU1 shade over PIc BLU (East_A:569)")
	# C1.1: NPC_6 init2 forces the PAL_NPC_PUR4 shade (NPC_init2:218) AFTER
	# create_3a — wins over any authored pal and over the PUR class default.
	var l4e := NPC.make("NPC_6", "PROBE_L4", 0, "06_00_", "Finn", 1, "RED")
	check(l4e.material == Palette.npc_variant_material("PUR4") and l4e._mob_idx == "",
		"l4_ NPC_6 master forced PAL_NPC_PUR4 over an authored pal (NPC_init2:218 after create_3a)")
	var l4f := NPC.make("NPC_6", "PROBE_L4", 0, "06_01_", "Tony", 2)
	check(l4f.material == Palette.npc_variant_material("PUR4") and l4f._mob_idx == "",
		"l4_ NPC_6 v2 upthrust master PAL_NPC_PUR4 (NPC_init2:218)")
	# scene-class authored pal (the town signs): no mob swap; the room-material
	# threading is main.gd's (NPC_draw.gml:39-41 draws the sign with palidx)
	var l4g := NPC.make("NPC_0", "PROBE_L4", 0, "00_03_", "", 2, "BGR3")
	check(l4g.scene_pal == "BGR3" and l4g._mob_idx == "",
		"l4_ authored _PIBGR3 sign -> scene-material path, mob swap skipped (NPC_draw:39-41)")
	# data pins: the extractor carried the sign rows' scene-class _PI through
	var l4_sj: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/spawns.json"))
	var l4_pal_of := func(scene: String, obj: String, v: int) -> String:
		for s in l4_sj.get("tiles", {}).get(scene, {}).get("spawns", []):
			if str(s.get("obj", "")) == obj and int(s.get("ver", 1)) == v:
				return str(s.get("pal", ""))
		return "<row missing>"
	check(l4_pal_of.call("TownA_007", "NPC_0", 2) == "BGR3",
		"l4_ TownA_007 sign authors _PIBGR3 (rm_data_init_Town_A Sign_PI row)")
	check(l4_pal_of.call("TownA_000", "NPC_0", 2) == "BGR4",
		"l4_ TownA_000 sign authors _PIBGR4 (rm_data_init_Town_A:41)")
	check(l4_pal_of.call("TownA_000", "NPC_1", 1) == "RED",
		"l4_ TownA_000 Joey NPC_1 authors _PIRED (the mob-class thread source)")
	for n in [l4a, l4b, l4c, l4d, l4e, l4f, l4g]:
		n.free()

	print("== SB1: Cutscene_ShadowBoss_1 pre-fight intro ==")
	# before the fight she is animated (NPC_A_udp.gml:4-11: 404 = 1a while counter & 24,
	# else 405 = 1b); in the second quest she stands 16 px to the left (update:9-12)
	var tk_n := NPC.make("NPC_A", "PalcG_064", 0, "", "", 1)
	tk_n.place_px(728, 352)
	var tk_seq := ""
	for i in 40:
		tk_n.counter = i
		tk_seq += "a" if tk_n._pose()[0] == load("res://assets/enemies/spr_Triforce_Keeper_1a_0.png") else "b"
	check(tk_seq == "b".repeat(8) + "a".repeat(24) + "b".repeat(8), "sb1_ the keeper's two poses (got %s)" % tk_seq)
	var tk_host := Node2D.new()
	get_root().add_child(tk_host)
	tk_n.add_to_group("enemies")
	tk_host.add_child(tk_n)
	var tk_x: Array = []
	var tk_q := SaveGame.quest_num
	for q in [1, 2]:
		SaveGame.quest_num = q
		var sb := CutsceneShadowBoss1.new()
		tk_host.add_child(sb)
		sb._take_tk(tk_n)
		tk_x.append(tk_n.xl)
		sb._tick_pre()
		tk_x.append(sb._tri_show)
		sb.free()
	SaveGame.quest_num = tk_q
	tk_host.free()
	check(tk_x == [728, true, 712, false],
		"sb1_ the keeper's place, and her Triforce in the first quest only (got %s)" % [tk_x])
	# keeper flicker predicate (Cutscene_ShadowBoss_1_update.gml:62-76):
	# solid >= 192, odd-frames-only 80..191, hidden below 80
	check(CutsceneShadowBoss1.tk_flicker_visible(200)
			and CutsceneShadowBoss1.tk_flicker_visible(255),
		"sb1_ keeper solid while timer >= 192 (update:64-68)")
	check(CutsceneShadowBoss1.tk_flicker_visible(151)
			and not CutsceneShadowBoss1.tk_flicker_visible(150),
		"sb1_ keeper odd-frame blink through 80..191 (update:64 timer & 1)")
	check(not CutsceneShadowBoss1.tk_flicker_visible(79)
			and not CutsceneShadowBoss1.tk_flicker_visible(0),
		"sb1_ keeper hidden below 80 (update:62)")
	# GML literals
	check(CutsceneShadowBoss1.MGN3 == "#3816AD",
		"sb1_ C_MGN3 = 11343288 = $AD1638 BGR -> #3816AD (p_init:70, update:88)")
	check(CutsceneShadowBoss1.P1_TIMER == 255 and CutsceneShadowBoss1.FLASH == 64
			and CutsceneShadowBoss1.LEAP_CUE == 128
			and CutsceneShadowBoss1.LAND_TIMER == 113,
		"sb1_ timers 255/64/128/113 (update:42,83-87,125,141)")
	check(CutsceneShadowBoss1.LEAP_VSPD == 252 and CutsceneShadowBoss1.LEAP_HSPD == 19,
		"sb1_ the moulding leap: vspd 252 (-4) hspd 19 facing -1 (update:131-133)")
	check(CutsceneShadowBoss1.POSE_DAMAGE == Player.BEHAVIOR_COL[Player.Behavior.DAMAGE]
			and CutsceneShadowBoss1.POSE_CROUCH == Player.BEHAVIOR_COL[Player.Behavior.CROUCH],
		"sb1_ cutscene poses = the PC skin columns (behavior_DAMAGE/_CROUCH, update:146,155)")
	# cutscene_wait = GM sub_state 0: inert + no seal even with the camera at
	# the arena (ShadowBoss_update.gml:16-19; the cutscene owns the start)
	var sb1_grid := PackedInt32Array()
	sb1_grid.resize(40 * 40)
	for sy in range(35, 40):
		for sx in 40:
			sb1_grid[sy * 40 + sx] = 1                # floor at row 35+
	var sb1b := BossShadowLonk.new()
	sb1b.solid = sb1_grid
	sb1b.solid_w = 40
	sb1b.solid_h = 40
	sb1b.place_px(160, 248)
	sb1b.director.arena_x = 168
	sb1b.director.cam_x_override = 168.0
	sb1b.cutscene_wait = true
	var sb1_x0 := sb1b.xl
	for i in 8:
		sb1b.tick(null)
	check(sb1b.director.st == BossDirector.St.WAITING and sb1b.xl == sb1_x0,
		"sb1_ cutscene_wait holds the boss inert at WAITING (GM sub_state 0)")
	sb1b.cutscene_wait = false
	sb1b.tick(null)
	check(sb1b.director.st != BossDirector.St.WAITING,
		"sb1_ released: the director arms (GM sub_state 2 = the duel)")
	sb1b.free()
	# the BGR blackout round-trip (update:102-115): every used c_to slot ->
	# C_BLK1; the snapshot restores on free (GM rebuilds palettes at room init)
	var sb1m := ShaderMaterial.new()
	var sb1sh := Shader.new()
	sb1sh.code = Palette.SHADER_SRC
	sb1m.shader = sb1sh
	sb1m.set_shader_parameter("c_from",
		PackedColorArray([Color("#FF0000"), Color("#00FF00")]))
	sb1m.set_shader_parameter("c_to",
		PackedColorArray([Color("#D82800"), Color("#4CDC48")]))
	var sb1c := CutsceneShadowBoss1.new()
	sb1c._black_material(sb1m)
	var sb1_to: PackedColorArray = sb1m.get_shader_parameter("c_to")
	check(sb1_to[0].to_html(false) == "010101" and sb1_to[1].to_html(false) == "010101",
		"sb1_ blackout: every used c_to slot -> C_BLK1 #010101 (build_pal x8, update:107)")
	sb1c._restore_materials()
	sb1_to = sb1m.get_shader_parameter("c_to")
	check(sb1_to[0].to_html(false) == "d82800",
		"sb1_ restore-on-free returns the authored palette (GM room-init rebuild)")
	# his palette, PI_MOB_RED, all C_BLK1 (update:102-108) and nobody else's; the end scene
	# brings the room's own back (Cutscene_ShadowBoss_2_update.gml:41)
	var sb1_rm := Palette.room_mob
	Palette.set_room_mob(Palette.MOB_SET2)
	sb1c.mn = Node.new()
	sb1c.boss = BossShadowLonk.new()
	sb1c._blackout()
	sb1c.boss._udp_palette()
	var sb1_n := 0
	for c in sb1c.boss.material.get_shader_parameter("c_to"):
		sb1_n += int(c.to_html(false) == "010101")
	check(sb1_n == 8 and Palette.room_mob["BLU"] == Palette.MOB_BLU2
			and Palette.room_mob["PUR"] == Palette.MOB_PUR2,
		"sb1_ blackout: all eight of his colours, no other enemy's (%d)" % sb1_n)
	sb1c.end_blackout()
	check(Palette.room_mob == Palette.MOB_SET2, "bs4_ after the fight the room's colours are back")
	Palette.set_room_mob(sb1_rm)
	sb1c.boss.free()
	sb1c.mn.free()
	sb1c.free()

	print("== SD: SpikeTrapD `_Depth` fold + the GM z ladder (session 32) ==")
	# dm_TILE_DEPTH is a constant registry (g_Create:777-793 + the naming loop;
	# GML truthiness > 0.5 puts the negatives on the FG branch). The author's
	# own "_Trigger_Depth160" literal (MazIs_A_2:1053) cross-checks BG03.
	check(int(SpikeTrapD.TILE_DEPTH_NAME["BG03"]) == 160
			and int(SpikeTrapD.TILE_DEPTH_NAME["FG03"]) == -160
			and int(SpikeTrapD.TILE_DEPTH_NAME["BG05"]) == 224,
		"sd_ dm_TILE_DEPTH: BG03 160 / FG03 -160 / BG05 224 (g_Create:777-793)")
	# the MazIs_161 stack: BG07(256) z0, BG06(240) z1, BG02(144) z2 -- GM depth
	# 161 (GO_depth_init(160+1), SpikeTrapD_init2:4,57) slots between them
	var sd_root := Node2D.new()
	for t in [["L00_BG0704_BGWALL01_01", 0], ["L01_BG0603_WINDOW01_01", 1],
			["L02_BG0201_FGWALL01_01", 2]]:
		var sdl := Node2D.new()
		sdl.name = str(t[0])
		sdl.z_index = int(t[1])
		sdl.set_meta("pal_pi", 0)
		sd_root.add_child(sdl)
	check(SpikeTrapD.z_for_gm_depth(sd_root, 161) == 1,
		"sd_ depth 161 -> z 1: over BG07/BG06, behind the BG02 front wall")
	check(SpikeTrapD.z_for_gm_depth(sd_root, 300) == -1,
		"sd_ deeper than the whole stack -> z -1")
	check(SpikeTrapD.z_for_gm_depth(null, 161) == 30,
		"sd_ no scene -> the legacy z 30 fallback")
	sd_root.free()
	# data: the extractor fold delivered depth 160 to every authored floor row
	var sd_sj: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/spawns.json"))
	var sd_count := 0
	for sd_sc in ["MazIs_161", "MazIs_162", "MazIs_168", "MazIs_169"]:
		for sd_s in sd_sj.get("tiles", {}).get(sd_sc, {}).get("spawns", []):
			if int(sd_s.get("id", 0)) == 209 and int(sd_s.get("depth", 0)) == 160:
				sd_count += 1
	check(sd_count == 17,
		"sd_ 17 _Depth160 spike rows in MazIs_161/162/168/169 (MazIs_A_2:966/987/1158/1193)")


## R7 batch (#188): the BurnableMgr burnable-bush system
## (R7_BURNABLES_PLAN §1-2). Ingest pins on MazIs_217 (FG0202, BURNABLE_01 —
## 183 cells: 141 core + 42 deco per the plan census), runtime pins on a
## synthetic TileWorld.
func _r7_burnable_pins() -> void:
	print("== R7 BURNABLES: ingest (MazIs_217) + burn runtime ==")
	TileDB.build()
	var sc := SceneLoader.build_scene("MazIs_217")
	var tw0: TileWorld = (sc.get_node_or_null("TileWorld") as TileWorld) if sc != null else null
	check(tw0 != null and not tw0.burn.is_empty(), "bn_ MazIs_217 has a burn grid")
	if tw0 != null and not tw0.burn.is_empty():
		var n1 := 0
		var n2 := 0
		var n3 := 0
		var solid_backed := 0
		for i in tw0.burn.size():
			match tw0.burn[i]:
				1:
					n1 += 1
					if tw0.solid[i] == 1:
						solid_backed += 1
				2: n2 += 1
				3: n3 += 1
		check(n1 + n2 == 141 and n3 == 42,
			"bn_ vals: %d core(1) + %d over-solid(2) = 141, %d deco(3) = 42" % [n1, n2, n3])
		check(n1 == 0 or solid_backed == n1,
			"bn_ every val-1 core cell is solid-backed (:822-855 post-pass)")
		check(tw0.burn_layers.size() == 1, "bn_ the BURNABLE layer node is captured")
		# the palette splice (p_Room_Start:277): FG0202 -> pi 1; slot 0 (W) of
		# the layer material's c_to = the fixed burnable green #70BC3C
		if tw0.burn_layers.size() == 1:
			var bl: TileMapLayer = tw0.burn_layers[0]
			var to = (bl.material as ShaderMaterial).get_shader_parameter("c_to")
			var w0: Color = (to as PackedColorArray)[0]
			check(w0.is_equal_approx(Color("#70BC3C")),
				"bn_ burnable palette spliced (W slot #70BC3C, BurnableMgr_Create:21)")
	if sc != null:
		sc.free()

	# --- runtime: synthetic 16x16 room, one fake burnable layer -------------
	var tw := TileWorld.new()
	tw.w = 16
	tw.h = 16
	tw.solid = PackedInt32Array()
	tw.solid.resize(256)
	tw.burn = PackedInt32Array()
	tw.burn.resize(256)
	var lyr := TileMapLayer.new()
	lyr.tile_set = TileDB.scene_set
	var rsv: Array = TileDB.resolve("ts_Natural_1a_WRB", false)
	var src: int = int(rsv[0])
	tw.burn_layers = [lyr]
	tw.add_child(lyr)
	# core bush at (5,5) over air (val 1 + added solid), a val-2 core at (8,5),
	# a deco at (6,5), a spread-target core at (4,5)
	for cell in [Vector2i(5, 5), Vector2i(8, 5), Vector2i(6, 5), Vector2i(4, 5)]:
		lyr.set_cell(cell, src, Vector2i(0, 5))    # tsrc 80 art (any core cell)
	tw.burn[5 * 16 + 5] = 1
	tw.solid[5 * 16 + 5] = 1
	tw.burn[5 * 16 + 8] = 2
	tw.solid[5 * 16 + 8] = 1
	tw.burn[5 * 16 + 6] = 3
	tw.burn[5 * 16 + 4] = 1
	tw.solid[5 * 16 + 4] = 1

	check(not tw.ignite(9, 9), "bn_ ignite on a non-burnable cell is a no-op")
	GameAudio._fire_req = false
	check(tw.ignite(5, 5, true), "bn_ ignite consumes the core cell")
	check(tw.burn[5 * 16 + 5] == 0 and tw._fires.size() == 1,
		"bn_ grid cell zeroed + one fire row")
	check(GameAudio._fire_req, "bn_ ignition pulses the crackle (update_1a:36)")
	var f0: Dictionary = tw._fires[0]
	check(int(f0.cnt) >= 160 and int(f0.cnt) <= 192,
		"bn_ counter 176+-16 (DUR1/DUR2), got %d" % int(f0.cnt))
	check(int(f0.spread) >= 16 and int(f0.spread) <= 48,
		"bn_ spread delay irandom(32)+16, got %d" % int(f0.spread))
	check(bool(f0.big), "bn_ PC-flame ignition forces the big sprite (:28)")
	check((int(f0.fx) >> 3) == 5 and (int(f0.fy) >> 3) == 5,
		"bn_ jittered centre stays in the cell")

	# natural burn-out of the type-1 core: art + solid cleared, the val-3
	# neighbour deco swept, and the last-16 spread GUARANTEES lighting (4,5)
	f0.cnt = 2
	f0.spread = 2
	tw.tick_burnables([])          # cnt 2->1
	tw.tick_burnables([])          # cnt 1->0: burn-out + guaranteed spread
	check(tw.solid[5 * 16 + 5] == 0, "bn_ type-1 burn-out clears its solid (_val 0)")
	check(lyr.get_cell_source_id(Vector2i(5, 5)) == -1, "bn_ burn-out erases the art")
	check(tw.burn[5 * 16 + 6] == 0 and lyr.get_cell_source_id(Vector2i(6, 5)) == -1,
		"bn_ the val-3 deco neighbour sweeps away (:71-84)")
	check(tw.burn[5 * 16 + 4] == 0,
		"bn_ last-16 spread lit the (4,5) core (counter <= 16 guarantee)")

	# type-2 (art over authored solid): burning never clears the collision
	var lit2 := tw.ignite(8, 5)
	check(lit2, "bn_ val-2 cells ignite too (isVal 1,2)")
	for f2b in tw._fires:
		if int(f2b.typ) == 2:
			f2b.cnt = 1
			f2b.spread = 99
	tw.tick_burnables([])
	check(tw.solid[5 * 16 + 8] == 1,
		"bn_ type-2 burn-out KEEPS the authored solid (_val -1)")
	check(lyr.get_cell_source_id(Vector2i(8, 5)) == -1, "bn_ ...but the art burns")

	# waterfall extinguish: counter zeroed, fire dropped next tick, ART STAYS
	tw.burn[9 * 16 + 9] = 1
	lyr.set_cell(Vector2i(9, 9), src, Vector2i(0, 5))
	tw.ignite(9, 9)
	tw.extinguish_in_rect(Rect2(9 * 8, 9 * 8, 8, 8))
	var fx_dead := true
	for fe in tw._fires:
		if (int(fe.fx) >> 3) == 9 and int(fe.cnt) != 0:
			fx_dead = false
	check(fx_dead, "bn_ extinguish_in_rect zeroes the fire (ChSwB update:211-213)")
	tw.tick_burnables([])
	var fx_gone := true
	for fe2 in tw._fires:
		if (int(fe2.fx) >> 3) == 9:
			fx_gone = false
	check(fx_gone and lyr.get_cell_source_id(Vector2i(9, 9)) != -1,
		"bn_ extinguished fire drops silently, the half-burned ART stays")

	# the PC FIRE flame lights a bush and dies (BurnableMgr_update:4-20)
	tw.burn[3 * 16 + 3] = 1
	lyr.set_cell(Vector2i(3, 3), src, Vector2i(0, 5))
	var fl := PlayerFlame.new()
	fl.position = Vector2(3 * 8 + 4, 3 * 8 + 4)
	tw.tick_burnables([fl])
	check(tw.burn[3 * 16 + 3] == 0 and fl._spent,
		"bn_ the PC flame ignites the bush and is consumed (state = 0)")
	fl.free()
	tw.free()


## #208 OTHER-page consumers: _Crystal_Required_Count (crystal_barrier.gd) and
## the Maze-Island Moai reward (moai_reward.gd). Every literal GML-cited.
func _oc_pins() -> void:
	print("== oc_ #208: _Crystal_Required_Count + the Moai reward ==")
	var oc_fs0: Dictionary = SaveGame.file_settings.duplicate()
	var oc_bar0: Dictionary = SaveGame.barriers.duplicate()
	var oc_pd0: int = Player.palaces_done
	var oc_lif0: int = Player.level_lif
	var oc_km0: Dictionary = SaveGame.kakusu.duplicate()
	var oc_mo0: Dictionary = SaveGame.moai.duplicate()

	# --- P2: crystal barrier requirement ---
	# ground grid for a 40x40 room, ground at row 30 (as the existing barrier pins)
	var Wb := 40
	var Hb := 40
	var gbr := PackedInt32Array()
	gbr.resize(Wb * Hb)
	for gxb in Wb:
		gbr[30 * Wb + gxb] = 1

	# setting read is overlay-independent (loads from file_settings, not a rando
	# overlay — save_game.gd setting()).
	RandoData.clear()
	SaveGame.file_settings = {"_Crystal_Required_Count": 4}
	check(SaveGame.setting("_Crystal_Required_Count", 6) == 4,
		"oc_ _Crystal_Required_Count read from file_settings (overlay-independent)")

	# req=3 with 3 crystals placed opens ALL 6 via the update_2a second branch.
	SaveGame.barriers = {}
	SaveGame.file_settings = {"_Crystal_Required_Count": 3}
	Player.palaces_done = 3
	Player.level_lif = 8
	Player.hp = Player.HP_MAX
	var bar3 := CrystalBarrier.make()
	bar3.solid = gbr; bar3.solid_w = Wb; bar3.solid_h = Hb
	bar3.scene_key = "OCG3"
	bar3.place_px(64, 144)
	var pg3 := Player.new()
	pg3.solid = gbr; pg3.solid_w = Wb; pg3.solid_h = Hb
	pg3.xl = 64 + 8
	pg3.yt = 240 - Player.HH
	for i in 4000:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		bar3.tick(pg3)
		if bar3.sub == CrystalBarrier.Sub.RAISING and not pg3.pc_lock:
			break
	check(bar3.complete_count() == 6,
		"oc_ req=3 + 3 placed opens all 6 pillars (2a second branch)")
	pg3.free(); bar3.free()

	# req=0 escape: the ceremony starts + opens even with 0 crystals placed.
	SaveGame.barriers = {}
	SaveGame.file_settings = {"_Crystal_Required_Count": 0}
	Player.palaces_done = 0
	Player.level_lif = 8
	Player.hp = Player.HP_MAX                 # keep the PC alive (shared static)
	var bar0 := CrystalBarrier.make()
	bar0.solid = gbr; bar0.solid_w = Wb; bar0.solid_h = Hb
	bar0.scene_key = "OCG0"
	bar0.place_px(64, 144)
	var pg0 := Player.new()
	pg0.solid = gbr; pg0.solid_w = Wb; pg0.solid_h = Hb
	pg0.xl = 64 + 8
	pg0.yt = 240 - Player.HH
	bar0.tick(pg0)
	check(bar0.sub != CrystalBarrier.Sub.IDLE,
		"oc_ req=0 escape: ceremony starts with 0 crystals placed")
	for i in 4000:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		bar0.tick(pg0)
		if bar0.sub == CrystalBarrier.Sub.RAISING and not pg0.pc_lock:
			break
	check(bar0.complete_count() == 6,
		"oc_ req=0 escape opens all 6 pillars")
	pg0.free(); bar0.free()

	# req=6 vanilla identity: default (6) + 6 placed opens all 6, none short.
	SaveGame.barriers = {}
	SaveGame.file_settings = {}
	Player.palaces_done = 6
	Player.level_lif = 8
	Player.hp = Player.HP_MAX
	var bar6 := CrystalBarrier.make()
	bar6.solid = gbr; bar6.solid_w = Wb; bar6.solid_h = Hb
	bar6.scene_key = "OCG6"
	bar6.place_px(64, 144)
	var pg6 := Player.new()
	pg6.solid = gbr; pg6.solid_w = Wb; pg6.solid_h = Hb
	pg6.xl = 64 + 8
	pg6.yt = 240 - Player.HH
	for i in 4000:
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		bar6.tick(pg6)
		if bar6.sub == CrystalBarrier.Sub.RAISING and not pg6.pc_lock:
			break
	check(bar6.complete_count() == 6,
		"oc_ req=6 vanilla identity: 6 placed opens all 6")
	pg6.free(); bar6.free()
	Player.level_lif = oc_lif0

	# --- P3: the Moai reward FSM ---
	# goal default = _Kakusu_Count (12); setting overrides it.
	var stub := MoaiMainStub.new()
	SaveGame.file_settings = {}
	SaveGame.kakusu = {}
	SaveGame.moai = {}
	var mg := MoaiReward.make(64, stub)     # rm_rows 64 (arbitrary test room height)
	mg.place("_WestA_49", 0)
	check(mg.goal == 12, "oc_ Moai goal defaults to _Kakusu_Count = 12")
	SaveGame.file_settings = {"_Kakusu_Required_Count": 5}
	mg.place("_WestA_49", 0)
	check(mg.goal == 5, "oc_ _Kakusu_Required_Count overrides the Moai goal")

	# FSM drive: 2 defeated + goal 2 -> both turned in, statue rises, exit opens.
	SaveGame.file_settings = {"_Kakusu_Required_Count": 2}
	SaveGame.kakusu = {"_Defeated_Count": 2}
	SaveGame.moai = {}
	var mv := MoaiReward.make(64, stub)
	mv.place("_WestA_49", 0)
	check(mv.sub == MoaiReward.Sub.IDLE and mv.turned_in == 0,
		"oc_ Moai starts IDLE with 0 turned in")
	var pmv := Player.new()
	pmv.xl = 572 - (Player.WW >> 1)          # pc centre x == statue x (572)
	for i in 800:
		mv.tick(pmv)
		if mv.sub == MoaiReward.Sub.DONE:
			break
	for i in 3:                              # DONE releases the locks on its next tick
		mv.tick(pmv)
	check(mv.turned_in == 2, "oc_ Moai turns in both defeated slimes (2/2)")
	check(mv.rows_up == MoaiReward.ROWS,
		"oc_ statue fully risen (ROWS=8) at goal")
	check(stub.opened_exits.has("_WestA_4900"),
		"oc_ mid mouth exit (_WestA_4900) latched open at goal")
	check(SaveGame.moai_turned_in("_WestA_49", 0) == 2,
		"oc_ turn-in count persisted to SaveGame.moai")
	check(not pmv.pc_lock, "oc_ pc_lock released at DONE")
	pmv.free(); mv.free()

	# re-entry: persisted turn-in >= goal -> statue up + exit re-latched, DONE.
	var stub2 := MoaiMainStub.new()
	var mr := MoaiReward.make(64, stub2)     # kakusu/moai state persists from above
	mr.place("_WestA_49", 0)
	check(mr.sub == MoaiReward.Sub.DONE and mr.rows_up == MoaiReward.ROWS,
		"oc_ re-entry at goal: statue already up + DONE")
	check(stub2.opened_exits.has("_WestA_4900"),
		"oc_ re-entry re-latches the mouth exit open")
	mr.free()

	# partial persistence: 1 defeated, goal 3 -> turn in 1, DONE, exit NOT open.
	var stub3 := MoaiMainStub.new()
	SaveGame.file_settings = {"_Kakusu_Required_Count": 3}
	SaveGame.kakusu = {"_Defeated_Count": 1}
	SaveGame.moai = {}
	var mp := MoaiReward.make(64, stub3)
	mp.place("_WestA_49", 0)
	var pmp := Player.new()
	pmp.xl = 572 - (Player.WW >> 1)
	for i in 800:
		mp.tick(pmp)
		if mp.sub == MoaiReward.Sub.DONE:
			break
	check(mp.turned_in == 1 and not stub3.opened_exits.has("_WestA_4900"),
		"oc_ partial turn-in persists (1) without opening the exit")
	pmp.free(); mp.free()

	# restore
	SaveGame.file_settings = oc_fs0
	SaveGame.barriers = oc_bar0
	SaveGame.kakusu = oc_km0
	SaveGame.moai = oc_mo0
	Player.palaces_done = oc_pd0
	Player.level_lif = oc_lif0


## R5 S1 scene-rando: the swapped-room spawn MERGE (g_Room_Start_1c/1 + 1a/1b/1d).
## Pins the STATIC PURE merge functions on main.gd (no scene tree). Synthetic
## class sets: class_b=[210] (kept hazard), class_d=[24] (enemy); 152=item,
## 218=torch (neither). Literals traced to g_Room_Start_1c.gml / _1.gml:88-129.
func _r5s_pins() -> void:
	print("== r5s_ #207 scene-rando swapped-room spawn merge ==")
	var M := load("res://scripts/main.gd")
	var CB := [210]
	var CD := [24]
	var mk := func(id: int, x: int, y: int) -> Dictionary:
		return {"obj": "O%d" % id, "id": id, "ver": 1, "x": x, "y": y, "trigger": "PRIO"}

	# scene_class: class_b WINS when an id is in both (1c:17-21 if/elif)
	check(M.scene_class(210, CB, CD) == 1, "r5s_ class_b id -> 1")
	check(M.scene_class(24, CB, CD) == 2, "r5s_ class_d id -> 2")
	check(M.scene_class(152, CB, CD) == 0, "r5s_ neither (item) -> 0")
	check(M.scene_class(205, [205], [205]) == 1, "r5s_ both-sets -> class_b wins")

	# (a) pass-1 class_b src row passes through AS-IS: src identity, pr=src, ovr=false
	var a: Array = M.scene_merge_enemies(M.scene_annotate([], "_HOST"),
		M.scene_annotate([mk.call(210, 100, 50)], "_SRC"), "_HOST", "_SRC", CB, CD)
	check(a.size() == 1 and int(a[0].x) == 100 and str(a[0]._pr) == "_SRC"
		and a[0]._ovr == false, "r5s_ (a) class_b src emitted as-is pr=src ovr=false")

	# (b) class_d src donates position; host class_d enemy lands there, pr=host ovr=true
	var b: Array = M.scene_merge_enemies(M.scene_annotate([mk.call(24, 5, 5)], "_HOST"),
		M.scene_annotate([mk.call(24, 200, 60)], "_SRC"), "_HOST", "_SRC", CB, CD)
	check(b.size() == 1 and int(b[0].x) == 200 and str(b[0].obj) == "O24"
		and str(b[0]._pr) == "_HOST" and b[0]._ovr == true,
		"r5s_ (b) host enemy placed at src donor pos pr=host ovr=true")

	# (c) index pairing: a non-class_d host row (item) is skipped but CONSUMES its
	# avail slot (1c:35) -> the enemy at host[1] lands on avail[1], not avail[0]
	var c: Array = M.scene_merge_enemies(
		M.scene_annotate([mk.call(152, 5, 5), mk.call(24, 6, 6)], "_HOST"),
		M.scene_annotate([mk.call(24, 200, 60), mk.call(24, 300, 70)], "_SRC"),
		"_HOST", "_SRC", CB, CD)
	check(c.size() == 1 and int(c[0].x) == 300,
		"r5s_ (c) skipped host row consumes its avail index (lands on avail[1])")

	# (d) min-cap: extra host enemies beyond the donor count are dropped
	var d: Array = M.scene_merge_enemies(
		M.scene_annotate([mk.call(24, 5, 5), mk.call(24, 6, 6)], "_HOST"),
		M.scene_annotate([mk.call(24, 200, 60)], "_SRC"), "_HOST", "_SRC", CB, CD)
	check(d.size() == 1 and int(d[0].x) == 200, "r5s_ (d) min(host,avail) caps donations")

	# (e) src items + torches (neither class) are dropped; only the class_b survives
	var e: Array = M.scene_merge_enemies(M.scene_annotate([], "_HOST"),
		M.scene_annotate([mk.call(152, 1, 1), mk.call(218, 2, 2), mk.call(210, 100, 50)],
			"_SRC"), "_HOST", "_SRC", CB, CD)
	check(e.size() == 1 and int(e[0].x) == 100, "r5s_ (e) src item+torch dropped, class_b kept")

	# (f) item cond-match picks the SRC item's position (1:61-87)
	var hi: Array = M.scene_annotate([mk.call(181, 0, 0)], "_HOST")   # ItmB0
	var f_host := [{"row": hi[0], "cond": "C1", "w": 16, "h": 16}]
	var f_src := [{"row": {"x": 400, "y": 80}, "cond": "C1"}]
	var f: Array = M.scene_merge_items(f_host, f_src, [], "_HOST")
	check(f.size() == 1 and int(f[0].x) == 400 and int(f[0].y) == 80
		and str(f[0]._pr) == "_HOST" and f[0]._ovr == true and str(f[0].trigger) == "PRIO",
		"r5s_ (f) item cond-match takes src position, pr=host ovr=true PRIO")

	# (g) safe-pos fallback: j==k (first item) and j==COUNT (overflow item, last row).
	# CENTER->corner: xl = xc - (w>>1) = xc-8 (1:100). count=2, so item#3 -> last.
	var gi: Array = M.scene_annotate([mk.call(181, 0, 0), mk.call(181, 0, 0), mk.call(181, 0, 0)],
		"_HOST")
	var g_host := []
	for gr in gi:
		g_host.append({"row": gr, "cond": "", "w": 16, "h": 16})
	var g: Array = M.scene_merge_items(g_host, [], [[100, 100, "_None"], [200, 200, "_None"]], "_HOST")
	check(g.size() == 3 and int(g[0].x) == 92, "r5s_ (g) safe-pos j==k -> safe[0] center-8")
	check(int(g[2].x) == 192, "r5s_ (g) safe-pos j==COUNT -> last row for the overflow item")

	# (h) bypass/identity: an empty merge is empty; a swap with no src donors places
	# no host enemies (the populate wiring bypasses the merge entirely when unswapped)
	check(M.scene_merge_enemies([], [], "_H", "_S", CB, CD).size() == 0,
		"r5s_ (h) empty rows -> empty merge")
	var h: Array = M.scene_merge_enemies(M.scene_annotate([mk.call(24, 5, 5)], "_HOST"),
		M.scene_annotate([mk.call(210, 9, 9)], "_SRC"), "_HOST", "_SRC", CB, CD)
	check(h.size() == 1 and str(h[0]._pr) == "_SRC",
		"r5s_ (h) no src donor -> host enemy not placed (only the src class_b)")


## ---------------------------------------------------------------------------
## W1-C update_kill_count.gml. rand() = GmRandom.value(update_idx) = LFSR
## byte(1 + update_idx) (rand.gml:1-4); the probe pins update_idx 0 and forces
## byte 1. Item ids: 190 ItmE0 Jar_Magic / 191 ItmF0 Bag_Points
## (GameObjectData_Create.gml:638-656). KILL_COUNT1 = KILL_COUNT2 = 6
## (g_Create.gml:1932-1933).
func _w1c_force_rand1(b1: int) -> void:
	GmRandom.reset()
	GmRandom.seed_now()
	var regs := GmRandom._b
	regs[1] = b1
	GmRandom._b = regs


## A type-`dc` victim at its 6th counted kill: counters primed one short.
func _w1c_victim(dc: int, respawn: int, from_spawner: bool) -> GameObj:
	var g := GameObj.new()
	g.drop_class = dc
	g.respawn_type = respawn
	g.update_idx = 0
	if from_spawner:
		g.add_to_group("from_spawner")
	if dc == 1:
		GameObj.kill_count1 = 5
		GameObj.kill_count2 = 0
	else:
		GameObj.kill_count1 = 0
		GameObj.kill_count2 = 5
	return g


## A live kill drop: GameObject_create(xl, yt, drop_item_obj, drop_item_ver)
## + IS_DROP = 1 (GameObjectB_step.gml:74-83) -> ItemPickup ver + is_drop.
func _w1c_drop(obj: String, ver: int) -> ItemPickup:
	var it := ItemPickup.make(obj, ver)
	it.is_drop = true
	return it


func _w1c_kill_count_pins() -> void:
	print("== W1C KILL COUNT: update_kill_count.gml branches ==")
	var sav1 := GameObj.kill_count1
	var sav2 := GameObj.kill_count2
	# threshold: kills 1..5 of type 1 count without dropping (:21-24)
	GameObj.kill_count1 = 0
	GameObj.kill_count2 = 0
	_w1c_force_rand1(2)
	var nd := 0
	for i in 5:
		var k := GameObj.new()
		k.drop_class = 1
		k.update_idx = 0
		k.update_kill_count([])
		if k._drop_type != "":
			nd += 1
		k.free()
	check(nd == 0 and GameObj.kill_count1 == 5, "w1c_ 5 type-1 kills: no drop, kill_count1 = 5")
	# type 1, plain respawn 2 (RSPc), rand()&7 == 2 -> obj 191 ver 1 (:51-55);
	# byte $0A & 7 = 2 proves the & 7 mask
	var v := _w1c_victim(1, 2, false)
	_w1c_force_rand1(0x0A)
	v.update_kill_count([])
	check(v._drop_type == "_PBAG" and v._drop_ver == 1 and GameObj.kill_count1 == 0,
		"w1c_ type1 6th kill, rand&7==2, !_C1 -> ItmF0 (191) ver 1, counter reset (got %s v%d)"
		% [v._drop_type, v._drop_ver])
	v.free()
	# type 1, rand()&7 == 3 -> obj 190 ver 2 (:56-60)
	v = _w1c_victim(1, 2, false)
	_w1c_force_rand1(3)
	v.update_kill_count([])
	check(v._drop_type == "_JAR" and v._drop_ver == 2,
		"w1c_ type1 rand&7==3 -> ItmE0 (190) ver 2 (small jar)")
	v.free()
	# _C1 forcing (:26-31): is_from_spawner / respawn_type 1 / 4 take the jar
	# branch even on rand&7 == 2
	for case in [[2, true, "is_from_spawner"], [1, false, "respawn_type 1 (RSPb)"],
			[4, false, "respawn_type 4 (RSPe)"]]:
		v = _w1c_victim(1, int(case[0]), bool(case[1]))
		_w1c_force_rand1(2)
		v.update_kill_count([])
		check(v._drop_type == "_JAR" and v._drop_ver == 2 and GameObj.kill_count1 == 0,
			"w1c_ _C1 via %s forces ItmE0 ver 2 despite rand&7==2" % str(case[2]))
		v.free()
	# respawn_type 3 (RSPd) is NOT a _C1 source
	v = _w1c_victim(1, 3, false)
	_w1c_force_rand1(2)
	v.update_kill_count([])
	check(v._drop_type == "_PBAG" and v._drop_ver == 1, "w1c_ respawn_type 3 does not set _C1")
	v.free()
	# type 2 (:61-74): rand&7 in {1,3,4,6} -> 191 ver 4, else 190 ver 1
	var t2_ok := true
	for r in 8:
		v = _w1c_victim(2, 2, false)
		_w1c_force_rand1(r)
		v.update_kill_count([])
		var want_bag: bool = r in [1, 3, 4, 6]
		if want_bag:
			t2_ok = t2_ok and v._drop_type == "_PBAG" and v._drop_ver == 4
		else:
			t2_ok = t2_ok and v._drop_type == "_JAR" and v._drop_ver == 1
		t2_ok = t2_ok and GameObj.kill_count2 == 0
		v.free()
	check(t2_ok, "w1c_ type2: rand&7 {1,3,4,6} -> ItmF0 ver 4, {0,2,5,7} -> ItmE0 ver 1, counter reset")
	# type 2 ignores _C1 (the spawner test is under `if (_TYPE1)`, :25-26)
	v = _w1c_victim(2, 1, true)
	_w1c_force_rand1(1)
	v.update_kill_count([])
	check(v._drop_type == "_PBAG" and v._drop_ver == 4, "w1c_ type2 from a spawner still rolls (no _C1)")
	v.free()

	print("== W1C KILL COUNT: the 6-drop IS_DROP cap (:32-46) ==")
	# 6 live qualifying drops (is_ver(191,1) || is_ver(190,2)) -> the `exit`
	# inside with(Item) leaves the script: no drop, kill_count1 NOT reset
	var six: Array = []
	for i in 3:
		six.append(_w1c_drop("ItmF0", 1))
		six.append(_w1c_drop("ItmE0", 2))
	check(GameObj.live_kill_drop_count(six) == 6, "w1c_ 3 PBag-v1 + 3 jar-v2 drops count 6")
	v = _w1c_victim(1, 2, true)
	_w1c_force_rand1(3)
	v.update_kill_count(six)
	check(v._drop_type == "" and GameObj.kill_count1 == 6,
		"w1c_ spawner kill at the cap: no drop, kill_count1 stays 6 (exit before the reset)")
	v.free()
	# the stranded kill_count1 lets the NEXT type-2 kill through on its 1st
	# count (:21 is an AND of both "< threshold" tests)
	var t2 := GameObj.new()
	t2.drop_class = 2
	t2.update_idx = 0
	GameObj.kill_count2 = 0
	_w1c_force_rand1(6)
	t2.update_kill_count([])
	check(t2._drop_type == "_PBAG" and t2._drop_ver == 4 and GameObj.kill_count2 == 0
		and GameObj.kill_count1 == 6,
		"w1c_ stranded kill_count1 >= 6 makes a 1st type-2 kill drop (ItmF0 v4); kc1 untouched")
	t2.free()
	# a non-_C1 type-1 kill ignores the cap
	v = _w1c_victim(1, 2, false)
	_w1c_force_rand1(3)
	v.update_kill_count(six)
	check(v._drop_type == "_JAR" and v._drop_ver == 2, "w1c_ the cap only applies under _C1")
	v.free()
	# 5 qualifying + non-qualifying versions / collected items do not reach 6
	var five: Array = six.slice(0, 5)
	five.append(_w1c_drop("ItmE0", 1))                 # full jar: not is_ver(190, 2)
	five.append(_w1c_drop("ItmF0", 4))                 # 200 PBag: not is_ver(191, 1)
	var got := _w1c_drop("ItmF0", 1)
	got.collected = true                               # state 0 after pickup
	five.append(got)
	five.append(ItemPickup.make("ItmF0"))              # authored, not IS_DROP
	check(GameObj.live_kill_drop_count(five) == 5, "w1c_ only live IS_DROP 191v1/190v2 count")
	v = _w1c_victim(1, 2, true)
	_w1c_force_rand1(2)
	v.update_kill_count(five)
	check(v._drop_type == "_JAR" and v._drop_ver == 2, "w1c_ spawner kill under the cap drops ItmE0 v2")
	v.free()
	for it in six + five.slice(5):
		if is_instance_valid(it):
			it.free()
	# _spawn_drop tags the pickup as IS_DROP with its drop_item_ver
	var host := Node2D.new()
	root.add_child(host)
	var dg := GameObj.new()
	dg._drop_type = "_PBAG"
	dg._drop_ver = 1
	host.add_child(dg)
	dg._spawn_drop()
	check(GameObj.live_kill_drop_count(host.get_children()) == 1,
		"w1c_ _spawn_drop ItmF0 ver 1 counts toward the cap")
	host.free()

	print("== W1C SPAWNER CHILDREN keep their data drop_class ==")
	# GameObject_create -> GO_set_prop_values.gml:11-12 drop_bits = DROP_BITS for
	# every Spawner_*_update create (is_from_spawner = 1 set after, e.g.
	# Spawner_Grunt_update.gml:20); MoblB 01 is DRPb (GameObjectData_Create.gml:
	# 1236) = drop_class 1 (combat_data.gd drop_class DRPb -> 1).
	check(CombatData.drop_class("MoblB", 1) == 1 and CombatData.drop_class("Bago01", 1) == 1
		and CombatData.drop_class("Boggnipp01", 1) == 1,
		"w1c_ Grunt/Bago/Boggnipp data rows are DRPb (type 1)")
	# the REAL host: a detached main (no _ready) -- its _make_regular_enemy
	# is the code path every spawner child takes (drop_class line included)
	var MainP: GDScript = load("res://scripts/main.gd")
	var sh = MainP.new()
	GameObj.go_mgr_room_start()
	var sp := Spawner.new()
	sp.kind = "grunt_sky"
	sp.emit_name = "MoblB"
	sp.child_cap = 6
	sp.solid_w = 120
	sp.solid_h = 34
	sh.add_child(sp)
	var spl := Player.new()
	spl.xl = 400
	spl.yt = 100
	sh.player = spl
	# H1: old `sp.counter = 127` (the spawner's own counter) -> new: GM gates
	# on the GLOBAL g.counter1 (Spawner_Grunt_update.gml:1 `g.counter1 & 127`)
	var w1c_gc := GameObj.gcounter1
	GameObj.gcounter1 = 128
	sp.tick(spl)
	var child: GameObj = null
	for c in sh.get_children():
		if c is GameObj:
			child = c
	check(child != null and child.update_idx == 0,
		"rb_ spawner child takes dl_gob1 slot 0 via main._make_regular_enemy (add_to_update_list_b1)")
	check(child != null and child.drop_class == 1 and child.is_in_group("from_spawner"),
		"w1c_ spawner-emitted Grunt keeps drop_class 1 and is_from_spawner")
	if child != null:
		GameObj.kill_count1 = 5
		GameObj.kill_count2 = 0
		_w1c_force_rand1(2)
		child.update_kill_count([])
		check(child._drop_type == "_JAR" and child._drop_ver == 2 and GameObj.kill_count1 == 0,
			"w1c_ spawner child's 6th kill counts and drops the forced ItmE0 v2")
	sh.free()
	spl.free()
	# R-B: Spawner_Bago_update.gml:17 _DIR = -sign_(rand() & 1) reads the LFSR
	# at the SPAWNER's update_idx (rand.gml:1-3, b[1 + idx]); sign_(0) = -1 ->
	# bit 0 clear = +1 (x = view xl), set = -1 (x = view xl + 464).
	var bdirs: Array = []
	for b1 in [2, 3]:
		var bh = MainP.new()
		GameObj.go_mgr_room_start()
		var bsp := Spawner.new()
		bsp.kind = "bago_leap"
		bsp.child_cap = 6
		bsp.solid_w = 120
		bsp.solid_h = 34
		bh.add_child(bsp)
		GameObj.gm_slot_register(bsp, "SpBaA")
		var bpl := Player.new()
		bpl.xl = 400
		bpl.yt = 100
		bh.player = bpl
		GameObj.gcounter1 = 128                        # Spawner_Bago_update.gml:1 (H1: was bsp.counter = 127)
		_w1c_force_rand1(b1)
		bsp.tick(bpl)
		var bago: GameObj = null
		for c in bh.get_children():
			if c is GameObj:
				bago = c
		bdirs.append(int(bago.facing) if bago != null else 0)
		bh.free()
		bpl.free()
	check(bdirs == [1, -1],
		"rb_ Bago spawner _DIR from rand() at its dl_gob2 slot: byte 2 -> +1, byte 3 -> -1 (got %s)" % str(bdirs))
	GameObj.gcounter1 = w1c_gc
	GameObj.kill_count1 = sav1
	GameObj.kill_count2 = sav2


## ---------------------------------------------------------------------------
## W1-C TorchA_update.gml ignition paths; the sword latch (cs & 32) itself is
## GOB_body_collide_pc_sword.gml, which the bare (:N) cites below marked
## "collide_pc_sword" refer to. Torch BodyHB = row 41 (1, -8, 6, 26)
## (init_body_hb_data.gml:150-155); react_sword SWDe 0xFF0000FF ver 1/3, 0 ver
## 2; react_proj PRJb 2 (GameObjectData_Create.gml:476-478); PC proj bits
## BEM1 1 / FIR1 2 (PCProj_init_vars.gml:11-12); hostile fire HB row 48 =
## (2, 7, 4, 3) (init_body_hb_data.gml:178-182).
func _w1c_torch(x: int, y: int, ver := 1) -> Torch:
	var t := Torch.new()
	t.ver = ver
	t.position = Vector2(x, y)
	return t


func _w1c_torch_pins() -> void:
	print("== W1C TORCH: BodyHB + ignition paths (TorchA_update.gml) ==")
	var oldit := Player.items
	var oldm := Torch.lighting_method
	var t := _w1c_torch(200, 120)
	check(t.body_hb() == Rect2(201, 112, 6, 26), "w1c_ torch BodyHB = (xl+1, yt-8, 6, 26)")
	t.free()

	# STAB method (0) + candle + stand stab whose blade overlaps the BodyHB
	Torch.lighting_method = 0
	Player.items = 1
	var p := Player.new()
	p.xl = 100; p.yt = 100; p.x_scale = 1; p.ogr = 0
	p.behavior = Player.Behavior.STAB_STAND
	var sw: Rect2 = p.sword_box()
	check(sw.size.x > 0, "w1c_ stand stab has a live blade box")
	t = _w1c_torch(int(sw.position.x), int(sw.position.y))   # HB x+1.., y-8.. covers sw
	GameAudio._fire_req = false
	check(t.ignition_check(p, [], [], [], []) and (t.cs & 32) != 0,
		"w1c_ STAB method + candle + sword on BodyHB -> cs&32 && items&1 lights (:8)")
	t.tick(p)
	check(t.is_lit and t._fire_sound_tmr == Torch.FIRE_SOUND_DUR and GameAudio._fire_req
		and t.react_sword == 0 and t.react_proj == 0 and (t.cs & 96) == 0,
		"w1c_ ignition arms FireSound 20, aud_play_fire(1); Torch_ignite clears react+cs")
	# aud_play_fire(sign(FireSound_tmr)) after the decrement: 19 requests, the
	# 20th lit frame (tmr 1 -> 0) requests nothing (TorchA_update.gml:61-65)
	var reqs := 0
	for i in 20:
		GameAudio._fire_req = false
		t.tick(p)
		if GameAudio._fire_req:
			reqs += 1
	check(reqs == 19 and t._fire_sound_tmr == 0, "w1c_ lit torch requests the loop 19 frames (got %d)" % reqs)
	t.free()
	# no candle + the same sword hit: cs&32 latches but does not light
	Player.items = 0
	t = _w1c_torch(int(sw.position.x), int(sw.position.y))
	t.tick(p)
	check(not t.is_lit and (t.cs & 32) != 0, "w1c_ no candle + sword hit: latched cs&32, NOT lit")
	# moving the blade off clears the latch (GOB_body_collide_pc_sword.gml:18-23)
	p.behavior = Player.Behavior.IDLE
	t.tick(p)
	check((t.cs & 32) == 0, "w1c_ sword gone -> cs &= ~32")
	t.free()
	# ver 2 torch: react_sword 0 -> sword inert even with the candle
	# (GOB_body_collide_pc_sword.gml:1-6)
	Player.items = 1
	p.behavior = Player.Behavior.STAB_STAND
	t = _w1c_torch(int(sw.position.x), int(sw.position.y), 2)
	t.tick(p)
	check(not t.is_lit and (t.cs & 32) == 0, "w1c_ ver-2 torch (react_sword 0) ignores the sword")
	t.free()
	# downstab on an unlit ver-1 torch: cs |= 32 edge -> PC_set_bounce
	# (GOB_body_collide_pc_sword.gml:65-71)
	Player.items = 0
	p.behavior = Player.Behavior.STAB_DOWN
	var sd: Rect2 = p.sword_box()
	t = _w1c_torch(int(sd.position.x), int(sd.position.y))
	p.vspd = 0
	t.tick(p)
	check((t.cs & 32) != 0 and p.vspd == Player.VSPD_BOUNCE and not t.is_lit,
		"w1c_ downstab on an unlit torch pogo-bounces the PC (no candle: unlit)")
	t.free()
	# upstab from below the torch top (pc.yt < yt false) latches; from above whiffs
	p.behavior = Player.Behavior.STAB_UP
	var su: Rect2 = p.sword_box()
	t = _w1c_torch(int(su.position.x), p.yt + 1)       # torch yt > pc.yt -> whiff (GOB_body_collide_pc_sword.gml:50-55)
	t.tick(p)
	check(t.body_hb().intersects(su) and (t.cs & 32) == 0,
		"w1c_ upstab whiffs a torch whose yt is below pc.yt")
	t.free()
	t = _w1c_torch(int(su.position.x), p.yt - 10)      # torch yt above pc.yt -> connects
	p.vspd = 0x30
	t.tick(p)
	check(t.body_hb().intersects(su) and (t.cs & 32) != 0 and p.vspd == 0,
		"w1c_ upstab into a torch above pc.yt latches cs&32 and stalls pc.vspd = 0 (GOB_body_collide_pc_sword.gml:61-64)")
	t.free()

	# PC FIRE flame (type_bits BIT_FIR1) on the BodyHB: cs |= 64, no candle needed
	Player.items = 0
	p.behavior = Player.Behavior.IDLE
	t = _w1c_torch(300, 120)
	var fl := PlayerFlame.new()
	fl.setup(304, 130, 1)    # body (298,124,12,12) overlaps
	check(t.ignition_check(p, [fl], [], [], []) and (t.cs & 64) != 0,
		"w1c_ PC FIRE flame on the BodyHB -> cs&64 lights (react_proj 2 & BIT_FIR1)")
	t.free()
	# PC sword BEAM (BIT_BEM1): react_proj 2 & 1 == 0 -> does not light
	t = _w1c_torch(300, 120)
	var bm := PlayerBeam.new()
	bm.setup(298, 120, 1)
	check(not t.ignition_check(p, [bm], [], [], []) and (t.cs & 64) == 0,
		"w1c_ PC sword beam on the BodyHB does NOT light (BIT_BEM1 vs PRJb)")
	t.free()
	fl.free()
	bm.free()

	# hostile fire (236-239) BodyHB row 48 vs the torch BodyHB
	t = _w1c_torch(200, 120)                           # HB [201,207) x [112,138)
	var hf := Projectile.make("flame1", 0, 0, 1, 512)
	hf.xl = 200; hf.yt = 128                           # HB (202,135,4,3) overlaps
	check(t.ignition_check(p, [], [hf], [], []) and (t.cs & 64) != 0,
		"w1c_ hostile Flame1 BodyHB overlap lights + other.cs |= 64 (:24)")
	t.free()
	t = _w1c_torch(200, 120)
	hf.yt = 132                                        # HB y [139,142) misses 138; xl,yt
	check(not t.ignition_check(p, [], [hf], [], []),   # still inside the old 8x16 box
		"w1c_ hostile fire whose BodyHB misses does NOT light (rect-vs-rect, not has_point)")
	t.free()
	hf.free()
	t = _w1c_torch(200, 120)
	var sp := Projectile.make("spear", 0, 0, 1, 512)
	sp.xl = 200; sp.yt = 120
	check(not t.ignition_check(p, [], [sp], [], []), "w1c_ a spear (not 236-239) does not light")
	sp.free()
	var fb := Projectile.make("flame2v1", 0, 0, 1, 512)
	fb.xl = 200; fb.yt = 120
	check(t.ignition_check(p, [], [fb], [], []), "w1c_ Flame2 (239, port flame2v1) lights")
	fb.free()
	t.free()

	# a live Blaze (obj 48) BodyHB overlap lights; a dying one does not
	t = _w1c_torch(200, 120)
	var bz := EnemyBlaze.make({}, 1)
	bz.set_combat("Blaze01", 1)                        # BodyHB row 3 (1, 8, 7, 4)
	bz.xl = 198; bz.yt = 110                           # HB (199,118,7,4) overlaps
	check(t.ignition_check(p, [], [], [bz], []), "w1c_ live Blaze (obj 48) BodyHB overlap lights")
	t.free()
	t = _w1c_torch(200, 120)
	bz.dstate = GameObj.DState.EXPLODE
	check(not t.ignition_check(p, [], [], [bz], []), "w1c_ Blaze not in state NORMAL does not light")
	t.free()
	bz.free()

	# walk-by stays method-1 only (:9): candle + overlap under STAB method -> unlit
	Player.items = 1
	Torch.lighting_method = 0
	t = _w1c_torch(200, 120)
	p.xl = 200 + 4 - (Player.WW >> 1)
	p.yt = 120 - (Player.HH >> 1)
	check(not t.ignition_check(p, [], [], [], []), "w1c_ walk-by under STAB method does not light")
	Torch.lighting_method = 1
	check(t.ignition_check(p, [], [], [], []), "w1c_ walk-by under AUTO method lights")
	t.free()
	p.free()
	Player.items = oldit
	Torch.lighting_method = oldm


# ===== W2-A: data_spin_trap rows + SpTrC (obj 208) / FiRoA (obj 217) =====
# data_spin_trap.gml:1-27: (obj, ver, x, y, [pal], [length], [dir], [dur],
# [angle mod 360]) -> ONE data_spawn_3a(rm + "_PRIO") row at the call's own
# position; args past index 8 are never read (no quest gate).
func _w2a_rows(sdb: Dictionary, sec: String, key: String) -> Array:
	var out: Array = []
	var ent: Dictionary = sdb[sec].get(key, {})
	for s in ent.get("spawns", []):
		if str(s.get("obj", "")) in ["SpTrC", "FiRoA"]:
			out.append(s)
	return out


func _w2a_spin_extraction_pins() -> void:
	print("== W2A: data_spin_trap extraction (rm_data_init_* call sites) ==")
	var f := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	var sdb: Dictionary = JSON.parse_string(f.get_as_text())
	# per-room row counts = the shipped call count per room (extracted/code):
	var want := [
		["tiles", "MazIs_219", "SpTrC", 2, "MazIs_A.gml:535-536 (_MazIs_F0)"],
		["rooms", "_MazIs_EF", "SpTrC", 3, "MazIs_A.gml:515-517 (shared tile, per-room list)"],
		["tiles", "MazIs_232", "FiRoA", 4, "MazIs_A.gml:682-685 (_MazIs_FA)"],
		["tiles", "MazIs_130", "SpTrC", 11, "MazIs_A_2.gml:78-83,86-90 (_MazIs_82)"],
		["tiles", "PalcC_020", "SpTrC", 4, "Palc_C.gml:417-418,423-424 (_PalcC_11)"],
		["tiles", "PalcE_023", "SpTrC", 4, "Palc_E.gml:774-777 (_PalcE_1D)"],
		["tiles", "PalcG_030", "FiRoA", 5, "Palc_G.gml:186-190 (_PalcG_7)"],
		["rooms", "_PalcG_56", "FiRoA", 5, "Palc_G.gml:2222-2226 (shared tile, per-room list)"],
	]
	for w in want:
		var rows := _w2a_rows(sdb, str(w[0]), str(w[1]))
		var n := 0
		for s in rows:
			if str(s.obj) == str(w[2]):
				n += 1
		check(n == int(w[3]) and rows.size() == int(w[3]),
			"w2a_ %s %s rows = %d (%s; got %d)" % [w[1], w[2], w[3], w[4], rows.size()])
	# whole file: 38 shipped calls = 24 SpTrC (5+11+4+4) + 14 FiRoA (4+10)
	var tot := {"SpTrC": 0, "FiRoA": 0}
	for sec in ["tiles", "rooms"]:
		for k in sdb[sec]:
			for s in _w2a_rows(sdb, sec, k):
				tot[str(s.obj)] += 1
	check(tot["SpTrC"] == 24 and tot["FiRoA"] == 14,
		"w2a_ all spin-trap rows: 24 SpTrC + 14 FiRoA = the 38 shipped calls (got %s)" % str(tot))
	# Palc_E.gml:769-777 order: TorchA (219) PRIO row, then the 4 traps, then
	# the PRXM Bot rows (obj 55) -- the traps keep their call position
	var pe: Array = sdb["tiles"]["PalcE_023"]["spawns"]
	check(str(pe[0].obj) == "TorchA" and str(pe[1].obj) == "SpTrC"
		and str(pe[4].obj) == "SpTrC" and str(pe[5].trigger) == "PRXM",
		"w2a_ PalcE_023 order: TorchA, SpTrC x4 (PRIO), then the PRXM rows (Palc_E.gml:769-778)")
	# Palc_E.gml:775 data_spin_trap(208, 1, 512, y3, _PI1, 6, -1, 3, _a++ * 90):
	# y3 = (row0 + 18) << 3 = 144 (row0 = 0, 256-high room), _a = 1 -> 90,
	# _PI1 = global.PI_MOB_BLU (:770)
	var r2: Dictionary = pe[2]
	check(str(r2.obj) == "SpTrC" and int(r2.id) == 208 and int(r2.ver) == 1
		and int(r2.x) == 512 and int(r2.y) == 144 and str(r2.trigger) == "PRIO"
		and str(r2.get("pal", "")) == "BLU" and int(r2.get("length", 0)) == 6
		and int(r2.get("dir", 0)) == -1 and int(r2.get("duration", 0)) == 3
		and int(r2.get("angle", -1)) == 90,
		"w2a_ Palc_E.gml:775 row = SpTrC 512,144 PRIO BLU len 6 dir -1 dur 3 angle 90")
	# MazIs_A_2.gml:79 passes "_Qualified_Quest_Nums02" as arg 9: never read
	var mz: Array = sdb["tiles"]["MazIs_130"]["spawns"]
	var m5: Dictionary = mz[5]
	check(int(m5.x) == 204 and int(m5.get("length", 0)) == 8 and not m5.has("quest"),
		"w2a_ MazIs_A_2.gml:79 row x = 124 + 80*1 = 204, len 8, NO quest field (arg 9 unread)")
	# :83 data_spin_trap(208, 1, x0, y5, _PI1, 8, 1, _DUR - 1, 180): x0 = rm_w >> 1
	# = 512 (1024-wide MazIs_130), y5 = (row0 + 16) << 3 = 384 (row0 = 32), dur 3
	var m9: Dictionary = mz[9]
	check(int(m9.x) == 512 and int(m9.y) == 384 and int(m9.get("duration", 0)) == 3,
		"w2a_ MazIs_A_2.gml:83 row x = x0 = 512, y = 384, dur = _DUR - 1 = 3")
	# FiRoA rows carry no pal (arg 4 = -1 -> data_spawn_3a.gml:30 skips it)
	var pg: Array = _w2a_rows(sdb, "tiles", "PalcG_030")
	check(not pg[0].has("pal") and int(pg[0].x) == 256 and int(pg[0].y) == 160
		and int(pg[0].get("length", 0)) == 8 and int(pg[0].get("angle", -1)) == 0,
		"w2a_ Palc_G.gml:186 row = FiRoA 256,160 (y4 = (row0+20)<<3) len 8 angle 0, no pal")


func _w2a_player(px: int, py: int) -> Player:
	var p := Player.new()
	p.xl = px
	p.yt = py
	p.ogr = 0
	p.x_scale = 1
	return p


## R-B N4/F5: a created SpTrC/FiRoA is a GOB2 (objects.json Parent chain ->
## GOB2, obj 116) and takes a dl_gob2 slot in GameObject_create.gml:101-116;
## init_vars_go_1a's -1 never survives creation. In a fresh room
## (GameObjectMgr_Room_Start.gml:58 ds_list_clear(dl_gob2)) the first GOB2
## gets index 0 -> EVEN -> collides on ODD counter1 (GO_can_collide_this_frame).
func _w2a_slot(t: GameObj, oname: String) -> void:
	GameObj.go_mgr_room_start()
	GameObj.gm_slot_register(t, oname)


func _w2a_trap(row: Dictionary) -> SpinTrap:
	var t := SpinTrap.from_spawn(row, "SpTrC", 1) as SpinTrap
	t.solid_w = 96                                     # PalcE_023: 768x256
	t.solid_h = 32
	t.place_px(int(row.x), int(row.y))
	_w2a_slot(t, "SpTrC")
	return t


func _w2a_spin_trap_pins() -> void:
	print("== W2A: SpTrC SpikeTrapC_init2/update/draw + BodyHB 81-84 ==")
	var old_view := [GmView.xl, GmView.yt, GmView.rm_w, GmView.rm_h, GmView.rm_pages_y,
		GmView.view_y_page_min, GmView.view_y_page_max]
	# the GM view for these pins: a 768x256 room (PalcE_023), view at (144, 0)
	GmView.room_start(768, 256, 0)
	GmView.set_camera_xy(144, 0)
	var old_c := GameObj.gcounter1
	var old_hp := Player.hp
	var old_lif := Player.level_lif
	var old_it := Player.items
	var old_sa := Player.spells_active
	Player.level_lif = 1
	Player.items = 0
	Player.spells_active = 0
	# Palc_E.gml:776 data_spin_trap(208, 1, 384, y4=160, _PI1, 7, 1, 4, 2 * 90)
	var row := {"obj": "SpTrC", "x": 384, "y": 160, "pal": "BLU", "length": 7,
		"dir": 1, "duration": 4, "angle": 180}
	check(SpinTrap.from_spawn(row, "SpTrC", 1) is SpinTrap
		and SpinTrap.from_spawn(row, "FiRoA", 1) is FireRope,
		"w2a_ from_spawn: SpTrC -> SpinTrap, FiRoA -> FireRope")
	var t := _w2a_trap(row)
	# init2:27 SPEED1 = 360 / 4 / 60 = 1.5; :29 len = (7 << 3) + 8 = 64 at 180:
	# x = 384 + round(64 * cos 180) = 320, y = 160 + round(-64 * sin 180) = 160
	check(t.speed1 == 1.5 and t.gx == 320 and t.gy == 160 and t.xl == 312 and t.yt == 152,
		"w2a_ SpTrC spawn: speed1 1.5, ball centre (320,160) = pivot + 64 at 180 deg")
	check(t._mob_idx == "BLU" and t.body_hb_base == 81 and t.attack_level == 3
		and t.react_sword == 0xFF00,
		"w2a_ SpTrC palette = row _pal_idx BLU (create_3a); BodyHB_IDX 81, atk 3, SWDc 0xFF00")
	var far := _w2a_player(700, 0)
	t.tick(far)
	# update:2-5 places at the OLD angle, then angle = (180 - 1.5 + 360) mod 360
	check(t.gx == 320 and t.gy == 160 and t.angle == 178.5,
		"w2a_ tick 1: ball still at 180 deg (placed before the step), angle 178.5")
	for i in 59:
		t.tick(far)
	# after 60 ticks angle = 180 - 60 * 1.5 = 90 exactly; chain links use it:
	# link i = (384 + round(8i cos 90), 160 + round(-8i sin 90)) = (384, 160 - 8i)
	check(t.angle == 90.0 and t.chain_link_pos(7) == Vector2i(384, 104)
		and t.chain_link_pos(0) == Vector2i(384, 160),
		"w2a_ 60 ticks: angle 90; chain link 7 (384,104), link 0 at the pivot")
	t.tick(far)
	# tick 61 places the ball at angle 90: (384, 160 - 64) = (384, 96)
	check(t.gx == 384 and t.gy == 96 and t.angle == 88.5,
		"w2a_ tick 61: ball (384,96) at 90 deg -- one step behind the chain (88.5)")
	t.free()
	# wrap: dir -1, dur 3 -> speed1 2.0, angle 270 -> after 45 ticks 270 + 90 =
	# 360 -> (360 + 360) mod 360 = 0 (update:4-5)
	var tw := _w2a_trap({"x": 512, "y": 144, "pal": "BLU", "length": 6, "dir": -1,
		"duration": 3, "angle": 270})
	for i in 45:
		tw.tick(far)
	check(tw.speed1 == 2.0 and tw.angle == 0.0, "w2a_ SpTrC dir -1 wraps 360 -> 0 via (a + 360) mod 360")
	tw.free()
	far.free()

	# BodyHB quadrant (update:7-10): 81 + (x >= pc.x) + (y >= pc.y) + both;
	# pc.x = xl + 8, pc.y = yt + 16. Ball centre (320,160) on tick 1.
	var cases := [[300 - 8, 150 - 16, 84], [340 - 8, 170 - 16, 81],
		[300 - 8, 170 - 16, 82], [340 - 8, 150 - 16, 82]]
	for c in cases:
		var tq := _w2a_trap(row)
		var pq := _w2a_player(int(c[0]), int(c[1]))
		GameObj.gcounter1 = 1                          # no-collide frame for idx -1
		tq.tick(pq)
		check(tq.body_hb_idx == int(c[2]),
			"w2a_ PC centre (%d,%d) vs ball (320,160) -> BodyHB %d (row 83 unreachable)"
			% [int(c[0]) + 8, int(c[1]) + 16, int(c[2])])
		pq.free()
		tq.free()
	# rows 81/84 = radius-5 circles at (xl+7, yt+7) / (xl+8, yt+8)
	# (init_body_hb_data.gml:208-234)
	var tc := _w2a_trap(row)
	tc.body_hb_idx = 84
	var c84 := tc.body_circle()
	tc.body_hb_idx = 81
	var c81 := tc.body_circle()
	check(c84 == [320, 160, 5] and c81 == [319, 159, 5],
		"w2a_ BodyHB 84 = circle (320,160) r5, 81 = (319,159) r5 at xl/yt (312,152)")
	tc.free()

	# damage: PC BodyHB row 26 = (xl+1, yt, 14, 30) (init_body_hb_data.gml:116-119,
	# HB_ADJ_W/H = 1) at xl 310, yt 140 contains the circle centre -> rectInCirc
	# rc == 17. The trap's dl_gob2 slot is 0 (_w2a_slot): even update_idx ->
	# `!(idx & 1) && (counter1 & 1)` -> collides on ODD counter1
	# (GO_can_collide_this_frame.gml). atk 3 at level_lif 1 =
	# dg_enemy_damage(0, 3) = 48 (data_stat_damage.gml:29).
	var td := _w2a_trap(row)
	check(td.update_idx == 0, "rb_ a created SpTrC takes dl_gob2 slot 0 in a fresh room (got %d)" % td.update_idx)
	var pd := _w2a_player(310, 140)
	Player.hp = 192
	GameObj.gcounter1 = 1
	td.tick(pd)
	check((td.cs & 16) != 0 and Player.hp == 144 and pd.iframes_timer > 0,
		"w2a_ SpTrC body touch on a collide frame (slot 0, odd counter1): cs|16, PC hp -48 (atk 3, lif 1)")
	pd.free()
	td.free()
	td = _w2a_trap(row)
	pd = _w2a_player(310, 140)
	Player.hp = 192
	GameObj.gcounter1 = 0
	td.tick(pd)
	check((td.cs & 16) == 0 and Player.hp == 192,
		"w2a_ same overlap on the off-parity frame (even counter1): no cs|16, no damage")
	pd.free()
	td.free()
	# off-screen: every horizontal ocs bit set -> ocsHV1 false -> no GOB_update_2a
	td = _w2a_trap(row)
	GmView.set_camera_xy(1000, 0)
	pd = _w2a_player(310, 140)
	Player.hp = 192
	GameObj.gcounter1 = 1                              # the collide parity for slot 0
	td.tick(pd)
	check((td.ocs & 31) == 31 and (td.cs & 16) == 0 and Player.hp == 192,
		"w2a_ ball off the view (ocs&31 == 31): no body collision")
	pd.free()
	td.free()
	GmView.set_camera_xy(144, 0)

	# sword clank (GOB_body_collide_pc_sword.gml:25-36 -> pc_sword_colliding_
	# solid_body.gml): stand stab at xl 290 -> SwordHB = (pc.x + 15 - 7, yt + 7,
	# 15, 4) = (306, 153, 15, 4); quadrant 82 -> circle (320,159) r5;
	# rc = 1 + 32 -> rectInRect((315,154,10,10), blade) hits. Clank: PC pushed
	# 4 away (hspd (-4)&255 = 252), g.control1_timer = 24, GO pushback +12.
	var ts := _w2a_trap(row)
	var ps := _w2a_player(290, 146)
	ps.behavior = Player.Behavior.STAB_STAND
	check(ps.sword_box() == Rect2(306, 153, 15, 4), "w2a_ clank fixture blade = (306,153,15,4)")
	Player.hp = 192
	GameObj.gcounter1 = 0
	ts.tick(ps)
	check(ts.body_hb_idx == 82 and ts.pc_sword_collided_solid_body and ps.hspd == 252
		and ps.control1_timer == 24 and ts.hspd_pushback == 12 and Player.hp == 192,
		"w2a_ stab on the ball clanks: PC hspd 252, control1 24, GO pushback 12, no damage")
	ps.control1_timer = 0
	ps.hspd = 0
	ts.tick(ps)
	check(ts.pc_sword_collided_solid_body and ps.control1_timer == 24 and ps.hspd == 252,
		"w2a_ clank repeats every overlapping frame (no latch on the solid-body path)")
	ps.free()
	ts.free()
	GmView.xl = int(old_view[0]); GmView.yt = int(old_view[1])
	GmView.rm_w = int(old_view[2]); GmView.rm_h = int(old_view[3])
	GmView.rm_pages_y = int(old_view[4]); GmView.view_y_page_min = int(old_view[5])
	GmView.view_y_page_max = int(old_view[6])
	GameObj.gcounter1 = old_c
	Player.hp = old_hp
	Player.level_lif = old_lif
	Player.items = old_it
	Player.spells_active = old_sa


func _w2a_rope(row: Dictionary) -> FireRope:
	var r := FireRope.from_spawn(row, "FiRoA", 1) as FireRope
	r.place_px(int(row.x), int(row.y))
	_w2a_slot(r, "FiRoA")
	return r


func _w2a_fire_rope_pins() -> void:
	print("== W2A: FiRoA FireRope_init2/update + colliding_FireRope + torch ignition ==")
	var old_c := GameObj.gcounter1
	var old_hp := Player.hp
	var old_lif := Player.level_lif
	var old_it := Player.items
	var old_sa := Player.spells_active
	Player.level_lif = 1
	Player.items = 0
	Player.spells_active = 0
	# Palc_G.gml:186 data_spin_trap(217, 1, 256, y4=160, -1, 8, 1, 4, 0)
	var row := {"obj": "FiRoA", "x": 256, "y": 160, "length": 8, "dir": 1,
		"duration": 4, "angle": 0}
	var r := _w2a_rope(row)
	# init2:30-32: speed1 = 1.5; tip at len 8 << 3 = 64, angle 0 -> (320, 160)
	check(r.speed1 == 1.5 and r.gx == 320 and r.gy == 160 and r._mob_idx == "ORG"
		and r.attack_level == 3 and r.body_box().size == Vector2.ZERO
		and r.is_in_group(Torch.FIRE_ROPE_GROUP),
		"w2a_ FiRoA spawn: speed1 1.5, tip (320,160), ORG, atk 3, no BodyHB, fire_ropes group")
	var far := _w2a_player(700, 0)
	GameObj.gcounter1 = 1
	r.tick(far)
	check(r.angle == 358.5, "w2a_ FiRoA tick 1: 0 - 1.5 <= 0 -> +360 = 358.5 (update:5-8)")
	for i in 59:
		r.tick(far)
	# 60 ticks: 360 - 90 = 270; fireball i = (256 + round(8i cos 270),
	# 160 + round(-8i sin 270)) = (256, 160 + 8i)
	check(r.angle == 270.0 and r.fireball_pos(7) == Vector2i(256, 216)
		and r.fireball_pos(0) == Vector2i(256, 160),
		"w2a_ FiRoA 60 ticks: angle 270, fireball 7 at (256,216), 0 at the pivot")
	# colliding_FireRope: rectInRect(box, fireball, 1, 1) -- strict overlap
	check(r.colliding_FireRope(250, 210, 10, 10) and not r.colliding_FireRope(257, 217, 4, 4),
		"w2a_ colliding_FireRope: box over (256,216) hits; box from (257,217) misses")
	r.free()
	# angle reaching exactly 0 takes the `<= 0` leg: 90 - 60 * 1.5 = 0 -> 360
	var r0 := _w2a_rope({"x": 256, "y": 144, "length": 8, "dir": 1, "duration": 4, "angle": 90})
	for i in 60:
		r0.tick(far)
	check(r0.angle == 360.0, "w2a_ FiRoA angle hitting 0 becomes 360 (not wrapped to 0)")
	r0.free()
	far.free()

	# contact damage: a still rope (dir 0 -> sign 0, update:1 skips motion) at
	# angle 270 -> fireballs (256, 160 + 8i); PC BodyHB (251,170,14,30) holds
	# (256,184). Collide frame (dl_gob2 slot 0 -> even -> odd counter1): hp -48.
	var still := {"x": 256, "y": 160, "length": 8, "dir": 0, "duration": 4, "angle": 270}
	var rs := _w2a_rope(still)
	check(rs.update_idx == 0, "rb_ a created FiRoA takes dl_gob2 slot 0 in a fresh room (got %d)" % rs.update_idx)
	var pd := _w2a_player(250, 170)
	Player.hp = 192
	GameObj.gcounter1 = 1
	rs.tick(pd)
	check((rs.cs & 16) != 0 and Player.hp == 144, "w2a_ FiRoA fireball in the PC BodyHB: cs|16, hp -48")
	pd.free()
	pd = _w2a_player(250, 170)
	Player.hp = 192
	GameObj.gcounter1 = 0
	rs.tick(pd)
	check((rs.cs & 16) == 0 and Player.hp == 192,
		"w2a_ FiRoA off-parity frame: cs &= ~16, no damage (update:16-20)")
	pd.free()

	# torch ignition (TorchA_update.gml:30-40): torch BodyHB (x+1, y-8, 6, 26)
	# at (253,190) = (254,182,6,26) holds fireball (256,200)
	var p := _w2a_player(0, 0)
	var t := _w1c_torch(253, 190)
	check(t.ignition_check(p, [], [], [], [rs]), "w2a_ FiRoA fireball inside the torch BodyHB lights it")
	t.free()
	t = _w1c_torch(300, 190)
	check(not t.ignition_check(p, [], [], [], [rs]), "w2a_ torch clear of every fireball stays unlit")
	t.free()
	rs.dstate = GameObj.DState.EXPLODE
	t = _w1c_torch(253, 190)
	check(not t.ignition_check(p, [], [], [], [rs]), "w2a_ a rope not in state NORMAL does not light")
	t.free()
	rs.free()
	p.free()
	GameObj.gcounter1 = old_c
	Player.hp = old_hp
	Player.level_lif = old_lif
	Player.items = old_it
	Player.spells_active = old_sa


## A -s probe runs before the tree is live, so the NPC's call_group never
## reaches a window: hand the window what the merchant asked for (the same
## text + DIALOGUE3 flag), once per request.
func _mb_sync(db: DialogueBox, m: NpcMerchant) -> void:
	if m.open_count == int(m.get_meta("_probe_seen", 0)):
		return
	m.set_meta("_probe_seen", m.open_count)
	if m.last_choice:
		db.open_choice(m.last_text, "TOEND")
	else:
		db.open_text(m.last_text, "TOEND")


## H2 (Wave 4): the offering NPCs. NPC_D (NPC_D_init2 / NPC_D_update) and
## NPC_B (NPC_B_init / NPC_B_update / _update_1 / _draw), plus the LoDoA ver-3
## `counter = -1` signal and the pc_lock bitfield gates. Literals from the GML.
func _h2_merchant_checks() -> void:
	print("")
	print("== H2: NPC_D map merchant / NPC_B game host / LoDoA -1 / pc_lock bits ==")
	var q_save: Dictionary = SaveGame.quests.duplicate(true)
	var xp_save := [Player.xp, Player.xp_drain]
	var gc_save := GameObj.gcounter1
	var held_save := GameInput.held
	SaveGame.quests.clear()
	var W := 64
	var H := 32                                 # rm_row0 = rm_rows - 32 = 0
	var g := PackedInt32Array()
	g.resize(W * H)
	g.fill(0)
	for x in W:
		g[28 * W + x] = 1                       # floor top y = 224
	var stub := MerchantMainStub.new()
	stub.current_room = "_TownA_88"
	get_root().add_child(stub)
	var db := DialogueBox.new()
	get_root().add_child(db)
	var pl := Player.new()
	pl.solid = g
	pl.solid_w = W
	pl.solid_h = H
	pl.ogr = 0
	stub.player = pl

	# ---- NPC_D ver 1 (_TownA_88, DK0D00): price, offer, LOWP, decline, pay
	var nd := NPC.make("NPC_D", "TownA_087", 1, "0D_00_", "", 1)
	nd.solid = g
	nd.solid_w = W
	nd.solid_h = H
	stub.add_child(nd)
	var md: NpcMerchant = nd.merchant
	check(md != null and md.cost == 5000 and md.cost2 == 2500 and md.cost3 == 1250,
		"md_ v1 Product1_COST 5000, COST2 max(20, 5000>>1) 2500, COST3 max(10, 2500>>1) 1250 (NPC_D_init2:13-32)")
	md.tick(pl)                                 # first step: init2 work
	var door: LockedDoor = md.door
	check(md.merchant_num == 1 and md.paid_key == "_Merchant0101_Paid"
		and md.declined_key == "_Merchant01_OfferDeclined",
		"md_ _TownA_88 = Merchant 01 (data_spawn order); keys _Merchant0101_Paid / _Merchant01_OfferDeclined (init2:46-59)")
	check(door != null and door.ver == 3 and door.xl == (37 << 3) + 4
		and door.yt == 224 - 48 and door.get_index() < nd.get_index(),
		"md_ unpaid: LoDoA ver 3 at ((37<<3)+4, (row0+22)<<3), ground-snapped, stepped before the NPC (init2:65-71)")
	check(md.can_talk() and nd.can_talk(pl), "md_ IDLE1: NPC_update_2 runs (NPC_D_update:6-9)")
	nd.talk(pl)
	_mb_sync(db, md)
	check(md.sub_state == NpcMerchant.DSt.OFFER and db.is_open and db._dialogue3
		and db._raw == "GREAT DEAL<FOR THIS<MAP! ONLY<5000-P." and not md.can_talk(),
		"md_ talk: page A with Product1_cost before -P, as gui_state_DIALOGUE3; OFFER gates talk (:13-59)")
	Player.xp = 4999
	Player.xp_drain = 0
	DialogueBox.cursor_option = GameInput.L
	md.tick(pl)
	check(md.sub_state == NpcMerchant.DSt.OFFER, "md_ OFFER waits while the box is up (gui_state != NONE, :74-77)")
	db.close()
	md.tick(pl)
	_mb_sync(db, md)
	check(md.sub_state == NpcMerchant.DSt.LOWP and db.is_open and db._raw == "YOU DONT<HAVE<ENOUGH P!"
		and not db._dialogue3 and Player.xp_drain == 0,
		"md_ YES with xp < cost: page B, LOWP, nothing drained (:91-99)")
	db.close()
	md.tick(pl)
	check(md.sub_state == NpcMerchant.DSt.IDLE1, "md_ LOWP: box gone -> pc_lock 0, IDLE1 (:109-122)")
	nd._talking = false
	nd.talk(pl)
	_mb_sync(db, md)
	DialogueBox.cursor_option = GameInput.R
	db.close()
	md.tick(pl)
	check(md.sub_state == NpcMerchant.DSt.IDLE1
		and int(SaveGame.quests.get("_Merchant01_OfferDeclined_Count", 0)) == 1,
		"md_ NO: _OfferDeclined_Count + 1, IDLE1 (:101-107)")
	SaveGame.quests["_Merchant01_OfferDeclined_Count"] = 8
	nd._talking = false
	nd.talk(pl)
	_mb_sync(db, md)
	check(db._raw == "YOURE A<TOUGH SELL>HOW ABOUT<2500-P?" and md.cur_cost == 2500,
		"md_ 8 declines: page E at COST2 (:21-25)")
	db.close()
	md.tick(pl)                                 # (cursor R) -> declined 9, IDLE1
	SaveGame.quests["_Merchant01_OfferDeclined_Count"] = 16
	nd._talking = false
	nd.talk(pl)
	_mb_sync(db, md)
	check(md.dialogue_ver == "E" and md.cur_cost == 2500,
		"md_ 16 declines still page E: the >= 16 page-F arm sits behind >= 8 (dead, :21-30)")
	Player.xp = 3000
	DialogueBox.cursor_option = GameInput.L
	db.close()
	md.tick(pl)
	check(Player.xp_drain == 2500 and pl.pc_lock and pl.pc_lock_bits == 16777215
		and int(SaveGame.quests.get("_Merchant0101_Paid", 0)) == 1
		and door.counter == -1 and md.sub_state == NpcMerchant.DSt.UNLOCK,
		"md_ YES, xp >= cost: xpDrain += cost, pc_lock 16777215, Paid 1, LoDoA counter -1, UNLOCK (:79-90)")
	pl.xl = 40                                  # not touching the door
	door.tick(pl)
	check(door.counter == 1 and not door.opened,
		"md_ the door turns -1 into 1 at ITS OWN update (-1 is falsy for :2; case 3 :91-96)")
	var ld_n := 1
	var ld_lock17 := false
	while not door.opened and ld_n < 40:
		ld_lock17 = pl.pc_lock
		door.tick(pl)
		ld_n += 1
	check(ld_n == 18, "md_ the door is gone (state 0) on its 18th update: -1->1, then counter 2..18 (:2-31)")
	check(ld_lock17 and not pl.pc_lock,
		"md_ the ceremony end clears g.pc_lock = 0 unconditionally -- the merchant's lock too (LockedDoor_update:15)")
	GameObj.gcounter1 = 1
	md.tick(pl)
	var unl_a := md.sub_state == NpcMerchant.DSt.UNLOCK and not pl.pc_lock
	GameObj.gcounter1 = 4
	md.tick(pl)
	var unl_b := md.sub_state == NpcMerchant.DSt.UNLOCK
	GameObj.gcounter1 = 5
	md.tick(pl)
	check(unl_a and unl_b and md.sub_state == NpcMerchant.DSt.IDLE2 and not pl.pc_lock,
		"md_ instance_exists(LoDoA) until the counter1&3 dl_gob2 trim (the NPC steps first); then pc_lock 0, IDLE2 (:123-135)")
	# Merchant_update_1.gml:2-5 (run while !is_talking): every 64th counter1
	# the NPC turns to the PC; dir_to_pc.gml: xl < pc.xl -> 1, else -1
	nd._talking = false
	pl.xl = nd.xl + 40
	nd.facing = -1
	GameObj.gcounter1 = 65
	md.tick(pl)
	var mf_off := nd.facing == -1
	GameObj.gcounter1 = 64
	nd._talking = true
	md.tick(pl)
	var mf_talk := nd.facing == -1
	nd._talking = false
	md.tick(pl)
	var mf_on := nd.facing == 1
	pl.xl = nd.xl
	GameObj.gcounter1 = 128
	md.tick(pl)
	check(mf_off and mf_talk and mf_on and nd.facing == -1,
		"md_ re-face to the PC only on counter1 & 63 == 0 and not while talking; a tie faces -1 (Merchant_update_1:2-5, dir_to_pc)")
	md.tick(pl)                                 # IDLE2 arm: dialogue_ver C
	nd._talking = false
	nd.talk(pl)
	_mb_sync(db, md)
	check(db._raw == "I HAVE<NOTHING<LEFT TO<OFFER YOU." and not db._dialogue3,
		"md_ paid: page C, a plain box (:136-142)")
	db.close()
	var nd2 := NPC.make("NPC_D", "TownA_087", 1, "0D_00_", "", 1)
	nd2.solid = g
	nd2.solid_w = W
	nd2.solid_h = H
	stub.add_child(nd2)
	nd2.merchant.tick(pl)
	check(nd2.merchant.sub_state == NpcMerchant.DSt.IDLE2 and nd2.merchant.door == null,
		"md_ re-entry when Paid: IDLE2, no door (init2:60-64)")
	var nd3 := NPC.make("NPC_D", "TownA_087", 1, "0D_01_", "", 2)
	check(nd3.merchant.cost == 2000 and nd3.merchant.cost2 == 1000 and nd3.merchant.cost3 == 500,
		"md_ v2 Product1_COST 2000 -> COST2 1000, COST3 500 (init2:22-32)")
	nd3.free()

	# ---- LoDoA -1 with the PC touching: push back, freeze, sound (:35-49, :103-108)
	var gd := PackedInt32Array()
	gd.resize(W * H)
	gd.fill(0)
	for x in W:
		gd[28 * W + x] = 1
	var dt := LockedDoor.new()
	dt.ver = 3
	dt.solid = gd
	dt.solid_w = W
	stub.add_child(dt)
	dt.place_px(200, 160)
	var pt := Player.new()
	pt.solid = gd
	pt.solid_w = W
	pt.solid_h = H
	pt.xl = 200 - Player.WW + 2
	pt.yt = 224 - Player.HH
	pt.hspd = 16
	dt.counter = -1
	GmView.xl = 0
	GmView.yt = 0
	GameObj.gcounter1 = 0
	dt.tick(pt)
	check(dt.counter == 1 and pt.pc_lock and pt.hspd == 0,
		"ld_ ver 3 counter -1 with the PC in contact: counter 1, hspd/vspd 0, g.pc_lock 16777215 (:91-108)")
	# :38-41 the contact push-back skips pc_is_fairy() = !pc_is_cucco() &&
	# spells_active & 8; with mod_PC_CUCCO_1 on bit 8 is the cucco, so the
	# chicken is still pushed (closed ver-3 door, counter 0)
	var sa_save := Player.spells_active
	var dt2 := LockedDoor.new()
	dt2.ver = 3
	dt2.solid = gd
	dt2.solid_w = W
	stub.add_child(dt2)
	dt2.place_px(400, 160)
	pt.pc_lock = false
	pt.xl = 400 - Player.WW + 2
	pt.hspd = 0
	Player.spells_active = 8
	var fy_8 := LockedDoor.pc_is_fairy()
	dt2.tick(pt)
	var fy_push := pt.hspd == (256 - 4)          # pushed left: (4 * -1) & 255
	Player.spells_active = 0
	check(Player.MOD_PC_CUCCO_1 and not fy_8 and not LockedDoor.pc_is_fairy() and fy_push,
		"ld_ pc_is_fairy() is false under mod_PC_CUCCO_1 (bit 8 = cucco), so the contact push-back runs (:38-41)")
	Player.spells_active = sa_save

	# ---- pc_lock bits (the minigame mask 16777215 ^ 48)
	var pb := Player.new()
	pb.solid = g
	pb.solid_w = W
	pb.solid_h = H
	pb.ogr = 0
	pb.pc_lock_bits = 16777215 ^ 48
	check(not pb.pc_lock, "pl_ a partial mask is not the full lock (PC_update_1:224 tests == 16777215)")
	GameInput.held = GameInput.R
	pb._read_pad()
	pb.hspd = 0
	pb._update_horizontal()
	var h_locked := pb.hspd
	pb.pc_lock_bits = 0
	pb._update_horizontal()
	check(h_locked == 0 and pb.hspd != 0,
		"pl_ bit 1 blocks horizontal input (PC_update_horizontal:7); free, the same input moves")
	GameInput.held = 0
	pb.pc_lock_bits = 16777215 ^ 48
	pb.jump_tokens = 1
	pb.vspd = 0
	GameInput.jump_pressed = true
	pb._set_jump(0)
	check(pb.vspd == 0, "pl_ bits 2|4 block the jump (PC_set_jump:1)")
	GameInput.jump_pressed = false
	GameInput.attack_pressed = true
	pb.attack_phase = 0
	pb._update_attack_1()
	var atk_ok := pb.attack_phase == 1
	pb.attack_phase = 0
	pb.pc_lock_bits = 16777215
	pb._update_attack_1()
	GameInput.attack_pressed = false
	check(atk_ok and pb.attack_phase == 0,
		"pl_ pc_allow 48 keeps the stand stab; bit 16 blocks it (PC_update_attack_1:6-9)")
	pb.pc_lock = false
	check(pb.pc_lock_bits == 0, "pl_ g.pc_lock = 0 clears every bit")

	# ---- NPC_B ver 1 (_TownA_90, DK0B00): prizes, offer, minigame, result
	stub.current_room = "_TownA_90"
	var gb := PackedInt32Array()
	gb.resize(W * H)
	gb.fill(0)
	for x in W:
		gb[10 * W + x] = 1                      # the shelf row (row0 + 10)
		gb[28 * W + x] = 1
	var tw := TileWorld.new()
	tw.solid = gb
	tw.w = W
	tw.h = H
	stub.world = tw
	pl.solid = gb
	var hc := ItemPickup.make("ItmB0", 1)       # the room's own item, data x 56
	hc.spawn_i = -1
	stub.add_child(hc)
	hc.place_px(56, 64)
	var nb := NPC.make("NPC_B", "TownA_255", 1, "0B_00_", "", 1)
	nb.solid = gb
	nb.solid_w = W
	nb.solid_h = H
	nb.yt = (20 << 3) - 16
	stub.add_child(nb)
	nb.material = Palette.mob_material("RED")    # PI_MOB_RED (spawn _PI)
	var mb: NpcMerchant = nb.merchant
	mb.tick(pl)                                 # init: the shelf
	var nb_to = (nb.material as ShaderMaterial).get_shader_parameter("c_to")
	check(nb_to is PackedColorArray and (nb_to as PackedColorArray)[2] == Color("#402C00")
		and nb.material != Palette.mob_material("RED"),
		"mb_ change_pal: the B slot -> C_YLW4 11328 = #402C00 on a private copy (NPC_B_init:99-100, p_init:87)")
	var prize_xy: Array = []
	for c in stub.get_children():
		if c is ItemPickup:
			prize_xy.append([(c as ItemPickup).obj_name, int(c.position.x), int(c.position.y)])
	check(mb.game_cost == 60 and mb.points_prize == [0, 2, 4],
		"mb_ v1 COST 60; POINTS_PRIZE 0 / 2 / max(0+4, 2+2) = 4 (NPC_B_init:57-59, :98)")
	check(prize_xy.has(["ItmB0", 56, 64]) and prize_xy.has(["ItmF0", 148, 64])
		and prize_xy.has(["ItmF0", 236, 64]) and prize_xy.size() == 3,
		"mb_ prizes centred in 6-column areas 5 / 16 / 27 at y (row0+8)<<3: 56 (16 px), 148, 236 (8 px) (init:30-97)")
	nb.talk(pl)
	_mb_sync(db, mb)
	check(mb.sub_state == NpcMerchant.BSt.OFFER and db._dialogue3 and db._raw == "60-P TO<PLAY<TARGET<GAME.",
		"mb_ talk: COST glued before page A (update_Dialogue:207-212) as DIALOGUE3 (NPC_B_update:26-40)")
	Player.xp = 100
	Player.xp_drain = 0
	DialogueBox.cursor_option = GameInput.L
	db.close()
	var q_peel: Dictionary = SaveGame.quests.duplicate(true)
	mb.tick(pl)
	var mgi: MiniGameA = mb.minigame_inst
	check(Player.xp_drain == 60 and mb.sub_state == NpcMerchant.BSt.GAME and mgi != null
		and mgi.get_parent() == stub and mgi.stand_x == 512,
		"mb_ YES: xpDrain += 60, GameObject_create(MINIGAME_X - 8 = 504) -> x = 504 + 8 = PC_START_GAME_X 512, GAME (:52-87)")
	SaveGame.quests = q_peel
	mgi.sub_state = MiniGameA.Sub.NPC1
	mgi.timer = 0
	mgi.points_max = 30
	var pz: Array = []
	for pts in [30, 28, 27, 26, 25]:
		mb.sub_state = NpcMerchant.BSt.GAME
		mgi.points = pts
		mb.tick(pl)
		_mb_sync(db, mb)
		pz.append([mb.prize_num, mb.dialogue_ver])
		db.close()
	check(pz == [[1, "C"], [2, "C"], [3, "C"], [3, "C"], [0, "D"]],
		"mb_ prize: points >= max-0 -> 1, >= max-2 -> 2, >= max-4 -> 3, else page D (:193-224)")
	mgi.sub_state = MiniGameA.Sub.NPC1
	db.open_text("WELL DONE!<HERE IS<YOUR PRIZE", "TOEND")
	mgi.tick(pl)
	var waited := mgi.sub_state == MiniGameA.Sub.NPC1
	db.close()
	mgi.tick(pl)
	check(waited and mgi.sub_state == MiniGameA.Sub.END1,
		"mg_ NPC1 waits for the host's box (gui_state NONE) before END1 (MiniGameA_update:192-203)")
	mgi.tick(pl)
	check(mgi.done and not pl.pc_lock and pl.pc_lock_bits == 0,
		"mg_ END1: g.pc_lock = 0 (:204-217)")
	mb.sub_state = NpcMerchant.BSt.RESULT
	mb.prize_num = 2
	mb.tick(pl)
	var shelf: Array = []
	for cx in range(15, 23):
		shelf.append(gb[10 * W + cx])
	check(shelf == [1, 0, 0, 0, 0, 0, 0, 1] and mb.sub_state == NpcMerchant.BSt.DONE,
		"mb_ prize 2: tile_change_1a clears the 6 shelf solids cols 16..21 at row0+10, DONE (:272-304)")
	mb.tick(pl)
	nb._talking = false
	nb.talk(pl)
	_mb_sync(db, mb)
	check(db._raw == "COME BACK<ANY TIME!" and not db._dialogue3, "mb_ DONE: page E (:305-312)")
	db.close()

	# ---- NPC_B ver 3 (_TownA_91, DK0B01): the climb
	var stub3 := MerchantMainStub.new()
	stub3.current_room = "_TownA_91"
	get_root().add_child(stub3)
	var W3 := 64
	var H3 := 128
	var g3 := PackedInt32Array()
	g3.resize(W3 * H3)
	g3.fill(0)
	var pl3 := Player.new()
	pl3.solid = g3
	pl3.solid_w = W3
	pl3.solid_h = H3
	pl3.ogr = 0
	stub3.player = pl3
	var n3 := NPC.make("NPC_B", "TownA_252", 1, "0B_01_", "", 3)
	n3.solid = g3
	n3.solid_w = W3
	n3.solid_h = H3
	stub3.add_child(n3)
	var m3: NpcMerchant = n3.merchant
	m3.tick(pl3)
	var top_item: ItemPickup = null
	for c in stub3.get_children():
		if c is ItemPickup:
			top_item = c
	check(m3.game_cost == 80 and top_item != null and top_item.obj_name == "ItmF0" and top_item.ver == 5
		and int(top_item.position.x) == 440 and int(top_item.position.y) == 112,
		"m3_ v3 COST 80; an itemless room gets ItmF0 ver 5 at (440, 112) (NPC_B_init:118-122)")
	n3.talk(pl3)
	_mb_sync(db, m3)
	Player.xp = 100
	Player.xp_drain = 0
	DialogueBox.cursor_option = GameInput.L
	db.close()
	m3.tick(pl3)
	var v3_unlock := m3.sub_state == NpcMerchant.BSt.UNLOCK and Player.xp_drain == 80
	m3.tick(pl3)
	check(v3_unlock and m3.sub_state == NpcMerchant.BSt.WALK_PC,
		"m3_ YES: xpDrain 80, UNLOCK; _TownA_91 has no LoDoA -> WALK_PC next step (:52-77, :114-126)")
	m3.tick(pl3)                                # grounded -> timer 1, PRE_GAME1
	m3.tick(pl3)                                # timer 1 -> 0, PRE_GAME1 arm
	check(m3.sub_state == NpcMerchant.BSt.PRE_GAME2 and m3.minigame_timer == 3599
		and m3.timer_can_draw and m3.timer_text() == "060" and stub3.stopped > 0,
		"m3_ PRE_GAME1: Minigame_timer = DUR1 - 1 = 3599 -> HUD (3599+60) div 60 = '060'; music stops (:140-155)")
	var g3n := 0
	while m3.sub_state != NpcMerchant.BSt.GAME and g3n < 2000:
		m3.tick(pl3)
		g3n += 1
	var bl_xy: Array = []
	for c in stub3.get_children():
		if c is EnemyBumper:
			bl_xy.append(Vector2i((c as EnemyBumper).xl, (c as EnemyBumper).yt))
	var bl_want := [Vector2i(352, 888), Vector2i(352, 752), Vector2i(296, 616), Vector2i(320, 480),
		Vector2i(288, 352), Vector2i(352, 280), Vector2i(312, 168)]
	var bl_all := bl_xy.size() == 7
	for v in bl_want:
		bl_all = bl_all and bl_xy.has(v)
	check(m3.sub_state == NpcMerchant.BSt.GAME and bl_all and stub3.played.has("_Minigame01"),
		"m3_ PRE_GAME2: 7 Bloobies at \"6F2C5E2C4D253C282C24232C1527\" (row, clm) << 3; game music (:156-184)")
	check(m3.timer_text() != "000" and MiniGameA.SND_GAME_START == "_Encounter_Enter",
		"m3_ the clock runs during the fanfare (:10-23)")
	pl3.xl = 392 - Player.WW
	pl3.yt = 128 - Player.HH
	pl3.ogr = 0
	m3.tick(pl3)
	check(m3.prize_num == 1 and m3.sub_state == NpcMerchant.BSt.POST_GAME1,
		"m3_ grounded with xr >= 392 and yb <= 128 -> prize 1, POST_GAME1 (NPC_B_update_1)")
	m3.sub_state = NpcMerchant.BSt.GAME
	m3.prize_num = 0
	pl3.xl = 40
	m3.minigame_timer = 1
	m3.tick(pl3)
	var bl_dead := true
	for c in stub3.get_children():
		if c is EnemyBumper and (c as EnemyBumper).dstate == GameObj.DState.NORMAL:
			bl_dead = false
	check(bl_dead and m3.prize_num == 0 and m3.sub_state == NpcMerchant.BSt.POST_GAME1
		and m3.timer_text() == "000",
		"m3_ time out: every Blooby takes damage_gob(max(hp, 0)) and dies; no prize, POST_GAME1 (:10-23)")

	stub3.queue_free()
	stub.queue_free()
	db.queue_free()
	tw.free()
	SaveGame.quests = q_save
	Player.xp = int(xp_save[0])
	Player.xp_drain = int(xp_save[1])
	GameObj.gcounter1 = gc_save
	GameInput.held = held_save


## What update_EF11.gml fixes in the middle of a step stays on screen until the next one:
## the udp script and drawX / drawY come before the changes the update script makes after it.
func _pose_boss_checks() -> void:
	print("== POSE: bosses are drawn as update_EF11 left them ==")
	var keep := [GameObj.gcounter1, GmView.xl, GmView.yt]
	GmView.xl = 0
	GmView.yt = 0
	var host := Node2D.new()
	root.add_child(host)
	var g := _grid(64, 32)
	var pl := _mk_player(g, 64, 32, 40, 200)
	pl.iframes_timer = 255

	# Thunderbird_update.gml: :39 update_EF11, :55 updateX, :56-72 the bob, then facing_dir
	GmRandom.reset()
	var tb := BossThunderbird.new()
	host.add_child(tb)
	tb.place_px(200, 60)
	tb.director.st = BossDirector.St.DUEL
	tb.facing = 1
	tb.hspd = 16
	GameObj.gcounter1 = 32                     # & 31 is 0: he looks for Link again
	var x0 := tb.xl
	tb.tick(pl)                                 # hspd 16 = 1 px a step; Link is on his left
	var first := [tb.position.x, tb.udp_xs, tb.xl, tb.facing]
	GameObj.gcounter1 = 33
	tb.tick(pl)
	check(first == [float(x0), 1, x0 + 1, -1] and tb.position.x == x0 + 1 and tb.udp_xs == -1,
		"pose_ Thunderbird moves and turns after his picture (got %s, then %s)" % [first, [tb.position.x, tb.udp_xs]])
	tb.free()

	# Barba_update.gml: :12 update_EF11, then Emerge / Attack / Retreat move him
	var ba := BossBarba.new()
	host.add_child(ba)
	ba.setup_pits(PackedInt32Array(), 80, 60)
	ba.pits = [Vector2i(88, 24), Vector2i(188, 24), Vector2i(288, 24)] as Array[Vector2i]
	ba.pit_x = 200
	ba.y = 152
	ba.facing = 1
	ba.state = BossBarba.ATTACK
	ba.timer = 97                               # 96: ((96 - 48) & 255) = 48, still shut
	ba.director.st = BossDirector.St.DUEL
	GameObj.gcounter1 = 8
	ba.tick(null)
	var shut := ba.udp_head
	ba.timer = 96                               # 95: 47 < 48, 95 & 16 set -> spr_Barba_1b
	ba.tick(null)
	check(shut == "head" and ba.udp_head == "head_half" and ba.udp_xoff == PackedInt32Array([1, 2, 1, 0, -1, -2, -1, 0]),
		"pose_ Barba's mouth and neck are taken at update_EF11 (got %s %s %s)" % [shut, ba.udp_head, ba.udp_xoff])
	ba.free()

	# Carock_update.gml: update_EF11 only on the odd steps of a fade, none in 1D
	var ck := BossCarock.new()
	ck.solid = g
	ck.solid_w = 64
	ck.solid_h = 32
	ck.configure_ver(1)
	host.add_child(ck)
	ck.place_px(300, 120)
	ck.director.st = BossDirector.St.DUEL
	ck.director.arena_x = 316
	ck.director.arena_xl = 92
	ck.director.arena_w = 448
	ck._ground_y = ck.yt + BossCarock.HH
	ck._arena_ready = true
	ck.sub_state = BossCarock.SS.ATK_1A
	ck.sub_state_timer = 6
	var seen := []
	for i in 4:
		ck.tick(pl)
		seen.append([ck.sub_state_timer & 1, ck.udp_seen])
	check(seen == [[1, true], [0, false], [1, true], [0, false]],
		"pose_ Carock fades in on the odd steps of his timer (got %s)" % [seen])
	ck.free()

	# Helmethead_udp.gml / Boss_update_5: a dying boss runs his udp script on, but pending_death
	# keeps the head where it looked
	var hm := BossHelmethead.new()
	host.add_child(hm)
	hm.place_px(100, 100)
	hm._pc = pl                                 # on his left
	hm.udp()
	var looks := hm.head_scale
	hm._boss_pending = true
	pl.xl = 200
	hm.udp()
	check(looks == -1 and hm.head_scale == -1, "pose_ Helmethead dies looking where he looked")
	hm.free()

	# RebonackA_udp.gml: the halves are latched, the turn after it waits for the next picture
	var rb := BossRebonack.new()
	host.add_child(rb)
	rb.place_px(100, 100)
	rb.facing = 1
	rb.turn_timer = 16
	rb._ef11()
	rb.facing = -1
	rb.turn_timer = 0
	var half := [rb.udp_xs, rb.udp_front, rb.udp_back]
	rb._ef11()
	check(half == [1, -8, 8] and [rb.udp_xs, rb.udp_front, rb.udp_back] == [-1, 0, 0],
		"pose_ Rebonack's turn is drawn from the step's middle (got %s)" % [half])
	rb.free()
	pl.free()
	host.free()
	GameObj.gcounter1 = keep[0]
	GmView.xl = keep[1]
	GmView.yt = keep[2]


## The same for the things in the rooms.
func _pose_object_checks() -> void:
	print("== POSE: room objects are drawn as update_EF11 left them ==")
	var keep := [GameObj.gcounter1, GmView.xl, GmView.yt, Player.crystals, Player.items]
	GmView.xl = 0
	GmView.yt = 0
	GameObj.gcounter1 = 0
	GameObj.solid_insts.clear()
	var g := _grid(40, 40)
	for x in 40:
		g[20 * 40 + x] = 1
	# SwitchB_update.gml: :4 update_EF11, then the test
	var plate := PressurePlate.make({"extras": []})
	plate.solid = g
	plate.solid_w = 40
	plate.solid_h = 40
	plate.place_px(200, 152)
	var pl := _mk_player(g, 40, 40, 196, 160 - Player.HH)
	pl.cs = 4
	plate.tick(pl)
	var down := [plate.pressed, plate.udp_pressed]
	plate.tick(pl)
	pl.xl = 40
	var held := plate.udp_pressed
	plate.tick(pl)
	var up := [plate.pressed, plate.udp_pressed]
	plate.tick(pl)
	check(down == [true, false] and held and up == [false, true] and not plate.udp_pressed,
		"pose_ the floor plate looks down, and up, a step after it goes (got %s %s)" % [down, up])
	plate.complete = true                       # :2 comes before it
	plate.tick(pl)
	check(plate.udp_pressed, "pose_ a finished one is down in that very step")
	plate.free()

	# Pushable_update.gml: update_EF11, then updateY
	SaveGame.reset_pushable("TEST", 997)
	var pb := _mk_push(g, 40, 40, 80, 40, 997)
	pb.tick(null)
	pb.vspd = 32
	var y0 := pb.yt
	pb.tick(null)
	check(pb.yt == y0 + 2 and pb.drawn_at == Vector2(80, y0), "pose_ a falling block is drawn where its step began (%d, %s)" % [pb.yt, pb.drawn_at])
	pb.tick(null)
	check(pb.drawn_at.y == y0 + 2, "pose_ and a step later there")
	GameObj.solid_insts.erase(pb)
	pb.free()

	# LockedDoor_udp.gml: openYOff = YOFF - counter, before counter++ (LockedDoor_update.gml:1-4)
	var d := LockedDoor.new()
	d.solid = g
	d.solid_w = 40
	d.place_px(200, 100)
	d.ver = 3
	d.counter = -1                              # a finished challenge
	d.tick(pl)
	var shut := [d.counter, d.udp_open]
	d.tick(pl)
	var first := [d.counter, d.udp_open]
	d.tick(pl)
	check(shut == [1, 16] and first == [2, 15] and d.udp_open == 14,
		"pose_ a door opens a step after its count (got %s %s %d)" % [shut, first, d.udp_open])
	d.free()

	# CrystalHolder_update.gml: its udp runs before the switch, and draws from the first step up on
	var h := CrystalHolder.new()
	h.dungeon = 1
	h.solid = g
	h.solid_w = 40
	h.solid_h = 40
	Player.crystals = 0
	h.place_px(200, 176)
	h.state = CrystalHolder.St.RISING
	h.crystal_y = 140
	var ys := []
	for i in 3:
		h.tick(pl)
		ys.append(h.udp_y)
	check(ys == [-1, 139, 138], "pose_ the crystal shows from its second step up (got %s)" % [ys])
	h.free()

	pl.free()
	Player.crystals = keep[3]
	Player.items = keep[4]
	GameObj.gcounter1 = keep[0]
	GmView.xl = keep[1]
	GmView.yt = keep[2]


## The step a boss is killed on, the start of the Shadow's duel, and who rides what.
func _pose_kill_checks() -> void:
	print("== POSE: the killing step, the Shadow's duel, riders ==")
	var keep := [GameObj.gcounter1, GmView.xl, GmView.yt, Player.xp_pending]
	GmView.xl = 0
	GmView.yt = 0
	GameObj.solid_insts.clear()
	var host := Node2D.new()
	root.add_child(host)
	var g := _grid(64, 32)
	var pl := _mk_player(g, 64, 32, 40, 200)
	pl.iframes_timer = 255
	pl.live = true
	pl.behavior = Player.Behavior.STAB_STAND

	# Thunderbird_update.gml: Boss_update_5 (stun $7F), :39 update_EF11, then the shot, updateX
	GmRandom.reset()
	var tb := BossThunderbird.new()
	host.add_child(tb)
	tb.place_px(200, 60)
	tb.director.st = BossDirector.St.DUEL
	tb.revealed = true
	tb.cur_hp = 1
	tb.facing = 1
	tb.hspd = 16
	pl._hb_sword = tb.body_rect()
	GameObj.gcounter1 = 16                     # & $1F>>1 is 0: he shoots on this step
	var x0 := tb.xl
	tb.tick(pl)
	var shots := 0
	for c in host.get_children():
		shots += int(c is Projectile)
	check(tb.director.pending and tb.director.dying == 126 and tb.xl == x0 + 1 and tb.position.x == x0 and shots == 1,
		"pose_ Thunderbird, killed, still flies on and shoots on that step (got %s)" % [[tb.director.dying, tb.xl - x0, shots]])
	pl._hb_sword = Rect2()
	var n := 0
	while tb.director.exploding == 0 and n < 300:
		n += 1
		tb.tick(pl)
	check([n, tb.director.exploding] == [127, 128],          # $FF - 127
		"pose_ ... and blows up 127 steps later with 128 on the timer (got %s)" % [[n, tb.director.exploding]])
	tb.free()

	# Barba_update.gml: update_EF11 twice, Boss_update_5, then the switch
	var out := []
	for at_top in [false, true]:
		var ba := BossBarba.new()
		host.add_child(ba)
		ba.setup_pits(PackedInt32Array(), 80, 60)
		ba.pits = [Vector2i(88, 24), Vector2i(188, 24), Vector2i(288, 24)] as Array[Vector2i]
		ba.pit_x = 200
		ba.y = 152
		ba.attack1_y = 153 if at_top else 100
		ba.attack1_tokens = 3
		ba.state = BossBarba.RISE
		ba.director.st = BossDirector.St.DUEL
		ba.cur_hp = 1
		pl._hb_sword = ba.body_rect()
		ba.tick(pl)
		pl._hb_sword = Rect2()
		var row := [ba.director.dying, ba.y, ba.state == BossBarba.ATTACK]
		var mouth := 0
		n = 0
		while ba.director.exploding == 0 and n < 300:
			n += 1
			ba.tick(pl)
			mouth += int(ba.udp_head != "head")
		row.append_array([n, ba.director.exploding, mouth, ba.director.death_draw(ba)])
		ba.tick(pl)
		row.append(ba.director.death_draw(ba))
		out.append(row)
		ba.free()
	check(out[0] == [127, 149, false, 128, 127, 0, false, false],
		"pose_ Barba, killed on his way up, rises 3 more, then 128 steps to a timer of 127 (got %s)" % [out[0]])
	# timer = $A0: his mouth is open while it is 95..48, and $20 is under BOSS_DEATH_FLASH_CUE
	check(out[1] == [127, 152, true, 128, 32, 48, false, true],
		"pose_ killed at the top he starts his attack's 160: 48 steps of open mouth, a timer of 32 (got %s)" % [out[1]])

	# Cutscene_ShadowBoss_1_update.gml:167-172 runs after the object pump
	var src := GDScript.new()
	src.source_code = "extends Node2D\nvar cutscene_active := false\nvar cutscene_cam_x := 0.0\nvar theme := \"\"\nfunc _play_music(t: String) -> void:\n\ttheme = t\n"
	src.reload()
	var mn: Node2D = src.new()
	root.add_child(mn)
	var slb := BossShadowLonk.new()
	slb.solid = g
	slb.solid_w = 64
	slb.solid_h = 32
	mn.add_child(slb)
	slb.place_px(300, 200)
	slb.cutscene_wait = true
	slb.director.arena_x = 240
	var sb := CutsceneShadowBoss1.new()
	mn.add_child(sb)
	sb.mn = mn
	sb.player = pl
	sb.boss = slb
	sb.phase = CutsceneShadowBoss1.Ph.P4
	sb.timer = 2
	pl.pc_lock = true
	var steps := []
	for i in 3:
		sb.tick(pl)
		slb.tick(pl)
		steps.append([pl.pc_lock, slb.cs_pose == CutsceneShadowBoss1.POSE_CROUCH, slb.director.st == BossDirector.St.DUEL])
	check(steps == [[true, true, false], [false, true, false], [false, false, true]],
		"pose_ the Shadow still crouches on the step Link is let go, and fights from the next (got %s)" % [steps])
	mn.free()

	# update_go_xy_on_moving_platform.gml moves x; Link's PC_udp comes after the object pump
	var t := _mk_trap(g, 64, 32)
	host.add_child(t)
	t.place_px(0, 0)
	t.tick(null)
	var rider := _mk_player(g, 64, 32, 72, 64)
	rider.update_cs()
	t.sub_state = SmasherTrap.Sub.ATTACK
	t.attack_x_direction = 1
	t.attack_x_head_x = 64 + 32
	t.attack_x_time = 60
	t.tick(rider)                               # 3 px
	rider.update_2()
	check(rider.xl == 75 and rider.position.x == 75.0,
		"pose_ Link on a smasher is drawn where it took him (got %s)" % [[rider.xl, rider.position.x]])
	rider.free()
	host.free()
	pl.free()
	GameObj.solid_insts.clear()
	Player.xp_pending = keep[3]
	GameObj.gcounter1 = keep[0]
	GmView.xl = keep[1]
	GmView.yt = keep[2]


## Stand-in for Main: the memory of what is gone until the area is left, and the room.
class AreaHostStub:
	extends Node2D
	var current: Node2D
	var gone: Array = []
	func record_kill(spawn_i: int, rtype: int, room := "") -> void:
		gone.append([room, spawn_i, rtype])


## Bug sweep, items and traps: C019-C024, C052, C053 and C037 in the torch.
func _sweep_item_checks() -> void:
	print("== SWEEP: items, traps ==")
	var keep := [GameObj.gcounter1, GmView.xl, GmView.yt, GmView.w, GmView.h, Player.hp, Player.HP_MAX,
		Player.items, SaveGame.consumed, Player.cucco2_active, Torch.lighting_method, Player.debug_invincible,
		Player.restore_timer_mp, Player.keys_by_dungeon.duplicate(), Player.spells_active]
	GmView.xl = 0
	GmView.yt = 0
	GmView.w = 480
	GmView.h = 270
	GameObj.solid_insts.clear()
	Player.debug_invincible = false
	Player.spells_active = 0
	var host := AreaHostStub.new()
	root.add_child(host)
	var g := _grid(64, 32)
	for x in 64:
		g[25 * 64 + x] = 1
	var pl := _mk_player(g, 64, 32, 40, 100)

	# Item_update_1.gml:160-187: a key and a bag are noted in the save file, a jar of version 1 or
	# 3 only until the area is left (f.dm_jars, g_Room_Start.gml:437), one of 2 or 4 nowhere.
	SaveGame.consumed = {}
	for v in [1, 2, 3, 4]:
		var jar := ItemPickup.make("ItmE0", v)
		jar.scene_key = "SWEEP_JAR"
		jar.spawn_i = v
		host.add_child(jar)
		jar.place_px(100, 100)
		pl._hb_sword = jar.body_box()
		pl.live = true
		jar.tick(pl)
		check(jar.collected, "swp_ C019 jar %d taken" % v)
	check(host.gone == [["SWEEP_JAR", 1, 0], ["SWEEP_JAR", 3, 0]] and SaveGame.consumed.is_empty(),
		"swp_ C019 jars 1 and 3 are gone until the area is left, 2 and 4 are not, none is saved (got %s, %s)"
		% [host.gone, SaveGame.consumed])
	var key := ItemPickup.make("ItmD0", 1)
	key.scene_key = "SWEEP_JAR"
	key.spawn_i = 5
	host.add_child(key)
	key.place_px(100, 100)
	key.tick(pl)
	check(SaveGame.is_consumed("SWEEP_JAR", 5) and host.gone.size() == 2, "swp_ C019 a key is taken for good")

	# SpawnByStab_update.gml:117-131: the jar gets stun_timer 24; Item_update.gml:30 takes nothing
	# while it runs, and update_EF11.gml:1-4 counts it down before the sword test: the 24th step.
	var st := StabStatue.make(1)
	st.solid = g
	st.solid_w = 64
	st.solid_h = 32
	host.add_child(st)
	st.place_px(200, 136)
	st.force_stab(pl)
	st.tick(pl)                                # SpawnByStab_update.gml:46: at its next step
	var freed: ItemPickup = null
	for c in host.get_children():
		if c is ItemPickup and not c.collected and c.obj_name == "ItmE0":
			freed = c
	check(freed != null and freed.stun_timer == 24, "swp_ C020 the statue's jar starts with stun_timer 24")
	var taken := -1
	var blinked := 0
	for i in 40:
		pl._hb_sword = freed.body_box()
		freed.tick(pl)
		blinked += int(freed.has_meta("pal_flash"))
		if freed.collected:
			taken = i + 1
			break
	check(taken == 24, "swp_ C020 the sword takes it on the 24th step (got %d)" % taken)
	# update_EF11.gml:15-18: a flash palette while the count is not 0, so 23 steps
	check(blinked == 23, "swp_ C020 it blinks for 23 (got %d)" % blinked)
	# Item_update_vertical.gml: it falls like any other item, on the floor at row 25: 200 - 16
	var st2 := StabStatue.make(1)
	st2.solid = g
	st2.solid_w = 64
	st2.solid_h = 32
	host.add_child(st2)
	st2.place_px(240, 136)
	st2.force_stab(pl)
	st2.tick(pl)
	pl._hb_sword = Rect2()
	freed = null
	for c in host.get_children():
		if c is ItemPickup and not c.collected and c.position.x == 243:
			freed = c
	for i in 200:
		freed.tick(pl)
	check(not freed.collected and int(freed.position.y) == 184, "swp_ C020 left alone it falls to the floor (got %d)" % int(freed.position.y))

	# Item_init_2.gml:19-22, rm_data_init_Palc_F.gml:497-498: y 96, 40 less with CuccoSpell2_Active
	var ys := []
	for row in [["_PalcF_13", 5, true], ["_PalcF_13", 5, false], ["_PalcF_12", 5, true]]:
		Player.cucco2_active = row[2]
		var k := ItemPickup.make("ItmD0", 1)
		k.scene_key = row[0]
		k.spawn_i = row[1]
		k.place_px(448, 96)
		k.settle(g, 64, 32)
		ys.append(int(k.position.y))
		k.free()
	check(ys == [56, 96, 96], "swp_ C021 the falling key of palace 6 hangs 40 px higher for the second cucco (got %s)" % [ys])
	var rows13 := SaveGame._spawn_rows(SceneLoader.load_json("res://data/spawns.json"), "_PalcF_13")
	check(rows13[4].obj == "ItmD0" and int(rows13[4].x) == 448, "swp_ C021 it is the fifth row of its room")
	Player.cucco2_active = false

	# SpikeTrapD_update.gml:43-51, 72-80: at full reach, 16 px up, one line of tiles 208, one per
	# spike, gone when the attack ends; PC_update_1c.gml:33-60: 16 damage whoever he is.
	var bar := SpikeTrapD.make({"extras": ["_Depth160", "_Spike_Count04", "_Attack_Direction08", "_SubState02"]})
	bar.solid = g
	bar.solid_w = 64
	bar.solid_h = 32
	host.add_child(bar)
	bar.place_px(208, 128)                      # up to 112 = row 14, columns 26..29
	pl.spike = PackedInt32Array()
	pl.spike.resize(64 * 32)
	Player.HP_MAX = 256
	Player.hp = 256
	Player.items = 0
	pl.xl = 212
	pl.yt = 104
	pl.iframes_timer = 0
	for i in 7:
		bar.tick(pl)                            # 2 px a step
	pl._update_1c()
	check(pl.spike.count(208) == 0 and Player.hp == 256, "swp_ C022 14 px out the spikes are not there yet")
	bar.tick(pl)
	var cells := []
	for i in pl.spike.size():
		if pl.spike[i] & 255 == 208:
			cells.append(Vector2i(i % 64, i / 64))
	check(cells == [Vector2i(26, 14), Vector2i(27, 14), Vector2i(28, 14), Vector2i(29, 14)],
		"swp_ C022 at 16 px one line of spike tiles (got %s)" % [cells])
	check(Player.hp == 256, "swp_ C022 the bar itself hurts nobody")
	pl._update_1c()
	check(Player.hp == 240 and pl.iframes_timer > 0, "swp_ C022 the tiles do, 16 (got %d)" % (256 - Player.hp))
	for i in 55:
		bar.tick(pl)                            # Attack_duration 64: steps 9..63
	var before := pl.spike.count(208)
	bar.tick(pl)
	check(before == 4 and pl.spike.count(208) == 0 and bar.state == SpikeTrapD.St.COOLDOWN,
		"swp_ C022 the 64th step takes them away (got %d, %d)" % [before, pl.spike.count(208)])
	# GameObjectData_Create.gml:432: PI d = the purple mob palette
	check(bar.material != null and bar._tex != null, "swp_ C052 drawn with the tile sheet in the trap's palette")

	# Eyenocc_update.gml:67-77, 103-113 / Eyenocc_init2.gml:51-61: the four cells it covers
	var eg := PackedInt32Array()
	eg.resize(40 * 40)
	var e := Eyenocc.make({"sequence": "086B_"}, "SWEEP_EYE", 0)
	e.solid = eg
	e.solid_w = 40
	e.solid_h = 40
	e.place_px(64, 64)
	e.tick(null)
	cells = []
	for i in e.solid.size():
		if e.solid[i] & 255 != 0:
			cells.append(Vector2i(i % 40, i / 40))
	check(cells == [Vector2i(8, 8), Vector2i(9, 8), Vector2i(8, 9), Vector2i(9, 9)],
		"swp_ C023 the eye block is solid where it is seen (got %s)" % [cells])
	e.free()

	# hex_str.gml:39-42 gives an even number of digits: rm_data_init_MazIs_A_2.gml:455-476
	# (rows 32, 32, 38 and 32, 32, 48, 48, 46), :891-902 (rows 2, 13, 13), _A.gml:476-486 (row 13)
	var sdb: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json"))
	var seqs := {}
	for t in ["MazIs_143", "MazIs_158", "MazIs_218"]:
		for s in sdb.tiles[t].spawns:
			if s.obj == "Eyenocc":
				seqs[t] = Eyenocc._parse_sequences(str(s.sequence))
	check(seqs.get("MazIs_143") == [[Vector2i(80, 256), Vector2i(216, 256), Vector2i(216, 304)],
			[Vector2i(216, 256), Vector2i(352, 256), Vector2i(352, 384), Vector2i(416, 384), Vector2i(416, 368)]]
		and seqs.get("MazIs_158") == [[Vector2i(576, 16), Vector2i(576, 104), Vector2i(672, 104)]]
		and seqs.get("MazIs_218") == [[Vector2i(920, 104), Vector2i(896, 104)]],
		"swp_ C024 the ways of the three eye blocks (got %s)" % seqs)

	# SmasherTrap01_init2.gml:217-248: the anchor of a slab that goes left (up) is the room's right
	# (lower) edge, `!(-1)` being true. Room 64 columns, slab 352..608: _CLMA 20, _CLMB 64, _COUNT1 4,
	# so column 20 + k takes 64 - (4 - k % 4): 60 61 62 63 60 ... The tile of a cell names its column.
	var ts := TileSet.new()
	ts.tile_size = Vector2i(8, 8)
	var src := TileSetAtlasSource.new()
	src.texture = ImageTexture.create_from_image(Image.create(512, 8, false, Image.FORMAT_RGBA8))
	src.texture_region_size = Vector2i(8, 8)
	for x in 64:
		src.create_tile(Vector2i(x, 0))
	ts.add_source(src, 0)
	for up in [false, true]:
		var room := Node2D.new()
		var fg := TileMapLayer.new()
		fg.name = "L09_FG0102_FGWALL"
		fg.tile_set = ts
		for a in 64:
			for b in 2:
				fg.set_cell(Vector2i(b, a) if up else Vector2i(a, b), 0, Vector2i(a, 0))
		room.add_child(fg)
		host.add_child(room)
		host.current = room
		var slab := SmasherTrap.new()
		slab.solid_w = 64
		slab.solid_h = 64
		slab.ww = 16 if up else 256
		slab.hh = 256 if up else 16
		slab.spawn_xl = 0 if up else 352
		slab.spawn_yt = 352 if up else 0
		slab.attack_x_direction = 0 if up else -1
		slab.attack_y_direction = -1 if up else 0
		host.add_child(slab)
		slab._build_wall_camo()
		var from := []
		for w in slab._wall_cells:
			if (w[0].x if up else w[0].y) == 0:
				from.append(int(w[2].position.x) >> 3)
		check(from.slice(18, 26) == [62, 63, 60, 61, 62, 63, 60, 61] and from.size() == 32,
			"swp_ C053 a slab out of the %s wall carries the wall's tiles (got %s)" % ["lower" if up else "right", from])

	# TorchA_update.gml:9-17: 6x6 at pc.y - 4; PC_update_1a.gml:13-17: his y is 8 under his top as a cucco
	Torch.lighting_method = 1
	Player.items = 1
	pl._hb_sword = Rect2()
	pl.xl = 100
	pl.yt = 100
	var lit := []
	for cucco in [false, true]:
		pl.is_cucco = cucco
		var t := _w1c_torch(104, 90)               # its box 82..108; his 112..118 or 104..110
		lit.append(t.ignition_check(pl, [], [], [], []))
		t.free()
	check(lit == [false, true], "swp_ C037 the torch looks for the cucco at the cucco's height (got %s)" % [lit])
	pl.is_cucco = false

	pl.free()
	host.free()
	GameObj.solid_insts.clear()
	GameObj.gcounter1 = keep[0]
	GmView.xl = keep[1]
	GmView.yt = keep[2]
	GmView.w = keep[3]
	GmView.h = keep[4]
	Player.HP_MAX = keep[6]
	Player.hp = keep[5]
	Player.items = keep[7]
	SaveGame.consumed = keep[8]
	Player.cucco2_active = keep[9]
	Torch.lighting_method = keep[10]
	Player.debug_invincible = keep[11]
	Player.restore_timer_mp = keep[12]
	Player.keys_by_dungeon = keep[13]
	Player.spells_active = keep[14]


class ItemHostStub:
	extends Node2D
	var player: Player
	var current: Node2D
	var spawn_db := {}
	var current_room := ""


## Bug sweep, second round: C047, C049, C050, C051, C064, C065 and the end of Link's costume.
func _sweep_item_checks_p2() -> void:
	print("== SWEEP: items, signs, palace maps ==")
	# C047: RoomData_Create.gml:270 MAP_TSRC_BLANK = 255; rm_data_init_Palc_D.gml:346-350,
	# _F.gml:735-744, _H.gml:27-37 (the page's `_ScaleY` -1 goes with `_a - 1`)
	var maps: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dungeon_maps.json"))
	var pics := {}
	var cells := 0
	var blank := 0
	for d in maps:
		for t in maps[d].tiles:
			cells += 1
			blank += int(int(t.tsrc) == 255)
			if not t.has("elev"):
				var of_room: Array = pics.get_or_add(t.room, [])
				of_room.resize(maxi(of_room.size(), int(t.page) + 1))
				of_room[int(t.page)] = int(t.tsrc) * int(t.sy)
	check(cells == 1096 and blank == 54, "bs3_ 54 of the 1096 cells of the palace maps are blank (got %d of %d)"
		% [blank, cells])
	check(pics["_PalcD_E"].map(absi) == [255, 53, 255], "bs3_ palace 4, room 0E: only its middle shows")
	check(pics["_PalcF_1E"].map(absi) == [255, 255, 255, 255, 66, 80, 80, 64], "bs3_ palace 6, room 1E: its lower row")
	check(pics["_PalcH_00"].slice(4) == [65, -81, 80, 65] and absi(pics["_PalcH_00"][3]) == 255,
		"bs3_ palace 8, room 00: B1, D1 upside down, D0, B1 (got %s)" % [pics["_PalcH_00"]])

	# C049, C065: rm_data_init_Town_A.gml:1382-1526, _DIST2 70 and _DIST3 32: x, and the arrow
	var db: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json"))
	var want := {"_TownA_B2": [[150, 2], [346, 0]], "_TownA_B6": [[418, 0], [208, 2]],
		"_TownA_BA": [[272, 0], [94, 2]], "_TownA_BE": [[142, 2], [354, 0]], "_TownA_C2": [[94, 2]],
		"_TownA_C6": [[402, 0]]}
	var got := {}
	for r in want:
		got[r] = []
		for s in db.tiles[db.rooms[r].tile].spawns:
			if s.obj == "NPC_0":
				got[r].append([int(s.x), int(s.get("arrow", -1))])
	check(got == want, "bs3_ the ten signs of the town tunnels: place and arrow (got %s)" % [got])

	var host := ItemHostStub.new()
	host.player = Player.new()
	host.player.solid = _grid(64, 32)
	host.player.solid_w = 64
	host.player.solid_h = 32
	host.spawn_db = db
	host.current_room = "_TownA_B2"
	root.add_child(host)

	# C065, DialogueWindow_Draw.gml:125-157: the whole window, the text out, then the arrow
	var box := DialogueBox.new()
	root.add_child(box)
	var shown := []
	for i in [6, 5, 1]:                          # "TO RUTO", "TO MIDO", and a row that is no sign
		var sign_npc := NPC.make("NPC_0", "TownA_123", i, "", "", 2)
		host.add_child(sign_npc)
		box.open_text("TO<HERE")
		box._arrow = DialogueBox.arrow_of(sign_npc)      # no tree here for the box to find him in
		var early := box.arrow_shown()
		for k in 400:
			if box._state == DialogueBox.St.ACTN2:
				break
			early = early or (box.arrow_shown() and not box.is_fully_shown())
			box.tick()
		shown.append([box._arrow, early, box.arrow_shown()])
		box.shut()
		sign_npc.free()
	check(shown == [[0, false, true], [2, false, true], [-1, false, false]],
		"bs3_ the window of a tunnel sign shows its arrow once the text is out (got %s)" % [shown])
	box.free()
	check((DialogueBox.arrow_pose(0) * Vector2(1, 0)).is_equal_approx(Vector2(1, 0))
		and (DialogueBox.arrow_pose(2) * Vector2(1, 0)).is_equal_approx(Vector2(-1, 0))
		and (DialogueBox.arrow_pose(2) * Vector2(0, 1)).is_equal_approx(Vector2(0, 1)),
		"bs3_ 0 points right, 2 left, its shadow below")

	# C064: DialogueWindow_Create.gml:135-141, _Draw.gml:49-73
	var frames := []
	for shop in [false, true]:
		var rows := []
		for row in (DialogueBox.ROWS_SHOP if shop else DialogueBox.ROWS):
			var line := ""
			for clm in DialogueBox.CLMS:
				line += "012&"[DialogueBox.frame_tile(clm, row, shop)]
			rows.append(line)
		frames.append(rows)
	var edge := "2" + "0".repeat(12) + "2"
	var side := "1" + "&".repeat(12) + "1"
	var plain := [edge] + range(8).map(func(_i): return side) + [edge]
	check(frames == [plain, plain + [side, edge]], "bs3_ the window's frame, and the shop's with its bar in row 9")

	# C050, GameObject_create.gml:71-78: an item someone makes lies at depth -15 (Item_init.gml:3),
	# and ends the costume unless Link holds it up
	var foe := GameObj.new()
	foe.solid = host.player.solid
	foe.solid_w = 64
	foe.solid_h = 32
	host.add_child(foe)
	foe._drop_type = "_JAR"
	host.player.disguise_enabled = true
	foe._spawn_drop()
	var drop: ItemPickup = null
	for c in host.get_children():
		if c is ItemPickup:
			drop = c
	drop._ready()                                # not in a running tree here
	check(drop != null and drop.z_index == RenderLayers.GOB2 - 1 and drop.z_index > RenderLayers.RUNTIME_TILE
		and drop.z_index > RenderLayers.TILE_LAYERS_MAX, "bs3_ a dropped jar lies over the room, just behind depth -16")
	check(not host.player.disguise_enabled, "bs3_ and it ends Link's costume")
	host.player.disguise_enabled = true
	var held := ItemPickup.make("ItmG0")
	host.add_child(held)
	held._ready()
	check(host.player.disguise_enabled, "bs3_ an item he holds up does not")

	# C051: Item_draw.gml:43-49, `_KEY` + palace + count (data_spawn.gml:88)
	var keep_set: int = SaveGame.setting("_Randomize_Key_Locations")
	var digits := []
	for on in [0, 1]:
		SaveGame.file_settings["_Randomize_Key_Locations"] = on
		for k in [["_KEY0703", "_PalcA_3", 2], ["", "_PalcF_13", 5], ["", "", -1]]:
			var key := ItemPickup.make("ItmD0")
			key.rando_item_id = k[0]
			key.scene_key = k[1]
			key.spawn_i = k[2]
			host.add_child(key)
			key._ready()
			digits.append([key.key_number(), key._number != null])
			key.free()
	SaveGame.file_settings["_Randomize_Key_Locations"] = keep_set
	check(digits == [["", false], ["", false], ["", false], ["7", true], ["6", true], ["", false]],
		"bs3_ shuffled keys show their palace, a dropped one none (got %s)" % [digits])
	host.player.free()
	host.free()


func _sweep_item_checks_p3() -> void:
	print("== SWEEP: lift chains, pads, stab statues, data rows ==")
	# C096: ElevatorA_init_1.gml:9-10 both chains at 0; Elevator_update_1.gml:92-93 from the first move on
	var el := Elevator.make(160, 80, "40")
	check([el._chain, el._chain2] == [0, 0], "bs4_ C096 a lift's chains start level (got %s)" % [[el._chain, el._chain2]])
	var pl := Player.new()
	pl.solid.resize(64 * 64)
	pl.solid_w = 64
	pl.solid_h = 64
	el.solid = pl.solid
	el.solid_w = 64
	el.solid_h = 64
	pl.xl = el.cx - 8
	pl.yt = el.floor_y() - pl.hh()
	pl._in_v = GameInput.D
	el.ride(pl)
	check(el._chain != 0 and el._chain2 == el._chain ^ 15,
		"bs4_ C096 and part once it moves (got %s)" % [[el._chain, el._chain2]])
	el.free()

	# C100: Input_System.gml:7-11, 40-47
	var got := []
	for now in [[], [0, 1], [1], [1, 2], [1], [0, 1], []]:
		GameInput.update_gamepad_slot(now)
		got.append(GameInput.gamepad_slot)
	check(got == [-1, 0, -1, 2, -1, 0, -1], "bs4_ C100 one pad steers, the first to come while there is none (got %s)" % [got])

	# N4: SpawnByStab_update.gml:43-45 the stroke, :46-85 the reward at the next step, :86 nothing more
	var host := ItemHostStub.new()
	root.add_child(host)
	var st := StabStatue.make(1)
	st.solid = pl.solid
	st.solid_w = 64
	st.solid_h = 64
	host.add_child(st)
	st.place_px(200, 136)
	pl.live = true
	pl._hb_sword = Rect2(200, 136, 16, 4)
	var jars := []
	for i in 4:
		st.tick(pl)
		jars.append(host.get_children().filter(func(c): return c is ItemPickup).size())
	check(jars == [0, 1, 1, 1], "bs4_ N4 the statue's jar comes one step after the stroke (got %s)" % [jars])
	host.free()
	pl.free()

	# C098: init_data_dialogue.gml:667-716 case 13 has no _Hint. C099: data_exit.gml:74-85, 128-131, the later
	# row of one name stands (MazIs_A.gml:692-693); MazIs_A.gml:340, 354, 392 "_Tile" + area_PZ, "_View02"
	var rd := func(f: String) -> Dictionary:
		return JSON.parse_string(FileAccess.get_file_as_string("res://data/" + f))
	var marks: Array = rd.call("rando_hints.json").vanilla_hint_marks
	check(marks.size() == 12 and not "01_0A_A" in marks, "bs4_ C098 01_0A_A is no hint (got %s)" % [marks])
	var rows := []
	for x in rd.call("spawns.json").rooms["_MazIs_FA"].exits:
		rows.append([x.name, int(x.y), int(x.spawn_y)])
	check(rows == [["_MazIs_FA20", -32, 54], ["_MazIs_FA10", 32, 56]], "bs4_ C099 _MazIs_FA has two exits (got %s)" % [rows])
	var sv: Dictionary = rd.call("scene_view.json")
	check([sv.get("PalcZ_010"), sv.get("PalcZ_011"), sv.get("PalcZ_020")] == [2.0, 2.0, 2.0],
		"bs4_ C099 PalcZ_010, 011, 020 are not held at the bottom")

	# The doll: GameObjectData_Create.gml:77, 662-665 PI_PC1, p_init.gml:753, 853 PAL_PC_1 lit and whatever
	# the tunic; OptionsMenu_Main_update.gml:248-249 a new skin's own at once
	var keep := [PCSkins.current, Player.items, GameObj.room_dark_level]
	PCSkins.current = 0
	Player.items = Player.RING_BIT
	GameObj.room_dark_level = 0
	var doll := ItemPickup.make("ItmG0")
	var cols := func() -> Array:
		return Array((doll.material as ShaderMaterial).get_shader_parameter("c_to")).slice(0, 4).map(
			func(c): return "#" + c.to_html(false).to_upper())
	var link: Array = cols.call()
	PCSkins.current = 5
	doll._process(0.0)
	var other: Array = cols.call()
	var want: Array = PCSkins.palette(5, 0).map(func(c): return "#" + c.to_html(false).to_upper())
	doll.free()
	PCSkins.current = keep[0]
	Player.items = keep[1]
	GameObj.room_dark_level = keep[2]
	check(link == ["#FCBCB0", "#4CDC48", "#887000", "#010101"], "bs4_ the doll on the ground wears Link's first tunic (got %s)" % [link])
	check(other.slice(0, 3) == want and other != link, "bs4_ and a new skin's at once (got %s)" % [other])
