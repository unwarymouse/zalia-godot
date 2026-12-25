class_name SpikeTrapD
extends GameObj
## GM SpikeTrapD (SpikeTrapD_update / init1-2): a spike BAR that jabs out of a
## wall/floor 16 px on a cadence. COOLDOWN (default 96f, creeps home) -> ATTACK
## (default 64f: slides out at 2 px/f; the spikes go LIVE at full extent;
## retracts at timer end). The bar spans Spike_count*8 px
## perpendicular to the jab axis (_Attack_Direction: &3 -> x, &12 -> y; sign_
## picks the sign). Authored overrides (init2:17-63): _Cooldown_Duration /
## _Attack_Duration (MazIs walls use $60/$60 = a 192f period) and _SubState
## (2 = start ATTACKING, 1 = start COOLDOWN — the alternating trap wave).
##
## It touches nobody itself: at full extent it writes one line of spike tiles into the
## room's spike grid, and Link's own step finds them (PC_update_1c.gml:33-60: always 16,
## thrown back against the way he faces).

enum St { IDLE, COOLDOWN, ATTACK }

const ATTACK_DIST := 16
const ATTACK_SPEED := 2
const SPIKE_TILE := 208         # SpikeTrapD_init1.gml:11, the low byte of SpikeGrid_value

## GM dm_TILE_DEPTH (g_Create.gml:777-793 + the naming loop): the drawn tile
## layers carry these names in their Tiled layer-name head ("BG07..." = 256).
const TILE_DEPTH_NAME := {
	"BG01": 128, "BG02": 144, "BG03": 160, "BG04": 176,
	"BG05": 224, "BG06": 240, "BG07": 256, "BG08": 272,
	"FG01": -128, "FG02": -144, "FG03": -160, "FG04": -176,
	"FG05": -224, "FG06": -240, "FG07": -256, "FG08": -272,
}


## Map a GM draw depth into the scene's tile-layer z ladder (GM draws depth
## DESCENDING: higher = further back). The trap must render OVER every layer
## deeper than it (depth > gm_depth) and UNDER the rest -> z = the max
## z_index among the deeper layers (the trap node is added after the scene,
## so an equal z draws over via tree order); deeper than everything -> -1.
## Used by the authored MazIs `_Depth160` floor rows (SpikeTrapD_init2.gml:4
## + GO_depth_init(Spike_depth + 1) = 161: in front of the back-wall/window
## layers, hidden behind the front wall/floor art while retracted).
static func z_for_gm_depth(scene_root: Node, gm_depth: int, fallback := 30) -> int:
	if scene_root == null:
		return fallback
	var z := -1
	var any := false
	for c in scene_root.get_children():
		if not (c is CanvasItem) or not c.has_meta("pal_pi"):
			continue
		var nm := str(c.name)
		var pos := nm.find("BG0")
		if pos < 0:
			pos = nm.find("FG0")
		if pos < 0:
			continue
		var tag := nm.substr(pos, 4)
		if not TILE_DEPTH_NAME.has(tag):
			continue
		any = true
		if int(TILE_DEPTH_NAME[tag]) > gm_depth:
			z = maxi(z, (c as CanvasItem).z_index)
	return z if any else fallback

var ww := 16
var hh := 16
var spawn_xl := 0
var spawn_yt := 0
var dir_x := 0                  # jab direction along x (+1/-1) or 0
var dir_y := 0                  # jab direction along y (+1/-1) or 0
var spike_count := 1
var cooldown_dur := 96
var attack_dur := 64
var state: int = St.COOLDOWN
var timer := 96
var disp := 0                   # current jab displacement from home (0..16)
var _tex: Texture2D


