class_name BossHorsehead
extends BossWalker
## Horsehead (Palace 1 boss), Horsehead_update/udp/draw.gml; the walk is BossWalker's.
## He turns only every 32 frames while idle. The mace is live in both attack states:
## behind him on the drawback, in front on the swing. ShieldHB row 8 covers his body;
## only the head, 10 px above yt, can be hurt.

enum { IDLE, DRAWBACK, SWING }

const WW := 16
const HH := 48                  # GM placement = his 16x48 base sprite (306):
								# hh = sprite height, yt = spawn_y - 24. The
								# combat boxes/sensors hang off THIS yt.
const DISTANCE1 := 32
const DURATION1 := 15

var ww := WW                    # draw_gm anchor dims
var hh := HH
var state: int = IDLE
var timer := 0
var head_scale := -1            # the head watches Link independently
var head_off := 0
var _pose := [IDLE, -1, false]  # attack state, facing, legs: as drawn
var proj_timer := 16            # quest 2: ProjAttack_timer1 (init2:49)

static var _tex := {}


func _init() -> void:
	# dg_CS_OFF row 5 (single top/btm points, evaluated from the GML table)
	cs_top = [Vector2i(8, 10), Vector2i(8, 10)]
	cs_btm = [Vector2i(8, 32), Vector2i(8, 32)]
	cs_rgt = [Vector2i(14, 7), Vector2i(14, 24)]
	cs_lft = [Vector2i(2, 7), Vector2i(2, 24)]
	oneway_uses_vsub = true
	shield_idx = 8                           # Horsehead_init2.gml
	# GM hp_idx 15 -> 32 (the PalcE rematch is the +3 row: 56); xp_idx 21|22.
	# QUEST 2 (Horsehead_init2.gml:30-37, which runs BEFORE the dungeon_num
	# rematch bump at :38-43): HP_IDX=20 -> dl_HP[20]=72, XP_IDX 21+2=23 ->
	# 200; the rematch +3/+1 stacks on top -> dl_HP[23]=112 / dl_XP[24]=250.
	var rematch := GameObj.area_prefix == "PalcE"
	if SaveGame.quest_num > 1:
		set_vitals(112 if rematch else 72, 250 if rematch else 200)
	else:
		set_vitals(56 if rematch else 32, 150 if rematch else 100)
	is_boss = true
	apply_mob_palette("RED")
	if _tex.is_empty():
		for n in ["head1", "body1A", "body1B", "body1C"]:
			_tex[n] = load("res://assets/enemies/spr_Horsehead_%s_0.png" % n)
		_tex["mace1A"] = load("res://assets/enemies/spr_Boss_mace1A_0.png")
		_tex["mace1B"] = load("res://assets/enemies/spr_Boss_mace1B_0.png")
		_tex["legsA"] = load("res://assets/enemies/spr_Boss_legs1A_0.png")
		_tex["legsB"] = load("res://assets/enemies/spr_Boss_legs1B_0.png")


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


var _anchored := false


## GM init2 order runs at ROOM LOAD: main places the raw data spawn, sets
## director.arena_x, then add_child fires this. Probes call anchor_spawn
## directly with a synthetic PC centre.
func _ready() -> void:
	var mn := get_parent()
	if _anchored or mn == null or solid.is_empty() or director.arena_x < 0:
		return
	var pc = mn.get("player") if "player" in mn else null
	if pc != null:
		var view_yc: int = GmView.yc()   # Boss_init_2.gml:10 / Boss_init_2a.gml:1 viewYC() (view placed before objects)
		anchor_spawn(pc.xl + 8, view_yc)


## Horsehead_init2.gml:56 `Boss_init_2b(-1)`: keep the authored |xc - arena_x|
## and flip to the side AWAY from the PC (sign_(0) = -1 -> PC at/right of the
## centre puts him LEFT). Placement sprite 306 spr_Horsehead_body1A 16x48 ->
## ww_ = 8. Y is untouched: raw data spawn (PalcA_012 (512,168) -> feet 216 =
## the floor; BOSS_CHAIN_PLAN SS6.11).
func anchor_spawn(pc_x: int, view_yc: int = -1) -> void:
	_anchored = true
	director.prepare_arena(self, view_yc)      # Boss_init_2 runs first (init2 order)
	xl = director.init_2b_xc(xl + 8, pc_x) - 8
	position = Vector2(xl, yt)


