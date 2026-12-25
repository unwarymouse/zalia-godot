class_name Kakusu
extends GameObj
## GM Kakusu001-014: small hidden creatures. A defeat is kept in the save and counts
## toward the Moai of Maze Island (get_kakusu_count). Kakusu_init, Kakusu<n>_init2,
## Kakusu<n>_update, Kakusu_update, _udp and _draw.
##
## 002, 004 and 012 sit still. 003 dies only to a downthrust from high enough. 008 walks
## and hops. 001 (five ledges in order), 005 (every torch lit), 006 and 010 (a stab in
## the right place) and 011 (the spell of the NPC_C beside it) stay unseen until then.
## 009 jumps to its next place when hit and only a falling block kills it. 014 is the
## switch of the falling blocks.

# abilities
const WALK := 2
const PHASE := 4                  # faster half of the time (RPB)
const HOP := 8
const PROJ := 32

const TERM_VEL := 80
const VSPD_GRAV := 3              # VSPD_INC_HGH
const HSPD_WALK1 := 32
const HSPD_WALK2 := 64
const MIN_DUR_IDLE := 192
const MIN_DUR_WALK := 64
const UNHURT := 0x7FFF            # hp while a hit must not kill

enum Special { NONE, DOWNSTAB, STAB_REVEAL, BLOCK_SWITCH, TORCHES, PLATFORM_PUZZLE, WAYPOINT, SEQ_REVEAL }

# name -> abilities, body_type, eyes_type, hp, xp, attack level, special,
#         hspd_jump, vspd_jump, jump_chance, its shot, DRAW_YOFF
const CONFIG := {
	"Kakusu001": [WALK | PHASE | HOP, 1, 1, 72, 50, 2, Special.PLATFORM_PUZZLE, 32, 158, 128, "", 1],
	"Kakusu002": [0, 2, 1, 8, 90, 2, Special.NONE, 32, 158, 128, "", 1],
	"Kakusu003": [0, 1, 2, 255, 90, 2, Special.DOWNSTAB, 32, 158, 128, "", 1],
	"Kakusu004": [0, 1, 1, 1, 50, 2, Special.NONE, 32, 158, 128, "", 1],
	"Kakusu005": [WALK | PHASE | HOP | PROJ, 1, 2, 72, 50, 4, Special.TORCHES, 48, 144, 64, "flame2v1", 1],
	"Kakusu006": [WALK | PHASE | HOP | PROJ, 2, 0, 72, 90, 4, Special.STAB_REVEAL, 48, 158, 128, "flame1", 1],
	"Kakusu008": [WALK | PHASE | HOP | PROJ, 1, 2, 72, 50, 4, Special.NONE, 48, 144, 64, "flame2v1", 1],
	"Kakusu009": [0, 2, 0, 8, 50, 2, Special.WAYPOINT, 32, 158, 128, "", 1],
	"Kakusu010": [WALK | PHASE | HOP, 1, 1, 72, 50, 4, Special.STAB_REVEAL, 48, 158, 128, "", 1],
	"Kakusu011": [WALK | PHASE | HOP | PROJ, 1, 2, 72, 50, 2, Special.SEQ_REVEAL, 48, 144, 64, "flame1", 1],
	"Kakusu012": [0, 1, 1, 72, 90, 4, Special.NONE, 32, 158, 128, "", 0],
	"Kakusu014": [0, 1, 2, 40, 50, 4, Special.BLOCK_SWITCH, 32, 158, 128, "", 0],
}

# Kakusu_init2.gml:8-19: norm, squashed, ball
const BODY := {1: ["spr_Bot2_Norm", "spr_Bot2_Squish", "spr_Bot2_Ball"],
	2: ["spr_Slime_Transparent_1a_WRB", "spr_Slime_Transparent_1b_WRB", "spr_Slime_Transparent_1c_WRB"]}
