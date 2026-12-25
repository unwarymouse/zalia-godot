class_name MiniGameA
extends Node2D
## The MiniGameA shooting gallery (obj 268 MnGmA + targets obj 216 TargA).
## LIVE content: the game host NPC_B creates it when the PC accepts the offer
## (NPC_B_update.gml:85 `GameObject_create(MINIGAME_X - 8, yt, MINIGAME_OBJ,
## MINIGAME_VER)`, MINIGAME_OBJ 268 / MINIGAME_X 512, NPC_B_init.gml:52-56);
## the one authored host is NPC_B ver 1 in _TownA_90 (tile TownA_255,
## rm_data_init_Town_A.gml:1351). (TownA_252 / _TownA_91 is NPC_B ver 3, the
## climb game, which runs inside the NPC itself — npc_merchant.gd.) The
## `--minigame[=2]` boot flag still builds one at the PC as a debug lane.
## Sources: init_MiniGame / MiniGameA_init (init2) / MiniGameA_update /
## MiniGameA_draw / MiniGame_end + Target_init / TargetA_*.
##
## Ver 1: Moby gulls (spr 228/229, PI_MOB_PUR) fly across the pinned view at
## Y_08/Y_09 (GROUND_Y-16/-32); SWORD hits score. Ver 2: Bagin (spr 90/91,
## PI_MOB_ORG) lob straight up from columns around the stand under gravity;
## the sword BEAM scores. ~30/32 targets per course; a hit explodes the
## target (explosion_DURATION1 37, spr_Explosion1A/1B) + points++; a miss
## despawns silently off-view. Score = "NN" at viewYT + POINTS_Y_OFF 128.
## The prize is NPC_B's: at ST_SUB1_NPC1 it reads points / POINTS_MAX
## (NPC_B_update.gml:193-224); this object then waits for the host's box to
## close (gui_state NONE, :199-202) before END1 frees the view and the PC.
##
## Courses: data/minigame_courses.json (extract_minigame_courses.py) — the
## 13 authored ver-1 layouts consumed via the `_Target_Game_Order` peel
## (SaveGame.target_game_next_case; ids outside 2..13 = the default course
## "1"); case 14 = GM's dev random generator + dumper, excluded by design.
##
## Input: at the stand the PC runs under g.pc_lock = 16777215 ^ pc_allow
## (MiniGameA_update.gml:32) -- Player.pc_lock_bits, the same lock: ver 1
## allows only 16|32 (stand/crouch stab; no walk, jump, thrust, spell, menu
## or projectile), ver 2 318 (2|4|8|16|32|256).
## Recorded dialects: audio_is_playing(SND) is modelled as "the
## sound's own length has not elapsed" (no is-playing query); explosion art
## = the shared Explosion1A/1B pair (state_EXPLODE).

enum Sub { PRE1, PRE2, PRE3, PRE4, PLY1, PLY2, PST1, PST2, PST3, NPC1, END1 }

const SND_GAME_START := "_Encounter_Enter"   # MiniGameA_init.gml:7
const SND_GAME_DONE := "_Encounter_Leave"    # MiniGameA_init.gml:8
const MUS_GAME_THEME := "_Minigame01"        # MiniGameA_init.gml:9
const ROOM_SPEED := 60
const GM_DEPTH := -264            # MiniGameA_init.gml:4-6 GO_depth_init(-264)
const POINTS_Y_OFF := 128         # MiniGameA_init.gml:30
const GO_WW_ := 8                 # data_go_prop1(268, .., 531) spr_Placement_16x16
                                  # (GameObjectData_Create.gml:491; origin 8,8)

## init_vars_MiniGame.gml DELAY/HSPD tables live in the course data; the
## FSM constants here:
const DUR_DELAY_FIRST := 64       # init_vars_MiniGame.gml:28
const PC_ALLOW := {1: 48, 2: 318} # MiniGameA_init.gml:34 / :2676

