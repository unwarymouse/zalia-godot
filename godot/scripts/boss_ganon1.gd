class_name BossGanon1
extends GameObj
## Ganon1 — the Moai statue of Dragmire Tower (_PalcH_1C, tile PalcH_064).
## W5 Ganon endgame Phase 2 (notes/unported_mechanics/RESEARCH_GANON_FORMS.md
## §3). Sources: Ganon1_init1/init2/update/update_battle(+_1/_2/_2a/_3)/cs4/
## udp/draw, Ganon_init_1, Boss_init_2 (ZALiA-src/scripts, re-verified against
## extracted/code).
##
## The GM shape, kept exactly:
##  - NO ArenaGates, NO camera pin, NO standard boss frame: Boss_init_2.gml:70
##    excludes ancestor Ganon (obj 36) from gate creation and no Ganon script
##    calls Boss_update_start — the room scrolls normally. The director here is
##    ONLY the Boss_init_2 arena scan (prepare_arena); frame_gate is never
##    called and view_locked stays false (main._boss_cam_pin never fires).
##  - NO boss HP bar: Ganon1_update_battle.gml:7 has `//Boss_HPBar_udp();`
##    commented out. hp 24 (HP_IDX $0D, Ganon1_init1.gml:17) is VESTIGIAL —
##    nothing ever damages him (his react rows never run: no Ganon script calls
##    GOB_body_collide_pc_sword, RESEARCH §0.5). The victory condition is the
##    FLOOR, not his hp.
##  - Summon ritual gate (Ganon1_update.gml:18-20): BOTTLE item
##    (f.items & ITM_BTL1 = 0x200000, g_Create.gml:1735) + quest
##    "_Bottle01_State" (blood; written ONLY by the quest-2 branch of
##    Cutscene_ShadowBoss_2_update.gml:488 — unreachable in quest 1, see
##    DEFERRED.md) + the LAST cast in g.dl_spell_history == SPL_SUMM (256).
##  - Battle: jump pursuit + mid-air freeze + thomp (floor damage when landing
##    vspd >= 72), backward-tell charge, 85/15 DECIDE. His ground-pounds break
##    a 3-layer floor (HPs 5/4/3); the LAST layer crumbling sets the Defeated
##    quest and drops everyone through the room-wide pit exit into _PalcH_20.
##
## Quest keys (GM string builds, hex_str(1) == "01"):
##  - Defeated: get_defeated_dk()+dk_spawn = "_File_Quest01_Defeated_" +
##    "_PalcH_1C_PRIO00" (get_defeated_dk.gml; dk_spawn = rm+_PRIO+hex idx,
##    data_spawn_3a.gml:31 — Ganon1 is rm 1C's first data_spawn).
##  - Fought: dk_spawn+"_Battle_Count_Quest01" (Ganon1_init1.gml:46,
##    Ganon1_update.gml PRE_BATTLE :423-424). GM increments a count; the port's
##    SaveGame.quests is a set — only truthiness is ever read (init2:67).
##  - "_Has_Reached_Ganon1" (Ganon1_init1.gml:225, spoiler gate).

const WW := 64                 # spr_Moai_1a 64x136 (extracted/meta/sprites.json)
const HH := 136
const TERMINAL_VELOCITY := 0x60   # 96 = 6 px/f (Ganon1_init1.gml:14)
const ATK := 9                 # data_go_prop2 Ganon1 atk 9 (combat.json)

const ITM_BTL1 := 0x200000     # g_Create.gml:1735 (_BOTTLE bit)
const SPL_SUMM := 256          # g_Create.gml:1876 _Bit_SUMMON
const QUEST_BLOOD := "_Bottle01_State"        # Cutscene_ShadowBoss_2_update:488
## Ganon1_init1.gml:4-5: BOTH datakeys embed hex_str(f.quest_num) —
## per-quest namespaces (Defeated via get_defeated_dk, Fought via
## "_Battle_Count_Quest" + hex). Threaded to SaveGame.quest_num (#198).
static func quest_defeated_key() -> String:
	return "_File_Quest%02X_Defeated__PalcH_1C_PRIO00" % SaveGame.quest_num
static func quest_fought_key() -> String:
	return "_PalcH_1C_PRIO00_Battle_Count_Quest%02X" % SaveGame.quest_num
const QUEST_REACHED := "_Has_Reached_Ganon1"  # Ganon1_init1.gml:225

# Door-of-blocks seal (Ganon1_init1.gml:164-174 / init2:40-45): 2x2 blocks of
# ts_DungeonH01 tiles $EE/$EF/$FE/$FF sealing the left exit.
const DOOR_TS := "ts_DungeonH01"
const DOOR_TSRC := 0xEE
# Breakable floor (init1:179-197 + update_battle:579-665): 3 layers x 2 rows
# from GROUND_Y. Ground_HP1=4, Ground_HP2=1 -> layer HPs 5/4/3 (5=4+1, 4=3+1,
# 3=2+1). Cracked art TS 13 ts_Man_made_7a_WRB "8E8F9E9F"; crumble art TS 7
# ts_Man_made_1a_WRB "4F4F5F5F" (extracted literals, update_battle:332-343).
const GROUND_HP2 := 1
const LAYER_HPS := [5, 4, 3]
const CRACK_TS := "ts_Man_made_7a_WRB"
const CRACK_TSRC := [0x8E, 0x8F, 0x9E, 0x9F]
const CRUMBLE_TS := "ts_Man_made_1a_WRB"
const CRUMBLE_TSRC := [0x4F, 0x4F, 0x5F, 0x5F]

# GM sub_state enum, ordinals exact (Ganon1_init1.gml:50-70)
enum SS { SUMMON1 = 1, PC_WALK1, PC_POSITION2, PC_POSITION3, SUMMON2, SUMMON3,
	SUMMON4, SUMMON5, SUMMON6, SUMMON7, POUR_BLOOD, RIVIVING, DIALOGUE1,
	PRE_BATTLE, BATTLE, DIALOGUE2, REMOVE_FLOOR1, REMOVE_FLOOR2, DONE }
# GM BattleState enum (init1:75-101). ATTACK3_*/ATTACK4_* exist in GM but every
# case body is an empty `break` (update_battle:348-413) — dead states, omitted.
enum BS { A1_INIT = 1, A1_IDLE, A1_POSITION, A1_JUMP1, A1_JUMP2, A1_THOMP,
	A2_INIT, A2_IDLE, A2_TELL, A2_POSITION, A2_DONE, DECIDE = 21 }

var sub_state: int = SS.SUMMON1
var battle_state: int = BS.A1_INIT
var timer := 0                 # sub_state timer (decrements in the tick head)
var timer1 := 0                # battle timer
var timer2 := 0                # floor rubble-clear timer (9 -> clears at 1)
var attack1_counter := 0
var attack2_counter := 0
var dead := false              # never set (nothing kills him); group protocol
var ww := WW                   # draw_gm anchor reads these
var hh := HH
var _grav := 0                 # GM vspd_grav (post-add gravity, updateY.gml:37)
var hspd_impel := 0            # ATTACK2 accel direction (set_hspd_dir model)
var hspd_dir := 1

# arena (Boss_init_2 default branch — the shared scan, NO gates for obj 36)
var director := BossDirector.new()
var ground_y_gm := 0           # GM GROUND_Y (init2:20 down-scan; NOT the
							   # director's -24 convention)
var ground_y_cur := 0          # GM Ground_y — drops 16 as layers crumble

