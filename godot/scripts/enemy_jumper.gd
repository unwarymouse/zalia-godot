class_name EnemyJumper
extends GameObj
## Faithful jumper/knight AIs from the decompiled GML:
##  TEKTITE (Tektite_update): counter-timed leaps (vspd=197), re-aims only on
##    the ground, random Bullet2 shots, hitbox shrinks mid-hop.
##  STALFOS (Stalfos_update): inert until the camera page arrives; then walks
##    at the player (hspd 10), stops at dist 30 and either stabs (two 15f
##    pulses) or jumps (vspd=205); shield-blocks.
##  FOKKA (Fokka_update): bird knight -- huge leaps (hspd 24, vspd 200),
##    paces/mirrors the player's speed, draw->stab attack states that fire an
##    enemy sword beam; shield tracks the player's guard height.
##  FOKKERU (Fokkeru_update): fire bird -- random low hops, lobs a Flame2 arc
##    every 64 frames.

enum Kind { TEKTITE, STALFOS, FOKKA, FOKKERU }

const VSPD_GRAV := 2


var kind: int = Kind.TEKTITE
var ver := 1
var ww := 16
var hh := 32
var facing := -1
var counter := 0
var timer := 0
var dead := false
var behavior := 0            # 0 idle / 1 stab pulse A / 2 stab pulse B (stalfos)
                             # fokka: 1 draw-high 2 draw-low 3 atk-high 4 atk-low
var shield_idx := 0
var proj_kind := ""
var _shot_low := false
# Stalfos chain hang (mod_STALFOS_CHAIN, Stalfos_init2:27-41): the data spawn
# is the AIR anchor; the chain re-anchors it a whole number of links below the
# ceiling, and the update PINS it there until Link's OG 256px window contains
# the body (Stalfos_update:1-6 wINwAll vs g.view_xl_og). Then gravity drops it.
var dropped := false         # hasDroppedFromSpawn (set on first grounding)
var hang_y := 0
var ceiling_y := 0
var chain_count := 0
var _chain_setup := false

var _tex_a: Texture2D
var _tex_b: Texture2D
# Stalfos 3-layer composite (Stalfos_draw): body[4] + legs[4] + sword arm
var _body: Array = []
var _legs: Array = []
var _arm: Texture2D
var _chain_tex: Texture2D

# Fokka composite (Fokka_udp/Fokka_draw): a body POSE (walk/idle by shield height,
# jump while rising) plus a draw->stab ARM overlay drawn BEHIND the body. Same
# shape as IronKnuckle's _draw_irkn; Fokka just has a real Jump sprite + its own
# arm-offset grid, and the port's behavior enum is numbered differently.
var _foku_btm: Array = []       # Fokkeru bottom halves [btm1 closed, btm2 open]
var _tek_legs: Texture2D        # Tektite legs overlay (Tektite_init2 legsYOff $10)
var _fokka_walk: Array = []     # [Walk1 (low), Walk2 (high)]
var _fokka_jump: Texture2D
var _fokka_arm: Array = []      # [Draw_high, Draw_low, Stab_high, Stab_low]
# dg_Arm_XOFF (Fokka_init2:66-94): [col][row]; col=(high?0:1)+(facing<0?2:0),
# row=(draw?0:3)+phase(0..2). Stab rows extend the blade forward.
const FOKKA_ARM_XOFF := [
	[-5, -10, -5, 9, 16, 8],      # facing right, HIGH
	[-4, -8, -4, 9, 16, 8],       # facing right, LOW
	[5, 10, 5, -7, -15, -8],      # facing left, HIGH
	[4, 8, 4, -7, -15, -8],       # facing left, LOW
]


