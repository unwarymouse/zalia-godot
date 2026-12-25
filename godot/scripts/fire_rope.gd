class_name FireRope
extends GameObj
## GM FiRoA (obj 217, "FireRope", parent GOB2 116): a rotating line of
## fireballs about a fixed pivot. Placed by data_spin_trap() (a PRIO row;
## spawns.json `length` = fireball count, `dir`, `duration`, `angle`).
## Scripts (GameObjectData_Create.gml:448): init1 808, init2 809, update 810,
## udp 811, draw 812.
##
## Fireball i in [0, fireball_count) sits at pivot + round(lengthdir(i << 3,
## angle)) (FireRope_draw.gml:6-13, colliding_FireRope.gml:8-12); the pivot is
## (spawn_xl, spawn_yt) = the data row's (x, y). The instance x/y is the rope
## TIP (len = fireball_count << 3, FireRope_update.gml:3) and is placed BEFORE
## the angle advances, so it lags the fireballs by one step; GM uses it only as
## the PC_take_damage pushback origin. Angle: angle += speed1 * -spin_dir, then
## `angle <= 0 ? angle + 360 : angle mod 360` (:4-12), speed1 = 360 / rev_dur /
## room_speed (FireRope_init2.gml:30) -- GM reals; only angle/speed1/lengthdir
## are floats, every pixel is a GM round().
##
## Contact (FireRope_update.gml:14-24): no BodyHB (BodyHB_IDX = -1, init2:4) and
## no sword/projectile reaction (react_sword/react_proj 0); each frame cs &= ~16,
## then on GO_can_collide_this_frame frames a fireball point inside the PC
## BodyHB sets cs |= 16 -> enemy_collide_pc_body (atk 3, data_go_prop2 FiRoA01).
## Palette: HostileFire_init_1(PI_MOB_ORG) with FIRE_PI_SYSTEM_VER = 1
## (p_init.gml:197) -> plain PI_MOB_ORG, never darkened (FiRoA 217 is in
## GO_pal_qual_lit.gml:1). GM depth -16 (GameObjectB_init.gml:9-16).
## Torches ignite on contact via colliding_FireRope (TorchA_update.gml:30-40).

const SPR_A := "spr_Fireball2"            # 364 (FireRope_init1.gml:2), 8x16 origin (4,8)
const SPR_ORIGIN := Vector2(4, 8)
const ROOM_SPEED := 60                    # g_Room_Start.gml:18

var ver := 1
var ww := 8                               # placement sprite 528 spr_Placement_08x08
var hh := 8
var spawn_xl := 0
var spawn_yt := 0
var gx := 0                               # GM x (rope tip)
var gy := 0
var fireball_count := 6                   # FireRope_init1.gml:4-5 defaults
var spin_dir := 1                         # :6-7
var rev_dur := 6                          # :8-9
var speed1 := 1.0                         # :10-11 (replaced in init2)
var angle := 0.0                          # :12-13
var rotation_deg := 0                     # :14 `rotation`
var can_draw_self := false

static var _tex: Texture2D


static func from_spawn(row: Dictionary, _obj_name: String, ver_: int) -> GameObj:
	return make(row, ver_)


static func make(row: Dictionary, ver_: int) -> FireRope:
	var r := FireRope.new()
	r.ver = ver_
	# FireRope_init2.gml:6-29
	if row.has("length"):
		r.fireball_count = int(row["length"])
	if row.has("dir"):
		r.spin_dir = signi(int(row["dir"]))   # :17 SPIN_DIR = sign(SPIN_DIR)
	if row.has("duration"):
		r.rev_dur = int(row["duration"])
	if row.has("angle"):
		r.angle = float(int(row["angle"]))
	r.speed1 = 360.0 / float(r.rev_dur) / float(ROOM_SPEED)   # :30
	# init2:1 HostileFire_init_1(PI_MOB_ORG) runs AFTER GameObject_create_3a's
	# spawn palette, so ORG always wins
	r.pal_override = "ORG"
	r.set_combat("FiRoA", ver_)
	r.body_hb_idx = -1                    # init2:4-5 BodyHB_IDX = -1
	r.attack_level = int(CombatData.obj("FiRoA", ver_).get("atk_lvl", 3))
	r.z_index = RenderLayers.GOB2         # GameObjectB_init.gml:13-16 depth -16
	r.add_to_group(Torch.FIRE_ROPE_GROUP)
	return r