const SMALL := ["spr_Slime_Small_1b_WRB", "spr_Slime_Small_1a_WRB", "spr_Slime_Small_1a_WRB"]
const EYES1 := ["spr_Bot_Eyes_1a_1", "spr_Bot_Eyes_1b_1", "spr_Bot_Eyes_1a_1"]
const EYE2_WIDE := "spr_Eye_Open_1a_WRB"
const EYE2_OPEN := "spr_Eye_Open_1b_WRB"
const EYE2_SHUT := "spr_Eye_Closed_1a_WRB"
# Kakusu001_init2.gml:47-95: tileset of each quarter (upper left, upper right, lower
# left, lower right) of the ledges it shows
const HINT_TS := ["ts_DungeonG01", "ts_DungeonA01", "ts_DungeonB01", "ts_DungeonC01"]
const HINT_PARTS := [[2, 1, 1, 1], [1, 0, 1, 0], [1, 3, 1, 1], [1, 0, 0, 1], [3, 1, 0, 0]]

var variant := "Kakusu002"
var abilities := 0
var body_type := 1
var eyes_type := 1
var special: int = Special.NONE
var ww := 16
var hh := 16
var facing := 1
var counter := 0
var timer := 0
var is_idle := true
var walk_dir := 1
var hspd_jump := 32
var vspd_jump := 158
var jump_chance := 128
var shot := ""
var rpb := 0
var dead := false
var drop_dist := 128              # 003: the row's _Distance
var revealed := true              # SUB_STATE_ACTV
var sub_state := 0                # 014: the switch; 005, 006 and 010: 1 = about to show
var sub_timer := 0
# Kakusu001: the room's five one-way ledges
var puz_sub := 1                  # CHLG_1A, CHLG_1B
var puz_next := 0
var puz_clm: Array[int] = [0, 0, 0, 0, 0]
var puz_row: Array[int] = [0, 0, 0, 0, 0]
var puz_active: Array[int] = [0, 0, 0, 0, 0]
var hint_layer: CanvasItem = null # the tile layer of depth 144: its palette
var hint_z := 0
var _hint: Node2D = null
var _hint_tiles: Node2D = null
var scene_key := ""
var spawn_i := -1
# Kakusu009: the places it goes round
var waypoints: Array[Vector2i] = []
var sequence_idx := 0
var _react: Array = []
# Kakusu011
const SEQU := 1
const SEQ_CMPL1 := 2
const SEQ_ACTV := 3
var seq_sub := 0
var udp_seen := false             # can_draw_self: off at every step (g_Step_A2.gml:7), on in udp
var udp_pose := 0                 # 0 norm, 1 squashed, 2 ball
var udp_idle := false             # is_idle
var udp_switch := false           # sub_state_SWITCH1
var udp_floor := false            # cs & 4
var _recorded := false
var _born := false
static var _tex := {}
static var _blue: Texture2D = null   # one pixel of the art's blue: the palette's "B"


static func make(name: String) -> Kakusu:
	var cfg: Array = CONFIG.get(name, CONFIG["Kakusu002"])
	var k := Kakusu.new()
	k.variant = name
	k.abilities = int(cfg[0])
	k.body_type = int(cfg[1])
	k.eyes_type = int(cfg[2])
	k.set_own(name, 1)
	k.set_vitals(int(cfg[3]), int(cfg[4]))
	k.attack_level = int(cfg[5])
	k.special = int(cfg[6])
	k.hspd_jump = int(cfg[7])
	k.vspd_jump = int(cfg[8])
	k.jump_chance = int(cfg[9])
	k.shot = str(cfg[10])
	k.draw_y = int(cfg[11])
	if k.abilities & PHASE:
		k.rpb = GmEngineRng.irandom(15) << 4     # Kakusu_init2.gml:20-23
	k.revealed = k.special in [Special.NONE, Special.DOWNSTAB, Special.BLOCK_SWITCH, Special.WAYPOINT]
	if k.special == Special.SEQ_REVEAL:
		k.seq_sub = SEQU
	k.set_cs_row(4)
	k.oneway_uses_vsub = true
	k.ogr = 0
	k.pal_override = "ORG"                       # Kakusu_init.gml:3
	k.apply_mob_palette("ORG")
	k.death_body_size = Vector2i(16, 16)
	k.z_index = 48
	return k


const PLATFORM_COUNT := 5         # Kakusu001_init2:40
const TID_ONEWY1 := 2             # one-way solid bit


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	match special:
		Special.PLATFORM_PUZZLE:
			_scan_platforms()
			# Kakusu001_init2.gml:136-139: on the ledge in the middle
			xl = puz_clm[2] << 3
			yt = (puz_row[2] << 3) - 16
		Special.WAYPOINT:
			_parse_waypoints()
			sequence_idx = 0
			_to_waypoint()
		Special.TORCHES:
			_find_ground()
	position = Vector2(xl, yt)


