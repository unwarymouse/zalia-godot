class_name EnemyWalker
extends GameObj
## The floor walkers, each on its GM update script: Octorok / Aneru (Octorok_update),
## Grunt (Grunt_update), Goriya / Daira / Moblin (their own attack, then
## Enemy_update_1), Geru (Geru_update) and Iron Knuckle (IronKnuckle_update).

enum Kind { OCTOROK, GERU, MOBLIN, GRUNT }

const VSPD_INC := 2         # VSPD_GRAV of them all

# Iron Knuckle (IronKnuckle_init2 + _update): GM behavior enum + timings. The
# BVR numbering is GM-EXACT (DRWH 1 / ATKH 2 / DRWL 3 / ATKL 4) so the arm
# bit-math (`behavior > ATKH`, `behavior & 1`) ports directly.
const BVR_IDLE := 0
const BVR_DRWH := 1     # draw high
const BVR_ATKH := 2     # stab high
const BVR_DRWL := 3     # draw low
const BVR_ATKL := 4     # stab low
const HSPD_PACE := 8
const HSPD_CHASE := 16
const DUR_ATK_DRAW := 24    # windup (was wrongly 16)
const DUR_ATK_STAB := 16    # blade live
const CUE_ATK_PHASE2 := 12
const CUE_ATK_PHASE3 := 2
const DUR_PACE := 80        # sentry leg duration
# dg_Arm_XOFF (IronKnuckle_init2:67-91): [col][row]. col = (high?0:1)+(facing<0?2:0);
# row = (draw?0:3) + draw/stab phase (0..2). The stab rows EXTEND the arm forward.
const IRKN_ARM_XOFF := [
	[-4, -9, -5, 9, 16, 8],       # facing right, HIGH
	[-3, -7, -4, 9, 16, 8],       # facing right, LOW
	[6, 10, 5, -7, -15, -8],      # facing left, HIGH
	[5, 8, 4, -7, -15, -8],       # facing left, LOW
]

var kind: int = Kind.OCTOROK
var ver := 1
var ww := 16
var hh := 16
var facing := -1
var counter := 0
var dead := false
var hops := false           # Octorok abilities&8: hop every 128 frames
var shield_idx := 0         # 0 none / 1 low guard / 2 high guard (ShieldHB)
var aneru_fireball := false # Aneru v3: Fireball1 instead of Rock2 (Aneru_init2:34)
# Fencer duel FSM (Moblin_update + Enemy_update_1 / Geru_update):
# Moblin behavior: 1 DRWL / 2 ATKL / 3 DRWH / 4 ATKH
# Geru v1 behavior: 1-3 = HIGH pass (stab at 2), 4-6 = LOW pass (stab at 5,
# SwordHB 8 px lower: GOB_update_sword_offsets.gml:34-37)
# Geru v2/v3 behavior: 1 draw / 2 stab (blue throws Mace1) / 3 recover
# Goriya behavior: 0 idle / 1 ATK1 low throw / 3 ATK2 high throw
# Daira behavior: 1 raise / 2 swing (one-frame hit) / 3 recover (ver 1 only)
# Iron Knuckle behavior: 0 idle / 1 DRWH / 2 ATKH / 3 DRWL / 4 ATKL
# Grunt behavior: 3 spear back / 4 poke
var duel_brain := false
var behavior := 0
var timer := 0               # the pump counts it down, stunned or not (go_begin)
var attack_dist := 96       # Moblin $60 v1 / $16 else; Geru $18 / $40 blue
var throw_kind := ""        # Goriya "boomerang" / Daira v2 "axe" (GOC1_create)
var melee_axe := false      # Daira: axe swing = big blade pulse, no shield
var attack_dist_px := 96    # Enemy_update_1 attack range (Goriya 96, Daira 30/55)
var thrower_brain := false  # Enemy_update_1 3-zone movement (Goriya/Daira)
var irkn_brain := false     # IronKnuckle_update sentry/duel brain
var attack_tokens := 0      # IrKn revenge flurry (granted as its hit-stun ends)
var _irkn_beam := false     # ver 3 (abilities&32): fires a sword beam, not a stab

var _tex_a: Texture2D
var _tex_b: Texture2D
var _irkn_arm: Array = []   # arm overlays: [HighDraw 189, HighStab 190, LowDraw 191, LowStab 192]
var _irkn_walk2: Texture2D  # high-guard walk pose (SPR_WALK2 188)
var _irkn_idle2: Texture2D  # high-guard idle pose (SPR_IDLE2 186)
var _legs: Array = []       # Grunt walking legs [legs1, legs2]
var _spear1: Texture2D      # Grunt/Moblin spear halves (spr_Spear_piece1/2)
var _spear2: Texture2D
var _mobl_draw_h: Texture2D # Moblin high poses (low pair lives in _tex_a/_tex_b)
var _mobl_stab_h: Texture2D
var _gori_atk: Array = []   # Goriya attack poses [B1 low, B2 high]
var _daira_arm: Texture2D   # Daira axe-swing arm overlay (Daira_udp, sprite 140)
var _daira_axe: Texture2D   # Daira behavior-3 overlay (Daira_udp:66, spr_Axe2 370)
var _geru_hi: Array = []    # Geru shield-up poses [2A open, 2B closed]
var _geru_arm: Texture2D    # spr_Geru_Arm1 (v2/v3 club arm)
var _geru_lance: Array = [] # v1 lance [1A head, 1B pole]
var _geru_mace: Texture2D   # spr_Mace1 (v2 behavior-3 held club)