# door seal
var door_xl := 0
var door_yt := 0
var door_count_max := 0        # DoorBlocks_COUNT = (GROUND_Y-Door_yt)>>4
var door_count := 0

# floor grid: [state, hp] per layer; state 3 norm / 2 cracked / 1 crumble / 0 gone
var floor_state := [3, 3, 3]
var floor_hp := [5, 4, 3]

# summon presentation state
var bottle_can_draw := false
var bottle_flipped := false    # yscale -1 after SUMMON4
var bottle_x := 0
var bottle_y := 0              # centre y (8x16 sprite, origin 4,8)
var bottle_y_min := 0
var liquid_can_draw := false
var liquid_level := 0          # 8..0 (dl_BottleLiquid_SPRITES size = 8)
var blood_can_draw := false
var blood_x := 0
var blood_yt := 0
var blood_yb := 0
var blood_yb_max := 0
var blood_h := 2
const BLOOD_COLOR := Color("#7C0800")   # p.C_ORG4 $00087C BGR (p_init.gml:162)
var crystal_state := 0         # Crystal_sprite_state: 0 empty 1 blue 2 red 3 strobe
var _summon6_frames := 0       # Flash_Bgr_timer==2 proxy (rebuild 30f in)

# PC push / contact (Collision_VER 3, Ganon1_update.gml:555-651)
var pc_is_inside := false
var pc_box := Rect2i(1, 6, 14, 26)   # PC_HB1_XLOFF / YTOFF / W / H (Ganon1_init1.gml:18-21)
var pc_x_min := 0
var pc_x_max := 0
## PC_LOCK_ALL with bit 4 (vertical update) clear: the PC keeps falling
## under the lock (Ganon1_update.gml:23,66)
const PC_LOCK_NO_VSPD := 16777211
var walking_pc_to_target := false
var _pc_prev_cx := 0           # GM pc.x_prev (centre)
var _pc_prev_cy := 0
var _x_prev := 0               # GM x_prev/y_prev (our centre coords)
var _y_prev := 0
## the post-summon walk-off (Ganon1_update.gml:445-449): target centre x, speed
## cap, and the lock mask that lets the PC fall but not jump
const WALK_OFF_X := 168
const WALK_OFF_HSPD_MAX := 16
const PC_LOCK_WALK_OFF := 1019
var _oneway_cells: Array[Vector2i] = []


var _anchored := false
var _music_stopped := false
static var _tex_moai: Texture2D
static var _fx_tex := {}
## Set at dispatch from the scene root's "bgr4_material" meta (main.gd; the
## boss's PARENT is main, the metas live on `current`).
var _mat_bgr4: Material = null       # PALIDX1 = PI_BGR4 (Ganon_init_1.gml:18)
var _mat_bgr4_rebuilt: Material = null
var _mat_red: Material = null        # PALIDX2 = PI_MOB_RED (Ganon_init_1.gml:19)
var _bgr4_is_rebuilt := false
var _fx: GanonFx = null


## fx overlay child: the bottle/blood/crystal draw AFTER the body under their
## own palettes (GM pal_swap_set MOB_RED mid-draw, Ganon1_draw.gml:32 — one
## CanvasItem has one material, so the accessories live on a child).
class GanonFx extends Node2D:
	var b: BossGanon1
	func _draw() -> void:
		if b != null:
			b._draw_fx(self)


func _init() -> void:
	# CS row 26 (init_cs_points_data.gml:459-477, from spr_Moai_1a 64x136):
	# TOP (16,0)(47,0)  BTM (16,136)(47,136)  RGT (63,34)(63,101)  LFT (0,34)(0,101)
	cs_top = [Vector2i(16, 0), Vector2i(47, 0)]
	cs_btm = [Vector2i(16, 136), Vector2i(47, 136)]
	cs_rgt = [Vector2i(63, 34), Vector2i(63, 101)]
	cs_lft = [Vector2i(0, 34), Vector2i(0, 101)]
	set_vitals(24, 0)        # HP_IDX $0D -> dl_HP[13] = 24, VESTIGIAL (init1:17)
	is_boss = true
	director.gates_enabled = false   # obj 36: never gated (Boss_init_2)
	floor_hp = LAYER_HPS.duplicate()
	if _tex_moai == null:
		_tex_moai = load("res://assets/enemies/spr_Moai_1a_0.png") \
			if ResourceLoader.exists("res://assets/enemies/spr_Moai_1a_0.png") else null
	_load_fx_textures()
	_mat_red = Palette.mob_material("RED", GameObj.dungeon_scene)


func _load_fx_textures() -> void:
	# Crystal (Ganon_init_1.gml:36-37 + Ganon1_draw.gml:22-25): SPRITE1 = 1b
	# empty/clear, SPRITE2 = 1a colored. State palettes: 0 -> Crystal_PI RED
	# (stale init default), 1 BLU, 2 RED, 3 strobe PI_MOB_ORG + ((g.counter1 >> 1) & 3)
	# = ORG/RED/BLU/PUR (p_init.gml:367-379 consecutive registration).
	var crb := "res://assets/enemies/spr_Crystal_1b_0.png"
	var cra := "res://assets/enemies/spr_Crystal_1a_0.png"
	if ResourceLoader.exists(crb):
		_fx_tex["cr_empty"] = Palette.baked_mob_texture(crb, "RED")
		_fx_tex["cr_blu"] = Palette.baked_mob_texture(crb, "BLU")
	if ResourceLoader.exists(cra):
		_fx_tex["cr_red"] = Palette.baked_mob_texture(cra, "RED")
		for pi in ["ORG", "RED", "BLU", "PUR"]:
			_fx_tex["cr_s_" + pi] = Palette.baked_mob_texture(cra, pi)
	# Bottle set under forced PI_MOB_RED (Ganon1_draw.gml:32 pal_swap_set):
	# SPRITE2 = 8c full (upright), SPRITE1 = 8d no-top (flipped pour)
	# (Ganon1_init1.gml:130-132).
	var btf := "res://assets/items/spr_Item_Bottle_8c_0.png"
	var bto := "res://assets/items/spr_Item_Bottle_8d_0.png"
	if ResourceLoader.exists(btf):
		_fx_tex["bt_full"] = Palette.baked_mob_texture(btf, "RED")
	if ResourceLoader.exists(bto):
		_fx_tex["bt_open"] = Palette.baked_mob_texture(bto, "RED")
	# dl_BottleLiquid_SPRITES add order 8..1 (init1:143-150); drawn at
	# dl[level-1] (draw:36) — keep the same list order.
	var liq_paths := [
		"res://assets/items/spr_Item_Bottle_8_Liquid_1b_8_0.png",
		"res://assets/items/spr_Item_Bottle_8_Liquid_1b_7_0.png",
		"res://assets/items/spr_Item_Bottle_8_Liquid_1b_6_0.png",
		"res://assets/items/spr_Item_Bottle_8_Liquid_1b_5_0.png",
		"res://assets/items/spr_Item_Bottle_8_Liquid_1b_4_0.png",
		"res://assets/items/spr_Item_Bottle_8_Liquid_1b_3_0.png",
		"res://assets/items/spr_Item_Bottle_8_Liquid_1b_2_0.png",
		"res://assets/items/spr_Item_Bottle_8_Liquid_1b_1_0.png",
	]
	var liq: Array = []
	for p in liq_paths:
		liq.append(Palette.baked_mob_texture(p, "RED") \
			if ResourceLoader.exists(p) else null)
	_fx_tex["liquid"] = liq


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)
	add_to_solid_insts(1)
	solid_box = Rect2i(xl, yt, WW, HH)       # GameObject_create: update_body_hb_1a
	GameObj.ganon1 = self