## set_xy: the places are its centre.
func _to_waypoint() -> void:
	xl = waypoints[sequence_idx].x - 8
	yt = waypoints[sequence_idx].y - 8


## Kakusu009_init2:24-65. Recover the _Locations extra (main.gd doesn't pass spawn
## extras to make(), so read it from the authoritative spawns.json — Kakusu009 is
## globally unique) and decode: 4 hex chars per waypoint, X = low byte << 3, Y =
## high byte << 3 (Kakusu009_init2:55-57). Fallback = room centre single waypoint.
func _parse_waypoints() -> void:
	waypoints = []
	var data := _find_locations_data()
	if data != "":
		var count := data.length() >> 2               # 4 hex chars per waypoint
		for i in count:
			var rc := data.substr(i << 2, 4).hex_to_int()   # str_hex(copy(_DATA,(_i<<2)+1,4))
			var wx := (rc & 0xFF) << 3                 # ((_rc>>0)&$FF)<<3
			var wy := ((rc >> 8) & 0xFF) << 3          # ((_rc>>8)&$FF)<<3
			waypoints.append(Vector2i(wx, wy))
	if waypoints.is_empty():
		# no _Locations -> single waypoint at (rm_w_>>3<<3, rm_h_>>3<<3) (init2:62-64)
		waypoints.append(Vector2i(solid_w << 3, solid_h << 3))


static var _spawn_db := {}

func _find_locations_data() -> String:
	if _spawn_db.is_empty():
		var f := ModFiles.open("res://data/spawns.json")
		if f != null:
			_spawn_db = JSON.parse_string(f.get_as_text())
	var tiles = _spawn_db.get("tiles", {}) if _spawn_db is Dictionary else {}
	for tk in tiles:
		for s in tiles[tk].get("spawns", []):
			if str(s.get("obj", "")) == "Kakusu009":
				for e in s.get("extras", []):
					var pos := str(e).find("_Locations")
					if pos >= 0:
						return str(e).substr(pos + "_Locations".length())
	return ""


## Kakusu001_init2 L115-133: for each of the 5 platforms, start 3 columns right of
## the previous platform's column and scan cols left->right, rows bottom->up; the
## first cell with dg_solid & 2 (one-way) becomes that platform's (CLM,ROW).
func _scan_platforms() -> void:
	if solid.is_empty() or solid_w <= 0 or solid_h <= 0:
		return
	for i in PLATFORM_COUNT:
		var prev: int = maxi(0, i - 1)
		var clm0: int = puz_clm[prev] + 3
		var found := false
		var j := clm0
		while j < solid_w and not found:
			var k := solid_h - 1
			while k >= 0:
				if solid[k * solid_w + j] & TID_ONEWY1:
					puz_clm[i] = j
					puz_row[i] = k
					found = true
					break
				k -= 1
			j += 1


func tick(player: Player) -> void:
	udp_seen = false
	_record_defeat()                             # a shot killed it since
	if go_begin():
		if player != null:
			if not _born:
				_born = true                     # GameObject_create.gml:48-49
				facing = first_dir(player)
				hspd = (8 * facing) & 255
				if special == Special.WAYPOINT:
					cur_hp = UNHURT
			_tick_live(player)
		position = Vector2(xl, yt)
		queue_redraw()
		_show_hint()
	_record_defeat()


## Kakusu_update_defeated.gml.
func _record_defeat() -> void:
	if dstate == DState.EXPLODE and not _recorded and spawn_i >= 0:
		_recorded = true
		var look := 2 if body_type != 1 else (0 if eyes_type == 1 else 1)
		SaveGame.defeat_kakusu(scene_key, spawn_i, look)


func _tick_live(player: Player) -> void:
	if special == Special.BLOCK_SWITCH:
		_tick_block_switch(player)
	elif revealed:
		_tick_base(player)
	else:
		match special:
			Special.STAB_REVEAL: _tick_hidden(player)
			Special.TORCHES: _tick_torch_challenge()
			Special.PLATFORM_PUZZLE: _tick_platform_puzzle(player)
			Special.SEQ_REVEAL: _tick_seq_reveal(player)


func _to_pc(player: Player) -> int:              # dir_to_pc_.gml
	return 1 if xl + 8 < player.xl + (Player.WW >> 1) else -1


