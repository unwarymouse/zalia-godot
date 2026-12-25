class_name EnemyBot
extends GameObj
## Bot and Myu: Bot_update.gml, init_vars_Bot.gml, Bot_init2.gml, Myu_init2.gml.

const WW := 16
const HH := 16

const HSPD_JUMP := 16        # 1.0 px/f
const INIT_VEL := 229        # -27 -> -1.69 px/f
const TERM_VEL := 80         # 5.0 px/f
const VSPD_INC := 2          # gravity per frame (2/16 px/f^2)
const HSPD_WALK1 := 32       # init_vars_Bot HSPD_WALK1=$20 (2 px on pulse frames)
const HSPD_WALK2 := 64       # HSPD_WALK2=$40 (4 px on pulse frames)

var dead := false
var ver := 1
var is_myu := false          # Myu_A: Bot_update brain, walk-only, own art/stats
# Bot_update walk FSM (init_vars_Bot / Bot_update DA75-DAA4)
var abl_walk := true         # v1 defaults; set_version()/set_myu() reconfigure
var abl_jump := true
var abl_run := false         # Bit/Nyb fast-slow alternation
var is_idle := true
var walk_dir := 1
var timer := 0               # idle $C0-FF / walk $40-7F periods
var counter := 0             # advances only while it walks
var ver2_stagger := 0        # Bit wave offset ((ver2_inst << 5) & 192, Bot_init2)


## Bot_init2 GO_init_palidx: ver1=BLU, ver2=RED, ver3=PUR(prop2), ver4=PUR.
## Vitals from GObjData Bot rows: v1 BLU hp4 xp2, v2+ hp3 xp2; area overrides
## from Bot_init2 (WestA/TownA v1 hp3, PalcG v1 hp48/xp10, EastA v2 hp4).
## Abilities: v1 WALK+JUMP, v2 Bit WALK+RUN, v3 close-jump special, v4 Nyb
## WALK+RUN always-fast.
func set_version(v: int) -> void:
	ver = v
	var vhp := 4 if v == 1 else 3
	var vxp := 2
	if v == 1:
		match GameObj.area_prefix:
			"WestA", "TownA": vhp = 3
			"PalcG":
				vhp = 48       # dl_HP[$11]
				vxp = 10       # dl_XP[$0A]
	elif v == 2 and GameObj.area_prefix == "EastA":
		vhp = 4
	set_vitals(vhp, vxp)
	abl_walk = v in [1, 2, 4]
	abl_jump = v == 1
	abl_run = v in [2, 4]
	match v:
		1: apply_mob_palette("BLU")
		2: apply_mob_palette("RED")
		3, 4: apply_mob_palette("PUR")
		_: apply_mob_palette("ORG")


## Bot_init2.gml:34-49: ver2_inst = this Bit's rank by update_idx among the
## live ver-2 Bot_A. GM runs init2 after the dl_gob1 slot is taken
## (GameObject_create.gml:86, :128); both spawn paths register the slot before
## add_child, so _enter_tree is the first point where it is known.
func gm_ver2_rank() -> int:
	var rank := 0
	for o in GameObj.dl_gob1:
		if o == null or not is_instance_valid(o) or not (o is EnemyBot):
			continue
		var b := o as EnemyBot
		if b != self and b.ver == 2 and not b.is_myu and not b.dead \
				and not b.is_queued_for_deletion() and b.update_idx < update_idx:
			rank += 1
	return rank


func _enter_tree() -> void:
	if ver == 2 and not is_myu:
		ver2_stagger = (gm_ver2_rank() << 5) & 192


## Myu (Myu_update == Bot_update; Myu_init2): walk-only wanderer, BLU,
## hp3 xp3 base; PalcC-F xp5; PalcG/H hp24 xp10.
func set_myu() -> void:
	is_myu = true
	abl_walk = true
	abl_jump = false
	abl_run = false
	var vhp := 3
	var vxp := 3
	match GameObj.area_prefix:
		"PalcC", "PalcD", "PalcE", "PalcF":
			vxp = 5            # dl_XP[$05]
		"PalcG", "PalcH":
			vhp = 24           # dl_HP[$0D]
			vxp = 10           # dl_XP[$0A]
	set_vitals(vhp, vxp)
	apply_mob_palette("BLU")   # Myu_init2:9
	drop_class = CombatData.drop_class("Myu_A")

static var _tex_myu1: Texture2D
static var _tex_myu2: Texture2D
static var _tex_norm: Texture2D
static var _tex_squish: Texture2D
static var _tex_ball: Texture2D
static var _tex_eye1: Texture2D
static var _tex_eye2: Texture2D


func _init() -> void:
	set_cs_row(4)
	oneway_uses_vsub = true  # GOs qualify one-ways with vspd>>4
	ogr = 0
	_init2_vitals()


## The init2 overrides of the data row: Bot_init2.gml:50-96, Myu_init2.gml:16-20.
func set_combat(nm: String, v: int) -> void:
	super(nm, v)
	if is_myu:
		if GameObj.area_prefix in ["PalcG", "PalcH"]:
			attack_level = 4
	elif v == 1:
		match GameObj.area_prefix:
			"WestA", "TownA":
				attack_level = 1
			"PalcG":
				attack_level = 4
		if GameObj.area_prefix == "TownA":
			drop_class = 0                # DROP_BITS = 0


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		_tick_live(player)
	position = Vector2(xl, yt)
	queue_redraw()


