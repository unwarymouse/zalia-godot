class_name EnemyTyell
extends GameObj
## GM Tyell (Tyell_update/init1/init2 + TyellManager): a brick camouflaged as a
## REAL wall tile that LAUNCHES at the player. The manager promotes one idle
## brick at a time (Activated_MAX 1) among the fully-on-screen bricks within
## AGRO_DIST of the PC; after a random LaunchCountdown it flies out at AIM_SPD
## to line up the PC on one axis, then CHARGES the perpendicular axis at
## ATCK_SPD, shattering (a 3-frame brick-crumble it draws itself) on any
## non-breakable wall, the PC's body, or a sword touch. Residue R1 item 1 —
## plan + full citations: notes/residue/RESIDUE_R1_ENEMIES_PLAN.md.
##
## The intro/camouflage (Tyell_init2:61-72): four tile_change_1a calls write
## dg_solid=1 + dg_RmTile_Break=UNIQUE(160) + the ts-7 brick art (tsrc
## 0x90..0x93 = ts_Man_made_1a_WRB atlas row 9 cols 0-3). Port: the same
## through TileWorld.write_tile, so Link's normal glove break pipeline
## (TileWorld.tick_break -> smash_block) smashes the disguise like any brick;
## the Tyell self-detects `dg_RmTile_Break[xl>>3, yt>>3] & 255 != UNIQUE`
## (Tyell_update:2-10) and dies SILENTLY (DONE1/DONE, :174-195 — no poof).
## Detached fallback (probes / no TileWorld): private solid footprint + a
## glove sword-scan smash, as the pre-R1 port did.
##
## IDL1 intro gate LANDED (leader-applied R1 patch A): IDL1_DUR = 128
## (Tyell_init2:73 + update:73 `if (timer) break`) — no launch in the first
## 128f after spawn; probe_enemy_ai zeroes `timer` before its launch drive.
## `timer` is the GO-pump timer: update_GameObjectMgr.gml:42-45 decrements it
## BEFORE scr_step every frame in EVERY state (so IDL1 runs down while the
## brick is still idle), and each state's `if (timer) break` tests the
## decremented value (Tyell_update.gml:67-187).
##
## TyellManager (TyellManager_update.gml:9-57) is its own GOB1 object updated
## every frame. Its spawn row directly precedes the Tyell rows in all three
## authored rooms (EastA_022 row 7 / PalcG_035 row 13 / PalcG_031 row 17,
## data/spawns.json), and GameObject_create gives GOB1s the lowest free
## dl_gob1 slot (add_to_update_list_b1 -> available_update_idx_gob), which the
## pump walks ascending (update_GameObjectMgr.gml:33-50) — so the manager
## runs once per frame BEFORE every brick. Port: main skips the manager row;
## whichever live brick ticks first in a frame runs the manager logic once
## (static frame guard) before its own update.
##
## Palette (L4.2, GM-cited): the flying brick + 3-frame crumble SELF-DRAW use
## the OBJECT's palidx (Tyell_draw.gml:21 pal_swap_set(palette_image, palidx))
## = the authored spawn _PI via GameObject_create_3a.gml:11-15, else the
## object default PIg = PI_BGR3 (GameObjectData_Create.gml:1312-1313). The
## DISGUISE TILE instead inherits its LAYER's palette (tile_change_1a.gml:44-52
## tile_add_ carries no palette; layers palette-swap per depth,
## scene_enter_add_tiles.gml:154-163/239-242) at DEPTH_BG — Tyell_init1:3
## default 128, overridable per spawn by a "_Data01<depth>" extra
## (Tyell_init2:10-27). In every authored room the two AGREE: EastA_022 rows
## author _PIBGR2 + _Data01144 (rm_data_init_East_A.gml:1500-1517; depth 144 =
## layer "BG0202" = column 2 = BGR2) and PalcG_031/035 author _PIBGR1 with the
## default depth 128 (no BG01 layer -> the dm_depth_pi BGR1 default,
## p_init.gml:689-705) — so the port keys BOTH the tile write and the
## self-draw off the authored `pal` class.
## L4.2 residue RESOLVED (C2, 2026-07-11): (1) the glove-smash crumble now plays
## at the brick's OWN palette — TileWorld.smash_block reads this L_TYELL_<pal>
## layer's material and routes the ANIM-160 crumble frames onto a per-material
## layer, matching GM (break_block copies the brick _DEPTH into the anim slot;
## tile_anim_change_frame.gml:20-23,39 redraws each _depth=-1 frame there).
## (2) the disguise tile's HIDDEN=1 bit (Tyell_init2:65,71 -> tile_change_1a:54
## -> tile_visibility) is modeled: the disguise is ALWAYS relocated to
## L_TYELL_<pal> (even BGR1) carrying meta hide_val=1, and TileWorld toggles the
## layer per rm_brightness — all 3 authored Tyell rooms are dark-class (EastA_022
## / PalcG_031 / PalcG_035) so the disguise hides in the dark and reappears when
## lit, like the wall it mimics. Solidity is untouched (invisible SOLID wall,
## GM-exact). (3) depth-as-layer-choice is PROVEN exact, not just assumed:
## depth_to_bgr() (p_init.gml:685-704) gives depth 128->BGR1, 144->BGR2 == the
## authored _PI for every one of the 43 shipped spawns, so the pal-keyed model
## can never diverge for shipped rooms (probe-pinned).

