class_name MoaiReward
extends Node2D
## GM obj 289 Cutscene_MoaiOpenMouth_1 — the Maze-Island (West_A) gold-slime
## reward statue. Sources (extracted/code): Cutscene_MoaiOpenMouth_init_1.gml
## (DUR1/2/3, ROWS = hh>>3, sprite 625), Cutscene_MoaiOpenMouth_1_init_2.gml
## (goal/count, slot grid, spawn geometry, re-entry state), _1_update.gml (the
## IDLE->ACTV1->OPEN1->OPEN2->DONE FSM), _1_udp.gml (can_draw_self = !!rows_up),
## _1_draw.gml (the turn-in slot slimes), get_kakusu_count.gml.
##
## Spawns via data_spawn_cutscene(289,1,1,0) in rm_data_init_West_A.gml:1492 —
## room _WestA_49 (tile WestA_019). extract_spawns has no cutscene handler, so
## main hand-dispatches this node on current_room == "_WestA_49" (task #208c),
## the same seam the Magical Key House reveal uses.
##
## Behaviour: while the PC stands within an 8px band of the statue x, the
## ceremony locks the PC and turns in one defeated-but-unturned gold slime per
## DUR1 beat (SaveGame.moai_turned_in persistence). Once TurnedIn >= GOAL the
## statue rises one 8px row per DUR2 (ROWS rows) and the mouth exit
## (_WestA_4900 mid, authored open:0 -> _EastA_4200) opens; below GOAL it just
## ends (partial turn-in persists). _Kakusu_Required_Count (default the total
## Kakusu registrations = 12) sets GOAL and loads on non-rando files too.

# init_1 constants (verbatim)
const DUR1 := 48
const DUR2 := 16
const DUR3 := 48
# statue sprite 625 = spr_Moai_mouth_1a_1 [40,64,20,32]: ww/hh/xoff/yoff
const SPR_W := 40
const SPR_H := 64
const SPR_XOFF := 20
const SPR_YOFF := 32
const ROWS := SPR_H >> 3          # hh >> 3 = 8

# the mid mouth exit opened at GOAL (num 0 = EXIT_DIR_MID, spawns.json)
const EXIT_MID := "_WestA_4900"

enum Sub { IDLE, ACTV1, OPEN1, OPEN2, DONE }

var main_ref: Node = null
var rm_rows := 0
var scene_key := ""
var spawn_idx := 0

var sub: int = Sub.IDLE
var timer := 0
var rows_up := 0

var spawn_xl := 0
var spawn_yt := 0
var statue_x := 0                 # sprite ORIGIN x = the IDLE band centre

var goal := 12                    # DEFEATED_GOAL
var defeated := 0                 # DEFEATED_COUNT = get_kakusu_count()
var turned_in := 0                # TurnedIn_count (persisted)

# per-slot state: [marked, sprite_type, flash_timer, x_px, y_px]
var slots: Array = []
var _slot_nodes: Array[Node2D] = []   # each slime has its own palette

static var _tex: Dictionary = {}


static func make(rows: int, main_node: Node) -> MoaiReward:
	var m := MoaiReward.new()
	m.rm_rows = rows
	m.main_ref = main_node
	if _tex.is_empty():
		_tex["statue"] = load("res://assets/sprites_all/spr_Moai_mouth_1a_1/spr_Moai_mouth_1a_1_0.png")
		_tex["bot"] = load("res://assets/enemies/spr_Bot2_Norm_0.png")            # 108
		_tex["bot_eyes"] = load("res://assets/enemies/spr_Bot_Eyes_1a_1_0.png")   # 116
		_tex["eye"] = load("res://assets/sprites_all/spr_Eye_Open_1b_WRB/spr_Eye_Open_1b_WRB_0.png")   # 12
		_tex["slime"] = load("res://assets/sprites_all/spr_Slime_Small_1b_WRB/spr_Slime_Small_1b_WRB_0.png")   # 122
		_tex["slime_t"] = load("res://assets/enemies/spr_Slime_Transparent_1a_WRB_0.png")   # 124
	m.z_index = RenderLayers.GOB
	return m