func _ready() -> void:
	if _fx == null:
		_fx = GanonFx.new()
		_fx.b = self
		_fx.z_index = 1          # accessories over the body (relative z)
		add_child(_fx)
	var mn := get_parent()
	material = _mat_bgr4         # dormant statue palette PI_BGR4 (Ganon_init_1:18)
	if _anchored or solid.is_empty():
		return
	var pc = mn.get("player") if (mn != null and "player" in mn) else null
	if pc != null:
		_take_pc_box(pc)
		var view_yc: int = GmView.yc()   # Boss_init_2.gml:10 / Boss_init_2a.gml:1 viewYC() (view placed before objects)
		anchor_spawn(view_yc)


## Ganon1_init1.gml:18-21: Link's sensor box as he is when the Moai is made; it stays so
## when he changes his form later. (1, 6) 14x26 as a man, (3, 4) 10x12 as a cucco.
func _take_pc_box(pc: Player) -> void:
	var l: Vector2i = pc.cs_lft[0]
	pc_box = Rect2i(l, Vector2i(pc.cs_rgt[0].x - l.x, pc.cs_btm[0].y - l.y))


## Ganon1_init2: Boss_init_2 (arena scan, NO gates — obj 36 excluded at :70),
## then set_xy(id, x, g.rm_h - hh_) — data X kept, feet at the ROOM BOTTOM
## (buried below the floor; the head pokes out). GROUND_Y = get_ground_y down
## from yt (init2:20). Door + pc clamp bounds recomputed; re-fight shortcuts.
func anchor_spawn(view_yc: int) -> void:
	_anchored = true
	if director.arena_x < 0:
		director.arena_x = (solid_w << 3) >> 1   # Boss_init_2.gml:6 default rm_w_
	director.prepare_arena(self, view_yc)
	# set_xy(id, x, g.rm_h - hh_): centre y = rm_h - 68 -> yt = rm_h - 136
	yt = (solid_h << 3) - HH
	position = Vector2(xl, yt)
	SaveGame.set_quest(QUEST_REACHED)            # init1:225
	# GROUND_Y = get_ground_y(x, yt, 1, (rm_row0+26)<<3) (init2:8); x = the
	# centre column, rm_row0 = rm_rows - 32 (g_Room_Start.gml:333).
	ground_y_gm = _get_ground_y(xl + (WW >> 1), yt, 1, ((solid_h - 32) + 26) << 3)
	ground_y_cur = ground_y_gm
	# Door seal geometry (init2:40-45): Door_xl = arena_xl-$10; lintel scan UP
	# from (GROUND_Y>>3)-1 at clm (Door_xl>>3)+1; COUNT = (GROUND_Y-Door_yt)>>4.
	door_xl = director.arena_xl - 0x10
	var drow := _find_row_solid_up((door_xl >> 3) + 1, (ground_y_gm >> 3) - 1,
		(ground_y_gm >> 3) - 6)
	door_yt = (drow + 1) << 3
	door_count_max = (ground_y_gm - door_yt) >> 4
	door_count = 0
	# PC clamp bounds (init2:29-32): csLft1_xoff / csRgt1_xoff against ww_ 8, for a
	# man 1 and 15 -> 7 both ways.
	pc_x_min = (director.arena_xl - 2) + absi(pc_box.position.x - 8)
	pc_x_max = (director.arena_xr + 2) - absi(pc_box.end.x - 8) - 1
	# bottle/blood anchors (init2:24-36)
	bottle_x = xl + (WW >> 1)
	bottle_y = yt - 0x0C
	bottle_y_min = bottle_y - 0x14
	blood_x = bottle_x
	# one-way bookkeeping (init1:203-213): every TID_ONEWY1 (=2) cell
	_oneway_cells.clear()
	for r in solid_h:
		for c in solid_w:
			if solid[r * solid_w + c] == 2:
				_oneway_cells.append(Vector2i(c, r))
	# re-fight shortcuts (init2:57-76)
	if SaveGame.has_quest(quest_defeated_key()):
		yt = (solid_h << 3) + (HH >> 1)          # set_xy(id, x, g.rm_h+hh) — parked below
		position = Vector2(xl, yt)
		timer = 0x18
		sub_state = SS.REMOVE_FLOOR1
	elif SaveGame.has_quest(quest_fought_key()):
		crystal_state = 2                        # 2: full/red
		yt = ground_y_cur - HH                   # set_xy(id, x, Ground_y-hh_)
		position = Vector2(xl, yt)
		timer = 0
		sub_state = SS.PC_POSITION2


# ------------------------------------------------------------------ helpers

func _world() -> TileWorld:
	var mn := get_parent()
	if mn != null and "world" in mn and mn.world is TileWorld:
		return mn.world
	return null


## get_ground_y.gml over this boss's solid grid (GameObj.get_ground_y: the
## start-in-solid latch, clamped _DEFAULT, _SOLID_BITS 1).
func _get_ground_y(px: int, py: int, dir: int, dflt: int) -> int:
	return GameObj.get_ground_y(solid, solid_w, solid_h, px, py, dir, dflt)


func _find_row_solid_up(clm: int, row_start: int, dflt: int) -> int:
	if solid.is_empty() or clm < 0 or clm >= solid_w:
		return dflt
	for r in range(clampi(row_start, 0, solid_h - 1), -1, -1):
		if solid[r * solid_w + clm] & 1:
			return r
	return dflt


## GM tile_change_1a: write solid + art. Art goes through TileWorld when the
## scene owns one (probes drive the shared grid directly).
func _tile_write(px: int, py: int, bg: String, tsrc: int, solid_v: int) -> void:
	var w := _world()
	if w != null:
		w.write_tile(px, py, bg, tsrc, solid_v, 0)
	elif not solid.is_empty():
		var cx := px >> 3
		var cy := py >> 3
		if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
			solid[cy * solid_w + cx] = solid_v


## tile_change_1a(depth, x,y, 0,$00, 0): tile gone — solid 0 + art erased.
func _tile_clear(px: int, py: int) -> void:
	var cx := px >> 3
	var cy := py >> 3
	if not solid.is_empty() and cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
		solid[cy * solid_w + cx] = 0
	var w := _world()
	if w != null:
		w._erase_original_cell(cx, cy)
		w._erase_runtime_cell(cx, cy)


## GM updateX (updateX.gml): 4.4 step; hspd_grav is 0 for Ganon1.
func _update_x() -> void:
	step_x_44()


## GM updateY (updateY.gml): 4.4 step, then vspd += vspd_grav (POST-add) with
## the anti-spring clamp (:37-43). `_grav` is our vspd_grav (always >= 0 here).
func _update_y() -> void:
	if vspd == 0:
		vspd = (vspd + _grav) & 255
		return
	var prev := vspd
	step_y_44()
	vspd = (vspd + _grav) & 255
	if _grav > 0 and prev < 0x80:
		vspd = clampi(vspd, 0x00, 0x7F)


## Ganon1_cs4: foot solid scan across the body width, every 8px at yb.
func _cs4() -> bool:
	var yb := yt + HH
	for i in range(WW >> 3):
		if collide_solid_grid((xl + 3) + (i << 3), yb) & 1:
			return true
	return false


