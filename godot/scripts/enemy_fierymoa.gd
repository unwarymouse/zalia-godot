class_name EnemyFieryMoa
extends GameObj
## GM FieryMoa (Moa_B: FieryMoa_init2, _update). It flies in from behind the PC,
## climbs while it turns round, crosses the view dropping flames, leaves, waits and
## comes back. A stun does not stop it.

## counter & 3 of FieryMoa_update.gml.
enum St { RESET, ENTER, TURN, CROSS }


var ver := 1
var ww := 16
var hh := 16
var facing := -1
var dead := false
var state: int = St.RESET
var timer := 0
var reset_y := -1               # RESET_Y (centre); -1 = room height - 107
var _dir_reset := 1             # hspd_dir_reset
var _tex_a: Texture2D
var _tex_b: Texture2D


static func make(e: Dictionary, version: int) -> EnemyFieryMoa:
	var m := EnemyFieryMoa.new()
	m.ver = version
	m.set_cs_row(4)
	m.set_vitals(int(e.get("hp", 16)), int(e.get("xp", 50)))
	m.pal_override = "ORG"                       # FieryMoa_init2.gml:1
	m.apply_mob_palette("ORG")
	m.death_body_size = Vector2i(16, 16)
	# FieryMoa_init2.gml:2 GO_depth_init(-248): main._apply_spawn_z lifts this
	# scene-blind floor over the room's FG1..FG6 layers
	m.z_index = RenderLayers.FLYER_FLOOR
	m.reset_y = int(e.get("reset_y", -1))        # the row's _Reset_y
	m._tex_a = load("res://assets/enemies/spr_Moa1_0.png")
	m._tex_b = load("res://assets/enemies/spr_Moa2_0.png")
	return m


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		_tick_live(player)
	position = Vector2(xl, yt)
	queue_redraw()


func _tick_live(player: Player) -> void:
	if state != St.RESET:                                  # :1-19
		vspd = 4 if GameObj.gcounter1 & 16 else 252
		go_update_y(0)
		step_x_44()
		go_cs()
		gob_2(player)
		collide_pc(player)
	match state:
		St.RESET:
			if timer == 0:
				_enter(player)
		St.ENTER:
			if timer == 0:
				timer = 64
				state = St.TURN
		St.TURN:                                           # :69-80
			if timer > 0:
				yt -= 1
				hspd = (hspd - _dir_reset) & 255
			else:
				state = St.CROSS
		St.CROSS:
			var m := get_parent()                          # :82-88
			if (GameObj.gcounter1 & 47) == 0 and (cs & 4) == 0 \
					and m != null and m.has_method("spawn_enemy_shot"):
				var shot = m.spawn_enemy_shot("flame1", xl, yt, facing, self)
				if shot != null:
					shot.hspd = 0
			# :89 wINw takes viewXR as a WIDTH, so a pass to the right runs on past
			# the view's edge while viewXL > 0
			if not (xl < GmView.xl + GmView.xr() and xl + ww > GmView.xl):
				timer = 191
				state = St.RESET


## :22-62: a new pass from the side the PC has his back to.
func _enter(player: Player) -> void:
	var dir := -1 if player.hspd_dir > 0 else 1
	hspd = (32 * dir) & 255
	_dir_reset = dir
	facing = dir
	var y := reset_y if reset_y >= 0 else (solid_h << 3) - 107
	if GmView.cam_yt_max() - GmView.cam_yt_min():
		y = player.yt - 43
	yt = y - 8
	xl = (GmView.xl - 16) if dir > 0 else GmView.xr()      # x = the view edge -+ ww_
	timer = 16 if player.hspd != 0 else 80
	timer += FixedMath.gm_round(timer * (7.0 / 15.0)) + 8   # 16 px at 2 px a frame
	state = St.ENTER


var udp_hspd := 0
var udp_up := false


## Moa_udp.gml. Waiting outside (St.RESET) it runs no update_EF11, so nothing shows.
func udp() -> void:
	udp_hspd = hspd
	udp_up = (GameObj.gcounter1 & 16) == 0


func _draw() -> void:
	if udp_shown():
		EnemyFloat.draw_moa(self, _tex_a, _tex_b, udp_hspd, udp_up)