## damage_gob(id, max(hp, 0), 0).
func _kill() -> void:
	cur_hp = 0
	GameAudio.play("_StrikeEnemy")
	die_start()


## Kakusu_update.gml. No stun stops it.
func _tick_base(player: Player) -> void:
	var rnd := GmEngineRng.irandom(255)          # one draw for the whole frame
	var ring := special == Special.WAYPOINT
	if ring:                                     # :2-41
		if _react.is_empty():
			_react = [react_sword, react_proj]
		react_sword = 0 if stun_timer > 0 else int(_react[0])
		react_proj = 0 if stun_timer > 0 else int(_react[1])
		if stun_timer == 1:
			stun_timer = 0
			sequence_idx = (sequence_idx + 1) % waypoints.size()
			_to_waypoint()
	if abilities & HOP and cs & 4 and (rnd & (jump_chance - 1)) == 0:
		facing = _to_pc(player)
		hspd = (hspd_jump * facing) & 255
		vspd = (vspd_jump + (16 if rnd < 16 else 0)) & 255
		ogr = 1
	var v := vspd
	go_update_y(VSPD_GRAV)
	if v < 128:
		vspd = mini(vspd, TERM_VEL)
	go_cs()
	if gob_2(player):
		return
	collide_pc(player)
	if ring:                                     # :61-87
		if cur_hp < UNHURT:
			if UNHURT - cur_hp >= max_hp:        # damage_gob took it for dead
				GameAudio.play("_EnemyDeath")
				_kill_count_drop()
			cur_hp = UNHURT
			stun_timer = STUN_ENEMY >> 1
		if _waypoint_crush():
			_kill()
			return
	if cs & 4:
		go_land()
	go_vspd_update1()
	if cs & 8 and cs & 4 and cs & 3:             # squeezed: out of the wall
		xl = ((xl >> 3) + (1 if hspd < 128 else 0)) << 3
	if cs & 4:
		ogr = 0
	elif ogr == 0:
		ogr = 2
	if abilities & PROJ and shot != "" and not (cs & 4) and (go_ocs() & 31) == 0 \
			and ogr == 1 and vspd >= 240 and vspd < 240 + VSPD_GRAV:
		_drop_shot()
	if cs & 4:
		if abilities & WALK:
			if not is_idle:
				if not (cs & 3) and (counter & 15) in [15, 3]:
					var fast := abilities & PHASE and ((GameObj.gcounter1 - rpb) & 255) < 128
					hspd = ((HSPD_WALK2 if fast else HSPD_WALK1) * walk_dir) & 255
					if not (sensors._probe(self, cs_rgt if hspd < 128 else cs_lft) & 1):
						step_x_44()
				counter = (counter + 1) & 255
			if timer == 0:
				is_idle = not is_idle
				timer = (MIN_DUR_IDLE if is_idle else MIN_DUR_WALK) | (rnd & 63)
				walk_dir = 1 if rnd & 1 else -1
	elif not (cs & 3):
		step_x_44()
	else:
		hspd = 0
	if special == Special.DOWNSTAB:              # :181-190
		stun_timer = 0
		hspd = 0
		cur_hp = max_hp
		if _sword_latch and player.behavior == Player.Behavior.STAB_DOWN \
				and player.yt - player.drop_y >= drop_dist:
			_kill()


## :113-122: at the top of its jump it lets a flame fall, drawn behind it.
func _drop_shot() -> void:
	var m := get_parent()
	if m == null or not m.has_method("spawn_enemy_shot"):
		return
	var s = m.spawn_enemy_shot(shot, xl + 4 + 6 * byte_dir(hspd), yt + 4, 1, self)
	if s != null:
		s.hspd = 0
		s.vspd = 16
		s.z_index = z_index - 1


## Kakusu006_update.gml (006 and 010): unseen where it is; a stab there, on or off the
## screen, brings it out on the next frame.
func _tick_hidden(player: Player) -> void:
	if sub_state == 0:
		cur_hp = UNHURT
		resolve_sword_hit(player, body_box())
		cur_hp = max_hp
		if _sword_latch:
			sub_state = 1
		return
	facing = -1
	hspd = (hspd_jump * facing) & 255
	vspd = vspd_jump
	ogr = 1
	revealed = true
	GameAudio.play("_StrikeEnemy")
	GameAudio.play("_Secret")


