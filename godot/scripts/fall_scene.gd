class_name FallSceneOverlay
extends Node2D
## The 109-frame striped falling-Link room transition (ZALiA HAS fall scenes).
## Triggered by update_change_room.gml:88-177 when qual_fall_scene() holds:
## leaving a side-scroll room through an exit whose exit_type carries a
## FallScene bit (etA1/etB2/etB3, RoomData_Create.gml:621-641) and the PC is
## not riding an elevator; or leaving the OVERWORLD through a `_CutScene` cell
## (7 authored, all '_Fall_04' = DOWN) when not entering an encounter
## (qual_fall_scene.gml:4-5). Direction bits $01/02/04/08 = R/L/DOWN/UP
## after the $10 shift (g_Create.gml:2301-2306, get_fall_scene_type.gml).
##
## Presentation (all cited):
## - Duration: ChangeRoom_timer = FallScene_DURATION1 = $6D = 109 frames
##   (g_Create.gml:3582, update_change_room.gml:97), after ChangeRoom_LEAVE_
##   DURATION2 = $05 (g_Create:3575); the normal enter path then runs
##   (ChangeRoom_ENTER_DURATION1 = $22, update_change_room:177).
## - All room tiles are deleted (:167 tile_delete_all — the port hides the
##   scene), music stops (:169 audio_group_stop_all), `_FallScene_Sound`
##   plays (:172).
## - Stripe surface (p_Draw_1.gml:8-89 + p_init.gml:1563-1659): type "1"
##   vertical fall = 8px-tall HORIZONTAL stripes 288 wide centred
##   (w - w/3 - $20), 3 colours cycling; type "2" horizontal fall = 8px-wide
##   VERTICAL stripes 148 tall centred; background C_BLK1. The palette
##   rotates every 3 frames (FallScene_update.gml:6 — ZALiA deliberately
##   slows OG's 2), direction = sign_(dir & $5). Type-1 palette = C_CYN3/
##   CYN4/CYN2, type-2 = C_RED3/RED4/RED2 (p_init:1582-1584, 1606-1608).
##   Every stripe ends in an 8x8 dithered tile of background 1 (p_Draw_1.gml).
## - Falling PC: damage pose + a black drop-shadow at (+8,-9)
##   (draw_falling_scene.gml:86-87), scrolling at the Current fall speed —
##   2 px/f, signed by the direction (p_Room_Start.gml resets it in every room). Start offsets:
##   vertical Base_Y = $20 from the entry edge (p_init:1640), horizontal
##   Base_X = (viewW_-viewH_)+$20-$30 = 89 (p_init:1643-1644). x-flip follows
##   the PC for vertical room falls, 1 for OW falls; horizontal falls face
##   -sign(speed) (FallScene_update.gml:36-45).
##
## Main owns the lifecycle (_update_change_room): its own timer ends the scene.

const DURATION := 0x6D               # 109 (g_Create.gml:3582)
const STRIPE_W := 8                  # p_init.gml:1566
const ANIM_SPEED := 3                # FallScene_update.gml:6
const FALL_SPEED := 2                # p_init.gml:1565 (_FALL_SPEED_DEFAULT)
const BASE_Y := 0x20                 # p_init.gml:1640
const BASE_X := 89                   # p_init.gml:1643-1644 (240-135+32-48)
const VIEW_W := 480
const VIEW_H := 270
const C_BLK1 := Color("#010101")     # p_init.gml:118
# W/R/B base slots -> the type palettes (p_init:1582-1584 / 1606-1608; GM
# $BBGGRR ints converted to RGB hex)
const CYN := [Color("#008088"), Color("#183C5C"), Color("#00E8D8")]  # CYN3/4/2
const RED := [Color("#D82800"), Color("#A40000"), Color("#FC7460")]  # RED3/4/2