## Goriya (boomerang) / Daira (axe) -- the Enemy_update_1 thrower family.
static func make_thrower(e: Dictionary, version: int, obj: String) -> EnemyWalker:
	var w := EnemyWalker.new()
	_apply_def(w, EnemyDef.from_json(e), Kind.GERU, version, false)
	w.thrower_brain = true
	if obj == "goriya":
		w.throw_kind = "boomerang"
		w.attack_dist_px = int(e.get("attack_dist", 96))
		# Goriya_init2: SPR_ATK1 = B1 (attack low), SPR_ATK2 = B2 (attack high)
		w._gori_atk = [load("res://assets/enemies/spr_Goriya_B1_0.png"),
			load("res://assets/enemies/spr_Goriya_B2_0.png")]
	else:                                  # daira
		w.melee_axe = true
		w.attack_dist_px = 55 if version == 2 else 30
		if version == 2:
			w.throw_kind = "axe"
		w._daira_arm = load("res://assets/enemies/spr_Daira_Arm_0.png")
		w._daira_axe = load("res://assets/enemies/spr_Axe2_0.png")
	return w


## Aneru (Aneru_update == Octorok_update, one line): the palace octorok. v1/v3
## are hop-turrets, v2 walks (abilities&2) -- exactly the Octorok kind. Rock spit
## via projectile 244 (v1/2) / 236 (v3), both the Rock2 family -> "rock2".
static func make_octorok(e: Dictionary, version: int) -> EnemyWalker:
	var w := EnemyWalker.new()
	_apply_def(w, EnemyDef.from_json(e), Kind.OCTOROK, version, true)  # abilities&8: hops
	w.aneru_fireball = version == 3       # Aneru v3 spits Fireball1 (Aneru_init2:34)
	return w


## Named-roster defs (Octorok/Geru/Moblin/Myu/IrKn/Grunt aren't dict-driven --
## their config comes from the GML init2s; values GML-derived, see each note).
static func _def_for(obj_name: String, version: int) -> EnemyDef:
	var d := EnemyDef.new()
	d.id = obj_name
	match obj_name:
		"Octorok01":
			# Octorok_init2: v3 = spr_Octorok2 art + PUR; v1/v2 base art, RED.
			d.body_size = 16
			d.walk_speed = 8
			d.hp = 4                       # hp_idx 4 / xp_idx 10
			d.xp = 10
			d.palette = "PUR" if version == 3 else "RED"
			var v := "2" if version == 3 else ""
			d.sprite_a = "spr_Octorok%s_Idle" % v
			d.sprite_b = "spr_Octorok%s_Mouth" % v
		"GeruA":
			# GObjData:2490-2492: v1 ORG 32/100, v2 RED 48/150, v3 BLU 56/200.
			# (GeruB is RockGeru, its own object -> enemy_rockgeru.gd.)
			d.body_size = 32
			d.walk_speed = 16
			d.hp = 56 if version == 3 else (48 if version == 2 else 32)
			d.xp = 200 if version == 3 else (150 if version == 2 else 100)
			d.palette = "BLU" if version == 3 else ("RED" if version == 2 else "ORG")
			d.sprite_a = "spr_Geru_1A"
			d.sprite_b = "spr_Geru_1B"
		"MoblA":
			# GObjData:2701-2703 (Moblin block): v1 ORG 4/10, v2 RED 12/20, v3 BLU 18/20
			d.body_size = 32
			d.walk_speed = 16
			d.hp = 18 if version == 3 else (12 if version == 2 else 4)
			d.xp = 20 if version >= 2 else 10
			d.palette = "BLU" if version == 3 else ("RED" if version == 2 else "ORG")
			# Moblin_udp: the WALK pair is Low_Stab (default) / Low_Draw (the
			# High_DrawB/StabB rows sit in dl_sprites but are never selected
			# by the udp -- dead slots).
			d.sprite_a = "spr_Moblin_Low_Stab"
			d.sprite_b = "spr_Moblin_Low_Draw"
		"IrKnA":
			# GObjData (Iron Knuckle rows): v1 ORG 16/50, v2 RED 24/100, v3 BLU 56/150
			d.body_size = 32
			d.walk_speed = 16
			d.hp = 56 if version == 3 else (24 if version == 2 else 16)
			d.xp = 150 if version == 3 else (100 if version == 2 else 50)
			d.palette = "BLU" if version == 3 else ("RED" if version == 2 else "ORG")
			d.sprite_a = "spr_Iron_Knuckle_Walk1"
			d.sprite_b = "spr_Iron_Knuckle_Idle1"
		"MoblB":
			# Grunt (Grunt_update): hp_idx 2 / xp_idx 0
			d.body_size = 32
			d.walk_speed = 16
			d.hp = 2
			d.xp = 0
			d.palette = "ORG"
			d.sprite_a = "spr_Grunt_body1"
			d.sprite_b = "spr_Grunt_body2"
	return d


## Build a walker from a typed EnemyDef (step 5d). The common block only --
## brain flags and composite layers are per-kind and stay in make().
static func _apply_def(w: EnemyWalker, d: EnemyDef, k: int, version: int,
		can_hop: bool) -> void:
	w.kind = k
	w.ver = version
	w.hh = d.body_size
	w.hops = can_hop
	w.set_cs_row(5 if d.body_size > 16 else 4)
	w.oneway_uses_vsub = true
	w.ogr = 0
	w.death_body_size = Vector2i(w.ww, w.hh)
	w.set_vitals(d.hp, d.xp)
	if d.palette != "":
		w.apply_mob_palette(d.palette)
	if d.sprite_a != "":
		w._tex_a = load("res://assets/enemies/%s_0.png" % d.sprite_a)
	if d.sprite_b != "":
		w._tex_b = load("res://assets/enemies/%s_0.png" % d.sprite_b)