## `s` = the spawn row (extras: _Spike_Count, _Attack_Direction, _SubState,
## _Cooldown_Duration, _Attack_Duration — SpikeTrapD_init2.gml:17-63).
static func make(s: Dictionary) -> SpikeTrapD:
	var t := SpikeTrapD.new()
	t.z_index = 30
	# combat.json SpikeTrapD 01 atk_lvl 4 (GameObjectData_Create data_go_prop2
	# line 432; row recovered by extractor-v2).
	var cd := CombatData.obj("SpikeTrapD", 1)
	t.set_own("SpikeTrapD", 1)
	t.attack_level = int(cd.get("atk_lvl", 4))
	t._tex = load("res://assets/tilesets/ts_Man_made_3a_WRB.png")
	t.apply_mob_palette(str(cd.get("pal", "PUR")), GameObj.dungeon_scene)
	# defaults: SpikeTrapD_init1.gml:15,24,28 — sub_state COOLDOWN,
	# Cooldown_duration $60 = 96, Attack_duration $40 = 64.
	var sub_state := 1                             # sub_state_COOLDOWN
	for e in s.get("extras", []):
		if typeof(e) != TYPE_STRING:
			continue
		var es := e as String
		if es.begins_with("_Spike_Count"):
			t.spike_count = maxi(1, ("0x" + es.substr(12)).hex_to_int())
		elif es.begins_with("_Attack_Direction"):
			var v := ("0x" + es.substr(17)).hex_to_int()
			# GM: &3 -> x (sign_ of bit0), else &12 -> y (sign_ of bit2)
			if v & 3:
				t.dir_x = 1 if (v & 1) else -1
			elif v & 12:
				t.dir_y = 1 if (v & 4) else -1
		elif es.begins_with("_SubState"):
			# init2:23-29 — str_hex suffix: 1 = COOLDOWN, 2 = ATTACKING
			# (MazIs_162 alternates 2/1/2/1/2/1 for the authored wave)
			sub_state = ("0x" + es.substr(9)).hex_to_int()
		elif es.begins_with("_Cooldown_Duration"):
			# init2:31-37 — MazIs walls author $60 = 96 (the default too)
			t.cooldown_dur = ("0x" + es.substr(18)).hex_to_int()
		elif es.begins_with("_Attack_Duration"):
			# init2:39-45 — MazIs walls author $60 = 96 (default is 64)
			t.attack_dur = ("0x" + es.substr(16)).hex_to_int()
	# bar spans Spike_count*8 perpendicular to the jab (init2:119-125)
	if t.dir_y != 0:
		t.ww = t.spike_count << 3
		t.hh = 16
	elif t.dir_x != 0:
		t.hh = t.spike_count << 3
		t.ww = 16
	# init2:101-114 — seed the timer matching the authored phase: _SubState2
	# jabs FROM ROOM LOAD; _SubState1 waits out the full cooldown first.
	match sub_state:
		2:
			t.state = St.ATTACK
			t.timer = t.attack_dur
		0:
			t.state = St.IDLE
			t.timer = 0
		_:
			t.state = St.COOLDOWN
			t.timer = t.cooldown_dur
	return t


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	spawn_xl = px
	spawn_yt = py
	position = Vector2(xl, yt)


func tick(player: Player) -> void:
	if spike.is_empty() and player != null:
		spike = player.spike              # the room's one grid (g.dg_RmTile_Spike)
	match state:                          # SpikeTrapD_update.gml:1-87
		St.COOLDOWN:
			if timer > 0:
				timer -= 1
				if timer == 0:
					GameAudio.play("_Stab")
					timer = attack_dur
					state = St.ATTACK
				elif disp > 0:                   # creep home
					disp = maxi(0, disp - ATTACK_SPEED)
					_apply_disp()
		St.ATTACK:
			if timer > 0:
				timer -= 1
				if timer == 0:
					_write_spikes(0)             # :43-51
					state = St.COOLDOWN
					timer = cooldown_dur
				elif disp < ATTACK_DIST:         # jab out
					disp = mini(ATTACK_DIST, disp + ATTACK_SPEED)
					_apply_disp()
					if disp == ATTACK_DIST:
						_write_spikes(SPIKE_TILE)   # :72-80
		St.IDLE:
			pass
	queue_redraw()


func _apply_disp() -> void:
	xl = spawn_xl + disp * dir_x
	yt = spawn_yt + disp * dir_y
	position = Vector2(xl, yt)


## SpikeTrapD_update.gml:45-50, 74-79: one tile per spike, the line at its (xl, yt).
func _write_spikes(tile: int) -> void:
	for i in spike_count:
		var cx := (xl >> 3) + (i if dir_y != 0 else 0)
		var row := (yt >> 3) + (i if dir_x != 0 else 0)
		if cx >= 0 and row >= 0 and cx < solid_w and row * solid_w + cx < spike.size():
			spike[row * solid_w + cx] = tile


## SpikeTrapD_draw.gml: per spike a base and a tip tile of ts_Man_made_3a, 209 / 208 lying
## and 240 / 224 standing; the picture points left or up, turned round for the other two.
func _draw() -> void:
	var base := Rect2(8, 104, 8, 8) if dir_x != 0 else Rect2(0, 120, 8, 8)
	var tip := Rect2(0, 104, 8, 8) if dir_x != 0 else Rect2(0, 112, 8, 8)
	var size := Vector2(-8 if dir_x == 1 else 8, -8 if dir_y == 1 else 8)
	for i in spike_count:
		var at := Vector2(0, i << 3) if dir_x != 0 else Vector2(i << 3, 0)
		var out := Vector2(8, 0) if dir_x != 0 else Vector2(0, 8)
		var far := dir_x == 1 or dir_y == 1          # the tip lies in the right / lower half
		draw_texture_rect_region(_tex, Rect2(at if far else at + out, size), base)
		draw_texture_rect_region(_tex, Rect2(at + out if far else at, size), tip)
