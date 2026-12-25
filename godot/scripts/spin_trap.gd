class_name SpinTrap
extends GameObj
## GM SpTrC (obj 208, "SpikeTrapC", parent SpikeTrap 205 -> GOB2 116): a spiked
## ball on a chain orbiting a fixed pivot. Placed by data_spin_trap() (a PRIO
## row; spawns.json fields `length` / `dir` / `duration` / `angle` / `pal`).
## Scripts bound by data_go_scr (GameObjectData_Create.gml:426): init1 797,
## init2 798, update 799, udp 800, draw 801, end 796 (SpikeTrapC_end is a bare
## `var _exists = 0;`).
##
## Geometry (SpikeTrapC_init2.gml:27-29, SpikeTrapC_update.gml:1-6): the ball
## CENTRE (GM x, y) = pivot + round(lengthdir(len, angle)) with len =
## (chain_length << 3) + LEN_OFF; the pivot is (spawn_xl, spawn_yt) = the data
## row's (x, y) (GameObject_create.gml:44-45). Each update first re-places the
## ball at the CURRENT angle, then advances angle by speed1 * -spin_dir and
## wraps with (angle + 360) mod 360 -- so the ball (and its BodyHB) trails the
## drawn chain by one step (SpikeTrapC_draw.gml:6-11 uses the advanced angle).
## speed1 = 360 / rev_dur / room_speed (room_speed 60, g_Room_Start.gml:18).
##
## Angle math is GM real (double) arithmetic: angle, speed1 and lengthdir are the
## only floats; every pixel coordinate is an int via GM round() (banker's).
##
## Combat: data_go_prop2 SpTrC01 (GameObjectData_Create.gml:427) -> combat.json
## pal RED, BodyHB 81, atk 3, react_sword SWDc 0xFF00, react_proj 0, RSPd. The
## BodyHB row is picked per frame by the ball's quadrant vs the PC
## (SpikeTrapC_update.gml:7-10; rows 81-84 = radius-5 circles about
## (xl+7|8, yt+7|8), init_body_hb_data.gml:210-234). The sword always CLANKS
## (clank byte 0xFF, damage byte 0; the items&32768 fold is barred for
## SpikeTrap descendants, GOB_body_collide_pc_sword.gml:25-36), so the trap is
## indestructible. GM depth: GameObjectB_init.gml:9-16 -> -16 (not an Enemy).

const SPR_A := "spr_Spike_ball_1a"        # 573 (SpikeTrapC_init1.gml:2)
const SPR_B := "spr_Spike_ball_1b"        # 574 (:3)
const CHAIN_SPR := "spr_Chain_link_01a"   # 571 (:8), 4x4 origin (2,2) (sprites.json)
const CHAIN_ORIGIN := Vector2(2, 2)
const LEN_OFF := 8                        # SpikeTrapC_init1.gml:19
const ROOM_SPEED := 60                    # g_Room_Start.gml:18 room_speed = 60
const BODY_HB_DEFAULT := 81               # data_go_prop2 SpTrC01 (GameObjectData_Create.gml:427)
const PUSHBACK_DURATION := 24             # PC_init.gml:351 Pushback_DURATION

var ver := 1
var ww := 16                              # placement sprite 573 = 16x16 (data_go_prop1)
var hh := 16
var spawn_xl := 0
var spawn_yt := 0
var gx := 0                               # GM x (ball centre)
var gy := 0                               # GM y
var chain_length := 6                     # SpikeTrapC_init1.gml:9-10 defaults
var spin_dir := 1                         # :11-12
var rev_dur := 6                          # :13-14
var speed1 := 1.0                         # :15-16 (replaced in init2)
var angle := 0.0                          # :17-18
var body_hb_base := BODY_HB_DEFAULT       # GM BodyHB_IDX
var ocs := 0                              # GO_update_ocs bits
var pc_sword_collided_solid_body := false
var can_draw_self := false
var spr_b := false                        # udp: dl_sprites[(g.counter1 & 16) >> 4]
var despawned := false

static var _tex: Dictionary = {}