static func make(k: int, e: Dictionary, version: int) -> EnemyJumper:
	var j := EnemyJumper.new()
	_apply_def(j, EnemyDef.from_json(e), k, version)
	if k == Kind.STALFOS:
		# GM Stalfos_init2:1-13: the body set is AREA-based, NOT version-based —
		# PalcC/PalcD/PalcF get the armored Parutamu bodies (238-241), every
		# other palace the unarmored Stalfos bodies (251-254). (t3 playtest:
		# PalcA showed armored; the old rule keyed on ver==1.)
		var base := "Parutamu_body" \
			if GameObj.area_prefix in ["PalcC", "PalcD", "PalcF"] else "Stalfos_body"
		for i in 4:
			j._body.append(load("res://assets/enemies/spr_%s%d_0.png" % [base, i + 1]))
			j._legs.append(load("res://assets/enemies/spr_Stalfos_legs%d_0.png" % (i + 1)))
		j._arm = load("res://assets/enemies/spr_Piece_Sword1_0.png")
		j._chain_tex = load("res://assets/enemies/spr_Chain_link_02a_0.png")
		j.shield_idx = 2   # ShieldHB_IDX_HGH, permanent (Stalfos_init2:42-45)
	if k == Kind.TEKTITE:
		j._tek_legs = load("res://assets/enemies/spr_Tektite_legs_0.png")
	if k == Kind.FOKKERU:
		# Fokkeru_udp/draw: the body is a TWO-sprite composite -- btm (legs,
		# counter bit 3) drawn under top (mouth, bit 4; already in _tex_a/_tex_b)
		j._foku_btm = [
			load("res://assets/enemies/spr_Fokkeru_btm1_0.png"),
			load("res://assets/enemies/spr_Fokkeru_btm2_0.png"),
		]
	if k == Kind.FOKKA:
		# Idle1/Idle2 already load into _tex_a/_tex_b; add the walk + jump body poses
		# and the draw/stab arm set (Fokka_udp:7-31, Fokka_init2:54-58). These load()
		# paths are what extract_sprites.py scans to bundle the art.
		j._fokka_walk = [
			load("res://assets/enemies/spr_Fokka_Walk1_0.png"),
			load("res://assets/enemies/spr_Fokka_Walk2_0.png"),
		]
		j._fokka_jump = load("res://assets/enemies/spr_Fokka_Jump_0.png")
		j._fokka_arm = [
			load("res://assets/enemies/spr_Fokka_Draw_high_0.png"),
			load("res://assets/enemies/spr_Fokka_Draw_low_0.png"),
			load("res://assets/enemies/spr_Fokka_Stab_high_0.png"),
			load("res://assets/enemies/spr_Fokka_Stab_low_0.png"),
		]
	return j


## Build a jumper/knight from a typed EnemyDef (step 5c). body_size selects the
## 16/32 CS sensor row; the Stalfos composite layers are loaded in make().
static func _apply_def(j: EnemyJumper, d: EnemyDef, k: int, version: int) -> void:
	j.kind = k
	j.ver = version
	j.hh = d.body_size
	j.set_cs_row(30 if k == Kind.TEKTITE or k == Kind.FOKKERU else 5)
	j.oneway_uses_vsub = true
	j.set_vitals(d.hp, d.xp)
	if d.palette != "":
		j.apply_mob_palette(d.palette)
	if d.sprite_a != "":
		j._tex_a = load("res://assets/enemies/%s_0.png" % d.sprite_a)
	if d.sprite_b != "":
		j._tex_b = load("res://assets/enemies/%s_0.png" % d.sprite_b)
	j.proj_kind = d.projectile
	j.ogr = 0
	j.death_body_size = Vector2i(j.ww, j.hh)


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func _shoot(pk: String, sx: int, sy: int, dir: int) -> Projectile:
	var m := get_parent()
	if m == null or not m.has_method("spawn_enemy_shot") or pk == "":
		return null
	return m.spawn_enemy_shot(pk, sx, sy, dir, self)


## GameObject_create.gml:48; Fokka_init2.gml `facing_dir = xScale`, which is 1 so far.
func take_create_dir(player: Player) -> void:
	super(player)
	facing = 1 if kind == Kind.FOKKA else create_dir