var dir := 4                          # 1 R / 2 L / 4 DOWN / 8 UP
var pc_xscale := 1                    # vertical falls: the PC's facing
var timer := DURATION
var counter := 1                      # FallScene_dm[Counter] (p_init:1575)
var seq := 0                          # _PI_Sequence_Index: orders RBWG, BWRG, WRBG (p_init.gml)
var finished := false
var _pc_x := 0.0                      # view-local falling-PC position
var _pc_y := 0.0
var _speed := 0.0
var _pc: FallPC = null
var _dither: Texture2D = load("res://assets/tilesets/ts_Natural_1a_WRB.png")


## The palette-swapped PC pose is a child (its ShaderMaterial must not tint
## the stripes/shadow).
class FallPC extends Node2D:
	static var _cucco_tex: Array = []
	var pose_xscale := 1
	var cucco := false

	func _init() -> void:
		if _cucco_tex.is_empty():
			# CuccoFallScene_SPRITE_BODY/LEGS/WING (PC_init.gml:233-235)
			for n in ["body_1a_1", "legs_1a_4", "wing_1a_2"]:
				_cucco_tex.append(load("res://assets/cucco/spr_chicken_1a_%s_WRB_0.png" % n))
		# FallScene_update.gml:55-90: PC1-3 / CUCCO1-3 by PROTECT and the ring
		cucco = Player.MOD_PC_CUCCO_1 and (Player.spells_active & 8) != 0
		var tier := int((Player.spells_active & 1) != 0) + int((Player.items & Player.RING_BIT) != 0)
		var mat := Player.make_palette_material()
		mat.set_shader_parameter("c_to", Player.palette_colors(tier + (10 if cucco else 0), cucco))
		material = mat

	## draw_falling_scene.gml:60-87 on `on` at `at`; `ink` BLACK1 = the shadow.
	func paint(on: CanvasItem, at: Vector2, ink := Color.WHITE) -> void:
		on.draw_set_transform(at, 0.0, Vector2(pose_xscale, 1))
		if cucco:
			on.draw_texture(_cucco_tex[0], Vector2(-16, -8), ink)
			on.draw_texture(_cucco_tex[1], Vector2(-16, -8), ink)
			on.draw_texture(_cucco_tex[2], Vector2(-8, -8), ink)
		else:
			# the damage pose = column 10 (Player.BEHAVIOR_COL) of the skin, centre (32,32),
			# with the shield and sword he owns (draw_pc_skin.gml:19-28)
			for row in PCSkins.rows_for(Player.items):
				on.draw_texture_rect_region(PCSkins.texture(), Rect2(-32, -32, 64, 64),
					Rect2(10 * 64, row * 64, 64, 64), ink)
		on.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	## The eye, one pixel (draw_falling_scene.gml:48-50, GML !(-1) = 1).
	static func eye_at(xscale: int) -> Vector2:
		return Vector2(2 if xscale > 0 else -3, 8 - 5)

	func _draw() -> void:
		paint(self, Vector2(0, 8 if cucco else 0))
		if cucco:
			draw_rect(Rect2(eye_at(pose_xscale), Vector2.ONE), Color.BLACK)


func _init(fdir: int, xscale: int = 1) -> void:
	dir = fdir
	pc_xscale = xscale
	z_index = 90
	var fwd := 1 if (dir & 0x5) != 0 else -1     # sign_(dir&$5): R/DOWN = +1
	_speed = float(FALL_SPEED * fwd)             # update_change_room:106
	if (dir & 0x3) != 0:                         # horizontal (type 2)
		_pc_y = VIEW_H / 2.0                     # viewYC (:118)
		_pc_x = (BASE_X if fwd > 0 else VIEW_W - BASE_X) - _speed   # :122-125
	else:                                        # vertical (type 1)
		_pc_x = VIEW_W / 2.0                     # viewXC (:117)
		_pc_y = (BASE_Y if fwd > 0 else VIEW_H - BASE_Y) - _speed   # :129-132
	_pc = FallPC.new()
	add_child(_pc)