## Bot_update.gml. The speed it had last stays with it: it goes off a ledge at the
## 2 or 4 px a frame of its last shuffle.
func _tick_live(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)
		return
	var rnd := GmRandom.value(update_idx)
	if abl_jump and cs & 4:                   # :8-29
		var jump := (rnd & 127) == 0
		var ver3 := ver == 3 and not is_myu
		if ver3:                              # (ver 3 has no abilities: never read)
			jump = (rnd & 8) != 0 \
				and absi(xl - player.xl) <= 24 + GmEngineRng.irandom(12) \
				and yt + (HH >> 1) >= GmView.yt and yt + (HH >> 1) <= player.yt + player.hh() + 24
		# :17 one that is not hostile only hops in the counter1 bit-6 half
		if jump and (not harmless or (GameObj.gcounter1 & 64) != 0):
			hspd = (HSPD_JUMP * (1 if xl < player.xl else -1)) & 255
			vspd = INIT_VEL
			ogr = 1
			if ver3:
				abl_walk = true
	var falling := vspd < 128
	go_update_y(VSPD_INC)
	if falling:
		vspd = mini(vspd, TERM_VEL)
	go_cs()
	gob_2(player)
	collide_pc(player)
	if cs & 4:
		go_land()
	go_vspd_update1()
	if cs & 8 and cs & 4 and cs & 3:          # :50-60 squeezed: its centre to the cell edge
		xl = ((((xl + 8) >> 3) + (1 if hspd & 128 else 0)) << 3) - 8
	if cs & 4:
		ogr = 0
	elif ogr == 0:
		ogr = 2
	if (cs & 4) == 0:
		if (cs & 3) == 0:
			step_x_44()
		return
	if not abl_walk:
		return
	if not is_idle:                           # :72-108 two steps in every 16 frames
		var c15 := counter & 15
		if c15 == 15 or c15 == 3:
			var fast := ver == 4 and not is_myu       # Nyb: always fast
			if not fast and abl_run:
				# Bit: 128-frame fast/slow wave, staggered per instance
				fast = ((GameObj.gcounter1 - ver2_stagger) & 255) < 128
			hspd = ((HSPD_WALK2 if fast else HSPD_WALK1) * walk_dir) & 255
			if (cs & 3) == 0:
				step_x_44()
		counter = (counter + 1) & 255
	if timer == 0:
		is_idle = not is_idle
		timer = (0xC0 if is_idle else 0x40) | (rnd & 63)
		walk_dir = 1 if (rnd & 1) == 0 else -1        # sign_(~_RAND & 1)


func _init2_vitals() -> void:
	set_vitals(3, 2)  # dl_HP[3]=3, low XP
	drop_class = CombatData.drop_class("Bot_A")


func _die() -> void:
	dead = true
	hide()
	queue_free()


func place_at(cell_x: int, cell_y: int) -> void:
	xl = cell_x << 3
	yt = (cell_y << 3) - HH
	position = Vector2(xl, yt)


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


# What the udp scripts set: Bot_udp.gml, Myu_udp.gml
var udp_open := false          # Myu: spr_Myu2, spikes out
var udp_squish := false
var udp_ball := false


func udp() -> void:
	var turning := not is_idle and (counter & 12) == 0
	udp_open = turning
	udp_ball = turning
	udp_squish = is_idle and (GameObj.gcounter1 & 4) == 0


func _draw() -> void:
	if not udp_shown():
		return
	if is_myu:
		# Myu_init2 dl_sprites: [0] spr_Myu1, [1] spr_Myu2 (spikes out while moving)
		if _tex_myu1 == null:
			_tex_myu1 = load("res://assets/enemies/spr_Myu1_0.png")
			_tex_myu2 = load("res://assets/enemies/spr_Myu2_0.png")
		draw_texture(_tex_myu2 if udp_open else _tex_myu1, Vector2(0, draw_y))
		return
	if _tex_norm == null:
		_tex_norm = load("res://assets/enemies/spr_Bot_Norm_0.png")
		_tex_squish = load("res://assets/enemies/spr_Bot_Squish_0.png")
		_tex_ball = load("res://assets/enemies/spr_Bot_Ball_0.png")
		_tex_eye1 = load("res://assets/enemies/spr_Bot_Eyes_1a_0.png")
		_tex_eye2 = load("res://assets/enemies/spr_Bot_Eyes_1b_0.png")
	# Bot_udp: idle = norm/squish on the global counter bit 2 (squish eyes);
	# moving = norm/ball on the WALK counter (&$C clear = ball 4/16, eyes -2).
	var body := _tex_norm
	var eyes := _tex_eye1
	var eyes_off := Vector2.ZERO
	if udp_squish:
		body = _tex_squish
		eyes = _tex_eye2
	elif udp_ball:
		body = _tex_ball
		eyes_off = Vector2(0, -2)
	draw_texture(body, Vector2(0, draw_y))
	draw_texture(eyes, eyes_off + Vector2(0, draw_y))