enum St { IDLE, COUNTDOWN, ATK1, ATK2, BREAK, DONE }

const AGRO_DIST := 256          # TyellManager_init1:2 (overrides the Tyell's
                                # own 192 via Tyell_init2:1-4; every quest-1
                                # Tyell room spawns a manager)
const AIM_SPD := 16             # 1 px/f line-up (Tyell_init1:31)
const ATCK_SPD := 48            # 3 px/f charge (Tyell_init1:33)
const ATK_DELAY1 := 16          # Tyell_init1:23
const ACTIVATED_MAX := 1        # TyellManager_init1:3
const UNIQUE := 160             # Tyell_init1:16
const DONE1_DUR := 32           # Tyell_update:166 (invisible corpse wait)
const DISGUISE_BG := "ts_Man_made_1a_WRB"   # GM background 7 (backgrounds.json)
const DISGUISE_TSRC := [0x90, 0x91, 0x92, 0x93]   # Tyell_init2:32 "90919293"
# object-default palette when the spawn authors no _PI: PIg = PI_BGR3
# (GameObjectData_Create.gml:1312-1313; no shipped Tyell row hits it — all 40
# author a pal)
const DEFAULT_PAL := "BGR3"

## dg_anim (Tyell_init2:29-41): [duration, quadrant tsrc bytes]; the last
## frame has ts 0 = draws nothing (Tyell_draw:9-12).
const ANIM := [
	[1, [0x90, 0x91, 0x92, 0x93]],   # intact brick
	[8, [0x94, 0x95, 0x96, 0x97]],   # cracked
	[8, [0x4F, 0x4F, 0x5F, 0x5F]],   # dust
	[1, []],                          # blank
]

var ver := 1
var pal := DEFAULT_PAL          # authored spawn _PI class ("BGR1".."BGR4")
var ww := 16
var hh := 16
var dead := false
var state: int = St.IDLE
var countdown := 0              # LaunchCountdown_timer (80 + irandom(64))
var timer := 0                  # GO-pump timer: IDL1 / ATK_DELAY1 / anim frame / DONE1
var atk_level := 0              # aim at PC head (0) or +16 (1) — Tyell_init1:34
var anim_i := 0                 # BREAK anim frame (anim_frame)
var spawn_xl := 0
var spawn_yt := 0
var _setup_done := false
var _footprint := false         # detached-fallback footprint flag
var _world: TileWorld = null
var _pal_layer: TileMapLayer = null   # non-bgr1 disguise art lives here

static var _ts_tex: Texture2D
# TyellManager once-per-frame guard: the gameplay frame the manager last ran,
# keyed on BOTH the physics frame (live game) and GameObj.gcounter1 (manual
# probe ticks, where physics frames do not advance).
static var _mgr_pf := -1
static var _mgr_gc := -1