func tick() -> void:
	if finished:
		return
	timer -= 1
	if timer <= 0:
		finished = true
	# FallScene_update.gml:11-12 — advance the falling PC
	if (dir & 0x3) != 0:
		_pc_x += _speed
	else:
		_pc_y += _speed
	# palette rotation every ANIM_SPEED frames (:19-27), direction sign_(dir&$5)
	if counter % ANIM_SPEED == 0:
		var astep := 1 if (dir & 0x5) != 0 else -1
		seq = (seq + astep + 3) % 3
	counter += 1
	# PC visibility past the Base offset (FallScene_update:50-54) + x-flip
	# (:36-45): vertical = the PC's facing, horizontal = -sign(speed)
	var can := ((dir & 4) != 0 and _pc_y > BASE_Y) \
		or ((dir & 1) != 0 and _pc_x > BASE_X) \
		or ((dir & 2) != 0 and _pc_x < VIEW_W - BASE_X) \
		or ((dir & 8) != 0 and _pc_y < VIEW_H - BASE_Y)
	_pc.visible = can
	_pc.pose_xscale = pc_xscale if (dir & 0xC) != 0 else (-1 if _speed > 0 else 1)
	_pc.position = Vector2(_pc_x, _pc_y)
	_pc.queue_redraw()
	queue_redraw()


func _draw() -> void:
	# background fill (p_Draw_1:34/68 — the surface floor is C_BLK1)
	draw_rect(Rect2(-STRIPE_W, -STRIPE_W, VIEW_W + 2 * STRIPE_W, VIEW_H + 2 * STRIPE_W), C_BLK1)
	if (dir & 0x3) != 0:
		# type 2: vertical RED stripes, height = viewH - viewH/3 - $20 = 148
		# centred (p_Draw_1:70-83); columns every 8px, colours cycle W,R,B
		# under the rotating palette
		@warning_ignore("integer_division")
		var sh := VIEW_H - (VIEW_H / 3) - 0x20
		var y0 := (VIEW_H - sh) / 2.0
		@warning_ignore("integer_division")
		for i in VIEW_W / STRIPE_W:
			var col: Color = RED[(i + seq + 1) % 3]
			draw_rect(Rect2(i * STRIPE_W, y0, STRIPE_W, sh), col)
			_draw_end(Vector2(i * STRIPE_W, y0 - 8), Vector2(1, 1), Vector2(120, 96), col)
			_draw_end(Vector2(i * STRIPE_W, y0 + sh + 8), Vector2(1, -1), Vector2(120, 96), col)
	else:
		# type 1: horizontal CYAN stripes, width = viewW - viewW/3 - $20 = 288
		# centred (p_Draw_1:36-49)
		@warning_ignore("integer_division")
		var sw := VIEW_W - (VIEW_W / 3) - 0x20
		var x0 := (VIEW_W - sw) / 2.0
		@warning_ignore("integer_division")
		for i in ceili(float(VIEW_H) / STRIPE_W):
			# the picture is 272 high, centred on the 270 high view
			var col: Color = CYN[(i + seq + 1) % 3]
			var y := i * STRIPE_W - 1
			draw_rect(Rect2(x0, y, sw, STRIPE_W), col)
			_draw_end(Vector2(x0, y), Vector2(-1, 1), Vector2(104, 120), col)
			_draw_end(Vector2(x0 + sw, y), Vector2(1, 1), Vector2(104, 120), col)
	# the all-black shadow at (+8,-9), the cucco's at (+4,+8-5)
	# (draw_falling_scene.gml:64-66, :86); the pose itself is the FallPC child
	if _pc != null and _pc.visible:
		_pc.paint(self, Vector2(_pc_x, _pc_y) + (Vector2(4, 3) if _pc.cucco else Vector2(8, -9)), C_BLK1)


## draw_background_part_ext of an 8x8 dither tile, tinted.
func _draw_end(at: Vector2, flip: Vector2, src: Vector2, col: Color) -> void:
	draw_set_transform(at, 0.0, flip)
	draw_texture_rect_region(_dither, Rect2(0, 0, 8, 8), Rect2(src, Vector2(8, 8)), col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