static func make(obj_name: String, version: int) -> EnemyWalker:
	var w := EnemyWalker.new()
	var kinds := {"Octorok01": Kind.OCTOROK, "GeruA": Kind.GERU,
		"MoblA": Kind.MOBLIN,
		"IrKnA": Kind.MOBLIN, "MoblB": Kind.GRUNT}
	_apply_def(w, _def_for(obj_name, version), int(kinds.get(obj_name, Kind.GERU)),
		version, obj_name == "Octorok01")
	match obj_name:
		"Octorok01":
			# Octorok_init2 _EastA_ override: the tough BLU field variant
			# (v3 keeps PUR); hp_idx 8 / xp_idx 12.
			if GameObj.area_prefix == "EastA" and version != 3:
				w.set_vitals(12, 20)
				w.pal_override = "BLU"
				w.apply_mob_palette("BLU")
		"GeruA":
			w.duel_brain = true
			w.attack_dist = 64 if version == 3 else 24     # Geru_update:8-9
			w.shield_idx = 1                               # Geru_init2:46 boots LOW
			# Geru_udp pose table + arm/lance overlays (Geru_init2:18-21)
			w._geru_hi = [load("res://assets/enemies/spr_Geru_2A_0.png"),
				load("res://assets/enemies/spr_Geru_2B_0.png")]
			w._geru_arm = load("res://assets/enemies/spr_Geru_Arm1_0.png")
			w._geru_lance = [load("res://assets/enemies/spr_Lance_1A_0.png"),
				load("res://assets/enemies/spr_Lance_1B_0.png")]
			w._geru_mace = load("res://assets/enemies/spr_Mace1_0.png")
		"MoblA":
			w.duel_brain = true
			w.attack_dist = 96 if version == 1 else 22     # Moblin_update:8-9
			# Moblin_udp attack poses + the spear halves drawn behind the body
			w._mobl_draw_h = load("res://assets/enemies/spr_Moblin_High_DrawA_0.png")
			w._mobl_stab_h = load("res://assets/enemies/spr_Moblin_High_StabA_0.png")
			w._spear1 = load("res://assets/enemies/spr_Spear_piece1_0.png")
			w._spear2 = load("res://assets/enemies/spr_Spear_piece2_0.png")
		"IrKnA":
			# Iron Knuckle: IronKnuckle_update sentry/duel brain + fencing shield
			w.irkn_brain = true
			w.attack_dist_px = 28
			w.hspd = HSPD_PACE                   # IronKnuckle_init2.gml:16, :21
			w.timer = 1
			w._irkn_beam = version == 3          # abilities&32: sword-beam attack
			w.shield_idx = 1                     # init2: ShieldHB_idx = LOW (always up)
			for n in ["Attack_high_Draw", "Attack_high_Stab",
					"Attack_low_Draw", "Attack_low_Stab"]:
				w._irkn_arm.append(load("res://assets/enemies/spr_Iron_Knuckle_%s_0.png" % n))
			w._irkn_walk2 = load("res://assets/enemies/spr_Iron_Knuckle_Walk2_0.png")
			w._irkn_idle2 = load("res://assets/enemies/spr_Iron_Knuckle_Idle2_0.png")
		"MoblB":
			# Grunt: spear-poking marcher -- the layered draw's extra sheets
			w._legs = [load("res://assets/enemies/spr_Grunt_legs1_0.png"),
				load("res://assets/enemies/spr_Grunt_legs2_0.png")]
			w._spear1 = load("res://assets/enemies/spr_Spear_piece1_0.png")
			w._spear2 = load("res://assets/enemies/spr_Spear_piece2_0.png")
	return w


## GameObject_create.gml:48-49, then what the init2 changes: it faces Link and drifts
## his way at half a pixel, the Iron Knuckle paces to the right whichever way he looks.
func go_create(player: Player) -> void:
	facing = first_dir(player)
	if not irkn_brain:
		hspd = (8 * facing) & 255


func _dir_to_pc(player: Player) -> int:       # dir_to_pc.gml
	return 1 if xl < player.xl else -1


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		_tick_live(player)
	position = Vector2(xl, yt)
	queue_redraw()


func _tick_live(player: Player) -> void:
	if kind == Kind.OCTOROK:
		_tick_octorok(player)
	elif kind == Kind.GRUNT:
		_tick_grunt(player)
	elif irkn_brain:
		_tick_irkn(player)
	elif kind == Kind.GERU and duel_brain:
		_tick_geru(player)
	else:
		_tick_shared(player)


## Octorok_update.gml. Ver 2 (abilities & 2) walks; the others stay put, look at Link
## and only spit at the top of the hop.
func _tick_octorok(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)
		return
	if ver != 2:
		facing = _dir_to_pc(player)
	counter = (counter + 1) & 255
	if hops and (counter & 127) == 0:
		vspd = 224
	go_update_y(VSPD_INC)
	go_cs()
	gob_2(player)
	collide_pc(player)
	if cs & 4:
		go_land()
	else:
		go_vspd_update1()
		if vspd < VSPD_INC:
			_spit(player)
	if ver != 2:
		return
	if cs & 3:
		facing = -facing
		hspd = (256 - hspd) & 255
	step_x_44()
	if ((counter << 1) & 255) == 128:
		facing = _dir_to_pc(player)
		hspd = (8 * facing) & 255
	if timer == 0:                            # :52-59 and from the ground now and then
		timer = GmRandom.value(update_idx) | 128
		if cs & 4:
			_spit(player)


func _spit(player: Player) -> void:
	var m := get_parent()
	if facing == _dir_to_pc(player) and m != null and m.has_method("spawn_enemy_shot"):
		# Aneru ver 3 has the Fireball1 (Aneru_init2.gml:34), the rest the Rock2
		m.spawn_enemy_shot("fireball1" if aneru_fireball else "rock2", xl, yt, facing, self)