## Ganon1_update_battle_1: airborne stepper. Returns true on LANDING.
func _battle_1() -> bool:
	if not _cs4():
		if vspd < 0x80:
			vspd = mini(vspd, TERMINAL_VELOCITY)   # terminal clamp (:6-7)
		_update_y()
		update_cs_base(1 if hspd < 0x80 else -1)
		if ogr == 0:
			ogr = 2                                # OGR_OTHR
		# :14-18 OGR_JUMP + falling -> Ganon1_update_battle_2 — which is a
		# NO-OP at Collision_VER 3 (its switch has cases 1/2 only); omitted.
	else:
		if vspd & 0x80:
			_update_y()                            # rising through (:22-26)
			update_cs_base(1 if hspd < 0x80 else -1)
		else:
			yt = ground_y_cur - HH                 # land-snap (:29)
			if ogr != 0:
				ogr = 0
				return true
	return false


## Ganon1_update_battle_3: grounded settle (gravity 2). True when grounded.
func _battle_3() -> bool:
	if not _cs4():
		if ogr == 0:
			ogr = 2
		_grav = 2
		if vspd < 0x80:
			vspd = mini(vspd, TERMINAL_VELOCITY)
		_update_y()
		update_cs_base(1 if hspd < 0x80 else -1)
		return false
	ogr = 0
	yt = ground_y_cur - HH
	update_cs_base(1 if hspd < 0x80 else -1)
	return true


## sign_(cond): GM sign_ returns 1 for true/nonzero, -1 otherwise (trap: 0 -> -1).
static func _sign_(cond: bool) -> int:
	return 1 if cond else -1


# ---------------------------------------------------------------- PC drive

## The post-summon walk-off (Ganon1_update.gml:443-464): only while pc.x >
## 168 - (16 >> 4). PC_update_vertical runs under lock 1019 (bit 4 clear = he
## falls, bit 2 set = he cannot jump), everything else under the full lock.
func _walk_pc_off(player: Player) -> void:
	if player.xl + 8 <= WALK_OFF_X - (WALK_OFF_HSPD_MAX >> 4):
		return
	player.pc_lock_bits = PC_LOCK_WALK_OFF
	player._update_vertical()
	player.position = Vector2(player.xl, player.yt)
	player.pc_lock = true
	if player.walk_pc_to_x(WALK_OFF_X, WALK_OFF_HSPD_MAX):
		walking_pc_to_target = false
		player.hspd = 0
		player.x_scale = 1
		player.behavior = Player.Behavior.IDLE


# ------------------------------------------------------------------- tick

func tick(player: Player) -> void:
	if dead:
		return
	_x_prev = xl + (WW >> 1)
	_y_prev = yt + (HH >> 1)
	if timer > 0:
		timer -= 1
	if timer1 > 0:
		timer1 -= 1
	if timer2 > 0:
		timer2 -= 1

	match sub_state:
		SS.SUMMON1:
			_ss_summon1(player)
		SS.PC_WALK1:
			_ss_pc_walk1(player)
		SS.PC_POSITION2:
			crystal_state = 2
			if timer == 0 and player != null \
					and (player.xl + 8) >= director.arena_xl + (0x7 << 3):
				player.pc_lock_bits = PC_LOCK_NO_VSPD   # g.pc_lock = 16777211 (:66)
				sub_state = SS.PC_POSITION3
		SS.PC_POSITION3:
			crystal_state = 2
			if timer == 0 and player != null and player.ogr == 0:
				player.pc_lock = true            # g.pc_lock = 16777215 (:79)
				sub_state = SS.SUMMON5           # skip-ritual re-fight (:106-112)
				timer = 0
		SS.SUMMON2:
			_ss_summon2(player)
		SS.SUMMON3:
			_ss_summon3()
		SS.SUMMON4:
			bottle_can_draw = true
			if timer == 0:
				liquid_can_draw = true
				liquid_level = 8                 # ds_list_size = 8 (:213)
				bottle_flipped = true            # yscale -1, sprite -> 8d (:214-215)
				sub_state = SS.POUR_BLOOD
		SS.POUR_BLOOD:
			_ss_pour_blood()
		SS.SUMMON5:
			_ss_summon5(player)
		SS.SUMMON6:
			_ss_summon6()
		SS.SUMMON7:
			material = _mat_red                  # palidx_def = PALIDX2 (:324)
			if timer == 0:
				timer = 0x30
				sub_state = SS.RIVIVING
		SS.RIVIVING:
			_ss_riviving(player)
		SS.PRE_BATTLE:
			_ss_pre_battle(player)
		SS.BATTLE:
			if timer == 0:
				_battle(player)
		SS.REMOVE_FLOOR1:
			if timer == 0:
				_remove_floor(true)
				timer = 0x08
				sub_state = SS.REMOVE_FLOOR2
		SS.REMOVE_FLOOR2:
			if timer == 0:
				_remove_floor(false)
				sub_state = SS.DONE
		_:
			pass                                  # DIALOGUE1/2, DONE: empty (GM)

	# ---- Ganon1_update tail: solid-body PC push + contact + one-way toggles
	if player != null:
		if _pc_prev_cx == 0 and _pc_prev_cy == 0:      # first sighting: seed prevs
			_pc_prev_cx = player.xl + 8
			_pc_prev_cy = player.cy()
		var pc_at := Vector2i(player.xl, player.yt)   # :355-356, before the push
		_pc_push_tail(player)
		_battle_2a(player, pc_at)                 # Collision_VER==3 (:423-426)
		_oneway_toggle()
		if walking_pc_to_target:
			_walk_pc_off(player)
		_pc_prev_cx = player.xl + 8
		_pc_prev_cy = player.cy()

	position = Vector2(xl, yt)
	queue_redraw()
	if _fx != null:
		_fx.queue_redraw()


# ------------------------------------------------------------ summon states

## SUMMON1 gate (Ganon1_update.gml:15-40): bottle + blood + last spell SUMMON.
func _ss_summon1(player: Player) -> void:
	if timer > 0 or player == null:
		return
	var hist := Player.spell_history
	if (Player.items & ITM_BTL1) and SaveGame.has_quest(QUEST_BLOOD) \
			and hist.size() > 0 and hist[hist.size() - 1] == SPL_SUMM:
		# audio_group_stop_all(mus) (:22-24)
		var mn := get_parent()
		if mn != null and "music_player" in mn:
			mn.music_player.stop()
			mn._music_theme = ""
		_music_stopped = true
		player.pc_lock_bits = PC_LOCK_NO_VSPD     # g.pc_lock = 16777211 (:23)
		# pc faces the Moai: xScale = sign_(x > pc.x) (:27)
		player.x_scale = _sign_((xl + (WW >> 1)) > (player.xl + 8))
		timer = 0
		if player.xl < director.arena_xl:         # pc.xl < arena_xl (:29)
			sub_state = SS.PC_WALK1
		else:
			sub_state = SS.SUMMON2


## PC_WALK1 (Ganon1_update.gml:37-57): once the PC is grounded, full lock and
## the WalkTo script (run by the PC's own LOCKED mode) to centre arena_xl+56,
## ramping up to hspd 16; standing exactly on it -> SUMMON2, lock kept.
func _ss_pc_walk1(player: Player) -> void:
	if timer > 0 or player == null:
		return
	if player.ogr == 0:
		var target_x := director.arena_xl + 56
		player.pc_lock = true
		player.walk_to_active = true
		player.walk_to_x = target_x
		player.walk_to_hspd_max = 16
		if player.xl + 8 == target_x:
			player.walk_to_active = false
			player.hspd = 0
			timer = 0
			sub_state = SS.SUMMON2


