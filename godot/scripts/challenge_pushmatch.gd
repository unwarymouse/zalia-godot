class_name ChallengePushMatch
extends Node2D
## GM Challenge_PushableMatching1 (EastA_138) — push the four bracelet blocks onto
## the four marked floor cells and a block wall drops, opening the way
## (Challenge_PushableMatching1_init_1/2/update). The room's own row of switches
## (5A0E5A155A295A30: row 0x5A, cols 0E/15/29/30, rm_data_init_East_A.gml:2601-2603)
## is the default layout of init_1.gml:12-17, so the port uses that directly and derives
## the room's bottom-page base row from the spawn Y (y = (row0 + 20) << 3):
##   switches: row row0+26, cols 0x0E/0x15/0x29/0x30 (14/21/41/48)
##   door: 3 stacked 2x2 solid blocks at col 6 (Door_XL 48>>3), rows row0+12+2i.
## When every switch cell holds a settled (non-moving) Pushable, the door blocks
## clear (DURATION2 37f, art gone at DRAW_CUE1 24 left), the _Complete flag
## latches, and a chime plays.

const SWITCH_COLS := [0x0E, 0x15, 0x29, 0x30]   # == the decoded datakey
const DOOR_COL := 6                              # Door_XL 48 >> 3
const DOOR_BLOCKS := 3
const DURATION2 := 37
const DRAW_CUE1 := 24

enum St { IDLE, COMPLETING, DONE }

var scene_key := ""
var spawn_i := -1
var complete := false
var solid: PackedInt32Array
var solid_w := 0
var solid_h := 0
var switch_row := 0
var door_top := 0
var st: int = St.IDLE
var timer := 0
var bgr_material: Material = null        # scene PI_BGR3 (Blocks_PI) from Main
var _door_cells: Array[int] = []
static var _blk_tex: Texture2D           # spr_Block_02a door wall
static var _expl_a: Texture2D            # Explosion1A_1 (ORG-baked)
static var _expl_b: Texture2D            # Explosion1B_1 (timer 8..23)
var _pushables_override: Array = []      # probe hook (group queries need a tree)


static func make() -> ChallengePushMatch:
	var c := ChallengePushMatch.new()
	c.z_index = 30
	return c


## px,py = the challenge's data_spawn_2a coords; y = (row0 + 20) << 3.
func place_px(px: int, py: int) -> void:
	position = Vector2.ZERO                       # door is far from the spawn: draw in room space
	var row0 := (py >> 3) - 20
	switch_row = row0 + 26
	door_top = row0 + 12
	_compute_door_cells()
	if complete:
		st = St.DONE
	else:
		_set_door(true)


func _compute_door_cells() -> void:
	_door_cells.clear()
	for i in DOOR_BLOCKS:
		var r := door_top + (i << 1)
		for dr in 2:
			for dc in 2:
				var idx := (r + dr) * solid_w + (DOOR_COL + dc)
				if idx >= 0 and idx < solid.size():
					_door_cells.append(idx)


func _set_door(closed: bool) -> void:
	for idx in _door_cells:
		if closed:
			solid[idx] = solid[idx] | 1
		else:
			solid[idx] = solid[idx] & ~1


func _pushables() -> Array:
	if not _pushables_override.is_empty():
		return _pushables_override
	if is_inside_tree():
		return get_tree().get_nodes_in_group("pushables")
	return []


## Every switch column must hold a settled block resting on the switch row.
func _all_set() -> bool:
	var ps := _pushables()
	if ps.is_empty():
		return false
	for col in SWITCH_COLS:
		var hit := false
		for p in ps:
			if int(p.moving_dir) != 0:
				continue
			# :36-47 its feet on the switch's row, its middle within 2 px of the switch's
			var x: int = int(p.xl) + 8
			var sx: int = (int(col) << 3) + 8
			if (int(p.yt) + int(p.hh)) >> 3 == switch_row and x >> 3 == sx >> 3 \
					and x + 1 > sx - 2 and x < sx + 2:
				hit = true
				break
		if not hit:
			return false
	return true


func tick(_player: Player) -> void:
	match st:
		St.IDLE:
			if _all_set():
				complete = true
				st = St.COMPLETING
				timer = DURATION2
				if spawn_i >= 0:
					SaveGame.set_challenge(scene_key, spawn_i)
				GameAudio.play("_Open_LockedDoor", self)
				GameAudio.play("_EnemyDeath", self)
				GameAudio.play("_Secret", self)
		St.COMPLETING:
			if timer > 0:
				timer -= 1
			if timer < DRAW_CUE1:
				_set_door(false)                        # the wall drops
				st = St.DONE
		St.DONE:
			if timer > 0:                               # the bursts run out
				timer -= 1
	queue_redraw()


func _draw() -> void:
	if st == St.DONE and timer <= 0:
		return
	if _blk_tex == null:
		_blk_tex = load("res://assets/enemies/spr_Block_02a_0.png")
		# the explosion poof carries PI_MOB_ORG while the node material is the
		# scene BGR3 -- bake the ORG set in (baked colors pass the swap shader)
		_expl_a = Palette.baked_mob_texture(
			"res://assets/enemies/spr_Explosion1A_1_0.png", "ORG")
		_expl_b = Palette.baked_mob_texture(
			"res://assets/enemies/spr_Explosion1B_1_0.png", "ORG")
	if material == null and bgr_material != null:
		material = bgr_material
	# Challenge_PushableMatching1_draw: the spr_Block_02a wall (PI_BGR3) while
	# standing or until DRAW_CUE1 of the clear; each block bursts with
	# Explosion1A_1 (1B_1 during timer 8..23) through the whole clear.
	for i in DOOR_BLOCKS:
		var r := door_top + (i << 1)
		var bp := Vector2(DOOR_COL << 3, r << 3)
		if st == St.IDLE or timer >= DRAW_CUE1:
			if _blk_tex != null:
				draw_texture(_blk_tex, bp)
			else:
				draw_rect(Rect2(bp, Vector2(16, 16)), Color(0.10, 0.10, 0.16))
		if st != St.IDLE:
			var e := _expl_b if (timer >= 8 and timer <= 23) else _expl_a
			if e != null:
				draw_texture(e, bp)