func tick(player: Player) -> void:
	_pc = player
	if not go_begin():
		return
	if player != null:
		match kind:
			Kind.TEKTITE:
				_tick_tektite(player)
			Kind.STALFOS:
				_tick_stalfos(player)
			Kind.FOKKA:
				_tick_fokka(player)
			Kind.FOKKERU:
				_tick_fokkeru(player)
	position = Vector2(xl, yt)
	queue_redraw()


## Tektite_update.gml: leap cycle, ground-aim, random shots, mid-hop hitbox.
func _tick_tektite(player: Player) -> void:
	if stun_timer > 0:                        # :1-5
		gob_2(player)
		return
	var rnd := GmRandom.value(update_idx)
	vitals_tick()
	var yt_prev := yt
	if (vspd & 2) or vspd == 0:
		if counter == 16:
			counter = 241
		else:
			counter = (counter + 1) & 255
		if counter == 248 and (rnd & 1) == 0 and cs & 4:
			vspd = 197
			yt -= 1
	go_cs()                                   # :25
	if cs & 4 and vspd < 128:                 # :27-31 landed: no gravity, vspd stays 0
		go_land()
	else:
		go_update_y(VSPD_GRAV)
	go_vspd_update1()
	var facing_prev := facing
	var carry := 0
	if vspd == 0:                             # :38-42
		facing = _dir_to_pc(player)
		carry = 1 if _dc91_carry(player) else 0
	if vspd != 0 or (cs & 4) == 0:            # :43-54 in flight only; no wall gate in GM
		hspd = (16 * (facing_prev if vspd != 0 else facing)) & 255
		step_x_44()
		carry = 0                             # updateX.gml:48: +-16 never carries out
	if (GameObj.gcounter1 & 63) == 0 and (rnd & 1) == 0:   # :55-65
		if not is_inside_tree() or Projectile.pool_free(get_tree()):
			_shoot(proj_kind, xl, yt_prev, facing)
		else:
			carry = 1
	# :66-73 BODY_HB_IDX_SHRT 10 / BODY_HB_IDX_TALL 2 (Tektite_init2.gml:13-14)
	body_hb_idx = 10 if ((counter + 8 + carry) & 255) >= 16 else 2
	if go_out_y() or gob_2a(player):
		return
	if not clanked:
		collide_pc(player)


func _dir_to_pc(player: Player) -> int:       # dir_to_pc.gml
	return 1 if xl < player.xl else -1


## DC91_carry.gml.
func _dc91_carry(player: Player) -> bool:
	return xl < player.xl or (player.xl < 0 and xl >= 0)      # pc.x - 8 = pc.xl


## Stalfos_update: chain hang until the OG window arrives, then approach,
## stop-and-stab or jump, walls of bone.
func _tick_stalfos(player: Player) -> void:
	if not _chain_setup:
		_setup_chain()                       # lazy: grids are wired by now
	# :1-7 it hangs until its body is inside the 256 px round Link
	var og := EnemyAmbush.view_xl_og(player.xl + 8)
	if counter == 0 and not (xl >= og and xl + ww <= og + 256):
		vitals_tick()
		yt = hang_y
		hspd = 0
		return
	counter = 1
	facing = _dir_to_pc(player)
	vitals_tick()
	if enemy_shield_clank(player):           # :11-14
		return
	var bvr := behavior
	if timer == 0:                           # :17-41 stab, arm out, rest: 15 frames each
		if behavior != 0:
			behavior = 2 if behavior == 1 else 0
			timer = 15
		if bvr & 1:
			vitals_tick()
			_stab_hit(player, Rect2(xl + 16 * facing, yt + 9, 15, 2))
		if bvr == 2:
			return
	go_cam()                                 # :50-55
	if go_out_y():
		return
	gob_2a(player)
	go_update_y(VSPD_GRAV)
	go_cs()
	collide_pc(player)
	facing = _dir_to_pc(player)
	var pushed := hspd_pushback != 0
	var dist := (player.xl - xl - 1 + int(player.xl >= 0 and player.xl <= 7)) & 255   # goDist1
	if cs & 8:
		vspd = 2
	var grounded := (cs & 4) != 0
	if grounded:
		dropped = true
		gob_1(true)
		if pushed:
			go_cs()
	if not (cs & 3):
		step_x_44()
	if not grounded:
		return
	go_land()                                # :96-131
	hspd = 0
	if (((96 if pushed else dist) + 30) & 255) >= 60:
		hspd = 10 if facing > 0 else 242
	elif timer == 0 and behavior == 0:
		var v := GmRandom.value(update_idx) & 3
		if v != 0 or ver == 1:
			behavior = 1 if v < 3 else 0
			timer = 15
		else:                                # over the PC's head
			vspd = 205
			hspd = 10 if facing > 0 else 242