## One-call factory for Main's spawn dispatch (SpTrC rows) -- FiRoA rows are
## forwarded to FireRope.make. Main then places the node with place_px(x, y),
## which runs the init2 placement (needs spawn_xl/spawn_yt).
static func from_spawn(row: Dictionary, obj_name: String, ver_: int) -> GameObj:
	if obj_name == "FiRoA":
		return FireRope.make(row, ver_)
	return make(row, ver_)


static func make(row: Dictionary, ver_: int) -> SpinTrap:
	var t := SpinTrap.new()
	t.ver = ver_
	# SpikeTrapC_init2.gml:3-26: each authored dm_spawn key overrides its default
	if row.has("length"):
		t.chain_length = int(row["length"])
	if row.has("dir"):
		t.spin_dir = signi(int(row["dir"]))   # :14 SPIN_DIR = sign(SPIN_DIR)
	if row.has("duration"):
		t.rev_dur = int(row["duration"])
	if row.has("angle"):
		t.angle = float(int(row["angle"]))   # stored mod 360 (data_spin_trap.gml:26)
	# :27 SPEED1 = 360 / rev_dur / room_speed (GM real division, left to right)
	t.speed1 = 360.0 / float(t.rev_dur) / float(ROOM_SPEED)
	# palette: init1 PI_MOB_RED, then GameObject_create_3a.gml:11-15 applies
	# the row's _pal_idx (data_spawn_3a.gml:30-33, only when != -1); init2
	# does not touch it
	var pal := str(row.get("pal", ""))
	if pal in ["ORG", "RED", "BLU", "PUR"]:
		t.pal_override = pal
	t.set_combat("SpTrC", ver_)
	t.body_hb_base = t.body_hb_idx
	t.attack_level = int(CombatData.obj("SpTrC", ver_).get("atk_lvl", 3))
	t.death_body_size = Vector2i(16, 16)
	t.z_index = RenderLayers.GOB2         # GameObjectB_init.gml:13-16 depth -16
	return t


## GameObject_create.gml:44-46 + SpikeTrapC_init2.gml:29.
func place_px(px: int, py: int) -> void:
	spawn_xl = px
	spawn_yt = py
	_set_xy_len_ang((chain_length << 3) + LEN_OFF, angle)
	position = Vector2(xl, yt)


# ---------------------------------------------------------------- GM helpers
## GM lengthdir_x / lengthdir_y (degrees, y down -> lengthdir_y negates sin).
static func lengthdir_x(len: int, dir: float) -> float:
	return float(len) * cos(dir * PI / 180.0)


static func lengthdir_y(len: int, dir: float) -> float:
	return -float(len) * sin(dir * PI / 180.0)


## rectInRect.gml: strict overlap of two top-left/size rects.
static func rect_in_rect(x1: int, y1: int, w1: int, h1: int,
		x2: int, y2: int, w2: int, h2: int) -> bool:
	return x1 < x2 + w2 and y1 < y2 + h2 and x1 + w1 > x2 and y1 + h1 > y2


## rectInCirc.gml (circle centre cx,cy radius rad vs rect). point_distance <
## rad is evaluated exactly on integers as d^2 < rad^2.
static func rect_in_circ(cx: int, cy: int, rad: int,
		rxl: int, ryt: int, rw: int, rh: int) -> bool:
	var rc := 0
	if cx >= rxl:
		rc += 1
	if cx >= rxl + rw:
		rc += 1
	if cy >= ryt:
		rc += 16
	if cy >= ryt + rh:
		rc += 16
	if rc == 17:
		return true
	if rc & 17:
		return rect_in_rect(cx - rad, cy - rad, rad << 1, rad << 1, rxl, ryt, rw, rh)
	var px := rxl
	var py := ryt
	if rc & 2:
		px += rw
	if rc & 32:
		py += rh
	var dx := cx - px
	var dy := cy - py
	return dx * dx + dy * dy < rad * rad