## SUMMON2 (:123-167): wait grounded + cast-flash finished; remember a PC
## standing on the Moai head for the later walk-off; IDLE + full lock.
func _ss_summon2(player: Player) -> void:
	if timer > 0 or player == null:
		return
	if player.ogr == 0 and player.spell_flash_timer == 0:
		if player.btm_inst == self and player.cy() < yt:
			walking_pc_to_target = true           # (:129-133)
		player.behavior = Player.Behavior.IDLE
		player.pc_lock = true                     # g.pc_lock = PC_LOCK_ALL
		timer = 0x40
		sub_state = SS.SUMMON3


## SUMMON3 (:177-197): the bottle materializes blinking, rises 1px per 8f.
func _ss_summon3() -> void:
	bottle_can_draw = (timer == 0) or (timer & 1) != 0
	if (GameObj.gcounter1 & 0x7) == 0:
		bottle_x = xl + (WW >> 1)
		bottle_y = maxi(bottle_y - 1, bottle_y_min)
		if bottle_y == bottle_y_min:
			blood_h = 2
			blood_yt = (bottle_y - 8) + 0x07      # Bottle_yt + 7
			blood_yb = blood_yt + blood_h
			blood_yb_max = yt + 0x20              # (:191)
			timer = 0x60
			sub_state = SS.SUMMON4


## POUR_BLOOD (:230-266): 2px-wide blood column grows to yt+32; liquid drains
## 1 level per 16f; crystal turns red mid-pour; retract; -> SUMMON5.
func _ss_pour_blood() -> void:
	bottle_can_draw = true
	if timer > 0:
		return
	blood_can_draw = true
	if (GameObj.gcounter1 & 0x7) == 0:
		if blood_yb < blood_yb_max:
			blood_yb += 2
		if liquid_level == 0:
			liquid_can_draw = false
			blood_yt += 2
			if blood_h < (blood_yb_max - (bottle_y + 8)) >> 2:
				crystal_state = 2                 # (:248-249)
		if (GameObj.gcounter1 & 0x8) and liquid_level > 0:
			liquid_level -= 1
	blood_h = blood_yb - blood_yt
	if blood_h <= 0:
		blood_h = 0
		blood_can_draw = false
		timer = 0x40
		sub_state = SS.SUMMON5


## SUMMON5 (:276-290): bottle blink-out; crystal strobe; screen+PC flash 32
## (p.SpellFlash_DURATION1); _Cast_Spell; timer $80 -> SUMMON6.
func _ss_summon5(player: Player) -> void:
	bottle_can_draw = (timer & 1) != 0 and timer > 0x18
	if timer > 0:
		return
	bottle_can_draw = false
	crystal_state = 3
	var mn := get_parent()
	if mn != null and mn.has_method("screen_flash"):
		mn.screen_flash()                         # p.Flash_Bgr_timer = 32
	GameAudio.play("_Cast_Spell", self)
	timer = 0x80
	_summon6_frames = 0
	sub_state = SS.SUMMON6


## SUMMON6 (:300-313): scene bg -> black; at flash end (Flash_Bgr_timer==2 =
## 30f in) rebuild the PI_BGR4 row to (GRY4,ORG2,BLK1,BLK1,...); Moai strobes
## PALIDX1 <-> PALIDX2 every 2 frames.
func _ss_summon6() -> void:
	var mn := get_parent()
	if mn != null and "backdrop_color" in mn:
		mn.backdrop_color = Color("#010101")      # Background_COLOR01 = C_BLK1
		RenderingServer.set_default_clear_color(mn.backdrop_color)
	_summon6_frames += 1
	if _summon6_frames == 30 and not _bgr4_is_rebuilt:
		_bgr4_is_rebuilt = true
		# build_pal(C_GRY4,C_ORG2,C_BLK1,C_BLK1, C_GRY4,C_ORG2,C_BLK1,-2)
		# (:304-305). GM colors are $BBGGRR: GRY4 $3E3E3E, ORG2 $3898FC ->
		# #FC9838, BLK1 $010101 (p_init.gml:118/127/160). Slot 8 (-2) is pure cyan
		# (build_pal.gml:77-107).
		var cols := [Color("#3E3E3E"), Color("#FC9838"), Color("#010101"),
			Color("#010101"), Color("#3E3E3E"), Color("#FC9838"),
			Color("#010101"), Color("#00FFFF")]
		_mat_bgr4_rebuilt = Palette.layer_material([cols], 0, "WRBGYMKC")
		_mat_bgr4 = _mat_bgr4_rebuilt
	material = _mat_bgr4 if (GameObj.gcounter1 & 0x2) else _mat_red
	if timer == 0:
		timer = 0x30
		sub_state = SS.SUMMON7


## RIVIVING (:339-395): rise 1px per 8f with shake + _BridgeCrumble; on the
## alternate 8f beat a 2x2 door block seals the left exit (top-down from the
## lintel); risen + sealed -> PRE_BATTLE.
func _ss_riviving(_player: Player) -> void:
	var yb := yt + HH
	if yb > ground_y_cur:
		BossDirector.set_shake(0x10, 1, 1)
		if (GameObj.gcounter1 & 0x7) == 0:
			GameAudio.play_file("snd_Crumble_Bridge_1a.wav", 0.7, self)
	if timer > 0:
		return
	if (GameObj.gcounter1 & 0x7) == 0:
		if (GameObj.gcounter1 & 0x8) and door_count < door_count_max:
			_place_door_block(door_count)
			door_count += 1
			GameAudio.play("_BlockBreak", self)
		if yb > ground_y_cur:
			if (GameObj.gcounter1 & 0x8) == 0:
				GameAudio.play_file("snd_Break_Block_1a.wav", 0.2, self)
			yt -= 1                               # set_xy(id, x, y-1)
		if (yt + HH) <= ground_y_cur and door_count >= door_count_max:
			timer = 0
			sub_state = SS.PRE_BATTLE


## One 2x2 door block (RIVIVING :360-372 / the same loop in SUMMON2's dead
## skip-path): tiles $EE/$EF/$FE/$FF (tsrc + ((i>1)<<4) + (i&1)), TID_SOLID1.
func _place_door_block(i: int) -> void:
	for k in 4:
		var px := ((door_xl >> 3) + (k & 1)) << 3
		var py := ((door_yt >> 3) + (i << 1) + (1 if k > 1 else 0)) << 3
		var tsrc := DOOR_TSRC + ((0x10 if k > 1 else 0)) + (k & 1)
		_tile_write(px, py, DOOR_TS, tsrc, 1)


## PRE_BATTLE (:417-434): locks clear, Fought quest, ground snap, battle music
## (_Ganon1 = mus_Boss_Battle_1a, Audio_Create:1854-1857), 192f grace, BATTLE.
func _ss_pre_battle(player: Player) -> void:
	BossDirector.shake_timer = 0                               # Ganon1_update.gml:270-272
	BossDirector.shake_sx = 0
	BossDirector.shake_sy = 0
	if player != null:
		player.pc_lock = false
	SaveGame.set_quest(quest_fought_key())        # _Battle_Count_Quest<NN> ++
	yt = ground_y_cur - HH
	var mn := get_parent()
	if mn != null and mn.has_method("_play_music"):
		mn._play_music("_Ganon1")                 # Boss_play_battle_music
	timer1 = 0xC0
	battle_state = BS.A1_INIT
	timer = 0
	sub_state = SS.BATTLE