## Grunt_update.gml: it marches, turns at walls and never looks round.
func _tick_grunt(player: Player) -> void:
	timer = 8
	if stun_timer > 0:
		gob_2(player)
		return
	go_cs()
	gob_2(player)
	_enemy_sword(player, true)
	collide_pc(player)
	if cs & (2 if hspd & 128 else 1):
		hspd = (256 - hspd) & 255
		facing = byte_dir(hspd)
		cs &= ~3
	if (cs & 3) == 0:
		step_x_44()
	go_update_y(VSPD_INC)
	if cs & 4:
		go_land()


## Goriya / Daira / Moblin_update.gml, all closed by Enemy_update_1.gml. A stun stops
## none of it, a pushback only the decision.
func _tick_shared(player: Player) -> void:
	if kind == Kind.MOBLIN:
		_moblin_attack(player)
	elif melee_axe:
		_daira_attack(player, go_ocs())
	else:
		_goriya_attack(player)
	go_cs()
	gob_2(player)
	collide_pc(player)
	go_update_y(VSPD_INC)
	if cs & 4:
		go_land()
	var pushed := hspd_pushback != 0
	gob_1(true)
	go_cs()
	if (cs & 3) == 0:
		step_x_44()
	if not pushed:
		_brain_update_1(player)


func _tick_geru(player: Player) -> void:      # Geru_update.gml
	var rnd := GmRandom.value(update_idx)
	vitals_tick()
	_geru_attack(player, rnd)
	if enemy_shield_clank(player):
		return
	go_cs()
	go_cam()
	if go_out_y():
		return
	gob_2a(player)
	if clanked:
		return
	collide_pc(player)
	go_update_y(VSPD_INC)
	if cs & 4:
		go_land()
	var pushed := hspd_pushback != 0
	gob_1(true)
	if (cs & 3) == 0:
		step_x_44()
	if not pushed:
		_brain_geru(player, rnd)


func _tick_irkn(player: Player) -> void:      # IronKnuckle_update.gml
	var rnd := GmRandom.value(update_idx)
	vitals_tick()
	_irkn_attack(player)
	if enemy_shield_clank(player):
		return
	go_cs()
	go_cam()
	if go_out_y():
		return
	# :55-58 no hit tests while part of him is off the screen; the bit of his last
	# touch (cs & 16) stays as it was. The horse's knight is always tested.
	if is_boss or GmView.ocs_h3(go_ocs()):
		gob_2a(player)
	if clanked:
		return
	collide_pc(player)
	go_update_y(VSPD_INC)
	if cs & 4:
		go_land()
	gob_1(true)
	go_cs()
	if (cs & 3) == 0:
		step_x_44()
	if stun_timer == 2:                       # :80-83 a flurry as his stun ends
		attack_tokens = 4 | (rnd & 3)
	_brain_irkn(player, go_ocs(), rnd)


## Current shield hitbox in world space (GOB_update_shield_offsets). Zero when
## not guarding. shield_hb row = [xoff_right, xoff_left, yoff, w, h].
func shield_rect() -> Rect2:
	if shield_idx <= 0:
		return Rect2()
	var r: Array = CombatData.shield_hb(shield_idx)
	if int(r[3]) <= 0:
		return Rect2()
	var xoff: int = int(r[0]) if facing > 0 else int(r[1])
	return Rect2(xl + xoff, yt + int(r[2]), int(r[3]), int(r[4]))


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


## What the udp scripts set: the pictures from back to front, each [sprite, mirrored,
## offset, upside down]. The body is the last one.
var udp_parts: Array[Array] = []


func _part(tex: Texture2D, flip: bool, off := Vector2.ZERO, vflip := false) -> void:
	if tex != null:
		udp_parts.append([tex, flip, off, vflip])


func udp() -> void:
	udp_parts.clear()
	var flip := facing < 0                                  # GO_udp_1.gml
	if kind == Kind.GRUNT:
		_udp_grunt()
	elif irkn_brain:
		_udp_irkn()
	elif kind == Kind.MOBLIN:
		_udp_moblin()
	elif kind == Kind.OCTOROK:                              # GOB_udp_1(8)
		_part(_tex_b if GameObj.gcounter1 & 8 else _tex_a, flip)
	elif melee_axe:
		_udp_daira()
	elif thrower_brain:                                     # Goriya_udp.gml
		if behavior != 0:
			_part(_gori_atk[1] if behavior == 3 else _gori_atk[0], flip)
		else:
			_part(_tex_b if hspd != 0 and GameObj.gcounter1 & 8 else _tex_a, flip)
	else:
		_udp_geru()


func _draw() -> void:
	if not udp_shown():
		return
	if _tex_a == null:
		draw_rect(Rect2(0, 0, ww, hh), Color(1, 0.3, 0.3, 0.8))
		return
	_draw_parts()


func _draw_parts() -> void:
	for p in udp_parts:
		draw_gm(p[0], p[1], p[2], p[3])


## The horse's knight (rebonack_knight.gd) draws by this name.
func _draw_irkn() -> void:
	_draw_parts()


## Daira_udp.gml: the arm behind the body. 1 raise: upside down at (-13, -8); 2 swing:
## upright at (16, -7); 3 (ver 1): the axe at (9, 9).
func _udp_daira() -> void:
	if behavior == 1:
		_part(_daira_arm, facing > 0, Vector2(-13 * facing, -8), true)
	elif behavior == 2:
		_part(_daira_arm, facing < 0, Vector2(16 * facing, -7))
	elif behavior != 0:
		_part(_daira_axe, facing < 0, Vector2(9 * facing, 9))
	var stride := 8 if ((hspd + 8) & 255) < 11 else 4       # :9-14
	var open := (cs & 4) != 0 and hspd != 0 and (GameObj.gcounter1 & stride) != 0
	_part(_tex_b if open else _tex_a, facing < 0)


## Fokka_udp.gml: the body follows the shield, the arm (dg_Arm_XOFF) lies behind it.
func _udp_irkn() -> void:
	var flip := facing < 0
	if behavior > 0 and _irkn_arm.size() == 4:
		_part(_irkn_arm[_irkn_arm_sprite_idx()], flip, Vector2(_irkn_arm_xoff(), 0))
	_part(_irkn_body_tex(), flip)