## A moving block (vspd != 0) overlapping the body = a lethal crush.
func _waypoint_crush() -> bool:
	if not is_inside_tree():
		return false
	for grp in ["falling_blocks", "enemies"]:
		for b in get_tree().get_nodes_in_group(grp):
			if _is_crush_block(b):
				return true
	return false


## GM `with(BlckB) if (vspd && body_collide_body(...))`: a MOVING block (vspd != 0)
## of the block family whose body overlaps ours. Pure (no tree) so it's probeable.
func _is_crush_block(b) -> bool:
	if not (b is BlockB or b is FallingBlock):
		return false
	if b.vspd == 0:
		return false
	return body_box().intersects(Rect2(b.xl, b.yt, 16, 16))


## Kakusu011_update.gml: out of the ground at Link, once the NPC_C is done.
func _tick_seq_reveal(player: Player) -> void:
	if seq_sub != SEQ_CMPL1:
		return
	facing = _to_pc(player)
	hspd = (hspd_jump * facing) & 255
	vspd = vspd_jump
	ogr = 1
	revealed = true
	seq_sub = SEQ_ACTV
	GameAudio.play("_StrikeEnemy")


## NPC_C_update.gml:58-66, `with (Kakusu)`.
func poke_seq_reveal() -> void:
	if special == Special.SEQ_REVEAL and seq_sub == SEQU:
		seq_sub = SEQ_CMPL1


## Kakusu005_update.gml: with every torch lit the crumbling bridge goes, a floor comes
## and it falls onto it.
var world_ref: TileWorld = null
var _ground_row := -1                            # GROUND_ROW, GROUND_CLM
var _ground_clm := -1


## Kakusu005_init2.gml:21-24.
func _find_ground() -> void:
	var down := find_rc_solid(1, solid_w >> 1, solid_h >> 1, 0, 1)
	_ground_row = down.y if down.y >= 0 else solid_h - 4
	_ground_clm = 8
	for c in solid_w:
		if solid[(solid_h >> 1) * solid_w + c] == 0:
			_ground_clm = c
			break


func _tick_torch_challenge() -> void:
	if sub_state == 0:
		if not is_inside_tree():
			return
		for t in get_tree().get_nodes_in_group("torches"):
			if not t.is_lit:
				return
		sub_state = 1
		return
	_fire_torch_reward()
	facing = 1 if xl + 8 < solid_w << 2 else -1
	GameAudio.play("_Secret")
	revealed = true


func _fire_torch_reward() -> void:
	if world_ref == null or not is_instance_valid(world_ref):
		return
	# kill live crumble anims + clear every crumble-bridge cell
	world_ref._anims.clear()
	for cy in world_ref.h:
		for cx in world_ref.w:
			var i := cy * world_ref.w + cx
			var v := world_ref.break_tiles[i] & 255
			if v == 163 or v == 171:
				world_ref.break_tiles[i] = 0
				world_ref.solid[i] = 0
				world_ref._erase_original_cell(cx, cy)
				world_ref._erase_runtime_cell(cx, cy)
	# the new one-way floor row: GROUND_ROW = rows-4, from the left wall's
	# inner edge rightward until an existing solid (Kakusu005_update:60-69)
	var row: int = _ground_row if _ground_row >= 0 else world_ref.h - 4
	var start := _ground_clm if _ground_clm >= 0 else 8
	for cx in range(start, world_ref.w):
		if world_ref.solid[row * world_ref.w + cx] & 255:
			break
		world_ref.write_tile(cx << 3, row << 3, TileWorld.ANIM_BG, 0xA0, 2, 0)
	GameAudio.play("_BlockBreak")
	GameAudio.play("_BridgeCrumble")


