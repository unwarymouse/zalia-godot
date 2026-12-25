class_name Eyenocc
extends GameObj
## GM Eyenocc (obj 224, Eyenocc_update / init1-2 / udp / draw): a solid,
## invulnerable puzzle block shaped like a big eye. It walks a scripted waypoint
## path, advancing ONE full sequence per sword stab. Each sword hit in IDLE bumps
## the sequence index (sequence_num += $10) and it slides at SPEED1 (2 px/f) through
## every sub-waypoint of that sequence, writing/clearing its solid tile footprint as
## it goes, then returns to IDLE. Past the last sequence the eye closes (dormant).
##
## Sequence data (Eyenocc_init2:50-95): the `_Sequence` extra, e.g. "086B186B_1852_"
## — "_"-delimited sequences, each 4 hex chars = one sub-waypoint whose low byte is
## the X cell (<<3) and next byte the Y cell (<<3). sequence_num hi-nibble = 1-based
## sequence index, lo-nibble = 1-based sub-step.

const SPEED1 := 0x20             # Eyenocc_init1:24 — 32 = 2 px/f (4.4)
const JIGGLE_DUR := 0x20         # Eyenocc_init1:27 — 32
const TID_SOLID1 := 1            # solid tile value (matches EnemyBalshot footprint)

enum Sub { IDLE, MOVING }
enum Eye { OPEN_HALF, OPEN_FULL, CLOSED }

var ww := 16
var hh := 16
var sub_state: int = Sub.IDLE
var eye_state: int = Eye.OPEN_HALF
var sequence_num := 0
var timer := 0
var jiggle_timer := 0
var source := Vector2i.ZERO       # rect top-left the current leg started from
var dest := Vector2i.ZERO         # current leg destination top-left
var sequences: Array = []         # Array[Array[Vector2i]] — [seq][substep] = px top-left
var _stab_latch := false
var _placed := false
var _saved_seq := 0               # f.dm_quests[dk_spawn+"_Sequence_Num"] read at create
var _scene_key := ""              # GM dk_spawn identity (port per-spawn key)
var _spawn_i := -1
var _pc_x := -99999

var _tex_full: Texture2D
var _tex_closed: Texture2D
var _tex_half: Texture2D

## Sequence progress lives ONLY in the save file, like GM's per-file
## f.dm_quests[dk_spawn + "_Sequence_Num"]: read once at create
## (Eyenocc_init2.gml:34 -> make()), written on every advance
## (Eyenocc_update.gml:28 -> SaveGame.set_eyenocc_seq). SaveGame.eyenocc is
## replaced on every file load (save_game.gd load path), so there is no
## session cache to go stale.


static func make(s: Dictionary, scene_key: String, spawn_i: int) -> Eyenocc:
	var e := Eyenocc.new()
	e.z_index = RenderLayers.GOB2      # GO_depth_init(-16) (Eyenocc_init1.gml:9)
	e.sequences = _parse_sequences(str(s.get("sequence", "")))
	e._scene_key = scene_key
	e._spawn_i = spawn_i
	# Eyenocc_init2.gml:34: sequence_num = val(f.dm_quests[dk_spawn+"_Sequence_Num"])
	e._saved_seq = SaveGame.get_eyenocc_seq(scene_key, spawn_i)
	e._tex_full = load("res://assets/enemies/spr_Eyenocc01_1_0.png")
	e._tex_closed = load("res://assets/enemies/spr_Eyenocc01_2_0.png")
	e._tex_half = load("res://assets/enemies/spr_Eyenocc01_3_0.png")
	e.apply_mob_palette("ORG", GameObj.dungeon_scene)   # Eyenocc_init2:7 PI_MOB_ORG
	return e


## Eyenocc_init2:50-95 — parse "086B186B_1852_" into [seq][substep] px waypoints.
## String count of "_" = sequence count; each 4 hex chars = one sub-waypoint.
static func _parse_sequences(data: String) -> Array:
	var out: Array = []
	if data == "":
		return out
	for seg in data.split("_", false):
		var seg_s := str(seg)
		var cnt := seg_s.length() >> 2                  # (Eyenocc_init2:71) len>>2
		var wps: Array = []
		for j in cnt:
			var v := ("0x" + seg_s.substr(j * 4, 4)).hex_to_int()
			wps.append(Vector2i((v & 0xFF) << 3, ((v >> 8) & 0xFF) << 3))
		out.append(wps)
	return out


func _seq_count() -> int:
	return sequences.size()

## substep count for the sequence in sequence_num's hi-nibble (1-based).
func _substep_count(hi: int) -> int:
	if hi >= 1 and hi <= sequences.size():
		return (sequences[hi - 1] as Array).size()
	return 0

## px waypoint for the given packed sequence_num (hi=seq, lo=substep, both 1-based).
func _waypoint(sn: int) -> Vector2i:
	var hi := sn >> 4
	var lo := sn & 0xF
	if hi >= 1 and hi <= sequences.size():
		var wps: Array = sequences[hi - 1]
		if lo >= 1 and lo <= wps.size():
			return wps[lo - 1]
	return Vector2i(xl, yt)


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	# Eyenocc_init2:86-137 — resume saved progress and snap to the leg's source.
	sequence_num = _saved_seq
	var count := _seq_count()
	if (sequence_num >> 4) >= count and count > 0:
		# clamp a stale saved value to the final resting sequence (init2:90-94)
		sequence_num = (count << 4) | maxi(sequence_num & 0xF, 1)
		sequence_num = (sequence_num & 0xF0) | _substep_count(sequence_num >> 4)
	source = Vector2i(xl, yt)
	if sequence_num != 0:
		source = _waypoint(sequence_num)
		xl = source.x
		yt = source.y
	dest = Vector2i(xl, yt)
	eye_state = Eye.OPEN_HALF
	if (sequence_num >> 4) == count:                    # past the last sequence
		eye_state = Eye.CLOSED
	position = Vector2(xl, yt)


