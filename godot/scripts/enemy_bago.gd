class_name EnemyBago
extends GameObj
## Bago-Bago (leaping fish) — ported from Bago_update/init2 + Spawner_Bago.
## Spawner-launched at the water line with vspd 193 (-63/16 px/f: a leap that
## crests most of the screen) under 1/frame gravity. If it comes down on solid
## ground it walks toward Link at 1 px/f; passing Link's row it may spit
## (Rock2, or Fireball1 for the Great Palace ver 2) on a 112-frame cooldown.
## Despawns when it leaves the view horizontally or sinks below the room.

const WW := 16
const HH := 16

const HSPD_WALK := 16          # HSPD1 (1 px/f)
const VSPD_GRAV := 1           # Bago_init2: floaty 1/frame arc

var ver := 1
var timer := 0                 # spit cooldown
var facing := 1
var dead := false
var has_landed := false

var _tex_a: Texture2D
var _tex_b: Texture2D


static func make(version: int) -> EnemyBago:
	var b := EnemyBago.new()
	b.ver = version
	b.set_vitals(3, 20 if version == 2 else 5)   # spawner HP_IDX 3; xp_idx 5|12
	b._tex_a = load("res://assets/enemies/spr_Bago1_0.png")
	b._tex_b = load("res://assets/enemies/spr_Bago2_0.png")
	b.apply_mob_palette("RED")   # spawner palidx (PI_MOB_RED) wins over init2
	return b


## GM per-area override (W3 polish-B): Bago_init2.gml:30-35 -- ALL versions in
## WestA get ATTACK_LEVEL $02 (base 3) and XP_IDX $03 -> 3 xp
## (init_data_xp.gml). init2 runs AFTER the data grid, so this set_combat
## override mirrors the order (spawner emits + data spawns both call
## set_combat last -- main.gd:2207/:2902).
func set_combat(nm: String, version: int) -> void:
	super(nm, version)
	if GameObj.area_prefix == "WestA":
		attack_level = 2
		xp_award = 3


func _init() -> void:
	set_cs_row(4)
	oneway_uses_vsub = true
	ogr = 0


## Bago_update.gml: contact and landing go by the last frame's tests, and no wall stops it.
func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		_tick_live(player)
	position = Vector2(xl, yt)
	queue_redraw()


func _tick_live(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)
		return
	if not GmView.ocs_h1(go_ocs()):
		queue_free()                          # state = 0
		return
	collide_pc(player)
	var carry := 0
	if vspd < 128 and cs & 4:                 # down on solid ground: off towards Link
		if not has_landed:
			facing = _dir_to_pc(player)
			solid_clip_correction(1)
		has_landed = true
		hspd = (HSPD_WALK * facing) & 255
		vspd = 0
	else:
		has_landed = false
		carry = go_update_y(VSPD_GRAV)
	# on Link's row (0..16 below his yt): 50% to spit, at most every 112 frames
	if timer == 0 and (((yt & 255) - (player.yt & 255) + carry) & 255) < 17:
		timer = 112
		if GmRandom.value(update_idx) < 128 and facing == _dir_to_pc(player):
			var m := get_parent()
			if m != null and m.has_method("spawn_enemy_shot"):
				var shot = m.spawn_enemy_shot("fireball1" if ver == 2 else "rock2", xl, yt, facing, self)
				if shot != null:
					shot.z_index = z_index   # Bago_update.gml:39 GO_depth_init(other.depth)
	step_x_44()
	go_cs()
	gob_2(player)


func _dir_to_pc(player: Player) -> int:       # dir_to_pc.gml
	return 1 if xl < player.xl else -1


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


var udp_tex: Texture2D
var udp_flip := false


func udp() -> void:                    # Bago_udp.gml: GOB_udp_1(8)
	udp_tex = _tex_b if GameObj.gcounter1 & 8 else _tex_a
	udp_flip = facing < 0


func _draw() -> void:
	if not udp_shown():
		return
	if udp_tex == null:
		draw_rect(Rect2(0, 0, WW, HH), Color(1, 0.3, 0.3, 0.8))
		return
	draw_gm(udp_tex, udp_flip)