## GameObject_create.gml:44-46 + FireRope_init2.gml:32.
func place_px(px: int, py: int) -> void:
	spawn_xl = px
	spawn_yt = py
	_set_xy_len_ang(fireball_count << 3, angle)
	position = Vector2(xl, yt)


func _set_xy_len_ang(len: int, ang: float) -> void:
	gx = spawn_xl + FixedMath.gm_round(SpinTrap.lengthdir_x(len, ang))
	gy = spawn_yt + FixedMath.gm_round(SpinTrap.lengthdir_y(len, ang))
	xl = gx - (ww >> 1)
	yt = gy - (hh >> 1)


## Fireball i's centre at the CURRENT angle.
func fireball_pos(i: int) -> Vector2i:
	return Vector2i(spawn_xl + FixedMath.gm_round(SpinTrap.lengthdir_x(i << 3, angle)),
		spawn_yt + FixedMath.gm_round(SpinTrap.lengthdir_y(i << 3, angle)))


## colliding_FireRope.gml(id, x, y, w, h, [rad]): true when any fireball (a 1x1
## rect at its centre) meets the box -- rectInRect, or rectInCirc when a
## radius is given. Scans i = fireball_count - 1 .. 0. No state test here: the
## callers check state NORMAL (FireRope_update.gml:17, TorchA_update.gml:34).
func colliding_FireRope(bx: int, by: int, bw: int, bh: int, rad := 0) -> bool:
	var i := fireball_count - 1
	while i >= 0:
		var p := fireball_pos(i)
		if rad:
			if SpinTrap.rect_in_circ(bx, by, rad, p.x, p.y, 1, 1):
				return true
		elif SpinTrap.rect_in_rect(bx, by, bw, bh, p.x, p.y, 1, 1):
			return true
		i -= 1
	return false


## No BodyHB (BodyHB_IDX = -1): PC projectiles / overlays never meet the rope.
func body_box() -> Rect2:
	return Rect2()


## GO_pal_qual_lit.gml:1 lists 217: the rope keeps PI_LIT1 in dark rooms
## (GO_add_palidx_set.gml:1-4), so it ignores room_dark_level.
func apply_mob_palette(idx: String, dungeon: bool = false) -> void:
	_mob_idx = idx
	_mob_dungeon = dungeon
	var m := Palette.mob_material(idx, dungeon)
	if m != null:
		material = m


func tick(player: Player) -> void:
	if dstate != DState.NORMAL:
		return
	# FireRope_update.gml:1-13
	if spin_dir != 0:
		_set_xy_len_ang(fireball_count << 3, angle)
		angle += speed1 * float(-spin_dir)
		if angle <= 0.0:
			angle += 360.0
		else:
			angle = fmod(angle, 360.0)
	# :15 update_EF11 -> FireRope_udp.gml (HostileFire_udp_1 has no
	# FIRE_PI_SYSTEM_VER 1 case)
	if stun_timer > 0:
		stun_timer -= 1
	can_draw_self = true
	rotation_deg = (((GameObj.gcounter1 >> 2) & 3) ^ 3) * 90
	# :16-24
	cs &= ~16
	if player != null and SpinTrap.can_collide_this_frame(update_idx):
		var pb: Rect2 = player.body_box()
		if colliding_FireRope(int(pb.position.x), int(pb.position.y),
				int(pb.size.x), int(pb.size.y)):
			cs |= 16
	if (cs & 16) and player != null and player.iframes_timer == 0:
		player.take_damage_from(gx, false, attack_level, -1, self)   # PC_take_damage(id)
	position = Vector2(xl, yt)
	queue_redraw()


## FireRope_draw.gml:1-14: fireballs count-1 .. 0, each spr_Fireball2 drawn
## with draw_sprite_ext(..., xScale 1, yScale 1, rotation) about its origin.
## GM rotation is counter-clockwise; Godot's is clockwise, hence the negation.
func _draw() -> void:
	if not can_draw_self:
		return
	if _tex == null:
		_tex = load("res://assets/enemies/%s_0.png" % SPR_A)
	if _tex == null:
		return
	var rot := -deg_to_rad(float(rotation_deg))
	var i := fireball_count - 1
	while i >= 0:
		var p := fireball_pos(i)
		draw_set_transform(Vector2(p.x - xl, p.y - yt), rot, Vector2.ONE)
		draw_texture(_tex, -SPR_ORIGIN)
		i -= 1
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