## Fokka_udp body pose: grounded walk<->idle toggle (gate 8 when pacing, 4 when
## chasing) keyed to the shield height; JUMP1(=WALK2) while rising; else idle.
func _irkn_body_tex() -> Texture2D:
	var high := shield_idx == 2
	if cs & 4:
		var sp := hspd if hspd < 128 else 256 - hspd          # abs8b(hspd)
		var gate := 8 if sp < HSPD_CHASE else 4                # 4 << (|hspd| < 16)
		if hspd != 0 and (GameObj.gcounter1 & gate) != 0:     # Fokka_udp.gml:4
			return _irkn_walk2 if high else _tex_a
		return _irkn_idle2 if high else _tex_b
	if vspd & 128:                                            # rising: jump pose
		return _irkn_walk2
	return _irkn_idle2 if high else _tex_b


## _irkn_arm index into [HighDraw, HighStab, LowDraw, LowStab].
func _irkn_arm_sprite_idx() -> int:
	match behavior:
		BVR_DRWH: return 0
		BVR_ATKH: return 1
		BVR_DRWL: return 2
		BVR_ATKL: return 3
	return 0


## dg_Arm_XOFF lookup (Fokka_udp:37-61): column by high/low + facing, row by
## draw/stab base + the 3-step phase advanced at CUE_ATK_PHASE2/3.
func _irkn_arm_xoff() -> int:
	var high := behavior == BVR_DRWH or behavior == BVR_ATKH
	var col := (0 if high else 1) + (2 if facing < 0 else 0)
	var draw_phase := (behavior & 1) == 1          # DRWH/DRWL are odd
	var row := 0 if draw_phase else 3
	var t := gm_timer(timer)
	if t <= CUE_ATK_PHASE2:
		row += 1
	if t <= CUE_ATK_PHASE3:
		row += 1
	return IRKN_ARM_XOFF[col][row]


## Geru_udp + Geru_draw: body pose = shield height (1A/1B low, 2A/2B high) +
## the grounded walk toggle (legs closed on counter1 bit-3 clear); while
## attacking, an arm overlay drawn BEHIND at behavior-phase offsets --
## v2/v3 = Arm1 (club) or the held Mace1 (v2 behavior 3, at (0,6) upright);
## v1 = the lance pole (1B) + head (1A) instead, y-upright, x re-mirrored.
## Phase xoffs 8/6/2 double for ver 2 or timer 3-8 (the thrust frames).
func _udp_geru() -> void:
	var idx := 0
	var t := gm_timer(timer)
	if shield_idx == 2:
		idx += 2
	if hspd != 0 and (cs & 4) and (GameObj.gcounter1 & 8) == 0:   # Geru_udp:7: g.counter1 & 8
		idx += 1
	var body: Texture2D = [_tex_a, _tex_b, _geru_hi[0], _geru_hi[1]][idx]
	if behavior != 0:
		var arm: Texture2D = null
		var lance1: Texture2D = null
		var lance2: Texture2D = null
		var ax := 0
		var ay := 0
		var axs := 1
		var ays := 1
		var v2club := ver == 2 and behavior == 3
		if v2club:
			ay = 6
		else:
			var bx := -1 if (behavior == 1 or behavior == 4) else 1
			ax = 8                                   # armXOff1
			if behavior == 2 or behavior == 5:
				ax = 6                               # armXOff2
			elif behavior == 3 or behavior == 6:
				ax = 2                               # armXOff3
			if ver == 2 or (t >= 3 and t <= 8):
				ax <<= 1
			ax *= bx
			ay = -8
			axs = -bx
			ays = -bx
		ax *= facing
		axs *= facing
		if ver == 1:
			if behavior >= 4:
				ay += 8
			axs *= -1
			ays = 1
			lance1 = _geru_lance[1]                  # pole
			if not (behavior == 1 or behavior == 4):
				lance2 = _geru_lance[0]              # head
		else:
			arm = _geru_mace if v2club else _geru_arm
		var aoff := Vector2(ax, ay)
		var fx := axs < 0
		var fy := ays < 0
		_part(arm, fx, aoff, fy)
		_part(lance1, fx, aoff, fy)
		_part(lance2, fx, aoff, fy)
	_part(body, facing < 0)


## Moblin_udp + Moblin_draw: the body pose defaults to Low_Stab, toggling to
## Low_Draw on the global counter bit 3 while walking; an active behavior
## overrides the pose and lays up to two spear halves BEHIND the body at
## per-phase offsets (yoff -8 for the high poses). ATKL with timer<8 is
## re-mapped to the DRWL arm first (Moblin_udp:12), which makes case-2's own
## timer<8 branch dead code -- ATKL here always sees timer>=8.
func _udp_moblin() -> void:
	var body := _tex_a                                     # Low_Stab
	if hspd != 0 and (GameObj.gcounter1 & 8):              # Moblin_udp:10: g.counter1 & 8
		body = _tex_b                                      # Low_Draw
	var s1: Texture2D = null
	var s2: Texture2D = null
	var x1 := 0
	var x2 := 0
	var yoff := 0
	var back := false          # spear xscale = -facing (held pointing back)
	var t := gm_timer(timer)
	var bvr := behavior if go_ocs() == 0 else 0           # :14 no spear at the screen edge
	if bvr == 2 and t < 8:
		bvr = 1
	var mid := t >= 3 and t <= 12
	match bvr:
		1:                     # DRWL (also the ATKL tail)
			body = _tex_b
			s1 = _spear1
			back = true
			x1 = -12 if mid else -8
		2:                     # ATKL (timer >= 8 by the re-map)
			body = _tex_a
			s1 = _spear1
			if t <= 12:
				s2 = _spear2
			if t < 13:
				x1 = 20
				x2 = 12
			else:
				x1 = 12
		3:                     # DRWH
			body = _mobl_draw_h
			s1 = _spear1
			s2 = _spear2
			yoff = -8
			x1 = 8 if mid else 12
			x2 = -12 if mid else -8
		4:                     # ATKH
			body = _mobl_stab_h
			s1 = _spear1
			yoff = -8
			if mid:
				s2 = _spear2
				x1 = 20
				x2 = 12
			else:
				x1 = 12
	var flip := facing < 0
	var sflip := (not flip) if back else flip
	if s1 != null:
		_part(s1, sflip, Vector2(x1 * facing, yoff))
	if s2 != null:
		_part(s2, sflip, Vector2(x2 * facing, yoff))
	_part(body, flip)


