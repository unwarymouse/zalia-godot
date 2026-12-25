class_name CutsceneMoai2
extends Node2D
## Cutscene_MoaiOpenMouth2 (obj 290, scripts 1283 + 1288-1290): the statue at the back of the
## Mido house `_TownA_54`. Link comes in from the east behind its shut mouth; it opens row by
## row, he walks out, and the way stays open for good.

enum Sub {IDLE, OPEN1, OPEN2, WALK, DONE}

const EXIT := "_TownA_5401"
const QUEST := "_TownA_54_CutScene02_Open"   # <spawn datakey>_Open
const W := 40                                # sprite 626, 40 x 56
const H := 56
const ROWS := H >> 3
const DUR2 := 16
static var TEX: Texture2D = load("res://assets/sprites_all/spr_Moai_mouth_3a/spr_Moai_mouth_3a_0.png")

var main_ref: Node = null
var sub := Sub.IDLE
var timer := 0
var rows_up := 0
var xl := 232
var spawn_yt := 0


func setup(m: Node, rm_rows: int, entered_by: String) -> void:
	main_ref = m
	spawn_yt = (rm_rows - 32 + 28) << 3
	z_index = m.gm_depth_z(223)
	if SaveGame.has_quest(QUEST):
		main_ref.opened_exits[EXIT] = true
		while rows_up < ROWS:
			_raise()
		sub = Sub.DONE
	elif entered_by != EXIT:
		sub = Sub.DONE


## The next row of the closed mouth (tile depth 224 = BG05) makes way for the statue.
func _raise() -> void:
	rows_up += 1
	var row := (spawn_yt >> 3) - rows_up
	for l in main_ref.current.get_children():
		if l is TileMapLayer and str(l.name).contains("BG05"):
			for i in W >> 3:
				l.erase_cell(Vector2i((xl >> 3) + i, row))
	queue_redraw()


func tick(pc: Player) -> void:
	if sub == Sub.DONE:
		return
	if timer > 0:
		timer -= 1
	if timer > 0:
		return
	match sub:
		Sub.IDLE:
			pc.depth_z = main_ref.gm_depth_z(225)
			pc.xl = xl + (W >> 1) - 8
			pc.yt = spawn_yt - pc.hh()
			pc.position = Vector2(pc.xl, pc.yt)
			pc.pc_lock = true
			main_ref.cutscene_active = true
			if not main_ref._pc_spawn_due and pc.state == Player.PC_state.NORMAL:
				timer = 64
				sub = Sub.OPEN1
		Sub.OPEN1:
			if rows_up < ROWS:
				_raise()
				GameAudio.play("_ElevatorMove")
				GameAudio.play("_BridgeCrumble")
				timer = DUR2
			else:
				sub = Sub.OPEN2
		Sub.OPEN2:
			pc.depth_z = RenderLayers.PC
			main_ref.opened_exits[EXIT] = true
			SaveGame.set_quest(QUEST)
			sub = Sub.WALK
		Sub.WALK:
			var to := xl - 16                # x - ww_ - 16
			pc.walk_to_active = pc.xl + 8 != to
			pc.walk_to_x = to
			pc.walk_to_hspd_max = 16
			if not pc.walk_to_active:
				pc.pc_lock = false
				main_ref.cutscene_active = false
				sub = Sub.DONE


func _draw() -> void:
	if rows_up > 0:
		draw_texture(TEX, Vector2(xl, spawn_yt - (rows_up << 3)))