# --------------------------------------------------------------- the battle

func _battle(player: Player) -> void:
	var damage_floor := false
	match battle_state:
		BS.A1_INIT:
			attack1_counter += 1
			attack2_counter = 0
			battle_state = BS.A1_IDLE
		BS.A1_IDLE:
			damage_floor = _bs_a1_idle(player)
		BS.A1_JUMP1:
			_bs_a1_jump1(player)
		BS.A1_JUMP2:
			_bs_a1_jump2()
		BS.A1_THOMP:
			damage_floor = _bs_a1_thomp()
		BS.A2_INIT:
			attack1_counter = 0
			attack2_counter += 1
			_battle_3()
			hspd = 0
			hspd_impel = -_sign_((xl + (WW >> 1)) < (player.xl + 8)) if player != null else -1
			battle_state = BS.A2_IDLE
		BS.A2_IDLE:
			if _battle_3() and timer1 == 0:
				timer1 = 0x28
				battle_state = BS.A2_TELL
		BS.A2_TELL:
			_bs_a2_tell(player)
		BS.A2_POSITION:
			_bs_a2_position()
		BS.DECIDE:
			_bs_decide(player)
		_:
			pass
	# (Collision_VER==1 charge-contact block at :523-538 is dead code —
	#  the shipped Collision_VER is 3.)
	if damage_floor or timer2 == 1:
		_floor_damage(damage_floor)


## ATTACK1 IDLE (:28-93): settle, wait timer1, pick hspd tier by distance
## bands, launch (vspd $D0-2 = $CE, rising ~3.1 px/f) -> JUMP1, or the short
## centre escape hop -> JUMP2 when the PC is close.
func _bs_a1_idle(player: Player) -> bool:
	if not _battle_3():
		return false
	if timer1 > 0 or player == null:
		return false
	var my_cx := xl + (WW >> 1)
	var pc_cx := player.xl + 8
	var dist0 := absi(my_cx - pc_cx)
	var dist1 := (WW >> 1) + 8                    # ww_ + pc.ww_
	var dist2 := dist1 + (0x05 << 3)              # +40
	var dist3 := dist1 + (0x0C << 3)              # +96
	var h := 0x60                                 # 96 = 6 px/f
	if dist0 < dist3:
		h = 0x50                                  # 80 = 5 px/f
	if dist0 < dist2:
		h = 0x30                                  # 48 = 3 px/f
	if dist0 < dist1:
		h = 0x10                                  # 16 = 1 px/f
	var close := dist0 < dist2
	if close:
		# jump toward the arena side with the most space (:78)
		hspd = (0x60 * _sign_(my_cx < director.arena_x)) & 255
	else:
		hspd = (h * _sign_(my_cx < pc_cx)) & 255
	_update_x()
	_grav = 2
	vspd = 0xD0 - 2                               # $CE (:82-83)
	_update_y()
	ogr = 1                                       # OGR_JUMP
	update_cs_base(1 if hspd < 0x80 else -1)
	timer1 = 0
	battle_state = BS.A1_JUMP2 if close else BS.A1_JUMP1
	return false


## ATTACK1 JUMP1 (:100-148): constant rise (gravity 0 while vspd is upward —
## the vspd<$80 gate at :104-107), steer; freeze mid-air 24f when he crosses
## over the PC / hits a wall / nears the view top; drops a Flame1 at his feet
## every 16 frames.
func _bs_a1_jump1(player: Player) -> void:
	if timer1 > 0:
		return
	_update_x()
	if not _cs4() and vspd < 0x80:
		_grav = 3
	else:
		_grav = 0
	_battle_1()
	update_cs_base(1 if hspd < 0x80 else -1)
	if player != null:
		var diff := (xl + (WW >> 1)) - (player.xl + 8)
		if diff == 0 or (signi(diff) == byte_dir(hspd)) or (cs & 0x3) \
				or yt < GmView.yt - (WW - (WW >> 3)):   # Ganon1_update_battle.gml:77 viewYT()
			hspd = 0
			vspd = 0
			_grav = 0
			xl = GameObj.gm_clamp(xl + (WW >> 1), director.arena_xl + (WW >> 1),
				director.arena_xr - (WW >> 1)) - (WW >> 1)
			update_cs_base(1)
			timer1 = 0x18                          # hang in air (:127)
			battle_state = BS.A1_THOMP
			return
	# (:134-138 rising body contact -> battle_2: NO-OP at Collision_VER 3)
	if (GameObj.gcounter1 & 0xF) == 0:                      # Flame1 drop (:141-147)
		var mn := get_parent()
		if mn != null and mn.has_method("spawn_enemy_shot"):
			var w = mn.spawn_enemy_shot("flame1", (xl + (WW >> 1)) - 4,
				(yt + HH) - 8, 1, self)
			if w != null:
				w.hspd = 0


## ATTACK1 JUMP2 (:188-211): centre escape hop, gravity 2, lands with a small
## shake — NO floor damage, no crash sfx.
func _bs_a1_jump2() -> void:
	if timer1 > 0:
		return
	_update_x()
	update_cs_base(1 if hspd < 0x80 else -1)
	xl = GameObj.gm_clamp(xl + (WW >> 1), director.arena_xl + (WW >> 1),
		director.arena_xr - (WW >> 1)) - (WW >> 1)
	_grav = 2
	if _battle_1():
		BossDirector.set_shake(0x10, -1, 1)
		hspd = 0
		vspd = 0
		_grav = 0
		ogr = 0
		timer1 = 0
		battle_state = BS.DECIDE


## ATTACK1 THOMP (:155-181): hang while timer1, then gravity-3 freefall; a
## landing at vspd >= TERMINAL - TERMINAL>>2 = 72 (4.5 px/f) is the ground
## pound: combo1($F), 32f shake, floor damage.
func _bs_a1_thomp() -> bool:
	if timer1 > 0:
		vspd = 0
		return false
	_grav = 3
	var damage := false
	if _battle_1():
		if vspd >= TERMINAL_VELOCITY - (TERMINAL_VELOCITY >> 2):
			_combo1_f()
			damage = true
			BossDirector.set_shake(0x20, -1, 1)
		hspd = 0
		vspd = 0
		_grav = 0
		ogr = 0
		timer1 = 0
		battle_state = BS.DECIDE
	return damage


## aud_play_combo1($F) (aud_play_combo1.gml:23): BassNote01 + SMB3 cannon (.7)
## + _BlockBreak (.4) + Z1 step.
func _combo1_f() -> void:
	GameAudio.play_file("snd_ZeldaII_BassNote01.wav", 1.0, self)
	GameAudio.play_file("snd_SuperMarioBros3_CanonFiring_2ndPart.wav", 0.7, self)
	GameAudio.play_file("snd_Break_Block_1a.wav", 0.4, self)
	GameAudio.play_file("snd_Z1_Step_1a.wav", 1.0, self)


## ATTACK2 TELL (:260-276): accelerate BACKWARD 1/frame capped $20 (2 px/f)
## for the 40f tell, clamped to the arena; then arm the charge.
func _bs_a2_tell(player: Player) -> void:
	var h := byte_to_int(hspd)
	hspd = clampi(h + hspd_impel, -0x20, 0x20) & 0xFF
	hspd_dir = byte_dir(hspd)
	_update_x()
	xl = GameObj.gm_clamp(xl + (WW >> 1), director.arena_xl + (WW >> 1),
		director.arena_xr - (WW >> 1)) - (WW >> 1)
	update_cs_base(hspd_dir)
	if timer1 > 0:
		return
	hspd = 0
	hspd_impel = _sign_((xl + (WW >> 1)) < (player.xl + 8)) if player != null else 1
	timer1 = 0x20
	battle_state = BS.A2_POSITION


