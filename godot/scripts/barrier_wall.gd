class_name BarrierWall
extends Node2D
## GM obj 202 Barrier2 — the Triforce wall of EastA_104 (Barrier2_init2/update/udp/draw):
## 7x3 blocks of 16 px, solid, with the Triforce sign above them. In the first quest it
## never opens. In the second, Link standing near it on the ground starts the ceremony: he
## holds up the Triforce, HP and MP refill, and after the fanfare the blocks burst one
## after the other in random order. It stays open (`_Barrier_State` in f.dm_quests).

const CLMS := 7
const ROWS := 3
const COUNT := CLMS * ROWS
const W := CLMS << 4              # 112
const DUR1 := 37                  # Blocks_DUR1
const CUE1 := 24
const CUE2 := DUR1 - 8
const ACTIVATE_DIST := 24 + (W >> 1)
const ACTIVATE_THEME := "_Fanfare"

enum Sub { IDLE1, IDLE2, ACTIVATING, REMOVING }

var xl := 0                       # block-grid left (centre - 56)
var yt := 0
var sub: int = Sub.IDLE1
var timer := 0
var state := PackedInt32Array()   # dg_Blocks row 0: 0 gone, 1 standing, 2 bursting
var time := PackedInt32Array()    # row 1
var solid: PackedInt32Array
var solid_w := 0
var solid_h := 0
var scene_key := ""
var bgr2: Material = null
var bgr4: Material = null
var _held := false                # PC_HOLD_BEHAVIOR
var _pc := Vector2i.ZERO


static func make() -> BarrierWall:
	var w := BarrierWall.new()
	w.z_index = 20
	return w


## `px` = spawn x (the wall centre)
func place_px(px: int, py: int, grid: PackedInt32Array, gw: int, gh: int) -> void:
	xl = px - (W >> 1)
	yt = py
	position = Vector2(xl, yt)
	solid = grid
	solid_w = gw
	solid_h = gh
	state.resize(COUNT)
	time.resize(COUNT)
	if SaveGame.has_quest(_quest_key()):
		sub = Sub.IDLE2
		return
	state.fill(1)
	_set_solid(1)


func _quest_key() -> String:
	return scene_key + "_Barrier_State"


func _set_solid(v: int) -> void:
	for row in ROWS << 1:
		for clm in CLMS << 1:
			var cx := (xl >> 3) + clm
			var cy := (yt >> 3) + row
			if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
				solid[cy * solid_w + cx] = v


## Barrier2_update.gml
func tick(player: Player) -> void:
	queue_redraw()
	if timer > 0:
		timer -= 1
	if player == null:
		return
	_pc = Vector2i(player.xl, player.yt)
	var mn := _main()
	match sub:
		Sub.IDLE1:
			if timer > 0 or SaveGame.quest_num == 1:
				return
			if absi(player.xl + (Player.WW >> 1) - (xl + (W >> 1))) <= ACTIVATE_DIST \
					and player.ogr == 0:
				player.pc_lock = true
				Player.restore_timer_mp = Player.MP_MAX
				Player.restore_timer_hp = Player.HP_MAX
				GameAudio.play(ACTIVATE_THEME, self)
				var s := GameAudio.resolve_stream(ACTIVATE_THEME)
				timer = (RandoGen._gm_round(s.get_length() * 60.0) if s != null else 0) + 2
				sub = Sub.ACTIVATING
		Sub.ACTIVATING:
			_held = true
			player.behavior = Player.Behavior.HOLD1
			if timer > 0 and (mn == null or not "jingle_active" in mn or mn.jingle_active):
				return
			timer = 0
			_burst(GmEngineRng.irandom(COUNT - 1))
			sub = Sub.REMOVING
			if mn != null and mn.has_method("stop_music"):
				mn.stop_music()                    # Audio.can_play_mus_rm_body = 0
		Sub.REMOVING:
			var complete := true
			for i in COUNT:
				if time[i] == 0:
					continue
				complete = false
				time[i] -= 1
				if time[i] == CUE2:
					var left := []
					for j in COUNT:
						if state[j] == 1:
							left.append(j)
					if not left.is_empty():
						GmEngineRng.shuffle(left)
						_burst(left[0])
						GameAudio.play("_StrikeEnemy", self)
				elif time[i] == 0:
					state[i] = 0
			if complete:
				_set_solid(0)
				SaveGame.set_quest(_quest_key())
				player.pc_lock = false
				player.behavior = Player.Behavior.IDLE
				_held = false
				if mn != null and mn.has_method("resume_room_music"):
					mn.resume_room_music()
				timer = 0
				sub = Sub.IDLE2


func _burst(i: int) -> void:
	state[i] = 2
	time[i] = DUR1


func _main() -> Node:
	return get_tree().current_scene if is_inside_tree() else null


static func _pal(mat: Material) -> Array:
	if mat is ShaderMaterial:
		return Array((mat as ShaderMaterial).get_shader_parameter("c_to")).slice(0, 3)
	return Palette.GUI1


## Barrier2_draw.gml
func _draw() -> void:
	draw_texture(Palette.recolored("res://assets/enemies/spr_Triforce_2a_0.png", _pal(bgr2)),
		Vector2((W >> 1) - 12, -17 - 12))
	if sub == Sub.IDLE2:
		return
	if _held:
		var org: Array = Palette.mob_colors("ORG", GameObj.dungeon_scene)
		var pal := [Color(str(org[0])), Color(str(org[1])), Color(str(org[2]))]
		if (GameObj.gcounter1 >> 2) & 1:                    # udp: the "RWBGMYKC" order
			pal = [pal[1], pal[0], pal[2]]
		draw_texture(Palette.recolored("res://assets/items/spr_Triforce_1a_0.png", pal),
			Vector2(_pc.x + (Player.WW >> 1) - 8 - xl, _pc.y - 8 - 8 - yt))
	var block := Palette.recolored("res://assets/enemies/spr_Block_02a_0.png", _pal(bgr4))
	var flip := 1 if GameObj.gcounter1 & 4 else -1
	for i in COUNT:
		var p := Vector2((i % CLMS) << 4, (i / CLMS) << 4)
		if state[i] == 1 or (state[i] == 2 and time[i] >= CUE1):
			draw_texture(block, p)
		if state[i] == 2 and time[i] != 0:
			var ex := Palette.baked_mob_texture("res://assets/enemies/spr_Explosion1%s_0.png"
				% ("B" if time[i] >= 8 and time[i] <= 23 else "A"), "ORG")
			for sx in [16, -16]:
				draw_texture_rect(ex, Rect2(p, Vector2(sx, 16 * flip)), false)
