class_name BossGooma
extends BossWalker
## Gooma (Palace 5 guard), Gooma_update/udp/draw.gml; the walk is BossWalker's. Close to
## Link he swings the ball around himself for 47 frames, then lashes out for 15; the ball
## hurts all the while. ShieldHB row 7 covers his upper half. (The second Gooma's flames
## are switched off in the original: mod_Gooma_Projectile_1 = 0.)

enum { IDLE, DRAWBACK, SWING }

const WW := 24
const HH := 48

# Gooma_udp weapon tables (all GM literals, sign-extended):
# DRAWBACK orbit "04FCF8FC 040C100C" / "080C141C 201C140C" (idx = timer>>1,
# mirrored ^7 when facing right); SWING lash x "24282C30 34382C20" right /
# "E4E0DCD8 D4D0DCE8" left (idx = (counter1>>1)&7).
const BALL_X_ORBIT := [4, -4, -8, -4, 4, 12, 16, 12]
const BALL_Y_ORBIT := [8, 12, 20, 28, 32, 28, 20, 12]
const BALL_X_SWING_R := [36, 40, 44, 48, 52, 56, 44, 32]
const BALL_X_SWING_L := [-28, -32, -36, -40, -44, -48, -36, -24]

var ww := WW                 # _anchor() reads these for draw_gm
var hh := HH
var state: int = IDLE
var timer := 0
var blade := Vector2i.ZERO       # SwordHB_xoff / _yoff
var _pose := ["1a", -1, false, false, 0]   # body, facing, ball, chain, chain x: as drawn

static var _tex := {}


func _init() -> void:
	cs_top = [Vector2i(6, 0), Vector2i(18, 0)]
	cs_btm = [Vector2i(6, 48), Vector2i(18, 48)]
	cs_rgt = [Vector2i(23, 8), Vector2i(23, 40)]
	cs_lft = [Vector2i(1, 8), Vector2i(1, 40)]
	oneway_uses_vsub = true
	shield_idx = 7                           # Gooma_init2.gml
	set_vitals(144, 500)     # ver-1 q1 default; configure_ver() is authoritative
	is_boss = true
	apply_mob_palette("RED", dungeon_scene)       # GameObjectData_Create.gml:852 PIb
	if _tex.is_empty():
		_tex["1a"] = load("res://assets/enemies/spr_Gooma_1a_0.png")
		_tex["1b"] = load("res://assets/enemies/spr_Gooma_1b_0.png")
		_tex["2a"] = load("res://assets/enemies/spr_Gooma_2a_0.png")
		_tex["2b"] = load("res://assets/enemies/spr_Gooma_2b_0.png")
		_tex["3a"] = load("res://assets/enemies/spr_Gooma_3a_0.png")
	# Weapon_PALIDX = PI_MOB_BLU (Gooma_init2:23)
	_tex["ball"] = Palette.baked_mob_texture(
		"res://assets/enemies/spr_Boss_Spike_ball_1a_0.png", "BLU")
	_tex["chain"] = Palette.baked_mob_texture(
		"res://assets/enemies/spr_Boss_Spike_ball_Chain_1a_0.png", "BLU")


var ver := 1


## Called by Main once `ver` is known. GM Gooma_init2.gml:16-44 OVERRIDES the
## data grid: ver-1 HP_IDX = 25 (q1) / 27 (q2) -> dl_HP[25]=144 / [27]=192;
## ver-2 HP_IDX = 36 both quests -> dl_HP[36]=576 (the PalcG_029 rematch).
## GameObjectData_Create.gml:1954-1955 XP_IDX $1B / $22 -> 500 / 1500, one up in quest 2
## (Gooma_init2.gml:52-56) -> 600 / 1700.
## Ver 2 is red and repaints the room's red palette (Gooma_init2.gml:44-48).
func configure_ver(v: int) -> void:
	ver = v
	var q2 := SaveGame.quest_num > 1
	set_vitals(576 if v == 2 else (192 if q2 else 144),
		StatTables.DL_XP_DEFAULT[(34 if v == 2 else 27) + int(q2)])
	if v == 2:
		pal_override = "RED"
		Palette.change_room_mob("RED", Palette.MOB_RED1)
		apply_mob_palette("RED", dungeon_scene)


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


var _anchored := false


func _ready() -> void:
	var mn := get_parent()
	if _anchored or mn == null or solid.is_empty() or director.arena_x < 0:
		return
	var pc = mn.get("player") if "player" in mn else null
	if pc != null:
		var view_yc: int = GmView.yc()   # Boss_init_2.gml:10 / Boss_init_2a.gml:1 viewYC() (view placed before objects)
		anchor_spawn(pc.xl + 8, view_yc)


