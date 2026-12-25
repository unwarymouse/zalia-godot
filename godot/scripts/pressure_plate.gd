class_name PressurePlate
extends GameObj
## GM obj 212 SwitchB (SwchB), a floor pressure plate (SwitchB_init/update). Down while a solid
## tile or a solid object is over it, while Link stands on it and, with
## _Other_Objects_Can_Press, while anything else does. Its two floor cells are solid. Going
## down and coming up both play _Stab. Challenge_SwitchB reads `pressed` / `pressed_count`.

var ww := 16
var hh := 16
var pressed := false
var pressed_count := 0
var other_objects_can_press := false
var udp_pressed := false       # SwitchB_udp.gml, before this step's test
var complete := false          # a completed challenge pins the plate down
                               # (SwitchB_update:1-4 `if (complete) pressed = 1`)
var ground_y := 0              # GROUND_Y
var _tex_up: Texture2D
var _tex_dw: Texture2D


static func make(s: Dictionary) -> PressurePlate:
	var p := PressurePlate.new()
	p._tex_up = load("res://assets/enemies/spr_SwitchB_1a_0.png")
	p._tex_dw = load("res://assets/enemies/spr_SwitchB_1b_0.png")
	for e in s.get("extras", []):
		if str(e).find("_Other_Objects_Can_Press") >= 0:
			p.other_objects_can_press = true
	p.z_index = RenderLayers.GOB   # SwitchB_init.gml:1 GO_depth_init(-26) (after Switch_init:5)
	return p


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)
	ground_y = GameObj.get_ground_y(solid, solid_w, solid_h, xl + 8, yt + 8, -1, yt + 8)
	# two solid base cells at the plate floor (tile_change_1a(0, xl/xl+8, yt+8,..))
	var cy := (yt + 8) >> 3
	for cx in [xl >> 3, (xl + 8) >> 3]:
		if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
			solid[cy * solid_w + cx] = 1


func tick(player: Player) -> void:
	if complete:
		pressed = true
	vitals_tick()                               # SwitchB_update.gml:4 update_EF11
	queue_redraw()
	if complete:
		return
	# BodyHB: 12 x 3 at the floor
	var box := Rect2i(xl + 2, ground_y, 12, 3)
	var q := collide_solid_grid(xl, yt) & 255 == 1 or collide_solid_grid(xl + 8, yt) & 255 == 1 \
		or collide_solid_inst(xl + 8, yt + 7) != null \
		or (player != null and player.cs & 4
			and box.has_point(Vector2i(player.xl + 7, player.yt + player.hh())))
	if not q and other_objects_can_press and is_inside_tree():
		for e in get_tree().get_nodes_in_group("enemies"):       # with (GameObjectB)
			if e != self and _rests_in(e, box):
				q = true
				break
	if q and not pressed:
		pressed_count += 1
		pressed = true
		GameAudio.play("_Stab")
	elif not q and pressed:
		pressed = false
		GameAudio.play("_Stab")


func udp() -> void:
	udp_pressed = pressed


## A standing object with the middle of its feet in the box.
func _rests_in(e: Node, box: Rect2i) -> bool:
	var g := (e as ItemPickup).fall() if e is ItemPickup else e as GameObj
	if g == null or not (g.cs & 4):
		return false
	var d := Vector2i(DropFall.WW, DropFall.HH) if e is ItemPickup else GameObj.gm_dims(g)
	return box.has_point(Vector2i(g.xl + (d.x >> 1), g.yt + d.y))


func _draw() -> void:
	var t := _tex_dw if udp_pressed else _tex_up
	if t != null:
		draw_gm(t, false)
