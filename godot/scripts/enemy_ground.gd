class_name EnemyGround
extends GameObj
## Faithful ground-mover AIs, ported line-for-line from the decompiled GML:
##  MEGMAT (Megmat_update): perpetual hopper -- every landing re-aims at the
##    player and springs again (vspd 251/252 literal-px, updateY2(48,48)).
##  LOWDER (Lowder_update): crawler; doubles speed when facing the player;
##    v1 turns back at ledges, v2 crawls down them when the player is below;
##    re-aims at the player every 160f when level with it; turns at walls and
##    the camera edge.
##  WOSU (Wosu_update): loping runner -- tiny bounce (vspd=240) off every
##    ground touch, 1 px/f run, wall-turn; v2 leaves a flame on death.
##  WHEEP (Wheep_update): stationary hover-bob (get_hover_y_adj(3)).

enum Kind { MEGMAT, LOWDER, WOSU, WHEEP, STALLAKK }

const MEGMAT_HSPD := 8          # Megmat_update.gml:20, whatever enemies.json says
# Stallakk_init1 constants
const STK_STILL_DUR := 128      # $80
const STK_STILL_DUR2 := 96      # $80-($80>>2)
const STK_MOVE_DUR := 192       # $C0
const STK_ATK_DIST := 96        # $60
const STK_ATK_DELAY := 8        # $08

const VSPD_GRAV := 2


var kind: int = Kind.MEGMAT
var ver := 1
var ww := 16
var hh := 16
var facing := -1
var counter := 0
var timer := 0          # GM go_mgr auto-decrements before scr_step
var dead := false
var walk_hspd := 8
var _y2_grav := 0       # updateY2 fractional-gravity accumulator
var _faced_once := false
var dir_overridden := false   # data-spawn "_Direction" applied (Wosu_init2:16-21)

var _tex_a: Texture2D
var _tex_b: Texture2D
# Stallakk (Stallakk_update FSM): 1 IDLE1(stand) / 2 IDLE2(pace) /
# 3 ATTACK0(delay) / 4 ATTACK(charge + arm blade)
var sub_state := 1
var _tex_top_b: Texture2D       # spr_Stallakk_Top_1b (attack pose)
var _tex_btm_b: Texture2D       # spr_Stallakk_Bottom_1b (legs open)


static func make(k: int, e: Dictionary, version: int) -> EnemyGround:
	var g := EnemyGround.new()
	_apply_def(g, EnemyDef.from_json(e), k, version)
	return g


## Build a ground-mover from a typed EnemyDef (step 5b). The def carries the
## common config (enemies.json via EnemyDef.from_json); kind + version stay
## runtime params. Body size selects the 16/32 CS sensor row.
static func _apply_def(g: EnemyGround, d: EnemyDef, k: int, version: int) -> void:
	g.kind = k
	g.ver = version
	g.hh = d.body_size
	g.set_cs_row(25 if k == Kind.STALLAKK else (30 if k == Kind.WOSU else 4))
	g.oneway_uses_vsub = not (k in [Kind.LOWDER, Kind.MEGMAT])
	g.walk_hspd = d.walk_speed
	g.set_vitals(d.hp, d.xp)
	if d.palette != "":
		g.apply_mob_palette(d.palette)
	if d.sprite_a != "":
		g._tex_a = load("res://assets/enemies/%s_0.png" % d.sprite_a)
	if d.sprite_b != "":
		g._tex_b = load("res://assets/enemies/%s_0.png" % d.sprite_b)
	g.ogr = 0
	g.death_body_size = Vector2i(g.ww, g.hh)
	if k == Kind.STALLAKK:
		# Stallakk_init1: Top 1a/1b + Bottom 1a/1b layer pairs, IDLE1 primed
		g._tex_a = load("res://assets/enemies/spr_Stallakk_Top_1a_0.png")
		g._tex_top_b = load("res://assets/enemies/spr_Stallakk_Top_1b_0.png")
		g._tex_b = load("res://assets/enemies/spr_Stallakk_Bottom_1a_0.png")
		g._tex_btm_b = load("res://assets/enemies/spr_Stallakk_Bottom_1b_0.png")
		g.timer = STK_STILL_DUR
		g._hp_seen = g.cur_hp


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


## updateY2: vspd is a LITERAL signed-byte px/frame here (not 4.4); gravity
## accumulates grav_add/256 px/f^2, terminal `term`.
func step_y2(grav_add: int, term: int) -> void:
	yt += vspd - ((vspd & 128) << 1)
	_y2_grav += grav_add
	if _y2_grav > 255:
		vspd = (vspd + 1) & 255
	_y2_grav &= 255
	if vspd < 128 and vspd >= term:
		_y2_grav = 0


## Wosu_update ver 2: leaves a stationary flame where it dies.
## A shot of Link's kills it after its step here, the sword inside it. Thunder kills
## outside Wosu_update, which then never leaves the flame.
func die_start() -> void:
	var alive := dstate == DState.NORMAL
	super.die_start()
	if alive and not _in_step and not _by_thunder:
		_leave_flame()


var _in_step := false
var _by_thunder := false


