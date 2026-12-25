class_name EnemySnaraa
extends GameObj
## GM Snaraa (Snaraa_init1/2, _update, _update_1.._4, _udp, _draw): a snake hidden in a
## wall. When the PC stands in front of it, in range and at its height, it shakes,
## shoots out along its row to the next wall, turns round and hides there.

enum St { IDLE, AGRO, ATK, LAND, SETTLE }

const HSPD_MIN := 4
const HSPD_MAX := 48
const AGRO_DIST := 192                   # AGRO_DIST0
const AGRO_DUR := 48
const SETTLE_DUR := 28
const COOLDOWN_DUR := 192 - SETTLE_DUR

var ver := 1
var agro_dist := AGRO_DIST               # the row's _AgroDistance (Snaraa_init2.gml:19-40)
var ww := 16
var hh := 16
var facing := -1
var dead := false
var state: int = St.IDLE
var timer := 0
var path_dir := 2                        # 1 right, 2 left
var path_dist := 0
var rc_a := Vector2i.ZERO                # column, row of the path's two ends
var rc_b := Vector2i.ZERO
var rc_a2 := Vector2i.ZERO               # and the wall cell behind each end
var rc_b2 := Vector2i.ZERO
var _land_dist := 0                      # dist_remain_landing_start
var _land_hspd := 0                      # hspd_landing_start
var _tex: Array = []                     # SPR_1, SPR_2, SPR_3


static func make(e: Dictionary, version: int) -> EnemySnaraa:
	var s := EnemySnaraa.new()
	s.ver = version
	s.set_cs_row(4)
	s.body_hb_idx = 23
	s.set_vitals(int(e.get("hp", 24)), int(e.get("xp", 5)))
	s.pal_override = "BLU"
	s.apply_mob_palette("BLU")
	s.death_body_size = Vector2i(16, 16)
	s.z_index = 48
	s.agro_dist = int(e.get("agro_distance", AGRO_DIST))
	for i in [3, 2, 1]:
		s._tex.append(load("res://assets/enemies/spr_Snaraa_1a_%d_WRB_0.png" % i))
	return s


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)
	# Snaraa_init2.gml:1-17: it faces away from the wall on its left
	facing = 1 if _cell((xl >> 3) - 1, yt >> 3) == 1 else -1
	path_dir = 1 if facing > 0 else 2
	hspd = 0
	path_dist = _path_len((xl + 8) >> 3)
	_set_path()
	timer = 64


func _cell(c: int, r: int) -> int:
	if c < 0 or r < 0 or c >= solid_w or r >= solid_h:
		return 0
	return solid[r * solid_w + c] & 255


func _dir() -> int:
	return bit_dir(path_dir & 3)


## Snaraa_update_1.gml: the free length from column `clm` to the next wall
## (find_clm_solid), or to the edge of the camera's range.
func _path_len(clm: int) -> int:
	var dir := _dir()
	var row := (yt + 8) >> 3
	var c := clm
	var hit := false
	while c >= maxi(0, GmView.cam_xl_min() >> 3) and c < mini(solid_w, GmView.cam_xr_max() >> 3) \
			and row >= maxi(0, GmView.cam_yt_min() >> 3) \
			and row < mini(solid_h, GmView.cam_yb_max() >> 3):
		if _cell(c, row) & 1:
			hit = true
			break
		c += dir
	var end := (c + (1 if dir < 0 else 0)) << 3
	if not hit or c == clm:
		var half := (GmView.cam_xr_max() - GmView.cam_xl_min()) >> 1
		end = GmView.cam_xl_min() + half + half * dir
	return absi((clm << 3) - (end - 8 * dir))


## Snaraa_update_2.gml.
func _set_path() -> void:
	var dir := _dir()
	var row := (yt + 8) >> 3
	rc_a = Vector2i((xl + 8) >> 3, row)
	rc_b = Vector2i((xl + 8 + path_dist * dir) >> 3, row)
	rc_a2 = rc_a + Vector2i(-2 if dir > 0 else 1, 0)
	rc_b2 = rc_b + Vector2i(1 if dir > 0 else -2, 0)


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		_tick_live(player)
	position = Vector2(xl, yt)
	queue_redraw()


func _tick_live(player: Player) -> void:
	if stun_timer > 0:                             # :2-6
		_update_4(player, false)
		return
	var live := state == St.ATK or state == St.LAND   # BodyHB_idx is 0 otherwise
	match state:
		St.IDLE:
			hspd = 0
			if timer == 0 and _sees(player):
				timer = AGRO_DUR
				state = St.AGRO
		St.AGRO:
			if timer == 0:
				hspd = (HSPD_MIN * _dir()) & 255
				timer = 16
				state = St.ATK
		St.ATK:
			_attack()
		St.LAND:
			_land()
		St.SETTLE:
			if timer == 0:
				timer = COOLDOWN_DUR
				state = St.IDLE
	_update_4(player, live)
	if state != St.IDLE:
		collide_pc(player)
	if hspd != 0:
		step_x_44()
	if vspd != 0:
		go_update_y(0)