static func make(version: int, spawn_pal: String = "") -> EnemyTyell:
	var t := EnemyTyell.new()
	t.ver = version
	t.pal = spawn_pal if spawn_pal != "" else DEFAULT_PAL
	t.cs_top = [Vector2i(1, 0), Vector2i(15, 0)]
	t.cs_btm = [Vector2i(1, 16), Vector2i(15, 16)]
	t.cs_rgt = [Vector2i(16, 1), Vector2i(16, 15)]
	t.cs_lft = [Vector2i(0, 1), Vector2i(0, 15)]
	# data row (GameObjectData_Create.gml:1310-1313 / combat.json "Tyell"):
	# atk_lvl 1 (GameObj default), xp 0, respawn RSPd = 3 (returns on room
	# re-entry, never area-recorded), react_proj 0 (beams pass through —
	# GameObj default). HP is irrelevant: ANY contact breaks it first.
	t.set_own("Tyell", version)
	t.set_vitals(255, 0)
	t.respawn_type = 3
	t.countdown = 80 + GmEngineRng.irandom(64)   # LaunchCountdown_DUR = 80 + irandom(64) (init1:24)
	t.atk_level = GmEngineRng.irandom(1)         # ATK_LEVEL = irandom(1) (init1:34)
	t.timer = 128                              # IDL1_DUR (Tyell_init1:20; Tyell_init2:73)
	t.z_index = 48                              # GM depth -26 = the sprite band
	t.death_body_size = Vector2i(16, 16)
	return t


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	spawn_xl = px
	spawn_yt = py
	position = Vector2(xl, yt)


## The tileset atlas texture for the self-drawn brick/crumble frames
## (Tyell_draw draws 8x8 quadrants straight from background 7).
static func _tileset_tex() -> Texture2D:
	if _ts_tex == null:
		var r: Array = TileDB.resolve(DISGUISE_BG, false)
		if int(r[0]) >= 0:
			var src := TileDB.scene_set.get_source(int(r[0])) as TileSetAtlasSource
			if src != null:
				_ts_tex = src.texture
	return _ts_tex


## Detached-fallback footprint (no TileWorld: probes / bare scenes).
func _write_footprint(on: bool) -> void:
	if solid.is_empty():
		return
	_footprint = on
	for i in 2:
		for j in 2:
			var cx := (spawn_xl >> 3) + i
			var cy := (spawn_yt >> 3) + j
			if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
				solid[cy * solid_w + cx] = 1 if on else 0


func _box() -> Rect2:
	return Rect2(xl, yt, ww, hh)


## The scene-root meta key for this Tyell's authored pal class.
static func pal_meta_key(p: String) -> String:
	if p.begins_with("BGR") and p.length() >= 4:
		return "bgr%s_material" % p.substr(3, 1)
	return "bgr3_material"          # object default PIg (GameObjectData:1312)


## GM tile-DEPTH -> BGR palette class (p_init.gml:685-704: idx = (abs(depth) -
## GROUP1_BASE) div 16 for the GROUP1 band, palette = PI_BGR1 + idx; GROUP1_BASE
## = 128). Proves the `_Data01<depth>` layer choice never diverges from the
## authored `_PI`: depth 128 -> BGR1 (PalcG default, Tyell_init1:3), 144 -> BGR2
## (EastA_022 _Data01144) — both equal the spawn's _PI, so the port's pal-keyed
## model is exact for every shipped Tyell row. (Only GROUP1 depths, < 224 for
## BGR_Count 4, are Tyell-authored; those are all we pin.)
static func depth_to_bgr(depth: int) -> String:
	return "BGR%d" % (1 + ((absi(depth) - 128) >> 4))


## Resolve the authored-palette material from the scene root's metas
## (scene_loader builds bgr1..bgr4 per room). Null off-tree / no metas.
func resolve_pal_material(root: Node) -> Material:
	if root == null:
		return null
	var key := pal_meta_key(pal)
	return root.get_meta(key) if root.has_meta(key) else null