## Grunt_udp.gml:2: 3 = spear back, 4 = poke, on the GLOBAL 16-frame pulse, so every grunt
## in the room pokes in phase (the pose gates the spear poke box).
func _grunt_pose() -> int:
	return 3 + ((GameObj.gcounter1 & 16) >> 4)


## Grunt_udp.gml: two spear halves at yoff -8, the legs (8-frame step), then the body.
func _udp_grunt() -> void:
	behavior = _grunt_pose()
	var poke := behavior == 4
	var flip := facing < 0
	_part(_spear1, flip, Vector2((20 if poke else 8) * facing, -8))
	_part(_spear2, flip, Vector2((12 if poke else -12) * facing, -8))
	if _legs.size() == 2:
		_part(_legs[1] if GameObj.gcounter1 & 8 else _legs[0], flip)
	_part(_tex_b if poke else _tex_a, flip)


# ---- the GM update scripts of Goriya / Daira / Moblin / Geru ----------------

## goDist1.gml: (pc.xl - xl - 1) mod 256, +1 while pc.xl is 0..7.
func _go_dist1(player: Player) -> int:
	return ((player.xl & 255) + (~(xl & 255) & 255)
		+ (1 if player.xl >= 0 and player.xl <= 7 else 0)) & 255


## `avail_uidx_goc(32) != -1` and then `inRange(x, g.view_xl_og, g.view_xr_og)
## || abs(x - pc.x) < attack_dist` (Goriya_update.gml:4-6, Daira_update.gml
## :20-22, Moblin_update.gml:31-33, Geru_update.gml:49-51).
func _can_throw(player: Player, dist: int) -> bool:
	var m := get_parent()
	if m == null or not is_inside_tree() or not m.has_method("spawn_enemy_shot") \
			or not Projectile.pool_free(get_tree()):
		return false
	var x := xl + (ww >> 1)
	var vx := EnemyAmbush.view_xl_og(player.xl + 8)
	return (x >= vx and x <= vx + 255) or absi(x - (player.xl + 8)) < dist


## Goriya_update.gml:2-23: the boomerang leaves when the 24-frame windup ends.
func _goriya_attack(player: Player) -> void:
	if behavior == 0 or timer != 0:
		return
	if _can_throw(player, attack_dist_px):
		var p = get_parent().spawn_enemy_shot(throw_kind, xl,
			yt + (17 if behavior == 1 else 0), facing, self)       # :8
		if p != null:
			p.vspd = 240 if behavior == 3 else (GmRandom.value(update_idx) & 16)   # :10-17
			p.high_attack = behavior == 3
	behavior = 0


## Daira_update.gml:9-36: raise 24 frames, one-frame hit on entering 2 (ver 2
## also throws the axe there), 5 frames per later phase.
func _daira_attack(player: Player, ocs: int) -> void:
	if behavior == 0 or timer != 0:
		return
	behavior += 1
	if behavior == 2:
		vitals_tick()                             # :14 a second update_EF11
		# :15-19 the axe can only be parried with REFLECT (32) or the magic
		# shield item (4096)
		_enemy_sword(player, (Player.spells_active & 32) != 0 or (Player.items & 4096) != 0)
		if ver == 2 and GmView.ocs_h3(ocs) and _can_throw(player, attack_dist_px):
			get_parent().spawn_enemy_shot(throw_kind, xl, yt, facing, self)
	if behavior >= 3 + (1 if ver == 1 else 0):
		behavior = 0
	else:
		timer = 5


## Moblin_update.gml:9-48.
func _moblin_attack(player: Player) -> void:
	if behavior == 2 or behavior == 4:            # ATKL / ATKH: blade live
		vitals_tick()                             # :11 a second update_EF11
		_enemy_sword(player, true)
	if behavior == 0 or timer != 0:
		return
	if behavior == 3:
		behavior = 4                              # DRWH -> ATKH
	elif behavior == 1:
		behavior = 2                              # DRWL -> ATKL
	else:
		behavior = 0
	if behavior == 4 and (ver == 1 or ver == 3) and _can_throw(player, attack_dist):
		var pr = get_parent().spawn_enemy_shot("spear", xl + (1 if ver == 3 else 0),
			yt + 5, facing, self)
		if pr != null:
			pr.hspd = (40 * facing) & 255
			pr.vspd = 232
			pr.vspd_adj = 2
	if behavior != 0:
		timer = 16                           # DUR_ATK_STAB