## GOB_sword_collision_2a, then _1a: the PC's shield stops the blade.
func _stab_hit(player: Player, blade: Rect2) -> void:
	if player.dead_flag or pc_shield_parry(player, blade):
		return
	if blade.intersects(player.body_box()):
		player.take_damage_from(xl + (ww >> 1), false, attack_level, -1, self)


## Fokka_update.gml: pace/mirror, huge leaps, draw->stab (fires a sword beam).
func _tick_fokka(player: Player) -> void:
	var rnd := GmRandom.value(update_idx)
	vitals_tick()
	if behavior != 0:                         # :3-41
		if behavior >= 3:
			var p := _shoot(proj_kind, xl, yt + (10 if behavior == 4 else 0), facing)
			if p != null:
				behavior = 0
			# GOB_update_sword_offsets.gml:6-25; the beam has left: the high row
			var xoff := (16 if timer >= 3 and timer <= 12 else 8) * facing
			_stab_hit(player, Rect2(xl + xoff, yt + (25 if behavior == 4 else 9), 15, 2))
		if timer == 0:
			behavior = behavior + 2 if behavior == 1 or behavior == 2 else 0
			if behavior != 0:
				timer = 16                    # DUR_ATK_STAB
	if enemy_shield_clank(player):            # :42-45
		return
	go_cs()
	go_cam()
	if go_out_y():
		return
	gob_2a(player)
	if clanked:
		return
	collide_pc(player)
	go_update_y(VSPD_GRAV)
	if cs & 8:
		vspd = 16
	if cs & 4:
		go_land()
	gob_1((cs & 4) != 0)
	go_cs()
	if not (cs & 3):
		step_x_44()
	# shield: track the player's height in the air / their inputs on the ground
	if player.ogr != 0:
		shield_idx = 1 if (player.yt + 5) >= yt else 2
	elif GameInput.attack_pressed:
		shield_idx = 1 if player.down_held() else 2
	facing = _dir_to_pc(player)
	var grounded := (cs & 4) != 0
	if grounded and (rnd & 31) == 0:
		yt -= 1
		hspd = (24 * facing) & 255            # HSPD_JUMP
		vspd = 200                            # JUMP_VEL
		return
	if grounded:
		if player.hspd != 0:
			hspd = player.hspd
		elif GameObj.gcounter1 & 64:
			hspd = 8
		else:
			hspd = 248
		hspd = (hspd >> 1) | (hspd & 128)
	if not grounded or behavior == 0:
		counter = (counter + 1) & 255
		if (counter & (31 if ver == 2 else 63)) == 0:
			behavior = 2 if (rnd & 2) else 1   # draw low / high
			timer = 24                         # DUR_ATK_DRAW