## First-tick setup: find TileWorld and write the REAL disguise (init2:61-72);
## detached -> the private footprint.
func _setup() -> void:
	_setup_done = true
	var mn := get_parent()
	if mn != null and ("world" in mn):
		_world = mn.get("world")
	if _world != null and is_instance_valid(_world) and not _world.break_tiles.is_empty():
		for i in 4:
			_world.write_tile(spawn_xl + ((i & 1) << 3), spawn_yt + ((i >> 1) << 3),
				DISGUISE_BG, DISGUISE_TSRC[i], 1, UNIQUE)
		# brick/crumble self-draws use the OBJECT palette = the authored _PI
		# (Tyell_draw.gml:21 pal_swap_set(palidx)); the disguise TILE inherits
		# its layer palette in GM — same class in every authored room (header
		# comment), so both key off `pal` here.
		var cur = mn.get("current") if ("current" in mn) else null
		var mat := resolve_pal_material(cur)
		if mat != null:
			material = mat
			# Relocate the disguise onto its own per-palette sibling layer
			# ALWAYS (even BGR1): GM's tile inherits the DEPTH layer's palette
			# (EastA_022 = BGR2, PalcG = BGR1) AND is authored HIDDEN=1
			# (Tyell_init2:65,71). A dedicated layer lets the brick match the
			# wall it hides in (crumble palette, C2.1) and vanish/reappear with
			# the room light (hide_val=1, C2.2).
			_relocate_disguise_art(cur as Node, mat)
	else:
		_world = null
		_write_footprint(true)


## Move the 4 disguise cells off the shared (bgr1) runtime layer onto a
## per-palette TileMapLayer under the scene root. smash_block's erase sweep
## walks every TileMapLayer child (tile_world.gd smash_block), so the glove
## break pipeline still clears the art; _clear_disguise erases it on launch.
func _relocate_disguise_art(root: Node, mat: Material) -> void:
	var lname := "L_TYELL_" + pal
	var tml: TileMapLayer = root.get_node_or_null(NodePath(lname))
	if tml == null:
		tml = TileMapLayer.new()
		tml.name = lname
		tml.tile_set = TileDB.scene_set
		tml.z_index = 40                    # the runtime-layer band
		tml.material = mat
		tml.set_meta("hide_val", 1)         # disguise tile HIDDEN=1 (Tyell_init2:65,71)
		root.add_child(tml)
		# init visibility to the room's current brightness (C2.2 — dark-room
		# Tyells stay hidden until a candle/torch lights the room)
		if _world != null and is_instance_valid(_world) \
				and _world.has_method("register_hidden_layer"):
			_world.register_hidden_layer(tml)
	_pal_layer = tml
	var r: Array = TileDB.resolve(DISGUISE_BG, false)
	if int(r[0]) < 0:
		return
	for i in 4:
		var cx := (spawn_xl >> 3) + (i & 1)
		var cy := (spawn_yt >> 3) + (i >> 1)
		_world._erase_runtime_cell(cx, cy)
		tml.set_cell(Vector2i(cx, cy), int(r[0]),
			Vector2i(DISGUISE_TSRC[i] & 15, (DISGUISE_TSRC[i] >> 4) & 15))


## Tyell_update_1: clear the disguise — tile art + solidity; GM leaves the
## STALE 160 break value in dg_RmTile_Break (inert: the strike scan gates on
## solid == 1), replicated here.
func _clear_disguise() -> void:
	if _world != null and is_instance_valid(_world):
		for i in 4:
			var cx := (spawn_xl >> 3) + (i & 1)
			var cy := (spawn_yt >> 3) + (i >> 1)
			if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
				solid[cy * solid_w + cx] = 0           # shared buffer
				_world._erase_runtime_cell(cx, cy)      # (flagged: underscore API)
				if _pal_layer != null and is_instance_valid(_pal_layer):
					_pal_layer.erase_cell(Vector2i(cx, cy))   # relocated art (L4.2)
	elif _footprint:
		_write_footprint(false)