## Geru_update.gml:11-76: attack phases, then the shield read on the PC's
## attack press (75%: _RAND & 3).
func _geru_attack(player: Player, rnd: int) -> void:
	var dheld := player.down_held()
	if behavior != 0:
		if ver == 1:                              # orange lance: 2 x 3 phases
			if behavior == 2 or behavior == 5:
				_enemy_sword(player, true)
			if timer == 0:
				behavior += 1
				if behavior == 4 or behavior >= 7:
					behavior = 0
				else:
					timer = 12
		elif timer == 0:                     # red club / blue mace
			behavior += 1
			if behavior == 4:
				behavior = 0
			elif behavior == 2:
				vitals_tick()                     # :44 a second update_EF11
				_enemy_sword(player, (Player.spells_active & 32) != 0 or (Player.items & 4096) != 0)   # :45
				if ver == 3 and is_inside_tree() and Projectile.pool_free(get_tree()):
					if _can_throw(player, attack_dist):
						get_parent().spawn_enemy_shot("mace1",
							xl + (16 if facing > 0 else -8), yt, facing, self)
					behavior = 0                  # :64 blue: the throw ends the pass
			if behavior != 0:
				timer = 5
	if GameInput.attack_pressed and (rnd & 3) != 0:
		shield_idx = 1 if dheld else 2            # :75 LOW + !dHeld


## Enemy_update_1.gml:22-149 (Goriya, Daira, Moblin): decide, then set the
## hspd of the next frame.
func _brain_update_1(player: Player, ocs := -1) -> void:
	if ocs < 0:
		ocs = go_ocs()
	var ad := attack_dist_px if thrower_brain else attack_dist
	var gor := thrower_brain and not melee_axe
	var mob := not thrower_brain
	facing = 1 if player.xl > xl else -1                            # :22 dir_to_pc
	var in_orig := ((_go_dist1(player) + ad) & 255) < ((ad << 1) & 255)   # :48
	var in_wide := absi(xl - player.xl) < ad                        # :49 (both 16 wide)
	var on_cam := GmView.ocs_h1(ocs)                                # :51 _InAggroDist_WIDE
	# :52 _CAN_AGGRO: every Moblin and Daira ver 1, anywhere on camera
	var can_aggro := (mob or (melee_axe and ver == 1)) and on_cam and behavior == 0
	var rnd := GmRandom.value(update_idx)                           # :53 one _RAND
	var window := false                                             # !_val
	if in_orig:
		counter = (counter + 1) & 255
		var mask := 63
		if mob and ver == 3:
			mask = 31
		elif gor and ver == 1:
			mask = 127
		window = (counter & mask) == 0
		if window:
			var num := 1                                            # :70-82
			if (mob and ver == 1) or (gor and ver == 3) or (melee_axe and ver == 1):
				num = 3
			elif ver == 2 and not mob:
				num = 7
			elif gor and ver == 1:
				num = 15
			if (rnd & num) == 0:
				counter = 224
	if window or can_aggro:                                         # :89-121
		var r := rnd & 7
		if melee_axe:
			behavior = 1
		elif mob and ver == 1:
			behavior = 3
		elif player.down_held():
			behavior = 1 if (r == 0 or r == 2) else 3
		else:
			behavior = 3 if (r == 4 or r == 6) else 1
		timer = 24
	# :123 the +-0.25 px/f wave rides the GLOBAL counter
	var wave := 4 if (GameObj.gcounter1 & 64) else 252
	if not on_cam:                                                  # off camera: patrol
		hspd = wave
		facing = FixedMath.byte_dir(hspd)
	elif in_wide:                                                   # the keep-distance dance
		hspd = _dance_hspd(player, wave)
	else:                                                           # on camera: charge
		hspd = (16 * facing) & 255


## Enemy_update_1.gml:131-143 / Geru_update.gml:150-162: hold while the PC is
## against a wall, mirror his hspd while left/right is held, else the wave;
## halved with the sign kept.
func _dance_hspd(player: Player, wave: int) -> int:
	var h := wave
	if player.cs & 3:
		h = 0
	elif player.h_held() != 0 and player.hspd != 0:
		h = player.hspd
	return ((h >> 1) | (h & 128)) & 255


## Geru_update.gml:113-171.
func _brain_geru(player: Player, rnd: int) -> void:
	facing = 1 if player.xl > xl else -1
	var dx := absi(xl - player.xl)
	var in_atk := dx < attack_dist
	if in_atk or dx < 80:
		if behavior == 0:
			if player.ogr != 0:                       # :118 PC airborne: guard his height
				shield_idx = 1 + (1 if player.yt + 10 < yt else 0)
			counter = (counter + 1) & 255
			if (counter & (31 if ver == 1 else 63)) == 0:
				behavior = 1
				if ver == 1 and ((rnd & 1) != 0 or player.down_held()):
					behavior = 4                      # :138 the low pass
				timer = 24
				if (rnd & 3) == 0:                    # :145 sooner next window
					counter = 192
		hspd = _dance_hspd(player, 4 if (GameObj.gcounter1 & 64) else 252)
	if not in_atk:                                    # :164-171 charge, at any distance
		hspd = (16 * facing) & 255


## GOB_update_sword_offsets.gml + the per-object SwordHB init rows (HB_ADJ_W/H
## 1: every blade is 15 x 2).
func _sword_box() -> Rect2:
	var xoff := 0
	var yoff := 0
	if melee_axe:                                     # DairA :1-5, Daira_init2.gml:14-17
		xoff = 16 * facing
		yoff = 11
	elif kind == Kind.MOBLIN or kind == Kind.GRUNT:   # :39-58, the two init2s alike
		if (behavior & 1) or (behavior == 2 and timer < 8):
			xoff = 4 * -facing
		else:
			xoff = 8 * facing
		if timer >= 3 and timer <= 12:
			xoff *= 2
		yoff = 9 + (8 if behavior < 3 else 0)
	else:                                             # GeruA :26-38, Geru_init2.gml:25-28
		xoff = 6 * facing
		if ver == 2 or (timer >= 3 and timer <= 8):
			xoff *= 2
		yoff = 9 + (8 if behavior == 5 else 0)
	return Rect2(xl + xoff, yt + yoff, 15, 2)