## ATTACK2 POSITION (:283-307): after the 32f pause, accelerate toward the PC
## 1/frame capped $60 (6 px/f) until a wall (cs&3): crash combo1($F), 32f
## x-shake, cooldown $C0 +/- rand($40), back to ATTACK1.
func _bs_a2_position() -> void:
	if timer1 > 0:
		return
	var h := byte_to_int(hspd)
	hspd = clampi(h + hspd_impel, -0x60, 0x60) & 0xFF
	hspd_dir = byte_dir(hspd)
	_update_x()
	update_cs_base(hspd_dir)
	if cs & 0x3:
		_combo1_f()
		BossDirector.set_shake(0x20, 1, -1)
		hspd = 0
		xl = GameObj.gm_clamp(xl + (WW >> 1), director.arena_xl + (WW >> 1),
			director.arena_xr - (WW >> 1)) - (WW >> 1)
		update_cs_base(hspd_dir)
		timer1 = 0xC0 + (GmEngineRng.irandom(64) * _sign_(GmEngineRng.irandom(1) == 1))   # update_battle:202
		battle_state = BS.A1_INIT


## DECIDE (:424-448): cooldown $80 +/- rand($40); guaranteed ATTACK1 when the
## PC is airborne above him (standing on a pillar); 25% forced ATTACK2 after
## 3 consecutive ATTACK1s; else 85% ATTACK1.
func _bs_decide(player: Player) -> void:
	if timer1 > 0:
		return
	var roll := GmEngineRng.irandom(99)           # :265
	timer1 = 0x80 + (GmEngineRng.irandom(64) * _sign_(GmEngineRng.irandom(1) == 1))   # :266
	var c1 := roll < 85
	# _C2 = !pc.ogr && pc.y < y — the PC standing (GROUNDED) on a pillar ABOVE
	# him guarantees the jump attack (:434-437)
	var c2 := player != null and player.ogr == 0 \
		and player.cy() < (yt + (HH >> 1))
	var c3 := attack1_counter >= 3 and GmEngineRng.irandom(3) == 0   # :269 (short-circuit)
	if c2 or (c1 and not c3):
		battle_state = BS.A1_INIT
	else:
		battle_state = BS.A2_INIT


# ------------------------------------------------------------- floor system

## The floor cascade (update_battle:579-665): process the TOPMOST layer with
## state != 0. hp-- on a qualifying thomp; at hp==Ground_HP2(1) -> cracked art
## (still solid); at hp==0 -> crumble art (non-solid), Ground_y drops 16,
## timer2 = 9 (8f later the rubble clears to nothing); LAST layer at 0 ->
## Defeated quest (THE victory condition, :601-605).
func _floor_damage(damaged: bool) -> void:
	for i in floor_state.size():
		if floor_state[i] == 0:
			continue
		var will_change := false
		if floor_hp[i] > 0:
			if damaged or timer2 == 1:
				floor_hp[i] -= 1
				if floor_hp[i] == GROUND_HP2:
					floor_state[i] = 2
					will_change = true
				if floor_hp[i] == 0:
					floor_state[i] = 1
					will_change = true
					if i + 1 == floor_state.size():
						SaveGame.set_quest(quest_defeated_key())   # DEFEATED (:603-604)
		elif timer2 == 1:
			floor_state[i] = 0
			will_change = true
		if will_change:
			var row := (ground_y_gm >> 3) + (i << 1)
			match floor_state[i]:
				2:
					_paint_floor_layer(row, CRACK_TS, CRACK_TSRC, 1)
					GameAudio.play("_BlockBreak", self)
				1:
					ground_y_cur = (row + 2) << 3            # Ground_y drop (:630)
					_paint_floor_layer(row, CRUMBLE_TS, CRUMBLE_TSRC, 0)
					timer2 = 9
					GameAudio.play("_BlockBreak", self)
					ogr = 2                                  # OGR_OTHR (:647)
				0:
					_clear_floor_layer(row)
					ogr = 2
		break                                                # first live layer only


## Paint one 2-row layer across the arena width (2x2 blocks, :649-660).
func _paint_floor_layer(row: int, ts: String, tsrc4: Array, solid_v: int) -> void:
	for j in range((director.arena_w >> 4) - 1, -1, -1):
		for k in 4:
			var px := director.arena_xl + (((j << 1) + (k & 1)) << 3)
			var py := (row + (1 if k > 1 else 0)) << 3
			_tile_write(px, py, ts, tsrc4[k], solid_v)


func _clear_floor_layer(row: int) -> void:
	for j in range((director.arena_w >> 4) - 1, -1, -1):
		for k in 4:
			var px := director.arena_xl + (((j << 1) + (k & 1)) << 3)
			var py := (row + (1 if k > 1 else 0)) << 3
			_tile_clear(px, py)


## REMOVE_FLOOR1/2 (Ganon1_update.gml:469-531): the re-entry path paints the
## WHOLE arena floor cracked in one shot, then 8f later deletes it (re-opens
## the pit for an already-Defeated Ganon1).
func _remove_floor(paint_cracked: bool) -> void:
	for i in floor_state.size():
		var row := (ground_y_gm >> 3) + (i << 1)
		if paint_cracked:
			_paint_floor_layer(row, CRACK_TS, CRACK_TSRC, 1)
		else:
			_clear_floor_layer(row)
			floor_state[i] = 0
			floor_hp[i] = 0
	if paint_cracked:
		GameAudio.play("_BlockBreak", self)


# ------------------------------------------- solid-body PC push + contact