func tick(player: Player) -> void:
	if dead:
		return
	can_draw = false
	if not _setup_done:
		_setup()

	# the TyellManager slot precedes every brick (header) — run it first
	_manager_frame(player)
	# GO pump: `if (timer) timer--` before scr_step (update_GameObjectMgr.gml:42-45)
	if timer > 0:
		timer -= 1

	# camouflaged: the disguise brick was smashed by the break pipeline ->
	# silent death (Tyell_update:2-10; DONE1 -> data_defeated -> state 0)
	if state == St.IDLE or state == St.COUNTDOWN:
		if _world != null and is_instance_valid(_world):
			var cx := xl >> 3
			var cy := yt >> 3
			if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h \
					and (_world.break_tiles[cy * solid_w + cx] & 255) != UNIQUE:
				_silent_defeat()
				return
		elif player != null and (Player.items & 2) != 0:
			# detached fallback: emulate the pipeline (glove + sword point in
			# the block -> _BlockBreak + silent death)
			var sp := player.sword_scan_point()
			if sp.x >= 0 and _box().has_point(Vector2(sp.x, sp.y)):
				GameAudio.play("_BlockBreak")
				_silent_defeat()
				return

	# flying: room exit / contact / wall gates run BEFORE the state switch
	# (Tyell_update:11-58)
	if state == St.ATK1 or state == St.ATK2:
		if GmView.ocs_hv1(_ocs_now()):     # GOB_update_2 -> update_EF11, before the hit tests
			vitals_tick()
		if _atk_gate(player):
			queue_redraw()
			return
	elif state == St.BREAK:
		vitals_tick()                      # Tyell_update:60-63

	match state:
		St.IDLE:
			# IDLE1 is a no-op in GM (Tyell_update:66-71); promotion is the
			# manager's. Detached fallback (probes, no tree): self-promote on range.
			if not is_inside_tree() and player != null and _in_agro(player):
				state = St.COUNTDOWN
		St.COUNTDOWN:
			if timer > 0:              # IDL1 gate (Tyell_update:73 `if (timer) break`)
				return
			if player == null or not _in_agro(player):
				return                     # countdown PAUSES out of range (:77-79)
			if countdown > 0:
				countdown -= 1
				return
			_launch(player)
		St.ATK1:
			if timer == 0:             # :108-111 (AGRO_DUR = 0)
				_tick_atk1(player)
		St.ATK2:
			if timer == 0:             # :145-157
				if hspd != 0:
					step_x_44()
				if vspd != 0:
					step_y_44()
		St.BREAK:
			if timer == 0:             # :158-172
				anim_i += 1
				if anim_i >= ANIM.size():
					timer = DONE1_DUR      # :166-167 DONE1
					state = St.DONE
				else:
					timer = ANIM[anim_i][0]
		St.DONE:
			if timer == 0:             # DONE1 :174-182
				_silent_defeat()
				return
	position = Vector2(xl, yt)
	queue_redraw()


## point_distance(x, y, pc.x, pc.y) <= AGRO_DIST (TyellManager_update:21,39;
## Tyell_update:77). Exact on integer coordinates as a squared compare —
## truncating the root would admit 256 < d < 257.
func _in_agro(player: Player) -> bool:
	var dx := (xl + 8) - (player.xl + (Player.WW >> 1))
	var dy := (yt + 8) - player.cy()
	return dx * dx + dy * dy <= AGRO_DIST * AGRO_DIST


## ocsHV4 (TyellManager_update.gml:39; ocsHV4.gml = ocsH3 && ocsV3): the
## instance FULLY on-screen — every GO_update_ocs x sample and y sample inside
## the GM view (GmView.ocs, GO_update_ocs.gml:1-51), GM centre (x, y) =
## (xl + ww_, yt + hh_).
func _on_screen(player: Player) -> bool:
	if player == null:
		return false
	return GmView.ocs_hv4(GmView.ocs(xl + (ww >> 1), yt + (hh >> 1), ww, hh))


## Run the TyellManager step at most once per gameplay frame, from whichever
## live in-tree brick ticks first (header: the manager's slot precedes them).
func _manager_frame(player: Player) -> void:
	if player == null or not is_inside_tree():
		return
	var pf := Engine.get_physics_frames()
	if pf == _mgr_pf and GameObj.gcounter1 == _mgr_gc:
		return
	_mgr_pf = pf
	_mgr_gc = GameObj.gcounter1
	manager_update(get_tree().get_nodes_in_group("tyells"), player)