## Horsehead_update.gml.
func tick(player: Player) -> void:
	if not boss_begin(player):
		return
	if boss_update_2(player):
		show_now()
		return
	if state != IDLE:                        # SwordHB 14 x 1, one larger (HB_ADJ_W/H)
		boss_blade(player, Rect2(xl + (-16 if state == DRAWBACK else 16) * facing, yt + 25, 15, 2))
	if state != IDLE and timer == 0:
		state = SWING if state == DRAWBACK else IDLE
		timer = DURATION1
	if SaveGame.quest_num > 1 and not director.quiet:
		_throw_mace(player)
	if boss_update_3(player, DISTANCE1, state != IDLE, state == IDLE):
		state = DRAWBACK
		timer = DURATION1
	show_now()


## Horsehead_update.gml:41-77, the second quest: far away and facing Link he winds up and
## lets the mace go.
func _throw_mace(player: Player) -> void:
	var far := absi(player.xl - xl) >= DISTANCE1 + 16          # DISTANCE2
	var sees := facing == dir_to_pc(player)
	if state == IDLE and far:
		if proj_timer > 0:
			proj_timer -= 1
		if proj_timer == 0 and sees:
			state = DRAWBACK
			timer = DURATION1
	elif state == SWING and timer == DURATION1 - 1:
		var mn := get_parent()
		if sees and far and mn != null and mn.has_method("spawn_enemy_shot"):
			# GOC1 Mace1 ver 1, its centre at (x + 10 * dir, yb - 22): the 8x16 box
			var pr = mn.spawn_enemy_shot("mace1", xl + 4 + 10 * facing, yt + HH - 30, facing, self)
			if pr != null:
				pr.apply_mob_palette("RED")          # palidx_def
		proj_timer = 96 + GmEngineRng.irandom(32) * _sign_irandom1() + timer
		proj_timer = maxi(proj_timer, 80)            # DURATION3


## Horsehead_udp.gml: the head watches Link even when the body faces away, until he dies.
func udp() -> void:
	var to_pc := facing if _pc == null or boss_ceremony_active() else dir_to_pc(_pc)
	head_off = 2 * to_pc if to_pc != facing else 0
	head_scale = to_pc
	_pose = [state, facing, stride()]


func _draw() -> void:
	director.draw_hp_bar(self)   # boss-side vertical bar (Phase 4, §6.13)
	# explosion shower = pooled BossExplosion GOCs (boss_death_tick); the
	# body stays drawn until the flash cue
	if boss_explo_draw():
		return
	elif dstate != DState.NORMAL and not boss_ceremony_active() and not death_body_visible():
		death_draw()
		return
	# (during the 127f dying strobe the body draws normally, modulated)
	var body: Texture2D = _tex.get("body1A")
	var mace: Texture2D = null
	var mace_off := 0
	var face: int = _pose[1]
	match int(_pose[0]):
		DRAWBACK:
			body = _tex.get("body1B")
			mace = _tex.get("mace1A")
			mace_off = -16 * face
		SWING:
			body = _tex.get("body1C")
			mace = _tex.get("mace1B")
			mace_off = 16 * face
	# GM draw order: head (own flip, behind) -> body -> mace -> legs at +8
	draw_gm(_tex.get("head1"), head_scale < 0, Vector2(head_off, 0))
	draw_gm(body, face < 0)
	if mace != null:
		draw_gm(mace, face < 0, Vector2(mace_off, 0))
	draw_gm(_tex.get("legsB") if _pose[2] else _tex.get("legsA"), face < 0, Vector2(0, 8))


## sign_(irandom(1)): +1 when the draw is 1, else -1 (sign_.gml)
static func _sign_irandom1() -> int:
	return 1 if GmEngineRng.irandom(1) == 1 else -1