## Gooma_init2.gml:8-9: Boss_init_2() then Boss_init_2b(-1) -- the authored-
## distance side flip (placement sprite 322 spr_Gooma_Placement 24x48 ->
## ww_ = 12). Y is NEVER touched: raw spawn_yt (PalcE_006 (504,160) -> feet
## 208, on the floor from frame 0 -- GM has no ground snap and no gravity for
## Gooma: Boss_update_2 calls updateX() only).
func anchor_spawn(pc_x: int, view_yc: int = -1) -> void:
	_anchored = true
	director.prepare_arena(self, view_yc)      # Boss_init_2 runs first (init2 order)
	xl = director.init_2b_xc(xl + 12, pc_x) - 12
	position = Vector2(xl, yt)


## Gooma_update.gml.
func tick(player: Player) -> void:
	if not boss_begin(player):
		return
	if boss_update_2(player):
		show_now()
		return
	if state != IDLE:                        # SwordHB 14 x 1, one larger (HB_ADJ_W/H)
		boss_blade(player, Rect2(xl + blade.x, yt + blade.y, 15, 2))
	if state != IDLE and timer == 0:
		if state == DRAWBACK:
			state = SWING
			timer = 15
		else:
			state = IDLE
			timer = 32
	var dir := dir_to_pc(player)
	if (GameObj.gcounter1 & 31) == 0:
		facing = dir
	if not boss_update_3b(dir):
		hspd = 0
	if boss_update_3a(player, 64, state != IDLE) and timer == 0:
		state = DRAWBACK
		timer = 47
	show_now()


## Gooma_udp.gml: the body, and where the ball is. The lash is only there while he and
## the ball are on screen; otherwise the box keeps its x and sinks 9 px at each call (:80-82).
func udp() -> void:
	var gc := GameObj.gcounter1
	var dying := boss_ceremony_active()          # pending_death: no attack, no ball
	var body := "1a"
	if hspd != 0 or state != IDLE:
		body = "2b" if stride() else "2a"
		if state == SWING and not dying:
			body = "3a"
		elif state == DRAWBACK and not dying:
			body = "1b" if gc & 8 else "1a"
	var ball := false
	var chain := false
	if dying:
		_pose = [body, facing, false, false, _pose[4]]
		return
	if state == DRAWBACK:
		var i := (timer >> 1) & 7
		if facing > 0:
			i ^= 7
		blade = Vector2i(BALL_X_ORBIT[i], BALL_Y_ORBIT[i])
		ball = true
	elif state == SWING and xl - 8 >= GmView.xl and xl + WW <= GmView.xl + GmView.w:
		var lash: int = (BALL_X_SWING_R if facing > 0 else BALL_X_SWING_L)[(gc >> 1) & 7]
		if xl + lash >= GmView.xl and xl + lash <= GmView.xl + GmView.w:
			blade = Vector2i(lash, 18)
			ball = true
			chain = true
	if state != IDLE and blade.y != 0:
		blade.y += 9
	_pose = [body, facing, ball, chain,
		blade.x + (-24 if facing > 0 else 16) + ((gc & 1) << 3) + 4]


func _draw() -> void:
	director.draw_hp_bar(self)   # boss-side HP bar (Phase 4-tail)
	# explosion shower = pooled BossExplosion GOCs (boss_death_tick); the
	# body stays drawn until the flash cue
	if boss_explo_draw():
		return
	elif dstate != DState.NORMAL and not boss_ceremony_active() and not death_body_visible():
		death_draw()
		return
	# Gooma_draw.gml:5-8: two links of the chain, the body, the ball
	if _pose[3]:
		for k in 2:
			_draw_weapon(_tex.get("chain"), Vector2(_pose[4] + 16 * k, (HH >> 1) + draw_y))
	draw_gm(_tex.get(_pose[0]), _pose[1] < 0)
	if _pose[2]:
		_draw_weapon(_tex.get("ball"), Vector2(blade.x + 8, blade.y - 1))


## Draw a weapon sprite at `at` (from the place he is drawn at) through its GM origin, turned
## as he is (Gooma_draw.gml:5-8, xScale).
func _draw_weapon(tex: Texture2D, at: Vector2) -> void:
	if tex == null:
		return
	# baked ImageTextures have no resource_path; both weapon pieces share the
	# centred 8x16/16x16 origins, so read them from the known meta rows
	var nm := "spr_Boss_Spike_ball_Chain_1a" if tex == _tex.get("chain") \
		else "spr_Boss_Spike_ball_1a"
	var m := SpriteMeta.info(nm)
	draw_set_transform(at, 0.0, Vector2(-1 if _pose[1] < 0 else 1, 1))
	draw_texture(tex, -Vector2(int(m[2]), int(m[3])))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