func apply_thunder() -> void:
	_by_thunder = true
	super()
	_by_thunder = false


## Wosu_update.gml, its last lines.
func _leave_flame() -> void:
	if kind != Kind.WOSU or ver != 2 or dstate != DState.EXPLODE or added != null and added.leaves_fire():
		return
	var m := get_parent()
	if m != null and m.has_method("spawn_enemy_shot"):
		var pr = m.spawn_enemy_shot("flame1", xl + (ww >> 1) - 4, yt, facing, self)
		if pr != null:
			pr.hspd = 0


func tick(player: Player) -> void:
	if not go_begin():
		return
	if kind == Kind.MEGMAT and not own.has("speed"):
		walk_hspd = MEGMAT_HSPD
	if not _faced_once and player != null:
		_faced_once = true
		if kind == Kind.WOSU:
			# Spawner-seeded Wosu arrive with facing + hspd already set
			# (enemy_spawn_1's side pick + Spawner_Wosu_update.gml:20-27's
			# 12/20 roll). Only an unseeded one gets the Wosu_init2 defaults: face
			# the door Link came in by (a "_Direction" override survives) at HSPD1 16.
			if hspd == 0:
				if not dir_overridden:
					facing = _dir_to_door(player)
				hspd = (walk_hspd * facing) & 255
		else:
			facing = first_dir(player)
			if hspd == 0 and kind != Kind.WHEEP:
				hspd = (_pace() * facing) & 255   # GameObject_create.gml:47-48
			if kind == Kind.STALLAKK:
				_hp_seen = max_hp             # an adventure's health is known only now, and is no hit
	if player != null:
		match kind:
			Kind.MEGMAT:
				_tick_megmat(player)
			Kind.LOWDER:
				_tick_lowder(player)
			Kind.WOSU:
				_tick_wosu(player)
			Kind.WHEEP:
				_tick_wheep(player)
			Kind.STALLAKK:
				_tick_stallakk(player)
	position = Vector2(xl, yt)
	queue_redraw()


## Wosu_init2.gml:6-8: sign_(x < _PC_X), _PC_X = the middle of Link on the raw
## "_Spawn_x" of f.reen, the exit he came in by, wherever he is by now.
func _dir_to_door(player: Player) -> int:
	var m := get_parent()
	if m == null or not m.has_method("_exit_clm") or (m._exit_enter as Dictionary).is_empty():
		return _dir_to_pc(player)             # no room around it (probes)
	return 1 if xl + (ww >> 1) < (m._exit_clm(m._exit_enter, "spawn_x", -1) << 3) + 8 else -1


## The speed it walks with: 8 in the original (Megmat_update.gml:20, Lowder_update.gml:41, Stallakk_init1.gml:14).
## Stallakk's number is that of his charge, 12 (Stallakk_init1.gml:19). Lowder doubles his towards Link: as a signed
## byte 2 * 64 would be a step back.
func _pace() -> int:
	match kind:
		Kind.STALLAKK:
			return walk_hspd * 2 / 3
		Kind.LOWDER:
			return mini(walk_hspd, 63)
	return walk_hspd


func _dir_to_pc(player: Player) -> int:       # dir_to_pc.gml
	return 1 if xl < player.xl else -1


## Megmat_update.gml: ceiling stop, wall turn, walk, land -> re-aim + spring.
func _tick_megmat(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)
		return
	if cs & 8:
		vspd = 0
		yt += 1
	if cs & 3:
		facing = -facing
		hspd = (256 - hspd) & 255
	step_x_44()
	if cs & 4:
		facing = _dir_to_pc(player)
		hspd = (_pace() * facing) & 255
		vspd = 251 + (GmRandom.value(update_idx) & 1)   # :21 rand() & 1
	step_y2(48, 48)
	go_cs()
	if not gob_2(player):
		collide_pc(player)


## Lowder_update.gml: double speed toward the PC, ledge rules by version, edge turns,
## a new aim every 160 frames when the PC is level or below.
func _tick_lowder(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)
		return
	collide_pc(player)                        # :6, last frame's touch
	var cs_prev := cs
	go_cs()
	gob_2(player)
	var hspd_save := hspd
	if facing == _dir_to_pc(player):
		hspd = (hspd << 1) & 255
	step_x_44()
	hspd = hspd_save
	var c1a := (player.yt + 16) >= yt
	var c1b := (player.yt - 8) >= yt and ver == 2
	var c2a := (cs_prev & 4) != 0 and (cs & 4) == 0     # just walked off a ledge
	var c2b := (cs_prev & 4) == 0 and (cs & 4) == 0     # airborne
	var c3a := xl < GmView.cam_xl_min() or xl + ww > GmView.cam_xr_max()
	if cs & 4:
		go_land()
	elif c2b or (c2a and c1b):
		step_y2(32, 3)                                   # slow crawl-down
	if (cs & 3) or (c2a and not c1b) or c3a:
		facing = -facing
		hspd = (256 - hspd) & 255
		step_x_44()
		step_x_44()
	elif c1a and timer == 0 and cs & 4:
		facing = _dir_to_pc(player)
		hspd = (_pace() * facing) & 255
		timer = 160