static var courses := {}          # data/minigame_courses.json


class Target extends Node2D:
	## obj 216 MiniGame_Target_A (Target_init + TargetA_init2/update/udp)
	enum Bvr { STRT = 1, VULN = 2, FAIL = 3, EXPLODE = 4 }
	var host: MiniGameA = null
	var ver := 1
	var num := 0                  # TARGET_NUM (idx+1)
	var behavior: int = Bvr.STRT
	var target_hit := false
	var x16 := 0                  # 4.4 fixed position accumulators
	var y16 := 0
	var hspd := 0                 # signed-byte velocity (1/16 px per frame)
	var vspd := 0
	var explode_t := 0            # explosion_DURATION1 = 37 (init_vars_go_2a)
	var frames := 0
	var _boom: Node2D = null      # the explosion, with its own palette
	static var _tex := {}

	static func _load_tex() -> void:
		if _tex.is_empty():
			_tex["m1"] = load("res://assets/enemies/spr_Moby1_0.png")
			_tex["m2"] = load("res://assets/enemies/spr_Moby2_0.png")
			_tex["b1"] = load("res://assets/enemies/spr_Bagin_1a_0.png")
			_tex["b2"] = load("res://assets/enemies/spr_Bagin_1b_0.png")
			_tex["e1"] = load("res://assets/enemies/spr_Explosion1A_0.png")
			_tex["e2"] = load("res://assets/enemies/spr_Explosion1B_0.png")

	func xl() -> int: return x16 >> 4
	func yt() -> int: return y16 >> 4
	## GameObjectData_Create.gml:499-500 HBa = body row 1 (init_body_hb_data.gml)
	func box() -> Rect2:
		var r := CombatData.body_hb(1)
		return Rect2(xl() + int(r[0]), yt() + int(r[1]), int(r[2]), int(r[3]))

	static func _sb(v: int) -> int:
		return v - 256 if v >= 128 else v

	## ocsH1 (GO_update_ocs.gml:19-32): his left, middle or right is inside the view,
	## which stands with its middle on stand_x
	func on_view() -> bool:
		return absi(xl() + 8 - host.stand_x) < (GmView.w >> 1) + 8

	func tick(player: Player) -> void:
		frames += 1
		if behavior == Bvr.EXPLODE:
			_explode_step()
			return
		# updateX/updateY (4.4 signed-byte motion; ver-2 gravity vspd_grav 1)
		x16 += _sb(hspd)
		y16 += _sb(vspd)
		if ver == 2:
			vspd = (vspd + 1) & 255           # TargetA_init2: vspd_grav = 1
		position = Vector2(xl(), yt())
		match behavior:
			Bvr.STRT:
				if on_view():                  # TargetA_update: armed on-camera
					behavior = Bvr.VULN
			Bvr.VULN:
				# ver 1 fails leaving the view; ver 2 falling 24 px below the lowest view
				if (ver == 1 and not on_view()) \
						or (ver == 2 and yt() + 8 >= GmView.cam_yb_max() + 24):
					behavior = Bvr.FAIL
					queue_free()
					return
				var hit := false
				if ver == 1 and player != null:
					var sw := player.sword_hitbox()
					hit = sw.size.x > 0 and sw.intersects(box())
				elif ver == 2:
					# the sword BEAM (GOB_body_collide_pc_proj lane)
					for b in host.mn.get_children():
						if b is PlayerBeam and not b._spent \
								and (b as PlayerBeam).body_rect().intersects(box()):
							b._spend()
							hit = true
							break
				if hit and not target_hit:
					target_hit = true
					host.points += 1           # source_inst.points++ (update:32)
					GameAudio.play("_StrikeEnemy", self)
					behavior = Bvr.EXPLODE
					explode_t = 37             # explosion_DURATION1
		queue_redraw()

	## state_EXPLODE_step.gml:56-75, from the step after the hit: he himself flashes for
	## the first 13 steps (update_EF11 has counted the stun down by one), then only the
	## explosion is left.
	func _explode_step() -> void:
		explode_t -= 1
		if explode_t <= 0:
			queue_free()
			return
		Palette.flash(self, Palette.flash_phase(explode_t - 1) if body_shown() else -1)
		if _boom == null:
			_boom = Node2D.new()
			_boom.material = Palette.mob_material("ORG", GameObj.dungeon_scene)
			_boom.draw.connect(_draw_boom)
			add_child(_boom)
		_boom.queue_redraw()
		queue_redraw()

	func body_shown() -> bool:
		return behavior != Bvr.EXPLODE or explode_t >= 24

	## :66-75 [picture, explosion_yscale]; sign_(0) is -1
	func boom_look() -> Array:
		return ["e2" if explode_t >= 8 and explode_t <= 23 else "e1",
			1 if GameObj.gcounter1 & 4 else -1]

	## GOB_draw_death_explosions.gml: the picture is one half, drawn twice
	func _draw_boom() -> void:
		_load_tex()
		var look := boom_look()
		var e: Texture2D = _tex[look[0]]
		if e == null:
			return
		for xs in [1, -1]:
			_boom.draw_set_transform(Vector2(8, 8), 0.0, Vector2(xs, look[1]))
			_boom.draw_texture(e, Vector2(-8, -8))

	func _draw() -> void:
		_load_tex()
		if not body_shown():
			return
		# GOB_udp_1(8): frame from the global-cadence bit-3 pulse
		var f := (GameObj.gcounter1 & 8) == 0
		var t: Texture2D = (_tex["m1"] if f else _tex["m2"]) if ver == 1 \
			else (_tex["b1"] if f else _tex["b2"])
		if t == null:
			return
		var flip_x := hspd >= 128              # face the flight direction
		# TargetA_udp.gml:16-17: ver 2 stands on its head on the way down
		var flip_y := ver == 2 and (vspd & 128) == 0
		draw_set_transform(Vector2(16 if flip_x else 0, 16 if flip_y else 0),
			0.0, Vector2(-1 if flip_x else 1, -1 if flip_y else 1))
		draw_texture(t, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


var mn: Node = null
var player: Player = null
var ver := 1
var debug_case := 0               # g.TargetGame_case override (0 = peel)
var sub_state: int = Sub.PRE1
var timer := 0                    # MiniGameA's own `timer` (a Challenge: the GO
                                  # pump never decrements it, each state does)
var _snd_left := 0                # frames until the SND_GAME_* sound ends
var tmr_next := 0
var seq_idx := -1
var points := 0
var points_max := 0               # POINTS_MAX (MiniGameA_init.gml:2458 / :2679)
var points_can_draw := false
var stand_x := 0                  # PC_START_GAME_X = x (MiniGameA_init.gml:12)
var ground_y := 0                 # GROUND_Y (MiniGameA_init.gml:14-15)
var course: Array = []            # resolved rows [dir, y/col, hspd, vspd, delay]
var course_case := 0
var done := false                 # END1 reached (probe surface; queue_free'd)
var _targets: Array = []


static func load_courses() -> void:
	if courses.is_empty():
		courses = SceneLoader.load_json("res://data/minigame_courses.json")


## The --minigame debug lane: the game built at the PC (no host NPC).
func setup(main_node: Node, game_ver: int, case_override := 0) -> void:
	var pl: Player = main_node.player
	var gx := (pl.xl + (Player.WW >> 1) - GO_WW_) if pl != null else 120
	var gy := pl.yt if pl != null else 0
	setup_at(main_node, game_ver, gx, gy, case_override)


## GameObject_create(go_xl, go_yt, 268, game_ver) (NPC_B_update.gml:85): the
## instance x = go_xl + 8 (spr_Placement_16x16 origin, GameObject_create.gml
## :44-46), and MiniGameA_init runs as init2 (GameObjectData_Create.gml:492,
## script 1191) on that x.
func setup_at(main_node: Node, game_ver: int, go_xl: int, _go_yt: int, case_override := 0) -> void:
	mn = main_node
	player = mn.player
	ver = game_ver
	debug_case = case_override
	load_courses()
	z_index = _gm_depth_z()
	stand_x = go_xl + GO_WW_                      # PC_START_GAME_X = x (:12)
	# :14-15 GROUND_Y = (((viewYC >> 8) + 1) << 8) - 24, then the upward
	# get_ground_y from there (-1 = search up, default = the start row)
	var gy0 := (((GmView.yc() >> 8) + 1) << 8) - 24
	ground_y = get_ground_y(stand_x, gy0, -1, gy0)
	_build_course()
	points_max = course.size()                    # :2457-2458 / :2677-2679


## The GM -264 draw depth through the scene's tile ladder (RenderLayers path,
## PORT_CONTRACT §5): in front of every sprite and of the FG layers deeper
## than -264.
func _gm_depth_z() -> int:
	var cur: Node = mn.get("current") if mn != null else null
	var deeper := SpikeTrapD.z_for_gm_depth(cur, GM_DEPTH, RenderLayers.FLYER_FLOOR) \
		if cur != null else RenderLayers.FLYER_FLOOR
	return RenderLayers.z_for_gm_depth(GM_DEPTH, deeper)


## get_ground_y.gml over the PC's solid grid (the room's dg_solid): step one
## row at a time in `dir`; the first in/out-of-solid transition that lands on
## a solid top returns that row's y; GML truthiness (> 0.5) makes dir -1 the
## "upward to the top of the solid run" search.
func get_ground_y(px: int, py: int, dir: int, dflt: int) -> int:
	var sol: PackedInt32Array = player.solid if player != null else PackedInt32Array()
	var sw: int = player.solid_w if player != null else 0
	var rows: int = (sol.size() / sw) if sw > 0 else 0
	var d := clampi(dflt >> 3, 0, maxi(0, rows - 1)) << 3
	if rows == 0:
		return d
	var clm := clampi(px >> 3, 0, maxi(0, sw - 1))
	var row := clampi(py >> 3, 0, maxi(0, rows - 1))
	var sdir := 1 if dir > 0 else -1               # sign_ (0 -> -1)
	var dir_true := sdir > 0                       # GML truthiness of _SEARCH_DIR
	var in_solid := (sol[row * sw + clm] & 255) != 0
	var i := 0
	while i < rows:
		row += sdir
		if row < 0 or row >= rows:
			return d
		var v := (sol[row * sw + clm] & 255) & 1
		if (v != 0 and not in_solid) or (v == 0 and in_solid):
			if (dir_true and not in_solid) or (not dir_true and in_solid):
				return (row + (0 if dir_true else 1)) << 3
			in_solid = v != 0
			i = 0
			continue
		i += 1
	return d


## init:44-59 course selection: the dev override else the order-string peel;
## ids outside the authored 2..13 land on the default course ("1").
func _build_course() -> void:
	if ver == 2:
		course = _resolve_delays(courses.get("ver2", []))
		course_case = 0
		return
	course_case = debug_case if debug_case != 0 else SaveGame.target_game_next_case()
	var v1: Dictionary = courses.get("ver1", {})
	course = _resolve_delays(v1.get(str(course_case), v1.get("1", [])))


## The course grid is built at init (MiniGameA_init.gml), so each
## choose(DELAY_a, DELAY_b, ...) cell (:69 etc.) is drawn ONCE there, on GM's
## engine stream (GmEngineRng), into a copy -- the shared JSON stays intact.
static func _resolve_delays(rows: Array) -> Array:
	var out: Array = []
	for r in rows:
		var row: Array = (r as Array).duplicate()
		if row.size() > 4 and row[4] is Array:
			row[4] = int(GmEngineRng.choose(row[4]))
		out.append(row)
	return out


## Course row -> a live target (MiniGameA_update.gml:77-131).
func _spawn_target(row: Array) -> void:
	var t := Target.new()
	t.host = self
	t.ver = ver
	t.num = seq_idx + 1
	var dir := 1 if int(row[0]) > 0 else -1
	if ver == 1:
		# XL = viewXC + (viewW_+8)*(-dir) - 8 + dir (:81-84); viewW_ = half the view
		t.x16 = (stand_x + ((GmView.w >> 1) + 8) * -dir - 8 + dir) << 4
		var yslot := str(row[1])                     # Y08/Y09 = GROUND_Y-16/-32
		t.y16 = (ground_y - (16 if yslot == "Y08" else 32)) << 4
		t.hspd = (int(row[2]) * dir) & 255
		t.vspd = int(row[3]) & 255
		t.material = Palette.mob_material("PUR", GameObj.dungeon_scene)
	else:
		# XL = x ± (col+5)<<3 - 8, YT = 216 (:106-111; GM's absolute 216 =
		# the ground row of the 240-tall action view)
		t.x16 = (stand_x + ((int(row[1]) + 5) << 3) * dir - 8) << 4
		t.y16 = ground_y << 4
		t.hspd = (int(row[2]) * -dir) & 255
		t.vspd = int(row[3]) & 255
		t.material = Palette.mob_material("ORG", GameObj.dungeon_scene)
	t.position = Vector2(t.xl(), t.yt())
	_targets.append(t)
	add_child(t)


func _delay_of(row: Array) -> int:
	return int(row[4])                               # resolved at init (_resolve_delays)


## round(audio_sound_length(SND) * room_speed) (MiniGameA_update.gml:49, :163).
static func sound_frames(theme: String) -> int:
	var st := GameAudio.resolve_stream(theme)
	if st == null:
		return 0
	return int(round(st.get_length() * ROOM_SPEED))


## MiniGameA_update.gml, one call per pump step (the `with (Challenge)` walk,
## update_GameObjectMgr.gml:72-78 — after every GOB, so the host NPC_B has
## already read this step's sub_state).
func tick(_pl: Player) -> void:
	if mn == null or player == null:
		return
	for t in _targets.duplicate():
		if not is_instance_valid(t):
			_targets.erase(t)
		else:
			t.tick(player)
	match sub_state:
		Sub.PRE1:                                     # :3-21
			points = 0
			var was_cucco := (Player.spells_active & 8) != 0
			if was_cucco:
				# pc_is_fairy() || pc_is_cucco(): both read spells_active & 8
				# (pc_is_fairy.gml / pc_is_cucco.gml) -> one test
				Player.spells_active &= ~8              # :7
				player.spell_flash_timer = 32          # SpellFlash_DURATION1 (p_init:667)
			if player.ogr == 0:
				# set_xy(x, yb - (16 >> pc_is_cucco())) (:16): the spell is gone, so the
				# centre goes 8 up; his next step makes him 32 high around it, and the
				# feet are where they were
				if was_cucco:
					player.yt -= 8
					player.position = Vector2(player.xl, player.yt)
				player.pc_lock = true                  # g.pc_lock = 16777215 (:18)
				sub_state = Sub.PRE2
		Sub.PRE2:                                     # :22-38
			player.pc_lock = true
			player.walk_to_active = true                  # :24-26, he walks in his own step
			player.walk_to_x = stand_x
			player.walk_to_hspd_max = Player.HSPD_MAX1
			if player.xl + (Player.WW >> 1) == stand_x:
				player.walk_to_active = false
				player.hspd = 0
				player.attack_phase = 0
				# g.pc_lock = 16777215 ^ pc_allow (:32)
				player.pc_lock_bits = Player.PC_LOCK_ALL ^ int(PC_ALLOW.get(ver, 0))
				mn.cutscene_cam_x = float(stand_x)       # set_camera_xy + view_lock 3
				timer = 1
				sub_state = Sub.PRE3
		Sub.PRE3:                                     # :39-52
			if timer > 0:
				timer -= 1
				return
			GameAudio.play(SND_GAME_START, self)
			mn.stop_music()                           # audio_group_stop_all(1)
			_snd_left = sound_frames(SND_GAME_START)
			timer = _snd_left + 2
			sub_state = Sub.PRE4
		Sub.PRE4:                                     # :53-66
			if timer > 0:
				timer -= 1
			if _snd_left > 0:
				_snd_left -= 1
			if timer > 0 and _snd_left > 0:
				return
			timer = 0
			mn._play_music(MUS_GAME_THEME)            # MUS_GAME_PLAY loop
			tmr_next = DUR_DELAY_FIRST
			sub_state = Sub.PLY1
		Sub.PLY1:                                     # :67-137
			points_can_draw = true
			if tmr_next > 0:
				tmr_next -= 1
				return
			seq_idx += 1
			if seq_idx < course.size():
				_spawn_target(course[seq_idx])
				tmr_next = _delay_of(course[seq_idx])
			else:
				sub_state = Sub.PLY2
		Sub.PLY2:                                     # :138-152
			points_can_draw = true
			for t in _targets:
				if is_instance_valid(t) and not t.target_hit \
						and t.behavior in [Target.Bvr.STRT, Target.Bvr.VULN]:
					return
			timer = 8
			sub_state = Sub.PST1
		Sub.PST1:                                     # :153-166
			points_can_draw = true
			if timer > 0:
				timer -= 1
				return
			GameAudio.play(SND_GAME_DONE, self)
			GameAudio.play("_StrikeEnemy", self)
			mn.stop_music()                           # audio_group_stop_all(1)
			_snd_left = sound_frames(SND_GAME_DONE)
			timer = _snd_left + 2
			sub_state = Sub.PST2
		Sub.PST2:                                     # :167-180
			points_can_draw = true
			if timer > 0:
				timer -= 1
			if _snd_left > 0:
				_snd_left -= 1
			if timer > 0 and _snd_left > 0:
				return
			timer = 16
			sub_state = Sub.PST3
		Sub.PST3:                                     # :181-191
			points_can_draw = true
			if timer > 0:
				timer -= 1
				return
			resume_room_music(mn)                     # can_play_mus_rm_body = 1
			timer = 4
			sub_state = Sub.NPC1
		Sub.NPC1:                                     # :192-203
			points_can_draw = true
			if timer > 0:
				timer -= 1
				return
			if not DialogueBox.is_open:               # g.gui_state == NONE
				sub_state = Sub.END1
		Sub.END1:                                     # :204-218
			for t in _targets:
				if is_instance_valid(t):
					t.queue_free()
			_targets.clear()
			mn.cutscene_cam_x = -1.0                  # view_lock &= ~3 | view_lock_rm
			player.pc_lock = false
			done = true
			queue_free()
	queue_redraw()


## Audio.can_play_mus_rm_body = 1: the room's own theme comes back (GM's
## audio step restarts the body once the flag allows it). Public for the
## NPC_B climb game (NPC_B_update.gml:259, NPC_B_end.gml:4).
static func resume_room_music(main_node: Node) -> void:
	if main_node == null or not main_node.has_method("_room_theme"):
		return
	var sc = main_node.get("scenes")
	var ix = main_node.get("idx")
	if sc is Array and ix is int and ix >= 0 and ix < (sc as Array).size():
		main_node._play_music(main_node._room_theme())


func _draw() -> void:
	if not points_can_draw:
		return
	# MiniGameA_draw.gml:1-12: "NN" centred on x at viewYT + POINTS_Y_OFF
	var txt := "%02d" % points
	UIFont.draw(self, stand_x - ((txt.length() << 3) >> 1) - int(position.x),
		GmView.yt + POINTS_Y_OFF - int(position.y), txt)