## TyellManager_update.gml:9-57: count the LAUNCH_COUNTDOWN Tyells within
## AGRO_DIST of the pc (:9-24 — every countdown brick is a manager pick, so
## this equals its dl_inst count; a LAUNCHED brick frees its slot at once);
## then promote Activated_MAX - count RANDOM candidates among the idle,
## fully-on-screen (ocsHV4), in-range bricks (:33-57). The pick is
## ds_list_shuffle (GM's built-in RNG, not rand()/dl_RandomOG) then entries
## _COUNT1-1..0 — with Activated_MAX 1 a uniform pick of one. A non-positive
## _COUNT1 promotes nothing (the while never runs).
static func manager_update(group: Array, player: Player) -> void:
	var count := 0
	var cands: Array = []
	for t in group:
		if not is_instance_valid(t) or not (t is EnemyTyell) or t.dead \
				or t.is_queued_for_deletion():
			continue
		var ty: EnemyTyell = t
		if ty.state == St.COUNTDOWN and ty._in_agro(player):
			count += 1
		elif ty.state == St.IDLE and ty._on_screen(player) and ty._in_agro(player):
			cands.append(ty)
	var slots := ACTIVATED_MAX - count
	if slots <= 0 or cands.is_empty():
		return
	GmEngineRng.shuffle(cands)                 # TyellManager_update.gml:46 ds_list_shuffle
	for i in mini(slots, cands.size()):
		cands[i].state = St.COUNTDOWN


## Leave the wall (Tyell_update:86-105): clear the disguise, aim along the
## launch axis toward the PC (ver 1/3 vertical, ver 2 horizontal — ver 3's
## hspd line is dead code after `break`, as compiled).
func _launch(player: Player) -> void:
	_clear_disguise()
	hspd = 0
	vspd = 0
	if ver == 2:
		hspd = (AIM_SPD * -_sign_toward(xl + 8, player.xl + (Player.WW >> 1))) & 255
	else:
		vspd = (AIM_SPD * -_sign_toward(yt + 8, player.cy())) & 255
	timer = 0                       # AGRO_DUR = 0 (Tyell_init1:21)
	state = St.ATK1
	can_draw = true                 # :102, no update_EF11 this step


func _sign_toward(from: int, to: int) -> int:
	# sign_(from - to): +1 when from>to (move -), else -1 -> so -sign_ aims at `to`
	return 1 if from > to else -1


## ATK1 (Tyell_update:107-143): glide 1 px/f on the aim axis until it is level
## with the target or past it: `!((pc.x - x) * sign8b(hspd))` is true for every
## value up to 0.5, so for all negative ones too. The horizontal case snaps x to
## pc.x (:117); the vertical case does not snap.
func _tick_atk1(player: Player) -> void:
	if player == null:
		return
	if hspd != 0:
		step_x_44()                                     # updateX first (:114)
		var pcx: int = player.xl + (Player.WW >> 1)
		if (pcx - (xl + 8)) * byte_dir(hspd) <= 0:     # :115
			xl = pcx - 8                                # set_xy(id, pc.x, y)
			hspd = 0
			vspd = (ATCK_SPD * -_sign_toward(yt + 8, player.cy())) & 255
			timer = ATK_DELAY1
			state = St.ATK2
	elif vspd != 0:
		# target = pc.y - 8 (+16 with ATK_LEVEL) (:126-130)
		var pcy: int = player.cy() - 8 + (16 if atk_level else 0)
		if (pcy - (yt + 8)) * byte_dir(vspd) <= 0:      # test FIRST (:131)
			hspd = (ATCK_SPD * -_sign_toward(xl + 8, player.xl + (Player.WW >> 1))) & 255
			vspd = 0
			timer = ATK_DELAY1
			state = St.ATK2
		else:
			step_y_44()                                 # else updateY (:140)