func _leg_to(target: Vector2i) -> void:
	hspd = (SPEED1 * signi(target.x - source.x)) & 0xFF
	vspd = (SPEED1 * signi(target.y - source.y)) & 0xFF


func tick(player: Player) -> void:
	if not _placed:
		_placed = true
		_write_footprint(xl, yt)
	if player != null:
		_pc_x = player.xl + (Player.WW >> 1)
	if timer > 0:
		timer -= 1            # the go pump decrements before the update script
	if jiggle_timer > 0:
		jiggle_timer -= 1
	match sub_state:
		Sub.IDLE:
			_tick_idle(player)
		Sub.MOVING:
			_tick_moving()
	position = Vector2(xl, yt)
	queue_redraw()


func _tick_idle(player: Player) -> void:
	if timer > 0:
		return
	eye_state = Eye.OPEN_HALF
	if (sequence_num >> 4) < _seq_count():
		# invulnerable puzzle block: the sword just advances it (clank, no damage)
		var hit := false
		if player != null and not player.dead_flag:
			var sw: Rect2 = player.sword_box()
			hit = sw.size.x > 0 and Rect2(xl, yt, ww, hh).intersects(sw)
		if not hit:
			_stab_latch = false
			return
		if _stab_latch or player.attack_bits() == 0:
			return
		_stab_latch = true
		GameAudio.play("_StrikeSolid")
		jiggle_timer = JIGGLE_DUR
		# advance to the next sequence, sub-step 1 (Eyenocc_update:29-32)
		sequence_num = ((sequence_num + 0x10) & 0xF0) | 0x01
		# f.dm_quests write (Eyenocc_update.gml:26-29): the per-file record
		SaveGame.set_eyenocc_seq(_scene_key, _spawn_i, sequence_num)
		source = Vector2i(xl, yt)
		dest = _waypoint(sequence_num)
		_leg_to(dest)
		if hspd != 0 or vspd != 0:
			timer = 0
			sub_state = Sub.MOVING
	else:
		eye_state = Eye.CLOSED


func _tick_moving() -> void:
	eye_state = Eye.OPEN_FULL
	if timer > 0:
		return
	var prev := Vector2i(xl, yt)
	if hspd != 0:
		step_x_44()
	if vspd != 0:
		step_y_44()
	# clear the source footprint the frame the block first leaves the source rect
	var src_rect := Rect2(source.x, source.y, ww, hh)
	if src_rect.intersects(Rect2(prev.x, prev.y, ww, hh)) \
			and not src_rect.intersects(Rect2(xl, yt, ww, hh)):
		_clear_footprint(source.x, source.y)
	var reached := false
	if hspd & 0x80:
		reached = xl <= dest.x
	elif hspd != 0:
		reached = xl >= dest.x
	elif vspd & 0x80:
		reached = yt <= dest.y
	elif vspd != 0:
		reached = yt >= dest.y
	if reached:
		hspd = 0
		vspd = 0
		xl = dest.x
		yt = dest.y
		source = Vector2i(xl, yt)
		_write_footprint(xl, yt)
		# Eyenocc_update:112 — chain to the next sub-step, else back to IDLE
		if (sequence_num & 0xF) < _substep_count(sequence_num >> 4):
			sequence_num += 1
			dest = _waypoint(sequence_num)
			_leg_to(dest)
			timer = 6
		else:
			timer = 0
			sub_state = Sub.IDLE


func _write_footprint(px: int, py: int) -> void:
	_stamp(px, py, TID_SOLID1)

func _clear_footprint(px: int, py: int) -> void:
	_stamp(px, py, 0)

func _stamp(px: int, py: int, val: int) -> void:
	if solid.is_empty():
		return
	for i in maxi(1, ww >> 3):
		for j in maxi(1, hh >> 3):
			var cx := (px >> 3) + i              # tile_change_1a.gml:22
			var cy := (py >> 3) + j
			if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
				solid[cy * solid_w + cx] = val


func _draw() -> void:
	# eye body (Eyenocc_draw:10): closed eye uses PI_GUI2 -> draw raw (no mob swap)
	var tex := _tex_half
	if eye_state == Eye.OPEN_FULL:
		tex = _tex_full
	elif eye_state == Eye.CLOSED:
		tex = _tex_closed
	if tex != null:
		draw_gm(tex, false)
	# pupil (Eyenocc_udp:19-38 + draw:12): a 2px-wide black bar, height 2 (full) or
	# 1 (half), tracking the PC's x by +-1 in the half-open pose.
	if eye_state == Eye.CLOSED:
		return
	var cx := (ww >> 1) - 1
	var cy := (hh >> 1) - (1 if eye_state == Eye.OPEN_FULL else 0)
	var ph := 2 if eye_state == Eye.OPEN_FULL else 1
	if eye_state == Eye.OPEN_HALF and _pc_x != -99999:
		var eye_cx := xl + (ww >> 1)
		if _pc_x < eye_cx - 8:
			cx -= 1
		elif _pc_x > eye_cx + 7:
			cx += 1
	draw_rect(Rect2(cx, cy, 2, ph), Color("#000000"))