## Snaraa_update_4.gml. In its wall it has no BodyHB row: it hurts nobody, but the sword
## still finds the box where it lies (update_body_hb_1a.gml leaves that alone).
func _update_4(player: Player, live: bool) -> void:
	go_cam()
	vitals_tick()
	gob_2a(player)
	if not live:
		touching = false


## :11: on screen, in front, in range, its centre within the PC's height.
func _sees(player: Player) -> bool:
	var pcx := player.xl + (Player.WW >> 1)
	return GmView.ocs_hv4(GmView.ocs(xl + 8, yt + 8, ww, hh)) \
		and GmView.ocs_hv4(GmView.ocs(pcx, player.cy(), Player.WW, player.hh())) \
		and facing == (1 if xl + 8 < pcx else -1) and absi(xl + 8 - pcx) <= agro_dist \
		and yt + 8 >= player.yt and yt + 8 <= player.yt + player.hh()


## :29-52: faster by 1/16 px each frame, braking over the last quarter of the way.
func _attack() -> void:
	var dir := _dir()
	hspd = (clampi(abs8b(hspd) + 1, HSPD_MIN, HSPD_MAX) * dir) & 255
	if _cell(rc_b2.x, rc_b2.y) != 1:                   # its landing wall is gone
		path_dist = _path_len(rc_a.x)
		rc_b.x = ((rc_a.x << 3) + path_dist * dir) >> 3
		rc_b2 = rc_b + Vector2i(1 if dir > 0 else -2, 0)
	if ((rc_b.x << 3) - (path_dist >> 2) * dir - (xl + 8)) * dir <= 0:
		_land_dist = absi(xl + 8 - (rc_b.x << 3))
		_land_hspd = abs8b(hspd)
		state = St.LAND


## :53-101.
func _land() -> void:
	var dir := _dir()
	var remain := ((rc_b.x << 3) - (xl + 8)) * dir     # Snaraa_update_3
	var target := 32 if facing == dir else 0
	var spd := 4
	if remain > 0:
		spd = mini(FixedMath.gm_round(4 + (_land_hspd - 4) * (float(remain) / _land_dist)), HSPD_MAX)
	hspd = (spd * dir) & 255
	if remain > target:
		return
	facing = -dir
	if target:
		return
	xl = (rc_b.x << 3) - 8
	vspd = 0
	hspd = 0
	_land_hspd = 0
	_land_dist = 0
	path_dir ^= 3
	path_dist = _path_len((xl + 8) >> 3)
	_set_path()
	if _cell(rc_a2.x, rc_a2.y) != 1:                   # no wall to hide in: off again
		timer = 64
		state = St.ATK
	else:
		timer = SETTLE_DUR
		state = St.SETTLE


## The row's _PIBGR1 (GameObject_create_3a.gml) in place of Snaraa_init1.gml's PI_MOB_BLU.
func wear_bgr(m: Material) -> void:
	_bgr = m
	if m != null:
		material = m


func apply_mob_palette(idx: String, dungeon := false) -> void:      # the room's light too
	super(idx, dungeon)
	if _bgr != null:
		material = _bgr


var _bgr: Material = null
var udp_pose := 0
var udp_yoff := 0
var udp_flip := false


## Snaraa_udp.gml. It also gives `palidx` the wall's palette, but update_EF11.gml:18 writes
## palidx_base over that: in its wall or out of it, it wears its own.
func udp() -> void:
	var t := gm_timer(timer)
	udp_flip = facing < 0
	udp_yoff = 0
	udp_pose = 0
	match state:
		St.AGRO:
			if (t & 3) == 0:
				udp_yoff = 1 if t & 8 else -1
		St.ATK:
			udp_pose = 1 if t > 0 else 2
		St.LAND:
			udp_pose = 2
		St.SETTLE:
			udp_pose = 2 if t > SETTLE_DUR - 16 else 1


func _draw() -> void:
	if not udp_shown():
		return
	if state == St.IDLE or state == St.AGRO:           # Snaraa_draw.gml:6-9 over the wall
		var mn := get_parent()
		draw_rect(Rect2(0, 0, ww, hh), mn.backdrop_color if mn != null and "backdrop_color" in mn else Color.BLACK)
	draw_gm(_tex[udp_pose], udp_flip, Vector2(0, udp_yoff))
	if udp_pose == 2:                                  # :11-14 the eye
		draw_rect(Rect2(8 + (-2 if udp_flip else 1), 6 + udp_yoff, 1, 1), Color.WHITE)