## The ATK gates (Tyell_update:11-58), in GM order: room exit -> silent death;
## body/sword contact -> damage the PC (body only) + BREAK; ATK2 wall scan ->
## BREAK. Returns true when the state was handled.
func _atk_gate(player: Player) -> bool:
	# rectInRect(xl, yt, ww, hh, cam rect) false -> DONE1 (:14-18)
	var rw := solid_w << 3
	var rh := solid_h << 3
	if not (xl < rw and yt < rh and xl + ww > 0 and yt + hh > 0):
		_silent_defeat()
		return true
	if player != null and not player.dead_flag:
		var me := _box()
		var sw := player.sword_hitbox()
		var sworded: bool = sw.size.x > 0 and sw.intersects(me)
		var touched := not sworded and touches_pc(player, me)   # the hit's stun comes first
		if touched or sworded:                          # cs & 112 (:19-31)
			if touched:
				player.take_damage_from(xl + 8, false, attack_level, -1, self)
			_begin_break()
			return true
	if state == St.ATK2 and _wall_scan():               # :33-58
		_begin_break()
		return true
	return false


## The 9-point body scan (Tyell_update:35-57): 3x3 samples over the 16x16 box
## (the far row/col pulled in 1px); border cells (column/row 0 or out of
## range) pass through; a SOLID cell that is NOT a registered breakable
## shatters the brick — flying Tyells pass through other bricks.
func _wall_scan() -> bool:
	for i in 9:
		var qx := i % 3
		@warning_ignore("integer_division")
		var qy := i / 3
		var px := (xl + (qx << 3)) - (1 if qx == 2 else 0)
		var py := (yt + (qy << 3)) - (1 if qy == 2 else 0)
		var cx := px >> 3
		var cy := py >> 3
		if cx <= 0 or cx >= solid_w or cy <= 0 or cy >= solid_h:
			continue
		var idx := cy * solid_w + cx
		if solid[idx] == 0:
			continue
		if _world != null and is_instance_valid(_world) \
				and idx < _world.break_tiles.size() and _world.break_tiles[idx] != 0:
			continue
		return true
	return false


## cs&112 hit / wall crash -> the crumble (Tyell_update:25-31,51-56):
## _BlockBreak, anim frame 0 (duration 1), BREAK. (GM also zeroes stun_timer
## and stops _StrikeEnemy — the port Tyell never stuns.)
func _begin_break() -> void:
	GameAudio.play("_BlockBreak")
	anim_i = 0
	timer = ANIM[0][0]             # timer = dg_anim[0, 0] (:28-29, :52-53)
	state = St.BREAK


## DONE1/DONE (Tyell_update:174-195): GOB_update_data_defeated + state 0 —
## NO death poof, no XP, no sound. Tyell respawn class 3 = record_kill is a
## no-op beyond bookkeeping (returns on the next room entry).
func _silent_defeat() -> void:
	_clear_disguise()
	if spawn_idx >= 0:
		var m := get_parent()
		if m != null and m.has_method("record_kill"):
			m.record_kill(spawn_idx, respawn_type, persist_room)
	dead = true
	if is_inside_tree():
		queue_free()               # detached (probe) instances are freed by hand


## Tyell_udp.gml. Tyell_draw.gml itself reads anim_frame as it is by then.
func udp() -> void:
	can_draw = state in [St.ATK1, St.ATK2, St.BREAK] and anim_i < ANIM.size()


func _draw() -> void:
	if dead:
		return
	# While idle the camouflage IS the tile written by _setup. Detached fallback (no world):
	# show the intact brick art so bare scenes/probes still see a block.
	var show_idle: bool = _world == null and (state == St.IDLE or state == St.COUNTDOWN)
	if not (show_idle or can_draw):
		return
	var fi := anim_i
	if fi >= ANIM.size():
		return
	var quads: Array = ANIM[fi][1]
	if quads.is_empty():
		return                       # frame 3 has ts 0: draws nothing
	var tex := _tileset_tex()
	if tex == null:
		draw_rect(Rect2(0, 0, 16, 16), Color(0.55, 0.5, 0.45))
		return
	# Tyell_draw:22-29 quadrants: i=0 TL, 1 TR, 2 BL, 3 BR of the 16x16;
	# tsrc low nibble = atlas col, high nibble = atlas row (8px cells)
	for i in 4:
		var b: int = quads[i]
		var src := Rect2(float((b & 15) << 3), float(((b >> 4) & 15) << 3), 8.0, 8.0)
		var dst := Rect2(float((i & 1) << 3), float((i >> 1) << 3), 8.0, 8.0)
		draw_texture_rect_region(tex, dst, src)