## Fokkeru_update.gml: Flame2 lob every 64f, random low hops.
func _tick_fokkeru(player: Player) -> void:
	var rnd := GmRandom.value(update_idx)
	gob_1(true)
	go_cs()
	if not (cs & 3):
		step_x_44()
	facing = _dir_to_pc(player)
	counter = (counter + 1) & 255
	if (counter & 63) == 0:                   # Flame2 ver 1, between the two steps
		var p := _shoot("flame2v1", xl, yt, facing)
		if p != null:
			p.vspd = 224
			p.hspd = (16 * facing) & 255
	go_update_y(VSPD_GRAV)
	go_cs()
	gob_2(player)
	collide_pc(player)
	if cs & 4:
		solid_clip_correction(1 if vspd != 0 and vspd < 128 else 0)
		var v := (rnd >> 1) & 3
		hspd = 4 << (1 if v > 1 else 0)
		if v & 1:
			hspd = (256 - hspd) & 255
		vspd = (240 << (rnd & 1)) & 255
	go_vspd_update1()


## ShieldHB in world space (same table as the fencers).
func shield_rect() -> Rect2:
	if shield_idx <= 0:
		return Rect2()
	var r: Array = CombatData.shield_hb(shield_idx)
	if int(r[3]) <= 0:
		return Rect2()
	var xoff: int = int(r[0]) if facing > 0 else int(r[1])
	return Rect2(xl + xoff, yt + int(r[2]), int(r[3]), int(r[4]))


# What the udp scripts set
var _pc: Player = null          # global.pc
var udp_flip := false
var udp_tex: Texture2D          # the body, drawn last
var udp_yoff := 0               # draw_yoff: Tektite's body alone
var udp_legs: Texture2D         # Legs_sprite, sprBtm: under the body
var udp_legs_y := 0
var udp_arm: Texture2D          # Arm_sprite: under both
var udp_arm_x := 0
var udp_chain := false          # can_draw_chain


func udp() -> void:
	udp_flip = facing < 0                                   # GO_udp_1.gml
	match kind:
		Kind.TEKTITE:
			# Tektite_udp.gml:2-17: the pose of its body box; it sinks onto its legs, which
			# stay at +$10 (Tektite_draw.gml:7)
			udp_tex = _tex_a if body_hb_idx == 2 else _tex_b
			udp_yoff = (counter ^ 255) if counter & 128 else counter
			udp_legs = _tek_legs
			udp_legs_y = 16
		Kind.STALFOS:
			_udp_stalfos()
		Kind.FOKKA:                                         # Fokka_udp.gml
			udp_tex = _fokka_body_tex()
			udp_arm = _fokka_arm_sprite()
			if behavior != 0:
				udp_arm_x = _fokka_arm_xoff()
		Kind.FOKKERU:                                       # Fokkeru_udp.gml
			udp_tex = _tex_b if counter & 16 else _tex_a
			udp_legs = _foku_btm[1] if counter & 8 else _foku_btm[0]


func _draw() -> void:
	if not udp_shown():
		return
	if udp_chain and _chain_tex != null:
		# Stalfos_draw.gml:6-17: links at 5 px pitch from the ceiling down to the hang anchor
		var lx := float((ww >> 1) - (_chain_tex.get_width() >> 1))
		for i in chain_count:
			draw_texture(_chain_tex, Vector2(lx, ceiling_y + 1 + 5 * i - position.y))
	# GM draw: anchor-centred + sprite origin, mirrored about the anchor when
	# facing LEFT (GM xScale = facing_dir; unflipped art faces right).
	if udp_arm != null:
		draw_gm(udp_arm, udp_flip, Vector2(udp_arm_x, 0))
	if udp_legs != null:
		draw_gm(udp_legs, udp_flip, Vector2(0, udp_legs_y))
	draw_gm(udp_tex, udp_flip, Vector2(0, udp_yoff))