## Cutscene_MoaiOpenMouth_1_init_2.gml — geometry, goal/count, slot grid, the
## re-entry state.
func place(scene: String, idx: int) -> void:
	scene_key = scene
	spawn_idx = idx
	# geometry (init_2:75-77): spawn_xl = 572 - ww_(20); spawn_yt = (rm_rows-32+27)<<3
	spawn_xl = 572 - (SPR_W >> 1)
	spawn_yt = (rm_rows - 32 + 27) << 3
	statue_x = spawn_xl + SPR_XOFF          # the sprite origin x (the IDLE band centre)
	# goal / counts (init_2:20-23,74)
	var max_kakusu := 12                     # dm_spawn "_Kakusu_Count" = 12 (data_spawn.gml:171-172)
	goal = SaveGame.setting("_Kakusu_Required_Count", max_kakusu)
	defeated = SaveGame.kakusu_count()       # get_kakusu_count()
	turned_in = SaveGame.moai_turned_in(scene_key, spawn_idx)
	_build_slots(max_kakusu)
	# re-entry (init_2:78-100)
	if turned_in >= goal:
		_open_mid_exit()
		rows_up = ROWS                        # statue fully risen
		sub = Sub.DONE
	for i in mini(turned_in, slots.size()):
		slots[i][0] = 1                       # mark the already-turned-in slots
	_refresh_slots()
	if turned_in >= defeated:
		timer = 0
		sub = Sub.DONE
	queue_redraw()


## init_2:1-64 slot grid (x != 0 arm — the cutscene spawn x = 1). 12 slots, 3
## rows of 4, columns CLM1..4, rows _row / _row-7 / _row-14 up from rm_rows-8.
func _build_slots(max_kakusu: int) -> void:
	slots.clear()
	var clms1 := 10
	var clms2 := 23
	var clm1 := 50
	var clm2 := clm1 + clms1
	var clm3 := clm2 + clms2
	var clm4 := clm3 + clms1
	var cols := [clm1, clm2, clm3, clm4]
	var row0 := rm_rows - 32
	var rows1 := 7
	var row := row0 + 24
	for band in 3:
		for c in 4:
			slots.append([0, GmEngineRng.irandom(2), 0, cols[c] << 3, row << 3])
		row -= rows1
	# GM builds a _MAX_KAKUSU-wide grid; keep exactly max_kakusu slots
	slots.resize(mini(max_kakusu, slots.size()))
	for i in slots.size():                   # :66-69 the looks of the i-th one defeated
		slots[i][1] = int(SaveGame.kakusu.get(GameObj.hex_str(i + 1) + "_Sprite_Type", slots[i][1]))
	for n in _slot_nodes:
		n.free()
	_slot_nodes.clear()
	for i in slots.size():
		var n := Node2D.new()
		n.draw.connect(_draw_slot.bind(n, i))
		add_child(n)
		_slot_nodes.append(n)
	_refresh_slots()


## Cutscene_MoaiOpenMouth_1_update.gml (ticked from the "enemies" group).
func tick(player: Player) -> void:
	if timer > 0:
		timer -= 1
	match sub:
		Sub.IDLE:
			if timer > 0:
				return
			# pc.x within an 8px band of the statue x (update:12-19, wINw)
			if player != null:
				var pc_x := player.xl + (Player.WW >> 1)
				if pc_x < statue_x + 4 and pc_x + 1 > statue_x - 4:
					if player != null:
						player.pc_lock = true
					_set_cutscene(true)
					timer = DUR1
					sub = Sub.ACTV1
					queue_redraw()
		Sub.ACTV1:
			if player != null:
				player.pc_lock = true
			_set_cutscene(true)
			# flash countdown (update:21-33) — cosmetic slot flash timer
			for s in slots:
				if int(s[2]) > 0:
					s[2] = int(s[2]) - 1
			_refresh_slots()
			if timer > 0:
				return
			if turned_in < defeated:
				# turn in one more defeated-but-unturned slime (update:38-53)
				for i in slots.size():
					if int(slots[i][0]) == 0:
						slots[i][0] = 1
						slots[i][2] = DUR3
						turned_in += 1
						SaveGame.set_moai_turned_in(scene_key, spawn_idx, turned_in)
						_sfx("_StrikeEnemy")
						print("MOAI turn-in %d/%d" % [turned_in, goal])
						timer = DUR1
						_refresh_slots()
						break
			elif turned_in >= goal:
				# GOAL met -> rise + open (update:55-66)
				for s in slots:
					s[2] = 0
				_refresh_slots()
				_sfx("_Secret")
				timer = 0
				sub = Sub.OPEN1
			else:
				# defeated < goal: partial turn-in ends (update:67-71)
				timer = 0
				sub = Sub.DONE
			queue_redraw()
		Sub.OPEN1:
			if player != null:
				player.pc_lock = true
			_set_cutscene(true)
			if timer > 0:
				return
			if rows_up < ROWS:                # rise one 8px row per DUR2 (update:78-85)
				rows_up += 1
				_sfx("_ElevatorMove")
				_sfx("_BridgeCrumble")
				timer = DUR2
				queue_redraw()
			else:
				timer = 0
				sub = Sub.OPEN2
		Sub.OPEN2:
			if timer > 0:
				return
			_open_mid_exit()                  # update:97-104
			timer = 0
			sub = Sub.DONE
		Sub.DONE:
			if timer > 0:
				return
			# release the locks (update:108-115)
			if player != null:
				player.pc_lock = false
			_set_cutscene(false)


