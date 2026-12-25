class_name EnemyFenser
extends GameObj
## Fenser = obj 28 HelmetheadHead01 (data_go_prop1(28, "Fenser", 310),
## GameObjectData_Create.gml:1339-1342): the helmet a hit knocks off
## Helmethead. Scripts 595/596/597 = Fenser_init1 / Fenser_init2 /
## Fenser_update (scripts_index.json). Data row HelmetheadHead01 01: PIc,
## HBv 22, CSm 16, HP_IDX 21, atk 2, XP 0, RSPc, drop 0, SWDa, PRJd, THNb.
##
## Fenser_update has NO GOB_body_collide_pc_sword / GOB_update_2 call: the
## PC sword never touches it (only PC-body contact, THUNDER and the boss
## chain-kill reach it). It bounces up to Bounce_MAX times, then rises to
## Rise_yt and drifts, re-facing the PC every 256 frames and firing a
## Bullet1 every 128 control ticks when facing the PC.
##
## Coordinates: (xl, yt) = GM top-left on placement 310 spr_Helmethead_head_1
## (8x16, origin 4,8): GM x = xl + 4, y = yt + 8.

const WW := 8
const HH := 16
const BOUNCE_MAX := 3        # Fenser_init1.gml:10
const BOUNCE_VSPD := 32      # Fenser_init1.gml:11
const RISE_DIST := 96        # Fenser_init2.gml:2 _DIST
const HP_IDX_HEAD := 28      # Helmethead_update.gml:94 HP_IDX = 28
# Fenser_update.gml:125-126 str_hex tables, one byte per _idx
const SHOT_VSPD := [0x16, 0x14, 0x13, 0x11, 0x0F, 0x0E, 0x0D, 0x0B]
const SHOT_HSPD := [0x06, 0x0A, 0x0D, 0x0F, 0x11, 0x12, 0x13, 0x13]
# dg_CS_OFF row 16 (CSm, init_cs_points_data.gml:270-285; w 8, h 16)
const CS_TOP := [Vector2i(4, 1), Vector2i(4, 1)]
const CS_BTM := [Vector2i(4, 13), Vector2i(4, 13)]
const CS_RGT := [Vector2i(7, 5), Vector2i(7, 12)]
const CS_LFT := [Vector2i(0, 5), Vector2i(0, 12)]

var ww := WW
var hh := HH
var facing := 1              # facing_dir
var counter := 0
var control := 0             # Fenser_init1.gml:3
var timer := 0
var hspd_dir := 1
var vspd_dir := 1
var rise_YT := 0             # Rise_YT (init2)
var rise_yt := 0             # Rise_yt
var rise_done := 0
var bounce_vspd := 0
var is_from_helmethead := 0
var head_tex: Texture2D = null
var dead := false
var _cs16 := false           # cs & 16 (GOB_body_collide_pc_body_1a)


func _init() -> void:
	cs_top = CS_TOP
	cs_btm = CS_BTM
	cs_rgt = CS_RGT
	cs_lft = CS_LFT
	oneway_uses_vsub = true


## GameObject_create(px, py, 28, 1) (Helmethead_update.gml:89): the create
## runs Fenser_init1 + the data row + Fenser_init2 with spawn_xl/yt = the
## arguments; init2 scans the ground under GM x from spawn_yt.
static func make(px: int, py: int, sol: PackedInt32Array, sw: int, sh: int) -> EnemyFenser:
	var f := EnemyFenser.new()
	f.solid = sol
	f.solid_w = sw
	f.solid_h = sh
	f.xl = px
	f.yt = py
	f.position = Vector2(px, py)
	f.set_combat("HelmetheadHead01", 1)       # body_hb 22, atk 2, BLU, THNb 2, PRJd
	f.set_vitals(StatTables.DL_HP_DEFAULT[21], 0)   # data HP_IDX 21 (overwritten by the creator)
	f.init2()
	return f