## GO_can_collide_this_frame.gml: odd update_idx collides on even g.counter1
## frames, even update_idx on odd ones.
static func can_collide_this_frame(idx: int) -> bool:
	return ((idx & 1) != 0 and (GameObj.gcounter1 & 1) == 0) \
		or ((idx & 1) == 0 and (GameObj.gcounter1 & 1) != 0)


# ---------------------------------------------------------------- per frame
## set_xy_len_ang.gml -> set_xy.gml: GM x/y = pivot + round(lengthdir), xl/yt
## = x/y minus the placement half size.
func _set_xy_len_ang(len: int, ang: float) -> void:
	gx = spawn_xl + FixedMath.gm_round(lengthdir_x(len, ang))
	gy = spawn_yt + FixedMath.gm_round(lengthdir_y(len, ang))
	xl = gx - (ww >> 1)
	yt = gy - (hh >> 1)


## SpikeTrapC_draw.gml:8-9: chain link i centre at the CURRENT angle.
func chain_link_pos(i: int) -> Vector2i:
	return Vector2i(spawn_xl + FixedMath.gm_round(lengthdir_x(i << 3, angle)),
		spawn_yt + FixedMath.gm_round(lengthdir_y(i << 3, angle)))


## update_body_hb_1a.gml: the current BodyHB circle [cx, cy, r].
func body_circle() -> Array:
	var r: Array = CombatData.body_hb(body_hb_idx)
	return [xl + int(r[0]), yt + int(r[1]), int(r[4])]


func tick(player: Player) -> void:
	if despawned or dstate != DState.NORMAL:
		return
	# GameObjectB_step.gml:5-7 (ocs against the GM view, GmView)
	pc_sword_collided_solid_body = false
	ocs = GmView.ocs(gx, gy, ww, hh)
	# SpikeTrapC_update.gml:1-6
	if spin_dir != 0:
		_set_xy_len_ang((chain_length << 3) + LEN_OFF, angle)
		angle += speed1 * float(-spin_dir)
		angle = fmod(angle + 360.0, 360.0)
	# :7-10 quadrant BodyHB row (GM x/y are centres)
	if player != null:
		var pcx := player.xl + (Player.WW >> 1)
		var pcy := player.cy()
		body_hb_idx = body_hb_base + int(gx >= pcx) + int(gy >= pcy) \
			+ int(gx >= pcx and gy >= pcy)
	# :11
	ocs = GmView.ocs(gx, gy, ww, hh)
	# :12-23 GOB_is_out_of_bounds_y.gml: yt >= cam_yb_max() + 24
	if yt >= GmView.cam_yb_max() + 24:
		despawned = true                  # GOB_despawn: permission 1, state 0
	else:
		# update_EF11.gml:1-4 + SpikeTrapC_udp.gml
		if stun_timer > 0:
			stun_timer -= 1
		can_draw_self = true
		spr_b = (GameObj.gcounter1 & 16) != 0
		if GmView.ocs_hv1(ocs):
			_gob_update_2a(player)
	# :24-27
	if (cs & 16) and player != null:
		_enemy_collide_pc_body(player)
	if despawned:
		queue_free()
		return
	position = Vector2(xl, yt)
	queue_redraw()


## GOB_update_2a.gml.
func _gob_update_2a(player: Player) -> void:
	if GmView.ocs_hv2(ocs):
		# GOB_body_collide_pc_proj.gml:1-4 exits at once: SpTrC01 react_proj
		# is 0 (data_go_prop2, GameObjectData_Create.gml:427)
		_collide_pc_sword(player)
		if not pc_sword_collided_solid_body:
			_collide_pc_body(player)
	else:
		cs &= 15
		# GOB_update_2b.gml:1: only ancestors of GOB1 (23) despawn -- not GOB2