## Wosu_update.gml: bounce off every ground touch, run, wall turn.
func _tick_wosu(player: Player) -> void:
	go_cs()
	_in_step = true
	gob_2(player)
	_in_step = false
	collide_pc(player)
	if cs & 4:
		solid_clip_correction(1 if vspd != 0 and vspd < 128 else 0)
		vspd = 240                       # -1 px/f lope bounce
		counter = counter ^ 1
	go_vspd_update1()
	go_update_y(VSPD_GRAV)
	if cs & 3:
		facing = -facing
		hspd = (256 - hspd) & 255
	step_x_44()
	_leave_flame()


## Wheep_update.gml: it only hovers.
func _tick_wheep(player: Player) -> void:
	collide_pc(player)                        # last frame's touch
	gob_2(player)
	if (GameObj.gcounter1 & 7) == 0:          # get_hover_y_adj(3)
		yt += 1 if (GameObj.gcounter1 & 32) else -1


## Stallakk_update.gml: a floor pacer. Hit, or facing the PC within 96 px at its height,
## it waits 8 frames, turns to him and charges with the arm blade out.
func _tick_stallakk(player: Player) -> void:
	vitals_tick()
	if sub_state == 4 and not player.dead_flag:       # GOB_sword_collision_1a, 13 x 2
		var cx := xl + (ww >> 1)
		if Rect2(cx + 6 * facing - 6, yt + 9, 13, 2).intersects(player.body_box()):
			player.take_damage_from(cx, false, attack_level, -1, self)
	gob_2a(player)
	collide_pc(player)
	go_cs()
	if cs & 4:
		gob_1(true)
		go_cs()
	if not (cs & 3):
		step_x_44()
	if cs & 4:
		go_land()
	go_update_y(VSPD_GRAV)
	if dstate != DState.NORMAL:
		return
	var struck := cur_hp < _hp_seen                   # cs & 96
	_hp_seen = cur_hp
	if sub_state <= 2 and (struck or (facing == _dir_to_pc(player) \
			and absi(xl - player.xl) <= STK_ATK_DIST \
			and yt < player.yt - 4 + player.hh() + 8 and yt + hh >= player.yt - 4)):
		timer = STK_ATK_DELAY
		sub_state = 3
	match sub_state:
		1:                             # IDLE1: stand; flip at timer 8
			hspd = 0
			if timer == 8:
				facing = -facing
			if timer == 0 and cs & 4:
				timer = STK_MOVE_DUR
				sub_state = 2
		2:                             # IDLE2: pace
			hspd = (_pace() * facing) & 255
			if timer == 0 and cs & 4:
				timer = STK_STILL_DUR if GmEngineRng.irandom(1) else STK_STILL_DUR2   # :84
				sub_state = 1
		3:                             # ATTACK0: 8f wind-up, then face the PC
			if timer == 0:
				facing = _dir_to_pc(player)
				if cs & 4:
					sub_state = 4
		4:                             # ATTACK: charge, re-face every 64f
			if (GameObj.gcounter1 & 63) == 0:   # :112
				facing = _dir_to_pc(player)
			hspd = (walk_hspd * facing) & 255


var _hp_seen := 0


# What the udp scripts set
var udp_flip := false
var udp_tex: Texture2D
var udp_legs: Texture2D         # Stallakk: Btm_sprite


func udp() -> void:
	udp_flip = facing < 0                                   # GO_udp_1.gml
	match kind:
		Kind.LOWDER:                                        # GOB_udp_1(8); dl_sprites = [2, 1]
			udp_tex = _tex_a if GameObj.gcounter1 & 8 else _tex_b
		Kind.MEGMAT:                                        # Megmat_udp.gml
			udp_tex = _tex_b if (vspd - 2) & 128 else _tex_a
		Kind.WOSU:                                          # Wosu_udp.gml
			udp_tex = _tex_b if counter & 1 else _tex_a
		Kind.WHEEP:                                         # Wheep_udp.gml: after xScale took it
			udp_tex = _tex_a
			facing = 1 if GameObj.gcounter1 & 8 else -1
		Kind.STALLAKK:                                      # Stallakk_udp.gml
			udp_tex = _tex_top_b if sub_state == 4 else _tex_a
			if udp_legs == null or sub_state == 1:
				udp_legs = _tex_b
			if sub_state != 1:
				if GameObj.gcounter1 & (8 if sub_state == 4 else 16):
					udp_legs = _tex_b
				elif hspd != 0:
					udp_legs = _tex_btm_b


func _draw() -> void:
	if not udp_shown():
		return
	if _tex_a == null:
		draw_rect(Rect2(0, 0, ww, hh), Color(1, 0.3, 0.3, 0.8))
		return
	# GM draw: anchor-centred + sprite origin, mirrored about the anchor when
	# facing LEFT (GM xScale = facing_dir; unflipped art faces right).
	if kind == Kind.STALLAKK:
		draw_gm(udp_legs, udp_flip)
	draw_gm(udp_tex if udp_tex != null else _tex_a, udp_flip)
