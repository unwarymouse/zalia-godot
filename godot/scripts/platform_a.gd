class_name PlatformA
extends GameObj
## GM PlatformA (obj 254; Platform_init_1 + PlatformA_init_1/init_2/update/udp/draw):
## the Maze-Island waypoint moving platform (Elevator gear + plank). A one-way
## SOLID plank (solid_type 2, add_to_solid_inst_list) that slides along a linear
## chain of waypoints and carries any rider (update_go_xy_on_moving_platform).
## All 10 live rows are ver 1 (linear); ver 2 (circular) is placed nowhere and is
## DEFERRED (documented in DEFERRED.md).
##
## Path model (PlatformA_init_2 ver-1, L45-75): `_Path` is a string of 8-char
## `YYYYXXXX` hex blocks. col1(X)=str_hex(chars 5..8)+ww_, col2(Y)=str_hex(chars
## 1..4)+hh_ — i.e. raw TOP-LEFT endpoints centered by +ww_/+hh_ (SPAWN-ANCHOR-XI:
## data spawn = top-left). Because the port tracks the top-left (xl,yt) and the
## centre is a CONSTANT (+ww_,+hh_) offset, we store the RAW top-left waypoints and
## compare xl/yt directly — GM's centre math with the constant offset removed.
##
## Movement (PlatformA_update ver-1, L9-85): a per-endpoint timer (DELAY1_DUR=64f
## endpoint pause, DELAY2_DUR=16f mid-waypoint pause); on 0 it sets hspd/vspd
## toward location_b, 4.4 signed bytes (16=1.0, 24=1.5 px/f). On arrival it snaps
## to the waypoint, advances location_a<-b, picks the next b (reversing path_dir at
## the ends).
##
## A solid object of type 2 (GameObj.solid_insts): solid from above only. Whoever stands on it
## is carried by its step (Platform_update_1a). Its own side, top and bottom points stop it at
## walls (PlatformA_update.gml:29-60).

const DELAY1_DUR := 64           # PlatformA_init_1 L18: endpoint pause
const DELAY2_DUR := 16           # PlatformA_init_1 L19: mid-waypoint pause
const HH := 8                    # PlatformA_init_1 L6: footprint height
const HH_ := 4                   # L7: hh>>1

var ww := 32
var ww_ := 16
var hspd1 := 16                  # 4.4 byte (spawn _HSPD; 16=1.0, 24=1.5 px/f)
var vspd1 := 16                  # 4.4 byte (spawn _VSPD)
var path_dir := 1
var wp: Array[Vector2i] = []     # raw top-left waypoints (XXXX,YYYY)
var location_a := 0
var location_b := 0
var timer := 0
var gear_yscale := 1

var _plank_tex: Texture2D
var _gear_tex: Texture2D


static func make(s: Dictionary) -> PlatformA:
	var p := PlatformA.new()
	# init_2 L31-34: Body_mid_segments = max(0,(_width>>3)-2); ww = 16+(mid<<3)
	var width := int(s.get("width", 32))
	var mid: int = maxi(0, (width >> 3) - 2)
	p.ww = 16 + (mid << 3)
	p.ww_ = p.ww >> 1
	p._sensors()
	# init_2 L20/L24: hspd1/vspd1 spawn overrides (4.4 bytes)
	p.hspd1 = int(s.get("hspd", 16))
	p.vspd1 = int(s.get("vspd", 16))
	# init_2 L9/L46: path_dir = sign(_Direction) (ver-1 sign_)
	p.path_dir = 1 if int(s.get("dir", 1)) >= 0 else -1
	p._decode_path(str(s.get("path", "")), int(s.get("start", 0)))
	p.z_index = RenderLayers.GOB2
	p._plank_tex = load("res://assets/enemies/spr_Elevator_2a_WRB_0.png")
	p._gear_tex = load("res://assets/enemies/spr_Elevator_gear_1a_WRB_0.png")
	return p


## init_2 ver-1 (L45-75): decode 8-char YYYYXXXX blocks into raw-TL waypoints and
## resolve location_a/b + path_dir from _Start.
func _decode_path(path: String, start: int) -> void:
	wp.clear()
	var count := path.length() >> 3
	for i in count:
		var yy := path.substr(i << 3, 4).hex_to_int()          # chars 1..4 -> Y
		var xx := path.substr((i << 3) + 4, 4).hex_to_int()    # chars 5..8 -> X
		wp.append(Vector2i(xx, yy))
	if count == 0:
		wp.append(Vector2i(0, 0))
		count = 1
	# L59: _start = clamp(_start, -1, count-1)
	start = clampi(start, -1, count - 1)
	# L60-63: if (_start + 1) -> location_a = location_b = _start  (start==-1 skips)
	if start + 1 != 0:
		location_a = start
		location_b = start
	# L65-72: pick location_b = a + path_dir, flipping path_dir if out of range
	if count > 1:
		if not _in_range(location_a + path_dir, count):
			path_dir = -path_dir
		location_b = location_a + path_dir