## GOB_body_collide_pc_sword.gml for the circle BodyHB.
func _collide_pc_sword(player: Player) -> void:
	if player == null:
		return
	var sw: Rect2 = player.sword_box()
	if sw.size.x <= 0 or react_sword == 0 or dstate != DState.NORMAL:
		cs &= ~32                         # :1-6
		return
	# :10-17 the SwordHB2 band needs the GOB's cs & 4; SpTrC runs no terrain
	# pass, so only the blade (collide_pc_sword.gml:36-39, circle form) connects
	var c := body_circle()
	var hb1 := rect_in_circ(int(c[0]), int(c[1]), int(c[2]), int(sw.position.x),
		int(sw.position.y), int(sw.size.x), int(sw.size.y))
	if not hb1:
		cs &= ~32                         # :18-23
		return
	var atk: int = player.attack_bits()
	if (react_sword >> 8) & atk:
		# :25-36 clank; the :27 items & 32768 fold excludes ancestors of
		# SpikeTrap (205), so SpTrC always takes the solid-body branch
		pc_sword_collided_solid_body = true
		_pc_sword_colliding_solid_body(player)
		return
	# :38-44 _REACT_BITS = react_sword & attack_bits: SWDc's damage byte is 0,
	# so every stance the clank byte misses exits here (nothing past :44 runs)
	cs &= ~32


## pc_sword_colliding_solid_body.gml: re-runs every frame the blade overlaps
## (GM keeps no latch on the clank path).
func _pc_sword_colliding_solid_body(player: Player) -> void:
	GameAudio.play("_StrikeSolid")
	if player.behavior == Player.Behavior.STAB_DOWN:
		player.pogo_bounce()              # PC_set_bounce
	else:
		# pushback_pc_and_go.gml: PC 4 (g.control1_timer = Pushback_DURATION),
		# GO 12 away from the PC (set_go_hspd_pushbback; SpTrC never consumes it)
		player.control1_timer = PUSHBACK_DURATION
		player.pushback(gx, 4)
		var pcx := player.xl + (Player.WW >> 1)
		set_pushback((PUSHBACK_GO if gx >= pcx else -PUSHBACK_GO) & 255)


## GOB_body_collide_pc_body_1a.gml (circle form of collide_pc_body.gml).
func _collide_pc_body(player: Player) -> void:
	if player == null:
		cs &= ~16
		return
	var c1 := body_hb_idx != 0 or body_hb_idx == -2
	var c2 := can_collide_this_frame(update_idx)
	# global.pc.ocs & 4: the PC centre x at/past a view edge (GO_update_ocs.gml)
	var pc_ocs := GmView.ocs(player.xl + (Player.WW >> 1), player.cy(),
		Player.WW, player.hh())
	var hit := false
	if c1 and c2 and stun_timer == 0 and GmView.ocs_h2(ocs) and (pc_ocs & 4) == 0 \
			and dstate == DState.NORMAL:
		var c := body_circle()
		var pb: Rect2 = player.body_box()
		hit = rect_in_circ(int(c[0]), int(c[1]), int(c[2]), int(pb.position.x),
			int(pb.position.y), int(pb.size.x), int(pb.size.y))
	if hit:
		cs |= 16
	else:
		cs &= ~16


## enemy_collide_pc_body.gml -> PC_take_damage(id) (pushback from the GM x).
func _enemy_collide_pc_body(player: Player) -> void:
	if player.iframes_timer == 0:
		player.take_damage_from(gx, false, attack_level, -1, self)


# ---------------------------------------------------------------- draw
static func _sprite(nm: String) -> Texture2D:
	if not _tex.has(nm):
		_tex[nm] = load("res://assets/sprites_all/%s/%s_0.png" % [nm, nm])
	return _tex[nm]


## SpikeTrapC_draw.gml: links chain_length..0 at the current angle, then the
## ball at drawX/drawY (= x/y, update_draw_xy + DRAW_YOFF 0) on top, all under
## the one palette (pal_swap_set(palidx)).
func _draw() -> void:
	if not can_draw_self:
		return
	var link := _sprite(CHAIN_SPR)
	if link != null:
		for i in range(chain_length, -1, -1):
			var p := chain_link_pos(i)
			draw_texture(link, Vector2(p.x - xl, p.y - yt) - CHAIN_ORIGIN)
	draw_gm(_sprite(SPR_B if spr_b else SPR_A), false)