## Fenser_init2.gml:1-12. GROUND_Y = get_ground_y(x, spawn_yt, 1, spawn_yt)
## (x = the GM centre xl + 4); a found ground (truthy) -> Rise_YT =
## GROUND_Y - 96, else ((viewYB() >> 3) << 3) - 24 - 96.
func init2() -> void:
	apply_mob_palette("BLU")                  # :1 GO_init_palidx(PI_MOB_BLU)
	var ground := GameObj.get_ground_y(solid, solid_w, solid_h, xl + (WW >> 1), yt, 1, yt)
	if ground:
		rise_YT = ground - RISE_DIST
	else:
		rise_YT = ((GmView.yb() >> 3) << 3) - 24 - RISE_DIST
	rise_yt = rise_YT


func tick(player: Player) -> void:
	if dead:
		return
	if death_tick():
		return
	if timer > 0:
		timer -= 1                            # update_GameObjectMgr pump
	# GameObjectB_step.gml:7 GO_update_cam_vars: this frame's ocs
	var o := GmView.ocs(xl + (WW >> 1), yt + (HH >> 1), WW, HH)
	vitals_tick()                             # :2 update_EF11
	if player != null:
		# :3 GOB_body_collide_pc_body_1a.gml:1-12 then :4-7 enemy_collide_pc_body
		var pco := GmView.ocs(player.xl + (Player.WW >> 1), player.yt + (Player.HH >> 1),
			Player.WW, Player.HH)
		_cs16 = body_hb_idx != 0 and SpinTrap.can_collide_this_frame(update_idx) \
			and stun_timer == 0 and GmView.ocs_h2(o) and not (pco & 4) \
			and body_box().intersects(player.body_box())
		if _cs16 and player.iframes_timer == 0:
			player.take_damage_from(xl + (WW >> 1), false, attack_level, -1, self)
	step_x_44()                               # :8 updateX
	_update_cs()                              # :9 GO_update_cs
	if counter < BOUNCE_MAX:
		_bounce_step(player)
	elif not rise_done and yt >= rise_yt:
		# :77-85 parked at the rise line: nudge up 2 px whenever timer is out
		hspd = 0
		vspd = 0
		if not timer:
			yt -= 2
	else:
		_drift_step(player)
	if hspd:
		hspd_dir = 1 if hspd < 128 else -1   # :144-147 sign_(hspd < 128)
	if vspd:
		vspd_dir = 1 if vspd < 128 else -1   # :148-151
	position = Vector2(xl, yt)
	queue_redraw()


## GO_update_cs_1.gml:2 `_HSPD_DIR = -sign_(hspd & 128)`: right when hspd
## is non-negative (sign_(0) = -1), else left.
func _update_cs() -> void:
	update_cs_base(1 if hspd < 128 else -1)


## Fenser_update.gml:10-76 (counter < Bounce_MAX).
func _bounce_step(player: Player) -> void:
	if cs & 3:
		# :12-27 wall: reflect, step out of the wall, clank
		hspd_dir = 1 if not (cs & 1) else -1          # -sign_(cs & 1)
		hspd = (FixedMath.abs8b(hspd) * hspd_dir) & 255
		var amt := 0
		if cs & 1:
			amt = -((xl + (CS_RGT[0] as Vector2i).x) & 7) - 1
		else:
			amt = -((xl + (CS_LFT[0] as Vector2i).x) & 7) + 8 + 1
		xl += amt
		GameAudio.play("_HitShield")
	var y_max := GmView.yb() + 8                      # :28 viewYB() + 8
	if cs & 4 or (yt + (HH >> 1)) >= y_max:
		timer = 48
		hspd = (hspd >> 1) | (hspd & 128)             # :32 arithmetic halve
		if not counter:
			bounce_vspd = BOUNCE_VSPD
		vspd = -bounce_vspd & 255
		bounce_vspd -= 8
		if not (cs & 4):
			vspd = 0
		counter = (counter + 1) & 255
		if cs & 4:
			GameAudio.play("_HitShield")
			# :47 set_xy(x, ((csBtm1Y >> 3) << 3) - (csBtm1Y - y)) -> snap the
			# bottom sensor to its tile top
			var cby := yt + (CS_BTM[0] as Vector2i).y
			yt -= cby & 7
		else:
			if rise_done:
				if player != null and player.yt > rise_YT:
					rise_yt = player.yt
				else:
					rise_yt = rise_YT
			if not is_from_helmethead:
				rise_yt = rise_YT
			rise_done = 0
			yt = y_max - (HH >> 1)                    # :67 set_xy(x, _Y_MAX)
		if not (cs & 4) or bounce_vspd <= 8:
			counter = BOUNCE_MAX + (0 if (BOUNCE_MAX & 1) else 1)   # :71
	step_y_44()                                       # :74 updateY
	vspd = (vspd + 2) & 255


