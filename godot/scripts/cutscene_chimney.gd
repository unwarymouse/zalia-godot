class_name CutsceneChimney
extends Node2D
## Cutscene_EnterFromChimney (obj 284, scripts 1256-1257): coming in by the chimney exit of
## a town house, Link falls out of the fireplace.

const PC_LOCK := 16777211                    # everything but falling

var main_ref: Node = null
var x := 0                                   # CLM << 3, where Link's centre stays
var land_row := 0                            # ROW + 4: the floor is looked for from here
var part := 0                                # g.cutscene_part, 0 = not begun
var timer := 0                               # g.cutscene_timer


func setup(m: Node, clm: int, row: int) -> void:
	main_ref = m
	x = clm << 3
	land_row = row + 4


func tick(pc: Player) -> void:
	if timer > 0:
		timer -= 1
	if part == 0:
		part = 1
		main_ref.cutscene_active = true
	pc.x_scale = 1
	pc.xl = x - 8
	pc.pc_lock_bits = PC_LOCK
	var behind: int = main_ref.gm_depth_z(273)      # g.TILE_DEPTH_MAX_BACK + 1
	match part:
		1:
			pc.depth_z = behind
			if not main_ref._pc_spawn_due and pc.state == Player.PC_state.NORMAL:
				pc.ogr = 2
				pc.yt = 80 - (pc.hh() >> 1)
				part = 2
		2:
			pc.depth_z = behind
			if pc.yt + pc.hh() >= _floor_y(pc):
				pc.behavior = Player.Behavior.CROUCH
				timer = 8
				part = 3
		3:
			pc.depth_z = behind if pc.landing_timer > 1 else RenderLayers.PC
			pc.behavior = Player.Behavior.CROUCH
			if timer == 0:
				timer = 8
				part = 4
		4:
			part = 5
		5:
			pc.depth_z = RenderLayers.PC
			pc.behavior = Player.Behavior.IDLE
			if timer == 0:
				pc.pc_lock_bits = 0
				main_ref.cutscene_active = false
				queue_free()
	pc.position = Vector2(pc.xl, pc.yt)


## find_row_solid(1, x >> 3, ROW + 4, 1) << 3
func _floor_y(pc: Player) -> int:
	for r in range(land_row, mini(pc.solid_h, GmView.cam_yb_max() >> 3)):
		if pc.solid[r * pc.solid_w + (x >> 3)] != 0:
			return r << 3
	return 255 << 3