## Body pose: grounded walk<->idle toggle (gate 8 pacing / 4 chasing) by shield
## height; JUMP while rising; idle otherwise. Idle1/2 already live in _tex_a/_tex_b.
func _fokka_body_tex() -> Texture2D:
	var high := shield_idx == 2
	if cs & 4:                                         # grounded
		var sp := hspd if hspd < 128 else 256 - hspd   # abs8b(hspd)
		var gate := 8 if sp < 16 else 4                # 4 << (|hspd| < HSPD_CHASE 16)
		if hspd != 0 and (GameObj.gcounter1 & gate) != 0:
			return _fokka_walk[1] if high else _fokka_walk[0]
		return _tex_b if high else _tex_a
	if vspd & 128:                                     # rising: jump pose
		return _fokka_jump
	return _tex_b if high else _tex_a                  # falling: idle


## Arm sprite by the port's behavior (1 draw-hi, 2 draw-lo, 3 stab-hi, 4 stab-lo).
func _fokka_arm_sprite() -> Texture2D:
	match behavior:
		1: return _fokka_arm[0]      # Draw_high
		2: return _fokka_arm[1]      # Draw_low
		3: return _fokka_arm[2]      # Stab_high
		4: return _fokka_arm[3]      # Stab_low
	return null


## dg_Arm_XOFF lookup: col by high/low + facing, row by draw/stab base + the
## 3-step phase advanced at timer<=12 (PHASE2) / <=2 (PHASE3). timer runs 24->0
## during draw (bvr 1/2) then 16->0 during stab (bvr 3/4).
func _fokka_arm_xoff() -> int:
	var high := behavior == 1 or behavior == 3
	var col := (0 if high else 1) + (2 if facing < 0 else 0)
	var is_draw := behavior == 1 or behavior == 2
	var row := 0 if is_draw else 3
	var t := gm_timer(timer)
	if t <= 12:
		row += 1
	if t <= 2:
		row += 1
	return FOKKA_ARM_XOFF[col][row]


## Stalfos_init2:27-41 (mod_STALFOS_CHAIN): scan UP from the authored spawn for
## the ceiling (solid OR one-way — find_row_solid bits 3), +1 row when found;
## chain link = sprite 572 (4px) + 1 = 5px pitch; the hang anchor re-snaps to
## CEILING + 5·(links−1) + 3 so a whole number of links fits.
func _setup_chain() -> void:
	_chain_setup = true
	var spawn_y := yt                        # first tick: still the authored y
	ceiling_y = (spawn_y >> 8) << 5          # GM default (page-relative)
	if not solid.is_empty() and solid_w > 0:
		var col := clampi((xl + (ww >> 1)) >> 3, 0, solid_w - 1)
		var row := clampi(spawn_y >> 3, 0, solid_h - 1)
		var found := -1
		while row >= 0:
			if solid[row * solid_w + col] & 3:
				found = row
				break
			row -= 1
		if found >= 0:
			ceiling_y = (found + 1) << 3     # CEILING_Y += (found); << 3
	chain_count = maxi(1, (spawn_y - ceiling_y) / 5 + 1)
	hang_y = ceiling_y + 5 * (chain_count - 1) + 3
	yt = hang_y
	position = Vector2(xl, yt)


## Stalfos_udp.gml: the legs (walk toggle), the body (pose = behavior on the ground) and
## the sword arm at +16 while it stabs there.
func _udp_stalfos() -> void:
	udp_arm = null
	var body_i := 0
	var legs_i := 0
	if vspd == 0 and dropped:                             # :5-14
		udp_arm_x = 16 * facing
		if behavior >= 2:
			udp_arm = _arm
		elif GameObj.gcounter1 & 8:
			legs_i = 1                                    # walk cycle
		body_i = behavior
	elif vspd < 128:                                      # :19-32 hanging or falling
		var close := not dropped or not is_instance_valid(_pc) \
			or ((_pc.xl - xl - 1 + int(_pc.xl >= 0 and _pc.xl <= 7) + 48) & 255) < 96   # goDist1
		body_i = 3 if close else 0
		legs_i = 3 if close else 1
	else:                                                 # rising
		legs_i = 2
	udp_tex = _body[body_i]
	udp_legs = _legs[legs_i]
	udp_chain = not dropped and vspd == 0                 # :38-40