# --- 5-platform step puzzle (Kakusu001 CHLG_1A/1B) -------------------------
## The PC must start on the LEFT ledge and hop each successive one-way ledge
## left->right without touching the ground; reaching the last reveals a normal
## hopping Kakusu (Kakusu001_update).
func _tick_platform_puzzle(player: Player) -> void:
	if player == null:
		return
	var b1x: int = player.xl + (player.cs_btm[0] as Vector2i).x   # csBtm1X
	var b2x: int = player.xl + (player.cs_btm[1] as Vector2i).x   # csBtm2X
	var brow: int = (player.yt + (player.cs_btm[0] as Vector2i).y) >> 3   # csBtm1Y>>3
	if puz_sub == 1:                                   # CHLG_1A
		if player.ogr != 0:
			return
		# wINw(csBtm1X, csBtm2X-csBtm1X, CLM0<<3, 2<<3) && row == ROW0
		if _w_in_w(b1x, b2x - b1x, puz_clm[0] << 3, 2 << 3) and brow == puz_row[0]:
			for i in PLATFORM_COUNT:
				puz_active[i] = 0
			puz_next = 0
			puz_active[0] = 1
			_combo3()
			puz_sub = 2
		return
	# CHLG_1B (update L37-149)
	if player.ogr != 0 or not (player.cs & 4):
		return
	var c1: int = b1x >> 3
	var c2: int = b2x >> 3
	var in1 := c1 >= 0 and brow >= 0 and c1 < solid_w and brow < solid_h
	var in2 := c2 >= 0 and brow >= 0 and c2 < solid_w and brow < solid_h
	var s1: int = solid[brow * solid_w + c1] if in1 else 0
	var s2: int = solid[brow * solid_w + c2] if in2 else 0
	if (not in1 or s1 == 0) and (not in2 or s2 == 0):
		return                                        # not in grid / not on a solid
	if (s1 & TID_ONEWY1) or (s2 & TID_ONEWY1):
		var w := 2 << 3
		var px: int = (player.xl + (Player.WW >> 1)) - (w >> 1)   # pc.x - W/2
		var py: int = brow << 3
		for i in range(1, PLATFORM_COUNT):
			if puz_active[i] != 0:
				continue
			var c_next := _rect_in_rect(px, py, w, 1 << 3,
				puz_clm[i] << 3, puz_row[i] << 3, 2 << 3, 1 << 3)
			var c_prev := _rect_in_rect(px, py, w, 1 << 3,
				puz_clm[i - 1] << 3, puz_row[i - 1] << 3, 2 << 3, 1 << 3)
			if c_next or c_prev:
				if c_next:
					puz_active[i] = 1
					if i + 1 == PLATFORM_COUNT:
						_reveal_kakusu()
						return
					else:
						puz_next = i + 1
						_combo3()
				return                                # qualified platform: skip reset
			break                                     # wrong platform -> reset
	# reset the sequence
	for i in PLATFORM_COUNT:
		puz_active[i] = 0
	_combo3()
	puz_sub = 1


## init2:9 VSPD_REVEAL = vspd_jump (158); hspd = (hspd_jump*-1)&255 = 224 (-2 px/f);
## vspd 158 = -6.125 px/f (Kakusu_init:18). stun 48 (STUN_DURATION1).
func _reveal_kakusu() -> void:
	revealed = true
	facing = -1
	hspd = (hspd_jump * -1) & 255                      # 224
	vspd = vspd_jump                                   # 158
	ogr = 1
	stun_timer = 48
	GameAudio.play("_StrikeEnemy")
	GameAudio.play("_Secret")                          # SND_REVEAL


func _combo3() -> void:                                # aud_play_combo1(3)
	GameAudio.play("_BridgeCrumble")
	GameAudio.play("_ElevatorMove")


func _w_in_w(a0: int, a1: int, a2: int, a3: int) -> bool:
	return a0 < (a2 + a3) and (a0 + a1) > a2


func _rect_in_rect(x: int, y: int, w: int, h: int, x2: int, y2: int, w2: int, h2: int) -> bool:
	return x < (x2 + w2) and y < (y2 + h2) and (x + w) > x2 and (y + h) > y2


# --- falling-block switch (Kakusu014) --------------------------------------
## Kakusu014_update.gml. It never hurts, and hits do nothing but turn the switch.
func _tick_block_switch(player: Player) -> void:
	if is_inside_tree():
		for sp in get_tree().get_nodes_in_group("spawners"):
			if sp is FallingBlockSpawner:
				(sp as FallingBlockSpawner).is_active = sub_state == 1
	if _waypoint_crush():
		_kill()
		return
	is_idle = sub_state == 1
	vitals_tick()
	if sub_timer > 0:
		sub_timer -= 1
	elif sub_state == 1:
		sub_timer = 16
		sub_state = 0
	else:
		cur_hp = UNHURT
		gob_2a(player)
		stun_timer = 0
		hspd = 0
		cur_hp = max_hp
		if _sword_latch:
			sub_timer = 512
			sub_state = 1


