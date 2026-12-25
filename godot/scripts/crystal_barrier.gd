class_name CrystalBarrier
extends Node2D
## GM obj 201 Barrier (BarrA) under mod_BARRIER_LOOK = 1 — the Great Palace
## crystal barrier (Barrier_init2:33-90, Barrier_update_2/_2a, Barrier_draw).
## Six 16px energy pillars with 16px padding (BARRIER_COUNT =
## DungeonCrystals_COUNT = 6), height = rows to the ground. An idle pillar
## re-damages on touch (iframes zeroed) and throws Link left; the ceremony
## starts when he stands within 48px of the pillar area and vertically inside
## it: pc_lock, then per PLACED crystal one pillar at a time — chime, then the
## pillar retracts one row every 4 frames until gone (persisted per save). All
## six down = the way in is open.
##
## The number of crystals the ceremony REQUIRES is _Crystal_Required_Count
## (default global.RandoDungeonRequirement_MAX = 6, g_Create.gml:110); the LIVE
## reads gate (Barrier_ADJUST_IN_GAME = 1 skips the init load-time arm). The
## setting loads unconditionally into global.dm_save_file_settings, so it
## applies on non-rando files too (task #208b).

## _Crystal_Required_Count default = global.RandoDungeonRequirement_MAX
## (g_Create.gml:110).
const REQUIRED_DEFAULT := 6

const COUNT := 6
const PILLAR_W := 16
const PAD := 16
const AREA_W := PILLAR_W * COUNT + PAD * (COUNT - 1)   # 176
## Barrier01 (BarrA) data-grid atk 6 (GameObjectData_Create data_go_prop2
## line 391; combat.json BarrA 01 atk_lvl carries it since extractor-v2).
## This stays a hand-built Node2D that never runs set_combat, so the tier is
## mirrored as a const (value asserted against the json row in probe_palace).
const ATTACK_LEVEL := 6

enum Sub { IDLE, RAISING }     # SUB_STATE_COMPLETE is never entered (update_2)

var xl := 0
var yt := 0
var rows_def := 12
var solid: PackedInt32Array
var solid_w := 0
var solid_h := 0
var scene_key := ""

var sub: int = Sub.IDLE
var states: Array = []            # per pillar: 0 idle, 1 its crystal lights up, 2 raising, 3 gone
var rows: Array = []              # remaining rows per pillar
var shown: Array = []             # dg_barrier row 3: drawn this frame
var pick := -1                    # pillar being raised (index), -1 none
var counter := 0
var timer := 0
var anim_yoff := 0
var update_idx := 0
var bgr2: Material = null         # the room's PI_BGR2 palette, for the end blocks

static func make() -> CrystalBarrier:
	var b := CrystalBarrier.new()
	b.z_index = 47
	return b


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)
	# init2:41-43 (looked for in the column 16 px left of the pillars)
	rows_def = 12
	if not solid.is_empty():
		rows_def = (GameObj.get_ground_y(solid, solid_w, solid_h, xl - 16, yt + 16, 1,
			yt + (rows_def << 3)) - yt) >> 3
	states.clear()
	rows.clear()
	shown.clear()
	for i in COUNT:
		var st := SaveGame.barrier_state(scene_key, i)
		states.append(st)
		rows.append(0 if st == 3 else rows_def)
		shown.append(true)


func complete_count() -> int:
	var n := 0
	for s in states:
		if int(s) == 3:
			n += 1
	return n