## Fenser_update.gml:86-143: hover-bob, face the PC every 256 frames, shoot.
func _drift_step(player: Player) -> void:
	rise_done = 1
	step_y_44()
	var d := -1 if (counter & 1) else 1
	vspd = (vspd + d) & 255
	if vspd == ((24 * d) & 255):
		counter = (counter + 1) & 255
		# :99 g.mod_FenserFix1 = 1 (init_mod_control_props.gml:160-161)
		if not counter:
			rise_done = 0
	if player == null:
		return
	var to_pc := 1 if xl < player.xl else -1         # dir_to_pc.gml
	if GameObj.gcounter1 == 0:                        # :107 !g.counter1
		facing = to_pc
		hspd = (6 * facing) & 255
	control = (control + 1) & 255
	if not (control & 127) and facing == to_pc and Projectile.avail_uidx_goc(32) != -1:
		var idx := go_dist1(player.xl, xl)
		if idx & 128:
			idx ^= 255
		idx = ((idx - 20) & 255) >> 4
		if idx < 8:
			_fire(player, idx)


## goDist1.gml:1-5: (pc.xl & 255) + byte(~(xl & 255)) + (pc.xl in 0..7), & 255.
static func go_dist1(pc_xl: int, my_xl: int) -> int:
	var r := (pc_xl & 255) + ((~(my_xl & 255)) & 255)
	r += 1 if (pc_xl >= 0 and pc_xl <= 7) else 0
	return r & 255


## Fenser_update.gml:123-140: GOC1_create(xl, yt, facing_dir, Bullet1 233,
## ver 1, id, PI_MOB_BLU), table speeds (hspd ^ 255 when facing left: GML
## !(-1) is true), then set_xy at the OG-view-wrapped head position:
## _y1 = view_yt_og - 8, _y = ((yt - _y1) + 5), x = xl + 4 + (_y > 255)
## + xoff, y = _y1 + (_y & 255) + yoff -> port xl = xl + 4 + carry,
## yt = _y1 + (_y & 255). view_yt_og = clamp(pc.y - 120, cam_yb_min() -
## 240, cam_yb_max() - 240) (update_view_og.gml:6).
func _fire(player: Player, idx: int) -> void:
	var host := get_parent()
	if host == null:
		return
	var yt_og := clampi(player.cy() - 120,
		GmView.cam_yb_min() - 240, GmView.cam_yb_max() - 240)
	var y1 := yt_og - 8
	var yy := (yt - y1) + 5
	var px := xl + 4 + (1 if yy > 255 else 0)
	var py := y1 + (yy & 255)
	var pr := Projectile.make("bullet1", px, py, facing, solid_w << 3)
	pr.owner_go = self
	pr.apply_mob_palette("BLU")
	pr.vspd = SHOT_VSPD[idx]
	pr.hspd = SHOT_HSPD[idx] ^ (255 if facing != 1 else 0)
	pr.solid = solid
	pr.solid_w = solid_w
	pr.solid_h = solid_h
	pr.z_index = RenderLayers.HOSTILE_PROJ   # Projectile_init.gml:5-6 depth -34
	pr.add_to_group("enemies")
	pr.add_to_group("goc")
	pr.add_to_group("spawned")
	host.add_child(pr)


var udp_flip := false


func udp() -> void:                    # GO_udp_1.gml alone; it has no script of its own
	udp_flip = facing < 0


func _draw() -> void:
	if udp_shown():
		draw_gm(head_tex, udp_flip)