func _in_range(i: int, count: int) -> bool:
	return i >= 0 and i <= count - 1


func place_px(_px: int, _py: int) -> void:
	# init_2 L73: set_xy to waypoint location_a; port top-left = raw waypoint.
	xl = wp[location_a].x
	yt = wp[location_a].y
	timer = DELAY1_DUR                                    # L74: starts paused 64f
	position = Vector2(xl, yt)
	add_to_solid_insts(2)                                 # Platform_init_1
	solid_box = Rect2i(xl, yt, ww, HH)


func _ready() -> void:
	_sensors()                                            # the row set_combat gave it, adjusted


## PlatformA_init3 on top of dg_CS_OFF row 14. The second left point is copied before the
## right one is set, so it keeps the table's y (the original's slip).
func _sensors() -> void:
	set_cs_row(14)
	cs_top = [Vector2i(4, -1), Vector2i(ww - 5, -1)]
	cs_btm = [Vector2i(4, HH), Vector2i(ww - 5, HH)]
	cs_lft = [Vector2i(-1, 2), Vector2i(-1, (cs_rgt[1] as Vector2i).y)]
	cs_rgt = [Vector2i(ww, 2), Vector2i(ww, HH - 3)]


## PlatformA_update
func tick(player: Player) -> void:
	var x_prev := xl
	var y_prev := yt
	_scan()
	if wp.size() > 1:
		if timer > 0:
			timer -= 1
			if timer == 0:
				hspd = (hspd1 * signi(wp[location_b].x - wp[location_a].x)) & 255
				vspd = (vspd1 * signi(wp[location_b].y - wp[location_a].y)) & 255
		if timer == 0:
			_travel()
			carry_riders(xl - x_prev, yt - y_prev, player)
	# PlatformA_udp: the gears turn over every 8 px
	gear_yscale = 1 if (xl if abs8b(hspd) > abs8b(vspd) else yt) & 8 else -1
	position = Vector2(xl, yt)
	queue_redraw()


func _scan() -> void:
	update_cs_base(-1 if hspd & 128 else 1)               # GO_update_cs_1


func _travel() -> void:
	if hspd != 0 and not (cs & 3):
		step_x_44()
	if vspd != 0 and not (cs & 12):
		step_y_44()
	_scan()
	var hit_x := hspd != 0 and cs & 3 != 0 and bit_dir(cs & 3) == byte_dir(hspd)
	var hit_y := vspd != 0 and cs & 12 != 0 and bit_dir(cs & 12) == byte_dir(vspd)
	if hit_x:
		xl = ((xl >> 3) + (1 if hspd & 128 and xl & 7 else 0)) << 3
	if hit_y:
		yt = ((yt >> 3) + (1 if vspd & 128 and yt & 7 else 0)) << 3
	solid_box = Rect2i(xl, yt, ww, HH)                    # before the snap to the waypoint
	var there_x := (xl - wp[location_b].x) * (0 if hspd == 0 else byte_dir(hspd)) >= 0
	var there_y := (yt - wp[location_b].y) * (0 if vspd == 0 else byte_dir(vspd)) >= 0
	if (there_x or hit_x) and (there_y or hit_y):
		if there_x:
			xl = wp[location_b].x
		if there_y:
			yt = wp[location_b].y
		location_a = location_b
		if not _in_range(location_a + path_dir, wp.size()):
			path_dir = -path_dir
			timer = DELAY1_DUR
		else:
			timer = DELAY2_DUR
		location_b = location_a + path_dir
		hspd = 0
		vspd = 0


func _draw() -> void:
	# PlatformA_draw: two mirrored gears, then the plank over them: left cap, middle
	# pieces, right cap of spr_Elevator_2a_WRB
	if _gear_tex != null:
		var part := Rect2(0, 0, 8, 8)
		draw_texture_rect_region(_gear_tex, Rect2(0, 0, 8, 8 * gear_yscale), part)
		draw_texture_rect_region(_gear_tex, Rect2(ww - 8, 0, -8, 8 * gear_yscale), part)
	if _plank_tex != null:
		var mid: int = (ww - 16) >> 3
		draw_texture_rect_region(_plank_tex, Rect2(0, 0, 8, 8), Rect2(0, 0, 8, 8))
		for i in mid:
			draw_texture_rect_region(_plank_tex, Rect2((1 + i) * 8, 0, 8, 8),
				Rect2(8, 0, 8, 8))
		draw_texture_rect_region(_plank_tex, Rect2(ww - 8, 0, 8, 8),
			Rect2(16, 0, 8, 8))