## Barrier_update_2.gml.
func tick(player: Player) -> void:
	if timer > 0:
		timer -= 1
	anim_yoff = (GameObj.gcounter1 >> 1) & 7
	queue_redraw()
	if player == null:
		return
	var h := rows_def << 3
	var pc_x := player.xl + (Player.WW >> 1)
	var pc_y := player.cy()
	# :2-52 only the pillars nothing has touched yet; the iframes do not help
	if not player.dead_flag and not (GmView.ocs(pc_x, pc_y, Player.WW, player.hh()) & 4) \
			and SpinTrap.can_collide_this_frame(update_idx):
		for i in COUNT:
			if int(states[i]) != 0 or not Rect2(xl + (PILLAR_W + PAD) * i, yt, PILLAR_W, h) \
					.intersects(player.body_box()):
				continue
			player.iframes_timer = 0
			player.take_damage_from(xl + 4, false, ATTACK_LEVEL, -1, self)
			player.hspd = -FixedMath.abs8b(player.hspd) & 255
			if player.is_fairy or player.is_cucco:
				player.hp = 0
				return
			break
	shown.fill(sub == Sub.IDLE or (counter & 3) == 0)      # :53-59, Barrier_draw.gml:23
	match sub:
		Sub.IDLE:
			if timer > 0 or not GmView.rect().encloses(Rect2i(xl, yt, AREA_W, h)):
				return
			if absi(xl + (AREA_W >> 1) - pc_x) - (AREA_W >> 1) >= 48 \
					or pc_y < yt or pc_y >= yt + h:
				return
			# nothing new to raise; a requirement of 0 always starts it
			if complete_count() >= Player.palaces_done \
					and SaveGame.setting("_Crystal_Required_Count", REQUIRED_DEFAULT) != 0:
				return
			pick = -1
			counter = 0
			player.pc_lock = true
			timer = 12
			sub = Sub.RAISING
		Sub.RAISING:
			if pick >= 0 and int(states[pick]) == 1:
				if not (timer > 0 and GameAudio.is_playing("_Sword_Beam")) and anim_yoff == 0:
					GameAudio.play("_RaiseBarrier", self)
					states[pick] = 2
			elif pick >= 0:
				if int(rows[pick]) <= 0:
					counter = 0
					states[pick] = 3
					# :180-184, RandoDungeonRequirement_ADJUST_IN_GAME = 1 (g_Create.gml:108)
					if (Player.crystals >> pick) & 1:
						SaveGame.set_barrier_state(scene_key, pick, 3)
					pick = -1
				else:
					counter += 1
					shown[pick] = (counter & 3) == 0
					if shown[pick]:
						rows[pick] = int(rows[pick]) - 1
			if pick < 0:
				pick = _next_pillar()
				if pick >= 0:
					states[pick] = 1
					GameAudio.play_file("snd_Sword_Beam_1a.wav", 0.8, self)
					timer = 36
				else:
					player.pc_lock = false             # every frame from here on


## Barrier_update_2a.gml: the first pillar whose palace has its crystal; when none is left
## and enough are placed, the others too.
func _next_pillar() -> int:
	for i in COUNT:
		if int(states[i]) == 0 and (Player.crystals >> i) & 1:
			return i
	var req := SaveGame.setting("_Crystal_Required_Count", REQUIRED_DEFAULT)
	if complete_count() >= Player.palaces_done and complete_count() >= req:
		for i in COUNT:
			if int(states[i]) == 0:
				return i
	return -1


const _GUI1 := [Color("#FCFCFC"), Color("#D82800"), Color("#2038EC")]


## Barrier_draw.gml: the pillars scroll up until their turn comes (palettes: dg_PI_SEQ row
## 8), a block at both ends of each, the crystals on top (unplaced: an outline).
func _draw() -> void:
	var mob: Array = Palette.mob_colors("PUR", GameObj.dungeon_scene)
	var pal: Array = _GUI1
	match (GameObj.gcounter1 >> 2) & 3:
		1, 3:
			pal = [Color(str(mob[0])), Color(str(mob[1])), Color(str(mob[2]))]
		2:                                              # init2:12 its "WBRG" permutation
			pal = [_GUI1[0], _GUI1[2], _GUI1[1]]
	var t := [Palette.recolored("res://assets/enemies/spr_Barrier_1a_0.png", pal),
		Palette.recolored("res://assets/enemies/spr_Barrier_1b_0.png", pal)]
	for i in COUNT:
		if not shown[i] or int(states[i]) == 3:
			continue
		var moving := int(int(states[i]) < 2)
		for row in int(rows[i]) + moving:
			for x in [0, 8]:
				draw_texture(t[row & 1], Vector2((PILLAR_W + PAD) * i + x,
					(row << 3) - anim_yoff * moving))
	var block: Array = _GUI1
	if bgr2 is ShaderMaterial:
		block = Array((bgr2 as ShaderMaterial).get_shader_parameter("c_to")).slice(0, 3)
	var bt := Palette.recolored("res://assets/sprites_all/spr_Block03/spr_Block03_0.png", block)
	var lit_pal := Palette.flash_colors((GameObj.gcounter1 >> 1) & 3).slice(0, 3)
	for i in COUNT:
		var x := (PILLAR_W + PAD) * i
		draw_texture(bt, Vector2(x, -16))
		draw_texture(bt, Vector2(x, rows_def << 3))
		var lit := int(states[i]) != 0 and (Player.crystals >> i) & 1
		draw_texture(Palette.recolored("res://assets/enemies/spr_Crystal_1%s_0.png" % (
			"a" if lit else "b"), lit_pal if lit else _GUI1), Vector2(x + 4, -16))