## The mid mouth exit opens via the port's opened-exits latch (the MKH-door
## precedent). Persistence is derived from the turn-in count (re-opened at
## place() when turned_in >= goal), matching GM init_2:78-91.
func _open_mid_exit() -> void:
	if main_ref != null and "opened_exits" in main_ref:
		if not main_ref.opened_exits.has(EXIT_MID):
			main_ref.opened_exits[EXIT_MID] = true
			print("MOAI exit open")


func _set_cutscene(on: bool) -> void:
	if main_ref != null and "cutscene_active" in main_ref:
		main_ref.cutscene_active = on


func _sfx(theme: String) -> void:
	if Svc.audio != null:
		Svc.audio.play(theme)


## _1_draw.gml:5-25: a slime flashes for DUR3 frames when it is turned in, then stands there
## in PI_GUI2 (p_init.gml:748).
func _refresh_slots() -> void:
	for i in _slot_nodes.size():
		var t: int = slots[i][2]
		var m: Material = Palette.flash_material(Palette.flash_phase(t)) if t > 0 else null
		_slot_nodes[i].material = m if m != null else Palette.wrbg_material(
			[Color8(188, 188, 188), Color8(62, 62, 62), Color8(1, 1, 1), Color.GREEN])
		_slot_nodes[i].queue_redraw()


## _1_draw.gml:1-45, marked slots only. The mouth (525, 2 px) takes the palette's "B".
func _draw_slot(on: Node2D, i: int) -> void:
	if int(slots[i][0]) == 0:
		return
	var sx: int = slots[i][3]
	var sy: int = slots[i][4]
	match int(slots[i][1]):
		0:
			_blit(on, "bot", sx, sy, 8, 8)
			_blit(on, "bot_eyes", sx, sy, 8, 8)
			on.draw_rect(Rect2(sx - 1, sy + 3, 2, 1), Color.BLUE)
		1:
			_blit(on, "bot", sx, sy, 8, 8)
			_blit(on, "eye", sx, sy + 2, 4, 4)
			on.draw_rect(Rect2(sx - 1, sy + 1, 2, 1), Color.BLUE)
		2:
			_blit(on, "slime", sx, sy, 8, 8)
			_blit(on, "slime_t", sx, sy, 8, 8)


## _1_udp: can_draw_self = !!rows_up (the statue is hidden in the ground until it rises).
func _draw() -> void:
	if rows_up <= 0:
		return
	var st: Texture2D = _tex.get("statue")
	if st != null:
		draw_texture(st, Vector2(spawn_xl, spawn_yt - (rows_up << 3)))


## draw a slot sprite by its GM origin (subtract xoff/yoff to get the top-left).
func _blit(on: Node2D, key: String, px: int, py: int, xoff: int, yoff: int) -> void:
	var t: Texture2D = _tex.get(key)
	if t != null:
		on.draw_texture(t, Vector2(px - xoff, py - yoff))