## Collision_VER 3 tail (Ganon1_update.gml:555-651): the Moai is a solid body.
## On overlap ENTRY the PC is clamped to the nearer free side (or on top /
## squeezed below) with an hspd transfer. GM registers him in the solid
## instance list (add_to_solid_inst_list, init2:8).
func _pc_push_tail(player: Player) -> void:
	var pc_hb_xl := player.xl + pc_box.position.x
	var pc_hb_yt := player.yt + pc_box.position.y
	var PC_HB_W := pc_box.size.x
	var PC_HB_H := pc_box.size.y
	var phh := player.hh() >> 1                   # pc.hh_
	var body := Rect2(xl, yt, WW, HH)
	var overlap := body.intersects(Rect2(pc_hb_xl, pc_hb_yt, PC_HB_W, PC_HB_H))

	if pc_is_inside:
		pc_is_inside = overlap                    # (:563-565)
	elif overlap:
		# entry this frame? (prev-frame HBs did not overlap, :567-571)
		var prev_hb_xl := (_pc_prev_cx - 8) + pc_box.position.x
		var prev_hb_yt := (_pc_prev_cy - phh) + pc_box.position.y
		var prev_body := Rect2(_x_prev - (WW >> 1), _y_prev - (HH >> 1), WW, HH)
		if not prev_body.intersects(Rect2(prev_hb_xl, prev_hb_yt, PC_HB_W, PC_HB_H)):
			var pc_cx := player.xl + 8
			var new_cx := pc_cx
			var new_cy := player.cy()
			var was_beside: bool = (prev_hb_xl + PC_HB_W) <= (_x_prev - (WW >> 1)) \
				or prev_hb_xl >= (_x_prev + (WW >> 1))
			if was_beside:                        # !wINw(...) (:575-579)
				if _pc_prev_cx < _x_prev:
					new_cx = GameObj.gm_clamp(pc_cx, pc_x_min, maxi(pc_x_min, xl - (PC_HB_W >> 1)))
				else:
					new_cx = GameObj.gm_clamp(pc_cx, mini(pc_x_max, (xl + WW) + (PC_HB_W >> 1)), pc_x_max)
			else:
				if _pc_prev_cy < _y_prev:         # came from above -> on top (:582-585)
					new_cy = (yt - phh) + 2
				else:                             # squeezed below (Ganon1_update.gml:387-392)
					# _y_max = min(get_ground_y(csBtm1X, yb, 1, csBtm1Y, 1),
					#   get_ground_y(csBtm2X, yb, 1, csBtm2Y, 1)) - hh_ + 1;
					# _y = clamp(pc.y, (yb-2)+hh_, _y_max). yb = the Moai's
					# bottom; csBtmN = pc xl/yt + the PC bottom CS offsets
					# (update_cs_points_1.gml:5-8).
					var b0 := player.cs_btm[0] as Vector2i
					var b1 := player.cs_btm[1] as Vector2i
					var yb := yt + HH
					var y_max := mini(
						_get_ground_y(player.xl + b0.x, yb, 1, player.yt + b0.y),
						_get_ground_y(player.xl + b1.x, yb, 1, player.yt + b1.y))
					y_max = (y_max - phh) + 1
					# GM clamp() = `if (v < lo) v = lo; if (v > hi) v = hi;`
					# (GameMaker HTML5 runner Function_Maths.js clamp): when
					# lo > hi the MAX wins — the ground limit beats the "just
					# below the Moai" floor, so a PC squeezed against the
					# floor is not pushed into it (Godot clampi returns lo).
					new_cy = mini(maxi(player.yt + phh, (yb - 2) + phh), y_max)
			new_cx = GameObj.gm_clamp(new_cx, pc_x_min, pc_x_max)
			var x_change := new_cx - pc_cx
			player.xl = new_cx - 8
			player.yt = new_cy - phh
			player.position = Vector2(player.xl, player.yt)
			if x_change != 0:                     # hspd transfer (:609-619)
				var mag := mini(absi(x_change), 0x4) << 4
				player.hspd = (mag * signi(x_change)) & 0xFF
				player.hspd_impel = signi(x_change)


## Ganon1_update_battle_2a (Collision_VER 3, run every frame from the tail):
## the actual contact damage — only when the PC is squeezed between Moai and
## arena wall, or the Moai is descending onto him. PC_take_damage(id) = the
## standard attack-tier hit (atk 9 -> dg_enemy_damage row 9 = 112 flat,
## data_stat_damage.gml:83-92). `pc_at` = Link's xl, yt from before the push: PC_HB1
## (Ganon1_update.gml:355-356) and his sensor points are not taken again after it.
func _battle_2a(player: Player, pc_at: Vector2i) -> void:
	solid_box = Rect2i(xl, yt, WW, HH)
	if pc_is_inside:
		return
	if pc_at.y + player.cs_rgt[1].y <= yt:        # pc.csRgt2Y > yt gate
		return
	var pc_hb := Rect2(pc_at + pc_box.position, pc_box.size)
	if not Rect2(xl, yt, WW, HH).intersects(pc_hb):
		return
	var qual := false
	var my_cx := xl + (WW >> 1)
	# crush against the arena wall (:11-15)
	var edge_gap := ((director.arena_w >> 1) - absi(my_cx - director.arena_x)) - (WW >> 1)
	var v_over: bool = pc_at.y + player.cs_lft[0].y <= yt + HH \
		and pc_at.y + player.cs_lft[1].y > yt                                   # hINh
	if edge_gap < pc_box.size.x and v_over \
			and (pc_hb.position.x < director.arena_xl
				or pc_hb.position.x + pc_hb.size.x > director.arena_xr):
		qual = true
	elif vspd != 0 and vspd < 0x80 and (yt + (HH >> 1)) > _y_prev:
		qual = true                               # falling onto the PC (:19-25)
	if qual:
		player.take_damage_from(my_cx, false, int(own.get("attack", ATK)), -1, self)   # Ganon1_update_battle_2a.gml:17
		pc_is_inside = true


## One-way de-solidify (Ganon1_update.gml:642-650): every remembered TID_ONEWY1
## cell whose centre is inside the body goes 0, else back to 2. Shared-grid
## write — the PC falls through one-ways the body overlaps.
func _oneway_toggle() -> void:
	if solid.is_empty():
		return
	for c in _oneway_cells:
		var inside: bool = (c.x << 3) + 4 >= xl and (c.x << 3) + 4 < xl + WW \
			and (c.y << 3) + 4 >= yt and (c.y << 3) + 4 < yt + HH
		solid[c.y * solid_w + c.x] = 0 if inside else 2


# -------------------------------------------------------------------- draw

func _draw() -> void:
	# body (GameObject_draw_1a; palette = self.material: BGR4 dormant, the
	# SUMMON6 strobe, MOB_RED alive). NO HP bar (update_battle:7 commented out).
	if _tex_moai != null:
		draw_gm(_tex_moai, false)
	else:
		draw_rect(Rect2(0, 0, WW, HH), Color(0.35, 0.32, 0.3))


## Accessories on the fx child (own palettes; GM Ganon1_draw order: blood ->
## crystal -> liquid -> bottle).
func _draw_fx(fx: GanonFx) -> void:
	if blood_can_draw and blood_h > 0:
		# two 1px columns (draw:14-15): (x-1, yt, h) and (x, yt-1, h), C_ORG4
		fx.draw_rect(Rect2(blood_x - 1 - xl, blood_yt - yt, 1, blood_h), BLOOD_COLOR)
		fx.draw_rect(Rect2(blood_x - xl, (blood_yt - 1) - yt, 1, blood_h), BLOOD_COLOR)
	# crystal above the head (udp: x + 0, y - $24)
	var cr_x := (xl + (WW >> 1)) - xl
	var cr_y := ((yt + (HH >> 1)) - 0x24) - yt
	var cr_tex: Texture2D = null
	match crystal_state:
		0: cr_tex = _fx_tex.get("cr_empty")
		1: cr_tex = _fx_tex.get("cr_blu")
		2: cr_tex = _fx_tex.get("cr_red")
		3: cr_tex = _fx_tex.get("cr_s_" + ["ORG", "RED", "BLU", "PUR"][(GameObj.gcounter1 >> 1) & 3])
	if cr_tex != null:
		fx.draw_texture(cr_tex, Vector2(cr_x - 4, cr_y - 8))
	if liquid_can_draw and liquid_level > 0:
		var liq: Array = _fx_tex.get("liquid", [])
		var lt: Texture2D = liq[liquid_level - 1] if liquid_level - 1 < liq.size() else null
		if lt != null:
			fx.draw_texture(lt, Vector2((bottle_x - xl) - 4, (bottle_y - yt) - 8))
	if bottle_can_draw:
		var bt: Texture2D = _fx_tex.get("bt_open" if bottle_flipped else "bt_full")
		if bt != null:
			var by := bottle_y - yt
			if bottle_flipped:                    # yscale -1 about the centre
				fx.draw_set_transform(Vector2(0, by * 2), 0.0, Vector2(1, -1))
			fx.draw_texture(bt, Vector2((bottle_x - xl) - 4, by - 8))
			if bottle_flipped:
				fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