## Kakusu001_draw.gml: the next ledge to step on, drawn over the room's own.
func _show_hint() -> void:
	var on := special == Special.PLATFORM_PUZZLE and not revealed and dstate == DState.NORMAL
	if _hint == null:
		if not on:
			return
		_hint = Node2D.new()
		_hint_tiles = Node2D.new()
		_hint.z_as_relative = false
		_hint.z_index = hint_z
		_hint.draw.connect(_draw_hint_back)
		_hint_tiles.draw.connect(_draw_hint_tiles)
		_hint.add_child(_hint_tiles)
		add_child(_hint)
	_hint.visible = on
	if on:
		var i := _hint_idx()
		_hint.position = Vector2((puz_clm[i] << 3) - xl, (puz_row[i] << 3) - yt)
		if hint_layer != null and is_instance_valid(hint_layer):
			_hint_tiles.material = hint_layer.material
		_hint.queue_redraw()
		_hint_tiles.queue_redraw()


func _hint_idx() -> int:
	for i in PLATFORM_COUNT:
		if puz_active[i] == 0:
			return i
	return PLATFORM_COUNT - 1


func _draw_hint_back() -> void:
	var m := get_parent()
	_hint.draw_rect(Rect2(0, 0, 16, 16),
		m.backdrop_color if m != null and "backdrop_color" in m else Color.BLACK)


func _draw_hint_tiles() -> void:
	var part: Array = HINT_PARTS[_hint_idx()]
	for j in 4:
		var at := Vector2((j & 1) << 3, (j >> 1) << 3)
		_hint_tiles.draw_texture_rect_region(
			load("res://assets/tilesets/%s.png" % HINT_TS[part[j]]),
			Rect2(at, Vector2(8, 8)), Rect2(at + Vector2(0, 112), Vector2(8, 8)))


static func _art(nm: String) -> Texture2D:
	if not _tex.has(nm):
		_tex[nm] = load("res://assets/enemies/%s_0.png" % nm)
	return _tex[nm]


## A pupil or mouth: spr_1x1_WHT, 2 wide, in the palette's "B".
func _dot(off: Vector2, h: int) -> void:
	if _blue == null:
		var im := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		im.fill(Color(0, 0, 1))
		_blue = ImageTexture.create_from_image(im)
	draw_texture_rect(_blue, Rect2(_anchor() + off, Vector2(2, h)), false)


## Kakusu_udp.gml, Kakusu014_udp.gml. It never turns round.
func udp() -> void:
	udp_seen = true
	udp_idle = is_idle
	udp_switch = sub_state == 1
	udp_floor = cs & 4 != 0
	udp_pose = 0
	if special == Special.BLOCK_SWITCH:
		udp_pose = 1 if udp_switch and GameObj.gcounter1 & 4 else 0
	elif is_idle:
		udp_pose = 0 if GameObj.gcounter1 & 4 else 1
	elif (counter & 12) == 0:
		udp_pose = 2


## Kakusu_draw.gml
func _draw() -> void:
	if not revealed or not (udp_seen if dstate == DState.NORMAL else death_body_visible()):
		return
	var pose := udp_pose
	var y := float(draw_y)                       # draw_gm adds it by itself
	draw_gm(_art(SMALL[pose]), false, Vector2(0, -2))
	draw_gm(_art(BODY[body_type][pose]), false)
	if body_type == 2:
		return
	if eyes_type == 1:
		draw_gm(_art(EYES1[pose]), false, Vector2(0, -2 if pose == 2 else 0))
		_dot(Vector2(-1, y + (1 if pose == 2 else 3)), 1 if udp_floor else 2)
	elif special == Special.BLOCK_SWITCH and udp_switch:
		draw_gm(_art(EYE2_WIDE), false, Vector2(0, 2))
		_dot(Vector2(-1, y + 1), 2)
	elif special != Special.BLOCK_SWITCH and not udp_idle:
		draw_gm(_art(EYE2_OPEN), false, Vector2(0, 2))
		_dot(Vector2(-1, y + 1), 1)
	else:
		draw_gm(_art(EYE2_SHUT), false, Vector2(0, 2))
