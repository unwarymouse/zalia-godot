class_name EnemyBoggnipp
extends GameObj
## GM Boggnipp (Boggnipp_update / init1-2): a FLYING charger that hovers at a
## fixed height (YT_IDLE = spawn_yt - 5), paces at HSPD_PACE, and when the PC
## enters AGRO_DIST within a vertical band it CHARGES at HSPD_CHARGE; on reaching
## ATTACK_DIST it HOPS (a short vertical arc) and RESETs, backing off RESET_DIST
## before charging again. Reverses at walls / room edges. No gravity.

enum St { IDLE, CHARGE, JUMP, RESET }

const HSPD_PACE := 12
const HSPD_CHARGE := 32
const VSPD_JUMP := 234          # 4.4 byte: up ~1.4 px/f
const ATTACK_DIST := 80
const AGRO_DIST := ATTACK_DIST + 128     # 208
const RESET_DIST := ATTACK_DIST + 32     # 112
const YT_OFFSET := -5

var ver := 1
var ww := 16
var hh := 16
var facing := -1
var counter := 0
var dead := false
var state: int = St.IDLE
var impel := 0                  # hspd_impel: the charge/pace direction (0 = not started)
var hspd_dir := 0               # the way it really moves
var yt_idle := 0
var _tex_a: Texture2D
var _tex_b: Texture2D


static func make(e: Dictionary, version: int) -> EnemyBoggnipp:
	var b := EnemyBoggnipp.new()
	b.ver = version
	b.set_cs_row(4)
	b.set_vitals(int(e.get("hp", 3)), int(e.get("xp", 5)))
	b.pal_override = "ORG"
	b.apply_mob_palette("ORG")
	b.death_body_size = Vector2i(16, 16)
	b.z_index = 48
	b._tex_a = load("res://assets/enemies/spr_Boggnipp_1a_0.png")
	b._tex_b = load("res://assets/enemies/spr_Boggnipp_1b_0.png")
	return b


## GM init2: YT_IDLE = spawn_yt + YT_OFFSET, then set_xlyt(xl, YT_IDLE).
func place_px(px: int, py: int) -> void:
	xl = px
	yt_idle = py + YT_OFFSET
	yt = yt_idle
	position = Vector2(xl, yt)


func _signed_hspd() -> int:
	return hspd if hspd < 128 else hspd - 256


## Ramp hspd by +-1 toward a signed target (Boggnipp's gradual accel).
func _accel_to(target: int) -> void:
	var h := _signed_hspd()
	if h < target:
		h += 1
	elif h > target:
		h -= 1
	else:
		return
	hspd = h & 255
	hspd_dir = 1 if hspd < 128 else -1


func take_create_dir(player: Player) -> void:
	super(player)
	facing = create_dir                      # GameObject_create.gml:48


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		_tick_live(player)
	position = Vector2(xl, yt)
	queue_redraw()


func _tick_live(player: Player) -> void:
	if impel == 0:                                 # Boggnipp_init2.gml:10-12
		impel = _to_pc(player)
	if hspd_dir == 0:
		hspd = (HSPD_PACE * impel) & 255
		hspd_dir = impel
	if stun_timer > 0:                             # Boggnipp_update.gml:1-5
		gob_2(player)
		return
	go_cs()
	gob_2(player)
	collide_pc(player)

	# :14-29 the room's edge or a wall on either side turns it round
	var room_w := solid_w << 3
	var x := xl + 8
	var turn := (xl - 16 < 0 or xl + ww + 16 > room_w) and impel == (1 if x > room_w >> 1 else -1)
	if not turn:
		for o in cs_rgt + cs_lft:
			turn = turn or (collide_solid_grid(xl + o.x, yt + o.y) & 1) != 0
	if turn:
		impel = -impel
		hspd = (mini(abs8b(hspd), HSPD_PACE) * impel) & 255
		counter = 0
	var prev := yt
	step_x_44()
	go_update_y(0)
	facing = impel

	var dist := absi(x_centre() - (player.xl + 8))
	match state:
		St.IDLE:
			counter = (counter + 1) & 255
			if counter == 0:
				impel = -impel
			_accel_to(HSPD_PACE * impel)
			# :43 |y - pc.y| <= pc.hh - hh_ + 16
			if dist <= AGRO_DIST and absi(yt + 8 - player.cy()) <= player.hh() - 8 + 16:
				counter = 0
				impel = _to_pc(player)
				state = St.CHARGE
		St.CHARGE:
			_accel_to(HSPD_CHARGE * impel)
			var d := ATTACK_DIST
			# :66 the PC runs the same way, or the raft goes (or lies) that way
			if _raft_dir() == hspd_dir or (player.hspd != 0 and byte_dir(player.hspd) == hspd_dir):
				d = ATTACK_DIST >> 1
			if dist <= d:
				if abs8b(hspd) >= (HSPD_CHARGE >> 1):
					yt = yt_idle - 1
					vspd = VSPD_JUMP
					state = St.JUMP
				else:
					state = St.RESET
		St.JUMP:
			if yt != yt_idle:
				if (1 if yt_idle > prev else -1) != (1 if yt_idle > yt else -1):
					yt = yt_idle
					vspd = 0
					state = St.RESET
				else:
					vspd = (vspd + (1 if yt < yt_idle else -1)) & 255
		St.RESET:
			_accel_to(HSPD_CHARGE * impel)
			if dist >= RESET_DIST:
				impel = _to_pc(player)
				state = St.CHARGE


## sign_(PlatformRaft.hspd < 128), 0 = no raft in the room.
func _raft_dir() -> int:
	if is_inside_tree():
		for r in get_tree().get_nodes_in_group("rafts"):
			if not r.is_queued_for_deletion():
				return 1 if r.hspd < 128 else -1
	return 0


func x_centre() -> int:
	return xl + (ww >> 1)


func _to_pc(player: Player) -> int:                 # dir_to_pc_.gml
	return 1 if x_centre() < player.xl + 8 else -1


var udp_tex: Texture2D
var udp_flip := false


## Boggnipp_udp.gml:2-3: GOB_udp_1(8 << (sub_state == IDLE))
func udp() -> void:
	udp_tex = _tex_b if GameObj.gcounter1 & (16 if state == St.IDLE else 8) else _tex_a
	udp_flip = facing < 0


func _draw() -> void:
	if not udp_shown():
		return
	draw_gm(udp_tex, udp_flip)