## GOB_sword_collision_2a (the PC ShieldHB parries: clank, both shoved back,
## no damage), then 1a (the blade hurts).
func _enemy_sword(player: Player, can_parry: bool) -> void:
	if player == null or player.dead_flag:
		return
	var blade := _sword_box()
	if can_parry and pc_shield_parry(player, blade):
		return
	if blade.intersects(player.body_box()):
		player.take_damage_from(xl + (ww >> 1), false, attack_level, -1, self)


## GM IronKnuckle_update (mod defaults CONFIRMED session 32, last-write-wins
## init_mod_control_props.gml:135-144: AggroAI 3, AggroAI2/3 1 = band -7..47,
## ShieldAI 0, AttackAI 0; no other writer game-wide). Sentry-patrols off the aggro band; inside it, closes at
## HSPD_CHASE and runs the duel dance in attack range (mirror the PC's hspd,
## square-wave pace, halved when the PC is grounded); the reactive shield tracks
## the PC's height and reads the attack button; an attack starts on every 64th
## duel frame or on a banked token, aimed by the coin or by the PC's stance.
func _brain_irkn(player: Player, ocs := -1, rnd := -1) -> void:
	if ocs < 0:
		ocs = go_ocs()
	if rnd < 0:
		rnd = GmRandom.value(update_idx)
	# --- aggro qualification (AggroAI case 3) ---
	var dy := yt - player.yt
	var in_y := dy >= -7 and dy <= 47                 # inRange(yt - pc.yt, -7, 47)
	var x := xl + (ww >> 1)
	var pcx: int = player.xl + (Player.WW >> 1)
	var to_pc := 1 if pcx > x else -1
	var in_atk := absi(x - pcx) <= (96 if _irkn_beam else 28)
	var vx := EnemyAmbush.view_xl_og(pcx)
	var in_x1 := x < vx + 256 and x + 1 > vx          # wINw(x, 1, g.view_xl_og, 256)
	var aggro := is_boss or (in_y and GmView.ocs_h2(ocs) and (facing == to_pc or in_x1))
	if aggro or (in_y and in_atk):
		_irkn_shield(player)                          # reactive ShieldHB_idx (ShieldAI 0)
		facing = to_pc
		hspd = (HSPD_CHASE * facing) & 255
		if in_atk:
			# the duel dance: mirror the PC, else the GLOBAL square wave
			if player.hspd != 0:
				hspd = player.hspd
			else:
				hspd = HSPD_PACE if (GameObj.gcounter1 & 64) else 256 - HSPD_PACE
			if _irkn_beam or player.ogr == 0:
				hspd = ((hspd >> 1) | (hspd & 128)) & 255
			if behavior == BVR_IDLE and not (ocs & 4):
				var fire := attack_tokens > 0         # AttackAI 0 (:201-219)
				if fire:
					attack_tokens -= 1
				else:
					counter = (counter + 1) & 255
					fire = (counter & 63) == 0
					if fire and (rnd & 15) == 0:
						counter = 32                  # sooner next window
				if fire:                              # :245-268
					var low: bool = (rnd & 4) != 0 if (rnd & 1) == 0 \
						else player.down_held()
					behavior = BVR_DRWL if low else BVR_DRWH
					timer = DUR_ATK_DRAW
	else:
		# :272-293 sentry patrol: walk and stand legs, turning after each stand
		hspd = 0 if (counter & 1) else (HSPD_PACE * facing) & 255
		if timer == 0:
			timer = DUR_PACE
			if counter & 1:
				facing = -facing
			counter = (counter + 1) & 255


## IronKnuckle_update.gml:5-40: a draw turns into its stab when the timer ends;
## the blade is live all through the stab, or leaves as a sword beam (ver 3).
func _irkn_attack(player: Player) -> void:
	if behavior == BVR_ATKH or behavior == BVR_ATKL:
		var m := get_parent()
		if _irkn_beam and m != null and m.has_method("spawn_enemy_shot") \
				and Projectile.pool_free(get_tree()):
			m.spawn_enemy_shot("swordbeam_e", xl, yt + (10 if behavior == BVR_ATKL else 0),
				facing, self)
			behavior = BVR_IDLE
		else:
			# GOB_sword_collision_2a (the PC ShieldHB parries) then 1a
			var blade := _irkn_blade()
			if not player.dead_flag and not pc_shield_parry(player, blade) \
					and blade.intersects(player.body_box()):
				player.take_damage_from(xl + (ww >> 1), false, attack_level, -1, self)
	if behavior != BVR_IDLE and timer == 0:
		behavior = {BVR_DRWH: BVR_ATKH, BVR_DRWL: BVR_ATKL}.get(behavior, BVR_IDLE)
		if behavior != BVR_IDLE:
			timer = DUR_ATK_STAB


## GOB_update_sword_offsets.gml:6-25, IronKnuckle_init2.gml:48-55: 15 x 2, at full
## reach only while the timer reads 3..12; the low stab passes under a standing shield.
func _irkn_blade() -> Rect2:
	var xoff := (16 if timer >= 3 and timer <= 12 else 8) * facing
	if timer >= 13 or (timer >= 3 and facing < 0):
		xoff += 1
	return Rect2(xl + xoff, yt + (25 if behavior == BVR_ATKL else 9), 15, 2)


## IronKnuckle_update_ShieldHB_idx (ShieldAI 0): off the PC's row, guard tracks
## the PC's height (below-or-level -> LOW, above -> HIGH); on the same row, read
## the attack button (ver 1 reacts ~50%, ver 2/3 ~75%) and match the PC's crouch.
func _irkn_shield(player: Player) -> void:
	if yt != player.yt:
		shield_idx = 1 if (player.yt + 10) >= yt else 2
	elif GameInput.attack_pressed and (GmRandom.value(update_idx) & (1 if ver == 1 else 3)) != 0:   # ShieldHB_idx.gml:15 rand() & (3 >> is_ver(71, 1))
		shield_idx = 1 if player.down_held() else 2
